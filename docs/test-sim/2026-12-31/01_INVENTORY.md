# Test and sim mode re-look, 2026-12-31: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), the `sim` step of the pre-release chain.

- **Standard:** v2.153.1 (2026-12-30), fetched from the standards repo; the sibling checkout is clean and equal to its
  remote (2a41941). Of `preview-mode`, only the paragraph on who runs this re-look changed since v2.142.0, the version
  the last bundle names.
- **Vendored library:** LibKa0s v1.151.1 (root `CLAUDE.md`). The addon has no simulator, so the Sim host contract does
  not bind; `Sim.SampleYou` and `Sim.SampleCrowd` are its sample-name sources.
- **Clients:** `retail+forever` (`roster_clients.py`).
- **Base:** `docs/test-sim/2026-12-26/`. Its matrix and those of 2026-12-09, 2026-12-14 and 2026-12-16 stand for
  what this file does not restate. This re-look covers every commit since the last one that touched that bundle
  (1ad3663f) on `core/`, `modules/`, `settings/`, `defaults/` and `locales/`, and what the earlier bundles left open.

## 1.1 What changed that the modes draw

| Change | Commit | What it means for a mode |
|---|---|---|
| The thank toast has a duration, a scale, a sound and *Reset toast position* (D-1) | 5c879c0a | The sample toast reads the scale and the sound as it shows (`modules/AutoThank_Toast.lua:254-272`). A scale change, a reset and a profile switch reach a toast on screen through `TH.Refresh`. The sample is sticky, so the duration never runs on it. |
| *Minimum buff duration* and *Thanks interval* (D-2) | 44c81e25 | They turn a real buff away (`AT.Accept`). Nothing is drawn. |
| *Sound* and *Sound channel* for a sent callout (D-3) | 86ae38e8 | `NS.PlaySendSound` runs on a real send result only (`modules/Pad.lua` and `modules/Dial.lua`, `onSendResult`). A click on a placeholder or previewed button plays the flash and the glow, and no sound. |
| *Show callout tooltips* (D-4) | 5c054fe6 | One cached switch, asked by the pad's and the dial's tooltip code, which placeholders and previewed buttons use too. |
| Defaults, units and *Needs* tails in the settings words (D-7 to D-16) | ffde05bf, f485a02e | Settings panel only. |
| Text boxes save on Enter or *Save* | bf719d9e, a13ecafc, b5a23d7f | Settings panel only. The edit preview draws the stored name, as it did. |
| *Tool window scale* | 099fd641, 113e4bde | Sizes the library's own windows. Test mode draws none of them. |
| The combat-edge check asks the addon's own flag first; `Dial.Warm` and the dials step split up | 1ec5b6ff | Same behavior. The `stepped` case of 2026-12-26 still pins the edge. |
| Seeding moved to `modules/Library_Seed.lua` | c01c21c4 | Moved code, same behavior. |
| Seed lists re-validated | a5efb42b, 0cd7aa73 | No id changed, so no Preview as entry changed. |

No placeholder, preset or mock value changed. `defaults/BuiltIns*.lua` is untouched, so test mode wears the same forty
faces.

## 1.2 Inventory of test and sim data

As `docs/test-sim/2026-12-26/01_INVENTORY.md` 1.2 lists it, re-read against the code:

- **A. Test mode.** `/qc test`, the Master-controls row, the launcher entry and the skin picker's eye, all onto
  `P.SetTestMode` (`modules/Preview.lua:50`). Data: `S.TestPlan` and `S.TestDialPlan` (`modules/Surfaces.lua:355, 378`),
  four groups of 4, 8, 12 and 16 placeholders, deterministic and session-only; and the sample toast (`TH.ShowTest`).
- **B. The unlock preview.** None.
- **C. The simulator.** None (D1 of 2026-12-09).
- **D. Previews.** Preview as, the edit preview and the skin picker's entry into test mode.
- **E. Sample people.** `Sim.SampleYou` and `Sim.SampleCrowd(client, 1, TH.SAMPLE_SEED)`. No person literal of the
  addon's own (`tests/test_sample_names.lua`).
- **F. Suites.** As before, plus `tests/test_settings_review.lua`, whose D-1 cases cover the sample's scale and sound as
  it shows. Before this run no case moved a row while the sample was up, and the D-4 case drove live buttons only.
- **G. Smoke rows.** As before, plus SREV-1 to SREV-12 (blank). SREV-2 and SREV-3 run the sample toast.
- **H. Docs.** `docs/testing.md`, `docs/scope.md`, `docs/slash-dispatch.md`, `docs/smoke-tests.md`.

## 1.4 The client split

Every new row works the same on Retail and on WoW Forever. The placeholders and the sample buff carry no game id. The
Preview as places come from the seed lists, validated today against Retail 12.1.7.71586 and Forever 1.60.1.71619. Two
raids Forever added (Hyjal Summit and The Barrow Deeps) wait for the owner as `SEED:forever:raids:2981` and
`SEED:forever:raids:3052`; the answer decides whether Preview as lists them. They are not counted again here.

## 1.5 Secret values and combat

No new combat read. A toast scale written in combat waits for the fight's end (`test_settings_review`, D-1). Both modes
end at the combat edge, pinned by `test_surface_steps` (2026-12-26, TS-1).

## 1.7 The baseline

At 8c541acb, on a clean tree:

| Gate | Result |
|---|---|
| `lua tests/run.lua --jobs 4` (Retail) | 2417 passed, 0 failed, 1 skipped |
| The same under `KA0S_KIT_CLIENT=forever` | 2417 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 213 files |
| `python3 -m pytest -q tools/seeds` | 20 passed |
