# 05 — Summary (LibKa0s v1.132.0 -> v1.133.0)

The QuickComms re-vendor of the M6 minimize rollout (item RV133-QC).

- **Tag:** v1.132.0 -> v1.133.0 (`07813e50`, a local tag, pushed only at the run's finalize). The base comes from the `CLAUDE.md` provenance line and matches the last payload commit `714b6f6`. Step 0 reads `ok`. One tag in the range.
- **Per-file minors:** DebugLogWindow 5 -> 6. Every other file keeps its v1.132.0 constant. No cross-major skew. Kit revision 75, unchanged.
- **Span bundle:** none needed.
- **For free (class A):** LK-139, the debug console's stock minimize mark (Copy | Clear | minimize | settings | close) and its session fold to the title bar.
- **Contract blockers (3g):** none.
- **Icons:** `LibKa0s icons: all (icon browser).` kept; no icon removed; the 362 call-out sounds removed again (no `LibKa0s sounds:` line).
- **README credits:** unchanged, no icon set moved.
- **Re-pinned:** nothing; no suite here pins the console's title-bar offsets, order, minimum width or `MODULES.DebugLogWindow`. The bundled-version lines moved in `CLAUDE.md`, `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`.
- **Adopted / declined:** nothing offered. The Comms Pad's adoption of the stock mark is the run's MIN-QC item, in its own commits.
- **Gate:** `ka0s-bounded luacheck .` 0/0; `lua tests/run.lua` 2251 passed, 0 failed, 1 skipped (2252) on Retail and the same under `KA0S_KIT_CLIENT=forever`.
