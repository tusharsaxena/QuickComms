Delta: LibKa0s v1.130.0 -> v1.130.1

# 01 — Delta

The QuickComms re-vendor of the 2026-12-10 side-findings run, on `feat/2026-12-10-side-findings`. LibKa0s v1.130.1 (`0fb3ee3e`, tag pushed: `git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints `871239e8… refs/tags/v1.130.1`). Written before the copy.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools | tar -x -C <scratch>/new
```

`<scratch>/new/tools/prune-icons.lua` is present, so the declaration and the prune apply.

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-09-v1.130.0/`, line 1 `Delta: LibKa0s v1.129.0 -> v1.130.0`. The re-vendor commit `7af213a` (LG: Re-vendor LibKa0s v1.130.0) has a parent whose provenance line names v1.129.0 (`git show 7af213a^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: `ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 7af213a LG: Re-vendor LibKa0s v1.130.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md             # (none)
```

The two agree. Payload check against the claimed tag: `diff -rq` of `git archive v1.130.0 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` prints only `Only in <claimed>/LibKa0s/media/sounds: callout` (the call-out sounds the prune removes, no `LibKa0s sounds:` line); the kit matches exactly. Base: **v1.130.0**.

```sh
git -C ../LibKa0s log --oneline v1.130.0..v1.130.1
# 0fb3ee3e SF-LIB: v1.130.1's release record (bundle 20261210-011810, ANALYSIS, RESULTS row, release-notes lines)
# 8fbfb952 SF-LIB: v1.130.1
# 67f4cb8f SF-LIB: kit revision 74, the runner reads perf rows wider than five columns
git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 | tail -1
# 22 files changed, 35436 insertions(+), 46 deletions(-)
git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- LibKa0s   # (empty: the ship payload does not change)
```

One tag in the range, v1.130.1 itself. Of the 22 files, the vendored ones are `testkit/README.md`, `testkit/framework.lua` and `testkit/run-automated-tests.sh`; the rest are the library's own docs, release record and tests.

## 3b / 3c. Actual version and per-file minor delta

The 3c loop over the tag's `LibKa0s/LibKa0s.xml` (113 files), printing only files whose constant differs, prints nothing. Every file's constant here equals the tag's, so the claimed line and the bytes agree, and no minor moves. The tag's CHANGELOG block: "every file at its v1.130.0 minor, and the test kit at revision **74**. No payload file changes, no major is new, and no `NEEDS_*` floor rises." No cross-major skew.

## 3d. Both diffs (before the copy)

```sh
diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s
#   Only in <scratch>/new/LibKa0s/media/sounds: callout   (pruned, no `LibKa0s sounds:` line)
diff -rq <scratch>/new/LibKa0s libs/LibKa0s               # the same one line
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit
#   README.md, framework.lua, run-automated-tests.sh differ
diff -rq <scratch>/new/testkit tests/_kit                 # the same three lines
```

Content and byte diffs agree: no line-ending drift. No `Only in libs/LibKa0s` and no `Only in tests/_kit` line: nothing removed upstream. Nothing under `media/icons` differs.

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -vE '(^|/)libs/' | grep -vE '(^|/)tests/'
```

21 majors looked up: Bus, Compat, Core (2), DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim, Skin (3), Slash, Toast, Tooltip, Widgets. The same set as at v1.130.0, with no new lookup site. No major moved, so none of them meets 3g's intersection.

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua   # 74 and 73
```

Kit revision 73 -> 74 (KC-AT-1: `run-automated-tests.sh`'s perf suite counts and tables scenario rows wider than five columns). Both payloads move together in Step 4 (the pairing rule, kit revision 11 or later with LibKa0s v1.9.0 or later). No suite here pins `KIT_VERSION`: `tests/run.lua:138` passes `Kit.VERSION` through.

## 3g. Contract delta

No LibStub minor moved, so no payload major's document moved (`git -C ../LibKa0s diff --stat v1.130.0 v1.130.1 -- docs/api` touches `docs/api/README.md` and the testkit documents only). The one contract that moved is the kit's:

```sh
git -C ../LibKa0s show v1.130.1:docs/api/testkit/version-74-docs.md | head -20
git -C ../LibKa0s diff v1.130.0 v1.130.1 -- docs/api/testkit/version-73-docs.md
```

- Revision 74 (`version-74-docs.md`, *What changed*, the predicate table): a five-field row with an integer second field is counted and tabled exactly as through revision 73, and "A five-column table renders byte for byte as it did through revision 73." This addon's `tests/perf.lua:275` prints five columns (`scenario`, `iters`, `ms/iter`, `notes/iter`, `bytes/iter`), and `tests/perf.lua:273` already states the five-column rule, so its scenario count and its `RESULTS.md` Perf table do not change.
- *What a consumer owes* (`version-74-docs.md`, last section): the whole-folder copy, and a `KIT_VERSION` 73 pin re-pinned to 74. There is no pin here.
- `version-73-docs.md` gains only its superseded status and a *Moving to revision 74* section restating the above.

```sh
grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit   # nothing
```

This addon supplies no `__Attach*` host member.

### Blockers

None.

## 3h. Unrecorded vendored tags

The Step 3h listing (horizon `2026-10-22`, 30 vendored tags) prints nothing: every tag this addon vendored, v1.75.0 to v1.130.0, has a bundle. No span bundle.

## 3i. Icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md   # 48:LibKa0s icons: all (icon browser).
```

Kept as is, the next non-blank line under the provenance line. `media/icons` is identical at both tags, so no icon arrives or leaves. The prune keeps every icon and removes the call-out sound files the whole copy brings back (no `LibKa0s sounds:` line), as at v1.130.0. No README provenance line (`grep -n 'LibKa0s' README.md` finds nothing).

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'   # nothing
grep -rn '__releaseChrome' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .   # nothing
```

None, and no dead stub mirror.

## Pins and doc lines to move

- Tests: no suite pins a minor or `KIT_VERSION` (`grep -rnE 'KIT_VERSION|Kit\.VERSION' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .`: only `tests/run.lua:138`).
- Docs stating the bundled version as current: `CLAUDE.md:47`, `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:302` and `:304`, `docs/module-map.md:5`. The v1.130.0 citations in `docs/settings-panel.md` and `docs/smoke-tests.md` name the release a feature arrived in, so they stay.
