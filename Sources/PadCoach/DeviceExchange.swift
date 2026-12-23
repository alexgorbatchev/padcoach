import Foundation

/// Callers waiting for one kind of device reply. Each waiter times out on its own, so an
/// earlier request's timer never cancels a later request.
@MainActor
final class ReplyWaiters<Value> {
    private struct Waiter {
        let continuation: CheckedContinuation<Value?, Never>
        let timeout: Task<Void, Never>
    }

    private var waiters: [UUID: Waiter] = [:]

    /// The next reply, or `nil` when none arrives within `seconds`.
    func next(within seconds: Double) async -> Value? {
        let id = UUID()
        return await withCheckedContinuation { continuation in
            let timeout = Task { @MainActor in
                try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                guard !Task.isCancelled else { return }
                self.waiters.removeValue(forKey: id)?.continuation.resume(returning: nil)
            }
            waiters[id] = Waiter(continuation: continuation, timeout: timeout)
        }
    }

    func resume(returning value: Value) {
        let pending = waiters.values
        waiters.removeAll()
        for waiter in pending {
            waiter.timeout.cancel()
            waiter.continuation.resume(returning: value)
        }
    }
}

/// Runs device read/write exchanges one at a time, in the order they were requested. Replies
/// carry no request ID, so overlapping exchanges could take each other's data.
@MainActor
final class DeviceExchangeQueue {
    private var last: Task<Void, Never>?
    private var pending = 0

    var isBusy: Bool { pending > 0 }

    func run<T>(_ exchange: @escaping @MainActor () async -> T) async -> T {
        pending += 1
        defer { pending -= 1 }
        let previous = last
        let current = Task { @MainActor in
            await previous?.value
            return await exchange()
        }
        last = Task { @MainActor in _ = await current.value }
        return await current.value
    }
}
