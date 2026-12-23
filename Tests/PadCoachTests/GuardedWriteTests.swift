import XCTest
@testable import APC64Kit
@testable import OverlayCore
@testable import PadCoach

/// Guarded edits must never lose the user's settings, whatever the timing of device replies.
@MainActor
final class GuardedWriteTests: XCTestCase {
    private var directory: URL!

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("padcoach-guarded-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: directory)
    }

    /// A simulated APC64 that stores blocks and answers reads after `delay` seconds.
    private final class Device {
        var global = [UInt8](repeating: 0, count: 56)
        var project = [UInt8](repeating: 0, count: 880)
        var delay = 0.0
        var silentSlots: Set<UInt8> = []
        /// Reads answered before the device goes silent.
        var answersLeft = Int.max
        var writes = 0
    }

    private func makeModel(timeout: Double = 0.5) -> (OverlayModel, Device, MockAPC64Transport) {
        let model = OverlayModel(startServices: false, autoClaimDAW: false, runtimeDirectory: directory, backupsDirectory: directory, uiState: .memory())
        model.sysexTimeoutSeconds = timeout
        let device = Device()
        let mock = MockAPC64Transport()
        model.transport = mock
        mock.onSysExSent = { [unowned model] bytes in
            guard bytes.count > 7 else { return }
            let reply: DecodedHardwareMessage
            switch bytes[4] {
            case 0x17:
                reply = .globalSettingsReply(APC64GlobalSettings(rawBytes: device.global))
            case 0x13:
                guard !device.silentSlots.contains(bytes[7]) else { return }
                reply = .projectReply(APC64Project(slot: bytes[7], rawBytes: device.project))
            case 0x18:
                guard case .globalSettingsReply(let written) = APC64Protocol.decodeSysEx(bytes) else { return }
                device.global = written.rawBytes
                device.writes += 1
                return
            case 0x14:
                guard case .projectReply(let written) = APC64Protocol.decodeSysEx(bytes) else { return }
                device.project = written.rawBytes
                device.writes += 1
                return
            default:
                return
            }
            guard device.answersLeft > 0 else { return }
            device.answersLeft -= 1
            let delay = device.delay
            Task { @MainActor in
                if delay > 0 { try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) }
                model.ingest(MIDIIncoming(source: "APC64 DAW", isDAWPort: true, message: reply))
            }
        }
        return (model, device, mock)
    }

    private func backups() throws -> [Data] {
        try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "bin" }
            .map { try Data(contentsOf: $0) }
    }

    func testOverlappingEditsBothLand() async {
        let (model, device, _) = makeModel()
        device.delay = 0.02
        async let first = model.handleAsync("project-pad 0 pad:-1,1 --channel 5")
        async let second = model.handleAsync("project-pad 0 pad:-1,2 --channel 6")
        let replies = await [first.text(), second.text()]
        for reply in replies {
            XCTAssertTrue(reply.contains("\"verified\":true"), String(reply.prefix(200)))
        }
        XCTAssertEqual(device.project[2], 5)
        XCTAssertEqual(device.project[14], 6)
        XCTAssertEqual(device.writes, 2, "no rollback")
    }

    func testAnEarlierRequestsTimerDoesNotCancelALaterRequest() async throws {
        let (model, device, _) = makeModel(timeout: 0.3)
        let first = await model.handleAsync("global-set led-level=75")
        XCTAssertTrue(first.text().contains("\"verified\":true"))
        try await Task.sleep(nanoseconds: 200_000_000)
        device.delay = 0.08
        let second = await model.handleAsync("global-set led-level=50")
        XCTAssertTrue(second.text().contains("\"verified\":true"), second.text())
        XCTAssertEqual(device.global[55], 1)
    }

    func testAStrayReplyDoesNotUndoAGoodWrite() async {
        let (model, device, _) = makeModel()
        device.delay = 0.02
        let before = APC64GlobalSettings(rawBytes: device.global)
        async let edit = model.handleAsync("global-set led-level=75")
        // The reply to another read, taken before the write, answers the read-back.
        while device.writes == 0 { await Task.yield() }
        await Task.yield()
        model.ingest(MIDIIncoming(source: "APC64 DAW", isDAWPort: true, message: .globalSettingsReply(before)))
        let text = await edit.text()
        XCTAssertTrue(text.contains("\"verified\":true"), text)
        XCTAssertEqual(device.global[55], 2)
    }

    func testEveryQuickEditKeepsItsOwnBackup() async throws {
        let (model, _, _) = makeModel()
        for channel in 5...7 {
            _ = await model.handleAsync("project-pad 0 pad:-1,1 --channel \(channel)")
        }
        XCTAssertEqual(try backups().map { $0[2] }.sorted(), [0, 5, 6], "the untouched original is among them")
    }

    func testIncompleteDataIsNeverWrittenBack() async throws {
        let (model, device, _) = makeModel()
        device.project = [UInt8](repeating: 0, count: 700)
        let project = await model.handleAsync("project-pad 3 pad:1,1 --note C4").text()
        XCTAssertTrue(project.hasPrefix("error:") && project.contains("700 bytes"), project)
        device.global = [UInt8](repeating: 0, count: 40)
        let global = await model.handleAsync("global-set led-level=75").text()
        XCTAssertTrue(global.hasPrefix("error:") && global.contains("40 bytes"), global)
        XCTAssertEqual(device.writes, 0)
    }

    func testAnUnconfirmedRollbackSaysSo() async throws {
        let (model, device, _) = makeModel(timeout: 0.05)
        device.answersLeft = 1
        let text = await model.handleAsync("global-set led-level=25").text()
        XCTAssertTrue(text.contains("rollback of global settings is not confirmed"), text)
        XCTAssertFalse(text.contains("rolled back"), text)
        XCTAssertEqual(try backups().count, 1)
    }

    func testPartialBackupIsAnError() async throws {
        let (model, device, _) = makeModel(timeout: 0.03)
        device.silentSlots = [3, 7]
        let text = await model.handleAsync("backup --all").text()
        XCTAssertTrue(text.hasPrefix("error: backup incomplete: slot:3, slot:7"), text)
        XCTAssertEqual(try backups().count, 24)
        XCTAssertTrue(model.handle("backup all").text().contains("usage: backup"))
    }
}
