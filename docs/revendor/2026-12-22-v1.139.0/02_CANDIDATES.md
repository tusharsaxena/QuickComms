# 02 Candidates

Sources: the tag's `CHANGELOG.md` v1.139.0 block (`git -C ../LibKa0s show v1.139.0:CHANGELOG.md`) and its "What a consumer owes" paragraphs, with `docs/api/` per moved major. The contract change 3g classed as a blocker (the Options stub) is in `01_DELTA.md`, not here.

## A. Delivered on the re-vendor alone

- **FU-LK-VB, the band never redrawn inside its own pass** (WidgetsVirtualBand 2): the addon draws no VirtualBand of its own; nothing to change.
- **FU-LK-TIPFONT, role fonts survive another addon's show** (TooltipBlock 5, TooltipBlockRoles 2): TooltipBlock is not consumed; nothing reaches the addon.
- **FU-LK-REV review fixes** in the same minors.

## B. Host change required

| Candidate | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|
| Pooled reorder list with kinds, measured heights, headings, host widgets and a stepped first build; `W.RowBox` / `W.ReleaseRowBox` (WidgetsReorder 9, WidgetsReorderPool 2) | LibKa0s `docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md:32`, `:79`, `:81` (*Migrating a site that stayed on `ReorderList`*), `:89` (What it sends by `RowBox`); `CHANGELOG.md` v1.139.0 FU-LK-POOL | `core/WidgetsSetup.lua:165-185` (`NS.MakeReorderList`), `settings/Editors.lua:23-28,351,614`, `tests/test_editors.lua:514-540`, `tests/page_helpers.lua:222-230` | replaces host code | adopt: this run (FU-QC-LISTS; Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/03_SPEC.md` §2.3, owner C6) |
| Kept tab bodies carrying the host's own objects and later fill, `O.KeepOwn` / `O.KeepDefer` (OptionsTabbed 6) | LibKa0s `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md:24`, `:30-32`; `CHANGELOG.md` v1.139.0 FU-LK-KEEP ("Quick Comms then makes its Groups, Pad and Dial pages kept") | `settings/` Groups, Pad and Dial pages (`keep = true`) | additive | adopt: this run (FU-QC-LISTS; `03_SPEC.md` §2.3, owner C6 and ruling R17) |

## C. Whole-module adoption

Export (ExportWindow 4, ExportChat 1: Print to Chat, host rows, memory) and TooltipBlock remain unconsumed: deferred, out of scope. The addon has no export surface; `03_SPEC.md` §2 names only MultiMeters for the export window.
