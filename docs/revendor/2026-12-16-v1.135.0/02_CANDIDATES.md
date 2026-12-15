# 02 — Candidates (LibKa0s v1.134.0 -> v1.135.0)

Sources: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0` (4 commits), the tag's `CHANGELOG.md` block
v1.135.0, `docs/releasing.md` step 8, and the run's grip brief (Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`).

## A. Reached this addon on the re-vendor alone (delivered, not offered)

| Item | Effect here |
|---|---|
| OptionsComposeMaster 4: *Lock frame*'s plain tooltip reads "Stop the frame being dragged or resized." | General > Master controls' Lock frame row shows the new sentence. The pads and the dial are not resizable, so the "or resized" half does not apply here; it is the library's one wording for every host. |
| Core 22 / WidgetsHeader 7 / Widgets 33 for library windows with no lock (debug console, perf panel, copy and export windows, sim step panel) | No change: none of them passes `isLocked`. |

## B. Host change required

| Candidate | Evidence | Blast radius |
|---|---|---|
| A locked window hides its resize grip: `opts.isLocked` + `grip:Sync()` / `Core.SyncResizeGrips` | Core.lua minor 22; brief *Library API* | Not applicable: this addon builds no resize grip of its own (3e). |

## C. Whole-module adoption

None.

## Blockers

None.
