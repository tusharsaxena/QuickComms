Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of Ka0sAddonsCommonTasks' pre-release remediation run (branch
`feat/2026-12-24-pre-release-remediation`). A non-interactive run: the owner pre-approved taking the
command's own recommendations; no GitHub issue filed by this run.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`; the provenance
line at the parent of the v1.140.1 re-vendor commit (`35963e9`) named v1.140.0. Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).

Before the copy, `diff -rq` of both payloads against `git archive v1.140.1 LibKa0s testkit` showed only
`Only in <extract>` lines for the pruned Forever files and sound pack (payload-matches). Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC: v1.141.0's release record (...)
       e26471e9 LK-TOY-REL: v1.141.0
       efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel its band trigger named (ForeverDBSpots 1, key 11.4.3.1)
    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDB.lua | 313 +-, LibKa0s/ForeverDBSpots.lua | 324 + (new), LibKa0s/LibKa0sForever.xml | 1 +

The tag is pushed (`git ls-remote --tags origin v1.141.0` prints `10822a12`), commit `93ce128f`.

## 3b. Actual version

Line and bytes agreed before the copy (every `LibKa0s.xml` file at its v1.140.1 minor).

## 3c. Per-file minor delta

Every file `LibKa0s.xml` loads: unchanged. The only moved files are Forever-only (`LibKa0sForever.xml`):

| File | old | new |
|---|---|---|
| `ForeverDB.lua` | `MINOR = 10` (pruned here) | `MINOR = 11` (pruned here) |
| `ForeverDBSpots.lua` | (new) | `SPOTS_MINOR = 1` (pruned here) |

No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` of both payloads against the
v1.141.0 extract: empty. After the prune the only differences are `Only in <extract>` lines for the
eight Forever files and the `media/sounds/` pack.

## 3e. Consumption

No lookup of `LibKa0s-ForeverDB-1.0` outside `tests/run.lua:116-120`, which only names its
`__loadFrame` among the library idle frames to exclude. Nothing else moved.

## 3f. Kit revision

81 at both tags; the testkit is byte-identical.

## 3g. Contract delta

Only ForeverDB moved, and this addon neither looks it up nor loads it (`forever: no`). No `__Attach*`
site touches it. **Blockers: none.**

## 3h. Unrecorded tags

None.

## 3i / 3j / 3k. Declarations

`LibKa0s icons: all (icon browser).` and `LibKa0s forever: no.` kept; no `LibKa0s sounds:` line. The
code check (`grep -rnE 'ForeverDB|Recipes|GatherNodes' --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit`) finds only the `tests/run.lua` idle-frame exclusion, so `no` is right. The prune
removed no icon, 362 sound files and the eight Forever files (`ForeverDB.lua`, `ForeverDBCreatures.lua`,
`ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`,
`RecipesForever.lua`). The TOC (`QuickComms.toc:35`) lists only `libs\LibKa0s\LibKa0s.xml`, unchanged.
No whole-catalog icon test; no `__releaseChrome` mirror.
