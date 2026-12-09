# Test and sim mode re-look, 2026-12-09: plan and ledger

Phase 2b, the execute step. Files `01_INVENTORY.md`, `02_COVERAGE.md` and `03_FIX_LIST.md` are frozen from the
approval below. Only this file's ledger moves after that.

## Approval

**Decision: approved, with two corrections to how fixes are built.** The run lead approves on the owner's behalf,
following the owner ruling in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`. I read the fix list
against the code it cites: `modules/Dial.lua:245-251`, `modules/Dial_Render.lua:193-217` and `:425-431`,
`modules/Surfaces.lua:254-289` and `:595`, `modules/Pad_Render.lua:239-252`, `modules/SendEngine.lua:593-601`,
`modules/Glow.lua:131-150`, `defaults/BuiltIns.lua` and `libs/LibKa0s/Widgets.lua` (`TestStrip`, `DockTestStrip`, the
`hud` dock). Every cited line says what the fix list says it does. The baseline was green on both clients:
luacheck 0/0, and 2166 passed, 0 failed, 1 skipped under Retail and under Forever.

No item is dropped. TS-3 needs no code in this pass, because its gap row was already written (see D3).

## Open decisions, answered

| # | Answer | Why |
|---|---|---|
| D1 | **No simulator in this pass. It is recorded as Deferred.** | Preview as already draws every static outcome that a simulator's steps would reach. The edges a simulator adds (the lockdown lift, a stranger's buff) are a feature-sized change: a seam over `NS.Compat`, the Master-controls *Sim mode* row, the launcher entry and the `sim` verb. This addon's live risk is in combat, and a simulator refuses in combat. TS-7 writes the reason into `docs/testing.md`. |
| D2 | **The strip shows in test mode only.** Preview as and the edit preview keep `PREVIEW` on the hub. | preview-mode's *A test mode MUST say so* binds the explicit test mode. Whether the preview flavors owe a strip is gap row 2 in the run's gaps file. |
| D3 | **Keep the pad's handle-label marker. TS-3 needs no code.** | The label is localized, readable without hovering and on screen in every layout, which is the reasoning behind the v2.114.0 MAY. A second strip docked beyond the handle would stack two bands above every pad. The question is gap row 1 in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/QuickComms.md`, which is already written. If the standard rules the other way, the fix is the `dock = "anchor"` strip that the fix list describes. |
| D4 | **Take TS-4.** | It is the only K-only state that a player configures (Icons > Glow > When: After sending). |
| D5 | **Take TS-5, TS-6 and TS-7.** | Each is small and touches its own files. |

## Claude's calls (how each fix is built)

- **TS-1, what the strip docks to.** The dial's header is only as large as the hub (`modules/Dial.lua:360`), so a
  strip docked to the header would span the hub, not the disc. The dial instead gets `qcBox`, a plain frame with
  the mouse off. `R.PlaceTips` sizes it on every rebuild to the drawn dial: the disc's width, from the ring
  title's top to the page row's bottom. The strip docks `hud` on that box, which puts it outside the dial and
  lets it follow a radius change. Without the library, `NS.MakeTestStrip` answers nil and the hub keeps
  `TEST MODE` as the marker. The strip's text is the existing `L["TEST MODE"]` key, so no locale key is added.
- **TS-1, a correction to the characterization test.** The fix list asserts `strip.kind == nil` for amber. The
  library sets `kind = "test"` on every strip that is not a sim strip (`libs/LibKa0s/Widgets.lua`, `TestStrip`),
  so the case asserts `"test"`.
- **TS-4, where the paint lives.** `SendEngine` does not learn about surfaces. Each pad button and dial wedge
  carries a `qcPreviewSent` callback, set where the surface builds it. The echo branch calls it after the echo
  prints. Each surface plays its own sent flash and its After sending glow on that one button, using its own
  flash timer. Nothing goes on the bus, the guard is not stamped and no echo is awaited.
- **TS-5's Retail order** stays as it is, because `BI.Seeded()` on Retail lists the same sets in the same order.

## Rows left for later

- **Row 11, the empty pad** (Visibility Always, no group), and **row 13, a long callout label.** Both stay K-only,
  for the reasons in `03_FIX_LIST.md`.
- **The simulator (D1).** Deferred. Revisit if the owner wants the lockdown lift to be watchable.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS-1 | done | 46a7ace |
| TS-2 | done | 817a352 |
| TS-3 | done (no code: standard gap row 1) | 4bf7d70 (the plan) |
| TS-4 | done | c4ac83a |
| TS-5 | done | 71e860b |
| TS-6 | done | the TS-6 and TS-7 commit |
| TS-7 | done | the TS-6 and TS-7 commit |

## Result

The matrix totals, before and after. There are 48 rows in all.

| | Retail before | Retail after | Forever before | Forever after |
|---|---|---|---|---|
| Covered by T / P | 38 | 40 | 37 | 40 |
| K only | 4 (11, 16, 41, 47) | 2 (11, 47) | 4 | 2 |
| Gaps (`—`) | 0 | 0 | 1 (28) | 0 |
| `n/a` | 6 | 6 | 6 | 6 |

- **Rows 16 and 41** become T for the sent flash and the After sending glow (TS-4). The guard's dim stays
  K-only on purpose, because a preview click stamps no guard.
- **Row 40** is now a `TestStrip` on the dial (TS-1). **Row 28** on Forever wears only the sets Forever
  seeds (TS-5).
- **Smoke rows owed** (Results blank, written `owed`): DIAL-44, PAD-29, DIAL-45 and FOREVER-28 are new.
  DIAL-9 and DIAL-29 lost their pass marks because their expected results changed.
- **The gate after the last fix:** luacheck 0/0. Under Retail and under Forever, 2172 passed, 0 failed,
  1 skipped.
