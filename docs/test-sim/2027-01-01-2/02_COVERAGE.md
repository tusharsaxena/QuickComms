# Test and sim mode re-look, 2027-01-01, second: coverage

Rows from `01_INVENTORY.md` 1.1. Sources: **T** test mode, **P** Preview as or the edit preview, **K** a headless case,
**M** a smoke row. The marks are those found **before** this run's fixes. Every row is the same on both clients.

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| N1 | A previewed callout that would send nothing: its reason, with no feedback | n/a: a placeholder always echoes | P: Preview as | `test_preview` TS-2, pad and dial | SREV-16 |
| N2 | The same in the edit preview | n/a | P | **no** | no: the same function draws it |
| N3 | A callout with several actions, one of which would act: felt as sent | n/a | P | **no** | no |
| N4 | A previewed callout that would send, and a placeholder: flash, glow and sound | T | P | `test_preview` TS-1, TS-2, TS-4 | SREV-14, SREV-16, PAD-29, DIAL-45; **PREVIEW-10 says the opposite** |

N4 of `docs/test-sim/2027-01-01/02_COVERAGE.md`, the wrong cue, is closed.

## Totals

Four rows, all drawn by test mode or a preview. None is `K` only and none is uncovered in the modes. Two lacked a case,
and one smoke row was out of date.

## Event-driven features with no scenario step

There is no simulator (`SIM:2026-12-09:D1`, left by the owner). Nothing new follows an event.

## The standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode, the test mode, the marker and the strip, the sample characters | Unchanged code, compliant as the last bundle records |
| preview-mode, *Kept current at every release* | Coverage and currency: compliant. Fidelity: the click's cue now matches a live press |
| events-frames-taint, sends under a mode | Compliant: TS-2 asserts that no click sends |
