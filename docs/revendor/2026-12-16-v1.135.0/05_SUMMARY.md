# 05 — Summary (LibKa0s v1.134.0 -> v1.135.0)

The QuickComms re-vendor of owner feedback round 8b (item R8B-RV1).

- **Tag:** v1.134.0 -> v1.135.0 (`ec4c6d03`, a local tag, pushed only at the run's finalize). The base
  comes from the `CLAUDE.md` provenance line and matches the last payload commit `652e03b`. Step 0 reads
  `ok`.
- **Per-file minors:** Core 21 -> 22, Widgets 32 -> 33, WidgetsHeader 6 -> 7, OptionsComposeMaster 3 -> 4.
  No cross-major skew. Kit revision 76, unchanged.
- **Span bundle:** none needed.
- **For free (class A):** the Lock frame row's plain tooltip now reads "Stop the frame being dragged or
  resized." (the library's one sentence; this addon's pads and dial are not resizable).
- **Contract blockers (3g):** none. No Core-table stub here owes `SyncResizeGrips`; no suite pinned a
  moved minor or the old sentence.
- **Icons:** `LibKa0s icons: all (icon browser).` kept; no icon removed; the 362 call-out sounds removed
  again (no `LibKa0s sounds:` line).
- **README credits:** unchanged, no icon set moved.
- **Standard:** v2.134.0. The TOC `X-Standard`, the README badge and the CLAUDE.md compliance section
  carry no version and are current; both vendored quirks catalogs are unchanged since v2.133.0 and their
  markers are restamped.
- **Adopted:** nothing; R8B-GRIP is skipped because this addon builds no resize grip of its own (no
  `MakeResizable` call, no `W.Footer` `opts.resize`, no `W.Fold`).
- **Gate (the copy's commit):** `ka0s-bounded luacheck .` 0/0 in 206 files; `lua tests/run.lua` 2303
  passed, 0 failed, 1 skipped (2304) on Retail and the same under `KA0S_KIT_CLIENT=forever`;
  `python3 -m pytest -q tools/seeds` 17 passed.
