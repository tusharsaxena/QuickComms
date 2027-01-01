# Summary: LibKa0s v1.151.1 -> v1.152.0

- **Base:** v1.151.1, from the provenance line. Options 46, OptionsWidgets 52, WidgetsSaveBox 3, OptionsSaveBox gone. Test
  kit 84, unchanged.
- **Taken out:** what `01_DELTA.md` lists under the contract changes, with `tests/test_save_boxes.lua` (34 cases), its bench,
  the profile case about unsaved text and the smoke rows SAVE-1 to SAVE-7, none of which had been run.
- **Adopted, declined:** nothing.
- **Declarations:** no TOC line and no README credit changed.
- **Owed in game:** EDIT-22 and LAYOUT-6, whose refused text goes back to the stored value again.
- **Gate:** `lua tests/run.lua` 2385 passed, 0 failed, 1 skipped on the Retail and the Forever profile sharded, and serial
  on Retail. `luacheck` 0/0 in 211 files. `tests/perf.lua`: 75 budget checks, 0 over. Highest complexity 15.
  `tools/seeds`: 20 passed.
- **Open:** the tag is local until the library's release is pushed.
