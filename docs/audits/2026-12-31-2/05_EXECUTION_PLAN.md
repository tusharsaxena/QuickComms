# 05 — Execution plan

Both rows are answered yes in the attempt file (2026-12-31). The gate (`lua tests/run.lua` and the bounded
`luacheck .`) is green before each commit.

- [ ] **1. QC-50** — return early in `NS.ScheduleSkinPicker` while stood down; extend "disabled 7". One commit whose
  subject starts with `QC-50`. The `fixes` step owns it.
- [ ] **2. QC-51** — build rows DC-1 to DC-13 of `docs/debug-coverage/2026-12-31/03_FIX_LIST.md`. The `debug` step owns
  it, under the `DEBUG:` ids. Read `core/QuickComms.lua` by name, not by that list's line numbers, which have moved.

## Afterwards

- [ ] Take a quiet-machine perf run or a `/qc perf` capture for QC-R11's trigger.
- [ ] Close issue #10 once SREV-10 has passed in game.
