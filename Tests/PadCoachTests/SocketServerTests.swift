import XCTest
@testable import OverlayCore
@testable import PadCoach

final class SocketServerTests: XCTestCase {
    private func socketPair() -> (Int32, Int32) {
        signal(SIGPIPE, SIG_IGN)
        var fds: [Int32] = [0, 0]
        XCTAssertEqual(socketpair(AF_UNIX, SOCK_STREAM, 0, &fds), 0)
        return (fds[0], fds[1])
    }

    private func readAll(_ fd: Int32) -> String {
        var bytes: [UInt8] = []
        var chunk = [UInt8](repeating: 0, count: 4096)
        while true {
            let count = read(fd, &chunk, chunk.count)
            if count <= 0 { break }
            bytes.append(contentsOf: chunk[..<count])
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    func testAClientThatStopsReadingIsDroppedWithoutBlocking() {
        let (server, reader) = socketPair()
        defer { close(reader) }
        let client = SocketStreamClient(fd: server, maxPendingBytes: 50_000)
        let line = String(repeating: "x", count: 220)
        let started = Date()
        var accepted = 0
        while accepted < 5000, client.sendLine(line) { accepted += 1 }
        XCTAssertLessThan(accepted, 5000, "the stalled client is dropped once its backlog is full")
        XCTAssertLessThan(Date().timeIntervalSince(started), 2)
        XCTAssertFalse(client.sendLine(line))
    }

    func testQueuedLinesArriveBeforeTheStreamEnds() {
        let (server, reader) = socketPair()
        defer { close(reader) }
        let client = SocketStreamClient(fd: server, maxEvents: 3)
        XCTAssertTrue(client.sendLine("one"))
        XCTAssertTrue(client.sendLine("two"))
        XCTAssertFalse(client.sendLine("three"), "the third line is the last")
        XCTAssertFalse(client.sendLine("four"))
        XCTAssertEqual(readAll(reader), "one\ntwo\nthree\n")
    }

    func testASecondServerLeavesTheFirstOnesSocketAlone() throws {
        let directory = URL(fileURLWithPath: "/tmp/padcoach-\(UUID().uuidString.prefix(6))", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let path = directory.appendingPathComponent("s")
        XCTAssertFalse(SocketServer.isLive(at: path))

        let first = SocketServer(path: path) { _ in .once(.ok) }
        XCTAssertTrue(first.start())
        XCTAssertTrue(SocketServer.isLive(at: path))
        let second = SocketServer(path: path) { _ in .once(.ok) }
        XCTAssertFalse(second.start())
        second.stop()
        XCTAssertTrue(SocketServer.isLive(at: path), "the running instance still answers")

        first.stop()
        XCTAssertFalse(FileManager.default.fileExists(atPath: path.path))

        // A socket file left by a crash does not block the next start.
        try Data().write(to: path)
        let third = SocketServer(path: path) { _ in .once(.ok) }
        XCTAssertTrue(third.start())
        third.stop()
    }

    func testWatchOutputKeepsSplitCharactersAndReportsErrors() throws {
        func relay(_ chunks: [[UInt8]]) throws -> (Int32, String) {
            let (server, reader) = socketPair()
            let file = try XCTUnwrap(tmpfile())
            defer { fclose(file); close(reader) }
            DispatchQueue.global().async {
                for chunk in chunks {
                    _ = SocketIO.writeAll(chunk, to: server)
                    usleep(20_000)
                }
                close(server)
            }
            let status = CLI.relayStream(from: reader, to: file)
            rewind(file)
            var bytes = [UInt8](repeating: 0, count: 256)
            let count = fread(&bytes, 1, bytes.count, file)
            return (status, String(decoding: bytes[..<count], as: UTF8.self))
        }
        let line = Array("{\"message\":\"MODE → NOTE\"}\n".utf8)
        let split = try XCTUnwrap(line.firstIndex(of: 0xE2)) + 1
        let events = try relay([Array(line[..<split]), Array(line[split...])])
        XCTAssertEqual(events.0, 0)
        XCTAssertEqual(events.1, "{\"message\":\"MODE → NOTE\"}\n")
        let error = try relay([Array("err".utf8), Array("or: unknown option\n".utf8)])
        XCTAssertEqual(error.0, 2)
        XCTAssertEqual(error.1, "error: unknown option\n")
    }

    @MainActor
    func testWatchSendsMissedEventsThenLiveOnes() async throws {
        let model = OverlayModel(startServices: false, autoClaimDAW: false, uiState: .memory())
        func note(_ note: UInt8) {
            model.ingest(.init(source: "APC64 Notes", isDAWPort: false, message: .noteOn(channel: 1, note: note, velocity: 90)))
        }
        note(60)
        guard case .stream(let maxEvents, let attach) = await model.handleSocketLine("watch --from 0 --count 2") else {
            return XCTFail("expected a stream")
        }
        note(62) // Arrives after the request but before the client is attached.
        let (server, reader) = socketPair()
        defer { close(reader) }
        attach(SocketStreamClient(fd: server, maxEvents: maxEvents))
        let lines = readAll(reader).split(separator: "\n")
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[0].contains("\"note\":60"))
        XCTAssertTrue(lines[1].contains("\"note\":62"))
    }
}
