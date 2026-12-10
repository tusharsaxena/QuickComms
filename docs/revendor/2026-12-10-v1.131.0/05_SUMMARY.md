# 05 — Summary (LibKa0s v1.130.1 -> v1.131.0)

The QuickComms re-vendor of the 2026-12-10 perf findings remediation (item PF-RV-QC).

- **Tag:** v1.130.1 -> v1.131.0 (`1eb4f011`, a local tag, pushed only at the run's finalize). The base comes from the `CLAUDE.md` provenance line and matches the last payload commit `4646caa`. Step 0 reads `ok`, so there is no base correction. One tag in the range.
- **Per-file minors:** TooltipBlock 2 -> 3, OptionsSkinPicker 12 -> 13, OptionsSkinPickerQueue 2 -> 3, Perf 17 -> 18. Every other file keeps its v1.130.1 constant. No cross-major skew. Kit revision 74, unchanged.
- **Span bundle:** none.
- **For free (class A):** Perf 18's `(no bucket fired)` line under an empty bucket table; OptionsSkinPicker 13's close settle, which changes nothing here because `NS.SkinChoice` already answers the client's default skin on a new profile (WoW Forever on Forever, Ka0s Default on Retail), so a first-run close already left it worn and stored. A new case in `tests/test_skin_picker.lua` pins that on both kit profiles. TooltipBlock 3 does not reach this addon (not consumed).
- **Contract blockers (3g):** none. No `__Attach*` member, and `spec.get` already answers `DefaultSkin()` for a new profile, which the library's document names as the no-change case.
- **Icons:** `LibKa0s icons: all (icon browser).` was kept. The prune removed no icon. It removed the 362 call-out sounds the whole copy brought back, since there is no `LibKa0s sounds:` line. No provenance split.
- **README credits:** unchanged, because no icon set moved. There is no README provenance line and no dead stub mirror.
- **Re-pinned:** nothing (no suite pins a minor or `KIT_VERSION`). The bundled-version lines moved in `CLAUDE.md`, `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`.
- **Adopted:** nothing that needs a host change.
- **Declined:** TooltipBlock `perfParent` / the TooltipBlock major (not applicable: no tooltip block here). Not filed: this run makes no GitHub writes.
- **Skipped or unreached:** none.
- **Gate (the re-vendor commit):** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 190 files. `ka0s-bounded lua tests/run.lua` 2182 passed, 0 failed, 1 skipped (2183) on Retail, and the same under `KA0S_KIT_CLIENT=forever`. The largest non-vendored Lua file is `modules/Library.lua` at 1458 lines, under the 1500 cap.
