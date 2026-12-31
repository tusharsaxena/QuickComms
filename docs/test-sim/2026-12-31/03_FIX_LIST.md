# Test and sim mode re-look, 2026-12-31: fix list

Matrix rows refer to `02_COVERAGE.md`. Run with `release`: every row the test data, the suites, the smoke rows and the
docs can close is taken at once, and the rest waits for the owner.

## Coverage now

Fourteen rows, the same on both clients: 7 drawn by test mode or a preview, 3 covered by a case only (nothing a mode can
draw), 1 gap, 3 not applicable. There is no P1. The new toast settings and the tooltip switch already reach the modes.
What was missing is the proof that they do while the sample is up. The one thing a player cannot try is the send sound.

## The fix list

| ID | Pri | Gap | Cells | Fix kind | Files | Characterization test | Smoke | Clients | Decision |
|---|---|---|---|---|---|---|---|---|---|
| TS-1 | P2 | **The send sound cannot be tried.** A click on a test or previewed button plays the sent flash and the glow, never the sound, so *Sound* and *Sound channel* can only be judged by sending a real line. `SIM:2026-12-31:TS-1` | N7 | render code: `previewSent` (`modules/Pad.lua:146`) and `Dial.PreviewSent` (`modules/Dial.lua:679`) would call `NS.PlaySendSound` | `modules/Pad.lua`, `modules/Dial.lua`, `tests/test_preview.lua` | `test_preview`: a placeholder click plays the picked sound once with *Play a sound on send* on, none with it off, and sends nothing | a new SREV row | Both | **Later:** it changes what the addon does, so the owner decides |
| TS-2 | P3 | The sample toast on screen is not proven to follow a new scale, *Reset toast position* or a profile switch | N3, N4 | suite and smoke | `tests/test_settings_review.lua`, `docs/smoke-tests.md` | `[TS-2] the test mode sample on screen follows ...` | SREV-2, extended (its Result was blank) | Both | Taken |
| TS-3 | P3 | *Show callout tooltips* is not proven on placeholders and previewed buttons | N8 | suite and smoke | the same | `[TS-3] Show callout tooltips rules the placeholders' and the previewed buttons' tooltips too` | SREV-13, new | Both | Taken |
| TS-4 | P3 | An empty pad under Preview as has no case and no smoke row (2026-12-09, row 11) | 11 | suite and smoke | `tests/test_preview.lua`, `docs/smoke-tests.md` | `[TS-4] a situation no group on the pad is for previews an empty pad ...` | PAD-37, new | Both | Taken |
| TS-5 | P3 | No doc says what the modes show of this release, and what they leave out on purpose | all | doc | `docs/testing.md`, `docs/module-map.md`, `docs/test-cases.md`, the README badge | none | none | Both | Taken |
| D1 | P3 | **No simulator** (carried from 2026-12-09, id `SIM:2026-12-09:D1`). Zoning into a key, a chat lockdown and its lift, a stranger's buff and a role change cannot be watched live | the event table in 02 | a feature: the seam over `NS.Compat`, a *Sim mode* row, a launcher entry and a `sim` verb | many | its own suite | its own rows | Both | **Later:** a feature with a setting, so the owner decides |

## Trade-offs, and the choice made

- **No data set or state word.** Everything new is already drawn by the sample toast, the placeholders or a preview.
- **A long sample name was considered for row 13 and not added.** *Button width* already shows the cut on the shipped
  names, and a new name in Test group 4 would undo two checks the owner has passed (PAD-34, WM-6).
- **The sample toast stays sticky.** Running *Toast duration* on it would take it away while the player places it.
- **Test churn.** No case changed; three are new.

## Side findings

None new. Carried: the two `Result:` lines in `docs/forever-probes.md` (WM-F1 and MS-F1) are still blank. They are the
owner's to fill.

## Upstream items

None for LibKa0s.

## Deferred carry-overs

- **D1, the simulator:** above. Recommendation: leave it. Its live risk is in combat, where a simulator refuses, and
  Preview as shows each outcome.
- **2026-12-09, rows 11 and 13:** closed, by TS-4 and by the corrected mark in `02_COVERAGE.md`.
