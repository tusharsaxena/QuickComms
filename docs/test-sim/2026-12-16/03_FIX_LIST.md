# Test and sim mode re-look, 2026-12-16: fix list

This is Phase 2a, the proposal. Nothing here has been executed. Matrix rows refer to `02_COVERAGE.md`.

## Coverage now

The release since `2.0.0-release` adds four things after the 2026-12-14 re-look:

- world markers and their set (R8-QC1);
- three library-only sets of shipped macros (R8-QC2);
- shipped wordings and the library-only Social set (R8-QC3);
- the window and display fade (FF-2).

Test mode and the previews already draw every new state a mode can draw:

- **Test mode:** the World markers' broom is in Test group 4 (the R8-QC1 commit added it).
- **Preview as, on a fresh profile:** the World markers set, Pull in 10's macro, and the shipped wordings' fresh
  pick on each click.
- **The library-only sets:** previewed once the player places them.
- **The fade:** both modes start it on a hidden pad.

What is missing is depth. Eight drawn rows have no case on the mode's path and no smoke row run in that mode:
W2, W4, W5, S2, S3, O1, D1 and D2. Two signed-off smoke rows read wrongly:

- **PAD-34** still expects "three more callout names" after the pings, where the broom now sits.
- **WM-6** asks for a Preview as **Party** entry, and `P.Presets` has none.

Out of 25 focus rows, the same on Retail and on Forever:

| Best mark | Rows |
|---|---|
| T or P | 17 |
| K only | 2 |
| `—` | 0 |
| `n/a` | 6 |

There is no P1 and no P2. No marker is missing, nothing is sent or written by a mode, and there is no currency
error. The only fidelity breaks are the two smoke rows above. The baseline is green on both clients: 2303
passed, 0 failed, 1 skipped, and luacheck 0/0.

## The fix list

| ID | Pri | Gap | Cells | Fix kind | Files | Characterization test (red under) | Smoke | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | **The World markers' broom in test mode is drawn but unpinned, and PAD-34 reads it wrongly.** `testFaces` (`modules/Surfaces.lua:295-318`) wears the World markers set after Pings and skips the eight faces the Raid marks already wear, so slot 14 is Clear all's broom. `test_surfaces:206` checks slots 14 to 16 only for a name. PAD-34 still expects "three more callout names". This is a fidelity break in a smoke row (preview-mode, *Kept current*, Fidelity). | W2 | suite-only and smoke | `tests/test_surfaces.lua`, `docs/smoke-tests.md` (PAD-34) | `test_surfaces`, "[TS-1] Test group 4's fourteenth face is the World markers' Clear all broom, and no marker art is worn twice", pad and dial. Slot 14's name is `L["Clear all"]`, its icon is `NS.Icon("ph:broom")` in white, it sends nothing, and the icons of slots 1 to 14 are all distinct. Red under: `bi.wmarks` dropped from `FACE_SETS` (slot 14 becomes a seed-walk name), or the `worn` dedupe removed (slots 14 to 16 repeat the Yellow star, Orange circle and Purple diamond art, and the broom never fits). It passes on arrival, so the red-under is shown by planted breaks, recorded in the plan. | **PAD-34** rewritten: "then the World markers' white broom (Clear all), then two more callout names". The steps and the expectation change, so its Result is cleared and it is owed again. Retail, then Forever. | Retail, Forever |
| TS-2 | P3 | **World markers through a previewed button.** `test_world_markers:203` asserts the marker echo with `SlotEcho` on a hand-made slot. No case clicks a previewed World markers button. Clear all's echo is asserted nowhere, and neither is the `noWorldMarker` line, which is what a Forever preview prints if WM-F1 finds no world markers there. WM-6 runs on Retail only, through a Party preset that does not exist. | W3, W4, W5 | suite-only and smoke | `tests/test_world_markers.lua`, `docs/smoke-tests.md` (WM-6, WM-7) | `test_world_markers`, "[TS-2] a fresh profile's previewed World markers buttons echo their marker or Clear all, and the not-on-this-client line where the client has none". `SetPreviewAs("world")` on a fresh profile. The previewed Yellow star prints `would place the Yellow star world marker {rt1} where you click`, and Clear all prints `would clear every world marker`. Neither button carries a `macrotext`. Then `worldMarkersEnabled = false` and a rebuild: both print `(nothing sent: World markers are not on this client.)`. Red under: the world-marker branch of `actionEcho` dropped (Clear all would then print `would clear the mark on your target`), or `noWorldMarker` dropped from `REASON_TEXT`. | **WM-6** fixed: the preset is **Solo**, since World markers has an empty When. Its steps change, so its Result is cleared. **WM-7** (new): Forever, then Retail. Preview as Solo, click Yellow star and Clear all: either the WM-6 lines, or `(nothing sent: World markers are not on this client.)` on both, matching WM-F1's answer. Nothing is placed. `/qc test`: group 4 shows the broom at slot 14. Results blank. | Retail, Forever |
| TS-3 | P3 | **The shipped wordings in a preview are unpinned.** The 2026-12-14 TS-3 re-pick now shows on a fresh profile's In Group and Solo callouts (`S.MarkPreview`, `modules/Surfaces.lua:397`). Its only case uses a player-written callout, and its only smoke row (EDIT-41) a player's `GG`. SW-2 is live presses. | O1 | suite-only and smoke | `tests/test_round8_sets.lua`, `docs/smoke-tests.md` (SW-5) | `test_round8_sets`, "[TS-3] a fresh profile's previewed Thanks and Hello echo their shipped wordings, a fresh one on each click, never twice running". `math.random` is stubbed (rawset, restored). Under `SetPreviewAs("world")`, Solo's Thanks has `wordings >= 2`. Six clicks echo only wordings from its shipped list, never the same twice in a row. The same holds for In Group's Hello under the first dungeon preset. Red under: seeding that drops `variants` (`modules/Library.lua:848` without `Variants.Copy`), so the slot has one wording and every click repeats it. | **SW-5** (new): Retail, then Forever. On a fresh profile, Preview as Solo, click Thanks six times: chat prints a mix of its wordings, never the same twice running, and nothing is said. Then Preview as the first M+ (Retail) or Dungeon (Forever) entry and click Hello: the same. Results blank. | Retail, Forever |
| TS-4 | P3 | **The shipped macros in a preview are unpinned.** Raid's Pull in 10 (`/countdown 10`) is on a fresh profile's surfaces, and the three library-only sets are previewed once placed. Each echoes its line with the tokens mocked, then `would run your macro:` and its lines. No case previews a shipped macro or Focus and assist's `{target}`, `{focus}` and `{skull}` line, and no smoke row reads the echo. | S2, S3 | suite-only and smoke | `tests/test_round8_sets.lua`, `docs/smoke-tests.md` (MS-6) | `test_round8_sets`, "[TS-4] every shipped macro callout previews its line with the tokens mocked, then would run your macro: and its lines, and runs nothing". For each `BI.callouts` entry with a `macro`, seeded on a fresh profile, `SlotEcho` under the first raid preset gives this. The last entries are `would run your macro:` and then `"  " .. line` for each line. No `{word}` token is left in the line's echo. Focus target reads `Focusing <target>`. Mark focus skull carries `<focus>`. Red under: `focus` dropped from `P.MOCK` (a literal `{focus}` survives), or the macro entries dropped from `SlotEcho`. | **MS-6** (new): Retail, then Forever. On a fresh profile, Preview as the first Raid entry, click Pull in 10: `Pulling in 10`, then `would run your macro:` and `/countdown 10`, and no pull timer starts. Add Focus and assist to the pad, Preview as the first M+ (Retail) or Dungeon (Forever) entry, click Focus target: `Focusing <target>`, then the macro lines, and the focus is not set. Click Mark focus skull: the skull icon and `<focus>`. Results blank. | Retail, Forever |
| TS-5 | P3 | **The fade under test mode and Preview as is unpinned.** By code, either mode shows a pad that its visibility hid through `finishApply`'s `FadeShow` (`modules/Pad.lua:519`; `PL.VisibilityDriver` answers `show` for a test plan, `modules/Pad_Layout.lua:328`), and the strip's `TEST MODE` or `PREVIEW` label stays at full alpha. `test_fade` drives only `/qc toggle` and *Show this pad*, and FADE-5 likewise. This is preview-mode, *A display fades in and out*, "whether a test or sim mode … starts it". | D1, D2 | suite-only and smoke | `tests/test_fade.lua`, `docs/smoke-tests.md` (FADE-9) | `test_fade`, "[TS-5] test mode and Preview as fade in a pad its visibility hid; ending them hides it at once; the strip's mode label stays opaque". With pad visibility *In combat only*, out of combat: the root is hidden. `SetTestMode(true)` gives `FadeIsFading(root) == "in"` from alpha 0, a strip label ending in `TEST MODE`, and a strip with `ignoreParentAlpha`. `FadeStep(0.3)` brings the root to rest. `SetTestMode(false)` hides it at once with no fade. The same with `SetPreviewAs("world")` and `PREVIEW`. Red under: a test route that registers the driver without `finishApply`'s `FadeShow` (planted), or a strip without `ignoreParentAlpha`. It passes on arrival, so the falsifiability is checked by planted breaks. | **FADE-9** (new): Retail, then Forever. Set a pad's Visibility to *In combat only*. `/qc test`: the pad fades in, and its strip reads `<name>  TEST MODE` at full strength from the first frame. `/qc test` off: the pad hides at once. `/qc preview world`, then End preview: the same, with `PREVIEW`. Results blank. | Retail, Forever |
| TS-6 | P3 | **No doc names what the modes show of the release.** `docs/testing.md`, *Test mode, previews and no simulator*, names the broom but not the shipped wordings and macros in a preview, or the fade on the mode routes. `docs/scope.md`'s test-mode line describes only the 2026-12-14 re-look. The smoke index rows predate TS-2 to TS-5's rows. | all of the above (doc); the event table in 02 | doc and smoke index | `docs/testing.md` (one paragraph: the broom, the world-marker echoes and their Forever line, the shipped wordings and macros in a preview, the fade on the mode routes, and why the round 8 presses have no scenario); `docs/scope.md` (one line); `docs/smoke-tests.md` (the index rows `WM-1..7, WM-F1`, `MS-1..6, MS-F1`, `SW-1..5`, `FADE-1..9`, and the owed list under *Pending sign-off*: PAD-34, WM-6, WM-7, SW-5, MS-6, FADE-9); `docs/test-cases.md` and the README badge, regenerated | none (doc) | none | Both |

## Owner approval

The owner's instruction, as the run lead relayed it: **"update test/sim mode data (we'll be releasing changes soon)
for all addons that support it"**. It is applied as follows:

- every P1 row is approved (there are none);
- every P2 or P3 row that closes a gap on a feature changed since `2.0.0-release` is approved;
- rows only about older, unchanged features are Deferred for the owner.

| ID | Decision | Why |
|---|---|---|
| TS-1 | **APPROVED** | The World markers set (R8-QC1): a characterization case, and a smoke row it changed |
| TS-2 | **APPROVED** | The World marker action (R8-QC1): a characterization case, a smoke row fixed and one added |
| TS-3 | **APPROVED** | Shipped wordings (R8-QC3): a characterization case and a smoke row |
| TS-4 | **APPROVED** | The shipped macros and Pull in 10 (R8-QC2): a characterization case and a smoke row |
| TS-5 | **APPROVED** | The fade (FF-2) on the test and preview routes: a characterization case and a smoke row |
| TS-6 | **APPROVED** | Doc lines and the smoke index for the above |
| D1 (carried) | **DEFERRED** | The simulator. An older decision (2026-12-09), not a release feature. |
| 2026-12-09 rows 11 and 13 | **DEFERRED** | The empty pad and a long callout label. Older features. |

## Claude's calls (the open decisions, decided)

- **C1, no test-mode faces for the four library-only sets.** Their faces are tinted catalog glyphs, the face kind
  every placeholder already wears, so test mode draws the kind. Wearing them would push the seed walk out of
  groups 1 to 3 and change the TS-5 client filter of 2026-12-09 for nothing new to see. Being library-only, they
  are previewed once placed (P†), which is the honest preview of a player's choice.
- **C2, no state words.** The 2026-12-09 stance holds. Every new state is either in the default placeholders (the
  broom) or drawn by Preview as from the profile.
- **C3, no simulator** (D1 stays Deferred). A world marker, a shipped macro and a wording each act or send when
  pressed, and a simulator does neither. The echo is the preview.
- **C4, the presets in the smoke rows.** World markers has an empty When, so **Solo**, which exists on both
  clients, replaces WM-6's Party. In Group needs a group preset: the first M+ entry on Retail and the first
  Dungeon entry on Forever (`P.Presets`, `modules/Preview.lua:177`).
- **C5, two signed-off rows lose their sign-off.** PAD-34 and WM-6 change their steps or their expectation, so
  under the command's rule their Results are cleared and they are owed again. Nobody marks them passed.
- **C6, TS-1 and TS-5 are characterization cases.** They pin behavior that already meets the rule, so they pass
  on arrival. Planted breaks prove they can fail, and are recorded in `04_PLAN.md`. TS-2 to TS-4 are the same
  kind. Each red-under is a planted break of a code path that already works, because the release's features drew
  correctly when they landed.
- **C7, WM-7 runs Forever first.** WM-F1's measured values are not recorded, so the in-game read of the Forever
  echo is the evidence. Either outcome passes, provided the two buttons agree with WM-F1's answer.
- **C8, smoke IDs:** WM-7, SW-5, MS-6 and FADE-9, each the family's next free number. PAD-34 and WM-6 are
  rewritten in place.

## Trade-offs, and the choice made

- **One data set or many states.** There is one data set, unchanged (group 4 already wears the broom), and no
  state word. The rest is the profile's own data in Preview as.
- **Overflow without noise.** Group 4 still holds 16 slots: 9 + 4 + 1 + 2. It is tuned, as before, to the default
  button width (100) and ring radius (120).
- **Determinism.**
  - TS-1, TS-2, TS-4 and TS-5 are fixed.
  - TS-3 is random by design. Its case stubs `math.random`, and its smoke row asks for "never twice running",
    not a sequence.
- **A scenario or a suite case.** There is no scenario (no simulator). Every row is a case plus a smoke row: the
  cheapest player-visible route, since the modes already draw everything.
- **Per-client.** Every row applies to both clients. Only TS-2's Forever outcome depends on the client, and its
  case drives both branches.
- **Test churn.**
  - No existing assertion moves. TS-1 adds a case beside `test_surfaces:206` rather than tightening it.
  - Five new cases (2304 to about 2309), so `docs/test-cases.md` and the README badge are regenerated.

## Side findings (reported, left alone)

- **The Comms Dial's exemption from the fade is not ratified.** FF-2 left the dial off the fader. Its stated
  reason, "insecure code never shows or hides it" (`Ka0sAddonsCommonTasks` `docs/2026-12-15-FADE_AND_FOLDED_MARKER/99_REPORT.md`),
  does not hold for test mode and Preview as: they open dial 1 with `DS.Open` from insecure code
  (`modules/Dial.lua:437`, `modules/Dial_Secure.lua:379`), and the dial then plays its own Open animation.
  preview-mode, *A display fades in and out*, and anti-pattern #134 name a test-mode show. The exemption is
  recorded in `docs/settings-panel.md` and the FF bundle, but not in `docs/ARCHITECTURE.md`, `## Documented deviations`.
  The owner has to rule on it, either a deviation row or routing. It is not test or sim data.
- **`docs/forever-probes.md`'s WM-F1 and MS-F1 `Result:` lines are blank**, while smoke WM-F1 and MS-F1 read
  `pass (owner-marked 2026-12-16)`. The measured values (the printed globals) were never recorded, so whether
  Forever has world markers is still unknown offline. TS-2's WM-7 reads the outcome, but the probe sheet stays the
  owner's to fill.
- **Carried from 2026-12-14, not re-checked:** a preview plan's own bake (`Surfaces.Slot` -> `Variants.Choose`)
  writes the live last pick once per preview start. This is a code-review item. (Its other side finding,
  `slot.wordings` never read, is resolved: `S.MarkPreview` reads it now.)

## Upstream items

None for LibKa0s. The fader, the strip and `Sim.SampleYou` behave as documented. The dial's fade question is the
addon's, not the library's.

## Deferred carry-overs

- **D1, the simulator** (2026-12-09). It stays Deferred. The release's event-driven features are presses that a
  simulator may not make.
- **2026-12-09 row 11, the empty pad, and row 13, a long callout label.** Both are K only, and both are older,
  unchanged features. They stay Deferred for the owner.
