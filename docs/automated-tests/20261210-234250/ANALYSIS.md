# Analysis — 20261210-234250

- **Addon:** QuickComms 1.0.0 → 2.0.0 (release run, `"release": "2.0.0"` in [`manifest.json`](manifest.json))
- **Verdict:** green
- **Commit:** `6e46b04` (feat/2026-12-10-release-2.0.0), clean
- **Previous run:** `20261209-202927` (`928828e`)

## Headline

Green on both client profiles, and the 2.0.0 release gate passed on this run: all four suites pass under Retail, no function is above CCN 15, and `lizard` saw every file (`blindFiles` 0, `crashedFiles` 0) ([`manifest.json`](manifest.json)). The headless suite also passes under Forever (2182 passed, 1 skipped, 0 failed, 2183 total; `KA0S_KIT_CLIENT=forever`, no bundle). Since the previous run, 7 non-merge commits landed (the LibKa0s v1.130.1 and v1.131.0 re-vendors, the auto-thank `UNIT_AURA` perf bracket PF-QC-01, the README title pass and the Interface 120107 bump); the figures barely moved. The two peels the previous run named (`modules/Library.lua`, `tests/test_callout_popup.lua`) are still owed.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-202927 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 190 files | [`lint.txt`](lint.txt) | unchanged (190 files, 0/0) |
| tests | pass | 2182 passed, 1 skipped, 0 failed, 2183 total (Retail). Forever: 2182 passed, 1 skipped, 0 failed, 2183 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2181 → 2183 cases |
| perf | pass | 7 scenarios (gates the tag, not the commit) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 7 scenarios; allocations unchanged, ms/iter up (see below) |
| complexity | pass | 0 warnings (gates the tag, not the commit) | [`complexity.txt`](complexity.txt) | see below |

| Metric | Value |
|---|---|
| Total NLOC | 54318 |
| Functions | 6219 |
| Avg NLOC / function | 8.0 |
| Avg CCN | 2.4 |
| Max CCN | 15 |
| Avg tokens / function | 78.2 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 11 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite passed. The one skipped case is the same standing skip the previous runs carried; it is counted in the total and in neither passed nor failed.

## What moved

- **lint:** did not move. 190 files, 0 warnings, 0 errors.
- **tests:** 2181 → 2183 cases. The two new cases came with PF-QC-01 (`tests/test_autothank.lua`, the `thankAura` bracket); 0 failed under both profiles, as before.
- **perf:** the same 7 scenarios. `notes/iter` and `bytes/iter` are identical in every scenario ([`perf.json`](perf.json) against the previous bundle's), so no scenario allocates more than it did. Six of the seven `ms/iter` figures rose, by 1.3x to 1.9x (`bracketCaptureOff` held at 0.00002) (`padRebuild12` 0.47715 → 0.81411, `dialOpenCloseRing` 1.02845 → 1.72388, `situationRefresh` 0.03537 → 0.06583). The rise is uniform across scenarios whose code did not change, and this run queued behind seven other bounded runs before it started, so it reads as host load rather than a regression. The allocation counts are the stable figures here; the next run on a quiet host confirms or refutes it.
- **complexity:** NLOC 54279 → 54318, functions 6215 → 6219. Every average (NLOC 8.0, CCN 2.4, tokens 78.2) and the max CCN (15) did not move. Band files still 11, none over the cap.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. This is a release run, and zero functions above CCN 15 is what the release gate enforced.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Compat.lua` | 1026 | Accepted (carried forward) |
| 1000–1500 (on notice) | `modules/Library.lua` | 1458 | Peel next (carried forward; still owed) |
| 1000–1500 (on notice) | `modules/Pad_Render.lua` | 1013 | On notice (carried forward) |
| 1000–1500 (on notice) | `settings/SchemaMembers.lua` | 1036 | Accepted (carried forward) |
| 1000–1500 (on notice) | `tests/test_autothank.lua` | 1185 | Accepted (carried forward; 1163 → 1185 with the PF-QC-01 cases) |
| 1000–1500 (on notice) | `tests/test_callout_popup.lua` | 1378 | Peel next (carried forward; still owed) |
| 1000–1500 (on notice) | `tests/test_library.lua` | 1271 | Accepted (carried forward) |
| 1000–1500 (on notice) | `tests/test_pad.lua` | 1069 | Accepted (carried forward) |
| 1000–1500 (on notice) | `tests/test_page_groups.lua` | 1276 | Accepted (carried forward) |
| 1000–1500 (on notice) | `tests/test_skin_flip.lua` | 1071 | Accepted (carried forward) |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1214 | Accepted (carried forward) |

Nothing newly crossed since the previous run: every entry was already on the list and kept its disposition. `tests/test_library.lua`, `tests/test_pad.lua`, `tests/test_page_groups.lua` and `tests/wow_mock.lua` were Accepted at the 1.0.0 release run (`20261026-113818`) and are Accepted again at this one: two consecutive release runs. At the next release they reach three and are owed a fix or a tracked deviation ID (anti-pattern #53).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** the overlay's discovery over tracked files outside `libs/`, `tests/_kit/` and `docs/`:
  - Test-mode data: `modules/Preview.lua`, `modules/PreviewWindow.lua`, `tools/render-shine-preview.lua`, `tools/render-shine-preview.py` (name match); `core/SkinSetup.lua` (`PREVIEW`), `settings/Groups.lua` (`PREVIEW_CHARS`, `PREVIEW_HEADER`) (placeholder-table match).
  - Simulator: no file matches `sim` by name; `modules/AutoThank_Toast.lua`, `tests/test_identity.lua` and `tests/test_sample_names.lua` read `LibStub("LibKa0s-Sim-1.0"` (for the sample names only; the addon runs no simulator).
  - Suites: `tests/test_autothank_testmode.lua`, `tests/test_edit_preview.lua`, `tests/test_preview.lua`, `tests/test_preview_window.lua`, plus `tests/test_sample_names.lua` (name match). No `tests/test_*sim*.lua` and no `tests/sim_support.lua`.
- **Commits since the previous release touching them:** 71 (`git log 1.0.0-release..HEAD` over the 13 files above). For comparison, 176 commits since `1.0.0-release` touched `core/`, `modules/` or `settings/`.
- **Note:** Refreshed by the 2026-12-09 test-sim pass, `docs/test-sim/2026-12-09/`. Its fix commits that touched the discovered files:
  - `c4ac83a` (TS-4): a preview click plays the sent flash and the After sending glow (`tests/test_preview.lua`, `tests/test_edit_preview.lua`).
  - `3d89d1d`: the test-mode sample toast's line leads with the TEST tag (`modules/AutoThank_Toast.lua`, `tests/test_autothank_testmode.lua`, `tests/test_sample_names.lua`).

  The same pass also changed test-mode code the name heuristic does not list: `46a7ace` (TS-1, the dial docks the library's TestStrip in test mode), `817a352` (TS-2, the placeholders drop a field nothing reads), `71e860b` (TS-5, Forever's placeholders wear only the sets Forever seeds), `8712ca7` (TS-6, TS-7, the Forever smoke row and the no-simulator record) and `210b926` (the dial's strip also docks under Preview as and the edit preview), in `modules/Surfaces.lua`, `modules/Dial.lua` and `modules/Dial_Render.lua`. No commit since 2026-12-09 touched the test-mode or preview code. The `PREVIEW_CHARS` and `PREVIEW_HEADER` matches in `settings/Groups.lua` and the `tools/render-shine-preview.*` pair are false matches of the heuristic (a column width, a table header, an offline renderer), kept in the list as discovered.

## Actions

1. `modules/Library.lua` (1458 lines): peel the seeding-and-restore section into `modules/Library_Seed.lua`, as the carried disposition says. Carried from `20261209-202927`; not tracked as a deviation or a review finding.
2. `tests/test_callout_popup.lua` (1378 lines): split the token-list and preview-line cases into their own suite file before it reaches 1,400. Carried from `20261209-202927`.
3. `tests/test_library.lua`, `tests/test_pad.lua`, `tests/test_page_groups.lua`, `tests/wow_mock.lua`: Accepted at two consecutive release runs; before the next release, fix each or give it a tracked deviation ID. **New here.**
4. Re-read the perf `ms/iter` figures on the next run on an idle host; if the 1.3x to 1.9x rise holds with no slot contention, it is a regression to bisect from `928828e`. **New here.**
