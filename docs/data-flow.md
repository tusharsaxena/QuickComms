# Data flow — Ka0s Quick Comms

## Today: a setting changes

```
panel checkbox ─┐
/qc set|enable ─┼─> NS.SchemaRuntime.Set(path, v) ─> store ─> [Set] line ─> row.onChange ─> announce
launcher entry ─┘                                                   │                    │
                                                    Settings.REACTIONS[path]       panel refresh
                                                    (enabled → the latch's `disabled` hold)
```

Every module reads a setting back through `NS.Setting(path)`.

## Today: enable and disable

`enabled = false` → `Lifecycle:Set("disabled", true)` → `NS.StandDown`: every `NS.FEATURE_EVENTS`
row unregistered, tracked bus registrations taken down, each module's `NS.STAND_DOWN` step run. The
stand-up re-registers and runs each `NS.STAND_UP` step from current settings. The perf harness's
suspend takes the same latch's `perf` hold.

## Today: a profile event

AceDB's switch, copy or reset → `reloadProfile` (`core/QuickComms.lua`): the first-run skin picker
taken down unseen (`NS.HideSkinPicker`), the migrations, `Library.Prepare()` (the default pad and dial
and the seeded sets once, a newly shipped set seeded, the registry repaired, a bad parent dropped,
`nextId` lifted), the incoming profile's skin (`NS.ApplySkinChoice`: every recorded frame repainted,
then `OnLooksChanged`), the callout tooltips switch re-read (`NS.PadRender.ReadCalloutTips`), a panel refresh, the latch re-read from the incoming profile's `enabled`, the
picker offered again while that profile has not closed it (`NS.MaybeShowSkinPicker`), then
`NS.MSG.PROFILE_CHANGED`.

## Today: the built-in sets are seeded

The shipped sets (`NS.BuiltIns`, `defaults/BuiltIns*.lua`) are seed data. A profile `Library.Prepare`
has never prepared (a new or a reset one) gets the default pad and dial, then every shipped set, in
shipped order, as ordinary user groups and callouts under fresh ids from `nextId`: each group's
callouts take their ids before it, and a battleground's nodes come after their set as groups inside
it (`parent`); `Library.Children` lists a group's children A–Z by name (then made order; each name lowercased once
per call before the sort, not inside the comparator), so a
set's nodes read alphabetically everywhere (2026-10-25). Each seeded member keeps its
shipped id as `origin`, and `profile.seededSets` records every set and
node given. The top-level sets go on the default pad and dial, apart from a library-only set
(`BuiltIns.LibraryOnly`, R8-QC2 and R8-QC3: Leader tools, Loot and status, Focus and assist, Social),
which goes on no pad or dial. From then on they are ordinary groups:
every edit, delete and duplicate is the player's, and nothing at draw time reads `NS.BuiltIns` for
them. A set a later version ships is seeded by the next `Prepare` at the end of every pad and dial
(a library set, `BuiltIns.Placed`: into the library only, unless that `Prepare` made the profile's first
pad and dial, QC-23b);
a deleted one is never seeded again by `Prepare`. A stored profile from before the seeding is
converted once by migration step 3 (`Library.SeedFromOverlay`, `docs/schema.md`).

Restore built-in groups (the Groups page's General tab) calls `Library.RestoreBuiltins`, one act in
`Library.Batch`: each shipped set and node is matched by origin against the profile's groups, and
each shipped callout by origin among the callouts of its seeded group; what is missing is seeded
again, fresh, and a set that came back
goes at the end of every pad and dial (a library-only set excepted). One `LIBRARY_CHANGED` rebuilds the surfaces and repaints the
pages, and the page prints one line with the counts.

## Today: a group inside another

A group's `parent` (the `group.parent` row) puts it inside a top-level group, one level deep
(`Library.ValidParent`). The write's `onChange` runs `Library.SettleParent` and `Library.Touch` in
one `Library.Batch`, taking the group off every pad and dial. A rebuild draws a parent where the
surface lists it: `Surfaces.BuildPlan` gives a pad a section for the parent's own callouts (when it
has any), then one section per child that the Resolver finds active, in `Library.Children`'s order;
`Surfaces.BuildDialPlan` gives a dial the parent's own callouts first, as one wedge, then a node
ring per active child, one slice each (no compass pinning since 2026-10-25). The parent's When and Enabled gate the whole family, and a child that inherits its When
conditions (`group.inheritWhen`, on unless stored `false`) is judged by the parent's When instead of
its own (`Resolver.WhenOf`). Deleting a parent (`Library.DeleteGroup`)
makes its children top-level groups, in its place on every pad and dial, in one act.

## Today: General joined or left

`CHANNEL_UI_UPDATE` or `CHAT_MSG_CHANNEL_NOTICE` (the notice also covers the automatic joins after login
and the zone's channel swap) → `Situation.Refresh` → `ReadInputs` reads `Compat.GeneralJoined()` into
the snapshot's `general`, a signature field → a join or leave sends `SITUATION_CHANGED` and the pads
rebuild, so a `general` callout bakes `/1 text` while the client names channel 1 as the zone General
channel (`C_ChatInfo.GetGeneralChannelLocalID()` answers 1) and `/s text` when it does not: General
left, moved off `/1`, a custom channel at `/1`, or no plain answer (QF-04, F-007). A notice for any other channel leaves the signature, so nothing rebuilds.

## Today: a restriction or combat edge

`ADDON_RESTRICTION_STATE_CHANGED` or a `PLAYER_REGEN` edge → `Restrictions` (it owns both
`PLAYER_REGEN` rows) → when the set of blocking reasons moves, `RESTRICTION_CHANGED (reason,
canSendChat)` → Situation refreshes the snapshot's `lockdown` and `inCombat` in place. The signature
does not move and no `SITUATION_CHANGED` is sent. `PLAYER_REGEN_ENABLED` also drains SendEngine's
combat-end queue directly, whether or not the restriction set moved. On the edge into combat, still
writable, SendEngine re-arms each `{coordinates}` button once with the position at the pull
(`RefreshRebakes`, QF-03).

## Today: `/qc check <id>`

```
/qc check ─> Library.Callout(id) ─> Situation.Current() ─> Bake.Bake(callout, snapshot, {soloFallback})
                                                                 │  tokens, channel, sanitize
                                                                 ▼
                                              line, channel, bytes, lock  ─> NS.Print   (never sends)
```

The verb bakes the line the pad would arm, and never sends it. A callout with several actions prints
`<id> -> N actions`, then one row per action (`line: /p Kick on me, 13 of 255 bytes`, the Line's
channel, lock and token notes under it, a skipped action's reason), then `macro: N of 255 bytes`
(`Bake.BakeActions`). A callout whose one action is a ping or a
marker or a world marker prints that action's line (`/ping [@target,exists] 1`, `/tm [@target,exists] !8`, `/wm 5`) and its bytes
(`Bake.BakeActions`), or why it does not bake here.

## Today: a callout is pressed

The button is a secure button armed with its baked macro: one line per set action, in the fixed order Line, emote, ping, marker, world marker, macro (`Bake.BakeActions`; a callout holds one of each kind, #16). A ping is the client's `/ping [@target,exists] <n>`, a marker its `/tm [@target,exists] !<n>`, and a world marker (R8-QC1) a bare `/wm <n>`, after which the player clicks the ground, or `/cwm <ALL>` to clear them all. The game runs the macro (the secure path; nothing in Lua sends, pings or marks). The `PreClick` hook first reads the press-time notes on the acting edge, in and out of combat (`SendEngine.PressNotes`: no target to ping or mark, a target that cannot be marked, no marking rights in a raid, pings off or on cooldown), before the macro runs so a press's own ping never reads as a cooldown; it reads plain Compat answers only, and the press prints each note once. A button whose text uses `{coordinates}` is re-baked first, in its insecure `PreClick` hook, out of combat only: the line with the position as it is now replaces the armed one when it differs, and the secure handler that runs next sends it (bake → press re-bake, QF-03); in combat it sends what it holds. Out of combat, the slot bakes the macro: the non-Line actions first, then the Line inside what is left of the 255 bytes (`B.MAX_MACRO`), so a Line that no longer fits is skipped alone (`tooLong`) and the rest still arms; the button arms when at least one action baked. The button's `OnClick` hook runs on the acting edge: `SendEngine` classifies the press against the last one (`guarded` inside `behavior.spamGuard`, reported at once), records one echo entry per open chat action of the press (the Line's chat type, an emote's `TEXT_EMOTE`), and dims every button for the window. A chat action under a live lock prints its *may not have been sent* note and awaits no echo. When every entry's `CHAT_MSG_*` arrives from the player within 1.5 s the press is `sent`, once; the first entry to expire makes it `dropped`, once, with one `[QC]` note that names the action. A press with no chat action (a ping-only or marker-only callout) has nothing to echo, so it reports `sent` at once (D16: the flash is not a confirmation that the ping or the mark landed). One press is one guard decision and one dim, however many actions it holds; a guarded press reports `guarded` at once and then its echo's result (`sent` or `dropped`, or for an action-only press `sent` at once). `SEND_RESULT` flashes the button, and on `sent` plays the send sound when Play a sound on send is on (`NS.PlaySendSound`).

A callout with several wordings (QC-1, #1) bakes one of them, picked at random by `Variants.Choose` in `Surfaces` (never the last pick when there are two or more). Its slot carries `rebake`, so out of combat the `PreClick` hook re-picks and re-arms that one button before each press; in combat the button keeps the wording it held at the pull until combat ends.

A callout with a cooldown (QC-3, #3; `Cooldown.For`: its own `cooldown`, else `behavior.calloutCooldown`) bakes it into the slot, and the arm writes it onto the button for the secure half (`qc-cd`, `qc-cdkey`, `qc-cddown`). A press inside the cooldown is refused before the macro runs: out of combat by the `PreClick` hook (the button's type cleared for that click, put back in `PostClick`), in combat by the cooldown header's restricted snippet when the client's restricted environment keeps time. The `OnClick` hook then does nothing for it: no guard decision, no dim, no echo, no `SEND_RESULT`. A press that sends stamps the callout and sets the sweep on every armed button and wedge that holds it. In combat on a client with no restricted clock the macro runs anyway, so the press counts as a send and restarts the sweep.

## Today: something changes that a pad draws

`SITUATION_CHANGED`, `LIBRARY_CHANGED`, `PROFILE_CHANGED`, `TEST_MODE_CHANGED` and the settings reactions all call `Surfaces.Request`. Out of combat it files a stepped rebuild (`Surfaces.Schedule`, LibKa0s-Stepper-1.0, QC-PL-1). The asking frame draws nothing. Each later frame takes one item off the run's queue: one pad, or every dial together. The step builds that surface's plan from the current snapshot and compares its print (`Surfaces.Print`) with the last one drawn. A library write (`library`) or a situation change keeps a surface whose print did not move; every other reason redraws them all. A surface's first draw is preceded by warm steps that make its frames hidden (`Pad.Warm`, `Dial.Warm`, at most 16 frames a step). Several requests during a run merge into it. `Surfaces.ApplyAll` is still the synchronous full rebuild, for the callers that need one at once. A rebuilt pad goes through `BuildPlan` → `Pad.Sync`; each button's paint (`PadRender.ApplyButtonLook`) ends with the Buttons tab's shine over the whole button (`NS.Shine.Apply`, from `ButtonLook`'s `shine`, `NS.Shine.Resolve`; None hides it). In combat it files one `surfaces` entry in the combat-end queue, shows the stale hint and sends `SURFACE_REBUILT (id, true)`. At combat end the queue drains and files a stepped run, so the `PLAYER_REGEN_ENABLED` frame draws nothing. Each pad's hint clears as that pad is drawn; `COMBAT_QUEUE_DRAINED` clears the hints only when no run is filed. A run that meets combat stops, and its remaining work is queued for the next combat end. `RESTRICTION_CHANGED` re-reads only the padlocks, the lockdown chip and the fade, which change in combat too.

## Today: test mode

The checkbox, `/qc test` and the launcher entry call `Preview.SetTestMode`. It is refused in combat and stood down, and `RESTRICTION_CHANGED` with the combat edge ends it. `TEST_MODE_CHANGED` makes `Surfaces` draw each pad from `TestPlan` and each dial from `TestDialPlan`: placeholder buttons and wedges, disarmed, that send nothing, in four groups of 4, 8, 12 and 16 (`Surfaces.TEST_COUNTS`; owner, 2026-10-21), each wearing a shipped callout's name and icon read from the seed table (`NS.BuiltIns`), from the sets this client seeds only (`BuiltIns.Seeded`, so WoW Forever's wear no Arena callout; TS-5). Nothing of it is written to the profile.

## Today: an editor writes a member

A widget on an editor page (or `/qc set group.name …`) writes a member row through the seam: `resolveRoot` finds the member (`Library.Member`) by the instance argument or the page's selection (a callout only by its id: `/qc set callout.text <id> …`), the row validates and stores the field, and its `onChange` calls `Library.Touch`, which sends `LIBRARY_CHANGED`. `Surfaces.Request` rebuilds the pads (in combat: queued, with the stale hint). A name, Enabled, When, Parent group, Inherit when conditions, or an Icons tab's Glow or Glow style write (`Editors.STRUCTURAL`), or a membership change, repaints every editor page once on the next frame; any other field write refreshes the widgets and the live lines in place. Creating, deleting, duplicating, reordering and restoring are Library's own operations and end the same way. An act of several writes (New group, Restore built-in groups, a Parent group write with the surfaces it leaves, a page's Defaults) runs inside `Library.Batch`, which sends one `LIBRARY_CHANGED` for the whole act, so the pads rebuild once.

## Today: the callout popup saves

A user group's callouts belong to it, and are edited in the callout popup (`settings/CalloutPopup.lua`), never on a page of their own. Add callout or a row's edit glyph opens it on a **draft**: a plain copy of the callout's fields (name, text and its further wordings, channel, emote, ping, marker, world marker, macro, cooldown and icon) and its icon's glyph color (blank for Add). The controls write the draft only; Preview bakes the draft (`Settings.Callouts.PreviewLines`) and the Text label's token tooltip reads its channel (`Settings.Callouts.TokenHelp`), so nothing reaches the profile or the pads while the player edits. Save checks the draft with the `callout.*` rows' validators, then writes one act in `Library.Batch`: for a listed callout, each field that differs from the copy taken at open goes through the seam by id (`SchemaRuntime.Set("callout.<field>", v, id)`; the icon before its color, which the color row checks against); for Add, `Library.CreateCalloutIn` creates the callout and puts it at the end of the group. One `LIBRARY_CHANGED` follows, as for any act. Cancel, Escape, the close X, the settings window hiding, a profile change, the stand-down and a `LIBRARY_CHANGED` that removes the callout or its group drop the draft and write nothing. Reuse's Add (`Library.AddToGroup`) and the remove glyph (`Library.RemoveFromGroup`, after the confirmation) are Library operations: the first adds an independent copy, the second deletes the callout it takes out.

## Today: an icon is chosen

Choose icon… (`Ed.IconChooser`, the library's `O.IconChooser` row since LibKa0s v1.124.0's IC-QC, in the callout popup or on a user group's General tab) opens the icon browser (`settings/IconBrowser.lua`, the adapter over LibKa0s-IconBrowser-1.0 since v1.86.0, on the major's shared lease since RV124A-QC) on the stored icon and color, with an `onChoose` the opener supplies. The browser writes nothing itself: its tabs read their lists from the library's sources (the game icons through its `MacroIcons`, kept once the client answers with icons), and its selection and color are local to it. Choose hands `onChoose(icon, color)` the icon and, for a LibKa0s glyph, its color (none for white or for any other icon), then closes. The popup's `onChoose` writes its **draft** (`Pop.SetIcon`; Save writes it later, as above). A group's writes the profile in one act: `Library.SetIcon("group", id, icon, color)` sets `group.icon`, then `group.iconColor` (cleared unless the icon is a glyph), through the seam inside `Library.Batch`, so one `LIBRARY_CHANGED` rebuilds the surfaces. The clear mark beside Choose icon… calls the same `onChoose` with no icon and no color (the draft emptied, or `Library.SetIcon` with `false`), the one way back to no icon in the panel. The swatch beside the editor's icon writes the color alone (the draft's, or `group.iconColor` through the seam). Any other write to an icon row that leaves a colored member without a glyph (`/qc set`; the editors draw no Icon box) clears the color in the same act: the icon rows' `onChange` sets `<kind>.iconColor` to none inside a `Library.Batch` before it announces. Cancel, the close X, Escape, the opener closing, the settings window hiding, a profile change, the opener's member gone and the stand-down close the browser and write nothing.

Every place a member's icon is drawn (a pad's buttons, a dial's wedges and ring wedges, the Groups page's callout rows, the editors' icon, the browser's grid and footer) sets its tint from `Library.IconTint(icon, color)`, white included: a pooled texture keeps the last tint it was given. The slot and ring plans carry `iconColor` beside `icon` (`Surfaces.Slot`, `Surfaces.BuildDialPlan`, `Dial_Layout`).

A member with no icon draws `NS.DefaultIcon(kind)`: the `ph:folder-simple` glyph for a group or a
dial wedge that opens a ring, `ph:chat-circle-dots` for a callout, and Blizzard's question mark only
without LibKa0s. Test mode's groups wear numbered glyphs instead (`Surfaces.TEST_GLYPHS`).

## Today: Preview as…

The menu (`Preview.Presets`, owner 2026-10-25) is Current; one M+ entry per current-season dungeon (`mplus:<id>`, `NS.GameIds.DUNGEONS`, A-Z by the client's name); one Mythic entry per current-season raid (`raid:<id>`, `Raid · Mythic · The Voidspire`, `NS.GameIds.RAIDS`, A-Z); Arena; one `BG - <name>` entry per battleground set; and Solo.

`Preview.SetPreviewAs(key)` (the row in General › Master controls, `/qc preview`) turns test mode's second flavor on: `TEST_MODE_CHANGED`, then `Surfaces.ApplyAll` builds each pad from the previewed snapshot and marks the plan, so every button is disarmed (a click prints the line it would have sent, `[QC] /p Pulling next pack`, through `NS.Print`, plays the sent flash and the After sending glow on that button alone, and the send sound when Play a sound on send is on, through its `qcPreviewSent` (TS-4, TS-1; no `SEND_RESULT`, no guard stamp; a callout that would send nothing prints why and plays none of the three, TS-2), and sends nothing: `Surfaces.MarkPreview` bakes each slot's echo with `Preview.SlotEcho`, the callout re-baked with `Preview.MOCK` standing in for a baked value missing there, or `(nothing sent: <reason>)` in `PadRender.REASON_TEXT`'s words, and the click hook fills `%t`, `%f`, raid markers and group tokens with `Preview.FillEcho`; a test-mode placeholder's echo is its name and `(test-mode placeholder: nothing sent)`, QC-07; the echo names no padlock, since locks read your real group rather than the previewed situation, so it is what the press would send), the header reads `Preview: …` and the drag strip reads `<pad name>  PREVIEW` (test mode's reads `TEST MODE`; the strip shows while it carries the marker, locked or not). Current previews the live snapshot, where you are. The preview window (`modules/PreviewWindow.lua`) is up while it or the edit preview is on, whichever way it started: Preview's announce and its stand-down call `PreviewWindow.Sync`, the window's dropdown goes back through `SetPreviewAs`, and End preview and the close mark through `Preview.EndPreview`. `off`, End preview, the window's close mark or Escape, test mode, combat and the stand-down end it; closing the settings window does not.

The edit preview sits over both flavors. While the Groups page is on screen with Preview while
editing ticked (`behavior.previewOnEdit`), `Groups.SyncEditPreview` (queued one frame after every draw
and the page's show, QC-PL-2, run at once on its hide, on the setting's write and on `RESTRICTION_CHANGED`) hands the selected group to
`Preview.SetEditPreview(gid)`: `TEST_MODE_CHANGED`, then `Surfaces.ApplyAll` sets `deps.only`, so each
pad and dial skips the Resolver and draws that group with every group inside it, marked
(`plan.editGroup`) and disarmed as a Preview as plan (a click echoes its line the same way), still baked against the Preview as snapshot when
one is set. The page hiding, the settings window closing, combat and the stand-down end it; Preview
as and test mode, left as they were, come back. Once combat ends it comes back while the page is
still on screen.

## Today: the Comms Dial

A rebuild (`Surfaces.ApplyAll`, out of combat) builds each enabled dial's plan (`Surfaces.BuildDialPlan`: the active groups in the dial's order, each slot baked, the dial's radius as `plan.radius`, then `Dial_Layout.Rings`: one active group opens straight on its ring, several on the ring of groups; each ring paged at the dial's slices, every unpinned page placed from N, clockwise (W until 2026-10-22), and Auto capped at the slices whose arc still fits an icon, `Dial_Layout.AutoCap`), and `Dial.Sync` re-acquires the dial's ring containers and wedges, sizes the rings to the radius, paints each ring's slices (a tinted pie-slice fill per wedge place, each moved out by the Slice spacing, `Dial_Slices.Paint`, then each slice's shine from `DialRender.Look`'s `shine`: the look's layers placed as the fill, the whole-disc ones cut by the slice's mask, the places past the ring's size hidden), paints the hub in its Hub style and sizes the header to the Hub size, arms each callout wedge with its baked line and places it at the Icon offset with its mouse off, sizes each ring's catcher to the disc, places each paged ring's two page arrows and paints its pill and dots in the Paging tab's sizes and colors, paints the labels outside the disc (or at the Label offset) in the Text tab's Slice labels font (or hides them) and the ring's title in its Group labels font, sizes, colors and places the pointer, raises the hub's front frame over the rings (`DialRender.RaiseFront`), works out where the dial's tooltips go and sizes the box test mode's strip docks to (`DialRender.PlaceTips`: in test mode the library's amber TestStrip sits on that box's top edge, outside the dial and as wide as its disc, and the hub drops its TEST MODE label, which it keeps only without the library; TS-1; a preview flavor, Preview as or the edit preview, wears the same amber strip reading `PREVIEW: <situation or group>` (`Preview.Label`), and the hub drops PREVIEW, kept likewise only without the library; preview-mode v2.129.0, G-17), and hands the rings, their page targets, their arrows, each ring's catcher with its shape and forwards and the screen catcher to the header (`DialSecure.Load`, through SendEngine). The key is not re-bound: it is WoW's own binding of the place's `CLICK QuickCommsDial<n>:Toggle` entry, set in Options → Keybindings or on General → Keybindings. Pressing the key clicks the header with `Toggle`: its snippet shows the ring and page a key open was last closed on (owner, 2026-10-22: each ring's `qc-key-<r>`, its path of group and node ids from `Dial_Layout.Rings`, and `qc-page-<r>`, so it outlives a rebuild; that ring's first page when the page is gone; else the ring the plan opens on; an insecure open, test mode or Preview as, shows the plan's and leaves the memory alone) and the full-screen catcher (a click outside the dial closes it) and binds Escape, the wheel, 1–8 and, on a paged ring, the Left and Right arrow keys. A page arrow's wrapped click, the arrow keys and the wheel show the page before or after (nothing at an end); the hub goes up a ring from any page. A group wedge's wrapped click shows that group's ring; a callout wedge's click sends its `macrotext` (the hook tracks it like a button's) and its post snippet closes the dial. On a preview, edit-preview or test-mode dial the wedge is disarmed, so the click sends nothing and the hook prints its echo, and the post snippet leaves the dial open (the header's `qc-preview`, written by `DialSecure.Load` from `plan.test`; QF-01), so the next slice can be tried at once. While the dial is open, the pointer's per-frame update turns the pointer toward the cursor and lights the slice its bearing points into, anywhere on the disc outside the hub's circle (`Dial_Slices.Track`), giving it its wedge's tooltip and hover glow, and inside the circle hovers the hub (its circle brightens and its "Why is this showing?" tooltip shows, `DialRender.HoverHub`); closing clears both. The header takes no mouse, so every click on the disc, the hub's included, lands on the ring's catcher: inside the hub's circle (`Dial_Layout.InHub`) its snippet runs the header's `qc-up` (up a ring, or close on the first ring); a right click on a slice runs `qc-back` (up a ring, or nothing on the first ring; owner, 2026-10-22), on the hub or past the rim it closes; else it works out the same slice (`Dial_Layout.SliceAt`'s math) and forwards the click to its wedge (through `*type-w<n>`, so a click with a modifier held still sends). In combat only the snippets run; a change waits for combat end behind the hub's stale hint.

## The design's callout pipeline (spec §4.1)

```
 game events ─► Situation ──SITUATION_CHANGED──► Resolver ──ACTIVE_GROUPS_CHANGED──► Surfaces
 (zone, key,    (classify the                 (When rules → active           (Pad, Dial:
  group, spec,   snapshot)                     groups, per-surface order)      layout, render)
  restriction)                                     ▲                                │ slot plans
 Library (the registry writer) ──LIBRARY_CHANGED───┘                                ▼
                                                              Bake (tokens, channel, sanitize →
                                                              one macro line, out of combat)
                                                                                    │
                                                                                    ▼
                                         SendEngine (the only secure-attribute writer: button pool,
                                         combat-end queue, bindings, spam guard, echo tracker)
```

The README's `## How the callouts work` is the same pipeline told for players. Every stage exists
including the Dial and its bindings; today `Surfaces` resolves and bakes inside its own
rebuild, and `ACTIVE_GROUPS_CHANGED` is sent from there.
