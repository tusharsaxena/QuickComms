# 05 — Execution plan

Each step is one commit whose subject starts with its deviation ID. The gate (`lua tests/run.lua` and the bounded
`luacheck .`) is green before each. Steps 1 to 6 keep the numbers of the 2026-12-30 plan and are already answered yes
(2026-12-31); step 7 is new and waits for the owner.

## Sprint 1: register and tests

- [ ] **1. QC-49** — add the Zoom row to `docs/ARCHITECTURE.md` → `## Documented deviations`.
- [ ] **2. QC-48** — add the fade row there; correct the comment at `modules/AutoThank_Toast.lua:165`.
- [ ] **3. QC-39** — dispatch `debug diagnostics` in `tests/test_disabled.lua`.
- [ ] **7. QC-50** — return early in `NS.ScheduleSkinPicker` while stood down; extend "disabled 7". Do it with step 3.

## Sprint 2: the watch list

- [ ] **4. QC-47** — peel `modules/Library_Seed.lua` (TOC line, `docs/module-map.md` row); split the two test files
  (`tests/run.lua` lines); regenerate `docs/test-cases.md`; point the other nine accepted entries at QC-47.

## Sprint 3: docs

- [ ] **5. QC-45** — add `## Fixed by design` to `docs/settings-panel.md`.
- [ ] **6. QC-46** — correct the thirteen places, sizes re-counted after step 4.

## Afterwards

- [ ] Publish the standard's v2.154.0 before this addon releases, so that `options-ui-§36` resolves.
- [ ] Take a quiet-machine perf run or a `/qc perf` capture for QC-R11's trigger.
