# 03 — Evidence: Ka0s Quick Comms

All commands ran from the repository root at `7dcb724`. "Default scope" is
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

## E1. The gate

| Command | Result |
|---|---|
| `ka0s-bounded luacheck .` | `0 warnings / 0 errors in 207 files` |
| `ka0s-bounded lua tests/run.lua` | `2361 passed, 0 failed, 1 skipped, 2362 total (16 shards)` |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | the same totals |
| `ka0s-bounded lua tests/perf.lua` | `budget: 75 checks, 0 over (factor 2)` |
| `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | `pass, 0 warnings (fun rate 0.00), 60349 NLOC / 6908 funcs, avg NLOC 8.0, avg CCN 2.5 (max 15)`; `newest bundle 20261226-134107 measured 5606a16, 22 commit(s) behind HEAD` |

The lint scope excludes `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`,
`docs/brainstorm/` and `_dev/`. There is no top-level `ignore`. **Not run:** the pytest suite of `tools/seeds`.

## E2. Vendored library

`git archive v1.150.0` of the sibling LibKa0s, against `libs/LibKa0s` and `tests/_kit`, line endings
normalized:

- Ship folder: the only differences are files present in the library alone: the opt-in WoW Forever data
  files with their loader, and the `media/sounds/callout` pack. `CLAUDE.md:50` declares `LibKa0s forever: no.`
  and there is no sounds line, so both are the declaration working.
- Test kit: identical.
- `CLAUDE.md:48` is `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.150.0 (MIT).`, followed by
  `LibKa0s icons: all (icon browser).` `README.md` carries no such line.
- 50 LibKa0s tags were vendored since the first re-vendor bundle; every one has a record.

## E3. Line endings and packaging

`* text=auto eol=crlf` with both script carve-outs. The byte-count check of line-endings-§7 over
`git ls-files -z` (whole tracked set, nothing excluded) returns 0.

## E4. File sizes

`wc -l` over the default scope: 0 files over 1,500. In the 1,000-1,500 band, 16:
`modules/Library.lua` 1494, `tests/test_page_groups.lua` 1444, `tests/test_callout_popup.lua` 1380,
`tests/test_library.lua` 1274, `tests/wow_mock.lua` 1239, `settings/Editors.lua` 1223,
`tests/test_autothank.lua` 1185, `modules/Surfaces.lua` 1114, `settings/SchemaMembers.lua` 1106,
`tests/test_pad.lua` 1076, `tests/test_skin_flip.lua` 1071, `modules/Pad_Render.lua` 1056,
`core/Compat.lua` 1050, `tests/test_database.lua` 1029, `tests/test_builtins.lua` 1024,
`settings/CalloutPopup.lua` 1013.

## E5. The disabled state

Scope: the 98 authored `.lua` files the TOC loads.

- **Teardown.** `core/QuickComms.lua:47-55`: `for _, row in ipairs(NS.FEATURE_EVENTS) do QC:UnregisterEvent(row[1]) end`,
  then `NS.Bus:StandDown()`, then every module's step. `core/LifecycleSetup.lua:61-64` builds it on the
  library's latch with the `disabled` and `perf` holds.
- **Private registrations undone.** `UNIT_AURA` at `modules/AutoThank.lua:349` (`AT.frame:UnregisterAllEvents()`);
  the held combat end at `modules/SendEngine.lua:472`; the picker's at `core/SkinSetup.lua:515`.
- **Timers.** All are AceTimer handles with a cancel, for example `modules/Situation.lua:246` and
  `modules/Restrictions.lua:228`. The load list has no `C_Timer` call.
- **Suite.** Steps 1 to 10 of `tests/test_disabled.lua`: `:266`, `:274`, `:290`, `:297`, `:339`, `:376`, `:412`,
  `:429` and `:477`. Steps 3, 6 and 10 carry `red under` comments (`:282`, `:308`, `:477`). Step 7 has the one gap, QC-39.

No draw gate was found.

## E6. Evidence per deviation

**QC-39.** `grep -n 'diagnostics' tests/test_disabled.lua` returns one line, `:121`:
`for _, verb in ipairs({ "help", "version", "list", "get enabled", "diagnostics", "profile", "perf" }) do`.
Step 7 adds every `NS.COMMANDS` name at `:348` (`if row[1] ~= "enable" then verbs[#verbs + 1] = row[1] end`),
bare. The two-word form is only at `tests/test_slash.lua:129`: `D.addon:OnSlashCommand("debug diagnostics")`.

**QC-45.** `grep -n '^## ' docs/settings-panel.md` lists 13 headings; the last two are
`:1009 ## Still to come` and `:1013 ## Dial > Layout and animation > Open and Close (#13)`. The file is 1,023 lines.

**QC-46.** Eleven places, grouped by line:

| Line | It says | The tree says |
|---|---|---|
| `docs/ARCHITECTURE.md:57` | `LibKa0s v1.145.0 payload, of which eighteen majors are wired` | v1.150.0, and 22 majors are looked up. The table below it omits Compat, Role, Sim and Stepper |
| `docs/module-map.md:5` | `LibKa0s v1.145.0` | v1.150.0 |
| `docs/known-limitations.md:328`, `:330` | `Quick Comms bundles LibKa0s v1.145.0`; `measures v1.145.0 only` | v1.150.0 |
| `docs/midnight-quirks.md:383` | `## Interface: 120105, 16001` | `QuickComms.toc:1` is `## Interface: 120107, 16001` |
| `DEPENDENCIES.md:35` | `ForeverDB.lua` and `RecipesForever.lua` `parse with the library and are never called` | Both files are pruned under `forever: no` |
| `docs/ARCHITECTURE.md:403` | `enUS_Settings.lua` 967 | 970 |
| `docs/ARCHITECTURE.md:404`, `:405` | `settings/Editors.lua` 1221, `modules/Surfaces.lua` 1092 | 1223, 1114 |
| `docs/ARCHITECTURE.md:377` | the rule cited as `performance` §13 | the form is `performance-§13` (documentation-§6) |

Major count: `grep -hoE 'LibStub\("LibKa0s-[A-Za-z]+-1.0"' -r core modules settings | sort -u | wc -l` returns 22.

**QC-47.** `docs/automated-tests/RESULTS.md:208`, `:209`, `:210` and `:212` each read "Accepted at three
consecutive release runs (1.0.0, 2.0.0, 2.1.0): owed a fix or a tracked deviation ID (anti-pattern #53)".
Reading the file at the release commits `81516a0`, `19403a1`, `cee4e73` and `3fa012b` (2.0.0, 2.1.0, 2.1.1, 2.2.0):

- accepted at all four: `core/Compat.lua`, `settings/SchemaMembers.lua`, `tests/test_autothank.lua`,
  `tests/test_library.lua`, `tests/test_pad.lua`, `tests/test_page_groups.lua`, `tests/test_skin_flip.lua`,
  `tests/wow_mock.lua`;
- accepted at the last three: `tests/test_builtins.lua`, `tests/test_database.lua`.

`:198` says of `modules/Library.lua` that "the peel is owed before the next feature lands in this file", and
`:206` marks `tests/test_callout_popup.lua` "Peel next".

**QC-48.**

- Dial: `docs/settings-panel.md:130-131`: "The Comms Dial keeps its own Open and Close animations (Dial →
  Layout and animation) and does not use the fade." The header shows itself from its secure snippet,
  `modules/Dial_Secure.lua:112` (`self:Show()`).
- Toast: `modules/AutoThank_Toast.lua:165`: "The library has no fade, so an unclicked toast fades here"; the
  ramp is `:189` and it is hooked at `:200` (`frame:HookScript("OnUpdate", fade)`). WidgetsFade has shipped since
  LibKa0s v1.134.0.
- Popup: `settings/CalloutPopup.lua:896` opens with `NS.FadeShow(Pop.catcher)`; `:830` closes with
  `if Pop.catcher then Pop.catcher:Hide() end`. The reason is in the comment at `:891-893` and in `docs/settings-panel.md:128-129`.
- The register (`docs/ARCHITECTURE.md:369` on) has no fade row.

**QC-49.** `defaults/Icons.lua:64` has `zoom = 0`; `settings/SchemaIcons.lua:132` has
`default = T.zoom, min = 0, max = D.ZOOM_MAX`. The reason is that Zoom also crops LibKa0s glyphs and raid
markers, which skinning-§11 keeps whole. The ruling is in `docs/revendor/2026-12-22-v1.138.0/06_REVIEW_ADDENDUM.md`:
"Zoom default stays 0: C1, ruled as written above." The register has no such row, and documentation-§3 counts
only the register. The draw-time floor is described at `modules/IconStyle.lua:38-45`.

## E7. Checks with nothing to file

- **Shared subsystems.** Each is a descriptor with a stub, not a missing feature: console
  (`core/DebugLogSetup.lua:11`), options (`settings/OptionsSetup.lua:11`), dispatcher (`settings/Slash.lua:80`),
  performance harness (`core/PerfSetup.lua:15`), test kit (`tests/_kit/`, revision 84).
- **Private art.** `md5sum` over `media/` and `libs/LibKa0s/media/` finds no texture of ours that the library
  ships. The Blizzard textures at `modules/Dial_Render.lua:53`, `:59`, `:62` and `modules/Pad_Render.lua:53`
  are fallbacks behind `NS.Icon(...)`; the catalog mark is used when the library is present (`:235`, `:380`).
- **Settings.** No hand-written media list, scroll-arrow reorder, key-binding capture or stock look
  (`stockDefault`). `OpenToCategory` has one call, a page jump (`settings/Editors.lua:1188`).
- **Display characters.** The non-ASCII characters in painted strings are the dashes, the ellipsis and the
  middle dot, all in localization-§7's safe set.
- **Section citations.** 124 distinct `filename-§N` citations (590 uses) over the 237 live files outside the
  frozen stores: every one resolves. The remaining `§N.M` forms outside the quirks blocks cite the addon's own
  design spec.
- **README.** Title, badge rows, links, credits and *Reporting a bug* match documentation-§1. The first
  *Usage* sub-section is *The Comms Pad*, the first thing a player meets in play; the 2026-12-26 check passed
  the same text.
- **Release 2.2.0.** The tag sits on its record commit `7ee130a`; the test bundle names 2.2.0; the record reads
  *ready*; local and remote tags agree.

## E8. Prior IDs closed

| ID | What closes it |
|---|---|
| QC-14 | Highest CCN is 15; all 16 band files have a disposition |
| QC-16, QC-31 | README's *Reporting a bug* is the fixed text |
| QC-32 | The probe stores under `global.probe`, moved by a schema step |
| QC-33 | The notice retry is an AceTimer (`core/SkinSetup.lua:624`), tested at `tests/test_disabled.lua:579` |
| QC-34 | `docs/forever-probes.md` exists and is registered |
| QC-35 | The register row is gone |
| QC-36 | The per-client table is in `docs/module-map.md:206`; the hub is 411 lines |
| QC-37 | The TOC line has its comment |
| QC-38 | `modules/SendEngine.lua:87`: "A secure-macro sender (events-frames-taint-§11)" |
| QC-40 | `Ed.TrackPicker` is gone, pinned by `tests/test_icon_browser.lua:224` |
| QC-41 | The trigger cell and the `.pkgmeta` comment are reworded |
| QC-42 | The stale lint stanza is gone |
| QC-44 | The closed issues are labeled done |
