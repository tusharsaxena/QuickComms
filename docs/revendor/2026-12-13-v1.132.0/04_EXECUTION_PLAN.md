# 04 — Execution plan (LibKa0s v1.131.1 -> v1.132.0)

Commit 1, `RV-QC: re-vendor LibKa0s v1.132.0`:

- `libs/LibKa0s/` copied whole from the tag (seven files change, `WidgetsFramePick.lua` is new); `tests/_kit/` copied whole (revision 75, `real_name.lua` new);
- the prune by the tag's `tools/prune-icons.lua`: every icon kept (`all (icon browser).`), the 362 call-out sound files the whole copy brings back removed again (no `LibKa0s sounds:` line);
- `CLAUDE.md:47` rolled to v1.132.0, with `CLAUDE.md:48`'s declaration kept;
- the bundled-version lines in `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:302` and `:304`, `docs/module-map.md:5`, and the kit revision in `docs/testing.md:39`;
- this bundle and the span bundle `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`.

Commit 2, `RV-QC: a preview draws {me} as the sample "you" (LibKa0s#138)` (candidate 1):

- Test first: in `tests/test_sample_names.lua`, a previewed button's tooltip and its click's echo, under `T.assertNoRealName`, carry the library's sample "you" and no sentinel; a live button still bakes the real name; a degraded install (no Sim major) draws `<me>`. Red before the change (the sentinel reaches the echo and the tooltip).
- Code: `NS.Preview.SampleMe()` and `NS.Preview.PreviewContext(snap)` in `modules/Preview.lua`; `lineEcho` bakes from `PreviewContext`; `modules/Surfaces.lua` `rebuildContext` bakes a preview's plans (edit preview or Preview as) from `PreviewContext`.
- Re-pin the three `tests/test_preview.lua` echo cases that expected the player's name.
- Smoke row in `docs/smoke-tests.md` (empty Result).

Gate per commit: `ka0s-bounded luacheck .`, `lua tests/run.lua` under Retail and `KA0S_KIT_CLIENT=forever`, `python3 -m pytest -q tools/seeds`.
