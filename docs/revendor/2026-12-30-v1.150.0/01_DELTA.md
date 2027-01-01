Delta: LibKa0s v1.149.0 -> v1.150.0

The libka0s step of a pre-release run, 2026-12-30.

## Base

`CLAUDE.md`'s provenance line named v1.149.0, and so did it at the last commit that touched either payload:

```sh
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)                       # 113e4bd
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'    # v1.149.0
```

The newest bundle before this one, `2026-12-29-v1.149.0`, states base v1.148.0, and `git show 113e4bd^:CLAUDE.md` agrees.
The tags this addon vendored minus the tags its bundles record is empty (50 of 50), so no span bundle is owed.

## Payload before the copy

`diff -rq` of the v1.149.0 tag against `libs/LibKa0s/` and `tests/_kit/`, with and without `--strip-trailing-cr`: only the
ten Forever files and `media/sounds/callout` are missing here, which the declarations leave out. Nothing had forked.

## Per-file minors

`diff -rq` of the two tags' `LibKa0s/` names one file. Every other file is byte for byte the same.

| File | Old | New |
|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 |

It is pruned here under `forever: no`, so `libs/LibKa0s/` does not change in this re-vendor.

## Test kit

`grep -n 'Kit.VERSION'` in `framework.lua`: revision 83 to 84. `degradation.lua` holds a ForeverDB stub's `RecipeTaught`
to nil. Both payloads move together, so the kit pairing rule holds.

## Contract changes under the majors this addon looks up

None. The one major that moved is `LibKa0s-ForeverDB-1.0`, and this addon does not look it up:

```sh
grep -rnE 'ForeverDB|Recipes|GatherNodes' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit   # tests/run.lua:116,120 only
```

Those two hits are the test harness's own list of library frames, not a read of a Forever member.

## Blockers

None. No suite here pins `KIT_VERSION` or a minor that moved (`tests/run.lua:161` reads the kit's own value), and none
walks `media/icons`.

## Declarations

- **Icons:** `all (icon browser).` kept. The player picks among the whole catalog in the icon browser
  (`core/IconBrowserSetup.lua`, `settings/IconBrowser.lua`).
- **Sounds:** no line, so no voice pack ships.
- **Forever:** `no.` kept. No TOC line names `LibKa0sForever.xml` (`grep -n LibKa0s *.toc`: line 35 loads `LibKa0s.xml`).
