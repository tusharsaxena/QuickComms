# Quick Comms: release checklist, 2027-01-01 (check, standard v2.154.0)

Last release: 2.2.0-release (2026-12-26), 84 commits since. HEAD 32ac6516 on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty apart from the record; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on `feat/2026-12-30-pre-release` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:48 v1.152.0 = newest remote tag v1.152.0; the byte-identity test passes in the battery (B4), and libs/ has not changed since |
| releasing-§2.B3 | Standard reference is current | pass | TOC `X-Standard`, README badge and CLAUDE.md section present; both quirks stamps 2.154.0 = current |
| releasing-§2.B4 | Commit gate and four-suite battery | not evaluated | The battery passes: docs/automated-tests/20270101-171443 for 2.3.0 at fc6e1b3f, lint, tests (2406 passed, 0 failed, 1 skipped), perf (75 budgets, 0 over) and complexity all `pass`; complexity warnings, blindFiles and crashedFiles 0; Forever 0 failed in its ANALYSIS.md. `holds --step tests --version 2.3.0`: holds. The commit gate was not run at HEAD, because this run was told to run no suite. Only docs changed since the battery (RESULTS.md, the bundle and docs/smoke-tests.md) |
| releasing-§2.B5 | Interface numbers current | pass | QuickComms.toc 120107, 16001; both match the numbers this run was given as Live (`retail=120107 forever=16001`, read by the chain, not confirmed by the owner in the attempt file); 16001 is also clients-§1's; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, stamp 2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:4186 (REL-LOAD-1): `Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`, after the tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the last release | pass | `smoke.blocking` is empty: all 37 checks new or changed since the tag are cleared, the 31 that were open by the owner's word of 2027-01-01 (32ac6516) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/QuickComms --state open --label bug` with `severity:critical` and with `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | schema unchanged since the tag (core/Database.lua:133, 26 steps at both). modules/Library_Migrate.lua differs in two comments only. The new settings are new keys with defaults |
| releasing-§2.B11 | Changed hot paths have a capture | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | the `UNIT_AURA` handler and two tooltip fills changed since the tag; the newest capture, docs/perf-analysis/20261210-121720, is older. See below |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; TOC and README both read 2.2.0 today |
| releasing-§2.B13 | No doc drift outside the README | block | one finding: docs/ARCHITECTURE.md:421 gives `tests/test_autothank.lua` 1176 lines; it has 1179 since e72e4936. The `AT.Accept` finding is closed: the helper, its comments and its mention in docs/module-map.md are gone (e72e4936). See below |
| releasing-§2.B14 | CurseForge page matches | owed | docs/curseforge.json exists; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-171443/ANALYSIS.md, `## Preview and simulation data`: Refreshed. docs/test-sim/2027-01-01-2/03_FIX_LIST.md has no P1 and no P2 |
| releasing-§2.B16 | README passes wow-readme check | pass | no finding in 293 lines; Usage 1008 words in 5 sub-sections, largest 227, configuration line README.md:130; Tests badge 2406 = docs/test-cases.md Total. Read earlier today at 24e811e5; README.md has not changed since. Outline below |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-2/02_DEVIATIONS.md (against v2.154.0): 0 High, 0 Medium, 2 Low |
| releasing-§2.B18 | Log can explain a bug, no unsafe line | not evaluated | docs/debug-coverage/2027-01-01-2 found nothing to fix, but `holds --step debug` prints `e72e4936b1 changed code since docs/debug-coverage/2027-01-01-2: modules/AutoThank.lua`. That commit removed a helper with no caller in the addon and changed no debug line; the check still has to be repeated |
| releasing-§2.W1 | Older smoke debt | warn | 235 checks not cleared; by theme below |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | no medium or low bug; 4 enhancements: #12 Rebuild Share, #9 Separate keybindings for every pad and dial instance, #7 Re-evaluate whisper channels, #5 Callout keybind |
| releasing-§2.W3 | Screenshots older than the look | warn | newest screenshot commit 2026-12-27. Since then the settings pages changed: new rows (099fd641, 5c879c0a, 44c81e25, 86ae38e8, 5c054fe6) and new labels (f485a02e, ffde05bf, b4185f4b). Pads and dials look the same. Showcase: captured at 350bc60 (2026-12-13), 70 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | player files changed (`pkgmeta.nothing_for_players` is false) |
| releasing-§2.W5 | Seed lists on the current build | pass | `seeds.py status`: Retail CURRENT 12.1.7.71586; Forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 1: QC-51 (debug text built with logging off, flows with no line). Its work is built as DC-1 to DC-13, but no commit starts with QC-51, so by B17's test it stays listed. QC-50 is closed by e1dc7697 (core/SkinSetup.lua:671) |
| releasing-§2.W7 | Noisy debug output, small gaps | pass | no open row in the same bundle as B18. One leftover the check chose not to ask: the `[Send]` line for a preview click does not tell a cooldown apart (modules/SendEngine.lua:712). 189 lines in a normal session, 502 in the steady state, 152 in the report |

Verdict: blocked by B4 (commit gate not run at HEAD), B13 and B18
Next: releasing-§4 step 1: run `/dev-copilot:wow-pre-release` again. Its steps repeat the debug check (B18), correct one line count (B13) and run the commit gate (B4).

## B8, smoke checks new or changed since the tag

- PAD-9 (docs/smoke-tests.md:402): cleared
- PAD-29 (docs/smoke-tests.md:591): cleared
- PAD-37 (docs/smoke-tests.md:667): cleared
- DIAL-26 (docs/smoke-tests.md:1456): cleared
- DIAL-45 (docs/smoke-tests.md:1600): cleared
- BUTTON-2 (docs/smoke-tests.md:1697): cleared
- SKIN-38 (docs/smoke-tests.md:2623): cleared
- FOREVER-13 (docs/smoke-tests.md:2953): cleared
- FOREVER-16 (docs/smoke-tests.md:2956): cleared
- FOREVER-29 (docs/smoke-tests.md:3078): cleared
- FADE-10 (docs/smoke-tests.md:3870): cleared
- FADE-11 (docs/smoke-tests.md:3879): cleared
- FADE-12 (docs/smoke-tests.md:3886): cleared
- SREV-1 (docs/smoke-tests.md:4140): cleared
- SREV-2 (docs/smoke-tests.md:4141): cleared
- SREV-3 (docs/smoke-tests.md:4142): cleared
- SREV-4 (docs/smoke-tests.md:4143): cleared
- SREV-5 (docs/smoke-tests.md:4144): cleared
- SREV-6 (docs/smoke-tests.md:4145): cleared
- SREV-7 (docs/smoke-tests.md:4146): cleared
- SREV-8 (docs/smoke-tests.md:4147): cleared
- SREV-9 (docs/smoke-tests.md:4148): cleared
- SREV-10 (docs/smoke-tests.md:4149): cleared
- SREV-11 (docs/smoke-tests.md:4150): cleared
- SREV-12 (docs/smoke-tests.md:4151): cleared
- SREV-13 (docs/smoke-tests.md:4152): cleared
- SREV-14 (docs/smoke-tests.md:4153): cleared
- SREV-15 (docs/smoke-tests.md:4154): cleared
- SREV-16 (docs/smoke-tests.md:4155): cleared
- DBG-1 (docs/smoke-tests.md:4173): cleared
- DBG-2 (docs/smoke-tests.md:4174): cleared
- DBG-3 (docs/smoke-tests.md:4175): cleared
- DBG-4 (docs/smoke-tests.md:4176): cleared
- DBG-5 (docs/smoke-tests.md:4177): cleared
- DBG-6 (docs/smoke-tests.md:4178): cleared
- DBG-7 (docs/smoke-tests.md:4179): cleared
- DBG-8 (docs/smoke-tests.md:4180): cleared

## B11, hot paths

Base: 2.2.0-release (later than the newest capture, docs/perf-analysis/20261210-121720).

Changed, and run in normal play:

- modules/AutoThank.lua, the player's `UNIT_AURA` handler (5c31c6b8, 44c81e25). Out of combat each new buff now goes
  through `AT.Verdict` (:69) and `consider` (:258), which work out a reason and count it, with logging on or off. `onAura`
  (:373) has its two secret tests joined. The in-combat branch is unchanged: a flag and at most one queued diff.
- core/Compat.lua:842, `AuraCaster`, which that handler calls: it now returns a reason and the GUID as well.
- modules/Pad_Render.lua:337 and modules/Dial_Render.lua:544, the tooltip fills of a pad button and a dial slice
  (5c054fe6): each returns early when Show callout tooltips is off. With the switch on, the fill is as it was.

Not hot paths: the debug lines behind `NS.DebugEnabled()` (modules/AutoThank.lua:214, :412), the toast's
settings (read as a toast shows; its `OnUpdate` is unchanged), and the vendored diff, which adds or changes no `OnUpdate`,
event or client tooltip hook the addon uses.

The offline suite is green but does not stand in for the capture. The `thankAura` bucket was added after the last capture,
so no capture has measured this handler yet.

## B13, doc drift (report only)

- docs/ARCHITECTURE.md:421: `tests/test_autothank.lua` 1176; the file has 1179 lines at HEAD. Fix: `/dev-copilot:sync-docs`.

Read this time: every file changed since the run at 24e811e5, which read the whole tree and found only the `AT.Accept` item.
The other files in the same 1000-1500 list still match, the case count is still 2406, and nothing outside the frozen records names
`AT.Accept` any more. README.md, QuickComms.toc, core/ and libs/ did not change.

## B16, the README's Usage outline

| Sub-section | Words |
|---|---|
| (lead) | 0 |
| The Comms Pad | 200 |
| The Comms Dial | 141 |
| Groups and callouts | 213 |
| Test mode and Preview as | 198 |
| Skins and fades | 227 |
| (configuration line, README.md:130) | 29 |
| Total | 1008 |

## W1, older smoke debt by theme

INSTALL 3, SLASH 2, PANEL 4, PROFILE 2, STATE 7, COMBAT 1, DIAG 4, DEGRADED 2, SEND 7, TOKEN 1, PAD 27, EDIT 34, PREVIEW 13, DIAL 40, LOOK 5, KEY 6, LAYOUT 4, LAYER 5, ICONS 6, ICON 7, ART 1, SHINE 3, BG 9, IDS 1, SKIN 10, ANIM 1, PLOOK 10, FSKIN 5, FOREVER 3, EMOTE 2, THANK 1, TIP 8, GLYPH 1. Every id is in facts.json, `smoke.older_open`.
