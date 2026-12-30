# Quick Comms: release checklist, 2026-12-31 (check, standard v2.153.1)

Last release: 2.2.0-release (2026-12-26), 15 commits since. HEAD 10b504e on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty (record left out); after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on `feat/2026-12-30-pre-release` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:48 v1.150.0 = newest remote tag v1.150.0; the byte-identity test passes in the gate (B4) |
| releasing-§2.B3 | Standard reference is current | pass | TOC `X-Standard`, README badge and CLAUDE.md section present; both quirks stamps 2.153.1 = current |
| releasing-§2.B4 | Commit gate and four-suite battery | block | Gate at HEAD green: Retail 2361 passed, 0 failed, 1 skipped, and the same with `--jobs auto`; Forever 2361 passed, 0 failed, 1 skipped, both ways; luacheck 0 warnings / 0 errors in 207 files; `pytest tools/seeds` 17 passed. No battery for 2.3.0: `holds --step tests` says "the newest release battery, docs/automated-tests/20261226-134107, is for 2.2.0, which is already released". The chain stopped at the seeds step before it |
| releasing-§2.B5 | Interface numbers current | pass | QuickComms.toc 120107, 16001; both match the numbers this run was given as Live (`retail=120107 forever=16001`, read by the chain, not confirmed by the owner in the attempt file); 16001 is also clients-§1's; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, stamp 2.153.1 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:4096 (REL-LOAD-1): `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`. Both dates are before the 2.2.0-release tag's, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the last release | block | FADE-12 blank (docs/smoke-tests.md:3850, new since the tag). FADE-10 and FADE-11 are new and passed |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/QuickComms --state open --label bug` with `severity:critical` and with `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | schema unchanged since the tag (core/Database.lua:133, 26 steps at both); `window.toolScale` is a new key with a default |
| releasing-§2.B11 | Changed hot paths have a capture | n/a | no hot path changed since 2.2.0-release; see below |
| releasing-§2.B12 | Version named everywhere | owed | after the bump; TOC and README both read 2.2.0 today |
| releasing-§2.B13 | No doc drift outside the README | block | 13 places, listed below: QC-46 (11), QC-45 (1) and one new |
| releasing-§2.B14 | CurseForge page matches | owed | docs/curseforge.json exists; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | block | no release run for 2.3.0, so no `## Preview and simulation data` answer. The newest fix list, docs/test-sim/2026-12-26/03_FIX_LIST.md, has one P1 (TS-1), shipped fixed in 2.2.0 by 1ad3663 |
| releasing-§2.B16 | README passes wow-readme check | pass | no finding; Usage 900 words in 5 sub-sections, largest 209, configuration line README.md:126; Tests badge 2361 = docs/test-cases.md Total. Outline below |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-30/02_DEVIATIONS.md (against v2.153.1): 0 High, 0 Medium, 6 Low |
| releasing-§2.B18 | Log can explain a bug, no unsafe line | not evaluated | `holds --step debug`: "there is no debug coverage bundle yet"; the chain stopped before that step |
| releasing-§2.W1 | Older smoke debt | warn | 238 checks not cleared; by theme below |
| releasing-§2.W2 | Lesser bugs and enhancements | warn | no medium or low bug; 5 enhancements: #12 Rebuild Share, #10 Gray out Faded alpha while Fade is Never, #9 Separate keybindings for every pad and dial instance, #7 Re-evaluate whisper channels, #5 Callout keybind |
| releasing-§2.W3 | Screenshots older than the look | warn | newest screenshot commit 2026-12-27; 099fd64 (2026-12-28) adds a row to General > Window and lets the tool windows scale, 113e4bd words its tooltip. Pads and dials look the same. Showcase: captured at 350bc60 (2026-12-13), 47 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | player files changed (`pkgmeta.nothing_for_players` is false) |
| releasing-§2.W5 | Seed lists on the current build | warn | `seeds.py status`: Retail NEW 12.1.7.71586 (last ruled 12.1.5.70783); Forever NEW 1.60.1.71619 (last ruled 1.60.1.70938). The derive cannot run yet: tools/seeds/seeds.py:242 (SEED:tool:seeds.py:fetch_table) |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 6: QC-39 disabled-state test, QC-45 missing Fixed by design section, QC-46 outdated doc lines, QC-47 large-file watch list, QC-48 fades not registered, QC-49 Zoom default not registered |
| releasing-§2.W7 | Noisy debug output, small gaps | not evaluated | no debug coverage bundle (B18) |

Verdict: blocked by B4, B7, B8, B13, B15, B18, and 23 open questions that change files
Next: releasing-§4 step 1: rule on the open questions, SEED:tool:seeds.py:fetch_table first because it stopped the chain, then run `/dev-copilot:wow-pre-release` again.

## Open questions that hold the verdict

- QC-39
- QC-45
- QC-46
- QC-47
- QC-48
- QC-49
- SETTINGS:gap:modules/AutoThank_Toast.lua:toast
- SETTINGS:gap:core/Constants.lua:thank-thresholds
- SETTINGS:gap:modules/Pad.lua:send-sound
- SETTINGS:gap:modules/Pad_Render.lua:callout-tooltips
- SETTINGS:gap:docs/settings-panel.md:fixed-by-design
- SETTINGS:move:Pad/Header
- SETTINGS:words:General/Behavior
- SETTINGS:words:Groups/General
- SETTINGS:words:Pad/General
- SETTINGS:words:Pad/Layout
- SETTINGS:words:Pad/Icons
- SETTINGS:words:Dial/Layout and animation
- SETTINGS:words:Dial/Wheel
- SETTINGS:words:Dial/Paging
- SETTINGS:words:Dial/Text
- SETTINGS:words:Auto-thank/General
- SEED:tool:seeds.py:fetch_table

`SETTINGS:words:LibKa0s/composed rows` is open too, but it changes no file here and does not hold the verdict.

## B8, smoke checks new since the tag

- FADE-10 (docs/smoke-tests.md:3834): pass (owner-marked 2026-12-29)
- FADE-11 (docs/smoke-tests.md:3843): pass (owner-marked 2026-12-29)
- FADE-12 (docs/smoke-tests.md:3850): blank, new since the tag

## B11, hot paths

Base: 2.2.0-release (later than the newest capture, docs/perf-analysis/20261210-121720).

- The addon's own changed files (core/WidgetsSetup.lua, defaults/Profile.lua, settings/, locales/) hold a comment, a
  default and settings rows. No handler changed.
- No line of the vendored diff adds or changes an `OnUpdate` or registers an event. libs/LibKa0s/OptionsSkinPicker.lua
  has an `OnUpdate`, but the change is in `place`, which runs when the picker is shown.
- libs/LibKa0s/TooltipBlockRoles.lua gains tooltip-block helpers. The addon does not use that module.
- libs/LibKa0s/OptionsWidgets.lua and OptionsDefaultLine.lua work out a default sentence when a settings row is hovered.
  That is the settings panel, not a tooltip filled in play.
- libs/LibKa0s/PerfPanel.lua, DebugLog.lua and DebugLogWindow.lua apply a scale to debug windows on show.

## B13, doc drift (report only)

- docs/ARCHITECTURE.md:57: says LibKa0s v1.145.0 and eighteen majors; the tree has v1.150.0 and 22
- docs/module-map.md:5: says LibKa0s v1.145.0
- docs/known-limitations.md:328 and :330: say v1.145.0
- docs/midnight-quirks.md:383: says `## Interface: 120105, 16001`; the TOC has 120107
- DEPENDENCIES.md:35: says ForeverDB.lua and RecipesForever.lua are vendored; both are pruned (`LibKa0s forever: no`)
- docs/ARCHITECTURE.md:403: locales/enUS_Settings.lua 967 lines; it has 970
- docs/ARCHITECTURE.md:404: settings/Editors.lua 1221 lines; it has 1223
- docs/ARCHITECTURE.md:405: modules/Surfaces.lua 1092 lines; it has 1114
- docs/ARCHITECTURE.md:377: cites `performance` §13; the form is `performance-§13`
- docs/compat-layer.md:90: names `MarkerRights` as the caller of `EveryoneAssistant()`, but core/Compat.lua:760 reads the client API directly and nothing in the addon calls the shim (core/Compat.lua:742)
- docs/settings-panel.md: no closing `## Fixed by design` section (QC-45)

The first nine lines above are the eleven places of QC-46, and the missing section is QC-45. The
docs/compat-layer.md:90 row was found by this run. Checked and clean: file-path citations in comments and docs, the
documentation map in both directions, the 24 slash verbs, the case count (2361) and the sixteen files over 1,000 lines.
This was a targeted pass; the docs step has not run on this tree.

## B16, the README's Usage outline

| Sub-section | Words |
|---|---|
| (lead) | 0 |
| The Comms Pad | 157 |
| The Comms Dial | 141 |
| Groups and callouts | 192 |
| Test mode and Preview as | 172 |
| Skins and fades | 209 |
| (configuration line, README.md:126) | 29 |
| Total | 900 |

## W1, older smoke debt by theme

INSTALL 3, SLASH 2, PANEL 4, PROFILE 2, STATE 7, COMBAT 1, DIAG 4, DEGRADED 2, SEND 7, TOKEN 1, PAD 28, EDIT 34, PREVIEW 13, DIAL 41, LOOK 5, BUTTON 1, KEY 6, LAYOUT 4, LAYER 5, ICONS 6, ICON 7, ART 1, SHINE 3, BG 9, IDS 1, SKIN 10, ANIM 1, PLOOK 10, FSKIN 5, FOREVER 3, EMOTE 2, THANK 1, TIP 8, GLYPH 1. Every id is in facts.json, `smoke.older_open`.
