# Test and sim mode re-look, 2027-01-01: plan and ledger

Phase 2b, run at once under `release`, on `feat/2026-12-30-pre-release`. Files 01 to 03 are frozen; only this ledger
moves.

## Approval

The owner's ruling of 2026-12-28: a release run takes every row it can close in the data, the suites, the smoke rows and
the docs, and leaves for the owner what changes the addon's behavior. TS-1 is taken. TS-2 is saved as a question in
`docs/pre-release-checklist/attempt.json`.

## Claude's calls

- TS-1 pins behavior that already works, so it passes on arrival. It was seen red in a scratch copy, never in the repo:
  with the feedback played before the cooldown check it fails with `testMode: a held click is silent, as a held press is
  live (expected 1, got 2)`.
- SREV-14 was blank, so its new sentences clear nothing. No row with a Result was touched.

## Rows left for later

| ID | Question | Recommendation |
|---|---|---|
| TS-2 | `SIM:2027-01-01:TS-2` | Yes: one condition and a test |
| D1 | `SIM:2026-12-09:D1` | Answered: leave |

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | the commit that adds this bundle |
| TS-2 | Waits for the owner | |

## Smoke rows owed

SREV-14 with its added steps, blank, owed on Retail, then WoW Forever.
