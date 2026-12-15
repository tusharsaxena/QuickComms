Delta: LibKa0s v1.133.0 -> v1.134.0

# 01 — Delta

The QuickComms re-vendor of the fade and folded-marker run (Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, item FF-1), on `feat/2026-12-15-fade-fold-marker`. LibKa0s
v1.134.0 (`a7d4b3a8`) is a **local** tag on the library's run branch, not pushed
(`git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing). Written before the copy, with no
owner interview: the run's plan (calls C1-C8) decides the adoption.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools | tar -x -C <scratch>/new
```

`<scratch>/new/tools/prune-icons.lua` is present, so the declaration and the prune apply.

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-14-v1.133.0/`, line 1 `Delta: LibKa0s v1.132.0 -> v1.133.0`.
The re-vendor commit `4a11856` (RV133-QC: re-vendor LibKa0s v1.133.0) has a parent whose provenance line
names v1.132.0 (`git show 4a11856^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result:
`ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 4a11856 RV133-QC: re-vendor LibKa0s v1.133.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0
```

The two agree. Base: **v1.133.0**.

```sh
git -C ../LibKa0s log --oneline v1.133.0..v1.134.0
# a7d4b3a8 LK-REL: v1.134.0's release record (bundle 20261215-105244, ANALYSIS, RESULTS row, release-notes lines)
# c80e28ef LK-REL: v1.134.0's release gate, three functions split under CCN 15
# fda63234 LK-REL: v1.134.0
# c3d7a6a8 LK-REV: fader shows a frame whose fade-out someone else ended, and keeps an OnHide's new fade
# 0605e005 LK-FADE: the window fade (LibKa0s#98), its Options rows, every library window routed
# dad7f028 LK-FOLD: the fold's mode marker (WidgetsHeader minor 6)
# c0f12ea0 Merge feat/2026-12-13-issue-batch: 2026-12-13 issue batch and the minimize rollout
# dae90103 LK-139: releasing.md lists minimise and expand as host-declared icons for the console's mark
git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit
#  12 LibKa0s files (WidgetsFade.lua new, 495 lines) and 3 testkit files; 932 insertions, 44 deletions
```

## 3b / 3c. Actual version and per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml` (3c), files whose constant moved:

| File | Old | New |
|---|---|---|
| WidgetsFade.lua | (new) | FADE_MINOR 1 |
| WidgetsHeader.lua | HEADER_MINOR 5 | 6 |
| WidgetsCopyWindow.lua | COPY_MINOR 8 | 9 |
| OptionsAppearance.lua | APPEARANCE_MINOR 8 | 9 |
| OptionsSkinPicker.lua | PICKER_MINOR 13 | 14 |
| DebugLog.lua | MINOR 24 | 25 |
| ExportWindow.lua | WINDOW_MINOR 1 | 2 |
| PerfPanel.lua | PANEL_MINOR 14 | 15 |
| SimPanelRender.lua | RENDER_MINOR 7 | 8 |
| IconBrowser.lua | BROWSER_MINOR 4 | 5 |
| WaypointArrow.lua | MINOR 4 | 5 |

Every other file keeps its v1.133.0 constant. The addon's bytes before the copy matched v1.133.0, so the
line and the minors agree. No cross-major skew.

## 3d. Diffs

```sh
diff -rq <scratch>/new/LibKa0s libs/LibKa0s     # before the copy
# the eleven files above and LibKa0s.xml differ; Only in .../LibKa0s: WidgetsFade.lua
# Only in .../LibKa0s/media/sounds: callout   (the prune's, no `LibKa0s sounds:` line)
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit
# README.md, framework.lua, mock_base.lua differ
```

After the copy, both content diffs are empty. No fork, no line-ending drift.

## 3e. Consumption map

Unchanged lookup sites: Widgets through `core/WidgetsSetup.lua:21`, Options through
`settings/OptionsSetup.lua`, DebugLog through `core/DebugLogSetup.lua`, IconBrowser through
`core/IconBrowserSetup.lua`, Perf through `core/PerfSetup.lua`. No new lookup site.

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua
# new: Kit.VERSION = 76   old: Kit.VERSION = 75
```

Revision 76 (`mock_base` sets `LIBKA0S_FADE_MODE = "instant"`, so every fade completes inside its call
headless). The kit is copied whole with the library.

## 3g. Contract delta

The moved majors this addon consumes are Widgets (Header 6, CopyWindow 9, Fade 1), Options (Appearance 9,
SkinPicker 14), DebugLog 25, PerfPanel 15, IconBrowser 5. What a consumer owes, from the tag's
`CHANGELOG.md` v1.134.0 block and the run's host brief (`plan-data/api-brief.md`):

- The library windows (debug console, copy window, export modal, perf panel, sim step panel, waypoint
  arrow) now fade, and their IsShown answers are LOGICAL (false from the start of a fade-out). This addon's
  one read, `core/PerfSetup.lua:62` (`not NS.DebugLog:IsShown()` before `NS.DebugLog:Show()`), is a show
  after a logical read, so a show during a fade-out reverses it: correct as written.
- The Options instance gains `FadeRows`. The degraded Options stub must carry it
  (`tests/test_surface_parity.lua`, "the Options helpers stub carries the whole live surface", red after the
  copy alone).

### Blockers

One, fixed in the copy's commit: `settings/OptionsSetup.lua`'s degraded stub gains
`H.FadeRows = function() return {} end` (a library-absent load declares no Window rows).

## 3h. Unrecorded tags

None: every tag this addon vendored has a bundle (the newest, v1.133.0, is
`docs/revendor/2026-12-14-v1.133.0/`).

## 3i / 3j. Icons and sounds

`CLAUDE.md:48` `LibKa0s icons: all (icon browser).` is kept. `lua <scratch>/new/tools/prune-icons.lua .`:
every icon kept; `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`. No suite here opens
the whole icon catalog.
