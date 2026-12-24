import AppKit
import SwiftUI
import XCTest
@testable import APC64Kit
@testable import LaunchpadKit
@testable import OverlayCore
@testable import PadCoach

/// Renders the scenes photographed for the interface glossary (`just glossary`): the app's real
/// views in named states with made-up data.
@MainActor
final class GlossarySceneTests: XCTestCase {
    private static let apcPorts = ["APC64 DAW", "APC64 Notes", "APC64 MIDI", "APC64 Custom"]
    private static let lpPorts = ["LPProMK3 MIDI", "LPProMK3 DAW", "LPProMK3 DIN"]
    private static let rowColors = ["red", "orange", "yellow", "green", "cyan", "blue", "purple", "magenta"]
    private nonisolated static let hudSize = CGSize(width: 952, height: 506)
    /// The glossary shows 480 × 288 points, so pointer scenes use a screen of that size.
    private nonisolated static let screen = CGRect(x: 0, y: 0, width: 480, height: 288)

    private struct Scene {
        let size: CGSize
        /// Length of the clip; nil for a still.
        var seconds: Double?
        /// The view at a moment of the clip, from 0 up to 1.
        let view: @MainActor (Double) async throws -> AnyView
    }

    private struct ManifestEntry: Encodable {
        let name: String
        let path: String
        let scale: Double
        let logical_width: Double
        let logical_height: Double
    }

    private var tempDirectories: [URL] = []

    override func tearDown() async throws {
        for url in tempDirectories { try? FileManager.default.removeItem(at: url) }
        tempDirectories.removeAll()
        try await super.tearDown()
    }

    func testRenderGlossaryScenesWhenRequested() async throws {
        let env = ProcessInfo.processInfo.environment
        guard let dir = env["PADCOACH_SCENES_DIR"], !dir.isEmpty else { return }
        _ = NSApplication.shared
        let output = URL(fileURLWithPath: dir, isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        let fps = env["GLOSSARY_FPS"].flatMap(Double.init) ?? 20
        let scenes = scenes()
        var manifest: [ManifestEntry] = []

        for name in (env["PADCOACH_SCENES"] ?? "").split(separator: ",").map(String.init) {
            let scene = try XCTUnwrap(scenes[name], "no scene is called \(name)")
            if let seconds = scene.seconds, let frames = env["GLOSSARY_FRAMES"] {
                let folder = URL(fileURLWithPath: frames, isDirectory: true).appendingPathComponent(name, isDirectory: true)
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                let count = Int((seconds * fps).rounded())
                for index in 0..<count {
                    let view = try await scene.view(Double(index) / Double(count))
                    try render(view, size: scene.size, to: folder.appendingPathComponent(String(format: "%04d.png", index)))
                }
            }
            let picture = output.appendingPathComponent("\(name).png")
            try render(try await scene.view(0), size: scene.size, to: picture)
            manifest.append(ManifestEntry(name: name, path: picture.path, scale: 2, logical_width: scene.size.width, logical_height: scene.size.height))
        }
        try JSONEncoder().encode(manifest).write(to: output.appendingPathComponent("manifest.json"))
    }

    private func render(_ view: AnyView, size: CGSize, to url: URL) throws {
        let hosting = NSHostingView(rootView: view.frame(width: size.width, height: size.height))
        hosting.frame = NSRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: hosting.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = hosting
        hosting.layoutSubtreeIfNeeded()
        let rep = try XCTUnwrap(NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: Int(size.width * 2), pixelsHigh: Int(size.height * 2),
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ))
        rep.size = size
        hosting.cacheDisplay(in: hosting.bounds, to: rep)
        try XCTUnwrap(rep.representation(using: .png, properties: [:])).write(to: url)
    }

    // MARK: - Scenes

    private func scenes() -> [String: Scene] {
        [
            "drill": hud { self.drill() },
            "launchpad": hud(width: 808) { self.launchpad() },
            "idle": hud { OverlayModel(startServices: false, autoClaimDAW: true, uiState: .memory()) },
            "press": hud {
                let model = self.apc64(.session)
                self.run(model, #"show pad:-3,4 --text "Press the pad three rows up, fourth from the left""#)
                return model
            },
            "expected-color": hud {
                let model = self.apc64(.stepSeq)
                self.run(model, #"show pad:-3,4 --color red --text "Add a kick on step 4" --expect "Pad turns red and plays the kick""#)
                return model
            },
            "press-check": pressCheck(),
            "lights": hud {
                let model = self.apc64(.session)
                for (index, color) in Self.rowColors.enumerated() {
                    self.run(model, "led pad:-1,\(index + 1) \(color)")
                    self.run(model, "led pad:-2,\(index + 1) \(color) \(min(index, 6))")
                }
                self.run(model, "led track:2 yellow")
                return model
            },
            "moving-lights": movingLights(),
            "strips": hud {
                let model = self.apc64(.session)
                self.run(model, "strip-led 1 1 cyan 11800")
                self.run(model, "strip-led 2 1 green 6200")
                self.run(model, "strip-led 5 3 magenta 13200")
                self.run(model, "strip-led 6 3 orange 4200")
                return model
            },
            "display": hud {
                let model = self.apc64(.session)
                self.run(model, #"oled 0 "STEP 2 OF 3""#)
                self.run(model, #"oled 1 "HOLD SHIFT""#)
                self.run(model, #"oled 2 "QUANTIZE""#)
                return model
            },
            "finished": hud { self.finishedDrill() },
            "diagnostics": hud(showDiagnostics: true) { self.playingChord() },
            "manual-open": hud {
                let model = try self.withManual()
                self.run(model, "manual show 2")
                return model
            },
            "calibration": hud {
                let model = self.apc64(.note)
                self.run(model, "calibrate start")
                return model
            },
            "device-mode": hud {
                let model = self.apc64(nil)
                var settings = APC64GlobalSettings(rawBytes: [UInt8](repeating: 0, count: 56))
                settings.deviceMode = 1
                self.daw(model, .globalSettingsReply(settings))
                return model
            },
            "pointer-ring": pointer([#"point 183 189 --text "Click here""#], seconds: 2.8),
            "pointer-box": pointer([#"point 174 140 --box 74x26 --text "Kick pattern""#]),
            "pointer-numbers": pointer([
                #"point 146 212 --box 18x26 --text "Kick""#,
                #"point 370 284 --box 18x26 --text "Hat" --color cyan --add"#,
                #"point 594 212 --box 18x26 --text "Kick" --color magenta --add"#,
            ], screen: CGRect(x: 0, y: 0, width: 720, height: 432)),
            "manual": manualViewer(),
        ]
    }

    private func hud(
        width: CGFloat = hudSize.width,
        showDiagnostics: Bool = false,
        _ model: @escaping @MainActor () throws -> OverlayModel
    ) -> Scene {
        Scene(size: CGSize(width: width, height: Self.hudSize.height)) { _ in
            self.hudView(try model(), showDiagnostics: showDiagnostics)
        }
    }

    /// A plain stand-in for the desktop behind the floating windows.
    private static let desktop = Color(red: 0.30, green: 0.35, blue: 0.43)

    /// The floating HUD over the desktop.
    private func hudView(_ model: OverlayModel, showDiagnostics: Bool = false, lightsTime: TimeInterval = 0) -> AnyView {
        let resources = AppResourceMonitor(cpuPercent: 0.4, memoryMB: 38)
        return AnyView(ZStack {
            Self.desktop
            FaceplateView(model: model, resources: resources, showDiagnostics: showDiagnostics, lightsTime: lightsTime)
        })
    }

    private func run(_ model: OverlayModel, _ command: String) {
        let answer = model.handle(command).text()
        XCTAssertFalse(answer.hasPrefix("error"), "\(command): \(answer)")
    }

    private func daw(_ model: OverlayModel, _ message: DecodedHardwareMessage) {
        model.ingest(MIDIIncoming(source: "APC64 DAW", isDAWPort: true, message: message))
    }

    /// A connected APC64 hosted by the app, showing `mode`.
    private func apc64(_ mode: APC64PadMode?, manual: ManualLibrary? = nil) -> OverlayModel {
        let model = OverlayModel(startServices: false, autoClaimDAW: true, manual: manual, uiState: .memory(), launchpad: LaunchpadDriver(startServices: false))
        model.transport = MockAPC64Transport()
        model.updatePorts(sources: Self.apcPorts, destinations: Self.apcPorts)
        daw(model, .identityReply(APC64Identity(firmware: "1.2.1.6", serial: "SN001")))
        if let mode { daw(model, .padModeReport(mode)) }
        return model
    }

    private func drill() -> OverlayModel {
        let model = apc64(.session)
        run(model, "strip-led 1 1 cyan 11800")
        for (index, color) in Self.rowColors.enumerated() { run(model, "led pad:-1,\(index + 1) \(color)") }
        run(model, #"seq start "Step Seq Beat""#)
        run(model, #"seq add step-seq --text "Press Step Seq" --oled "STEP SEQ""#)
        run(model, #"seq add quantize --hold shift --color green --text "Hold Shift and press Quantize" --oled "RECORD QUANT" --expect "Quantize menu opens on display""#)
        run(model, #"seq add play --text "Press Play to audition the loop""#)
        run(model, "step 2")
        return model
    }

    private func launchpad() -> OverlayModel {
        let driver = LaunchpadDriver(startServices: false)
        driver.transport = MockAPC64Transport()
        let model = OverlayModel(startServices: false, autoClaimDAW: false, uiState: .memory(), launchpad: driver)
        driver.updatePorts(sources: Self.lpPorts, destinations: Self.lpPorts)
        driver.ingest(source: "LPProMK3 MIDI", isDAWPort: false, message: .identity(firmware: "0458", bootloader: false))
        run(model, "mode programmer")
        for (index, color) in Self.rowColors.enumerated() { run(model, "led pad:-1,\(index + 1) \(color)") }
        run(model, "led scene:8 green")
        run(model, #"show pad:-3,8 --hold shift --text "Hold SHIFT and tap the far-right pad""#)
        return model
    }

    private func finishedDrill() -> OverlayModel {
        let model = apc64(.session)
        run(model, #"seq start "First beat" --auto-advance"#)
        run(model, #"seq add track:1 --text "Select track 1""#)
        run(model, #"seq add play --text "Press Play""#)
        for control in ["track:1", "play"] {
            daw(model, .controlPress(controlID: control, velocity: 127))
            daw(model, .controlRelease(controlID: control))
        }
        return model
    }

    /// Note view with a measured layout, Shift held and a Cmaj7 chord down.
    private func playingChord() -> OverlayModel {
        let model = apc64(.note)
        run(model, "calibrate set C2 F#5")
        daw(model, .controlPress(controlID: "shift", velocity: 127))
        for note: UInt8 in [48, 52, 55, 59] {
            model.ingest(MIDIIncoming(source: "APC64 Notes", isDAWPort: false, message: .noteOn(channel: 1, note: note, velocity: 108)))
        }
        return model
    }

    /// The first step is pressed, flashes its check while the drill moves on, then the check goes.
    private func pressCheck() -> Scene {
        func started() -> OverlayModel {
            let model = apc64(.session)
            run(model, #"seq start "First beat" --auto-advance"#)
            run(model, #"seq add pad:3,4 --text "Tap the kick pad""#)
            run(model, #"seq add pad:3,6 --text "Tap the snare pad""#)
            return model
        }
        func press(_ model: OverlayModel) {
            daw(model, .controlPress(controlID: "pad:3,4", velocity: 127))
            daw(model, .controlRelease(controlID: "pad:3,4"))
        }
        return Scene(size: Self.hudSize, seconds: 3) { t in
            // The check stays for the app's own 1.2 seconds.
            let moment = t * 3
            if moment < 0.9 { return self.hudView(started()) }
            let model = started()
            let isCheckGone = moment >= 2.1
            if isCheckGone { model.acknowledgementSeconds = 0 }
            press(model)
            while isCheckGone && model.acknowledgedControl != nil {
                try await Task.sleep(nanoseconds: 1_000_000)
            }
            return self.hudView(model)
        }
    }

    private func movingLights() -> Scene {
        Scene(size: Self.hudSize, seconds: 2) { t in
            let model = self.apc64(.session)
            for (index, color) in Self.rowColors.enumerated() {
                self.run(model, "led pad:-1,\(index + 1) \(color) 10") // pulse, 1 second
                self.run(model, "led pad:-2,\(index + 1) \(color) 15") // blink, 1 second
            }
            return self.hudView(model, lightsTime: t * 2)
        }
    }

    // MARK: - Screen pointer

    private func pointer(_ commands: [String], seconds: Double? = nil, screen: CGRect = screen) -> Scene {
        Scene(size: screen.size, seconds: seconds) { t in
            let env = FakeScreenEnvironment()
            env.screenList = [ScreenInfo(frame: screen, scale: 2)]
            let model = OverlayModel(startServices: false, autoClaimDAW: false, screenEnvironment: env, uiState: .memory())
            for command in commands { self.run(model, command) }
            // One pulse takes 0.7 seconds out and 0.7 back.
            let phase = (t * (seconds ?? 0) / 1.4).truncatingRemainder(dividingBy: 1)
            let amount = Self.easeInOut(phase < 0.5 ? phase * 2 : 2 - phase * 2)
            return AnyView(ZStack {
                StepGridBackdrop(size: screen.size)
                ScreenPointerView(markers: model.screenMarkers, screenFrame: screen, fixedPulse: amount)
            })
        }
    }

    /// SwiftUI's `easeInOut` curve: a cubic Bézier through (0.42, 0) and (0.58, 1).
    private static func easeInOut(_ x: Double) -> CGFloat {
        var (low, high) = (0.0, 1.0)
        for _ in 0..<30 {
            let s = (low + high) / 2
            let at = 3 * (1 - s) * (1 - s) * s * 0.42 + 3 * (1 - s) * s * s * 0.58 + s * s * s
            if at < x { low = s } else { high = s }
        }
        return CGFloat(3 * (1 - low) * low * low + low * low * low)
    }

    // MARK: - Manual viewer

    private func manualLibrary() throws -> ManualLibrary {
        let lines = [
            ("Step Sequencer", 72), ("Build a pattern one step at a time.", 112),
            ("1.  Press the STEP SEQ button to open the sequencer.", 152),
            ("2.  Choose a track with the TRACK SELECT buttons.", 180),
            ("3.  Tap a pad to add a step. The pad lights up.", 208),
            ("4.  Press PLAY to hear the pattern.", 236),
            ("Changing the length", 300), ("Hold SHIFT and press FIXED LENGTH, then pick a pad.", 340),
        ].map { (text: $0.0, origin: CGPoint(x: 72, y: CGFloat($0.1))) }
        let data = ManualFixture.data(pages: [[("Example Guide", CGPoint(x: 72, y: 72))], lines, [("Index", CGPoint(x: 72, y: 72))]])
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("padcoach-glossary-\(UUID().uuidString)", isDirectory: true)
        tempDirectories.append(directory)
        let library = ManualLibrary(directory: directory, source: APC64Device.userGuide, expectedSHA256: ManualFixture.sha256(data))
        try library.install(data)
        return library
    }

    private func withManual() throws -> OverlayModel {
        apc64(.session, manual: try manualLibrary())
    }

    private func manualViewer() -> Scene {
        // The fixture's pages are A4, like the guide's.
        let size = ManualPanelController.fitted(width: 480, page: CGSize(width: 595, height: 842))
        return Scene(size: size) { _ in
            let model = try self.withManual()
            self.run(model, #"manual show 2 --find "STEP SEQ" --text "Press STEP SEQ to open the sequencer""#)
            let view = try XCTUnwrap(model.manualView)
            return AnyView(ManualPageView(view: view, pageCount: 3).background(Self.desktop))
        }
    }
}

/// A made-up step sequencer window for the screen pointer to point at.
private struct StepGridBackdrop: View {
    let size: CGSize
    private let names = ["KICK", "SNARE", "HAT"]
    private var steps: Int { Int((size.width - 90) / 28) }
    private func y(_ row: Int) -> CGFloat { size.height / 2 + 9 + CGFloat(row) * 36 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(white: 0.17)
            ForEach(0..<3, id: \.self) { row in
                Text(names[row])
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(Color(white: 0.7))
                    .position(x: 50, y: y(row))
                ForEach(0..<steps, id: \.self) { step in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(step % (row + 2) == 0 ? Color(white: 0.5) : Color(white: 0.28))
                        .frame(width: 18, height: 26)
                        .position(x: 99 + CGFloat(step) * 28, y: y(row))
                }
            }
        }
    }
}
