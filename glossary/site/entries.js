// Codes are permanent. Requests, links and media files all refer to them.
export const title = "PadCoach Glossary";
export const intro =
  "Use a name or code to ask for changes, like “Make C01 thicker.” Each example lists what you can adjust.";
export const app = { name: "PadCoach", href: "https://github.com/alexgorbatchev/padcoach" };

// The part of the interface each example shows, in CSS pixels.
export const size = { width: 480, height: 288 };

// The first letter of each code selects its group.
export const groups = {
  H: "HUD",
  C: "Cues",
  L: "Lights and readings",
  S: "Side panel",
  G: "Built-in guides",
  P: "Screen pointer",
  M: "Manual viewer",
};

// Codes of removed entries. Never give one to something else.
export const retired = [];

export const entries = [
  {
    code: "H01",
    name: "HUD",
    description:
      "The floating window that stays above other apps: a picture of the controller on the left and the side panel on the right. It has no title bar, and its background lets the desktop show through.",
    adjustments: [
      ["Proportions", "The controller takes over two thirds of the width; the side panel could get more."],
      ["Frame", "None: the controller and panel float side by side. One shared backing could join them."],
    ],
    keywords: "overlay main window faceplate app floating heads-up display",
  },
  {
    code: "H02",
    name: "APC64 picture",
    description:
      "A drawing of the Akai APC64's top panel with every pad, button, touch strip, display and knob in place. Cues and lights are drawn on top of it.",
    adjustments: [
      ["Detail", "Every printed label is drawn; secondary labels could be left out."],
      ["Scale", "It grows with the window; it could zoom in on the controls of the current step."],
    ],
    keywords: "faceplate akai device controller image hardware surface",
  },
  {
    code: "H03",
    name: "Launchpad picture",
    description:
      "The same view for the Novation Launchpad Pro [MK3]. It replaces the APC64 picture when the Launchpad is the active controller; the HUD shows one controller at a time.",
    adjustments: [
      ["Second labels", "Shift functions are printed small and dim under the main ones; they could appear only while Shift is needed."],
      ["Unlit pads", "Drawn as empty outlines; they could have a dark fill."],
    ],
    keywords: "faceplate novation mk3 device controller image hardware surface",
  },
  {
    code: "H04",
    name: "Side panel",
    description:
      "The dark column beside the controller. It says what to do next at the top and shows the state of the controller at the bottom.",
    adjustments: [
      ["Position", "Right of the controller; it could sit on the left or below."],
      ["Width", "It stays the same when the window grows; it could grow too, so that instructions wrap later."],
      ["Backing", "Almost opaque; more of the desktop could show through."],
    ],
    keywords: "sidebar right column instructions panel",
  },
  {
    code: "H05",
    name: "Idle HUD",
    description:
      "What the HUD shows with no cue and no controller connected: a plain controller picture, the IDLE chip, and OFFLINE at the bottom.",
    adjustments: [
      ["Presence", "The full HUD stays on screen; it could shrink or fade until the next cue."],
      ["Offline hint", "Only the word at the bottom says that no controller is connected; the panel could say how to connect one."],
    ],
    keywords: "empty offline disconnected waiting nothing start",
  },

  {
    code: "C01",
    name: "Press highlight",
    description:
      "A glowing yellow outline around the control to press, with a yellow arrow badge beside it that points at the control.",
    adjustments: [
      ["Outline", "Drawn on the control's own edge, with a glow; it could sit further out and leave the edge visible."],
      ["Arrow badge", "Close to the control and still; it could be larger, or move toward the control."],
    ],
    keywords: "target next control yellow border pointer arrow cue active",
  },
  {
    code: "C02",
    name: "Hold highlight",
    description:
      "An orange outline with a HOLD badge. It marks a control to keep down, such as Shift, while pressing another.",
    adjustments: [
      ["Badge", "It says HOLD beside the control; it could be an icon, or show how long to hold."],
      ["Outline", "Solid, as for a press; it could be dashed, so that the two differ without color."],
    ],
    keywords: "shift modifier combo orange keep pressed",
  },
  {
    code: "C03",
    name: "Press order",
    description:
      "Numbers in the badges that give the order when one step uses several controls: here hold 1, then press 2. A step with a single control has no number.",
    adjustments: [
      ["Placement", "The number shares the badge with HOLD or the arrow; it could sit on the control itself."],
      ["When shown", "Only for steps with several controls; every step could be numbered."],
    ],
    keywords: "sequence numbered combo badge 1 2",
  },
  {
    code: "C04",
    name: "Expected color",
    description:
      "A press highlight filled with the color the control should light up in once it is pressed. Pads are filled strongly, buttons only lightly.",
    adjustments: [
      ["Fill strength", "Weaker than a lit pad, so the two can be told apart; it could match the real light."],
      ["Buttons", "Tinted much less than pads, to keep the label readable; they could be tinted as strongly."],
    ],
    keywords: "led preview tint red pad result",
  },
  {
    code: "C05",
    name: "Press check",
    description:
      "A green fill and a check mark that flash for just over a second on the control that was pressed correctly, while the highlight moves to the next step.",
    adjustments: [
      ["Duration", "Just over a second; it could stay until the next press."],
      ["Ending", "It disappears at once; it could fade out."],
    ],
    keywords: "acknowledge success correct confirmation green tick feedback",
    clip: true,
  },

  {
    code: "L01",
    name: "Mirrored lights",
    description:
      "Pads and buttons filled with the colors that are lit on the controller. They have no colored outline, because outlines are reserved for cues. The HUD shows only lights it knows are on.",
    adjustments: [
      ["Dimmest lights", "Kept clearly visible, as at the left of the upper row; they could be as dark as on the controller."],
      ["Buttons", "Filled faintly behind the printed label; they could be as strong as pads."],
    ],
    keywords: "led pads colors session custom mirror rgb",
  },
  {
    code: "L02",
    name: "Moving lights",
    description:
      "Mirrored lights that follow the controller's own animation: the lower row pulses smoothly, the upper row blinks on and off.",
    adjustments: [
      ["Tempo", "Always 120 beats per minute; it could follow the tempo of the music."],
      ["Pulse depth", "A pulsing light never goes fully dark; it could."],
    ],
    keywords: "led pulse blink flash animation breathing",
    clip: true,
  },
  {
    code: "L03",
    name: "Held controls",
    description:
      "A cyan fill on everything the player is holding down right now. Notes played in Note view appear on their pads once the note layout has been calibrated.",
    adjustments: [
      ["Fill", "It covers the light below only partly; it could replace it."],
      ["Velocity", "Every held pad looks the same; harder hits could be brighter."],
    ],
    keywords: "pressed live notes chord cyan blue pads down",
  },
  {
    code: "L04",
    name: "Active view",
    description: "A green fill on the button of the view the controller is in, such as Session or Note.",
    adjustments: [
      ["Marking", "A fill, because outlines are kept for cues; it could be a dot beside the button."],
      ["During a cue", "Hidden while the same button is part of a cue; both could show."],
    ],
    keywords: "mode session note chord custom current green",
  },
  {
    code: "L05",
    name: "Strip level",
    description:
      "A colored bar inside a touch strip that rises from the bottom to its current value, with the small lights beside the strip lit to the same height.",
    adjustments: [
      ["Bar", "Faint, so that the lights beside it lead; it could be solid."],
      ["Value", "Not written anywhere; the number could appear beside the strip."],
    ],
    keywords: "touch fader slider meter leds bar",
  },
  {
    code: "L06",
    name: "Centered strip level",
    description:
      "The same reading for a strip with its zero in the middle, such as pan. The bar and lights grow up or down from the center.",
    adjustments: [
      ["Zero", "Marked only by the middle light; it could have a line across the strip."],
      ["Direction", "Both directions look the same; each could have its own color."],
    ],
    keywords: "bipolar pan touch fader middle",
  },
  {
    code: "L07",
    name: "Display text",
    description:
      "Up to three lines of text in the APC64's small display. During a drill it previews what the display should show after the step.",
    adjustments: [
      ["Size", "It fits the drawn display and is very small; it could open enlarged beside it."],
      ["Alignment", "Lines are centered; they could start at the left."],
    ],
    keywords: "oled screen readout lcd",
  },

  {
    code: "S01",
    name: "Step counter",
    description: "The current step and the number of steps, in yellow at the top of the side panel. A single cue counts as step 1 of 1.",
    adjustments: [
      ["Form", "A number; it could be a progress bar or one dot per step."],
      ["Size", "Smaller than the instruction; it could lead the panel."],
    ],
    keywords: "progress step 2/3 drill sequence",
  },
  {
    code: "S02",
    name: "Idle heading",
    description:
      "NEXT CONTROL and a gray IDLE chip at the top of the side panel while nothing is asked of the player. The step counter takes its place as soon as a cue or drill starts.",
    adjustments: [
      ["Contents", "A heading and a chip that both say there is no cue; one could go."],
      ["Last result", "Nothing recalls the last cue; it could name it."],
    ],
    keywords: "target next control chip label empty header",
  },
  {
    code: "S03",
    name: "Manual button",
    description:
      "The book icon that opens and closes the manual viewer. It is yellow with a filled book while the manual is open, and gray otherwise.",
    adjustments: [
      ["Size", "A small icon; it could be larger or carry a label."],
      ["Position", "Beside the quit button; it could move away from it, to avoid wrong clicks."],
    ],
    keywords: "book user guide icon toggle help",
  },
  {
    code: "S04",
    name: "Quit button",
    description: "The ✕ in the top right corner. It closes the whole app, not only the current drill.",
    adjustments: [
      ["Confirmation", "One click quits the app; it could ask first, or only hide the HUD."],
      ["Size", "As small as the manual button; it could be larger."],
    ],
    keywords: "close exit x cross",
  },
  {
    code: "S05",
    name: "Instruction",
    description:
      "The largest text in the side panel: what to do now. It is yellow while a control is highlighted and white otherwise.",
    adjustments: [
      ["Text size", "Sized for reading at the screen; it could be larger for reading from the controller."],
      ["Long text", "Cut off after a few lines; it could scroll instead."],
    ],
    keywords: "headline prompt message title text cue",
  },
  {
    code: "S06",
    name: "Combo chips",
    description:
      "Small orange and yellow labels that spell out a combination, in the same colors and numbers as the badges on the controller. They appear when a step uses more than one control.",
    adjustments: [
      ["Layout", "In one row in pressing order; each control could have its own line."],
      ["Repetition", "It repeats what the controller picture shows; it could be left out."],
    ],
    keywords: "hold shift plus tags pills combination",
  },
  {
    code: "S07",
    name: "Expected result",
    description:
      "A framed box that says what should happen after the step: the light's color, the text on the display, and a short note.",
    adjustments: [
      ["Contents", "The display text and the note always show when a step has them; they could wait until the step is done."],
      ["Position", "Above the step list; it could follow the current step inside the list."],
    ],
    keywords: "outcome led oled expect note check box",
  },
  {
    code: "S08",
    name: "Step list",
    description:
      "All steps of the drill. Finished steps are crossed out with a green check, the current one is bright on a lighter row, and later ones are gray.",
    adjustments: [
      ["Finished steps", "They stay, crossed out; they could collapse into a count."],
      ["Length", "Every step is listed; it could show only the current and next few."],
      ["Density", "Tight rows of small text; they could have more room."],
    ],
    keywords: "sequence checklist progress todo drill",
  },
  {
    code: "S09",
    name: "Finished drill",
    description:
      "The panel after the last step: a cyan DONE counter, the name of the drill, and every step crossed out.",
    adjustments: [
      ["Ending", "It stays until the next cue; it could return to idle by itself."],
      ["Celebration", "Only the counter changes color; the finish could be marked more strongly."],
    ],
    keywords: "done complete end success",
  },
  {
    code: "S10",
    name: "Device strip",
    description:
      "The line near the bottom that names the controller's current view and the number of the last event. Click it to unfold the device state and live events.",
    adjustments: [
      ["Default", "Folded each time the app starts; it could remember its last state."],
      ["Contents", "The view and the last event number; it could also show the chord being played."],
    ],
    keywords: "diagnostics collapsed disclosure fold expand mode",
  },
  {
    code: "S11",
    name: "Device state",
    description:
      "Four small cells that show the view, who controls the lights, the connected ports, and the firmware. Visible when the device strip is unfolded.",
    adjustments: [
      ["Layout", "Two by two; one row per reading would leave room for longer values."],
      ["Cells", "Four readings; the project or tempo could join them."],
    ],
    keywords: "diagnostics telemetry mode proxy ports firmware grid",
  },
  {
    code: "S12",
    name: "State badges",
    description:
      "Small filled labels beside the DEVICE STATE heading: green for the chord being played, cyan for a held Shift, and a yellow CAL during calibration.",
    adjustments: [
      ["Visibility", "Only while the device strip is unfolded; the chord could also show when it is folded."],
      ["Size", "Small, beside the heading; the chord could be large enough to read while playing."],
    ],
    keywords: "chord cmaj7 shift cal calibration tag pill",
  },
  {
    code: "S13",
    name: "Live events",
    description:
      "The latest presses, notes and messages from the controller, newest first. The colored word on the left says where each one came from.",
    adjustments: [
      ["Height", "A fixed box that scrolls; it could fill the free space of the panel."],
      ["Filter", "Every source is mixed together; it could show one at a time."],
    ],
    keywords: "log midi stream history messages diagnostics",
  },
  {
    code: "S14",
    name: "Status line",
    description:
      "The bottom line of the side panel. A dot and a word give the connection: green when the app controls the lights, yellow when it only observes, gray when offline. On the right is the app's processor and memory use.",
    adjustments: [
      ["Usage reading", "Always shown; it could appear only when the app is unusually busy."],
      ["Connection", "A dot and one word; it could name the connected controller."],
    ],
    keywords: "footer connection offline observing daw host cpu ram",
  },

  {
    code: "G01",
    name: "Note calibration",
    description:
      "A guide that asks for two taps or more, starting with the bottom left pad, so that the HUD can show played notes on the right pads. Cyan pads mark where to tap.",
    adjustments: [
      ["Progress", "The tap count is part of the instruction; it could use the step counter above."],
      ["Taps", "One pad is shown at a time; all pads to tap could be numbered at once."],
    ],
    keywords: "calibrate setup tap corner layout notes",
  },
  {
    code: "G02",
    name: "Device Mode guide",
    description:
      "Appears by itself when the APC64 is set to Standalone, where it ignores the app. It shows which buttons switch it to Ableton Live mode, and goes away after the switch.",
    adjustments: [
      ["Steps", "One long instruction with three controls; it could be split into two steps."],
      ["Interruption", "It takes over the HUD by itself; it could be a notice that opens the guide."],
    ],
    keywords: "standalone ableton live warning error global menu switch",
  },

  {
    code: "P01",
    name: "Target ring",
    description:
      "A pulsing ring with a dot in its center, drawn over any app to mark an exact spot, such as a button to click. Clicking any part of the marker hides it.",
    adjustments: [
      ["Pulse", "It grows and shrinks without pause; it could stop after a few seconds."],
      ["Size", "The same for every target; it could be smaller for small ones."],
    ],
    keywords: "circle marker point click screen overlay animation",
    clip: true,
    note: "Over a made-up app",
  },
  {
    code: "P02",
    name: "Target box",
    description:
      "A rounded outline with a faint pulsing fill around an area of the screen. It replaces the ring when the target has a size.",
    adjustments: [
      ["Gap", "The outline hugs the target; it could leave some space around it."],
      ["Surroundings", "The rest of the screen is unchanged; it could be dimmed."],
    ],
    keywords: "rectangle frame marker area region screen overlay",
    note: "Over a made-up app",
  },
  {
    code: "P03",
    name: "Pointer arrow",
    description:
      "The arrow from the label to the target. It picks a direction that stays on the screen and avoids other markers, and gets thinner for small targets.",
    adjustments: [
      ["Line", "Straight; it could be curved."],
      ["Length", "Long enough to keep the label clear of the target; it could be shorter."],
    ],
    keywords: "line shaft head marker screen overlay",
    note: "Over a made-up app",
  },
  {
    code: "P04",
    name: "Pointer label",
    description: "The filled text box at the start of the arrow that says what to do or what is marked.",
    adjustments: [
      ["Filling", "Solid in the marker's color; it could be dark with a colored edge."],
      ["Width", "Long text wraps; the label could stay on one line and grow wider."],
    ],
    keywords: "caption callout tooltip bubble text screen overlay",
    note: "Over a made-up app",
  },
  {
    code: "P05",
    name: "Marker numbers",
    description:
      "A number before each label when several markers are on the screen at once. Each marker can have its own color.",
    adjustments: [
      ["Placement", "The number starts the label; it could sit in a circle at the target."],
      ["When shown", "Only with several markers; a single one could be numbered too."],
    ],
    keywords: "multiple markers order count cyan magenta screen overlay",
    note: "Over a made-up app",
  },

  {
    code: "M01",
    name: "Manual viewer",
    description:
      "A floating window with one page of the controller's user guide. It opens beside the HUD, keeps the shape of the page when resized, and turns pages with the arrow keys.",
    adjustments: [
      ["Pages", "One at a time; it could show two side by side."],
      ["Opening size", "Most of the screen's height; it could open smaller and grow on request."],
    ],
    keywords: "user guide pdf page book help window",
    note: "Example page",
  },
  {
    code: "M02",
    name: "Manual header",
    description:
      "The dark bar above the page: a yellow page number, the reason the page was opened or the guide's title, a reminder of the arrow keys, and a close button.",
    adjustments: [
      ["Page turning", "Arrow keys only, as the hint says; it could have buttons."],
      ["Long captions", "Cut off at the end; they could wrap to a second line."],
    ],
    keywords: "title bar page number caption close arrows",
    note: "Example page",
  },
  {
    code: "M03",
    name: "Page highlight",
    description: "A marked passage on the manual page that shows which words to read.",
    adjustments: [
      ["Marking", "Filled like a highlighter pen, with a thin outline; it could be the outline alone."],
      ["Surroundings", "The rest of the page is unchanged; it could be dimmed."],
    ],
    keywords: "marker yellow box search result passage text",
    note: "Example page",
  },
];
