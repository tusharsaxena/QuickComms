# Architecture — Ka0s Quick Comms

The hub: what this addon is, in ten mandated sections, each a summary with a link to its topic doc.
The design it is being built to is
[`superpowers/specs/2026-10-11-quickcomms-v1-design.md`](superpowers/specs/2026-10-11-quickcomms-v1-design.md),
as amended by
[`superpowers/specs/2026-10-17-callouts-owned-by-groups-design.md`](superpowers/specs/2026-10-17-callouts-owned-by-groups-design.md)
(each callout owned by one group, edited in a popup; built by
[`superpowers/plans/2026-10-17-callouts-owned-by-groups.md`](superpowers/plans/2026-10-17-callouts-owned-by-groups.md))
and by
[`superpowers/specs/2026-10-18-icon-browser-design.md`](superpowers/specs/2026-10-18-icon-browser-design.md)
(the icon browser, the game icons and the tinted glyphs; built by
[`superpowers/plans/2026-10-18-icon-browser.md`](superpowers/plans/2026-10-18-icon-browser.md))
and by
[`superpowers/specs/2026-10-18-builtins-as-groups-design.md`](superpowers/specs/2026-10-18-builtins-as-groups-design.md)
(the built-in sets seeded as ordinary groups, groups nested one level, the Preview tab as a table;
built by [`superpowers/plans/2026-10-18-builtins-as-groups.md`](superpowers/plans/2026-10-18-builtins-as-groups.md))
and by
[`superpowers/specs/2026-10-18-when-drawers-design.md`](superpowers/specs/2026-10-18-when-drawers-design.md)
(the When tab as drawers, Inherit when conditions, the icon browser's search; built by
[`superpowers/plans/2026-10-18-when-drawers.md`](superpowers/plans/2026-10-18-when-drawers.md)),
and the build order is
[`superpowers/plans/2026-10-11-quickcomms-phase-0-1.md`](superpowers/plans/2026-10-11-quickcomms-phase-0-1.md),
[`superpowers/plans/2026-10-13-quickcomms-phase-2.md`](superpowers/plans/2026-10-13-quickcomms-phase-2.md),
[`superpowers/plans/2026-10-13-quickcomms-phase-3.md`](superpowers/plans/2026-10-13-quickcomms-phase-3.md),
[`superpowers/plans/2026-10-13-quickcomms-phase-4.md`](superpowers/plans/2026-10-13-quickcomms-phase-4.md)
and [`superpowers/plans/2026-10-13-quickcomms-phase-5.md`](superpowers/plans/2026-10-13-quickcomms-phase-5.md);
this page describes what exists.

## Overview

A Retail and WoW Forever addon that puts context-aware group callouts on a Comms Pad and a Comms Dial and sends them
through secure buttons, so they work during chat lockdown in Mythic+ keys, boss pulls and PvP
matches ([`scope.md`](scope.md)). At the end of phase 5 the data layer feeds the secure send engine, the
Comms Pads and the Comms Dials, and the player edits groups (with their When, their callouts, each group owning its own, and an
optional parent group, one level deep), pads (with their Window, Header, Section titles, Buttons and Icons styling) and dials on the Groups, Comms Pad and Comms Dial
pages, and auto-thank on the Auto-thank page. The shipped built-in sets are seed data: each
profile is given them once as ordinary groups, a battleground's nodes as groups inside its set, and
Restore built-in groups brings back any the player deleted; "Preview as…" draws the surfaces in another
situation and "Why is this showing?" explains them. A dial opens on its
key in Relaxed mode: click a wedge to send. The key is WoW's own binding of the dial's `Bindings.xml`
entry (Open Comms Dial 1-4, the dial's place in the order), set in Options →
Keybindings → Ka0s Quick Comms or on the General page's Keybindings tab, account-wide unless the
player ticks Character Specific Keybindings; a Toggle Comms Pads binding, listed first, runs
`/qc toggle`'s handler.

Ace3 (AceAddon, AceDB, AceEvent, AceTimer, AceConsole, AceGUI, AceConfig, AceDBOptions),
LibSharedMedia, LibDataBroker, LibDBIcon
and LibCustomGlow-1.0 (the Icons tab's glows, resolved at call time by LibKa0s-Glow-1.0 and optional; versions and
licenses in `DEPENDENCIES.md`) are vendored under `libs/`, and so is the whole
LibKa0s v1.124.1 payload, of which eighteen majors are wired, one setup file each (`DEPENDENCIES.md`
lists the toolchain):

| Major | Setup file | Gives |
|---|---|---|
| Core | `core/CoreSetup.lua` | the `[QC]` printer, secret-safe stringifier, SafeRegister family, the window edge (`NS.ApplySkin`, for this owner), the close mark, the resize grip, and the class-color resolver (`NS.ResolveColor`) |
| Skin | `core/SkinSetup.lua` | the skin this addon wears ([Skins](#skins)): the owner `QuickComms` and its `qc.*` tokens, `NS.Skin` (the owner's facade), the apply and paint helpers, and the first-run skin picker |
| Media | `core/MediaSetup.lua` | the icon catalog and the monospace face, and `NS.MediaFetch` (a LibSharedMedia entry by name) |
| IconBrowser | `core/IconBrowserSetup.lua` | the icon browser (`NS.IconBrowserLib`, since v1.86.0, promoted out of this addon): `settings/IconBrowser.lua` holds the one browser through the major's lease (`IB.Lease`, IconBrowser minor 3, `B.Lease()`, RV124A-QC: built on the first ask, closed as Cancel when the settings window hides, `PROFILE_CHANGED` its `ProfileChanged`, `LIBRARY_CHANGED` its `Revalidate`), which the icon chooser rows share, and keeps `Settings.IconBrowser`'s surface as its adapter; `modules/Library.lua`'s glyph helpers (`IsGlyph`, `ValidIconColor`, `IconTint`, `IconColorFrom`) are the major's `IsGlyph`, `ValidColor`, `Tint` and `ColorFrom` |
| Env | `core/EnvSetup.lua` | the addon's own TOC metadata and version |
| Pool | `core/PoolSetup.lua` | the frame pool (one array pool per pad for its buttons; per dial, one for its ring containers and one per container for its wedges) |
| Glow | `core/GlowSetup.lua` | the stateless LibCustomGlow-1.0 driver (`NS.GlowLib`): `modules/Glow.lua` starts and stops the icon and button glows through it under its two keys |
| Widgets | `core/WidgetsSetup.lua` | the one file that leases the major: the drag strip (`NS.MakeDragHandle`) on each pad's growth edge, placed by the library's DragHandle place spec (WidgetsDragPlace, LibKa0s#120, PS-QC), every own window's title-bar marks (`NS.HeaderButtons`, `W.HeaderButtons` with this owner, and `NS.HEADER`, the strip's figures), the reorder lists on the editor pages (`NS.MakeReorderList`), the icon browser's Wowhead address window (`NS.MakeCopyWindow`, the library's `CopyWindow`), the Preview as window's dropdown (`NS.MakeDropdown`) and the callout popup's emote menu (`NS.OpenContextMenu`, `NS.CloseMenu`); `NS.HasWidget` asks whether one is there |
| Tooltip | `core/TooltipSetup.lua` | the one file that leases `LibKa0s-Tooltip-1.0` (AD-92-QC, LibKa0s#92): where every tooltip the addon places itself opens, `NS.Tip.Beside` for a body element and `NS.Tip.Attached` for a chrome element (the library's `T.PlaceOr`, Tooltip minor 2, RV124A-QC), `NS.Tip.ShowLines` for a titled tooltip of plain lines (`T.ShowLines`) and `NS.Tip.HideFor` for every leave (`T.HideFor`) ([Tooltip placement](#tooltip-placement)); no stub, since each seam degrades inline to a plain attach above the element (`tests/test_tooltips.lua` holds every other file off the major) |
| Bus | `core/Bus.lua` | the strict message catalog and the tracked receivers |
| Lifecycle | `core/LifecycleSetup.lua` | the stand-down latch |
| Perf | `core/PerfSetup.lua` | the performance harness |
| DebugLog | `core/DebugLogSetup.lua` | the debug console and the diagnostics report |
| Launcher | `core/LauncherSetup.lua` | the minimap button and broker plugin, one object |
| Toast | `core/ToastSetup.lua` | auto-thank's "buffed you" toast (`NS.NewToast`, #19): the stacked, draggable alert shell `modules/AutoThank_Toast.lua` draws in, at the library's HIGH strata, with a no-op stub (`NS.ToastStub`) when the library is absent |
| Schema | `settings/SchemaSetup.lua` | the write seam's runtime |
| Options | `settings/OptionsSetup.lua` | the settings panel, the When tab's drawers among its rows (`H.Drawer`, `OptionsDrawer.lua`, since v1.73.0), and the icon chooser row (`O.IconChooser`, OptionsIconChooser minor 1, IC-QC) on the Groups page and in the callout popup (`Ed.IconChooser`, on the browser's lease) |
| Slash | `settings/Slash.lua` | the `/qc` dispatcher |

`LibKa0s-Compat-1.0` is wired for its two secret guards only (`IsSecret`, `IsSafeKey`, assigned in
`core/Compat.lua` with a library-absent body); `LibKa0s-Sim-1.0` is read at call time for one thing, the sample
crowd (`Sim.SampleCrowd`) that names test mode's sample toast caster (`modules/AutoThank_Toast.lua`
`TH.SampleName`, FB2-QC-01, LibKa0s#104), and this addon runs no sim; `LibKa0s-Role-1.0` is wired in `core/Compat.lua` too (the role and the class's specializations, QFE-F4, each with a library-absent fallback); `LibKa0s-Item-1.0` is vendored and not wired; and of the Widgets major
`DragHandle`, `HeaderButtons`, `ReorderList`, `CopyWindow`, `Dropdown`, `ContextMenu` (the callout popup's emote menu) and
`CloseMenu` are used, every one through `core/WidgetsSetup.lua` (`tests/test_setup.lua` holds every other
file off the major). Each
setup file holds a descriptor and a degradation stub, and `tests/test_surface_parity.lua` holds every
stub to the live surface.

On screen: the settings panel, the editor pages, the minimap button, the Comms Pad and the Comms Dial (when its key opens it), all in the skin the profile picks ([Skins](#skins)), and once per profile the first-run skin picker.

## Module Map

Every file, its kind, its TOC position and what it does is in [`module-map.md`](module-map.md). In
short: `core/` holds the identity, fourteen of the setup files, the session state, the addon object and
its lifecycle, and the migration runner; `defaults/` the default values and the shipped built-in sets
(seed data); `modules/` the modules and the diagnostics sections; `settings/` the schema, the panel
pages and the slash table and its verb bodies. `locales/` holds the base locale, `enUS.lua` (the only
file that creates `NS.L`), and its topic files `enUS_Settings.lua`, which holds the strings only
`settings/` reads, and `enUS_AutoThank.lua`, which holds the strings only `modules/AutoThank*.lua` reads
(localization-§6). `Bindings.xml` sits at the root, beside the TOC, and is
not a TOC line: the client reads it there, and the standard allows it (layout-§1, toc-file-§4
(standard v2.80.0)).

The modules come in a few kinds. Pure ones (`Tokens`, `Channels`, `Emotes`, `Bake`, `Resolver`, `Pad_Layout`,
`Dial_Layout`, `SendEngine_Guard`) take inputs and return answers. Edges read the client or the
registry and announce a change: `Restrictions`, `Situation` and `Surfaces`, which plans every pad and
dial and owns the one rebuild request. `Library` is the one registry writer. `SendEngine` is the one
secure writer, and `Dial_Secure` holds the dial's restricted snippets as text and asks SendEngine for
every write. The render modules (`Pad_Render`, `Dial_Render`, `Dial_Slices`, `IconStyle`, `Glow`,
`Shine`) paint insecure visuals, the animation modules (`Anim_Pose`, `Anim_Ghost`, `Anim`) move them, and the frame modules (`Pad`, `Dial`, `PreviewWindow`) own the
frames and pools. `AutoThank` (#19) decides which buffs from other players to thank, purely, and listens
to the player's auras on a private unit-filter frame; `AutoThank_Toast` turns each candidate into a
paced toast whose Thank button is a SendEngine send button. `Preview` holds test mode and the two previews as session state, and the settings
files build the panel pages, the callout popup and the icon browser.

### Per-client features

The addon serves Retail and WoW Forever from one codebase (clients-§1; the roster's Clients value is
`Retail · Forever`; `## Interface: 120105, 16001`). Every difference is gated through
`LibKa0s-Compat-1.0`'s `IsForever()` / `ClientKey()` and per-client seed lists (clients-§5), never an interface number.
The headless suite runs under both kit profiles (clients-§6), and the kit's missing-globals suite checks
the tracked source against both clients' API sets.

| Feature | Retail | WoW Forever | Where |
|---|---|---|---|
| Comms Pads, Comms Dials, the secure send path, the throttle and the dropped-line note | yes | yes, the same path (the owner's ruling R4) | `modules/SendEngine.lua`, `modules/Pad.lua`, `modules/Dial.lua` |
| Settings panel, slash verbs, launcher, diagnostics, profiles | yes | yes | `settings/`, `core/LauncherSetup.lua` |
| The default skin | Ka0s Default | WoW Forever | `NS.DEFAULT_SKIN = Skin:DefaultSkin()`, `core/SkinSetup.lua` |
| A strata read handed back to the client | plain | a secret read takes a fallback: the ghost the dial's `HUD_POPUP`, a lifted confirm Blizzard's `DIALOG` | `Compat.FrameStrata`, `core/Compat.lua` |
| Content kinds offered (the When editor's Content row, Preview as...) | all nine | open world, dungeon, raid and battleground; Mythic+, delve, scenario, arena and housing are hidden. The classify step is the same, and a stored When that names a hidden kind still loads and matches (UI and seeds only, rulings R1, C3) | `HIDDEN_CONTENT`, `defaults/GameIds_Clients.lua`; `settings/Groups_When.lua`, `modules/Preview.lua` |
| The When editor's drawers | every row | no Difficulty, Key level or Arena drawer | `HIDDEN_ROWS`, `W.Rows()` |
| The callout text's token help | every token | no `{dungeon}` or `{key}`, both Mythic+ only (typed, they still bake) | `HIDDEN_TOKENS`, `Callouts.TokensFor` |
| Place lists (Preview as..., the Instance row) | the season's dungeons and raids, every journal instance, every arena | the 30 dungeons Forever's group finder lists (the classic ones, Scarlet Monastery and Scholomance among them, Forever's own nine, Demon Fall Canyon and Karazhan Crypts) and the 12 raids it lists (Molten Core, Onyxia's Lair, Blackwing Lair, Zul'Gurub, both Ahn'Qiraj, Naxxramas, Storm Cliffs, The Tainted Scar, The Crystal Vale, Nightmare Grove, Scarlet Enclave), by Forever's map ids: derived from its own GroupFinderActivity and Map tables (build 1.60.1.70862) joined on map id, so each list is exactly the group finder's maps of its instance type (the forever-ids design's D3-R and D5), and checked in game by `/qc probe ids`; Darkspear Islands, a battleground the group finder lists, gets no set (the battleground kind matches it); no arena list (Forever has no arena map, D4) | `BY_CLIENT`, `defaults/GameIds_Clients.lua` |
| Built-in sets seeded and restored | every set | no Arena set; of the battlegrounds Warsong Gulch, Arathi Basin and Alterac Valley, with Retail's ids and objective callouts, then the generic Battleground set. Darkspear Islands and Battle for Gilneas, which Forever's BattlemasterList adds, get no set of their own and match the generic one (D3) | `SKIP_BUILTINS`, `BATTLEGROUND_SETS`, `BuiltIns.Seeded()`, `modules/Library.lua` |
| The Dungeon set's When as seeded and restored | content Dungeon and Mythic+ | content Dungeon alone: no Mythic+ and no key level (the lead's call C7). A copy already stored keeps its When | `BUILTIN_WHEN`, `BuiltIns.WhenOf`, `seedGroup` in `modules/Library.lua` |
| The character key (the Character row, `{me}`, the chat-sender test) | `Name-Realm` | `First Surname`, no realm (names are unique per region) | `Compat.CharacterKey`, `core/Compat.lua` (LibKa0s Compat) |
| The Class row's list (the When editor's picker) | Retail's thirteen classes (`GameIds.CLASSES`) | Forever's nine, its own ChrClasses rows: no Death Knight, Monk, Demon Hunter or Evoker (owner ruling 2026-11-25, "split per client", SF-QC-01). A stored When that names one of the four still loads, matches and stays listed so it can be cleared: validation reads `GameIds.ALL_CLASSES` on both clients | `FOREVER_CLASSES`, `BY_CLIENT.<client>.CLASSES`, `defaults/GameIds_Clients.lua`; `classValues` in `settings/Groups_When.lua`; `Lib.ValidWhenValue` |
| The Specialization row's list | read from the client (`Role.SpecsForClass`), Retail's shipped `GameIds.SPECS` as the fallback | read from the client the same way, so Forever needs no seed (C2) | `LibKa0s-Role-1.0`, `settings/Groups_When.lua` |
| The role (the Role condition, `{role}`, `/qc why`) | the player's pick, then the group's assigned role, then the spec's | the pick, the assigned role, then the talent tree with the most points spent, then the spec's (C1) | `Role.Resolve` over `db.char.role`, `core/Compat.lua` `PlayerRole`; the Role row on General → Behavior |
| `/qc probe`, `/qc probe ids`, `/qc probe clear` | yes, records under `global.probes.retail` | yes, records under `global.probes.forever`, with the talent groups; `probe ids` is the in-game check of Forever's derived ids, read with no travel (QuickComms#21), its group finder line comparing the shipped ids with the activities Forever's own group finder lists (D5) | `settings/SlashVerbs.lua`, `Compat.ProbeInstance` / `TalentGroups` / `EmoteTokens` / `ProbeMapNames` / `ProbeDungeonFinder` / `ProbeBattlegrounds` / `ProbeGroupFinder` |
| Emote callouts (`emote`, a custom `/e`; `gameEmote`, the client's own emote) and the Emotes set | yes | yes, the same (the emote lists are byte-identical, C5) | `modules/Channels.lua`, `modules/Emotes.lua`, `defaults/BuiltIns_Emotes.lua` |
| Auto-thank's raid-buffs-only allowlist (#19, `thank.raidBuffsOnly`) | Arcane Intellect, Power Word: Fortitude and Mark of the Wild (1459, 21562, 1126) | every rank of the same three (Arcane Intellect 1459-1461, 10156, 10157; Power Word: Fortitude 1243-1245, 2791, 10937, 10938; Mark of the Wild 1126, 5232, 6756, 5234, 8907, 9884, 9885), from Forever's own spell tables, so the toggle shows on both clients (FRB); a client whose list were empty would hide it. The ids are unverified in game (THANK-7) | `THANK_RAID_BUFFS`, `defaults/GameIds_Clients.lua`; `settings/AutoThank.lua` |
| A callout's Ping (#17) and Raid marker (#18) actions, on the target | yes: `/ping [@target,exists] <n>` (Blizzard_PingUI's secure `/ping`) and `/tm [@target,exists] !<n>` | yes, the same: Forever ships Blizzard_PingUI and the same `/ping` and `/tm` handlers (build 1.60.1.70888); whether its servers deliver a ping is unverified (PING-3), and `/tm`'s name there is MARK-6. Each command is the client's localized one, and a client with no `C_Ping` drops the Ping action alone | `modules/Bake.lua` (`B.BakeActions`), `Compat.PingCommand` / `MarkerCommand`, `core/Compat.lua` |

## Settings Schema

One write seam, `NS.SchemaRuntime.Set` (LibKa0s-Schema), reached by the panel, the CLI, the launcher
and the host verbs alike; the rows are `settings/Schema.lua`'s `Settings.Schema` array: the composed
Master controls rows (`enabled`, `visibility`, `scale`, `alpha` and `locked`, defaults `true`,
`always`, 1, 1 and `false`; the session rows `state.debugConsole`, `state.testMode` and
`state.previewAs`; the minimap row), then the Behavior rows (`behavior.*`, spliced in by
`settings/SchemaRows.lua`, with the eight `skin.*` rows the Skin tab draws), then the member rows (`callout.*`, `group.*`, `pad.*`, `dial.*`,
`settings/SchemaMembers.lua`), each addressed through `Library.Member`. A callout's actions are its
Line (`callout.channel` and `callout.text`), `callout.emote` (the game emote it performs, after its line
if it has one), `callout.ping` (none, attack, warning, onmyway or assist) and `callout.marker` (none,
or 1 star to 8 skull). A write that would take away a callout's last action is refused (`noAction`,
`Library.KeepsAction`); a callout holds up to four, one per kind (#16). Auto-thank's rows are `thank.*`
(`settings/AutoThank.lua`, the Auto-thank page): `enabled`, `send` (emote, line or both), `text`, `mute`,
`raidBuffsOnly`, one `thank.content.<kind>` per content kind, and `position`, the toast's dragged spot,
which a page's Defaults keeps; every one's `onChange` re-runs `AutoThank.Rewire`. Every module reads a setting
through `NS.Setting(path)`, which answers the row's default before the database exists; the shared
reactions are `Settings.REACTIONS`, and `enabled` is `writeThrough` so `/qc enable|disable` still
lands on a load where the composers are hollow (options-ui-§1 route (a)).

The structural registry (membership and order of the callouts, groups, pads and dials, `nextId`, the
seeding records) has one writer, `modules/Library.lua`, with its schemaVersion steps in
`modules/Library_Migrate.lua`; each user callout sits in exactly one user group. The shipped sets are
seed data, given to each profile once as ordinary groups; schema step 20 (`Library.MigrateComboCallouts`)
gives a stored profile's unedited shipped callouts their new emote and the Dungeon and Raid sets their
Heal me callout, from frozen tables, never from the shipped data at run time. `Library.Prepare` is the load pass after the
migrations: it seeds, normalizes, drops dangling ids and keeps the ownership rule. The rows, every
default, the member rows' addressing, the migrations and the one list of named non-setting state
(each key's owner module and every writer) are in [`schema.md`](schema.md); the panel is in
[`settings-panel.md`](settings-panel.md).

## Message Bus

`core/Bus.lua` declares the catalog once, `NS.MSG`, as `Ka0s_QuickComms_<Event>` wire names with one
named sender each. With LibKa0s-Bus present the table is the strict `Catalog` copy, so a mistyped
key raises. Receivers take their own `NS.Bus:NewTarget()`; `NS.StandDown` / `NS.StandUp` take every
tracked registration down and replay it.

| `NS.MSG` key | Wire suffix | Sender | Payload | Consumers |
|---|---|---|---|---|
| `PROFILE_CHANGED` | `ProfileChanged` | `core/QuickComms.lua` `reloadProfile` (every AceDB profile event) | none | Surfaces (`Request`, after dropping the queued `surfaces` and `positions` entries; a held drag's stop stays); the editor pages (`settings/Editors.lua`, one deferred repaint); the icon browser (closes as Cancel); AutoThank (`AT.Rewire`: the unit-filter frame on or off for the new profile) |
| `SITUATION_CHANGED` | `SituationChanged` | `modules/Situation.lua`, only when the signature moves | snapshot, previous | Surfaces (`Request`); the editor pages (`settings/Editors.lua`, one deferred repaint); AutoThank (`AT.Rewire`: the unit-filter frame on or off for the content kind) |
| `RESTRICTION_CHANGED` | `RestrictionChanged` | `modules/Restrictions.lua`, when the set of blocking reasons (combat included) moves | reason, canSendChat | Situation (merges lockdown and combat into the snapshot in place); Surfaces (`RefreshLocks`: padlocks, the lockdown chip, the fade); Preview (ends test mode, Preview as and the edit preview at the combat edge); the Groups page (`settings/Groups.lua` `SyncEditPreview(true)`: the edit preview back once combat ends, while the page is on screen, with no start line); Pad (ends a drag at the combat edge); SendEngine (drains the combat-end queue); the thank toast host (`modules/AutoThank_Toast.lua`: holds the toasts into combat, releases them after it, then runs a dirty after-combat diff) |
| `LIBRARY_CHANGED` | `LibraryChanged` | `modules/Library.lua`, on every registry write, and `Library.Touch` for every member row the seam writes; inside `Library.Batch` (New group, OfferGroup, Restore built-in groups, a Parent group write and the surfaces it leaves, an icon with its color, the callout popup's Save, a page's Defaults) one per act, its kind the kinds touched joined by commas, with no id and no field | kind, id, field | Surfaces (`Request`); the editor pages (`settings/Editors.lua`, one deferred repaint); the icon browser (closes as Cancel when its opener's member is gone) |
| `ACTIVE_GROUPS_CHANGED` | `ActiveGroupsChanged` | `modules/Surfaces.lua` `ApplyAll`, when a pad's or a dial's ordered active groups change | surfaceId (a pad's or a dial's) | none (Surfaces rebuilds pads and dials itself) |
| `SURFACE_REBUILT` | `SurfaceRebuilt` | `modules/Surfaces.lua`: `true` when a rebuild is held for combat, `false` when it ran | surfaceId (a pad's or a dial's), stale | none |
| `SEND_RESULT` | `SendResult` | `modules/SendEngine.lua`: `guarded` at the press, then `sent` or `dropped` from the echo, so one press can yield two | calloutId, surfaceId, result | `modules/Pad.lua` (the flash, the sound); `modules/Dial.lua` (the wedges' flash) |
| `COMBAT_QUEUE_DRAINED` | `CombatQueueDrained` | `modules/SendEngine.lua` `Drain` | count | `modules/Surfaces.lua` (clears the stale hints) |
| `TEST_MODE_CHANGED` | `TestModeChanged` | `modules/Preview.lua` `SetTestMode`, `SetPreviewAs` and `SetEditPreview` | on (test mode, Preview as… or the edit preview) | `modules/Surfaces.lua` (`Request`, and opens dial 1); the editor pages (repaint); the thank toast host (`modules/AutoThank_Toast.lua` `ShowTest`/`HideTest`: test mode proper puts up one sample toast through the library's `Toast:Preview`, whether Auto-thank is on or off, its Thank button a plain placeholder that prints the test echo; off, Preview as or the edit preview take it down, FB-QC-02). The preview window is not a listener: Preview calls `PreviewWindow.Sync` directly beside every send, and at the silent stand-down |

## Slash Commands

`/qc`, alias `/quickcomms`. The reserved verbs (`help config skin enable disable lock unlock version list
get set reset resetall profile debug diagnostics perf`; `lock` and `unlock` are slash-commands-§8's,
the Lock frame row's path through the seam) and the feature verbs `check <id>`, which prints the
line a callout would send under the current situation and never sends, `test` (test mode), `toggle` (hide or show every Comms Pad, remembered per character in `db.char.padsHidden`, also the launcher's Show window entry), `show` (every Comms Pad back on this character, the ones closed with their X and `toggle`'s hide, AF-STRIP-QC), `preview` ("Preview as…": bare opens the preview window on where you are, or keeps the preview on; a name switches it, `off` ends it and `list` prints the menu) `why` ("Why is this showing?", for every built pad and dial) and `probe` (QFE-F5: records the place, the situation, the role, the talent groups and the client's emote tokens in `global.probes`, out of combat; `probe ids` records the client's map, dungeon finder and battleground names there with no travel, QuickComms#21; `probe clear` empties it). The full table, the live-while-disabled set
and the handlers are in [`slash-dispatch.md`](slash-dispatch.md). `enable` and `disable` call the
same handler as the Master controls row and the launcher entry.

**Chat or console** (the owner's ruling of 2026-11-08, LibKa0s#79, AD-79-QC). A **report**, a
multi-line read-out the player asks for to inspect or share, goes to the debug console through
LibKa0s's `D:Report` (`settings/SlashVerbs.lua` `V.Answer`): `why`, `check <id>`, `probe`, `probe ids`
and `preview list`, plus `diagnostics`, which was already the library's. A report is written whether
or not logging is on, under its own tag (`Why`, `Check`, `Probe`, `Preview`) and a `/qc <verb>` header,
a hidden console is shown, logging is left as it was, and chat gets exactly one pointer line,
`<verb>: N lines written to the debug console. Use Copy to share it.` Acknowledgments and one-line
answers, refusals and usage lines stay in chat and write nothing: `lock`, `unlock`, bare `preview`, a
preview name and `off`, `probe clear`, a gone id, the combat refusal and a one-line `check` verdict
(`<id> -> not sent here (<reason>)`); so do `help` and the reserved `list`. Without LibKa0s the
DebugLog stub prints a report's lines in chat with no pointer. No `DevTools_Dump` call exists.

## Event Subscriptions

Every game event is declared in `NS.FEATURE_EVENTS` and registered through `NS.SafeRegisterEvent`,
so `OnEnable` and the stand-up register exactly that list and the stand-down unregisters it. The list
holds the situation and restriction edges' rows (zone, key, group, spec and restriction events, and
the two combat edges, which `Restrictions` owns; `CHANNEL_UI_UPDATE` and `CHAT_MSG_CHANNEL_NOTICE`
refresh the snapshot's `general`, QF-04), and the send engine's thirteen `CHAT_MSG_*` rows (say, yell,
party and its leader, raid and its leader, raid warning, instance and its leader, channel, emote, text emote for a game emote, and whisper inform for auto-thank's whisper, whose sender is the recipient), whose
handler matches an echo to a press without reading the text. `CHAT_MSG_CHANNEL` fires for every
channel the player is in, so the handler drops a line whose channel index (the 8th payload field) is
readable and not 1 (`SendGuard.IsGeneralEcho`) before matching. The one registration outside
`NS.FEATURE_EVENTS` is `SendEngine`'s private `PLAYER_REGEN_ENABLED` target, which exists only while
a stand-down is held in combat and is released when it fires (slash-commands-§7).

Auto-thank's `UNIT_AURA` is not on `NS.addon`: `modules/AutoThank.lua` registers it on its own private
frame through `NS.SafeRegisterUnitEvent(frame, "UNIT_AURA", ..., "player")`, the unit-filter frame
events-frames-taint-§1 carves out, so the client filters the unit and no possibly secret unit is
compared. `AutoThank.Rewire` registers it only while `thank.enabled` is on, the addon is up and the
current content kind is ticked (the open world alone by default), on `SITUATION_CHANGED`,
`PROFILE_CHANGED`, a `thank.*` write and the stand-up; `NS.STAND_DOWN` unregisters it, since AceAddon's
`UnregisterAllEvents` never reaches that frame.

`Restrictions` also owns `ENCOUNTER_END`: it re-reads the client at the event and once more 1 s later
(`RefreshAfterLift`, one pending re-read that the stand-down cancels), because a chat lockdown can
clear after its own event. Situation's `CHALLENGE_MODE_COMPLETED` row forwards the same lift to
`Restrictions.RefreshAfterLift` rather than registering the event twice, since AceEvent keeps one
handler per event per object. Every feature handler in `Restrictions` and `Situation` returns at once
while the addon is stood down, so a dispatch that reaches one after the stand-down arms nothing
(`tests/test_disabled.lua` fires every registered event at its handler to prove it).

The combat edge also re-arms the `{coordinates}` buttons (QF-03): on `RESTRICTION_CHANGED` into combat
(Restrictions says combat while `InCombatLockdown()` is still false, at `PLAYER_REGEN_DISABLED`),
`SendEngine.RefreshRebakes` re-bakes every button whose meta carries `rebake` once, so a press in
combat sends the position at the pull rather than the last rebuild's.

AceDB's `OnProfileChanged`, `OnProfileCopied` and `OnProfileReset` callbacks are setup and stay up
while disabled. Events the client refuses are kept in `NS.rejectedEvents` and reported by the
`[Init]` summary and the diagnostics report.

## Taint Notes

Every secure rule lives in `modules/SendEngine.lua`, the only code that makes a `Secure*` frame,
calls `SetAttribute` or registers a state driver, and `tests/test_sendengine.lua` greps every other
shipped file to keep it so. Send buttons are armed with one baked macro, only out of combat: one line
per set action (the Line, an emote, a ping, a marker, in that order), joined with `"\n"` by Bake
alone, so a newline never comes from callout text (`B.CleanText` flattens it), and held to 255 bytes in
all (`B.MAX_MACRO`); a
rebuild asked for in combat waits in a keyed combat-end queue; the click and `PreClick` hooks are
insecure and cannot cancel a click, so the spam guard is soft. The Comms Dial is one secure header
per dial whose restricted snippets alone act in combat, with one secure catcher per ring and a
full-screen catcher on a key open. The settings panel, the callout popup and the icon browser are
refused or locked in combat. A ping and a raid marker are the client's own `/ping` and `/tm` lines in
that macro, run by Blizzard's code on the untainted click: no addon code calls `C_Ping.SendMacroPing`
or `SetRaidTarget`, and none reads `GetRaidTargetIndex` (`/tm !N` makes the read Blizzard's). The
`PreClick` hook also reads the press-time notes (no target, no marking rights, pings off or cooling
down) before the macro runs, in and out of combat; it reads plain Compat answers and writes no
attribute. Auto-thank's toast carries a secure child, its Thank button (`SE.NewThankButton`, left
click only, so the toast's right-click dismiss never runs it), so the toast is never shown, moved or
hidden in combat: every Show waits for the end of combat, and a toast on screen at the pull is held
back into the library's queue at the still-writable `PLAYER_REGEN_DISABLED` edge and released after it.
Test mode's sample toast (FB-QC-02) carries no secure child: its Thank button is a plain placeholder
(`frame.qcSample`), and a pool frame that hosted a real toast has its secure button disarmed and hidden
while it carries the sample, so a test mode ended after lockdown began still takes the sample down.
Its caster is the first person of the library's seeded sample crowd (`TH.SAMPLE_SEED`), named as a real
caster reads (the bare name on Retail, "First Surname" on WoW Forever), so every Ka0s addon's previews
show the same sample people (LibKa0s#104, FB2-QC-01); without the Sim major it reads "A stranger".
The full notes, frame by frame: [`taint.md`](taint.md).

Every strata and frame level the addon sets is named once, in `core/Constants.lua`
`NS.Constants.LAYERS`, whose header comment records the whole stack; `tests/test_layers.lua` pins it.

## Skins

Quick Comms wears a skin from `LibKa0s-Skin-1.0` (skinning-§1, chosen per profile under §2; the
rollout is Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, after LootHistory's lead). The
skin reaches the Comms Pads and Dials, the Preview as window, the callout popup and the icon browser,
the settings pages and the library's own windows.

- **The seam.** `core/SkinSetup.lua` registers the owner `"QuickComms"` (the folder name) at file load
  with its read and write seams, `NS.SkinChoice` and `NS.WriteSkinChoice` (both through
  `NS.SchemaRuntime`), and thirty-two owner tokens (`qc.veil`, `qc.hover`, `qc.hint`, `qc.mark`, ...): the colors
  this addon draws under Ka0s Default that no library token holds exactly, kept at their pixels and
  each but the two veils following its nearest library role token (rollout X1, X2, X12). The icon
  browser's three (`qc.selStrong`, `qc.markGray`, `qc.note`) left with it for the library's own
  `ib.*` tokens at the LibKa0s v1.86.0 promotion. It publishes
  `NS.Skin` (the owner's facade) and the call-site helpers `NS.SkinColor`, `NS.SkinEscape`,
  `NS.SkinMarkup`, `NS.SkinPaintAce` / `NS.SkinPaintAceTree` / `NS.SkinOnRelease`. The choice is the
  profile's `skin` block (`source`, `skin`, the Scope's `ignorePanel`, on for a new profile, and
  `ignoreFonts`, the overrides `font` and `texture`, the Font outline `outline`, and `pickerSeen`),
  eight skip-render rows drawn
  by the library's **Skin** tab on General, after Behavior and before Keybindings
  ([schema.md](schema.md), [settings-panel.md](settings-panel.md#general--skin)).
- **Repaint flow.** `NS.ApplySkinChoice` runs right after the migrations in `OnInitialize` and on
  every profile switch, copy and reset (`reloadProfile`), applying the stored pair with the stored
  exceptions, overrides and Font outline (`NS.ApplySkinOutline`, `Skin:SetOutline`); each Skin row's `onChange` applies only its own half, so a tab pick is one
  repaint. `Skin:SetChoice` repaints every frame recorded for this owner, then fires
  `OnLooksChanged`; the pads and dials listen there (`Pad_Render`'s `LooksGen`) and ask `Surfaces` for
  one rebuild, which waits for combat's end like every rebuild.
- **The HUD** (skinning-§6). Only faces and border styles follow the skin. Every pad and dial Font
  block carries *Use the skin's font* (`fontFromSkin`, the skin's `hud.font`) and every Border block
  *Use the skin's border* (`borderStyleFromSkin`, `bar.borderStyle`; on the Icons tab the skin's icon
  border, `icon.borderStyle` and `icon.borderSize`), default on (rollout X3); while one is on, its
  picker is grayed and shows the skin's value, and the stored pick waits for it to be turned off.
  While the Scope's **Ignore fonts** is on, a following Font block draws its stored pick all the same
  (LibKa0s v1.81.0, R-1): the library's `Resolve` answers it for `hud.font`, nil for a stored `"@skin"`
  (the standard face), so `Pad_Render.FontKey` holds no Ignore-fonts handling of its own. Each skin
  names its own HUD face (R-4). Since LibKa0s v1.85.0 every color, the shadow, the thickness, the
  button's texture and the shine follow too, each through its own companion (`NS.SkinFollow`,
  `Pad_Render.ShadowOf`), which reverses X4, D5 and D6 by the owner's ruling of 2026-11-01. A class color
  comes first and is untouched, a glyph's own color and a game icon keep theirs, and owner tokens
  (`core/SkinSetup.lua`) hold today's pixels under Ka0s Default, but for the pad button's fuller body,
  edge, texture and gloss and the lighter Strength the owner ruled on 2026-11-01. A block's border goes
  through `S.BarBorder`: a skin's None hands back the player's stored style and thickness, and a real
  style in a skin wins with `bar.borderSize`. A band is `bare` (R5-QC1, Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`): while its border follows the skin it never draws a skin's own style (under a skin's None the player's stored style and thickness still draw, its rows being live there; by default none), and a section band draws no fill (`qc.bandBg` clear everywhere), so the pad's header is its only band. That header is the library's title band (`S.TitleBar` on `inst.headBand`, one level over the root, the header over it), inside the window's edge and its inner rule, and at the bottom with the same gradient for up growth. It stands down for a stored background or a class color, which draw on the header's own tokens (`R.HEADER_TOKENS`: `title.bg`, `qc.headEdge`); a border the player sets draws on the header over the band. Before round 5, a band with no stored thickness took `qc.bandEdgeSize`,
  so it kept a hairline under a skin's None. The state veils are each skin's `cover.dim` color at their own alphas;
  stored sizes and flags are under **Font flags and HUD sizes** below. The HUD's own chrome (the padlock, the veils, the hover wash, the flashes, the LOCKDOWN and
  stale tags, the PREVIEW and TEST MODE marks, the page arrows) reads tokens once per look change
  (`Pad_Render.Chrome`), never per frame.
- **Every option default follows the skin** (LibKa0s v1.108.0, LibKa0s#97, the owner's R-2 of 2026-11-20,
  skinning-§9). Every pad and dial block already carried its companions in its own `extra` rows, each
  default on, so OptionsCompose minor 20's new defaults emit nothing twice and move no profile, and no
  one-time step is owed. The Shine swatches (tint and the two blooms) pass `colorFromSkin = false`:
  *Use the skin's shine* already draws the skin's tint, and they are read only while it is off. The pad's
  window table carries `skinBands` while its background follows and no class color is set
  (`Pad_Render.WindowLook`, SD-LK-97.16), so `NS.ApplySkin` draws the skin's window gradient (WoW Midnight,
  WoW Forever) and background art (WoW Default) inside the pad's own edge. The thank toast's line and
  note read `text.body` and `text.disabled`, and its Thank button and the Preview window's End preview
  are the owner's push button, `S.Button` with `btn.*` (SD-SK-QC.1, SD-SK-QC.2, owner U-28). A dial's
  slices and hub stay shape art, only their tint following (owner U-26), and the pad buttons keep the
  texture-plus-shine look (U-27). The skin-switch guard (`tests/skin_surfaces.lua`, kit revision 58)
  expects the texture family on the pad's window and a button's body, holds it on the dial's slices and
  hub, and installs a LibSharedMedia fake whose statusbar paths differ per name, so a body that stopped
  following its skin's bar texture is caught.
- **The one-time reset** (the owner's O2). Schema step 10 (`Library.MigrateFollowSkin`) turns every
  stored pad's and dial's companions on, once, on every stored profile; the picks and the colors are
  kept. Under Ka0s Default that is a visible change (rollout X5, D11): the skin's HUD face (Prototype since
  LibKa0s v1.82.0, Oxanium SemiBold before) in place of the picked faces (Friz Quadrata by default), a picked border art becomes the skin's `None` (the flat
  edge at the stored thickness), and a shown icon border the skin's Solid 1 px (2 px until LibKa0s v1.85.0's R3-FIX).
- **Font flags and HUD sizes** (LibKa0s v1.82.0, Ka0sAddonsCommonTasks D-07, D-09). Every font
  block's Font flags lead with From skin (`"@skin"`, the composer's `flagsFromSkin`), its default,
  which `Pad_Render.LabelFont` draws through `NS.Skin.FontFlags`, so the Skin tab's Font outline
  (`skin.outline`) decides; a picked flag wins. Schema step 11 (`Library.MigrateFontFlags`) moved
  every stored OUTLINE, the old default, to From skin once. A block that follows the skin's face
  draws at `NS.Skin.HudFontSize(stored)`, and the pad's cells grow with the drawn size.
- **The windows.** The Preview as window is the owner's `Shell`, its title and marks in the
  skin's top bar (D9).
- **The header strip** (AD-86-QC, LibKa0s#86, standalone-windows *Title-bar controls*, v2.113.0). Every
  title-bar mark the addon builds is `W.HeaderButtons`' (through `NS.HeaderButtons`, owner `QuickComms`,
  the launcher descriptor's `name`), right-aligned, extras · settings · close, placed on the band by
  `S.Header` from the strip's `right` list:
  - **The Preview as window:** settings · close. The close is built through `NS.MakeCloseButton` (the
    strip's `makeClose`) and ends the preview; the settings mark opens the settings through the
    launcher's registered opener. No `hideOnSettings`: the window is small, sits clear of the
    settings panel, and hiding it ends the preview (the edit preview runs with the panel open). Over
    the edit preview both marks lock with the rest of the window and show its locked tooltip.
  - **The callout popup's modal window** (`settings/ModalWindow.lua`): close alone, the template's X
    adopted (`closeButton`) or the fallback's built through the wrapper. No settings mark: it is a
    companion (`companion = true`, WidgetsHeader minor 2, LibKa0s v1.112.0; standalone-windows *A
    companion window carries no settings mark*, v2.119.0), a modal opened only from a settings row,
    bound to that row's callout, with the settings panel already beneath it, under its catcher.
  - **A Comms Pad's header row:** collapse · lock · settings · close (AF-HDR-QC; standalone-windows
    *Which marks a window owes*, v2.115.0: the pads are this addon's primary display, so their header
    carries close, settings and lock). The collapse toggle is a word mark ("-" / "+") in the Header
    tab's face, its tooltip Collapse / Expand (`__tip`, set by `PaintHeader`). The lock is the catalog's
    `lock` while the pads are locked and `unlock` while they are not, its tooltip Unlock the pads / Lock
    the pads, and its click the one lock seam (`SlashVerbs.ToggleLock`, as `/qc lock`, the Lock frame row
    and the launcher's Locked entry); `Pad.ApplyLock`, run on every `locked` change and rebuild,
    repaints it (`PadRender.PaintLock`, which swaps the mark's face with the strip's `btn:SetArt`, so `GetArt` answers
    what is drawn: WidgetsHeader minor 3, RV124A-QC). Settings opens this pad's page (`Pad.OpenSettings`). The close
    is built through Core's `MakeCloseButton` with the owner and hides this pad on this character,
    keeping its settings (`SlashVerbs.ClosePad`, the drag strip's X's twin); its one-line tooltip is
    Hide this pad: /qc show or Show window brings it back. The marks sit at the strip's 18 px slots, 6
    px apart and 6 px in (`NS.HEADER`); `HeaderMinWidth` keeps the run from the collapse toggle to the
    corner clear (`qcMarksW`). Their height is the slot's, or the row's where the row is shorter
    (`PadRender.FitCollapse`, from `sizeRoot`), so at Header height 14 no mark overhangs the row. The library fonts the word on a recorded skin paint (the body face);
    `buildCollapse` drops that record (`NS.SkinUntrack`), so a skin switch in combat, whose pad
    rebuild waits, leaves the word in the Header tab's face (`R.ApplyHeaderLook`) as the rest of the
    header. Its rest and hover colors still follow the skin.
  - **A Comms Pad's drag strip** carries all three marks, `?` · settings · close left to right
    (DragHandle minor 15, LibKa0s v1.107.0; standalone-windows *The drag strip's marks*, v2.115.0;
    AF-STRIP-QC). The settings mark opens this pad's own page with the pad picked (`Pad.OpenSettings`,
    `QC:EditPad`, settings/Pads.lua `PD.Edit`), its tooltip Open settings; the strip passes no `onRightClick`, so its right-click, on the band and
    on every mark, runs that same function (DragHandle minor 17, LibKa0s v1.111.0; standalone-windows *A
    right-click opens what the gear opens*, v2.118.0; SRC-QC-02). The close hides that pad on this character and keeps its settings
    (`SlashVerbs.ClosePad`, `db.char.padsClosed[profileKey][id]`: per profile, since pad ids repeat across
    profiles, and forgotten on a profile reset, copy or delete and on the pad's deletion), its tooltip Hide this pad and the three ways back:
    `/qc show`, the launcher's Show window (which reads off once every enabled pad is closed, and shows
    them all again on its next click) and Show this pad on the pad's General tab. The strip's own
    tooltip is the library's, above the strip; this addon never passed `tooltipPlace`. The library places the strip
    (the place spec, `place = { extent = root, grow = ... }`, WidgetsDragPlace minor 1, LibKa0s#120, PS-QC): on the
    edge the pad grows away from (above for down growth, below for up growth), `DRAG_HANDLE.GAP` out, at
    `max(root width, Measure())`, and flipped to the other side when it would leave the screen; the header row
    stays on the growth edge. There is no `onDrop` and no snap, so `savePoint`'s growth-edge point is still the
    save, and every move path the pad drives (the drag stop, the position reset, the layout pass in
    `Pad.ApplyLock`, the two queued combat-end paths) calls `handle:Place()` (`placeHandle`, `modules/Pad.lua`). The callout popup and the icon browser are built from Blizzard's
  `SettingsFrameTemplate` and wear the skin's window under every skin, Ka0s Default included: LibKa0s
  v1.81.0 retired the stock look (R-2, Ka0sAddonsCommonTasks D-06), so the WoW Default skin is the way
  to Blizzard's settings window ([Documented deviations](#documented-deviations)); the browser's
  scroller is the skin's `ScrollBar` (D3). They are windows, so **Ignore settings panel** leaves their
  chrome skinned (D-01). The settings pages, the debug console and its copy window, the perf panel,
  the drag strip, the reorder lists and the Wowhead copy window are painted by the library for this
  owner, the settings pages and the reorder lists (panel-scoped by default since v1.81.0) only while
  **Ignore settings panel** is off; the Profiles page's AceConfigDialog tree through
  `NS.SkinPaintAceTree`. The settings pages' colored lines are built from tokens at call time
  (`NS.SkinMarkup`, and `NS.SkinColor` / `NS.SkinEscape` with their `panel` flag for the table
  headings, the Reuse group gold and the When drawer's tooltip title), the locale keys carrying no
  markup; while **Ignore settings panel** is on they read Ka0s Default's values, so a stock page never
  carries the skin's colors (D-03).
- **The first-run skin picker** (the owner's O3). `NS.MaybeShowSkinPicker` shows the library's picker
  (`O.SkinPicker`) two seconds after `OnEnable` and after every profile event while the profile's
  `skin.pickerSeen` is false and the addon stands up; in combat it waits for `PLAYER_REGEN_ENABLED`.
  A pick only previews; **Apply** and the gear save it (the gear opens General on its Skin tab), and
  the close control and Escape put the stored skin back; every close the player makes sets
  `pickerSeen`. Its eye is `spec.preview` in test mode (R6-PV, LibKa0s OptionsSkinPicker 11): a
  picker that shows with the pads hidden (`/qc toggle`) and test mode off turns test mode on; the eye
  toggles it, lit while on; every close puts it back as the picker found it. Each enter and exit is
  `NS.Preview.SetTestMode`, the seam `/qc test`, the launcher and the panel use; the picker's own enter
  and restore are refused quietly in combat or stood down. `NS.HideSkinPicker` (the stand-down, and
  first on every profile event) takes it down without marking it seen, and cancels the one-time skin
  notice's combat retry, an AceTimer handle, so nothing wakes after a stand-down to write
  `db.global.skinNotice` (slash-commands-§7). A show, and `/qc skin`, raise
  the window, which is `DIALOG` at its inherited level, over a pad at `UIParent + LEVEL.HUD` (#14).
- **EllesmereUI** (skinning-§5). The provider is the library's (`SkinEUI.lua`); Quick Comms' own
  bridge (`core/EUIBridge.lua`, `settings/CalloutPopup_Skin.lua`) is retired (D1). With source `eui`
  and its gate holding, EllesmereUI's facade answers the tokens, the HUD's included; otherwise the
  addon wears its Ka0s skin and the Skin tab names the failing condition. Ka0s to EllesmereUI applies
  live; back asks for a reload. `/qc diagnostics` prints the gate (`NS.SkinDescribe`, [debug.md](debug.md)).
- **Not skinned** (skinning-§7): the Blizzard Settings window around the pages, the StaticPopup
  confirms, `GameTooltip`'s frame (the lines this addon writes take tokens, X8), the minimap button and
  its tooltip, `ColorPickerFrame`, the landing page's logo, the shine
  art, the glyph colors a callout or group stores (player data), the channels' chat-type colors (game
  meaning), and the chat
  output (the cyan `[QC]` tag and the lines slash-commands mandates, X7).
- **Degraded.** Without the library `NS.Skin` answers every primitive as a no-op and every token from
  `NS.SKIN_FALLBACK` (a host copy of Ka0s Default) and the owner tokens' defaults;
  `tests/test_skinsetup.lua` holds the copy to the live library. `test_skin_windows.lua` (with the
  color-literal gate over the window, HUD and settings files), `test_skin_hud.lua`,
  `test_skin_picker.lua` and `test_skin_tools.lua` pin the rest.

## Tooltip placement

Every tooltip this addon places itself goes through `core/TooltipSetup.lua` onto `LibKa0s-Tooltip-1.0`
(AD-92-QC, LibKa0s#92; WowAddonStandards standalone-windows, *Tooltip placement*). It is owned at
`ANCHOR_NONE`, filled, shown, then placed; none is on the cursor, none at a corner of its control. A
titled tooltip of plain lines goes through one seam, `NS.Tip.ShowLines(owner, title, lines, kind, group,
place, from)`, onto the library's `T.ShowLines` in this addon's skin (Tooltip minor 2, RV124A-QC): the pad
button, the section title, the header's Why and the wheel refusal, every dial tooltip and both of the
Preview as window's. Its title wraps (the library's `SetText(..., 1, true)`), so a very long group name
wraps rather than widening the tooltip. The callout popup's token tooltip keeps its own fill. Every leave
hides only the tooltip its element still owns (`NS.Tip.HideFor(owner)`, `T.HideFor`). With
the library absent, or a geometry read that is not a plain number, it is attached centered 2 pixels
above its element. `tests/test_tooltips.lua` pins each surface (the placer, the element and the group)
and holds every `SetOwner` in the source at `ANCHOR_NONE`, the out-of-scope file below excepted.

| Element | Kind | Where its tooltip opens |
|---|---|---|
| A Comms Pad button (`modules/Pad_Render.lua` `R.ShowTooltip`) | body | beside the whole pad and its drag strip while it shows (`inst.tipGroup`, carried as `qcTipGroup`), right then left, top level with the button |
| A pad's section title (`modules/Pad.lua` `newTitleHit`) | body | the same, top level with the title |
| A pad's header row: Why is this showing? and the combat refusal of a tab switch (`Pad.ShowWhy`, `Pad.Wheel`) | chrome | attached above the header row, below it only without room above |
| A Comms Dial wedge, page arrow or hub (`modules/Dial_Render.lua` `R.ShowTip`) | body | beside the whole drawn dial (`qcTipSpan`: at either side the widest of the disc, its widest label, half the widest ring title and half the widest page row, arrows included; widened by the Labels tab's Tooltip offset), right then left, or left first under Beside, prefer left; top level with the hovered element |
| The Preview as window's dropdown and End preview (`modules/PreviewWindow.lua`) | body | beside the window, top level with the control (its content is controls, a body element) |
| The Preview as window's settings and close marks, locked over the edit preview | chrome | attached above the mark (unlocked, the library's `AttachTitleTip` shows them above too) |
| The callout popup's token glyph (`settings/CalloutPopup.lua` `showTokenHelp`) | body | beside the popup window (`Pop.frame`, named: its outermost ancestor is the full-screen catcher), top level with the glyph, clear of the fields being typed into |

The dial is a HUD display, so its group is the whole display and never the hovered wedge. Its span is a
frame-like box on the header's center (`newSpan`), so no frame is made or moved and nothing touches the
secure header's geometry; the per-frame `GetCursorPosition` read in `R.PointerUpdate` aims the pointer
and picks the hovered slice, and never moves a tooltip. The Labels tab's Tooltip side is Beside the
dial (`right`, the default) or Beside, prefer left (`left`); Above and Below are retired by migration
step 21, which also moves the old default offset 8 to 0 (`modules/Library_Migrate.lua`
`MigrateDialTipSide`). The span's width is measured at each rebuild (`modules/Dial.lua` `drawnWidths`:
the widest wedge label, ring title and page row across every loaded ring), so a title or a page row wider
than the labels widens it too.

**The Tooltip offset is a nudge (an inference, not a ruling).** A non-zero offset widens the span, so the
tooltip then sits the 2-pixel gap plus the offset from the drawn dial, and standalone-windows *Tooltip
placement* lists "a gap other than 2 px" as anti-pattern #119. The default is 0 and step 21 keeps only an
offset the player chose (8, the old default, becomes 0), so out of the box the dial complies. Keeping the
offset as a player's nudge follows the owner's wave C ruling for Multi Meters' `window.tooltip.anchor`
(2026-11-17, "the offset X/Y settings stay as a nudge"); the owner has not ruled on the Quick Comms dial's
offset itself, and the wave's execution record carries the question.

Placed by the library, not here: the drag strip's and every title mark's tooltip (`W.DragHandle`,
`W.HeaderButtons`, `AttachTitleTip`), the reorder handle, the Preview as window's open dropdown menu and
the callout popup's emote menu (`LibKa0s-Widgets-1.0`), the icon browser (`LibKa0s-IconBrowser-1.0`)
and the minimap button's tooltip (`LibKa0s-Launcher-1.0`'s `PlaceLauncher`; the broker plugin's
`OnTooltipShow` only fills it).

Left where they are, out of the rule's scope (standalone-windows, *What it does not bind*):

- **The settings pages in Blizzard's Settings canvas.** `settings/Groups_When.lua`'s When-drawer
  checkbox tooltips (`GameTooltip:SetOwner(w.frame, "ANCHOR_RIGHT")`, on the Groups page's When tab)
  and every row tooltip the options library draws (`H.AttachTooltip`, on every page and in the callout
  popup's rows) are options-ui's.
- **A broker display's bar** (Titan Panel and the like): the display places the launcher's tooltip.
- **Blizzard's own frames and the client's menus.** The addon writes no lines onto a unit or item
  tooltip and draws no menu through the client's menu system.

## Known Limitations

The addon serves Retail and WoW Forever (Interface 120105, 16001), one codebase and no Classic
flavor ([Per-client features](#per-client-features)). The spam guard is soft and an echo can be masked; a rebuild waits for combat, so a button keeps the
line it last held; General is sent only when the client confirms channel 1 is General, else Say; a
lockdown that clears late can keep its padlock until the next event; the dial is Relaxed only and its
key belongs to its place in the dial order; a few battleground and instance names are ours or
ambiguous; the 255-byte cap covers a callout's whole macro, so a Line beside other actions has less
room and is refused alone when it does not fit; a ping or a marker needs a target, a raid mark needs leader or assist, macros mark at
most three units in a short time, and a ping-only or marker-only press flashes with no confirmation;
the shipped In Group emotes are padlocked in arenas and battlegrounds (`pvpMatch`), so no arena or
battleground callout ships one, and an existing profile gains a shipped emote only on callouts left as
shipped; auto-thank's buff filter is a guess (a buff of a minute or more from another player outside
your group), its raid-buffs-only list holds three buffs, a buff gained and lost inside one fight is
never seen, and a pad placed over the toast covers it; and another Ka0s addon carrying a newer LibKa0s
runs its newer modules inside this one.
Each, with why: [`known-limitations.md`](known-limitations.md).

## Documentation map

Every `.md` under `docs/` appears in exactly one table below. Out of scope and named once each as
directories, never row by row: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/<run>/`,
`docs/perf-analysis/<run>/`, `docs/revendor/<date>-v<tag>/`, `docs/superpowers/` (the design spec and
the implementation plan) and `docs/investigations/`. This addon's own frozen stores, `docs/brainstorm/` and
`docs/seed-research/`, are registered once each, as a store, in the Tier 3 table; the documents under
them get no row each.

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon is for, what exists at this version, and what it deliberately does not do |
| `module-map.md` | Every non-vendored file, its responsibility, and the TOC load order |
| `schema.md` | The SavedVariables shape, every default, and the migration path |
| `settings-panel.md` | The `Page \| Covers` table and the page → tab → row tree |
| `data-flow.md` | How a setting and the stand-down flow today, and the design's callout pipeline |
| `common-tasks.md` | Recipes for the changes made most often here |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `perf-analysis/README.md` | Present | The performance harness is wired (`core/PerfSetup.lua`) |
| `slash-dispatch.md` | Present | `NS.COMMANDS` carries eight or more commands (24 as measured on 2026-11-21) |
| `profiles.md` | Present | The Profiles page ships in the options UI |
| `debug.md` | Present | The diagnostics dump ships in every addon (debug-logging-§14) |
| `midnight-quirks.md` | Present | Always, from standard v2.102.0: the vendored client-quirks catalog (client-quirks-§1); the addon's own section holds the ping and marker quirk and the auto-thank quirk |
| `forever-quirks.md` | Present | Clients value `Retail · Forever` (forever-quirks-§1): the vendored Forever quirks catalog; the addon's own section measures nothing on Forever alone and points at the two-client entries in `midnight-quirks.md` |
| `compat-layer.md` | Present | `core/Compat.lua` publishes three or more shims (the count and its grep are in the page) |
| `taint.md` | Present | The hub's Taint Notes passed ~60 lines (documentation-§3 spill) |
| `known-limitations.md` | Present | The hub's Known Limitations passed ~60 lines (documentation-§3 spill) |
| `message-bus.md` | Not applicable | 9 messages are defined, not more than ten; the table is in this page's Message Bus section |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate and the release gate |
| `smoke-tests.md` | The in-game smoke-test suite |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column (automated-tests-§4) |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `brainstorm/` | The pre-scaffold record, kept as history: the research notes, the brainstorm and its decisions D1–D12, the clickable UX mockup and the in-game go/no-go test with its harness and screenshots |
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:validate-seeds` runs: the game-id lists per client (`retail`, `forever`), re-validated against each client's own DB2 on wago.tools by `tools/seeds/seeds.py` (clients-§10) |
| `seed-research/` | The frozen seed-validation bundles, one per run and flavor (`<date>-<flavor>/`: the raw tables, `SOURCES.md`, `candidates.json`, `RULINGS.md`, `ANALYSIS.md`), registered once as a store; the documents under it get no row each |

## The open and close animations

Issue #13, the dial only (the owner's ruling, 2026-11-01; a pad has none). The dial is shown and hidden
by secure code, so the animations play on an insecure copy (`modules/Anim_Ghost.lua`) driven by a state
machine (`modules/Anim.lua`) from `OnShow` and `OnHide` hooks; the real frame's only change is its
alpha. A string takes its scale from its own Scale animation in Vertex mode, on a layer no pose scales,
never from `SetScale`, so text neither shimmers nor truncates. A style is data
(`modules/Anim_Pose.lua` `STYLES`), the approved mockup's motion on a flat pose, and the open and the
close each pick from the same 19 styles and None, by default Rotate and scale at 0.2 s each. Settings: `dials[id].anim`
([schema](schema.md)). Why it is safe: [taint](taint.md). Design and rulings:
`docs/superpowers/specs/2026-11-01-open-close-animations-design.md`.

## Documented deviations

The single home for a ratified deviation from the Ka0s WoW Addon Standard (documentation-§3). A
deviation not in this table is not ratified.

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `standalone-windows`, `library-stack-§8` | One wrapper, and every close control goes through it: the callout popup (`settings/ModalWindow.lua`, since 2026-10-18), and the icon browser built from the same template by LibKa0s-IconBrowser-1.0 (`IconBrowserWindow.lua`, since LibKa0s v1.86.0), close with the X of Blizzard's `SettingsFrameTemplate` (`ClosePanelButton`), not with `NS.MakeCloseButton`; its click is a Cancel. The wrapper stays in `core/CoreSetup.lua`, because the same section requires it, and the fallback window (a client without the template) still draws the shared mark through it, so `grep -rn 'MakeCloseButton(' --include='*.lua' \| grep -v '/libs/'` returns the wrapper's definition and calls to `NS.MakeCloseButton` (the fallback window in `settings/ModalWindow.lua` and `tests/test_setup.lua`), and nothing else | The popup is built from Blizzard's `SettingsFrameTemplate`, and that template brings its own close (painted in the skin's colors under every skin since LibKa0s v1.81.0 retired the stock look, R-2); the browser reuses the popup's chrome; decided by the owner | 2026-10-17 | The standard ruling on Blizzard-template windows, or the popup and the browser leaving the template |
| `standalone-windows` | The window edge: the callout popup's edge and frame, and the icon browser's (the same window, lifted into LibKa0s-IconBrowser-1.0's `IconBrowserWindow.lua` at v1.86.0), are BUILT from Blizzard's `SettingsFrameTemplate` (its NineSlice and `Bg`), not from the Ka0s window edge through `ApplySkin`. Every part is painted through the owner's facade (QC-02, DECISIONS X10), and since LibKa0s v1.81.0 retired the stock look (R-2; Ka0sAddonsCommonTasks D-06, superseding X10's "stock under Ka0s Default") it is the skin's window under every skin, Ka0s Default included, and under EllesmereUI: the template's art is faded under the skin's fill and edge. On a client without the template, the fallback window is the owner's `Shell`. Both wear Shell's title band (R5-WIN, smoke round 5), with the title and close on its middle and the page under it | Built from Blizzard's settings template, as the owner asked; the browser reuses the popup's chrome (icon browser spec); decided by the owner 2026-10-18, its look under Ka0s Default ruled by the owner's R-2 on 2026-10-30 | 2026-10-18 | The standard ruling on Blizzard-template or modal windows, or the popup and the browser leaving the template |
| `testing` (the vendored kit owns the AceDB fake) | `tests/run.lua` wraps the kit's AceDB fake once per load to add AceDB's `char` section (`db.char`, the SavedVariables root's `char["Tester - Realm"]`, filled from the `char` defaults), and `bootAddon` takes `opts.sv` to replay a saved root as a /reload would | The kit's fake (`tests/_kit/mock_record.lua`) models only `profile` and `global`, and the Comms Pads' hidden state is genuinely per-character (`db.char.padsHidden`); `tests/_kit/` is never edited here | 2026-10-21 | A kit revision whose AceDB fake models `char` (then drop the shim and re-vendor) |
| `library-stack-§7`, anti-pattern #47 | The restriction tracker (`modules/Restrictions.lua`: the event hints, the chat lockdown and combat folded into `Snapshot` (reason, canSendChat) and `InCombat`, announced on the reason set plus a combat flag) and its four readers (`core/Compat.lua` `InChatMessagingLockdown`, `RestrictionTypes`, `IsRestrictionStateActive`, `IsRestrictionActive`) are copied from DropWatcher, not taken from LibKa0s | [LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) rejected the tracker under bar 3 (a same-author copy under ten days old whose edges already diverged: the two copies' announce edges, answer sets and combat-edge ownership differ, this one signing the full reason set plus a combat flag against DropWatcher's four answers) and deferred the readers (guards, not readers: promotion removes no host line; the first to promote, as Compat minor 2). Recorded in the standard's `standards/standards/open-evolutions.md`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | 2026-10-22 (the LibKa0s v1.75.0 run) | From the record. The tracker: at least two of these hold: a third addon, not a copy, needs a restriction answer set; the two copies converge on one announce edge and one answer set; 12.2 ships with no change to `Enum.AddOnRestrictionType`, the event payload or the chat-blocking classification. The readers: a non-copy addon needs the absent and secret answers and the three readers reconcile |
| `frame-layering-§1` (the secure fixed point), `frame-layering-§4` (windows are toplevel) | The Comms Dial's secure header is `FULLSCREEN` (`LAYERS.STRATA.HUD_POPUP`, one strata over the pads, #14); the preview window, the callout popup and the icon browser share `FULLSCREEN` as bands of levels over the dial's (`LEVEL.DIAL` < `WINDOW` < `MODAL` < `MODAL_OVER`), so three roles are told apart by level and not by strata (frame-layering-§1), and the confirms are lifted to `FULLSCREEN_DIALOG`; the preview window is not toplevel and is never `Raise()`d; and the callout popup (`settings/ModalWindow.lua` `MW.Build`) and the icon browser (LibKa0s-IconBrowser-1.0's window, at the `MODAL_OVER` band this addon hands it in `spec.layers`) are clamped to the screen but not toplevel | The header's strata is protected in combat, so it is fixed first (`69719ca`, `0901b8c`). Issue #14 raised it from `DIALOG` to `FULLSCREEN`, and the tier over that one is `FULLSCREEN_DIALOG`, which must stay free for menus and pull-outs, so the windows over the dial are level bands in its strata, all the addon's own and explicit, not a race with another addon. A raise would lift the preview window over a modal's catcher in the same strata. A toplevel window is raised to the top of its strata on every mouse-down, so the click on the popup's Choose icon… would lift the popup over the browser's `MODAL_OVER` band as the browser opens; each modal's full-screen catcher already makes it the only clickable frame in `FULLSCREEN`, so a raise gains nothing (`36e6cd3`). The standard's own documented exception, recorded here as it requires | 2026-10-24 (item 030; `69719ca`, `0901b8c`, 2026-10-23); widened 2026-10-25 (`36e6cd3`, the modals clamped, audit QC-21; the dial screen catcher, named here by `772b5bf`, moved to a row of its own the same day); bands 2026-11-01 (#14) | The dial header ceasing to be secure, or the standard ruling a strata option for the library's tool windows (STRATA_MODEL LK-05); the modals leaving the catcher-and-band model, or the client no longer raising toplevel frames on click |
| `frame-layering-§1` T1 (a HUD is `MEDIUM`; a HUD never covers the Settings panel) | The Comms Pads are `DIALOG` (`LAYERS.STRATA.HUD`), their root at `UIParent + LEVEL.HUD` (1000), not `MEDIUM` at the client's level. A pad covers the settings window (`HIGH`), and where it overlaps them Blizzard's StaticPopups and the library's debug console, perf panel and sim panel (`DIALOG`) until a click raises a toplevel one. QuickComms' own confirms are lifted over it. The dial is `FULLSCREEN`, one strata over the pads, which is the tier §1 gives a HUD popup; the issue's proposed `FULLSCREEN_DIALOG` for the dial was not taken (spec `docs/superpowers/specs/2026-11-01-pad-dial-strata-design.md`) | The owner's issue [#14](https://github.com/tusharsaxena/QuickComms/issues/14): the Pad and the dial must open over other addons' windows, which mostly sit in `MEDIUM`, `HIGH` and `DIALOG`. A pad is a press-in-the-moment surface, so being buried costs more than covering a window | 2026-11-01 (owner's issue #14) | A strata setting on the pad (§1's player-chosen variant), or the owner finding a pad over a Blizzard confirm worse than a pad under a bag window |
| `frame-layering-§4` (no full-screen catcher behind a transient popup) | A Comms Dial opened from its key shows a hidden full-screen catcher (`SendEngine.NewDialScreen`, the dial's strata at `LAYERS.LEVEL.DIAL_SCREEN`, since #14) under the dial, so any click outside it closes it, in combat too; the catcher is the only thing the click reaches (a second press is needed for a world or action-bar click, `docs/known-limitations.md`) | The dial is a secure HUD popup, not a transient popup: in combat no insecure `GLOBAL_MOUSE_DOWN` listener can close it, and the catcher is a secure frame the header's restricted snippet shows and hides. The owner ruled the catcher allowed (2026-10-25; audit QC-30) | 2026-10-25 (owner; first named by `772b5bf` in the row above) | The standard ruling on full-screen catchers behind a secure HUD popup, or the client giving secure code another way to close on an outside click |
| `library-stack-§7` | `modules/IconStyle.lua` (the Icons tab's look: `Config`, `ApplyIcon`, `IconFrame`, `PaintBorder`, `PaintRing`) and the glow lifecycle in `modules/Glow.lua` (the signature gate, the proc burst, the triggers) stay in the addon, copied from DropWatcher; only the stateless driver is taken from LibKa0s (`LibKa0s-Glow-1.0`, `core/GlowSetup.lua`) | [LibKa0s#56](https://github.com/tusharsaxena/LibKa0s/issues/56) promoted only the stateless driver and rejected IconStyle (bars 1 and 2: every consumer means something different), the lifecycle and signature layer (bars 1 to 3: disagreeing no-op policies, and it writes LibCustomGlow's private state), the published `GLOW_STYLES` / `GLOW_KNOBS` defaults and catalogs (profile-owned, and the hosts disagree) and the LibSharedMedia `"Solid"` registration (frequency alone). Recorded in the standard's `standards/standards/open-evolutions.md`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | 2026-10-22 (the LibKa0s v1.75.0 run) | From the record. IconStyle: two hosts converge on one icon look with the same semantics. The lifecycle: two hosts share one change-detection key, or LibCustomGlow publishes a supported burst suppression. The defaults and catalogs: a fourth host copies the knob table, or the ranges drift apart. `"Solid"`: an addon registers `"Solid"` with a different texture |
| `options-ui-§17` (no `disabledIf` on a color row), anti-pattern #74 | Eleven color pairs gray out while their feature's own switch is off: the Shine tint and both bloom pairs on Buttons and Slices, Pointer color, Dot border color, Indicator background, and the font color inside the Slice labels and Group labels font blocks (`settings/SchemaMembers.lua`) | A color that cannot be seen while its feature is off reads as broken when it stays live; graying it on the feature's own switch is the owner's choice, and the proposal to permit exactly that is open upstream as [WowAddonStandards#13](https://github.com/tusharsaxena/WowAddonStandards/issues/13). Issue [#11](https://github.com/tusharsaxena/QuickComms/issues/11) (drop the gray-outs) is declined pending it. Decided by the owner | 2026-10-25 (audit QC-18) | WowAddonStandards#13 ruled: if it permits the gate, drop this row; if it refuses, take `disabledIf` off the color rows |

### Files over the 1500-line cap

The layout-§1 census of authored `.lua` files over the 1500-line cap. Vendored code (`libs/`,
`tests/_kit/`) is out of scope; the tools under `tools/` (the Python generators and the shine preview's
`render-shine-preview.lua`) are authored and under the cap, and
the repository has no generated data file.

Nothing is over the cap today. `tests/test_page_groups.lua` reached it exactly and was split along its
own section headings (`80a0fbb`, 2026-10-25): 1205 lines then, beside `tests/test_page_groups_nesting.lua`
at 418. `tests/test_dial.lua` was split the same way at 1471 lines (2026-10-31): 764 then, beside
`tests/test_dial_catcher.lua` at 288 and `tests/test_dial_look.lua` at 388, with their shared helpers in
`tests/dial_helpers.lua`. `locales/enUS.lua` reached 1474 lines and was split along localization-§6
(CA-M0-3, 2026-11-11): the strings only `settings/` reads moved into the topic file
`locales/enUS_Settings.lua`, so `enUS.lua` was 693 lines then, beside `enUS_Settings.lua` at 826, and
`tests/test_locale.lua` holds the union gates and the placement both ways; auto-thank added a third
topic file, `locales/enUS_AutoThank.lua`, the strings only `modules/AutoThank*.lua` reads. Today
`enUS.lua` is 744 lines, `enUS_Settings.lua` 905 and `enUS_AutoThank.lua` 27. Eleven files sit in the
1000-1500 band (`modules/Library.lua` 1458, `core/Compat.lua` 1022, `settings/SchemaMembers.lua` 1026,
`modules/Pad_Render.lua` 1013, `tests/test_callout_popup.lua` 1369, `tests/test_library.lua` 1271,
`tests/wow_mock.lua` 1214, `tests/test_page_groups.lua` 1260, `tests/test_autothank.lua` 1124,
`tests/test_pad.lua` 1069, `tests/test_skin_flip.lua` 1071; recounted 2026-12-02); `modules/Library.lua` is the nearest the cap, and the
automated-test record's watch list gives each its disposition.
