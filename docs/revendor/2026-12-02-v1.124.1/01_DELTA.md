Delta: LibKa0s v1.124.0 -> v1.124.1

# 01 — Delta

Item RV1241-QC of the hotfix run `fix/2026-12-02-libka0s-v1-124-1` (Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/00_PLAN.md`). LibKa0s v1.124.1 (`2189d2e0`, tag pushed: `git -C ../LibKa0s ls-remote --tags origin v1.124.1` prints `4b3d69b4… refs/tags/v1.124.1`) makes every payload `finite` number reader ask `issecretvalue` before it compares. Written before the copy.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools | tar -x -C <scratch>/new
```

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-01-v1.124.0/`, line 1 `Delta: LibKa0s v1.113.0 -> v1.124.0`. The re-vendor commit `7343eb3` (RV124-QC) has a parent whose provenance line names v1.113.0. Result: `ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 7343eb3 RV124-QC: Re-vendor LibKa0s v1.124.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md             # (none)
```

The two agree. Payload check against the claimed tag: `diff -rq` of `git archive v1.124.0 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` shows only `Only in <claimed>/LibKa0s/media/…` lines (the sound files the v1.124.0 prune removed). Base: **v1.124.0**.

```sh
git -C ../LibKa0s log --oneline v1.124.0..v1.124.1
# 2189d2e0 Merge fix/2026-12-02-dragplace-secret-compare: v1.124.1, secret-safe number readers
# b295f4e9 v1.124.1: Address review findings
# e9592d61 v1.124.1: Every payload number reader asks issecretvalue first
# 19b18d98 WidgetsDragPlace 2: Ask issecretvalue before comparing a placed number
# 80dcfc93 Merge feat/2026-12-01-revendor-libka0s-v1-124: sync docs for the v1.124.0 re-vendor (SD124-LK)
# a6e79c76 SD124-LK: Sync docs for the v1.124.0 re-vendor
git -C ../LibKa0s diff --stat v1.124.0 v1.124.1
# 29 files changed, 4699 insertions(+), 101 deletions(-); under LibKa0s/ only the eight files below
```

## 3b / 3c. Actual version and per-file minor delta

The 3c loop over the tag's `LibKa0s/LibKa0s.xml` (107 files), printing only the files whose constant differs:

| File | Old | New |
|---|---|---|
| `WidgetsDragPlace.lua` | `PLACE_MINOR = 1` | `PLACE_MINOR = 2` |
| `Feed.lua` | `"LibKa0s-Feed-1.0", 3` | `"LibKa0s-Feed-1.0", 4` |
| `FeedModel.lua` | `MODEL_MINOR = 5` | `MODEL_MINOR = 6` |
| `FeedRow.lua` | `ROW_MINOR = 4` | `ROW_MINOR = 5` |
| `FeedRowFit.lua` | `FIT_MINOR = 1` | `FIT_MINOR = 2` |
| `FeedInput.lua` | `INPUT_MINOR = 2` | `INPUT_MINOR = 3` |
| `FeedPreview.lua` | `PREVIEW_MINOR = 1` | `PREVIEW_MINOR = 2` |
| `Callout.lua` | `"LibKa0s-Callout-1.0", 6` | `"LibKa0s-Callout-1.0", 7` |

Version keys: Widgets `31.4.7.18.3.8.8.7.3.2.1` -> `31.4.7.18.3.8.8.7.3.2.2`, Feed `3.5.4.1.2.1` -> `4.6.5.2.3.2`, Callout `6.1.1.6` -> `7.1.1.6`. No file is new or removed, no `NEEDS_*` floor rises, and no file is behind: no cross-major skew. The claimed line and the bytes agree (every other file's constant equals the tag's).

## 3d. Both diffs (before the copy)

```sh
diff -r --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s   # the eight files above differ; Only in <scratch>/new/LibKa0s/media/… (pruned sounds)
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit    # empty
```

No `Only in libs/LibKa0s` line: nothing removed upstream.

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'
```

Of the three moved majors this addon looks up all three: Widgets (27 sites; the place spec through `modules/Pad.lua:372`, PS-QC), Feed (5 sites) and Callout (3 sites).

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua   # 68 and 68
```

Kit revision 68 on both sides. Both payloads still move together in Step 4 (the pairing rule), and the kit copy is byte-for-byte a no-op.

## 3g. Contract delta

Read each moved major's API documents across the range (`docs/api/<Major>/version-<old>-docs.md` at v1.124.0 against `version-<new>-docs.md` at v1.124.1). Each new "What changed" section states "No member, field or default changes", and each "What a consumer owes at its re-vendor" says nothing in code (Widgets: the six place-spec hosts, QuickComms among them, re-run their unlock smoke checks). `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` finds nothing, so this addon supplies no host member.

**Blockers:** none.

## 3h. Unrecorded vendored tags

The Step 3h listing (horizon `2026-10-22`) prints nothing: every tag this addon vendored has a bundle. No span bundle.

## 3i. Icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md   # 48:LibKa0s icons: all (icon browser).
```

Kept as is, the next non-blank line under the provenance line. The prune keeps every icon and removes the call-out sound files the whole copy brings back (no `LibKa0s sounds:` line), as at v1.124.0.

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'   # nothing
```

None.

## Pins and doc lines to move

- Tests: no suite pins a Widgets, WidgetsDragPlace, Feed or Callout minor or version key (`grep -rnE '31\.4\.7\.18|4\.6\.5\.2\.3|3\.5\.4\.1\.2\.1|6\.1\.1\.6|7\.1\.1\.6' tests --include='*.lua' | grep -v _kit` finds nothing). `tests/test_pad_place.lua:2`'s header names the minor the adoption was written against, which is history.
- Docs stating the bundled version as current: `CLAUDE.md:47`, `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:300` and `:302`, `docs/module-map.md:4`. The dated smoke checks, `docs/data-flow.md:125` and `docs/settings-panel.md:340` name the version a feature arrived in and stay.
