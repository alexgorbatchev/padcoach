import Foundation

/// One `watch` client. Lines are queued and written on the client's own queue, so a client that
/// stops reading never blocks the caller (the main actor); it is dropped once its backlog is full.
public final class SocketStreamClient: @unchecked Sendable {
    public let id = UUID()
    public let maxEvents: Int?

    private let fd: Int32
    private let maxPendingBytes: Int
    private let queue = DispatchQueue(label: "padcoach.stream-client")
    private let lock = NSLock()
    /// Guarded by `lock`. `accepting` ends with the stream; `descriptorOpen` ends with the fd.
    private var accepting = true
    private var descriptorOpen = true
    private var pendingBytes = 0
    private var sentCount = 0

    public init(fd: Int32, maxEvents: Int? = nil, maxPendingBytes: Int = 1 << 20) {
        self.fd = fd
        self.maxEvents = maxEvents
        self.maxPendingBytes = maxPendingBytes
    }

    /// Queues one NDJSON line. Returns false once the client disconnected, fell too far behind
    /// or reached `maxEvents`.
    public func sendLine(_ line: String) -> Bool {
        let payload = Array((line + "\n").utf8)
        lock.lock()
        defer { lock.unlock() }
        guard accepting else { return false }
        guard pendingBytes + payload.count <= maxPendingBytes else {
            abortLocked()
            return false
        }
        pendingBytes += payload.count
        queue.async { self.deliver(payload) }

        sentCount += 1
        if let maxEvents, sentCount >= maxEvents {
            // Close only after the queued lines are written.
            accepting = false
            queue.async { self.closeDescriptor() }
            return false
        }
        return true
    }

    public func close() {
        lock.lock()
        defer { lock.unlock() }
        abortLocked()
    }

    /// Unblocks a pending write and closes the descriptor behind it on the client's queue.
    private func abortLocked() {
        accepting = false
        guard descriptorOpen else { return }
        shutdown(fd, SHUT_RDWR)
        queue.async { self.closeDescriptor() }
    }

    private func deliver(_ payload: [UInt8]) {
        let delivered = SocketIO.writeAll(payload, to: fd)
        lock.lock()
        defer { lock.unlock() }
        pendingBytes -= payload.count
        if !delivered { abortLocked() }
    }

    private func closeDescriptor() {
        lock.lock()
        defer { lock.unlock() }
        guard descriptorOpen else { return }
        descriptorOpen = false
        Darwin.close(fd)
    }
}

enum SocketIO {
    static func writeAll(_ payload: [UInt8], to fd: Int32) -> Bool {
        var sent = 0
        while sent < payload.count {
            let written = payload.withUnsafeBytes { raw in
                write(fd, raw.baseAddress!.advanced(by: sent), payload.count - sent)
            }
            if written < 0, errno == EINTR { continue }
            guard written > 0 else { return false }
            sent += written
        }
        return true
    }

    /// Calls `body` (connect or bind) with the socket address for `path`.
    static func withAddress(_ path: String, _ body: (UnsafePointer<sockaddr>, socklen_t) -> Int32) -> Int32 {
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        path.withCString { p in
            withUnsafeMutableBytes(of: &address.sun_path) {
                $0.copyBytes(from: UnsafeRawBufferPointer(start: p, count: min(path.utf8.count + 1, $0.count)))
            }
        }
        return withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                body($0, socklen_t(MemoryLayout<sockaddr_un>.size))
            }
        }
    }
}

public enum SocketReply {
    case once(Response)
    /// `attach` runs on the main actor: it sends any backfill and subscribes the client in one
    /// step, so no event can fall between the two.
    case stream(maxEvents: Int?, attach: @MainActor @Sendable (SocketStreamClient) -> Void)
}

public final class SocketServer {
    public let path: URL
    private let handler: (String) async -> SocketReply
    private var fd: Int32 = -1

    public init(path: URL, handler: @escaping (String) async -> SocketReply) {
        self.path = path
        self.handler = handler
    }

    /// Whether a running instance answers on the socket at `path`.
    public static func isLive(at path: URL) -> Bool {
        guard FileManager.default.fileExists(atPath: path.path) else { return false }
        let probe = socket(AF_UNIX, SOCK_STREAM, 0)
        guard probe >= 0 else { return false }
        defer { close(probe) }
        return SocketIO.withAddress(path.path) { connect(probe, $0, $1) } == 0
    }

    /// Starts listening. Returns false, leaving the socket alone, when another instance owns it.
    @discardableResult
    public func start() -> Bool {
        signal(SIGPIPE, SIG_IGN)
        guard !Self.isLive(at: path) else { return false }
        try? FileManager.default.removeItem(at: path)
        let listener = socket(AF_UNIX, SOCK_STREAM, 0)
        guard listener >= 0 else { return false }
        guard SocketIO.withAddress(path.path, { bind(listener, $0, $1) }) == 0 else {
            close(listener)
            return false
        }
        chmod(path.path, 0o600)
        listen(listener, 16)
        fd = listener
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.loop()
        }
        return true
    }

    /// Stops listening and removes the socket, if this server is the one that created it.
    public func stop() {
        guard fd >= 0 else { return }
        close(fd)
        fd = -1
        try? FileManager.default.removeItem(at: path)
    }

    private func loop() {
        while fd >= 0 {
            let client = accept(fd, nil, nil)
            if client >= 0 {
                handle(client)
            }
        }
    }

    private func handle(_ client: Int32) {
        var bytes = [UInt8]()
        var chunk = [UInt8](repeating: 0, count: 1024)
        var timeout = timeval(tv_sec: 2, tv_usec: 0)
        setsockopt(client, SOL_SOCKET, SO_RCVTIMEO, &timeout, socklen_t(MemoryLayout<timeval>.size))

        while bytes.count < 65536 {
            let count = read(client, &chunk, chunk.count)
            if count <= 0 { break }
            bytes.append(contentsOf: chunk[..<count])
            if bytes.contains(10) { break }
        }

        let line = String(decoding: bytes, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        Task {
            switch await handler(line) {
            case .once(let response):
                // A client that never reads its reply must not hold this thread forever.
                var sendTimeout = timeval(tv_sec: 5, tv_usec: 0)
                setsockopt(client, SOL_SOCKET, SO_SNDTIMEO, &sendTimeout, socklen_t(MemoryLayout<timeval>.size))
                _ = SocketIO.writeAll(Array((response.text() + "\n").utf8), to: client)
                close(client)
            case .stream(let maxEvents, let attach):
                await attach(SocketStreamClient(fd: client, maxEvents: maxEvents))
            }
        }
    }
}
