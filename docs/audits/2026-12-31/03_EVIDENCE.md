# 03 — Evidence: Ka0s Quick Comms

All commands ran from the repository root at `b5a23d7`, today. "Default scope" is
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

## E1. The gate

| Command | Result |
|---|---|
| `ka0s-bounded luacheck .` | `0 warnings / 0 errors in 209 files` |
| `ka0s-bounded lua tests/run.lua --jobs 4` | `2396 passed, 0 failed, 1 skipped, 2397 total` |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4` | the same totals |
| `ka0s-bounded lua tests/perf.lua` (four runs) | `budget: 75 checks, 0 over (factor 2)` each time |
| `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | `pass, 0 warnings (fun rate 0.00), 60829 NLOC / 6995 funcs, avg NLOC 8.0, avg CCN 2.4 (max 15)`; `newest bundle 20261226-134107 measured 5606a16, 36 commit(s) behind HEAD` |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | `20 passed` |

The lint scope excludes `libs/`, `tests/_kit/` and the frozen record folders. There is no top-level `ignore`.

## E2. Vendored library

`git archive v1.151.1` of the sibling LibKa0s, against `libs/LibKa0s` and `tests/_kit`, line endings
normalized:

- Ship folder: the only differences are files present in the library alone: the opt-in WoW Forever data
  files with their loader, and the `media/sounds/callout` packs. `CLAUDE.md:50` declares `LibKa0s forever: no.`
  and there is no sounds line, so both are the declaration working.
- Test kit: identical, revision 84.
- `CLAUDE.md:48` is `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.151.1 (MIT).`, followed by
  `LibKa0s icons: all (icon browser).` `README.md` carries no such line.
- 52 LibKa0s tags were vendored since the first re-vendor bundle; every one has a record.

## E3. Line endings and packaging

`* text=auto eol=crlf` (`.gitattributes:26`) with both script carve-outs (`:36`, `:37`). The byte-count check of
line-endings-§7 over `git ls-files -z` (whole tracked set, nothing excluded) returns 0. Every dev-only path
named by packaging that this checkout tracks is in `.pkgmeta`'s `ignore`.

## E4. File sizes

`wc -l` over the default scope: 0 files over 1,500. In the 1,000-1,500 band, 16:
`modules/Library.lua` 1494, `tests/test_page_groups.lua` 1444, `tests/test_callout_popup.lua` 1380,
`tests/test_library.lua` 1274, `settings/Editors.lua` 1246, `tests/wow_mock.lua` 1239,
`tests/test_autothank.lua` 1185, `modules/Surfaces.lua` 1114, `settings/SchemaMembers.lua` 1111,
`tests/test_pad.lua` 1076, `tests/test_skin_flip.lua` 1071, `modules/Pad_Render.lua` 1056,
`core/Compat.lua` 1050, `tests/test_database.lua` 1029, `tests/test_builtins.lua` 1024,
`settings/CalloutPopup.lua` 1014.

## E5. The disabled state

Scope of the census: the 98 authored `.lua` files the TOC loads.

- **Teardown.** `core/QuickComms.lua:48-50`: `for _, row in ipairs(NS.FEATURE_EVENTS) do QC:UnregisterEvent(row[1]) end`,
  then `NS.Bus:StandDown()`, then every module's step. `core/LifecycleSetup.lua:61-70` builds it on the
  library's latch with the `disabled` and `perf` holds. No draw gate was found.
- **Private registrations undone.** `UNIT_AURA` at `modules/AutoThank.lua:349` (`AT.frame:UnregisterAllEvents()`);
  the held combat end at `modules/SendEngine.lua:472`; the picker's at `core/SkinSetup.lua:515`.
- **Timers.** All are AceTimer handles with a cancel, for example `modules/Situation.lua:246` and
  `modules/Restrictions.lua:228`. The load list has no `C_Timer` call. The one gap is QC-50.
- **Suite.** Steps 1 to 10 of `tests/test_disabled.lua`: `:266`, `:274`, `:290`, `:297`, `:339`, `:376`, `:412`,
  `:429` and `:477`. Steps 3, 6 and 10 carry `red under` comments (`:282`, `:308`, `:477`). Step 7 has the gap of QC-39.

**Checked by running it**, because a clean result here has been wrong before. Three cases were added to a scratch
clone of this commit (nothing was written to the repository):

| Case | Measured |
|---|---|
| Login with `enabled` stored false and the notice claimed by another addon | stood down; **1 timer armed**; after it fires, `skinNotice` is `1` and **1 SavedVariables write** is recorded |
| Test mode, the preview window and the callout popup all open, then disabled through the write seam | stood down; 0 registrations; every pad, dial, popup and preview frame hidden; left over are the two harmless items in `02_DEVIATIONS.md` *Observations* |
| `diagnostics`, `debug diagnostics`, `config`, `set`, `reset`, `debug on`, `debug off` while disabled | each answers; `debug diagnostics` prints `Diagnostic report written to the debug console: 60 lines.` |

## E6. Evidence per deviation

**QC-39.** `grep -n 'diagnostics' tests/test_disabled.lua` returns one line, `:121`:
`for _, verb in ipairs({ "help", "version", "list", "get enabled", "diagnostics", "profile", "perf" }) do`.
Step 7 adds every `NS.COMMANDS` name at `:348` (`if row[1] ~= "enable" then verbs[#verbs + 1] = row[1] end`),
bare. The two-word form is only at `tests/test_slash.lua:129`: `D.addon:OnSlashCommand("debug diagnostics")`.

**QC-45.** `grep -n '^## ' docs/settings-panel.md`: the last two are
`:1034 ## Still to come` and `:1038 ## Dial > Layout and animation > Open and Close (#13)`. The file is 1,048 lines.

**QC-46.** Thirteen places, grouped by line:

| Line | It says | The tree says |
|---|---|---|
| `docs/ARCHITECTURE.md:57` | `LibKa0s v1.145.0 payload, of which eighteen majors are wired` | v1.151.1, and 22 majors are looked up. The table below it omits Compat, Role, Sim and Stepper |
| `docs/module-map.md:5` | `LibKa0s v1.145.0` | v1.151.1 |
| `docs/known-limitations.md:328`, `:330` | `Quick Comms bundles LibKa0s v1.145.0`; `measures v1.145.0 only` | v1.151.1 |
| `docs/midnight-quirks.md:383` | `## Interface: 120105, 16001` | `QuickComms.toc:1` is `## Interface: 120107, 16001` |
| `DEPENDENCIES.md:35` | `ForeverDB.lua` and `RecipesForever.lua` `parse with the library and are never called` | Both files are pruned under `forever: no` |
| `docs/ARCHITECTURE.md:404` | `enUS_Settings.lua` 967 | 970 |
| `docs/ARCHITECTURE.md:405` | `settings/Editors.lua` 1221, `settings/SchemaMembers.lua` 1106 | 1246, 1111 |
| `docs/ARCHITECTURE.md:406`, `:407` | `modules/Surfaces.lua` 1092, `settings/CalloutPopup.lua` 1013 | 1114, 1014 |
| `docs/ARCHITECTURE.md:378` | the rule cited as `performance` §13 | the form is `performance-§13` (documentation-§6) |

Major count: `git grep -hoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' -- core defaults modules settings | sort -u | wc -l`
returns 22.

**QC-47.** `docs/automated-tests/RESULTS.md:208`, `:209`, `:210` and `:212` each read *Accepted* and say they are owed
a fix or a tracked deviation ID. The file has not changed since the previous audit, whose count over the four release
commits stands: eight files accepted at all four, and `tests/test_builtins.lua` and `tests/test_database.lua` at
the last three. `:198` marks `modules/Library.lua` "Peel next", and so does `:206` for `tests/test_callout_popup.lua`.

**QC-48.**

- Dial: `docs/settings-panel.md:155-156`: "The Comms Dial keeps its own Open and Close animations (Dial →
  Layout and animation) and does not use the fade." The header shows itself from its secure snippet,
  `modules/Dial_Secure.lua:112` (`self:Show()`).
- Toast: `modules/AutoThank_Toast.lua:165`: "The library has no fade, so an unclicked toast fades here"; the
  ramp is `:189` and it is hooked at `:200` (`frame:HookScript("OnUpdate", fade)`).
- Popup: `settings/CalloutPopup.lua:897` opens with `NS.FadeShow(Pop.catcher)`; `:831` closes with
  `if Pop.catcher then Pop.catcher:Hide() end`. The reason is in the comment at `:892-894`.
- The register (`docs/ARCHITECTURE.md:370` on) has no fade row.

**QC-49.** `defaults/Icons.lua:64` has `zoom = 0`; `settings/SchemaIcons.lua:132` has
`default = T.zoom, min = 0, max = D.ZOOM_MAX`. The ruling is in
`docs/revendor/2026-12-22-v1.138.0/06_REVIEW_ADDENDUM.md`. The register has no such row, and documentation-§3
counts only the register.

**QC-50.**

- `core/QuickComms.lua:171`: `if NS.Lifecycle then NS.Lifecycle:Set(NS.HOLD_DISABLED, not storedEnabled(self)) end`,
  and after it `:178`: `if NS.ScheduleSkinPicker then NS.ScheduleSkinPicker() end`. The stand-down has already
  run, so its `NS.HideSkinPicker()` (`:54`) cannot cancel a timer armed later.
- `core/SkinSetup.lua:670-671`: `if pickerTimer or not (NS.addon and NS.addon.ScheduleTimer) then return end`, then
  `pickerTimer = NS.addon:ScheduleTimer(function()`. No stood-down test. The delay is 2 seconds (`:458`).
- The timer runs `NS.MaybeShowSkinPicker`, which asks for the notice first (`:638`, `notice.Ask()`). Stood down, the
  library records without showing: `libs/LibKa0s/OptionsSkinPickerQueue.lua:325`, `O.SkinNotice(nil, store, true)`.
- `docs/skins.md:151-152` says "nothing wakes after a stand-down to write `db.global.skinNotice`", which this
  path contradicts.

## E7. Checks with nothing to file

- **Shared subsystems.** Each is a descriptor with a stub, not a missing feature: console
  (`core/DebugLogSetup.lua:11`), options (`settings/OptionsSetup.lua:11`), dispatcher (`settings/Slash.lua:80`),
  performance harness (`core/PerfSetup.lua:15`), test kit (`tests/_kit/`).
- **Private art.** `md5sum` over the 81 tracked files of `media/` outside `media/screenshots/`, joined with
  `libs/LibKa0s/media/`: no match. The textures are the dial's and the shines' own. The Blizzard textures at
  `modules/Dial_Render.lua:59` and `modules/Pad_Render.lua:53` are fallbacks behind `NS.Icon(...)`; the catalog
  mark is used when the library is present (`:235`, `:577` and `:380`).
- **Settings.** No hand-written media list, key-binding capture or stock look. `OpenToCategory` has one call, a page
  jump (`settings/Editors.lua:1211`).
- **Section citations.** 112 distinct resolving `filename-§N` citations over the 240 live files outside `libs/`,
  `tests/_kit/`, the quirks blocks and the frozen stores. The one that does not resolve is `options-ui-§36`, explained in
  `02_DEVIATIONS.md`.
- **README.** Title, badge rows, links, credits and *Reporting a bug* match documentation-§1; *Usage* is 900 words.
- **Prior IDs.** The closed list of `docs/audits/2026-12-30/03_EVIDENCE.md` E8 was not re-opened by any change since.
