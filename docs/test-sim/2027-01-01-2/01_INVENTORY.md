# Test and sim mode re-look, 2027-01-01, second: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release chain's
last pass.

- **Standard:** v2.154.0 (2026-12-31), from the sibling checkout, clean and equal to its remote (e0d5927): the version
  the last bundle names, so its `preview-mode` section is the same.
- **Vendored library:** LibKa0s v1.152.0, unchanged. No simulator, so the Sim host contract does not bind.
- **Clients:** `retail+forever`.
- **Base:** `docs/test-sim/2027-01-01/`. Its inventory and matrix stand for what this file does not restate. This
  re-look covers every commit since d9ce2c9c, which wrote that bundle, up to 92add57a.

## 1.1 What changed that the modes draw

| Change | Commit | What it means for a mode |
|---|---|---|
| A previewed callout that would send nothing only says why (`SIM:2027-01-01:TS-2`, the owner's yes) | 24e1b217 | `pressEcho` (`modules/SendEngine.lua`) plays the flash, the glow and the sound only when the slot baked an action, or on a test-mode placeholder. `modules/Pad.lua` and `modules/Dial.lua` changed in comments alone. |
| A comment in the TOC | 94e96578 | Nothing |

No setting, label, data set or game id changed.

## 1.2 Inventory of test and sim data

Unchanged from `docs/test-sim/2027-01-01/01_INVENTORY.md` 1.2, with two additions:

- **F. Suites.** `test_preview` TS-2 (pad and dial, one callout that sends nothing and one that would send).
- **G. Smoke rows.** SREV-16, blank. PREVIEW-10 says that no button flashes on a preview click, which has been wrong
  since the flash arrived on 2026-12-09.

## 1.4 and 1.5 The client split, secret values and combat

The change is the same on both clients and reads no game value: `hasActions` counts what the slot baked. Both modes still
end at the combat edge.

## 1.7 The baseline

At 92add57a, on a clean tree:

| Gate | Result |
|---|---|
| `lua tests/run.lua --jobs 4` (Retail) | 2406 passed, 0 failed, 1 skipped |
| The same under `KA0S_KIT_CLIENT=forever` | 2406 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 212 files |
| `python3 -m pytest -q tools/seeds` | 20 passed |
