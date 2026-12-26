# Test and sim mode re-look, 2026-12-26: inventory

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0), run ahead of the release of every addon
on the owner's request of 2026-12-26: "regenerate test/sim mode data for all addons in the roster". Read-only on
addon code.

- **Standard:** v2.142.0 (2026-12-26), read from the sibling `WowAddonStandards` checkout, clean and equal to
  `origin/master` (10ff37b). Sections used: `preview-mode` (whole), with `options-ui`, `launcher`, `slash-commands`,
  `client-quirks`, `testing` and `performance` consulted where a row leans on them.
- **Vendored library:** LibKa0s v1.142.0 (root `CLAUDE.md:48`). QuickComms has no simulator, so the Sim major's host
  contract does not bind; its `Sim.SampleYou` and `Sim.SampleCrowd` are read as sample-name sources only.
- **Clients:** `retail+forever` (`roster_clients.py`).
- **Base:** the last deep re-look is `docs/test-sim/2026-12-16/` (executed 2026-12-17 as TS2, ledger in its
  `04_PLAN.md`, every row Done). Its inventory and those of `2026-12-09` and `2026-12-14` stand for everything this
  file does not restate. This re-look covers the commits since `2.1.0-release` (c320121) on `core/`, `modules/`,
  `settings/` and `ui/`, and what the earlier bundles left open.

## 1.1 What changed that the modes draw

The commits since `2.1.0-release` that reach a surface test mode or a preview draws:

| Change | Commit | What a mode now does differently |
|---|---|---|
| **QC-PL-1, stepped, selective surface rebuild** | 912006c (review 0b6ab93) | Every rebuild a test-mode, Preview as or edit-preview edge asks for (`TEST_MODE_CHANGED` -> `S.Request("testMode")`, `modules/Surfaces.lua:1062`) is no longer drawn in the caller's frame. `S.Request` -> `SendEngine.RunOrQueue` -> `S.Schedule` (`modules/Surfaces.lua:931-950`) files a LibKa0s-Stepper run whose **first step lands on a later frame** (`libs/LibKa0s/Stepper.lua`, *ONE STEP A FRAME*). A step that finds `InCombatLockdown()` hands the rest to the combat-end queue (`holdForCombat`, `:878-882`; `step`, `:901-904`). `ApplyAll` (the old same-frame build) is now only the supersede path (`:708`). |
| QC-PL-2, the edit preview starts a frame later | ba04f06 | The Groups page's show starts the edit preview through `G.QueueSyncEditPreview` (`settings/Groups.lua:710-716`), never in the show's own frame. |
| QC-PL-3, the Groups page's long lists draw a screen first | edd3db1 | Settings-canvas only; no mode draws it. |
| S-2, the held skin picker opens a frame after combat ends | 6cb894b | The picker that enters test mode (skinning-§10) is held from `PLAYER_REGEN_ENABLED` to the next frame. |
| FU-QC-LISTS, kept Groups, Pad and Dial tabs | 3c82a47 (review c960f8c) | The Groups page keeps its tab bodies (`keep = "member"`, `settings/Groups.lua:909`); the edit preview still ends on the page's `onHide` (`:915`) and on the settings window's hide (`modules/Preview.lua:615-622`). |
| IR-R, icon art cropped 0.08 through the library | da05791 | The test faces and every previewed face go through the same icon setter, so the crop shows in every mode. |
| WT-QC, window titles without the brand | 309c34d | The Preview as window's title reads `Quick Comms - Preview: <name>` (`modules/PreviewWindow.lua`, `NS.BRAND_SHORT`). |
| PRR2-LK, LibKa0s v1.142.0 | 86bebb8 | No change to TestStrip, the fader or `Sim.SampleYou` / `Sim.SampleCrowd` that the modes read. |

No data set, placeholder, state word, preset or sample changed. `S.TestPlan`, `S.TestDialPlan`
(`modules/Surfaces.lua:355, 378`), `P.Presets` and `P.MOCK` are byte-identical to `2.1.0-release` apart from comments.

### The combat edge under the stepped rebuild (measured by reading the code)

At `PLAYER_REGEN_DISABLED` the client has not yet entered lockdown (`InCombatLockdown()` is false inside the
handler; `tests/test_preview.lua:7-16` models exactly that order). The chain is:

1. `Restrictions.OnCombatEdge(true)` -> `RESTRICTION_CHANGED` -> `Preview`'s `onRestrictionChanged`
   (`modules/Preview.lua:623-633`) -> `SetTestMode(false)` (and `SetPreviewAs(nil)`, `SetEditPreview(nil)`), one
   chat line.
2. `announce` -> `TEST_MODE_CHANGED` -> `S.Request("testMode")`.
3. `RunOrQueue` reads `Compat.InCombat()` = `InCombatLockdown()` (`modules/SendEngine.lua:78, 409-416`, `core/Compat.lua:590`):
   still false, so `S.Schedule` runs and **arms** the stepper. Nothing is drawn in this frame.
4. The stepper's first step runs a frame later, inside lockdown: `step` -> `holdForCombat` -> `S.Request` -> queued
   for `PLAYER_REGEN_ENABLED`, each pad and dial marked stale.

Before 912006c step 3 ran `S.ApplyAll` in the same frame, so the live, armed buttons were drawn before lockdown. Now
**every pad and dial keeps the test (or Preview as / edit preview) plan for the whole fight**: the disarmed
placeholder or previewed buttons, which print an echo instead of sending, and the plan's marker (`plan.test` drives
the pad's `TEST MODE` / `PREVIEW` strip, `modules/Pad.lua:487-497`, and the dial's, `modules/Dial.lua:253-260, 476`),
though the mode is already off. The suite cannot see it: `tests/run.lua:53-65` wraps `Surfaces.Schedule` to
**flush every rebuild in the caller's frame** for every case not booted with `opts.stepped`, so
`test_preview.lua:148` (*combat ends it ... the live buttons come back armed*) passes on a path the client no longer
takes, and `test_surface_steps.lua` (the one `opts.stepped` suite) drives combat under a filed run
(`:191`) but never a mode's end at the combat edge.

## 1.2 Inventory of test and sim data

Unchanged since `docs/test-sim/2026-12-16/01_INVENTORY.md` 1.2, re-read against the code:

- **A. Test mode.** `/qc test` (`settings/Slash.lua:69`), the Master-controls row, the launcher entry and the skin
  picker's eye, all onto `P.SetTestMode` / `P.ToggleTestMode` (`modules/Preview.lua:50-73`). Refused stood down and
  in combat; ended by combat (`:623-628`), the stand-down and *Reset all settings*. Data: `S.TestPlan` (four groups
  of 4, 8, 12 and 16 placeholder faces, group 4 wearing the World markers' broom at slot 14) and `S.TestDialPlan`,
  deterministic (a seed walk, no `math.random`), session-only. It now draws through the stepped rebuild (1.1).
- **B. The unlock preview.** None: QuickComms has an explicit test mode.
- **C. The simulator.** None (D1 of 2026-12-09, Deferred, carried).
- **D. One-shot previews.** Preview as (`/qc preview`, `P.SetPreviewAs`, `modules/Preview.lua:248`, its window
  `modules/PreviewWindow.lua`), the edit preview (`P.SetEditPreview`, `:399`, from the Groups page), the thank
  toast's sample (`modules/AutoThank_Toast.lua:337-356`), the skin picker's test-mode entry
  (`core/SkinSetup.lua:441-480`).
- **E. Sample people.** `Sim.SampleYou` for a preview's `{me}` (`modules/Preview.lua:471-481`) and
  `Sim.SampleCrowd(client, 1, TH.SAMPLE_SEED)` for the toast's stranger (`modules/AutoThank_Toast.lua:351-353`). No
  `Sample…`/`Mock…` person literal outside `tests/` (`tests/test_sample_names.lua`).
- **F. Suites.** As 2026-12-16, plus `tests/test_surface_steps.lua` (11 cases, the one suite booted `stepped`; its
  `:157` pins that a forced reason (test mode) redraws every surface) and `test_edit_preview`'s
  *[QC-PL-2] the page's show starts it a frame later*. Every other mode case runs with the flush wrapper
  (`tests/run.lua:53-65`).
- **G. Smoke rows.** PAD-*, DIAL-*, PREV-*, WM-1..7, MS-1..6, SW-1..5, FADE-1..9, the PL-R and FU-QC rows. The
  TS2 rows (PAD-34, WM-6, WM-7, SW-5, MS-6, FADE-9) were owner-marked passed on 2026-12-17 and 2026-12-25 (PRR3-SMOKE).
- **H. Docs.** `docs/testing.md` (*Test mode, previews and no simulator*), `docs/scope.md`, `docs/slash-dispatch.md`,
  `docs/smoke-tests.md`, `docs/performance.md` (the stepped rebuild).

## 1.4 The client split

Nothing changed per client. The stepped rebuild, the combat edge and the stepper are client-neutral, so 1.1's
finding holds on Retail and on WoW Forever alike. The placeholder faces are catalog glyphs and need no id check;
no new game-content id entered any data set.

## 1.5 Secret values and combat

Neither mode can show a combat-only state (both end at the combat edge). The release changed the **transition**:
what each display is left drawing after the mode ends at combat start (1.1). No case drives that transition with the
stepper live; the cases that cover the edge run with the flush wrapper. Secret values: no new combat read entered a
mode's path; the 2026-12-09 rows stand.

## 1.7 The baseline

Run on `feat/2026-12-26-release` with the owner's uncommitted quirks restamps in the tree, output in the
scratchpad:

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 207 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 2355 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 2355 passed, 0 failed, 1 skipped |

Green on both clients.
