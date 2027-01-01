# Test and sim mode re-look, 2026-12-31: coverage

Rows from `01_INVENTORY.md` 1.1, and the two older rows still open. Sources: **T** test mode, **P** Preview as or the
edit preview, **K** a headless case, **M** a smoke row. No simulator (no `S`) and no unlock preview (no `U`). Every row
is the same on Retail and on WoW Forever. The marks are those found **before** this run's fixes.

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| N1 | The toast's scale | T: sample toast | n/a | `test_settings_review` D-1 | SREV-2 |
| N2 | The toast's sound | T: sample toast | n/a | `test_settings_review` D-1 | SREV-3 |
| N3 | *Reset toast position* with a toast on screen | T: sample toast | n/a | **no:** the D-1 case checks the stored value only | SREV-2 |
| N4 | A profile switch with a toast on screen | T: sample toast | n/a | **no** | **no** |
| N5 | The toast's duration | n/a: the sample stays up so it can be placed | n/a | `test_settings_review` D-1 | SREV-1 |
| N6 | A buff turned down by *Minimum buff duration* or *Thanks interval* | n/a: draws nothing | n/a | `test_settings_review` D-2 | SREV-4, SREV-5 |
| N7 | **The send sound and its channel** | **—** (a test click is silent) | **—** | `test_settings_review` D-3 | SREV-6, SREV-7 |
| N8 | *Show callout tooltips* off, pad and dial | T | P | **live buttons only** | SREV-8, live only |
| N9 | The live buttons back at the combat edge | n/a: a transition | n/a | `test_surface_steps` TS-1 | PAD-36 |
| N10 | Grayed rows, defaults and units in the panel | n/a: settings panel | n/a | `test_settings_review` | SREV-9 to SREV-12 |
| N11 | The save boxes | n/a: settings panel | n/a | `test_save_boxes` | SAVE-1 to SAVE-7 |
| N12 | *Tool window scale* | n/a: the library's windows | n/a | `test_fade` | FADE-10, FADE-12 |
| 11 | An empty pad (2026-12-09) | — | P: a situation no group on the pad is for | **no** | **no** |
| 13 | A long callout label cut to its button (2026-12-09) | T: a narrow *Button width* cuts the shipped names | P: the player's own | `test_pad_render` | PAD-10 sets the width |

Two marks correct the 2026-12-09 matrix. Row 11 read K only, but Preview as draws an empty pad whenever the pad has no
group for the previewed situation, even one that hides itself live. Row 13 read K only, but test mode redraws as *Button
width* moves, and a narrow button cuts the shipped names.

## Totals

| Best mark | Rows (both clients) |
|---|---|
| T or P | 7 (N1 to N4, N8, 11, 13) |
| K only | 3 (N5, N6, N9), none of which a mode can draw |
| `—` in the modes | 1 (N7) |
| `n/a` | 3 (N10 to N12) |

## Event-driven features with no scenario step

There is no simulator (D1). The release adds two behaviors that follow an event: which buffs bring a toast (N6) and the
sound of a send (N7). A simulator could play N6. It could not play N7 as a send, because it may not send.

## The standards check (v2.153.1)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode*: session-only, refused in combat, ended by combat | Compliant (`test_preview`, `test_surface_steps`) |
| preview-mode, *A test mode MUST say so on the display*, *Where the strip sits* | Compliant. The empty pad carries PREVIEW too (row 11, now pinned). The toast carries the tag in its own text |
| preview-mode, *A display fades in and out* | Compliant. The dial, the toast and the callout popup's close are ratified rows of `docs/ARCHITECTURE.md`, `## Documented deviations` (QC-48), which closes the side finding carried since 2026-12-16 |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant: the placeholders carry no id |
| preview-mode, *Sample characters* | Compliant (`test_sample_names`) |
| preview-mode, *Kept current at every release*, coverage | One display-side gap, N7. The rest is drawn, or says why not here and in `docs/testing.md` |
| The same, currency | Compliant: no game id in the placeholders, and the place lists were validated today |
| The same, fidelity | Compliant: every field and control the modes use is still there |
| options-ui-§15, launcher-§2, slash-commands | Unchanged: the three switches drive `P.SetTestMode` |
| localization | No new label |
