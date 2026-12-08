# 04 — Execution plan (review of 2026-12-08)

Findings: Medium F-001 and F-002; Low F-003, F-004 and F-005. Changes: C-01 to C-05
(`02_PROPOSED_CHANGES.md`). No upstream milestone: there is no `[upstream]` finding.

## Milestone M1 — Release gate clear (F-002)

**Done when:** a sighted complexity run (`ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`)
reports 0 warnings. Both profiles' suites are green, and `docs/test-cases.md` and the README badge
moved with the new cases.

| Task | Role | Implements | Files |
|---|---|---|---|
| T1 | test-author | C-03 (characterization cases first) | `tests/test_autothank.lua`, `docs/test-cases.md`, `README.md` |
| T2 | lua-refactorer | C-03 (the split) | `modules/AutoThank.lua` |

T2 follows T1, because the cases pin behavior before the split.

## Milestone M2 — Perf record covers both shapes and both clients (F-001, F-003, F-005)

**Done when:** `lua tests/perf.lua` and `KA0S_KIT_CLIENT=forever lua tests/perf.lua` both exit 0 with
`dialOpenCloseRing` present. `docs/testing.md` and `docs/performance.md` carry today's figures for both
profiles.

| Task | Role | Implements | Files |
|---|---|---|---|
| T3 | perf-author | C-01 | `tests/perf.lua` |
| T4 | lua-refactorer | C-05 | `modules/Anim_Ghost.lua` |
| T5 | doc-sync | C-02 | `docs/testing.md`, `docs/performance.md` |

T4 lands before T3 sets the new ceiling, so the ceiling is measured on the cheaper code. T5 is last and
uses T3's run.

## Milestone M3 — Debug arguments gated (F-004)

**Done when:** both suites are green and SMOKE-3 passes.

| Task | Role | Implements | Files |
|---|---|---|---|
| T6 | lua-refactorer | C-04 | `modules/SendEngine.lua`, `core/Compat.lua` |

## Critical path and concurrency

- T1 → T2 (same feature, ordered by intent; `tests/test_autothank.lua` vs `modules/AutoThank.lua`).
- T4 → T3 → T5 (T3's ceiling depends on T4; T5's figures on T3).
- T6 touches `modules/SendEngine.lua` and `core/Compat.lua`, which no other task touches:
  **parallelizable** with M1 and M2.
- M1 and M2 share no files: **parallelizable**.
- `docs/test-cases.md` and `README.md` move only in T1. No other task adds or renames a case. The perf
  scenarios are not cases (`testing-§7`).

## Checkpoints

1. After T1: the new cases are green against the **unchanged** `AT.Macro` (a characterization case that
   is red before the split is pinning the wrong behavior).
2. After M2: a human reads both perf runs side by side before the ceilings are committed. A ceiling is
   set only from a measured figure.
3. Before the release: the in-client SMOKE-1 bundles exist on both clients.

## Commit strategy

One commit per task, on the current branch, each passing the green gate (`lua tests/run.lua`, the
Forever run, `luacheck`, the seed tests):

- T1 `RV1208-1: Pin AT.Macro's three modes and caps before the split`
- T2 `RV1208-2: Split AT.Macro into the emote and whisper lines (CCN 16 -> under 15)`
- T4 `RV1208-3: The ghost's reset makes no empty table per texture`
- T3 `RV1208-4: A callout-ring dial scenario, measured on both clients`
- T5 `RV1208-5: Perf record for both profiles and both dial shapes`
- T6 `RV1208-6: Build press, Thank and caster debug lines only with logging on`
