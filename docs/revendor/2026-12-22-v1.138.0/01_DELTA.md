Delta: LibKa0s v1.137.0 -> v1.138.0

Recorded before the commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools | tar -x -C <scratch>/new`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.138.0` prints nothing); it is pushed at the run's finalize, with the owner's go-ahead. Run under Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/` (M3, item IR-RV-QuickComms, branch `feat/2026-12-21-is-redesign-lk140`), following `/dev-copilot:wow-revendor-libka0s` non-interactively: the run's bundle decides adoption (`IR-R-QuickComms`), with no owner interview and no GitHub writes.

## Step 0 pre-flight (this addon's row)

```
QuickComms  2026-12-20-v1.137.0  base v1.135.0  vendored-before v1.135.0@8277920  ok
```

(`git show 8277920^:CLAUDE.md` names v1.135.0; the bundle's line 1 names v1.135.0.) Base correction: none.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).`; `git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit` -> `8277920 PL-RV-QuickComms: re-vendor LibKa0s v1.137.0`, whose CLAUDE.md names v1.137.0. They agree. Payload check against the claimed tag (`git -C ../LibKa0s archive v1.137.0 LibKa0s testkit`): `diff -rq --strip-trailing-cr` shows only `Only in <scratch>/claimed/LibKa0s/media/sounds: callout` (the sound carve-out: no `LibKa0s sounds:` line means none); the kit is clean. Base **v1.137.0**.
- Range: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0`, 22 commits.

## 3b/3c Per-file minors

The spec's 3c loop over the tag's `LibKa0s/LibKa0s.xml` and `LibKa0s/LibKa0sForever.xml`. Old minors agree with the v1.137.0 line (3b: no claim/fact disagreement). Only files that moved:

| File | Old | New |
|---|---|---|
| `CoreIcon.lua` | (new) | 1 |
| `TooltipBlock.lua` | 3 | 4 |
| `TooltipBlockRoles.lua` | (new) | 1 |
| `FeedModel.lua` | 8 | 9 |
| `FeedRow.lua` | 8 | 9 |
| `WaypointArrowProvider.lua` | (new) | 1 |
| `SkinPaintExtras.lua` | 19 | 20 |
| `SkinPaintTitle.lua` | (new) | 1 |
| `SkinPaintControls.lua` | 21 | 22 |
| `SkinEUI.lua` | 5 | 6 |
| `Widgets.lua` | 34 | 35 |
| `WidgetsReorder.lua` | 7 | 8 |
| `WidgetsAutocomplete.lua` | 8 | 9 |
| `WidgetsHeader.lua` | 7 | 8 |
| `WidgetsReorderPool.lua` | (new) | 1 |
| `WidgetsVirtualBand.lua` | (new) | 1 |
| `Export.lua` | 1 | 2 |
| `ExportWindow.lua` | 2 | 3 |
| `DebugLog.lua` | 26 | 27 |
| `DebugLogDiagnostics.lua` | 18 | 19 |
| `Options.lua` | 42 | 43 |
| `OptionsFlow.lua` | 4 | 5 |
| `OptionsIdSuggest.lua` | 2 | 3 |
| `OptionsIdList.lua` | 9 | 10 |
| `OptionsTabbed.lua` | 4 | 5 |
| `OptionsScroll.lua` | 14 | 15 |
| `OptionsNav.lua` | 7 | 8 |
| `OptionsIconChooser.lua` | 2 | 3 |
| `IconBrowserWindow.lua` | 3 | 4 |
| `ForeverDB.lua` | 8 | 10 |
| `ForeverDBCreatures.lua` | 2 | 3 |
| `ForeverDBLoad.lua` | 1 | 2 |
| `Recipes.lua` | 2 | 3 |
| `RecipesForever.lua` | 1 | 2 |

No cross-major skew. No major is new. The six Forever data files move from `LibKa0s.xml` to the second aggregate `LibKa0sForever.xml` (LibKa0s#153) and are pruned here (3i).

## 3d Diffs

After `cp -r` of both payloads and before the prune: `diff -rq --strip-trailing-cr` and `diff -rq` against the v1.138.0 extract, both payloads, all four empty. No `Only in libs/LibKa0s` file (nothing removed upstream). `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s/media` is empty: no icon or sound changed.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' core modules settings defaults locales`: Bus, Compat, Core, DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim, Skin, Slash, Stepper, Toast, Tooltip, Widgets. No lookup of ForeverDB, Recipes, Export, TooltipBlock, WaypointArrow or Feed. The one ForeverDB reference is `tests/run.lua:116-120`, nil-guarded (it settles the load scheduler's frame when the major is present); after the Forever prune the major is absent and the guard skips it.

## 3f Kit revision

`Kit.VERSION` 78 -> 81. Both payloads move together in one commit (the pairing rule), satisfied by the whole-folder copy.

## 3g Contract delta → Blockers

`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .`: no host site. Blockers, from the tag's `CHANGELOG.md` v1.138.0 "What a consumer owes" paragraphs, red under the new payload and fixed in the re-vendor commit:

1. **Options stub parity** (LibKa0s#160, OptionsTabbed 5, `O.KeepProbe` at `LibKa0s/OptionsTabbed.lua:345`). Red: `parity: the Options helpers stub carries the whole live surface` ("KeepProbe is missing"). Fix: `settings/OptionsSetup.lua`'s library-absent stub gains `H.KeepProbe = function() end`.
2. **The library icon crop at 0.08** (CoreIcon 1, IconBrowserWindow 4, OptionsIconChooser 3; owner rulings R10/R11). Red: four `tests/test_window_icons.lua` tests (the browser's grid, its footer preview, the Ignore-settings-panel case, the callout popup's icon chooser) expected 0.07 on art the library draws and got 0.08. Fix: the suite's `crop` helper takes the expected side, 0.08 by default for library-drawn art; the one addon-drawn site it checks (`Ed.FramedImage`, still `IS.NATIVE_CROP` 0.07) passes "0.07". Moving the addon's own crop sites to 0.08 is `IR-R-QuickComms` step 1, not this commit.
3. **One offline perf byte ceiling** (#160's kept-body probes and stepped first visit, OptionsTabbed 5 / OptionsScroll 15). `lua tests/perf.lua` went to 1 over on the default kit profile: `autothankPageTabGeneral transition bytes=116169/114500` (1.5% over; stable across runs; 107961 on the forever profile, no count moved). Fix: the row re-pinned by the file's own rule (the larger profile plus about 2%, rounded up) to 118500, with the reason in the ceilings comment.

The remaining owes do not apply: no suite pins a moved minor or `KIT_VERSION`, no harness loads library files by name, no Core/TooltipBlock/ForeverDB/Recipes/Export stub.

## 3h Span

The audit's listing (vendored tags since the store's horizon, against recorded bundles): empty. No span bundle.

## 3i Declarations

- Icons, kept: `LibKa0s icons: all (icon browser).` (CLAUDE.md:49). The prune keeps every icon.
- Sounds: no line (none), unchanged; the prune removes the 362 untracked callout sound files the copy brought.
- **Forever, new:** `LibKa0s forever: no.` written directly under the icons line (CLAUDE.md:50), as the run's plan decides for every addon but Item Search and TradeCraft (`04_EXECUTION_PLAN.md` M3). The addon reads neither ForeverDB nor Recipes (3e). `QuickComms.toc` lists only `libs\LibKa0s\LibKa0s.xml`, never `LibKa0sForever.xml`.
- No provenance split needed.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`: nothing. The addon declares `all`, so no blocker either way.
