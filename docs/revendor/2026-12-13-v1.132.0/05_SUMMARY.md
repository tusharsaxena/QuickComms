# 05 — Summary (LibKa0s v1.131.1 -> v1.132.0)

The QuickComms re-vendor of the 2026-12-13 issue batch (item RV-QC).

- **Tag:** v1.131.1 -> v1.132.0 (`0c70eaf4`, a local tag, pushed only at the run's finalize). The base comes from the `CLAUDE.md` provenance line and matches the last payload commit `5cb04aa`. Step 0 reads `ok`, so there is no base correction. One tag in the range.
- **Per-file minors:** OptionsTabs 18 -> 19, OptionsComposeMaster 2 -> 3, WidgetsHeader 4 -> 5, WidgetsFramePick new at 1, SkinEUI 4 -> 5, Perf 18 -> 19, Sim 8 -> 9. Every other file keeps its v1.131.1 constant. No cross-major skew. Kit revision 74 -> 75.
- **Span bundle:** `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`, one tag (v1.131.1, the hotfix sweep `5cb04aa`, nothing adopted).
- **For free (class A):** Perf 19's `client:` line in a `/qc perf` capture; the kit's real-name check. OptionsComposeMaster 3, OptionsTabs 19, WidgetsHeader 5, WidgetsFramePick 1 and SkinEUI 5 change nothing here until a host opts in.
- **Contract blockers (3g):** none. No `__Attach*` member.
- **Icons:** `LibKa0s icons: all (icon browser).` was kept. The prune removed no icon. It removed the 362 call-out sounds the whole copy brought back, since there is no `LibKa0s sounds:` line. No provenance split.
- **README credits:** unchanged, because no icon set moved. There is no README provenance line and no dead stub mirror.
- **Re-pinned:** no suite pinned a minor or `KIT_VERSION`. The bundled-version lines moved in `CLAUDE.md`, `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`, and the kit revision in `docs/testing.md`. The adoption commit re-pinned three `tests/test_preview.lua` echo cases that expected the player's own name for `{me}`.
- **Adopted:** LibKa0s#138's sample "you": every preview flavor (Preview as, Current, the edit preview) bakes `{me}` as `Sim.SampleYou`'s name, in the previewed button's tooltip and its click's echo (`NS.Preview.SampleMe`, `NS.Preview.PreviewContext`). A live button still bakes the real name; no "is this me" check moved. Four cases in `tests/test_sample_names.lua`, two under `T.assertNoRealName`. Smoke row PREVIEW-16. Commit `RV-QC: a preview draws {me} as the sample "you" (LibKa0s#138)`, after the re-vendor `714b6f6`.
- **Declined:** OptionsTabs `muted` and WidgetsFramePick (never, not applicable); WidgetsHeader `Fold` (not now, the run's follow-up rollout issue). Not filed: this run makes no GitHub writes.
- **Not drawn as the sample, by decision:** the callout editor's "What it sends here" readout and `/qc check`, which are settings readouts of a live send, not test or sim mode.
- **Skipped or unreached:** none.
- **Gate (both commits):** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 190 files; `python3 -m pytest -q tools/seeds` 17 passed. Re-vendor commit: `lua tests/run.lua` 2182 passed, 0 failed, 1 skipped (2183) on Retail and the same under `KA0S_KIT_CLIENT=forever`. Adoption commit: 2186 passed, 0 failed, 1 skipped (2187) on both. The largest non-vendored Lua file is `modules/Library.lua` at 1458 lines, under the 1500 cap.
