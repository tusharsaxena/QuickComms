# Test and sim mode re-look, 2027-01-01: coverage

Rows from `01_INVENTORY.md` 1.1. Sources: **T** test mode, **P** Preview as or the edit preview, **K** a headless case,
**M** a smoke row. No simulator (no `S`) and no unlock preview (no `U`). The marks are those found **before** this run's
fixes.

| # | Row | Clients | T | P | K | M |
|---|---|---|---|---|---|---|
| N1 | The send sound on a click | Both | T | P: Preview as | `test_preview` TS-1 | SREV-14 |
| N2 | The send sound in the edit preview | Both | n/a | P | **no** | **no** |
| N3 | The send sound on a click the preview cooldown holds (silent, as live) | Both | T | P | **no** | **no** |
| N4 | A previewed callout that would send nothing | Both | n/a: a placeholder always echoes | P, **but wrong:** it flashes and sounds as sent | the echo and the sweep only (`test_preview`, `test_cooldown` TS-REV) | no |
| N5 | Hyjal Summit and The Barrow Deeps | Forever | n/a | P: two entries | `test_client_data`; `test_preview`'s menu cases walk the list | FOREVER-29 |
| N6 | *Sparkle scale* | Both | T: with *Show glow* on | P | `test_settings_review` SR-1 | SREV-15 |
| N7 | The new debug and report lines | Both | n/a: draw nothing | n/a | `test_debug_trace` | DBG-1 to DBG-8 |
| N8 | A login with the addon off | Both | n/a: draws nothing | n/a | `test_disabled` | SKIN-38 |

N4 was seen in a scratch copy. A smart-group callout previewed under Solo prints `(nothing sent: You are not in a
group.)`, flashes and plays the sound. The same callout pressed live does neither, because no send result arrives. The
flash dates from 2026-12-09; the sound joined it on 2026-12-31.

## Totals

| Best mark | Rows |
|---|---|
| T or P | 6 (N1 to N6), one of them wrong (N4) |
| K only | 0 |
| `—` in the modes | 0 |
| `n/a` | 2 (N7, N8) |

Retail has one row fewer: N5 is Forever's.

## Event-driven features with no scenario step

There is no simulator (D1). Nothing new follows an event, so the last bundle's list stands.

## The standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode*, the marker, the strip and the fade | Unchanged code, and compliant as `docs/test-sim/2026-12-31/02_COVERAGE.md` records |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant: the placeholders carry no id |
| preview-mode, *Sample characters* | Compliant (`test_sample_names`) |
| preview-mode, *Kept current at every release*, coverage | Every drawn row is reachable. N2 and N3 lacked a case |
| The same, currency | Compliant: both place lists are on the current builds |
| The same, fidelity | Compliant: no field, option or control a mode uses went away. N4 is a wrong cue on a click, not a break |
| events-frames-taint, sends under a mode | Compliant: `test_preview` asserts that no click sends |
| options-ui-§36 | No settings page has a save box, and no mode draws one |
| localization | No new label |
