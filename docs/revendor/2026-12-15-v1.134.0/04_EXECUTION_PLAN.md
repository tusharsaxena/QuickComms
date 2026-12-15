# 04 — Execution plan (LibKa0s v1.133.0 -> v1.134.0)

Commit `FF-1: re-vendor LibKa0s v1.134.0, standard v2.133.0`:

- `libs/LibKa0s/` copied whole from the tag; `tests/_kit/` copied whole (revision 76);
- the prune by the tag's `tools/prune-icons.lua`: every icon kept, the 362 call-out sounds removed again;
- `CLAUDE.md:47` rolled to v1.134.0, `CLAUDE.md:48`'s declaration kept;
- the degraded Options stub's `FadeRows` (the 3g blocker);
- the bundled-version lines in `docs/ARCHITECTURE.md`, `docs/known-limitations.md` and `docs/module-map.md`;
- the standard's reference at v2.133.0: the TOC `X-Standard`, the README badge and the CLAUDE.md compliance
  section carry no version and are current; both vendored quirks blocks match v2.133.0 and are restamped;
- this bundle.

Then FF-2 (the fade, the Window tab) and FF-3 (the fold's marker, where it applies), each test first, in
their own commits.

Gate: `ka0s-bounded luacheck .`, `lua tests/run.lua` under Retail and `KA0S_KIT_CLIENT=forever`,
`python3 -m pytest -q tools/seeds`.
