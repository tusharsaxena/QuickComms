# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. Options 43 to 44, OptionsWidgets 49 to 50, OptionsSaveBox 1 and
  WidgetsSaveBox 1 new. Test kit 84, unchanged.
- **Blockers, fixed:** unsaved text dropped on a profile change, copy and reset; three members on the library-absent stub.
- **Adopted:** `O.SaveBox` on Lowest and Highest key level; `row.draftKey` on the three Name rows and the four offset rows.
- **Exempt:** the callout editor's Name. The library draws every text row as a save box and has no way for a row to say
  no, so `settings/CalloutPopup.lua` makes that box itself, as it already made Text and Macro.
- **Declined:** nothing.
- **Declarations:** icons and forever lines kept. No TOC line and no README credit changed.
- **Owed in game:** SAVE-1 to SAVE-6, and LAYOUT-6 reworded.
- **Open upstream:** the tag is local until the run's merge. Three notes for the library:
  - a save whose host draws its page again on the next frame loses the green seconds, because the library carries them to
    the new box only when the redraw happens inside the save;
  - `O.RestoreDefaults(page)` drops the unsaved text of that page's rows on every member whose tab body is kept, not only
    on the member the page shows;
  - a row has no way to say it is not a save box.
