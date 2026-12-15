# Test and sim mode re-look, 2026-12-14: fix list

This is Phase 2a, the proposal. Nothing here has been executed. Matrix rows refer to `02_COVERAGE.md`.

## Coverage now

The 2026-12-13 batch added five features, and it did not extend test mode or the previews for any of them.

- **Test mode's 40 placeholders end before the two new sets.** The seed walk fills them before it reaches Raid
  marks or Pings, so `/qc test` never draws the new untinted marker-art face, the Clear mark eraser or a ping
  glyph.
- **No test-mode or preview click can show the cooldown sweep.** A disarmed button has no sweep, and its click
  returns at the echo before the cooldown runs.
- **A preview repeats one wording.** It echoes the slot's one baked wording on every click, so the random pick
  per press, which is the feature, is visible only by sending live.
- **The pad's minimize works under test mode, and nothing pins it.** It keeps the handle's `TEST MODE` label
  while folded, but no case and no smoke row checks that.
- **The macro, Clear mark and the ping echoes are fine.** They are previewed through the existing echo path and
  pinned by cases.

Out of 33 focus rows (the same on Retail and on Forever):

- 18 are covered by T or P;
- 13 are covered by K only;
- 0 are `—` at the best mark;
- 2 are `n/a`.

Inside those counts sit three gap families: 5 test-mode face gaps, 6 states that only K reaches and a preview
could draw, and 1 row drawn but unpinned. There are no P1 findings: no marker is missing, nothing is sent, no
SavedVariables is written by a mode, no fidelity break and no currency error. The baseline is green on both
clients: 2260 passed, 0 failed, 1 skipped, and luacheck 0/0.

## The fix list

| ID | Pri | Gap | Cells | Fix kind | Files | Characterization test (red under) | Smoke | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P2 | **Test mode never draws the Raid marks or Pings faces.** `testSamples` (`modules/Surfaces.lua:267`) fills the 40 placeholders in seed order, and the two library sets come last (`defaults/BuiltIns_Marks.lua`, `defaults/BuiltIns_Pings.lua`). So the new untinted marker-art face kind (`defaults/BuiltIns.lua:40`), the eraser and the ping glyphs are never placed. This is preview-mode, *Kept current*, Coverage. | R1, R2, R3, P1, R6 (T) | data | `modules/Surfaces.lua` (`testSlots` for group 4), `tests/test_surfaces.lua` | `test_surfaces`, "[TS-1] Test group 4 wears the Raid marks then the Pings faces, pad and dial". Group 4's first nine slots carry Star…Skull's `UI-RaidTargetingIcon_N` icon with a nil `iconColor`, then Clear mark. The next four carry the ping glyphs with their colors. The last three continue the seed walk, so there are still 40 placeholders. Red under: today's walk, whose group 4 holds battleground and Solo names. | PAD-34 (new): Retail, then Forever. `/qc test` → Test group 4 on the pad shows the eight marker icons in their own colors, the white eraser and the four ping glyphs. Dial 1's Test group 4 ring pages and shows the same faces. A click echoes `<name> (test-mode placeholder: nothing sent)`. | Retail, Forever |
| TS-2 | P2 | **The cooldown sweep cannot be previewed.** A player who sets *Callout cooldown* or a callout's own *Cooldown* has to send live to see the square sweep, the round wedge sweep, the shared sweep and the hold. The cause: a disarmed button has no sweep (`modules/SendEngine.lua:199-212`, `modules/Cooldown.lua:136`), and `press()` returns at the echo before `cooling()` (`modules/SendEngine.lua:674-680`). This is preview-mode, *Kept current*, Coverage: a configurable look nothing draws. | C1, C2, C3, C4, C5 (T, P) | state | `modules/Cooldown.lua` (a preview half: `CD.PreviewStarted(key, seconds, buttons)` over a session-only `State.previewCooldowns`, never `State.calloutCooldowns`), `modules/SendEngine.lua` (the echo branch: a click inside a preview cooldown prints one held line and plays no flash; otherwise it echoes, flashes and starts the preview sweep), `modules/Preview.lua` (clear the preview stamps at every end of test mode and the previews), `locales/enUS.lua` (one string), `tests/test_cooldown.lua` | `test_cooldown`, "[TS-2] a previewed click sweeps every previewed button of that callout for its own cooldown, holds a second click with one line, and stamps no live cooldown". It asserts the sweep is shown on the pad button and the round one on the wedge, `State.calloutCooldowns` stays nil, no attribute is written, and the second click prints the held line. A second case covers a test placeholder with *Callout cooldown* 5, which sweeps for 5 s; at 0 there is no sweep. Red under: the echo branch returning before any sweep. | SEND-11 (new): Retail, then Forever. Set *Callout cooldown* to 5, `/qc test`, click a placeholder → a square sweep for about 5 s and nothing sent. Click again inside it → one line, `would send nothing: still cooling down`. `/qc preview world` with a callout on *10 s* that is on both pad and dial → both sweep, the wedge round. Ending the preview clears every preview sweep, and a live press right after is not held. | Retail, Forever |
| TS-3 | P2 | **A preview never shows the random pick.** `S.MarkPreview` (`modules/Surfaces.lua:348`) fixes the echo to the slot's one baked wording, so each click of a previewed multi-wording callout prints the same line. The live press re-picks every time (`slot.rebake`). The feature a player wants to check is invisible without sending. | V3 (P) | state | `modules/Surfaces.lua` (`MarkPreview` gives a slot with two or more wordings an echo builder), `modules/SendEngine.lua` (the echo branch calls it), `modules/Variants.lua` (a preview pick that never repeats its own last, kept apart from the live `last` so a preview never steers a live pick), `tests/test_variants.lua` | `test_variants`, "[TS-3] each previewed click echoes a fresh wording, never the last one, and leaves the live pick alone". It stubs `math.random`, then three clicks give three echoes with no two in a row equal, and `V.Choose` for the live id still avoids the live last pick. Red under: the echo fixed at `MarkPreview`. The existing `:176` case keeps passing, because its first echo is still the baked wording. | EDIT-41 (new): Retail, then Forever. With EDIT-39's `GG`, `/qc preview world` and click the button about six times → chat prints a mix of the three wordings, never the same twice in a row, and nothing is said. End the preview and press live → still never twice in a row. | Retail, Forever |
| TS-4 | P3 | **A folded pad under test mode or a preview is unpinned.** By code (`modules/Pad.lua:447-499`), the handle keeps `<name>  TEST MODE` / `PREVIEW` while folded, no placeholder shows, and test mode writes no `pad.collapsed`. No case or smoke row checks it. This relates to preview-mode, *Where the strip sits*, "A minimized window keeps a marker". | F3 | suite-only and smoke | `tests/test_pad_fold.lua` | `test_pad_fold`, "[TS-4] a folded pad keeps the TEST MODE handle label in test mode and PREVIEW under Preview as, shows no placeholder, and test mode writes no pad.collapsed". Red under: a label that drops its mark when folded, or a `SetTestMode` that writes the fold. This pins existing behavior: it is a characterization case and passes on arrival. The red-under is checked by a planted break and recorded in the plan. | PAD-35 (new): Retail, then Forever. Fold a pad, `/qc test` → the pad stays folded, its handle reads `<name>  TEST MODE`, no buttons. Expand → the four test groups. `/qc test` off, `/reload` → the fold is what you left. Repeat with `/qc preview world` → `PREVIEW`. | Retail, Forever |
| TS-5 | P3 | **No doc names what test mode and the previews show of the batch.** `docs/testing.md`, *Test mode, previews and no simulator*, predates the batch. The README's Usage and `docs/scope.md` say nothing about the preview sweep or the re-pick. The smoke index row still reads `EDIT-1..38` while EDIT-39 and EDIT-40 exist. | V3, C1-C5, R1-R3, P1, F3 (doc); the event table in 02 | doc and smoke index | `docs/testing.md` (one paragraph: group 4's faces, the preview sweep, the re-pick, the fold under test mode, and why the batch's press features have no scenario), `docs/scope.md` and the README's Usage (one line each where test mode and Preview as are described), `docs/smoke-tests.md` (the index rows `EDIT-1..41`, `PAD-1..35`, `SEND-1..11`, and the owed list) | none (doc) | none | Both |

## Owner approval

The owner's instruction in this conversation: **"add test mode/sim mode data for all the new features you
added - e.g. in AbsorbTracker, add sim mode data for the new heal absorbs"**. The run lead applied it as follows.
Every P1 row is approved (there are none). Every P2 or P3 row that closes a gap on a 2026-12-13 batch feature is
approved. Rows about older features are Deferred for the owner to choose later.

| ID | Decision | Why |
|---|---|---|
| TS-1 | **APPROVED** | Raid marks and Pings (QC-23, QC-24, QC-23b): test-mode data |
| TS-2 | **APPROVED** | The callout cooldown (QC-3): a state its preview can show |
| TS-3 | **APPROVED** | Callout wordings (QC-1): a state its preview can show |
| TS-4 | **APPROVED** | The pad's minimize (MIN-QC): a characterization case and a smoke row |
| TS-5 | **APPROVED** | Doc lines and the smoke index for the batch features |
| D1 (carried) | **DEFERRED** | The simulator. An older decision (2026-12-09), not a batch feature. |
| 2026-12-09 rows 11 and 13 | **DEFERRED** | The empty pad and a long callout label. Older features. |

## Claude's calls (the open decisions, decided)

- **TS-1, where the faces go.**
  - Test group 4, the 16-slot overflow group, wears Raid marks (nine) and then Pings (four) first, then three
    more names from the seed walk.
  - Groups 1 to 3 keep their names, so `test_surfaces:147` and the TS-5 client filter of 2026-12-09 keep
    passing, and the 40 count stays.
  - The two sets are taken by id (`bi.marks`, `bi.pings`), not through the name dedupe: Pings' *Attack* shares a
    name with battleground callouts.
  - Group 4 is chosen because it already overflows a horizontal pad and pages a 12-slice ring, so the new faces
    show on both pad and dial with no new group.
- **TS-1, no state word.** A `/qc test marks` would duplicate what group 4 now draws by default. The 2026-12-09
  stance holds: no state words.
- **TS-2, what length a sweep plays.**
  - A previewed slot plays its own `slot.cooldown`.
  - A test placeholder plays the profile's `behavior.calloutCooldown`. At 0 it plays nothing, exactly as live, so
    test mode never shows a cooldown the player has not set (the same rule as 2026-12-09's After sending glow).
  - No demo length is invented.
- **TS-2, a held preview click prints one line.** Live prints nothing while cooling. A preview's echo is its only
  voice, though, and a silent click reads as broken. The line is `would send nothing: still cooling down`,
  through `L`.
- **TS-2, never the live stamps.** Preview stamps live in `State.previewCooldowns`, session-only, keyed like the
  live ones (the callout id, or the placeholder's `test.G.N` id).
  - They are cleared on every end of test mode and the previews: its switch, combat, the stand-down, and
    Preview as starting.
  - A live press right after a preview is never held.
  - No secure attribute is written (events-frames-taint-§11).
- **TS-3, a preview pick memory of its own.** The re-pick runs `V.Pick` against the preview's own last pick per
  callout, so previewing never changes which wording the next live press avoids. The tooltip keeps the plan's
  baked wording, because the plan is not rebuilt per click.
- **TS-4 is a characterization case, not a fix.** The behavior already meets the rule. The case is checked for
  falsifiability by a planted break during execution, not by a red-before run.
- **No simulator.** It stays Deferred (D1). The batch's press features either act on a real target (marks,
  pings, macro), which a simulator must not do, or are insecure paint that a preview click shows (TS-2, TS-3).
- **Smoke IDs:** PAD-34, PAD-35, SEND-11 and EDIT-41, in each family's next free number. Each row's Result is
  blank.

## Trade-offs, and the choice made

- **One data set or many states.** There is one data set (group 4's faces) and no state word. The cooldown and
  the re-pick are click-driven states on the existing placeholders and previews, not held states.
- **Overflow without noise.** Group 4 is 16 slots, as before. Thirteen of them are now marker art and glyphs, the
  same size as any face. The data is tuned to the default button width (100) and ring radius (120).
- **Determinism.**
  - TS-1 is deterministic: fixed ids and the seed order.
  - TS-2 is time-based (a sweep), but its length is the setting's.
  - TS-3 is random by design, because the feature is a random pick. Its case stubs `math.random`, and its smoke
    row asks for "never the same twice", not a fixed sequence.
- **A scenario or a suite case.** There is no scenario (no simulator). TS-2 and TS-3 are preview clicks, the
  cheapest player-visible route. TS-4 is a case plus a smoke row.
- **Per-client.** Every row applies to both clients. On Forever, TS-1's group 4 wears the same marks and pings,
  because Forever seeds both sets.
- **Test churn.**
  - TS-1 changes no existing assertion. `test_surfaces:147` counts 40 and checks icons and ids, and the TS-5
    filter checks seeded names. Any case that pins group 4's names would move, and none does today.
  - TS-2 adds two cases. TS-3 adds one. TS-4 adds one.
  - About four new cases in all, so `docs/test-cases.md` and the README badge are regenerated.

## Side findings (reported, left alone)

- **`slot.wordings` is written and never read.** `S.Slot` sets it (`modules/Surfaces.lua:154`) and no renderer
  reads it. It is not test data, so it is not this command's fidelity break. A tooltip line such as "1 of 3
  wordings" could use it, or the field could go. It is a code-review item.
- **The smoke index row `EDIT-1..38` is stale** (EDIT-39 and EDIT-40 exist). TS-5 fixes it, because the stale
  rows are the QC-1 rows.

## Upstream items

None for LibKa0s. The sweep is the client's `CooldownFrameTemplate`, the strip and handle are unchanged, and
`Sim.SampleYou` already serves `{me}`.

## Deferred carry-overs

- **D1, the simulator** (2026-12-09). It stays Deferred. The batch adds no reason to revisit it: its event-driven
  features are presses that a simulator may not make.
- **2026-12-09 row 11, the empty pad, and row 13, a long callout label.** Both are K only, and both are older
  features. They stay Deferred for the owner.
