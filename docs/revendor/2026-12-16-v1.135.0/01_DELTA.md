Delta: LibKa0s v1.134.0 -> v1.135.0

# 01 — Delta

The QuickComms re-vendor of owner feedback round 8b (Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`, item R8B-RV1), on `feat/2026-12-16-owner-feedback-r8b`. LibKa0s
v1.135.0 (`ec4c6d03`) is a **local** tag on the library's run branch, not pushed
(`git -C ../LibKa0s ls-remote --tags origin v1.135.0` prints nothing). Written before the commit, with no
owner interview: the run's grip brief (`plan-data/grip-brief.md`) decides the adoption.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools | tar -x -C <scratch>/new
```

`<scratch>/new/tools/prune-icons.lua` is present, so the declaration and the prune apply.

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-15-v1.134.0/`, line 1 `Delta: LibKa0s v1.133.0 -> v1.134.0`.
The re-vendor commit `652e03b` (FF-1: re-vendor LibKa0s v1.134.0, standard v2.133.0) has a parent whose
provenance line names v1.133.0 (`git show 652e03b^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`).
Result: `ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).
git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit
# 652e03b FF-1: re-vendor LibKa0s v1.134.0, standard v2.133.0
```

The two agree. Base: **v1.134.0**.

```sh
git -C ../LibKa0s log --oneline v1.134.0..v1.135.0
# ec4c6d03 R8B-LK2: v1.135.0's release record (bundle 20261216-015148, ANALYSIS, RESULTS row, release-notes lines)
# 07386942 R8B-LK2: v1.135.0
# c6f27cd2 R8B-LK1: a locked window hides its resize grip (Core 22, WidgetsHeader 7, Widgets 33, OptionsComposeMaster 4)
# a4124ae9 Merge feat/2026-12-15-fade-fold-marker: window and display fade (LibKa0s#98) and the folded test/sim marker
git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit
#  LibKa0s/Core.lua 78, OptionsComposeMaster.lua 6, Widgets.lua 30, WidgetsHeader.lua 30
#  4 files changed, 103 insertions(+), 41 deletions(-); no testkit change
```

## 3b / 3c. Actual version and per-file minor delta

The loop over the tag's `LibKa0s/LibKa0s.xml` (3c), files whose constant moved:

| File | Old | New |
|---|---|---|
| Core.lua | MINOR 21 | 22 |
| Widgets.lua | MINOR 32 | 33 |
| WidgetsHeader.lua | HEADER_MINOR 6 | 7 |
| OptionsComposeMaster.lua | MASTER_MINOR 3 | 4 |

Every other file keeps its v1.134.0 constant. The bytes before the copy matched v1.134.0, so the line and
the minors agree. No cross-major skew.

## 3d. Diffs

```sh
diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s     # before the copy
# the four files above differ; Only in .../LibKa0s/media/sounds: callout (the prune's, no `LibKa0s sounds:` line)
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit
# (empty)
```

After the copy, both content diffs are empty before the prune. No fork, no line-ending drift.

## 3e. Consumption map

Unchanged lookup sites; no new one. Core through `core/CoreSetup.lua:19`, which publishes
`NS.MakeResizable` (`core/CoreSetup.lua:92`) and, library-absent, a nil-returning stand-in
(`core/CoreSetup.lua:50`). No module calls `NS.MakeResizable`, `W.Footer` with `opts.resize`, or
`W.Fold` (`grep -rnE "MakeResizable|resizeGrip|StartSizing|SetResizable|gripShown|SetGrip|opts.resize"`
outside `libs/` and `tests/_kit/` finds only the two CoreSetup lines).

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua
# both: Kit.VERSION = 76
```

The kit is unchanged at revision 76; it is still copied whole with the library.

## 3g. Contract delta

From the tag's `CHANGELOG.md` v1.135.0 block and `docs/releasing.md` step 8 (v1.135.0 paragraph):

- `Core.MakeResizable`'s `opts.isLocked`, `grip:Sync()`, `grip:IsLocked()`, lib-level `SyncResizeGrips`.
  No host grip here; nothing to pass.
- A host stub of the **Core library table** answering `Kit.assertSurfaceParity` adds `SyncResizeGrips`.
  This addon has none: `tests/test_surface_parity.lua:27` compares the live and degraded addon
  namespace, and the namespace publishes `MakeResizable` only, in both halves.
- Suites pinning Core 21, Widgets 32, WidgetsHeader 6, OptionsComposeMaster 3 or the old *Lock frame*
  sentence: none (`grep -rnE "Stop the frame|being dragged|MASTER_MINOR|HEADER_MINOR" tests`).

### Blockers

None.

## 3h. Unrecorded tags

None: every tag this addon vendored has a bundle (the newest, v1.134.0, is
`docs/revendor/2026-12-15-v1.134.0/`).

## 3i / 3j. Icons and sounds

`CLAUDE.md:48` `LibKa0s icons: all (icon browser).` is kept. `lua <scratch>/new/tools/prune-icons.lua .`:
every icon kept; `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`. No suite here opens
the whole icon catalog.
