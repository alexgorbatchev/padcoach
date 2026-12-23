import SwiftUI
import XCTest
@testable import APC64Kit
@testable import LaunchpadKit
@testable import OverlayCore
@testable import PadCoach

/// Device connections, drills and calibration through interruptions: unplugging, switching,
/// editing a drill in progress, and dismissing guides.
@MainActor
final class SessionStateTests: XCTestCase {
    private let apcPorts = ["APC64 DAW", "APC64 Notes", "APC64 MIDI", "APC64 Custom"]
    private let lpPorts = ["LPProMK3 MIDI", "LPProMK3 DAW"]

    private struct Rig {
        let model: OverlayModel
        let apc = MockAPC64Transport()
        let launchpad = MockAPC64Transport()
    }

    private func rig(saved: ControllerKind? = nil, connected: Bool = true, autoClaim: Bool = true) -> Rig {
        let store = UIStateStore.memory()
        if let saved { store.update { $0.activeDevice = saved.rawValue } }
        let driver = LaunchpadDriver(startServices: false)
        let rig = Rig(model: OverlayModel(startServices: false, autoClaimDAW: autoClaim, uiState: store, launchpad: driver))
        rig.model.transport = rig.apc
        driver.transport = rig.launchpad
        if connected { plug(rig) }
        return rig
    }

    private func plug(_ rig: Rig) { rig.model.updatePorts(sources: apcPorts, destinations: apcPorts) }
    private func unplug(_ rig: Rig) { rig.model.updatePorts(sources: [], destinations: []) }

    private func send(_ rig: Rig, _ message: DecodedHardwareMessage, port: String = "DAW") {
        rig.model.ingest(MIDIIncoming(source: "APC64 \(port)", isDAWPort: port == "DAW", message: message))
    }

    private func press(_ rig: Rig, _ id: String) {
        send(rig, .controlPress(controlID: id, velocity: 127))
        send(rig, .controlRelease(controlID: id))
    }

    private func play(_ rig: Rig, _ note: UInt8) {
        send(rig, .noteOn(channel: 1, note: note, velocity: 90), port: "Notes")
    }

    private func run(_ rig: Rig, _ commands: String...) {
        for command in commands {
            let text = rig.model.handle(command).text()
            XCTAssertFalse(text.hasPrefix("error"), "\(command): \(text)")
        }
    }

    // MARK: Which device is active

    func testTheSavedDeviceWinsWhenBothAreConnected() {
        let launch = rig(saved: .apc64, connected: false)
        launch.model.launchpad.updatePorts(sources: lpPorts, destinations: lpPorts)
        plug(launch)
        XCTAssertEqual(launch.model.activeDevice, .apc64)
        XCTAssertEqual(launch.model.ownership, .activeDAW)

        unplug(launch)
        XCTAssertEqual(launch.model.activeDevice, .launchpad, "the only connected device")
        plug(launch)
        XCTAssertEqual(launch.model.activeDevice, .apc64)
        XCTAssertEqual(launch.model.ownership, .activeDAW)
        XCTAssertEqual(launch.model.uiState.state.activeDevice, "apc64")
    }

    // MARK: Drills

    func testAStepAddedAfterTheLastOneIsDoneBecomesCurrent() {
        let r = rig()
        run(r, "seq start D --auto-advance", "seq add track:1")
        press(r, "track:1")
        run(r, "seq add track:2")
        XCTAssertEqual(r.model.activePrimaryControls, ["track:2"])
        press(r, "track:2")
        XCTAssertEqual(r.model.sequence?.isFinished, true)
    }

    func testRemovingStepsKeepsTheUsersPlace() {
        let r = rig()
        run(r, "seq start D --auto-advance", "seq add track:1", "seq add track:2", "seq add track:3")
        press(r, "track:1")
        run(r, "seq remove 1")
        XCTAssertEqual(r.model.activePrimaryControls, ["track:2"])
        press(r, "track:2")
        run(r, "seq remove 2")
        XCTAssertEqual(r.model.sequence?.isFinished, true, "only the completed step is left")
        XCTAssertEqual(r.model.sequence?.steps.map(\.index), [1])
    }

    func testJumpingBackReopensTheDrill() {
        let r = rig()
        run(r, "seq start D --auto-advance", "seq add track:1", "seq add track:2")
        press(r, "track:1")
        press(r, "track:2")
        run(r, "step 1")
        XCTAssertEqual(r.model.sequence?.isFinished, false)
        XCTAssertEqual(r.model.activePrimaryControls, ["track:1"])
        press(r, "track:1")
        XCTAssertEqual(r.model.activePrimaryControls, ["track:2"])
    }

    // MARK: Calibration

    func testReplacingTheCalibrationGuideStopsCalibration() {
        for replacement in ["clear", "show track:1", "highlight track:1", "seq start Mine", "seq add track:1", "calibrate set C2 F#5", "calibrate clear", "seq remove 1", "seq replace 1 track:1"] {
            let r = rig()
            run(r, "calibrate start", replacement)
            XCTAssertEqual(r.model.calibrationPhase, .idle, replacement)
            let title = r.model.sequence?.title
            let controls = r.model.activePrimaryControls
            XCTAssertNotEqual(controls, ["pad:8,1"], "\(replacement): the guide is gone")
            play(r, 40)
            XCTAssertEqual(r.model.activePrimaryControls, controls, replacement)
            XCTAssertEqual(r.model.sequence?.title, title, "\(replacement): notes no longer drive the guide")
        }
        let unplugged = rig()
        run(unplugged, "calibrate start")
        unplug(unplugged)
        XCTAssertEqual(unplugged.model.calibrationPhase, .idle)
        XCTAssertNil(unplugged.model.sequence)
    }

    func testEachDeviceKeepsItsOwnCalibration() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("padcoach-cal-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = OverlayModel(startServices: false, autoClaimDAW: false, runtimeDirectory: directory, uiState: .memory(), launchpad: LaunchpadDriver(startServices: false))
        _ = model.handle("calibrate set C2 F#5")
        _ = model.handle("device launchpad")
        XCTAssertNil(model.noteCalibration)
        _ = model.handle("calibrate set C1 F#4")
        _ = model.handle("device apc64")
        XCTAssertEqual(model.noteCalibration?.bottomLeftNote, 36)
        XCTAssertEqual(
            try FileManager.default.contentsOfDirectory(atPath: directory.path).sorted(),
            ["note-calibration-launchpad.json", "note-calibration.json"]
        )
    }

    // MARK: Unplugging and releasing the APC64

    func testTheStandaloneGuideGoesAwayWithItsCause() {
        func standalone() -> Rig {
            let r = rig()
            reply(r, deviceMode: 1)
            XCTAssertEqual(r.model.sequence?.title, OverlayModel.standaloneGuideTitle)
            return r
        }
        func reply(_ r: Rig, deviceMode: UInt8) {
            var settings = APC64GlobalSettings(rawBytes: [UInt8](repeating: 0, count: 56))
            settings.deviceMode = deviceMode
            send(r, .globalSettingsReply(settings))
        }
        let replugged = standalone()
        unplug(replugged)
        XCTAssertNil(replugged.model.sequence)
        plug(replugged)
        reply(replugged, deviceMode: 0)
        XCTAssertEqual(replugged.model.ownership, .activeDAW)
        XCTAssertNil(replugged.model.sequence)

        let released = standalone()
        run(released, "release")
        XCTAssertNil(released.model.sequence)
    }

    func testUnpluggingForgetsWhatTheDeviceWasDoing() {
        let r = rig()
        send(r, .stripValue(stripIndex: 1, controlID: "strip:left:1", value14Bit: 9000))
        send(r, .padModeReport(.note))
        run(r, "oled 0 HI", "strip-led 1 1 red")
        for note: UInt8 in [60, 64, 67] { play(r, note) }
        XCTAssertEqual(r.model.currentChord?.symbol, "C")
        unplug(r)
        XCTAssertTrue(r.model.heldNotes.isEmpty)
        XCTAssertNil(r.model.currentChord)
        XCTAssertNil(r.model.deviceMode)
        XCTAssertTrue(r.model.stripValues.isEmpty)
        XCTAssertTrue(r.model.stripLEDModes.isEmpty)
        XCTAssertTrue(r.model.stripLEDColors.isEmpty)
        XCTAssertTrue(r.model.oledLines.isEmpty)
        XCTAssertEqual(r.model.chordTrail, ["C"], "the history stays for coaching")
    }

    func testReleasingForgetsHostDrawnStrips() {
        let r = rig()
        run(r, "strip-led 1 1 cyan 11800", "release")
        XCTAssertTrue(r.model.stripValues.isEmpty)
        XCTAssertTrue(r.model.stripLEDModes.isEmpty)
    }

    func testTheCurrentStepIsLitAgainAfterClaimReplugAndLedClear() throws {
        let r = rig()
        let light = try XCTUnwrap(APC64Protocol.controlLEDMessage(id: "track:1", color: OverlayModel.stepWhite, behavior: OverlayModel.stepPulse))
        run(r, "show track:1", "release")
        r.apc.sentChannel.removeAll()
        run(r, "claim")
        XCTAssertTrue(r.apc.sentChannel.contains { $0.0 == light }, "claim")
        unplug(r)
        r.apc.sentChannel.removeAll()
        plug(r)
        XCTAssertTrue(r.apc.sentChannel.contains { $0.0 == light }, "replug")
        run(r, "led-clear")
        XCTAssertEqual(r.apc.sentChannel.last { $0.0[1] == light[1] }?.0, light, "led-clear keeps the step lit")
    }

    func testAPassiveAPC64RefusesHardwareOutput() {
        let r = rig(autoClaim: false)
        for command in ["mode session", "oled 0 HI", "oled-color red", "led track:1 red", "led-clear", "strip-led 1 1"] {
            XCTAssertTrue(r.model.handle(command).text().contains("run `claim` first"), command)
        }
        XCTAssertTrue(r.apc.sentChannel.isEmpty)
        run(r, "claim", "led track:1 red")
    }

    // MARK: Launchpad modes

    func testReleasingTheLaunchpadForgetsProgrammerMode() {
        let r = rig(connected: false)
        r.model.launchpad.updatePorts(sources: lpPorts, destinations: lpPorts)
        run(r, "mode programmer")
        r.launchpad.sentSysEx.removeAll()
        run(r, "release")
        XCTAssertEqual(r.model.stateJSON()["ownership"] as? String, "passive")
        XCTAssertTrue(r.model.handle("led pad:1,1 red").text().contains("lighting needs"))
        XCTAssertEqual(r.launchpad.sentSysEx.last?.0, LaunchpadProtocol.layoutRequest, "asks which layout is showing now")
    }

    func testLaunchpadLightsAreSentAgainOnceTheModeHasChanged() async throws {
        let r = rig(connected: false)
        r.model.launchpad.updatePorts(sources: lpPorts, destinations: lpPorts)
        run(r, "mode programmer", "led pad:-1,1 red")
        let sent = r.launchpad.sentChannel.count
        for _ in 0..<40 where r.launchpad.sentChannel.count == sent {
            try await Task.sleep(nanoseconds: 25_000_000)
        }
        XCTAssertEqual(r.launchpad.sentChannel.last?.0, [0x90, 11, 5])
        XCTAssertEqual(r.launchpad.sentChannel.count, sent + 1)
    }

    // MARK: Control IDs, colours and files

    func testZeroPaddedControlIDsAreCanonical() {
        XCTAssertEqual(ControlID.normalize("scene:01"), "scene:1")
        XCTAssertEqual(ControlID.normalize("track:08"), "track:8")
        XCTAssertEqual(ControlID.normalize("strip:left:04"), "strip:left:4")
        XCTAssertNil(ControlID.normalize("strip:left:5"))
        XCTAssertNil(ControlID.normalize("track:0"))
        XCTAssertEqual(LaunchpadControls.normalize("scene:01"), "scene:1")
        XCTAssertEqual(LaunchpadControls.normalize("track-control:03"), "track-control:3")
    }

    func testStepColoursFollowTheDevicePalette() {
        let r = rig()
        XCTAssertEqual(r.model.handle("show track:1 --color grn").text(), "error: invalid color: grn")
        for (color, label) in [("lime", "Lime"), ("mint", "Mint"), ("21", "21"), ("dim white", "Dim White")] {
            run(r, "show track:1 --color \"\(color)\"")
            let rgb = APC64Palette.parseRGBBytes(color)!.map { Double($0) / 255 }
            let resolved = ExpectedColorPalette.resolve(color, catalog: APC64Device.catalog)
            XCTAssertEqual(resolved.color, Color(red: rgb[0], green: rgb[1], blue: rgb[2]), color)
            XCTAssertEqual(resolved.label, label)
        }
    }

    func testModelsWithoutServicesStayOutOfTheUsersFolders() {
        let model = OverlayModel(startServices: false, autoClaimDAW: false)
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].path
        for url in [model.runtimeDirectory, model.backupsDirectory, model.apc64Manual.directory, model.launchpadManual.directory] {
            XCTAssertFalse(url.path.hasPrefix(support), url.path)
            XCTAssertFalse(FileManager.default.fileExists(atPath: url.path), "nothing is created until something is saved")
        }
    }
}
