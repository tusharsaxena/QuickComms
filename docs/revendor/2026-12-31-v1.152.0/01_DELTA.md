# Delta: LibKa0s v1.151.1 -> v1.152.0

Item SB-SET of the save box run (Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`), after the owner's ruling of
2026-12-31 that a settings page keeps plain text boxes. The payload comes from the `v1.152.0` tag (`91c9a84e`), which was
local on this day. If it moves before it is pushed, this is a refresh (`06_REFRESH_1.md`).

## Base

`CLAUDE.md` named v1.151.1, and the newest bundle (`2026-12-31-v1.151.1`) ends there. No base needs correcting.

## Per-file minors

| File | Old | New |
|---|---|---|
| `Options.lua` | 45 | 46 |
| `OptionsWidgets.lua` | 51 | 52 |
| `OptionsSaveBox.lua` | 2 | removed |
| `WidgetsSaveBox.lua` | 2 | 3 |
| `LibKa0s.xml` | | no longer loads `OptionsSaveBox.lua` |

Every other payload file is byte for byte the tag's, before and after. The test kit stays at revision 84, unchanged.

## Contract changes under the majors this addon looks up

- **`O.SaveBox`, `O.SaveBoxState`, `O.DropSaveDrafts`, `row.saveBox` and `row.draftKey` are gone.** The two key-level
  boxes of the When tab go back to their code of before, the Name and offset rows lose their draft key, the position resets
  and the profile handler drop no drafts, and the callout editor's *Name* needs no `saveBox = false`.
- **A text row is AceGUI's own box again**: Enter or its Okay button stores, and a refresh shows the stored text.
- **`W.SaveBox`** (`WidgetsSaveBox` 3) stays, for an addon's own windows. No window of this addon uses it.

## Declarations

The icons and forever lines are kept. The payload keeps exactly the files it had but `OptionsSaveBox.lua`: the ten Forever
files and the undeclared voice packs stay out.
