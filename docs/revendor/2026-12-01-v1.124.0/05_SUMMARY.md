# 05 — Summary (M1: LibKa0s v1.113.0 -> v1.124.0)

Item RV124-QC of the run `feat/2026-12-01-revendor-libka0s-v1-124` (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`). This file records milestone M1 only, the re-vendor. Milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this bundle, with the adoptions the owner ruled upfront (PS-QC, the DragHandle place spec; IC-QC, the icon chooser row on the Groups page) and the lead's clear-win items.

- **Tag:** v1.113.0 -> v1.124.0 (`d77d4858`), base taken from the `CLAUDE.md` provenance line and confirmed by the last payload commit `1e96715`. Per-file minors in `01_DELTA.md` 3b/3c: 33 files moved or are new, no cross-major skew. Kit revision 60 -> 68.
- **Span bundle:** `docs/revendor/2026-12-01-v1.109.0-v1.113.0/`, four tags (v1.109.0, v1.111.0, v1.112.0, v1.113.0). No base correction: Step 0 reads `ok`.
- **For free (class A):** the new majors ForeverDB, Verdict, Feed and TooltipBlock load but this addon looks none of them up; Tooltip minor 2 (`PlaceOr`, `FollowGrowth`, `HideFor`, `ShowLines`), `Core.PixelSize`, the header mark's badge and crop, the DragHandle place spec and `dock = "anchor"`, `O.IconChooser`, `shownWhen = { all = ... }`, `IB.Lease` and `Sim:Cover` arrive unused until M2; the debug report's identity header names the four new majors; the `dash` icon ships with the whole catalog.
- **Contract blockers (3g):** none. Every `## Compatibility` section read is additive-only and this addon supplies no `__Attach*` member.
- **Blockers fixed in this commit:** `tests/run.lua` declares the kit suite `test_toc_paths` (kit 68's inventory requires it; every TOC comment path here resolves); the degraded `Settings.Helpers` stub in `settings/OptionsSetup.lua` carries the five `O.IconChooser*` members that Options 39 attaches, so `tests/test_surface_parity.lua` stays green.
- **Icons:** `LibKa0s icons: all (icon browser).` kept. The prune removed no icon; it removed the 362 call-out sound files the copy brought in (no `LibKa0s sounds:` line).
- **README credits:** unchanged. The only new icon, `dash`, is LibKa0s's own MIT art (`media/icons/CREDITS.txt`), not a third-party set. No README provenance line existed, and no dead stub mirror (`__releaseChrome`) exists.
- **Adopted / declined:** none in M1; see M2 below.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 188 files; `ka0s-bounded lua tests/run.lua` 2127 passed, 0 failed, 1 skipped (2128); `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` 2127 passed, 0 failed, 1 skipped (2128); `python3 -m pytest -q tools/seeds` 17 passed; no non-vendored file above the 1500-line cap (largest `modules/Library.lua`, 1458).

## M2: adoptions

`02_CANDIDATES.md` lists the eight candidates discovery found, `03_DECISIONS.md` the rulings, `04_EXECUTION_PLAN.md` the chain RV124A-QC, IC-QC, PS-QC.

- **RV124A-QC (the lead's clear wins), adopted:** Tooltip minor 2's `PlaceOr` (the seam's two placers), `ShowLines` (`NS.Tip.ShowLines`: the pad button, section title, header Why, wheel refusal, every dial tooltip and both Preview as window tooltips; the callout popup's token tooltip kept) and `HideFor` (every leave, `NS.Tip.HideFor(owner)`); IconBrowser minor 3's `IB.Lease` (`B.Lease`, PROFILE_CHANGED through `lease:ProfileChanged()`); kit 68's `keybindThroughTab` mock argument (the harness's mock view retired); WidgetsHeader minor 3's `btn:SetArt` for the lock mark. Retired host code: the seam's own placer chain, five own / fill / show / place bodies, PreviewWindow's `tipLine` / `placeTip`, `R.Chrome()`'s tooltip colors, the hand-built browser and its SettingsPanel hook, the harness's `currentMock` / `mockView`. One visible change, accepted: a tooltip title wraps. The test mock's GameTooltip answers `GetOwner` (client fidelity, for `HideFor`). Gate: luacheck 0/0 (188 files); `lua tests/run.lua` and the forever profile each 2139 passed, 0 failed, 1 skipped; seeds 17 passed; perf under every ceiling (padRebuild12 86401.2 of 87040, dialOpenClose 47333.7 of 53248). Smoke owed: TIP-7, TIP-8, PAD-26, ICON-6.
- **IC-QC, PS-QC:** owner-ruled; see their own commits.
- **Declined:** none.
