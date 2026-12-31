# Ka0s Quick Comms: debug coverage, inventory (2026-12-31)

- **Standard:** v2.153.1
- **Evaluated:** 8ffc8bf13a358e71cdc2f651ca39de7f78d2de94
- **Clients:** Retail and WoW Forever (roster). One codebase; every row is for both.
- **LibKa0s:** v1.151.1, read from the vendored files.
- **Earlier bundles:** none.
- **Read in the standard:** `debug-logging` §4, §5, §8 to §10 and §14; `releasing-§2` B18 and W7.
- **Commit gate:** Retail and WoW Forever each 2417 passed, 0 failed, 1 skipped, in order and in parallel; luacheck 0 warnings,
  0 errors in 213 files; the seed tools' 20 tests pass.

Debug logging is off at every login and lasts one session (`NS.State.debug`).

## Flows and decision points

| Flow | Class | Where | Trace |
|---|---|---|---|
| F1 login: saved settings upgraded, built-in groups prepared | main | `core/Database.lua:156`, `modules/Library.lua:1175` | `[Init]`, `[Migrate]`, `[Launcher]`, `[Library] prepare` |
| F2 where you are and who you are with | main | `modules/Situation.lua:135` | `[Situation]`, on change, with the event |
| F3 which callouts fit, and which buttons can send | main | `modules/Surfaces.lua:900`, `modules/Surfaces.lua:158` | the groups each pad and dial shows; not the buttons that cannot send |
| F4 pads and dials built, redrawn, shown and hidden | main | `modules/Surfaces.lua:900`, `modules/Pad.lua:537`, `modules/Dial.lua:347` | `[Pad]`, `[Dial]`; not what hides a pad |
| F5 work held for combat and run afterwards | main | `modules/SendEngine.lua:404`, `modules/SendEngine.lua:421` | `[Queue]`, `[Pad] rebuild held`; not a held update that failed |
| F6 a press: sent, guarded, cooling down, dropped, or nothing to send | main | `modules/SendEngine.lua:716` | `[Send]`, `[Guard]`, `[Echo]`; not why nothing was sent |
| F7 a dial opened, turned and closed | main | `modules/Dial.lua:232`, `modules/Dial.lua:152` | `[Dial]` |
| F8 what the game allows now | main | `modules/Restrictions.lua:142` | `[RES]`, on change |
| F9 auto-thank: a buff to a toast to a thank-you | main | `modules/AutoThank.lua:190`, `modules/AutoThank_Toast.lua:156` | `[Thank]` for the caster, the button and the click; not the refusals |
| F10 a callout, group, pad or dial created, changed, deleted | main | `modules/Library.lua:44` | `[Library]`, without what was done or to which |
| F11 a setting written, a profile switched, copied, reset, deleted | main | `settings/Schema.lua:198`, `core/QuickComms.lua:104` | `[Set]`, `[Profile]`; not a deletion |
| F12 disabled and enabled | main | `core/LifecycleSetup.lua:69`, `modules/SendEngine.lua:499` | `[Lifecycle]`, `[Queue]` for a stand-down held for combat |
| F13 test mode, Preview as and the edit preview | minor | `modules/Preview.lua:66`, `modules/Preview.lua:268` | `[Pad]`; not a refusal in combat |
| F14 the settings pages, the callout editor and the skin picker | minor | `settings/CalloutPopup.lua:150`, `core/SkinSetup.lua:560` | `[TIMING]`; not an error caught while redrawing |

## The addon's own lines

| Tag | Where |
|---|---|
| `[Migrate]` | `core/Database.lua:156` |
| `[Profile]` | `core/QuickComms.lua:104` |
| `[Set]` | `core/QuickComms.lua:111`, `:119`, `:121`; `settings/Schema.lua:371` |
| `[Situation]` | `modules/Situation.lua:135` |
| `[RES]` | `modules/Restrictions.lua:142` |
| `[Library]` | `modules/Library.lua:44`, `:1175`; `modules/Library_Seed.lua:248` |
| `[Pad]` | `modules/Pad.lua:114`, `:117`, `:462`; `modules/Surfaces.lua:621`, `:726`, `:900`, `:1016`; `modules/Preview.lua:66`, `:268`, `:404` |
| `[Pads]` | `settings/SlashVerbs.lua:191` |
| `[Dial]` | `modules/Dial.lua:152`, `:232`, `:233`, `:244`, `:347`, `:448`; `modules/Surfaces.lua:621`; `modules/SendEngine.lua:312`, `:376` |
| `[Send]` | `modules/SendEngine.lua:146`, `:189`, `:203`, `:248`, `:671`, `:699`; also `:99` |
| `[Queue]` | `modules/SendEngine.lua:404`, `:430`, `:450`, `:480`, `:496`, `:499` |
| `[Guard]`, `[Echo]` | `modules/SendEngine.lua:518` |
| `[Thank]` | `core/Compat.lua:832`; `modules/AutoThank_Toast.lua:156`, `:250`; `modules/SendEngine.lua:752` |

The library writes `[Debug]`, `[Init]`, `[Cmd]`, `[Set]`, `[Launcher]`, `[Lifecycle]`, `[TIMING]`, `[Perf]` and `[Diag]` through the
sinks the addon passes it.

## The report's sections (`modules/Diagnostics.lua:225`)

| Section | What it prints |
|---|---|
| identity, settings | schema versions, profile, the holds; what differs from the defaults |
| registration, integrations | the events and those refused; the launcher, the skin |
| situation, restrictions | where you are and the inputs read; what the game allows now |
| library | the counts, and the groups that fit now |
| surfaces | the pads built, test mode and previews, the last rebuild, pads hidden or closed, each pad's groups |
| dials, bindings | each dial, its look and its rings; the keys |
| send | the buttons that can send, the held work, the guard, the cooldown, the echo counts |
| timing | how long opens took |
