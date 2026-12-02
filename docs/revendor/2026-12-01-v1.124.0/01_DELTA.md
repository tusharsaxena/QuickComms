Delta: LibKa0s v1.113.0 -> v1.124.0

Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools` (tag commit d77d4858, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.124.0` prints `1fd20e23`). Run as item RV124-QC of the cross-repo run `feat/2026-12-01-revendor-libka0s-v1-124` (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, milestone M1). M1 takes Steps 0 to 4 of `/dev-copilot:wow-revendor-libka0s`: the copy, provenance, declaration, prune and blockers. Candidates and adoptions (Steps 5 to 7) are milestone M2, decided upfront by the owner's rulings in that plan, so no interview runs here.

## Step 0 pre-flight
The newest single-tag bundle `2026-11-20-v1.108.0` states base v1.107.0; the provenance line before the commit that vendored v1.108.0 (`a28d028`) named v1.107.0. `ok`. No correction is owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `1e96715` (FB2-QC-02, the re-cut v1.113.0); its CLAUDE.md names v1.113.0. They agree.
- Range: `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0` lists 93 commits; `git -C ../LibKa0s diff --stat v1.113.0 v1.124.0` is 319 files changed.

## 3b/3c Per-file minors that moved
Every file of the tag's `LibKa0s/LibKa0s.xml`, old (here) against new (tag), by its own `[A-Z_]*MINOR` constant. Every file not listed is unchanged. `-` is a file new in this range.

```
FILE                       OLD -> NEW
CorePixel.lua              1 -> 2
Tooltip.lua                1 -> 2
TooltipBlock.lua           - -> 1
ForeverDB.lua              - -> 4
Verdict.lua                - -> 3
VerdictConstants.lua       - -> 1
VerdictClassData.lua       - -> 1
VerdictTierTokens.lua      - -> 1
VerdictEvaluate.lua        - -> 1
VerdictReads.lua           - -> 1
VerdictCollect.lua         - -> 1
VerdictFacts.lua           - -> 1
VerdictScore.lua           - -> 1
VerdictGear.lua            - -> 2
VerdictSettings.lua        - -> 2
Feed.lua                   - -> 3
FeedModel.lua              - -> 5
FeedRow.lua                - -> 4
FeedRowFit.lua             - -> 1
FeedInput.lua              - -> 2
FeedPreview.lua            - -> 1
Media.lua                  13 -> 14
Widgets.lua                30 -> 31
WidgetsDragHandle.lua      17 -> 18
WidgetsHeader.lua          2 -> 3
WidgetsDragPlace.lua       - -> 1
DebugLogDiagnostics.lua    11 -> 15
Options.lua                38 -> 39
OptionsTabs.lua            17 -> 18
OptionsSwitch.lua          1 -> 2
OptionsIconChooser.lua     - -> 1
IconBrowser.lua            2 -> 3
Sim.lua                    5 -> 6
```

No file here is ahead of or behind the claimed tag (3b agrees with 3a), and no file is missing: no cross-major skew. New majors in the range: ForeverDB, Verdict (eleven files), Feed (six files), TooltipBlock. New secondaries: `WidgetsDragPlace.lua` (Widgets) and `OptionsIconChooser.lua` (Options).

## 3d Diffs (before the copy)
`diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s`: 13 files differ, 21 `Only in <extract>` Lua files (the new ones above), `Only in <extract>/LibKa0s/media/icons: CREDITS.txt, dash.tga` (the tag adds the `dash` icon, Media minor 14) and `Only in <extract>/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line, so none ship). No `Only in libs/LibKa0s` line: nothing upstream removed.
`diff -rq --strip-trailing-cr <extract>/testkit tests/_kit`: 7 files differ, and `mock_foreverdb.lua`, `test_toc_paths.lua` and `toc_paths.lua` are new.

## 3e Consumption
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/`: Bus, Compat, Core, DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim (`modules/AutoThank_Toast.lua`), Skin, Slash, Toast, Tooltip, Widgets. Unchanged since v1.108.0's record. ForeverDB, Verdict, Feed, TooltipBlock, Callout, Charts and WaypointArrow have no lookup here.

## 3f Kit revision
`grep -n 'Kit.VERSION'`: tag 68, here 60. Both payloads move together in one commit (the pairing rule, kit revision 11 or newer with LibKa0s v1.9.0 or newer). Kit 68 adds the `test_toc_paths` suite, and its inventory fails until a consumer declares it.

## 3g Contract delta
Majors that moved and that this addon looks up: Core (CorePixel 2), Tooltip 2, Media 14, Widgets (31, DragHandle 18, Header 3, DragPlace 1), DebugLog (Diagnostics 15), Options (39, Tabs 18, Switch 2, IconChooser 1), IconBrowser 3, Sim 6. Each `Superseded by` row walked forward (`git -C ../LibKa0s show v1.124.0:docs/api/<Major>/version-<v>-docs.md | grep 'Superseded by'`) glosses an addition: `Core.PixelSize`; Tooltip `PlaceOr`, `FollowGrowth`, `HideFor`, `ShowLines`; the `dash` icon; the header mark's `SetBadge`, `texCoord` and `SetShownState`; `spec.place`, `spec.openSettings` and `dock = "anchor"` on `DragHandle`; the report's identity header naming ForeverDB, Verdict, Feed and TooltipBlock; `O.IconChooser`, `shownWhen = { all = ... }` and a fourth `PageBanner` act; `IB.Resolve`, `ValidFileId`, `spec.fileIdOnly` and `IB.Lease`; `Sim:Cover`. Every `## Compatibility` section read says additive-only. No `NEEDS_*` floor rises. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host `__Attach*` site, so no host-supplied member's call site can move.

### Blockers (fixed in the re-vendor commit)
1. **Kit suite entry.** Kit 68's inventory fails without `{ name = "test_toc_paths", dir = "tests/_kit/" }` in `tests/run.lua`'s suites (LibKa0s `CHANGELOG.md`, v1.123.0 *Re-vendor notes (REL-01)*). Every `core\`, `modules\` and `settings\` path in `QuickComms.toc`'s comments resolves, so the new suite passes as soon as it is declared.
2. **The five `O.IconChooser*` members.** Options 39 attaches `IconChooser`, `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp` and `IconChooserIsStoodDown` to every instance (LibKa0s `LibKa0s/OptionsIconChooser.lua`, attached from `Options.lua`). `tests/test_surface_parity.lua` asserts that the degraded `Settings.Helpers` stub in `settings/OptionsSetup.lua` carries the whole live surface, so the stub gains the five as inert members: `IconChooser` and `IconChooserLease` answer nil, `IconChooserIsStoodDown` answers false, the other two do nothing.

Not owed here: `tests/loader.lua` reads the library file list from `libs/LibKa0s/LibKa0s.xml` (no hand list to extend), no suite pins a moved minor exactly, and no TOC comment names a retired path.

## 3h Unrecorded tags
The listing (the audit's walk plus the provenance rolls in `CLAUDE.md` since the store's horizon, 2026-10-22) prints v1.109.0, v1.111.0, v1.112.0 and v1.113.0. One consolidated span bundle is written beside this one: `docs/revendor/2026-12-01-v1.109.0-v1.113.0/`.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` -> `48:LibKa0s icons: all (icon browser).`, the next non-blank line after the provenance line. Kept as is: the icon browser lets the player choose among the whole catalog. The prune therefore keeps every icon, and the new `dash.tga` ships.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` prints nothing. With `all` declared the whole folder ships anyway.
