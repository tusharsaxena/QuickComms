# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. Test kit 83 to 84. One library file moved, `ForeverDBCreatures.lua` 5 to 6.
- **For free:** nothing a player sees. The moved file is pruned here, so `libs/LibKa0s/` is unchanged; the kit is current.
- **Blockers:** none.
- **Declarations:** icons, sounds (none) and forever kept as they were. The prune removed no icon, the 362 files of the undeclared
  voice packs, and the ten Forever files: `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`,
  `Recipes.lua` and `RecipesForever.lua`. No TOC line changed.
- **README credits:** unchanged; the same three icon sets ship.
- **Adopted, declined, unreached:** nothing. There was no candidate.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua` and `lua tests/run.lua --jobs auto`, each on the Retail and the Forever profile: 2361 passed,
  0 failed, 1 skipped (the diagnostics case for an addon that opts out of logging). `luacheck` 0/0 in 207 files.
  `tools/seeds`: 17 passed.
