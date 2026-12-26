# Analysis — 20261226-114034

- **Addon:** QuickComms 2.1.0 → 2.1.1 (release run)
- **Verdict:** green
- **Commit:** 1ec5b6f (master)
- **Previous run:** 20261217-223628 (the 2.1.0 release run)

## Headline

This is the 2.1.1 release run. All four suites pass on a clean tree under the Retail profile, no function is above CCN 15, and there are no blind or crashed files ([`manifest.json`](manifest.json)), so all six release-gate conditions hold. The headless suite also passes under the Forever profile: 2356 passed, 1 skipped, 0 failed, 2357 total (console of `KA0S_KIT_CLIENT=forever lua tests/run.lua`, which writes no bundle). The perf suite now checks frame budgets, 75 of 75 within.

A first `--release 2.1.1` run at a09913b (20261226-111802, set aside unrecorded) failed two suites. Complexity warned on three functions: the `surfaces` diagnostics verb (CCN 24), `stepDials` (16) and `Dial.Warm` (16). Five frame budgets were one API call over, because TS3-1's combat-edge check in `S.Request` called `InCombatLockdown()` on every request out of combat. 1ec5b6f fixed both with no behaviour change: the three functions hand their loops to named local helpers, and the edge check reads `R.InCombat()`'s own edge flag before it asks the client. This run measured that tree.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-223628 |
|---|---|---|---|---|
| lint | pass (gates the run and the commit) | 0 warnings / 0 errors in 207 files | [`lint.txt`](lint.txt) | 206 → 207 files |
| tests | pass (gates the run and the commit) | 2356 passed, 1 skipped, 0 failed, 2357 total (Retail). Forever: 2356 passed, 1 skipped, 0 failed, 2357 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2309 → 2357 cases |
| perf | pass (recorded; gates the tag, not the commit) | 7 scenarios, budgets 75/75 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | frame budgets new (none at the previous run); scenario bytes and notes unchanged, ms higher under machine load |
| complexity | pass (recorded; gates the tag, not the commit) | see below | [`complexity.txt`](complexity.txt) | NLOC 58189 → 60274, functions 6583 → 6901; avg CCN 2.5 → 2.4, max 15 → 15 |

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

- **lint:** still 0/0; one more file in scope (206 → 207).
- **tests:** 2309 → 2357 cases ([`test-cases.md`](test-cases.md)): the stepped surfaces rebuild and its combat-edge build (QC-PL-1, TS3-1), the Groups page's stepped lists and kept tabs (QC-PL-3, FU-QC-LISTS), the held skin picker (S-2), the icon crop and the window titles.
- **perf:** the same 7 scenarios ([`perf.txt`](perf.txt)). Bytes and notes per iteration are unchanged (`padRebuild12` 81735 → 81724 bytes, `dialOpenCloseRing` 186761 → 186747); every ms figure is roughly double the previous run's, with the machine's eight slots busy with other batteries, so read them as load, not as a regression. New this run: 75 frame-budget checks (performance-§13) over the first build, the stepped rebuild, the debug console, perf panel, skin picker and the settings pages; all within on ms, bytes, API, frames and widgets.
- **complexity:** max CCN stays 15 and the warnings stay 0, after 1ec5b6f (see the headline).

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

Two files newly crossed this release: `modules/Surfaces.lua` (753 at 2.1.0-release → 1114: the stepped rebuild, QC-PL-1, and its combat-edge build, TS3-1) and `settings/Editors.lua` (728 → 1221: the stepped and pooled editor lists, QC-PL-3 and FU-QC-LISTS). Their dispositions are in `RESULTS.md`. `modules/Library.lua` is still 6 lines under the cap with its peel owed, and `tests/test_page_groups.lua` grew 1278 → 1444, near the 1,400 split line. The rest carry their dispositions unchanged.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the run lead)
- **Files reviewed:** test-mode data: `core/SkinSetup.lua`, `modules/Preview.lua`, `modules/PreviewWindow.lua`, `settings/Groups.lua`; simulator: `modules/AutoThank_Toast.lua`, `modules/Preview.lua`; suites: `tests/test_autothank_testmode.lua`, `tests/test_edit_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_window.lua`, `tests/test_sample_names.lua`. Discovery also matched `tools/render-shine-preview.lua` and `tools/render-shine-preview.py` by name; they render a texture, not preview data, and were dropped.
- **Commits since the previous release touching them:** 7 (against 19 that touched `core/`, `modules/` or `settings/`; `<since>` is the `2.1.0-release` tag)
- **Note:** Refreshed by the test and sim re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`): `1ad3663` (TS3-1 + TS3-2: a test mode, Preview as or edit preview that combat ends now draws the live surfaces before lockdown, with the stepped test case and smoke row PAD-36).

## Showcase

Showcase: captured at 350bc60 (2026-12-13), 40 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/Library.lua` (1494): the seeding and restore peel into `modules/Library_Seed.lua` is owed before the next feature lands in it.
2. `tests/test_page_groups.lua` (1444), `tests/test_library.lua`, `tests/test_pad.lua` and `tests/wow_mock.lua`: accepted across three release runs before this one; each is owed a split or a tracked deviation ID (anti-pattern #53).
3. B11 for this release was waived (the lead extended the owner's 2026-12-26 waiver to Quick Comms): an in-game capture covering the combat edge is owed (`docs/pre-release-checklist/2026-12-26/02_OWED.md`).
