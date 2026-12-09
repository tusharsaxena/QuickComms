# 05 — Summary (LibKa0s v1.129.0 -> v1.130.0)

The QuickComms re-vendor of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, P4).

- **Tag:** v1.129.0 -> v1.130.0 (`b59690cd`, pushed), base from the `CLAUDE.md` provenance line, confirmed by the last payload commit `d1b15f5`. Step 0 reads `ok`; no base correction. One tag in the range.
- **Per-file minors:** eleven constants moved (Callout 8, WaypointArrow 4, Options 41, OptionsWidgets 48, OptionsFlow 4, OptionsHeader 2, OptionsCompose 22, OptionsComposeMaster 2, Sim 8, SimPanel 13, SimPanelRender 6; `01_DELTA.md` 3c). No file added or removed, no `NEEDS_*` floor rises, no cross-major skew. Kit revision 72 -> 73.
- **Span bundle:** none; the Step 3h listing is empty.
- **For free (class A):** the composed Test mode row's `default = false`; the skin tooltips naming *the General page > Skin* on every composed Font block; kit 73's secret installers and the prose gate's three skipped stores (the Documentation map already named `docs/test-sim/` and `docs/settings-rework/`); the corrected Sim document (not a Sim host here).
- **Contract blockers (3g):** none in the documents. OptionsFlow minor 4's stray-row report was measured headless over 5 sub-pages and 19 tabs: 0 reports, against a planted control that reported 1. The first gate after the copy found one stub-parity gap, the Options helpers stub's `RefuseInCombat`, fixed in the re-vendor commit `7af213a` with a real stub answering false.
- **Icons:** `LibKa0s icons: all (icon browser).` kept. The prune removed no icon and the 362 call-out sounds the whole copy brought back (no `LibKa0s sounds:` line). No provenance split.
- **README credits:** unchanged (no icon set moved). No README provenance line, no dead stub mirror.
- **Re-pinned:** nothing; no suite pins a moved minor or `KIT_VERSION`. Bundled-version lines moved in `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`. The kit's new prose self-test moved the count to 2173.
- **Adopted:**
  - B1, `O.RefuseInCombat` on the delete and panel Reset all confirmations, press and Yes, with `/qc resetall` keeping its own rule (`49c9128`).
  - B4, the composer's own Test mode default carrying Reset all (`e1b3357`).
  - B3, the test-mode sample toast's line led by the localized TEST (`3d89d1d`).
  - B2, the Groups band drawn in `O.PageHeader{ layout = "Flow" }`'s group (`6730a59`).
- **Declined:**
  - B5, composer `needs`: not now, side-findings `QuickComms.md` `RV130-1` (low).
  - B6, `Section{ parent }`: never.
  - B7, Sim `panel.close = "session"`: never.
  - Callout 8 and WaypointArrow 4: never, both class C.

  No GitHub issue was filed: the run lead's ruling makes this run write none.
- **Not library candidates:** GAPS.md's G-17 (Preview as and the edit preview owe the amber TestStrip) and G-19 (the pad header comment's KickCD citation) are recorded as side-findings `RV130-2` (medium) and `RV130-3` (low) for the standards follow-through.
- **Standards follow-through:** G-17 and G-19 were closed after this re-vendor, in `210b926` and `077eaeb`, and the standard reference moved to v2.129.0 in `ab09627`; the per-cluster outcomes are in `06_GAPS_FOLLOWTHROUGH.md`.
- **Skipped or unreached:** none.
- **Smoke (the owner's to run):** COMBAT-2 (new); THANK-14 (amended); the band half of LAYOUT-2 and EDIT-27 owed again. Every `Result:` is left for the owner.
- **Gate (last commit):** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 190 files. `ka0s-bounded lua tests/run.lua`: 2179 passed, 0 failed, 1 skipped (2180). The same under `KA0S_KIT_CLIENT=forever`: 2179 / 0 / 1. Largest non-vendored Lua file `modules/Library.lua`, 1458 lines. `docs/test-cases.md` and the README badge read 2179.
