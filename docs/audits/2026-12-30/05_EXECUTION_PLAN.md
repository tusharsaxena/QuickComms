# 05 — Execution plan

Each step is one commit whose subject starts with its deviation ID. The gate (`lua tests/run.lua` and the bounded
`luacheck .`) is green before each.

## Sprint 1: register and tests

- [ ] **1. QC-49** — add the Zoom row to `docs/ARCHITECTURE.md` → `## Documented deviations`.
- [ ] **2. QC-48** — add the fade row there; correct the comment at `modules/AutoThank_Toast.lua:165`.
- [ ] **3. QC-39** — dispatch `debug diagnostics` in `tests/test_disabled.lua`.

## Sprint 2: the watch list

- [ ] **4. QC-47** — peel `modules/Library_Seed.lua` (TOC line, `docs/module-map.md` row); split the two test files
  (`tests/run.lua` lines); regenerate `docs/test-cases.md`; point the other nine accepted entries at QC-47.

## Sprint 3: docs

- [ ] **5. QC-45** — add `## Fixed by design` to `docs/settings-panel.md`.
- [ ] **6. QC-46** — correct the eleven places, sizes re-counted after step 4.

## Afterwards

- [ ] Run `/dev-copilot:wow-settings` for the first coverage and panel review; its rulings fill QC-45's table.
- [ ] Take a quiet-machine perf run or a `/qc perf` capture for QC-R11's trigger.
