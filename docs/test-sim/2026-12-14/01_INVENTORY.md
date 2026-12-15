# Test and sim mode re-look, 2026-12-14: inventory

`/dev-copilot:wow-test-sim-mode-data`, Phase 1. It ran on branch `feat/2026-12-14-test-sim` at `b32e612`, the
merge of the 2026-12-13 issue batch. This phase is read-only on addon code. The bundle is frozen once the fix
list is approved; after that only a `04_PLAN.md` ledger moves.

**Focus area:** the features the 2026-12-13 issue batch added (merged 2026-12-14). These are:

- callout wordings, one picked at random on each send (QC-1);
- the callout cooldown and its radial sweep (QC-3);
- the Macro action (QC-8);
- the built-in Raid marks set with Clear mark (QC-23), and the Pings set (QC-24), on a fresh profile's first pad
  and dial (QC-23b);
- the Comms Pad's minimize (MIN-QC).

The inventory and the standards check still cover the whole addon. For the surfaces the focus does not touch,
this bundle carries forward `docs/test-sim/2026-12-09/` and records only what changed since then.

## Inputs

- **The standard:** v2.132.0 (2026-12-14). It was read from the sibling `../WowAddonStandards` checkout, which is
  clean with its HEAD equal to `git ls-remote origin master` (`8980ee5`). Each section was found by following
  `standards/STANDARDS.md`'s Sections list: preview-mode, options-ui, launcher, slash-commands, skinning,
  standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks, events-frames-taint,
  localization, savedvariables, library-stack, testing, automated-tests, documentation and anti-patterns.
- **LibKa0s:** v1.133.0, from the root `CLAUDE.md` provenance line. The vendored Sim major is minor 9
  (`libs/LibKa0s/Sim.lua:117`). Its document at that tag is `docs/api/Sim/version-9.3.13.7-docs.md`. The addon
  reads only the sample people from it (`Sim.SampleCrowd`, `Sim.SampleYou`) and runs no session, so the host
  contract H1 to H10 does not bind.
- **Clients:** `retail+forever` (`scripts/roster_clients.py QuickComms`).
- **Ratified deviations:** `docs/ARCHITECTURE.md` -> `## Documented deviations`. The batch added one row:
  anti-pattern #20, for the Macro action, ratified 2026-12-14. It is not a preview or sim surface. It matters
  here only because a preview of a macro must never run it, and it does not (group D).
- **The last release answer:** `docs/automated-tests/20261210-234250/ANALYSIS.md`, `## Preview and simulation data`.
  It answered **Refreshed** (2026-12-10) on the strength of the 2026-12-09 bundle. Every batch feature landed
  after that answer.
- **The last deep re-look:** `docs/test-sim/2026-12-09/`. Its Deferred rows are carried forward in `03_FIX_LIST.md`:
  D1 (no simulator), row 11 (the empty pad) and row 13 (a long callout label).

## 1.1 What the addon draws: the batch features

The surfaces themselves are unchanged: the Comms Pad, the Comms Dial, the auto-thank toast and the Preview as
window (2026-12-09 inventory, 1.1). The batch adds the following states and rendering options to them. Row ids
(`V`, `C`, `M`, `R`, `P`, `F`) are the matrix rows in `02_COVERAGE.md`.

### Callout wordings (QC-1, `modules/Variants.lua`)

- **Data:** `callout.variants`, an optional list beside `text`, up to `V.MAX` = 10 wordings. Only a callout with
  a Line has wordings.
- **Live render:**
  - `S.Slot` (`modules/Surfaces.lua:144`) bakes one wording picked at random (`V.Choose`, `modules/Variants.lua:103`)
    and stores `slot.wording` and `slot.wordings`.
  - The tooltip draws the baked wording.
  - `slot.rebake` re-picks before each press out of combat, never repeating the last pick (`V.Pick`). In combat
    the wording armed at the pull holds.
- **Preview render:** `S.MarkPreview` (`:348`) echoes the slot's one baked wording. Each click prints the same
  wording until the plan rebuilds.
- **Settings canvas:** the callout popup's multi-line Text box and the *What it sends* list of wordings
  (`settings/Callouts.lua`). These are not displays.
- **Shipped data:** no built-in callout ships variants (`grep variants defaults/` finds none).

### Callout cooldown (QC-3, `modules/Cooldown.lua`)

- **Data:** the profile default `behavior.calloutCooldown`, 0 (off) by default (`settings/SchemaRows.lua:56`). A
  callout may override it with `callout.cooldown` (none, 0, or 1 to 60 seconds).
- **Live render:** a `CooldownFrameTemplate` sweep is made per armed send button (`newSweep`, `:102`). It is square
  on a pad button and round on a dial wedge (`btn.qcRoundSweep`, `modules/Dial.lua:183`). Every armed button that
  holds the same callout id shares it (`CD.Started`, `:154`).
- **Enforcement:** a cooling press sends nothing and prints nothing. Out of combat the PreClick hold does this,
  and in combat the restricted snippet, where the client gives it a clock (`modules/SendEngine.lua:645-656`).
- **Under a preview:**
  - The sweep exists only on an **armed** button. `CD.Attach` runs from `SE.Arm`, and `SE.Disarm` clears the sweep
    (`modules/SendEngine.lua:166-178`, `:199-212`).
  - A placeholder or previewed button is disarmed, and its click returns at the echo branch before `cooling()`
    (`:674-680`).
  - So no test-mode or preview click can show the sweep, the hold, or the per-callout override.
- **Shipped data:** no built-in callout carries a cooldown.

### The Macro action (QC-8)

- **Data:** `callout.macro`, the player's own lines, baked last and raw into the secure macro within what the
  other actions leave of 255 bytes.
- **Live render:** the tooltip's *Macro:* block with each line literal, `|` doubled (`R.MacroLines`,
  `modules/Pad_Render.lua`). The *No macro: Too long…* skipped row. The Groups row's `+ macro`.
- **Preview render:** `actionEcho` prints `would run your macro:`, and `P.SlotEcho` follows it with each line
  indented (`modules/Preview.lua:534`, `:555`). Nothing runs.
- **Shipped data:** no built-in callout carries a macro. The feature is player-authored content: a preview can
  show it only when the player has written one.

### Raid marks and Pings (QC-23, QC-24, QC-23b)

- **Raid marks** (`defaults/BuiltIns_Marks.lua`): nine marker-only callouts, Star to Skull and then Clear mark.
  - Star to Skull wear **the marker's own art, untinted** (a texture path, `BI.Callout`'s `texture`
    extra: icon set, glyph and color cleared, `defaults/BuiltIns.lua:40`). This is a face kind that no earlier
    shipped callout used.
  - Clear mark wears the `ph:eraser` glyph in white and bakes `/tm … 0`. Its echo reads `would clear the mark on
    your target` (`modules/Preview.lua:540`).
- **Pings** (`defaults/BuiltIns_Pings.lua`): four ping-only callouts with tinted catalog glyphs.
- **Both sets:**
  - An empty When (always active). A fresh profile's pad and dial carry both, last, after In Group
    (`BI.Placed`, QC-23b). A stored profile gains them in its library only.
  - Shipped on both clients. `Compat.PingCommand` answers nil on a client with no `C_Ping`
    (`core/Compat.lua:654`), and the press then gives the `noPing` reason. Both shipped clients have `C_Ping`;
    PING-6 to PING-9 run on Forever too.
- **Test mode:** test mode's placeholders never reach these sets.
  - `testSamples` (`modules/Surfaces.lua:267`) walks `BI.Seeded()` in seed order and fills 4 + 8 + 12 + 16 = 40
    slots.
  - Raid marks and Pings are the last two sets. The Mythic+, Raid, Arena (Retail), Solo, Emotes and battleground
    sets fill all 40 slots before the walk reaches them.
  - So test mode never draws a marker-art face, the eraser or a ping glyph. Preview as draws them, but on a fresh
    profile only.

### The Comms Pad's minimize (MIN-QC)

- **Data:** the `pad.collapsed` member row, stored in the profile (`modules/Pad.lua:660-688`).
- **Render:** the header's minimize mark is now the library's stock `spec.minimize` (WidgetsHeader minor 5), with
  the *Minimize window* and *Expand window* tooltips. A folded pad keeps its header row only.
- **In combat:** a fold or an expand is refused, with one line.
- **Test mode:**
  - The fold works on a test plan (`Pad.ToggleCollapsed` needs only `inst.plan`).
  - The drag handle keeps its `<name>  TEST MODE` / `PREVIEW` label while folded (`headerState`, `:447-464`; the
    label is set at `:499` whatever the fold).
  - A folded pad in test mode shows the marker and no placeholder buttons.
- **The dial** has no minimize.

### Event-driven features the batch adds (in the player's words)

1. **A press sends one wording at random, a different one from the last.** This happens at the press, and a
   preview never re-picks.
2. **A press starts a cooldown.** Every button and wedge holding that callout sweeps, a second press is held, and
   the sweep ends on its own.
3. **A press runs the player's macro after the other actions.**
4. **A press marks, clears the mark on, or pings the target.**
5. **A click on the minimize mark folds the pad, and the fold is remembered.** This is a player action, not a
   game event.

## 1.2 Inventory of test and sim data

Discovery was by name and by code (the command's two greps, outside `libs/`, `tests/_kit/` and `docs/`). The
batch added no file that matches by name. The code grep found the same surfaces as on 2026-12-09, plus:

- `P.SampleMe` and `P.PreviewContext` (`modules/Preview.lua:477-493`, RV-QC, LibKa0s#138), merged with the batch;
- the `Sim.SampleYou` read.

There is still no `toggleSim`, no Sim session or seam, and no `RunVerb`.

### A. Test mode

Unchanged since 2026-12-09, apart from what the batch features reach:

- **The switch:** `P.SetTestMode` (`modules/Preview.lua:48`), on all four surfaces (verb, Master controls,
  launcher, skin picker eye).
- **Data set 1, the pad placeholders:** `S.TestPlan` (`modules/Surfaces.lua:306`).
  - Four groups of 4, 8, 12 and 16 (`S.TEST_COUNTS`, `:41`). Each slot wears a seeded callout's name and icon
    (`testSlots`, `:291`).
  - A placeholder carries no line, no cooldown, no wording and no macro. Its click prints `P.TestEcho(name)`
    (`modules/Preview.lua:573`) and plays the sent flash and glow (2026-12-09 TS-4).
  - **None of the 40 placeholders is a Raid marks or Pings callout** (1.1).
- **Data set 2, the dial placeholders:** `S.TestDialPlan` (`:329`), with the same four groups.
- **Data set 3, the sample toast:** unchanged.
- **State words:** none.

### A2. Preview as and the edit preview

- **Preview as:** built from the profile's own groups, so it draws the batch features exactly as the profile
  holds them:
  - a callout with wordings echoes its one baked wording;
  - a macro echoes `would run your macro:` and its lines;
  - Raid marks and Pings show when they are on the pad or dial (a fresh profile, or a player who added them);
  - Clear mark echoes its clear line.
- **Cooldowns:** a previewed slot carries `slot.cooldown` (from `S.Slot`), but nothing reads it on a disarmed
  button.
- **`{me}`:** draws the library's sample "you" (`P.SampleMe`).
- **The edit preview:** the same, for the group being edited.

### B. The unlock preview

Not a preview here (2026-12-09, B). Unchanged.

### C. The simulator

None. The decision is carried forward as Deferred (2026-12-09 D1; `docs/testing.md`, *Test mode, previews and
no simulator*). The batch adds three event-driven features a scenario could play: a cooldown running out, a
fresh pick per press, and a mark or ping landing. Each is a press, and a simulator sends nothing, so a scenario
could only show the press's insecure paint. A preview click can show the same paint at no cost (`03_FIX_LIST.md`).

### D. One-shot previews

- **The click echo** gained the macro (`would run your macro:` plus its lines, never run), Clear mark
  (`would clear the mark on your target`) and the picked wording.
- **The settings canvas** gained the wording list and the macro block in *What it sends*. These are not displays.
- No `debug hold` value.

### E. Sample people

- **The toast's caster:** `Sim.SampleCrowd(client, 1, 1)[1]`, unchanged.
- **`{me}` in every preview:** `Sim.SampleYou(client)` (`modules/Preview.lua:477`). It reads `Sampleself` on
  Retail and `Sampleself Mockmirror` on Forever.
- **No other person.** The batch features name no person: Raid marks and Pings act on `[@target,exists]`, drawn
  as `<target>` in an echo.
- **Literals:** `tests/test_sample_names.lua` still asserts that no `Sample…`/`Mock…` person literal lives
  outside `tests/` (the batch extended it to `SampleMe`).

### F. Suites (the batch's cases that touch previews or the new states)

| Suite | What it asserts | Through the render path? |
|---|---|---|
| `tests/test_variants.lua` | Pick uniform and never repeating (`:24`); a live pad button re-picks at each press (`:139`); combat holds the armed wording (`:161`); **a preview echoes the wording the slot picked** (`:176`); the *What it sends* list (`:188`); `/qc check` (`:206`) | Yes: `:176` reads a previewed button's `qcMeta.echo` |
| `tests/test_cooldown.lua` | Valid and For; Arm writes `qc-cd`; a held press out of combat and in combat (secure clock and advisory); a length changed mid-sweep; two buttons share a sweep (`:209`); a pad bakes each callout's cooldown (`:255`); **the dial wedge's round sweep** (`:284`); the popup | Live buttons only. **No case drives a placeholder or previewed click into a sweep**, because none exists |
| `tests/test_macro.lua` | The bake and budget; the tooltip's lines (`:235`); **a previewed press prints `would run your macro:` and each line** (`:253`); `/qc check` | Yes |
| `tests/test_builtins.lua` | Raid marks: Star to Skull then Clear mark, marker-only, a library set (`:828`); each bakes one `/tm` (`:860`); **a fresh pad and dial hold Raid marks then Pings, last** (`:881`) | Data and seed, not test mode |
| `tests/test_preview.lua` | **A previewed Clear mark prints that it would clear the mark** (`:679`) | Yes |
| `tests/test_pad_fold.lua` | The fold hides the buttons and keeps the header; no point or layout is written; combat refuses; header click; the stock mark; the profile row | **No case runs a fold in test mode or Preview as** |
| `tests/test_surfaces.lua` | `TestPlan` has 40 placeholders from the seeds (`:147`); TS-5's client filter (`:172`) | It would stay green if the placeholders never reached Raid marks or Pings, which they do not |
| `tests/test_sample_names.lua` | No person literal; `SampleMe` per client | Yes |

### G. Smoke rows (the batch's rows that run a preview or test mode)

Every batch row's Result is blank: owed, none signed off.

| Row | What it runs | Client |
|---|---|---|
| EDIT-40 | `/qc preview world`, a click prints one of the wordings | Retail |
| PREVIEW-16 | `{me}` in a preview draws `Sampleself` | Retail, then Forever |
| PING-8 | Preview as World, a click on Warning echoes the ping | Retail, then Forever |
| MARK-10 | Preview as World, a click on Clear mark echoes the clear | Retail, then Forever |
| MACRO-3 | Preview as World, a click echoes the macro and casts nothing | Retail, then Forever |

- **No row runs `/qc test` for any batch feature.**
- **SEND-8 to SEND-10 (cooldown) are live only.** No preview of the sweep exists.
- **PAD-30 to PAD-33 (minimize) do not run test mode.**

### H. Docs

- `docs/testing.md` -> *Test mode, previews and no simulator*. It predates the batch and names none of its
  features.
- `docs/scope.md`, `docs/slash-dispatch.md`, `docs/debug.md` and the README's Usage are unchanged for test mode.
  The batch documented each feature's live behavior only.
- `docs/known-limitations.md` records the advisory sweep and the in-combat wording.

## 1.4 The client split

- **Every batch feature ships on both clients.** Wordings, cooldown, macro, Raid marks (`/tm` is the same on
  both), Pings (`/ping` on both shipped clients, `noPing` only on a client lacking `C_Ping`) and the minimize.
- **The cooldown's in-combat enforcement differs by client:**
  - It depends on whether the restricted environment has `GetTime` (`SE.SecureClock`, SEND-10). That is a
    combat-only difference, so neither mode can show it.
- **Test mode's placeholders differ only by the seed walk** (TS-5 of 2026-12-09). Forever skips Arena, so its walk
  reaches 40 slots later in the battleground sets. Neither client reaches Raid marks or Pings.
- **Currency:**
  - Raid marks' faces are `Interface\TargetingFrame\UI-RaidTargetingIcon_1..8`, client textures present on both
    clients (MARK-8 checks them in game, owed).
  - Pings and Clear mark wear catalog glyphs.
  - No batch feature names an item, spell, currency, encounter or instance id. No invented id reaches a client
    read (preview-mode, the invented-id bullet).

## 1.5 Secret values and combat

- **Neither mode shows a combat state.** Test mode and both previews refuse combat and end at its edge
  (unchanged). These combat-only states are covered by `K` and `M` only:
  - the wording armed at the pull holding;
  - the cooldown's restricted-snippet hold and the advisory restart;
  - the fold refused in combat;
  - a mark or ping landing in combat.
- **Secret inputs on the batch's paths:**
  - The cooldown keeps time with `GetTime` (plain) and reads `ActionButtonUseKeyDown` through Compat, which
    treats a secret as true (`core/Compat.lua:645-647`).
  - `tests/test_cooldown.lua:142` and `:160` drive the in-combat paths through the kit's restricted-snippet
    simulation.
  - The marker and ping press notes (assist in a raid, no target) are read out of combat in PreClick.
  - No batch path compares a value the client sends secret, so plain-number cases are not a gap here.
- **The combat transition:** `test_variants:161`, `test_cooldown:142`/`:160` and `test_pad_fold:90` cover it; the
  smoke rows are EDIT-40, SEND-10 and PAD-33.

## 1.7 Baseline

The gate was run once from the repo root through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output to the
session scratchpad.

| Check | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 198 files |
| `lua tests/run.lua` (Retail) | 2260 passed, 0 failed, 1 skipped, 2261 total (16 shards) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2260 passed, 0 failed, 1 skipped, 2261 total (16 shards) |
| `python3 -m pytest -q tools/seeds` | 17 passed |

The baseline is green, so Phase 2 is not blocked by it.
