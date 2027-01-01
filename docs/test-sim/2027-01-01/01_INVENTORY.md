# Test and sim mode re-look, 2027-01-01: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release chain's
second pass.

- **Standard:** v2.154.0 (2026-12-31), from the sibling checkout, clean and equal to its remote (e0d5927). Its
  `preview-mode` section has not changed since v2.153.1, the version the last bundle names. The one new rule is the save
  box (options-ui-§36), which no mode draws.
- **Vendored library:** LibKa0s v1.152.0 (root `CLAUDE.md`). Between v1.151.1 and v1.152.0 only the options and save box
  files changed, so `Sim.SampleYou` and `Sim.SampleCrowd` answer as before. The addon has no simulator, so the Sim host
  contract does not bind.
- **Clients:** `retail+forever` (`roster_clients.py`).
- **Base:** `docs/test-sim/2026-12-31/`. Its matrix and the older ones stand for what this file does not restate. This
  re-look covers every commit since 25c7c936, the last one that touched that bundle, up to 80a2249f.

## 1.1 What changed that the modes draw

| Change | Commit | What it means for a mode |
|---|---|---|
| A test or preview click plays the send sound (the last bundle's TS-1, the owner's yes) | 48af7cb4 | `previewSent` (`modules/Pad.lua:147`) and `Dial.PreviewSent` (`modules/Dial.lua:680`) call `NS.PlaySendSound`. Both run from `pressEcho` (`modules/SendEngine.lua:741`), after the preview cooldown's check. |
| Hyjal Summit (2981) and The Barrow Deeps (3052) join WoW Forever's raids | b56ef528 | Preview as reads that list (`modules/Preview.lua:192`), so it gains two entries on Forever. |
| *Sparkle size* reads *Sparkle scale* | b4185f4b | A label. Test mode wears the glow as before. |
| The settings pages' text boxes are plain again | 02f78e17 | Settings panel only. The edit preview draws the stored name, as it did. |
| The debug log and the report say why nothing happened (DC-1 to DC-13) | d30ed869, 5c31c6b8, 4ed29773 | Nothing is drawn. A click on a placeholder logs `previewed, nothing sent`; a mode refused in combat logs a line. |
| No skin picker timer at a login with the addon off (QC-50) | e1dc7697 | The picker still enters and leaves test mode the same way. |
| Two unused functions removed | 2ce13d65, 90875a51 | Nothing. |

No placeholder, preset or mock value changed, and no setting was added.

## 1.2 Inventory of test and sim data

As `docs/test-sim/2026-12-31/01_INVENTORY.md` 1.2 lists it, re-read against the code:

- **A. Test mode.** `P.SetTestMode` (`modules/Preview.lua:50`) behind all of its switches; four groups of 4, 8, 12 and 16
  placeholders, deterministic and session-only, and the sample toast (`TH.ShowTest`).
- **B. The unlock preview.** None.
- **C. The simulator.** None (`SIM:2026-12-09:D1`; the owner's answer of 2026-12-31 is to leave it).
- **D. Previews.** Preview as, the edit preview and the skin picker's entry into test mode.
- **E. Sample people.** The library's alone (`tests/test_sample_names.lua`).
- **F. Suites.** As before, plus `test_debug_trace` DC-3 and DC-8 (a placeholder press and a refused mode, in the log) and
  `test_preview` TS-1 (the sound in test mode and under Preview as).
- **G. Smoke rows.** As before, plus SREV-14 (the sound), SREV-15 (the label), FOREVER-29 (the raids) and DBG-1 to DBG-8.
  All are blank.
- **H. Docs.** `docs/testing.md`, `docs/scope.md`, `docs/slash-dispatch.md`, `docs/smoke-tests.md`.

## 1.4 The client split

The sound is the same on Retail and on WoW Forever. The two raids are Forever's alone; their ids were validated against
build 1.60.1.71619 (`docs/seed-research/2026-12-31-forever/`), and FOREVER-29 reads their names in game. The placeholders
and the sample buff carry no game id.

## 1.5 Secret values and combat

No mode reads a new value in combat. Auto-thank's verdict (DC-2) reads aura fields, and `test_debug_trace` and
`test_autothank` drive it. Both modes still end at the combat edge (`test_surface_steps`).

## 1.7 The baseline

At 80a2249f, on a clean tree:

| Gate | Result |
|---|---|
| `lua tests/run.lua --jobs 4` (Retail) | 2404 passed, 0 failed, 1 skipped |
| The same under `KA0S_KIT_CLIENT=forever` | 2404 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 212 files |
| `python3 -m pytest -q tools/seeds` | 20 passed |
