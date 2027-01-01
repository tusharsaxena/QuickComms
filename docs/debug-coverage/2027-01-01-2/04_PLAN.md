# Ka0s Quick Comms: debug coverage, plan (2027-01-01, second check)

Status: closed

Run again because `modules/SendEngine.lua` changed (SIM:2027-01-01:TS-2). It found nothing to fix, so there is nothing to rule on.
The owner's checks in the game are still DBG-1 to DBG-8 in `docs/smoke-tests.md`.

| | The check before | This one |
|---|---|---|
| Lines in a normal session | 189 | 189 |
| Lines in the steady state | 502 | 502 |
| Lines in the diagnostics report | 152 | 152 |
| Lines written, and texts built at the addon's debug calls, with logging off | 0 | 0 |
