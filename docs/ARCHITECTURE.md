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
Restore built-in groups brings back any the player deleted. A library set (the Raid marks set, QC-23, the
World markers set, R8-QC1, and the Pings set, QC-24, each `placed = false`) goes on a fresh profile's pad and dial, on a new pad or dial and back
on every surface by Restore, as any set does (QC-23b, the owner's ruling of 2026-12-14), but a profile
prepared before it shipped gains it in the library only (schema steps 23 and 24). A library-only set (Leader
tools, Loot and status, Focus and assist, R8-QC2, and Social, R8-QC3, each `libraryOnly = true`) goes on no
pad or dial at all, a fresh profile's included, and reaches a stored profile's library by schema steps 25
and 26; "Preview as…" draws the surfaces in another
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
LibKa0s v1.152.0 payload, of which 22 majors are used: eighteen through a setup file each, and four
(the table's last rows) looked up where they are needed (`DEPENDENCIES.md` lists the toolchain):

| Major | Setup file | Gives |
|---|---|---|
| Core | `core/CoreSetup.lua` | the `[QC]` printer, secret-safe stringifier, SafeRegister family, the window edge (`NS.ApplySkin`, for this owner), the close mark, the resize grip, the class-color resolver (`NS.ResolveColor`), and the icon crop (`NS.ICON_CROP`, `NS.IsIconArt`, `NS.CropIcon`, `NS.SetIcon`, `NS.IconFloor`: LibKa0s CoreIcon's, skinning-§11, 0.08 a side for game icon art, with one-rung copies when the library is absent) |
| Skin | `core/SkinSetup.lua` | the skin this addon wears ([`skins.md`](skins.md)): the owner `QuickComms` and its `qc.*` tokens, `NS.Skin` (the owner's facade), the apply and paint helpers, and the first-run skin picker |
| Media | `core/MediaSetup.lua` | the icon catalog and the monospace face, and `NS.MediaFetch` (a LibSharedMedia entry by name) |
| IconBrowser | `core/IconBrowserSetup.lua` | the icon browser (`NS.IconBrowserLib`, since v1.86.0, promoted out of this addon): `settings/IconBrowser.lua` holds the one browser through the major's lease (`IB.Lease`, IconBrowser minor 3, `B.Lease()`, RV124A-QC: built on the first ask, closed as Cancel when the settings window hides, `PROFILE_CHANGED` its `ProfileChanged`, `LIBRARY_CHANGED` its `Revalidate`), which the icon chooser rows share, and keeps `Settings.IconBrowser`'s surface as its adapter; `modules/Library.lua`'s glyph helpers (`IsGlyph`, `ValidIconColor`, `IconTint`, `IconColorFrom`) are the major's `IsGlyph`, `ValidColor`, `Tint` and `ColorFrom` |
| Env | `core/EnvSetup.lua` | the addon's own TOC metadata and version |
| Pool | `core/PoolSetup.lua` | the frame pool (one array pool per pad for its buttons; per dial, one for its ring containers and one per container for its wedges) |
| Glow | `core/GlowSetup.lua` | the stateless LibCustomGlow-1.0 driver (`NS.GlowLib`): `modules/Glow.lua` starts and stops the icon and button glows through it under its two keys |
| Widgets | `core/WidgetsSetup.lua` | the one file that leases the major: the drag strip (`NS.MakeDragHandle`) on each pad's growth edge, placed by the library's DragHandle place spec (WidgetsDragPlace, LibKa0s#120, PS-QC), every own window's title-bar marks (`NS.HeaderButtons`, `W.HeaderButtons` with this owner, and `NS.HEADER`, the strip's figures), the pooled reorder lists on the editor pages (`NS.MakeReorderPool`, `NS.HasReorderPool`) and What it sends' row boxes (`NS.RowBox`, `NS.ReleaseRowBox`), the icon browser's Wowhead address window (`NS.MakeCopyWindow`, the library's `CopyWindow`), the Preview as window's dropdown (`NS.MakeDropdown`), the callout popup's emote menu (`NS.OpenContextMenu`, `NS.CloseMenu`) and the dial's amber test strip (`NS.MakeTestStrip`, the library's `TestStrip`, the marker of test mode and of each preview flavor); `NS.HasWidget` asks whether one is there; the fade (WidgetsFade, LibKa0s#98): `NS.RegisterFade` (the profile's `window` table, General → Window; Tool window scale too, LibKa0s#167), `NS.FadeShow` / `NS.FadeHide` / `NS.FadeShown` / `NS.Fader` / `NS.FadeIsFading` for the Preview as window, the pads (fade in only) and the callout popup (fade in only) ([`settings-panel.md`](settings-panel.md#general--window)) |
| Tooltip | `core/TooltipSetup.lua` | the one file that leases `LibKa0s-Tooltip-1.0` (AD-92-QC, LibKa0s#92): where every tooltip the addon places itself opens, `NS.Tip.Beside` for a body element and `NS.Tip.Attached` for a chrome element (the library's `T.PlaceOr`, Tooltip minor 2, RV124A-QC), `NS.Tip.ShowLines` for a titled tooltip of plain lines (`T.ShowLines`) and `NS.Tip.HideFor` for every leave (`T.HideFor`) ([`tooltip-placement.md`](tooltip-placement.md)); no stub, since each seam degrades inline to a plain attach above the element (`tests/test_tooltips.lua` holds every other file off the major) |
| Bus | `core/Bus.lua` | the strict message catalog and the tracked receivers |
| Lifecycle | `core/LifecycleSetup.lua` | the stand-down latch |
| Perf | `core/PerfSetup.lua` | the performance harness |
| DebugLog | `core/DebugLogSetup.lua` | the debug console and the diagnostics report |
| Launcher | `core/LauncherSetup.lua` | the minimap button and broker plugin, one object |
| Toast | `core/ToastSetup.lua` | auto-thank's "buffed you" toast (`NS.NewToast`, #19): the stacked, draggable alert shell `modules/AutoThank_Toast.lua` draws in, at the library's HIGH strata, with a no-op stub (`NS.ToastStub`) when the library is absent |
| Schema | `settings/SchemaSetup.lua` | the write seam's runtime |
| Options | `settings/OptionsSetup.lua` | the settings panel, the When tab's drawers among its rows (`H.Drawer`, `OptionsDrawer.lua`, since v1.73.0), and the icon chooser row (`O.IconChooser`, OptionsIconChooser minor 1, IC-QC) on the Groups page and in the callout popup (`Ed.IconChooser`, on the browser's lease) |
| Slash | `settings/Slash.lua` | the `/qc` dispatcher |
| Compat | none (`core/Compat.lua`) | the two secret guards, `IsSecret` and `IsSafeKey` |
| Role | none (`core/Compat.lua`) | the player's role and the class's specializations |
| Sim | none (`modules/AutoThank_Toast.lua`) | the sample crowd that names test mode's toast caster; this addon runs no sim |
| Stepper | none (`modules/Surfaces.lua`) | the stepped surfaces rebuild, one surface a frame |

`LibKa0s-Compat-1.0` is wired for its two secret guards only (`IsSecret`, `IsSafeKey`, assigned in
`core/Compat.lua` with a library-absent body); `LibKa0s-Sim-1.0` is read at call time for one thing, the sample
crowd (`Sim.SampleCrowd`) that names test mode's sample toast caster (`modules/AutoThank_Toast.lua`
`TH.SampleName`, FB2-QC-01, LibKa0s#104), and this addon runs no sim; `LibKa0s-Role-1.0` is wired in `core/Compat.lua` too (the role and the class's specializations, QFE-F4, each with a library-absent fallback); `LibKa0s-Stepper-1.0` is read at load in `modules/Surfaces.lua` with no setup file (the stepped surfaces rebuild, QC-PL-1: one surface a frame, the run taken in the caller's frame when the library is absent, and the whole rebuild built in the caller's frame on the edge into combat, before lockdown, test-sim 2026-12-26 TS-1; its counts in diagnostics through `S.RunStats`); `LibKa0s-Item-1.0` is vendored and not wired; and of the Widgets major
`DragHandle`, `HeaderButtons`, `ReorderPool`, `RowBox`, `ReleaseRowBox`, `CopyWindow`, `Dropdown`, `ContextMenu` (the callout popup's emote menu),
`CloseMenu`, `TestStrip` (the dial's test and preview marker) and the fade (`RegisterFade`, `FadeShow`,
`FadeHide`, `FadeShown`, `FadeIsFading`, `Fader`) are used, every one through `core/WidgetsSetup.lua` (`tests/test_setup.lua` holds every other
file off the major). The editor pages' reorder lists (the Callouts list, the Pad and Dial Groups
lists) are the pooled `ReorderPool` (LibKa0s#161, the owner's C6 in Ka0sAddonsCommonTasks
docs/2026-12-22-IR_FOLLOWUPS, WidgetsReorderPool 2): each pooled row holds the AceGUI row it drew
before (the icon Label, the edit and remove Icons, skinned and released through AceGUI's pool), so a
row looks as it did; the first build steps a screen at a time (`firstRows`, `stepRows`), each row
dragging as soon as it lands; and a list a body lets go waits on `Ed.free` for the next body.
`Ed.TableRows`' rows (What it sends) vary in height and sit between headings, and none drags: each is
boxed by the library's `W.RowBox` (WidgetsReorder 9). No list's `.dragging` is read
(`tests/test_editors.lua`). Each
setup file holds a descriptor and a degradation stub, and `tests/test_surface_parity.lua` holds every
stub to the live surface.

On screen: the settings panel, the editor pages, the minimap button, the Comms Pad and the Comms Dial (when its key opens it), all in the skin the profile picks ([`skins.md`](skins.md)), and once per profile the first-run skin picker.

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
`Dial_Layout`, `SendEngine_Guard`) take inputs and return answers; `Variants` (a callout's wordings, QC-1)
is pure apart from the session's last pick per callout, and `Cooldown` (the callout cooldown, QC-3) apart
from the session's send stamps and its sweep frames. Edges read the client or the
registry and announce a change: `Restrictions`, `Situation` and `Surfaces`, which plans every pad and
dial and owns the one rebuild request. `Library` is the one registry writer. `SendEngine` is the one
secure writer, and `Dial_Secure` holds the dial's restricted snippets as text and asks SendEngine for
every write. The render modules (`Pad_Render`, `Dial_Render`, `Dial_Slices`, `IconStyle`, `Glow`,
`Shine`) paint insecure visuals, the animation modules (`Anim_Pose`, `Anim_Ghost`, `Anim`) move them, and the frame modules (`Pad`, `Dial`, `PreviewWindow`) own the
frames and pools. `AutoThank` (#19) decides which buffs from other players to thank, purely, and listens
to the player's auras on a private unit-filter frame; `AutoThank_Toast` turns each candidate into a
paced toast whose Thank button is a SendEngine send button. `Preview` holds test mode and the two previews as session state, and the settings
files build the panel pages, the callout popup and the icon browser.

The per-client feature table (clients-§4), every difference between Retail and WoW Forever and where
it is gated, is in [`module-map.md` → Per-client features](module-map.md#per-client-features). In short:
one codebase serves both clients (`## Interface: 120107, 16001`, the roster's Clients value
`Retail · Forever`); every difference goes through `LibKa0s-Compat-1.0`'s `IsForever()` / `ClientKey()`
and per-client seed lists, never an interface number; and the suite runs under both kit profiles.

How the addon wears its skin is in [`skins.md`](skins.md), where its tooltips open in
[`tooltip-placement.md`](tooltip-placement.md), and the dial's open and close animations in
[`animations.md`](animations.md).

## Settings Schema

One write seam, `NS.SchemaRuntime.Set` (LibKa0s-Schema), reached by the panel, the CLI, the launcher
and the host verbs alike; the rows are `settings/Schema.lua`'s `Settings.Schema` array: the composed
Master controls rows (`enabled`, `visibility`, `scale`, `alpha` and `locked`, defaults `true`,
`always`, 1, 1 and `false`; the session rows `state.debugConsole`, `state.testMode` and
`state.previewAs`; the minimap row), then the Behavior rows (`behavior.*`, spliced in by
`settings/SchemaRows.lua`, with the eight `skin.*` rows the Skin tab draws), then the member rows (`callout.*`, `group.*`, `pad.*`, `dial.*`,
`settings/SchemaMembers.lua`), each addressed through `Library.Member`. A callout's actions are its
Line (`callout.channel` and `callout.text`), `callout.emote` (the game emote it performs, after its line
if it has one), `callout.ping` (none, attack, warning, onmyway or assist), `callout.marker` (none,
or 1 star to 8 skull, or 0 to clear), `callout.worldMarker` (R8-QC1: none, `/wm`'s 1 to 8, or 0 to clear
them all) and `callout.macro` (QC-8). A write that would take away a callout's last action is refused (`noAction`,
`Library.KeepsAction`); a callout holds one action per kind (#16). Auto-thank's rows are `thank.*`
(`settings/AutoThank.lua`, the Auto-thank page): `enabled`, `send` (emote, line or both), `text`, `mute`,
`raidBuffsOnly`, `minDuration`, `interval`, the toast's `duration`, `scale` and `sound`, one
`thank.content.<kind>` per content kind, and `position`, the toast's dragged spot,
which a page's Defaults keeps; every one's `onChange` re-runs `AutoThank.Rewire`. Every module reads a setting
through `NS.Setting(path)`, which answers the row's default before the database exists; the shared
reactions are `Settings.REACTIONS`, and `enabled` is `writeThrough` so `/qc enable|disable` still
lands on a load where the composers are hollow (options-ui-§1 route (a)).

The structural registry (membership and order of the callouts, groups, pads and dials, `nextId`, the
seeding records) has one writer, `modules/Library.lua`, with its seeding in `modules/Library_Seed.lua` and its
schemaVersion steps in `modules/Library_Migrate.lua`; each user callout sits in exactly one user group. The shipped sets are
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
| `PROFILE_CHANGED` | `ProfileChanged` | `core/QuickComms.lua` `reloadProfile` (every AceDB profile event) | none | Surfaces (`Request`, after dropping the queued `surfaces` and `positions` entries; a held drag's stop stays); the editor pages (`settings/Editors.lua`, one deferred repaint); the icon browser (closes as Cancel); AutoThank (`AT.Rewire`: the unit-filter frame on or off for the new profile); the Preview as window (`modules/PreviewWindow.lua`, re-placed at the new profile's spot while shown); the thank toast (`modules/AutoThank_Toast.lua` `TH.Refresh`: a toast on screen takes the new profile's scale and spot, after combat); the callout popup (`settings/CalloutPopup.lua`, drops its draft as Cancel) |
| `SITUATION_CHANGED` | `SituationChanged` | `modules/Situation.lua`, only when the signature moves | snapshot, previous | Surfaces (`Request`); the editor pages (`settings/Editors.lua`, one deferred repaint); AutoThank (`AT.Rewire`: the unit-filter frame on or off for the content kind); the callout popup (refreshes What it sends) |
| `RESTRICTION_CHANGED` | `RestrictionChanged` | `modules/Restrictions.lua`, when the set of blocking reasons (combat included) moves | reason, canSendChat | Situation (merges lockdown and combat into the snapshot in place); Surfaces (`RefreshLocks`: padlocks, the lockdown chip, the fade); Preview (ends test mode, Preview as and the edit preview at the combat edge); the Groups page (`settings/Groups.lua` `SyncEditPreview(true)`: the edit preview back once combat ends, while the page is on screen, with no start line); Pad (ends a drag at the combat edge); SendEngine (drains the combat-end queue); the thank toast host (`modules/AutoThank_Toast.lua`: holds the toasts into combat, releases them after it, then runs a dirty after-combat diff) |
| `LIBRARY_CHANGED` | `LibraryChanged` | `modules/Library.lua`, on every registry write, and `Library.Touch` for every member row the seam writes; inside `Library.Batch` (New group, OfferGroup, Restore built-in groups, a Parent group write and the surfaces it leaves, an icon with its color, the callout popup's Save, a page's Defaults) one per act, its kind the kinds touched joined by commas, with no id and no field | kind, id, field | Surfaces (`Request`); the editor pages (`settings/Editors.lua`, one deferred repaint); the icon browser (closes as Cancel when its opener's member is gone); the Preview as window (re-fills its dropdown while the edit preview is on, QF-07); the callout popup (drops its draft as Cancel when its callout or group is gone) |
| `ACTIVE_GROUPS_CHANGED` | `ActiveGroupsChanged` | `modules/Surfaces.lua` (`ApplyAll`, or a stepped run's step), when a pad's or a dial's ordered active groups change | surfaceId (a pad's or a dial's) | none (Surfaces rebuilds pads and dials itself) |
| `SURFACE_REBUILT` | `SurfaceRebuilt` | `modules/Surfaces.lua`: `true` when a rebuild is held for combat, `false` when it ran (a stepped run sends it per pad as that pad is drawn) | surfaceId (a pad's or a dial's), stale | none |
| `SEND_RESULT` | `SendResult` | `modules/SendEngine.lua`: `guarded` at the press, then `sent` or `dropped` from the echo, so one press can yield two | calloutId, surfaceId, result | `modules/Pad.lua` (the flash, the sound); `modules/Dial.lua` (the wedges' flash, the sound) |
| `COMBAT_QUEUE_DRAINED` | `CombatQueueDrained` | `modules/SendEngine.lua` `Drain` | count | `modules/Surfaces.lua` (clears the stale hints, unless a stepped run is filed: then each pad's hint clears as it is drawn) |
| `TEST_MODE_CHANGED` | `TestModeChanged` | `modules/Preview.lua` `SetTestMode`, `SetPreviewAs` and `SetEditPreview` | on (test mode, Preview as… or the edit preview) | `modules/Surfaces.lua` (`Request`, and opens dial 1); the editor pages (repaint); the thank toast host (`modules/AutoThank_Toast.lua` `ShowTest`/`HideTest`: test mode proper puts up one sample toast through the library's `Toast:Preview`, whether Auto-thank is on or off, its Thank button a plain placeholder that prints the test echo; off, Preview as or the edit preview take it down, FB-QC-02); the callout popup (refreshes What it sends). The preview window is not a listener: Preview calls `PreviewWindow.Sync` directly beside every send, and at the silent stand-down |

## Slash Commands

`/qc`, alias `/quickcomms`. The reserved verbs (`help config skin enable disable lock unlock version list
get set reset resetall profile debug diagnostics perf`; `lock` and `unlock` are slash-commands-§8's,
the Lock frame row's path through the seam) and the feature verbs `check <id>`, which prints the
line a callout would send under the current situation and never sends, `test` (test mode), `toggle` (hide or show every Comms Pad, remembered per character in `db.char.padsHidden`, also the launcher's Show window entry), `show` (every Comms Pad back on this character, the ones closed with their X and `toggle`'s hide, AF-STRIP-QC), `preview` ("Preview as…": bare opens the preview window on where you are, or keeps the preview on; a name switches it, `off` ends it and `list` prints the menu) `why` ("Why is this showing?", for every built pad and dial) and `probe` (QFE-F5: records the place, the situation, the role, the talent groups and the client's emote tokens in `global.probe`, out of combat; `probe ids` records the client's map, dungeon finder and battleground names there with no travel, QuickComms#21; `probe clear` empties it). The full table, the live-while-disabled set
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
all (`B.MAX_MACRO`). The one exception is the Macro action (QC-8): the player's own macro lines, baked
last and raw into what the others leave of the 255 bytes, and stripped from any callout that comes
from outside the profile (`Library.ForImport`; Documented deviations, anti-pattern #20); a
rebuild asked for in combat waits in a keyed combat-end queue; the click and `PreClick` hooks are
insecure and cannot cancel a click, so the spam guard is soft. The Comms Dial is one secure header
per dial whose restricted snippets alone act in combat, with one secure catcher per ring and a
full-screen catcher on a key open. The settings panel, the callout popup and the icon browser are
refused or locked in combat. A ping and a raid marker are the client's own `/ping` and `/tm` lines in
that macro (a world marker its `/wm` or `/cwm`, R8-QC1), run by Blizzard's code on the untainted click: no addon code calls `C_Ping.SendMacroPing`
or `SetRaidTarget`, and none reads `GetRaidTargetIndex` (`/tm !N` makes the read Blizzard's). The
`PreClick` hook also reads the press-time notes (no target, no marking rights for a mark or a world
marker, pings off or cooling down) before the macro runs, in and out of combat; it reads plain Compat answers and writes no
attribute. Auto-thank's toast carries a secure child, its Thank button (`SE.NewThankButton`, left
click only, so the toast's right-click dismiss never runs it), so the toast is never shown, moved or
hidden in combat: every Show waits for the end of combat, and a toast on screen at the pull is held
back into the library's queue at the still-writable `PLAYER_REGEN_DISABLED` edge and released after it.
Test mode's sample toast (FB-QC-02) carries no secure child: its Thank button is a plain placeholder
(`frame.qcSample`), and a pool frame that hosted a real toast has its secure button disarmed and hidden
while it carries the sample, so a test mode ended after lockdown began still takes the sample down.
Its line leads with the TEST tag (`TH.TestTag`: the localized TEST in the `qc.preview` color the
pads' TEST MODE mark wears, preview-mode); a real toast that fires while test mode is on carries none.
Its caster is the first person of the library's seeded sample crowd (`TH.SAMPLE_SEED`), named as a real
caster reads (the bare name on Retail, "First Surname" on WoW Forever), so every Ka0s addon's previews
show the same sample people (LibKa0s#104, FB2-QC-01); without the Sim major it reads "A stranger".
The full notes, frame by frame: [`taint.md`](taint.md).

Every strata and frame level the addon sets is named once, in `core/Constants.lua`
`NS.Constants.LAYERS`, whose header comment records the whole stack; `tests/test_layers.lua` pins it.

## Known Limitations

The addon serves Retail and WoW Forever (Interface 120107, 16001), one codebase and no Classic
flavor ([`module-map.md` → Per-client features](module-map.md#per-client-features)). The spam guard is soft and an echo can be masked; a rebuild waits for combat, so a button keeps the
line it last held; General is sent only when the client confirms channel 1 is General, else Say; a
lockdown that clears late can keep its padlock until the next event; the dial is Relaxed only and its
key belongs to its place in the dial order; a few battleground and instance names are ours or
ambiguous; the 255-byte cap covers a callout's whole macro, so a Line beside other actions has less
room and is refused alone when it does not fit, and a Macro action (QC-8) gets only what every other
action leaves; a ping or a marker needs a target, a raid mark needs leader or assist, macros mark at
most three units in a short time, and a ping-only or marker-only press flashes with no confirmation;
the shipped In Group emotes are padlocked in arenas and battlegrounds (`pvpMatch`), so no arena or
battleground callout ships one, and an existing profile gains a shipped emote only on callouts left as
shipped; auto-thank's buff filter is a guess (a buff of `thank.minDuration`, a minute by default, or more from another player outside
your group), its raid-buffs-only list holds three buffs, a buff gained and lost inside one fight is
never seen, and a pad placed over the toast covers it; a callout with several wordings repeats the
wording armed at the pull until combat ends; the callout cooldown is only shown, not enforced, in combat
on a client whose restricted environment keeps no time; and another Ka0s addon carrying a newer LibKa0s
runs its newer modules inside this one.
Each, with why: [`known-limitations.md`](known-limitations.md).

## Documentation map

Every `.md` under `docs/` appears in exactly one table below. Out of scope and named once each as
directories, never row by row: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/<run>/`,
`docs/perf-analysis/<run>/`, `docs/revendor/<date>-v<tag>/`, `docs/settings-rework/<date>/` (the
`/dev-copilot:wow-settings-rework` bundles), `docs/test-sim/<date>/` (the `/dev-copilot:wow-test-sim-mode-data`
bundles), `docs/settings/<date>/` (the `/dev-copilot:wow-settings` review bundles),
`docs/debug-coverage/<date>/` (the `/dev-copilot:wow-debug-coverage` bundles),
`docs/pre-release-checklist/<date>/` (the pre-release check's record, frozen once a release tag
carries it), `docs/superpowers/` (the design spec and the implementation
plan) and `docs/investigations/`. This addon's own frozen stores, `docs/brainstorm/` and
`docs/seed-research/`, are registered once each, as a store, in the Tier 3 table; the documents under
them get no row each.

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `scope.md` | What the addon is for, what exists at this version, and what it deliberately does not do |
| `module-map.md` | Every non-vendored file, its responsibility, the TOC load order, and the per-client feature table (clients-§4) |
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
| `midnight-quirks.md` | Present | Clients value `Retail · Forever` includes Retail (client-quirks-§1): the vendored client-quirks catalog; the addon's own section holds the ping and marker quirk and the auto-thank quirk |
| `forever-quirks.md` | Present | Clients value `Retail · Forever` (forever-quirks-§1): the vendored Forever quirks catalog; the addon's own section measures nothing on Forever alone and points at the two-client entries in `midnight-quirks.md` |
| `compat-layer.md` | Present | `core/Compat.lua` publishes three or more shims (the count and its grep are in the page) |
| `taint.md` | Present | The hub's Taint Notes passed ~60 lines (documentation-§3 spill) |
| `known-limitations.md` | Present | The hub's Known Limitations passed ~60 lines (documentation-§3 spill) |
| `forever-probes.md` | Present | A WoW Forever probe is unanswered (forever-quirks-§1): WM-F1, whether Forever has world markers (R8-QC1, 2026-12-15), and MS-F1, whether it runs the macro sets' commands (R8-QC2, 2026-12-15). The four the code once assumed, PING-3, MARK-6, THANK-2 and THANK-7, each passed in game as a smoke check (owner, 2026-11-13) |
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
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:wow-validate-seeds` runs: the game-id lists per client (`retail`, `forever`), re-validated against each client's own DB2 on wago.tools by `tools/seeds/seeds.py` (clients-§10) |
| `seed-research/` | The frozen seed-validation bundles, one per run and flavor (`<date>-<flavor>/`: the raw tables, `SOURCES.md`, `candidates.json`, `RULINGS.md`, `ANALYSIS.md`), registered once as a store; the documents under it get no row each |
| `skins.md` | How the addon wears a `LibKa0s-Skin-1.0` skin: the seam and its owner tokens, what each surface takes from the skin, the first-run picker, EllesmereUI, and the degraded facade |
| `tooltip-placement.md` | Where every tooltip the addon places itself opens, through `core/TooltipSetup.lua` onto `LibKa0s-Tooltip-1.0`, and what the rule does not bind |
| `animations.md` | The dial's open and close animations (#13): the insecure ghost, the state machine and the styles |
| `curseforge.json` | The CurseForge-only project settings (categories, flags, relations, logo hash) that `/dev-copilot:wow-update-curseforge-project` manages; absent keys are unmanaged |

## Documented deviations

The single home for a ratified deviation from the Ka0s WoW Addon Standard (documentation-§3). A
deviation not in this table is not ratified.

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `anti-patterns` #20 (user-supplied Lua execution) | A callout's Macro action (QC-8, `callout.macro`) is macro text the player types, or a macro constant the addon ships in a built-in set (R8-QC2: Leader tools, Loot and status, Focus and assist, the Raid set's Pull in 10; seeded as the player's own copy, then editable), baked raw into the send button's secure `type=macro` `macrotext` and run by the client on the player's click, so its lines may include `/run` and `/script`, as the game's own macro window allows. No addon code compiles or runs it (no `loadstring`, no `RunScript`): the client's macro handler does. A callout that comes from outside the profile (a share or an import, #12) passes through `Library.ForImport`, which strips its macro, so a string someone else wrote never runs on this player's click | The owner ruled for "any macro text" (QuickComms#8, 2026-12-13 issue batch): a callout that also casts, uses or targets is the point of the action, and a `/run` filter would be a blocklist the game's own macros do not have. The risk the rule guards against, code from someone else, is closed by the import policy. The owner ratified this deviation and kept `/run` allowed on 2026-12-14, and on 2026-12-15 (owner feedback round 8, R8-QC2) ruled that the addon's own shipped macros may use `/run` too (Leader tools' Role check, Convert to raid and Everyone assist): they are fixed strings in `defaults/`, reviewed like code, never built from data | 2026-12-14 (QC-8); widened 2026-12-15 (R8-QC2) | The standard ruling on whether the player's own macro text counts as user-supplied Lua; a share or import path (#12) landing, which must call `Library.ForImport`; any other path that writes `callout.macro` from data the player did not type |
| `performance-§13` (≤5 ms a step of stepped work) | A stepped surfaces rebuild (`modules/Surfaces.lua`, QC-PL-1) draws one surface a step: one pad, or every dial together. A pad's or a dial's draw is one step even when it runs over 5 ms (about 12 ms offline for a 13-ring battleground dial), and `tests/perf.lua` holds those runs to `budget = 16` | A surface's draw is one secure act: its buttons' and wedges' attributes and its header's frame refs must change together, or a press between two frames would send from a half-drawn surface. The warm steps (`Pad.Warm`, `Dial.Warm`) take frame creation out of the draw, and the prints, warm steps and prunes are each under 5 ms. The 2026-12-20 run (PL-R-QuickComms) records it | 2026-12-20 (PL-R-QuickComms) | A dial draw over 16 ms offline or in a `/qc perf` capture; the library gaining a way to apply secure attributes over frames atomically |
| `standalone-windows`, `library-stack-§8` | One wrapper, and every close control goes through it: the callout popup (`settings/ModalWindow.lua`, since 2026-10-18), and the icon browser built from the same template by LibKa0s-IconBrowser-1.0 (`IconBrowserWindow.lua`, since LibKa0s v1.86.0), close with the X of Blizzard's `SettingsFrameTemplate` (`ClosePanelButton`), not with `NS.MakeCloseButton`; its click is a Cancel. The wrapper stays in `core/CoreSetup.lua`, because the same section requires it, and the fallback window (a client without the template) still draws the shared mark through it, so `grep -rn 'MakeCloseButton(' --include='*.lua' \| grep -v '/libs/'` returns the wrapper's definition and calls to `NS.MakeCloseButton` (the fallback window in `settings/ModalWindow.lua` and `tests/test_setup.lua`), and nothing else | The popup is built from Blizzard's `SettingsFrameTemplate`, and that template brings its own close (painted in the skin's colors under every skin since LibKa0s v1.81.0 retired the stock look, R-2); the browser reuses the popup's chrome; decided by the owner | 2026-10-17 | The standard ruling on Blizzard-template windows, or the popup and the browser leaving the template |
| `standalone-windows` | The window edge: the callout popup's edge and frame, and the icon browser's (the same window, lifted into LibKa0s-IconBrowser-1.0's `IconBrowserWindow.lua` at v1.86.0), are BUILT from Blizzard's `SettingsFrameTemplate` (its NineSlice and `Bg`), not from the Ka0s window edge through `ApplySkin`. Every part is painted through the owner's facade (QC-02, DECISIONS X10), and since LibKa0s v1.81.0 retired the stock look (R-2; Ka0sAddonsCommonTasks D-06, superseding X10's "stock under Ka0s Default") it is the skin's window under every skin, Ka0s Default included, and under EllesmereUI: the template's art is faded under the skin's fill and edge. On a client without the template, the fallback window is the owner's `Shell`. Both wear Shell's title band (R5-WIN, smoke round 5), with the title and close on its middle and the page under it | Built from Blizzard's settings template, as the owner asked; the browser reuses the popup's chrome (icon browser spec); decided by the owner 2026-10-18, its look under Ka0s Default ruled by the owner's R-2 on 2026-10-30 | 2026-10-18 | The standard ruling on Blizzard-template or modal windows, or the popup and the browser leaving the template |
| `testing` (the vendored kit owns the AceDB fake) | `tests/run.lua` wraps the kit's AceDB fake once per load to add AceDB's `char` section (`db.char`, the SavedVariables root's `char["Tester - Realm"]`, filled from the `char` defaults), and `bootAddon` takes `opts.sv` to replay a saved root as a /reload would | The kit's fake (`tests/_kit/mock_record.lua`) models only `profile` and `global`, and the Comms Pads' hidden state is genuinely per-character (`db.char.padsHidden`); `tests/_kit/` is never edited here | 2026-10-21 | A kit revision whose AceDB fake models `char` (then drop the shim and re-vendor) |
| `library-stack-§7`, anti-pattern #47 | The restriction tracker (`modules/Restrictions.lua`: the event hints, the chat lockdown and combat folded into `Snapshot` (reason, canSendChat) and `InCombat`, announced on the reason set plus a combat flag) and its four readers (`core/Compat.lua` `InChatMessagingLockdown`, `RestrictionTypes`, `IsRestrictionStateActive`, `IsRestrictionActive`) are copied from DropWatcher, not taken from LibKa0s | [LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) rejected the tracker under bar 3 (a same-author copy under ten days old whose edges already diverged: the two copies' announce edges, answer sets and combat-edge ownership differ, this one signing the full reason set plus a combat flag against DropWatcher's four answers) and deferred the readers (guards, not readers: promotion removes no host line; the first to promote, as Compat minor 2). Recorded in the standard's `standards/standards/open-evolutions.md`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | 2026-10-22 (the LibKa0s v1.75.0 run) | From the record. The tracker: at least two of these hold: a third addon, not a copy, needs a restriction answer set; the two copies converge on one announce edge and one answer set; 12.2 ships with no change to `Enum.AddOnRestrictionType`, the event payload or the chat-blocking classification. The readers: a non-copy addon needs the absent and secret answers and the three readers reconcile |
| `frame-layering-§1` (the secure fixed point), `frame-layering-§4` (windows are toplevel) | The Comms Dial's secure header is `FULLSCREEN` (`LAYERS.STRATA.HUD_POPUP`, one strata over the pads, #14); the preview window, the callout popup and the icon browser share `FULLSCREEN` as bands of levels over the dial's (`LEVEL.DIAL` < `WINDOW` < `MODAL` < `MODAL_OVER`), so three roles are told apart by level and not by strata (frame-layering-§1), and the confirms are lifted to `FULLSCREEN_DIALOG`; the preview window is not toplevel and is never `Raise()`d; and the callout popup (`settings/ModalWindow.lua` `MW.Build`) and the icon browser (LibKa0s-IconBrowser-1.0's window, at the `MODAL_OVER` band this addon hands it in `spec.layers`) are clamped to the screen but not toplevel | The header's strata is protected in combat, so it is fixed first (`69719ca`, `0901b8c`). Issue #14 raised it from `DIALOG` to `FULLSCREEN`, and the tier over that one is `FULLSCREEN_DIALOG`, which must stay free for menus and pull-outs, so the windows over the dial are level bands in its strata, all the addon's own and explicit, not a race with another addon. A raise would lift the preview window over a modal's catcher in the same strata. A toplevel window is raised to the top of its strata on every mouse-down, so the click on the popup's Choose icon… would lift the popup over the browser's `MODAL_OVER` band as the browser opens; each modal's full-screen catcher already makes it the only clickable frame in `FULLSCREEN`, so a raise gains nothing (`36e6cd3`). The standard's own documented exception, recorded here as it requires | 2026-10-24 (item 030; `69719ca`, `0901b8c`, 2026-10-23); widened 2026-10-25 (`36e6cd3`, the modals clamped, audit QC-21; the dial screen catcher, named here by `772b5bf`, moved to a row of its own the same day); bands 2026-11-01 (#14) | The dial header ceasing to be secure, or the standard ruling a strata option for the library's tool windows (STRATA_MODEL LK-05); the modals leaving the catcher-and-band model, or the client no longer raising toplevel frames on click |
| `frame-layering-§1` T1 (a HUD is `MEDIUM`; a HUD never covers the Settings panel) | The Comms Pads are `DIALOG` (`LAYERS.STRATA.HUD`), their root at `UIParent + LEVEL.HUD` (1000), not `MEDIUM` at the client's level. A pad covers the settings window (`HIGH`), and where it overlaps them Blizzard's StaticPopups and the library's debug console, perf panel and sim panel (`DIALOG`) until a click raises a toplevel one. QuickComms' own confirms are lifted over it. The dial is `FULLSCREEN`, one strata over the pads, which is the tier §1 gives a HUD popup; the issue's proposed `FULLSCREEN_DIALOG` for the dial was not taken (spec `docs/superpowers/specs/2026-11-01-pad-dial-strata-design.md`) | The owner's issue [#14](https://github.com/tusharsaxena/QuickComms/issues/14): the Pad and the dial must open over other addons' windows, which mostly sit in `MEDIUM`, `HIGH` and `DIALOG`. A pad is a press-in-the-moment surface, so being buried costs more than covering a window | 2026-11-01 (owner's issue #14) | A strata setting on the pad (§1's player-chosen variant), or the owner finding a pad over a Blizzard confirm worse than a pad under a bag window |
| `frame-layering-§4` (no full-screen catcher behind a transient popup) | A Comms Dial opened from its key shows a hidden full-screen catcher (`SendEngine.NewDialScreen`, the dial's strata at `LAYERS.LEVEL.DIAL_SCREEN`, since #14) under the dial, so any click outside it closes it, in combat too; the catcher is the only thing the click reaches (a second press is needed for a world or action-bar click, `docs/known-limitations.md`) | The dial is a secure HUD popup, not a transient popup: in combat no insecure `GLOBAL_MOUSE_DOWN` listener can close it, and the catcher is a secure frame the header's restricted snippet shows and hides. The owner ruled the catcher allowed (2026-10-25; audit QC-30) | 2026-10-25 (owner; first named by `772b5bf` in the row above) | The standard ruling on full-screen catchers behind a secure HUD popup, or the client giving secure code another way to close on an outside click |
| `library-stack-§7` | `modules/IconStyle.lua` (the Icons tab's look: `Config`, `ApplyIcon`, `IconFrame`, `PaintBorder`, `PaintRing`) and the glow lifecycle in `modules/Glow.lua` (the signature gate, the proc burst, the triggers) stay in the addon, copied from DropWatcher; only the stateless driver is taken from LibKa0s (`LibKa0s-Glow-1.0`, `core/GlowSetup.lua`) | [LibKa0s#56](https://github.com/tusharsaxena/LibKa0s/issues/56) promoted only the stateless driver and rejected IconStyle (bars 1 and 2: every consumer means something different), the lifecycle and signature layer (bars 1 to 3: disagreeing no-op policies, and it writes LibCustomGlow's private state), the published `GLOW_STYLES` / `GLOW_KNOBS` defaults and catalogs (profile-owned, and the hosts disagree) and the LibSharedMedia `"Solid"` registration (frequency alone). Recorded in the standard's `standards/standards/open-evolutions.md`, *Further `LibKa0s` modules*, *Recorded rejections, LibKa0s#46–#58* | 2026-10-22 (the LibKa0s v1.75.0 run) | From the record. IconStyle: two hosts converge on one icon look with the same semantics. The lifecycle: two hosts share one change-detection key, or LibCustomGlow publishes a supported burst suppression. The defaults and catalogs: a fourth host copies the knob table, or the ranges drift apart. `"Solid"`: an addon registers `"Solid"` with a different texture |
| `skinning-§11` (a Zoom setting over game icon art defaults to at least 0.08) | The Icons tab's Zoom (`defaults/Icons.lua` `zoom = 0`, `settings/SchemaIcons.lua`) defaults to 0 and its slider starts at 0, on the pad and on the dial | One Zoom crops every icon on the surface, LibKa0s glyphs and raid markers with the game icons. Glyphs and raid markers carry no baked-in edge, and a 0.08 default would clip them. A game icon is cropped at least 0.08 a side when it is drawn, whatever Zoom says (`modules/IconStyle.lua`, through `NS.IconFloor`), so the look the rule asks for holds. The owner's ruling C1 of 2026-12-22 (`docs/revendor/2026-12-22-v1.138.0/06_REVIEW_ADDENDUM.md`; audit QC-49) | 2026-12-22 (C1) | Zoom being split, so that a setting of its own reaches game icons only |
| `standalone-windows` (*Fading in and out*), `anti-patterns` #134 | Three things the addon shows do not fade through the library's fader in both directions. The Comms Dial opens and closes on its own animations (`modules/Anim.lua`, #13). The thank toast fades out on its own alpha ramp (`fade` in `modules/AutoThank_Toast.lua`) and does not fade in. The callout popup fades in through `NS.FadeShow` and closes at once (`settings/CalloutPopup.lua` `close`) | The dial is a secure frame that its key's restricted snippet shows and hides, in combat too, where no fader may touch it, and its open and close styles are settings of their own. The toast is a card of LibKa0s-Toast-1.0, whose own timer hides it, and that major does not route its cards through the fader, so the ramp ends when the library's timer does. A modal's Cancel is not delayed, as the library's own icon browser and skin picker close at once. The owner accepted all three (audit QC-48) | 2026-12-31 (QC-48) | LibKa0s-Toast gaining a fade, or the client letting insecure code fade a secure header |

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
topic file, `locales/enUS_AutoThank.lua`, the strings only `modules/AutoThank*.lua` reads. Three files
near the cap were split on 2026-12-31 (QC-47): `modules/Library.lua` (1494 lines) gave its seeding to
`modules/Library_Seed.lua` (340), `tests/test_page_groups.lua` (1444) its long-list cases to
`tests/test_page_groups_kept.lua` (190), and `tests/test_callout_popup.lua` (1380) its token and preview-line
cases to `tests/test_callout_popup_tokens.lua` (168). Today
`enUS.lua` is 898 lines, `enUS_Settings.lua` 1008 and `enUS_AutoThank.lua` 29. Seventeen files sit in the
1000-1500 band (`modules/Library.lua` 1178, `settings/Editors.lua` 1223, `settings/SchemaMembers.lua` 1130,
`modules/Surfaces.lua` 1114, `modules/Pad_Render.lua` 1067, `core/Compat.lua` 1050,
`locales/enUS_Settings.lua` 1008,
`settings/CalloutPopup.lua` 1013, `tests/test_page_groups.lua` 1281, `tests/test_callout_popup.lua` 1239,
`tests/test_library.lua` 1274, `tests/wow_mock.lua` 1239, `tests/test_autothank.lua` 1185,
`tests/test_pad.lua` 1076, `tests/test_skin_flip.lua` 1071, `tests/test_database.lua` 1029,
`tests/test_builtins.lua` 1024; recounted 2026-12-31); `tests/test_page_groups.lua` and
`tests/test_library.lua` are the nearest the cap, and the
automated-test record's watch list gives each its disposition.
