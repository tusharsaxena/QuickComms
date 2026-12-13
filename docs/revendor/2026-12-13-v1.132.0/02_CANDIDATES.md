# 02 — Candidates (LibKa0s v1.131.1 -> v1.132.0)

Sources, in the command's order: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` (10 commits), the tag's `CHANGELOG.md` block v1.132.0 (LK-TABS, LK-138, LK-136, LK-137, LK-135, LK-FP, LK-EUI and LK-REV, each with its *What a consumer owes*), and the `Since` markers of the moved majors' documents: `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2-docs.md`, `docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`, `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.5.10-docs.md`, `docs/api/Perf/version-19.1.1.14-docs.md`, `docs/api/Sim/version-9.3.13.7-docs.md` and `docs/api/testkit/version-75-docs.md`.

## A. Reached this addon on the re-vendor alone (delivered, not offered)

| Item | Evidence | Effect here |
|---|---|---|
| Perf 19: a capture names its client, and on WoW Forever its whole player (LK-136) | CHANGELOG v1.132.0, *A perf capture names its client*; `docs/api/Perf/version-19.1.1.14-docs.md` | A `/qc perf` report and start ack carry a `client:` line. No suite counts those lines. |
| OptionsComposeMaster 3: the Lock frame preview sentence (LK-135) | CHANGELOG v1.132.0, *The Lock frame preview sentence* | None: this addon composes no `lockIsPreview` row. |
| SkinEUI 5: an EllesmereUI checkbox keeps its inset (LK-EUI) | CHANGELOG v1.132.0, *An EllesmereUI-painted checkbox* | None: no `borderInset` is passed here. |
| Kit revision 75: `T.assertNoRealName`, `T.guardRealName`, `T.REAL_NAME` | `docs/api/testkit/version-75-docs.md` | Published on `_G.QUICKCOMMS_TEST` by `Kit.expose`; used by candidate B1. |

## B. Host change required

1. **Sim 9's sample "you" (`Sim.SampleYou` / `SampleYouAs`, LK-138, LibKa0s#138).** The Sim document's *The sample "you"* (`docs/api/Sim/version-9.3.13.7-docs.md:573-608`) asks a host whose test or sim data would name the player to draw the sample instead. Found here: every preview flavor (Preview as, Current, the edit preview) bakes `{me}` from `Surfaces.BakeContext`'s `me = Compat.PlayerName()` (`modules/Surfaces.lua:182`), and that real name reaches a previewed button's tooltip (`modules/Pad_Render.lua` `R.TooltipLines`, the slot's baked `line`) and the click's echo in chat (`modules/Preview.lua` `lineEcho`). Plain test mode's placeholders draw callout names only, and the auto-thank sample toast already draws the library crowd. Touches `modules/Preview.lua`, `modules/Surfaces.lua`, `tests/test_preview.lua`, `tests/test_sample_names.lua`. Additive at the display edge; the live bake is untouched. **Recommend: adopt** (the run's item RV-QC step 4).
2. **OptionsTabs 19 `muted`** (LK-TABS). No settings tab here stands for a switched-off section. Not a candidate here.
3. **WidgetsHeader 5 `W.Fold` / `spec.minimize`** (LK-137). The run adopts it in Multi Meters first; the standard rule and the per-addon HUD rollout are separate follow-up issues. **Recommend: not now.**
4. **WidgetsFramePick 1** (LK-FP). This addon anchors no frame to another addon's frame. **Recommend: never.**

## C. Whole-module adoption

None: no major in the payload is newly unconsumed, and the ones this addon does not look up were declined at earlier re-vendors (`docs/revendor/2026-12-09-v1.130.0/03_DECISIONS.md`); nothing in this range changes their premise.

## Blockers

None (`01_DELTA.md` 3g).
