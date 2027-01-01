Delta: LibKa0s v1.150.0 -> v1.151.0

Item SB-QC-01 of the save box run (Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`). The payload comes from
`git -C ../LibKa0s archive v1.151.0 LibKa0s testkit tools` (`ac03634a`). The tag was local on this day:
`git -C ../LibKa0s ls-remote --tags origin v1.151.0` prints nothing. If it moves before it is pushed, this is a refresh
(`06_REFRESH_1.md`).

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.150.0, and the newest bundle (`2026-12-30-v1.150.0`) ends at v1.150.0. No span
bundle is owed and no base needs correcting.

## Payload before the copy

`diff -rq --strip-trailing-cr` of the v1.150.0 tag against `libs/LibKa0s/`: only the ten Forever files and
`media/sounds/callout` are missing here, which the declarations leave out. `diff -rq` of its `testkit/` against
`tests/_kit/`: empty. Nothing had forked.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.150.0 v1.151.0 -- LibKa0s testkit tools` names five files.

| File | Old | New |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` | 49 | 50 |
| `OptionsSaveBox.lua` | new | 1 |
| `WidgetsSaveBox.lua` | new | 1 |
| `LibKa0s.xml` | | loads the two new files |

The test kit stays at revision 84, byte for byte.

## Contract changes under the majors this addon looks up

`LibKa0s-Options-1.0` and `LibKa0s-Widgets-1.0` are both looked up here.

- **A `dialogControl = "EditBox"` row is a save box.** Drawn as one here: *Name* on the Groups, Pad and Dial pages,
  *X offset* and *Y offset* on the Pad and Dial pages, *Whisper text* on Auto-thank, and *Name* in the callout editor.
  The callout, group icon and parent rows carry the same control and are never drawn through it.
- **The callout editor's *Name* row becomes a save box too**, though that editor is a draft with its own Save. See
  `02_CANDIDATES.md`.
- **A row's `set` now says whether it stored.** `settings/OptionsSetup.lua`'s `set` answers
  `LibKa0s-Schema-1.0`'s true or false, and the offsets' `SetOffset` answers true or false. Nothing to change.
- **`d.get` of a parent path** answers the settings table for `thank`. For `group`, `pad` and `dial` it answers nil (the
  member is the seam's root, and the library never answers a root), so those rows need a `draftKey` to keep their
  unsaved text through a redraw. So do the two offset rows, which have no path.
- **A refused row's text stays in the box**, where the refresh put the stored value back before.

## Blockers, fixed in this commit

- **A profile change, copy or reset owes `O.DropSaveDrafts()`.** `core/QuickComms.lua`'s `reloadProfile` calls it first.
  Case: `tests/test_profile.lua`.
- **The library-absent stub** lacked the three new members, and `tests/test_surface_parity.lua` said so. `SaveBox` and
  `SaveBoxState` answer nil, `DropSaveDrafts` does nothing.

No suite pins an Options or OptionsWidgets minor. `tests/loader.lua` reads its load list from `LibKa0s.xml`, so it needed
no new name.

## Declarations

- **Icons:** `all (icon browser).` kept. The save box's check mark is `confirm`, which ships.
- **Sounds:** no line, so no voice pack ships.
- **Forever:** `no.` kept.
