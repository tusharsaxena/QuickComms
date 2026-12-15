# 02 — Candidates (LibKa0s v1.133.0 -> v1.134.0)

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0` (8 commits), the tag's `CHANGELOG.md` block
v1.134.0, `docs/api/Widgets/` and `docs/api/Options/` at the tag, and the run's host brief
(Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`).

## A. Reached this addon on the re-vendor alone (delivered, not offered)

| Item | Effect here |
|---|---|
| The library windows fade (DebugLog 25, CopyWindow 9, ExportWindow 2, PerfPanel 15, SimPanelRender 8, WaypointArrow 5; IconBrowser 5 and the skin picker fade in only) | `/qc debug`'s console, the perf panel, the icon browser and the first-run skin picker fade with the library defaults until FF-2 registers this addon's config. |
| Kit revision 76: instant fades headless | Every existing suite asserts end states unchanged. |

## B. Host change required

| Candidate | Evidence | Blast radius |
|---|---|---|
| The fade (LibKa0s#98): `W.RegisterFade`, `W.FadeShow` / `FadeHide` / `FadeShown`, `W.Fader` | WidgetsFade.lua minor 1; brief *FADE* | Additive: the addon's own windows and HUD displays route their show and hide through the fader. |
| The Window tab's rows: `O.FadeRows` | OptionsAppearance.lua minor 9; brief *OPTIONS ROWS* | Additive: three profile rows on General > Window. |
| The fold's mode marker: `spec.marker` | WidgetsHeader.lua minor 6; brief *FOLD MARKER* | Replaces a hand-built folded word if this addon has one. |

## C. Whole-module adoption

None.

## Blockers

The degraded Options stub's `FadeRows` (`01_DELTA.md` 3g), fixed in the copy's commit.
