# Test and sim mode re-look, 2026-12-16: coverage

These are the rows from `01_INVENTORY.md` 1.1, narrowed to what the release adds since `2.0.0-release` and after
the 2026-12-14 re-look. The rows of `docs/test-sim/2026-12-09/02_COVERAGE.md` and `docs/test-sim/2026-12-14/02_COVERAGE.md`
stand as those bundles left them after their fixes, and they are not repeated here.

The sources:

- **T**: test mode (`/qc test`, the placeholders);
- **P**: Preview as or the edit preview, drawing the profile's own groups;
- **K**: a headless case;
- **M**: a smoke row.

There is no simulator, so there is no `S` column, and there is no unlock preview (`U`).

A **P†** cell is drawn only once the player's own profile holds that content. The four round 8 sets are
library-only, so Preview as draws them only after the player places one. That is the honest preview of the
player's choice (preview-mode, the player-authored opening). It is a preview, not a gap.

Each row applies to Retail and Forever alike, unless its note says otherwise.

## World markers (R8-QC1)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| W1 | A world marker's own art, untinted, on pad and dial | T (the Raid marks' art in group 4: the same eight textures, worn once) | P (fresh profile) | `test_surfaces:206`, `test_world_markers:260` | WM-4 |
| W2 | **Clear all's white broom** | T (group 4, slot 14) | P | **—** (`test_surfaces:206` checks slot 14 only for a name) | WM-6 (Retail); **PAD-34 is stale** ("three more callout names") |
| W3 | A marker's echo, `would place the <name> world marker {rtN} where you click` | n/a (a placeholder echoes its name) | P | `test_world_markers:203` (on a hand-made slot, not a previewed button) | WM-6 (**names a Party preset that does not exist**) |
| W4 | **Clear all's echo**, `would clear every world marker` | n/a | P | **—** | WM-6 |
| W5 | **A client with no world markers: the echo reads `(nothing sent: World markers are not on this client.)`** | n/a | P (Forever, if WM-F1 finds none) | **—** (only the bake's reason and the `REASON_TEXT` string) | **—** (WM-6 is Retail only) |
| W6 | The tooltip row, the Groups row, *What it sends* | n/a | P (the tooltip) | `test_world_markers:203` | WM-1 |
| W7 | The raid-rights press note | n/a | n/a (a preview prints the echo, never the press notes) | `test_world_markers:231` | WM-3 |
| W8 | A fresh pad and dial: Raid marks, World markers, Pings, last | n/a (test mode does not draw the profile's order) | P | `test_world_markers:298` | WM-4 |
| W9 | A stored profile gains the set in its library only (step 24) | n/a (data) | n/a | `test_world_markers:311` | WM-5 |

## The macro sets (R8-QC2)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| S1 | The three sets' faces (tinted catalog glyphs) | n/a (no new face kind: every placeholder wears one; library-only sets; call C1 in `03_FIX_LIST.md`) | P† | `test_builtins:152` (B7) | MS-1 |
| S2 | **A previewed shipped macro echoes its line, then `would run your macro:` and its lines, and runs nothing** | n/a (a placeholder carries no macro) | P (Raid's Pull in 10 on a fresh profile), P† (the three sets) | **—** for shipped data (`test_macro:253` covers a player's macro) | **—** (MS-2 to MS-4 are live) |
| S3 | **Focus and assist's tokens in the echo**: `Focusing <target>`, `Kill {rt8} <focus>` | n/a | P† | **—** | **—** |
| S4 | Library-only: on no seeded pad or dial | n/a (data) | n/a | `test_round8_sets:133` | MS-1 |
| S5 | Pull in 10 gains `/countdown 10` on an unedited copy (step 25) | n/a | n/a | `test_round8_sets:177` | MS-5 |

## Wordings and Social (R8-QC3)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| O1 | **A fresh profile's In Group and Solo callouts re-pick among their shipped wordings on each previewed click** | n/a (a placeholder has no line) | P (In Group under a group preset, Solo under Solo) | **—** on shipped data (TS-3's `test_variants` case uses a player callout) | **—** (SW-2 is live; EDIT-41 is a player's `GG`) |
| O2 | Social's lines: a wording and then its emote | n/a | P† | `test_round8_sets:247` (data) | SW-1 (live) |
| O3 | A stored profile: Social in the library, wordings only where unedited (step 26) | n/a | n/a | `test_round8_sets:310` | SW-3 |

## The fade (FF-2)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| D1 | **Test mode or Preview as fades in a pad that its visibility had hidden** (In combat only, When active, closed) | T (by code: `PL.VisibilityDriver` answers `show`, `finishApply`'s `FadeShow`) | P | **—** (`test_fade:158` drives `/qc toggle` only) | **—** (FADE-5 is `/qc toggle` and the X) |
| D2 | **The TEST MODE or PREVIEW strip label at full alpha while the pad fades** (`ignoreParentAlpha`) | T | P | **—** | **—** |
| D3 | Ending the mode hides such a pad at once (a protected root, fade-in only) | T | P | `test_fade:158` (the hide is immediate, by the toggle route) | FADE-5 (toggle) |
| D4 | The Preview as window fades in and out, and a double toggle reverses | n/a | P | `test_fade:86`, `:104`, `:121` | FADE-2, FADE-3 |
| D5 | Dial 1 opened by test mode or Preview as plays its own Open animation, not the fader | T | P | the dial's animation suites (unchanged) | the 2026-11-01 animation rows | 
| D6 | General > Window's three rows | n/a (settings canvas) | n/a | `test_fade:47` | FADE-1 |
| D7 | 0 s or the fade off: shows and hides at once | n/a | P (the Preview as window) | `test_fade:140` | FADE-4 |
| D8 | Nothing fades in combat | n/a (refused in combat) | n/a | `test_fade:200` | FADE-5 |

## Totals (the focus rows)

There are 25 rows. Each row is counted once, at the best mark a player can see: T or P beats K, and K beats `—`.
Retail and Forever read the same. The one client difference is W5: on Retail the world-marker system is on, so
W5's state appears only on a client without it, which Forever may be (WM-F1 unmeasured). Preview as draws it
there either way.

| | Retail | Forever |
|---|---|---|
| Covered by T / P (P† included) | 17 (W1-W6, W8, S2, S3, O1, O2, D1-D5, D7) | 17 |
| K only: a player cannot see it before meeting it live | 2 (W7, D8) | 2 |
| `—` at the best mark | 0 | 0 |
| `n/a` | 6 (W9, S1, S4, S5, O3, D6) | 6 |

There is no player-visible gap: every new state that a mode can draw is drawn. Two depth families hide under
the totals:

- **Drawn, but pinned by nothing on the mode's path:** W2, W4, W5, S2, S3, O1, D1 and D2. Test mode or a preview
  draws each one, but no case drives the test or preview path to it, and no smoke row reads it in that mode.
- **Smoke rows that read wrongly:** PAD-34 (the broom replaced the third seed-walk name) and WM-6 (a Party preset
  that does not exist).

## Event-driven features with no scenario step

There is no simulator (D1, Deferred, carried forward).

| Feature | Scenario step that would exercise it | Why there is none, and what shows it instead |
|---|---|---|
| A world marker placed or cleared (W3, W4) | none | It acts on the world. A simulator must not act (preview-mode, *The in-game simulator*). The echo is the preview. |
| The raid-rights note (W7) | "press in a raid without assist" | A simulator refuses a group, and the note is a press-time read of real rights. K and WM-3 cover it. |
| A shipped macro run (S2) | none | Running it is the point (a ready check, a pull timer, a roll), and a simulator sends nothing. The echo is the preview. |
| A fresh wording per press of a shipped callout (O1) | "press Hello three times" | A press sends. A previewed click re-picks at no cost (TS-3 of 2026-12-14). This bundle pins that on the shipped data. |
| A fade (D1-D7) | none | A show, not a game event. Test mode and Preview as already start it. |

## The standards check

Sections are cited by heading in preview-mode (v2.134.0), which has no numbered subsections.

| Rule | Where it bites on the release | Verdict |
|---|---|---|
| preview-mode, *Kept current at every release*, **Coverage** | The one new face (the broom) is in the placeholder data. World markers, the shipped wordings and Pull in 10 are drawn by Preview as on a fresh profile. The library-only sets are drawn once placed. The broom is drawn but unpinned, and its smoke row is stale. | Compliant. The depth gaps are TS-1 to TS-4. |
| preview-mode, *Kept current*, **Currency** | Marker art is a client texture on both clients. The glyphs are in the vendored catalog (B7). No id is named. The world-marker commands on Forever are WM-F1's, whose result is unrecorded. | Compliant offline. The Forever echo is owed in game (TS-2). |
| preview-mode, *Kept current*, **Fidelity** | `FACE_SETS` names `bi.wmarks`, which exists. The placeholder fields (`name`, `icon`, `iconColor`, `reason`, `echo`) are read. The echo reads the world marker's `value`. The smoke rows WM-6 and PAD-34 drive a preset that is gone and expect a face that moved. | **Two smoke rows break fidelity** (TS-1, TS-2) |
| preview-mode, *A display fades in and out* (from the LibKa0s v1.134.0 re-vendor, v2.133.0), "whether a test or sim mode … starts it" | The pads fade in through `finishApply` on the test and preview routes too (D1), and the Preview as window fades. The Comms Dial does not: test mode and Preview as open dial 1 with `DS.Open` from insecure code, and it plays its own Open animation. | Pads and window compliant, but D1 is unpinned (TS-5). The dial is a side finding: its exemption is recorded in the FF bundle's report and in `docs/settings-panel.md`, not in `## Documented deviations`. |
| preview-mode, *A test mode MUST say so*, and the tagged-handle bullet | The pad's strip label carries `TEST MODE` or `PREVIEW` at full alpha through a fade-in (`ignoreParentAlpha`). The dial keeps its TestStrip. | Compliant. The depth gap is TS-5. |
| preview-mode, *Where the strip sits*, "A minimized window keeps a marker" (the fold's own from v1.134.0) | The pad folds with its own logic behind the stock mark and keeps its handle word (FF-3, TS-4 of 2026-12-14). It calls no `W.Fold`. | Compliant (the bullet's own carve-out) |
| preview-mode, the invented-id bullet | A preview prints the world marker's name and `{rtN}`, and the macro's lines. Nothing runs, and no id reaches the client. | Compliant |
| preview-mode, *Sample characters*, rule 6 | No new person. `<target>` and `<focus>` are mocks, not people. | Compliant |
| events-frames-taint-§11 (sends under test mode) | A previewed world marker or shipped macro writes no attribute and acts on nothing. A previewed button is disarmed. | Compliant. TS-2 and TS-4 assert it. |
| savedvariables (session-only test stores) | No new store. The fade reads the profile's `window` table and writes nothing. | Compliant |
| localization | Every new echo string goes through `L` (`would place the %s world marker %s where you click`, `would clear every world marker`, `World markers are not on this client.`). | Compliant |
| options-ui, Master controls; launcher; slash-commands | The *Test mode* row, the launcher entry and `/qc test` are unchanged | Compliant |
| preview-mode, *The in-game simulator* (MAY) | None shipped | n/a (D1, Deferred) |
| testing (a test that cannot fail) | `test_surfaces:206` stays green if the broom leaves group 4. `test_world_markers:203` stays green if a previewed button echoed differently from `SlotEcho` on a hand-made slot. | TS-1, TS-2 |
| anti-patterns #97, #118, #126, #128 | No new marker, strip, start route or person literal | Compliant |
| anti-pattern #134 (a window or display that does not fade through the library) | The pads, the Preview as window and the popup fade through the fader. Only roots fade; buttons, wedges and strips do not. The Comms Dial, which test mode and Preview as open, plays its own Open animation instead. | Pads, window and popup are compliant. The dial is the same side finding as the fade row above: it is unratified, and the owner has to rule on it. It is not test or sim data. |
