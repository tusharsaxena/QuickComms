# Test and sim mode re-look, 2026-12-26: coverage

Rows from `01_INVENTORY.md` 1.1, narrowed to what changed since `2.1.0-release`. The matrices of
`docs/test-sim/2026-12-09`, `2026-12-14` and `2026-12-16` stand as their fixes left them and are not repeated.

Sources: **T** test mode (`/qc test`), **P** Preview as or the edit preview, **K** a headless case, **M** a smoke
row. No simulator (no `S`), no unlock preview (no `U`). Every row is the same on Retail and on WoW Forever.

## The stepped rebuild (QC-PL-1) under the modes

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| R1 | Turning a mode on draws every pad and dial on the placeholder or previewed plan, a step a frame | T | P | `test_surface_steps:157` (stepped: a forced reason redraws every surface) | PL-R rows (owner-passed 2026-12-25) |
| R2 | Turning a mode off out of combat draws the live plan back | T | P | `test_preview`, `test_fade` (flushed in the caller's frame, `tests/run.lua:53-65`) | PREV-*, FADE-9 |
| R3 | **A mode ended by combat start: the live, armed buttons are drawn before lockdown, and the strip goes** | **— (by code the test plan, its disarmed buttons and its `TEST MODE` strip stay for the whole fight, 01 1.1)** | **— (the same for `PREVIEW`)** | **K that cannot fail:** `test_preview:61, 74, 148` run under the flush wrapper; `test_surface_steps:191` covers combat under a filed run, not a mode's end at the edge | **—** |
| R4 | A mode turned on while a stepped run is still filed takes the newest state | T | P | `test_surface_steps:219` (a request under a run files every surface again) | — (not player-distinguishable) |
| R5 | The stand-down cancels a filed run under a mode | T | P | `test_surface_steps:208` | — |

## The other changes

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| E1 | The edit preview starts a frame after the Groups page shows | n/a | P | `test_edit_preview` *[QC-PL-2]* | PL-R rows |
| E2 | The edit preview ends when the Groups page hides, with its tabs now kept | n/a | P | `test_edit_preview` (page `onHide`) | FU-QC-1..6 |
| E3 | The held skin picker enters test mode a frame after combat ends | T | n/a | `test_skin_picker` *in combat a start waits for PLAYER_REGEN_ENABLED, once* | PL-R rows |
| E4 | Icon art cropped 0.08 on the test faces and previewed faces | T | P | `test_icon_style`, `test_window_icons` | IR-* rows |
| E5 | The Preview as window's title without the brand | n/a | P | `test_title_bars` | WT rows (owner-passed 2026-12-19) |

## Totals

| Best mark | Rows (both clients) |
|---|---|
| T or P | 9 |
| K only | 0 |
| `—` | 1 (R3, whose only K cannot fail) |
| `n/a` | 0 |

## Event-driven features with no scenario step

QuickComms has no simulator (D1, Deferred since 2026-12-09). The release added no event-driven feature; R3 is a
transition at an event (the combat edge), which neither mode can show by design, so it is a case and a smoke row.

## The standards check (v2.142.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode*: session-only, refused in combat, **ended when combat starts** | The mode's state ends (compliant); what it drew does not (R3). preview-mode's "MUST clear the preview and return to live data when the preview verb is toggled off" is met out of combat and missed at the combat edge until combat ends. A render defect, reported under the fix list's side findings, with the case that pins it as TS-1. |
| preview-mode, *A test mode MUST say so on the display* / *Where the strip sits* | Every layout keeps its marker while a mode is on. After R3 the reverse holds: a `TEST MODE` or `PREVIEW` strip stays on a pad whose mode has ended, so the marker misstates live buttons as test data for the fight. Same root cause as R3. |
| preview-mode, *A display fades in and out* | Unchanged since TS2 (TS-5 of 2026-12-16 pinned it). The dial's fade exemption is still unratified (side finding carried). |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant: placeholders carry no item, spell or currency id; previewed tooltips answer from their own values. |
| preview-mode, *Sample characters* rules 1-6 | Compliant (`Sim.SampleYou`, `Sim.SampleCrowd`, `tests/test_sample_names.lua`). |
| preview-mode, *The in-game simulator* | Not shipped (MAY). |
| preview-mode, *Kept current at every release*: coverage | Nothing new to draw: the release's changes are timing, chrome and art (1.1), and the modes draw each (E1-E5). |
| currency | No game-content id in the data. |
| fidelity | Every data field is still read; no option or control a mode sets is gone. **R3 is a fidelity break of the mode's end at combat start**, and the suite's flush wrapper hides it (testing, *a test that cannot fail*). |
| options-ui-§15, launcher-§2, slash-commands | The three surfaces still drive `P.SetTestMode` (`test_master`, `test_slash`, `test_launcher_skin_entry`). |
| performance-§13 | The stepped rebuild is the perf rule's fix; the combat-edge case is the one shape the rule's "never in the regen frame" does not cover: a rebuild the fight must not wait for. |
