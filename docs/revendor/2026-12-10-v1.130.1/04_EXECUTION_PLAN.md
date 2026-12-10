# 04 — Execution plan (LibKa0s v1.130.0 -> v1.130.1)

No candidate was adopted (`03_DECISIONS.md`), so there is no candidate commit to plan. The run's only commit is the Step 4 re-vendor commit, which carries:

- `tests/_kit/` copied whole from the tag (three files change: `README.md`, `framework.lua`, `run-automated-tests.sh`); `libs/LibKa0s/` copied whole too, and unchanged after the prune;
- the prune by the tag's `tools/prune-icons.lua`: every icon kept (`all (icon browser).`), the 362 call-out sound files the whole copy brings back removed again (no `LibKa0s sounds:` line);
- `CLAUDE.md:47` rolled to v1.130.1, with `CLAUDE.md:48`'s declaration kept;
- the bundled-version lines in `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:302` and `:304`, and `docs/module-map.md:5`;
- this bundle.

Gate before it: `ka0s-bounded luacheck .`, and `ka0s-bounded lua tests/run.lua` under the Retail and the `KA0S_KIT_CLIENT=forever` profiles, including `tests/test_vendor_sync.lua`.
