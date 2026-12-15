# Test and sim mode re-look, 2026-12-14: plan and ledger

`/dev-copilot:wow-test-sim-mode-data`, Phase 2b (execute), on branch `feat/2026-12-14-test-sim`. Files 01 to 03
are frozen from approval on; only this ledger moves.

## Approved rows

The owner's instruction: "add test mode/sim mode data for all the new features you added". The run lead applied
it in `03_FIX_LIST.md` (*Owner approval*): every row that closes a gap on a 2026-12-13 batch feature.

| ID | Pri | What lands |
|---|---|---|
| TS-1 | P2 | Test group 4 wears the nine Raid marks (untinted marker art, Clear mark's eraser), then the four ping glyphs, then three seed-walk names; pad and dial; a case in `test_surfaces`; smoke PAD-34 |
| TS-2 | P2 | A placeholder or previewed click plays the callout cooldown sweep from session-only `State.previewCooldowns` (never the live stamps); a held click prints one line; cases in `test_cooldown`; smoke SEND-11 |
| TS-3 | P2 | Each previewed click of a multi-wording callout echoes a fresh pick, never the last, from a preview-own pick memory; a case in `test_variants`; smoke EDIT-41 |
| TS-4 | P3 | A characterization case in `test_pad_fold`: a folded pad under test mode and Preview as keeps its handle mark, shows no placeholder, and test mode writes no `pad.collapsed`; planted-break check; smoke PAD-35 |
| TS-5 | P3 | `docs/testing.md`, `docs/scope.md` and the README Usage lines; the smoke index rows and the owed list; the ARCHITECTURE Documentation map entry for `docs/test-sim/` |

## Owner's answers

None asked in this run: the approval above is the owner's instruction as the run lead recorded it in `03_FIX_LIST.md`.

## Claude's calls

The calls recorded in `03_FIX_LIST.md` (*Claude's calls*) stand. Made during execution:

- **TS-1, the existing names-and-icons case.** `test_surfaces`' "test mode's placeholders wear the built-in callouts'
  names and icons" mapped each name to one callout. Pings' *Attack* shares its name with the battleground
  callouts', so the map now keeps every callout per name and the slot must match one of them by its icon and
  icon color. Its other assertions are unchanged.
- **TS-2, the preview sweep is made at the first previewed click.** A disarmed button is never given a sweep at
  its arm, so `Cooldown.PreviewStarted` makes one out of combat (every flavor ends on combat, so a previewed
  click never comes in combat). A rebuild while a preview runs repaints a running preview sweep
  (`Cooldown.AttachPreview` from `SendEngine.Disarm`). `Preview`'s announce clears the stamps at every start and
  end of a flavor, and the stand-down clears them too.
- **TS-3, a read of the live memory.** `Variants.LastPick(id)` reads the live last pick, so the case can show
  that previewed clicks leave it alone. The case stubs `math.random` (rawset, restored) so that eleven clicks
  never end on the live pick by chance, which makes its red-under deterministic. The first previewed click avoids
  the wording the preview's plan baked (`from`), and the tooltip keeps that baked wording.
- **TS-3, side finding (left alone).** The preview plan's own bake (`Surfaces.Slot` → `Variants.Choose`) still
  writes the live last pick, as it did before this run. Each start of a preview therefore moves the live
  memory once. That is a code-review item, not test data.
- **TS-4, falsifiability by planted breaks.** The case passed on arrival, because it pins existing behavior. Each
  break below was planted in a working copy, seen red, and reverted (none was committed):
  1. `finishApply` dropping the handle's mark while folded. Red: the label read `Comms Pad`.
  2. A test plan laying out its buttons whatever the fold says (`PL.Compute` given `collapsed` false under test).
     Red: `folded: no placeholder (expected 0, got 1)`.
  3. `SetTestMode` writing `pad.collapsed = false`. Red at the same assertion, since the pad unfolded.
- **TS-5, the Documentation map.** `docs/ARCHITECTURE.md` already names `docs/test-sim/<date>/` once as a directory
  (the 2026-12-09 run registered it), so no row was added. `docs/test-cases.md` and the README badge were
  regenerated in each commit that moved the count: 2261, 2263, 2264, then 2265.
- **TS-1, the faces are gated by `BI.Ships`.** Both clients ship Raid marks and Pings today; a client that ever
  skips one simply walks on.

## Rows left for later

- **D1, the simulator**, and the 2026-12-09 rows 11 (the empty pad) and 13 (a long callout label): Deferred, as
  `03_FIX_LIST.md` records.

## Ledger

| ID | Status | Commit | Gate (luacheck; Retail; Forever) |
|---|---|---|---|
| TS-1 | Done | 0891b92 | 0/0; 2261 passed, 0 failed, 1 skipped; the same |
| TS-2 | Done | 95af94e | 0/0; 2263 passed, 0 failed, 1 skipped; the same |
| TS-3 | Done | ed76660 | 0/0; 2264 passed, 0 failed, 1 skipped; the same |
| TS-4 | Done | c152f81 | 0/0; 2265 passed, 0 failed, 1 skipped; the same |
| TS-5 | Done | this commit (`TS-5: ...`) | 0/0; 2265 passed, 0 failed, 1 skipped; the same |
