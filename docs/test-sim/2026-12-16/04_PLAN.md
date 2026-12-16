# Test and sim mode re-look, 2026-12-16: plan and ledger

`/dev-copilot:wow-test-sim-mode-data`, Phase 2b (execute), on branch `feat/2026-12-16-pre-release`, the branch the
pre-release run started on. Files 01 to 03 are frozen from approval on; only this ledger moves.

## Approved rows

The owner's instruction, as the run lead relayed it: "update test/sim mode data (we'll be releasing changes soon)
for all addons that support it". `03_FIX_LIST.md` (*Owner approval*) applies it: every row that closes a gap on a
feature changed since `2.0.0-release`.

| ID | Pri | What lands |
|---|---|---|
| TS-1 | P3 | A `test_surfaces` case: Test group 4's slot 14 is the World markers' Clear all broom (white, `ph:broom`), it sends nothing, and slots 1 to 14 wear no face twice, pad and dial. PAD-34 rewritten, its Result cleared |
| TS-2 | P3 | A `test_world_markers` case: a fresh profile's previewed Yellow star and Clear all echo their lines, carry no `macrotext`, and print the `noWorldMarker` line when the client has no world markers. WM-6 fixed (Solo, not Party), its Result cleared; WM-7 new |
| TS-3 | P3 | A `test_round8_sets` case: under Preview as Solo and the first dungeon preset, Thanks and Hello echo only their shipped wordings, never the same twice running (`math.random` stubbed); SW-5 new |
| TS-4 | P3 | A `test_round8_sets` case: every shipped macro callout, placed on the pad, previews its line with the tokens mocked, then `would run your macro:` and its lines, and runs nothing; MS-6 new |
| TS-5 | P3 | A `test_fade` case: test mode and Preview as fade in a pad its visibility hid, ending them hides it at once, and the strip's TEST MODE / PREVIEW label stays opaque (`ignoreParentAlpha`); FADE-9 new |
| TS-6 | P3 | `docs/testing.md` and `docs/scope.md`, the smoke index rows and the owed list; `docs/test-cases.md` and the README badge regenerated |

## Owner's answers

None asked in this run. The approval above is the owner's instruction as the run lead recorded it in
`03_FIX_LIST.md`.

## Claude's calls

The calls in `03_FIX_LIST.md` (*Claude's calls*, C1 to C8) stand. Calls made during execution are recorded here
as each row lands.

- **Each case pins behavior that already works.** The release's features drew correctly when they landed, so
  every case passes on arrival (C6). Each case's falsifiability is shown by breaks planted in a working copy,
  seen red and reverted. None of them was committed. The breaks are listed per row below.
- **A suite subset for the planted breaks.** A scratch copy of `tests/run.lua` outside the repo runs only the
  touched suite, so a planted break shows red in seconds. Every ledger gate is still the full
  `lua tests/run.lua` on both kit profiles.

### Planted breaks

- **TS-1.**
  1. `bi.wmarks` dropped from `FACE_SETS` (`modules/Surfaces.lua`). Red: `pad: slot 14 is World markers' Clear
     all (expected Clear all, got Event here)`.
  2. The `worn` dedupe removed (`if true then`). Red: `pad: slot 14 is World markers' Clear all (expected Clear
     all, got Yellow star)`.
- **TS-2.**
  1. The world-marker branch of `actionEcho` dropped (`modules/Preview.lua`). Red: the star echoed `would mark
     your target` with marker 5's icon.
  2. `noWorldMarker` dropped from `PadRender.REASON_TEXT`. Red: `(nothing sent: Not available here.)`.

  The case drives the client with no world markers by the mock's `worldMarkersEnabled = false` and a rebuild,
  the branch WoW Forever takes if WM-F1 finds none. WM-7 reads the real answer in game.
- **TS-3.**
  1. `seedCallout` copying no `variants` (`modules/Library.lua`). Red: `bi.world.thanks: several wordings`.
  2. `MarkPreview` giving no slot an `echoFresh` (`modules/Surfaces.lua`). Red: `bi.world.thanks: never the same
     wording twice running`.

  The dungeon preset is the menu's first `mplus:` entry, else its first `dungeon:` entry (WoW Forever, C4).
  The harness boots on Retail's lists under both kit profiles, so the Forever run reads the same menu.
- **TS-4.**
  1. `focus` dropped from `Preview.MOCK`. Red: `bi.focus.skull: every token mocked: /raid Kill <skull icon> %f`.
  2. The macro entries dropped from `Preview.SlotEcho`. Red: `bi.focus.assist: would run your macro: (expected
     2, got 1)`.

  **A wording corrected.** `03_FIX_LIST.md` and its MS-6 draft say Raid's Pull in 10 prints `Pulling in 10`.
  The Raid set's Pull in 10 says `Pull in 10`, and Leader tools' Pull in 10 says `Pulling in 10`. The case pins
  both, and MS-6 reads `/rw Pull in 10`. The case places the three library-only sets on the pad (C1) and
  previews the menu's first raid. It checks all 18 shipped macro callouts: each prints its line (if it has one)
  with every token mocked, then `would run your macro:` and `"  " .. macro`. Nothing is sent.
- **TS-5.**
  1. `finishApply` skipping its `FadeShow` for a test plan (`modules/Pad.lua`). Red: `TEST MODE: fades in
     (expected in, got nil)`.
  2. The strip built with `ignoreParentAlpha = false`. Red: `TEST MODE: the strip is drawn at full alpha`.

  The case boots with the kit's layer survey (`tests/_kit/mock_layers.lua`), as `test_layers` does, so the
  strip's `ignoreParentAlpha` can be read.
- **TS-6, the Documentation map.** `docs/ARCHITECTURE.md` already names `docs/test-sim/<date>/` once, as a
  directory (the 2026-12-09 run registered it), so no row was added. `docs/module-map.md`'s `test_world_markers`
  and `test_surfaces` rows name the new cases. `docs/test-cases.md` and the README badge were regenerated in
  each commit that moved the count: 2304, 2305, 2306, 2307, then 2308. No slash verb or debug line changed, so
  `docs/slash-dispatch.md` and `docs/debug.md` are untouched.

## Rows left for later

- **D1, the simulator**, and the 2026-12-09 rows 11 (the empty pad) and 13 (a long callout label). These stay
  Deferred, as `03_FIX_LIST.md` records.
- The side findings in `03_FIX_LIST.md` are left alone: the dial's fade exemption, the blank WM-F1 and MS-F1
  probe values, and the preview bake's live pick.

## Ledger

| ID | Status | Commit | Gate (luacheck; Retail; Forever) |
|---|---|---|---|
| TS-1 | Done | 57e5fb4 | 0/0; 2304 passed, 0 failed, 1 skipped; the same |
| TS-2 | Done | 60cde1c | 0/0; 2305 passed, 0 failed, 1 skipped; the same |
| TS-3 | Done | 3d8d0b6 | 0/0; 2306 passed, 0 failed, 1 skipped; the same |
| TS-4 | Done | 95cd410 | 0/0; 2307 passed, 0 failed, 1 skipped; the same |
| TS-5 | Done | 398712e | 0/0; 2308 passed, 0 failed, 1 skipped; the same |
| TS-6 | Done | this commit (`TS2-6: ...`) | 0/0; 2308 passed, 0 failed, 1 skipped; the same |
