# Analysis — 20261226-134107

- **Addon:** QuickComms 2.1.1 → 2.2.0 (release run)
- **Verdict:** green
- **Commit:** 5606a16 (master)
- **Previous run:** 20261226-114034 (the 2.1.1 release run)

## Headline

This is the 2.2.0 release run. The owner ruled on 2026-12-26 that every addon ships as 2.2.0, so the release made today as 2.1.1 is re-versioned to 2.2.0 with no code change of its own. All four suites pass on a clean tree under the Retail profile, no function is above CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)), so all six release-gate conditions hold. The headless suite also passes under the Forever profile: 2356 passed, 1 skipped, 0 failed, 2357 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no bundle). The perf suite checks frame budgets, 75 of 75 within.

Since the 2.1.1 run measured 1ec5b6f, three commits landed: the 2.1.1 bump itself, a spelling fix in the pre-release record, and 5606a16, which reworded the 2.1.1 row and put a doc comment back on `stepDials` (comment only). None changes behaviour, and every figure but the timings is identical to the previous run.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-114034 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 207 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass (gates the run and the commit) | 2356 passed, 1 skipped, 0 failed, 2357 total (Retail). Forever: 2356 passed, 1 skipped, 0 failed, 2357 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged at 2357 cases |
| perf | pass (recorded; gates the tag, not the commit) | 7 scenarios, budgets 75/75 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | bytes and notes unchanged; ms lower on a quieter machine |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 60274 |
| Functions | 6901 |
| Avg NLOC / function | 8.0 |
| Avg CCN | 2.4 |
| Max CCN | 15 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 16 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass.

## What moved

- **lint:** still 0/0 in 207 files.
- **tests:** unchanged at 2357 cases ([`test-cases.md`](test-cases.md)); the one skip is the same case as before.
- **perf:** the same 7 scenarios ([`perf.txt`](perf.txt)) with the same bytes and notes per iteration (`padRebuild12` 81724 bytes, `dialOpenCloseRing` 186747). Every ms figure is lower than the 2.1.1 run's (`padRebuild12` 1.49 → 1.04 ms, `dialOpenCloseRing` 2.59 → 1.53 ms), which ran with the machine busy; read it as load, not as a gain. All 75 frame-budget checks are within.
- **complexity:** identical to the previous run: max CCN 15, 0 warnings, 0 blind files.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

Nothing newly crossed, and no file moved: the same 16 files sit in the band at the same line counts. `modules/Library.lua` is still 6 lines under the cap with its peel owed, and `tests/test_page_groups.lua` is still at 1,444, past the 1,400 split line. Their dispositions in `RESULTS.md` record the 2.2.0 run.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-26, by the 2.2.0 re-version (the owner delegated the answer to the run lead). This carries the 2.1.1 release run's answer forward.
- **Files reviewed:** test-mode data: `core/SkinSetup.lua`, `modules/Preview.lua`, `modules/PreviewWindow.lua`, `settings/Groups.lua`; simulator: `modules/AutoThank_Toast.lua`, `modules/Preview.lua`; suites: `tests/test_autothank_testmode.lua`, `tests/test_edit_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_window.lua`, `tests/test_sample_names.lua`.
- **Commits since the 2.1.1 release run touching them:** 0
- **Note:** the 2.1.1 run recorded Refreshed by the test and sim re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`, `1ad3663`: TS3-1 + TS3-2). No code has changed since, so that refresh still stands.

## Showcase

Showcase: captured at 350bc60 (2026-12-13), 40 UI commits since at the 2.1.1 run, plus one comment-only change to `modules/Surfaces.lua` since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/Library.lua` (1494): the seeding and restore peel into `modules/Library_Seed.lua` is owed before the next feature lands in it.
2. `tests/test_page_groups.lua` (1444), `tests/test_library.lua`, `tests/test_pad.lua` and `tests/wow_mock.lua`: accepted across three release runs before 2.1.1; each is still owed a split or a tracked deviation ID (anti-pattern #53).
3. B11 for this release was waived by the owner: an in-game capture covering the combat edge is owed (`docs/pre-release-checklist/2026-12-26/02_OWED.md`).
