# 02 — Deviations: Ka0s Quick Comms

Audited against **v2.153.1** at `7dcb724`. Prefix `QC-`; new IDs continue at QC-45. Grades are by impact:
a doc-, test- or record-only failure is Low even where the rule is a MUST, and each entry names the MUST.

## Tally

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 0 | 6 | 0 | **6** |
| **Total including dependents** | 0 | 0 | 6 | 0 | **6** |
| **MUST failures (roots)** | 0 | 0 | 6 | 0 | **6** |
| **MUST failures (including dependents)** | 0 | 0 | 6 | 0 | **6** |

Basis: roots only in the first and third rows. No dependent is filed, so the two totals agree. Ratified
register rows, coverage items and review items are listed below and counted in no row.

**Verdict: minor deviations.** Nothing found can break the addon for a player.

## Catalog

| ID | Rule | Grade | Strength | Description | Fix direction |
|---|---|---|---|---|---|
| QC-39 | `slash-commands-§7` (step 7), `debug-logging-§14` | Low | MUST | **Recurring.** `tests/test_disabled.lua` dispatches `diagnostics` while disabled (`:121`, `:348`) but never `debug diagnostics`. That form is run only on a degraded load (`tests/test_slash.lua:129`). | Dispatch it in the disabled suite and assert it answers. |
| QC-45 | `options-ui-§27`, `documentation-§3` | Low | MUST | `docs/settings-panel.md` does not end in a `## Fixed by design` section. Its last headings are `:1009` and `:1013`. | Add the section with its six-column table. |
| QC-46 | `documentation-§5`, `documentation-§6` | Low | MUST | Live docs disagree with the tree in eleven places: the LibKa0s version (four), the wired-major count, an interface line, a sentence on pruned files, three file sizes and one register citation. The list is in `03_EVIDENCE.md` E6. | Correct each line. |
| QC-47 | `automated-tests-§4`, `performance-§10`; anti-pattern #53 | Low | MUST | Ten of the 16 watch-list files have been *Accepted* for three or more consecutive release runs. Four of the entries say so themselves and are still open. The peels owed by `modules/Library.lua` (1,494 lines) and `tests/test_callout_popup.lua` have not been made. | Peel the three files nearest the cap; point the other entries at this ID. |
| QC-48 | `standalone-windows` (*Fading in and out*); anti-pattern #134; `documentation-§3` | Low | MUST | Three things the addon shows do not fade through the library in both directions, and no register row covers them: the Comms Dial (its own animations), the thank toast (a hand-written alpha ramp) and the callout popup (closes with a bare `Hide`). | Record the three as one register row, and correct the toast comment that says the library has no fade. |
| QC-49 | `skinning-§11`, `documentation-§3`; anti-pattern #140 | Low | MUST | The Icons tab's Zoom defaults to 0 and its slider starts at 0; the rule asks for a default of at least 0.08. The owner ruled on 2026-12-22 that 0 stays, but the ruling is only in a re-vendor bundle, so it is not ratified. Game icons are still cropped at 0.08 when drawn. | File the register row. |

## Recorded deviations (ratified, not counted)

| ID | Register row | Status at this run |
|---|---|---|
| QC-R1 | `standalone-windows`, `library-stack-§8`: close mark of the two template windows | Accepted, trigger not fired |
| QC-R2 | `standalone-windows`: edge of the two template windows | Accepted, trigger not fired |
| QC-R4 | `testing`: the `char` shim over the kit's AceDB fake | Accepted; kit 84 still has no `char` |
| QC-R5 | `library-stack-§7`, #47: restriction tracker and readers | Accepted; LibKa0s v1.150.0 publishes none of the four readers |
| QC-R6 | `frame-layering-§1`, `-§4`: dial strata, level bands | Accepted, trigger not fired |
| QC-R7 | `library-stack-§7`: IconStyle and the glow lifecycle | Accepted, trigger not fired |
| QC-R8 | `frame-layering-§1`: pads at `DIALOG` | Accepted, trigger not fired |
| QC-R9 | `frame-layering-§4`: the dial's secure catcher | Accepted, trigger not fired |
| QC-R10 | `anti-patterns` #20: the player's macro text | New since the last audit. Accepted; no import path exists (issue #12 is open) |
| QC-R11 | `performance-§13`: a surface draw is one step | New since the last audit. Accepted, **watch it**: see *Observations* |

## Coverage and review items (not findings)

- **Coverage has not run.** There is no `docs/settings/` or `docs/settings-coverage/` bundle, so an
  uncovered element is an item for the next `/dev-copilot:wow-settings` run, not #141. The register's
  section itself is owed regardless (QC-45).
- **The panel review has not run.** The one word-list hit in the settings files is the key binding's name,
  *Toggle Comms Pads* (`settings/SlashVerbs.lua:214`), left for that run.
- **No debug-coverage bundle exists**, so releasing-§2.B18 has nothing to read.

## Observations

- **QC-R11's trigger is close.** It re-opens at a dial draw over 16 ms offline. The largest
  `battlegroundEnter` step measured 17.4, 12.4, 14.1 and 16.2 ms in four runs of one tree on a busy
  machine; the recorded release run has 15.1. The spread is load, and the byte and call counts did not
  move, so this run does not call the trigger fired. A quiet-machine run or a `/qc perf` capture settles it.
- **The test record is one release old**, 22 commits behind HEAD. That is normal between releases; the
  next release run replaces it. The CCN 16 half of QC-14 is gone (highest is 15).
- **Open issues:** #5, #7, #9, #10, #12, all enhancements. Of the two declines, #2 is a feature and #11's
  rule now permits what it declined, so neither owes a register row.

## Prior IDs verified closed

QC-14, QC-16, QC-31, QC-32, QC-33, QC-34, QC-35, QC-36, QC-37, QC-38, QC-40, QC-41, QC-42 and QC-44.
The line that proves each is in `03_EVIDENCE.md` E8.
