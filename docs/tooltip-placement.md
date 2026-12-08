# Tooltip placement — Ka0s Quick Comms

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
