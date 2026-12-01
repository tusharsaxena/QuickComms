# 02 — Candidates: LibKa0s v1.113.0 -> v1.124.0

Source: the run's read-only discovery (one scan and one skeptic pass per addon), Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry `"addon": "QuickComms"`. Both passes
are summarized here with their file:line evidence as discovery recorded it (at the M1 tree; RV124A-QC
re-verified each against the v1.124.0 payload before adopting it). The library's own adoption hints are its
CHANGELOG under v1.123.0, *Re-vendor notes (REL-01)*.

## Class B: host change, rated adopt by both passes (the lead's clear wins, RV124A-QC)

| Id | Surface | Evidence | Change | Visible |
|---|---|---|---|---|
| placeor | Tooltip minor 2 `PlaceOr` | `core/TooltipSetup.lua:53-78`: a local `attach()` fallback, `Tip.Attached` = `PlaceAttached` else attach, `Tip.Beside` = `PlaceBeside` else `Tip.Attached`. Library `Tooltip.lua:502-519` is the same chain (`PlaceBeside or PlaceAttached`, then BOTTOM on TOP + TIP_GAP), remembered as one call for Replace. | `Tip.Beside` / `Tip.Attached` call `T.PlaceOr(tip, el, nil, group, opts)` / `T.PlaceOr(tip, el, "chrome", nil, opts)`; the attach stays only for the library-absent arm. | no |
| showlines | Tooltip minor 2 `ShowLines` | `modules/Pad_Render.lua:309-337` (`R.ShowTooltip`, `R.ShowLines`), `modules/Dial_Render.lua:418-428` (`R.ShowTip`), `modules/Pad.lua:616-621` (the wheel's combat refusal), `modules/PreviewWindow.lua:105-112, 133-140` (`lockedTip`, `tip`): five copies of own / fill / show / place. Library `Tooltip.lua:646-663`. Not `settings/CalloutPopup.lua:288-302`: its title is in gtip.value and its first line in gtip.line, which ShowLines cannot draw. | One seam, `NS.Tip.ShowLines`, onto `T.ShowLines(el, title, lines, kind, { skin = addonName, group, place })`; every body line `{ text, token = "gtip.value" }`, the typed command `{ typed, token = TYPED, wrap = false }`. | no (a long title now wraps) |
| hidefor | Tooltip minor 2 `HideFor` | Unconditional `GameTooltip:Hide()` at `modules/Pad.lua:171, 336`, `modules/Pad_Render.lua:393`, `modules/Dial_Render.lua:183, 470, 574`, `modules/PreviewWindow.lua:142-144` (`hideTip`), `settings/CalloutPopup.lua:304-306` (`hideTooltip`). Library `Tooltip.lua:582-589`. `settings/Groups_When.lua:394` excluded (the library's `O.AttachTooltip` convention). | `NS.Tip.HideFor(owner)`, each site passing the frame it owned the tooltip with (the hub's owner is its header). | no |
| iblease | IconBrowser minor 3 `IB.Lease` | `settings/IconBrowser.lua:56-77` (`B.Browser`: a lazy `IB:New` and a SettingsPanel OnHide hook) and `:113-121` (cancel and the bus handlers). Library `IconBrowser.lua:1089-1205`; its header names this seam as a source. Skeptic correction: keep the PROFILE_CHANGED bus handler (`lease:ProfileChanged()`), pass no `db`; STAND_DOWN keeps Cancel. | `B.Browser` becomes the lease's `Browser()`, `helpers` a function; the hook goes. | no |
| kitmock | Kit revision 68 `keybindThroughTab(row, slot, key, mods, mock)` | `tests/run.lua:23-27, 59, 145` (the `currentMock` / `mockView` proxy, whose only purpose is `keybindThroughTab`), `tests/test_keybinds.lua:84` the one caller. Kit `bindings_xml.lua:264-269`. | Pass the case's mock; drop the proxy and the `mock =` expose key. | no (test-only) |
| headerart | WidgetsHeader minor 3 `btn:SetArt` | `modules/Pad_Render.lua:884-903`: `R.PaintLock` calls `rawget(btn, "icon"):SetTexture(path)`, so the mark's `GetArt` keeps the build-time face. Library `WidgetsHeader.lua:275-286`. | `btn:SetArt(icon)`, the old texture write kept only for a library without it. | no |

## Class B: host change, rated owner by both passes (owner-ruled, their own M2 items)

| Id | Surface | Evidence | Item |
|---|---|---|---|
| iconchooser | `O.IconChooser` (OptionsIconChooser 1, Options 39) | `settings/Editors.lua:362-438` `Ed.IconChooser`, used at `settings/Groups.lua:455` and `settings/CalloutPopup.lua:584`; the library row has another clear mark, a cropped preview, combat refusal and no `columns` layout. | IC-QC |
| dragplace | DragHandle place spec (#120; WidgetsDragHandle 18, WidgetsDragPlace 1) | `modules/Pad.lua:354-385` (no place spec), `:396-413` anchorEdge, `:573-584` ApplyWidth; the library adds the edge flip. | PS-QC |

## Blockers (fixed in RV124-QC)

- `tests/run.lua`: the kit suite `test_toc_paths` (kit 68's inventory).
- `settings/OptionsSetup.lua`'s degraded `Settings.Helpers` stub: the five `O.IconChooser*` members (surface parity).

## Class A / not applicable

ForeverDB, Verdict, Feed and TooltipBlock load unused; `Core.PixelSize` (no pixel sizing here),
`FollowGrowth` (no tooltip grows after Show), `shownWhen { all }` (single-clause rows only), the header
mark's badge and shown flag, the banner's fourth act, `Sim:Cover`, the seed contract, the `dash` icon, the
kit's vendor-sync skip, DragHandle `openSettings` and its optional X, and `dock = "anchor"` either arrive
for free or have nothing here to adopt. Out of span, noted only: `settings/Groups_When.lua:386-394`
hand-builds what `O.AttachTooltip` does.
