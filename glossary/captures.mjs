// How to photograph each entry of site/entries.js. `node refresh.mjs --help` lists the commands.
// Every picture is a scene of Tests/PadCoachTests/GlossarySceneTests.swift: the app's real views with
// made-up data, rendered without a desktop session. Targets are points of the scene's window.
const hud = "Sources/PadCoach/FaceplateView.swift";
const pointer = "Sources/OverlayCore/ScreenPointer.swift";
const manual = "Sources/OverlayCore/ManualPages.swift";
const model = "Sources/PadCoach/OverlayModel.swift";

// The stand-in for the desktop behind the scenes, continued where a scene does not fill the frame.
const background = "#4c596e";
const dimmed = "#2a313d";

const box = (x, y, width, height) => ({ x, y, width, height });
/** A part to pick out of the HUD: everything else is dimmed. */
const part = (scene, target, source = hud) => ({ ...view(scene, target, source), spotlight: true });
/** A part that stands out by itself. */
const view = (scene, target, source = hud) => ({ source, scene: `mac/${scene}`, target, background });

export default {
  // The project. `scenes` run here and `source` paths start here.
  root: new URL("..", import.meta.url),

  scenes: { mac: ["glossary/scenes.sh"] },

  // Media files hold this many pixels for each pixel of `size` in site/entries.js.
  scale: 2,

  captures: {
    H01: view("drill"),
    H02: {
      ...part("drill", box(10, 10, 664, 486), [hud, "Sources/APC64Kit/FaceplateLayout.swift"]),
      background: dimmed,
    },
    H03: {
      ...part("launchpad", box(44, 10, 486, 486), [
        "Sources/LaunchpadKit/LaunchpadFaceplateArt.swift",
        "Sources/LaunchpadKit/LaunchpadFaceplate.swift",
      ]),
      background: dimmed,
    },
    H04: { ...part("drill", box(686, 10, 256, 486)), background: dimmed },
    H05: view("idle"),

    C01: view("press", box(300, 270, 100, 60)),
    C02: part("drill", box(126, 362, 88, 26)),
    C03: view("drill", box(128, 306, 84, 82)),
    C04: view("expected-color", box(300, 270, 100, 60)),
    C05: { ...view("press-check", box(300, 150, 180, 45), [hud, model]), seconds: 3, poster: 0.5 },

    L01: view("lights", box(172, 322, 340, 86), [hud, "Sources/OverlayCore/DeviceMirror.swift"]),
    L02: {
      ...view("moving-lights", box(172, 322, 340, 86), [hud, "Sources/OverlayCore/DeviceMirror.swift"]),
      seconds: 2,
      poster: 0.25,
    },
    L03: view("diagnostics", box(130, 196, 382, 190)),
    L04: part("drill", box(171, 30, 35, 28)),
    L05: view("strips", box(20, 64, 100, 160)),
    L06: view("strips", box(564, 64, 100, 160)),
    L07: part("display", box(538, 435, 46, 26)),

    S01: part("drill", box(692, 20, 60, 20)),
    S02: part("idle", box(692, 17, 190, 26)),
    S03: part("manual-open", box(882, 17, 28, 26)),
    S04: part("drill", box(908, 17, 28, 26)),
    S05: part("drill", box(692, 45, 244, 21)),
    S06: part("drill", box(692, 67, 156, 22)),
    S07: part("drill", box(692, 89, 244, 62)),
    S08: part("drill", box(692, 154, 244, 64)),
    S09: view("finished", box(692, 17, 244, 100)),
    S10: part("drill", box(692, 445, 244, 24)),
    S11: part("diagnostics", box(692, 168, 244, 98)),
    S12: part("diagnostics", box(850, 169, 86, 21)),
    S13: part("diagnostics", box(692, 277, 244, 192)),
    S14: part("drill", box(692, 470, 244, 20)),

    G01: view("calibration", undefined, model),
    G02: view("device-mode", undefined, model),

    P01: { ...view("pointer-ring", undefined, pointer), seconds: 2.8, poster: 0.25 },
    P02: view("pointer-box", undefined, pointer),
    P03: part("pointer-box", box(248, 50, 98, 92), pointer),
    P04: part("pointer-ring", box(284, 40, 125, 43), pointer),
    P05: view("pointer-numbers", undefined, pointer),

    M01: view("manual", undefined, manual),
    M02: part("manual", box(0, 0, 480, 30), manual),
    M03: view("manual", box(60, 60, 360, 230), manual),
  },
};
