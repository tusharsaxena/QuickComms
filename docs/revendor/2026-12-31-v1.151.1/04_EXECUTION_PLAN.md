# Execution plan: LibKa0s v1.151.0 -> v1.151.1

1. **The re-vendor.** Both payloads whole, the undeclared voice packs and the Forever files pruned, the provenance line,
   `docs/settings-panel.md` on the green look and on Defaults, and SAVE-7. Assertions first, in `tests/test_save_boxes.lua`:
   the green is on the new box after the save's own redraw, and a pad's Defaults keeps a typed *Name*.
2. **`saveBox = false`.** `draftRows` sets it on the editor's *Name* row, `renderFields` draws the row with
   `h.RenderField(ctx, rows.name, first, h.BUTTON_PAIR_REL)`, and `nameBox` and its header note go. The case that holds
   the box as it was (`the callout editor's Name is a plain box, stored by the editor's own Save`) was there before the
   change and is unchanged but for its comment; without the field it goes red. The source sweep beside it no longer
   exempts this file, which makes no EditBox of its own now.
