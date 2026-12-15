# 05 — Summary (LibKa0s v1.133.0 -> v1.134.0)

The QuickComms re-vendor of the fade and folded-marker run (item FF-1).

- **Tag:** v1.133.0 -> v1.134.0 (`a7d4b3a8`, a local tag, pushed only at the run's finalize). The base
  comes from the `CLAUDE.md` provenance line and matches the last payload commit `4a11856`. Step 0 reads
  `ok`.
- **Per-file minors:** WidgetsFade 1 (new), WidgetsHeader 5 -> 6, WidgetsCopyWindow 8 -> 9,
  OptionsAppearance 8 -> 9, OptionsSkinPicker 13 -> 14, DebugLog 24 -> 25, ExportWindow 1 -> 2,
  PerfPanel 14 -> 15, SimPanelRender 7 -> 8, IconBrowser 4 -> 5, WaypointArrow 4 -> 5. No cross-major
  skew. Kit revision 75 -> 76 (instant fades headless).
- **Span bundle:** none needed.
- **For free (class A):** the library's windows fade (debug console, perf panel, sim step panel, copy and
  export windows; icon browser and skin picker fade in only).
- **Contract blockers (3g):** the degraded Options stub owed `FadeRows`; added in the copy's commit
  (`settings/OptionsSetup.lua`). The one host read of a library window's IsShown
  (`core/PerfSetup.lua:62`) is correct under the logical answer.
- **Icons:** `LibKa0s icons: all (icon browser).` kept; no icon removed; the 362 call-out sounds removed
  again (no `LibKa0s sounds:` line).
- **README credits:** unchanged, no icon set moved.
- **Standard:** v2.133.0. The TOC `X-Standard`, the README badge and the CLAUDE.md compliance section
  carry no version and are current; both vendored quirks catalogs are byte-identical to v2.133.0's and
  their markers are restamped.
- **Adopted:** the fade and the Window tab (FF-2); the fold's marker where it applies (FF-3).
- **Gate (the copy's commit):** `ka0s-bounded luacheck .` 0/0 in 199 files; `lua tests/run.lua` 2266
  passed, 0 failed, 1 skipped (2267) on Retail and the same under `KA0S_KIT_CLIENT=forever`;
  `python3 -m pytest -q tools/seeds` 17 passed.
