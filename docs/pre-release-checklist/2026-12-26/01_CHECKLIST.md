# Quick Comms: pre-release checklist, 2026-12-26

Standard v2.142.0 (the title line of `standards/STANDARDS.md` fetched from raw.githubusercontent.com, master; the
sibling `WowAddonStandards` checkout is clean at 10ff37b = `git ls-remote origin master`, its STANDARDS.md identical
to the fetched one, and its section files were read).
Run as releasing-§4 step 7, after the bump (3fa012b, Release 2.2.0), the push to master and the CurseForge apply, with
`interface=120107` (owner-confirmed). The `bump` and `after bump` rows (B4's battery, B12, B14, B15) now evaluate.
Last release 2.1.0-release (2026-12-17), 63 commits since (50 without merges). HEAD 3fa012b on master.

This run rewrites the folder whole. The earlier record (5606a16) was of 1ec5b6f, before the bumps. Since then: cee4e73
(Release 2.1.1), 5645831 (the record's spelling), 5606a16 (the 2.1.1 row's wording, a comment moved back onto
`stepDials` in modules/Surfaces.lua) and 3fa012b (Release 2.2.0 on the owner's ruling that every addon ships as 2.2.0:
TOC, `NS.version`, two test assertions, the README Version History row, the release bundle 20261226-134107 and its
RESULTS.md row).

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | facts `branch`: master = default, dirty [] (record left out), ahead 0, behind 0 after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:48 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (QuickComms.toc:12, README badge, CLAUDE.md:6); docs/midnight-quirks.md and docs/forever-quirks.md stamped v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | check: the commit gate at 3fa012b through `ka0s-bounded` (totals below). bump: docs/automated-tests/20261226-134107/manifest.json (committed in 3fa012b, after the tag; `release` 2.2.0): lint, tests (2356/0/1), perf (75/75 budgets), complexity all `pass`, complexity warnings 0, blindFiles 0, verdict green |
| releasing-§2.B5 | Interface numbers current | pass | QuickComms.toc:1 `120107, 16001`, shape matches roster `retail+forever`; Retail 120107 = the owner-confirmed Live number (`interface=120107`, from the owner); Forever 16001 = clients-§1's table; badges 12.1.7 / 1.60.1 match (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | both expected files present, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:4065 REL-LOAD-1 `Result: Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on/after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since last release | pass | 32 checks new since tag (list below), `smoke.blocking` empty (PAD-36 ruled passed by the owner, 2026-12-26) |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/QuickComms --state open --label bug --label severity:critical` and `severity:high`: both `[]` |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: 26 steps at tag and HEAD (core/Database.lua:133), no migration file changed |
| releasing-§2.B11 | Changed hot paths have fresh capture | waived (owner) | owner waived B11 for this release ("Waive B11 for QuickComms too", 2026-12-26; Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/00_PLAN.md, Later rulings). Would block: 1ad3663 (TS3-1) changes modules/Surfaces.lua `S.Request` on the PLAYER_REGEN_DISABLED path after the newest capture (20261210-121720, f949c38, 2026-12-10). The commits since the earlier record change no Lua beyond `NS.version` (core/Namespace.lua:8) and a comment's position in modules/Surfaces.lua |
| releasing-§2.B12 | Version named everywhere | pass | QuickComms.toc:5 `## Version: 2.2.0`; README.md:267 top Version History row `2.2.0 | 2026-12-26`; core/Namespace.lua:8 `NS.version = "2.2.0"`; tests/test_setup.lua and tests/test_slash.lua assert 2.2.0; no README badge carries the version; `git grep` finds no 2.1.1 outside frozen bundles |
| releasing-§2.B13 | No doc drift outside README | pass | report-only over the changes since the earlier record (cee4e73, 5645831, 5606a16, 3fa012b): docs/automated-tests/RESULTS.md:35 row 20261226-134107 matches its manifest; Tests 2356 = docs/test-cases.md:2801 Total = the gate's 2356; the moved comment in modules/Surfaces.lua now sits on `stepDials`, the function it describes; no comment citation added; the earlier run's pass over the whole tree stands (no finding) |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (QuickComms.toc:13 id 1765410); docs/curseforge.json present at HEAD; Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/CF_SYNC.md, second pass: the lead's `/dev-copilot:wow-update-curseforge-project apply` after the 2.2.0 push, save PUT answered 200 with the new `<td>2.2.0</td>` row, the public page shows `2.2.0  2026-12-26` at the top of Version History, name, slug and summary match, no other managed source changed since the 2026-12-24/25 sync. No browser opened in this run (the lead's browser ran the sync) |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20261226-134107/ANALYSIS.md:59-65 records the re-look: Answer Current, carrying forward the 2.1.1 run's Refreshed (docs/test-sim/2026-12-26/, 1ad3663: TS3-1 + TS3-2), files reviewed, 0 commits since touching them |
| releasing-§2.B16 | README passes wow-readme check | pass | 285 lines, no finding; the only change since the earlier record's full check is the 2.2.0 Version History row (README.md:267), which matches the TOC; Usage 5 sub-sections, max 209 words, total 900 (outline below) |
| releasing-§2.W1 | Older smoke debt | warn | 238 older checks not cleared (by theme below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium/low: 0; enhancements 5: #12 Rebuild Share: export and import strings; #10 Gray out Faded alpha while Fade is Never; #9 Separate keybindings for every pad and dial instance; #7 Re-evaluate whisper-to-target / whisper-to-focus channels; #5 Callout keybind |
| releasing-§2.W3 | Screenshots older than the look | warn | last screenshot commit 2026-12-13; visual commits since the tag: 309c34de (window titles), da057911 (icon art crop 0.08), 3c82a478 (editor lists pooled) |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

The fetched releasing-§2 lists B1 to B16 and W1 to W4, matching the command's descriptions: nothing retired or stale.

## B4, the commit gate (run at 3fa012b, the tree this record describes)

Each run through `~/.claude/dev-copilot/bin/ka0s-bounded`:

- `lua tests/run.lua`: 2354 passed, 0 failed, 3 skipped, 2357 total
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 2354 passed, 0 failed, 3 skipped, 2357 total
- the same two with `--jobs auto`: 2354 / 0 / 3 (2357) each
- `luacheck .`: 0 warnings / 0 errors in 207 files
- `python3 -m pytest -q tools/seeds`: 17 passed

The in-tree run before this record was written (Retail 2355 passed / 1 failed / 1 skipped) failed one case only, the eol test, on this record's own files rewritten with LF and not yet committed and checked out again as CRLF (done after the commit); the payload byte-identity cases (testing-§11, B2) ran and passed there. A clean clone of 3fa012b in the session scratchpad then ran green: the totals above, where the two byte-identity cases skip because the clone has no sibling `../LibKa0s` (hence 3 skipped, not 1). The gate is run once more in the addon's own tree after this record's commit.

## B8, the checks new since 2.1.0-release (32, all cleared)

PAD-36, PREVIEW-17, PL-1 to PL-13, IR-1 to IR-9, FU-QC-1 to FU-QC-7, REL-LOAD-1 (facts.json `smoke.since_tag`, each
`why` "new since tag").

## B11, the files and the waiver

The own Lua files changed since the tag: core/CoreSetup.lua, core/DebugLogSetup.lua, core/Namespace.lua,
core/PerfSetup.lua, core/SkinSetup.lua, core/ToastSetup.lua, core/WidgetsSetup.lua, defaults/Icons.lua,
locales/enUS_Settings.lua, modules/AutoThank_Toast.lua, modules/Diagnostics.lua, modules/Dial.lua,
modules/IconStyle.lua, modules/Pad.lua, modules/Preview.lua, modules/PreviewWindow.lua, modules/Surfaces.lua and the
settings files.

- modules/Surfaces.lua `S.Request` (1ad3663, TS3-1): on the edge into combat the rebuild runs in this frame through
  `S.ApplyAll` instead of the stepped `S.Schedule`, on the PLAYER_REGEN_DISABLED path, a combat event handler's path.
  The owner waived B11 for Quick Comms for this release; the capture stays owed (02_OWED.md).
- core/DebugLogSetup.lua: the long-frame watch's OnUpdate, debug-gated (libs/LibKa0s/DebugLogTiming.lua:209 sets it
  only while logging is on): n/a.
- The vendored files with a hot marker in the file carry none in their diff.
- The newest capture is docs/perf-analysis/20261210-121720 (f949c38, 2026-12-10).

## B16, the README check (wow-readme check, Steps 0 to 2, read-only)

| Rule | Result | Findings |
|---|---|---|
| Section order, no logo | pass | `## Auto-thank` kept by the owner's ruling of 2026-12-10 |
| H1 (item 1) | pass | README.md:1 `# Quick Comms (Retail and Forever)` |
| Badge row and keep-in-sync (item 2, #59) | pass | 12.1.7 / 1.60.1 match the TOC; Tests 2356/2356 = docs/test-cases.md:2801 Total; standard badge bare |
| Description and clients sentence (item 3) | pass | "Supports Retail and WoW Forever." before Screenshots |
| Usage: split, budgets, no lead | pass | 5 sub-sections, max 209 words (cap 300), total 900 (cap 1500) |
| Usage: first-run path, headings, prose | pass | |
| Usage: skin sentence | pass | `/qc skin` in Skins and fades |
| Usage: configuration line | pass | README.md:126, `/qc` (or `/qc config`) and `/qc help` (or `/quickcomms help`) |
| How it works, FAQ, Troubleshooting | pass | `## How the callouts work` |
| Reporting a bug, Issues | pass | fixed text with `/qc`; tusharsaxena/QuickComms/issues |
| Version History | pass | top row 2.2.0 (README.md:267) = TOC |
| Credits (item 12) | pass | last; Open Iconic, Phosphor, Game-icons with the authors and the modification note |
| No library inventory, no numbered lists, no placeholders | pass | the 2.2.0 row adds none |
| README-side slash parity | pass | every player-facing NS.COMMANDS row (settings/Slash.lua:25) named; list/get/set/reset/resetall, perf, version and probe left to help by the owner's ruling of 2026-12-26 |
| Links resolve | pass | |
| De-AI pass | not re-run in check | no plainly generated passage noted |

Usage outline

| # | Sub-section | Words |
|---|---|---|
| — | (lead) | 0 |
| 1 | The Comms Pad | 157 |
| 2 | The Comms Dial | 141 |
| 3 | Groups and callouts | 192 |
| 4 | Test mode and Preview as | 172 |
| 5 | Skins and fades | 209 |
| — | (configuration line, README.md:126) | 29 |
|   | **Total** (target about 1250, cap 1500) | 900 |

## W1, older smoke debt (238 checks, grouped by theme)

The checks that are not new since 2.1.0-release and not cleared (blank, failed or no Result line, as facts.json
`smoke.older_open` lists them):
INSTALL 3, SLASH 2, PANEL 4, PROFILE 2, STATE 7, COMBAT 1, DIAG 4, DEGRADED 2, SEND 7, TOKEN 1, PAD 28,
EDIT 34, PREVIEW 13, DIAL 41, LOOK 5, BUTTON 1, KEY 6, LAYOUT 4, LAYER 5, ICONS 6, ICON 7, ART 1, SHINE 3,
BG 9, IDS 1, SKIN 10, ANIM 1, PLOOK 10, FSKIN 5, FOREVER 3, EMOTE 2, THANK 1, TIP 8, GLYPH 1.
Every id is in facts.json.
