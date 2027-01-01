# Test and sim mode re-look, 2027-01-01, second: fix list

Matrix rows refer to `02_COVERAGE.md`. There is no P1 and no P2. The ids are this bundle's own: `SIM:2027-01-01:TS-2`,
the owner's answered question, is the last bundle's TS-2.

| ID | Pri | Gap | Cells | Fix kind | Files | Characterization test | Smoke | Clients | Decision |
|---|---|---|---|---|---|---|---|---|---|
| TS-1 | P3 | The silent click is not proven in the edit preview, nor the felt click of a callout with one action skipped and one that would act | N2, N3 | suite | `tests/test_preview.lua`, `docs/testing.md` | `test_preview` TS-2, extended, so the case count stays | None | Both | Taken |
| TS-2 | P3 | PREVIEW-10 says no button flashes on a preview click | N4 | smoke | `docs/smoke-tests.md` | None: `test_preview` TS-2 and TS-4 already hold the behavior | PREVIEW-10, rewritten, its Result cleared | Both | Taken |
| D1 | P3 | No simulator (`SIM:2026-12-09:D1`) | the event table in 02 | a feature | many | its own suite | its own rows | Both | **Left by the owner,** 2026-12-31. Its evidence has not changed, so it is not asked again |

## Side findings

None new. Carried: the two `Result:` lines in `docs/forever-probes.md` (WM-F1 and MS-F1) are the owner's to fill.

## Upstream items

None for LibKa0s.

## Deferred carry-overs

D1, above.
