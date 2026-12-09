# Analysis — 20261209-202927

- **Addon:** QuickComms 1.0.0
- **Verdict:** green
- **Commit:** `928828e` (feat/2026-12-09-addon-polish), clean
- **Previous run:** `20261104-042401` (`7455a75`)

## Headline

Green on both client profiles: all four suites pass under Retail ([`manifest.json`](manifest.json)), and the headless suite passes under Forever too (2180 passed, 1 skipped, 0 failed, 2181 total; run with `KA0S_KIT_CLIENT=forever`, no bundle). This run measures the addon-polish branch 258 commits after the previous record (the settings rework, the test-mode and preview re-look TS-1 to TS-7, the LibKa0s v1.130.0 re-vendor and the standard v2.129.0 reference). Two things need action: `modules/Library.lua` is at 1,458 lines, close to the 1,500 cap, and `tests/test_callout_popup.lua` is at 1,378. Both are peels in the watch list. Six files entered the 1000–1500 band.

This is not a release run (`"release": null` in [`manifest.json`](manifest.json)).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261104-042401 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 190 files | [`lint.txt`](lint.txt) | 164 → 190 files, still 0/0 |
| tests | pass | 2180 passed, 1 skipped, 0 failed, 2181 total (Retail). Forever: 2180 passed, 1 skipped, 0 failed, 2181 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1730 → 2181 cases |
| perf | pass | 7 scenarios (recorded; gates the tag, not the commit) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 6 → 7 scenarios (`dialOpenCloseRing` added); `padRebuild12` bytes/iter up |
| complexity | pass | 0 warnings (recorded; gates the tag, not the commit) | [`complexity.txt`](complexity.txt) | see below |

| Metric | Value |
|---|---|
| Total NLOC | 54279 |
| Functions | 6215 |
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

The complexity figures are sighted: `blindFiles` and `crashedFiles` are both present in the manifest and both 0.

The one skipped case is the same diagnostics opt-out case as in every earlier run. This addon keeps the default (`Kit.diagnostics.enablesLogging` is not false), so the opt-out branch does not apply ([`tests.txt`](tests.txt), line 2125). It is counted in the total and not in `passed`. At a release gate it would read NOT EVALUATED. It is not a regression.

## What moved

- **lint:** 164 → 190 files in scope, 0/0 unchanged. The `.luacheckrc` exclusions are the same seven paths (see `RESULTS.md`, `## Lint`).
- **tests:** 1730 → 2181 (+451) under Retail. Forever gives the same figures. The growth comes from 258 commits: the callouts-owned-by-groups work, Auto-thank, the settings rework, TS-1 to TS-7 and the LibKa0s re-vendors. [`test-cases.md`](test-cases.md) is the inventory.
- **perf** ([`perf.json`](perf.json)):
  - `padRebuild12`: 68081.5 → 86687.8 bytes/iter (+27 percent). `notes/iter` stays at 3.00 and ms/iter goes 0.58205 → 0.47715. The rise is in what a rebuild builds (the header-row marks and skin bands), and `tests/perf.lua` re-justifies the scenario's ceiling at 87040 (QCS-13, `34eb0e9`). That ceiling is within 1 KiB of today's figure, so the next growth in pad paint will hit it.
  - `dialOpenClose`: 46028.1 → 45924.6 bytes/iter, essentially flat.
  - `dialOpenCloseRing` is new (QCS-12, `0099039`): 186761.7 bytes/iter, 1.02845 ms/iter. It has no previous reading, so this is its baseline.
  - `situationRefresh` 2016.0 and both dial-pointer scenarios at 224.0 are unchanged, and `bracketCaptureOff` stays at 0 bytes.
  - Timing moved with the host, as usual.
- **complexity:** NLOC 44043 → 54279, functions 4977 → 6215. Avg NLOC 8.0 and avg CCN 2.4 are unchanged, avg tokens went 78.3 → 78.2 and max CCN stays at 15. The addon grew by about 23 percent without getting denser. The band count went 7 → 11. Six files entered it: `core/Compat.lua`, `modules/Pad_Render.lua`, `settings/SchemaMembers.lua`, `tests/test_autothank.lua` and `tests/test_callout_popup.lua`. One left: `locales/enUS.lua`, which was split into `enUS.lua` (745 lines), `enUS_AutoThank.lua` and `enUS_Settings.lua`.

## Complexity watch list

No function warned.

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Compat.lua` | 1026 | **Newly crossed.** Accepted: one wrapper per client read plus the secret guards, 91 small functions; guarding, not tangle. |
| 1000–1500 (on notice) | `modules/Library.lua` | 1458 | **Peel next.** 1342 → 1458; the seeding-and-restore peel this entry named is now owed. |
| 1000–1500 (on notice) | `modules/Pad_Render.lua` | 1013 | **Newly crossed.** On notice: insecure paint, grown by header marks, skin bands and tooltips. |
| 1000–1500 (on notice) | `settings/SchemaMembers.lua` | 1036 | **Newly crossed.** Accepted: schema rows, data, not tangle. |
| 1000–1500 (on notice) | `tests/test_autothank.lua` | 1163 | **Newly crossed.** Accepted: case count, not tangle. |
| 1000–1500 (on notice) | `tests/test_callout_popup.lua` | 1378 | **Newly crossed.** Peel next: at the 1,400 split line already. |
| 1000–1500 (on notice) | `tests/test_library.lua` | 1271 | Accepted: case count, not tangle (1057 → 1271). |
| 1000–1500 (on notice) | `tests/test_pad.lua` | 1069 | Accepted: case count, not tangle (1047 → 1069). |
| 1000–1500 (on notice) | `tests/test_page_groups.lua` | 1276 | Accepted: split on 2026-10-25 (RA-09); it has grown back from 1131 to 1276. |
| 1000–1500 (on notice) | `tests/test_skin_flip.lua` | 1071 | Accepted: case count, not tangle (1064 → 1071). |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1214 | Accepted: one client API per stub (1084 → 1214). |

No file is over the cap. The full dispositions are in `RESULTS.md`. Two release bundles carry the section (`20261013-094801` and `20261026-113818`), so no Accepted entry has run across three consecutive release runs.

## Preview and simulation data

This is not a release run, so preview-mode, *Kept current at every release*, does not require this section. It is recorded at the run lead's request, from the re-look that was done by hand on this branch today (`docs/test-sim/2026-12-09/`), checked against the standard v2.129.0.

- **Answer:** Refreshed
- **Asked:** 2026-12-09, by hand (the addon-polish run, `/dev-copilot:wow-test-sim-mode-data`)
- **Files reviewed:**
  - Test-mode data: `modules/Surfaces.lua` (`testSlots`, `S.TestPlan`, `S.TestDialPlan`), the sample toast in `modules/AutoThank_Toast.lua`, and the Preview as and edit-preview flavors in `modules/Preview.lua` and `modules/PreviewWindow.lua`.
  - Simulator scenarios: none. The addon ships no simulator and reads `LibKa0s-Sim-1.0` only for `Sim.SampleCrowd`.
  - Suites: `tests/test_surfaces.lua`, `tests/test_preview.lua`, `tests/test_preview_window.lua`, `tests/test_dial.lua`, `tests/test_autothank_testmode.lua` and `tests/test_sample_names.lua`.
- **Commits since the previous release touching them:** 40 (`git log 1.0.0-release..HEAD` over the files above).
- **Note:** The data was brought up to date in these commits:
  - `46a7ace` (TS-1): the dial docks the library's TestStrip in test mode.
  - `817a352` (TS-2): the placeholders drop a field that nothing reads.
  - `c4ac83a` (TS-4): a preview click plays the sent flash and the After sending glow.
  - `71e860b` (TS-5): Forever's placeholders wear only the sets Forever seeds.
  - `8712ca7` (TS-6, TS-7): the Forever smoke row and the no-simulator record.
  - `3d89d1d`: the sample toast's line leads with the TEST tag.
  - `210b926`: the dial's strip also docks under Preview as and the edit preview.

  The v2.129.0 invented-id rule is met. The placeholders take their names and icons from this client's shipped callouts or a glyph (`modules/Surfaces.lua:280-292`), and no tooltip setter (`SetHyperlink`, `SetItemByID`, `SetSpellByID`, `SetCurrencyByID`) appears in `modules/`, `settings/` or `core/`.

  A simulator stays out by the run's decision D1 (`docs/test-sim/2026-12-09/04_PLAN.md`). The standard lists it as a MAY, so leaving it out is not a coverage gap.

  The new smoke rows DIAL-44, PAD-29, DIAL-45 and FOREVER-28 are still owed an in-game result.

## Actions

1. `modules/Library.lua` (1458 lines): peel the seeding-and-restore section (`seedGroup`, `seedNew`, `Lib.RestoreBuiltins`, `Lib.SeedFromOverlay`) into `modules/Library_Seed.lua` before the next feature lands in it. This is the peel the carried disposition already named, and it is not tracked as a deviation or a review finding. **New here.**
2. `tests/test_callout_popup.lua` (1378 lines): split the token-list and preview-line cases into their own suite file before it reaches 1,400. **New here.**
3. `tests/perf.lua`: `padRebuild12`'s ceiling (87040) is within 1 KiB of this run's 86687.8 bytes/iter. Expect to re-justify it on the next change to pad paint (QCS-13 last set it).
