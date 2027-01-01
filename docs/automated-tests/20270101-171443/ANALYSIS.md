# Analysis — 20270101-171443

- **Addon:** QuickComms 2.2.0 → 2.3.0 (release run)
- **Verdict:** green
- **Commit:** fc6e1b3f (feat/2026-12-30-pre-release)
- **Previous run:** 20270101-124443 (the first 2.3.0 release run, at d23a70b2)

## Headline

**RELEASE GATE PASSED for 2.3.0.** All four suites pass on a clean tree, no function is above CCN 15, and no file is blind or crashed ([`manifest.json`](manifest.json)). The headless suite also passes under the Forever profile. This run replaces 20270101-124443 as the one 2.3.0 rests on: e72e4936 removed `AT.Accept`, a wrapper only the tests called, after that run, so it no longer covered the tree. Every figure is the same but for two lines of code less, seven reworded test names, a few bytes in two perf checks, and the timings.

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

| Suite | Status | Result | Artifact | Moved since 20270101-124443 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 212 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass (gates the run and the commit) | 2406 passed, 1 skipped, 0 failed, 2407 total (Retail). Forever: the same | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | same count, 7 names reworded |
| perf | pass (recorded; gates the tag, not the commit) | 7 scenarios, budgets 75/75 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | scenario bytes and notes unchanged, most timings higher |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | NLOC down by 2 |

| Metric | Value |
|---|---|
| Total NLOC | 61780 |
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

- **lint:** nothing.
- **tests:** seven `autothank` cases now say `Verdict` where they said `Accept` ([`test-cases.md`](test-cases.md)). No case was added or removed.
- **perf, work:** bytes and notes per iteration are the same in all seven scenarios. Of the 75 budget checks, two moved, in bytes only: `battlegroundEnter` by 33 down and `libraryWriteShown` by 114 up. Every other byte, widget, API and line count is unchanged ([`perf.txt`](perf.txt)).
- **perf, time:** four of the seven scenarios' timings are clearly higher, for example `padRebuild12` 0.69 → 0.85 ms and `dialOpenCloseRing` 1.11 → 1.40 ms. The work did not change, and the machine was not kept quiet for this run, so this is read as load and not as slower code. The largest budget time is `groupsCalloutsTab20` at 12.3 ms of 32.
- **perf under Forever:** run once more outside the bundle: 75 checks, 0 over (console of `KA0S_KIT_CLIENT=forever lua tests/perf.lua`).
- **complexity:** NLOC 61782 → 61780. Functions, averages and the max are the same.

The comparison with 2.2.0, including which budget ceilings were raised for this release, is in [the previous run's analysis](../20270101-124443/ANALYSIS.md) and still holds.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

The same seventeen files as the previous run; nothing newly crossed. One changed size. The full list, with every disposition, is in [`RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_autothank.lua` | 1179 | 1176 before. Accepted as before (QC-47); its split line now names `AT.Verdict`, because `AT.Accept` is gone. |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The newest bundle is `docs/test-sim/2027-01-01-2/`, made for this release. It builds on `docs/test-sim/2026-12-31/` and `docs/test-sim/2027-01-01/`, made for it too. The look was not repeated for this run: the owner asked for the automated tests only. One code commit is newer than it, e72e4936, covered in the note.
- **Files reviewed:** test-mode and preview data: `core/SkinSetup.lua`, `modules/Preview.lua`, `modules/PreviewWindow.lua`, `modules/Surfaces.lua`, `modules/Pad.lua`, `modules/Dial.lua`, `modules/SendEngine.lua`, `modules/AutoThank_Toast.lua`; simulator: none, the addon has no simulator; suites: `tests/test_preview.lua`, `tests/test_settings_review.lua`, `tests/test_surface_steps.lua`, `tests/test_debug_trace.lua`, `tests/test_sample_names.lua`.
- **Commits since the previous release touching them:** 18 (`2.2.0-release..HEAD`, merges left out)
- **Note:** 48af7cb4 makes a test or preview click play the send sound, and 24e1b217 makes a previewed callout that would send nothing only say why. 25c7c936, d9ce2c9c and 0d62b37b add the cases and smoke rows that prove the modes. No placeholder or sample value changed. e72e4936 came after the look and touches one listed file, `tests/test_settings_review.lua`, where two helpers now ask `AT.Verdict`; no preview file changed. No P1 or P2 row is open. One P3 is left by the owner's answer: D1, no simulator (`SIM:2026-12-09:D1`).

## Actions

1. Carried from the previous run: `modules/Pad_Render.lua`, `modules/Surfaces.lua`, `settings/CalloutPopup.lua` and `settings/Editors.lua` are still "on notice, no peel now" without a tracking id. The next standards audit should give them one, as QC-47 did for the accepted files (anti-pattern #53). None is near its 1,400-line peel point.
