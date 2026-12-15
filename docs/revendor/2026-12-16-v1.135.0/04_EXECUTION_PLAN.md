# 04 — Execution plan (LibKa0s v1.134.0 -> v1.135.0)

Commit `R8B-RV1: re-vendor LibKa0s v1.135.0, standard v2.134.0`:

- `libs/LibKa0s/` copied whole from the tag; `tests/_kit/` copied whole (revision 76, unchanged);
- the prune by the tag's `tools/prune-icons.lua`: every icon kept, the 362 call-out sounds removed again;
- `CLAUDE.md:47` rolled to v1.135.0, `CLAUDE.md:48`'s declaration kept;
- the bundled-version lines in `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`;
- the standard's reference at v2.134.0: the TOC `X-Standard`, the README badge and the CLAUDE.md compliance
  section carry no version and are current; both vendored quirks blocks match v2.134.0 (the catalogs did
  not move between v2.133.0 and v2.134.0) and are restamped;
- this bundle.

No adoption commit: R8B-GRIP is skipped, this addon has no grip of its own.

Gate: `ka0s-bounded luacheck .`, `lua tests/run.lua` under Retail and `KA0S_KIT_CLIENT=forever`,
`python3 -m pytest -q tools/seeds`.
