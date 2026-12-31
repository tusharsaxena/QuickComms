# Ka0s Quick Comms: debug coverage, fix list (2026-12-31)

6 rows block a release and 7 do not. Nothing is built until the owner rules.

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Situation.lua:refresh` | F2 to F8, F12, F16 | `modules/Situation.lua:135`, `modules/Restrictions.lua:142`, `modules/Library.lua:44`, `modules/Surfaces.lua:621`, `:900`, `:1016`, `:726`, `modules/Dial.lua:152`, `:232`, `:233`, `:448`, `modules/SendEngine.lua:189`, `:430`, `:450`, `:671`, `modules/AutoThank_Toast.lua:156`, `:250`, `modules/Preview.lua:404`, `core/QuickComms.lua:104` | debug-logging-§4, §9 |
| DC-2 | `DEBUG:missing:modules/AutoThank.lua:consider` | F9 | `modules/AutoThank.lua:192`, `:52`, `core/Compat.lua:842`, `modules/AutoThank.lua:325`, `:291` | debug-logging-§8, the core flow, refusals and deferred work |
| DC-3 | `DEBUG:missing:modules/SendEngine.lua:press` | F6 | `modules/SendEngine.lua:697`, `:643`, `:644`, `:650`, `:632`, `:728` | debug-logging-§8, refusals and no-ops |
| DC-4 | `DEBUG:missing:modules/Pad.lua:finishApply` | F4 | `modules/Pad.lua:537`, `settings/SlashVerbs.lua:349`, `:362`, `:373` | debug-logging-§8, a view opening; debug-logging-§14 |
| DC-5 | `DEBUG:missing:modules/SendEngine.lua:Drain` | F5 | `modules/SendEngine.lua:428`, `:430` | debug-logging-§8, errors caught |
| DC-6 | `DEBUG:missing:core/QuickComms.lua:OnProfileDeleted` | F11 | `core/QuickComms.lua:153` | debug-logging-§8, data mutations |

| Row | Before | After, with an example | Fires | Change in the counts | Test |
|---|---|---|---|---|---|
| DC-1 | With logging off, nineteen debug calls still build the text they are about to throw away. A measured session with logging off built 951 such texts. The largest are the list of groups each pad and dial shows, on every rebuild, and one at every start and end of combat | Each call passes its plain values, or asks whether logging is on first. The lines read as they do now | as now | none; texts built with logging off go from 951 to 0 | a suite that plays a session with logging off and fails when an addon debug call builds text |
| DC-2 | When a buff brings no thank-you toast, the log does not say why. A buff that is too short, muted, not a raid buff or from someone thanked a moment ago leaves only `[Thank] caster ...`; one from a group member leaves nothing. Nor does the log say whether auto-thank is listening here, or that a buff could not be read and is held for later | One line for each new buff from another player, with its verdict, in place of the caster line: `[Thank] Sample2-Samplerealm, spell 1459: no toast (10 s, under the minimum)`. One line when listening turns on or off, `[Thank] listening: no (dungeon is not switched on)`, and one when a read is held. Your own, pet and creature buffs write nothing | once for each new buff from another player; on change for the other two | a few more in the session; none in the steady state, where the verdict replaces the caster line | each refusal gives its own reason; a buff of your own writes nothing; 100 updates with no new buff write nothing |
| DC-3 | A press can end in nothing without the log saying why. A button that cannot send logs `press c562 on p1 ->  (disarmed)` with no reason. A locked channel logs `press c561 on p1 -> PARTY` and then stops. A ping with no target logs `c527 sent on p1`. Chat gives a reason for the last two, but a pasted log does not carry chat | The press line gives what stopped it: `[Send] press c562 on p1: nothing to send (solo)`, `[Send] press c561 on p1 -> PARTY: locked (notInGroup)`, `[Send] press c527 on p1 -> ping: no target`. A previewed press says so. Chat stays as it is | once per press, on the line already written | none, or one line for a press with a note | a press on a button that cannot send, a locked one, a ping with no target, the solo line and a previewed one: each names its reason |
| DC-4 | A pad can stay hidden while the log reads `p1 shows g42,g63`. Whether it is on screen depends on Visibility, on the pad showing only when a group is active, on its X and on Show window, and only the last writes a line. The report lists pads closed with their X, but not the Visibility rule in force or whether the pad is on screen | One line when a pad's rule changes: `[Pad] p1 hidden: closed with its X`, `[Pad] p1 shown only in combat`. The report's pad line gains `visibility=` and `shown=` | on change of the pad's rule | about 5 more in the session, none in the steady state; the report stays the same length | each cause gives its own line; a rebuild that leaves the rule alone writes nothing; the report shows both values |
| DC-5 | When an update held for combat fails, the log still says `[Queue] drained 1 (RESTRICTION_CHANGED)`. The error goes to chat only, so a pasted log reads as if the pads were redrawn | `[Queue] surfaces failed: ` and the error, once for each distinct error, and the count reads `drained 1, 1 failed`. Chat stays as it is | only when a held update fails | none unless one fails | a held update that raises twice with the same error writes one line; the entries after it still run |
| DC-6 | Deleting a profile writes nothing, though switching, copying and resetting one each write a line | `[Profile] deleted 'Alt'` | once per deletion | none in the measured session | deleting a profile writes one line with its name |

The missing rows block because a main flow has no line, or can end in nothing with no line that says why. DC-1 blocks as every
unsafe row does. Its texts are strings made at the call: `tostring`, `format`, `gsub` and `concat`.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-7 | `DEBUG:missing:modules/Library.lua:announce` | F10 | `modules/Library.lua:44`, `:184`, `:573`, `:626`, `:677`, `:900` | debug-logging-§8, data mutations; debug-logging-§10, registry changes |
| DC-8 | `DEBUG:missing:modules/Preview.lua:SetTestMode` | F13 | `modules/Preview.lua:60`, `:262`, `modules/Pad.lua:755` | debug-logging-§8, refusals |
| DC-9 | `DEBUG:missing:diagnostics:send` | F3, F6 | `modules/Diagnostics.lua:201`, `modules/Surfaces.lua:158` | debug-logging-§14 |
| DC-10 | `DEBUG:missing:diagnostics:thank` | F9 | `modules/Diagnostics.lua:225` | debug-logging-§14 |
| DC-11 | `DEBUG:missing:settings/CalloutPopup.lua:refresh` | F14 | `settings/CalloutPopup.lua:150`, `:420`, `settings/Editors.lua:181`, `:183`, `settings/Groups.lua:783` | debug-logging-§8, errors caught |
| DC-12 | `DEBUG:noise:modules/Surfaces.lua:finish` | F4, F10 | `modules/Surfaces.lua:900`, `:902`, `:903`, `modules/Library.lua:44` | debug-logging-§9, quiet steady state; debug-logging-§10 |
| DC-13 | `DEBUG:missing:docs/debug.md:not-traced` | F6, F9, F13, F14 | `docs/debug.md:1` | debug-logging-§8, not traced on purpose |

| Row | Before | After, with an example | Fires | Change in the counts | Test |
|---|---|---|---|---|---|
| DC-7 | Creating or deleting a callout, group, pad or dial writes a line that does not say which it was. Deleting a group reads `[Library] group nil` | `[Library] deleted group g563 (0 callouts)`, `[Library] created callout c561 in g42` | once per create or delete | none: each replaces a line | a create, a copy and a delete each write one line with what and which |
| DC-8 | Test mode, Preview as and folding a pad are refused in combat with a chat line only | `[Pad] test mode refused: in combat`, and the same for the other two | once per refusal | 3 more in the session | each refusal writes one line and changes nothing |
| DC-9 | The report lists the buttons that can send (60 of 195 in the measured session) but not the ones on screen that cannot, or why | One line per pad and dial, counted by reason: `p1 cannot send: solo 6, noCallout 1` | only when the report runs | about 2 more in the report | a pad with buttons that cannot send lists each reason with its count |
| DC-10 | The report says nothing about auto-thank | One section, two lines: whether it is listening and why not, the minimum and the interval in force, buffs known, whether a read is held, toasts waiting, and buffs turned down by reason | only when the report runs | 2 more in the report | the section with auto-thank on, off, and waiting for combat to end |
| DC-11 | Four places in the settings pages catch an error and drop it, so a control stays out of date with no trace. A fifth, on the Groups page, prints it in chat only | `[Cfg] callout editor refresh failed: ` and the error | once for each distinct error | none unless one fails | a refresher that raises 100 times writes one line |
| DC-12 | A rebuild that redraws nothing still writes `rebuilt 0 surface(s), kept 2` and what each pad and dial shows. A changed callout or group setting is also logged twice, as `[Set] callout.name = Renamed` and again as `[Library] callout c542 callout.name`. A hundred edits to a callout that is on no pad write 500 lines | What a pad or dial shows is written only when it changes, and so is the count of a rebuild that redrew nothing. `[Library]` stays quiet for a change `[Set]` has already logged | on change | an estimate: about 25 fewer in the session; the 500 become about 200 | an unmoved rebuild writes no line of the addon's; a moved one writes them all |
| DC-13 | Five small flows write nothing, and `docs/debug.md` does not say that this is on purpose | `docs/debug.md` gains `## Not traced on purpose` with the five, each with its reason and the date | never | none | none: documentation |

The five flows of DC-13:

- Chat lines that arrive while no press waits for its echo. The report counts them.
- Aura updates that bring no new buff.
- The callout editor closing, or refusing a Save. The editor shows the reason, and its opening has a `[TIMING]` line.
- The first-run skin picker and notice. Both are on the screen, and a skin that is picked writes `[Set]`.
- `/qc probe clear`, which answers in chat.

## For LibKa0s

No new finding. `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` and `DEBUG:unsafe:LibKa0s/Stepper.lua:log` still reach this
addon (both were hit in the measuring run with logging off: 48 and 127 texts). They and
`DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted` are already asked about by other addons' bundles, so they are not asked again.

## Side findings

None.
