# Quick Comms: release checklist, 2027-01-01 (check, standard v2.154.0)

Last release: 2.2.0-release (2026-12-26), 79 commits since. HEAD 24e811e5 on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty apart from the record; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on `feat/2026-12-30-pre-release` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:48 v1.152.0 = newest remote tag v1.152.0; the byte-identity test passes in the gate (B4) |
| releasing-§2.B3 | Standard reference is current | pass | TOC `X-Standard`, README badge and CLAUDE.md section present; both quirks stamps 2.154.0 = current |
| releasing-§2.B4 | Commit gate and four-suite battery | pass | Gate at HEAD: Retail and Forever each 2406 passed, 0 failed, 1 skipped, run with the default shards and with `--jobs 4` (4 jobs in place of `auto`, to leave the machine free); luacheck 0 warnings / 0 errors in 212 files; `pytest tools/seeds` 20 passed. Battery docs/automated-tests/20270101-124443 for 2.3.0 at d23a70b2: lint, tests, perf (75 budgets, 0 over) and complexity all `pass`; complexity warnings, blindFiles and crashedFiles 0; Forever 0 failed in its ANALYSIS.md. `holds --step tests --version 2.3.0`: holds |
| releasing-§2.B5 | Interface numbers current | pass | QuickComms.toc 120107, 16001; both match the numbers this run was given as Live (`retail=120107 forever=16001`, read by the chain, not confirmed by the owner in the attempt file); 16001 is also clients-§1's; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, stamp 2.154.0 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:4186 (REL-LOAD-1): `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`. Both dates are before the 2.2.0-release tag's, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the last release | block | 31 of 37 checks new or changed since the tag are blank; listed below |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/QuickComms --state open --label bug` with `severity:critical` and with `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | schema unchanged since the tag (core/Database.lua:133, 26 steps at both). modules/Library_Migrate.lua differs in two comments only. The new settings are new keys with defaults |
| releasing-§2.B11 | Changed hot paths have a capture | block | the `UNIT_AURA` handler and two tooltip fills changed since the tag; the newest capture, docs/perf-analysis/20261210-121720, is older. See below |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; TOC and README both read 2.2.0 today |
| releasing-§2.B13 | No doc drift outside the README | block | one finding, modules/AutoThank.lua:85 (`AT.Accept` has no caller in the addon, and two comments still say it runs); see below. Nobody has ruled on it yet |
| releasing-§2.B14 | CurseForge page matches | owed | docs/curseforge.json exists; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-124443/ANALYSIS.md, `## Preview and simulation data`: Refreshed. docs/test-sim/2027-01-01-2/03_FIX_LIST.md has no P1 and no P2 |
| releasing-§2.B16 | README passes wow-readme check | pass | no finding in 293 lines; Usage 1008 words in 5 sub-sections, largest 227, configuration line README.md:130; Tests badge 2406 = docs/test-cases.md Total. Outline below |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-2/02_DEVIATIONS.md (against v2.154.0): 0 High, 0 Medium, 2 Low |
| releasing-§2.B18 | Log can explain a bug, no unsafe line | pass | docs/debug-coverage/2027-01-01-2/03_FIX_LIST.md: nothing to fix, plan closed; `holds --step debug`: holds |
| releasing-§2.W1 | Older smoke debt | warn | 235 checks not cleared; by theme below |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | no medium or low bug; 5 enhancements: #12 Rebuild Share, #10 Gray out Faded alpha while Fade is Never (built by f485a02e, smoke row SREV-10, still open), #9 Separate keybindings for every pad and dial instance, #7 Re-evaluate whisper channels, #5 Callout keybind |
| releasing-§2.W3 | Screenshots older than the look | warn | newest screenshot commit 2026-12-27. Since then the settings pages changed: new rows (099fd641, 5c879c0a, 44c81e25, 86ae38e8, 5c054fe6) and new labels (f485a02e, ffde05bf, b4185f4b). Pads and dials look the same. Showcase: captured at 350bc60 (2026-12-13), 69 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | player files changed (`pkgmeta.nothing_for_players` is false) |
| releasing-§2.W5 | Seed lists on the current build | pass | `seeds.py status`: Retail CURRENT 12.1.7.71586; Forever CURRENT 1.60.1.71619 |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 1: QC-51 (debug text built with logging off, flows with no line). Its work is built as DC-1 to DC-13, but no commit starts with QC-51, so by B17's test it stays listed. QC-50 is closed by e1dc7697 (core/SkinSetup.lua:671) |
| releasing-§2.W7 | Noisy debug output, small gaps | pass | no open row. One leftover the check chose not to ask: the `[Send]` line for a preview click does not tell a cooldown apart (modules/SendEngine.lua:712). 189 lines in a normal session, 502 in the steady state, 152 in the report |

Verdict: blocked by B7, B8, B11, B13, and the open question DEAD:modules/AutoThank.lua:Accept
Next: releasing-§4 step 1: answer the one open question, run or waive the in-game capture (B11), and fill in the smoke rows (B8, then B7 last). Then run `/dev-copilot:wow-pre-release` again.

## B8, smoke checks new or changed since the tag

Blocking:

- PAD-9 (docs/smoke-tests.md:402), pad growth direction (renamed row): blank; id line changed since the tag. The Result opens with a date ("2026-10-21, pass ..."), which the standard reads as blank, and the run is older than the new label
- PAD-37 (docs/smoke-tests.md:667), an empty pad under Preview as: blank; new since the tag
- DIAL-26 (docs/smoke-tests.md:1456), the slice spacing (renamed row): blank; id line changed since the tag. The Result opens with a date ("2026-10-21, pass ..."), which the standard reads as blank, and the run is older than the new label
- BUTTON-2 (docs/smoke-tests.md:1697), the button glow (renamed row): blank; id line changed since the tag. The Result opens with a date ("2026-10-21, pass ..."), which the standard reads as blank, and the run is older than the new label
- SKIN-38 (docs/smoke-tests.md:2623), a login with the addon off leaves the skin notice alone: blank; new since the tag
- FOREVER-29 (docs/smoke-tests.md:3078), Hyjal Summit and The Barrow Deeps, on WoW Forever: blank; new since the tag
- FADE-12 (docs/smoke-tests.md:3886), Tool window scale names the five windows: blank; new since the tag
- SREV-1 (docs/smoke-tests.md:4140), settings review: blank; new since the tag
- SREV-2 (docs/smoke-tests.md:4141), settings review: blank; new since the tag
- SREV-3 (docs/smoke-tests.md:4142), settings review: blank; new since the tag
- SREV-4 (docs/smoke-tests.md:4143), settings review: blank; new since the tag
- SREV-5 (docs/smoke-tests.md:4144), settings review: blank; new since the tag
- SREV-6 (docs/smoke-tests.md:4145), settings review: blank; new since the tag
- SREV-7 (docs/smoke-tests.md:4146), settings review: blank; new since the tag
- SREV-8 (docs/smoke-tests.md:4147), settings review: blank; new since the tag
- SREV-9 (docs/smoke-tests.md:4148), settings review: blank; new since the tag
- SREV-10 (docs/smoke-tests.md:4149), settings review: blank; new since the tag
- SREV-11 (docs/smoke-tests.md:4150), settings review: blank; new since the tag
- SREV-12 (docs/smoke-tests.md:4151), settings review: blank; new since the tag
- SREV-13 (docs/smoke-tests.md:4152), settings review: blank; new since the tag
- SREV-14 (docs/smoke-tests.md:4153), settings review: blank; new since the tag
- SREV-15 (docs/smoke-tests.md:4154), settings review: blank; new since the tag
- SREV-16 (docs/smoke-tests.md:4155), settings review: blank; new since the tag
- DBG-1 (docs/smoke-tests.md:4173), debug trace: blank; new since the tag
- DBG-2 (docs/smoke-tests.md:4174), debug trace: blank; new since the tag
- DBG-3 (docs/smoke-tests.md:4175), debug trace: blank; new since the tag
- DBG-4 (docs/smoke-tests.md:4176), debug trace: blank; new since the tag
- DBG-5 (docs/smoke-tests.md:4177), debug trace: blank; new since the tag
- DBG-6 (docs/smoke-tests.md:4178), debug trace: blank; new since the tag
- DBG-7 (docs/smoke-tests.md:4179), debug trace: blank; new since the tag
- DBG-8 (docs/smoke-tests.md:4180), debug trace: blank; new since the tag

Cleared: PAD-29 (:591), DIAL-45 (:1600), FOREVER-13 (:2953), FOREVER-16 (:2956), FADE-10 (:3870), FADE-11 (:3879).

## B11, hot paths

Base: 2.2.0-release (later than the newest capture, docs/perf-analysis/20261210-121720).

Changed, and run in normal play:

- modules/AutoThank.lua, the player's `UNIT_AURA` handler (5c31c6b8, 44c81e25). Out of combat each new buff now goes
  through `AT.Verdict` (:69) and `consider` (:264), which work out a reason and count it, with logging on or off. `onAura`
  (:379) has its two secret tests joined. The in-combat branch is unchanged: a flag and at most one queued diff.
- core/Compat.lua:842, `AuraCaster`, which that handler calls: it now returns a reason and the GUID as well.
- modules/Pad_Render.lua:337 and modules/Dial_Render.lua:544, the tooltip fills of a pad button and a dial slice
  (5c054fe6): each returns early when Show callout tooltips is off. With the switch on, the fill is as it was.

Not hot paths: the debug lines behind `NS.DebugEnabled()` (modules/AutoThank.lua:220, :418), the toast's
settings (read as a toast shows; its `OnUpdate` is unchanged), and the vendored diff, which adds or changes no `OnUpdate`,
event or client tooltip hook the addon uses.

The offline suite is green but does not stand in for the capture. The `thankAura` bucket was added after the last capture,
so no capture has measured this handler yet.

## B13, doc drift (report only)

- modules/AutoThank.lua:85: `AT.Accept` has had no caller in the addon since 5c31c6b8; only tests call it. Two comments
  in the same file are wrong since then: :38 ("AT.Accept runs on every UNIT_AURA") and :320 ("is offered when it passes
  AT.Accept"). `AT.Verdict` does both jobs now.

Checked and clean: relative links and anchors, file paths and line suffixes in docs and comments, the documentation map,
the case count (2406, and `--list` matches docs/test-cases.md), the 17 files over 1,000 lines and their sizes, the LibKa0s
version. Other functions that only tests call predate this release's docs sync, which listed them and asked about two;
both are gone. `Compat.IsForever` and `Emotes.Search` are documented as kept.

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
