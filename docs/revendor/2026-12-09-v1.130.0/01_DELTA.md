Delta: LibKa0s v1.129.0 -> v1.130.0

# 01 — Delta

The QuickComms re-vendor of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, the P4 follow-up the tag's CHANGELOG names), on `feat/2026-12-09-addon-polish`. LibKa0s v1.130.0 (`b59690cd`, tag pushed: `git -C ../LibKa0s ls-remote --tags origin v1.130.0` prints `aef8b29e… refs/tags/v1.130.0`). Written before the copy; the Blockers section was completed from the first gate after it, before the re-vendor commit.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools | tar -x -C <scratch>/new
```

## Step 0 — pre-flight (this addon)

Newest single-tag bundle `docs/revendor/2026-12-08-v1.129.0/`, line 1 `Delta: LibKa0s v1.124.1 -> v1.129.0`. The re-vendor commit `d1b15f5` (RV-QuickComms) has a parent whose provenance line names v1.124.1 (`git show d1b15f5^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: `ok`, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 47:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # d1b15f5 RV-QuickComms: re-vendor LibKa0s v1.129.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'
# Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md             # (none)
```

The two agree. Payload check against the claimed tag: `diff -rq` of `git archive v1.129.0 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` prints only `Only in <claimed>/LibKa0s/media/sounds: callout` (the call-out sounds the v1.129.0 prune removed); the kit matches exactly. Base: **v1.129.0**.

```sh
git -C ../LibKa0s log --oneline v1.129.0..v1.130.0 | wc -l    # 26 commits, 2 of them merges
git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 | tail -1     # 85 files changed, 82285 insertions(+), 1031 deletions(-)
```

One tag in the range, v1.130.0 itself.

## 3b / 3c. Actual version and per-file minor delta

The 3c loop over the tag's `LibKa0s/LibKa0s.xml` (113 files), printing only the files whose constant differs. Every other file's constant equals the tag's, so the claimed line and the bytes agree.

| File | Old | New |
|---|---|---|
| `Callout.lua` | `"LibKa0s-Callout-1.0", 7` | `8` |
| `WaypointArrow.lua` | `"LibKa0s-WaypointArrow-1.0", 3` | `4` |
| `Options.lua` | `"LibKa0s-Options-1.0", 40` | `41` |
| `OptionsWidgets.lua` | `WIDGETS_MINOR = 47` | `48` |
| `OptionsFlow.lua` | `FLOW_MINOR = 3` | `4` |
| `OptionsHeader.lua` | `HEADER_MINOR = 1` | `2` |
| `OptionsCompose.lua` | `COMPOSE_MINOR = 21` | `22` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 1` | `2` |
| `Sim.lua` | `"LibKa0s-Sim-1.0", 7` | `8` |
| `SimPanel.lua` | `SIM_PANEL_MINOR = 12` | `13` |
| `SimPanelRender.lua` | `RENDER_MINOR = 5` | `6` |

No file is new and none is removed; the tag's CHANGELOG block says "No payload file is added, no major is new, and no `NEEDS_*` floor rises". No file is behind: no cross-major skew. `Schema.lua` and `SimTimeline.lua` change in comments only, so their minors stay.

## 3d. Both diffs (before the copy)

```sh
diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s
#   the eleven moved files above, plus Schema.lua and SimTimeline.lua (comments);
#   Only in <scratch>/new/LibKa0s/media/sounds: callout   (pruned at v1.129.0, no `LibKa0s sounds:` line)
diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit
#   README.md, framework.lua, prose_lists.lua, prose_selftests.lua, secrets.lua differ
```

The byte diffs list the same files (14 and 5 lines): no line-ending drift. No `Only in libs/LibKa0s` and no `Only in tests/_kit` line: nothing removed upstream. Nothing under `media/icons` differs.

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '^./libs/' | grep -v '^./tests/'
```

21 majors looked up: Bus, Compat, Core (2), DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim, Skin (3), Slash, Toast, Tooltip, Widgets. The same set as at v1.129.0; no new lookup site. Of the moved majors this addon looks up **Options** (`settings/OptionsSetup.lua:11`) and **Sim** (`modules/AutoThank_Toast.lua:338`, for `Sim.SampleCrowd` alone). It looks up neither **Callout** nor **WaypointArrow** (class C, Step 5).

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua   # 73 and 72
```

Kit revision 72 -> 73 (LG-12, the secret installers reaching the mock env and `Kit.expose`; LG-13, `SKIPPED_DIRS` gaining `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`). Both payloads move together in Step 4 (the pairing rule, kit revision 11 or later with LibKa0s v1.9.0 or later). No suite here pins `KIT_VERSION`: `tests/run.lua:138` passes `Kit.VERSION` through.

## 3g. Contract delta

Majors read: Options and Sim (moved and consumed). The documents:

```sh
O=docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md
N=docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md
diff <(git -C ../LibKa0s show v1.129.0:$O) <(git -C ../LibKa0s show v1.130.0:$N)
git -C ../LibKa0s diff v1.129.0 v1.130.0 -- docs/api/Sim/version-7.3.12.5-docs.md
```

What moved under a surface that already existed, and what each means here:

- **OptionsFlow minor 4** (new doc lines 20-28, *a row with no subgroup after a subsection is reported*): a drawn row with no `subgroup` after a subsection in the same group now raises one `geterrorhandler` report per group per render. The page still draws as before. This is the class 3g exists for: no signature moves, and a page that drew fine under minor 3 raises a Lua error report under minor 4. Measured after the copy (Blockers, below).
- **OptionsComposeMaster minor 2** (new doc lines 79-86, and `testModePath` at new :4600-4602): the composed *Test mode* row declares `default = false`, so `RestoreAllDefaults` now calls the bound `set(false)`. The doc's rule: "The host's bound `set` takes a value". Here `settings/Schema.lua:48-51` binds `set = function(v) ... NS.Preview.SetTestMode(v and true or false) end`, and `modules/Preview.lua:47-49` returns early when the value is unchanged, so a reset while off does nothing and prints nothing. This addon also already passes `defaults = { ..., testMode = false }` (`settings/Panel.lua:54`), so the row's default does not change. Not a blocker.
- **OptionsCompose minor 22** (new doc lines 64-77, and :4521-4553): the *From skin* and *Use the skin's font / texture* tooltips name *the General page > Skin*. `grep -rn "Font outline setting\|this addon's Skin tab\|Outline and monochrome"` over the addon (bundles excluded) finds no test or smoke row quoting the old words. Not a blocker.
- **Options minor 41, OptionsWidgets 48, OptionsHeader 2**: additions (`O.RefuseInCombat`, `Section{ parent }`, `PageHeader{ layout }`); without the new field nothing differs. Step 5.
- **Sim 8** (`panel.close = "session"`) and the in-place correction of the 7.3.12.5 document (H5, H7, H8, C.11): this addon is not a Sim host. It reads `Sim.SampleCrowd` only (`modules/AutoThank_Toast.lua:337-345`), which neither moved, and no document here restates the Sim host contract (`grep -rln 'C\.11\|\bH7\b\|\bH8\b' docs/*.md` finds nothing).

```sh
grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit   # nothing
```

This addon supplies no `__Attach*` host member.

### Blockers

None from the documents. The first gate after the copy found one, of the stub-parity class (`testing-§8`), fixed in the re-vendor commit:

- `tests/test_surface_parity.lua`, the Options helpers stub: `RefuseInCombat is missing (live: function)` (Options minor 41). `settings/OptionsSetup.lua`'s library-absent branch gains `H.RefuseInCombat = function() return false end`: without the library there is no panel and no combat cover, so nothing is refused, which is what the live member answers out of combat. It is a real stub, not an ignore-set entry, because B1 calls it.

OptionsFlow minor 4's report, measured headless: a throwaway probe (never committed) set the mock's `geterrorhandler` to record, opened every settings sub-page (5) and drew every schema group of each as the active tab (19), and recorded **0** reports. The probe's control, a planted no-subgroup row after a subsection, recorded 1, so a zero is a measurement. The static walk over `Settings.Schema` names two rows, `pad.point` and `dial.point`, after a subsection in their group; both are drawn as the X/Y position rows under their own *Position* subgroup (`settings/Pads.lua:238-247`, `Ed.Scalar` drops the point row), so neither draws unheaded. Not a blocker.

## 3h. Unrecorded vendored tags

The Step 3h listing (horizon `2026-10-22`) prints nothing: every tag this addon vendored, v1.75.0 to v1.129.0, has a bundle. No span bundle.

## 3i. Icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md   # 48:LibKa0s icons: all (icon browser).
```

Kept as is, the next non-blank line under the provenance line. `media/icons` is identical at both tags, so no icon arrives or leaves. The prune keeps every icon and removes the call-out sound files the whole copy brings back (no `LibKa0s sounds:` line), as at v1.129.0.

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'   # nothing
```

None. No `__releaseChrome` mirror (`grep -rn '__releaseChrome' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .` finds nothing).

## Pins and doc lines to move

- Tests: no suite pins a moved minor or `KIT_VERSION` (`grep -rnE 'KIT_VERSION|Kit\.VERSION|MODULES|MINOR|__Attach|NEEDS_' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .`: only `tests/run.lua:138`). The harness loads the library through `LibKa0s.xml`.
- Docs stating the bundled version as current: `CLAUDE.md:47`, `docs/ARCHITECTURE.md:51`, `docs/known-limitations.md:302` and `:304`, `docs/module-map.md:5`.
