# Testing — Ka0s Quick Comms

## The green commit gate

All six MUST pass before every commit (testing-§4):

```sh
lua tests/run.lua      # the headless suite, Lua 5.1
KA0S_KIT_CLIENT=forever lua tests/run.lua   # the same under the kit's forever profile (clients-§6)
lua tests/run.lua --jobs auto   # sharded on purpose: every suite stands on its own (Suite order and --jobs)
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto   # and under the forever profile
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # 0 warnings / 0 errors; loads no kit, so it runs through the bounded runner (testing-§15)
python3 -m pytest -q tools/seeds   # the seed-validation tool's offline tests (validate-seeds.md, ## Gate)
```

No authored `.lua` file may pass 1500 lines (layout-§1); the kit's `test_layout_cap` reads the
census in [`ARCHITECTURE.md`](ARCHITECTURE.md). Toolchain: [`DEPENDENCIES.md`](../DEPENDENCIES.md).
The suite needs a sibling `../LibKa0s` checkout for the vendor gate's two payload cases (they SKIP
without it).

### Gate time (testing-§14)

`tests/run.lua` runs the suites sharded (`jobs = "auto"`); `lua tests/run.lua --jobs 1` runs them
serially, and `--list` is always one serial pass. Measured on 2026-10-25, 1175 cases on a WSL2 `/mnt`
checkout: serial 89.7 s wall, 32.0 s CPU (35%), and sharded across 16 workers 72.9 s wall, with the
same totals, exit code and transcript, line for line. One case is most of it: `test_vendor_sync`'s
byte check of the 5892-file vendored payload (every icon set) takes about 71 s of wall on 1.8 s of
CPU, nearly all of it one `git cat-file --batch` reading ../LibKa0s over the mount. The kit already
does the two cheaper fixes: it compiles each source file once per process (181 `loadfile` calls for
the whole run) and reads the payload's blobs in that one batched call. Without the sibling checkout
the case SKIPs and the gate is the remaining ~20 s of cases. Each automated-test run records its
suites' times as `durationMs` in its bundle's `manifest.json` (`automated-tests/<run>/`);
[`automated-tests/RESULTS.md`](automated-tests/RESULTS.md) rolls the runs up but has no duration column.

`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` lints everything authored, `tests/` included. It skips `libs/` and `tests/_kit/`
(vendored), the frozen record stores, and `docs/brainstorm/`, whose go/no-go harness is a throwaway
addon kept as history and never loaded by this one.

## The harness

`tests/run.lua` on the vendored LibKa0s kit (`tests/_kit/`, revision 84, never edited).
`tests/loader.lua` builds a fresh, isolated addon per case from the TOC's own file list and the
library files `libs/LibKa0s/LibKa0s.xml` names; `tests/wow_mock.lua` extends the kit's base mock with
what this addon reads (combat state, the client's addon list, the chat sink and the launcher's two
libraries). Phase 2 adds the secure-frame half: protected calls refused in combat are recorded in `m.blocked`, a click acts on one edge (`m.__click`), `m.sentMacros` records what a secure click sent, and `m.__setCombat` drives the visibility state drivers. A font string under a `QuickComms` root records `SetFont` and `SetShadowOffset` (`__font`, `__shadow`).

Suites reach the harness as `local T = _G.QUICKCOMMS_TEST` and build instances with the three
factories, each taking an `opts` table (`skip`, `mock`, `inCombat`) and returning `(NS, env, mock)`
(`env` and `mock` are the same table):

- `T.newAddon(opts)` — every file loaded.
- `T.bootAddon(opts)` — plus `OnInitialize` (the database, the migrations, the chat commands).
- `T.enableAddon(opts)` — plus `OnEnable` (events, settings category, launcher, the latch).

`T` also carries the kit's assertions (`test`, `assertEqual`, `assertTrue`, `assertFalse`,
`assertNil`, `assertNear`, `assertError`, …) and its secret-value simulator, `T.secret(v)` and
`T.isSecret(v)` (`tests/_kit/secrets.lua`).

`opts.skip = T.loadAddon.libFiles` loads the addon with the whole LibKa0s payload absent, which is how
every degradation stub is tested: by a real load, never by a hand-written stub (testing-§8).

Named suites the standard requires: `test_surface_parity` (testing-§8), `test_vendor_sync`
(testing-§11, delegating to the kit), `test_disabled` (slash-commands-§7). The addon's own:
`test_harness` (the load and the repository's shape), `test_locale` (the locale union gates over every
enUS file the TOC loads: raw coverage of every literal `L["..."]` read, no dead key, no key defined
twice, its dynamic-read allowlist, each topic file's LOAD-BEARING TOC line, and the placement both ways:
an `enUS_Settings.lua` key is read only under `settings/`, an `enUS.lua` key has a reader outside it),
`test_bus`, `test_setup` (each adopted module's wiring),
`test_database`, `test_profile`, `test_schema`, `test_slash`, `test_diagnostics`, `test_debug_trace` (what the debug log says and costs), and phase 1's `test_compat`,
`test_restrictions`, `test_situation`, `test_tokens`, `test_channels`, `test_bake`, `test_resolver`,
`test_builtins`, `test_library` and `test_check`, and phase 2's `test_mock_secure`, `test_send_guard`,
`test_sendengine`, `test_preview`, `test_master`, `test_pad_layout`, `test_surfaces`,
`test_pad_render` and `test_pad`, and phase 3's `test_members`, `test_editors`, `test_callout_popup` (the callout popup, which replaced `test_page_callouts`), `test_callout_popup_tokens` (split off it at the layout-§1 cap: the token glyph, the token list and the preview lines),
`test_groups_when`, `test_page_groups`, `test_page_groups_nesting` (split off `test_page_groups` at
the layout-§1 cap: nested groups, the Preview table, Inherit when conditions and a pad title's
right-click), `test_page_groups_kept` (split off it too: the long lists drawn in steps, and the kept Reuse list) and `test_page_pads`, and phase 4's
`test_dial_layout`, `test_dial_secure`, `test_dial` (with `test_dial_catcher` and `test_dial_look`, split off it at the layout-§1 band) and `test_page_dials`, and phase 5's
`test_gameids`, the icon browser's `test_icon_browser`, and the Icons tab's `test_icon_style` and `test_glow`, the edit preview's `test_edit_preview`, the preview window's `test_preview_window`, the `{coordinates}` token's `test_coordinates`, the WoW Forever port's `test_identity` and `test_probe`, the game emotes' `test_emotes`, and the shine overlay's `test_shine` and `test_dial_shine`, and the key bindings' `test_keybinds` (item 015: `NS.BINDINGS` and the General page's Keybindings tab, driven with the kit's `Kit.keybindThroughTab`, which the case hands its own instance's mock, the driver reading it for `LibStub`: kit revision 68's mock argument, RV124A-QC, so the harness keeps no newest-instance view), and frame layering's `test_layers` (item 030: `NS.Constants.LAYERS` and every tier it names, through the kit's opt-in frame-layer recorder `tests/_kit/mock_layers.lua`, installed before any source loads through the factory's `opts.mock`; `tests/wow_mock.lua` answers UIParent's frame level, 0, for the modal bands), and the settings layout's `test_layout` (item 020: every page's headings, labels, tab order and placement; `test_schema`'s layout guard pins every row's stored path, default, range and choices against `tests/schema_pins.lua`, so a move that changed a setting fails), and the skinning rollout's `test_skinsetup` (the seam, the owner tokens, the skin.* rows, the degraded facade), `test_skin_windows` (the windows, and the color-literal gate over the window, HUD and settings files), `test_skin_hud` (the faces, border styles, chrome and schema step 10; Ignore fonts on the HUD since LibKa0s v1.81.0), `test_skin_picker` (the first-run picker; no case pins its title, which is the library's "Choose a skin" with the addon's name on `frame.ownerLabel`), LibKa0s v1.82.0's `test_skin_outline` (the Font outline, `skin.outline`), `test_skin_verb` (`/qc skin`) and `test_skin_fonts` (From skin flags, schema step 11, the HUD size scale), QC-02's `test_icons_default` (test mode's numbered group glyphs, `NS.DefaultIcon` on pads, dials and the editor previews, and the question mark only without the library), `test_glyphs` (the display-glyph guard over the addon's own string literals, the kit's `glyphs.lua`) and `test_skin_tools` (the settings pages' painting and colored lines, panel-scoped under the default Scope, the tool windows), and #13's open and close animations' `test_anim` (the schema rows, the migration, the pose math and the state machine), `test_anim_surfaces` (the animations on the real dial, and a pad, which has none), `test_anim_styles` (every dial style through an open, a close, a reversal, a send, combat and the stand-down) and `test_anim_ghost` (what the ghost captures and draws), the full skin's `test_skin_flip` (the pads and dials on the skin, LibKa0s v1.85.0) and `test_pad_looks` (the pad's look in each skin), `test_launcher_skin_entry` (the launcher menu's Open skin selector), R5-QC1's `test_pad_header` (the Comms Pad's header on the library's title band) and R5-ICON's `test_window_icons` (every game icon in the windows and settings pages cropped and edged), FB-QC-02's `test_autothank_testmode` (`/qc test`'s sample toast), and FB2-QC-01's `test_menu_selected` (both menus' selected row reads apart, WidgetsDropdown minor 4) and `test_sample_names` (the sample toast's caster from the library's crowd, and no sample name typed in the shipped code), and the tooltip seam's `test_tooltips` (where every tooltip opens, `NS.Tip.ShowLines` and `NS.Tip.HideFor` on the library's Tooltip minor 2), the pads' `test_pad_close` (the strip's and header's close and settings marks), FF-2's `test_fade` (the window fade, LibKa0s#98: General > Window's rows and the registered config, the Preview as window's fade in, fade out, reversal and 0 s, a pad's fade-in to its resting alpha with an immediate hide, and the callout popup's fade-in; the kit runs fades instantly, so each ramp case sets the library's live mode and steps it with `W.FadeStep`), PS-QC's `test_pad_place` (the drag strip on the library's place spec, re-placed on every move path), AD-79-QC's `test_reports` (`/qc why`, `/qc check <id>`, `/qc probe`, `/qc probe ids` and `/qc preview list` written to the debug console through the library's `D:Report`, one pointer line in chat), SR-QC's `test_title_bars` (every title-bar control's tooltip and its colors at rest and under the pointer) and `test_flush_notes` (no note on an editor page sits flush on the control under it, the kit's `Kit.flushNotes`, kit revision 72), and the 2026-12-13 issue batch's and owner feedback round 8's `test_variants` (QC-1: a callout's wordings), `test_cooldown` (QC-3: the callout cooldown), `test_macro` (QC-8: the Macro action), `test_pad_fold` (MIN-QC: a pad folded to its header), `test_world_markers` (R8-QC1: the World marker action and set) and `test_round8_sets` (R8-QC2 and R8-QC3: the shipped macro sets, the new wordings and the Social set), and the perf, loads and windows run's `test_surface_steps` (QC-PL-1: the stepped surfaces rebuild, one surface a frame through LibKa0s-Stepper-1.0, pads first, a surface whose print did not move kept). Kit suites, declared by directory:
`test_eol`, `test_client_globals` (the static missing-globals scan), `test_prose`, `test_layout_cap`, `test_diagnostics_contract`, `test_lizard_sighted`,
`test_skin_values` (typed colors and textures, its allow rows in `tests/run.lua`, each naming a cause),
`test_skin_switch` (every surface `tests/skin_surfaces.lua` declares changes on a skin switch) and
`test_toc_paths` (kit revision 68, toc-file-§5: every `core/`, `modules/` or `settings/` path a TOC comment names exists).
Every new `tests/test_*.lua` is added to the `suites` list in `tests/run.lua`; the kit fails the run
in both directions.

`tests/wow_mock.lua` models the client's secure handlers: a header's `_onclick` and `RunAttribute`
snippets run in the header's own environment with protected calls allowed in combat; `WrapScript`
(raising if a hook came first), `SetFrameRef`, `Execute`, override bindings, `GetBindingAction`, the
cursor, and `__pressKey(key)`, which routes a key through a snippet's binding, then an override
binding. For the icon browser (the library's since LibKa0s v1.86.0) it adds the macro icon lists (`GetMacroIcons`, `GetMacroItemIcons`)
and the AceGUI Icon and Label widgets' image texture with `SetVertexColor`, which records the tint it was given.
For pings and raid target markers (CA-M1-1) it adds `C_Ping` (`IsPingSystemEnabled`, answering
`m.pingEnabled`, and `GetCooldownInfo`, whose `endTimeMs` is `m.pingCooldownEndMs` on `GetTime()*1000`'s
base) with the `enablePings` cvar on, `SLASH_PING1` and `SLASH_TARGET_MARKER1` (`"/ping"` and `"/tm"`; a
case sets either `nil` to drop the command), the world markers' `SLASH_WORLD_MARKER1`,
`SLASH_CLEAR_WORLD_MARKER1` and `ALL` (`"/wm"`, `"/cwm"`, `"All"`) and `IsRaidMarkerSystemEnabled`
(answering `m.worldMarkersEnabled`, true; R8-QC1), `CanBeRaidTarget` (`m.raidTargetable`), the player's marking
rights (`m.isLeader`, `m.isAssist`, `m.everyoneAssist`; `IsInRaid` reads the base's `__context.inRaid`),
`UnitExists` over the base's `__unitExists` (a `T.secret` answer is handed back as is, so a reader's secret
arm is reachable), and `m.sentLines(i)`, the lines of `m.sentMacros[i]` (the newest by default) split on
the newline. For auto-thank (CA-M4-1) it adds `C_UnitAuras` over `m.auras` and `m.auraCasters`
(`GetAuraDataByAuraInstanceID`, `GetAuraCasterGUID`, `GetUnitAuraInstanceIDs`), `m.addAura` and the
`UNIT_AURA` payload builders `m.auraUpdate` and `m.secretAuraUpdate`, `UnitGUID` over `m.unitGUIDs`,
`GetPlayerInfoByGUID` over `m.players`, `C_PartyInfo.IsGUIDInGroup`, `C_FriendList.IsFriend` and
`IsGuildMember` over `m.groupGUIDs`, `m.friendGUIDs` and `m.guildGUIDs`, `SLASH_WHISPER1`, and every
frame's `SetAlpha`, `GetAlpha` and `IsMouseOver`. `test_autothank` is its suite; the Toast seam's stub is
pinned in `test_surface_parity`.

`tests/page_helpers.lua` (not a suite) drives an editor page through the kit's AceGUI recorder: show a page, redraw it, click a tab, find a widget by its label, fire its callback, accept the last popup, and spy on the reorder lists.

`tests/dial_pick.lua` (not a suite) clicks a slice on an open dial as a mouse pick does: it puts the cursor on the slice that holds a wedge and clicks its ring's catcher, first opening the ring that leads there when the wedge sits on one not shown.

`tests/prose_waivers.lua` waives, per file and per word, the British spellings in the frozen
`docs/brainstorm/` record; nothing written after the scaffold is waived.

Write tests first for pure logic. Extend `tests/wow_mock.lua` for a new client API, never
`tests/_kit/`.

**Made-up people in fixtures** (LibKa0s#87, AD-87-QC; preview-mode's sample-character convention). A
case that needs a character uses LibKa0s-Sim-1.0's shared sample set, `Sim.Sample(client)`: the player
is its first row, *Samplehunter-Samplerealm* on Retail and *Samplehunter Mockstride* where names are
regional (`test_identity` pins both against the library). Realms are `Samplerealm` and `Mockrealm`,
and `Mock Realm` or `Sample-Realm` where a case needs a realm with a space or a hyphen to normalize.
Never a real realm (Silvermoon, Area 52, Argent Dawn) or a real-looking character. Generic
placeholders (`Bob`, `Caster1`, the kit's `Testchar-Testrealm`) stay as they are. The addon itself
shows one made-up person, test mode's sample toast caster, and it is the library's: the first of
`Sim.SampleCrowd`'s seeded crowd (FB2-QC-01, LibKa0s#104); test mode's pad and dial placeholders are the
shipped callouts of the sets the client seeds (TS-5). `test_sample_names` holds the toast to the crowd and scans the shipped code for any
`Sample*`/`Mock*` name typed by hand.

### Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`, which `tests/run.lua` also asks for by default) fans
the suites out to N child runs, each with `--shard I/N`. Every shard loads every suite file, so what a
suite or `tests/run.lua` publishes at load time (the factories, `Kit.setSurfaceSource`, the kit
suites' consumer facts) is there in each one, but a shard runs only its own contiguous slice of the
`suites` list. `auto` picks N from the machine and its free memory, so the slice boundaries move
from one machine, and one load, to the next, and **every suite has to stand on its own**: it may not
lean on state an earlier suite left behind, and it must not leave state that breaks a later one.
The kit's only hook is `afterSuite`; there is no before-suite hook.

This suite gets that from the factories: every case builds its own instance with `T.newAddon`,
`T.bootAddon` or `T.enableAddon` (and the diagnostics contract's `reset` builds a fresh, enabled one
per case), so no case reads an addon an earlier suite stood up, and no helper was needed. A case that
changes something outside its instance (a global, a library table the mock shares) must put it
back itself. The single-suite shard sweep of 2026-12-17 (each of the 105 suites alone, both profiles) and
`--jobs` 2, 3, 4, 5, 7 and `auto` all ran green.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N`, where N is the
number of entries in the `suites` list in `tests/run.lua` and I the suite's place in it. The green
gate's `--jobs auto` lines are what catch a new order dependency; `--jobs 1` runs the list serially.

`lua tests/run.lua --list` prints the case inventory; it is committed as
[`test-cases.md`](test-cases.md), and its Total is the README's `[tests]` badge. Regenerate both in
the change that moves the count (testing-§5).

## The four suites, and which checkpoint each gates

The runner (`tests/_kit/run-automated-tests.sh`) passes the environment through, so
`KA0S_KIT_CLIENT=forever` picks the kit profile for its `tests` suite. The addon serves Retail and WoW
Forever, so the `tests` suite gates under **both** profiles (clients-§6). The harness boots every case
on Ka0s Default by name under both profiles, because most suites pin its pixels; a case that pins the
client's own default skin passes `clientSkin = true` (`tests/run.lua`). In the same way it boots every
case on Retail's game data (`NS.GameIds.UseClient("retail")` after the load), because most suites pin
Retail's built-in sets and lists; a case that pins the client's own (WoW Forever's lists, hidden kinds
and seeds, `defaults/GameIds_Clients.lua`) passes `clientData = true`, as `test_client_data` does.

| Suite | Command | Commit / run | Release (the tag) |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **gates** | gates |
| `tests` | `lua tests/run.lua`, then `KA0S_KIT_CLIENT=forever lua tests/run.lua` | **gates**, both profiles | gates, both profiles |
| `perf` | `lua tests/perf.lua`, then `KA0S_KIT_CLIENT=forever lua tests/perf.lua` (offline scenarios and the frame-budget checks, performance-§13, both profiles, the stepped surfaces rebuild and the Groups page's stepped lists among them; see [`performance.md`](performance.md)) | recorded, never fails a run or blocks a commit | gates |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (the sighted shadow) | recorded, never fails a run or blocks a commit | gates, with zero functions above CCN 15 and `blindFiles` 0; a lizard run that crashed or hit its bound is a complexity fail, never a pass (the crashed files are listed apart, `crashedFiles` 0 at release; automated-tests-§3) |

The release gate is evaluated by `/dev-copilot:bump-version` from the run's `manifest.json`
(automated-tests-§3): a bundle whose manifest shows all four suites at `pass`, no function above
CCN 15 and `blindFiles` 0 (Task 13 of the phase 5 plan records it). It never gates a commit. The record itself: [`automated-tests/README.md`](automated-tests/README.md).
For long batteries run through the bounded runner, `~/.claude/dev-copilot/bin/ka0s-bounded`.

Measure complexity through the sighted shadow (`tests/_kit/lizard_sighted.lua`), not plain
`lizard`: lizard reads Lua blind in places and can run past a function's end. Plain
`lizard -C 15 -w modules/Pad_Layout.lua` reports `PL.VisibleSections` at CCN 16 and 140 lines, while
the shadow, which the gate uses, gives 11 over its real lines (53 to 71).

## Offline renders of the shine overlay

The mock records what the shine paints but cannot show it, and a hand-drawn preview of the recipe
once hid that the game drew something else (2026-10-21). `tools/render-shine-preview.py` renders what
the code actually paints: it runs `tools/render-shine-preview.lua`, which boots the addon through this
harness (`tests/loader.lua`, `tests/wow_mock.lua`), applies each look to the stock dial (4, 8 and 12
slices) and the stock pad, and dumps every region; then it composites the dump as the client does.
The result is `docs/superpowers/specs/2026-10-21-shine-overlay/render-*.png`. It reproduced the owner's
first in-game screenshots of the old recipes look for look, so it is the check to run after any change
to `tools/gen-shine-textures.py`, `modules/Shine.lua` or the shine half of `modules/Dial_Slices.lua`,
before SHINE-1 and SHINE-2. It is not a suite and gates nothing (`DEPENDENCIES.md` has how to run it).

## The seed-validation tool's tests

`tools/seeds/test_seeds.py` tests `tools/seeds/seeds.py` offline, on tiny fixture tables and seed
files in a temporary folder: `python3 -m pytest -q tools/seeds`. It is not part of the Lua suite,
but it is part of the commit gate above (since 2026-11-25, SF-QC-01), and it is in the
seed-validation contract's `## Gate` ([`validate-seeds.md`](validate-seeds.md)).

## Test mode, previews and no simulator

Test mode has three flavors, and each one draws through the live render path. `/qc test` draws placeholder
buttons and wedges in four groups, plus the sample toast. Preview as draws the real engine's plans from
a made-up situation. The edit preview draws the group being edited. Each builder is deterministic and
session-only. The dial's test-mode marker is the library's TestStrip (TS-1). A click on a placeholder or
previewed button plays the sent flash, the After sending glow (TS-4) and the send sound; a previewed
callout that would send nothing only prints why (TS-2 of 2027-01-01). `test_preview`,
`test_edit_preview`, `test_surfaces`, `test_dial` and `test_autothank_testmode` cover them.

The 2026-12-13 batch's features in test mode and the previews come from the 2026-12-14 re-look
([`test-sim/2026-12-14/`](test-sim/2026-12-14/04_PLAN.md)):

- Test group 4 wears the Raid marks' untinted marker art, Clear mark's eraser, the four ping glyphs and the
  World markers' Clear all broom (R8-QC1: its eight faces are the Raid marks' art, so a face is worn once)
  before two seed-walk names (TS-1, `test_surfaces`).
- A placeholder or previewed click plays the callout cooldown's sweep: the slot's own cooldown, or the
  profile's *Callout cooldown* on a placeholder, square on a button and round on a wedge. The sweep comes from
  session-only stamps that never reach the live ones, and a click inside it prints one held line (TS-2,
  `test_cooldown`).
- Each previewed click of a callout with several wordings echoes a fresh pick, never the last, from a memory
  kept apart from the live picks (TS-3, `test_variants`).
- A folded pad keeps its fold and its TEST MODE or PREVIEW mark (TS-4, `test_pad_fold`).

The batch's press features have no scenario. The marks, the pings and the macro act on a real target, which
neither a preview nor a simulator may do, so a click echoes what they would do. The cooldown and the
wordings are insecure paint and echoes that a preview click already shows.

The release since `2.0.0-release` is in the modes too. The 2026-12-16 re-look
([`test-sim/2026-12-16/`](test-sim/2026-12-16/04_PLAN.md)) found that test mode and the previews already drew
all of it, and pinned what nothing asserted:

- Test group 4's slot 14 is the World markers' Clear all broom, and no marker art is worn twice (TS-1,
  `test_surfaces`).
- A fresh profile's previewed World markers buttons echo `would place the <marker> world marker ... where you
  click` and `would clear every world marker`. On a client with no world markers (what WoW Forever shows if
  probe WM-F1 finds none) both print `(nothing sent: World markers are not on this client.)` (TS-2,
  `test_world_markers`).
- The shipped wordings (R8-QC3) show their fresh pick in a preview: Solo's Thanks and In Group's Hello, never
  the same wording twice running (TS-3, `test_round8_sets`).
- Every shipped macro (R8-QC2: Raid's Pull in 10, and the library-only Leader tools, Loot and status and Focus
  and assist once placed) previews its line with the tokens mocked, then `would run your macro:` and its lines,
  and runs nothing (TS-4, `test_round8_sets`).
- Test mode and Preview as fade in a pad its visibility hid, and ending them hides it at once. The strip's TEST
  MODE or PREVIEW label stays opaque (TS-5, `test_fade`).

Every mode case runs flushed. Since the stepped rebuild (QC-PL-1) a rebuild is filed and drawn one surface a
frame, and `tests/run.lua` flushes each filed rebuild in the caller's frame, so a mode case pins what a mode
draws, not when. The one moment the timing is the bug is the edge into combat: a mode that combat ends must
draw the live surfaces in that frame, before lockdown, or the pad and dial keep the mode's disarmed plan for
the fight. The 2026-12-26 re-look ([`test-sim/2026-12-26/`](test-sim/2026-12-26/03_FIX_LIST.md)) pins that edge
with a `stepped` case: test mode and Preview as ended at the edge leave live, armed surfaces after one frame
(TS-1, `test_surface_steps`).

The round 8 presses have no scenario either. A world marker, a shipped macro and a wording each act or send
when pressed, and a simulator may do neither, so the preview's echo is what shows them.

The release since `2.2.0-release` is in the modes as far as a mode can show it. The 2026-12-31 re-look
([`test-sim/2026-12-31/`](test-sim/2026-12-31/04_PLAN.md)):

- The sample toast shows Toast scale, Play a sound and Reset toast position, and follows a new scale, a reset
  and a profile switch while it is up (TS-2, `test_settings_review`).
- Show callout tooltips rules the placeholders and the previewed buttons too (TS-3, `test_settings_review`).
- A situation no group on a pad is for previews an empty pad, marked PREVIEW (TS-4, `test_preview`).
- Not in a mode, on purpose: Toast duration, because the sample stays up until test mode ends so that it can be
  placed; Minimum buff duration and Thanks interval, because they turn away a real buff and draw nothing. SREV-1,
  SREV-4 and SREV-5 check them in game.
- A click on a placeholder, or on a previewed button that would send, plays the flash, the glow and, with
  Play a sound on send on, the picked sound on its channel; nothing is sent (TS-1, `test_preview`).

The 2027-01-01 re-look ([`test-sim/2027-01-01/`](test-sim/2027-01-01/03_FIX_LIST.md)) covers what the same release
added after that:

- The send sound is heard in test mode, under Preview as and in the edit preview, and a click the preview
  cooldown holds is silent (TS-1, `test_preview`).
- A click on a previewed callout that would send nothing prints why, with no flash, no glow and no sound, on the
  pad and the dial (TS-2, `test_preview`). The same case covers the edit preview, and a callout with several
  actions, whose click is felt while one of them would act
  ([`test-sim/2027-01-01-2/`](test-sim/2027-01-01-2/03_FIX_LIST.md)).
- Preview as lists WoW Forever's two new raids, Hyjal Summit and The Barrow Deeps, from the place list
  (`test_client_data`, FOREVER-29).
- Not in a mode, on purpose: the debug log's and the report's new lines draw nothing (`test_debug_trace`,
  DBG-1 to DBG-8).

Quick Comms ships **no simulator** (`LibKa0s-Sim-1.0` is not adopted). The decision is recorded as
Deferred in [`test-sim/2026-12-09/04_PLAN.md`](test-sim/2026-12-09/04_PLAN.md), D1. A simulator could
play the event-driven features that a static test mode cannot show: zoning into a key, a boss-pull
lockdown and its lift, a stranger's buff, and a role change. Preview as already draws each static
outcome of those (the lockdown chip, the padlocks, the Arena and battleground sets, Solo), and the
toast has its sample. The only thing a simulator would add is the edge itself, watched live. That is a
feature-sized change (a seam over `NS.Compat`, a *Sim mode* row, a launcher entry and a `sim` verb).
This addon's live risk is in combat, and a simulator refuses in combat. The combat-only states (the pad's
and the hub's stale hints, a toast held through combat) are covered by headless cases and smoke rows instead. The
full coverage matrix is in [`test-sim/2026-12-09/02_COVERAGE.md`](test-sim/2026-12-09/02_COVERAGE.md), and the
2026-12-13 batch's rows are in [`test-sim/2026-12-14/02_COVERAGE.md`](test-sim/2026-12-14/02_COVERAGE.md).

## In game

[`smoke-tests.md`](smoke-tests.md) — the checks the headless suite cannot make. They are the owner's
to run; an agent never marks one passed.
