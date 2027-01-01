# Analysis — 20270101-124443

- **Addon:** QuickComms 2.2.0 → 2.3.0 (release run)
- **Verdict:** green
- **Commit:** d23a70b2 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-134107 (the 2.2.0 release run)

## Headline

**RELEASE GATE PASSED for 2.3.0.** All four suites pass on a clean tree, no function is above CCN 15, and no file is blind or crashed ([`manifest.json`](manifest.json)). The headless suite also passes under the Forever profile. Since 2.2.0 the suite grew by 50 cases and the average CCN went from 2.4 to 2.5. One file newly crossed 1,000 lines, `locales/enUS_Settings.lua`. Nothing here holds the release back.

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 212 files |
| Tests | PASS | 2406 passed, 1 skipped, 0 failed of 2407 |
| Perf | PASS | 7 scenarios, budgets 75/75 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |
| Forever tests | PASS | 2406 passed, 1 skipped, 0 failed of 2407 |

The Forever row comes from the console of `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4`, run straight after the bundle on the same commit. That run writes no bundle.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-134107 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 212 files | [`lint.txt`](lint.txt) | 5 more files, still 0/0 |
| tests | pass (gates the run and the commit) | 2406 passed, 1 skipped, 0 failed, 2407 total (Retail). Forever: the same | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2357 → 2407 cases |
| perf | pass (recorded; gates the tag, not the commit) | 7 scenarios, budgets 75/75 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | scenario bytes and notes unchanged; some budget figures and ceilings rose, below |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | 0 warnings, as before |

| Metric | Value |
|---|---|
| Total NLOC | 61782 |
| Functions | 7075 |
| Avg NLOC / function | 8.0 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 77.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 17 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite passes. The one skipped case is the kit's diagnostics contract for an addon that opts out of logging. This addon keeps the default, and the case above it in [`tests.txt`](tests.txt) covers that.

## What moved

- **lint:** 207 → 212 files, still 0/0.
- **tests:** 53 case names are new and 3 are gone ([`test-cases.md`](test-cases.md)). Most of the new ones are the settings review (24) and the debug trace (17). The three that went were reworded: two `compat` cases and one `fade` case.
- **perf, scenarios:** bytes and notes per iteration are the same in all seven ([`perf.txt`](perf.txt)). The ms figures are lower, for example `padRebuild12` 1.04 → 0.69 and `dialOpenCloseRing` 1.53 → 1.11. Unchanged work at a lower time points to a quieter machine, not to faster code.
- **perf, frame budgets:** 75 of 75 within. The largest time is `groupsCalloutsTab20` at 11.2 ms of 32, then `battlegroundEnter` at 9.8 ms. Every check also holds byte and API-call ceilings; the headless mocks understate what a frame costs in the client, so those counts are the stronger evidence.
- **perf, work that rose:** the Auto-thank page's first open went from 9 to 25 widgets and from 251,673 to 418,964 bytes, and its General tab from 7 to 23 widgets, with the new toast and threshold settings. `groupsTabWhen` went from 689,057 to 853,114 bytes, inside its old ceiling. `testModeStop` fell from 14,910 to 6,852 bytes.
- **perf, ceilings:** 15 of the 75 checks have a higher byte, widget, API or line ceiling than at 2.2.0. So 75/75 is measured against looser limits than last time, each raised in `tests/perf.lua` in this release. Commit d23a70b2 raised five of them for the two new Forever raids. No time budget changed.
- **perf under Forever:** run once more outside the bundle, because those five ceilings were raised for that client: 75 checks, 0 over (console of `KA0S_KIT_CLIENT=forever lua tests/perf.lua`).
- **complexity:** NLOC 60274 → 61782 and functions 6901 → 7075, which is growth. The average NLOC per function stays at 8.0. The average CCN moved from 2.4 to 2.5, one step of its rounding, and the max stays at 15.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

Seventeen files are in the band, one more than last time. This table lists what changed; the full list, with every disposition, is in [`RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS_Settings.lua` | 1008 | **Newly crossed** (967 at 2.2.0-release). Accepted: one string per line for the settings panel, grown by this release's new settings and by tooltips that now say defaults and units; data, not tangle. If it nears 1,400, move the editor strings into a fourth topic file. |
| 1000–1500 (on notice) | `modules/Library.lua` | 1207 | 1494 before. The seeding peel owed by the last run was made (QC-47). |
| 1000–1500 (on notice) | `tests/test_page_groups.lua` | 1281 | 1444 before. Split (QC-47). |
| 1000–1500 (on notice) | `tests/test_callout_popup.lua` | 1239 | 1380 before. Split (QC-47). |

No file is near 1,400 now; the largest is `tests/test_page_groups.lua` at 1,281.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The newest bundle is `docs/test-sim/2027-01-01-2/`, made for this release. It builds on `docs/test-sim/2026-12-31/` and `docs/test-sim/2027-01-01/`, made for it too.
- **Files reviewed:** test-mode and preview data: `core/SkinSetup.lua`, `modules/Preview.lua`, `modules/PreviewWindow.lua`, `modules/Surfaces.lua`, `modules/Pad.lua`, `modules/Dial.lua`, `modules/SendEngine.lua`, `modules/AutoThank_Toast.lua`; simulator: none, the addon has no simulator; suites: `tests/test_preview.lua`, `tests/test_settings_review.lua`, `tests/test_surface_steps.lua`, `tests/test_debug_trace.lua`, `tests/test_sample_names.lua`.
- **Commits since the previous release touching them:** 17 (`2.2.0-release..HEAD`, merges left out)
- **Note:** 48af7cb4 makes a test or preview click play the send sound, and 24e1b217 makes a previewed callout that would send nothing only say why. 25c7c936, d9ce2c9c and 0d62b37b add the cases and smoke rows that prove the modes. No placeholder or sample value changed. No P1 or P2 row is open. One P3 is left by the owner's answer: D1, no simulator (`SIM:2026-12-09:D1`).

## Actions

1. `modules/Pad_Render.lua`, `modules/Surfaces.lua`, `settings/CalloutPopup.lua` and `settings/Editors.lua` have been carried as "on notice, no peel now" for three or more release runs without a tracking id. New here: the next standards audit should give them one, as QC-47 did for the accepted files (anti-pattern #53). None is near its 1,400-line peel point.
