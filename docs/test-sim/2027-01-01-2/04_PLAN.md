# Test and sim mode re-look, 2027-01-01, second: plan and ledger

Phase 2b, run at once under `release`, on `feat/2026-12-30-pre-release`. Files 01 to 03 are frozen; only this ledger
moves.

## Claude's calls

- TS-1 extends the existing case instead of adding one. It pins behavior that already works, so it passes on arrival. It
  was seen red in two scratch copies, never in the repo: with any skipped action silencing the click (`one action of two
  would act: the sent flash (expected true, got false)`), and with the edit preview always felt (`edit preview, nothing
  to send: the sent flash (expected false, got true)`).
- PREVIEW-10 passed on 2026-10-24, before the flash existed. Its expected result changes, so that pass no longer stands.

## Rows left for later

D1 alone, already answered: leave.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | Done | the commit that adds this bundle |
| TS-2 | Done | the same |

## Smoke rows owed

PREVIEW-10, blank, owed on Retail, then WoW Forever. SREV-16 is still owed from 24e1b217.
