# Settings review: findings

Rules are cited as `file-§N` of the Ka0s WoW Addon Standard v2.153.1. A repeated label is told apart by its path.

## Coverage now

| | Retail | Forever |
|---|---|---|
| Schema rows | 326 | 326, five of them hidden |
| Elements listed | 30 | 30 |
| Knobs listed | 18 | 18 |
| Gaps worth a setting | 9, in four groups | the same |
| Gaps better kept fixed | 19 | the same |

Nearly all of the look is already on the skin with a companion per color. What is missing sits in three places: the thank toast, the send sound and the callout tooltips.

## Missing (SC)

| Id | Priority | Element | Where | Today | Rule |
|---|---|---|---|---|---|
| SC-1 | P2 | How long the thank toast stays | `modules/AutoThank_Toast.lua:247` | 10 seconds | options-ui-§25 |
| SC-2 | P2 | Thank toast scale. Master scale does not reach it either | `modules/AutoThank_Toast.lua:244` | 1 | options-ui-§25 |
| SC-3 | P2 | A sound when the thank toast shows | `modules/AutoThank_Toast.lua:244` | silent | options-ui-§25 |
| SC-4 | P2 | A way back for a dragged toast. Reset position covers pads and dials only, and the page's Defaults keeps the toast's place | `settings/AutoThank.lua:55`, `settings/Panel.lua:77` | only `/qc reset thank.position` | options-ui-§25, §12 |
| SC-5 | P2 | The shortest buff that is thanked | `core/Constants.lua:30` | 60 seconds | options-ui-§25 |
| SC-6 | P2 | The wait before the same caster and spell is thanked again | `core/Constants.lua:31` | 600 seconds | options-ui-§25 |
| SC-7 | P2 | Which sound a send plays | `modules/Pad.lua:826`, `modules/Dial.lua:675` | the game's whisper sound | options-ui-§25 |
| SC-8 | P2 | The channel that sound follows | `modules/Pad.lua:826`, `modules/Dial.lua:675` | Master | options-ui-§25 |
| SC-9 | P2 | Whether a pad button and a dial slice show their tooltip | `modules/Pad_Render.lua:326`, `modules/Dial_Render.lua:543` | always | options-ui-§25 |
| SC-10 | P3 | The timings, counts and geometry in the draft register | `03_PROPOSAL.md`, *Fixed-by-design draft* | fixed | options-ui-§27 |

The register section itself does not exist yet. The audit of 2026-12-30 lists that as QC-45, and it is not asked again here.

## Misplaced (SL)

The page order, the tab names and every section were settled in the 2026-12-09 rework, and they still hold. No row sits under a heading that does not describe it, and no parent and dependent row are on different tabs without a location, apart from the callout editor's *Cooldown* (SR-6).

| Id | Where | What | Rule |
|---|---|---|---|
| SL-1 | Pad > Header > Size, Pad > Section titles > Size, Dial > Paging > Page row, and the Button (rotating rays) section of both Icons tabs | A section with one row | options-ui-§7 |

## Badly worded (SR)

SR-1 to SR-3 run through several tabs. They are fixed tab by tab.

| Id | What | Rule | Fix |
|---|---|---|---|
| SR-1 | Host rows do not say their default. Composed rows on the same tab do. It covers every host row in the inventory, the *Use the skin's color*, *shadow*, *shine* and *texture* companions included | options-ui-§32, #146 | Add "Default: ..." before the tails |
| SR-2 | A pixel value has no unit in its label | options-ui-§21, §32 | Add (px), or (px, 0 = automatic) |
| SR-3 | A grayed row does not say what it needs | options-ui-§21, §32 | Add "Needs ...", last |

### General > Behavior and Master controls

| Id | Row | What | Fix |
|---|---|---|---|
| SR-4 | Role (`role`) | It is stored per character and does not open with that (options-ui-§30) | Open with "Per character: each character keeps its own." |
| SR-5 | Play a sound on send (`behavior.sounds`) | The tooltip is off the glossary pattern (options-ui-§33) | "Play a sound when a callout is sent." |
| | All nine rows and Preview as | SR-1 | |

### Groups, every tab, and the callout editor

| Id | Row | What | Fix |
|---|---|---|---|
| SR-6 | Cooldown (`callout.cooldown`) | "the Callout cooldown on the General page" is not a location string (options-ui-§21) | "Callout cooldown (seconds) (the General page > Behavior)" |
| | Every row | SR-1 | Rows with no fixed default, such as Name, are left out |

### Pad > General and Groups

| Id | Row | What | Fix |
|---|---|---|---|
| SR-7 | Faded opacity (`pad.look.fadeAlpha`) | It stays live while *Fade* is Never, so moving it does nothing (options-ui-§32). GitHub issue #10 asks for this | `disabledIf`, and "Needs Fade." |
| SR-8 | Faded opacity | It reads out 0.4, not 40% (options-ui-§33) | Percent readout, and "Opacity of the pad while it is faded." |
| | The other rows | SR-1 | |

### Pad > Layout, Header, Section titles and Buttons

| Id | Row | What | Fix |
|---|---|---|---|
| SR-9 | Growth (`pad.layout.growth`) | The glossary name is *Growth direction* (options-ui-§33, #147) | Rename, "Which way new buttons are added." |
| SR-10 | Pad scale (`pad.layout.scale`) | "This pad's size." is not the scale pattern | "Scales this pad.", the default, then the Master scale tail |
| SR-11 | Glow (`pad.button.glowEnabled`) | A checkbox named for the thing alone | *Show glow* |
| SR-12 | Shine tint (`pad.button.shineTint`) | *Tint* is a form the glossary rules out | *Shine color* |
| | Button spacing, Header height, Section title height, Button width, Button height, X offset, Y offset | SR-2 | |
| SR-25 | Use the skin's shine (`pad.button.shineFromSkin`) | It names *Shine look* alone, but the strength, the color and both bloom colors are not read while it is on either (options-ui-§22, §21) | Name all of them |
| | Shine strength (`pad.button.shineStrength`) | No (%) in the label | *Shine strength (%)*, and drop "while Use the skin's shine is off", which the companion says |
| | Grid columns, Glow style, Shine strength, Shine color | SR-3 | Needs Orientation set to Grid, Needs Show glow, Needs a Shine look |

### Pad > Icons and Dial > Icons

| Id | Row | What | Fix |
|---|---|---|---|
| SR-13 | Tint (`pad.icon.tint`, `dial.icon.tint`) | A form the glossary rules out, and its companion reads "Draw tint from the skin." | *Icon color*, "Draw the icon color from the skin." |
| SR-14 | Glow | As SR-11 | *Show glow* |
| SR-15 | Icon opacity | "How opaque the icons are." with a readout of 1, not 100% | "Opacity of the icons.", percent readout |
| SR-16 | The style's own rows | "Pixel border only." and the like, on rows that a style already hides or grays. The two glow offsets say it as a loose sentence | "Needs Show glow." on all, and "Needs Glow style set to ..." on the offsets |
| | Icon size, Icon offset, Glow X offset, Glow Y offset, Line length, Line thickness | SR-2 | |

The *Zoom* slider starts at 0, where skinning-§11 asks for 0.08. The audit's QC-49 covers the same setting and is open, so it is not asked again.

### Dial > General, Groups, and Layout and animation

| Id | Row | What | Fix |
|---|---|---|---|
| SR-17 | Slice gap (`dial.slice.gap`) | *Gap* is a form the glossary rules out | *Slice spacing (px)*, "Gap between the slices, in pixels. 0 draws them touching." |
| | Ring radius, X offset, Y offset | SR-2 | |
| | Every row | SR-1 | |

### Dial > Wheel

| Id | Row | What | Fix |
|---|---|---|---|
| SR-18 | Hub border size (`dial.hub.borderSize`) | *Border size* is a form the glossary rules out | *Hub border thickness (px)* |
| SR-19 | Line width (`dial.hub.lineWidth`) | It is a thickness | *Line thickness (px)* |
| SR-20 | Shine tint (`dial.slice.shineTint`) | As SR-12 | *Shine color* |
| | Hub size, Circle size, Pointer size, Pointer offset | SR-2 | |
| | Shine strength | No (%) | *Shine strength (%)* |
| | Use the skin's shine (`dial.slice.shineFromSkin`) | As SR-25 | Name all of them |
| | Line width, Shine strength, Shine tint, and the pointer's rows | SR-3 | Needs Show pointer, Needs Hub style set to Hollow ring or Target, Needs a Shine look |

### Dial > Paging

| Id | Row | What | Fix |
|---|---|---|---|
| SR-21 | Dot border (0 = none) (`dial.page.dotBorder`) | A thickness with no unit | *Dot border thickness (px, 0 = none)* |
| SR-22 | Indicator background (`dial.page.dotBackColor`), Arrow background (`dial.page.plateColor`) | A color row that does not say color | *Indicator background color*, *Arrow background color* |
| | Distance below labels, Arrow size, Arrow spacing, Dot size, Current page width, Dot spacing, Background padding | SR-2 | |
| | Dot border color, Background padding, Indicator background | SR-3 | |

### Dial > Text

| Id | Row | What | Fix |
|---|---|---|---|
| | Label offset, Tooltip offset | SR-2 | |
| | Label offset and both font blocks | SR-3 | "Needs Show slice labels." and "Needs Show group labels.", through the composer's `needs` |
| | Host rows | SR-1 | |

### Auto-thank

| Id | Row | What | Fix |
|---|---|---|---|
| SR-23 | Thank button sends, Whisper text, and all eleven Filter rows | They stay live while *Enable auto-thank* is off, and *Whisper text* also while only the emote is sent (options-ui-§32) | `disabledIf` and the "Needs ..." tail |
| SR-24 | The nine content boxes | All nine share "Show thank toasts here.", which does not name the place | "Show thank toasts in a dungeon." and so on |
| | Every row | SR-1 | |

## Upstream items

| Id | What | Where |
|---|---|---|
| UP-1 | A color row's tooltip is built by lowercasing its label: "The bloom color a.", "The other pages color.", "The arrow background." The glossary pattern is "The color ... is drawn in." | `libs/LibKa0s/OptionsCompose.lua:751` |
| UP-2 | The skin border companion ends "... leaves them to the pickers and Show border." in a block that has no *Show border* row, as on Pad > Window, Header, Section titles and Buttons | `libs/LibKa0s/OptionsCompose.lua:506` |

## Side findings

- The page Defaults tooltips on Pad, Dial and Auto-thank are not in the glossary's "Restore every ... setting on this profile to its default" form.
- The binding is named *Toggle Comms Pads* (`settings/SlashVerbs.lua:214`). launcher-§6 asks for that form on a key that shows a window, so it is right as it is.
- *Glow color* stays live while the glow is off. options-ui-§17 allows that for a composed pair, so it is no finding.

## Taste notes

- *Lines* and *Sparkles* are counts, and could be called *Line count* and *Sparkle count*.
- *Mute* could be called *Mute toasts from*.
- *M+* is short for a player new to the game. It matches the tag on the pad.

## For another part

None. No row was found that does nothing or that raises an error.

## Carried forward

- The page names Pad and Dial, *Unlock all pads* on the Pad page, *Button style* on Layout, *Tooltip* last on Text and *Ring map* as a tab were ruled earlier (`docs/settings-rework/2026-12-09/`).
- GitHub issues #5, #7, #9 and #12 ask for features, not for a control over something that exists. They stay in the issue tracker.
- From the audit of 2026-12-30, open and not repeated here: QC-45 (the register section), QC-48 (fades), QC-49 (icon zoom).
