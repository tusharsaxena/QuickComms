# Summary: LibKa0s v1.151.0 -> v1.151.1

- **Base:** v1.151.0, from the provenance line. Options 44 to 45, OptionsWidgets 50 to 51, OptionsSaveBox 1 to 2,
  WidgetsSaveBox 1 to 2. Test kit 84, unchanged.
- **For free:** the green look lasts its two seconds when a save draws the page again; a page's Defaults keeps unsaved
  text it did not reset; a refresh that changes nothing makes no garbage in a text box. The three upstream notes of the
  v1.151.0 bundle are answered by these and by `saveBox`.
- **Blockers:** none.
- **Adopted:** `row.saveBox = false` on the callout editor's *Name*, in the commit after the re-vendor. The box looks and
  works as before.
- **Declined, unreached:** nothing.
- **Declarations:** icons, sounds (none) and forever kept. The prune removed no icon, the 362 files of the undeclared
  voice packs, and the ten Forever files: `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`,
  `Recipes.lua` and `RecipesForever.lua`. No TOC line and no README credit changed.
- **Owed in game:** SAVE-7, new. SAVE-5 covers the callout editor's *Name* as it did.
- **Gate, at each of the two commits:** `lua tests/run.lua` with `--jobs 4` and `--jobs 1`, each on the Retail and the
  Forever profile: 2396 passed, 0 failed, 1 skipped (the diagnostics case for an addon that opts out of logging).
  `luacheck` 0/0 in 209 files. `tools/seeds`: 20 passed.
- **Open:** the tag is local until the library's release is pushed.
