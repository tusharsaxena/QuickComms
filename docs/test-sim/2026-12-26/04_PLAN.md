# Test and sim mode re-look, 2026-12-26: plan and ledger

`/dev-copilot:wow-test-sim-mode-data`, Phase 2b (execute), on branch `feat/2026-12-26-release`, the branch the
release run started on. Files 01 to 03 are frozen from approval on; only this ledger moves.

## Approved rows

The owner's instruction for the 2026-12-26 release: regenerate test/sim data for every roster addon, "use your best
judgement for this, dont wait for my approval". The run lead recorded the rulings in Ka0sAddonsCommonTasks
`docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md`: for Quick Comms, **TS-1 (combat-edge rebuild bug, fix + case) and
TS-2** are taken.

| ID | Pri | Ruling | What lands |
|---|---|---|---|
| TS-1 | P1 | Taken, with the render fix | `S.Request` builds the rebuild in the caller's frame (`S.ApplyAll`) on the edge into combat, when `NS.Restrictions.InCombat()` is true and `InCombatLockdown()` is not yet, instead of filing a stepped run the stepper would hold to combat's end. A `stepped` case in `test_surface_steps` pins it for test mode and Preview as, on the pad and the dial. PAD-36 new |
| TS-2 | P3 | Taken | `docs/testing.md` says the mode cases run flushed and the combat edge is pinned by the `stepped` case; the smoke index row, PAD-36 and *Pending sign-off*; `docs/test-cases.md` and the README badge regenerated (2355 to 2356); `docs/module-map.md` and `docs/ARCHITECTURE.md` name the edge build |

## Open decisions, as ruled

1. **Land the fix with its case in this run?** Yes (the lead's ruling, the fix list's recommendation): the case is
   red without it, and the defect would ship in the release otherwise.
2. **One case or one per mode?** One case, two blocks (test mode, Preview as), each asserting the pad and the dial,
   so the count moves by one. The edit preview is not driven separately: it ends through the same
   `RESTRICTION_CHANGED` receiver and the same `S.Request`, which is the line that changed.

## Claude's calls during execution

- The fix keys on the edge alone, not on the request's reason: any `S.Request` at that edge (a situation change in
  the same event, as the side finding notes) now builds in the frame before lockdown, the one frame where a
  secure rebuild is still allowed. The existing case *combat under a filed run holds the rest for combat's end*
  still passes, so a run filed before the edge with no new request at it is still held, as before.
- The red run was seen before the fix: `test mode: the pad's plan is live` failed (2355 passed, 1 failed).

## Rows left for later

None of this bundle's rows. The carried deferrals stand as `03_FIX_LIST.md` lists them (D1 the simulator; the
2026-12-09 rows 11 and 13, `K` only).

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | `TS3-1 + TS3-2: ...` on `feat/2026-12-26-release` |
| TS-2 | Done | `TS3-1 + TS3-2: ...` on `feat/2026-12-26-release` |

## Smoke rows owed

PAD-36, new, Results blank, owed on Retail, then Forever.
