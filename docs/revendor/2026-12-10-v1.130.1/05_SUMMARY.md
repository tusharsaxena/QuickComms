# 05 — Summary (LibKa0s v1.130.0 -> v1.130.1)

The QuickComms re-vendor of the 2026-12-10 side-findings run.

- **Tag:** v1.130.0 -> v1.130.1 (`0fb3ee3e`, pushed). The base comes from the `CLAUDE.md` provenance line and matches the last payload commit `7af213a`. Step 0 reads `ok`, so there is no base correction. One tag in the range.
- **Per-file minors:** none moved. All 113 files in the tag's `LibKa0s.xml` keep their v1.130.0 constants, so there is no cross-major skew. `libs/LibKa0s/` is byte-identical after the copy and the prune. Kit revision 73 -> 74.
- **Span bundle:** none, because the Step 3h listing is empty.
- **For free (class A):** kit revision 74's perf-row predicate. This addon prints five columns (`tests/perf.lua:275`), and a five-column table renders exactly as it did under revision 73.
- **Contract blockers (3g):** none. No payload document moved. The kit's *What a consumer owes* asks for a `KIT_VERSION` re-pin, and there is no pin here (`tests/run.lua:138` passes `Kit.VERSION` through).
- **Icons:** `LibKa0s icons: all (icon browser).` was kept. The prune removed no icon. It did remove the 362 call-out sounds the whole copy brought back, since there is no `LibKa0s sounds:` line. No provenance split.
- **README credits:** unchanged, because no icon set moved. There is no README provenance line and no dead stub mirror.
- **Re-pinned:** nothing. The bundled-version lines moved in `CLAUDE.md`, `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`.
- **Adopted:** nothing, because the range adds no new library surface.
- **Declined:** nothing, and no issue was filed (this run makes no GitHub writes).
- **Skipped or unreached:** none.
- **Gate (the re-vendor commit):** `ka0s-bounded luacheck .` gave 0 warnings / 0 errors in 190 files. `ka0s-bounded lua tests/run.lua` gave 2180 passed, 0 failed, 1 skipped (2181), and `KA0S_KIT_CLIENT=forever` gave the same. The largest non-vendored Lua file is `modules/Library.lua` at 1458 lines, under the 1500 cap. The count did not move: `docs/test-cases.md` and the README badge both read 2180.
