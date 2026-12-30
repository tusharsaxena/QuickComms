# 04 — Technical design

Nothing here changes what a player sees. No SavedVariables step, no library change.

## QC-39: the second diagnostics form

- **Before:** the disabled suite dispatches `diagnostics` alone.
- **After:** `tests/test_disabled.lua`'s "disabled 4" case also dispatches `debug diagnostics` and asserts that
  no refusal is printed and that the report runs. Add a `red under` comment (gate the `debug` handler on
  `IsStoodDown`).
- **Risk:** none; `docs/test-cases.md` is regenerated only if a case is added rather than extended.

## QC-45: `## Fixed by design`

- **Before:** `docs/settings-panel.md` ends in the dial's animation section.
- **After:** its last section is `## Fixed by design`, one table with the columns Element, Where, Fixed value, Why,
  Re-open when, Ruled. Seed it only with choices already ruled and written down in the repository. The rest
  comes from the first `/dev-copilot:wow-settings` coverage run.
- **Risk:** inventing reasons. A row with no ruling on record stays out.

## QC-46: doc drift

- **Before / after:** the table in `03_EVIDENCE.md` E6; each right-hand cell is the new text. The hub's major table
  gains Compat, Role, Sim and Stepper and its count becomes 22. `DEPENDENCIES.md` says the two files are not
  shipped, because of `LibKa0s forever: no.`
- **Ordering:** after QC-47, since a peel moves the file sizes. Do not edit inside a vendored quirks block;
  `docs/midnight-quirks.md:383` is below it.

## QC-47: the watch list

- **Before:** ten files accepted for three or more release runs; three owed splits.
- **After:** `modules/Library.lua`'s seeding and restore functions move to `modules/Library_Seed.lua`; the kept-tab
  cases of `tests/test_page_groups.lua` move to `tests/test_page_groups_kept.lua`; the token cases of
  `tests/test_callout_popup.lua` move to `tests/test_callout_popup_tokens.lua`. The other nine accepted entries
  read "already tracked as QC-47", owner the maintainer.
- **Risk:** `Library_Seed.lua` must load after `Library.lua` and stay part of the one registry writer
  `docs/ARCHITECTURE.md` names. Existing suites pin the behavior. The Disposition column is the one part of
  `RESULTS.md` a person edits.

## QC-48: fades outside the library

- **Before:** the dial, the toast and the popup's close go around the fader with no register row.
- **After:** one row in `## Documented deviations`, citing `standalone-windows` and #134. Reasons: the dial is opened
  by a secure snippet and has its own animations; the toast card belongs to LibKa0s-Toast-1.0, whose timer hides
  it; a modal's Cancel is not delayed, as with the library's own browser and picker. Trigger: LibKa0s-Toast
  gaining a fade, or the client letting insecure code fade a secure header. The comment at
  `modules/AutoThank_Toast.lua:165` says instead that the library's toast does not route through its fader.
- **Alternative:** close the popup with `NS.FadeHide(Pop.catcher)` and leave it out of the row.

## QC-49: the Zoom default

- **Before:** the owner's 2026-12-22 ruling is only in a re-vendor bundle.
- **After:** a register row citing `skinning-§11`: Zoom's default and slider minimum stay 0 because the same setting
  crops glyphs and raid markers; game icons are floored at 0.08 when drawn. Decided 2026-12-22. Trigger: Zoom
  being split so that it reaches game icons only.
- **Alternative:** raise the default to 0.08. Glyphs and markers would then be cropped and stored profiles would
  need a migration.
