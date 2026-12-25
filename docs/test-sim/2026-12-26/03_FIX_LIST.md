# Test and sim mode re-look, 2026-12-26: fix list

Phase 2a, the proposal. Nothing here has been executed. Matrix rows refer to `02_COVERAGE.md`.

## Coverage now

The release since `2.1.0-release` changed no data set, placeholder, preset or sample. It changed **when** the modes
draw: the stepped surface rebuild (QC-PL-1) moved every mode edge's rebuild off the caller's frame. Out of combat
that is invisible. **At the combat edge it is not:** a test mode, Preview as or edit preview that combat ends no
longer gets its live buttons back before lockdown, so the pads and dials keep the placeholder or previewed plan,
disarmed and still wearing the `TEST MODE` / `PREVIEW` strip, for the whole fight (`01_INVENTORY.md` 1.1). The suite
flushes every rebuild in the caller's frame (`tests/run.lua:53-65`), so the three cases on that edge
(`test_preview:61, 74, 148`) pass on a path the client no longer takes.

Ten rows, the same on Retail and WoW Forever: 9 drawn by T or P, 0 K only, 1 `—` (R3). The baseline is green on both
clients (2355 passed, 0 failed, 1 skipped; luacheck 0/0).

## The fix list

| ID | Pri | Gap | Cells | Fix kind | Files | Characterization test (red under) | Smoke | Clients | Effort |
|---|---|---|---|---|---|---|---|---|---|
| TS-1 | **P1** | **A mode ended by combat leaves its plan drawn for the fight.** Since 912006c a test mode, Preview as or edit preview that `PLAYER_REGEN_DISABLED` ends asks for a rebuild that the stepper takes a frame later, inside lockdown, so it is held to combat's end (`modules/Surfaces.lua:878-904, 931-950`). The player enters combat on disarmed placeholder or previewed buttons that echo instead of sending, under a marker for a mode that is off. Fidelity break of the mode's end (preview-mode, *Preview / test mode*: "MUST clear the preview and return to live data when the preview verb is toggled off"; *Kept current*, Fidelity); the marker misstates live data. | R3 | suite-only case (stepped) + the render fix it pins (see the side finding, which needs the owner's or the lead's word to land in this run) | `tests/test_surface_steps.lua` (or `tests/test_preview.lua` booted `{ stepped = true }`); the fix in `modules/Surfaces.lua` (`S.Request`: on the edge into combat, `NS.Restrictions.InCombat()` true while `InCombatLockdown()` is still false, build in this frame with `ApplyAll`, as `SendEngine`'s own edge rule does for its rebakes, `modules/SendEngine.lua:895-901`) | `test_surface_steps`, "[TS-1] a mode ended at the combat edge draws the live surfaces before lockdown". Boot `stepped`; `SetTestMode(true)`, drive the stepper to rest; fire the edge as `test_preview` does (`__setCombat(false)`, `PLAYER_REGEN_DISABLED`, then `__setCombat(true)`), then tick one frame. Assert: `NS.Surfaces.Plans().p1.test ~= true`, the pad's strip hidden, a seeded button's `macrotext` the live line, `#m.blocked == 0`. The same for `SetPreviewAs("arena")` and the dial. Red under today's code: the plan is still `test` (held for combat's end) and the button has no `macrotext`. | **PAD-36** (new; PAD-35 is taken), Retail then Forever: `/qc test`, then attack a target dummy. The placeholder faces and the `TEST MODE` strip go as combat starts, the pad shows your live buttons, and a press in combat sends its line. The same with `/qc preview arena` (the `PREVIEW` strip). Results blank. | Retail, Forever | M (S fix, M case) |
| TS-2 | P3 | **No doc says the mode cases run flushed.** `docs/testing.md`'s *Test mode, previews and no simulator* predates QC-PL-1; it should say that mode cases run with the flush wrapper and that the combat edge is pinned by a `stepped` case (TS-1). The smoke index and *Pending sign-off* need PAD-36. | all (doc) | doc and smoke index | `docs/testing.md`, `docs/smoke-tests.md` (index row, *Pending sign-off*), `docs/test-cases.md` and the README badge (regenerated, 2355 -> 2356 or so) | none (doc) | none | Both | S |

No data set or state word is proposed: the release's changes are timing, chrome and art, and the modes already draw
each of them (E1-E5).

## Trade-offs, and the choice made

- **One data set or many states.** Unchanged: one placeholder set, no state word.
- **Overflow without noise.** Unchanged (group 4's 16 slots, tuned to the default button width and ring radius).
- **Determinism.** Unchanged; TS-1's case drives the stepper frame by frame.
- **A scenario or a suite case.** No simulator; a case plus a smoke row is the only route, and the combat edge
  cannot be shown by a mode at all.
- **Where the fix lives.** The command reports render bugs and leaves them to a review. TS-1's case is red until the
  fix lands, so the two belong together; landing the case alone would leave the gate red. Recommendation: land both
  under TS-1 with the lead's word, or route the fix to a review item and hold TS-1 until it lands.
- **Test churn.** None of the existing cases changes; TS-1 adds one (or three, one per mode).

## Side findings (reported, left alone)

- **The stepped rebuild misses the combat edge (the cause of TS-1).** `S.Request` treats the edge into combat like
  any out-of-combat request and schedules for a later frame. The edge is the one moment the surfaces must be built
  in the frame (performance-§13's "never in the regen frame" does not apply to the frame before lockdown). Beyond
  the modes, any other `S.Request` at that edge (a situation change in the same event) has the same shape; the
  modes are where a player sees it. The flush wrapper in `tests/run.lua:53-65` is why no case noticed. Owner or
  review call; a release blocker by its effect (a pad that does not send in the first fight after `/qc test`).
- **Carried, not re-checked:** the Comms Dial's fade exemption is still not a `## Documented deviations` row
  (2026-12-16); `docs/forever-probes.md`'s WM-F1 and MS-F1 `Result:` lines are still blank; a preview plan's bake
  writes the live last pick once per preview start (2026-12-14).

## Upstream items

None for LibKa0s. The Stepper behaves as documented (*ONE STEP A FRAME*; `combat = "run"` steps in combat, and the
host's own step chooses to hold); the defect is the host's choice of route at the edge.

## Deferred carry-overs

- **D1, the simulator** (2026-12-09): stays Deferred. The presses a simulator would show are sends it may not make.
- **2026-12-09 rows 11 (the empty pad) and 13 (a long callout label):** K only, older and unchanged; Deferred.

## Open decisions (for the lead or the owner)

1. **TS-1: land the fix with its case in this run?** Recommended yes: the case is red without it, and the defect
   ships in the release otherwise.
2. **TS-1: one case or one per mode?** Recommended one case with three blocks (test mode, Preview as, the dial),
   so the count moves by one.
