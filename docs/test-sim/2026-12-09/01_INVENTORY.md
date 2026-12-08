# Test and sim mode re-look, 2026-12-09: inventory

`/dev-copilot:wow-test-sim-mode-data`, Phase 1, run on branch `feat/2026-12-09-addon-polish` at `b5cf4c0`.
Read-only on addon code. Frozen once the fix list is approved: only `04_PLAN.md`'s ledger moves after that.

## Inputs

- **The standard:** v2.128.0 (2026-12-08), fetched from
  `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master/standards/STANDARDS.md` and its Sections list:
  preview-mode, options-ui, launcher, slash-commands, skinning, standalone-windows, frame-layering, compat, clients,
  client-quirks, forever-quirks, events-frames-taint, localization, savedvariables, library-stack, testing,
  automated-tests, documentation and anti-patterns.
- **LibKa0s:** v1.129.0, from the root `CLAUDE.md` provenance line. The Sim document was read at that tag
  (`git -C ../LibKa0s show v1.129.0:docs/api/Sim/version-7.3.12.5-docs.md`), which matches the vendored minors
  (`libs/LibKa0s/Sim.lua:112` minor 7, `libs/LibKa0s/SimPanel.lua:66` panel minor 12). The parts used were
  *Sample characters* (`SampleCrowd`, Since 5) and the seam and session sections, which only matter if the addon
  adopts a simulator. The Widgets document was read at the same tag
  (`docs/api/Widgets/version-32.4.7.19.3.8.8.8.4.2.3-docs.md`): `TestStrip` with `dock = "hud"` and
  `dock = "anchor"` (*The strip's docking*, Since 27).
- **Clients:** `retail+forever` (`scripts/roster_clients.py QuickComms`).
- **Ratified deviations:** `docs/ARCHITECTURE.md` -> `## Documented deviations` has seven rows. None of them
  covers a preview or sim surface, the test-mode marker or the sample data.
- **The last release answer:** `docs/automated-tests/20261026-113818/ANALYSIS.md`, `## Preview and simulation data`.
  It answered **Current** on 2026-10-26 at v1.0.0 and recorded "The addon has no simulator". No later release
  bundle carries the section.
- **Earlier test-sim bundles:** none. This is the first, so there are no Deferred carry-overs.
- **The newest audit:** `docs/audits/2026-12-08/`. It grades no preview-mode finding. It records the simulator as
  "not adopted (the addon runs none; only `Sim.SampleCrowd` is read): not a finding" (`02_DEVIATIONS.md:76`).
- **Earlier decisions on the strip:** `docs/revendor/2026-10-22-v1.75.0/03_DECISIONS.md:12` and
  `docs/revendor/2026-10-23-v1.76.0/03_DECISIONS.md:9` did not adopt `W.TestStrip` because the marker is on the
  drag strip and the dial hub. `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md:81-83` calls the strip "not
  applicable". No register row ratifies either decision.

## 1.1 What the addon draws

The addon draws four kinds of surface. Each is listed below with every option that changes how it draws and every
state it can be in. The row numbers are the matrix's rows in `02_COVERAGE.md`.

### Comms Pad (`modules/Pad.lua`, `modules/Pad_Render.lua`, `modules/Pad_Layout.lua`)

A positioned HUD display of secure send buttons, any number of pads. It has a header row (situation chip, lockdown
chip, stale hint, collapse) and a window background and border. Above it sits the LibKa0s `DragHandle`, called the
drag strip (`modules/Pad.lua:364`), which carries the help, settings and close marks.

- **Options that change rendering:**
  - Show groups as (`pad.groupsAs`): sections, merged or tabs (`settings/SchemaMembers.lua:327`).
  - Orientation, with Grid columns 1-12 (`:333-340`).
  - Growth, which flips the strip at the bottom edge (`:341`).
  - Button style: icon and label, icon only, or label only (`:344`).
  - Pad scale, 0.5-2 (`:347`), and button spacing, 0-20 (`:351`).
  - Visibility and Fade with Faded opacity (`:316-326`).
  - The Window, Header, Section titles, Buttons and Icons tabs: fonts, borders, backgrounds, class colors, the
    shine looks, and the button and icon glow (always, hover, or after sending).
  - The skin, and the master scale, opacity and visibility.
- **States:**
  - Amount: empty (no active group while visibility is Always), one group, typical, and a 16-button group.
  - Nested child sections side by side on a grid (a battleground set's objective groups).
  - Long names: a long pad name on the strip, and a long callout label cut to the button.
  - Mode: locked, unlocked, collapsed, closed by its X, hidden by `/qc toggle`, stood down, test mode, Preview as,
    the edit preview, and every skin.
  - Per slot: a padlock (`R.LOCK_TEXT`, `modules/Pad_Render.lua:153`), the "sends nothing here" veil
    (`R.REASON_TEXT`, `:137`), the guard dim, the sent and dropped flashes, and the after-sending glow.
  - Header: the situation chip, the lockdown chip, and the stale hint (combat only).
  - Combined actions in the tooltip (a line, an emote, a ping and a marker) and their skipped rows.
  - Client: Forever has no Mythic+, no arena and no pings (`defaults/GameIds_Clients.lua:138-150`), so the shipped
    sets and the skipped rows differ per client.
  - Combat: buttons stay armed; only insecure paint changes (`modules/Pad.lua:18-24`). Test mode and previews end
    at the combat edge.

### Comms Dial (`modules/Dial.lua`, `modules/Dial_Render.lua`, `modules/Dial_Layout.lua`)

A secure radial HUD popup with no title bar and no drag handle. It sits at `dials[id].point` or opens at the
cursor.

- **Options that change rendering:**
  - Show groups as: categories, or flat with More (`settings/SchemaMembers.lua:371`).
  - Slices per ring: Auto, 4, 6, 8 or 12 (`:377`).
  - Ring radius, 70-180 (`:381`), and slice gap, 0-20 (`:389`).
  - Open at: its place or the cursor (`:394`).
  - The Wheel, Text, Paging and Icons tabs, the shine, and the open and close animations.
- **States:**
  - Categories against flat, a lone active group opening straight on its callouts, a group wedge opening a ring,
    a battleground set opening on its nodes, and a ring holding more than its slices (page arrows).
  - Hub: the lockdown chip, the stale hint, and the TEST MODE or PREVIEW label (`modules/Dial_Render.lua:425-431`).
  - Per wedge: the padlock, the veil, the flashes and the after-sending glow.
  - Client and combat: as the pad.

### Auto-thank toast (`modules/AutoThank_Toast.lua`, `LibKa0s-Toast-1.0`)

A positioned toast with a secure Thank button.

- **Options that change rendering:** what Thank sends (emote, whisper or both), the filters, and the position.
- **States:** one toast, a burst queued one at a time, held through combat, a stranger's name in each client's
  shape, and the test-mode sample.

### Preview as selector window (`modules/PreviewWindow.lua`)

A small window with a title bar that shows while Preview as or the edit preview is on. It holds the situation
dropdown and End preview. It draws no placeholder data.

### Lines and chrome

- **Chat lines:** the `[QC]` drop note, the click echo of a previewed or placeholder button
  (`modules/Preview.lua:444-563`), the test-mode refusal and combat-end lines (`:58`, `:583`, `:589`), and the
  report verbs (`why`, `check`, `probe` and `preview list`) in the debug console.
- **Launcher tooltip:** the Test mode line. **Settings:** Master controls' Test mode and Preview as rows.

### Event-driven features (in the player's words)

1. Stepping into a dungeon, key, raid, arena or battleground changes the groups on every pad and dial.
2. A press sends, and the button flashes sent or dropped. An after-sending glow plays, the spam guard dims every
   button, and a dropped line prints a `[QC]` note.
3. A boss pull or a key start blocks Say, Yell and Emote: the padlocks and the lockdown chip show, and they lift
   after the encounter (`modules/Restrictions.lua`).
4. A situation change in combat leaves a stale hint until combat ends, then the pads rebuild.
5. Combat fades the pads, or shows them, as Visibility and Fade say.
6. A stranger buffs you, and a Thank toast offers to thank them (#19).
7. A role or talent change moves the groups whose When names a role.

## 1.2 Inventory of test and sim data

Discovery was by name and by code (the command's two greps, outside `libs/`, `tests/_kit/` and `docs/`). The name
grep found `modules/Preview.lua`, `modules/PreviewWindow.lua`, the suites listed under F below,
`tests/wow_mock.lua`, and `tools/render-shine-preview.lua` and `.py`. The last two are offline art tooling, not
loaded by the TOC, and are left out. The code grep found no `toggleSim`, no `LibKa0s-Sim-1.0` session or seam, no
`RunVerb` and no `TestStrip` anywhere in addon code. The only Sim read is `Sim.SampleCrowd`
(`modules/AutoThank_Toast.lua:338-341`).

### A. Test mode

- **The switch and the one handler:** `P.SetTestMode` and `P.ToggleTestMode` (`modules/Preview.lua:48-71`).
  Every surface drives it:
  - the `test` verb (`settings/Slash.lua:69-70`);
  - Master controls' Test mode row, `state.testMode` (`settings/Schema.lua:48-50`, `settings/Panel.lua:51`);
  - the launcher's Test mode entry (`core/LauncherSetup.lua:66-67`);
  - the skin picker's eye (`core/SkinSetup.lua:469-480`).
- **Refusals:** a start is refused while stood down (`NS.StoodDownRefusal`, `:52-56`) and in combat (`:57-60`).
- **What ends it:** its own switch; combat start, on `RESTRICTION_CHANGED` (`:579-590`); the stand-down
  (`:600-605`); *Reset all settings*, which sweeps the session rows (`tests/test_schema.lua:146-159`); and Preview
  as starting (`:263`).
- **Store:** `NS.State.testMode`, session-only (`core/State.lua`), never in SavedVariables.
- **Data set 1, the pad placeholders:** `S.TestPlan` (`modules/Surfaces.lua:292-301`).
  - Four groups, "Test group 1" to "Test group 4", holding 4, 8, 12 and 16 slots (`S.TEST_COUNTS`, `:41`).
  - Each group wears a numbered-circle glyph in a fixed tint (`S.TEST_GLYPHS`, `:46-49`).
  - Each slot wears the next shipped callout's name and icon (`testSamples`, `:254-271`, walking `BI.order`). Past
    the seed table's end a slot reads "Callout N".
  - Slot fields: `calloutId`, `surfaceId`, `name`, `icon`, `iconColor`, `reason = "testMode"`, `concrete` and
    `echo` (`:283-286`).
  - Deterministic: no `math.random`, built from the seed order.
  - Read path: `Surfaces.ApplyAll` uses `ctx.test and S.TestPlan(id)` (`:522-530`). The plan goes to the same
    `Pad.Apply` and `R.Paint` as live data.
  - Every button is disarmed (`R.Veiled` answers false for `testMode`, `modules/Pad_Render.lua:301-304`). A click
    prints `P.TestEcho` (`modules/Preview.lua:538-540`).
- **Data set 2, the dial placeholders:** `S.TestDialPlan` (`modules/Surfaces.lua:315-327`).
  - The same four groups, laid out by `DialLayout.Rings` under the dial's own mode, slices and fit.
  - Test mode opens dial 1 at its place (`modules/Dial.lua:15-16`).
- **Data set 3, the sample toast:** `TH.SamplePayload` (`modules/AutoThank_Toast.lua:348-352`).
  - The caster is the first of `Sim.SampleCrowd(client, 1, TH.SAMPLE_SEED)` (seed 1, `:332-346`): the bare name on
    Retail and "First Surname" on Forever. Without the Sim major it reads `L["A stranger"]`.
  - The buff is `L["a sample buff"]` with icon 134400 (the question mark).
  - It goes through the library's `Toast:Preview`, with its Thank button disarmed.
  - Shown on the test-mode edge only (`:362-369`), not under Preview as or the edit preview.
- **Markers:**
  - The pad: the drag strip's label, `<pad name>  TEST MODE` (green, `qc.preview`). It is drawn by `R.StripLabel`
    (`modules/Pad_Render.lua:978`), and the strip stays shown while locked to carry the marker (`modules/Pad.lua:12-14`,
    `:436`, `:575`).
  - The dial: a hub font string, `TEST MODE` or `PREVIEW` (`modules/Dial.lua:249`, `modules/Dial_Render.lua:215-217`,
    `:425-431`).
  - The toast: its note text says it is a placeholder (`modules/AutoThank_Toast.lua:318-322`).
- **State words:** none. `/qc test` takes no argument (`settings/Slash.lua:69-70`).

#### A2. Test mode's second and third flavors: Preview as and the edit preview

- **Preview as:** `P.Presets` (`modules/Preview.lua:175-204`) builds a synthetic snapshot per preset, and the real
  `BuildPlan` runs on it, marked and disarmed (`S.MarkPreview`, `modules/Surfaces.lua:333-339`).
  - The presets are Current; every season dungeon as M+ at key level 10 with the challenge-mode lockdown (as a plain
    dungeon on Forever); every season raid at Mythic (Normal on Forever); Arena (Retail only), with the PvP-match
    lockdown; every battleground set this client seeds; and Solo.
  - Ids come from `NS.GameIds.DUNGEONS` and `RAIDS` per client (`defaults/GameIds.lua:28-42`,
    `defaults/GameIds_Clients.lua`).
  - The class, spec, role and character are the live ones.
- **The edit preview:** one group, on every pad and dial, while the Groups page edits it (`P.SetEditPreview`,
  `:397-406`). It bakes under the preset the group's When names (`P.EditPresetKey`, `:366-375`).
- **Shared by both:** they are session-only (`State.previewAs`, `State.editPreview`), refused while stood down or
  in combat (the edit preview silently), and ended by combat (`:586-589`) and the stand-down. The marker is
  `PREVIEW` on the pad strip and the dial hub. The selector window shows while either is on.

### B. The unlock preview

Not the preview here. Unlocking shows each pad's drag strip and nothing else: no placeholder buttons
(`docs/schema.md:22`). The addon ships the explicit test mode, so the exception for an unlock preview does not
apply, and re-locking leaves test mode alone.

### C. The simulator

None. The addon ships no `LibKa0s-Sim-1.0` session or seam, no `sim` verb, no launcher *Sim mode* entry and no
*Sim mode* checkbox (the smoke index row PANEL-1..4 checks "no Sim mode row"). The simulator is a MAY
(preview-mode, *The in-game simulator*).

### D. One-shot previews and showcases

- **The click echo.** A click on a placeholder or previewed button or wedge prints what a live press would send
  (`modules/Preview.lua:444-563`). This includes "would ping Attack on your target", "would mark your target" and
  "(nothing sent: <reason>)".
- **The skin picker's preview.** A pick repaints every frame, and the eye is test mode (`core/SkinSetup.lua:435-500`).
- **The Groups page's Preview tab** and the callout popup's line preview (`settings/Groups.lua:221-243`, `:568`).
  These are settings tables, not displays.
- **No `debug hold` value.**

### E. Sample people

- **One, the sample toast's caster:** `Sim.SampleCrowd(client, 1, 1)[1]`, from the library
  (`modules/AutoThank_Toast.lua:337-346`).
- **No other named person** is drawn. The pad and dial placeholders wear callout names, not people.
- **No literal person name:** the echo's stand-ins are `<target>`, `<focus>` and similar (`P.MOCK`,
  `modules/Preview.lua:462-466`), and `tests/test_sample_names.lua:96` asserts that no `Sample…` or `Mock…`
  literal lives outside `tests/`.
- **No real realm and no `Name-Realm` pair** in shipped code.

### F. Suites

Each case below drives the data through the real build and render path, so it goes red if the data stops reaching
the renderer.

| Suite | What it asserts on these surfaces |
|---|---|
| `tests/test_preview.lua` | Test mode's edges, refusals (stood down, combat), the combat end, the strip's `PREVIEW` / `TEST MODE` label locked and unlocked, Preview as presets per client, the echo |
| `tests/test_edit_preview.lua` | The edit preview over test mode and Preview as, its presets, its end paths |
| `tests/test_preview_window.lua` | The selector window's show, hide and sync with every flavor |
| `tests/test_surfaces.lua` | `TestPlan` shape (4 groups of 4·8·12·16, no line, `testMode` reason), the placeholder names and icons from the seeds, test mode's plan swap and back |
| `tests/test_pad.lua`, `tests/test_pad_render.lua`, `tests/test_pad_close.lua` | The strip's label and width in test mode, `R.StripLabel`, a closed pad shown for test mode |
| `tests/test_dial.lua` | Test mode opens dial 1 with placeholder rings, the hub's `TEST MODE` / `PREVIEW` text |
| `tests/test_autothank_testmode.lua`, `tests/test_sample_names.lua` | The sample toast on the test-mode edge only, its disarmed Thank, the caster from `Sim.SampleCrowd` per client, the fallback without the Sim major, no `Sample…`/`Mock…` literal outside `tests/` |
| `tests/test_skin_picker.lua`, `tests/test_skin_hud.lua` | The picker's eye through `SetTestMode`, the mark's color |
| `tests/test_master.lua`, `tests/test_schema.lua`, `tests/test_disabled.lua`, `tests/test_slash.lua` | The Test mode row, the session sweep on Reset all, the stood-down refusal, the verb |
| `tests/test_restrictions.lua`, `tests/test_autothank.lua` | The combat and lockdown paths fed the kit's secret values (`T.secret`, `tests/run.lua:140`) |

### G. Smoke rows

All Retail unless named, and every one with a recorded Result.

- **Test mode:** PAD-4, PAD-24, DIAL-9, ICON-5, SKIN-5, SKIN-18, SKIN-35, STATE-2 (the launcher entry), THANK-14,
  and THANK-15 (Retail, then Forever, for the toast's name).
- **Preview as:** PREVIEW-1 to PREVIEW-15, EDIT-3, EDIT-27 to EDIT-29, EDIT-32, ANIM-9, and FOREVER-13 (the
  Forever menu).
- **Gap:** no FOREVER row runs `/qc test` on a Forever client for the pads and the dial. THANK-15 runs it for the
  toast alone.

### H. Docs

- `README.md`, Usage: `/qc test`, Preview as, and the click echo.
- `docs/scope.md`.
- `docs/slash-dispatch.md`: the `test` and `preview` rows.
- `docs/debug.md`.
- `docs/testing.md:115-125`: the made-up people.
- `docs/schema.md:139-142`: the session state.
- `docs/smoke-tests.md`.

No doc says why the addon ships no simulator, or which event-driven features nothing in test mode can show.

## 1.4 The client split

- **Retail and Forever both draw test mode and Preview as.** The two clients differ in four ways:
  - **The menu:** Forever previews each dungeon as a plain dungeon, each raid at Normal, and no arena
    (`modules/Preview.lua:135-152`, `:186-196`).
  - **The battleground presets** follow `BI.Seeded()` per client (`:156-171`).
  - **The sample toast's caster** reads "First Surname" on Forever (`modules/AutoThank_Toast.lua:345`).
  - **The pad placeholders do not follow the client.** `testSamples` walks `BI.order`, which keeps every set on
    every client (`defaults/BuiltIns.lua:58-59`), not `BI.Seeded()`, which drops `bi.arena` on Forever
    (`defaults/GameIds_Clients.lua:147`). By the seed order, the Mythic+ set's twelve callouts and the raid set's
    three new names come first, so on Forever "Test group 3" shows the arena set's Trinket used, CC, Swap, I'm in
    CC, Kill and Drink. Forever ships none of them (`defaults/BuiltIns_Arena.lua`).
- **The identity shape:** the only sample person follows each client's shape through the library.
- **Currency of game content:**
  - The Preview as ids are the seed contract's (`docs/validate-seeds.md`). Retail was re-validated against
    12.1.5.70783 on 2026-11-15 (`defaults/GameIds.lua:21-22`, `docs/seed-research/2026-11-15-retail/`), and
    Forever has its own bundle the same day (`docs/seed-research/2026-11-15-forever/`). The TOC names 120105 and
    16001.
  - These ids are checked against the contract and not re-derived here. A newer build is `validate-seeds`' question.
  - The placeholder icons are library glyphs (`ph:number-circle-*`) and the shipped callouts' glyphs, the same on
    both clients. The toast's icon is fileID 134400 on both, confirmed on Forever by THANK-15.
- **Mythic+ key level 10 and Mythic raid difficulty 16** are Retail-only presets, hidden on Forever.

## 1.5 Secret values and combat

- **Neither mode can show a combat state.** Test mode and both previews are refused in combat and end at the
  combat edge, while secure writes are still allowed (`modules/Preview.lua:57-60`, `:259-262`, `:579-590`). The
  sample toast's secure child is never on screen in lockdown (`modules/AutoThank_Toast.lua:318-322`).
- **Which paths render in combat:** the padlocks, the lockdown chip, the stale hint, the fade, the flashes and the
  guard dim. They read `NS.Restrictions.Snapshot` and `InCombat`, and `Channels.LockState` on the live snapshot
  (`modules/Surfaces.lua:587-612`).
- **Secret inputs:** `ENCOUNTER_STATE` / restriction payloads and the chat-lockdown answer
  (`tests/test_restrictions.lua:119-125`, `:163-169`). Auto-thank's aura payloads, durations and aura instance ids
  (`tests/test_autothank.lua:50-64`, `:367-378`, `:454-459`, `:507`, `:567-571`, `:588`). Both suites install
  the kit's `issecretvalue` and feed `T.secret`, so these paths are covered by **K with secrets**.
- **The combat transition:**
  - Test mode ending on combat start: `tests/test_preview.lua`, and smoke PAD-4 and DIAL-9.
  - The previews ending on combat: PREVIEW-5.
  - The toast held through combat: `tests/test_autothank.lua`, and the THANK rows.
- **No simulated combat edge exists**, because there is no simulator.
- **The restriction model:** `modules/Restrictions.lua` is driven by `tests/test_restrictions.lua` with secrets.
  The Preview as M+, Arena and battleground presets draw its static result (the lockdown chip and padlocks) from
  the preset's `lockdown` field, not through the tracker.

## 1.7 Baseline

The gate was run once from the repo root through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output to the
session scratchpad:

| Check | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 190 files |
| `lua tests/run.lua` (Retail profile) | 2166 passed, 0 failed, 1 skipped, 2167 total (16 shards) |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 2166 passed, 0 failed, 1 skipped, 2167 total (16 shards) |
| `python3 -m pytest -q tools/seeds` | 17 passed |

The baseline is green, so Phase 2 is not blocked by it.
