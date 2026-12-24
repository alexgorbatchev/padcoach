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
      ["Size", "The width and height it opens with, and how small it can be made."],
      ["Gap", "The space between the controller picture and the side panel."],
    ],
    keywords: "overlay main window faceplate app floating heads-up display",
  },
  {
    code: "H02",
    name: "APC64 picture",
    description:
      "A drawing of the Akai APC64's top panel with every pad, button, touch strip, display and knob in place. Cues and lights are drawn on top of it.",
    adjustments: [
      ["Contrast", "How strongly the printed labels and outlines stand out from the dark body."],
      ["Scale", "How much of the HUD the controller takes."],
    ],
    keywords: "faceplate akai device controller image hardware surface",
  },
  {
    code: "H03",
    name: "Launchpad picture",
    description:
      "The same view for the Novation Launchpad Pro [MK3]. It replaces the APC64 picture when the Launchpad is the active controller; the HUD shows one controller at a time.",
    adjustments: [
      ["Label size", "How readable the names printed on the buttons are."],
      ["Outline weight", "How strongly pads and buttons are separated from the body."],
    ],
    keywords: "faceplate novation mk3 device controller image hardware surface",
  },
  {
    code: "H04",
    name: "Side panel",
    description:
      "The dark column beside the controller. It says what to do next at the top and shows the state of the controller at the bottom.",
    adjustments: [
      ["Width", "How long instructions can get before they wrap."],
      ["Opacity", "How much of the desktop shows through."],
    ],
    keywords: "sidebar right column instructions panel",
  },
  {
    code: "H05",
    name: "Idle HUD",
    description:
      "What the HUD shows with no cue and no controller connected: a plain controller picture, the IDLE chip, and OFFLINE at the bottom.",
    adjustments: [
      ["Message", "What the side panel says while nothing is asked of the player."],
      ["Presence", "How visible the HUD stays while it has nothing to show."],
    ],
    keywords: "empty offline disconnected waiting nothing start",
  },

  {
    code: "C01",
    name: "Press highlight",
    description:
      "A glowing yellow outline around the control to press, with a yellow arrow badge beside it that points at the control.",
    adjustments: [
      ["Outline", "The thickness, color and glow of the border."],
      ["Arrow badge", "Its size, its distance, and which side of the control it sits on."],
    ],
    keywords: "target next control yellow border pointer arrow cue active",
  },
  {
    code: "C02",
    name: "Hold highlight",
    description:
      "An orange outline with a HOLD badge. It marks a control to keep down, such as Shift, while pressing another.",
    adjustments: [
      ["Color", "How clearly holding differs from pressing."],
      ["Badge", "The size and wording of the label beside the control."],
    ],
    keywords: "shift modifier combo orange keep pressed",
  },
  {
    code: "C03",
    name: "Press order",
    description:
      "Numbers in the badges that give the order when one step uses several controls: here hold 1, then press 2. A step with a single control has no number.",
    adjustments: [
      ["Number size", "How readable the order is from playing distance."],
      ["Badge width", "How much of the neighboring controls the badges cover."],
    ],
    keywords: "sequence numbered combo badge 1 2",
  },
  {
    code: "C04",
    name: "Expected color",
    description:
      "A press highlight filled with the color the control should light up in once it is pressed. Pads are filled strongly, buttons only lightly.",
    adjustments: [
      ["Fill strength", "How close the preview comes to a pad that is already lit."],
      ["Outline", "How well the yellow border separates from the fill color."],
    ],
    keywords: "led preview tint red pad result",
  },
  {
    code: "C05",
    name: "Press check",
    description:
      "A green fill and a check mark that flash for just over a second on the control that was pressed correctly, while the highlight moves to the next step.",
    adjustments: [
      ["Duration", "How long the check stays."],
      ["Fill strength", "How noticeable the confirmation is."],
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
      ["Dim levels", "How dark the weaker light levels get, as on the left of the upper row."],
      ["Button fill", "How strong the color is behind a button's printed label."],
    ],
    keywords: "led pads colors session custom mirror rgb",
  },
  {
    code: "L02",
    name: "Moving lights",
    description:
      "Mirrored lights that follow the controller's own animation: the lower row pulses smoothly, the upper row blinks on and off.",
    adjustments: [
      ["Speed", "The tempo assumed for the animation, 120 beats per minute."],
      ["Pulse depth", "How dark a pulsing light gets at its lowest point."],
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
      ["Color", "How well held pads stand apart from lights and cues."],
      ["Fill strength", "How much of the pad or its label shows through."],
    ],
    keywords: "pressed live notes chord cyan blue pads down",
  },
  {
    code: "L04",
    name: "Active view",
    description: "A green fill on the button of the view the controller is in, such as Session or Note.",
    adjustments: [
      ["Color", "How the current view differs from cues and held controls."],
      ["Fill strength", "How readable the button's label stays."],
    ],
    keywords: "mode session note chord custom current green",
  },
  {
    code: "L05",
    name: "Strip level",
    description:
      "A colored bar inside a touch strip that rises from the bottom to its current value, with the small lights beside the strip lit to the same height.",
    adjustments: [
      ["Bar opacity", "How strong the level looks next to the lights."],
      ["Dot glow", "How bright the small lights beside the strip appear."],
    ],
    keywords: "touch fader slider meter leds bar",
  },
  {
    code: "L06",
    name: "Centered strip level",
    description:
      "The same reading for a strip with its zero in the middle, such as pan. The bar and lights grow up or down from the center.",
    adjustments: [
      ["Center mark", "How clearly the zero position can be seen."],
      ["Bar opacity", "How strong the level looks next to the lights."],
    ],
    keywords: "bipolar pan touch fader middle",
  },
  {
    code: "L07",
    name: "Display text",
    description:
      "Up to three lines of text in the APC64's small display. During a drill it previews what the display should show after the step.",
    adjustments: [
      ["Text size", "How readable the lines are at the size of the picture."],
      ["Text color", "How closely it resembles the real display."],
    ],
    keywords: "oled screen readout lcd",
  },

  {
    code: "S01",
    name: "Step counter",
    description: "The current step and the number of steps, in yellow at the top of the side panel. A single cue counts as step 1 of 1.",
    adjustments: [
      ["Size", "How easily progress is read at a glance."],
      ["Wording", "How the position in the drill is expressed."],
    ],
    keywords: "progress step 2/3 drill sequence",
  },
  {
    code: "S02",
    name: "Idle heading",
    description:
      "NEXT CONTROL and a gray IDLE chip at the top of the side panel while nothing is asked of the player. The step counter takes its place as soon as a cue or drill starts.",
    adjustments: [
      ["Wording", "What the heading and chip say between cues."],
      ["Emphasis", "How much the idle state stands out."],
    ],
    keywords: "target next control chip label empty header",
  },
  {
    code: "S03",
    name: "Manual button",
    description:
      "The book icon that opens and closes the manual viewer. It is yellow with a filled book while the manual is open, and gray otherwise.",
    adjustments: [
      ["Size", "How easy it is to hit."],
      ["Open color", "How clearly it shows that the manual is open."],
    ],
    keywords: "book user guide icon toggle help",
  },
  {
    code: "S04",
    name: "Quit button",
    description: "The ✕ in the top right corner. It closes the whole app, not only the current drill.",
    adjustments: [
      ["Size", "How easy it is to hit, or to avoid."],
      ["Emphasis", "How clearly it says that it quits the app."],
    ],
    keywords: "close exit x cross",
  },
  {
    code: "S05",
    name: "Instruction",
    description:
      "The largest text in the side panel: what to do now. It is yellow while a control is highlighted and white otherwise.",
    adjustments: [
      ["Text size", "How far away it can be read, and how soon it wraps."],
      ["Line limit", "How much text fits before it is cut off."],
    ],
    keywords: "headline prompt message title text cue",
  },
  {
    code: "S06",
    name: "Combo chips",
    description:
      "Small orange and yellow labels that spell out a combination, in the same colors and numbers as the badges on the controller. They appear when a step uses more than one control.",
    adjustments: [
      ["Text size", "How readable the control names are."],
      ["Colors", "How the chips match the hold and press highlights."],
    ],
    keywords: "hold shift plus tags pills combination",
  },
  {
    code: "S07",
    name: "Expected result",
    description:
      "A framed box that says what should happen after the step: the light's color, the text on the display, and a short note.",
    adjustments: [
      ["Text size", "How much the box competes with the instruction."],
      ["Contents", "Which of the color, display text and note are shown."],
    ],
    keywords: "outcome led oled expect note check box",
  },
  {
    code: "S08",
    name: "Step list",
    description:
      "All steps of the drill. Finished steps are crossed out with a green check, the current one is bright on a lighter row, and later ones are gray.",
    adjustments: [
      ["Density", "How many steps fit in the panel."],
      ["Finished steps", "How strongly they are faded or crossed out."],
    ],
    keywords: "sequence checklist progress todo drill",
  },
  {
    code: "S09",
    name: "Finished drill",
    description:
      "The panel after the last step: a cyan DONE counter, the name of the drill, and every step crossed out.",
    adjustments: [
      ["Color", "How different the finished state looks from a running drill."],
      ["Message", "What the player reads at the end."],
    ],
    keywords: "done complete end success",
  },
  {
    code: "S10",
    name: "Device strip",
    description:
      "The line near the bottom that names the controller's current view and the number of the last event. Click it to unfold the device state and live events.",
    adjustments: [
      ["Contents", "What can be read without unfolding it."],
      ["Arrow", "How clearly it looks like something to click."],
    ],
    keywords: "diagnostics collapsed disclosure fold expand mode",
  },
  {
    code: "S11",
    name: "Device state",
    description:
      "Four small cells that show the view, who controls the lights, the connected ports, and the firmware. Visible when the device strip is unfolded.",
    adjustments: [
      ["Text size", "How readable the values are."],
      ["Cells", "Which readings are included and in what order."],
    ],
    keywords: "diagnostics telemetry mode proxy ports firmware grid",
  },
  {
    code: "S12",
    name: "State badges",
    description:
      "Small filled labels beside the DEVICE STATE heading: green for the chord being played, cyan for a held Shift, and a yellow CAL during calibration.",
    adjustments: [
      ["Size", "How easily the chord can be read while playing."],
      ["Colors", "How the badges differ from each other."],
    ],
    keywords: "chord cmaj7 shift cal calibration tag pill",
  },
  {
    code: "S13",
    name: "Live events",
    description:
      "The latest presses, notes and messages from the controller, newest first. The colored word on the left says where each one came from.",
    adjustments: [
      ["Height", "How many events are visible without scrolling."],
      ["Source colors", "How easily the kinds of events are told apart."],
    ],
    keywords: "log midi stream history messages diagnostics",
  },
  {
    code: "S14",
    name: "Status line",
    description:
      "The bottom line of the side panel. A dot and a word give the connection: green when the app controls the lights, yellow when it only observes, gray when offline. On the right is the app's processor and memory use.",
    adjustments: [
      ["Usage reading", "Whether the processor and memory numbers are shown."],
      ["Dot size", "How noticeable the connection state is."],
    ],
    keywords: "footer connection offline observing daw host cpu ram",
  },

  {
    code: "G01",
    name: "Note calibration",
    description:
      "A guide that asks for two taps or more, starting with the bottom left pad, so that the HUD can show played notes on the right pads. Cyan pads mark where to tap.",
    adjustments: [
      ["Wording", "How each tap is described and counted."],
      ["Pad color", "How the pad to tap differs from an ordinary cue."],
    ],
    keywords: "calibrate setup tap corner layout notes",
  },
  {
    code: "G02",
    name: "Device Mode guide",
    description:
      "Appears by itself when the APC64 is set to Standalone, where it ignores the app. It shows which buttons switch it to Ableton Live mode, and goes away after the switch.",
    adjustments: [
      ["Wording", "How long the explanation is. It is the longest instruction in the app."],
      ["Status color", "How strongly STANDALONE is marked as a problem."],
    ],
    keywords: "standalone ableton live warning error global menu switch",
  },

  {
    code: "P01",
    name: "Target ring",
    description:
      "A pulsing ring with a dot in its center, drawn over any app to mark an exact spot, such as a button to click. Clicking any part of the marker hides it.",
    adjustments: [
      ["Size", "How much around the spot is covered."],
      ["Pulse", "How far and how fast the ring grows and shrinks."],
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
      ["Outline", "How thick the border is and how closely it hugs the target."],
      ["Fill strength", "How well the marked content stays readable."],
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
      ["Length", "How far the label sits from the target."],
      ["Thickness", "How strong the shaft and head look."],
    ],
    keywords: "line shaft head marker screen overlay",
    note: "Over a made-up app",
  },
  {
    code: "P04",
    name: "Pointer label",
    description: "The filled text box at the start of the arrow that says what to do or what is marked.",
    adjustments: [
      ["Text size", "How far away it can be read."],
      ["Maximum width", "How soon the text wraps to another line."],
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
      ["Number style", "How the number is set apart from the text."],
      ["Colors", "How easily the markers are told apart."],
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
      ["Opening size", "How much of the screen's height it takes at first."],
      ["Smallest width", "How far it can be shrunk."],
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
      ["Height", "How much room it takes from the page."],
      ["Text size", "How much of a long caption fits."],
    ],
    keywords: "title bar page number caption close arrows",
    note: "Example page",
  },
  {
    code: "M03",
    name: "Page highlight",
    description: "A marked passage on the manual page that shows which words to read.",
    adjustments: [
      ["Color", "How strongly the passage stands out from the page."],
      ["Padding", "How much space is left around the words."],
    ],
    keywords: "marker yellow box search result passage text",
    note: "Example page",
  },
];

export function matches(entry, query, group = "") {
  if (!entry.code.startsWith(group)) return false;
  const { code, name, description, adjustments, keywords = "" } = entry;
  const text = normalize([code, groups[code[0]], name, description, ...adjustments.flat(), keywords].join(" "));
  return normalize(query)
    .split(/\s+/)
    .every((word) => text.includes(word));
}

function normalize(text) {
  return text.toLowerCase().replaceAll(/[#-]/g, " ").trim();
}
