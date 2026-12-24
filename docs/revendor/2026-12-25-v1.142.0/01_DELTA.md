Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of Ka0sAddonsCommonTasks' pre-release remediation round 2 (branch
`feat/2026-12-25-pre-release-remediation-2`). A non-interactive run: the owner pre-approved taking the
pre-release check's remediations; payload only, no new surface adopted, no GitHub issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`; the provenance
line at the parent of the v1.141.0 roll (`ded820d`) named v1.140.1. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).

The last commit touching either payload is `35963e9` (v1.140.1); `ded820d` rolled the line to v1.141.0
with no loaded file changed (only Forever-only files moved, all pruned here). `diff -rq` of both
payloads against `git archive v1.141.0 LibKa0s testkit` showed only `Only in <extract>` lines for the
eight pruned Forever files and the `media/sounds/` pack: payload-matches, a provenance-only roll.
Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 19 commits, c5579668 .. 5c3c73b7 (PIL-COV-LK / PIL-BLD-LK: the library's settings coverage pass)
    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit tools
    -> Callout.lua 53, CalloutSettings.lua 22, Feed.lua 8, FeedInput.lua 12, FeedModel.lua 7,
       Toast.lua 59, WaypointArrow.lua 25, WaypointArrowSettings.lua 17 (8 files, +177 -26)

The tag is pushed (`git ls-remote --tags origin v1.142.0` prints `fbbd6953`), commit `5c3c73b7`.

## 3b. Actual version

Line and bytes agreed before the copy (every `LibKa0s.xml` file at its v1.141.0 minor).

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Toast.lua` | `MINOR = 5` | `MINOR = 6` |
| `Feed.lua` | `MINOR = 5` | `MINOR = 6` |
| `FeedModel.lua` | `MODEL_MINOR = 9` | `MODEL_MINOR = 10` |
| `FeedInput.lua` | `INPUT_MINOR = 3` | `INPUT_MINOR = 4` |
| `Callout.lua` | `MINOR = 8` | `MINOR = 9` |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 7` | `SETTINGS_MINOR = 8` |
| `WaypointArrow.lua` | `MINOR = 5` | `MINOR = 6` |
| `WaypointArrowSettings.lua` | `SETTINGS_MINOR = 3` | `SETTINGS_MINOR = 4` |

Every other file unchanged. No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` and `diff -rq` of both payloads
against the v1.142.0 extract: empty. After the prune the only differences are `Only in <extract>`
lines for the eight Forever files and the `media/sounds/` pack.

## 3e. Consumption

Of the four moved majors this addon looks up only `LibKa0s-Toast-1.0` (`core/ToastSetup.lua:13`, the
auto-thank toast seam; tests: `tests/run.lua:148`, `tests/test_surface_parity.lua:165-183`).
`LibKa0s-Callout-1.0`, `LibKa0s-Feed-1.0` and `LibKa0s-WaypointArrow-1.0` have no lookup outside
`libs/` (their bytes ride along unused).

## 3f. Kit revision

81 at both tags; the testkit is byte-identical.

## 3g. Contract delta

`docs/api/Toast/version-6-docs.md:32` adds the instance member `SetAlpha(a)` (returns the applied
alpha, `libs/LibKa0s/Toast.lua:686-690`), and `:52` states "A degradation stub gains `SetAlpha`
(answering `1`)". The addon's degraded stub `NS.ToastStub` is pinned against a live toast by
`tests/test_surface_parity.lua:165`, which went red after the copy (`SetAlpha is missing (live:
function)`).

**Blockers: one, fixed in this commit.** `core/ToastSetup.lua` `NS.ToastStub` gains
`SetAlpha = function() return 1 end`. This is surface parity for the degraded path, not adoption: the
live toast's opacity is still the library default (1) because the addon passes no `d.alpha`.

No `__Attach*` site in addon code. Callout, Feed and WaypointArrow: not consumed, so no contract read.

## 3h. Unrecorded tags

None (v1.141.0 recorded in `2026-12-24-v1.141.0`).

## 3i / 3j / 3k. Declarations

`LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` kept; no `LibKa0s sounds:` line. The
prune (`lua <extract>/tools/prune-icons.lua .`) removed no icon, 362 sound files and the eight Forever
files (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`,
`GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). `QuickComms.toc:35`
lists only `libs\LibKa0s\LibKa0s.xml`, unchanged. No whole-catalog icon test; no `__releaseChrome`
mirror. README icon credits unchanged (all three sets still ship).
