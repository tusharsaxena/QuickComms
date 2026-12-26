# Quick Comms: pre-release checklist, 2026-12-26

Standard v2.142.0 (fetched from raw.githubusercontent.com, master; the sibling `WowAddonStandards` checkout is clean at
10ff37b = `git ls-remote origin master`).
Run as `/dev-copilot:bump-version` Step 0b with `interface=120107`: B4 owed to Step 2, B12 to Step 4, B15 to Step 1b,
B14 to after the bump is merged and pushed.
Last release 2.1.0-release (2026-12-17), 59 commits since (46 without merges). HEAD 1ec5b6f on master.

This is the day's second run. The first pass at 1c1a81d (this morning) found B3, B6 and B16, cleared by a74fa05 and
c957da8; a pass at fabd562 found B13 (the Documentation map did not name `docs/pre-release-checklist/`), cleared by
a09913b. The bump's Step 2 then found three functions above CCN 15 and five perf budgets one API call over (the
TS3-1 edge check asking `InCombatLockdown()` out of combat); 1ec5b6f fixed both with no behavior change, and the
helper was re-run there (facts.json). This record is of the tree at 1ec5b6f, the tree the release battery
20261226-114034 measured.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | facts `branch`: master = default, dirty [] (record left out), behind 0 after `git fetch` (ahead 2: a09913b, 1ec5b6f, unpushed) |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:48 v1.142.0 = newest remote tag v1.142.0 |
| releasing-§2.B3 | Standard reference current | pass | three places present (QuickComms.toc:12, README badge, CLAUDE.md:6); docs/midnight-quirks.md:5 and docs/forever-quirks.md:11 stamped v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | owed — Step 2 | bump-version's battery decides both halves; commit gate not run here |
| releasing-§2.B5 | Interface numbers current | pass | QuickComms.toc:1 `120107, 16001`, shape matches roster `retail+forever`; Retail 120107 = the owner-confirmed Live number (`interface=120107`); Forever 16001 = clients-§1:18; badges 12.1.7 / 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | both expected files present, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:4069 REL-LOAD-1 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on/after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since last release | pass | 32 checks new since tag (PAD-36 among them, ruled passed in fabd562), `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/QuickComms --state open --label bug --label severity:critical` and `severity:high`: both `[]` |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: 26 steps at tag and HEAD (core/Database.lua:133), no migration file changed |
| releasing-§2.B11 | Changed hot paths have fresh capture | waived | owner waived for this release (asked 2026-12-26: "Waive B11 for QuickComms too"); the combat-edge capture stays owed. Would block: 1ad3663 (TS3-1) changes modules/Surfaces.lua:997-1002 `S.Request`, which now builds the surfaces in the caller's frame (`S.ApplyAll`) on the edge into combat, the PLAYER_REGEN_DISABLED path; newest capture docs/perf-analysis/20261210-121720 (f949c38, 2026-12-10) predates it |
| releasing-§2.B12 | Version named everywhere | owed — Step 4 | TOC and README top row still 2.1.0 |
| releasing-§2.B13 | No doc drift outside README | pass | report-only at a09913b: count claims (Tests 2356 = docs/test-cases.md:2801), the Documentation map against `git ls-files docs`, slash verbs in docs, the comment citations added since SD-FIN-10 (cd2f382; modules/Surfaces.lua's docs/test-sim/2026-12-26 resolves): no finding. The fabd562 pass's one finding (map without `docs/pre-release-checklist/`) fixed in a09913b. Re-read at 1ec5b6f: it adds local helpers and a comment in modules/Surfaces.lua, modules/Dial.lua and modules/Diagnostics.lua, and no doc claim moves |
| releasing-§2.B14 | CurseForge page matches repo | owed — after the bump | published (QuickComms.toc:13 id 1765410); docs/curseforge.json present at HEAD; `/dev-copilot:wow-update-curseforge-project apply` once the bump is merged and pushed |
| releasing-§2.B15 | Test and sim re-look | owed — Step 1b | asked and recorded by bump-version |
| releasing-§2.B16 | README passes wow-readme check | pass | 284 lines, no finding; Usage 5 sub-sections, max 209 words, total 900 (outline below); `/qc config` README.md:126, `/qc profile` README.md:97 |
| releasing-§2.W1 | Older smoke debt | warn | 238 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium/low: 0; enhancements 5: #12 Rebuild Share, #10 Gray out Faded alpha, #9 Separate keybindings per pad and dial, #7 whisper channels, #5 Callout keybind |
| releasing-§2.W3 | Screenshots older than the look | warn | last screenshot commit 2026-12-13; visual commits since: 309c34de (window titles), da057911 (icon art crop 0.08), 3c82a478 (editor lists pooled) |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

The fetched releasing-§2 lists B1 to B16 and W1 to W4, matching the command's descriptions: nothing retired or stale.

## B11, the files and the waiver

The own Lua files changed since the tag: core/CoreSetup.lua, core/DebugLogSetup.lua, core/Namespace.lua,
core/PerfSetup.lua, core/SkinSetup.lua, core/ToastSetup.lua, core/WidgetsSetup.lua, defaults/Icons.lua,
locales/enUS_Settings.lua, modules/AutoThank_Toast.lua, modules/Diagnostics.lua, modules/Dial.lua,
modules/IconStyle.lua, modules/Pad.lua, modules/Preview.lua, modules/PreviewWindow.lua, modules/Surfaces.lua and the
settings files.

- modules/Surfaces.lua `S.Request` (1ad3663, TS3-1): on the edge into combat (`NS.Restrictions.InCombat()` true while
  `NS.Compat.InCombat()` is not yet) the rebuild runs in this frame through `S.ApplyAll` instead of the stepped
  `S.Schedule`. That frame is the PLAYER_REGEN_DISABLED one, a combat event handler's path, so B11 would ask for a
  fresh capture. The owner waived B11 for nine addons this release; the lead extended the waiver to Quick Comms
  (2026-12-26) and flags it in the report.
- core/DebugLogSetup.lua: the long-frame watch's OnUpdate, debug-gated (libs/LibKa0s/DebugLogTiming.lua:209 sets it
  only while logging is on): n/a.
- The vendored files with a hot marker in the file carry none in their diff.
- The newest capture is docs/perf-analysis/20261210-121720 (f949c38, 2026-12-10).

## B16, the README check (wow-readme check, Steps 0 to 2, read-only)

| Rule | Result | Findings |
|---|---|---|
| Section order (item list) | pass | `## Auto-thank` (README.md:208) kept by the owner's ruling of 2026-12-10 |
| No logo image (#79) | pass | |
| H1 (item 1) | pass | README.md:1 `# Quick Comms (Retail and Forever)` |
| Badge row and keep-in-sync (item 2, #59) | pass | wow badges 12.1.7 / 1.60.1 match the TOC; Tests 2356/2356 = docs/test-cases.md:2801 Total; standard badge bare |
| Description and clients sentence (item 3) | pass | "Supports Retail and WoW Forever." before Screenshots |
| Usage: split, budgets, no lead | pass | 5 sub-sections, max 209 words (cap 300), total 900 (cap 1500) |
| Usage: first-run path, headings, prose | pass | |
| Usage: skin sentence | pass | `/qc skin` in Skins and fades |
| Usage: configuration line | pass | README.md:126, `/qc` (or `/qc config`) and `/qc help` (or `/quickcomms help`) |
| How it works (item 6) | pass | README.md:129 `## How the callouts work` |
| FAQ, Troubleshooting (items 7, 8) | pass | |
| Reporting a bug (item 9) | pass | fixed text, `/qc` |
| Issues (item 10) | pass | tusharsaxena/QuickComms/issues |
| Version History (item 11) | pass | top row 2.1.0 = TOC |
| Credits (item 12) | pass | last; Open Iconic, Phosphor, Game-icons with the authors and the modification note |
| No bundled-library inventory (#58) | pass | |
| No numbered lists, no angle-bracket placeholders | pass | the grep finds no candidate |
| README-side slash parity | pass | every player-facing NS.COMMANDS row (settings/Slash.lua:25) named; list/get/set/reset/resetall, perf, version and probe are left to help by the owner's ruling of 2026-12-26 |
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
