# 02 — Deviations: Ka0s Quick Comms

Audited against **v2.153.1** at `b5a23d7`. Prefix `QC-`; the one new ID is QC-50. Grades are by impact:
a doc-, test- or record-only failure is Low even where the rule is a MUST, and each entry names the MUST.

## Tally

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 0 | 7 | 0 | **7** |
| **Total including dependents** | 0 | 0 | 7 | 0 | **7** |
| **MUST failures (roots)** | 0 | 0 | 7 | 0 | **7** |
| **MUST failures (including dependents)** | 0 | 0 | 7 | 0 | **7** |

Basis: roots only in the first and third rows. No dependent is filed, so the two totals agree. Ratified
register rows and observations are listed below and counted in no row.

**Verdict: minor deviations.** Nothing found can break the addon for a player.

## Catalog

| ID | Rule | Grade | Strength | Description | Fix direction |
|---|---|---|---|---|---|
| QC-39 | `slash-commands-§7` (step 7), `debug-logging-§14` | Low | MUST | **Recurring.** `tests/test_disabled.lua` dispatches `diagnostics` while disabled (`:121`, `:348`) but never `debug diagnostics`. The form does answer (E5); no test pins it. | Dispatch it in the disabled suite and assert it answers. |
| QC-45 | `options-ui-§27`, `documentation-§3` | Low | MUST | **Recurring.** `docs/settings-panel.md` does not end in a `## Fixed by design` section. Its last headings are `:1034` and `:1038`. | Add the section with its six-column table. |
| QC-46 | `documentation-§5`, `documentation-§6` | Low | MUST | **Recurring.** Live docs disagree with the tree in thirteen places: the LibKa0s version (four, now v1.151.1), the wired-major count, an interface line, a sentence on pruned files, five file sizes and one register citation. The list is in `03_EVIDENCE.md` E6. | Correct each line. |
| QC-47 | `automated-tests-§4`, `performance-§10`; anti-pattern #53 | Low | MUST | **Recurring.** Ten of the 16 watch-list files have been *Accepted* for three or more consecutive release runs. The peels owed by `modules/Library.lua` (1,494 lines) and `tests/test_callout_popup.lua` have not been made. | Peel the three files nearest the cap; point the other entries at this ID. |
| QC-48 | `standalone-windows` (*Fading in and out*); anti-pattern #134; `documentation-§3` | Low | MUST | **Recurring.** Three things the addon shows do not fade through the library in both directions, and no register row covers them: the Comms Dial (its own animations), the thank toast (a hand-written alpha ramp) and the callout popup (closes with a bare `Hide`). | Record the three as one register row, and correct the toast comment that says the library has no fade. |
| QC-49 | `skinning-§11`, `documentation-§3`; anti-pattern #140 | Low | MUST | **Recurring.** The Icons tab's Zoom defaults to 0 and its slider starts at 0; the rule asks for a default of at least 0.08. The owner's 2026-12-22 ruling that 0 stays is only in a re-vendor bundle, so it is not ratified. | File the register row. |
| QC-50 | `slash-commands-§7` (*Every timer … is canceled*; no SavedVariables write while disabled; step 4) | Low | MUST | **New.** At a login with the addon stored off, `QC:OnEnable` takes the `disabled` hold (`core/QuickComms.lua:171`) and then arms the skin picker's two-second timer (`:178`). `NS.ScheduleSkinPicker` (`core/SkinSetup.lua:669-675`) does not ask whether the addon is stood down. The timer fires, shows nothing, and writes `db.global.skinNotice` when another Ka0s addon has claimed the notice this session. The suite's disabled-login case (`tests/test_disabled.lua:158`) counts no timers. Low: one timer that ends itself after two seconds, one internal marker written at most once per account and notice version, nothing shown or printed. The like finding QC-33 was graded the same. The code dates from 2026-10-29; earlier audits missed it. | Return early in `NS.ScheduleSkinPicker` while stood down; assert no timer and no write in the disabled-login case. |

## Recorded deviations (ratified, not counted)

| ID | Register row | Status at this run |
|---|---|---|
| QC-R1 | `standalone-windows`, `library-stack-§8`: close mark of the two template windows | Accepted, trigger not fired |
| QC-R2 | `standalone-windows`: edge of the two template windows | Accepted, trigger not fired |
| QC-R4 | `testing`: the `char` shim over the kit's AceDB fake | Accepted; the kit is still revision 84, with no `char` |
| QC-R5 | `library-stack-§7`, #47: restriction tracker and readers | Accepted; the vendored LibKa0s has no restriction reader |
| QC-R6 | `frame-layering-§1`, `-§4`: dial strata, level bands | Accepted, trigger not fired |
| QC-R7 | `library-stack-§7`: IconStyle and the glow lifecycle | Accepted, trigger not fired |
| QC-R8 | `frame-layering-§1`: pads at `DIALOG` | Accepted, trigger not fired |
| QC-R9 | `frame-layering-§4`: the dial's secure catcher | Accepted, trigger not fired |
| QC-R10 | `anti-patterns` #20: the player's macro text | Accepted; no import path exists (issue #12 is open) |
| QC-R11 | `performance-§13`: a surface draw is one step | Accepted, **watch it**: see *Observations* |

## Observations (not findings)

- **QC-R11's trigger is still unsettled.** It re-opens at a dial draw over 16 ms offline. The largest
  `battlegroundEnter` step measured 13.9, 15.3, 18.0 and 17.6 ms in four runs of one tree, at a load average near
  8. Byte and call counts did not move, so the spread is load and the trigger is not called fired. A quiet-machine
  run or a `/qc perf` capture settles it.
- **`options-ui-§36` does not resolve yet.** Eleven live files cite it (12 uses) for the save boxes. The published
  section file ends at §35; §36 is on the standard's unmerged save-box branch (v2.154.0). The citation becomes true
  when that is published. It belongs to the standard, so it is not a finding here, but the addon should not
  release before it.
- **The settings run has happened.** `docs/settings/2026-12-30/` exists and its rulings are answered in the
  attempt file, waiting for that step. The previous audit's "coverage has not run" no longer applies.
- **The test record is one release old**, 36 commits behind HEAD. That is normal between releases.
- **After a disable from everything open**, one `OnUpdate` script stays on the thank toast's preview card, which is
  hidden and so never runs it, and the send cooldown's secure header stays shown: it has no art and no
  registration. Neither costs or shows anything.
- **Open issues:** #5, #7, #9, #10, #12, all enhancements. The declined #2 and #11 owe no register row.
- **No debug-coverage bundle exists**, so releasing-§2.B18 has nothing to read.
