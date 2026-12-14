Delta: LibKa0s v1.131.1 -> v1.132.0

# 01 — Delta

The QuickComms re-vendor of the 2026-12-13 issue batch (item RV-QC), on `feat/2026-12-13-issue-batch`. LibKa0s v1.132.0 (`0c70eaf4`) is a **local** tag on the library's run branch, not pushed yet (`git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing). It is pushed only at the run's finalize, on the owner's go-ahead. The tag carries the branch's independent review (`git -C ../LibKa0s merge-base --is-ancestor af5e44a2 v1.132.0` succeeds). Written before the copy.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools | tar -x -C <scratch>/new
```

`<scratch>/new/tools/prune-icons.lua` is present, so the declaration and the prune apply.

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-10-v1.131.0/`, line 1 `Delta: LibKa0s v1.130.1 -> v1.131.0`. The re-vendor commit `75e4adf` (PF-RV-QC: re-vendor LibKa0s v1.131.0) has a parent whose provenance line names v1.130.1 (`git show 75e4adf^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: `ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 5cb04aa RV-1311: re-vendor LibKa0s v1.131.1
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1
```

The two agree. Payload check against the claimed tag: `diff -rq` of `git archive v1.131.1 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` prints only `Only in <claimed>/LibKa0s/media/sounds: callout` (the call-out sounds the prune removes; there is no `LibKa0s sounds:` line). The kit matches exactly. Base: **v1.131.1**.

```sh
git -C ../LibKa0s log --oneline v1.131.1..v1.132.0
# 0c70eaf4 LK-TAG: v1.132.0's release record (bundle 20261213-225640, ANALYSIS, RESULTS row, release-notes line)
# 9371f3da LK-TAG: v1.132.0
# af5e44a2 LK-REV: a frame pick always hands the keyboard on; the real-name recorder reaches metatable methods
# 05ef2fc2 LK-EUI: an EllesmereUI-painted checkbox keeps its inset and hover (SkinEUI minor 5)
# 534096c5 LK-TABS: a muted tab, a grayed label for a switched-off section (OptionsTabs minor 19)
# 8a432870 LK-FP: a frame picker peeled from Aura Master (WidgetsFramePick minor 1)
# 3f6c5604 LK-135: the Lock frame preview sentence names the player's own content (OptionsComposeMaster minor 3)
# b517dfd6 LK-136: a perf capture names its client, and on Forever its whole player (Perf minor 19)
# a5e713a3 LK-137: a stock minimize mark and a fold helper (WidgetsHeader minor 5)
# 173ca1e1 LK-138: the sample "you" (Sim minor 9) and the kit's real-name check (revision 75)
git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit
#  LibKa0s/LibKa0s.xml              |   1 +
#  LibKa0s/OptionsComposeMaster.lua |   9 +-
#  LibKa0s/OptionsTabs.lua          |  34 +++-
#  LibKa0s/Perf.lua                 |  69 ++++++--
#  LibKa0s/Sim.lua                  |  53 +++++-
#  LibKa0s/SkinEUI.lua              |  25 ++-
#  LibKa0s/WidgetsFramePick.lua     | 368 +++++++++++++++++++++++++++++++++++++++
#  LibKa0s/WidgetsHeader.lua        | 255 ++++++++++++++++++++++++++-
#  testkit/README.md                |  27 ++-
#  testkit/framework.lua            |   6 +-
#  testkit/real_name.lua            | 229 ++++++++++++++++++++++++
#  11 files changed, 1047 insertions(+), 29 deletions(-)
```

One tag in the range, v1.132.0 itself.

## 3b / 3c. Actual version and per-file minor delta

The 3c loop over the tag's `LibKa0s/LibKa0s.xml`, printing only files whose constant differs:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR = 4` | 5 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | 5 |
| `WidgetsFramePick.lua` | (new file) | `FRAMEPICK_MINOR = 1` |
| `OptionsTabs.lua` | `TABS_MINOR = 18` | 19 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 18 | 19 |
| `Sim.lua` | `LibKa0s-Sim-1.0`, 8 | 9 |

Every other file's constant here equals the tag's, so the claimed line and the bytes agree. One file is new (`WidgetsFramePick.lua`, loaded by `LibKa0s.xml` after `WidgetsDragPlace.lua`), no major is new, and no `NEEDS_*` floor rises (the tag's CHANGELOG v1.132.0 block, *Versions in this block*). No cross-major skew.

## 3d. Both diffs (before the copy)

```sh
diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s
#   LibKa0s.xml, OptionsComposeMaster.lua, OptionsTabs.lua, Perf.lua, Sim.lua, SkinEUI.lua,
#   WidgetsHeader.lua differ
#   Only in <scratch>/new/LibKa0s: WidgetsFramePick.lua
#   Only in <scratch>/new/LibKa0s/media/sounds: callout   (pruned, no `LibKa0s sounds:` line)
diff -rq <scratch>/new/LibKa0s libs/LibKa0s               # the same nine lines
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit
#   README.md, framework.lua differ; Only in <scratch>/new/testkit: real_name.lua
diff -rq <scratch>/new/testkit tests/_kit                 # the same three lines
```

Content and byte diffs agree: no line-ending drift. No `Only in libs/LibKa0s` and no `Only in tests/_kit` line: nothing removed upstream. Nothing under `media/icons` differs.

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -vE '(^|/)libs/' | grep -vE '(^|/)tests/'
```

21 majors looked up: Bus, Compat, Core (2), DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim, Skin (3), Slash, Toast, Tooltip, Widgets. The same set as at v1.131.1, with no new lookup site. Every moved file belongs to a major this addon consumes: **Options** (OptionsTabs 19, OptionsComposeMaster 3), **Widgets** (WidgetsHeader 5, WidgetsFramePick 1), **Skin** (SkinEUI 5), **Perf** 19 and **Sim** 9.

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua   # 75 and 74
```

Kit revision 74 -> 75 (`real_name.lua`: `Kit.REAL_NAME`, `Kit.guardRealName`, `Kit.assertNoRealName`). Both payloads move together in Step 4 (the pairing rule, kit revision 11 or later with LibKa0s v1.9.0 or later).

## 3g. Contract delta

The majors to read are the moved ones this addon looks up: Options, Widgets, Skin, Perf and Sim. Each CHANGELOG v1.132.0 section's *What a consumer owes* says "nothing at the re-vendor" beyond re-pins:

- **OptionsTabs 19** (LK-TABS): a tab's optional `muted` field. Opt-in; a tab without it draws as before.
- **OptionsComposeMaster 3** (LK-135): the `lockIsPreview` Lock frame tooltip sentence changes. This addon composes no `lockIsPreview` row (`grep -rn "lockIsPreview\|placeholder content" --include='*.lua' --include='*.md' . --exclude-dir=libs --exclude-dir=_kit --exclude-dir=revendor` finds none in code, tests or `docs/smoke-tests.md`), so nothing re-pins.
- **WidgetsHeader 5** (LK-137): `W.Fold` and `spec.minimize` on HeaderButtons. No window carries the mark until its host passes `spec.minimize`; this addon passes none.
- **WidgetsFramePick 1** (LK-FP): a new file. This addon's tests load library files from `LibKa0s.xml` (`tests/loader.lua`, `Loader.xmlFiles`), never by name, so the new file joins the load with no edit. No suite stubs the Widgets table by name.
- **SkinEUI 5** (LK-EUI): `S.Checkbox`'s `borderInset` under EllesmereUI. This addon passes no `borderInset`.
- **Perf 19** (LK-136): a capture's report and start ack gain a `client:` context line. No suite here counts those lines or matches a `who:` line (`grep -rnE "who:|client:|FormatReport" tests/*.lua` finds none).
- **Sim 9** (LK-138): `SAMPLE_YOU`, `SampleYou`, `SampleYouAs`, lib-level and additive. No suite stubs the Sim library table by name.

```sh
grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit   # nothing
```

This addon supplies no `__Attach*` host member.

### Blockers

None.

## 3h. Unrecorded vendored tags

The listing prints `v1.131.1`: the hotfix sweep `5cb04aa` (RV-1311) vendored it without a bundle. Recorded in the span bundle `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`, written in this run.

## 3i. Icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md   # 48:LibKa0s icons: all (icon browser).
```

Kept as is (decided by the run: the icon browser offers the whole catalog), the next non-blank line under the provenance line. `media/icons` is identical at both tags, so no icon arrives or leaves. The prune keeps every icon and removes the call-out sound files the whole copy brings back (no `LibKa0s sounds:` line), as at v1.131.1. No README provenance line.

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'   # nothing
grep -rn '__releaseChrome' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .   # nothing
```

None, and no dead stub mirror.

## Pins and doc lines to move

- Tests: no suite pins a minor or `KIT_VERSION` (`grep -rnE 'MODULES\.|KIT_VERSION' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .`: only `tests/run.lua:138`, which publishes `Kit.VERSION` and pins nothing). The m1-adoption-notes "Every addon" list is otherwise clear here: no test loads library files by name, no Widgets or Sim table stub, no Perf line count, no `lockIsPreview` comparison.
- Docs stating the bundled version as current: `CLAUDE.md:47`, `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:302` and `:304`, `docs/module-map.md:5`; the kit revision in `docs/testing.md:39`.
