Delta: LibKa0s v1.151.0 -> v1.151.1

The libka0s step of a pre-release run, 2026-12-31. The payload comes from
`git -C ../LibKa0s archive v1.151.1 LibKa0s testkit tools` (`9c695040`). The tag was local on this day:
`git -C ../LibKa0s ls-remote --tags origin v1.151.1` prints nothing. If it moves before it is pushed, this is a refresh
(`06_REFRESH_1.md`).

## Base

`grep -n '[Bb]undles' CLAUDE.md` named v1.151.0, and so did it at the last commit that touched either payload:

```sh
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)                       # 3a5651f
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'    # v1.151.0
```

The newest bundle before this one, `2026-12-31-v1.151.0`, states base v1.150.0, and `git show 3a5651f^:CLAUDE.md` agrees.
The tags this addon vendored minus the tags its bundles record is empty (52 of 52), so no span bundle is owed.

## Payload before the copy

`diff -rq` of the v1.151.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the ten Forever files and
`media/sounds/callout` are missing here, which the declarations leave out. Nothing had forked.

## Per-file minors

| File | Old | New |
|---|---|---|
| `Options.lua` | 44 | 45 |
| `OptionsWidgets.lua` | 50 | 51 |
| `OptionsSaveBox.lua` | 1 | 2 |
| `WidgetsSaveBox.lua` | 1 | 2 |

Every other file is at its v1.151.0 minor. No payload file is new.

## Test kit

`grep -n 'Kit.VERSION'` in `framework.lua`: revision 84 on both sides, byte for byte the same. Both payloads were copied.

## Contract changes under the majors this addon looks up

`LibKa0s-Options-1.0` and `LibKa0s-Widgets-1.0` are both looked up here. Read from
`docs/api/Options/version-45.5.51.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.2-docs.md` against the version before it.

- **`applyDefault` answers exactly `false` for a row it left alone**, so that a page's Defaults keeps that row's unsaved
  text. `settings/OptionsSetup.lua:171` hands over `LibKa0s-Schema-1.0`'s own `ApplyDefault`, and the library-absent
  copy in `settings/SchemaSetup.lua:177` mirrors it: both already answer `false`. Nothing to change.
- **`O.DropSaveDrafts(rows)` forgets by place** (the `draftKey`) and no longer by path alone. The one caller with rows,
  `Ed.DropOffsets` (`settings/Editors.lua:267`), names the member in each row's `draftKey`. Nothing to change.
- **A page's Defaults keeps the text of a row it did not write.** A group's, pad's and dial's *Name* has no default, so
  text typed there now stays, where v1.151.0 dropped it.

## Blockers

None. No suite here pins one of the four minors, and none walks `media/icons`. No member was added, so the
library-absent stub owes nothing.

## Declarations

- **Icons:** `all (icon browser).` kept.
- **Sounds:** no line, so no voice pack ships.
- **Forever:** `no.` kept. No TOC line names `LibKa0sForever.xml` (`grep -n LibKa0s *.toc`: line 35 loads `LibKa0s.xml`),
  and the only `ForeverDB` hits outside `libs/` are the test harness's own (`tests/run.lua:116,120`).
