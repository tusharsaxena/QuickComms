Delta: LibKa0s v1.139.1 -> v1.140.0

Item LN-RV-QuickComms of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: the re-vendor that carries
LN-LK-01 (the load-time announcer, Stepper 2). A non-interactive run: no adoption interview, no GitHub
issue filed. The announcer is adopted by four named addons only (Item Search, TradeCraft, Loot History,
Drop Watcher); this addon is not one of them.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.1/01_DELTA.md` line 1 states `v1.139.0 -> v1.139.1`; the provenance
line at the parent of the v1.139.1 re-vendor commit named v1.139.0. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.1 (MIT).

The last payload commit's CLAUDE.md names v1.139.1 (a later SD-FU docs commit left the line alone).
Before the copy, `diff -rq --strip-trailing-cr` against `git archive v1.140.0 LibKa0s testkit` showed
only `Stepper.lua` differing plus the pruned files. Base: **v1.139.1**.

    git -C ../LibKa0s log --oneline v1.139.1..v1.140.0
    -> 2aebed8f LN-LK-REC: v1.140.0's release record (...)
       afe69995 LN-LK-REL: v1.140.0
       2025ef26 LN-LK-01: the load-time announcer (Stepper 2, ForeverDBLoad 3, ForeverDBCreatures 4, Recipes 4)
    git -C ../LibKa0s diff --stat v1.139.1 v1.140.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDBCreatures.lua, ForeverDBLoad.lua, Recipes.lua, Stepper.lua (4 files)

The tag is local only (`v1.140.0`, commit `2aebed8f`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.139.1's (Stepper 1). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 1` | `MINOR = 2` |
| `ForeverDBCreatures.lua` | `CREATURES_MINOR = 3` | `CREATURES_MINOR = 4` (Forever payload, pruned here) |
| `ForeverDBLoad.lua` | `LOAD_MINOR = 2` | `LOAD_MINOR = 3` (Forever payload, pruned here) |
| `Recipes.lua` | `MINOR = 3` | `MINOR = 4` (Forever payload, pruned here) |

Every other file is byte-identical. No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` of both payloads against the extract:
empty. The prune (`lua tools/prune-icons.lua` from the tag) then cut the payload to the declarations
(see 3i). After the prune the only differences are `Only in <extract>` lines for pruned files.

## 3e. Consumption

The surfaces rebuild runs on a `LibKa0s-Stepper-1.0` stepper (`modules/Surfaces.lua:752`, `getStepper` at `:922`); it passes no `announce` field, so it is never announced. `tests/run.lua:119-120` excludes the library idle frames (`__idleFrame`, `__loadFrame`); no minor is pinned. No host code looks up ForeverDB or Recipes.

**One perf ceiling moved (re-pinned in the re-vendor commit).** `lua tests/perf.lua` went red on the copy: `firstBuildRequest frame OVER bytes=7392/7300`, on both kit profiles. On a detached `master` worktree (removed after) the same scenario measured `bytes=7048/7300 ok` twice, so the over is the delta, not pre-existing: Stepper 2's `New` builds two more closures (`announceEnd`, `announceDrop`) and two more run fields (`announced`, `paused`), 344 bytes on the frame the surfaces' stepper is first made. Per the ceilings rule at the head of `tests/perf.lua` (larger profile plus about 2%, rounded up), `firstBuildRequest` bytes 7300 -> 7600, with a comment line naming the reason. No count moved.

## 3f. Kit revision

81 at both tags; the testkit is byte-identical and the payloads move together.

## 3g. Contract delta

`docs/api/Stepper/version-2-docs.md`: `Stepper.Announce` and the descriptor's optional `announce`
and `host` fields are additive; `st:Stats()` gains `paused`. Nothing prints until a host registers.
No `__Attach*` site touches Stepper. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

The `LibKa0s icons: all (icon browser).` line and `LibKa0s forever: no.` kept; no `LibKa0s sounds:` line (sounds none). The prune removed no icon, all 362 sound files and the seven Forever files. No suite pins Stepper 1, ForeverDBCreatures 3, ForeverDBLoad 2 or Recipes 3, and no Stepper stub is
checked by `Kit.assertSurfaceParity`, so no minor pin moved (the one perf ceiling re-pin is in 3e).
