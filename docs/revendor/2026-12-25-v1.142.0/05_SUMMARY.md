# Summary: LibKa0s v1.141.0 -> v1.142.0

- Base v1.141.0 (provenance line; a provenance-only roll over the v1.140.1 payload commit), new
  v1.142.0 (pushed tag, `5c3c73b7`). Minors: Toast 5->6, Feed 5->6, FeedModel 9->10, FeedInput 3->4,
  Callout 8->9, CalloutSettings 7->8, WaypointArrow 5->6, WaypointArrowSettings 3->4; kit 81 unchanged.
- No span bundle, no base correction, no refresh file.
- Delivered for free: nothing visible (Toast 6 defaults equal Toast 5's draw).
- Contract blockers: one, fixed in the commit: the degraded `NS.ToastStub` gains `SetAlpha` (answering
  1), as `docs/api/Toast/version-6-docs.md:52` asks; `tests/test_surface_parity.lua` green again.
- Declarations kept (`icons: all (icon browser).`, `forever: no.`, no sounds line); prune removed
  0 icons, 362 sound files, 8 Forever files; TOC unchanged; README credits unchanged.
- Adopted: nothing. Declined: nothing. Deferred: Toast opacity + sound channel, to the next settings
  coverage pass.
- Gate: Retail and Forever (`KA0S_KIT_CLIENT=forever`): `lua tests/run.lua` 2355 passed, 0 failed,
  1 skipped (2356, 16 shards) on each; `luacheck .` 0/0 in 207 files; `lua tests/perf.lua` exit 0 on
  both. Test count unchanged, so the README badge and docs/test-cases.md (2355) stay in step.
