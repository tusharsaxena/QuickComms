# Analysis: Retail seed validation, 2026-12-31 (build 12.1.7.71586)

The second run of `tools/seeds/seeds.py` on Retail, under `docs/validate-seeds.md`, as the seeds step
of the pre-release chain. It re-checks every id in `defaults/GameIds.lua` (`DUNGEONS`, `RAIDS`,
`CLASSES`, `SPECS`) and `defaults/GameIds_Instances.lua` (`INSTANCES`, `ARENAS`) against the live
Retail build on wago.tools (product `wow`, 12.1.7.71586). The last run was on 12.1.5.70783
(`docs/seed-research/2026-11-15-retail/`). Every candidate and flag was already ruled in
`tools/seeds/retail_rulings.json`, and no ruling was added or changed. `RULINGS.md` beside this file
lists each with its reason.

## What changed between the builds

Nothing that touches these lists:

| Check | Result on 12.1.7.71586 |
| --- | --- |
| Shipped ids checked | 281: 8 dungeons, 3 raids, 201 instances, 16 arenas, 13 classes, 40 specs |
| Ids the build has no row for | 0 |
| Map names that disagree with the comment | 0 |
| Ids whose instance type no longer fits the list | 0 |
| `INSTANCES` maps no journal entry names | 0 |
| Specs filed under the wrong class | 0 |
| Journal dungeons and raids not shipped | 0 |

The tables themselves moved, outside the lists' rules:

- `JournalInstance` is row for row the same (216 rows), so `INSTANCES` has nothing to gain.
- `Map` gained 14 rows. Five are party or raid maps, and none has a journal entry: 2865, 2866, 2867 and
  2911 (names starting `zz`) and 2910 Tales of the Storyteller. The rest are open-world maps and three
  scenarios (3059, 3060, 3061).
- `LFGDungeons` gained 12 rows. Four are on 2910 and one on 2865; the rest are on scenarios and shipped maps.
- `ChrSpecialization` gained four rows, all of class 15: 1492 Traveler, 1496 Witch, 1497 Slayer and
  1498 Inquisitor.

No list changed. `apply` wrote nothing; the only seed-file edit is the `RE-VALIDATED against` line in
the two headers. `tools/derive-gameids.py` on the same build also reports OK (236 map rows).

## What the run proposed

The same 17 candidates and 1 flag as the last run, all under standing rulings: arenas 559 and 562,
classes Adventurer and TRAVELER and the 13 `Initial` specs are rejected, and the `unlisted` flag on
3029 Keystone Dungeons is kept.

## What a later run should re-check

- **TRAVELER (class 15).** The ruling's reason says the class has no `ChrSpecialization` row. That was
  true on 12.1.5.70783 and is not on 12.1.7.71586. The rejection stands until the owner rules again;
  the question is saved as `SEED:retail:classes:TRAVELER`. The tool does not propose the four new
  specs, because it reads the specs of shipped classes only. Ruled later the same day, below.
- **2910 Tales of the Storyteller.** A raid map with dungeon finder rows and no journal entry. The
  header's rule leaves it out; a later build's journal entry would propose it.
- **3029 Keystone Dungeons, 757 Baradin Hold, the season lists and the in-game confirmation** (smoke
  checks IDS-1 and BG-2) stand as the 2026-11-15 analysis left them.

## The owner's ruling, later on 2026-12-31

The owner answered `SEED:retail:classes:TRAVELER`: keep leaving it out. The rejection now carries a
reason that is true of 12.1.7.71586: class 15 has specs of its own, but `CLASSES` holds the thirteen
regular classes and the data does not show it is a class a player chooses. It was recorded through
`seeds.py rule`, and `RULINGS.md` was written again. No list changed, and `apply` wrote nothing.
