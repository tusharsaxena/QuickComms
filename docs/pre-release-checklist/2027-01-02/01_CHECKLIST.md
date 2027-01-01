# QuickComms: release checklist, 2027-01-02

HEAD b036cf88 on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 32da0daa^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both b036cf88 after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:48 v1.152.0 = newest remote tag v1.152.0; the byte-identity test passes in the battery (B4), and in the gate at HEAD |
| releasing-§2.B3 | Standard reference is current | pass | carried from the ready record of 2027-01-02: TOC `X-Standard`, README badge and CLAUDE.md section present; both quirks stamps 2.154.0 = current |
| releasing-§2.B4 | Commit gate and four-suite battery | pass | The gate on this tree, in a clone (32da0daa, the same tree as HEAD): Total: 0 warnings / 0 errors in 212 files; 2406 passed, 0 failed, 1 skipped, 2407 total (4 shards); 2406 passed, 0 failed, 1 skipped, 2407 total (4 shards). The battery docs/automated-tests/20270101-171443 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: QuickComms.toc 120107, 16001; both match the numbers this run was given as Live (`retail=120107 forever=16001`, read by the chain, not confirmed by the owner in the attempt file); 16001 is also clients-§1's; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md present, stamp 2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | carried from the ready record of 2027-01-02: docs/smoke-tests.md:4186 (REL-LOAD-1): `Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`, after the tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the last release | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty: all 37 checks new or changed since the tag are cleared, the 31 that were open by the owner's word of 2027-01-01 (32ac6516) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/QuickComms --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: schema unchanged since the tag (core/Database.lua:133, 26 steps at both). modules/Library_Migrate.lua differs in two comments only. The new settings are new keys with defaults |
| releasing-§2.B11 | Changed hot paths have a capture | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | carried from the ready record of 2027-01-02: the `UNIT_AURA` handler and two tooltip fills changed since the tag; the newest capture, docs/perf-analysis/20261210-121720, is older. See below |
| releasing-§2.B12 | Version named everywhere | pass | `QuickComms.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:8` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 5 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches | pass | The live project, read on authors.curseforge.com after the last save, against master at b036cf88: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-171443/ANALYSIS.md, `## Preview and simulation data`: Refreshed. docs/test-sim/2027-01-01-2/03_FIX_LIST.md has no P1 and no P2 |
| releasing-§2.B16 | README passes wow-readme check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 293 lines, Usage 1008 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31-2/02_DEVIATIONS.md (against v2.154.0): 0 High, 0 Medium, 2 Low |
| releasing-§2.B18 | Log can explain a bug, no unsafe line | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2027-01-01-3: 03_FIX_LIST.md says nothing to fix, 04_PLAN.md is closed; `holds --step debug`: holds |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 235 checks not cleared; by theme below |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: no medium or low bug; 4 enhancements: #12 Rebuild Share, #9 Separate keybindings for every pad and dial instance, #7 Re-evaluate whisper channels, #5 Callout keybind |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: newest screenshot commit 2026-12-27. Since then the settings pages changed: new rows (099fd641, 5c879c0a, 44c81e25, 86ae38e8, 5c054fe6) and new labels (f485a02e, ffde05bf, b4185f4b). Pads and dials look the same. Showcase: captured at 350bc60 (2026-12-13), 70 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: player files changed (`pkgmeta.nothing_for_players` is false) |
| releasing-§2.W5 | Seed lists on the current build | pass | carried from the ready record of 2027-01-02: `seeds.py status`: Retail CURRENT 12.1.7.71586; Forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | carried from the ready record of 2027-01-02: 1: QC-51 (debug text built with logging off, flows with no line). Its work is built as DC-1 to DC-13, but no commit starts with QC-51, so by B17's test it stays listed. QC-50 is closed by e1dc7697 (core/SkinSetup.lua:671) |
| releasing-§2.W7 | Noisy debug output, small gaps | pass | carried from the ready record of 2027-01-02: no open row in the same bundle as B18. One leftover the check chose not to ask: the `[Send]` line for a preview click does not tell a cooldown apart (modules/SendEngine.lua:712). 189 lines in a normal session, 502 in the steady state, 152 in the report |

## B13: the files changed since the ready record

- `QuickComms.toc`
- `README.md`
- `core/Namespace.lua`
- `tests/test_setup.lua`
- `tests/test_slash.lua`
