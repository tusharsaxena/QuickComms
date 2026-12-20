# 02 — Candidates

Non-interactive run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, PL-RV-QuickComms). The
run's plan pre-decides the adoptions, so the candidates are listed by source, not argued here.

## Class A — delivered on the re-vendor alone

- IconBrowser 6: the browser's search box is `lib.SearchBox` (debounced, a clear mark); the name
  search keeps the best rows only (PL-LK-X5); the search text warms in steps for long lists.
- Skin 20: a skin switch paints shown frames only (PL-LK-X3).
- Options 42: hidden pages are flagged dirty on a refresh (stated contract, no code change).
- DebugLogDiagnostics 18: the report names `Stepper` in the running-minors header.

## Class B — host change required (adopt: PL-R-QuickComms)

- `LibKa0s-Stepper-1.0` (`Stepper:New`, `WhenIdle`, `RunIdle`) for stepped and idle work.
- `W.LoadingState`, `D:OpenTimer` / `D:WatchLongFrames` / `D.TimingSection` (DebugLogTiming 1).
- `O.ViewSwitch`, `O.ForgetTabs`, `keep = true` (OptionsTabbed 4).
- `fontPreload = "idle"`, `skinPickerWarm = "idle"` (OptionsScroll 14, OptionsSkinPicker 15).
- `stepReports = true` + `D:CancelReport()` (DebugLog 26).
- `W.VirtualList` (WidgetsVirtualList 1).
- `tests/_kit/perf_budget.lua` frame-budget scenarios.

Each is weighed against `01_AUDIT.md` section 5's QuickComms fix list in PL-R-QuickComms.

## Class C — whole modules not consumed

ForeverDB (and its scheduler), Verdict, Feed: deferred, out of scope for this run (QuickComms reads no
item, NPC or loot data).
