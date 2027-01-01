# Test and sim mode re-look, 2026-12-31: plan and ledger

Phase 2b, run at once under `release`, on `feat/2026-12-30-pre-release`. Files 01 to 03 are frozen; only this ledger
moves.

## Approval

The owner's ruling of 2026-12-28: a release run takes every row it can close in the data, the suites, the smoke rows and
the docs, and leaves for the owner what changes the addon's behavior. TS-2 to TS-5 are taken. TS-1 and D1 are saved as
questions in `docs/pre-release-checklist/attempt.json`.

## Claude's calls

- TS-2, TS-3 and TS-4 pin behavior that already works, so they pass on arrival. Each was seen red under breaks planted
  in a scratch copy, never in the repo:
  - TS-2: the scale row with no `onChange` (`expected 1.5, got 1`); a reset that only stores (`expected -180, got -300`);
    no `PROFILE_CHANGED` receiver (`expected 1, got 2`).
  - TS-3: a placeholder's pad tooltip that skips the switch (`expected no,no, got yes,no`); a previewed slice's that
    does (`got no,yes`).
  - TS-4: a visibility driver that ignores the preview (`whenActive: the preview shows the empty pad`).
- The five rows land in one commit: they are small and share files.
- SREV-2 was blank, so its new sentence clears nothing. No row with a Result was touched.

## Rows left for later

| ID | Question | Recommendation |
|---|---|---|
| TS-1 | `SIM:2026-12-31:TS-1` | Yes: one call on each surface |
| D1 | `SIM:2026-12-09:D1` | Leave |

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Waits for the owner | |
| TS-2 | Done | the commit that adds this bundle |
| TS-3 | Done | the same |
| TS-4 | Done | the same |
| TS-5 | Done | the same |

## Smoke rows owed

SREV-13 and PAD-37, new, and SREV-2 with its added step. All are blank, each owed on Retail, then WoW Forever.
