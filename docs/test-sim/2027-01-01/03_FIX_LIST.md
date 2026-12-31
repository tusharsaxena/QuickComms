# Test and sim mode re-look, 2027-01-01: fix list

Matrix rows refer to `02_COVERAGE.md`. Run with `release`: what the suites, the smoke rows and the docs can close is
taken at once, and the rest waits for the owner.

## Coverage now

Eight rows: 6 drawn by test mode or a preview, 2 that draw nothing. There is no P1 and no P2. The sound the owner asked
for reaches every mode; two of its paths had no proof, and one preview click gives the wrong cue.

## The fix list

| ID | Pri | Gap | Cells | Fix kind | Files | Characterization test | Smoke | Clients | Decision |
|---|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | The send sound is not proven in the edit preview, nor its silence on a click the preview cooldown holds; no smoke row checks either | N2, N3 | suite, smoke and doc | `tests/test_preview.lua`, `docs/smoke-tests.md`, `docs/testing.md`, `docs/test-cases.md`, the README badge | `[TS-1] the send sound is heard on every preview flavor, and a click the preview cooldown holds is silent` | SREV-14, extended (its Result was blank) | Both | Taken |
| TS-2 | P3 | **A previewed callout that would send nothing still looks and sounds sent.** The click prints `nothing sent`, then plays the sent flash, the After sending glow and the send sound. A live press of it does none of these. `SIM:2027-01-01:TS-2` | N4 | render code: `pressEcho` (`modules/SendEngine.lua:747`) would skip `qcPreviewSent` when the slot baked no action and has no test-mode reason | `modules/SendEngine.lua`, `tests/test_preview.lua` | `test_preview`: a smart-group callout previewed under Solo echoes its reason with no flash, no glow and no sound; one that would send, and a placeholder, keep all three | a new SREV row | Both | **Later:** it changes what the addon draws, so the owner decides |
| D1 | P3 | No simulator (`SIM:2026-12-09:D1`) | the event table in 02 | a feature | many | its own suite | its own rows | Both | **Left by the owner,** 2026-12-31. Its evidence has not changed, so it is not asked again |

## Trade-offs, and the choice made

- **No new data set or state word.** The new raids come from the seed list, and the sound needs a click, not data.
- **No case for the two raids by name in Preview as.** The menu cases walk whatever the list holds, and
  `test_client_data` pins the list.
- **Test churn.** No case changed; one is new.

## Side findings

None new. Carried: the two `Result:` lines in `docs/forever-probes.md` (WM-F1 and MS-F1) are the owner's to fill.

## Upstream items

None for LibKa0s.

## Deferred carry-overs

D1, above. The last bundle's TS-1 is closed: built in 48af7cb4.
