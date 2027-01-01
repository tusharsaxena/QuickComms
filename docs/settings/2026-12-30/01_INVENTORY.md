# Settings review: inventory

- **Addon:** Ka0s Quick Comms 2.2.0, read at `9f27cf4f`
- **Standard:** v2.153.1
- **LibKa0s:** v1.150.0, vendored in `libs/LibKa0s/`
- **Clients:** Retail and Forever, one TOC (`120107, 16001`)
- **Follows:** `docs/settings-rework/2026-12-09/` (closed). No coverage or panel review bundle exists before this one.
- **How it was read:** the schema was loaded in the headless kit once per client profile and dumped row by row, with the locale applied. Host tabs and hook widgets were read from `settings/`. Render code, constants and chat lines were read in `core/` and `modules/`.

## Renderer rules

As read in the vendored library:

- A page's tabs come in the order its groups are first declared. A host tab keyed by a group takes that group's place, and any other host tab is added after them unless it names a tab to stand before (`libs/LibKa0s/OptionsTabbed.lua:104`).
- Each run of rows with the same `subgroup` gets one heading, so a subgroup split in two would draw twice (`libs/LibKa0s/OptionsFlow.lua:118`). None is.
- A group whose rows are all `skipRender` is still a tab, unless the page asks otherwise (`libs/LibKa0s/OptionsTabbed.lua:78`).
- `shownWhen` hides a row, and `disabledIf` grays it.
- A composed row gets its "Default: ..." sentence from the library when the pointer is over it (`libs/LibKa0s/OptionsDefaultLine.lua`). A host row shows only the tooltip it was given.

## Baseline

| Gate | Result |
|---|---|
| Headless suite, Retail profile | 2361 passed, 0 failed, 1 skipped |
| Headless suite, Forever profile | 2361 passed, 0 failed, 1 skipped |
| `luacheck .` | 0 warnings, 0 errors in 207 files |
| `tools/seeds` tests | 17 passed |
| Offline perf scenarios | ran with exit 0 |

## Host tabs and hook widgets

| Page | Tab | Widget | From |
|---|---|---|---|
| Landing | | Logo, notes line, slash command list | library |
| General | Master controls | Reset position, Reset all settings | library |
| General | Skin | The skin picker rows | library host tab |
| General | Keybindings | Toggle Comms Pads, Open Comms Dial 1 to 4 | library host tab over `settings/SlashVerbs.lua:213` |
| Groups | band | Group picker, New group, Preview while editing | `settings/Groups.lua` |
| Groups | General | Duplicate group, Delete group, Restore built-in groups | `settings/Groups.lua` |
| Groups | Callouts | Add callout, Reuse callout, the reorder list, the callout editor | `settings/Callouts.lua`, `settings/CalloutPopup.lua` |
| Groups | When | One drawer per condition | `settings/Groups_When.lua` |
| Groups | What it sends | The text list of baked lines | host tab |
| Pad | band | Pad picker, New pad | `settings/Pads.lua` |
| Pad | General | Show this pad, Unlock all pads, Delete pad | `settings/Pads.lua:199` |
| Pad | Groups | Add group, the reorder list | `settings/Editors.lua` |
| Pad | Layout | X offset, Y offset, Reset this pad's position | `settings/Editors.lua:269` |
| Dial | band | Dial picker, New dial | `settings/Dials.lua` |
| Dial | General | The key hint line, Delete dial | `settings/Dials.lua:193` |
| Dial | Groups | Add group, the reorder list | `settings/Editors.lua` |
| Dial | Layout and animation | X offset, Y offset, the position reset | `settings/Dials.lua:272` |
| Dial | Ring map | The text list of rings | host tab |
| Profiles | | AceDBOptions | AceDBOptions |

No control is drawn on two pages. The rows of the callout editor are listed under their own page name below, because only the editor draws them.

## Settings rows

*Flags* holds `solo`, `skipRender`, `disabledIf` and `shownWhen`. *Default* is the schema's own. It was compared with the AceDB defaults table for every row, and no value differs. "none" marks a row whose value belongs to the member or the character. The *Preview as* list has 29 entries on Retail and 48 on Forever.


| Page | Tab | Section | Path | Type | Label | Chars | Tooltip | Default | Min / max / step | Flags | Composed by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | Master controls |  | `enabled` | bool | Enable Ka0s Quick Comms | 23 | Turn the addon off without unloading it. | true |  | solo | LibKa0s | the library, through the setup files under core/ | the whole addon |
| General | Master controls |  | `visibility` | string | General visibility | 18 | When this addon's display is shown at all. | always |  |  | LibKa0s | the library, through the setup files under core/ | the whole addon |
| General | Master controls |  | `scale` | number | Master scale | 12 | Scales the whole addon's display. | 1 | 0.5 / 2 / 0.05 | solo | LibKa0s | the library, through the setup files under core/ | the whole addon |
| General | Master controls |  | `alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. | 1 | 0 / 1 / 0.05 |  | LibKa0s | the library, through the setup files under core/ | the whole addon |
| General | Master controls |  | `locked` | bool | Lock frame | 10 | Stop the frame being dragged or resized. | false |  | solo | LibKa0s | the library, through the setup files under core/ | the whole addon |
| General | Master controls |  | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. | false |  |  | LibKa0s | the library, through the setup files under core/ | the whole addon |
| General | Master controls |  | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. | true |  | solo | LibKa0s | the library, through the setup files under core/ | the whole addon |
| General | Master controls |  | `state.testMode` | bool | Test mode | 9 | Show placeholder content, so the display can be seen and placed without waiting for the real thing. | false |  |  | LibKa0s | modules/Preview.lua | the whole addon |
| General | Master controls |  | `state.previewAs` | string | Preview as | 10 | Draw every pad, and open dial 1, as it would look in another situation. Nothing on them sends. A small window lets you switch it or end it; combat ends it. | off |  | solo | host | modules/Preview.lua | the whole addon |
| General | Behavior | Sending | `behavior.soloFallback` | string | When you are solo | 17 | What a Smart group or Smart lead callout does when you are not in a group. | none |  |  | host | modules/Channels.lua | sending |
| General | Behavior | Sending | `behavior.spamGuard` | number | Spam guard (seconds) | 20 | Shortest time between any two callouts. Bosses silently drop messages sent faster than about a second apart. | 1 | 0.6 / 2 / 0.1 |  | host | modules/SendEngine_Guard.lua | sending |
| General | Behavior | Sending | `behavior.calloutCooldown` | number | Callout cooldown (seconds) | 26 | After a callout is sent, the same callout cannot be sent again for this long, and its buttons show a sweep. 0 turns it off. A callout can set its own in its editor. | 0 | 0 / 60 / 1 |  | host | modules/Cooldown.lua | sending |
| General | Behavior | Sending | `behavior.sounds` | bool | Play a sound on send | 20 | A short sound when a callout is sent. | false |  |  | host | modules/Pad.lua, modules/Dial.lua | sending |
| General | Behavior | Sending | `behavior.dropNotes` | bool | Note dropped callouts in chat | 29 | Print a one-line note when a callout seems to have been dropped by the game. | true |  |  | host | modules/SendEngine.lua | a chat line |
| General | Behavior | Pads and dials | `behavior.autoPromote` | bool | Put instance-specific groups first | 34 | Groups for a specific dungeon or battleground move above general ones on each pad and dial. | false |  |  | host | modules/Resolver.lua | the order of groups |
| General | Behavior | Pads and dials | `behavior.lockdownChip` | bool | Show the LOCKDOWN tag | 21 | Show LOCKDOWN on a pad or dial when lockdown is blocking one of its callouts. | true |  |  | host | modules/Pad_Render.lua, modules/Dial_Render.lua | the LOCKDOWN tag |
| General | Behavior | Pads and dials | `behavior.whyTooltips` | bool | Explain why groups show (tooltips) | 34 | Show which conditions matched in the pad and dial tooltips. | true |  |  | host | modules/Pad.lua, modules/Dial_Render.lua | the pad and dial tooltips |
| Groups | General |  | `behavior.previewOnEdit` | bool | Preview while editing | 21 | While this page is open, every pad and dial shows only the group you are editing, with the groups inside it, whatever its When says. Nothing on them sends. It ends when you leave this page or combat starts. | true |  | skipRender | host | modules/Preview.lua | sending |
| General | Behavior | Pads and dials | `role` | string | Role | 4 | The role the Role condition matches on this character. Automatic reads it from the game. Automatic now: not known yet. | auto |  |  | host | modules/Situation.lua | which groups show |
| General | Window |  | `window.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. | true |  |  | LibKa0s | core/WidgetsSetup.lua | windows and displays |
| General | Window |  | `window.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. | 0.2 | 0 / 1 / 0.05 | disabledIf | LibKa0s | core/WidgetsSetup.lua | windows and displays |
| General | Window |  | `window.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. | 0.2 | 0 / 1 / 0.05 | disabledIf | LibKa0s | core/WidgetsSetup.lua | windows and displays |
| General | Window |  | `window.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy, performance, icon and skin picker windows. Separate from Master scale. | 1 | 0.5 / 2 / 0.05 |  | LibKa0s | core/WidgetsSetup.lua | windows and displays |
| General | Appearance |  | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s |  | skipRender | LibKa0s | core/SkinSetup.lua | every window and display |
| General | Appearance |  | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes every window and panel right away. | ka0s |  | skipRender | LibKa0s | core/SkinSetup.lua | every window and display |
| General | Appearance |  | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. Its windows still wear the skin. | true |  | skipRender | LibKa0s | core/SkinSetup.lua | every window and display |
| General | Appearance |  | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | false |  | skipRender | LibKa0s | core/SkinSetup.lua | every window and display |
| General | Appearance |  | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. | none |  | skipRender | LibKa0s | core/SkinSetup.lua | every window and display |
| General | Appearance |  | `skin.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. | none |  | skipRender | LibKa0s | core/SkinSetup.lua | every window and display |
| General | Appearance |  | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | hud |  | skipRender | LibKa0s | core/SkinSetup.lua | every window and display |
| General | Appearance |  | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | false |  | skipRender | LibKa0s | core/SkinSetup.lua | every window and display |
| (callout editor) | General |  | `callout.name` | string | Name | 4 | What the button and the lists call this callout. Press Enter to apply. | nil |  |  | host | modules/Bake.lua | one callout |
| (callout editor) | General |  | `callout.text` | string | Text | 4 | What is sent. Tokens in braces are filled in: {target}, {focus}, {skull}, {me}, {spec}, {key}, {dungeon}, {coordinates}, {spell:ID}; in a raid, {group1} to {group8}. Press Enter to apply. | nil |  |  | host | modules/Bake.lua | one callout |
| (callout editor) | General |  | `callout.channel` | string | Channel | 7 | Where it is sent. Smart group picks instance, raid or party chat for the group you are in when the pad is built. | smartGroup |  |  | host | modules/Bake.lua | one callout |
| (callout editor) | General |  | `callout.emote` | string | Game emote | 10 | The game emote this callout performs, by its token (POINT) or command (/point), after its chat line if it has one. It acts on your target, as the game's own emote does. | false |  |  | host | modules/Bake.lua | one callout |
| (callout editor) | General |  | `callout.ping` | string | Ping | 4 | The ping this callout places on your target: Attack, Warning, On my way or Assist. None places no ping. | false |  |  | host | modules/Bake.lua | one callout |
| (callout editor) | General |  | `callout.marker` | number | Raid marker | 11 | The raid target marker this callout puts on your target, from star to skull. Clear mark takes your target's mark off. None marks nothing. | false |  |  | host | modules/Bake.lua | one callout |
| (callout editor) | General |  | `callout.worldMarker` | number | World marker | 12 | The world marker this callout places: press, then click the ground where it goes. Clear all takes every world marker off. None places none. In a raid it needs leader or assist. | false |  |  | host | modules/Bake.lua | one callout |
| (callout editor) | General |  | `callout.macro` | string | Macro | 5 | Macro lines this callout runs after its other actions, as a macro of yours would: /cast, /use, /target and the rest. Nothing in braces is filled in. With the other actions the whole macro holds 255 bytes. A shared or imported callout never brings its macro. | false |  |  | host | modules/Bake.lua | one callout |
| (callout editor) | General |  | `callout.cooldown` | number | Cooldown | 8 | After this callout is sent, it cannot be sent again for this long, and its buttons show a sweep. Profile default uses the Callout cooldown on the General page. | false |  |  | host | modules/Cooldown.lua | one callout |
| (callout editor) | General |  | `callout.icon` | string | Icon | 4 | A texture id (a number) or a texture path (a LibKa0s icon by its path). Leave it empty for the default icon. Press Enter to apply. | false |  |  | host | modules/Pad_Render.lua, modules/Dial_Render.lua | one callout |
| (callout editor) | General |  | `callout.iconColor` | string | Icon color | 10 | The color a LibKa0s glyph icon is drawn in: six hex digits (rrggbb). Leave it empty for white. | false |  |  | host | modules/Pad_Render.lua, modules/Dial_Render.lua | one callout |
| Groups | General |  | `group.name` | string | Name | 4 | What the pad's section and the lists call this group. Press Enter to apply. | nil |  |  | host | modules/Resolver.lua | one group |
| Groups | General |  | `group.icon` | string | Icon | 4 | A texture id (a number) or a texture path (a LibKa0s icon by its path). Leave it empty for the default icon. Press Enter to apply. | false |  |  | host | modules/Resolver.lua | one group |
| Groups | General |  | `group.iconColor` | string | Icon color | 10 | The color a LibKa0s glyph icon is drawn in: six hex digits (rrggbb). Leave it empty for white. | false |  |  | host | modules/Resolver.lua | one group |
| Groups | General |  | `group.enabled` | bool | Enable this group | 17 | Show this group wherever its When matches (its parent's, while Inherit when conditions is ticked). Off keeps the group and its place on every pad. | true |  |  | host | modules/Resolver.lua | one group |
| Groups | General |  | `group.parent` | string | Parent group | 12 | The group this one sits inside. It shows wherever that group does, in a section (or a ring) of its own, while its conditions match (its parent's, while Inherit when conditions is ticked). None makes it a group of its own. | false |  |  | host | modules/Resolver.lua | one group |
| Groups | When |  | `group.inheritWhen` | bool | Inherit when conditions | 23 | Use the parent group's When instead of this group's own. This group's own conditions are kept for when you untick it. Only a group inside another group inherits. Needs Parent group (Groups > General). | true |  |  | host | modules/Resolver.lua | one group |
| Groups | When |  | `group.when` | when | When | 4 | The conditions under which this group is active. Every condition you set must match; a condition left as Any does not limit the group; within a condition, any value may. | nil |  |  | host | modules/Resolver.lua | one group |
| Pad | General |  | `pad.name` | string | Name | 4 | What the drag strip and the lists call this pad. Press Enter to apply. | nil |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | General |  | `pad.enabled` | bool | Enable this pad | 15 | Draw this pad. A disabled pad keeps its groups and its settings. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | General | Visibility | `pad.look.visibility` | string | Visibility | 10 | When this pad shows. General visibility applies on top. When a group is active is decided at the last change out of combat. | always |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | General | Visibility | `pad.look.fade` | string | Fade | 4 | Fade the pad out of combat, or until the mouse is over it. | none |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | General | Visibility | `pad.look.fadeAlpha` | number | Faded opacity | 13 | How visible a faded pad is. | 0.4 | 0 / 1 / 0.05 |  | host | modules/Pad_Render.lua | one pad |
| Pad | Groups |  | `pad.groupsAs` | string | Show groups as | 14 | Sections under small headings, one merged list, or one group at a time (the mouse wheel over the pad switches; not in combat). | sections |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Layout | Shape and size | `pad.layout.orientation` | string | Orientation | 11 | One row, one column, or a grid. | grid |  |  | host | modules/Pad_Layout.lua | one pad |
| Pad | Layout | Shape and size | `pad.layout.columns` | number | Grid columns | 12 | Buttons per row when the orientation is Grid. | 4 | 1 / 12 / 1 | disabledIf | host | modules/Pad_Layout.lua | one pad |
| Pad | Layout | Shape and size | `pad.layout.growth` | string | Growth | 6 | Which way the buttons fill from the pad's anchor. | right |  |  | host | modules/Pad_Layout.lua | one pad |
| Pad | Layout | Shape and size | `pad.layout.style` | string | Button style | 12 | Icon only puts the callout's name in its tooltip. | iconLabel |  |  | host | modules/Pad_Layout.lua | one pad |
| Pad | Layout | Shape and size | `pad.layout.scale` | number | Pad scale | 9 | This pad's size. Multiplied by Master scale on the General page > Master controls. | 1 | 0.5 / 2 / 0.05 |  | host | modules/Pad_Layout.lua | one pad |
| Pad | Layout | Shape and size | `pad.layout.spacing` | number | Button spacing | 14 | Pixels between buttons. | 4 | 0 / 20 / 1 |  | host | modules/Pad_Layout.lua | one pad |
| Pad | Layout |  | `pad.point` | point | Position | 8 | Where the pad sits. Drag it while unlocked, or type an offset. | false |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Layout |  | `pad.collapsed` | bool | Minimized | 9 | Folded to its header row. The minimize mark on the pad's header folds and expands it; its position and layout are kept. | false |  | skipRender | host | modules/Pad_Render.lua | one pad |
| Dial | General |  | `dial.name` | string | Name | 4 | What the lists and the dial's first ring call this dial. Press Enter to apply. | nil |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | General |  | `dial.enabled` | bool | Enable this dial | 16 | Build this dial. A disabled dial keeps its groups and settings, and its key opens nothing. | true |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Groups |  | `dial.mode` | string | Show groups as | 14 | Categories: the first ring holds your groups and a click opens one. Flat: the first ring holds callouts, highest group first, with More for the rest. | categories |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Layout and animation | Shape and size | `dial.slices` | number | Slices per ring | 15 | How many slices a ring has. Auto spreads a ring's slices evenly around it, up to 12. A ring with more turns pages with the arrows under the dial. A ring that opens other rings has at most 8. | 0 |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Layout and animation | Shape and size | `dial.radius` | number | Ring radius | 11 | How big the dial is, in pixels (120 by default). The disc grows with it, and automatic icon offset and size follow it. | 120 | 70 / 180 / 2 |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Layout and animation | Shape and size | `dial.slice.gap` | number | Slice gap | 9 | The space between slices, in pixels. 0 draws them touching. | 0 | 0 / 20 / 1 | solo | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Layout and animation | Position | `dial.openAt` | string | Open at | 7 | Where the dial opens: at its place (set below), or wherever the cursor is. | center |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Layout and animation |  | `dial.point` | point | Position | 8 | Where the dial opens at its place. Type an offset from the middle of the screen. | false |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Pad | Window | Background | `pad.look.background` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. | 0.06,0.06,0.08,0.92 |  | solo | host | modules/Pad_Render.lua | one pad |
| Pad | Window | Background | `pad.look.useClassColorBackground` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Window | Background | `pad.look.backgroundFromSkin` | bool | Use the skin's color | 20 | Draw background color from the skin. The Background color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Window | Border | `pad.look.borderStyle` | string | Border style | 12 | The border texture. | None |  | solo disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Window | Border | `pad.look.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 0 / 16 / 1 | disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Window | Border | `pad.look.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 0.00,0.00,0.00,1.00 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Window | Border | `pad.look.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Window | Border | `pad.look.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. | true |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Window | Border | `pad.look.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw border color from the skin. The Border color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Header | Size | `pad.header.height` | number | Header height | 13 | How tall the pad's header row is, in pixels: the row with the situation (World, M+, Raid) and the collapse button. | 24 | 14 / 40 / 1 | solo | host | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.font` | string | Font | 4 | The face this text is drawn in. | Ka0s Prototype |  | solo disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.fontSize` | number | Font size | 9 | Height of the text, in points. | 16 | 6 / 32 / 1 |  | host | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | true |  | disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw font color from the skin. The Font color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Header | Font | `pad.header.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw font shadow from the skin. The Font shadow row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Header | Background | `pad.header.background` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. | 0.00,0.00,0.00,0.00 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Background | `pad.header.useClassColorBackground` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Background | `pad.header.backgroundFromSkin` | bool | Use the skin's color | 20 | Draw background color from the skin. The Background color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Header | Border | `pad.header.borderStyle` | string | Border style | 12 | The border texture. | None |  | solo disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Border | `pad.header.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 0 | 0 / 16 / 1 | disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Border | `pad.header.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,1.00,1.00,1.00 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Border | `pad.header.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Border | `pad.header.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. | true |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Header | Border | `pad.header.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw border color from the skin. The Border color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Size | `pad.section.height` | number | Section title height (0 = automatic) | 36 | How tall each section title's row is, in pixels. 0 grows it to hold its font. | 0 | 0 / 40 / 1 | solo | host | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.font` | string | Font | 4 | The face this text is drawn in. | Ka0s Prototype |  | solo disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.fontSize` | number | Font size | 9 | Height of the text, in points. | 12 | 6 / 32 / 1 |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | true |  | disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw font color from the skin. The Font color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Font | `pad.section.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw font shadow from the skin. The Font shadow row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Background | `pad.section.background` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. | 0.00,0.00,0.00,0.00 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Background | `pad.section.useClassColorBackground` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Background | `pad.section.backgroundFromSkin` | bool | Use the skin's color | 20 | Draw background color from the skin. The Background color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Border | `pad.section.borderStyle` | string | Border style | 12 | The border texture. | None |  | solo disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Border | `pad.section.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 0 | 0 / 16 / 1 | disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Border | `pad.section.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,1.00,1.00,1.00 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Border | `pad.section.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Border | `pad.section.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. | true |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Section titles | Border | `pad.section.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw border color from the skin. The Border color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Size | `pad.button.width` | number | Button width | 12 | How wide a labeled button is. An icon-only button stays square around its icon. | 100 | 1 / 300 / 1 | solo | host | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Size | `pad.button.height` | number | Button height (0 = automatic) | 29 | How tall a labeled button is, in pixels. 0 grows it to hold its font and its icon. An icon-only button stays square around its icon. | 0 | 0 / 80 / 1 |  | host | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.font` | string | Font | 4 | The face this text is drawn in. | Ka0s Prototype |  | solo disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.fontSize` | number | Font size | 9 | Height of the text, in points. | 10 | 6 / 32 / 1 |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,1.00,1.00,1.00 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | true |  | disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw font color from the skin. The Font color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Font | `pad.button.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw font shadow from the skin. The Font shadow row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Background | `pad.button.background` | color | Background color | 16 | The background color. Not read while Use class color is on, except for its opacity, which always applies. | 0.25,0.25,0.25,0.25 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Background | `pad.button.useClassColorBackground` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Background | `pad.button.backgroundFromSkin` | bool | Use the skin's color | 20 | Draw background color from the skin. The Background color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Background | `pad.button.textureFromSkin` | bool | Use the skin's texture | 22 | Draw the button's body on the skin's bar texture. Off draws it flat. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Border | `pad.button.borderStyle` | string | Border style | 12 | The border texture. | None |  | solo disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Border | `pad.button.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 0 / 16 / 1 | disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Border | `pad.button.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 0.25,0.25,0.25,0.10 |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Border | `pad.button.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Border | `pad.button.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. A skin with no border style of its own leaves them to the pickers and Show border. | true |  | solo | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Border | `pad.button.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw border color from the skin. The Border color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Button glow | `pad.button.glowEnabled` | bool | Glow | 4 | Draw a glow around each button. | false |  | solo | host | modules/Glow.lua | one pad |
| Pad | Buttons | Button glow | `pad.button.glowType` | string | Glow style | 10 | How the glow looks. Drawn at the default knobs on Pad > Icons. | pixel |  | disabledIf | host | modules/Glow.lua | one pad |
| Pad | Buttons | Button glow | `pad.button.glowColor` | color | Glow color | 10 | The glow color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Glow.lua | one pad |
| Pad | Buttons | Button glow | `pad.button.useClassColorGlow` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Button glow | `pad.button.glowColorFromSkin` | bool | Use the skin's color | 20 | Draw glow color from the skin. The Glow color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Glow.lua | one pad |
| Pad | Buttons | Shine | `pad.button.shineLook` | string | Shine look | 10 | A glossy overlay: Gloss cap, Gloss fade, Glass orb, Frosted glass, Fluid glass, Bevel or Rim light. None draws none. | glossfade |  | solo | host | modules/Shine.lua | one pad |
| Pad | Buttons | Shine | `pad.button.shineStrength` | number | Shine strength | 14 | How strong the shine is, from 0 to 100 percent, while Use the skin's shine is off. | 80 | 0 / 100 / 5 | disabledIf | host | modules/Shine.lua | one pad |
| Pad | Buttons | Shine | `pad.button.shineTint` | color | Shine tint | 10 | The shine tint. Not read while Use class color is on, except for its opacity, which always applies. | 0.11,0.11,0.11,1.00 |  | solo disabledIf | LibKa0s | modules/Shine.lua | one pad |
| Pad | Buttons | Shine | `pad.button.useClassColorShineTint` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | disabledIf | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Shine | `pad.button.shineFromSkin` | bool | Use the skin's shine | 20 | Draw shine look from the skin. The Shine look row keeps its value, and is not read while this is on. | true |  |  | host | modules/Shine.lua | one pad |
| Pad | Buttons | Shine | `pad.button.shineBloomA` | color | Bloom color A | 13 | The bloom color a. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.60,0.83,1.00 |  | solo shownWhen | LibKa0s | modules/Shine.lua | one pad |
| Pad | Buttons | Shine | `pad.button.useClassColorShineBloomA` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | shownWhen | LibKa0s | modules/Pad_Render.lua | one pad |
| Pad | Buttons | Shine | `pad.button.shineBloomB` | color | Bloom color B | 13 | The bloom color b. Not read while Use class color is on, except for its opacity, which always applies. | 0.54,1.00,0.76,1.00 |  | solo shownWhen | LibKa0s | modules/Shine.lua | one pad |
| Pad | Buttons | Shine | `pad.button.useClassColorShineBloomB` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | shownWhen | LibKa0s | modules/Pad_Render.lua | one pad |
| Dial | Wheel | Slices | `dial.slice.background` | color | Slice color | 11 | The slice color. Not read while Use class color is on, except for its opacity, which always applies. | 0.06,0.06,0.08,0.80 |  | solo | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Slices | `dial.slice.useClassColorBackground` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Slices | `dial.slice.backgroundFromSkin` | bool | Use the skin's color | 20 | Draw slice color from the skin. The Slice color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Slices | `dial.slice.highlight` | color | Highlight color | 15 | The highlight color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,0.25 |  | solo | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Slices | `dial.slice.useClassColorHighlight` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Slices | `dial.slice.highlightFromSkin` | bool | Use the skin's color | 20 | Draw highlight color from the skin. The Highlight color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.shineLook` | string | Shine look | 10 | A glossy overlay: Gloss cap, Gloss fade, Glass orb, Frosted glass, Fluid glass, Bevel or Rim light. None draws none. | orb |  | solo | host | modules/Shine.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.shineStrength` | number | Shine strength | 14 | How strong the shine is, from 0 to 100 percent, while Use the skin's shine is off. | 85 | 0 / 100 / 5 | disabledIf | host | modules/Shine.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.shineTint` | color | Shine tint | 10 | The shine tint. Not read while Use class color is on, except for its opacity, which always applies. | 0.50,0.50,0.50,1.00 |  | solo disabledIf | LibKa0s | modules/Shine.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.useClassColorShineTint` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.shineFromSkin` | bool | Use the skin's shine | 20 | Draw shine look from the skin. The Shine look row keeps its value, and is not read while this is on. | true |  |  | host | modules/Shine.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.shineBloomA` | color | Bloom color A | 13 | The bloom color a. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.60,0.83,1.00 |  | solo shownWhen | LibKa0s | modules/Shine.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.useClassColorShineBloomA` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | shownWhen | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.shineBloomB` | color | Bloom color B | 13 | The bloom color b. Not read while Use class color is on, except for its opacity, which always applies. | 0.54,1.00,0.76,1.00 |  | solo shownWhen | LibKa0s | modules/Shine.lua | one dial |
| Dial | Wheel | Shine | `dial.slice.useClassColorShineBloomB` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | shownWhen | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub | `dial.hub.style` | string | Hub style | 9 | What the middle of the dial draws: a filled circle, a hollow ring, a ring with a dot, or a filled circle on a rimmed disc. | solid |  | solo | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub | `dial.hub.size` | number | Hub size | 8 | How wide the middle of the dial is, in pixels. The slices and the pointer start at its edge. | 32 | 24 / 80 / 1 |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub | `dial.hub.background` | color | Backdrop color | 14 | The backdrop color. Not read while Use class color is on, except for its opacity, which always applies. | 0.12,0.12,0.14,0.95 |  | solo | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub | `dial.hub.useClassColorBackground` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub | `dial.hub.backgroundFromSkin` | bool | Use the skin's color | 20 | Draw backdrop color from the skin. The Backdrop color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub border | `dial.hub.borderSize` | number | Hub border size | 15 | How thick the rim around the hub is, in pixels. 0 draws none; Rimmed disc always draws one. | 1 | 0 / 6 / 1 | solo disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub border | `dial.hub.borderColor` | color | Hub border color | 16 | The hub border color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub border | `dial.hub.useClassColorBorder` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub border | `dial.hub.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw hub border color from the skin. The Hub border color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub circle | `dial.hub.circleSize` | number | Circle size | 11 | How wide the circle on the hub is, in pixels. | 24 | 4 / 60 / 1 | solo | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub circle | `dial.hub.lineWidth` | number | Line width | 10 | How thick the hollow ring is, in pixels. | 4 | 1 / 6 / 1 | disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub circle | `dial.hub.circleColor` | color | Circle color | 12 | The circle color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub circle | `dial.hub.useClassColorCircle` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Hub circle | `dial.hub.circleColorFromSkin` | bool | Use the skin's color | 20 | Draw circle color from the skin. The Circle color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Pointer | `dial.slice.pointerShow` | bool | Show pointer | 12 | Draw the pointer in the middle of the dial that turns toward the cursor. | true |  | solo | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Pointer | `dial.slice.pointerSize` | number | Pointer size | 12 | How big the pointer is, in pixels. | 24 | 10 / 48 / 1 | disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Pointer | `dial.slice.pointerOffset` | number | Pointer offset (0 = automatic) | 30 | How far the pointer sits from the middle of the dial, in pixels. 0 puts it just outside the middle button. | 24 | 0 / 150 / 1 | solo disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Pointer | `dial.slice.pointerColor` | color | Pointer color | 13 | The pointer color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Pointer | `dial.slice.useClassColorPointer` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Wheel | Pointer | `dial.slice.pointerColorFromSkin` | bool | Use the skin's color | 20 | Draw pointer color from the skin. The Pointer color row keeps its value, and is not read while this is on. | true |  | disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Paging | Page row | `dial.page.offset` | number | Distance below labels | 21 | How far under the dial's labels the arrows and page indicators sit, in pixels. | 6 | 0 / 80 / 1 | solo | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Arrows | `dial.page.arrowSize` | number | Arrow size | 10 | How big each page arrow is, in pixels. | 24 | 12 / 48 / 1 | solo | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Arrows | `dial.page.arrowGap` | number | Arrow spacing | 13 | How far the arrows stand from the page indicators, in pixels. | 10 | 0 / 60 / 1 |  | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Arrows | `dial.page.arrowColor` | color | Arrow color | 11 | The arrow color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Arrows | `dial.page.useClassColorArrow` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Arrows | `dial.page.arrowColorFromSkin` | bool | Use the skin's color | 20 | Draw arrow color from the skin. The Arrow color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Arrows | `dial.page.plateColor` | color | Arrow background | 16 | The arrow background. Not read while Use class color is on, except for its opacity, which always applies. | 0.06,0.06,0.08,0.80 |  | solo | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Arrows | `dial.page.useClassColorPlate` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Arrows | `dial.page.plateColorFromSkin` | bool | Use the skin's color | 20 | Draw arrow background from the skin. The Arrow background row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.dotSize` | number | Dot size | 8 | How big each other page's dot is, and how tall the current page's pill, in pixels. | 8 | 2 / 20 / 1 | solo | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.pillWidth` | number | Current page width | 18 | How wide the current page's pill is, in pixels. Set it to the dot size for a plain dot. | 18 | 2 / 60 / 1 |  | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.dotGap` | number | Dot spacing | 11 | The gap between page indicators, in pixels. | 6 | 0 / 30 / 1 | solo | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.currentColor` | color | Current page color | 18 | The current page color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.useClassColorCurrent` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.currentColorFromSkin` | bool | Use the skin's color | 20 | Draw current page color from the skin. The Current page color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.dotColor` | color | Other pages color | 17 | The other pages color. Not read while Use class color is on, except for its opacity, which always applies. | 0.40,0.40,0.40,0.90 |  | solo | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.useClassColorDot` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Page indicator | `dial.page.dotColorFromSkin` | bool | Use the skin's color | 20 | Draw other pages color from the skin. The Other pages color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator border | `dial.page.dotBorder` | number | Dot border (0 = none) | 21 | How wide the outline around each page indicator is, in pixels. 0 draws none. | 2 | 0 / 4 / 1 | solo | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator border | `dial.page.dotBorderColor` | color | Dot border color | 16 | The dot border color. Not read while Use class color is on, except for its opacity, which always applies. | 0.00,0.00,0.00,0.90 |  | solo disabledIf | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator border | `dial.page.useClassColorDotBorder` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | disabledIf | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator border | `dial.page.dotBorderColorFromSkin` | bool | Use the skin's color | 20 | Draw dot border color from the skin. The Dot border color row keeps its value, and is not read while this is on. | true |  | disabledIf | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator background | `dial.page.dotBackShow` | bool | Show indicator background | 25 | Draw a rounded background behind the page indicators, so they read on a busy scene. | true |  | solo | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator background | `dial.page.dotBackPadding` | number | Background padding | 18 | How far the background reaches past the page indicators, in pixels. | 4 | 0 / 20 / 1 | disabledIf | host | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator background | `dial.page.dotBackColor` | color | Indicator background | 20 | The indicator background. Not read while Use class color is on, except for its opacity, which always applies. | 0.06,0.06,0.08,0.80 |  | solo disabledIf | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator background | `dial.page.useClassColorDotBack` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  | disabledIf | LibKa0s | modules/Dial_Render.lua | one dial |
| Dial | Paging | Indicator background | `dial.page.dotBackColorFromSkin` | bool | Use the skin's color | 20 | Draw indicator background from the skin. The Indicator background row keeps its value, and is not read while this is on. | true |  | disabledIf | host | modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.show` | bool | Show slice labels | 17 | Write each slice's name outside the dial. Off shows the icons alone; the tooltip still names them. | true |  | solo | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.offset` | number | Label offset (0 = automatic) | 28 | How far each label sits from the middle of the dial, in pixels. 0 puts it just outside the dial. | 0 | 0 / 300 / 1 | disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.font` | string | Font | 4 | The face this text is drawn in. | Ka0s Prototype |  | solo disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.fontSize` | number | Font size | 9 | Height of the text, in points. | 12 | 6 / 32 / 1 | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,1.00,1.00,1.00 |  | solo disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false |  | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin |  | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | true |  | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true |  | solo disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw font color from the skin. The Font color row keeps its value, and is not read while this is on. | true |  | disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Slice labels | `dial.label.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw font shadow from the skin. The Font shadow row keeps its value, and is not read while this is on. | true |  | disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.show` | bool | Show group labels | 17 | Write the ring's name above the dial. | true |  | solo | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.font` | string | Font | 4 | The face this text is drawn in. | Ka0s Prototype |  | solo disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.fontSize` | number | Font size | 9 | Height of the text, in points. | 16 | 6 / 32 / 1 | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.fontColor` | color | Font color | 10 | The color the text is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.useClassColorFont` | bool | Use class color | 15 | Draw this text in the class color instead of the swatch beside it. | false |  | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.fontFlags` | string | Font flags | 10 | Outline and monochrome rendering. From skin follows Font outline on the General page > Skin; any other choice is drawn as picked. | @skin |  | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.fontShadow` | bool | Font shadow | 11 | Draw a soft shadow behind the text, for legibility over bright art. | true |  | disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is not read while this is on. The skin and its font are set on the General page > Skin. | true |  | solo disabledIf | LibKa0s | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.fontColorFromSkin` | bool | Use the skin's color | 20 | Draw font color from the skin. The Font color row keeps its value, and is not read while this is on. | true |  | disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Group labels | `dial.title.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw font shadow from the skin. The Font shadow row keeps its value, and is not read while this is on. | true |  | disabledIf | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Tooltip | `dial.label.tooltipSide` | string | Tooltip side | 12 | A slice's tooltip opens beside the dial, its top level with the slice: on the right when there is room, else on the left. Prefer left tries the left first. | right |  | solo | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Text | Tooltip | `dial.label.tooltipOffset` | number | Tooltip offset | 14 | Extra room between the tooltip and the dial's labels, in pixels, beyond the standard 2. | 0 | 0 / 80 / 1 |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Pad | Icons | Size and crop | `pad.icon.size` | number | Icon size | 9 | How big each button's icon is, in pixels. A bigger icon makes the buttons taller. | 16 | 12 / 40 / 1 |  | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Size and crop | `pad.icon.zoom` | number | Zoom | 4 | Crop the icon's edges: 0.25 crops a quarter off each side. A game icon is always cropped at least 0.08 a side, so its baked-in dark edge never shows; at 0 a glyph or a raid marker shows whole. | 0 | 0 / 0.25 / 0.01 |  | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Color | `pad.icon.desaturate` | bool | Desaturate | 10 | Draw the icons in gray. | false |  |  | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Color | `pad.icon.alpha` | number | Icon opacity | 12 | How opaque the icons are. | 1 | 0.1 / 1 / 0.05 |  | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Color | `pad.icon.tint` | color | Tint | 4 | The tint. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,1.00,1.00,1.00 |  | solo | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Color | `pad.icon.useClassColorTint` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Color | `pad.icon.tintFromSkin` | bool | Use the skin's color | 20 | Draw tint from the skin. The Tint row keeps its value, and is not read while this is on. | true |  |  | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Border | `pad.icon.borderShow` | bool | Show border | 11 | Draw a border around each icon. | false |  | solo | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Border | `pad.icon.borderStyle` | string | Border style | 12 | The border texture. | Solid |  | solo disabledIf | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Border | `pad.icon.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 1 / 16 / 1 | disabledIf | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Border | `pad.icon.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 0.00,0.00,0.00,1.00 |  | solo | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Border | `pad.icon.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Border | `pad.icon.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's icon border style and thickness. The border style and thickness pickers are not read while this is on. | true |  | solo disabledIf | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Border | `pad.icon.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw border color from the skin. The Border color row keeps its value, and is not read while this is on. | true |  |  | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Icon glow | `pad.icon.glowEnabled` | bool | Glow | 4 | Draw a glow around each icon. | false |  | solo | host | modules/Glow.lua | one pad |
| Pad | Icons | Icon glow | `pad.icon.glowWhen` | string | Glow when | 9 | Always, while the mouse is over the icon, or for a moment after its callout is sent. | always |  | disabledIf | host | modules/Glow.lua | one pad |
| Pad | Icons | Icon glow | `pad.icon.glowType` | string | Glow style | 10 | How the glow looks. | pixel |  | disabledIf | host | modules/Glow.lua | one pad |
| Pad | Icons | Icon glow | `pad.icon.glowColor` | color | Glow color | 10 | The glow color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Glow.lua | one pad |
| Pad | Icons | Icon glow | `pad.icon.useClassColorGlow` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/IconStyle.lua | one pad |
| Pad | Icons | Icon glow | `pad.icon.glowColorFromSkin` | bool | Use the skin's color | 20 | Draw glow color from the skin. The Glow color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Glow.lua | one pad |
| Pad | Icons | Icon glow | `pad.icon.xOffset` | number | Glow X offset | 13 | How far the glow reaches past the icon's sides, in pixels. Pixel border, Proc and Auto cast styles. | 0 | -10 / 10 / 1 | disabledIf | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Icon glow | `pad.icon.yOffset` | number | Glow Y offset | 13 | How far the glow reaches past the icon's top and bottom, in pixels. Pixel border, Proc and Auto cast styles. | 0 | -10 / 10 / 1 | disabledIf | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Pixel border | `pad.icon.pixelLines` | number | Lines | 5 | How many lines run around the icon. Pixel border only. | 8 | 1 / 20 / 1 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Pixel border | `pad.icon.pixelFrequency` | number | Line speed | 10 | How fast the lines run around the icon. Higher is faster. Pixel border only. | 0.1 | 0.05 / 2 / 0.05 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Pixel border | `pad.icon.pixelLength` | number | Line length (0 = automatic) | 27 | How long each line is, in pixels. 0 sizes the lines from the icon. Pixel border only. | 0 | 0 / 20 / 1 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Pixel border | `pad.icon.pixelThickness` | number | Line thickness | 14 | How thick each line is, in pixels. Pixel border only. | 1 | 1 / 6 / 1 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Pixel border | `pad.icon.pixelBorder` | bool | Dark border | 11 | Draw a dark border inside the lines. Pixel border only. | true |  | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Auto cast sparkles | `pad.icon.autocastParticles` | number | Sparkles | 8 | How many sparkles circle the icon in each ring. Auto cast sparkles only. | 4 | 1 / 12 / 1 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Auto cast sparkles | `pad.icon.autocastFrequency` | number | Sparkle speed | 13 | How fast the sparkles circle the icon. Higher is faster. Auto cast sparkles only. | 0.125 | 0.05 / 2 / 0.05 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Auto cast sparkles | `pad.icon.autocastScale` | number | Sparkle size | 12 | How big the sparkles are. Auto cast sparkles only. | 1 | 0.5 / 3 / 0.1 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Button (rotating rays) | `pad.icon.buttonFrequency` | number | Ray speed | 9 | How fast the rays turn. Higher is faster. Button (rotating rays) only. | 0.25 | 0.05 / 2 / 0.05 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Proc (flipbook) | `pad.icon.procDuration` | number | Loop duration (seconds) | 23 | How many seconds one loop of the flipbook takes. Proc (flipbook) only. | 1 | 0.25 / 3 / 0.25 | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Pad | Icons | Proc (flipbook) | `pad.icon.procStartAnim` | bool | Start animation | 15 | Play the burst that opens the proc glow when it starts. Proc (flipbook) only. | true |  | disabledIf shownWhen | host | modules/IconStyle.lua | one pad |
| Dial | Icons | Size, offset and crop | `dial.icon.size` | number | Icon size (0 = automatic) | 25 | How big each slice's icon is, in pixels. 0 sizes it to the ring radius: 48 at the default 120, bigger on a bigger wheel. The slices keep their size. | 0 | 0 / 128 / 1 |  | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Size, offset and crop | `dial.iconOffset` | number | Icon offset (0 = automatic) | 27 | How far each icon sits from the middle of the dial, in pixels. 0 keeps each icon in the same place in its slice at any ring radius: on the ring radius at 100, a little inside it on a bigger wheel. The disc keeps its size. | 0 | 0 / 250 / 1 |  | host | modules/Dial_Layout.lua, modules/Dial_Render.lua | one dial |
| Dial | Icons | Size, offset and crop | `dial.icon.zoom` | number | Zoom | 4 | Crop the icon's edges: 0.25 crops a quarter off each side. A game icon is always cropped at least 0.08 a side, so its baked-in dark edge never shows; at 0 a glyph or a raid marker shows whole. | 0 | 0 / 0.25 / 0.01 |  | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Color | `dial.icon.desaturate` | bool | Desaturate | 10 | Draw the icons in gray. | false |  |  | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Color | `dial.icon.alpha` | number | Icon opacity | 12 | How opaque the icons are. | 1 | 0.1 / 1 / 0.05 |  | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Color | `dial.icon.tint` | color | Tint | 4 | The tint. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,1.00,1.00,1.00 |  | solo | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Color | `dial.icon.useClassColorTint` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Color | `dial.icon.tintFromSkin` | bool | Use the skin's color | 20 | Draw tint from the skin. The Tint row keeps its value, and is not read while this is on. | true |  |  | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Border | `dial.icon.borderShow` | bool | Show border | 11 | Draw a border around each icon. | false |  | solo | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Border | `dial.icon.borderStyle` | string | Border style | 12 | The border texture. | Solid |  | solo disabledIf | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Border | `dial.icon.borderSize` | number | Border thickness (px) | 21 | Border edge width, in pixels. | 1 | 1 / 16 / 1 | disabledIf | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Border | `dial.icon.borderColor` | color | Border color | 12 | The color the border is drawn in. Not read while Use class color is on, except for its opacity, which always applies. | 0.00,0.00,0.00,1.00 |  | solo | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Border | `dial.icon.useClassColorBorder` | bool | Use class color | 15 | Draw this border in the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Border | `dial.icon.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's icon border style and thickness. The border style and thickness pickers are not read while this is on. | true |  | solo disabledIf | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Border | `dial.icon.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw border color from the skin. The Border color row keeps its value, and is not read while this is on. | true |  |  | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Icon glow | `dial.icon.glowEnabled` | bool | Glow | 4 | Draw a glow around each icon. | false |  | solo | host | modules/Glow.lua | one dial |
| Dial | Icons | Icon glow | `dial.icon.glowWhen` | string | Glow when | 9 | Always, while the mouse is over the icon, or for a moment after its callout is sent. The dial closes on a send, so that moment runs from the next time you open it, within a few seconds. | always |  | disabledIf | host | modules/Glow.lua | one dial |
| Dial | Icons | Icon glow | `dial.icon.glowType` | string | Glow style | 10 | How the glow looks. | pixel |  | disabledIf | host | modules/Glow.lua | one dial |
| Dial | Icons | Icon glow | `dial.icon.glowColor` | color | Glow color | 10 | The glow color. Not read while Use class color is on, except for its opacity, which always applies. | 1.00,0.82,0.00,1.00 |  | solo | LibKa0s | modules/Glow.lua | one dial |
| Dial | Icons | Icon glow | `dial.icon.useClassColorGlow` | bool | Use class color | 15 | Take this color from the class color instead of the swatch beside it. | false |  |  | LibKa0s | modules/IconStyle.lua | one dial |
| Dial | Icons | Icon glow | `dial.icon.glowColorFromSkin` | bool | Use the skin's color | 20 | Draw glow color from the skin. The Glow color row keeps its value, and is not read while this is on. | true |  |  | host | modules/Glow.lua | one dial |
| Dial | Icons | Icon glow | `dial.icon.xOffset` | number | Glow X offset | 13 | How far the glow reaches past the icon's sides, in pixels. Pixel border, Proc and Auto cast styles. | 0 | -10 / 10 / 1 | disabledIf | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Icon glow | `dial.icon.yOffset` | number | Glow Y offset | 13 | How far the glow reaches past the icon's top and bottom, in pixels. Pixel border, Proc and Auto cast styles. | 0 | -10 / 10 / 1 | disabledIf | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Pixel border | `dial.icon.pixelLines` | number | Lines | 5 | How many lines run around the icon. Pixel border only. | 8 | 1 / 20 / 1 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Pixel border | `dial.icon.pixelFrequency` | number | Line speed | 10 | How fast the lines run around the icon. Higher is faster. Pixel border only. | 0.1 | 0.05 / 2 / 0.05 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Pixel border | `dial.icon.pixelLength` | number | Line length (0 = automatic) | 27 | How long each line is, in pixels. 0 sizes the lines from the icon. Pixel border only. | 0 | 0 / 20 / 1 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Pixel border | `dial.icon.pixelThickness` | number | Line thickness | 14 | How thick each line is, in pixels. Pixel border only. | 1 | 1 / 6 / 1 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Pixel border | `dial.icon.pixelBorder` | bool | Dark border | 11 | Draw a dark border inside the lines. Pixel border only. | true |  | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Auto cast sparkles | `dial.icon.autocastParticles` | number | Sparkles | 8 | How many sparkles circle the icon in each ring. Auto cast sparkles only. | 4 | 1 / 12 / 1 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Auto cast sparkles | `dial.icon.autocastFrequency` | number | Sparkle speed | 13 | How fast the sparkles circle the icon. Higher is faster. Auto cast sparkles only. | 0.125 | 0.05 / 2 / 0.05 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Auto cast sparkles | `dial.icon.autocastScale` | number | Sparkle size | 12 | How big the sparkles are. Auto cast sparkles only. | 1 | 0.5 / 3 / 0.1 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Button (rotating rays) | `dial.icon.buttonFrequency` | number | Ray speed | 9 | How fast the rays turn. Higher is faster. Button (rotating rays) only. | 0.25 | 0.05 / 2 / 0.05 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Proc (flipbook) | `dial.icon.procDuration` | number | Loop duration (seconds) | 23 | How many seconds one loop of the flipbook takes. Proc (flipbook) only. | 1 | 0.25 / 3 / 0.25 | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Icons | Proc (flipbook) | `dial.icon.procStartAnim` | bool | Start animation | 15 | Play the burst that opens the proc glow when it starts. Proc (flipbook) only. | true |  | disabledIf shownWhen | host | modules/IconStyle.lua | one dial |
| Dial | Layout and animation | Open | `dial.anim.openStyle` | string | Style | 5 | How this appears when it opens. None shows it at once. | rotateScale |  | solo | host | modules/Anim.lua | one dial |
| Dial | Layout and animation | Open | `dial.anim.openDuration` | number | Duration (seconds) | 18 | How long the open takes. A send never waits for it. | 0.2 | 0.1 / 2 / 0.1 | shownWhen | host | modules/Anim.lua | one dial |
| Dial | Layout and animation | Open | `dial.anim.openDirection` | string | Direction | 9 | Which way the dial moves as it slides into place. | up |  | shownWhen | host | modules/Anim.lua | one dial |
| Dial | Layout and animation | Close | `dial.anim.closeStyle` | string | Style | 5 | How this leaves when it closes. None hides it at once. | rotateScale |  | solo | host | modules/Anim.lua | one dial |
| Dial | Layout and animation | Close | `dial.anim.closeDuration` | number | Duration (seconds) | 18 | How long the close takes. A send never waits for it. | 0.2 | 0.1 / 2 / 0.1 | shownWhen | host | modules/Anim.lua | one dial |
| Dial | Layout and animation | Close | `dial.anim.closeDirection` | string | Direction | 9 | Which way the dial moves as it slides away. | down |  | shownWhen | host | modules/Anim.lua | one dial |
| Auto-thank | General |  | `thank.enabled` | bool | Enable auto-thank | 17 | When another player buffs you, show a toast with a Thank button. | true |  |  | host | modules/AutoThank.lua | the toast |
| Auto-thank | General |  | `thank.send` | string | Thank button sends | 18 | What the Thank button does: the game's /thank emote at the caster, a whisper of your text, or both. | emote |  |  | host | modules/AutoThank_Toast.lua | the toast |
| Auto-thank | General |  | `thank.text` | string | Whisper text | 12 | The whisper the Thank button sends. {name} is the caster, {buff} the buff. | Thanks for the {buff}, {name}! |  |  | host | modules/AutoThank_Toast.lua | the toast |
| Auto-thank | General |  | `thank.position` | point | Toast position | 14 | Where the thank toast sits. Drag the toast to move it. | false |  | skipRender | host | modules/AutoThank_Toast.lua | the toast |
| Auto-thank | Filter | Where | `thank.content.openWorld` | bool | World | 5 | Show thank toasts here. | true |  |  | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Where | `thank.content.dungeon` | bool | Dungeon | 7 | Show thank toasts here. | false |  |  | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Where | `thank.content.mythicPlus` | bool | M+ | 2 | Show thank toasts here. | false |  | hidden on Forever | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Where | `thank.content.raid` | bool | Raid | 4 | Show thank toasts here. | false |  |  | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Where | `thank.content.delve` | bool | Delve | 5 | Show thank toasts here. | false |  | hidden on Forever | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Where | `thank.content.scenario` | bool | Scenario | 8 | Show thank toasts here. | false |  | hidden on Forever | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Where | `thank.content.battleground` | bool | Battleground | 12 | Show thank toasts here. | false |  |  | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Where | `thank.content.arena` | bool | Arena | 5 | Show thank toasts here. | false |  | hidden on Forever | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Where | `thank.content.housing` | bool | Housing | 7 | Show thank toasts here. | false |  | hidden on Forever | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Casters and buffs | `thank.mute` | string | Mute | 4 | Whose buffs show no toast: no one's, strangers', or your friends' and guildmates'. | none |  |  | host | modules/AutoThank.lua | whether the toast shows |
| Auto-thank | Filter | Casters and buffs | `thank.raidBuffsOnly` | bool | Raid buffs only | 15 | Auto-thank guesses at a buff: one of a minute or more that another player cast on you. With this on, only the raid buffs a stranger can give you show a toast. | false |  |  | host | modules/AutoThank.lua | whether the toast shows |

### Row and section counts

Counted from the schema, composed and `shownWhen` rows included in the state that shows the most at once: one glow style on the Icons tabs, a bloom shine look on the Shine sections. `skipRender` rows are left out, and hook widgets are listed above. Ceilings: 12 rows in a section, 6 sections in a tab (options-ui-§34).

| Page | Tab | Sections | Rows by section |
|---|---|---|---|
| General | Master controls | 1 | (no heading) 9 |
| General | Behavior | 2 | Sending 5, Pads and dials 4 |
| General | Window | 1 | (no heading) 4 |
| Groups | General | 1 | (no heading) 5 |
| Groups | When | 1 | (no heading) 2 |
| Pad | General | 1 | (no heading) 2, Visibility 3 |
| Pad | Groups | 1 | (no heading) 1 |
| Pad | Layout | 2 | Shape and size 6, Position 1 (its row is drawn by the hook) |
| Dial | General | 1 | (no heading) 2 |
| Dial | Groups | 1 | (no heading) 1 |
| Dial | Layout and animation | 4 | Shape and size 3, Position 2 (one row drawn by the hook), Open 3, Close 3 |
| Pad | Window | 2 | Background 3, Border 6 |
| Pad | Header | 4 | Size 1, Font 9, Background 3, Border 6 |
| Pad | Section titles | 4 | Size 1, Font 9, Background 3, Border 6 |
| Pad | Buttons | 6 | Size 2, Font 9, Background 4, Border 6, Button glow 5, Shine 9 |
| Dial | Wheel | 6 | Slices 6, Shine 9, Hub 5, Hub border 4, Hub circle 5, Pointer 6 |
| Dial | Paging | 5 | Page row 1, Arrows 8, Page indicator 9, Indicator border 4, Indicator background 5 |
| Dial | Text | 3 | Slice labels 11, Group labels 10, Tooltip 2 |
| Pad | Icons | 5 | Size and crop 2, Color 5, Border 7, Icon glow 8, Pixel border 5, Auto cast sparkles 3, Button (rotating rays) 1, Proc (flipbook) 2 (one of the last four at a time) |
| Dial | Icons | 5 | Size, offset and crop 3, Color 5, Border 7, Icon glow 8, Pixel border 5, Auto cast sparkles 3, Button (rotating rays) 1, Proc (flipbook) 2 (one of the last four at a time) |
| Auto-thank | General | 1 | (no heading) 3 |
| Auto-thank | Filter | 2 | Where 9, Casters and buffs 2 |

The fullest tab has 6 sections and the fullest section 11 rows, so nothing is over a ceiling. The Forever client draws the same counts, except *Where* on Auto-thank > Filter: 4 rows there, 9 on Retail. The longest label has 36 characters, against a budget of 40 (options-ui-§35).

## Elements a player sees

Marks: `R` a settings row, `T` a skin token, `L` a library row or field, `K` an allowed literal in the skin values gate, `n/a` cannot apply, and a dash for neither covered nor registered. There is no `## Fixed by design` section yet, so nothing carries `F`.

| Surface | Element | Where | Today | Kind | Mark |
|---|---|---|---|---|---|
| Pad | Scale | `modules/Pad.lua:521` | 1, times Master scale | size | `R:pad.layout.scale` |
| Pad | Position, spacing, orientation, columns | `modules/Pad_Layout.lua` | per pad | size | `R:pad.layout.*`, `R:pad.point` |
| Pad | Body, header, section title and button look | `modules/Pad_Render.lua` | the skin | look | `R` with `T` companions |
| Pad | Frame strata | `core/Constants.lua` LAYERS | DIALOG | layer | n/a, a documented deviation in `docs/ARCHITECTURE.md` with its own trigger |
| Pad | LOCKDOWN tag | `modules/Pad_Render.lua:610` | shown | what shows | `R:behavior.lockdownChip` |
| Pad | Padlock size | `modules/Pad_Render.lua:377` | 12 px | size | — |
| Pad | Label insets | `modules/Pad_Render.lua:404` | 4 px, 14 beside a padlock | geometry | — |
| Pad | Button tooltip | `modules/Pad_Render.lua:326` | always on | what shows | — |
| Pad | Header tooltip saying why groups show | `modules/Pad.lua:721` | on | what shows | `R:behavior.whyTooltips` |
| Pad | Sent, dropped and guarded flash | `modules/Pad.lua:57`, `modules/Pad_Render.lua:98` | 0.4 seconds at 45% | feedback | color `T`, time and strength — |
| Pad | Button glow and icon glow | `modules/Glow.lua` | off | look | `R:pad.button.glow*`, `R:pad.icon.glow*` |
| Dial | Slices, shine, hub, pointer, paging, labels | `modules/Dial_Render.lua` | per dial | look and size | `R` with `T` companions |
| Dial | Tags on the hub (stale, LOCKDOWN, TEST) | `modules/Dial_Render.lua:159` | 10 points | size | — |
| Dial | Hub strength at rest and under the pointer | `modules/Dial_Render.lua:157` | 80% and 100% | opacity | — |
| Dial | Slice tooltip side and offset | `modules/Dial_Render.lua:416` | right, 0 px | position | `R:dial.label.tooltipSide`, `R:dial.label.tooltipOffset` |
| Dial | Slice tooltip shown at all | `modules/Dial_Render.lua:543` | always on | what shows | — |
| Dial | Open and close animation | `modules/Anim.lua` | Rotate and scale, 0.2 seconds | look | `R:dial.anim.*` |
| Dial | Scale | `modules/Dial.lua:341` | Master scale | size | `L:Options.scale`, with `R:dial.radius` for one dial |
| Thank toast | Seconds on screen | `modules/AutoThank_Toast.lua:247` | 10 seconds | timing | — |
| Thank toast | Scale | `modules/AutoThank_Toast.lua:244` | 1, and Master scale does not reach it | size | — |
| Thank toast | Sound | `modules/AutoThank_Toast.lua:244` | none | sound | — |
| Thank toast | Position | `modules/AutoThank_Toast.lua:258` | top center, dragged | position | `/:reset thank.position`; no control on the page |
| Thank toast | Icon, inset and button size | `modules/AutoThank_Toast.lua:36` | 32 px, 12 px, 64 by 22 px | geometry | — |
| Thank toast | Fade at the end | `core/Constants.lua:37` | last 2 seconds | timing | — |
| Thank toast | Colors and face | `core/ToastSetup.lua` | the skin | look | `T` |
| Preview window | Size, dim level | `modules/PreviewWindow.lua:55` | 362 px wide, 45% dim | geometry | — |
| Preview window | Position | `modules/PreviewWindow.lua:109` | dragged and saved | position | saved with the profile |
| Callout editor | Size and place | `settings/CalloutPopup.lua:85` | 560 by up to 640 px, centered | geometry | — |
| Library windows | Scale and fades | `core/WidgetsSetup.lua:109` | 1, 0.2 seconds | size | `L:window.*` |
| Every surface | Typed colors | `tests/run.lua` | allowed list | look | `K` |

## Knobs the addon decides by

| Knob | Where | Today | Used by | Mark |
|---|---|---|---|---|
| Spam guard | `modules/SendEngine_Guard.lua` | 1 second | every press | `R:behavior.spamGuard` |
| Callout cooldown | `modules/Cooldown.lua` | 0 seconds, at most 60 | every send | `R:behavior.calloutCooldown`, `R:callout.cooldown` |
| Wait before a callout counts as dropped | `modules/SendEngine_Guard.lua:20` | 1.5 seconds | the echo tracker | — |
| Send sound | `modules/Pad.lua:826`, `modules/Dial.lua:675` | the game's whisper sound | a confirmed send | on or off is `R:behavior.sounds`; which sound — |
| Send sound channel | `modules/Pad.lua:826`, `modules/Dial.lua:675` | Master | a confirmed send | — |
| Drop mark kept on the dial | `modules/Dial.lua:49` | 5 seconds | a dropped callout | — |
| After sending glow | `modules/Glow.lua:55` | 1.5 seconds | Glow when: After sending | — |
| Shortest buff that is thanked | `core/Constants.lua:30` | 60 seconds | `UNIT_AURA`, hot | — |
| Wait per caster and spell | `core/Constants.lua:31` | 600 seconds | `UNIT_AURA`, hot | — |
| Gap between two toasts | `core/Constants.lua:32` | 1.5 seconds | the toast pump | — |
| Toasts on screen, waiting, after combat | `core/Constants.lua:33` | 3, 5 and 10 | the toast pump | — |
| Situation updates merged | `modules/Situation.lua:17` | 0.1 seconds | zone and group events | — |
| Lockdown read again after it lifts | `modules/Situation.lua:181` | 1 second | encounter and key end | — |
| Skin picker shown after login | `core/SkinSetup.lua:458` | 2 seconds | first run | — |
| Slices per ring, at most | `modules/Dial_Layout.lua:53` | 12, or 8 when a slice opens a ring | the ring layout | — |
| Dials with a key | `modules/Dial.lua:58` | 4 | `Bindings.xml` | —, asked for in GitHub issue #9 |
| Number keys that pick a slice | `modules/Dial_Layout.lua:51` | 1 to 8 | the open dial | — |
| Length of a callout | `modules/Bake.lua:18` | 255 bytes | the client | n/a, a client limit |
