Delta: LibKa0s v1.124.1 -> v1.129.0

# 01 — Delta

Item RV-QuickComms of the 2026-12-08 collection sweep (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6, milestone M6), on `feat/2026-12-08-collection-sweep`. LibKa0s v1.129.0 (`1e8cca11`, tag pushed: `git -C ../LibKa0s ls-remote --tags origin v1.129.0` prints `a47890cf… refs/tags/v1.129.0`). Written before the copy.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools | tar -x -C <scratch>/new
```

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-02-v1.124.1/`, line 1 `Delta: LibKa0s v1.124.0 -> v1.124.1`. The re-vendor commit `aa1ec69` (RV1241-QC) has a parent whose provenance line names v1.124.0 (`git show aa1ec69^:CLAUDE.md`). Result: `ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # aa1ec69 RV1241-QC: Re-vendor LibKa0s v1.124.1
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md             # (none)
```

The two agree. Payload check against the claimed tag: `diff -rq` of `git archive v1.124.1 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` shows only `Only in <claimed>/LibKa0s/media/sounds` lines (the call-out sounds the v1.124.1 prune removed); the kit matches exactly. Base: **v1.124.1**.

```sh
git -C ../LibKa0s log --oneline v1.124.1..v1.129.0 | wc -l    # 69 commits, 4 of them merges
git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 | tail -1     # 317 files changed, 247085 insertions(+), 2118 deletions(-)
```

The range carries five tags, every one unvendored here until now: v1.125.0 (`29e52327`), v1.126.0 (`afb773fa`), v1.127.0 (`3f9fccde`), v1.128.0 (`d01233d9`) and v1.129.0 (`1e8cca11`). The range above covers them; none needs a record of its own.

## 3b / 3c. Actual version and per-file minor delta

The 3c loop over the tag's `LibKa0s/LibKa0s.xml` (113 files), printing only the files whose constant differs. Every other file's constant equals the tag's, so the claimed line and the bytes agree.

| File | Old | New |
|---|---|---|
| `Core.lua` | `"LibKa0s-Core-1.0", 20` | `21` |
| `CorePixel.lua` | `PIXEL_MINOR = 2` | `3` |
| `TooltipBlock.lua` | `"LibKa0s-TooltipBlock-1.0", 1` | `2` |
| `Lifecycle.lua` | `"LibKa0s-Lifecycle-1.0", 3` | `4` |
| `Bus.lua` | `"LibKa0s-Bus-1.0", 2` | `3` |
| `Schema.lua` | `"LibKa0s-Schema-1.0", 3` | `4` |
| `ForeverDB.lua` | `"LibKa0s-ForeverDB-1.0", 4` | `6` |
| `Recipes.lua` | (new) | `"LibKa0s-Recipes-1.0", 2` |
| `RecipesForever.lua` | (new) | `DATA_MINOR = 1` |
| `GatherNodes.lua` | (new) | `GATHER_MINOR = 1` |
| `Verdict.lua` | `"LibKa0s-Verdict-1.0", 3` | `4` |
| `VerdictSettings.lua` | `SETTINGS_MINOR = 2` | `3` |
| `Toast.lua` | `"LibKa0s-Toast-1.0", 4` | `5` |
| `Feed.lua` | `"LibKa0s-Feed-1.0", 4` | `5` |
| `FeedModel.lua` | `MODEL_MINOR = 6` | `8` |
| `FeedRow.lua` | `ROW_MINOR = 5` | `8` |
| `FeedRowFit.lua` | `FIT_MINOR = 2` | `3` |
| `FeedPreview.lua` | `PREVIEW_MINOR = 2` | `3` |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 6` | `7` |
| `Charts.lua` | `"LibKa0s-Charts-1.0", 3` | `4` |
| `Skin.lua` | `"LibKa0s-Skin-1.0", 18` | `19` |
| `SkinAce.lua` | `ACE_MINOR = 9` | `10` |
| `Widgets.lua` | `"LibKa0s-Widgets-1.0", 31` | `32` |
| `WidgetsDragHandle.lua` | `DRAG_MINOR = 18` | `19` |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 7` | `8` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 3` | `4` |
| `WidgetsDragPlace.lua` | `PLACE_MINOR = 2` | `3` |
| `Export.lua` | (new) | `"LibKa0s-Export-1.0", 1` |
| `ExportWindow.lua` | (new) | `WINDOW_MINOR = 1` |
| `DebugLog.lua` | `"LibKa0s-DebugLog-1.0", 23` | `24` |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR = 15` | `17` |
| `DebugLogGates.lua` | `GATES_MINOR = 1` | `2` |
| `Slash.lua` | `"LibKa0s-Slash-1.0", 23` | `24` |
| `Launcher.lua` | `"LibKa0s-Launcher-1.0", 11` | `12` |
| `Options.lua` | `"LibKa0s-Options-1.0", 39` | `40` |
| `OptionsWidgets.lua` | `WIDGETS_MINOR = 46` | `47` |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 7` | `8` |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 1` | `2` |
| `OptionsMedia.lua` | `MEDIA_MINOR = 4` | `5` |
| `OptionsIconChooser.lua` | `CHOOSER_MINOR = 1` | `2` |
| `IconBrowser.lua` | `BROWSER_MINOR = 3` | `4` |
| `IconBrowserLease.lua` | (new) | `LEASE_MINOR = 1` |
| `Perf.lua` | `"LibKa0s-Perf-1.0", 16` | `17` |
| `Sim.lua` | `"LibKa0s-Sim-1.0", 6` | `7` |
| `SimPanel.lua` | `SIM_PANEL_MINOR = 11` | `12` |
| `SimPanelRender.lua` | `RENDER_MINOR = 4` | `5` |

Six files are new (`Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`, `Export.lua`, `ExportWindow.lua`, `IconBrowserLease.lua`); none is removed. The tag's CHANGELOG blocks v1.125.0 to v1.129.0 each say "No `NEEDS_*` floor rises". No file is behind: no cross-major skew.

## 3d. Both diffs (before the copy)

```sh
diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s
#   the moved files above differ, plus media/fonts/FONTS.md (two "licence" -> "license" spellings);
#   Only in <scratch>/new/LibKa0s: the six new files; Only in <scratch>/new/LibKa0s/media/sounds (pruned)
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit
#   README.md, framework.lua, mock_base.lua, mock_foreverdb.lua, mock_paint.lua, mock_record.lua differ;
#   Only in <scratch>/new/testkit: flush_notes.lua, mock_recipes.lua
```

No `Only in libs/LibKa0s` and no `Only in tests/_kit` line: nothing removed upstream. Nothing under `media/icons` differs.

## 3e. Consumption map

```sh
grep -rnoE '"LibKa0s-[A-Za-z]+-1\.0"' --include='*.lua' core modules settings defaults locales
```

24 lookup sites over 21 majors: Bus, Compat, Core (2), DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim, Skin (3), Slash, Toast, Tooltip, Widgets. Of the moved majors this addon looks up Core, Lifecycle, Bus, Schema, Toast, Skin, Widgets, DebugLog, Slash, Launcher, Options, IconBrowser, Perf and Sim. It looks up none of TooltipBlock, ForeverDB, Recipes, Verdict, Feed, Callout, Charts or Export (class C, Step 5).

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua   # 72 and 68
```

Kit revision 68 -> 72 (69 and 70: the ForeverDB and Recipes mocks; 71: the per-suite hook; 72: LKA-7's unread receivers, `M.__fire` walking only the fired event, the `hooksecurefunc`/`HookScript` recorder and `Kit.flushNotes`). Both payloads move together in Step 4 (the pairing rule).

## 3g. Contract delta

Read each moved and consumed major's *What a consumer owes* line in the tag's CHANGELOG blocks v1.125.0 to v1.129.0, and each new API document's *What changed*. Every one reads "nothing" or "nothing unless it opts in". LKA-7 (Core, Lifecycle, Bus, Schema, Skin, SkinAce, WidgetsDragHandle, WidgetsCopyWindow, DebugLog, DebugLogDiagnostics, Slash, Launcher, Options, IconBrowser, Perf) renames unread receivers only: "No member, argument, return value, string or floor moves", and colon calls land as before. LKA-25 (Toast `positive`, Core `readSize`, WidgetsDragHandle `dhNumber`) makes a secret number take the fallback where it raised. The function tooltip (ISS-LK133) asks a host test that hard-codes `type(row.tooltip) == "string"` to accept a function: the one such test here, `tests/test_keybinds.lua:59`, reads `NS.BINDINGS`, not an Options row. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds nothing, so this addon supplies no host member.

**Blockers:** none from the documents. The first gate after the copy found three, all of the stub-parity class the handoff named for Slash (a new public member the addon's library-absent stub must carry or name in its ignore set, `testing-§8`), and all fixed in Step 4's commit:

- `tests/test_surface_parity.lua`, the Slash stub: `PerfHeldLine is missing (live: function)` (Slash minor 24's perf-hold line). This addon's descriptor passes no `isPerfHeld` and nothing calls the member, so it joins the ignore set with the grep that proves it.
- `tests/test_surface_parity.lua`, the Options helpers stub: `SkinNoticeArm is missing (live: function)` (Options minor 40). Nothing reaches it without the library, so it joins the ignore set with its grep. (Its adoption, LIB-PCS-25, is a later commit of this run.)
- `tests/test_skinsetup.lua`, the degraded skin facade: `Escape is missing (live: function)` (Skin minor 19's `S.Escape`). `core/SkinSetup.lua`'s degraded facade gains `S.Escape`, which answers the host copy's color as the library does, with a case pinning `|cffffd100x|r` for `text.accent` and the bare text for a token with no color.

## 3h. Unrecorded vendored tags

The Step 3h listing (horizon `2026-10-22`) prints nothing: every tag this addon vendored has a bundle. No span bundle.

## 3i. Icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md   # 48:LibKa0s icons: all (icon browser).
```

Kept as is, the next non-blank line under the provenance line. `diff -rq` of the two tags' `media/icons` is empty, so no icon arrives or leaves. The prune keeps every icon and removes the call-out sound files the whole copy brings back (no `LibKa0s sounds:` line), as at v1.124.1.

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'   # nothing
```

None.

## Pins and doc lines to move

- Tests: the harness loads the library through `LibKa0s.xml` (`QuickComms.toc:35`), so no hand-typed file list owes `IconBrowserLease.lua`, `Export.lua` or `ExportWindow.lua`. No suite pins a moved minor or `KIT_VERSION` (`grep -rnE 'MODULES|_MINOR|KIT_VERSION *=' tests --include='*.lua' | grep -v _kit`: only `tests/run.lua:138` passes `Kit.VERSION` through). The "minor N" mentions in suite comments name the minor a behavior arrived in, which is history.
- Docs stating the bundled version as current: `CLAUDE.md:47`, `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:302` and `:304`, `docs/module-map.md:5`.
