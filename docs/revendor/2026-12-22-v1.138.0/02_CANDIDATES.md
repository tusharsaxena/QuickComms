# 02 Candidates

Sources: the tag's `CHANGELOG.md` v1.138.0 block (`git -C ../LibKa0s show v1.138.0:CHANGELOG.md`) and its "What a consumer owes" / "To adopt" paragraphs, with `docs/api/` per moved major. Contract changes 3g classed as blockers are in `01_DELTA.md`, not here.

## A. Delivered on the re-vendor alone

- **#140 bounded header titles** (SkinPaintTitle 1, WidgetsHeader 8): the addon draws headers through the library only.
- **#143 item 2, `S.Font` role** (SkinEUI 6): no host change.
- **#154 stepped diagnostics report** (DebugLog 27, DebugLogDiagnostics 19, kit 81): already opted in.
- **#160 kept bodies and the first visit above the fold** (Options 43, OptionsFlow 5, OptionsTabbed 5, OptionsScroll 15, OptionsNav 8): the library half.
- **Library icon crop 0.08** (CoreIcon 1, IconBrowserWindow 4, OptionsIconChooser 3): the icon browser's cells and preview, and the icon chooser's preview, now crop 0.08.

## B. Host change required

| Candidate | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|
| Icon crop sites to `Core.CropIcon` / `Core.SetIcon`, zoom default 0 -> floor via `Core.IconFloor` (owner R10/R11/R18; `03_SPEC.md` §1.4 "QuickComms 0") | `CHANGELOG.md` v1.138.0 "The icon crop at 0.08", "To adopt" | `modules/IconStyle.lua:56,151,183-184` (`IS.NATIVE_CROP` 0.07), `defaults/Icons.lua:9,63`, `settings/SchemaIcons.lua:134` and its locale string, `tests/test_icon_style.lua:240-247`, `tests/test_window_icons.lua` | replaces host code | adopt: this run (`IR-R-QuickComms` step 1) |
| #161 `ReorderPool` / `IsDragging()` | "A pooled reorder list" | `core/WidgetsSetup.lua:168-171` (`NS.MakeReorderList`) and its editor callers | replaces host code | adopt: this run (`IR-R-QuickComms` step 2, the plan's adoption matrix) |
| #160 host half (`keepKey` / `KeepProbe` where needed) | "Kept tab bodies across every switch", "To adopt" | `settings/` | additive | check in `IR-R-QuickComms` (the matrix: "every addon also gets #140 and #160 through the library; check its suites") |
| #141 waypoint provider, #142 tooltip roles, #155-#158 ForeverDB/Recipes, #159 stepped export, #162 VirtualBand | the matching CHANGELOG sections | none consumed | - | deferred, out of scope |

## C. Whole-module adoption

TooltipBlock, WaypointArrow, Feed, Export, Verdict, Item, Callout and Charts remain unconsumed: deferred, out of scope for this run. ForeverDB and Recipes are pruned by `LibKa0s forever: no.`.
