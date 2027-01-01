# Ka0s Quick Comms: debug coverage, plan (2026-12-31)

Status: closed (2027-01-01)

The owner said yes to all 13 rows on 2026-12-31, as recommended, and all 13 are built. The tests are in
`tests/test_debug_trace.lua`, each named with its row. The check run again after them is
`docs/debug-coverage/2027-01-01/`.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Situation.lua:refresh` | yes, 2026-12-31 | `[DC-1]`, two | none: with logging off there is nothing to see | d30ed869 |
| DC-2 | `DEBUG:missing:modules/AutoThank.lua:consider` | yes, 2026-12-31 | `[DC-2]`, four | DBG-1, DBG-2 | 5c31c6b8 |
| DC-3 | `DEBUG:missing:modules/SendEngine.lua:press` | yes, 2026-12-31 | `[DC-3]`, two | DBG-4 | 4ed29773 |
| DC-4 | `DEBUG:missing:modules/Pad.lua:finishApply` | yes, 2026-12-31 | `[DC-4]` | DBG-5 | 4ed29773 |
| DC-5 | `DEBUG:missing:modules/SendEngine.lua:Drain` | yes, 2026-12-31 | `[DC-5]` | none: a failing update cannot be made in the game | 4ed29773 |
| DC-6 | `DEBUG:missing:core/QuickComms.lua:OnProfileDeleted` | yes, 2026-12-31 | `[DC-6]` | DBG-7 | 4ed29773 |
| DC-7 | `DEBUG:missing:modules/Library.lua:announce` | yes, 2026-12-31 | `[DC-7]` | DBG-7 | 4ed29773 |
| DC-8 | `DEBUG:missing:modules/Preview.lua:SetTestMode` | yes, 2026-12-31 | `[DC-8]` | DBG-6 | 4ed29773 |
| DC-9 | `DEBUG:missing:diagnostics:send` | yes, 2026-12-31 | `[DC-9]` | DBG-4 | 4ed29773 |
| DC-10 | `DEBUG:missing:diagnostics:thank` | yes, 2026-12-31 | `[DC-10]` | DBG-3 | 5c31c6b8 |
| DC-11 | `DEBUG:missing:settings/CalloutPopup.lua:refresh` | yes, 2026-12-31 | `[DC-11]` | none: a failing control cannot be made in the game | 4ed29773 |
| DC-12 | `DEBUG:noise:modules/Surfaces.lua:finish` | yes, 2026-12-31 | `[DC-12]` | DBG-8 | 4ed29773 |
| DC-13 | `DEBUG:missing:docs/debug.md:not-traced` | yes, 2026-12-31 | none: `docs/debug.md` alone | none | 4ed29773 |

DC-3 to DC-9 and DC-11 to DC-13 share one commit, because they share `modules/SendEngine.lua`, `modules/Pad.lua`,
`modules/Diagnostics.lua` and the test file.

## Before and after

Made headless, with the script in `02_COVERAGE.md`. The two clients give the same numbers.

| | Before | After |
|---|---|---|
| A normal session | 195 | 189 |
| Steady state | 900 | 502 |
| The report, lines of 1200 | 148 | 152 |
| The report while disabled | 72 | 74 |
| Lines written with logging off | 0 | 0 |
| Texts built at the addon's debug calls with logging off | 951 | 0 |

No perf ceiling moved. The report's scenario in `tests/perf.lua` reads 243827 bytes and 128 lines (it was
239767 and 126), under its 286400 and 168.
