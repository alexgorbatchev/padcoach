// How to photograph each entry of site/entries.js. `node refresh.mjs --help` lists the commands.
// Every picture is a scene of Tests/PadCoachTests/GlossarySceneTests.swift: the app's real views with
// made-up data, rendered without a desktop session. Targets are points of the scene's window. An
// outline leaves 8 points around its target, so a target is a little smaller than a part whose
// neighbors are closer than that.
const at = (path) => (text) => `${path}#${text}`;
const hud = at("Sources/PadCoach/FaceplateView.swift");
const pointer = at("Sources/OverlayCore/ScreenPointer.swift");
const manual = at("Sources/OverlayCore/ManualPages.swift");
const model = at("Sources/PadCoach/OverlayModel.swift");
const lights = at("Sources/OverlayCore/DeviceMirror.swift");
const scenes = at("Tests/PadCoachTests/GlossarySceneTests.swift");

const strips = [
  hud("ForEach(1...8, id: \\.self) { stripIndex in"),
  hud("private func stripDotColor("),
  hud("private func isStripDotLit("),
];
const heading = hud('Text(seq.isFinished ? "DONE');
const steps = hud("if let seq = activeSequence, seq.steps.count > 1 {");

// The stand-in for the desktop behind the scenes, continued where a scene does not fill the frame.
const background = "#4c596e";
const dimmed = "#2a313d";

const box = (x, y, width, height) => ({ x, y, width, height });
/** A part that stands out by itself. */
const view = (scene, target, ...source) => ({ source, scene: `mac/${scene}`, target, background });
/** A part to pick out of its surroundings: everything else is dimmed. */
const part = (scene, target, ...source) => ({ ...view(scene, target, ...source), spotlight: true });
/** A part as tall as the window, which leaves the frame unfilled. */
const column = (scene, target, ...source) => ({ ...part(scene, target, ...source), background: dimmed });

const wholeHUD = box(10, 10, 932, 486);

export default {
  // The project. `scenes` run here and `source` paths start here.
  root: new URL("..", import.meta.url),

  scenes: { mac: ["glossary/scenes.sh"] },

  // Media files hold this many pixels for each pixel of `size` in site/entries.js.
  scale: 2,

  // Fonts, colors and shapes of every part, and how the scenes are drawn.
  shared: [
    "Sources/OverlayCore/AppFonts.swift",
    "Sources/OverlayCore/ControlGeometry.swift",
    ...["accentYellow", "holdOrange", "liveCyan", "modeGreen", "oledPhosphor", "panelBG", "borderSubtle"].map((name) =>
      hud(`private let ${name} =`),
    ),
    scenes("private func hudView("),
    scenes("private func render(_ view"),
  ],

  // Whole windows with their parts marked, for the Screens tab.
  screens: {
    "Running a drill": { scene: "mac/drill" },
    "Single cue": { scene: "mac/press" },
    "Cue with an expected color": { scene: "mac/expected-color" },
    "Lights, levels and display": { scene: "mac/lights" },
    "Device strip unfolded": { scene: "mac/diagnostics" },
    "Finished drill": { scene: "mac/finished" },
    Idle: { scene: "mac/idle" },
    Launchpad: { scene: "mac/launchpad" },
    "Note calibration": { scene: "mac/calibration" },
    "Device Mode guide": { scene: "mac/device-mode" },
    "Pointer at a spot": { scene: "mac/pointer-ring" },
    "Pointer at an area": { scene: "mac/pointer-box" },
    "Several pointers": { scene: "mac/pointer-numbers" },
    "Manual viewer": { scene: "mac/manual" },
  },

  captures: {
    H01: view(
      "drill",
      wholeHUD,
      hud("HStack(alignment: .center, spacing: 12) {"),
      "Sources/PadCoach/AppDelegate.swift#func applicationDidFinishLaunching(",
    ),
    H02: column(
      "drill",
      box(10, 10, 664, 486),
      hud("} else if let nsImage = FaceplateAssets.faceplateImage {"),
      "Sources/APC64Kit/FaceplateLayout.swift",
    ),
    H03: column(
      "launchpad",
      box(44, 10, 486, 486),
      "Sources/LaunchpadKit/LaunchpadFaceplateArt.swift",
      "Sources/LaunchpadKit/LaunchpadFaceplate.swift",
    ),
    H04: column("drill", box(686, 10, 256, 486), hud("private var sidebar: some View {")),
    H05: view(
      "idle",
      wholeHUD,
      hud('Text(activeControl?.displayName ?? "IDLE")'),
      hud("Text(currentStep?.instruction ?? model.target.instruction)"),
      hud("private var statusColor: Color {"),
    ),

    C01: view("press", box(301, 281, 61, 41), hud("private func activeHighlight(")),
    C02: part("drill", box(131, 368, 77, 13), hud("private func holdHighlight(")),
    C03: view(
      "drill",
      box(130, 324, 80, 59),
      hud("private func activeHighlight("),
      hud("private func holdHighlight("),
    ),
    C04: view(
      "expected-color",
      box(301, 281, 61, 41),
      hud("private func activeHighlight("),
      "Sources/OverlayCore/TutorSequence.swift#public enum ExpectedColorPalette {",
    ),
    C05: {
      ...view(
        "press-check",
        box(300, 150, 180, 45),
        hud("private func acknowledgedHighlight("),
        model("private func acknowledge("),
      ),
      seconds: 3,
      poster: 0.5,
    },

    L01: part(
      "lights",
      box(173, 327, 338, 78),
      hud("private func lightsView("),
      hud("static func dimmed("),
      lights("public var level: Double {"),
    ),
    L02: {
      ...view(
        "moving-lights",
        box(172, 322, 340, 86),
        hud("private func lightsView("),
        hud("static func intensity("),
        lights("public var animation: Animation {"),
      ),
      seconds: 2,
      poster: 0.25,
    },
    L03: view("diagnostics", box(131, 197, 379, 186), hud("ForEach(Array(model.allHeldControlsForHUD)")),
    L04: part("drill", box(174, 33, 27, 22), hud("if let modeID = model.hudDeviceInfo.modeControlID,")),
    L05: view("lights", box(27, 75, 94, 146), ...strips),
    L06: view("lights", box(564, 75, 97, 147), ...strips),
    L07: part(
      "lights",
      box(539, 437, 44, 22),
      hud("if isAPC64, let oledControl"),
      hud("private var oledDisplayPreviewLines"),
    ),

    S01: part("drill", box(696, 24, 51, 11), heading),
    S02: part(
      "idle",
      box(696, 22, 181, 16),
      hud('Text("NEXT CONTROL")'),
      hud('Text(activeControl?.displayName ?? "IDLE")'),
    ),
    S03: part("lights", box(888, 20, 15, 20), hud('Image(systemName: model.manualView == nil ? "book.closed"')),
    S04: part("drill", box(915, 20, 18, 20), hud('Image(systemName: "xmark")')),
    S05: part("drill", box(696, 50, 236, 11), hud("Text(currentStep?.instruction ?? model.target.instruction)")),
    S06: part("drill", box(696, 72, 147, 11), hud("if let step = currentStep, (!step.hold.isEmpty")),
    S07: part("drill", box(696, 95, 236, 54), hud("step.expectedColor != nil ||")),
    S08: part("drill", box(696, 160, 236, 55), steps),
    S09: view("finished", box(696, 19, 236, 92), heading, steps),
    S10: part(
      "drill",
      box(696, 453, 236, 9),
      hud('Image(systemName: showDiagnostics ? "chevron.down"'),
      hud('Text("DEVICE")'),
      hud('Text(model.hudDeviceInfo.modeName ?? "—")'),
    ),
    S11: part("diagnostics", box(696, 172, 236, 90), hud("VStack(spacing: 4) {"), hud("private func telemetryCell(")),
    S12: part(
      "diagnostics",
      box(856, 174, 76, 10),
      hud("if model.calibrationPhase != .idle {"),
      hud("if let chord = model.currentChord {"),
      hud('if model.activeHeldControls.contains("shift") {'),
    ),
    S13: part(
      "diagnostics",
      box(696, 283, 236, 182),
      hud('Text("LIVE EVENTS")'),
      hud("ScrollView(.vertical"),
      hud("private func sourceTint("),
    ),
    S14: part(
      "drill",
      box(696, 476, 236, 9),
      hud(".fill(statusColor)"),
      hud("Text(model.hudDeviceInfo.ownershipLabel)"),
      hud("Text(resources.formattedReadout)"),
      hud("private var statusColor: Color {"),
      "Sources/OverlayCore/AppResourceMonitor.swift#public var formattedReadout: String {",
    ),

    G01: view(
      "calibration",
      wholeHUD,
      model("private func showCalibrationStep("),
      model("private func handleIncomingNoteOnForCalibrationAndPads("),
    ),
    G02: view(
      "device-mode",
      wholeHUD,
      model("private func showStandaloneGuide()"),
      model("static let standaloneGuideInstruction"),
      model("private func applyDeviceModeSetting("),
    ),

    P01: {
      ...view("pointer-ring", box(155, 161, 56, 56), pointer("private func targetShape(")),
      seconds: 2.8,
      poster: 0.25,
    },
    P02: view("pointer-box", box(170, 136, 82, 34), pointer("private func targetShape(")),
    P03: part(
      "pointer-box",
      box(258, 61, 72, 70),
      pointer("public struct ArrowShape: Shape {"),
      pointer("public struct PointerLayout: Equatable {"),
    ),
    P04: part(
      "pointer-ring",
      box(290, 43, 115, 33),
      pointer("private func labelView("),
      pointer("public static func labelSize("),
      pointer("public static let labelMaxWidth"),
    ),
    P05: view(
      "pointer-numbers",
      box(9, 61, 615, 255),
      pointer("public static func labelText("),
      pointer("private func labelView("),
    ),

    M01: view(
      "manual",
      box(0, 0, 480, 709),
      manual("public struct ManualPageView: View {"),
      manual("public static func panelSize("),
      manual("public static func defaultFrame("),
    ),
    M02: part("manual", box(0, 0, 480, 22), manual("public struct ManualPageView: View {")),
    M03: part("manual", box(122, 150, 57, 14), manual("public func render(page number: Int")),
  },
};
