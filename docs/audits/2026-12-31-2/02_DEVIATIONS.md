# 02 — Deviations: Ka0s Quick Comms

Audited against **v2.154.0** at `c86b09a`. Prefix `QC-`; the one new ID is QC-51. Grades are by impact:
a failure no player can meet is Low even where the rule is a MUST, and each entry names the MUST.

## Tally

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 0 | 2 | 0 | **2** |
| **Total including dependents** | 0 | 0 | 2 | 0 | **2** |
| **MUST failures (roots)** | 0 | 0 | 2 | 0 | **2** |
| **MUST failures (including dependents)** | 0 | 0 | 2 | 0 | **2** |

Basis: roots only in the first and third rows. No dependent is filed, so the two totals agree. Ratified
register rows and observations are listed below and counted in no row.

**Verdict: minor deviations.** Nothing found can break the addon for a player. The owner has already said yes to both.

## Catalog

| ID | Rule | Grade | Strength | Description | Fix direction |
|---|---|---|---|---|---|
| QC-50 | `slash-commands-§7` (every timer canceled; no SavedVariables write while disabled) | Low | MUST | **Recurring; accepted, not built yet.** At a login with the addon stored off, `QC:OnEnable` takes the `disabled` hold (`core/QuickComms.lua:169`) and then arms the skin picker's two-second timer (`:176`). `NS.ScheduleSkinPicker` (`core/SkinSetup.lua:669`) does not ask whether the addon is stood down. The timer shows nothing, but writes `db.global.skinNotice` when another Ka0s addon has claimed the notice this session. Low: one timer that ends itself, one internal marker written at most once per account and notice version. | Return early in `NS.ScheduleSkinPicker` while stood down; assert no timer and no write in "disabled 7". |
| QC-51 | `debug-logging-§4` (MUST NOT build the message before the call), `debug-logging-§8` (trace the main flows) | Low | MUST | **New here; already found by the debug-coverage step and accepted by the owner.** Nineteen `NS.Debug` calls build text with logging off, for example `modules/Surfaces.lua:621`. Several main flows can also end with no line saying why: a buff that brings no toast, a press that sends nothing, a pad that stays hidden, a held update that fails, a deleted profile. The full list is rows DC-1 to DC-13 of `docs/debug-coverage/2026-12-31/03_FIX_LIST.md`. Low: the cost is small strings, and the gaps only make a pasted log less useful. | Build those rows as that bundle's plan says. No separate work under this ID. |

QC-51 is one root because the thirteen rows have one cause, the addon's own trace call sites, and one owner decision
set. Its answers are filed in the attempt file under the `DEBUG:` ids. Rows DC-1 to DC-6 block the release through
releasing-§2's debug-coverage check, not through this audit's grade.

## Closed since the previous audit

| ID | How | Commit |
|---|---|---|
| QC-39 | "disabled 4" dispatches `debug diagnostics` (`tests/test_disabled.lua:123-124`) | `89f29b2f` |
| QC-45 | `docs/settings-panel.md:1056` is `## Fixed by design`, the last section | `603c4bce` |
| QC-46 | The thirteen places corrected; the figures were re-counted and match | `12eb1cd4` |
| QC-47 | Three files split; the other entries point at this ID | `c01c21c4` |
| QC-48 | Ratified: register row, now QC-R13 | `c214ef67` |
| QC-49 | Ratified: register row, now QC-R12 | `c7171e91` |

## Recorded deviations (ratified, not counted)

| ID | Register row | Status at this run |
|---|---|---|
| QC-R1 | `standalone-windows`, `library-stack-§8`: close mark of the two template windows | Accepted, trigger not fired |
| QC-R2 | `standalone-windows`: edge of the two template windows | Accepted, trigger not fired |
| QC-R4 | `testing`: the `char` shim over the kit's AceDB fake | Accepted; the kit is still revision 84 |
| QC-R5 | `library-stack-§7`, #47: restriction tracker and readers | Accepted; the vendored LibKa0s has no restriction reader |
| QC-R6 | `frame-layering-§1`, `-§4`: dial strata, level bands | Accepted, trigger not fired |
| QC-R7 | `library-stack-§7`: IconStyle and the glow lifecycle | Accepted, trigger not fired |
| QC-R8 | `frame-layering-§1`: pads at `DIALOG` | Accepted, trigger not fired |
| QC-R9 | `frame-layering-§4`: the dial's secure catcher | Accepted, trigger not fired |
| QC-R10 | `anti-patterns` #20: the player's macro text | Accepted; no import path exists |
| QC-R11 | `performance-§13`: a surface draw is one step | Accepted, **watch it**: see *Observations* |
| QC-R12 | `skinning-§11`: Zoom defaults to 0 | Accepted 2026-12-22, trigger not fired |
| QC-R13 | `standalone-windows`, #134: dial, toast and popup close outside the fader | Accepted 2026-12-31, trigger not fired |

## Observations (not findings)

- **QC-R11's trigger is still unsettled.** It re-opens at a dial draw over 16 ms offline. The largest
  `battlegroundEnter` step measured 16.5, 14.0 and 17.5 ms in three runs of one tree, at a load average of 13 to 15.
  Byte and call counts did not move, so the spread is load and the trigger is not called fired. A quiet-machine run
  or a `/qc perf` capture settles it.
- **Issue #10 (*Gray out Faded alpha while Fade is Never*) looks done.** Commit `f485a02e` built it and smoke row
  SREV-10 checks it, but the issue is still open.
- **Two plans still read "Status: awaiting rulings"** though their answers are in the attempt file:
  `docs/debug-coverage/2026-12-31/04_PLAN.md:3` and `docs/settings/2026-12-31/04_PLAN.md:1`. Their own steps close them.
- **`QuickComms.toc:102` says "the next nine files"**; fourteen follow. Already saved for the owner by the docs step.
- **The watch list's size column shows the sizes before the QC-47 splits** until the next release run writes it again.
- **While disabled, two `OnUpdate` scripts can be left in place.** One is on the hidden thank toast, which never runs.
  The other is the library's own timing of the debug window after `diagnostics` opens it, an act the player asked for.
- **Open issues:** #5, #7, #9, #10, #12. The declined #2 and #11 owe no register row.
