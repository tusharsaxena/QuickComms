# Candidates: LibKa0s v1.150.0 -> v1.151.0

One, and it was decided before the re-vendor (standard v2.154.0, options-ui-§36; the owner's ruling of 2026-12-31).

- **`O.SaveBox`** (OptionsSaveBox 1; `docs/api/Options/version-44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1-docs.md`)
  for the one kind of box a page makes itself and stores: *Lowest key level* and *Highest key level* on a group's When tab
  (`settings/Groups_When.lua`).

`row.draftKey` for the rows whose path does not name their member: *Name* on the three editor pages
(`settings/SchemaMembers.lua`) and the two offsets (`settings/Editors.lua` `Ed.PositionRows`).

`W.SaveBox` has no use here: no window of this addon's own holds a one-line text box.

## Not save boxes

| Box | Why |
|---|---|
| *Name* in the callout editor (`settings/CalloutPopup.lua`) | the editor is a draft whose own Save commits everything |
| *Text* and *Macro* there | the same, and they are multi-line |
| *Add an instance*, *a battleground*, *an arena*, *a character* (`O.IdList`) | the library's id box, with its own Add |
| the icon browser's search | nothing is stored |
| the Wowhead address window (`W.CopyWindow`) | a copy box |
| the Profiles page's *New* | AceDBOptions' own page |
