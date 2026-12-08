# 05 — Final summary (review of 2026-12-08)

This was written in advance, assuming every change in `02_PROPOSED_CHANGES.md` lands and every check in
`03_SMOKE_TESTS.md` passes.

## Headline

A whole-repo review of Ka0s Quick Comms found no defect in the shipped code's correctness, taint
safety or secret-value handling. This cycle fixes the evidence around it. The offline perf runner now
measures both shapes a Comms Dial opens in, on both clients. Before, it measured only the cheaper one,
on Retail, and failed under the Forever profile. The one function holding the release gate red is
split without changing behavior. Two small sources of per-press and per-animation garbage are removed.

## Counts

`Critical fixed: 0, High fixed: 0, Medium fixed: 2, Low fixed: 3`. None deferred.

## Changes by theme

### A. Perf record for both clients and both dial shapes

- **What changed:** a `dialOpenCloseRing` scenario opens a dial straight onto a callout ring, and
  `dialOpenClose`'s groups are built explicitly so both profiles measure the same plan. Both perf runs
  are documented, and the figures are re-measured. The ghost's reset no longer makes an empty table
  per texture.
- **Why it mattered:** under Forever the dial's open and close allocated 193289.7 B per iteration in
  the mock, 3.6x the only ceiling that bounded it. That ceiling had been set on a ring of two groups.
- **Findings:** F-001, F-003, F-005. **Changes:** C-01, C-02, C-05.
- **Files:** `tests/perf.lua`, `modules/Anim_Ghost.lua`, `docs/testing.md`, `docs/performance.md`.

### B. Release gate

- **What changed:** `AT.Macro` composes two named helpers, one for the emote line and one for the
  whisper line, with characterization cases pinning every mode and cap.
- **Why it mattered:** CCN 16 against a tag gate of zero functions above 15.
- **Findings:** F-002. **Changes:** C-03.
- **Files:** `modules/AutoThank.lua`, `tests/test_autothank.lua`, `docs/test-cases.md`, `README.md`.

### C. Debug arguments

- **What changed:** the press, Thank-click and caster debug lines build their arguments only while
  logging is on.
- **Why it mattered:** each press concatenated and stringified with logging off, inside the
  `sendClick` bracket.
- **Findings:** F-004. **Changes:** C-04.
- **Files:** `modules/SendEngine.lua`, `core/Compat.lua`.

## API / behavior changes

None. No slash verb, setting, schema row, saved-variable key, locale key or default changed.

## Saved-variable / migration notes

None. The schema stays at v21.

## Deprecated-API migrations

None.

## Performance impact

Fill in from the M2 run. Name the `tests/perf.lua` scenario behind each number (`dialOpenClose`,
`dialOpenCloseRing`, both profiles, one run each) and the SMOKE-1 capture bundles. No estimate goes here.

## Test and complexity movement

- Pass count: 2147 before (both profiles). After: 2147 plus the C-03 characterization cases, with
  `docs/test-cases.md` and the README `[tests]` badge moved in the same commit (T1).
- The complexity watch list in `docs/automated-tests/RESULTS.md` is expected to drop `AT.Macro` and read
  0 warned. That is to be confirmed by the next release's regeneration, not regenerated here.

## Known follow-ups

- Re-vendor LibKa0s to the collection's newest tag when the sweep reaches QuickComms. With LootHistory
  (`v1.128.0`) or TradeCraft (`v1.127.0`) loaded, QuickComms already runs their newer `WidgetsHeader`
  (minor 4) and `DebugLogDiagnostics` (minor 16). That is the normal additive upgrade, and the
  re-vendor makes it tested.

## Verification evidence

`03_SMOKE_TESTS.md` with its sign-off table filled in. The commit range is RV1208-1..RV1208-6 on the
implementing branch.

## Suggested commit message / PR description

```
Review 2026-12-08 remediation: perf record for both clients, release gate clear

- tests/perf.lua: dialOpenCloseRing measures a dial opening onto a callout ring; dialOpenClose's
  groups are explicit, so both kit profiles measure one plan (F-001)
- docs/testing.md, docs/performance.md: the Forever perf run, today's figures (F-001, F-003)
- modules/Anim_Ghost.lua: resetSub makes no empty table per texture (F-005)
- modules/AutoThank.lua: AT.Macro split into the emote and whisper lines, pinned by new cases;
  docs/test-cases.md and the README badge move with them (F-002)
- modules/SendEngine.lua, core/Compat.lua: debug arguments built only with logging on (F-004)

Findings: docs/reviews/2026-12-08/01_FINDINGS.md
```
