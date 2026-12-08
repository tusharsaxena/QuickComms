# 05 — Summary (LibKa0s v1.124.1 -> v1.129.0)

Item RV-QuickComms of the 2026-12-08 collection sweep (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, milestone M6), with QCS-15.

- **Tag:** v1.124.1 -> v1.129.0 (`1e8cca11`), base from the `CLAUDE.md` provenance line, confirmed by the last payload commit `aa1ec69`. Step 0 reads `ok`; no base correction. Five tags in the range (v1.125.0 to v1.129.0), none vendored here before.
- **Per-file minors:** 46 constants moved and six files are new (`01_DELTA.md` 3c). No file removed, no `NEEDS_*` floor rises, no cross-major skew. Kit revision 68 -> 72.
- **Span bundle:** none; the Step 3h listing is empty.
- **For free (class A):** the secret-safe Toast, resize and drag-strip readers (LKA-25); the IconBrowser peel; LKA-7's unread receivers; kit 72's cheaper `M.__fire` and hook recorder.
- **Contract blockers (3g):** none in the documents. The first gate after the copy found three stub-parity gaps (Slash `PerfHeldLine`, Options `SkinNoticeArm`, the degraded skin facade's `Escape`), fixed in the re-vendor commit `d1b15f5`.
- **Icons:** `LibKa0s icons: all (icon browser).` kept. The prune removed no icon and the 362 call-out sounds the whole copy brought back (no `LibKa0s sounds:` line). No provenance split.
- **README credits:** unchanged (no icon set moved). No README provenance line, no dead stub mirror.
- **Re-pinned:** nothing; no suite pins a moved minor or `KIT_VERSION`, and the harness loads `LibKa0s.xml`. Bundled-version lines moved in `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`.
- **Adopted:** QCS-15, the icon browser's swatch picker left to the library (`7d61135`); `O.SkinNoticeArm` for the skin notice's combat retry (`d2f346b`); `O.TextRow{ gapBelow }` at the eight #127 sites (`fa0e8f6`); `O.Section{ gapAbove }` in the callout popup (`7ccc07d`).
- **Declined:** 13 rows in Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/QuickComms.md` (B5 to B15, C1, C2), no GitHub issue by the owner's ruling.
- **Skipped or unreached:** none.
- **Smoke (owner's to run):** EDIT-38, SKIN-37, LAYOUT-7 (new); PAD-27 still owed from PS-QC.
- **Gate (last commit):** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 190 files; `ka0s-bounded lua tests/run.lua` 2164 passed, 0 failed, 1 skipped (2165); the same under `KA0S_KIT_CLIENT=forever`, 2164 / 0 / 1; `python3 -m pytest -q tools/seeds` 17 passed; largest non-vendored Lua file `modules/Library.lua`, 1458 lines. `docs/test-cases.md` and the README badge read 2164.
