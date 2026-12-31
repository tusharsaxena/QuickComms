# 03 — Evidence: Ka0s Quick Comms

All commands ran from the repository root at `c86b09a`, today. "Default scope" is
`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

## E1. The gate

| Command | Result |
|---|---|
| `ka0s-bounded luacheck .` | `0 warnings / 0 errors in 211 files` |
| `ka0s-bounded lua tests/run.lua --jobs 4` | `2385 passed, 0 failed, 1 skipped, 2386 total` |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4` | the same totals |
| `ka0s-bounded lua tests/perf.lua` (three runs) | `budget: 75 checks, 0 over (factor 2)` |
| `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, 61,051 NLOC / 7,000 functions, average CCN 2.4, max 15; newest bundle `20261226-134107` measured `5606a16`, 62 commits behind HEAD |
| `python3 -m pytest -q tools/seeds` | `20 passed` |

Drift since that bundle (60,274 NLOC / 6,901 functions, max CCN 15): no function crossed a threshold.

## E2. Vendored library

`git archive v1.152.0` of the sibling LibKa0s, against `libs/LibKa0s` and `tests/_kit`:

- Ship folder: the only differences are files present in the library alone, the opt-in WoW Forever data files
  with their loader and `media/sounds`. `CLAUDE.md:50` declares `LibKa0s forever: no.` and there is no sounds line,
  so both are the declaration working.
- Test kit: identical, revision 84.
- `CLAUDE.md:48` is `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT).`; `:49` is
  `LibKa0s icons: all (icon browser).` `README.md` carries no such line, and credits all three icon sets.
- Majors looked up: 22, as `docs/ARCHITECTURE.md:57` says.

## E3. Line endings and packaging

`* text=auto eol=crlf` (`.gitattributes:26`) with both script carve-outs (`:36`, `:37`). The byte-count check of
line-endings-§7 over `git ls-files -z` (whole tracked set, nothing excluded) returns 0. Every tracked dev-only path
named by packaging is in `.pkgmeta`'s `ignore`.

## E4. File sizes

`wc -l` over the default scope: 0 files over 1,500, and 17 over 1,000. The largest are `tests/test_page_groups.lua`
1281, `tests/test_library.lua` 1274, `tests/wow_mock.lua` 1239, `tests/test_callout_popup.lua` 1239 and
`settings/Editors.lua` 1223. All 17 figures in `docs/ARCHITECTURE.md` match.

## E5. The disabled state

Scope of the census: the 99 authored `.lua` files the TOC loads.

- **Teardown.** `core/QuickComms.lua:48`: `for _, row in ipairs(NS.FEATURE_EVENTS) do QC:UnregisterEvent(row[1]) end`,
  then `NS.Bus:StandDown()`, then every module's step. `core/LifecycleSetup.lua:64-70` builds it on the
  library's latch with the `disabled` and `perf` holds. No draw gate was found.
- **Private registrations undone.** `modules/AutoThank.lua:356` (`AT.frame:UnregisterAllEvents()`),
  `modules/SendEngine.lua:472` and `core/SkinSetup.lua:515` (both `UnregisterEvent("PLAYER_REGEN_ENABLED")`).
- **Timers.** All are AceTimer handles with a cancel, for example `modules/Situation.lua:246` and
  `modules/Restrictions.lua:228`. The load list has no `C_Timer` call and no `hooksecurefunc`. The one gap is QC-50.
- **Suite.** `tests/test_disabled.lua`: step 1 `:272`, steps 2 to 4 `:280`, step 5 `:296`, step 6 `:303`, step 7
  `:345`, step 8 `:382`, step 9 `:435`, step 10 the latch cases from `:482`. Steps 3, 6 and 10 carry `red under`
  comments (`:288`, `:314`, `:483`).

**Checked by running it.** Cases were added to a scratch clone of this commit. Nothing was written to the
repository, and no result rests on the earlier bundle.

| Case | Measured |
|---|---|
| Login with `enabled` stored false | stood down, 0 registrations, **1 timer armed**; it fires with no write, print or shown frame |
| The same, with the notice claimed by another addon | **1 timer armed**; after it fires `skinNotice` is `1`, with **1 SavedVariables write** |
| Enabled login, then disabled before the two seconds pass | the timer is canceled; no write |
| Test mode on in a Mythic+ key, then disabled through the write seam | test mode off, 0 registrations; every earlier event fired anyway gives 0 writes and 0 prints. No pad or dial is left visible; what is left is unnamed event-host frames and the send cooldown's header, which has no art |
| Every reserved verb, bare `/qc`, `config`, `list`, `get`, `set`, `reset` while disabled | each answers normally; `lock`, `test` and `skin` print the one refusal line |
| `/qc disable` in combat | one registration left, `PLAYER_REGEN_ENABLED`; 0 after combat ends |
| `/qc set thank.scale 2` while disabled and in combat | 0 registrations and 0 timers; nothing is written when combat ends; `/qc enable` brings back 66 registrations |

## E6. Evidence per deviation

**QC-50.**

- `core/QuickComms.lua:169`: `if NS.Lifecycle then NS.Lifecycle:Set(NS.HOLD_DISABLED, not storedEnabled(self)) end`,
  and after it `:176`: `if NS.ScheduleSkinPicker then NS.ScheduleSkinPicker() end`. The stand-down has already
  run, so its `NS.HideSkinPicker()` (`:54`) cannot cancel a timer armed later.
- `core/SkinSetup.lua:670`: `if pickerTimer or not (NS.addon and NS.addon.ScheduleTimer) then return end`. No
  stood-down test. The delay is `:458`, `local PICKER_DELAY = 2`.
- The timer asks for the notice (`:638`, `notice.Ask()`). Stood down, the library records without showing:
  `libs/LibKa0s/OptionsSkinPickerQueue.lua:325`, `O.SkinNotice(nil, store, true)`.
- `docs/skins.md:152` says "nothing wakes after a stand-down to write `db.global.skinNotice`".
- `tests/test_disabled.lua:164` ("disabled 7") checks registrations at such a login and counts no timer.

**QC-51.** The nineteen sites of row DC-1 were each read again; one had moved, to `core/QuickComms.lua:100`. Three:

- `modules/Surfaces.lua:621`: `NS.Debug(tag, "%s shows %s", id, #plan.order > 0 and table.concat(plan.order, ",") or "nothing")`
- `modules/Situation.lua:135`: `NS.Debug(TAG, "%s -> %s/%s (%s)", prev and prev.content or "none", snap.content, snap.group, tostring(reason))`
- `modules/SendEngine.lua:430`: `NS.Debug(TAG_Q, "drained %s (%s)", #entries, tostring(cause))`

And three of the missing lines:

- `modules/AutoThank.lua:192`: `if not AT.Accept(aura, caster, settings, GetTime()) then return end`, with no trace.
- `modules/SendEngine.lua:428`: a failed held update goes to `NS.Print` only.
- `core/QuickComms.lua:149` registers `OnProfileDeleted`; `grep -n 'NS.Debug' core/QuickComms.lua` finds nothing in it.

## E7. Checks with nothing to file

- **Shared subsystems.** Each is a descriptor with a stub, not a missing feature: console
  (`core/DebugLogSetup.lua:11`), options (`settings/OptionsSetup.lua:11`), dispatcher (`settings/Slash.lua:80`),
  performance harness (`core/PerfSetup.lua:15`), test kit (`tests/_kit/`).
- **Private art.** `md5sum` over the 81 tracked media files, joined with `libs/LibKa0s/media/`: no match. The
  Blizzard textures are fallbacks behind `NS.Icon(...)`. The one control drawn as text, `modules/Pad_Render.lua:1062`
  (`c.qcText:SetText(down and "+" or "-")`), is used only when the library is absent.
- **New settings.** The eight added on 2026-12-31 are each in `docs/schema.md`, `docs/settings-panel.md`, the suites
  and the smoke sheet.
- **Section citations.** 117 distinct `filename-§N` citations over 251 live files (outside `libs/`, `tests/_kit/`, the
  quirks blocks and the frozen stores) all resolve, `options-ui-§36` now included.
- **README.** Title, badges, links, credits and *Reporting a bug* match documentation-§1; *Usage* is 900 words.
