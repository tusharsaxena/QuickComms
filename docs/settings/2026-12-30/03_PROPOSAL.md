# Settings review: proposal

Nothing here changes a stored value, moves a stored path or needs a migration. Every new setting starts at what the addon does today.

## Target panel

Pages, tabs and their order stay as they are. **N** marks a new row, **W** a tab whose words change.

| Page | Tab | Sections after | Change |
|---|---|---|---|
| General | Master controls | one | W, *Preview as* only. The rest is the library's |
| General | Behavior | Sending 7, Pads and dials 5 | N *Sound*, *Sound channel*, *Show callout tooltips*; W |
| General | Window, Skin, Keybindings | as today | none, the library's |
| Groups | General, Callouts, When, What it sends | as today | W |
| Pad | General, Groups | Visibility 3 | W, *Faded opacity* grays |
| Pad | Layout, Header, Section titles, Buttons | as today | W |
| Pad | Window | as today | W, the color companions' default only |
| Pad | Icons | as today | W |
| Dial | General, Groups, Layout and animation | as today | W |
| Dial | Wheel, Paging, Text, Icons | as today | W |
| Dial | Ring map | as today | none |
| Auto-thank | General | three leading rows, then Toast 3 and its reset button | N *Toast duration*, *Toast scale*, *Play a sound*, *Reset toast position*; W |
| Auto-thank | Filter | Where 9, Casters and buffs 4 | N *Minimum buff duration*, *Thanks interval*; W, all rows gray while auto-thank is off |
| Profiles | | as today | none |

The Auto-thank page's three leading rows go under a *Thank button* heading for *Thank button sends* and *Whisper text*, and *Enable auto-thank* leads unheaded as the master switch (options-ui-§7). That follows only if the toast rows are built.

## Decisions

Each line is a question in the attempt file, under the id shown.

### D-1. The thank toast's own settings (SC-1 to SC-4)

`SETTINGS:gap:modules/AutoThank_Toast.lua:toast`. Recommendation: **build**.

| Field | Toast duration | Toast scale | Play a sound | Reset toast position |
|---|---|---|---|---|
| Kind and widget | row, slider | row, slider | row, checkbox | button on the page |
| Label | Toast duration (seconds) | Toast scale | Play a sound | Reset toast position |
| Tooltip | How long the thank toast lasts. The last 2 seconds fade. Default: 10 seconds. Needs Enable auto-thank. | Scales the thank toast. Default: 1. Needs Enable auto-thank. | Play a sound when the thank toast shows. Default: off. Needs Enable auto-thank. | Move the thank toast back to where it started. |
| Default | 10 | 1 | off | none |
| Range | 3 to 60, step 1 | 0.5 to 2, step 0.05 | | |
| Scope | profile | profile | profile | writes `thank.position` |
| Placement | Auto-thank > General > Toast | the same | the same | the same |
| Hot path | no, read when a toast shows | no | no | no |
| Apply | live | live, through the toast's refresh | live | live |
| Stored key | new, `thank.duration` | new, `thank.scale` | new, `thank.sound` | none |
| Test | an untouched profile gives the toast 10; a set of 2 is clamped; the getter reaches the descriptor | the same, with 1 | the descriptor's `sound` reads false by default and true when set | the stored point goes back to false |
| Smoke | Set 5, get buffed, the toast goes after 5 seconds | Set 2, the toast is twice as big and stays put | Turn on, the toast plays a sound | Drag the toast away, press it, it is back |
| Clients | both | both | both | both |
| Follow-ups | the toast's own fade clock reads the same value; the test mode sample must take all three | | | |

The library's toast already takes a duration, a scale and a sound as getters (`libs/LibKa0s/Toast.lua:128`), so no upstream work is needed. Master scale does not reach the toast today and still will not, because joining it would resize the toast for players who changed Master scale.

### D-2. When a buff is worth a thank (SC-5, SC-6)

`SETTINGS:gap:core/Constants.lua:thank-thresholds`. Recommendation: **build**.

| Field | Minimum buff duration | Thanks interval |
|---|---|---|
| Kind and widget | row, slider | row, slider |
| Label | Minimum buff duration (seconds) | Thanks interval (seconds) |
| Tooltip | Buffs shorter than this never show a toast. A low value lets healing spells through. Default: 60 seconds. Needs Enable auto-thank. | How often the same player and buff can show a toast. Default: 600 seconds. Needs Enable auto-thank. |
| Default | 60 | 600 |
| Range | 10 to 1800, step 10 | 0 to 3600, step 30 |
| Scope and placement | profile, Auto-thank > Filter > Casters and buffs | the same |
| Hot path | hot, `UNIT_AURA`. Resolved into an upvalue in `AutoThank.Rewire`, which every write and profile switch already runs. The auto-thank perf scenarios cover it | the same |
| Apply and stored key | live, new `thank.minDuration` | live, new `thank.interval` |
| Test | a 59 second buff is refused and a 60 second one taken by default; the bound moves with the setting | a second offer inside 600 seconds is refused by default |
| Smoke | Set 30, a 30 second buff from a stranger shows a toast | Set 0, the same buff twice shows two toasts |
| Clients and follow-ups | both, none | both, none |

### D-3. The send sound (SC-7, SC-8)

`SETTINGS:gap:modules/Pad.lua:send-sound`. Recommendation: **build**.

| Field | Sound | Sound channel |
|---|---|---|
| Kind and widget | row, the `Ka0sMedia_Sound` picker with the game's whisper sound as its first entry | row, dropdown: Master, Sound effects, Music, Ambience, Dialog |
| Label | Sound | Sound channel |
| Tooltip | The sound played when a callout is sent. Default: Whisper. Needs Play a sound on send. | The game's volume slider the sound follows. Default: Master. Needs Play a sound on send. |
| Default | the game's whisper sound | Master |
| Scope and placement | profile, General > Behavior > Sending | the same |
| Hot path, apply | no, live | no, live |
| Stored key | new, `behavior.sound` | new, `behavior.soundChannel` |
| Test | the default still calls `PlaySound` with the whisper sound on Master, from the pad and from the dial | the channel reaches the call |
| Smoke | Pick another sound, send a callout, hear it | Pick Music, mute music, send, hear nothing |
| Clients and follow-ups | both; the pad's and the dial's two copies of the call become one | both, none |

### D-4. Callout tooltips (SC-9)

`SETTINGS:gap:modules/Pad_Render.lua:callout-tooltips`. Recommendation: **build**, as one row for pads and dials.

| Field | Show callout tooltips |
|---|---|
| Kind and widget | row, checkbox |
| Tooltip | Show what a pad button or a dial slice sends while the mouse is over it. While it is off, an icon only button never shows its callout's name or why it is locked. Default: on. |
| Default | on |
| Scope and placement | profile, General > Behavior > Pads and dials |
| Hot path | hot, a tooltip fill. One flag, read once per pointer enter from a cached field that the row's change and a profile switch refresh |
| Apply and stored key | live, new `behavior.calloutTooltips` |
| Test | on by default, both tooltips show; off, neither shows and the header tooltip still does |
| Smoke | Turn it off, point at a button and a slice, no tooltip; the hub label still names the slice |
| Clients and follow-ups | both, none |

### D-5. What stays fixed (SC-10)

`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. Recommendation: **fixed**, with the rows drafted below. QC-45 asks for the section itself, and this fills it. If QC-45 is refused, this waits.

### D-6. One-row sections (SL-1)

`SETTINGS:move:Pad/Header`. Recommendation: **keep**. The heading rule is a SHOULD. A merge would put a size under a heading named for a font, a color or arrows, and both Icons tabs need the heading that names the picked style.

### D-7 to D-16. Words and grayed rows, by tab

Each one is a wording change, with the grayed rows named. Recommendation for all: **fix**.

| Decision | Id | Findings |
|---|---|---|
| D-7 | `SETTINGS:words:General/Behavior` | SR-1, SR-4, SR-5 |
| D-8 | `SETTINGS:words:Groups/General` | SR-1, SR-6, on every Groups tab and in the callout editor |
| D-9 | `SETTINGS:words:Pad/General` | SR-1, SR-7, SR-8 |
| D-10 | `SETTINGS:words:Pad/Layout` | SR-1, SR-2, SR-3, SR-9 to SR-12, SR-25, on Layout, Window, Header, Section titles and Buttons |
| D-11 | `SETTINGS:words:Pad/Icons` | SR-1, SR-2, SR-13 to SR-16, on both Icons tabs, which share one row file |
| D-12 | `SETTINGS:words:Dial/Layout and animation` | SR-1, SR-2, SR-17, with Dial > General and Groups |
| D-13 | `SETTINGS:words:Dial/Wheel` | SR-1 to SR-3, SR-18 to SR-20, SR-25 |
| D-14 | `SETTINGS:words:Dial/Paging` | SR-1 to SR-3, SR-21, SR-22 |
| D-15 | `SETTINGS:words:Dial/Text` | SR-1 to SR-3 |
| D-16 | `SETTINGS:words:Auto-thank/General` | SR-1, SR-23, SR-24, on both tabs |

A host row can get its default sentence the way a composed one does, by carrying `defaultAfter` (`libs/LibKa0s/OptionsDefaultLine.lua:10`). Then the sentence follows the row's default and cannot go stale.

### D-17. Library words (UP-1, UP-2)

`SETTINGS:words:LibKa0s/composed rows`. Recommendation: **yes**, report both on LibKa0s. No file in this repo changes.

## Standards check

| Rule | Result after the change |
|---|---|
| options-ui-§3, §15, #68 | General opens with Master controls and the canonical set, and *Preview as* stays the one extra |
| options-ui-§20, #98 | Keybindings is last |
| options-ui-§13, #69 | Eight tabs at most on Pad and Dial, no tab added, no tab under two lines |
| options-ui-§7, #71 | One-row sections are kept if D-6 is kept. *Enable auto-thank* leads unheaded as a master switch |
| options-ui-§21, §22 | Every number has a unit, every grayed row says what it needs, the style sections stay hidden |
| options-ui-§17, #75 | Every swatch keeps its class color companion, the reorder lists are untouched |
| options-ui-§34 | 6 sections and 11 rows at most, as today |
| options-ui-§35 | The longest new label is *Section title height (px, 0 = automatic)*, at 40 characters |
| skinning-§3, preview-mode, launcher-§6 | Untouched |
| savedvariables-§1 | New keys only, no schema step |

No change deviates from the standard.

## Trade-offs

- **One tooltip switch, not one per pad and dial.** A player who finds the tooltips in the way finds them so everywhere. A row per pad would also take the Buttons tab past six sections.
- **Toast scale apart from Master scale.** See D-1.
- **A new Defaults reach.** Auto-thank's Defaults button will also restore the new toast and filter rows. The toast's place stays exempt, as its tooltip says, and gets a button of its own.
- **No Advanced tab.** The timings a player could want are in D-1 and D-2, and the rest have a reason to stay fixed.
- **Test churn.** `tests/schema_pins.lua` pins every row's words and place, so each wording commit moves it.

## Mockups

```
Auto-thank > General
[x] Enable auto-thank
-- Thank button ------------------------------------
Thank button sends [Emote]      Whisper text [...]
-- Toast -------------------------------------------
Toast duration (seconds) [10] N Toast scale [1]     N
[ ] Play a sound              N [Reset toast position] N

Auto-thank > Filter > Casters and buffs
Mute [No one]                   [ ] Raid buffs only
Minimum buff duration (seconds) [60] N   Thanks interval (seconds) [600] N

General > Behavior > Sending
When you are solo [Do nothing]  Spam guard (seconds) [1]
Callout cooldown (seconds) [0]  [ ] Play a sound on send
Sound [Whisper]               N Sound channel [Master] N
[x] Note dropped callouts in chat

General > Behavior > Pads and dials
[ ] Put instance-specific groups first   [x] Show the LOCKDOWN tag
[x] Explain why groups show (tooltips)   [x] Show callout tooltips N
Role [Automatic]
```

Toast scale at 0.5, 1 and 2: the icon is 16, 32 and 64 px on screen, and the toast grows about its saved anchor.

## Fixed-by-design draft

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Padlock on a pad button and a dial slice | `modules/Pad_Render.lua:377`, `modules/Dial_Render.lua:575` | 12 px and 14 px | A bigger mark covers the label or the icon it sits on | A player cannot make out the padlock | pending |
| Label insets on a pad button | `modules/Pad_Render.lua:404` | 4 px, 14 beside a padlock | Spacing that keeps the label off the padlock | The padlock's size becomes a setting | pending |
| Sent, dropped and guarded flash | `modules/Pad.lua:57`, `modules/Dial.lua:48`, `modules/Pad_Render.lua:98` | 0.4 seconds at 45% | A longer flash runs into the next press, which the spam guard allows after 0.6 seconds | A player asks for a longer or stronger flash | pending |
| Drop mark kept on a dial slice | `modules/Dial.lua:49` | 5 seconds | The dial closes on a send, so the mark has to outlast opening it again | A dial can stay open after a send | pending |
| After sending glow | `modules/Glow.lua:55` | 1.5 seconds | It marks one send, and a longer one would still run when the next callout goes out | A player asks for a longer glow | pending |
| Wait before a callout counts as dropped | `modules/SendEngine_Guard.lua:20` | 1.5 seconds | The measured round trip is 0.5 to 0.75 seconds, and a shorter wait reports false drops | False or late drop notes are reported | pending |
| Tags on the hub | `modules/Dial_Render.lua:159` | 10 points | The hub can be 24 px wide, and a bigger tag does not fit | The tags move off the hub | pending |
| Hub strength at rest and pointed at | `modules/Dial_Render.lua:157` | 80% and 100% | The step between them shows that the hub can be clicked, and equal values would remove it | The hub gets another sign that it can be clicked | pending |
| Toast icon, inset and button size | `modules/AutoThank_Toast.lua:36` | 32 px, 12 px, 64 by 22 px | Inner layout that has to add up. Toast scale sizes the whole | The toast gains a second line or button | pending |
| Toast fade at the end | `core/Constants.lua:37` | last 2 seconds | It has to stay shorter than the shortest toast duration | The library's toast gains a fade | pending |
| Gap between two toasts | `core/Constants.lua:32` | 1.5 seconds | It spreads a raid's worth of buffs out | A player reports late toasts | pending |
| Toasts on screen, waiting and after combat | `core/Constants.lua:33` | 3, 5 and 10 | More would cover the pad and thank for buffs long past | A player reports missing toasts | pending |
| Situation updates merged | `modules/Situation.lua:17` | 0.1 seconds | It joins events the client sends together, and has no player meaning | Pads are seen to lag a zone change | pending |
| Lockdown read again after it lifts | `modules/Situation.lua:181` | 1 second | The client clears its flag late | The client clears the flag on time | pending |
| Skin picker shown after login | `core/SkinSetup.lua:458` | 2 seconds | It waits for the login burst, once per profile | The picker is seen behind a login window | pending |
| Slices per ring | `modules/Dial_Layout.lua:53` | 12, or 8 with inner rings | The slice art is drawn for 1 to 12, and a ring that opens others has eight places | The art gains more slices | pending |
| Number keys that pick a slice | `modules/Dial_Layout.lua:51` | 1 to 8 | They match the eight places of a ring that opens others | A player asks for keys 9 to 12 | pending |
| Preview window size | `modules/PreviewWindow.lua:55` | 362 px wide | One list and one button, laid out as a unit | The window gains a second row | pending |
| Callout editor size | `settings/CalloutPopup.lua:85` | 560 px wide, as tall as its rows | A form laid out as a unit, over the settings window | The editor gains a second column | pending |

Upstream and issue-tracked items are not in the draft: the four dials with a key are GitHub issue #9.

## Upstream items

| Id | Needs | Proposed words |
|---|---|---|
| UP-1 | `O.ColorPair` builds the glossary's sentence, or takes the object's name | "The color the bloom is drawn in." |
| UP-2 | `O.BorderGroup` leaves *Show border* out of the companion's tooltip when `spec.show` is not set | "A skin with no border style of its own leaves them to the pickers." |
