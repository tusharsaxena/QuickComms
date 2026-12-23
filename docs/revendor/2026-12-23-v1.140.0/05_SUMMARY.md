# Summary: LibKa0s v1.139.1 -> v1.140.0

- Base v1.139.1 (provenance line), new v1.140.0 (local tag, `2aebed8f`). Minors: Stepper 1 -> 2;
  ForeverDBCreatures 3 -> 4, ForeverDBLoad 2 -> 3, Recipes 3 -> 4 in the Forever payload.
- No span bundle, no base correction, no refresh file.
- Delivered for free: nothing visible (the announcer is silent with no host).
- Contract blockers: none.
- Declarations kept unchanged (see 01_DELTA 3i); no provenance split; README credits unchanged; no dead
  stub mirrors.
- Suites re-pinned: `tests/perf.lua` `firstBuildRequest` bytes ceiling 7300 -> 7600 (Stepper 2 allocates 344 bytes more; master measured 7048).
- Adopted: nothing. Declined: nothing. Deferred: none needed.
- Gate: Retail and Forever (`KA0S_KIT_CLIENT=forever`): `lua tests/run.lua` 2355 passed, 0 failed, 1 skipped (2356, 16 shards) on each; `luacheck .` 0/0 in 207 files; `lua tests/perf.lua` exit 0 on both profiles after the firstBuildRequest re-pin (see 01_DELTA 3e). README badge and docs/test-cases.md (2355) unchanged and in step.
