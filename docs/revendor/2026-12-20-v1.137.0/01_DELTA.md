Delta: LibKa0s v1.135.0 -> v1.137.0

# 01 — Delta

The QuickComms re-vendor of the perf/loads/windows run (Ka0sAddonsCommonTasks
`docs/2026-12-19-PERF_LOADS_WINDOWS/`, item PL-RV-QuickComms, addendum `M4_REVENDOR_STEP.md`), on
`feat/2026-12-19-perf-loads-windows`. LibKa0s v1.137.0 (`3a37d229`) is a **local** tag on the library's
run branch, not pushed (`git -C ../LibKa0s ls-remote --tags origin v1.137.0` prints nothing). Non-interactive:
the run's plan decides the adoptions (all v1.137.0 surfaces are adopted in PL-R-QuickComms, steps 2-3 of
this run's item), so there is no interview and no GitHub issue.

Payload taken from the tag, never the working tree:

```sh
git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools | tar -x -C <scratch>/new
```

`<scratch>/new/tools/prune-icons.lua` is present, so the declaration and the prune apply.

## Step 0 — pre-flight (this addon only)

Newest single-tag bundle `docs/revendor/2026-12-16-v1.135.0/`, line 1 `Delta: LibKa0s v1.134.0 -> v1.135.0`.
Its re-vendor commit `ccc45fc` (R8B-RV1) has a parent whose provenance line names v1.134.0
(`git show ccc45fc^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: `ok`, no base
correction. (The roster-wide table is the run's business; each PL-RV item checks its own addon.)

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).
git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit
# ccc45fc R8B-RV1: re-vendor LibKa0s v1.135.0, standard v2.134.0
```

The two agree, and the payload matches the library at v1.135.0
(`git -C ../LibKa0s archive v1.135.0 LibKa0s testkit | tar -x -C <scratch>/claimed`; `diff -rq` shows only
`Only in <scratch>/claimed/LibKa0s/media/sounds: callout`, the sound carve-out: no `LibKa0s sounds:` line
means none). Base: **v1.135.0**. v1.136.0 was never vendored here; the range below covers it.

```sh
git -C ../LibKa0s log --oneline v1.135.0..v1.137.0 | wc -l     # 41
git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 | tail -1
# 207 files changed, 365644 insertions(+), 747 deletions(-)
```

## 3b. Actual version

The vendored minors equal v1.135.0's for every file (3c's `old:` column); claim and fact agree.

## 3c. Per-file minor delta (files that moved; every other file unchanged)

```sh
for f in $(git -C ../LibKa0s show v1.137.0:LibKa0s/LibKa0s.xml | grep -oE 'file="[^"]+\.lua"' | cut -d'"' -f2); do ... done
```

| File | old | new |
|---|---|---|
| Stepper.lua | (new) | MINOR 1 (new major LibKa0s-Stepper-1.0) |
| ForeverDB.lua | 6 | 8 |
| ForeverDBCreatures.lua | (new) | CREATURES_MINOR 2 |
| ForeverDBLoad.lua | (new) | LOAD_MINOR 1 |
| VerdictScore.lua | 1 | 3 |
| VerdictGear.lua | 2 | 4 |
| FeedPreview.lua | 3 | 4 |
| Skin.lua | 19 | 20 |
| Widgets.lua | 33 | 34 |
| WidgetsSearchBox.lua | (new) | SEARCH_MINOR 1 |
| WidgetsLoading.lua | (new) | LOADING_MINOR 1 |
| WidgetsVirtualList.lua | (new) | VLIST_MINOR 1 |
| DebugLog.lua | 25 | 26 |
| DebugLogDiagnostics.lua | 17 | 18 |
| DebugLogTiming.lua | (new) | TIMING_MINOR 1 |
| Options.lua | 41 | 42 |
| OptionsTabbed.lua | 3 | 4 |
| OptionsScroll.lua | 13 | 14 |
| OptionsSkinPicker.lua | 14 | 15 |
| OptionsSkinPickerQueue.lua | 3 | 4 |
| OptionsMedia.lua | 5 | 6 |
| IconBrowserSources.lua | 1 | 2 |
| IconBrowser.lua | 5 | 6 |

No file is behind: no cross-major skew.

## 3d. Diffs

Before the copy the content diff against the tag is the delta itself (the files above plus their
documents). After the copy, before the prune: see `05_SUMMARY.md` (both payloads content-clean).

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '^\./libs/' | grep -v '^\./tests/'
```

Bus, Compat, Role (core/Compat.lua), Core, DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media,
Perf, Pool, Skin, Toast, Tooltip, Widgets (core/*Setup.lua), Sim (modules/AutoThank_Toast.lua,
modules/Preview.lua), Skin (modules/Library_Migrate.lua), Options (settings/OptionsSetup.lua), Core
(settings/SchemaMembers.lua), Schema (settings/SchemaSetup.lua), Slash (settings/Slash.lua).
Not consumed: ForeverDB, Verdict, Feed, Stepper (new), Callout, Charts, Export, Item, Recipes,
GatherNodes, WaypointArrow.

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua
# new: Kit.VERSION = 78   vendored: Kit.VERSION = 76
```

Both payloads move together in one commit (the pairing rule: library v1.9.0+ needs kit 11+; satisfied by
construction).

## 3g. Contract delta (moved majors this addon consumes: Skin, Widgets, DebugLog, Options, IconBrowser)

No `__Attach*` site in this addon (`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit` prints nothing). Contract changes under unchanged signatures, from the tag's
`CHANGELOG.md` v1.137.0 block ("What a consumer owes"):

- **Widgets 34 / SearchBox debounce (PL-LK-X2).** `W.SearchBox` `onChange` waits 0.15 s after a typed key.
  QuickComms builds no `W.SearchBox` of its own (`grep -rn SearchBox core modules settings` is empty), so
  nothing in the addon moves.
- **IconBrowser 6 on the search box (PL-LK-X2).** The browser's AceGUI search box is replaced by the
  library's EditBox search box; its magnifier and clear mark now paint the search box's `icon.tint`.
  The changelog names this addon: "Quick Comms' `tests/test_skin_windows.lua`" pinned the magnifier's
  `log.tag` / mark's `ib.markGray`. **Blocker** for the suite (not the addon code): fixed in the re-vendor
  commit, see Blockers.
- **Skin 20 (PL-LK-X3).** `Skin:Repaint` paints shown frames only; hidden ones on show. The addon calls no
  `Skin:Repaint` itself; suites that read a hidden frame's paint after a switch are found by the gate.
- **Options 42 / OptionsTabbed 4 (X-1), OptionsScroll 14 / OptionsMedia 6 (X-7), OptionsSkinPicker 15 /
  Queue 4 (X-8), DebugLog 26 (X-9 `CancelReport`, stub parity), DebugLogTiming (new).** Additive or
  stub-parity only; a degraded DebugLog/Options stub checked by `Kit.assertSurfaceParity` gains
  `CancelReport` / `ViewSwitch` / `ForgetTabs`.
- **Kit 78:** `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` joins `tests/run.lua` (the suite
  inventory goes red without it).

### Blockers

Recorded as found; each fixed in the re-vendor commit only as far as needed for green (listed in
`05_SUMMARY.md`).

1. `tests/test_skin_windows.lua:590` — the browser's search glyph test pinned `log.tag` / `ib.markGray`
   paint on the hand-drawn magnifier and mark (changelog v1.137.0, PL-LK-X2, "What a consumer owes").
   Under IconBrowser 6 the box is `lib.SearchBox`, panel-scoped: its magnifier is the box's own gray
   `{0.7, 0.7, 0.72}` while the addon's settings panel is ignored (QuickComms' default) and `icon.tint`
   once skinned (WidgetsSearchBox.lua `tintSearchIcon`, Widgets.lua `panelOff`). The case is rewritten
   to that contract.
2. `tests/run.lua` suite list — kit 78's `test_foreverdb_loads` added.
3. Found at the first gate after the copy: the DebugLog degradation stub (`core/DebugLogSetup.lua`)
   lacked `CancelReport`, `OpenTimer`, `TimingNote`, `Timings`, `TimingSection`, `WatchLongFrames`;
   the Options helpers stub (`settings/OptionsSetup.lua`) lacked `ViewSwitch`, `ForgetTabs`
   (`Kit.assertSurfaceParity`). Stub members added, each a no-op (CancelReport answers 0, OpenTimer a
   timer that measures nothing, ViewSwitch runs its function).
4. Found at the first gate: the stand-down suites (`tests/test_disabled.lua` x10,
   `tests/test_surfaces.lua` "[review 2] disabled mid-combat") counted an extra
   `PLAYER_ENTERING_WORLD` registration: LibKa0s-ForeverDB-1.0's load scheduler frame (`__loadFrame`,
   made at file load, `libs/LibKa0s/ForeverDBLoad.lua:300-308`) and LibKa0s-Stepper-1.0's idle frame
   (`__idleFrame`) hear PEW until it first fires. `tests/run.lua` `settleSkinLogin` now delivers that
   PEW to both library frames, as it already delivered PLAYER_LOGIN to the skin's retry frame (the
   AbsorbTracker precedent in this run). No addon code changed.

## 3h. Unrecorded vendored tags

```sh
# the span listing (horizon 2026-10-22) -> vendored.txt vs recorded.txt
grep -vxF -f recorded.txt vendored.txt     # (empty)
```

Empty: no span bundle.

## 3i. Icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md
# 49:LibKa0s icons: all (icon browser).
```

Kept, directly under the provenance line. `all` makes the icon prune a no-op; no `LibKa0s sounds:` line,
so the prune removes every voice pack (sounds are opt-in; QuickComms plays none of the library's packs).

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'    # (empty)
```

None.
