# 04 — Execution plan (LibKa0s v1.130.1 -> v1.131.0)

No candidate was adopted (`03_DECISIONS.md`). The run's one commit, `PF-RV-QC: re-vendor LibKa0s v1.131.0`, carries:

- `libs/LibKa0s/` copied whole from the tag (four files change: `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`); `tests/_kit/` copied whole too, unchanged (revision 74);
- the prune by the tag's `tools/prune-icons.lua`: every icon kept (`all (icon browser).`), the 362 call-out sound files the whole copy brings back removed again (no `LibKa0s sounds:` line);
- `CLAUDE.md:47` rolled to v1.131.0, with `CLAUDE.md:48`'s declaration kept;
- the bundled-version lines in `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:302` and `:304`, and `docs/module-map.md:5`;
- one pinned case for the owner's first-run ruling, `tests/test_skin_picker.lua` "a new profile's picker just closed leaves the client's default skin (PF-RV-QC)": a fresh profile booted on the client's real default (`clientSkin = true`), the real picker shown, its close control clicked, and the worn and stored skin asserted to be `forever` under the kit's Forever profile and `ka0s` under Retail. Its row in `docs/test-cases.md`;
- this bundle.

Gate: `ka0s-bounded luacheck .`, and `ka0s-bounded lua tests/run.lua` under the Retail and the `KA0S_KIT_CLIENT=forever` profiles, including `tests/test_vendor_sync.lua`.
