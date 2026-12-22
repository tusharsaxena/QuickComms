# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` kept. The prune kept every icon (`all`), removed the 7 Forever-only files (forever no) and emptied `media/sounds` (no sounds line), as at v1.139.0; nothing tracked moved but `WidgetsSearchBox.lua`. No README credit change, no dead stub mirror.
- **Delivered free (class A):** the search box's re-fire loop is gone (FU-LK-SBLOOP). For Quick Comms: the icon browser's type-to-filter and its caret on Forever. In-game smoke owed.
- **Blockers:** none (3g).
- **Adopted / declined:** none; no issue filed.
- **Gate:** Retail and Forever: `ka0s-bounded lua tests/run.lua` 2355 passed, 0 failed, 1 skipped (2356) on the default client and the same with `KA0S_KIT_CLIENT=forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 207 files; `ka0s-bounded lua tests/perf.lua` exit 0 on both clients (75 budget checks, 0 over); the 1500-line cap holds (largest `modules/Library.lua`, 1494).
