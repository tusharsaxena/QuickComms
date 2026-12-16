# Test and sim mode re-look, 2026-12-16: inventory

`/dev-copilot:wow-test-sim-mode-data`, Phase 1. It ran on branch `feat/2026-12-16-pre-release` at `6802146`, the
merge of owner feedback round 9. This phase is read-only on addon code. The bundle is frozen once the fix list
is approved; after that only a `04_PLAN.md` ledger moves.

**Focus area:** what the coming release adds since the tag `2.0.0-release`, read from
`git log 2.0.0-release..HEAD` and the diffs of its feature commits. The 2026-12-13 batch features (QC-1, QC-3,
QC-8, QC-23, QC-24, QC-23b, MIN-QC) were already re-looked at in `docs/test-sim/2026-12-14/`, and its five fixes
landed (TS-1 to TS-5, `0891b92` to `58c969f`, plus `aefc1d3`). This bundle covers only what landed after that
re-look:

- **R8-QC1** (`dc6de78`): the World marker action (`callout.worldMarker`, `/wm N` or `/cwm <ALL>`), and the
  World markers set (`bi.wmarks`), placed like Raid marks: on a fresh profile's pad and dial, between Raid marks
  and Pings.
- **R8-QC2** (`a3f336b`, `bf5b2df`): three sets of shipped macros, Leader tools (`bi.lead`), Loot and status
  (`bi.status`) and Focus and assist (`bi.focus`), all **library-only** (`BI.LibraryOnly`). The Raid set's Pull
  in 10 gains `/countdown 10`.
- **R8-QC3** (`b15cdfc`, `bf5b2df`): shipped wordings on eight In Group callouts and on Solo's Thanks and Invite
  me, and the library-only Social set (`bi.social`), with wordings and emotes.
- **FF-2** (`b80689e`): the window and display fade (LibKa0s#98). The Preview as window fades in and out, each
  Comms Pad fades in only (a protected root), and the callout popup fades in. FF-3 (`bea8502`) records that
  QuickComms has no folded mode word to replace.
- **Re-vendors** FF-1 (`652e03b`, LibKa0s v1.134.0) and R8B-RV1 (`ccc45fc`, v1.135.0). Neither changes a
  strip, the step panel or the sample people that this addon reads.
- **R9-SMOKE** (`dcbebb6`) marked the smoke rows since the tag as passed, on the owner's word. It is not a
  feature.

The inventory and the standards check still cover the whole addon. For the surfaces the focus does not touch,
this bundle carries forward `docs/test-sim/2026-12-09/` and `docs/test-sim/2026-12-14/` and records only what
changed since then.

## Inputs

- **The standard:** v2.134.0 (2026-12-16). It was read from the sibling `../WowAddonStandards` checkout, which
  is clean, with its HEAD equal to `git ls-remote origin master` (`4d318fe`). Each section was found by
  following `standards/STANDARDS.md`'s Sections list: preview-mode, options-ui, launcher, slash-commands,
  skinning, standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks,
  events-frames-taint, localization, savedvariables, library-stack, testing, automated-tests, documentation and
  anti-patterns. preview-mode has no numbered subsections, so it is cited by heading.
- **LibKa0s:** v1.135.0, from the root `CLAUDE.md` provenance line. The vendored Sim major is minor 9
  (`libs/LibKa0s/Sim.lua:117`), and its document at that tag is `docs/api/Sim/version-9.3.13.8-docs.md`. The
  addon reads only the sample people from it (`Sim.SampleCrowd`, `Sim.SampleYou`) and runs no session, so the
  host contract H1 to H10 does not bind.
- **Clients:** `retail+forever` (`scripts/roster_clients.py QuickComms`).
- **Ratified deviations:** `docs/ARCHITECTURE.md` -> `## Documented deviations`. Since 2026-12-14 the only
  change is that the anti-pattern #20 row was widened to cover the shipped macros of R8-QC2. That is not a
  preview or sim surface. It matters here only because a preview of a shipped macro must never run it, and it
  does not (group D). There is no row for the Comms Dial's exemption from the fade (see `02_COVERAGE.md`, the
  standards check, and `03_FIX_LIST.md`, side findings).
- **The last release answer:** `docs/automated-tests/20261210-234250/ANALYSIS.md`, `## Preview and simulation data`,
  which answered **Refreshed** (2026-12-10). No later release bundle exists. Every feature listed above landed
  after that answer.
- **The last deep re-look:** `docs/test-sim/2026-12-14/`. All five of its rows are done. Its Deferred rows are
  carried forward in `03_FIX_LIST.md`: D1 (no simulator), and the 2026-12-09 rows 11 (the empty pad) and 13 (a
  long callout label).

## 1.1 What the addon draws: the release's features

The surfaces themselves are unchanged: the Comms Pad, the Comms Dial, the auto-thank toast and the Preview as
window. The release adds the states and options below to them. Row ids (`W`, `S`, `O`, `D`) are the matrix rows
in `02_COVERAGE.md`.

### World markers (R8-QC1)

- **Data:** `callout.worldMarker`, which is 1 to 8 (`/wm`'s own numbering: 1 is the blue square, 5 the yellow
  star) or 0 (Clear all). It is the sixth action, baked in the order line, emote, ping, marker, world marker,
  macro (`modules/Bake.lua`, `worldMarkerEntry`).
- **The set:** `defaults/BuiltIns_WorldMarks.lua` holds eight callouts in the Raid marks' order (star to skull),
  each wearing the marker's own art untinted (`C.WorldMarkerArt`, `core/Constants.lua`). Then comes Clear all,
  with the `ph:broom` glyph in white (`:35`). Its When is empty. It is placed (`placed = false`, not
  library-only), so a fresh profile's pad and dial hold it between Raid marks and Pings. A stored profile gains it
  in its library only (schema step 24).
- **Live render:**
  - the tooltip's `/wm N` row, or the skipped row `No world marker: World markers are not on this client.`;
  - the Groups row's `+ World marker {rtN}` or `+ Clear world markers`;
  - the popup's World marker row, and *What it sends* (the settings canvas);
  - in a raid without leader or assist, a press prints a rights note (`SE.PressNotes`, `worldMarkerNotes`).
- **Client gate:** `Compat.WorldMarkerCommand` and `ClearWorldMarkerCommand` answer nil when the slash command is
  missing or `IsRaidMarkerSystemEnabled` plainly answers false. The action alone is then dropped
  (`noWorldMarker`). On Forever that depends on probe WM-F1, whose measured values `docs/forever-probes.md` has
  not recorded.
- **Preview render:** `actionEcho` (`modules/Preview.lua:543`) prints `would place the <name> world marker {rtN}
  where you click`, or `would clear every world marker`. A dropped action prints `nothingSent(reason)` (`:525`)
  in the REASON_TEXT words.
- **Test mode:** the R8-QC1 commit itself extended `testFaces` (`modules/Surfaces.lua:295-318`). The World
  markers' eight faces are the Raid marks' art, so a face that is already worn is not worn again. Only the Clear
  all broom is added, at Test group 4's slot 14, after the nine Raid marks and the four Pings. Two seed-walk
  names follow.

### The macro sets (R8-QC2)

- **Leader tools** (7 callouts: `/readycheck`, `/countdown 10|5|0`, three `/run` calls), **Loot and status** (5:
  `/roll`, a tiebreak roll, `/afk`, `/dnd`, `/stopwatch`) and **Focus and assist** (5: `/focus`, `/clearfocus`,
  `/target [@focus,exists]`, `/assist [@focus,exists]`, `/tm [@focus,exists] !8`).
  - Each is a Macro action that the addon ships.
  - A row with something to say sends a line first. Focus target's line is `Focusing {target}`, and Mark focus
    skull's is `Kill {skull} {focus}`.
  - Faces: tinted catalog glyphs, the face kind every test-mode placeholder already wears.
- **Library-only** (`BI.LibraryOnly`, `bf5b2df`): seeding puts none of these sets on any pad or dial: not a fresh
  profile's, not a new surface's, not Restore's. They wait in the library until the player places them.
- **Raid's Pull in 10** gains `/countdown 10`. The Raid set is placed, so it shows on a fresh profile's surfaces
  under a raid preview.
- **Preview render:** the existing macro echo (`would run your macro:`, then each line, indented), after the
  line's echo with the missing tokens mocked (`P.MOCK`: `<target>`, `<focus>`; `{skull}` is drawn as its icon).
  Nothing runs.

### Wordings and Social (R8-QC3)

- **Shipped wordings:** Hello, tyff, Ready, GLHF, ggty, ggnt, brb and Summon (In Group), and Thanks and Invite me
  (Solo), now ship `variants` (`defaults/BuiltIns_Group.lua:16-23`). The first wording is unchanged. Seeding
  copies them (`modules/Library.lua:848`).
- **Social** (`bi.social`): eight library-only callouts on Smart group, each with several wordings, and all but
  Next time with an emote.
- **Preview render:** the 2026-12-14 TS-3 machinery applies unchanged. `S.MarkPreview` (`modules/Surfaces.lua:397`)
  gives each slot with two or more wordings an `echoFresh`, so each previewed click echoes a fresh pick. Until
  this release no shipped callout had wordings, so the re-pick showed only on a callout the player wrote. It
  now shows on a fresh profile: In Group under any group preset (M+ or Dungeon, Raid, Arena, BG), and Solo under
  Solo.

### The fade (FF-2)

- **Options:** General > Window: *Fade windows and displays* (on), *Fade-in duration (s)* and *Fade-out duration
  (s)* (0.2 each, 0 to 1).
- **The Preview as window:** fades in and out, and a show during the fade-out reverses it
  (`modules/PreviewWindow.lua`, `PW.Sync`).
- **Each Comms Pad:** fades in only, to `Pad.RestAlpha`, because its root is protected (`modules/Pad.lua:439`).
  - Every route that shows a pad from hidden goes through `finishApply` (`:519`): `FadeShow` runs when the driver
    is about to show a hidden root.
  - **Test mode and Preview as are such a route.** `PL.VisibilityDriver` answers `show` for a test plan
    (`modules/Pad_Layout.lua:328`), so a pad that its visibility (In combat only, When active, a closed pad)
    had hidden fades in when either mode starts, and hides at once when the mode ends.
  - The drag strip, whose label carries `TEST MODE` or `PREVIEW`, is `ignoreParentAlpha` (`modules/Pad.lua:395`),
    so the marker is at full alpha while the pad fades.
- **The callout popup:** fades in, and closes at once.
- **Not routed:** the Comms Dial, which keeps its own Open and Close animation. That includes the dial 1 that
  test mode and Preview as open, through `DS.Open` (`modules/Dial_Secure.lua:379`) from `openDisplay`
  (`modules/Dial.lua:430`). Also not routed: the per-update parts, and auto-thank's pooled toast.

### Event-driven features the release adds (in the player's words)

1. **A press arms a world marker. The player clicks the ground and it lands, or Clear all clears every one.**
   In a raid without rights, the press says so.
2. **A press of a shipped macro runs the game's command:** a ready check, a pull timer, a roll, a focus.
3. **A press of a shipped callout says one of its wordings, a different one from the last.**
4. **A window or pad fades in as it appears.** This is a show, not a game event.

## 1.2 Inventory of test and sim data

Discovery was by name and by code: the command's two greps, run outside `libs/`, `tests/_kit/` and `docs/`. The
release added no file that matches by name. The code grep finds the same surfaces as on 2026-12-14. There is
still no `toggleSim`, no Sim session or seam, and no `RunVerb`.

### A. Test mode

- **The switch:** `P.SetTestMode` (`modules/Preview.lua:50`). It is unchanged, and so are its four surfaces
  (the verb, Master controls, the launcher and the skin picker's eye) and what ends it.
- **Data set 1, the pad placeholders:** `S.TestPlan` (`modules/Surfaces.lua:353`), four groups of 4, 8, 12 and
  16. Test group 4 now wears 9 Raid marks, then 4 Pings, then **the World markers' Clear all broom (slot 14,
  new in R8-QC1)**, then 2 seed-walk names. Groups 1 to 3 are unchanged.
- **Data set 2, the dial placeholders:** `S.TestDialPlan` (`:376`), with the same groups.
- **Data set 3, the sample toast:** unchanged.
- **The release's sets on placeholders:** none of Leader tools, Loot and status, Focus and assist or Social.
  The seed walk ends before them (`BI.Seeded` order: they load last, `QuickComms.toc:126-130`).
- **What a placeholder carries:** no line, no wordings, no macro and no world marker. Its click prints
  `P.TestEcho(name)`.
- **State words:** none.

### A2. Preview as and the edit preview

- **Built from the profile's own groups.** A fresh profile therefore previews:
  - the World markers set under every preset, because its When is empty;
  - In Group's shipped wordings under every group preset;
  - Solo's Thanks and Invite me under Solo;
  - Raid's Pull in 10 macro under a raid preset.
- **The four library-only sets:** previewed only once the player places them (P†).
- **The presets** are Current, then each season dungeon (M+ on Retail, Dungeon on Forever), each raid, Arena
  (Retail), each battleground, and Solo (`P.Presets`, `modules/Preview.lua:177`). **There is no Party preset.**
  Smoke row WM-6 asks for one (`03_FIX_LIST.md`, TS-2).

### B. The unlock preview

There is none (2026-12-09, B). Unchanged.

### C. The simulator

None. D1 is carried forward as Deferred. The release adds three event-driven features (1.1, items 1 to 3).
Each is a press that acts on the world or sends, and a simulator sends nothing and acts on nothing. The echo is
the preview of each.

### D. One-shot previews

- **The click echo** gained the world marker's two lines and the `nothingSent` line for `noWorldMarker`. The
  shipped macros and wordings use the existing macro echo and the TS-3 re-pick.
- **The settings canvas** gained the popup's World marker row and *What it sends*' world-marker lines. These
  are not displays.
- There is no `debug hold` value.

### E. Sample people

Unchanged:

- the toast's caster is `Sim.SampleCrowd(client, 1, 1)[1]`;
- `{me}` is `Sim.SampleYou(client)` (`P.SampleMe`).

The release's features name no person:

- a world marker goes where the player clicks;
- the macros act on `[@focus,exists]` or the target, which are drawn as `<focus>` and `<target>`;
- Social's lines name no one.

`tests/test_sample_names.lua` still guards against person literals.

### F. Suites (the release's cases that touch previews or test mode)

| Suite | What it asserts | Through the preview or test path? |
|---|---|---|
| `tests/test_world_markers.lua` | Compat, the bake and its gate (`noWorldMarker`, `:80`); the order; the 255-byte share; Library; `/qc set`; the popup; **the echo of Yellow star through `SlotEcho` on a hand-made slot** (`:203`); the raid-rights note (`:231`); the set (`:260`); the fresh pad's order (`:298`); step 24 (`:311`) | Partly. No case clicks a **previewed** World markers button. **Clear all's echo** (`would clear every world marker`) and **the `noWorldMarker` echo line** are asserted nowhere |
| `tests/test_surfaces.lua` | TS-1 (`:206`): Test group 4's first 13 faces are Raid marks then Pings; slots 14 to 16 are only "non-nil names" | **Slot 14, the broom, is not pinned.** The case stays green if `bi.wmarks` leaves `FACE_SETS` |
| `tests/test_round8_sets.lua` | The four sets' data, validity, bake within 255 bytes, library-only seeding (`:133`), steps 25 and 26, shipped wordings carried by seeding (`:301`) | No case previews a shipped macro or a shipped wording |
| `tests/test_variants.lua` | TS-3: a previewed click re-picks (a player-written callout) | Not on shipped data |
| `tests/test_macro.lua` | A previewed player macro echoes `would run your macro:` and its lines (`:253`) | Not on a shipped macro, and not on the Focus set's tokens |
| `tests/test_fade.lua` | Ten cases: the Window rows; the Preview as window's fade in, out, reverse, and 0 s or off; a pad's fade-in by `/qc toggle` (`:158`) and by Master alpha (`:178`); a hidden pad never shown, and nothing fading in combat (`:200`); the popup | **No case starts test mode or Preview as over a hidden pad.** None checks the marker's alpha during a fade |

### G. Smoke rows (the release's rows that run a preview or test mode)

Every row since the tag reads `pass (owner-marked 2026-12-16)` (R9-SMOKE).

| Row | What it runs | Client | Note |
|---|---|---|---|
| WM-6 | Preview as **Party**: Yellow star and Clear all echoes; `/qc test`: group 4's faces, then the broom, then two names | Retail | **No Party preset exists** (A2); Forever is not run |
| PAD-34 | `/qc test`: group 4's marks, eraser, pings, "**then three more callout names**" | Retail, then Forever | **Stale since R8-QC1:** slot 14 is now the broom, followed by two names |
| FADE-2..4 | The Preview as window's fade | both | Live window only |
| FADE-5 | `/qc toggle`, the X and *Show this pad* fade a pad in | both | **Not test mode or Preview as** |
| SW-1, SW-2 | Live presses of Social and the shipped wordings | Retail; SW-4 Forever | **No preview** of the shipped wordings |
| MS-1..4 | Live presses of the macro sets | Retail; MS-F1 Forever | **No preview** of a shipped macro |

### H. Docs

- `docs/testing.md`, *Test mode, previews and no simulator* (`:180`), already names the broom (R8-QC1 updated
  it). It says nothing about the shipped wordings or macros in a preview, or about the fade under test mode.
- `docs/scope.md` names the round 8 sets' placement. Its test-mode line still describes only the 2026-12-14
  re-look.
- `docs/smoke-tests.md`'s index rows: `WM-1..6, WM-F1`, `MS-1..5, MS-F1`, `SW-1..4` and `FADE-1..8`.
- The README's Usage describes test mode, Preview as and the fade (`README.md:98-110`). It needs no change for
  this release.

## 1.4 The client split

- **World markers:** shipped on both clients.
  - On Forever the action is gated at runtime (`noWorldMarker`). WM-F1's measured values are not recorded
    (`docs/forever-probes.md`, `Result:` blank).
  - So on Forever a preview click prints either the placement line or `(nothing sent: World markers are not on
    this client.)`. Which one is unknown offline: a smoke row owes it (TS-2).
  - The test-mode broom is a catalog glyph, so it is the same on both clients.
- **Macro sets:**
  - Shipped on both clients.
  - Focus and assist's When drops keys and arenas on Forever (`NS.GameIds.BUILTIN_WHEN`).
  - MS-F1 owes the commands' presence in game. A preview echoes the macro whatever the client holds, so the echo
    is the same on both clients.
- **Wordings and Social:** the same on both clients. The emote tokens share their indices (SW-4).
  - The preset that shows In Group differs: M+ on Retail, Dungeon on Forever.
- **The fade:** the same on both clients.
- **Currency:**
  - World marker art reuses `Interface\TargetingFrame\UI-RaidTargetingIcon_1..8`, present on both clients.
  - Every new glyph (`ph:broom`, the macro sets', Social's) is pinned in the vendored catalog by
    `test_builtins`' B7 (`tests/test_builtins.lua:152`).
  - No feature names an item, spell, currency, encounter or instance id.
  - The macros name slash commands and API functions. Their presence on Forever is MS-F1's, a live action that a
    preview never runs.

## 1.5 Secret values and combat

- **Neither mode shows a combat state.** Test mode and the previews refuse combat and end at its edge
  (unchanged).
- **New combat paths:** a world marker or a shipped macro pressed in combat (the secure macro: no secret is
  compared), and a pad shown by its In combat visibility, which does not fade because the fader does nothing in
  combat (`test_fade:200`, FADE-5).
- **Secret inputs:**
  - `Compat.worldMarkersOff` reads `IsRaidMarkerSystemEnabled` through `plainBool`, and a secret answer leaves the
    action to the command's presence. `test_world_markers:30` drives the secret answer.
  - `worldMarkerNotes` reads `MarkerRights`, unchanged.
  - No new path compares a secret.
- **The combat transition:** unchanged. Test mode ending on combat is `test_surfaces:441`, and nothing fades in
  combat is `test_fade:200`.

## 1.7 Baseline

The gate was run once from the repo root through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output to the
session scratchpad.

| Check | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 206 files |
| `lua tests/run.lua` (Retail) | 2303 passed, 0 failed, 1 skipped, 2304 total (16 shards) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2303 passed, 0 failed, 1 skipped, 2304 total (16 shards) |

The baseline is green, so Phase 2 is not blocked by it.
