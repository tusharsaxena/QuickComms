# Skins — Ka0s Quick Comms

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
  LibKa0s v1.82.0, Oxanium SemiBold before) in place of the picked faces (Friz Quadrata by default then), a picked border art becomes the skin's `None` (the flat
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
  - **A Comms Pad's header row:** lock · minimize · settings · close (AF-HDR-QC; standalone-windows
    *Which marks a window owes*, v2.115.0: the pads are this addon's primary display, so their header
    carries close, settings and lock). The minimize mark is the library's stock `spec.minimize`
    (WidgetsHeader minor 5; MIN-QC, ruling D1 B; standalone-windows *The minimize mark*, v2.132.0): the
    catalog's minimize art while expanded and its expand art while folded, its tooltip Minimize window /
    Expand window. The fold stays the pad's own (`Pad.ToggleCollapsed`, PadLayout's box by the growth
    edge, refused in combat because the buttons are secure), so the mark takes `onClick` and no `Fold`;
    `PaintHeader` turns its face with `SetMinimized` only when the state changes. The lock is the catalog's
    `lock` while the pads are locked and `unlock` while they are not, its tooltip Unlock the pads / Lock
    the pads, and its click the one lock seam (`SlashVerbs.ToggleLock`, as `/qc lock`, the Lock frame row
    and the launcher's Locked entry); `Pad.ApplyLock`, run on every `locked` change and rebuild,
    repaints it (`PadRender.PaintLock`, which swaps the mark's face with the strip's `btn:SetArt`, so `GetArt` answers
    what is drawn: WidgetsHeader minor 3, RV124A-QC). Settings opens this pad's page (`Pad.OpenSettings`). The close
    is built through Core's `MakeCloseButton` with the owner and hides this pad on this character,
    keeping its settings (`SlashVerbs.ClosePad`, the drag strip's X's twin); its one-line tooltip is
    Hide this pad: /qc show or Show window brings it back. The marks sit at the strip's 18 px slots, 6
    px apart and 6 px in (`NS.HEADER`); `HeaderMinWidth` keeps the run from the innermost mark (the lock) to the
    corner clear (`qcMarksW`). Their height is the slot's, or the row's where the row is shorter
    (`PadRender.FitCollapse`, from `sizeRoot`), so at Header height 14 no mark overhangs the row. Until
    MIN-QC the collapse toggle was a word mark ("-" / "+") kept in the Header tab's face; only a load
    without the library still draws that plain toggle.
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
  to Blizzard's settings window ([Documented deviations](ARCHITECTURE.md#documented-deviations)); the browser's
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
  notice's combat retry, so nothing wakes after a stand-down to write `db.global.skinNotice`
  (slash-commands-§7). A login with the addon off arms no start either (`NS.ScheduleSkinPicker`, QC-50):
  turned on later in the session, the addon asks at its next login. The notice and its retry are the library's `O.SkinNoticeArm` (LibKa0s v1.129.0,
  LIB-PCS-25), armed on the addon's AceTimer; the retry asks again through `NS.MaybeShowSkinNotice`, so
  the window it shows is raised too. A show, and `/qc skin`, raise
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
