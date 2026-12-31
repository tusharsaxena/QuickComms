# Analysis: WoW Forever seed validation, 2026-12-31 (build 1.60.1.71619)

The second run of `tools/seeds/seeds.py` on WoW Forever, under `docs/validate-seeds.md`, as the seeds step
of the pre-release chain. It re-checks `defaults/GameIds_Clients.lua`'s `FOREVER_DUNGEONS`,
`FOREVER_RAIDS` and `FOREVER_CLASSES` against Forever's own tables on wago.tools (product `wowf`,
1.60.1.71619). The last run was on 1.60.1.70938 (`docs/seed-research/2026-11-15-forever/`). The bundle was
frozen first, the owner ruled on its two candidates the same day, and the rulings were then applied from
it without deriving again. `RULINGS.md` beside this file lists each with its reason.

## What changed between the builds

| Check | Result on 1.60.1.71619 |
| --- | --- |
| Shipped ids checked | 51: 30 dungeons, 12 raids, 9 class tokens |
| Map ids the build has no row for | 0 |
| Map names that disagree with the comment | 0 |
| Instance types that no longer fit the list | 0 |
| Shipped maps the group finder stopped listing | 0 |
| Party or raid maps the group finder lists that are not shipped | 2 |
| Arena maps (D4) | 0 |

- `Map` went from 78 rows to 81: 2981 Hyjal Summit and 3052 The Barrow Deeps, both raids, and 3049
  Archimonde's Fall, a dungeon. One row changed, a flag on 30 Alterac Valley.
- `GroupFinderActivity` went from 114 rows to 116: 1987 on 2981 and 1988 on 3052.
- `ChrClasses` is row for row the same (9 rows).

## What the run proposed

Two candidates and no flags. The owner accepted both on 2026-12-31:

| Id | Name | Evidence | Ruled |
| --- | --- | --- | --- |
| 2981 | Hyjal Summit | Raid map (instance type 2); group finder activity 1987, 20 players, level 60 | accept |
| 3052 | The Barrow Deeps | Raid map (instance type 2); group finder activity 1988, 10 players, level 60 | accept |

The list's own rule admits them: `FOREVER_RAIDS` is every raid map the group finder lists (D5).
`FOREVER_RAIDS` is now 14 raids, and Forever's `INSTANCES`, the two lists together, 44 places.
`tests/test_gameids.lua` has their two `FOREVER_MAPS` rows, and `tools/derive-gameids.py --forever` reports OK
on the same build (47 map rows). Its `FOREVER_BUILD` moved from 1.60.1.70862 to this build.

## What a later run should re-check

- **Whether the two raids are open.** The tables show that they exist, not that a player can enter them.
  Both activities carry a player condition (159337 and 159338), so the client may hide them from a
  character that does not meet it. Smoke check FOREVER-29 reads their names in game.
- **3049 Archimonde's Fall.** A dungeon map the group finder does not list, so D5 leaves it out. A later
  build that lists it would propose it.
- **Other maps the group finder does not list** (Caverns of Time 269, Emerald Dream 169, the party-typed
  Naxxramas 2921, Manor Mistmantle 3109 and others) stand as the 2026-11-15 analysis left them.
