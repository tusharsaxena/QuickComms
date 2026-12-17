# Analysis — 20261217-223628

- **Addon:** QuickComms 2.0.0 → 2.1.0 (release run, `"release": "2.1.0"` in [`manifest.json`](manifest.json))
- **Verdict:** green
- **Commit:** `b3edb05` (feat/2026-12-17-release-2.1.0), clean
- **Previous run:** `20261210-234250` (`6e46b04`, the 2.0.0 release run)

## Headline

Green, and the 2.1.0 release gate passed on this run: all four suites pass under Retail, no function is above CCN 15, and `lizard` saw every file (`blindFiles` 0, `crashedFiles` 0) ([`manifest.json`](manifest.json)). The headless suite also passes under WoW Forever (2308 passed, 1 skipped, 0 failed, 2309 total; `KA0S_KIT_CLIENT=forever`, no bundle). This is the second gate run of 2026-12-17: the first (`20261217-214948` at `793b5c0`) was refused for 4 functions over CCN 15 and `padRebuild12` allocating 90311.4 bytes/iter over its 87040 ceiling; REL-FIX `b3edb05` cleared both in code, and `padRebuild12` now measures 81735.4, below the 2.0.0 figure. Three files newly crossed into the 1000–1500 band, `modules/Library.lua` is 6 lines under the cap with its peel still owed, and four Accepted entries have reached their third consecutive release run.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-234250 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 206 files | [`lint.txt`](lint.txt) | 190 → 206 files, still 0/0 |
| tests | pass | 2308 passed, 1 skipped, 0 failed, 2309 total (Retail). Forever: 2308 passed, 1 skipped, 0 failed, 2309 total (headless suite only, no bundle) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2183 → 2309 cases |
| perf | pass | 7 scenarios (gates the tag, not the commit) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 7 scenarios; `padRebuild12` 86687.8 → 81735.4 bytes/iter (see below) |
| complexity | pass | 0 warnings (gates the tag, not the commit) | [`complexity.txt`](complexity.txt) | see below |

| Metric | Value |
|---|---|
| Total NLOC | 58189 |
| Functions | 6583 |
| Avg NLOC / function | 8.1 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 79.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite passed. The one skipped case is the same standing skip every previous run carried; it is counted in the total and in neither passed nor failed.

### The refused first run

The first 2.1.0 gate run on 2026-12-17 was refused. Its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/QuickComms/` (`manifest.json`, `ccn-warnings.txt`, `perf.txt`). It found:

- 4 functions over CCN 15: `arm` (19, `modules/Pad.lua`), `B.BakeActions` (17, `modules/Bake.lua`), `buildCollapse` (16, `modules/Pad_Render.lua`) and `press` (16, `modules/SendEngine.lua`);
- `padRebuild12` at 90311.4 bytes/iter, over its 87040 ceiling in `tests/perf.lua`.

One commit cleared both:

- `b3edb05` REL-FIX: split CCN>15 functions and cut the padRebuild12 rise for the 2.1.0 gate. Each of the four functions had helpers extracted (same behavior), and the allocation rise was cut in the code. No ceiling moved.

## What moved

- **lint:** 190 → 206 files, 0 warnings and 0 errors, as before. The 16 new files are this release's: seven `defaults/BuiltIns_*.lua` set files, `modules/Cooldown.lua`, `modules/Variants.lua` and seven new suites (cooldown, fade, macro, pad fold, round 8 sets, variants, world markers).
- **tests:** 2183 → 2309 cases (+126), 0 failed. The new cases came with the release's features (callout wordings, the cooldown, the macro and world marker actions, the seven new built-in sets and schema steps 23 to 26, the window fade, the pad's minimize mark) and with the 2026-12-14 and 2026-12-16 test/sim passes.
- **perf:** the same 7 scenarios ([`perf.json`](perf.json) against the previous bundle's).
  - `padRebuild12` went 86687.8 → 81735.4 bytes/iter, 4952.4 (5.7%) below the 2.0.0 release run and 5304.6 under its 87040 ceiling. Between the two release runs it first rose: the refused run measured 90311.4. The bisect recorded in `tests/perf.lua` puts +1920 at `695fecb` (QC-1: `Variants.Choose` and `Variants.Any` each built a wording list per slot on every rebuild) and +1704 over the built-in set commits `ae30cd1`, `931e4a9`, `dc6de78`, `a3f336b` and `b15cdfc` (each set is one more group `Resolver.ActiveGroups` judges per rebuild, and `R.Matches` built a matched-rows list even for a group that failed its When). REL-FIX `b3edb05` fixed both in code: `V.Choose` and `V.Any` count wordings without building a list, and `R.Matches` builds its list only once a When has matched. The second fix is why the figure lands below 2.0.0 rather than back at it. The throwaway list in `R.Matches` was already paid at 2.0.0 for every group that failed, so removing it saves bytes the 2.0.0 baseline included, on top of undoing the release's own rise. (The REL-FIX commit message quotes 82312.1 from its own pre-commit measure; this bundle's 81735.4 is the gated figure.)
  - `dialOpenClose` went 45924.6 → 46404.2 bytes/iter (+479.6), well under its 53248 ceiling. The refused run measured the same 46404.2, so the rise predates REL-FIX; it is not bisected here.
  - `dialOpenCloseRing` 186761.7 → 186761.3; `bracketCaptureOff` 0.0, `dialPointerCaptureOff` and `dialPointerNoHarness` 224.0 and `situationRefresh` 2016.0 did not move. `notes/iter` did not move in any scenario.
  - `ms/iter`: `dialOpenCloseRing` 1.72388 → 1.28194, `situationRefresh` 0.06583 → 0.04711, `dialPointerNoHarness` 0.00534 → 0.00357, `padRebuild12` 0.81411 → 0.82008. The 2.0.0 run's 1.3x to 1.9x rise (read then as host load) has partly come back down, but `padRebuild12` has not. Timings compare across runs only loosely ([`perf.txt`](perf.txt)); the allocation counts are the figures this record trusts.
- **complexity:** NLOC 54318 → 58189, functions 6219 → 6583. Avg NLOC 8.0 → 8.1, avg CCN 2.4 → 2.5, avg tokens 78.2 → 79.0: a small rise in density alongside the growth, not just growth. Max CCN held at 15 and 0 functions are warned on, after REL-FIX split the four the first run found. Band files 11 → 14; none over the cap.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. This is a release run, and zero functions above CCN 15 is what the release gate enforced.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Compat.lua` | 1050 | Accepted (carried forward; 1026 → 1050) |
| 1000–1500 (on notice) | `modules/Library.lua` | 1494 | Peel next (carried forward; 1458 → 1494, 6 lines under the cap; still owed) |
| 1000–1500 (on notice) | `modules/Pad_Render.lua` | 1056 | On notice (carried forward; 1013 → 1056) |
| 1000–1500 (on notice) | `settings/CalloutPopup.lua` | 1008 | **Newly crossed** (855 at 2.0.0-release). On notice: one editor row per new callout field; peel the action rows if it nears 1,400 |
| 1000–1500 (on notice) | `settings/SchemaMembers.lua` | 1106 | Accepted (carried forward; 1036 → 1106) |
| 1000–1500 (on notice) | `tests/test_autothank.lua` | 1185 | Accepted (carried forward; unchanged) |
| 1000–1500 (on notice) | `tests/test_builtins.lua` | 1024 | **Newly crossed** (801 at 2.0.0-release). Accepted: case count, grown by the seven new built-in sets |
| 1000–1500 (on notice) | `tests/test_callout_popup.lua` | 1380 | Peel next (carried forward; 1378 → 1380; still owed) |
| 1000–1500 (on notice) | `tests/test_database.lua` | 1029 | **Newly crossed** (957 at 2.0.0-release). Accepted: case count, grown by schema steps 23 to 26 |
| 1000–1500 (on notice) | `tests/test_library.lua` | 1274 | Accepted (carried forward); **third consecutive release run** |
| 1000–1500 (on notice) | `tests/test_pad.lua` | 1076 | Accepted (carried forward); **third consecutive release run** |
| 1000–1500 (on notice) | `tests/test_page_groups.lua` | 1278 | Accepted (carried forward); **third consecutive release run** |
| 1000–1500 (on notice) | `tests/test_skin_flip.lua` | 1071 | Accepted (carried forward; unchanged) |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1239 | Accepted (carried forward; 1214 → 1239); **third consecutive release run** |

Three files newly crossed since the previous run, each ruled in `RESULTS.md`. `tests/test_library.lua`, `tests/test_pad.lua`, `tests/test_page_groups.lua` and `tests/wow_mock.lua` were Accepted at the 1.0.0 (`20261026-113818`), 2.0.0 (`20261210-234250`) and now the 2.1.0 release runs: three consecutive release runs, so each is owed a fix or a tracked deviation ID (anti-pattern #53). `core/Compat.lua`, `settings/SchemaMembers.lua` and `tests/test_autothank.lua` (crossed 2026-12-09) and `tests/test_skin_flip.lua` (crossed 2026-11-01) are at their second.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** the overlay's discovery over tracked files outside `libs/`, `tests/_kit/` and `docs/`:
  - Test-mode data: `modules/Preview.lua`, `modules/PreviewWindow.lua`, `tools/render-shine-preview.lua`, `tools/render-shine-preview.py`, `media/screenshots/showcase/social-preview.png` (name match); `core/SkinSetup.lua` (`PREVIEW`), `settings/Groups.lua` (`PREVIEW_CHARS`, `PREVIEW_HEADER`) (placeholder-table match).
  - Simulator: no file matches `sim` by name; `modules/AutoThank_Toast.lua`, `modules/Preview.lua`, `tests/test_identity.lua` and `tests/test_sample_names.lua` read `LibStub("LibKa0s-Sim-1.0"` (for the sample names only; the addon runs no simulator).
  - Suites: `tests/test_autothank_testmode.lua`, `tests/test_edit_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_window.lua`, plus `tests/test_sample_names.lua` (name match). No `tests/test_*sim*.lua` and no `tests/sim_support.lua`.
- **Commits since `2.0.0-release` touching them:** 7 non-merge commits over the 14 files above (`c56181c`, `ae30cd1`, `931e4a9`, `907574d`, `95af94e`, `b80689e`, `dc6de78`). For comparison, 21 non-merge commits since `2.0.0-release` touched `core/`, `modules/` or `settings/`.
- **Note:** Refreshed by the 2026-12-16 pre-release test/sim pass, `docs/test-sim/2026-12-16/`, merged 2026-12-17. Its TS2 commits:
  - `4073c96` TS2-0: test/sim re-look before the release
  - `57e5fb4` TS2-1: pin Test group 4's World markers broom; PAD-34 rewritten
  - `60cde1c` TS2-2: pin the previewed World markers echoes; WM-6 fixed, WM-7 added
  - `3d8d0b6` TS2-3: pin the shipped wordings' fresh pick in a preview; SW-5 added
  - `95cd410` TS2-4: pin every shipped macro's preview echo; MS-6 added
  - `398712e` TS2-5: pin the fade on the test-mode and Preview as routes; FADE-9 added
  - `8638a16` TS2-6: docs for the release in test mode and the previews; smoke index
  - `2fffb21` TS2-REV: MS-6 names the focus's own name for Mark focus skull's echo

  The TS2 cases landed in suites the name heuristic does not list (`tests/test_surfaces.lua`, `tests/test_world_markers.lua`, `tests/test_round8_sets.lua`, `tests/test_fade.lua`), which is why none of the 7 commits above is a TS2 commit. The earlier 2026-12-14 test/sim pass (`docs/test-sim/2026-12-14/`, TS-1 to TS-5 and TS-REV) covered the 2026-12-13 batch's features; `95af94e` (TS-2) is the one of its commits in the discovered list. The `PREVIEW_CHARS` and `PREVIEW_HEADER` matches in `settings/Groups.lua`, the `tools/render-shine-preview.*` pair and the showcase's `social-preview.png` are false matches of the heuristic, kept in the list as discovered.

## Showcase

Showcase: captured at 350bc60 (2026-12-13), 21 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `modules/Library.lua` (1494 lines, 6 under the cap): peel the seeding-and-restore section into `modules/Library_Seed.lua` before the next feature lands in it. Carried from `20261209-202927`; not tracked as a deviation or a review finding.
2. `tests/test_callout_popup.lua` (1380 lines): split the token-list and preview-line cases into their own suite before it reaches 1,400. Carried from `20261209-202927`.
3. `tests/test_library.lua`, `tests/test_pad.lua`, `tests/test_page_groups.lua`, `tests/wow_mock.lua`: Accepted at three consecutive release runs; each is owed a fix or a tracked deviation ID (anti-pattern #53). Carried from `20261210-234250`, where it was flagged for this release.
4. `settings/CalloutPopup.lua`, `tests/test_builtins.lua`, `tests/test_database.lua`: newly crossed into the 1000–1500 band; ruled in `RESULTS.md`, no peel now. **New here.**
5. `dialOpenClose` rose 479.6 bytes/iter since the 2.0.0 release run (under its ceiling); bisect from `2.0.0-release` if it rises again. **New here.**
6. Refresh the showcase screenshots (21 UI commits since the captures). **New here.**
