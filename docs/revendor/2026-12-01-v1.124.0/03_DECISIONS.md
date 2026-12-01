# 03 — Decisions

No interview, by the run's design (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`,
*Owner rulings*, asked upfront on 2026-12-01). No GitHub issue is filed for a decline (owner rulings of
2026-11-06 and 2026-12-01); the run's `plan-data/declined.tsv` lists no Quick Comms row.

## Owner rulings that reach this addon

| Ruling | Candidate | Decision | Item |
|---|---|---|---|
| DragHandle place spec (#120): adopt in all six, Quick Comms among them | dragplace | Adopt: `place = { extent = root, grow = ... }`, no `onDrop`, no snap, so the growth-edge save keeps saving the point; every host move path calls `handle:Place()`. | PS-QC |
| Icon chooser rows: adopt in Quick Comms (Groups page) | iconchooser | Adopt: the Groups page row becomes `O.IconChooser` with the shared lease (`B.Lease`, from iblease). The callout popup keeps a host row only if `O.IconChooser` cannot lay out its two columns; IC-QC records which. | IC-QC |
| Clear-win adoptions: the lead adopts every candidate both passes rated `adopt` | placeor, showlines, hidefor, iblease, kitmock, headerart | Adopt, all six. | RV124A-QC |

The other rulings (PFE `W.DropRecord`, PanelMaster `W.SnapNearest`, TooltipBlock, the new icon settings,
header mark badges, the Skin Tester samples) name no Quick Comms surface.

## The clear wins, as adopted (RV124A-QC)

- **placeor: adopted.** `NS.Tip.Beside` and `NS.Tip.Attached` are `T.PlaceOr` with kind nil and `"chrome"`.
  The seam's own PlaceBeside-then-PlaceAttached chain is retired; the attach above stays only for the arm
  where the library is absent. Same calls, same 2 px gap, same answers; Replace now re-runs the whole chain.
- **showlines: adopted.** One seam, `NS.Tip.ShowLines(owner, title, lines, kind, group, place, from)`, onto
  `T.ShowLines` in the addon's skin, used by the pad button, section title, header Why and wheel refusal, every
  dial tooltip and both Preview as window tooltips. Retired: the five own / fill / show / place bodies,
  PreviewWindow's `tipLine` and `placeTip`, and `R.Chrome()`'s `tip` / `tipTitle` cache entries. Kept as the
  discovery said: the callout popup's token tooltip (gtip.value title, gtip.line first line, double lines).
  The one visible difference, accepted by both passes' risk notes: the title is drawn wrapped (the library's
  `SetText(..., 1, true)`), so a very long group name wraps instead of widening the tooltip. Colors are read
  through the skin facade at each show, not from the per-look cache; the dial's per-frame path still reads no
  token (the hub's tooltip reads its colors once, when its hover starts).
- **hidefor: adopted.** `NS.Tip.HideFor(owner)` on every leave listed in 02 (the pad button, section title and
  header; the dial hub, page arrow and wedge; the Preview as window's controls and title marks; the callout
  popup's glyph and its release step). `settings/Groups_When.lua:394` stays as it is (the library's
  `O.AttachTooltip` convention, out of span).
- **iblease: adopted, with the skeptic's correction.** `B.Lease()` makes the one `IB.Lease` (helpers read at the
  first build); `B.Browser()` is its `Browser()`. The SettingsPanel hook is the lease's. PROFILE_CHANGED calls
  `lease:ProfileChanged()` (no `db`: the addon's message fires after the profile's migrations and skin);
  LIBRARY_CHANGED calls `lease:Revalidate()`; a stand-down still Cancels only, so the browser opens while the
  addon is disabled. IC-QC passes `B.Lease()` as the chooser rows' shared lease.
- **kitmock: adopted.** `tests/test_keybinds.lua` hands the case's mock to `keybindThroughTab`; the
  `currentMock` / `mockView` proxy and the `mock =` expose key are gone.
- **headerart: adopted.** `R.PaintLock` swaps the lock mark's face with `btn:SetArt`, so `GetArt` matches what
  is drawn; the direct texture write stays only for a library without `SetArt`. `btn.__tip` is still written
  directly (no public tooltip setter).

## The icon chooser row, as adopted (IC-QC)

- **Groups page: adopted.** `Ed.IconChooser` is now the library's `O.IconChooser` row on the shared lease
  (`B.Lease()`, the iblease of RV124A-QC), with this addon's words passed as `spec.L` (Icon, Choose icon…,
  Clear icon and their tooltips, so the shipped enUS strings stay), `default` = `Ed.NoIcon(kind)`, and the
  window icon's edge (R5-ICON) laid on the library's preview after each paint (`Ed.FrameEdge`, split out of
  `Ed.FramedImage`). Retired: the host row's body, `chooserLabel`, `Ed.OpenIconBrowser`, `swatchWrite`, the
  `CHOOSER_*` / `CLEAR_*` constants, the host clear mark (`Ed.RemoveMark` + `qcGlyph = "clear"`) and the
  row swatch's `Ed.TrackPicker` / `Ed.ReleasePicker` chain (the library tracks its own swatch; the
  editors' tracking stays for the browser's swatch, the lease's `trackPicker`). Visible changes, within
  the ruling: the clear is the skin's `close` mark in `icon.tint` on a skinned window, the clear is idle
  while the stored icon is the default, and every control refuses in combat.
- **Callout popup: no host row kept.** `O.IconChooser` has no `columns` option, but its handle exposes
  the row, the label, Choose icon…, the clear and the swatch, so the popup lays it into its two columns
  the same way it already lays the library's field rows and button pair (`alignChooser`: Choose icon… and
  the clear end at the left column, `split` puts the gutter before the swatch, the swatch is the right
  column half a pixel short, and the Icon label sits `EDGE` in on a gap). The popup's existing layout
  test pins the same widths and order it pinned for the host row.

## The DragHandle place spec, as adopted (PS-QC)

- **Placement and width: adopted.** The pad's drag strip is built with
  `place = { extent = root, grow = function() return growsUp(id) and "UP" or "DOWN" end }` and no `onDrop`
  or `snap`, so `savePoint`'s growth-edge point is still the save (migrations and restores read it). The
  library sits the strip on the edge the pad grows away from, `DRAG_HANDLE.GAP` out, at
  `max(root width, Measure())`, and flips it to the other side when it would leave the screen (the one
  on-screen gain). Retired: `anchorEdge`'s strip half (its two SetPoints), `Pad.ApplyLock`'s
  `ApplyWidth(inst.width)` and the `NS.DRAG_GAP` seam constant, which only those used (the suites read the
  library's `DRAG_HANDLE.GAP`). The header row stays on the growth edge; only the strip flips.
- **Every move path places.** Without `onDrop` the library re-places only on the strip's show and hide and
  the root's size change, so `placeHandle(inst)` (feature-detected `handle:Place()`) runs on the drag stop
  (`savePoint`, saved or refused), the position reset, the layout pass (`Pad.ApplyLock`, which every Apply
  runs, and so a profile change through Surfaces), and the two queued combat-end paths (`endDrags` for a
  drag dropped into another profile, `refileHeldDrags`).
- **The sim / test strip: not applicable.** Quick Comms docks no test strip: its PREVIEW / TEST MODE marker
  is drawn in the drag strip's own label (`R.StripLabel`), and a locked pad keeps the strip shown while it
  carries the marker. There is no strip to dock with `dock = "anchor"`, so none is invented.
- **The three marks: kept.** [?] [settings] [X] on the strip are unchanged (AF-STRIP-QC; `test_pad_close`).
- **Stacking constants: none to move.** Quick Comms reserves no room for the strip (no `HANDLE_ROOM`-like
  figure); the default point (`TOP`, `CENTER`, 0, -150) leaves room above, so a fresh pad's strip does not
  flip. A flipped strip sits under a down-growing pad, outside it, never over its buttons.
- **Re-pins.** `tests/wow_mock.lua`'s frames answer `GetWidth` with the width `SetSize` gave (the library
  measures the root, the pad's extent; the kit's armed geometry still wins); no other case moved. The
  [B2], [R3] and [bg buttons] cases read the library's `DRAG_HANDLE.GAP` instead of `NS.DRAG_GAP`, and their
  red-under notes name the place spec. Perf: `padRebuild12` 86401.2 -> 86676.4 bytes/iter, under its
  87040 ceiling, so no ceiling moved.

## Declined

None. No candidate was refuted on re-verification.
