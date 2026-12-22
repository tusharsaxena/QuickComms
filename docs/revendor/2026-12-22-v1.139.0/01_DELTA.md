Delta: LibKa0s v1.138.0 -> v1.139.0

Recorded before the commit. The payload comes from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools | tar -x -C <scratch>/x` (tag commit `d4f23162`). The tag is **local only**; it is pushed at the run's finalize, with the owner's go-ahead. Run under Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/` (M2, item FU-RV-QuickComms, branch `feat/2026-12-22-ir-followups`), following `/dev-copilot:wow-revendor-libka0s` non-interactively: the run's `03_SPEC.md` §2.3 decides adoption, with no owner interview and no GitHub writes.

## Step 0 pre-flight (this addon's row)

```
QuickComms  2026-12-22-v1.138.0  base v1.137.0  vendored-before v1.137.0@cf2a198  ok
```

(`git show cf2a198^:CLAUDE.md` names v1.137.0; the bundle's line 1 names v1.137.0.) Base correction: none.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` -> `48:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).`; `git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit` -> `cf2a198 IR-RV-QuickComms: re-vendor LibKa0s v1.138.0`, whose CLAUDE.md names v1.138.0. They agree.
- Payload check against the claimed tag (`git -C ../LibKa0s archive v1.138.0 LibKa0s testkit`, then `diff -rq`): only the declared carve-outs differ (the seven Forever files under `forever: no`, and `media/sounds/callout` under no sounds line); the kit is clean. Base **v1.138.0**.
- Range: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0`, 9 commits (FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, three FU-LK-REL). `git -C ../LibKa0s diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit`: 9 files, all under `LibKa0s/`; `testkit/` and `media/` unchanged.

## 3b/3c Per-file minors

The spec's 3c loop over the tag's `LibKa0s/LibKa0s.xml` and `LibKa0s/LibKa0sForever.xml`. Old minors are the v1.138.0 payload's (3b: no claim/fact disagreement). Only files that moved:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | 4 | 5 |
| `TooltipBlockRoles.lua` | 1 | 2 |
| `WidgetsReorder.lua` | 8 | 9 |
| `WidgetsReorderPool.lua` | 1 | 2 |
| `WidgetsVirtualBand.lua` | 1 | 2 |
| `ExportWindow.lua` | 3 | 4 |
| `ExportChat.lua` | (new) | 1 |
| `OptionsTabbed.lua` | 5 | 6 |

No cross-major skew. No major is new; `ExportChat.lua` is a third file on the Export major, added to `LibKa0s.xml` after `ExportWindow.lua`.

## 3d Diffs

After `cp -r` of both payloads and before the prune: `diff -rq --strip-trailing-cr` and `diff -rq` against the v1.139.0 extract, both payloads, all four empty. No `Only in libs/LibKa0s` file (nothing removed upstream).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' core modules settings defaults locales`: Bus, Compat, Core, DebugLog, Env, Glow, IconBrowser, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim, Skin, Slash, Stepper, Toast, Tooltip, Widgets (unchanged). Of the moved majors the addon consumes **Widgets** (`W.ReorderList` through `NS.MakeReorderList`, `core/WidgetsSetup.lua:181`) and **Options** (OptionsTabbed). It does not look up TooltipBlock or Export.

## 3f Kit revision

`Kit.VERSION` 81 -> 81 (`tests/_kit/framework.lua:20`, the tag's `testkit/framework.lua:20`). The kit did not move; both payloads still travel together in one commit (the pairing rule), satisfied by the whole-folder copy.

## 3g Contract delta → Blockers

`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs --exclude-dir=_kit .`: no host site. From the tag's `CHANGELOG.md` v1.139.0 "What a consumer owes" paragraphs (all four say "Nothing in code"), one is red under the new payload and fixed in the re-vendor commit:

1. **Options stub parity** (FU-LK-KEEP, OptionsTabbed 6; `LibKa0s/docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md:24` `O.KeepOwn`, `:30` `O.KeepDefer`). Red on both kit profiles: `parity: the Options helpers stub carries the whole live surface` ("KeepDefer is missing (live: function); KeepOwn is missing (live: function)"). Fix: `settings/OptionsSetup.lua`'s library-absent stub gains `H.KeepOwn` (answers false, records nothing) and `H.KeepDefer` (answers a `part` that just runs the fill, a no-op `done`, and false), the shapes the live ones answer outside a recorded draw (`libs/LibKa0s/OptionsTabbed.lua:795`, `:845`).

The remaining owes do not apply: no suite pins a moved minor, a `MODULES` set or `KIT_VERSION`; no harness hand-types the Export file list; no TooltipBlock or Export stub. The VirtualBand, ReorderPool and Reorder changes are opt-in or internal, and the addon's two `ReorderList` sites (`settings/Editors.lua:351`, and the What-it-sends table) drag exactly as before (`docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md:79`: "A list that passes none of the new options is minor 1's").

## 3h Span

The audit's listing (vendored tags since the store's horizon, against recorded bundles): empty; every vendored tag through v1.138.0 has its bundle. No span bundle.

## 3i Declarations

- Icons, kept: `LibKa0s icons: all (icon browser).` (CLAUDE.md:49). The prune keeps every icon.
- Sounds: no line (none), unchanged; the prune removes the 362 callout sound files the copy brought (untracked; never committed).
- Forever, kept: `LibKa0s forever: no.` (CLAUDE.md:50); the prune removes `LibKa0sForever.xml` and the six files it lists, as at v1.138.0. `QuickComms.toc:35` lists only `libs\LibKa0s\LibKa0s.xml`.
- No provenance split needed.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`: nothing. The addon declares `all`, so no blocker either way.
