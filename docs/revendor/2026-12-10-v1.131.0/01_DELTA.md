Delta: LibKa0s v1.130.1 -> v1.131.0

# 01 — Delta

The QuickComms re-vendor of the 2026-12-10 perf findings remediation (item PF-RV-QC), on `feat/2026-12-10-perf-findings`. LibKa0s v1.131.0 (`1eb4f011`) is a **local** tag on the library's run branch, not pushed yet (`git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing). It is pushed only at the run's finalize, on the owner's go-ahead. Written before the copy.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools | tar -x -C <scratch>/new
```

`<scratch>/new/tools/prune-icons.lua` is present, so the declaration and the prune apply.

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-10-v1.130.1/`, line 1 `Delta: LibKa0s v1.130.0 -> v1.130.1`. The re-vendor commit `4646caa` (SF-RV: Re-vendor LibKa0s v1.130.1) has a parent whose provenance line names v1.130.0 (`git show 4646caa^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: `ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 4646caa SF-RV: Re-vendor LibKa0s v1.130.1
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1
git log --format='%h %s' 4646caa..HEAD -- libs/LibKa0s tests/_kit CLAUDE.md   # (none)
```

The two agree. Payload check against the claimed tag: `diff -rq` of `git archive v1.130.1 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` prints only `Only in <claimed>/LibKa0s/media/sounds: callout` (the call-out sounds the prune removes; there is no `LibKa0s sounds:` line). The kit matches exactly. Base: **v1.130.1**.

```sh
git -C ../LibKa0s log --oneline v1.130.1..v1.131.0
# 1eb4f011 PF-LK-03: v1.131.0's release record (bundle 20261210-150428, ANALYSIS, RESULTS row, release-notes line)
# 034cfdcb PF-LK-03: v1.131.0
# 7b1687f1 PF-LK-02: review fix, say plainly that the perfParent default is a claim a host must correct
# 889da520 PF-LK-04: review fix, a skin picker closed in combat settles the default only after combat
# 75db4188 PF-LK-04: a skin picker closed with no choice leaves the client's default skin
# 075790de PF-LK-02: TooltipBlock Guard passes perf.Note a parent so placement is observed
# 247cee3e PF-LK-01: Perf report says (no bucket fired) for an empty bucket table
git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit
#  LibKa0s/OptionsSkinPicker.lua      | 40 ++++++++++-----------
#  LibKa0s/OptionsSkinPickerQueue.lua | 74 +++++++++++++++++++++++++++++++++++---
#  LibKa0s/Perf.lua                   | 12 +++----
#  LibKa0s/TooltipBlock.lua           | 25 +++++++++----
#  4 files changed, 113 insertions(+), 38 deletions(-)
```

One tag in the range, v1.131.0 itself. The kit does not change.

## 3b / 3c. Actual version and per-file minor delta

The 3c loop over the tag's `LibKa0s/LibKa0s.xml`, printing only files whose constant differs:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `LibKa0s-TooltipBlock-1.0`, 2 | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 12` | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 2` | 3 |
| `Perf.lua` | `LibKa0s-Perf-1.0`, 17 | 18 |

Every other file's constant here equals the tag's, so the claimed line and the bytes agree. No file is new, no major is new, and no `NEEDS_*` floor rises (the tag's CHANGELOG v1.131.0 block, *Versions in this block*). No cross-major skew.

## 3d. Both diffs (before the copy)

```sh
diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s
#   OptionsSkinPicker.lua, OptionsSkinPickerQueue.lua, Perf.lua, TooltipBlock.lua differ
#   Only in <scratch>/new/LibKa0s/media/sounds: callout   (pruned, no `LibKa0s sounds:` line)
diff -rq <scratch>/new/LibKa0s libs/LibKa0s               # the same five lines
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit   # (empty)
diff -rq <scratch>/new/testkit tests/_kit                       # (empty)
```

Content and byte diffs agree: no line-ending drift. No `Only in libs/LibKa0s` and no `Only in tests/_kit` line: nothing removed upstream. Nothing under `media/icons` differs.

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -vE '(^|/)libs/' | grep -vE '(^|/)tests/'
```

21 majors looked up: Bus, Compat, Core (2), DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim, Skin (3), Slash, Toast, Tooltip, Widgets. The same set as at v1.130.1, with no new lookup site. Of the four files that moved, three belong to majors this addon consumes: **Perf** (Perf 18) and **Options** (OptionsSkinPicker 13, OptionsSkinPickerQueue 3). **TooltipBlock** is not looked up here (its tooltip block is Item Search's, Loot History's and Trade Craft's), so its move does not reach this addon.

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua   # 74 and 74
```

Kit revision 74 on both sides. Both payloads still move together in Step 4 (the pairing rule, kit revision 11 or later with LibKa0s v1.9.0 or later).

## 3g. Contract delta

The majors to read are the moved ones this addon looks up: Perf and Options.

```sh
git -C ../LibKa0s show v1.131.0:docs/api/Perf/version-18.1.1.14-docs.md | head -20
git -C ../LibKa0s show v1.131.0:docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md | head -40
```

- **Perf 18** (PF-LK-01): `P.FormatReport` prints `(no bucket fired)` under the bucket table's column header when the record's `buckets` is empty. No member, argument or record field moves. What a consumer owes: nothing in code; a host suite pinning an empty capture's report line count counts one more. No suite here pins one (`grep -rn 'FormatReport' tests --include='*.lua' | grep -v _kit` finds no line-count pin of an empty record).
- **OptionsSkinPicker 13 / OptionsSkinPickerQueue 3** (PF-LK-04): every close the player makes settles a store whose `spec.get` answers no skin on `Skin:DefaultSkin()`, applied and written through `spec.set`, after the put-back and before `onClose` (the Options document, lines 24-31). In combat the settle waits for the end of combat. A stored skin is left alone. What a consumer owes: nothing in code; "A host whose `get` already answers `DefaultSkin()` for an empty store sees no change."

This addon's `spec.get` is `NS.SkinChoice` (`core/SkinSetup.lua:357-361`), which answers `S.Get("skin.skin") or NS.DEFAULT_SKIN`, and the profile default `defaults/Profile.lua:70` is `skin = NS.DEFAULT_SKIN or "ka0s"`, where `NS.DEFAULT_SKIN` is `Skin:DefaultSkin()` (`core/SkinSetup.lua:125`). So `get` never answers no skin, the settle never fires here, and a first-run close already leaves the client's default worn and stored: WoW Forever on Forever, Ka0s Default on Retail. No `onClose` contract moved: `pickerClosed` (`core/SkinSetup.lua`) still runs once per player close and writes only `skin.pickerSeen`.

```sh
grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit   # nothing
```

This addon supplies no `__Attach*` host member.

### Blockers

None.

## 3h. Unrecorded vendored tags

The only payload or provenance commit since the newest bundle is the one it records (`4646caa`, v1.130.1), and the previous bundle's 3h listing was empty. Every tag this addon vendored, v1.75.0 to v1.130.1, has a bundle. No span bundle.

## 3i. Icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md   # 48:LibKa0s icons: all (icon browser).
```

Kept as is, the next non-blank line under the provenance line. `media/icons` is identical at both tags, so no icon arrives or leaves. The prune keeps every icon and removes the call-out sound files the whole copy brings back (no `LibKa0s sounds:` line), as at v1.130.1. No README provenance line.

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'   # nothing
grep -rn '__releaseChrome' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .   # nothing
```

None, and no dead stub mirror.

## Pins and doc lines to move

- Tests: no suite pins a minor or `KIT_VERSION` (`grep -rnE 'MODULES\.|KIT_VERSION' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .`: only `tests/run.lua:138`).
- Docs stating the bundled version as current: `CLAUDE.md:47`, `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:302` and `:304`, `docs/module-map.md:5`.
