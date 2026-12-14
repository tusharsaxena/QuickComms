# 04 — Execution plan (LibKa0s v1.132.0 -> v1.133.0)

Commit `RV133-QC: re-vendor LibKa0s v1.133.0`:

- `libs/LibKa0s/` copied whole from the tag (only `DebugLogWindow.lua` changes); `tests/_kit/` copied whole (revision 75, no change);
- the prune by the tag's `tools/prune-icons.lua`: every icon kept, the 362 call-out sounds the whole copy brings back removed again;
- `CLAUDE.md:47` rolled to v1.133.0, `CLAUDE.md:48`'s declaration kept;
- the bundled-version lines in `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`;
- this bundle.

Gate: `ka0s-bounded luacheck .`, `lua tests/run.lua` under Retail and `KA0S_KIT_CLIENT=forever`, `python3 -m pytest -q tools/seeds`.
