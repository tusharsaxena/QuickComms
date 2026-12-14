Delta: LibKa0s v1.132.0 -> v1.133.0

# 01 — Delta

The QuickComms re-vendor of the M6 minimize rollout (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`, item RV133-QC), on `feat/2026-12-13-issue-batch`. LibKa0s v1.133.0 (`07813e50`) is a **local** tag on the library's run branch, not pushed (`git -C ../LibKa0s ls-remote --tags origin v1.133.0` prints nothing). Written before the copy, with no owner interview (the run's brief decides).

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools | tar -x -C <scratch>/new
```

`<scratch>/new/tools/prune-icons.lua` is present, so the declaration and the prune apply.

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-13-v1.132.0/`, line 1 `Delta: LibKa0s v1.131.1 -> v1.132.0`. The re-vendor commit `714b6f6` (RV-QC: re-vendor LibKa0s v1.132.0) has a parent whose provenance line names v1.131.1 (`git show 714b6f6^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: `ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 714b6f6 RV-QC: re-vendor LibKa0s v1.132.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0
```

The two agree. Base: **v1.132.0**.

```sh
git -C ../LibKa0s log --oneline v1.132.0..v1.133.0
# 07813e50 LK-139: v1.133.0's release record (bundle 20261214-102353, ANALYSIS, RESULTS row, release-notes lines)
# 39231f1e LK-139: v1.133.0
# cd765532 LK-139: the debug console folds to its title bar (DebugLogWindow minor 6)
# 183b1cdf LK-139: characterization before the console fold (console body shown, no mark on copy or step panel)
git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit
#  LibKa0s/DebugLogWindow.lua | 103 ++++++++++++++++++++++++++++++++++++++++-----
#  1 file changed, 93 insertions(+), 10 deletions(-)
```

One tag in the range, v1.133.0 itself.

## 3b / 3c. Actual version and per-file minor delta

```sh
grep -n 'local WINDOW_MINOR' libs/LibKa0s/DebugLogWindow.lua          # before the copy: 5
git -C ../LibKa0s show v1.133.0:LibKa0s/DebugLogWindow.lua | grep -n 'local WINDOW_MINOR'   # 88: 6
```

DebugLogWindow 5 -> 6 (`LibKa0s-DebugLog-1.0` key 24.17.2.6). Every other file keeps its v1.132.0 constant. No cross-major skew.

## 3d. Diffs

```sh
diff -rq <scratch>/new/LibKa0s libs/LibKa0s     # before the copy
# Files .../DebugLogWindow.lua and libs/LibKa0s/DebugLogWindow.lua differ
# Only in .../LibKa0s/media/sounds: callout
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit   # empty
```

The one content difference is the delta. The `callout` sounds are the ones the prune removes (no `LibKa0s sounds:` line). No fork, no line-ending drift.

## 3e. Consumption map

Unchanged from v1.132.0: the debug console is reached through `LibKa0s-DebugLog-1.0` (`core/DebugLog.lua`). No new lookup site.

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua
# both: Kit.VERSION = 75
```

Revision 75 on both sides; the kit is copied whole with the library regardless.

## 3g. Contract delta

The moved major (DebugLog) is consumed here. `docs/api/DebugLog/version-24.17.2.6-docs.md` against `version-24.17.2.5-docs.md`: the console's title bar is now Copy | Clear | minimize | settings | close and the window folds to its title bar for the session (no persisted state). The CHANGELOG's *What a consumer owes* is "nothing to adopt" beyond re-pinning suites that pin `titleBarOffsets`, the console's title-bar order or minimum width, or `MODULES.DebugLogWindow`. This addon's suites pin none of these (the suite is green after the copy with no edit). No `__Attach*` member is supplied by this addon.

### Blockers

None.

## 3h. Unrecorded tags

None: every tag this addon vendored has a bundle (the newest, v1.132.0, is `docs/revendor/2026-12-13-v1.132.0/`).

## 3i / 3j. Icons and sounds

`CLAUDE.md:48` `LibKa0s icons: all (icon browser).` is kept. `lua <scratch>/new/tools/prune-icons.lua .`: every icon kept; `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`.
