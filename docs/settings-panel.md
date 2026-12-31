# Settings panel — Ka0s Quick Comms

Built on LibKa0s-Options from the descriptor in `settings/OptionsSetup.lua`. The category registers
eagerly at `OnEnable`; each page's body builds on its first show (options-ui-§1/§5).

| Page | Covers |
|---|---|
| Ka0s Quick Comms (landing) | The logo, the TOC notes line and the slash command list, drawn by the library's `BuildLandingPage` |
| General | `Master controls`, `Behavior`, `Window`, `Skin`, `Keybindings` (last) |
| Groups | One group (a seeded built-in set is one too): `General`, `Callouts`, `When`, `What it sends` |
| Pad | One pad (the Comms Pad page until the dial polish, 2026-10-21): `General`, `Groups`, `Layout`, `Window`, `Header`, `Section titles`, `Buttons`, `Icons` |
| Dial | One dial (the Comms Dial page until the dial polish, 2026-10-21): `General`, `Groups`, `Layout and animation`, `Wheel`, `Paging`, `Text`, `Icons`, `Ring map` |
| Auto-thank | Auto-thank (#19): `General`, `Filter` |
| Profiles | AceDBOptions: switch, copy, reset and delete profiles |

Item 020 (2026-10-24, the settings layout) moved, regrouped and relabeled rows across these pages; no
setting's stored path, default, range or behavior changed (`tests/test_schema.lua`'s layout guard
pins every row against `tests/schema_pins.lua`). The renamed tabs: the Groups page's Preview is
*What it sends*; the Pad page's Pad header and Section header are *Header* and *Section titles*, and
Window moved ahead of them (outside in); the Dial page's Wheel is *Layout*, Slice labels and Group
labels are one *Labels* tab, and Preview is *Ring map*.

The settings rework of 2026-12-09 ([`settings-rework/2026-12-09/02_PROPOSAL.md`](settings-rework/2026-12-09/02_PROPOSAL.md)) moved
rows again, with every path, default and page kept. The Dial strip went from ten tabs to eight
(options-ui-§13): Slices and Hub are one *Wheel* tab, the Animation tab's Open and Close joined Layout
as *Layout and animation*, and Labels is *Text*. Auto-thank's Where and Filter tabs are one *Filter*
tab, with Mute moved in from General. Both layout tabs gained a *Shape and size* heading, and
General > Behavior's one-row *Your role* heading folded into *Pads and dials*.

The General and Auto-thank pages keep the body of a tab the player leaves (LibKa0s#160, owner ruling
R17: `keep = true` on their `RenderTabbedSchema`, and Auto-thank's `Ed.RegisterPage` hooks), so a
click back re-shows the same widgets with their values re-read, and Auto-thank's structural refresh,
a profile change included, runs as a view switch (`Editors.RequestRefresh`). The Groups, Pad and Dial
pages keep one body a tab a member (FU-QC-LISTS, the owner's C6): a tab click and the band's picker
re-show a body already drawn, with its pooled list, its later rows and its live lines; a library
write, a profile change, Preview as… or a skin switch builds the tab afresh (KEPT TABS in
`settings/Editors.lua`, and [`performance.md`](performance.md)).

## Tooltips and units

Every row's tooltip says what the row changes, then its default, then what it waits for and what scales it
(options-ui-§32; settings review 2026-12-30, D-7 to D-16). The library works the default out from the row when
the tooltip shows, so it is never typed: a composed row carries the library's stamp, and a hand-written one gets
the same from `Settings.StampWords` (`settings/Schema.lua`), with `needs` (the label it waits for) and `tail`.
A control a page draws by hand reads `Settings.RowTip`. A row whose default cannot be read from its value sets
`defaultText`. Free text, an icon and a color say none.

A length is in pixels and says so in its label: *(px)*, or *(px, 0 = automatic)*. The figures below leave the
unit out. Faded opacity and Icon opacity read as a percent and are stored from 0 to 1. A row a switch grays
ends its tooltip *Needs ...*, and *Use the skin's ...* names the rows it stands in for.

Renamed by that review, with every path kept: Growth is *Growth direction*, Slice gap *Slice spacing (px)*,
Glow *Show glow*, Tint *Icon color*, Shine tint *Shine color*, Hub border size *Hub border thickness (px)*, the
Hub circle's Line width *Line thickness (px)*, Dot border *Dot border thickness (px, 0 = none)*, Arrow
background *Arrow background color* and the Indicator background swatch *Indicator background color*.

## Text boxes

Every one-line box whose text is stored is the library's save box (options-ui-§36, LibKa0s v1.151.1). It
stores on Enter or on the Save button inside it, never on leaving it. Its edge is orange while the text is
not saved and green for two seconds after a save; then the button reads *Saved* with a check mark. Escape puts
the stored text back. A refused text stays in the box, not saved, with its reason in chat.

| Box | Page | Drawn by | Unsaved text is kept for |
|---|---|---|---|
| Name | Groups, Pad and Dial, General | the library's row | the member (`draftKey`, `settings/SchemaMembers.lua`) |
| X offset (px), Y offset (px) | Pad, Layout; Dial, Layout and animation | the library's row | the member (`spec.member` of `Ed.PositionRows`) |
| Lowest and Highest key level | Groups, When | `O.SaveBox` (`renderKeyLevel`) | the group and the end of the range |
| Whisper text | Auto-thank, General | the library's row | the profile |

Unsaved text comes back after a tab click, another member or a redraw, and never shows on another member.
It lasts until it is saved, taken back or the session ends; a profile switch, copy or reset drops it, and so
does the page's Defaults for each row it puts back, on the member the page shows; a Name has no default, so its
unsaved text stays. *Reset this pad's position* and *Reset this dial's position* drop
that member's unsaved offsets, and General's *Reset position* drops every pad's and dial's. A key level or a Name saved draws its page again on the next frame
(`Ed.STRUCTURAL`), and the new box keeps the green for what is left of the two seconds.

Not save boxes: the callout editor's Name, Text and Macro (its own Save is the save), the When tab's *Add
a…* boxes (the library's id lists, with their own Add), the icon browser's search, the Wowhead address (a copy
box) and AceDBOptions' own box on the Profiles page.

## General → Master controls

Composed by `Helpers.MasterControls` from one declaration (`settings/Panel.lua`), canonical rows in
canonical order (options-ui-§15). The Comms Pad is positionable, so the block is the full framed
set, in order: Enable, General visibility, Master scale, Master opacity, Lock frame, Debug console,
Minimap button, Test mode, then the block's one extra row, Preview as, then the Reset position and
Reset all settings buttons.

| Left | Right |
|---|---|
| Enable Ka0s Quick Comms (`enabled`) | General visibility (`visibility`) |
| Master scale (`scale`, 0.5-2) | Master opacity (`alpha`) |
| Lock frame (`locked`) | Debug console (`state.debugConsole`, session) |
| Minimap button (`global.minimap.shown`) | Test mode (`state.testMode`, session) |
| Preview as (`state.previewAs`, session; its own line: Off first, then every preset) | |
| Reset position (button: every pad and dial back to its default place, one chat line) | Reset all settings (button, asks first) |

Lock frame, `/qc lock|unlock` and the launcher's Locked entry write the same path; Test mode,
`/qc test` and the launcher's Test mode entry call the same switch (`Preview.SetTestMode`), which is
refused in combat. The launcher's Show window entry and the Toggle Comms Pads key binding (Options →
Keybindings → Ka0s Quick Comms, or General → Keybindings in this addon's settings) call `/qc toggle`'s handler (`SlashVerbs.TogglePads`), which hides
or shows every Comms Pad and remembers it per character (`db.char.padsHidden`), through a /reload
and the next login.

Preview as is passed through the composer's `extra` slot, so it lands after the canonical rows and
before the button pair, never among them: options-ui-§15 as amended in v2.84.0 sanctions that slot
for page-wide host rows. It draws every pad, and opens dial 1, as another situation would (nothing
sends); its choices are Off first, then Current (a live preview of where you are) and every preset.
A pick other than Off opens the preview window (`modules/PreviewWindow.lua`), the same window
`/qc preview` opens, and closing the settings window no longer ends it: End preview, Escape or the
window's close mark do. `/qc preview` writes the same session row, and the page follows it
(`Preview.announce` repaints). It is page-wide, so no editor page draws it, and no page's Defaults reaches it; Reset all
settings ends it with the other session rows.

Every row writes through the one seam (`NS.SchemaRuntime.Set`), and its reaction is the same one
the CLI, the launcher and the host verbs trigger (`Settings.REACTIONS` in `settings/Schema.lua`).
The header's Defaults button and Reset all settings both open the confirmation popup; the global
reset is a profile reset. That confirm, like every delete's, is shown in `FULLSCREEN_DIALOG`, over the
preview dial and an open callout popup (`ModalWindow.LiftConfirm`, QC-06), and its shared Blizzard
dialog goes back to its own strata when it hides. The global reset never touches the minimap button (options-ui-§12, launcher-§3).
The Defaults tooltip is the library's Reset all settings tooltip (`O.ResetAllTooltip`, read from the
same descriptor Master controls' button uses, so one act is described one way), then *Key bindings
are not changed.* (`O.KEYBINDS_UNCHANGED`, options-ui-§12, §20; item 020, QUI-L-new2).

## General → Behavior

`settings/SchemaRows.lua`, under two headings (item 020, QUI-L01, L02; options-ui-§7), the rows in
this order, which `/qc list` follows. Role (QFE-F4) had a one-row *Your role* heading of its own until
the settings rework of 2026-12-09 folded it into Pads and dials, since it is an input to which groups
show:

| Heading | Left | Right |
|---|---|---|
| Sending | When you are solo (`behavior.soloFallback`) | Spam guard (seconds) (`behavior.spamGuard`) |
| | Callout cooldown (seconds) (`behavior.calloutCooldown`, QC-3) | Play a sound on send (`behavior.sounds`) |
| | Sound (`behavior.sound`, D-3) | Sound channel (`behavior.soundChannel`, D-3), both grayed while the sound is off |
| | Note dropped callouts in chat (`behavior.dropNotes`) | |
| Pads and dials | Put instance-specific groups first (`behavior.autoPromote`) | Show the LOCKDOWN tag (`behavior.lockdownChip`) |
| | Explain why groups show (tooltips) (`behavior.whyTooltips`) | Show callout tooltips (`behavior.calloutTooltips`, D-4) |
| | Role (`role`) | |

D-3 and D-4 are the settings review of 2026-12-30's decisions (`docs/settings/2026-12-30/`).

**Role** (QFE-F4, the Forever port design §4.4) is the role the When editor's Role condition matches,
for this character: it is stored in `db.char.role`, not the profile, so a profile switch leaves it.
Its choices are *Automatic (…)*, *Tank*, *Healer* and *Damage*. Automatic is LibKa0s Role's answer
(the group's assignment, then on WoW Forever the talent tree with the most points, then the spec's
role), and its entry and the row's tooltip (*Automatic now: …*) name what Automatic finds and where,
read when the row is drawn. A pick takes effect at once: the situation is read again.

Put instance-specific groups first was *Promote specific groups*, Explain why groups show (tooltips)
was *Explain why groups show*, and Show the LOCKDOWN tag was *Show the lockdown tag*; the tooltips
are unchanged.

## General → Window

The fade (LibKa0s#98; FF-2, 2026-12-15; options-ui's Window tab, standard v2.133.0) and Tool window scale
(LibKa0s#167; RV-QC, 2026-12-28). The library's four rows, `O.FadeRows{ base = "window", toolScale = { windows, masterScale } }`
in this addon's words but for the scale row's tooltip (`settings/SchemaRows.lua`), declared after
Behavior's rows and before the skin rows, so the tab sits after Behavior and before Skin:

| Row | Path | What it does |
|---|---|---|
| Fade windows and displays | `window.fade` (on) | every own window and display fades in on show and out on hide |
| Fade-in duration (s) | `window.fadeIn` (0.2) | 0 to 1 in 0.05 steps; 0 shows at once; disabled while the fade is off |
| Fade-out duration (s) | `window.fadeOut` (0.2) | the same range; 0 hides at once; disabled while the fade is off |
| Tool window scale | `window.toolScale` (1) | 0.5 to 2 in 0.05 steps; the size of the debug console, copy, performance, icon browser and skin picker windows, separate from Master scale; a change resizes the open ones at once, each around its own center |

The scale row's tooltip is the library's, composed from the windows `settings/SchemaRows.lua`'s `TOOL_SCALE` names
(LibKa0s#179): "Scales this addon's debug console, copy, performance, icon and skin picker windows. Separate from Master
scale."

What fades: the Preview as window (in and out, a show during the fade-out reverses it), each Comms Pad
(in only: its root is protected, so a hide is immediate and nothing fades in combat), the callout popup
(in only; it closes at once) and the library's own windows (debug console, perf panel,
icon browser and skin picker), which read the same rows through `NS.RegisterFade`. The Comms Dial keeps
its own Open and Close animations (Dial → Layout and animation) and does not use the fade. No `onChange` of
ours: the fader reads the profile at every show and hide, and Tool window scale carries the library's own.

## General → Skin

The skin this addon wears (skinning-§2, §3; [`skins.md`](skins.md)). The
tab is the library's (`O.AppearanceTab`, OptionsAppearance minor 3, keyed `Appearance` and labeled
*Skin*), built in `settings/Panel.lua` with `{ owner, get = NS.SkinChoice, set = NS.WriteSkinChoice }`
and handed to `RenderTabbedSchema`'s `opts.tabs` ahead of Keybindings, so the strip reads Master
controls, Behavior, Window, Skin, Keybindings. It draws:

| Heading | Rows |
|---|---|
| Skin source | *Ka0s skins* or *EllesmereUI* (`skin.source`); EllesmereUI is disabled, with the failing condition and its fix named, unless EllesmereUI can skin this addon |
| Look | the nine skins three to a line, each with four swatches (`skin.skin`) |
| Font and texture | **Font** and **Texture** (`skin.font`, `skin.texture`), *Skin's default (…)* first, then every LibSharedMedia font or status bar, in the library's `Ka0sMedia_*` pickers (each row drawn in its face or texture; LibKa0s v1.83.0); under them **Reset font** and **Reset texture**, then **Font outline** (`skin.outline`: *All text*, *HUD text only*, the default, or *Off*; LibKa0s v1.82.0, default from v1.83.0) |
| Scope | **Ignore settings panel** (`skin.ignorePanel`, on for a new profile) and **Ignore fonts** (`skin.ignoreFonts`; it covers the pads' and dials' faces too, LibKa0s v1.81.0) |
| | **Copy to every Ka0s addon…**, and the note on what skins change |

A pick calls `Skin:SetChoice` first and writes through `NS.WriteSkinChoice` after, so the row's
`onChange` finds nothing left to apply and the pick is one repaint. The eight rows behind the tab are
ordinary `skipRender` schema rows in group `Appearance` (`settings/SchemaRows.lua`;
[schema.md](schema.md)), so the defaults, both resets and `/qc get|set skin.*` reach them;
`skin.pickerSeen` is drawn by nothing. While **Ignore settings panel** is on, these pages keep the
client's look under any skin, their colored lines and the reorder lists included (Ka0s Default's
colors, D-03); the pads, the dials and the windows (the callout popup and the icon browser among them)
wear the skin either way. Every page
widget comes from the Options instance's AceGUI handle (the owner's proxy, which paints on Create),
the host's release work is chained through `NS.SkinOnRelease`, and the Profiles page paints
AceConfigDialog's tree with `NS.SkinPaintAceTree` after each Open; each widget goes back to the shared
AceGUI pool stock, so another addon's pages never inherit this skin.

**The first-run picker** is `O.SkinPicker`, a small window titled *Choose a skin*, with "Ka0s Quick
Comms" on its own line above the dropdown (`frame.ownerLabel`; the window widens so it is never cut
off; LibKa0s v1.81.0): a dropdown of the skins (each row three swatches and the name in that skin's body face), the eye, the gear, the Skin tab's own rows (**Font** and **Texture** with a reset each, **Font outline**, **Ignore settings panel** and **Ignore fonts**; LibKa0s v1.83.0, LK-A3), **Apply**, **Apply to all Ka0s addons** while another skin owner is registered, and a close control. `core/SkinSetup.lua`
shows it two seconds after `OnEnable` and after every profile event while the profile's
`skin.pickerSeen` is false and the addon stands up, held to `PLAYER_REGEN_ENABLED` in combat. A pick
previews; **Apply** and the gear save it and the rows, the gear opening this page on its Skin tab (`page =
"general"`, `tab = "Appearance"`); the close control and Escape put the stored skin back. The eye is
test mode (`spec.preview`, R6-PV): opened with the pads hidden and test mode off, the picker turns test
mode on, so the pads show their placeholders and dial 1 opens under it; the eye toggles test mode, lit
while on and dimmed while off, and the **Test mode** checkbox follows; every close puts test mode back
as it was when the picker opened. With the pads shown the picker enters nothing, and the eye still
does. One
picker is up at a time across Ka0s addons. `/qc skin` (`NS.RunSkinVerb`) opens the same window on
demand, whatever `skin.pickerSeen` says.

## General → Keybindings

The General page's **last** tab (item 015, options-ui-§20), drawn by the library: `settings/Panel.lua`
hands `O.KeybindingsTab({ bindings = NS.BINDINGS, intro = ... })` to `RenderTabbedSchema`'s `opts.tabs`
with no `before`, so it lands after every group tab and the Skin tab. `NS.BINDINGS` (`settings/SlashVerbs.lua`) is
`Bindings.xml` in order, one row each:

| Row | Command | Tooltip |
|---|---|---|
| Toggle Comms Pads | `CLICK QuickCommsTogglePads:LeftButton` | Hides or shows every Comms Pad on this character, as /qc toggle does. |
| Open Comms Dial 1 to 4 | `CLICK QuickCommsDial<n>:Toggle` | Opens or closes the dial at place <n> in the dial list. |

Each row is the client's `BINDING_NAME_` label, one key button and Clear. The button binds the
action's first key (left-click to listen, Escape or a second click cancels, right-click removes that
key and a second one moves up) and shows it; when the game's Options → Keybindings page holds a
second key for the action, the button reads `<key> +1` and its tooltip names every key and says where
the others were set. Clear removes every key from the action. The library's fixed intro heads it
(*Key bindings are saved by the game, not in your profile. Defaults and Reset all settings leave them
alone.*), then this addon's one line: *A dial's key follows its place in the dial list: Open Comms
Dial 1 opens the first dial, and a dial past the fourth has no key.* Under the rows the set line says
which binding set is in force (all characters, or this character only after Character Specific
Keybindings), then the outcome line.

The tab and WoW's Options → Keybindings → Ka0s Quick Comms read and write the client's one store
(`SetBinding`, then `SaveBindings(GetCurrentBindingSet())`), so a key set in either shows in the
other: the tab repaints on `UPDATE_BINDINGS` while it is on screen and re-reads on the page's show.
Nothing is kept in the profile, so Defaults, Reset all settings and a profile switch
never move a key. In combat every write is refused and a capture in progress is canceled.

This brings back an in-panel key editor: the Dial page's Binding tab (2026-10-20) was retired in the
dial rework (2026-10-21, `b902e35`), and the owner's item 015 (2026-10-24) supersedes that removal,
through the library's surface (`LibKa0s v1.77.0`) rather than the retired `Dial.BindKey`.

## Groups

`settings/Groups.lua`, one group at a time. Every group draws the same tabs: a seeded built-in set
is an ordinary group (2026-10-18-builtins-as-groups-design.md), with no tag, no lock and no
read-only branch.

```
band      [ Group v (picker; a green dot after its name marks a group active now; a group inside another is
          listed, indented, right after it) ][ New group ][x] Preview while editing   (one row)
strip     [ General ][ Callouts ][ When ][ What it sends ]
General   Name, Enable this group, then the icon under an Icon label with Choose icon…, the clear
          mark and its color swatch (settings/Editors.lua's chooser, the library's
          O.IconChooser row, no Icon text box), then
          Parent group (None, or a top-level group) alone, then Duplicate group and Delete group…,
          then a
          gap, a gray line ("Adds back the built-in groups and callouts you deleted. Changes
          nothing you have.") and Restore built-in groups (page-wide)
Callouts  Add callout (the callout popup, blank; across the row), Reuse callout
          with Add at the right edge (both 2px short of it), then its callouts as a drag-to-reorder list, each row the handle,
          the icon (the callout default, a speech bubble, when none; the question mark only without LibKa0s), the name in gold, the channel's short label in
          its chat color (a smart kind resolved against the snapshot; PARTY's when solo) and the
          text in the tooltip's subtle gray (gtip.subtle) cut at 40 characters with "…", then each
          other action after a spaced "+" ("Kick + /point + ping + Mark" and the marker's icon):
          the emote's command in the game's emote chat color, "ping" in sem.info and "Mark" in
          qc.mark (a callout with no line leads with its emote), then an edit glyph and a remove
          glyph at the right edge
When      settings/Groups_When.lua: the active-now line, then Inherit when conditions (grayed out
          with no parent), then the drawers
What it sends  the active-now line, then a table: a gold header row (Callout, What it sends here), then
          one boxed row per callout, its icon and name beside its first preview line
```

**Parent group** (General, the `group.parent` row): a dropdown of None, then every top-level group
but this one, in the picker's order. A group inside another shows wherever that group is placed (a
pad draws a section for it, a dial a node ring), gated by its own Enabled and its When (its
parent's while it inherits, below), while the parent's gate the whole; it is never placed on a pad
or a dial itself, so picking a parent takes it off every pad and dial in the same act, and None does not put it back (Pad → Groups → Add a
group does). Groups go one level deep: the dropdown is idle while this group holds groups, and its
tooltip names them. A group's children are listed A–Z by name (2026-10-25), here, on the pads and on the dials. Delete on a
parent asks first and says what happens: the groups inside it become top-level groups, in its place
on every pad and dial. Duplicate group on a child puts the copy in the same parent (the chat line says
so); a parent's copy holds no children. The page's Defaults keeps the parent, as it keeps the icon.

**Inherit when conditions** (When, at the top of the tab under the active-now line, the
`group.inheritWhen` row; on General beside Parent group until item 020, QUI-L03, so a group's own
conditions are now chosen and written on one tab): while it is
ticked, a group inside another is judged by its parent's When instead of its own
(`Resolver.WhenOf`); its own stored When is kept, unused, for when it is unticked. It is on for every
group, a seeded battleground node or one of yours, and a group stored before the setting (no field)
reads as on; unticking stores `false`. The box is grayed out while Parent group is None, since a
top-level group has no parent to take a When from. The Group picker's dot, the pad, the dial,
Preview as, the What it sends tab and every "why" line follow it. A write repaints the page (the row
is structural), and the page's Defaults ticks it again. Tooltip: "Use the parent group's When
instead of this group's own. This group's own conditions are kept for when you untick it. Only a
group inside another group inherits. Default: on. Needs Parent group (Groups > General)." (a location string
since the settings rework of 2026-12-09, options-ui-§21)

**Restore built-in groups** (General's last row, page-wide, and on the empty "No groups yet"
General; set apart from the group's own acts by a gap and a gray line, not a heading, since it acts
on the library, item 020, QUI-L05): puts back every shipped set, node and callout the profile no longer has, as new ordinary
members: a set at the end of every pad and dial (Raid marks and Pings too, QC-23b), a node inside its set's group (while that group is
top-level), a callout at the end of its seeded group. It never changes, moves or overwrites what the
player has, so it does not ask first, and a second click adds nothing; one chat line says how many
groups and callouts came back, or that nothing was missing. There is no per-set reset to stock:
delete the group, then restore. It is not under the header's Defaults, which resets the selected
group (options-ui-§13).

**Preview while editing** (the band, beside New group, the `behavior.previewOnEdit` row; on by
default, saved; QF-02: its start prints `Previewing: <group> (editing)` and puts the preview window
up, titled with the group, its dropdown on the group's own situation (`Preview.EditPresetKey`) and
the whole window grayed out with its controls off and a tooltip naming this page (QF-07, owner
2026-10-23); its Escape ends the preview for the session with the box left ticked): drawn through `O.PageHeader`, the band a picker with another page-wide control
takes (options-ui-§14), with New group level with the picker's control as PageBanner places it.
The three are the children of one AceGUI SimpleGroup, the one `O.PageHeader{ layout = "Flow" }` hands the builder (LibKa0s v1.130.0, OptionsHeader minor 2: the library parents, shows, sizes, re-flows and releases it), laid out by Flow on ONE row (options-ui-§14, "The
band is ONE ROW"; item 020, QUI-L34: two rows until then): the picker 0.4 of the band, New group 0.25
and the checkbox the remaining 0.35 (`G.BAND_WIDTHS`), the band 44 pixels tall (`G.BAND_H`, the
library's `O.BANNER_H`, as the Pad and Dial bands), so the three editor pages start their strips at
one height. AceGUI shows and sizes them; widgets placed in the header frame by hand drew only the
picker's label in the client.
While the Groups page is on screen with it ticked, every enabled pad and dial shows only the selected
group, with the groups inside it, whatever their When and Enabled (`Preview.SetEditPreview`,
`Surfaces` `deps.only`): drawn and disarmed as a Preview as plan, `Preview: <group>` on the header,
dial 1 open. Clicking a button or a wedge sends nothing and prints the line it would have sent
(`[QC] /p Pulling next pack`). It follows the picker, and ends when the page hides, the settings window closes,
combat starts (one "Preview ended" line) or the addon stands down; it never starts in combat,
and it comes back once combat ends while the Groups page is still on screen.
Preview as and test mode wait behind it and come back when it ends. The page's Defaults ticks it
again.

**Opened from a pad** (groups polish R4): right-clicking a pad's section title (in tabs mode, the
tab's title) runs `QC:EditGroup(gid)` (`G.Edit`): the page's own selection moves to that group, as
the picker does, so the tab the page was on stays (the library keeps a page's active tab for the
session), and the settings window opens on the Groups page itself (`Ed.OpenPage`, the host's
`Settings.OpenToCategory` wrapper on the page's category). In combat the window cannot open: the
library's settings refusal is printed and the selection is kept. A group the profile no longer has
(or test mode's placeholder groups, which draw no hit frame) opens nothing.

**What it sends** (the Preview tab until item 020, QUI-L08: "Preview" is kept for the drawn
previews; `Ed.TableRows`, shared with no other page yet): the active-now line, then a table. A
gold header row, "Callout" and "What it sends here", sits outside the boxes; each callout's row is a
box like the Callouts tab's (the same fill, border and left and right edges; a reorder list's row
with no handle), its icon (in its color) and name in a 220px cell, and its first preview line (what
it sends under the current or previewed situation, or why it sends nothing) filling the rest. A row
is never shorter than the Callouts tab's 30px and grows with a wrapped line, both cells centered in
it; it has its own AceGUI layout (`Ed.LayoutTableRow`), since AceGUI's Table does not set a filling
cell's text width before reading its height. A group holding groups shows a titled table for its
own callouts (when it has any), then one per child; a group with no callouts keeps the one line
"This group has no callouts yet." and draws no table. A situation change rewrites each row's text in
place and lays the page out again, so a row resizes. The bytes, the lock and the token notes stay in
the callout popup's preview.

**When** (`settings/Groups_When.lua`): the active-now line, then the gray line "Every condition you
set must match. A condition left as Any does not limit the group.", a row's gap, then one drawer per condition
(the library's `O.Drawer`, LibKa0s `OptionsDrawer.lua` since v1.73.0), in this order: Content,
Instance, Difficulty, Key level, Group, Leader or assist, Class, Specialization, Role, Character,
Battleground, Arena.

```
header   > Content                                                      Any
header   v Difficulty                                        Heroic, Mythic
drawer     [ ] Normal          [x] Heroic          [x] Mythic
           [ ] Mythic Keystone [ ] LFR             [ ] Story
           [ ] Follower
                                               [ Select all ][ Clear (Any) ]
header   > Key level                                               10 to 15
```

- **The header**: a chevron (right while closed, down while open), the condition's name (gold while
  it is set, white otherwise) and, at the right, a summary on one line: "Any" in gray while unset,
  else the chosen values in list order, comma-separated and cut with an ellipsis; an id list names
  its one entry or counts several ("2 instances", "2 battlegrounds", "2 arenas", "2 characters"), or
  reads "All dungeons and raids" / "All battlegrounds" / "All arenas" while its whole-kind checkbox
  is ticked; the key level
  reads "10 or higher", "15 or lower", "10 to 15", or "12" when both ends are equal. Hovering it
  shows the condition's tooltip. A click opens or closes its drawer (refused in combat).
- **The drawer**: a box joined under the header (the header's bottom corners square off and its
  edge goes gold while it is open), its rows lined up under the condition's name. Content,
  difficulty, group, leadership, class, specialization (the classes picked, else the player's) and
  role are checkboxes in three columns; the key level is a Lowest and a Highest save box ([Text boxes](#text-boxes)); instances,
  battlegrounds, arenas and characters (`Name-Realm`) are the library's IdList, each with an
  add-the-one-you-are-in button, which reads where the player is at the click and says so when that
  is nowhere; a typed id is a positive whole number, and a typed character takes the client's case
  (`bob` reads `Bob-<your realm>`). The Instance list suggests and names every Encounter Journal
  dungeon and raid (`NS.GameIds.INSTANCES`, so Murder Row as well as the season's), the Arena list
  every arena (`NS.GameIds.ARENAS`), the Battleground list the shipped sets' maps; a name two maps
  share is refused (pick it from the suggestions, or type the id), except that the season's dungeon
  or raid wins on the Instance list.
- **The whole-kind checkbox**, on top of the Instance drawer ("All dungeons and raids": any dungeon,
  Mythic+ key or raid), the Battleground drawer ("All battlegrounds": any battleground) and the Arena
  drawer ("All arenas": any arena). While it
  is ticked the list and its buttons under it are drawn dimmed and inert, and keep their entries,
  unused, for an untick; it stores `all` in the row beside the ids (`Resolver.ALL`), which
  `/qc set group.when battleground all` types too. The Character drawer has none: every character
  is what Any already means. Clear (Any) unticks it with the rest.
- **Select all and Clear (Any)**, right-aligned under the choices: Select all (checkbox conditions
  only) ticks every value the drawer lists (the specialization row, the specs it offers); Clear (Any)
  unsets the condition and leaves the drawer open. Both read the profile at the click.
- **No enable checkbox**: a condition is set while it has values. Drawers start closed, a set
  condition's too (its summary says what is set), and several can be open at once; which are open is
  per group and per session (`NS.State.whenOpen`): it survives the repaint a write brings and
  switching groups, and a profile switch closes them all.
- **An inheriting group** (Inherit when conditions, above) shows its parent's conditions here,
  read-only: the active-now line, the Inherit when conditions box, then the muted gold line "Uses
  <parent>'s conditions. Untick Inherit when conditions above to set this group's own.", then the gray line, then the
  parent's When in the same drawers. They open and close (the open set is this group's own), the
  choices are grayed out, and there is no Select all or Clear (Any).

A refused key level, X/Y offset or Name prints its reason and stays in its box, not saved
([Text boxes](#text-boxes)). A seeded set's When is edited as any group's.

**The icon** (General): under an **Icon** label, the icon as the pad and the dial draw
it (a glyph in its color; for none, the group default it draws, a folder, the question mark only without LibKa0s), **Choose icon…**, a **clear** mark (tooltip *Clear icon*) and the **Icon color** swatch. The row is the
library's icon chooser (`O.IconChooser`, OptionsIconChooser minor 1, IC-QC of the LibKa0s v1.124.0
re-vendor) in this addon's words, on the icon browser's shared lease (`B.Lease()`); the icon as drawn
keeps the window icon's edge (R5-ICON, `Ed.FrameEdge`). The clear mark is the skin's `close` mark in
`icon.tint` on a skinned page, else the client's remove atlas, and every control refuses in combat.
There is no Icon text box: the icon is picked only here, and stored as a texture path or id
(`group.icon`, which `/qc set` still reaches). A
click on the icon or on Choose icon… opens the icon browser (below) over the settings window; its
Choose writes the group's icon and color as one act (`Library.SetIcon`), so a game icon or a marker
chosen over a colored glyph clears the color in the same write. The swatch opens Blizzard's color
picker and writes `group.iconColor` through the seam; it is live only while the icon is a glyph
(white is none). The color is drawn with the icon, never as a text box of its own. The clear mark
is the one way back to no icon (the browser has no "none" cell): it calls the spec's choose with no
icon and no color, so the group's icon and color go as one act (`Library.SetIcon` with `false`); it
is idle while there is no icon, or while the stored icon is the default. The callout popup draws the
same chooser (`Ed.IconChooser`), laid into its two columns, where the clear mark empties the draft's
icon and color and Save stores none.

**Callouts**: the group owns its callouts. Each user callout sits in exactly one
user group, so there is no Callouts page and no shared callout.

- **Add callout** opens the callout popup with blank fields (an empty name and text, Smart group,
  no icon). Save puts the new callout at the end of the group; Cancel makes nothing. The button
  spans the row (an AceGUI Table layout: a filling cell, then a 2px cell, `G.EDGE_INSET`), so it
  ends where Reuse's Add does, 2px short of the content's right edge: the scroll content fills the
  ScrollFrame's clip rect exactly, and options-ui-§8 insets a cell-filling button so its right
  border is not shaved.
- **Reuse callout** is a dropdown of every callout the player could copy, each as
  `<group>: <callout>` (a group inside another as `<parent>: <group>: <callout>`, so two
  battlegrounds' same-named nodes read apart; a seeded set's callouts among them; there is no
  built-in section), less
  this group's own callouts, as one list sorted by group, then callout, ignoring case (on the
  plain text). A stock callout the player deleted comes back through Restore built-in groups, not
  here. The group part is drawn in a muted gold (`c9a66b`, LibKa0s' debug-tag tone), the
  callout's name in white; entries that would read alike are numbered (`<callout> (2)`). Picking
  alone adds nothing; **Add** puts an independent copy at the end of this group
  (`Library.AddToGroup` always copies), so editing the copy leaves the original as it is. The row
  is an AceGUI Table layout: the dropdown fills what a 6px gap cell, Add's fixed 120px cell and the
  2px inset cell (`G.EDGE_INSET`, as under Add callout) leave, and Add is 26px tall, the label-less
  dropdown's height. The gap is a cell rather than the layout's `spaceH`, which would also fall
  between Add and the inset cell.
- **The list** is the drag-to-reorder list (`Ed.ReorderRows`, shared with Pad → Groups and
  Dial → Groups). The edit glyph (the catalog's `edit` mark) opens the popup filled in; the
  remove glyph (the `transmog-icon-remove` atlas) asks first, then deletes the callout, since
  nothing else holds it. Both carry a tooltip. Each row is an AceGUI Table layout
  (`Ed.RowColumns`): the handle's gutter, the label filling what is left, a 24px cell per 16px
  glyph and a 3px pad, so the glyphs sit at the box's right edge (the last one's art 7px in).
  Every fixed column is an explicit `{ width = n }`, since the layout reads a bare number from 1 to
  under 10 as a weight;
  `Ed.RowAlignV` centers every widget in the 30px row.
- Delete group… (General; *Delete* until item 020, QUI-L04, and *Delete group* until 2026-10-25,
  audit QC-19) deletes the group's callouts with it, and Duplicate group (*Duplicate* until then)
  gives the copy copies of them.
- The page's Defaults tooltip: "Turn the selected group back on, turn Inherit when conditions back
  on, and turn Preview while editing back on. Its name, icon, parent, callouts and own When are
  kept." (item 020, QUI-L06: it promised the reset of the retired Open the dial on this group).

## The callout popup

`settings/CalloutPopup.lua`: one callout of one user group, new or listed. It is not a page (no
sidebar entry, no banner, no Defaults). The window is built from Blizzard's own
`SettingsFrameTemplate` (its background, its border with the window title "Quick Comms", and
its close X), painted as the skin's window, and inside it the pages' own building blocks draw the rest (the library's panel
factory for the header and its gold rule, the Helpers' rows and red button pair, `Ed.IconChooser`).
The window and its catcher are `settings/ModalWindow.lua`'s; the icon browser's are the same window, lifted into LibKa0s-IconBrowser-1.0 at v1.86.0.
The body is laid out in a plain AceGUI container, not a scroll frame: the popup has **no
scrollbar**, and the window's height follows the laid-out body, measured again after every draft
write, situation change and error line. The settings pages keep their always-visible scrollbar.
A client without the template gets the popup's old shape: a plain frame in the skin's window fill and
edge (the owner's `Shell`) and the shared close mark (`NS.MakeCloseButton`). Under every skin, Ka0s
Default included, and under EllesmereUI, the template's chrome is the skin's (DECISIONS X10; LibKa0s
v1.81.0 retired the stock look under Ka0s Default, R-2, so WoW Default is the skin that shows
Blizzard's settings window). The page inside it is a settings page and follows the panel Scope, its
refused-field line and token tooltip included: stock, on Ka0s Default's colors, while the owner
ignores its settings panel (the default, D-03). The template's own close X instead of the shared
mark is a documented deviation (`ARCHITECTURE.md` → Documented deviations). The window's border,
title bar and background come from the template, and its `Bg` is lifted over the click-catcher's dim (the
template declares it at absolute frame level 0), so the popup is as bright as the settings window.

```
window   the settings template's window, in the skin, titled Quick Comms       (its close X)
header   New callout / Edit callout, the gold rule under it
body     [Name          ] [Channel       ]   the callout.* member rows' labels and help
         [Text  (i)                       ]   across both columns; (i) is the token glyph
                                              (not drawn when Channel is None)
         [Emote (optional)              v ]   the emote dropdown (a cascading menu), across both
                                              columns, always shown
         [Ping          ] [Raid marker   ]   the callout.ping and callout.marker rows
         [World marker  ]                    the callout.worldMarker row (R8-QC1), left column
         [Macro                           ]   the callout.macro row (QC-8), a multi-line box
                                              across both columns
         [Cooldown      ]                    the callout.cooldown row (QC-3), left column
         Icon                                 the chooser's label
         [icon] [Choose icon…] [x] Icon color the icon as drawn, the button, the color swatch
         ------- What it sends -------         each action's line and bytes, or why it is
                                              skipped, the macro's bytes, and any lock
         (a gap)
         [Save          ] [Cancel        ]
         the line that names a field Save refused
```

- **Macro (QC-8, #8).** The last action baked: a multi-line box (AceGUI's `MultiLineEditBox`, four lines
  tall, its Accept button hidden) under World marker, across both columns, bound to the draft's
  `macro` as typed (Enter starts a new line; a box with no line in it is no macro). Save stores it
  cleaned through the seam (`Bake.CleanMacro`: blank lines and stray spaces dropped) and refuses a
  macro whose lines alone pass 255 bytes, naming the Macro field. What it sends lists its lines under
  *Runs this macro:*, or why it is left out (*No macro: Too long to send with its other actions.*,
  with its bytes against what the other actions leave). Nothing in it is filled in.
- **Cooldown (QC-3, #3).** The `callout.cooldown` member row's dropdown, alone in the left column
  under Macro: *Profile default* (`-1`, stored as `false`: the General page's Callout
  cooldown), *None* (`0`) and 1, 2, 3, 5, 10, 15, 20, 30, 45 and 60 seconds. Bound to the draft like
  Ping and Raid marker; Save writes it through the seam with the other fields.
- **The Text box (QC-1, #1).** One multi-line box (AceGUI's `MultiLineEditBox`, four lines tall, its
  Accept button hidden), one wording per line: the first line is the callout's `text`, each further
  line one of its `variants`, and blank lines are dropped (`Variants.Split` / `Join`). Enter starts a
  new line, so what is typed reaches the draft as it is typed and redraws What it sends alone. Save
  checks each wording as the text is, against the 255-byte cap on its own (a refusal names
  `Text, line N`), at most ten wordings, and writes `variants` with `Variants.Set` in the same act.
  What it sends lists every wording when there are two or more.
- **The layout.** Two columns, each the library's button-pair width (`Helpers.BUTTON_PAIR_REL` of
  the body, the width `InlineButtonPair` gives Save and Cancel, options-ui-§8), with the whole pixels
  the pair leaves (8 px) as the gutter between them: Name and Channel, the icon with Choose icon…
  and the clear mark, and the swatch, Save (left, since 2026-10-22) and Cancel each fill one, so their outer edges meet the Text box's and the What it sends rule's,
  and the right column starts at the same place on every line. The pair keeps its width; the popup
  only puts the gutter between its two buttons. The fields are
  drawn by the library's field maker (`RenderField`) into the popup's own lines, not by
  `RenderRows`' half-and-half lines, so the gutter exists. AceGUI draws an EditBox's box and a
  Button's art 2 px in from the widget's edges, so 2 px in is where every visible left edge sits:
  each field's label is moved 2 px in, the Channel dropdown's art 2 px left, the icon 2 px in, the
  What it sends rule 2 px in from both sides (AceGUI's Heading draws it 3 in), and the preview and error
  lines 2 px in. Every anchor the popup moves is put back when AceGUI takes the widget back (an
  `OnRelease` callback per widget), so a pooled frame reaches another addon as AceGUI made it. The
  What it sends heading (*Preview* until item 020, QUI-L08: the Groups page's term for the same
  line) keeps a section's gap above it (`O.Section`'s 10 px): the fields are drawn by hand, so the
  popup asks for it with `O.Section(ctx, label, { gapAbove = true })` (LibKa0s v1.129.0, #127).
- **The six actions** (QuickComms#15, #16, #17, #18; the Macro QC-8, the world marker R8-QC1). A callout
  holds up to six actions, one of each kind, and one press runs them all, in a fixed order: the Line, the
  emote, the ping, the marker, the world marker, the macro (`Bake.BakeActions`). The Channel dropdown sets the Line's channel; it lists **Emote** (`emote`, a
  custom `/e` line from the Text box, locked as Say is) and, last, **None (no chat line)** (`gameEmote`,
  the kind a game-emote callout has always stored, relabeled by D10), which hides the Text box: the
  callout then sends no chat line, only its other actions. **Emote (optional)** is one of the game's
  own emotes beside the Line. **Ping** (Attack, Warning, On my way, Assist) and **Raid marker** (*None*,
  `-1`, stored as `false`; *Clear mark*, `0`, QC-23, which takes the target's mark off; then star to
  skull) act on your target. **World marker** (*None*; *Clear all*, `0`, `/cwm`; then `/wm` 1 to 8, each
  drawn as its marker's art) puts a marker on the ground where the player clicks. Save needs at least
  one action (*This callout has no action.*).
- **The emote picker.** The **Emote (optional)** dropdown (owner, 2026-11-13; it was a search box)
  shows the picked emote's command, or *None*. Its button opens the library's cascading menu
  (`W.ContextMenu`) in place of a flat list: *None*, a rule, then the client's emotes A to Z
  (`Emotes.Tree`, `modules/Emotes.lua`). The top level is letters, adjacent letters packed into at
  most 10 runs (`A`, `B–C`) and a letter never split; a run with more than 15 emotes opens a level of
  at most 10 ranges named by their ends (`Ba–Bl`), cut again while a range is over 15, so no level of
  levels has more than 10 rows and no level of emotes more than 15. A speech emote is marked
  *(voice)*, since it also plays a sound; the picked one is ticked. A pick sets the draft's `emote`;
  a Name that is empty, or still the previous pick's command, takes the new command; *None* clears
  it. The line it sends is the client's own localized command for the token, never typed text, and a
  command the chat parser runs as something else first (`/shout`, which is Yell) is never offered. A
  stored token this client lacks shows as *TOKEN (not on this client)* and drops only the emote,
  saying why; the other actions still bake. The menu is the library's one shared menu, so the popup
  closes it (`W.CloseMenu`) whenever it closes.
- **No Icon box.** The icon is chosen only with the chooser; the draft still carries it as a
  texture path or id, Save writes it to `callout.icon`, and that row still answers `/qc`.

- **The draft.** The popup edits a plain copy of the callout's fields (name, text, channel, emote,
  ping, marker, world marker, macro, cooldown, icon), its further wordings (`variants`) and its icon's
  glyph color (blank for Add: a Line on the default channel and no other action). Choose icon… opens the icon browser over the popup; its Choose writes the
  draft's icon and color, the clear mark empties both, and the swatch writes the draft's color.
  An icon that is no glyph drops the draft's color. Every control writes the draft, never the
  profile, and What it sends bakes the draft, so it follows each edit before anything is saved. The
  Name box commits to the draft on Enter (or its Okay button), and is no save box: the editor's own Save is the save
  (options-ui-§36), so its row carries `saveBox = false` and the library draws a plain box, where a save box would
  read *Saved* on a draft nobody saved. What a box shows that Enter did not commit is taken into
  the draft before any other draft write, before a seam write's refresh and by Save, so clicking
  Save commits it and a pick never wipes it.
- **The token glyph.** The library catalog's `info` mark, right of the Text label, as tall as the
  label's letters (its font's size, 10 to 12 px) and vertically centered on it. Its tooltip lists every token the
  draft's channel offers, one line each (`Settings.Callouts.TokenHelp`), read when it shows, so it
  follows a channel picked since: `{group1} … {group8}` is one line, only when the channel can
  resolve to Raid, and `{spell:ID}` is last. Tokens are typed into the text; nothing inserts them.
  The glyph is kept on the Text box's frame and reused, re-anchored on every render, and hidden
  when the box is released (an `OnRelease` callback, the library's landing-logo pattern), so a
  frame AceGUI hands to another EditBox never shows it.
- **Save** checks the draft with the member rows' own validators, one check per field (the name;
  the Line's text and its length in bytes as the bake counts it, with the channel's prefix and
  each live token's nominal bytes (`Bake.DraftLength`), only when Channel is not None; the emote, *Pick an emote
  from the list.*; the ping; the marker; at least one action; the channel; the icon, the icon's
  color). Channel None writes `text = ""`, since the hidden box keeps nothing; every other action is
  kept beside the Line. A field that fails keeps the popup open and names the field
  (an icon that is no texture names the chooser: "Icon: … Click Choose icon… and pick another.");
  otherwise Save writes one act (`Library.Batch`): for a listed callout, each field that differs
  from the copy taken when the popup opened, through the seam by id; for Add,
  `Library.CreateCalloutIn` at the end of the group. Then the popup closes.
- **Cancel**, the close X and Escape drop the draft and write nothing; so do the settings window
  hiding, a profile change, the stand-down, and the callout or its group ceasing to exist (a `/qc`
  write under it), after which a late Save writes nothing. An icon browser opened from
  the popup closes with it, as Cancel.
- **Fully modal:** a full-screen click-catcher in the `FULLSCREEN` strata covers the settings window, so
  the page underneath cannot change while a draft is open. Only one popup exists. The Comms
  Dial shares `FULLSCREEN` (#14), in a band of levels far under the popup's, so an open preview dial's
  hub (its dot and pointer, raised over the dial's header by level) draws under the popup, not over it
  (QC-06). The pads are `DIALOG`: they draw over the settings window where they overlap it, and under
  the popup.
- **The skin.** The window wears the skin this addon wears (General > Skin, `core/SkinSetup.lua`),
  EllesmereUI's look included when the skin source is EllesmereUI; Quick Comms's own EllesmereUI
  bridge is retired, and EllesmereUI is reached only through LibKa0s-Skin-1.0's `eui` source.

## The icon browser

Where an icon is picked, opened by Choose icon… (or a click on the icon) in the callout popup and on
a group's General tab. It is not a page. Since LibKa0s v1.86.0 the browser is the library's
(LibKa0s-IconBrowser-1.0, promoted out of this addon; its document is LibKa0s
`docs/api/IconBrowser/version-1.3.3-docs.md`), and `settings/IconBrowser.lua` is the adapter that holds
it through the major's lease (`IB.Lease`, `B.Lease()`, RV124A-QC) with this addon's spec and keeps `Settings.IconBrowser`'s surface; what follows is unchanged for
the player. Its window is the popup's (Blizzard's `SettingsFrameTemplate`, titled "Quick Comms",
its close X, the gold header), 560 × 594, with its own full-screen catcher in the popup's
`FULLSCREEN` strata, above the popup and the popup's catcher by a band of levels of its own
(`LAYERS.LEVEL.MODAL_OVER`, far over the popup's `MODAL`, handed to the library as `spec.layers`): it
is modal to whatever opened it. `FULLSCREEN_DIALOG` stays above it for
its pull-outs, the color picker and the Wowhead link window. Only one browser exists,
built on its first open. It wears the popup's skin.

```
window   the settings template's window, in the skin, titled Quick Comms       (its close X)
header   Choose an icon, the gold rule under it
tabs     [ Markers ][ Game icons ][ Glyphs ]   (the library's tab strip)
toolbar  Game icons: Show (All / Spells / Items). Glyphs: Show (All / Open Iconic / Phosphor /
         Game-icons), then Icon color (the swatch). Then the search box (narrower on
         Glyphs; a magnifier inside its left edge, a clear mark at its right while it holds
         text). At the right, how many icons the tab holds, or "N of M icons" while a search
         narrows it.
grid     12 × 7 icons and a scrollbar, 10px under the toolbar; the mouse wheel scrolls it
hint     Game icons only: the search hint and Copy wowhead.com/icons, in a box under the grid
footer   the selected icon (a glyph in the color) and its name, then Choose and Cancel
```

- **Markers**: the eight raid target markers. **Game icons**: every
  icon the macro icon selector offers (the loose lists and then `GetMacroIcons` for spells, the
  same for items, through the library's `MacroIcons`), as texture ids, each once, filtered All / Spells / Items; until the client has
  loaded its own icon list the tab says so, and the list is read again on the next visit. **Glyphs**:
  every icon of the LibKa0s catalog (the library's `Glyphs`, about 5,800 marks in three sets: Open Iconic,
  Phosphor `ph:`, Game-icons `gi:`), named from its catalog key without the set's prefix
  ("arrow-circle-down" reads "Arrow circle down", "ph:arrow-up" "Arrow up"; the curated glyphs keep
  their localized labels), filtered All or one set (the sets read from the catalog's `ICON_SETS`; each open
  starts on All, a tab switch keeps the choice). A glyph's tooltip adds its set's name, and a
  Game-icons mark its author ("Game-icons, by Lorc", as CC BY 3.0 asks; README `## Credits`). Each
  set's list is built once for the session, so a keystroke re-filters it without rebuilding it.
- **The grid is virtualized**: 84 cells are built once and re-dressed from the tab's list as it
  scrolls, so the thousands of game icons cost no more frames than a short tab.
- **Search**: the box filters the shown tab as you type, not case-sensitive, as plain text (`%` or
  `[` is a letter): Markers by name; Glyphs by catalog key or shown label (`arrow-circle` and
  `arrow circle` both find "Arrow circle down"); Game icons by the texture id's digits (a texture
  path the macro list gives, by its file name). The results show from the top; with nothing matching
  the grid says "No icon matches your search.". The text lasts the session: a tab switch and a later
  open keep it (the box shows it) and filter again, and the clear mark empties it. A stored icon the
  search hides stays selected in the footer. Tooltip: "Markers by name, glyphs by name, game icons
  by texture id. Not case-sensitive."
- **The Wowhead hint** (Game icons only): the client has no API that names a game icon from its file
  id, so the tab searches by id alone and says so: "Search by texture id. To find an icon by its name
  (e.g. ability_cheapshot), look it up on Wowhead and type its id here." Its button, **Copy
  wowhead.com/icons**, shows `https://www.wowhead.com/icons` in a small copy window (the library's
  `CopyWindow`: `QuickCommsIconLinkWindow`, titled "Quick Comms:
  Wowhead icons", 420 × 120, over the browser), selected for Ctrl+C; the game cannot open a web
  page. It closes with the browser; Escape with its box focused closes it alone.
- **Pick**: hovering an icon names it (its label, or "Texture id N" for a game icon); a click selects
  it (gold behind it, named in the footer); a double-click or **Choose** chooses it. The stored icon
  is preselected, and its tab opened and scrolled to it. No icon, or one no tab lists (a seeded
  set's spell icon, a typed texture path), opens Markers, the first tab, with nothing selected: no
  cell could show such an icon selected, and Choose waits for a click.
- **Icon color**: the swatch opens Blizzard's color picker (above the browser); every glyph in the
  grid and the footer is drawn in the color. Choose hands a glyph its color (white is none) and any
  other icon none.
- **Cancel**, the close X and Escape close it and change nothing. Escape over the popup closes the
  browser only: the popup's own Escape entry is taken out while the browser is open and put back
  after it closes. It also closes as Cancel when its opener closes (the popup), the settings window
  hides, the profile changes, the opener's group or callout is gone, or on a stand-down.
- **Combat**: the library's combat cover lies over its page, as over every settings page, and Choose
  is refused with one line; nothing is written in combat.

## Pad

`settings/Pads.lua`, one pad at a time.

```
band     [ Pad v (picker) ][ New pad ]
strip    [ General ][ Groups ][ Layout ][ Window ][ Header ][ Section titles ][ Buttons ][ Icons ]
General  Name, Enable this pad, Visibility (visibility, fade and faded opacity, under its heading),
         then, while this character has the pad closed with its X, a hint and Show this pad
         (AF-STRIP-QC: one of the X's three ways back, with /qc show and the launcher's Show
         window), then Unlock (or Lock) all pads and Delete pad…
Groups   Show groups as, then Add group (the top-level groups the pad does not hold: a group
         inside another shows with it), then the pad's groups as a drag-to-reorder list with a
         remove glyph (its priority order; it takes the group off the pad and asks nothing)
Layout   Shape and size (orientation, grid columns, growth direction, button style, pad scale, button
         spacing; a button's label runs to its right edge, or to the padlock on a locked button:
         no channel letter there, the button's tooltip names the channel), then Position: X and Y
         and Reset this pad's position
Window          the pad itself: Background (Background color) and Border; no font
Header          the pad's top row, the one that names the situation ("Quick Comms: World", M+, Raid): Size
                (Header height (px)), Font (face, size, color with Use class color, flags, shadow),
                Background (its color with Use class color) and Border (style, thickness, color with
                Use class color), the blocks composed by the options library (options-ui-§16, §17),
                each under its own heading
Section titles  each section title's row (the gold group titles): Size (Section title height, 0
                automatic), Font, and the Background and Border of the band behind each title
Buttons  the buttons themselves: Size (Button width, Button height with 0 automatic), Font (the
         labels: face, size, color with Use class color, flags, shadow), Background (the button's
         Background color with Use class color), Border (the composed block), Button glow (Show
         glow, Glow style, Glow color with Use class color) and Shine (Shine look, Shine strength (%), Shine
         color, Bloom color A and B, each color with Use class color)
Icons    the buttons' icons (B9): Size and crop (Icon size, Zoom), Color (Desaturate, Icon opacity,
         Icon color with Use class color), Border (the composed block: Show border, style, thickness,
         color with Use class color), Icon glow (Show glow, Glow when, Glow style, Glow color with Use
         class color, then Glow X offset and Glow Y offset, always drawn), then the selected Glow
         style's knobs under its heading (none while the glow is off)
```

Item 020 (2026-10-24) reordered and relabeled this page, and changed no setting. The strip runs
outside in, Window, Header, Section titles, Buttons, Icons (QUI-L09; Header and Section titles were
*Pad header* and *Section header*, QUI-L10). Every styled tab runs its blocks Size, Font, Background,
Border, then effects, and labels its swatch *Background color* (QUI-L12; the Buttons tab's
background block was headed *Color*). The Buttons tab's glow is *Button glow* and the Icons tab's
*Icon glow*, which also holds the two glow offsets (no Offset heading; QUI-L13, L14). The Buttons
tab's Glow style tooltip ends "Drawn at the default knobs on Pad > Icons." (a location string since
the settings rework of 2026-12-09). General's *Enable this pad*
was *Enabled* and *Faded opacity* was *Faded alpha* (QUI-L-new3, L-new1); *Unlock all pads* / *Lock
all pads* (the master lock, the same switch as Lock frame on the General page > Master controls) was
*Unlock pads* / *Lock pads* (QUI-L15). On Groups, *Add group* (was *Add a group*, below the list) sits
above the list, as the Callouts tab's add controls do (QUI-L07). On Layout, *Pad scale* and *Button
spacing* were *Scale* and *Spacing*; Pad scale's tooltip says it is multiplied by Master scale on the
General page > Master controls (QUI-L36). The settings rework of 2026-12-09 headed Layout's six shape
rows *Shape and size*, so no multi-row run leads the tab unheaded (options-ui-§7).

The skin (QC-03, 2026-10-29, the skinning rollout): every Font block (Header, Section titles,
Buttons) ends with **Use the skin's font** (`<block>.fontFromSkin`) and every Border block (Window,
Header, Section titles, Buttons, Icons) with **Use the skin's border** (`<block>.borderStyleFromSkin`),
both composed by the options library and on by default. While one is on, its picker (*Font*, or
*Border style*; on Icons *Border style* and *Border thickness*) is grayed out and shows the skin's
value, and the stored pick comes back when it is turned off. The full skin (LibKa0s v1.85.0, cause
D7) adds a *Use the skin's color* row after every color swatch, *Use the skin's shadow* after Font
shadow, *Use the skin's texture* after a button's Background and *Use the skin's shine* after a Shine
color, each on by default; a swatch is never grayed and keeps its value (options-ui-§17), and the row's
tooltip says it is not read. A Border block's companion now governs the thickness too (the composer's
`fromSkin = "bar"`), and the Hub border's color row the hub's rim size. Sizes stay
live either way. On Icons the box is grayed while Show border is off. Schema step 10 turned them on
once on every stored pad ([schema.md](schema.md)). The Font and Border pickers are the
library's `Ka0sMedia_Font` and `Ka0sMedia_Border`, which the skin paints, each row previewing its face
or border (LibKa0s v1.83.0; the only media picker since v1.84.0). A Font block's flags
lead with **From skin**, the default: the Skin tab's Font outline decides, and a picked flag wins.

Header, Section titles and Window were one Window tab until 2026-10-20 (the Look tab before
that); the owner split it into three, each under its own headings. The third was Main window, with
Visibility, Fade and Faded opacity, until the owner moved those to General and renamed it Window
(2026-10-20); the Buttons tab was the Chip tab until then, and its rows were `pad.chip.*` until the internal
rename to `pad.button.*` (2026-10-20; no migration: profiles are reset). The options library orders a page's
tabs by each group's first row (options-ui-§13), so the three tabs' rows sit after Layout's and before
the Buttons tab's in `settings/SchemaMembers.lua`; General's Visibility rows sit after Name and
Enabled, so General stays first. Window's and the Visibility rows keep their `pad.look.*` paths; Header's
are `pad.header.*`, Section titles' `pad.section.*`. The Header defaults are the owner's
(2026-10-20): 24 pixels tall (it
was 18), Ka0s Prototype at 16 points, gold, with its shadow and the skin's outline (From skin), over no background and no edge
(its edge color white, for when a thickness is set). The header's text starts at the section titles' left
edge (`PadLayout.PAD`) in every growth direction; the LOCKDOWN tag and the stale hint take the
header's face, size, flags and shadow and keep their own red and gray. The minimize mark is the
library's stock art (MIN-QC), painted in the skin's colors like the lock beside it. The section titles take the Section titles tab's Font block (it
was the Window tab's Section titles block, `pad.look.font*`); by default (the owner's, 2026-10-20) 12
points, gold, with their shadow and the skin's outline. Section title height 0 is automatic, the height a title row
always had (grown with its font); above 0 every title row is that tall, its text centered in it. The
tab's Background and Border draw a band behind each title across its row (a packed child's title: its
block's width, as its right-click frame), with the text kept clear of the edge; by default there is
none, and the text sits on the titles' left edge as before.

The Buttons tab's rows are `pad.button.*` (settings/SchemaMembers.lua). Button width moved there from Layout
(`pad.layout.width` is gone). Button height 0 is automatic, the height a button always had (grown to hold
its font and its icon); above 0 a labeled button is that tall, never shorter than its icon and 4 pixels
beside an icon. An icon-only button stays square around its icon whatever the size says. The button's edge
is drawn on a plain child laid over it, so it never hides the icon or label; its glow (off by default)
is LibCustomGlow's effect around the whole button in one of the Icons tab's four styles, at that tab's
knob defaults, on its own key beside the icon's glow, always on while enabled. The Buttons defaults are
the owner's (2026-10-20): a #3F3F3F body at 25% opacity, a flat 1-pixel #3F3F3F edge at 10% (#EAEAEA until 2026-10-22) (Border
style None is no border art, so the thickness draws a plain line), the small white label, the
automatic height. Those are the stored values, drawn with their *Use the skin's ...* boxes unticked; ticked,
the default, Ka0s Default draws the fuller button the owner ruled on 2026-11-01 (`qc.btnBg`, `qc.btnEdge`,
`qc.btnTexture`, `core/SkinSetup.lua`). The Icons tab's Icon size defaults to 16 on a pad (an icon-only button is 24 square).
Glow style is
grayed out while the glow is off; the color pairs never are.

Shine strength is the skin's while *Use the skin's shine* is ticked (55 in every skin, `qc.btnShineStrength`,
`qc.sliceShineStrength`), and its row grays out and keeps its value; unticked, the stored value draws.

The Shine heading (shine overlay, 2026-10-21) follows Button glow: `pad.button.shineLook|shineStrength` and the
pairs `shineTint`, `shineBloomA`, `shineBloomB` with their Use class color boxes. Shine look is None,
Gloss cap, Gloss fade, Glass orb, Frosted glass, Fluid glass, Bevel or Rim light (a pad starts on Gloss fade, a dial on Glass orb;
owner, 2026-10-22): one overlay over the whole of every button (`NS.Shine.Apply`; owner, 2026-10-21: the plate, the icon and the label's chip,
whatever the Button style), in three pieces so a wide button keeps the look's thin edges and an
icon-only button is the art whole, above the icon and below the padlock, the label, the send flash and
the hover.
Shine strength (0 to 100, step 5; default 80 on a pad, 85 on a dial) is its opacity and Shine color colors its light (its shade
stays dark). Strength and Shine color are grayed out at None; Bloom color A and B (pink and mint) color Fluid
glass's two blooms and show only under it, through `shownWhen` (options-ui-§22). Each pad keeps its own; the Dial page's
Wheel tab has the same heading for a dial.

The Icons tab's rows are `pad.icon.*` (settings/SchemaIcons.lua). Every color pair sits on one line and is
never grayed out; Border style and thickness are grayed out while Show border is off or Use the skin's border is on; Glow when, Glow style
and the offsets while the glow is off, and the offsets also under Button, which ignores them. The
offsets sit right after Glow color, under Icon glow, and always show. A style's knobs (Pixel border, Auto cast sparkles, Button
(rotating rays), Proc (flipbook)) show only while Glow style picks that style, grayed out while the glow is
off (options-ui-§22, *Hidden is not disabled*; LibKa0s#67): each row carries `shownWhen`, so the library drops
it, heading included, and re-renders the page once on the next frame when the style changes. The rows stay
in the schema, so Defaults and `/qc set` still reach every knob. The Dial page's Icons tab does the same.
Glow when is Always, On hover or After sending (1.5 s from the send result; a dial closes on the send,
so its wedge glows for 1.5 s from the next open, if that comes within 5 s). The page's Defaults puts the
Window, Header, Section titles, Buttons and Icons rows back too, and its tooltip names every
tab it reaches, in strip order since the settings rework of 2026-12-09: "Put the selected pad's
visibility, groups-as, layout, window, header, section titles, buttons and icons back to their
defaults, and turn it on. Its name, groups and position are kept." (QUI-L18).

X and Y write the whole `pad.point` row, the same one the drag strip writes; a drag on screen
updates the boxes. A new pad holds the seeded sets the profile still has as top-level groups, in
shipped order.

## Dial

`settings/Dials.lua`, one dial at a time.

```
band     [ Dial v (picker) ][ New dial ]
strip    [ General ][ Groups ][ Layout and animation ][ Wheel ][ Paging ][ Text ][ Icons ][ Ring map ]
General  Name, Enable this dial, a gray line ("Set this dial's key on the General page >
         Keybindings. A dial's key follows its place in the dial order."), then Delete dial…
Groups   Show groups as (Categories or Flat), then Add group (top-level groups only), then the
         dial's groups as a drag-to-reorder list with a remove glyph (its priority order, spec §7;
         it takes the group off the dial and asks nothing)
Layout and animation
         Shape and size (slices per ring, Auto by default; ring radius; then slice spacing alone),
         Position (open at, X and Y and Reset this dial's position), then Open and Close (each
         Style, Duration and, on Slide, Direction)
Wheel    Slices (Slice color, the slices' fill; Highlight color, the hovered slice's fill), Shine
         (Shine look, Shine strength (%), Shine color, Bloom color A and B), Hub (Hub style, Hub size,
         Backdrop color), Hub border (Hub border thickness, Hub border color), Hub circle (Circle
         size, Line thickness, Circle color) and Pointer (Show pointer, size, offset, color), each
         color with Use class color
Paging   a paged ring's row under the dial: Page row (Distance below labels), Arrows (size,
         spacing, arrow color, arrow background color), Page indicator (dot size, current page width,
         dot spacing, current page color, other pages color), Indicator border (dot border
         thickness, dot border color) and Indicator background (Show indicator background, Background padding,
         Indicator background color), each color with Use class color
Text     Slice labels (Show slice labels, label offset, then the labels' Font block: font, size,
         outline, color, Use class color, shadow; grayed out while slice labels are off), Group
         labels (Show group labels, the ring's title above the dial, then its Font block, grayed
         out while off) and Tooltip (side, offset); each Font block ends with Use the skin's
         font (`dial.label.fontFromSkin`, `dial.title.fontFromSkin`, on by default: the face is
         the skin's while ticked, QC-03)
Icons    the slices' icons, as the Pad page's Icons tab, under Size, offset and crop: Icon size |
         Icon offset, then Zoom (a slice's border is a round ring, never wider than the slice, and
         follows the skin's icon border while Use the skin's border is ticked; its
         icon size, up to 128 or 0 automatic, keeps the slice's own size)
Ring map each ring as the current or previewed situation builds it, slice by slice
```

Item 020 (2026-10-24) reordered and relabeled this page, and changed no setting: Wheel is *Layout*,
the Pad page's name for the same tab (QUI-L22); Slice labels and Group labels are one *Labels* tab
under two headings, with Tooltip last (QUI-L19); Preview is *Ring map* (QUI-L08), since "Preview"
names the drawn previews; the Slice gap moved from its own Gap heading on Slices to Layout, beside
the Auto count it feeds, and Open at to the top of Position (QUI-L21); Slices' Background and
Highlight headings are one *Colors* heading (QUI-L23); Hub splits into Hub, Hub border and Hub circle,
each size beside its color (QUI-L24); Paging's Position heading is *Page row*, its Offset *Distance
below labels* (QUI-L25), and Page indicator splits into Page indicator, Indicator border and Indicator
background, the padding beside its toggle (QUI-L26); Icons heads its first block *Size, offset and
crop*, Icon size beside Icon offset (QUI-L27). *Slices per ring* was *Wedges per ring*, *Show slice
labels* was *Show labels* and *Enable this dial* was *Enabled*; the Dial page's tooltips say slice for
wedge (QUI-L35). Add group moved above the list (QUI-L07), and General's gray line points at the
General page > Keybindings, with no key box and no readout (QUI-L29).

The settings rework of 2026-12-09 took the strip from ten tabs to eight, under options-ui-§13's
ceiling, and changed no setting. Slices and Hub are one *Wheel* tab, the wheel's paint under six
headings, and the slices' *Colors* heading is *Slices*, since "Colors" alone was ambiguous beside the
hub's colors (P1). The Animation tab's Open and Close headings joined Layout, which is now *Layout and
animation*, so how the dial opens sits beside where it opens (P2). The geometry rows lead under a
*Shape and size* heading (P3), and Labels is *Text* (P4). Tooltip stays last on Text (QUI-L20) and
Ring map stays a tab (QUI-L33).

- **General:** Name and Enable this dial are the `dial.name` and `dial.enabled` rows; Delete dial… asks first and keeps the dial's groups and
  callouts (the key belongs to the place, so the dial that moves up takes it).
- **Groups:** Show groups as is `dial.mode` (Categories or Flat). The list is the dial's priority
  order; Add group appends one. A dial opens straight on its one active group's ring, or on the
  ring of its active groups when there are several (the dial rework, 2026-10-21, retired the Groups
  page's Open the dial on this group and Skip on the dial in content, and with them this tab's
  three-rings-deep warning: a battleground's node callouts now sit three rings deep by design,
  since In Group is active beside the map's set).
- **Layout and animation > Shape and size and Position:** Slices per ring is `dial.slices`: Auto (0, a new dial's default) gives each page one
  wedge per item from N, clockwise, evenly spaced (owner, 2026-10-22; from W since the dial polish
  before): one is the whole disc, its icon at N; two are halves, N and S; three are thirds, N then
  120 and 240 degrees; and so on, up to 12, and fewer
  when the icons no longer fit their slices at the icon reach (the Slice spacing counted; 128-pixel icons
  at radius 100 hold about four a page); or a fixed 4, 6, 8 or 12, from N: a fixed 4 places one
  item N, two N and S, three N, E and S, four N, E, S and W, and a fixed 6, 8 or 12 fills its places
  from N clockwise, the rest drawn empty (never lit, never clicked). The gap never changes a fixed count.
  A ring that holds rings takes at most 8 either way, a battleground node set's included (its own
  callouts one wedge first, then its nodes A–Z). A ring with more items is paged: two arrows under the dial (dimmed at an end, no wrap), the
  Left and Right arrow keys (bound only while a paged ring is shown) and the mouse wheel turn its
  pages; under them a gold pill marks the page shown and a gray dot each other page, and each arrow
  is a round plate in the slices' fill with a chevron, dimmed at an end. Ring radius is `dial.radius` (70 to 180
  pixels, default 120 since 2026-10-22, 100 before): the wedges' distance from the middle; the disc grows with it, keeping 20
  pixels between a wedge's edge and its own. Slice spacing (from the Slices tab, item 020) is
  `dial.slice.gap`, below. Open at is `dial.openAt` (its place or the cursor), the first row under
  Position. X and Y write the whole `dial.point` row; a refused offset says why and stays in the box, not saved. There is
  no depth control (owner ruling R5).
- **Text > Slice labels** (the Labels tab until the dial polish, 2026-10-21, then its own Slice
  labels tab until item 020 merged it back into Labels, named Text since the settings rework of
  2026-12-09; the `dial.label.*` paths kept): Show slice labels is `dial.label.show`: each wedge's name, drawn wholly outside the disc (off
  shows the icons alone; the tooltip still names them). Label offset is `dial.label.offset` (0 to
  300 pixels, 0 automatic: 4 pixels past the disc, 2 until 2026-10-22), each label's distance from the middle; the ring's
  title and the page row move out with it, and it grays out with the font. The Font block is composed by the options
  library as the Buttons tab's (`dial.label.font|fontSize|fontColor|useClassColorFont|fontFlags|fontShadow`;
  defaults white Ka0s Prototype 12 with its shadow, `PadDefaults.DialLabel`), grayed out while Show
  slice labels is off. A bigger font lifts the ring's title and drops the page row to clear the labels.
  Under the tab's last heading, Tooltip, Tooltip side is `dial.label.tooltipSide` (Beside the dial,
  `right`, the default: right when it fits, else left; Beside, prefer left, `left`; Above and Below were
  retired by AD-92-QC, migration step 21) and Tooltip offset `dial.label.tooltipOffset` (0 to 80 pixels,
  default 0; 8 until step 21): every dial tooltip (a wedge's, a page arrow's, the hub's Why is this
  showing?) opens beside the whole dial, its top level with the hovered element, the standard 2 pixels
  plus the offset past the drawn dial: the disc, its widest label, its ring title or its page row, whichever
  reaches furthest (standalone-windows, *Tooltip placement*). The offset is a player's nudge, as Multi
  Meters keeps its tooltip offset (owner ruling of wave C, 2026-11-17, applied here by inference).
- **Text > Group labels** (dial polish, 2026-10-21; its own tab until item 020): Show group labels is `dial.title.show` (on by default):
  the ring's title above the dial ("Solo", "Comms Dial"). Its Font block is composed as the
  slice labels' (`dial.title.font|fontSize|fontColor|useClassColorFont|fontFlags|fontShadow`;
  defaults gold Ka0s Prototype 16 with its shadow, `PadDefaults.DialTitle`), grayed out while off; the
  title is measured with its own line height, so a bigger font lifts it and the tooltip above it.
- **Icons:** Icon offset (a row of the geometry tab, then named Wheel, until the dial polish, 2026-10-21; `dial.iconOffset` kept) sits
  beside Icon size under Size, offset and crop (it led the tab under Size and crop until item 020): 0 to 250 pixels, 0 automatic, the icons' own distance from the
  middle, the disc keeping its size. Automatic keeps each icon in the same place in its slice at any
  ring radius (owner, 2026-10-21): the share of the band from the hub's edge to the disc's edge that
  the ring radius takes at 100 (the radius itself there; about 113 at the default 120, about 126 at 140, 133 at 150,
  152 at 180). Icon size (0 = automatic) reaches 128 on a dial (a pad's stays 40, with no
  automatic): a game icon is 64-pixel art, so past 64 it is upscaled and softer; at the default ring
  radius icons past about 70 pixels crowd their neighbors, and at 128 a ring wants a radius near 180.
  0 (a new dial's default) is automatic: 48 at the default radius, 0.4 of the radius (owner,
  2026-10-22; 28 at 70, 40 at 100, 60 at 150, 72 at 180), held under a fixed wedge count to the slice's arc less the Slice spacing, and within
  16 to 128; a value typed under 16 that is not 0 is 16. The rest is the Pad page's Icons tab.
- **Wheel > Slices and Shine** (the Slices tab from 2026-10-21 until the settings rework of
  2026-12-09; its Slices heading was Colors): each heading's colors are composed swatch pairs with Use
  class color. Under Slices, Slice color is `dial.slice.background`, each slice's fill (dark, as the
  disc was). Slice spacing (*Slice gap* until the settings review of 2026-12-30), on Layout and animation since item 020, is `dial.slice.gap` (0 to 20 pixels, default 0; the dial
  polish, 2026-10-21, retired the Border heading): each slice moves out along its middle line and shrinks so its outer edge stays on the
  disc and a clear strip that wide parts it from its neighbors (one slice has none). Highlight color is
  `dial.slice.highlight`, the fill the slice the cursor points into takes (gold, faint), anywhere on
  the disc outside the hub's circle, moving with its slice; a click anywhere in a used slice, the
  hub's edge to the rim, sends it, and a click inside the hub's circle goes up a ring or closes (a point in a gap belongs to the slice whose bearing it is in).
  Shine (shine overlay, 2026-10-21) is `dial.slice.shine*`, the Buttons tab's heading for the dial's
  slices, with the same looks, range and gray-outs and its own defaults (Glass orb at 85): each slice takes its own copy of the look,
  placed and turned with its fill (so it follows the gap and every slice count), under
  the slices' icons. Each look is the spec's "Dial slices": whole-disc art, Glass orb's bead and Fluid
  glass's blooms are cut to each slice with a mask, the bead kept round at every slice count, with no
  specular dots; Bevel raises every slice the same way, in the slice's own frame (owner, 2026-10-21). A
  dial's look and a pad's are separate settings.
- **Wheel > Hub, Hub border, Hub circle and Pointer** (the Hub tab from the dial polish, 2026-10-21,
  until the settings rework of 2026-12-09 merged it into Wheel after Shine; the paths are kept, so
  saved settings are untouched). Hub, Hub border and Hub
  circle are `dial.hub.*`, each sub-part's size beside its color: Hub style (Solid circle, the default; Hollow ring; Target, a ring with a dot; Rimmed
  disc, a filled circle on a rimmed backdrop), Hub size (24 to 80, default 32 since 2026-10-22: the backdrop's width,
  where the slices and the pointer start), Circle size (4 to 60, default 24), Line thickness (1 to 6,
  grayed out unless the style draws a ring, under Solid circle and Rimmed disc), Backdrop color, Hub border thickness (0 to 6, default 1; Rimmed disc
  always draws one), Hub border color and Circle color, each with Use class color; the circle
  brightens while the cursor is on the hub. Pointer is
  `dial.slice.pointerShow`, `pointerSize` (10 to 48, default 24), `pointerOffset` (0 to 150, default 24, 0
  automatic: just outside the hub) and `pointerColor`: the chevron that turns toward the cursor
  (`ph:caret-up`), grayed out while Show pointer is off. The hub and the pointer always draw over the
  slices.
- **Paging** (2026-10-21): a paged ring's row under the dial. Page row's Distance below labels is
  `dial.page.offset` (0 to 80 pixels, default 6) under the labels. Arrows: Arrow size `arrowSize` (12 to 48, default
  24), Arrow spacing `arrowGap` (0 to 60, default 10) from the indicators, Arrow color `arrowColor`
  (the chevron, gold) and Arrow background color `plateColor` (the round plate, the slices' fill). Page
  indicator: Dot size `dotSize` (2 to 20, default 8; the pill's height too), Current page width
  `pillWidth` (2 to 60, default 18; the dot size makes it a plain dot), Dot spacing `dotGap` (0 to
  30, default 6), Current page color `currentColor` (gold) and Other pages color `dotColor` (gray);
  then, under Indicator background (dial polish, 2026-10-21, so the row reads on a busy scene), Show indicator background
  `dotBackShow` (default on), Indicator background color `dotBackColor` (the plates' fill) and Background
  padding `dotBackPadding` (0 to 20, default 4): a rounded strip behind the row, as wide and tall as
  the indicators and their borders plus the padding each side, its color and padding grayed out
  while off; under Indicator border, Dot border thickness `dotBorder` (0 to 4 pixels, default 2, 0 shows None and draws none) and Dot
  border color `dotBorderColor` (near black, grayed out at 0): an outline around every dot and the
  pill. Each color is a composed swatch pair with Use class color.
- **No Binding tab** (the dial rework, 2026-10-21): the key is WoW's own binding of the dial's
  Bindings.xml entry, Open Comms Dial <n>, n the dial's place in the dial list, set in Options →
  Keybindings → Ka0s Quick Comms or on the General page > Keybindings (item 015, 2026-10-24), which
  the Dial General tab's gray line points at (item 020, QUI-L29); it is
  account-wide unless the player ticks Character Specific Keybindings there, and a dial past the
  fourth place has no entry.
- **Ring map** (the Preview tab until item 020, QUI-L08): each ring, slice by slice, with its compass word (a clock position past eight
  wedges; the first wedge is N at every slice count), marking the ring the dial opens on
  and the wedges that open a ring. It is a listing (owner ruling R3); the drawn dial is the
  in-game preview (test mode, Preview as…).

The page's Defaults puts groups-as, the Layout and animation, Wheel, Paging, Text (with the tooltip
placement) and Icons tabs back to their defaults (tooltip: "Put the selected dial's groups-as, layout
and animation, wheel, paging, text with the tooltip placement, and icons back to their defaults, and
turn it on. Its name, groups, position and key are kept.", QUI-L28, reworded for the new tab names by
the settings rework of 2026-12-09, with the same reset set) and turns the dial on, in one act (`Library.Batch`); the name, groups
and position are kept, and the key, WoW's own binding, is never touched.

## Auto-thank

`settings/AutoThank.lua`, its own sidebar page (D21) after Dial and before Profiles, registered through
`Ed.RegisterPage` with `pageKey = "autothank"`, so on a load without LibKa0s its `RegisterOptionsPage`
is the stub's and no page is drawn (nor any `thank.*` row added). Two tabs, the rows' groups. Every
input of "why did this buff toast, or not?" is on Filter (the settings rework of 2026-12-09, P5: Where
and Filter were two tabs until then, Filter a single row, and Mute sat on General):

- **General:** Enable auto-thank (`thank.enabled`) leads the tab with no heading, as its master switch.
- **General > Thank button:** Thank button sends (`thank.send`: Emote, Whisper, Both); Whisper text
  (`thank.text`, its tooltip naming the tokens: *{name} is the caster, {buff} the buff.*).
- **General > Toast** (settings review 2026-12-30, D-1): Toast duration (`thank.duration`), Toast scale
  (`thank.scale`), Play a sound (`thank.sound`), then the *Reset toast
  position* button (the tab's `afterSubgroup` hook). The position itself (`thank.position`) is a row drawn
  by nothing: the toast is dragged.
- **Filter > Where:** one check box per content kind this client offers, in `NS.Resolver.TOKENS.content`'s order
  and labeled as the pad's situation chip (World, Dungeon, M+, Raid, ...). The kinds are
  `Settings.GroupsWhen.ContentValues()`, the When editor's own list, lifted out of `settings/Groups_When.lua`
  for this, so WoW Forever's page shows World, Dungeon, Raid and Battleground. Every kind has a row on
  both clients; a hidden one is `skipRender`, answered when the page draws.
- **Filter > Casters and buffs:** Mute (`thank.mute`: No one, Strangers, Friends and guild), which
  filters by who cast the buff, then Raid buffs only (`thank.raidBuffsOnly`), whose tooltip says
  auto-thank guesses at a buff and that the list holds only raid buffs a stranger can give you. Raid
  buffs only is hidden on a client whose `THANK_RAID_BUFFS` is empty (FRB; both clients list theirs);
  Mute stays, so the tab always draws (`untabbedSkipRender` is kept and harmless). Then Minimum buff
  duration (`thank.minDuration`) and Thanks interval (`thank.interval`; settings review 2026-12-30, D-2).

Every row but the switch is grayed while auto-thank is off, and *Whisper text* also while the button sends
only the emote (D-16).

Every write re-runs `AutoThank.Rewire` (each row's `onChange`; there is no setting-change message), so
switching auto-thank off, or unticking the kind you are in, takes the frame's `UNIT_AURA` down at once.
Defaults (*Put auto-thank's settings back to their defaults. The toast's position is kept.*) is the
library's `RestoreDefaults` over the page's rows; `thank.position` is reset-exempt.

## Still to come

Quick mode's delay and tap action with the C7 upgrade.

## Dial > Layout and animation > Open and Close (#13)

The Dial page's animation rows (a pad has none, the owner's ruling, 2026-11-01), on the Layout and
animation tab after Position since the settings rework of 2026-12-09 (their own Animation tab, the
strip's last styled tab, until then): an Open and a Close heading, each a Style dropdown (None switches that one off), a Duration slider from 0.1 to 2 s in 0.1 s
steps, hidden while the style is None through `shownWhen` with a list of the other styles
(options-ui-§22), and a Direction dropdown (Up, Down, Left, Right), shown only on Slide. Both headings
offer the same 18 entries, in this order: None, Fade, Fan, Scale, Scale and fade,
Rotate and scale, Inward spiral, Outward spiral, Orbit, Burst, Stagger pop,
Pop, Slide, Drop, Squash, Flip, Shatter, Flash. They are member rows, so a write rebuilds the dial and
Restore defaults covers them.

## Fixed by design

What a player can see or the addon decides that has no setting on purpose, with the reason and what would
reopen it (options-ui-§27). A row is added only with the owner's ruling; the rulings of a settings review
(`docs/settings/<date>/`) land here. A departure from the standard is a row in
[`ARCHITECTURE.md`](ARCHITECTURE.md#documented-deviations) instead.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| A Comms Pad's own open and close animations | `modules/Pad.lua` | none; a pad only fades in, with General > Window's fade | A pad is shown and hidden by its secure visibility driver, in combat too, and the animations play on a copy built for the dial alone | A player asks for animated pads | 2026-11-01, the owner's ruling on issue #13 (`docs/superpowers/specs/2026-11-01-open-close-animations-design.md`) |
| How many rings deep a Comms Dial goes | `modules/Dial_Layout.lua` | one ring in Flat; in Categories the ring of groups, a group's own ring, and a third for a group inside a group | Depth follows from how the groups are nested, and there is nothing else for a setting to change | Someone names what a depth setting would change | 2026-10-13, R5 (`docs/superpowers/plans/2026-10-13-quickcomms-phase-4.md`) |
| The ring a dial opens on when one group shows | `modules/Dial_Layout.lua` | that group's own ring, not the ring of groups | A first ring of one wedge costs a click for nothing, and the hub still goes up to it | A player asks to land on the ring of groups every time | 2026-10-13, R2 (the same plan) |
| The padlock on a pad button and on a dial slice | `modules/Pad_Render.lua` (`Dress`'s `qcLock`), `modules/Dial_Render.lua` (`DressWedge`) | 12 px and 14 px | A bigger mark covers the label or the icon it sits on | A player cannot make out the padlock | 2026-12-31, `settings/2026-12-30` |
| The label's distance from a pad button's edges | `modules/Pad_Render.lua` (`LABEL_INSET`, `RIGHT_INSET`, `LOCK_INSET`) | 4 px, 14 px beside a padlock | Spacing that keeps the label off the padlock | The padlock's size becomes a setting | 2026-12-31, `settings/2026-12-30` |
| The flash of a sent, dropped or guarded callout | `modules/Pad.lua` and `modules/Dial.lua` (`FLASH_SECONDS`), `modules/Pad_Render.lua` and `modules/Dial_Render.lua` (`FLASH_ALPHA`) | 0.4 seconds at 45% | A longer flash runs into the next press, which the spam guard allows after 0.6 seconds | A player asks for a longer or stronger flash | 2026-12-31, `settings/2026-12-30` |
| How long a dropped callout stays marked on a dial slice | `modules/Dial.lua` (`Dial.DROP_SECONDS`) | 5 seconds | The dial closes on a send, so the mark has to outlast opening it again | A dial can stay open after a send | 2026-12-31, `settings/2026-12-30` |
| How long the *After sending* glow runs | `modules/Glow.lua` (`Glow.SEND_SECONDS`) | 1.5 seconds | It marks one send, and a longer one would still run when the next callout goes out | A player asks for a longer glow | 2026-12-31, `settings/2026-12-30` |
| The wait before a callout counts as dropped | `modules/SendEngine_Guard.lua` (`G.ECHO_WINDOW`) | 1.5 seconds | The measured round trip is 0.5 to 0.75 seconds, and a shorter wait reports false drops | False or late drop notes are reported | 2026-12-31, `settings/2026-12-30` |
| The size of the tags on the dial's hub | `modules/Dial_Render.lua` (`HUB_LABEL`) | 10 points | The hub can be 24 px wide, and a bigger tag does not fit | The tags move off the hub | 2026-12-31, `settings/2026-12-30` |
| How strongly the hub is drawn, at rest and pointed at | `modules/Dial_Render.lua` (`HUB_REST`, `HUB_LIT`) | 80% and 100% | The step between them shows that the hub can be clicked, and equal values would remove it | The hub gets another sign that it can be clicked | 2026-12-31, `settings/2026-12-30` |
| The thank toast's icon, inset and button | `modules/AutoThank_Toast.lua` (`ICON`, `INSET`, `BUTTON_W`, `BUTTON_H`) | 32 px, 12 px, 64 by 22 px | Inner layout that has to add up. Toast scale sizes the whole | The toast gains a second line or button | 2026-12-31, `settings/2026-12-30` |
| The thank toast's fade at the end | `core/Constants.lua` (`C.THANK.FADE`) | the last 2 seconds | It has to stay shorter than the shortest Toast duration, 3 seconds | The library's toast gains a fade | 2026-12-31, `settings/2026-12-30` |
| The gap between two thank toasts | `core/Constants.lua` (`C.THANK.GAP`) | 1.5 seconds | It spreads a raid's worth of buffs out | A player reports late toasts | 2026-12-31, `settings/2026-12-30` |
| Thank toasts on screen, waiting, and taken after combat | `core/Constants.lua` (`C.THANK.STACK`, `MAX_QUEUE`, `COMBAT_QUEUE`) | 3, 5 and 10 | More would cover the pad and thank for buffs long past | A player reports missing toasts | 2026-12-31, `settings/2026-12-30` |
| How long a burst of situation changes is gathered | `modules/Situation.lua` (`COALESCE`) | 0.1 seconds | It joins events the client sends together, and has no player meaning | Pads are seen to lag a zone change | 2026-12-31, `settings/2026-12-30` |
| When lockdown is read again after it lifts | `modules/Restrictions.lua` (`LIFT_DELAY`) | 1 second | The client clears its flag late | The client clears the flag on time | 2026-12-31, `settings/2026-12-30` |
| When the first-run skin picker shows after login | `core/SkinSetup.lua` (`PICKER_DELAY`) | 2 seconds | It waits for the login burst, once per profile | The picker is seen behind a login window | 2026-12-31, `settings/2026-12-30` |
| The most slices on a ring | `modules/Dial_Layout.lua` (`DL.MAX_SLICES`, `DL.KEYS`) | 12, or 8 on a ring that opens others | The slice art is drawn for 1 to 12, and a ring that opens others has eight places | The art gains more slices | 2026-12-31, `settings/2026-12-30` |
| The number keys that pick a slice | `modules/Dial_Layout.lua` (`DL.KEYS`) | 1 to 8 | They match the eight places of a ring that opens others | A player asks for keys 9 to 12 | 2026-12-31, `settings/2026-12-30` |
| The size of the Preview as window | `modules/PreviewWindow.lua` (`WIDTH`) | 362 px wide | One list and one button, laid out as a unit | The window gains a second row | 2026-12-31, `settings/2026-12-30` |
| The size of the callout editor | `settings/CalloutPopup.lua` (`WIDTH`) | 560 px wide, as tall as its rows | A form laid out as a unit, over the settings window | The editor gains a second column | 2026-12-31, `settings/2026-12-30` |
