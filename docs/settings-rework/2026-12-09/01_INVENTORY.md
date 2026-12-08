# Settings rework 2026-12-09: inventory and diagnosis

`/dev-copilot:wow-settings-rework`, Phase 1 (research). Read-only on addon code.

- **Addon:** Ka0s Quick Comms, at `1f2ab43` on `feat/2026-12-09-addon-polish`.
- **Standard:** Ka0s WoW Addon Standard **v2.128.0** (2026-12-08), fetched from
  `tusharsaxena/WowAddonStandards@master`: `STANDARDS.md`, then `options-ui`, `skinning`,
  `preview-mode`, `launcher`, `savedvariables`, `localization`, `testing`, `documentation` and
  `anti-patterns`, found through its Sections list.
- **Library:** LibKa0s v1.129.0 as vendored (`libs/LibKa0s/`; OptionsTabbed minor 3).
- **Earlier bundles:** none under `docs/settings-rework/`. The last layout pass was item 020
  (2026-10-24, `e364d64`), recorded in
  `Ka0sAddonsCommonTasks/docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/` (`inputs/layout/QuickComms.md`,
  `plan-data/accepted.json`, `plan-data/addendum-01.json`). Its owner rulings are the starting point
  here, and this bundle builds on them rather than redoing them. The ones that bind this proposal:

  | Item 020 id | What the owner decided | What it means here |
  |---|---|---|
  | QUI-L13 | accepted: the two glow headings are *Button glow* (Buttons) and *Icon glow* (Icons) | kept; the heading-stem question goes upstream (gap G2) |
  | QUI-L15 | accepted: *Unlock all pads / Lock all pads* stays on Pad > General, relabeled, its tooltip naming Lock frame | the duplicate master lock has a recorded ruling; kept |
  | QUI-L17 | **not accepted**: *Button style* stays on Pad > Layout | not re-proposed |
  | QUI-L19 | accepted: one Dial *Labels* tab with *Slice labels* and *Group labels* headings | kept as a merge; only the tab label changes (P4 below) |
  | QUI-L20 | **not accepted**: *Tooltip side* and *Tooltip offset* stay on Labels, last | not re-proposed |
  | QUI-L21 | accepted: *Slice gap* beside the slice count on Layout, its Gap heading removed | kept; the rows gain one heading (P3) |
  | QUI-L24 | accepted: Hub split into *Hub*, *Hub border* and *Hub circle* | kept; the three headings move with the Hub rows (P1) |
  | QUI-L31 | **not accepted**: sidebar names stay *Pad* and *Dial* | not re-proposed |
  | QUI-L33 | **not accepted**: the dial's ring listing stays its own tab (*Ring map*), not folded into Groups | not re-proposed |

  QUI-P23 (the Dial strip wrapping at ten tabs) was raised then. QUI-L19 brought the strip to nine,
  and the Animation tab (#13, 2026-11-01) took it back to ten. No ruling accepts ten.

The row table was built from the live schema, not from `docs/settings-panel.md`. A headless load
(`tests/loader.lua` on the kit's Retail profile) walked `NS.addon.Settings.Schema`, which holds 317 rows.
**Read by** comes from greps of each path or its block's config table under `core/`, `modules/` and
`settings/`.

## 1.2 The renderer's rules, read from the vendored library

| Rule | What the vendored code does | Where |
|---|---|---|
| Tab order | The strip is one tab per `group`, in the order the group's **first row** is declared across every row registered for the page. A host tab keyed by a group takes that group's place and may relabel it. Any other host tab goes ahead of the tab its `before` names, or last. The TOC load order of the settings files therefore decides the order of every schema tab. | `libs/LibKa0s/OptionsTabbed.lua:44-55` (`partition`), `:83-88` (`placeTab`), `:90-113` (`collectTabs`) |
| Subsection headings | A heading is drawn whenever a row's `subgroup` differs from the last one drawn in the group, so a subgroup that comes back after another draws its heading **twice**. The tracker resets at a group boundary. | `libs/LibKa0s/OptionsFlow.lua:107-112` (`startSubgroup`), `:84-91` |
| Rows with no `subgroup` | Draw no heading and do not reset the tracker. A row with no subgroup that comes after a subgroup sits visually under that subgroup's heading, and one that leads a tab sits unheaded. | `OptionsFlow.lua:108` |
| Hooks | `afterGroup` fires once per render after the group's last row, `afterSubgroup` once per render per (group, name) after the block's last row. Both run whether or not the last row is `skipRender`, because the loop calls `endSubgroup`/`endGroup` outside the `skipRender` test, and both flush the pending line first. | `OptionsFlow.lua:165-171`, `:181-192`, `:366-387` |
| Host tabs | `opts.tabs` entries keyed by a group render that group's rows themselves. On every editor page here (Groups, Pad, Dial) **every** tab is such a host tab (`Ed.Tabs`), so each tab's body is the page file's own render function, which calls `RenderRows` with `noHeadings = true` and lets subgroups draw. | `settings/Editors.lua:638-640`; `settings/Pads.lua:282-291`; `settings/Dials.lua:287-299`; `settings/Groups.lua:834-841` |
| Structured rows | `point` and `when` rows never reach the flow engine (`Ed.Scalar`). A page's Position block is the library's `PositionBlock`, appended by the host, with its Reset drawn by the `afterSubgroup` hook keyed `Position`. | `settings/Editors.lua:193-203`, `:215-229`; `settings/Pads.lua:230-246`; `settings/Dials.lua:236-260` |
| Tab state | Session-only (`ctx.activeTab`). A render that no longer draws the active tab heals to the first. A renamed tab key costs no migration. | `OptionsTabbed.lua:120-123` |

## 1.1 Host tabs, hooks, Defaults and drop-ins

| Page | Strip (in order) | Band | Host-drawn widgets and hooks | Defaults (what its tooltip says) |
|---|---|---|---|---|
| General | Master controls, Behavior, Skin (library `O.AppearanceTab`, key `Appearance`, keyed by the `skin.*` rows' group), Keybindings (library `O.KeybindingsTab`, last) | none | `afterGroup[Master controls]` = the composer's tail (Reset position \| Reset all settings) | the global reset: `O.ResetAllTooltip(O.KEYBINDS_UNCHANGED)` (`settings/Panel.lua:126-133`) |
| Groups | General, Callouts (host, `before = When`), When (host: drawers), What it sends (host listing) | `O.PageHeader`: Group picker, New group, Preview while editing (`behavior.previewOnEdit`, `skipRender`) | General: icon chooser, Duplicate group, Delete group…, a gray line and Restore built-in groups (page-wide); Callouts: Add callout, Reuse callout, reorder list | "Turn the selected group back on, turn Inherit when conditions back on, and turn Preview while editing back on. Its name, icon, parent, callouts and own When are kept." |
| Pad | General, Groups, Layout, Window, Header, Section titles, Buttons, Icons (**8**) | `O.PageBanner`: Pad picker, New pad | General: Show this pad (while closed), **Unlock all pads** (the master `locked` path) \| Delete pad…; Groups: Add group and the reorder list; Layout: the Position block (X, Y) and `afterSubgroup[Position]` = Reset this pad's position | "Put the selected pad's visibility, groups-as, layout, header, section titles, window, buttons and icons back to their defaults, and turn it on. Its name, groups and position are kept." |
| Dial | General, Groups, Layout, Slices, Hub, Paging, Labels, Icons, Animation, Ring map (host, last) (**10**) | `O.PageBanner`: Dial picker, New dial | General: a gray line pointing at General page > Keybindings, Delete dial…; Groups: Add group and the reorder list; Layout: Open at under Position, then X, Y and Reset; Ring map: the ring listing | "Put the selected dial's groups-as, layout, slices, hub, paging, labels, tooltip placement, icons and animation back to their defaults, and turn it on. Its name, groups, position and key are kept." |
| Auto-thank | General, Where, Filter (`untabbedSkipRender`) | none | none | "Put auto-thank's settings back to their defaults. The toast's position is kept." (`thank.position` is reset-exempt) |
| Profiles | AceDBOptions, untabbed (options-ui-§13 exemption) | | | |

- **Library drop-ins.** Master controls is the `MasterControls` composer (`settings/Panel.lua`, its
  one `extra` *Preview as*). Its page, group and words are the library's. The Skin tab and the
  Keybindings tab are library host tabs on the General page. The Font, Border and color blocks on the Pad
  and Dial pages come from `FontGroup`, `BorderGroup` and `ColorPair` with the host's `page`, `group` and
  `subgroup`, and their labels and tooltips are the library's.
- **Pages without an optional library.** Every page registers through `RegisterOptionsPage`, which the
  degradation stub swallows when LibKa0s is missing (`settings/OptionsSetup.lua`). Auto-thank's rows are
  added only when the composers are live (`settings/AutoThank.lua:89`). No page's rows depend on an
  optional third-party library.
- **Duplicates.** One control is drawn on two pages: the master lock, as *Lock frame* on General >
  Master controls and as *Unlock all pads* / *Lock all pads* on Pad > General
  (`settings/Pads.lua:189-199`). `git log -S'Unlock pads'` finds `33086fe` (2026-10-13, the first Pad
  page) and `e364d64` (item 020), where the owner accepted QUI-L15 and kept it with an "all" label and a
  tooltip naming Lock frame. That is a recorded ruling, not a port carry-over. Keybindings is drawn only
  on the General page, and the Dial General tab carries a pointer to it, not a second editor.
- **Location strings** (`locales/`), checked against options-ui-§21:
  - `enUS_Settings.lua:236` (Inherit when conditions, Groups > When): "… Set the parent on the General
    tab." This is not in the `<Page> > <Tab>` form, and it does not quote the row's label (*Parent group*).
  - `enUS_Settings.lua:785` (Glow style, Pad > Buttons > Button glow): "Drawn at the Icons tab's default
    knobs." This is not in the `<Page> > <Tab>` form.
  - `enUS_Settings.lua:255`, `:485`, `:789` and `:467`/`:476` use "the General page > Master
    controls", "the General page > Keybindings" and "Pad > Groups". All three are in form.

## 1.1 The row inventory

Every row in schema order, 317 in all: General 25, Groups 8, the callout popup 8, Pad 128, Dial 133 and
Auto-thank 15. *Flags* lists `startsLine`, `skipRender`, `sessionOnly`, `disabledIf` and
`shownWhen:<selector>`. A host-drawn control with no row (Show this pad, Unlock all pads, Delete …,
Add group, the reorder lists, X/Y, Reset position, the Ring map and What it sends listings, the When
drawers) is listed in the table above, not here.

| # | Path | Page | Tab (`group`) | Subsection (`subgroup`) | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|
| 1 | `enabled` (Enable Ka0s Quick Comms) | General | Master controls | — | bool | startsLine | core/LifecycleSetup.lua, core/QuickComms.lua | the whole addon (stand-down) |
| 2 | `visibility` (General visibility) | General | Master controls | — | string | — | modules/Surfaces.lua | every pad and dial (decision: when shown) |
| 3 | `scale` (Master scale) | General | Master controls | — | number | startsLine | modules/Pad.lua, modules/Dial.lua | every pad and dial (size) |
| 4 | `alpha` (Master opacity) | General | Master controls | — | number | — | modules/Pad.lua, modules/Dial.lua | every pad and dial (opacity) |
| 5 | `locked` (Lock frame) | General | Master controls | — | bool | startsLine | modules/Pad.lua (drag strip) | every pad (drag) |
| 6 | `state.debugConsole` (Debug console) | General | Master controls | — | bool | sessionOnly | settings/Schema.lua, settings/Panel.lua (LibKa0s DebugLog) | the debug console window |
| 7 | `global.minimap.shown` (Minimap button) | General | Master controls | — | bool | startsLine | core/LauncherSetup.lua | the minimap button |
| 8 | `state.testMode` (Test mode) | General | Master controls | — | bool | sessionOnly | modules/Preview.lua, modules/Pad.lua, modules/AutoThank_Toast.lua | every pad and dial (placeholder content) |
| 9 | `state.previewAs` (Preview as) | General | Master controls | — | string | startsLine sessionOnly | modules/Preview.lua, modules/PreviewWindow.lua | every pad and dial and the preview window (decision: situation) |
| 10 | `behavior.soloFallback` (When you are solo) | General | Behavior | Sending | string | — | modules/Channels.lua, modules/Bake.lua, modules/Preview.lua, modules/Surfaces.lua | a send (decision: channel when solo) |
| 11 | `behavior.spamGuard` (Spam guard (seconds)) | General | Behavior | Sending | number | — | modules/SendEngine.lua | a send (decision: throttle) |
| 12 | `behavior.sounds` (Play a sound on send) | General | Behavior | Sending | bool | — | modules/Pad.lua, modules/Dial.lua | a send (sound) |
| 13 | `behavior.dropNotes` (Note dropped callouts in chat) | General | Behavior | Sending | bool | — | modules/SendEngine.lua | chat (a dropped-callout note) |
| 14 | `behavior.autoPromote` (Put instance-specific groups first) | General | Behavior | Pads and dials | bool | — | modules/Resolver.lua, modules/Surfaces.lua | pads and dials (decision: group order) |
| 15 | `behavior.lockdownChip` (Show the LOCKDOWN tag) | General | Behavior | Pads and dials | bool | — | modules/Pad.lua, modules/Dial.lua, modules/Surfaces.lua | pad header and dial (a tag) |
| 16 | `behavior.whyTooltips` (Explain why groups show (tooltips)) | General | Behavior | Pads and dials | bool | — | modules/Pad.lua, modules/Dial.lua | pad and dial tooltips |
| 17 | `behavior.previewOnEdit` (Preview while editing) | Groups | General | — | bool | skipRender | modules/Preview.lua | every pad and dial while the Groups page shows (decision) |
| 18 | `role` (Role) | General | Behavior | Your role | string | — | modules/Situation.lua, modules/Resolver.lua (Role condition), modules/Surfaces.lua | pads and dials (decision: which groups match) |
| 19 | `skin.source` (Skin source) | General | Appearance | — | string | skipRender | core/SkinSetup.lua (LibKa0s Skin) | every window, pad, dial and, unless ignored, the settings panel |
| 20 | `skin.skin` (Skin) | General | Appearance | — | string | skipRender | core/SkinSetup.lua (LibKa0s Skin) | every window, pad, dial and, unless ignored, the settings panel |
| 21 | `skin.ignorePanel` (Ignore settings panel) | General | Appearance | — | bool | skipRender | core/SkinSetup.lua (LibKa0s Skin) | every window, pad, dial and, unless ignored, the settings panel |
| 22 | `skin.ignoreFonts` (Ignore fonts) | General | Appearance | — | bool | skipRender | core/SkinSetup.lua (LibKa0s Skin) | every window, pad, dial and, unless ignored, the settings panel |
| 23 | `skin.font` (Font) | General | Appearance | — | string | skipRender | core/SkinSetup.lua (LibKa0s Skin) | every window, pad, dial and, unless ignored, the settings panel |
| 24 | `skin.texture` (Texture) | General | Appearance | — | string | skipRender | core/SkinSetup.lua (LibKa0s Skin) | every window, pad, dial and, unless ignored, the settings panel |
| 25 | `skin.outline` (Font outline) | General | Appearance | — | string | skipRender | core/SkinSetup.lua (LibKa0s Skin) | every window, pad, dial and, unless ignored, the settings panel |
| 26 | `skin.pickerSeen` (Skin picker seen) | General | Appearance | — | bool | skipRender | core/SkinSetup.lua (LibKa0s Skin) | every window, pad, dial and, unless ignored, the settings panel |
| 27 | `callout.name` (Name) | (callout popup) | General | — | string | — | modules/Bake.lua, modules/SendEngine.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one callout (what it sends, its icon) |
| 28 | `callout.text` (Text) | (callout popup) | General | — | string | — | modules/Bake.lua, modules/SendEngine.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one callout (what it sends, its icon) |
| 29 | `callout.channel` (Channel) | (callout popup) | General | — | string | — | modules/Bake.lua, modules/SendEngine.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one callout (what it sends, its icon) |
| 30 | `callout.emote` (Game emote) | (callout popup) | General | — | string | — | modules/Bake.lua, modules/SendEngine.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one callout (what it sends, its icon) |
| 31 | `callout.ping` (Ping) | (callout popup) | General | — | string | — | modules/Bake.lua, modules/SendEngine.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one callout (what it sends, its icon) |
| 32 | `callout.marker` (Raid marker) | (callout popup) | General | — | number | — | modules/Bake.lua, modules/SendEngine.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one callout (what it sends, its icon) |
| 33 | `callout.icon` (Icon) | (callout popup) | General | — | string | — | modules/Bake.lua, modules/SendEngine.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one callout (what it sends, its icon) |
| 34 | `callout.iconColor` (Icon color) | (callout popup) | General | — | string | — | modules/Bake.lua, modules/SendEngine.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one callout (what it sends, its icon) |
| 35 | `group.name` (Name) | Groups | General | — | string | — | modules/Library.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one group (identity, icon) |
| 36 | `group.icon` (Icon) | Groups | General | — | string | — | modules/Library.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one group (identity, icon) |
| 37 | `group.iconColor` (Icon color) | Groups | General | — | string | — | modules/Library.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one group (identity, icon) |
| 38 | `group.enabled` (Enable this group) | Groups | General | — | bool | — | modules/Library.lua, modules/Pad_Render.lua, modules/Dial_Render.lua | one group (identity, icon) |
| 39 | `group.parent` (Parent group) | Groups | General | — | string | — | modules/Library.lua, modules/Surfaces.lua | pads and dials (nesting) |
| 40 | `group.inheritWhen` (Inherit when conditions) | Groups | When | — | bool | — | modules/Resolver.lua (WhenOf) | pads and dials (decision: when a group shows) |
| 41 | `group.when` (When) | Groups | When | — | when | — | modules/Resolver.lua | pads and dials (decision: when a group shows) |
| 42 | `pad.name` (Name) | Pad | General | — | string | — | modules/Pad.lua | the pad (picker, header) |
| 43 | `pad.enabled` (Enable this pad) | Pad | General | — | bool | — | modules/Surfaces.lua | the pad (shown or not) |
| 44 | `pad.look.visibility` (Visibility) | Pad | General | Visibility | string | — | modules/Surfaces.lua, modules/Pad.lua | the pad (decision: when shown) |
| 45 | `pad.look.fade` (Fade) | Pad | General | Visibility | string | — | modules/Pad.lua | the pad (opacity) |
| 46 | `pad.look.fadeAlpha` (Faded opacity) | Pad | General | Visibility | number | — | modules/Pad.lua | the pad (opacity) |
| 47 | `pad.groupsAs` (Show groups as) | Pad | Groups | — | string | — | modules/Pad_Layout.lua, modules/Library.lua | the pad (sections or tabs) |
| 48 | `pad.layout.orientation` (Orientation) | Pad | Layout | — | string | — | modules/Pad.lua, modules/Pad_Layout.lua | the pad (shape and size) |
| 49 | `pad.layout.columns` (Grid columns) | Pad | Layout | — | number | disabledIf | modules/Pad.lua, modules/Pad_Layout.lua | the pad (shape and size) |
| 50 | `pad.layout.growth` (Growth) | Pad | Layout | — | string | — | modules/Pad.lua, modules/Pad_Layout.lua | the pad (shape and size) |
| 51 | `pad.layout.style` (Button style) | Pad | Layout | — | string | — | modules/Pad.lua, modules/Pad_Layout.lua | the pad (shape and size) |
| 52 | `pad.layout.scale` (Pad scale) | Pad | Layout | — | number | — | modules/Pad.lua, modules/Pad_Layout.lua | the pad (shape and size) |
| 53 | `pad.layout.spacing` (Button spacing) | Pad | Layout | — | number | — | modules/Pad.lua, modules/Pad_Layout.lua | the pad (shape and size) |
| 54 | `pad.point` (Position) | Pad | Layout | — | point | — | modules/Pad.lua | the pad (position) |
| 55 | `dial.name` (Name) | Dial | General | — | string | — | modules/Dial.lua | the dial (picker, title) |
| 56 | `dial.enabled` (Enable this dial) | Dial | General | — | bool | — | modules/Surfaces.lua | the dial (armed or not) |
| 57 | `dial.mode` (Show groups as) | Dial | Groups | — | string | — | modules/Dial_Layout.lua, modules/Library.lua | the dial (rings: categories or flat) |
| 58 | `dial.slices` (Slices per ring) | Dial | Layout | — | number | — | modules/Dial_Layout.lua | the dial (slices per ring, paging) |
| 59 | `dial.radius` (Ring radius) | Dial | Layout | — | number | — | modules/Dial_Layout.lua, modules/Dial_Render.lua | the dial (size) |
| 60 | `dial.slice.gap` (Slice gap) | Dial | Layout | — | number | startsLine | modules/Dial_Slices.lua, modules/Dial_Layout.lua | the dial slices (gap; Auto count) |
| 61 | `dial.openAt` (Open at) | Dial | Layout | Position | string | — | modules/Dial.lua, modules/Dial_Secure.lua | the dial (where it opens) |
| 62 | `dial.point` (Position) | Dial | Layout | — | point | — | modules/Dial.lua | the dial (position) |
| 63 | `pad.look.background` (Background color) | Pad | Window | Background | color | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 64 | `pad.look.useClassColorBackground` (Use class color) | Pad | Window | Background | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 65 | `pad.look.backgroundFromSkin` (Use the skin's color) | Pad | Window | Background | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 66 | `pad.look.borderStyle` (Border style) | Pad | Window | Border | string | startsLine disabledIf | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 67 | `pad.look.borderSize` (Border thickness (px)) | Pad | Window | Border | number | disabledIf | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 68 | `pad.look.borderColor` (Border color) | Pad | Window | Border | color | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 69 | `pad.look.useClassColorBorder` (Use class color) | Pad | Window | Border | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 70 | `pad.look.borderStyleFromSkin` (Use the skin's border) | Pad | Window | Border | bool | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 71 | `pad.look.borderColorFromSkin` (Use the skin's color) | Pad | Window | Border | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad window (background, border) |
| 72 | `pad.header.height` (Header height) | Pad | Header | Size | number | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 73 | `pad.header.font` (Font) | Pad | Header | Font | string | startsLine disabledIf | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 74 | `pad.header.fontSize` (Font size) | Pad | Header | Font | number | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 75 | `pad.header.fontColor` (Font color) | Pad | Header | Font | color | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 76 | `pad.header.useClassColorFont` (Use class color) | Pad | Header | Font | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 77 | `pad.header.fontFlags` (Font flags) | Pad | Header | Font | string | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 78 | `pad.header.fontShadow` (Font shadow) | Pad | Header | Font | bool | disabledIf | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 79 | `pad.header.fontFromSkin` (Use the skin's font) | Pad | Header | Font | bool | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 80 | `pad.header.fontColorFromSkin` (Use the skin's color) | Pad | Header | Font | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 81 | `pad.header.fontShadowFromSkin` (Use the skin's shadow) | Pad | Header | Font | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 82 | `pad.header.background` (Background color) | Pad | Header | Background | color | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 83 | `pad.header.useClassColorBackground` (Use class color) | Pad | Header | Background | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 84 | `pad.header.backgroundFromSkin` (Use the skin's color) | Pad | Header | Background | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 85 | `pad.header.borderStyle` (Border style) | Pad | Header | Border | string | startsLine disabledIf | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 86 | `pad.header.borderSize` (Border thickness (px)) | Pad | Header | Border | number | disabledIf | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 87 | `pad.header.borderColor` (Border color) | Pad | Header | Border | color | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 88 | `pad.header.useClassColorBorder` (Use class color) | Pad | Header | Border | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 89 | `pad.header.borderStyleFromSkin` (Use the skin's border) | Pad | Header | Border | bool | startsLine | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 90 | `pad.header.borderColorFromSkin` (Use the skin's color) | Pad | Header | Border | bool | — | modules/Pad.lua, modules/Pad_Render.lua | the pad header row |
| 91 | `pad.section.height` (Section title height (0 = automatic)) | Pad | Section titles | Size | number | startsLine | modules/Pad_Render.lua | the pad section titles |
| 92 | `pad.section.font` (Font) | Pad | Section titles | Font | string | startsLine disabledIf | modules/Pad_Render.lua | the pad section titles |
| 93 | `pad.section.fontSize` (Font size) | Pad | Section titles | Font | number | — | modules/Pad_Render.lua | the pad section titles |
| 94 | `pad.section.fontColor` (Font color) | Pad | Section titles | Font | color | startsLine | modules/Pad_Render.lua | the pad section titles |
| 95 | `pad.section.useClassColorFont` (Use class color) | Pad | Section titles | Font | bool | — | modules/Pad_Render.lua | the pad section titles |
| 96 | `pad.section.fontFlags` (Font flags) | Pad | Section titles | Font | string | — | modules/Pad_Render.lua | the pad section titles |
| 97 | `pad.section.fontShadow` (Font shadow) | Pad | Section titles | Font | bool | disabledIf | modules/Pad_Render.lua | the pad section titles |
| 98 | `pad.section.fontFromSkin` (Use the skin's font) | Pad | Section titles | Font | bool | startsLine | modules/Pad_Render.lua | the pad section titles |
| 99 | `pad.section.fontColorFromSkin` (Use the skin's color) | Pad | Section titles | Font | bool | — | modules/Pad_Render.lua | the pad section titles |
| 100 | `pad.section.fontShadowFromSkin` (Use the skin's shadow) | Pad | Section titles | Font | bool | — | modules/Pad_Render.lua | the pad section titles |
| 101 | `pad.section.background` (Background color) | Pad | Section titles | Background | color | startsLine | modules/Pad_Render.lua | the pad section titles |
| 102 | `pad.section.useClassColorBackground` (Use class color) | Pad | Section titles | Background | bool | — | modules/Pad_Render.lua | the pad section titles |
| 103 | `pad.section.backgroundFromSkin` (Use the skin's color) | Pad | Section titles | Background | bool | — | modules/Pad_Render.lua | the pad section titles |
| 104 | `pad.section.borderStyle` (Border style) | Pad | Section titles | Border | string | startsLine disabledIf | modules/Pad_Render.lua | the pad section titles |
| 105 | `pad.section.borderSize` (Border thickness (px)) | Pad | Section titles | Border | number | disabledIf | modules/Pad_Render.lua | the pad section titles |
| 106 | `pad.section.borderColor` (Border color) | Pad | Section titles | Border | color | startsLine | modules/Pad_Render.lua | the pad section titles |
| 107 | `pad.section.useClassColorBorder` (Use class color) | Pad | Section titles | Border | bool | — | modules/Pad_Render.lua | the pad section titles |
| 108 | `pad.section.borderStyleFromSkin` (Use the skin's border) | Pad | Section titles | Border | bool | startsLine | modules/Pad_Render.lua | the pad section titles |
| 109 | `pad.section.borderColorFromSkin` (Use the skin's color) | Pad | Section titles | Border | bool | — | modules/Pad_Render.lua | the pad section titles |
| 110 | `pad.button.width` (Button width) | Pad | Buttons | Size | number | startsLine | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 111 | `pad.button.height` (Button height (0 = automatic)) | Pad | Buttons | Size | number | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 112 | `pad.button.font` (Font) | Pad | Buttons | Font | string | startsLine disabledIf | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 113 | `pad.button.fontSize` (Font size) | Pad | Buttons | Font | number | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 114 | `pad.button.fontColor` (Font color) | Pad | Buttons | Font | color | startsLine | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 115 | `pad.button.useClassColorFont` (Use class color) | Pad | Buttons | Font | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 116 | `pad.button.fontFlags` (Font flags) | Pad | Buttons | Font | string | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 117 | `pad.button.fontShadow` (Font shadow) | Pad | Buttons | Font | bool | disabledIf | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 118 | `pad.button.fontFromSkin` (Use the skin's font) | Pad | Buttons | Font | bool | startsLine | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 119 | `pad.button.fontColorFromSkin` (Use the skin's color) | Pad | Buttons | Font | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 120 | `pad.button.fontShadowFromSkin` (Use the skin's shadow) | Pad | Buttons | Font | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 121 | `pad.button.background` (Background color) | Pad | Buttons | Background | color | startsLine | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 122 | `pad.button.useClassColorBackground` (Use class color) | Pad | Buttons | Background | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 123 | `pad.button.backgroundFromSkin` (Use the skin's color) | Pad | Buttons | Background | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 124 | `pad.button.textureFromSkin` (Use the skin's texture) | Pad | Buttons | Background | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 125 | `pad.button.borderStyle` (Border style) | Pad | Buttons | Border | string | startsLine disabledIf | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 126 | `pad.button.borderSize` (Border thickness (px)) | Pad | Buttons | Border | number | disabledIf | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 127 | `pad.button.borderColor` (Border color) | Pad | Buttons | Border | color | startsLine | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 128 | `pad.button.useClassColorBorder` (Use class color) | Pad | Buttons | Border | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 129 | `pad.button.borderStyleFromSkin` (Use the skin's border) | Pad | Buttons | Border | bool | startsLine | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 130 | `pad.button.borderColorFromSkin` (Use the skin's color) | Pad | Buttons | Border | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 131 | `pad.button.glowEnabled` (Glow) | Pad | Buttons | Button glow | bool | startsLine | modules/Pad_Render.lua, modules/Glow.lua | the pad buttons (glow) |
| 132 | `pad.button.glowType` (Glow style) | Pad | Buttons | Button glow | string | disabledIf | modules/Pad_Render.lua, modules/Glow.lua | the pad buttons (glow) |
| 133 | `pad.button.glowColor` (Glow color) | Pad | Buttons | Button glow | color | startsLine | modules/Pad_Render.lua, modules/Glow.lua | the pad buttons (glow) |
| 134 | `pad.button.useClassColorGlow` (Use class color) | Pad | Buttons | Button glow | bool | — | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 135 | `pad.button.glowColorFromSkin` (Use the skin's color) | Pad | Buttons | Button glow | bool | — | modules/Pad_Render.lua, modules/Glow.lua | the pad buttons (glow) |
| 136 | `pad.button.shineLook` (Shine look) | Pad | Buttons | Shine | string | startsLine | modules/Shine.lua, modules/Pad_Render.lua | the pad buttons (shine overlay) |
| 137 | `pad.button.shineStrength` (Shine strength) | Pad | Buttons | Shine | number | disabledIf | modules/Shine.lua, modules/Pad_Render.lua | the pad buttons (shine overlay) |
| 138 | `pad.button.shineTint` (Shine tint) | Pad | Buttons | Shine | color | startsLine disabledIf | modules/Shine.lua, modules/Pad_Render.lua | the pad buttons (shine overlay) |
| 139 | `pad.button.useClassColorShineTint` (Use class color) | Pad | Buttons | Shine | bool | disabledIf | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 140 | `pad.button.shineFromSkin` (Use the skin's shine) | Pad | Buttons | Shine | bool | — | modules/Shine.lua, modules/Pad_Render.lua | the pad buttons (shine overlay) |
| 141 | `pad.button.shineBloomA` (Bloom color A) | Pad | Buttons | Shine | color | startsLine shownWhen:pad.button.shineLook | modules/Shine.lua, modules/Pad_Render.lua | the pad buttons (shine overlay) |
| 142 | `pad.button.useClassColorShineBloomA` (Use class color) | Pad | Buttons | Shine | bool | shownWhen:pad.button.shineLook | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 143 | `pad.button.shineBloomB` (Bloom color B) | Pad | Buttons | Shine | color | startsLine shownWhen:pad.button.shineLook | modules/Shine.lua, modules/Pad_Render.lua | the pad buttons (shine overlay) |
| 144 | `pad.button.useClassColorShineBloomB` (Use class color) | Pad | Buttons | Shine | bool | shownWhen:pad.button.shineLook | modules/Pad_Render.lua, modules/Pad_Layout.lua | the pad buttons |
| 145 | `dial.slice.background` (Slice color) | Dial | Slices | Colors | color | startsLine | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 146 | `dial.slice.useClassColorBackground` (Use class color) | Dial | Slices | Colors | bool | — | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 147 | `dial.slice.backgroundFromSkin` (Use the skin's color) | Dial | Slices | Colors | bool | — | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 148 | `dial.slice.highlight` (Highlight color) | Dial | Slices | Colors | color | startsLine | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 149 | `dial.slice.useClassColorHighlight` (Use class color) | Dial | Slices | Colors | bool | — | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 150 | `dial.slice.highlightFromSkin` (Use the skin's color) | Dial | Slices | Colors | bool | — | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 151 | `dial.slice.shineLook` (Shine look) | Dial | Slices | Shine | string | startsLine | modules/Shine.lua, modules/Dial_Slices.lua | the dial slices (shine overlay) |
| 152 | `dial.slice.shineStrength` (Shine strength) | Dial | Slices | Shine | number | disabledIf | modules/Shine.lua, modules/Dial_Slices.lua | the dial slices (shine overlay) |
| 153 | `dial.slice.shineTint` (Shine tint) | Dial | Slices | Shine | color | startsLine disabledIf | modules/Shine.lua, modules/Dial_Slices.lua | the dial slices (shine overlay) |
| 154 | `dial.slice.useClassColorShineTint` (Use class color) | Dial | Slices | Shine | bool | disabledIf | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 155 | `dial.slice.shineFromSkin` (Use the skin's shine) | Dial | Slices | Shine | bool | — | modules/Shine.lua, modules/Dial_Slices.lua | the dial slices (shine overlay) |
| 156 | `dial.slice.shineBloomA` (Bloom color A) | Dial | Slices | Shine | color | startsLine shownWhen:dial.slice.shineLook | modules/Shine.lua, modules/Dial_Slices.lua | the dial slices (shine overlay) |
| 157 | `dial.slice.useClassColorShineBloomA` (Use class color) | Dial | Slices | Shine | bool | shownWhen:dial.slice.shineLook | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 158 | `dial.slice.shineBloomB` (Bloom color B) | Dial | Slices | Shine | color | startsLine shownWhen:dial.slice.shineLook | modules/Shine.lua, modules/Dial_Slices.lua | the dial slices (shine overlay) |
| 159 | `dial.slice.useClassColorShineBloomB` (Use class color) | Dial | Slices | Shine | bool | shownWhen:dial.slice.shineLook | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 160 | `dial.hub.style` (Hub style) | Dial | Hub | Hub | string | startsLine | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 161 | `dial.hub.size` (Hub size) | Dial | Hub | Hub | number | — | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 162 | `dial.hub.background` (Backdrop color) | Dial | Hub | Hub | color | startsLine | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 163 | `dial.hub.useClassColorBackground` (Use class color) | Dial | Hub | Hub | bool | — | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 164 | `dial.hub.backgroundFromSkin` (Use the skin's color) | Dial | Hub | Hub | bool | — | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 165 | `dial.hub.borderSize` (Hub border size) | Dial | Hub | Hub border | number | startsLine disabledIf | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 166 | `dial.hub.borderColor` (Hub border color) | Dial | Hub | Hub border | color | startsLine | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 167 | `dial.hub.useClassColorBorder` (Use class color) | Dial | Hub | Hub border | bool | — | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 168 | `dial.hub.borderColorFromSkin` (Use the skin's color) | Dial | Hub | Hub border | bool | — | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 169 | `dial.hub.circleSize` (Circle size) | Dial | Hub | Hub circle | number | startsLine | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 170 | `dial.hub.lineWidth` (Line width) | Dial | Hub | Hub circle | number | disabledIf | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 171 | `dial.hub.circleColor` (Circle color) | Dial | Hub | Hub circle | color | startsLine | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 172 | `dial.hub.useClassColorCircle` (Use class color) | Dial | Hub | Hub circle | bool | — | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 173 | `dial.hub.circleColorFromSkin` (Use the skin's color) | Dial | Hub | Hub circle | bool | — | modules/Dial_Render.lua, modules/Dial_Layout.lua | the dial hub |
| 174 | `dial.slice.pointerShow` (Show pointer) | Dial | Hub | Pointer | bool | startsLine | modules/Dial_Render.lua | the dial pointer |
| 175 | `dial.slice.pointerSize` (Pointer size) | Dial | Hub | Pointer | number | disabledIf | modules/Dial_Render.lua | the dial pointer |
| 176 | `dial.slice.pointerOffset` (Pointer offset (0 = automatic)) | Dial | Hub | Pointer | number | startsLine disabledIf | modules/Dial_Render.lua | the dial pointer |
| 177 | `dial.slice.pointerColor` (Pointer color) | Dial | Hub | Pointer | color | startsLine disabledIf | modules/Dial_Render.lua | the dial pointer |
| 178 | `dial.slice.useClassColorPointer` (Use class color) | Dial | Hub | Pointer | bool | disabledIf | modules/Dial_Slices.lua | the dial slices (fill, highlight) |
| 179 | `dial.slice.pointerColorFromSkin` (Use the skin's color) | Dial | Hub | Pointer | bool | disabledIf | modules/Dial_Render.lua | the dial pointer |
| 180 | `dial.page.offset` (Distance below labels) | Dial | Paging | Page row | number | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 181 | `dial.page.arrowSize` (Arrow size) | Dial | Paging | Arrows | number | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 182 | `dial.page.arrowGap` (Arrow spacing) | Dial | Paging | Arrows | number | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 183 | `dial.page.arrowColor` (Arrow color) | Dial | Paging | Arrows | color | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 184 | `dial.page.useClassColorArrow` (Use class color) | Dial | Paging | Arrows | bool | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 185 | `dial.page.arrowColorFromSkin` (Use the skin's color) | Dial | Paging | Arrows | bool | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 186 | `dial.page.plateColor` (Arrow background) | Dial | Paging | Arrows | color | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 187 | `dial.page.useClassColorPlate` (Use class color) | Dial | Paging | Arrows | bool | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 188 | `dial.page.plateColorFromSkin` (Use the skin's color) | Dial | Paging | Arrows | bool | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 189 | `dial.page.dotSize` (Dot size) | Dial | Paging | Page indicator | number | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 190 | `dial.page.pillWidth` (Current page width) | Dial | Paging | Page indicator | number | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 191 | `dial.page.dotGap` (Dot spacing) | Dial | Paging | Page indicator | number | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 192 | `dial.page.currentColor` (Current page color) | Dial | Paging | Page indicator | color | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 193 | `dial.page.useClassColorCurrent` (Use class color) | Dial | Paging | Page indicator | bool | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 194 | `dial.page.currentColorFromSkin` (Use the skin's color) | Dial | Paging | Page indicator | bool | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 195 | `dial.page.dotColor` (Other pages color) | Dial | Paging | Page indicator | color | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 196 | `dial.page.useClassColorDot` (Use class color) | Dial | Paging | Page indicator | bool | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 197 | `dial.page.dotColorFromSkin` (Use the skin's color) | Dial | Paging | Page indicator | bool | — | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 198 | `dial.page.dotBorder` (Dot border (0 = none)) | Dial | Paging | Indicator border | number | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 199 | `dial.page.dotBorderColor` (Dot border color) | Dial | Paging | Indicator border | color | startsLine disabledIf | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 200 | `dial.page.useClassColorDotBorder` (Use class color) | Dial | Paging | Indicator border | bool | disabledIf | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 201 | `dial.page.dotBorderColorFromSkin` (Use the skin's color) | Dial | Paging | Indicator border | bool | disabledIf | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 202 | `dial.page.dotBackShow` (Show indicator background) | Dial | Paging | Indicator background | bool | startsLine | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 203 | `dial.page.dotBackPadding` (Background padding) | Dial | Paging | Indicator background | number | disabledIf | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 204 | `dial.page.dotBackColor` (Indicator background) | Dial | Paging | Indicator background | color | startsLine disabledIf | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 205 | `dial.page.useClassColorDotBack` (Use class color) | Dial | Paging | Indicator background | bool | disabledIf | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 206 | `dial.page.dotBackColorFromSkin` (Use the skin's color) | Dial | Paging | Indicator background | bool | disabledIf | modules/Dial_Render.lua | the dial page row (arrows, dots) |
| 207 | `dial.label.show` (Show slice labels) | Dial | Labels | Slice labels | bool | startsLine | modules/Dial_Render.lua | the dial slice labels |
| 208 | `dial.label.offset` (Label offset (0 = automatic)) | Dial | Labels | Slice labels | number | disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 209 | `dial.label.font` (Font) | Dial | Labels | Slice labels | string | startsLine disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 210 | `dial.label.fontSize` (Font size) | Dial | Labels | Slice labels | number | disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 211 | `dial.label.fontColor` (Font color) | Dial | Labels | Slice labels | color | startsLine disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 212 | `dial.label.useClassColorFont` (Use class color) | Dial | Labels | Slice labels | bool | disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 213 | `dial.label.fontFlags` (Font flags) | Dial | Labels | Slice labels | string | disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 214 | `dial.label.fontShadow` (Font shadow) | Dial | Labels | Slice labels | bool | disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 215 | `dial.label.fontFromSkin` (Use the skin's font) | Dial | Labels | Slice labels | bool | startsLine disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 216 | `dial.label.fontColorFromSkin` (Use the skin's color) | Dial | Labels | Slice labels | bool | disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 217 | `dial.label.fontShadowFromSkin` (Use the skin's shadow) | Dial | Labels | Slice labels | bool | disabledIf | modules/Dial_Render.lua | the dial slice labels |
| 218 | `dial.title.show` (Show group labels) | Dial | Labels | Group labels | bool | startsLine | modules/Dial_Render.lua | the dial ring title |
| 219 | `dial.title.font` (Font) | Dial | Labels | Group labels | string | startsLine disabledIf | modules/Dial_Render.lua | the dial ring title |
| 220 | `dial.title.fontSize` (Font size) | Dial | Labels | Group labels | number | disabledIf | modules/Dial_Render.lua | the dial ring title |
| 221 | `dial.title.fontColor` (Font color) | Dial | Labels | Group labels | color | startsLine disabledIf | modules/Dial_Render.lua | the dial ring title |
| 222 | `dial.title.useClassColorFont` (Use class color) | Dial | Labels | Group labels | bool | disabledIf | modules/Dial_Render.lua | the dial ring title |
| 223 | `dial.title.fontFlags` (Font flags) | Dial | Labels | Group labels | string | disabledIf | modules/Dial_Render.lua | the dial ring title |
| 224 | `dial.title.fontShadow` (Font shadow) | Dial | Labels | Group labels | bool | disabledIf | modules/Dial_Render.lua | the dial ring title |
| 225 | `dial.title.fontFromSkin` (Use the skin's font) | Dial | Labels | Group labels | bool | startsLine disabledIf | modules/Dial_Render.lua | the dial ring title |
| 226 | `dial.title.fontColorFromSkin` (Use the skin's color) | Dial | Labels | Group labels | bool | disabledIf | modules/Dial_Render.lua | the dial ring title |
| 227 | `dial.title.fontShadowFromSkin` (Use the skin's shadow) | Dial | Labels | Group labels | bool | disabledIf | modules/Dial_Render.lua | the dial ring title |
| 228 | `dial.label.tooltipSide` (Tooltip side) | Dial | Labels | Tooltip | string | startsLine | modules/Dial_Render.lua | every dial tooltip (placement) |
| 229 | `dial.label.tooltipOffset` (Tooltip offset) | Dial | Labels | Tooltip | number | — | modules/Dial_Render.lua | every dial tooltip (placement) |
| 230 | `pad.icon.size` (Icon size) | Pad | Icons | Size and crop | number | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 231 | `pad.icon.zoom` (Zoom) | Pad | Icons | Size and crop | number | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 232 | `pad.icon.desaturate` (Desaturate) | Pad | Icons | Color | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 233 | `pad.icon.alpha` (Icon opacity) | Pad | Icons | Color | number | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 234 | `pad.icon.tint` (Tint) | Pad | Icons | Color | color | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 235 | `pad.icon.useClassColorTint` (Use class color) | Pad | Icons | Color | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 236 | `pad.icon.tintFromSkin` (Use the skin's color) | Pad | Icons | Color | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 237 | `pad.icon.borderShow` (Show border) | Pad | Icons | Border | bool | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 238 | `pad.icon.borderStyle` (Border style) | Pad | Icons | Border | string | startsLine disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 239 | `pad.icon.borderSize` (Border thickness (px)) | Pad | Icons | Border | number | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 240 | `pad.icon.borderColor` (Border color) | Pad | Icons | Border | color | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 241 | `pad.icon.useClassColorBorder` (Use class color) | Pad | Icons | Border | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 242 | `pad.icon.borderStyleFromSkin` (Use the skin's border) | Pad | Icons | Border | bool | startsLine disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 243 | `pad.icon.borderColorFromSkin` (Use the skin's color) | Pad | Icons | Border | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 244 | `pad.icon.glowEnabled` (Glow) | Pad | Icons | Icon glow | bool | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 245 | `pad.icon.glowWhen` (Glow when) | Pad | Icons | Icon glow | string | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 246 | `pad.icon.glowType` (Glow style) | Pad | Icons | Icon glow | string | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 247 | `pad.icon.glowColor` (Glow color) | Pad | Icons | Icon glow | color | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 248 | `pad.icon.useClassColorGlow` (Use class color) | Pad | Icons | Icon glow | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 249 | `pad.icon.glowColorFromSkin` (Use the skin's color) | Pad | Icons | Icon glow | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 250 | `pad.icon.xOffset` (Glow X offset) | Pad | Icons | Icon glow | number | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 251 | `pad.icon.yOffset` (Glow Y offset) | Pad | Icons | Icon glow | number | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 252 | `pad.icon.pixelLines` (Lines) | Pad | Icons | Pixel border | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 253 | `pad.icon.pixelFrequency` (Line speed) | Pad | Icons | Pixel border | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 254 | `pad.icon.pixelLength` (Line length (0 = automatic)) | Pad | Icons | Pixel border | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 255 | `pad.icon.pixelThickness` (Line thickness) | Pad | Icons | Pixel border | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 256 | `pad.icon.pixelBorder` (Dark border) | Pad | Icons | Pixel border | bool | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 257 | `pad.icon.autocastParticles` (Sparkles) | Pad | Icons | Auto cast sparkles | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 258 | `pad.icon.autocastFrequency` (Sparkle speed) | Pad | Icons | Auto cast sparkles | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 259 | `pad.icon.autocastScale` (Sparkle size) | Pad | Icons | Auto cast sparkles | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 260 | `pad.icon.buttonFrequency` (Ray speed) | Pad | Icons | Button (rotating rays) | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 261 | `pad.icon.procDuration` (Loop duration (seconds)) | Pad | Icons | Proc (flipbook) | number | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 262 | `pad.icon.procStartAnim` (Start animation) | Pad | Icons | Proc (flipbook) | bool | disabledIf shownWhen:pad.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Pad_Render.lua | the pad buttons' icons |
| 263 | `dial.icon.size` (Icon size (0 = automatic)) | Dial | Icons | Size, offset and crop | number | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 264 | `dial.iconOffset` (Icon offset (0 = automatic)) | Dial | Icons | Size, offset and crop | number | — | modules/Dial_Layout.lua, modules/Dial_Render.lua | the dial icons (place) |
| 265 | `dial.icon.zoom` (Zoom) | Dial | Icons | Size, offset and crop | number | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 266 | `dial.icon.desaturate` (Desaturate) | Dial | Icons | Color | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 267 | `dial.icon.alpha` (Icon opacity) | Dial | Icons | Color | number | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 268 | `dial.icon.tint` (Tint) | Dial | Icons | Color | color | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 269 | `dial.icon.useClassColorTint` (Use class color) | Dial | Icons | Color | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 270 | `dial.icon.tintFromSkin` (Use the skin's color) | Dial | Icons | Color | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 271 | `dial.icon.borderShow` (Show border) | Dial | Icons | Border | bool | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 272 | `dial.icon.borderStyle` (Border style) | Dial | Icons | Border | string | startsLine disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 273 | `dial.icon.borderSize` (Border thickness (px)) | Dial | Icons | Border | number | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 274 | `dial.icon.borderColor` (Border color) | Dial | Icons | Border | color | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 275 | `dial.icon.useClassColorBorder` (Use class color) | Dial | Icons | Border | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 276 | `dial.icon.borderStyleFromSkin` (Use the skin's border) | Dial | Icons | Border | bool | startsLine disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 277 | `dial.icon.borderColorFromSkin` (Use the skin's color) | Dial | Icons | Border | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 278 | `dial.icon.glowEnabled` (Glow) | Dial | Icons | Icon glow | bool | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 279 | `dial.icon.glowWhen` (Glow when) | Dial | Icons | Icon glow | string | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 280 | `dial.icon.glowType` (Glow style) | Dial | Icons | Icon glow | string | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 281 | `dial.icon.glowColor` (Glow color) | Dial | Icons | Icon glow | color | startsLine | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 282 | `dial.icon.useClassColorGlow` (Use class color) | Dial | Icons | Icon glow | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 283 | `dial.icon.glowColorFromSkin` (Use the skin's color) | Dial | Icons | Icon glow | bool | — | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 284 | `dial.icon.xOffset` (Glow X offset) | Dial | Icons | Icon glow | number | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 285 | `dial.icon.yOffset` (Glow Y offset) | Dial | Icons | Icon glow | number | disabledIf | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 286 | `dial.icon.pixelLines` (Lines) | Dial | Icons | Pixel border | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 287 | `dial.icon.pixelFrequency` (Line speed) | Dial | Icons | Pixel border | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 288 | `dial.icon.pixelLength` (Line length (0 = automatic)) | Dial | Icons | Pixel border | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 289 | `dial.icon.pixelThickness` (Line thickness) | Dial | Icons | Pixel border | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 290 | `dial.icon.pixelBorder` (Dark border) | Dial | Icons | Pixel border | bool | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 291 | `dial.icon.autocastParticles` (Sparkles) | Dial | Icons | Auto cast sparkles | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 292 | `dial.icon.autocastFrequency` (Sparkle speed) | Dial | Icons | Auto cast sparkles | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 293 | `dial.icon.autocastScale` (Sparkle size) | Dial | Icons | Auto cast sparkles | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 294 | `dial.icon.buttonFrequency` (Ray speed) | Dial | Icons | Button (rotating rays) | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 295 | `dial.icon.procDuration` (Loop duration (seconds)) | Dial | Icons | Proc (flipbook) | number | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 296 | `dial.icon.procStartAnim` (Start animation) | Dial | Icons | Proc (flipbook) | bool | disabledIf shownWhen:dial.icon.glowType | modules/IconStyle.lua, modules/Glow.lua, modules/Dial_Render.lua | the dial slices' icons |
| 297 | `dial.anim.openStyle` (Style) | Dial | Animation | Open | string | startsLine | modules/Anim.lua, modules/Dial.lua | the dial (open and close motion) |
| 298 | `dial.anim.openDuration` (Duration (seconds)) | Dial | Animation | Open | number | shownWhen:dial.anim.openStyle | modules/Anim.lua, modules/Dial.lua | the dial (open and close motion) |
| 299 | `dial.anim.openDirection` (Direction) | Dial | Animation | Open | string | shownWhen:dial.anim.openStyle | modules/Anim.lua, modules/Dial.lua | the dial (open and close motion) |
| 300 | `dial.anim.closeStyle` (Style) | Dial | Animation | Close | string | startsLine | modules/Anim.lua, modules/Dial.lua | the dial (open and close motion) |
| 301 | `dial.anim.closeDuration` (Duration (seconds)) | Dial | Animation | Close | number | shownWhen:dial.anim.closeStyle | modules/Anim.lua, modules/Dial.lua | the dial (open and close motion) |
| 302 | `dial.anim.closeDirection` (Direction) | Dial | Animation | Close | string | shownWhen:dial.anim.closeStyle | modules/Anim.lua, modules/Dial.lua | the dial (open and close motion) |
| 303 | `thank.enabled` (Enable auto-thank) | Auto-thank | General | — | bool | — | modules/AutoThank.lua | auto-thank (on or off) |
| 304 | `thank.send` (Thank button sends) | Auto-thank | General | — | string | — | modules/AutoThank.lua, modules/AutoThank_Toast.lua | the Thank button (what it sends) |
| 305 | `thank.text` (Whisper text) | Auto-thank | General | — | string | — | modules/AutoThank.lua | the Thank button (the whisper) |
| 306 | `thank.mute` (Mute) | Auto-thank | General | — | string | — | modules/AutoThank.lua | auto-thank (decision: whose buffs toast) |
| 307 | `thank.position` (Toast position) | Auto-thank | General | — | point | skipRender | modules/AutoThank_Toast.lua | the thank toast (position) |
| 308 | `thank.content.openWorld` (World) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 309 | `thank.content.dungeon` (Dungeon) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 310 | `thank.content.mythicPlus` (M+) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 311 | `thank.content.raid` (Raid) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 312 | `thank.content.delve` (Delve) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 313 | `thank.content.scenario` (Scenario) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 314 | `thank.content.battleground` (Battleground) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 315 | `thank.content.arena` (Arena) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 316 | `thank.content.housing` (Housing) | Auto-thank | Where | — | bool | — | modules/AutoThank.lua | auto-thank (decision: where it toasts) |
| 317 | `thank.raidBuffsOnly` (Raid buffs only) | Auto-thank | Filter | — | bool | — | modules/AutoThank.lua | auto-thank (decision: which buffs toast) |

## 1.3 Diagnosis: where a player gets lost

Each point gives the rows, the tab they sit on, and the surface they actually change, with evidence.
The standard's verdict on each follows in `02_PROPOSAL.md`.

**D-1. The Dial strip holds ten tabs and wraps.** General, Groups, Layout, Slices, Hub, Paging, Labels,
Icons, Animation, Ring map (`settings/Dials.lua:287-299`). That is two over options-ui-§13's ceiling of
eight. The tab a player wants is often on the row they are not looking at (item 020's QUI-P23, still
open). Two pairs of tabs paint one thing: Slices (the slices' fill, highlight and shine, 15 rows) and Hub
(the hub, its border, its circle and the pointer, 20 rows) are both the wheel's own paint
(`settings/SchemaMembers.lua:687-805`). Animation (6 rows, `:978`) is how the dial opens and closes,
and it sits five tabs away from *Open at*, which says where it opens (Layout > Position).

**D-2. Headings restate their tab.** Options-ui-§7 (v2.88.0) says a subsection never restates its tab's
name, stems included. These headings do:
- Dial > Hub: *Hub*, *Hub border*, *Hub circle* (`SchemaMembers.lua:699`).
- Dial > Labels: *Slice labels*, *Group labels* (`:871`, `:918`).
- Pad > Buttons: *Button glow* (`:640`). Pad and Dial > Icons: *Icon glow* (`settings/SchemaIcons.lua:45`).
- Dial > Paging: *Page row*, *Page indicator* (`SchemaMembers.lua:807`, `:821`), if "pag-" counts as
  the stem.

The owner accepted QUI-L13, L19, L24 and L26 the day the stem sentence entered the standard
(v2.88.0, 2026-10-24, from the same layout run), and the standard's one example (*Pricing* under *AH
price*) is narrower than these. The confusion is real for *Hub* under *Hub*, which draws one word twice.
It is mild for *Button glow*, which exists because two tabs carry the same three glow rows (QUI-P15).

**D-3. A tab that styles the dial's text is not named Text.** Dial > Labels holds the slice labels' and
the ring title's show toggles and font blocks (`SchemaMembers.lua:870-930`). Options-ui-§16 (U-10d)
names a tab styling a surface's text *Text*. The current name is also what makes D-2's two label
headings restate it.

**D-4. Rows lead a tab unheaded where only a master switch may.** Pad > Layout draws six rows
(Orientation, Grid columns, Growth, Button style, Pad scale, Button spacing; `SchemaMembers.lua:327-348`)
with no heading, then a *Position* heading. Dial > Layout draws three (Slices per ring, Ring radius,
Slice gap; `:370-384`), then *Position*. On a tab with a second subject the player cannot see where the
shape controls end, and options-ui-§7 lets only one leading master switch sit unheaded. Pad > General
does the same with *Name* and *Enable this pad* above its *Visibility* heading
(`SchemaMembers.lua:302-322`). The standard leaves that case open; see the proposal, gap G1.

**D-5. A one-row tab and a split decision on Auto-thank.** The question "why did a buff toast, or not?"
has three inputs on two tabs, and one of those tabs holds a single row:
- *Mute* (whose buffs) is on General (`settings/AutoThank.lua:50-52`).
- The nine content kinds (where) are on Where (`:62-66`).
- *Raid buffs only* (which buffs) is the whole Filter tab (`:68-70`). That tab is one line, and
  options-ui-§13 asks for at least two outside a page's first tab.

**D-6. A one-row subsection.** General > Behavior > *Your role* holds only *Role*
(`settings/SchemaRows.lua:90-98`). The heading adds only "your", and the row already says "on this
character" in its tooltip. Role decides which groups match on the pads and dials (its readers are
`modules/Situation.lua`, `modules/Resolver.lua` and `modules/Surfaces.lua`), the subject of the
neighboring *Pads and dials* heading.

**D-7. Two tooltips point at a tab in words that are not a location string.** *Inherit when conditions*
says "Set the parent on the General tab." (`locales/enUS_Settings.lua:236`). The Buttons tab's *Glow
style* says "Drawn at the Icons tab's default knobs." (`:785`). Options-ui-§21 asks for
`<Page> > <Tab>` and the control's exact label, so a player reads *Groups > General > Parent group* and
*Pad > Icons*.

**D-8. A Defaults tooltip lists tabs out of strip order.** Pad's says "…layout, header, section titles,
window, buttons and icons…" (`settings/Pads.lua:295`). The strip runs Window, Header, Section titles
(item 020's QUI-L09), so the tooltip reads against what the player sees.

**What is not confusing, and stays.**
- The General page (Master controls, Behavior, Skin, Keybindings) is the canonical order (options-ui-§15,
  skinning-§3, options-ui-§20).
- The Groups page band and its four tabs were settled in item 020, and every input of "why does this
  group show?" is on one page: When, Inherit, Parent and Enable.
- The Pad strip is at eight and runs outside in.
- *Unlock all pads* has a ruling (QUI-L15).
- *Button style* and the dial's Tooltip rows have rulings that keep them where they are (QUI-L17, L20).
- *Ring map* stays a tab (QUI-L33).
