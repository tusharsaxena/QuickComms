# Test and sim mode re-look, 2026-12-14: coverage

These are the rows from `01_INVENTORY.md` 1.1, narrowed to the 2026-12-13 batch features. The 48 rows of
`docs/test-sim/2026-12-09/02_COVERAGE.md` stand as that bundle left them, after its fixes: 40 covered, 2 K-only, 0
gaps and 6 n/a, per client. They are not repeated here.

The sources:

- **T**: test mode (`/qc test`, the placeholders);
- **P**: Preview as or the edit preview, drawing the profile's own groups;
- **K**: a headless case only;
- **M**: a smoke row.

There is no simulator, so there is no `S` column, and there is no unlock preview (`U`). Each row applies to Retail
and Forever alike unless its note says otherwise. Where the two clients differ, the cell names the difference.

A **P** cell with a dagger (P†) is drawn only when the player's own profile holds that content. The built-ins
carry no wordings, no cooldown and no macro, so for those rows Preview as draws the state only after the player
writes one. That is the honest preview of player-authored data (preview-mode, the player-authored opening). It
is still a preview, not a gap. Raid marks and Pings are P on a fresh profile, and P† on a stored profile, which
holds them in its library only.

## Callout wordings (QC-1)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| V1 | The tooltip names the baked wording | n/a (a placeholder has no line) | P† | `test_variants:139` | EDIT-40 |
| V2 | A click echoes the wording the slot baked | n/a | P† | `test_variants:176` | EDIT-40 |
| V3 | **Each press picks a fresh wording, never the last one** | n/a | **—** (the echo repeats the plan's one wording until a rebuild) | `test_variants:24`, `:139` | EDIT-40 (live presses) |
| V4 | In combat, the wording armed at the pull holds | n/a (refused in combat) | n/a | `test_variants:161` | EDIT-40 |
| V5 | *What it sends* lists every wording | n/a (settings canvas, not a display) | n/a | `test_variants:188` | EDIT-39 |

## Callout cooldown (QC-3)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| C1 | **The pad button's square sweep after a send** | **—** (placeholders are disarmed; no sweep is made) | **—** (a preview click returns before `cooling()`) | `test_cooldown:255`, `:267` | SEND-8 |
| C2 | **The dial wedge's round sweep** | **—** | **—** | `test_cooldown:284` | SEND-8 |
| C3 | **One callout's sweep on every pad button and wedge that holds it** | **—** | **—** | `test_cooldown:209` | SEND-8 |
| C4 | **A press inside the cooldown sends nothing** | **—** | **—** | `test_cooldown:108`, `:129` | SEND-8 |
| C5 | **A callout's own cooldown or None, against the profile default** | **—** | **—** | `test_cooldown:255`, `:227` | SEND-9 |
| C6 | In combat: the secure hold, or the advisory restart, by client | n/a (refused in combat) | n/a | `test_cooldown:142`, `:160` (the restricted snippet simulated) | SEND-10 |
| C7 | The *Callout cooldown* row and the popup's *Cooldown* | n/a (settings canvas) | n/a | `test_cooldown:56`, `:323` | SEND-8, SEND-9 |

## The Macro action (QC-8)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| M1 | The tooltip's *Macro:* block, each line literal | n/a | P† | `test_macro:235` | MACRO-2 (live tooltip) |
| M2 | A click echoes `would run your macro:` and each line, and runs nothing | n/a | P† | `test_macro:253` | MACRO-3 |
| M3 | *No macro: Too long* when the others crowd it out | n/a | P† (the skipped row in the tooltip) | `test_macro:84`, `:221` | MACRO-4 |
| M4 | A typed `\|` drawn doubled, never as an escape | n/a | P† | `test_macro:59`, `:235` | MACRO-5 |
| M5 | The macro runs in combat | n/a | n/a | `test_macro:235` (the arm) | MACRO-2 |

## Raid marks and Pings (QC-23, QC-24, QC-23b)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| R1 | **A marker's own art, untinted, on a pad button** (a new face kind) | **—** (the 40 placeholders end before the set) | P (fresh profile), P† (stored) | `test_builtins:828` (data) | MARK-8 |
| R2 | **The same art on a dial wedge** | **—** | P | `test_builtins:881` (seeded) | MARK-12 |
| R3 | **Clear mark's eraser glyph** | **—** | P | `test_builtins:828` | MARK-8 |
| R4 | Clear mark's echo, `would clear the mark on your target` | n/a (a placeholder echoes its name) | P | `test_preview:679` | MARK-10 |
| R5 | A marker's echo, `would mark your target {rtN}` | n/a | P | `test_preview:676` | MARK-10 |
| P1 | **The four ping glyphs, tinted, on pad and dial** | **—** | P | `test_builtins:881` | PING-6 |
| P2 | A ping's echo, `would ping Warning on your target` | n/a | P | `test_preview:654` | PING-8 |
| P3 | A client with no `C_Ping`: the `noPing` veil | n/a (both shipped clients have `C_Ping`) | n/a | `test_bake`, `test_sendengine` (`noPing`) | n/a |
| R6 | A fresh pad and dial list Raid marks, then Pings, last | **—** (test mode does not draw the profile's order) | P | `test_builtins:881` | MARK-8, PING-6, MARK-12 |
| R7 | A stored profile gains both sets in its library only | n/a (data) | n/a | `test_database` (the step) | MARK-9, PING-7 |

## The Comms Pad's minimize (MIN-QC)

| # | Row | T | P | K | M |
|---|---|---|---|---|---|
| F1 | The stock minimize mark, with *Minimize window* and *Expand window* | T (the header shows in test mode) | P | `test_pad_fold:121` | PAD-30 |
| F2 | A folded pad: the header row only | T (a fold works on a test plan) | P | `test_pad_fold:60` | PAD-30 |
| F3 | **A folded pad in test mode or a preview keeps its marker** (the handle's `TEST MODE` / `PREVIEW`) and shows no placeholder | T (by code: `modules/Pad.lua:499`) | P | **—** (no case folds a test or previewed pad) | **—** |
| F4 | A fold keeps its place and size | T | P | `test_pad_fold:74` | PAD-31 |
| F5 | The fold survives a reload and follows the profile | n/a (persisted state) | n/a | `test_pad_fold:136` | PAD-32 |
| F6 | Combat refuses a fold, with one line | n/a | n/a | `test_pad_fold:90` | PAD-33 |

## Totals (the focus rows)

There are 33 rows. Each row is counted once, at the best mark a player can see: T or P beats K, and K beats `—`.
Retail and Forever read the same. The one client difference is the in-combat clock (C6), and on both clients it
is K plus M.

| | Retail | Forever |
|---|---|---|
| Covered by T / P (P† included) | 18 (V1, V2, M1-M4, R1-R6, P1, P2, F1-F4) | 18 |
| K only: a player cannot see it before meeting it live | 13 (V3, V4, V5, C1-C7, M5, F5, F6) | 13 |
| `—` at the best mark | 0 | 0 |
| `n/a` | 2 (P3, R7) | 2 |

Under the totals, three gap families hide in the cells:

- **T gaps, batch faces test mode never draws:** 5 rows (R1, R2, R3, P1, R6). P covers them only on a fresh
  profile.
- **Player-visible states that only K reaches, which a preview could draw:** 6 rows (V3, C1-C5).
- **Drawn but pinned by nothing:** 1 row (F3). Test mode draws it, and no case and no smoke row checks it.

## Event-driven features with no scenario step

There is no simulator (D1, Deferred, carried forward). For each new event-driven feature:

| Feature | Scenario step that would exercise it | Why there is none, and what shows it instead |
|---|---|---|
| A fresh wording per press (V3) | "press GG three times" | A simulator sends nothing, so a step would show only the echo. A preview click that re-picks shows the same thing at no cost (`03_FIX_LIST.md` TS-3). |
| A cooldown starting, holding and running out (C1-C5) | "press, press again, wait N s" | The sweep is insecure paint. A preview click can start it on the clicked callout's buttons without the secure half (TS-2). The secure hold in combat cannot be simulated, because a simulator refuses combat. |
| A macro running (M5) | none | Running it is the point, and a simulator must not act. The echo is the preview. |
| A mark or ping landing (R4, R5, P2) | none | It acts on a real target. A simulator must not act on a real player (preview-mode, *The in-game simulator*, MUST NOT). The echo is the preview. |
| A fold (F) | none | A player action, not a game event. It works under test mode already. |

## The standards check

Sections are cited by heading in preview-mode (v2.132.0), which has no numbered subsections.

| Rule | Where it bites on the batch | Verdict |
|---|---|---|
| preview-mode, *Kept current at every release*, **Coverage** | "Every display element and feature the release adds … that the preview draws appears in the placeholder data". The Raid marks and Pings faces (a new untinted marker-art face kind) never appear in test mode's placeholders (R1-R3, P1). | **Gap**: TS-1 |
| preview-mode, *Kept current*, **Coverage** ("a configurable look for a display state … that neither the placeholder nor any scenario draws counts as uncovered") | The cooldown sweep is a display state that the profile's *Callout cooldown* and each callout's *Cooldown* configure. Neither test mode nor a preview draws it (C1-C5). | **Gap**: TS-2 |
| preview-mode, *Kept current*, **Currency** | Marker art is client textures on both clients. Glyphs are the library's. No id is named. | Compliant. In-game reads are owed in MARK-8 and PING-6. |
| preview-mode, *Kept current*, **Fidelity** | The echo paths read the current actions (macro, marker 0, ping). `slot.wordings` is written by `S.Slot` and read by no renderer. It is live slot data, not test data (side finding). | Compliant for test and preview data |
| preview-mode, *A test mode MUST say so*, and *Where the strip sits*, "A minimized window keeps a marker" | A folded pad hides its buttons, so it draws no placeholder and owes no marker. The pad still shows its handle label (`TEST MODE` / `PREVIEW`), and that is compliant. No case pins it (F3). | Compliant. The depth gap is TS-4. |
| preview-mode, the invented-id bullet | No batch preview hands an id to the client. The macro echo prints the lines, and nothing runs. | Compliant |
| preview-mode, *Sample characters*, rule 6 | `{me}` in a preview is `Sim.SampleYou` (`P.SampleMe`). No new person. | Compliant |
| events-frames-taint-§11 (sends under test mode) | A placeholder or previewed click of a macro, mark or ping prints and acts on nothing (`test_macro:253`, `test_preview:679`). TS-2 must keep that: a preview sweep must stamp no live cooldown and write no attribute. | Compliant. TS-2's constraint is recorded. |
| savedvariables (session-only test stores) | Test mode writes no `pad.collapsed`. A fold made during test mode is the player's own action on the real row, as it is outside test mode. | Compliant. TS-4 pins it. |
| localization | Every batch echo string goes through `L` (`would run your macro:`, `would clear the mark on your target`). TS-2's new echo string must too. | Compliant |
| standalone-windows, *The minimize mark* (v2.132.0) | The stock mark, adopted at MIN-QC | Compliant (not a preview surface) |
| preview-mode, *The in-game simulator* (MAY) | None shipped | n/a (D1 Deferred) |
| testing (a test that cannot fail) | `test_surfaces:147` stays green whatever sets the placeholders reach. TS-1's case is the one that goes red. | TS-1 |
| anti-patterns #97, #118, #126, #128 | No new marker, strip, start route or person literal | Compliant |
