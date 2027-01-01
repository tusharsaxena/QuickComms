# Ka0s Quick Comms: debug coverage, inventory (2027-01-01, third check)

- **Standard:** v2.154.0
- **Evaluated:** 574695d6821a31fd401c78fea33e5794b2422c9f
- **Clients:** Retail and WoW Forever (roster). One codebase; every row is for both.
- **LibKa0s:** v1.152.0, read from the vendored files.
- **Earlier bundles:** `docs/debug-coverage/2026-12-31/`, 13 rows, all built and closed; `docs/debug-coverage/2027-01-01/` and
  `docs/debug-coverage/2027-01-01-2/`, nothing to fix.
- **Code changed since the last check:** only `e72e4936`, which removed `AT.Accept` from `modules/AutoThank.lua`. Only the tests
  called it, and it wrote no debug line. `AT.Verdict` still makes the decision and `consider` still logs it. The rest of that
  commit in the file is comments. F9 and the file's debug lines were read again at this commit and have moved up six lines. The
  other rows are carried over from the second check, because no other addon code changed.
- **Read in the standard:** `debug-logging` §8, §9 and §14; `releasing-§2` B18 and W7. `debug-logging` has not changed since v2.151.0,
  so the rest is as the second check read it.
- **Commit gate:** Retail and WoW Forever each 2406 passed, 0 failed, 1 skipped, in order and with `--jobs 4`; luacheck 0 warnings,
  0 errors in 212 files; the seed tools' 20 tests pass.

Debug logging is off at every login and lasts one session (`NS.State.debug`).

## Flows and decision points

| Flow | Class | Where | Trace |
|---|---|---|---|
| F1 login: saved settings upgraded, built-in groups prepared | main | `core/Database.lua:156`, `modules/Library.lua:1204` | `[Init]`, `[Migrate]`, `[Launcher]`, `[Library] prepare` |
| F2 where you are and who you are with | main | `modules/Situation.lua:135` | `[Situation]`, on change, with the event |
| F3 which callouts fit, and which buttons can send | main | `modules/Surfaces.lua:626` | the groups each pad and dial shows, on change; the buttons that cannot send are in the report |
| F4 pads and dials built, redrawn, shown and hidden | main | `modules/Surfaces.lua:909`, `modules/Pad.lua:539`, `modules/Dial.lua:347` | `[Pad]` with what hides a pad, `[Dial]` |
| F5 work held for combat and run afterwards | main | `modules/SendEngine.lua:404`, `modules/SendEngine.lua:434` | `[Queue]` with each failure, `[Pad] rebuild held` |
| F6 a press: sent, guarded, cooling down, dropped, or nothing to send | main | `modules/SendEngine.lua:730` | `[Send]` with the reason, `[Guard]`, `[Echo]` |
| F7 a dial opened, turned and closed | main | `modules/Dial.lua:232`, `modules/Dial.lua:152` | `[Dial]` |
| F8 what the game allows now | main | `modules/Restrictions.lua:142` | `[RES]`, on change |
| F9 auto-thank: a buff to a toast to a thank-you | main | `modules/AutoThank.lua:225`, `modules/AutoThank_Toast.lua:157` | `[Thank]`: whether it listens, a verdict per new buff, the button and the click |
| F10 a callout, group, pad or dial created, changed, deleted | main | `modules/Library.lua:579` onward | `[Library]`, one line an act; a changed field is `[Set]` |
| F11 a setting written, a profile switched, copied, reset, deleted | main | `settings/Schema.lua:198`, `core/QuickComms.lua:100` | `[Set]`, `[Profile]` |
| F12 disabled and enabled | main | `core/LifecycleSetup.lua:69`, `modules/SendEngine.lua:504` | `[Lifecycle]`, `[Queue]` for a stand-down held for combat |
| F13 test mode, Preview as and the edit preview | minor | `modules/Preview.lua:67`, `modules/Preview.lua:270` | `[Pad]`, a refusal in combat included; a click on a previewed button is F6's `[Send]` line |
| F14 the settings pages, the callout editor and the skin picker | minor | `settings/CalloutPopup.lua:153`, `settings/Editors.lua:181` | `[TIMING]`; `[Cfg]` for an error caught while redrawing |

`docs/debug.md`, *Not traced on purpose*, lists five things that write no line and why. The owner agreed to it on 2026-12-31.

## The addon's own lines

| Tag | Where |
|---|---|
| `[Migrate]` | `core/Database.lua:156` |
| `[Profile]` | `core/QuickComms.lua:100`, `:125` |
| `[Set]` | `core/QuickComms.lua:107`, `:115`, `:117`; `settings/Schema.lua:371` |
| `[Situation]` | `modules/Situation.lua:135` |
| `[RES]` | `modules/Restrictions.lua:142` |
| `[Library]` | `modules/Library.lua:583`, `:629`, `:702`, `:717`, `:735`, `:752`, `:779`, `:792`, `:807`, `:907`, `:927`, `:951`, `:958`, `:979`, `:990`, `:1204`; `modules/Library_Seed.lua:248`; `modules/Variants.lua:181` |
| `[Pad]` | `modules/Pad.lua:115`, `:118`, `:465`, `:539`, `:773`; `modules/Surfaces.lua:626`, `:732`, `:909`, `:912`, `:1028`; `modules/Preview.lua:61`, `:67`, `:264`, `:270`, `:406` |
| `[Pads]` | `settings/SlashVerbs.lua:191` |
| `[Dial]` | `modules/Dial.lua:152`, `:232`, `:233`, `:244`, `:347`, `:448`; `modules/Surfaces.lua:626`; `modules/SendEngine.lua:312`, `:376` |
| `[Send]` | `modules/SendEngine.lua:99`, `:146`, `:189`, `:203`, `:248`, `:680`, `:730`, `:732` |
| `[Queue]` | `modules/SendEngine.lua:404`, `:431`, `:434`, `:455`, `:485`, `:501`, `:504` |
| `[Guard]`, `[Echo]` | `modules/SendEngine.lua:523` |
| `[Thank]` | `modules/AutoThank.lua:216`, `:223`, `:225`, `:234`, `:310`, `:415`, `:417`, `:419`; `modules/AutoThank_Toast.lua:157`, `:252`, `:332`; `modules/SendEngine.lua:639`, `:791` |
| `[Cfg]` | `settings/CalloutPopup.lua:153`, `:424`; `settings/Editors.lua:181`; `settings/Groups.lua:785` |

The library writes `[Debug]`, `[Init]`, `[Cmd]`, `[Set]`, `[Launcher]`, `[Lifecycle]`, `[TIMING]`, `[Perf]` and `[Diag]` through the
sinks the addon passes it.

## The report's sections (`NS.Diagnostics.Sections`, `modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| identity, settings | schema versions, profile, the holds; what differs from the defaults |
| registration, integrations | the events and those refused; the launcher, the skin |
| situation, restrictions | where you are and the inputs read; what the game allows now |
| library | the counts, and the groups that fit now |
| surfaces | the pads built, test mode and previews, the last rebuild, pads hidden or closed, each pad's groups and why it is hidden |
| dials, bindings | each dial, its look and its rings; the keys |
| send | the buttons that can send, the callouts that cannot by reason, the held work, the guard, the cooldown, the echo counts |
| thank | whether auto-thank listens and why not, its bounds, what waits, the buffs turned down by reason |
| timing | how long opens took |
