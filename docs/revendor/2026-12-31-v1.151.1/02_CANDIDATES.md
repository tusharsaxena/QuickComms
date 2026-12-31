# Candidates: LibKa0s v1.151.0 -> v1.151.1

## A. Delivered by the re-vendor

- **The green look lasts its two seconds through a redraw** (`WidgetsSaveBox` 2). It shows on a key level and on a group's,
  pad's or dial's *Name*, whose save draws the page again on the next frame.
- **A page's Defaults forgets only what it reset** (`Options` 45, `OptionsSaveBox` 2).
- **A refresh that changes nothing makes no garbage** in a text box (`OptionsSaveBox` 2).

## B. Host change required

- **`row.saveBox = false`** (`OptionsWidgets` 51; the library's `docs/adoption-prompt.md`, *Options*, v1.151.1) on the
  callout editor's *Name*, in place of the plain box `settings/CalloutPopup.lua` makes itself. It replaces about fifteen
  lines the addon owns. Files: `settings/CalloutPopup.lua`, `tests/test_save_boxes.lua`, `docs/settings-panel.md`.

## C. Whole modules

None is new in this range.

## Seen, not offered

`Ed.DropOffsets` (`settings/Editors.lua:267`) still passes the drawn offset rows beside the ones it builds. At v1.151.0 a
box on screen was found by its row; now it is found by its member, so that second loop and `drawnOffsets` do nothing more.
They are harmless.
