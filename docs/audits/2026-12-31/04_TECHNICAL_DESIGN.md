# 04 — Technical design

Nothing here changes what a player sees. No SavedVariables step, no library change. The six recurring designs
are the ones the owner accepted on 2026-12-31, with today's figures.

## QC-50: no login timer while disabled

- **Before:** a login with the addon switched off still arms the skin picker's two-second timer, which can store the
  "skin notice seen" marker.
- **After:** `NS.ScheduleSkinPicker` (`core/SkinSetup.lua:669`) returns first when `NS.IsStoodDown()` is true.
  `tests/test_disabled.lua`'s "disabled 7" also asserts an empty `m.__timers()` and, with the notice claimed by another
  addon, no `skinNotice` write after `m.__fireTimers()`, with a `red under` comment naming the removed check.
- **Same as today:** turning the addon on later in the session shows the picker at the next login, not at once.
- **Risk:** the marker is no longer recorded in a disabled session. If another addon showed the notice in such a session,
  this addon may show it once more the first time it runs enabled and asks before the others. That is one extra
  picker window, once per account.
- **Docs:** `docs/skins.md:151-152` becomes true as written.

## QC-39: the second diagnostics form

- **Before:** the disabled suite dispatches `diagnostics` alone.
- **After:** `tests/test_disabled.lua`'s "disabled 4" case also dispatches `debug diagnostics` and asserts that
  no refusal is printed and that the report runs, with a `red under` comment.

## QC-45: `## Fixed by design`

- **Before:** `docs/settings-panel.md` ends in the dial's animation section.
- **After:** its last section is `## Fixed by design`, one table with the columns Element, Where, Fixed value, Why,
  Re-open when, Ruled, seeded with choices already ruled and written down. `docs/settings/2026-12-30/` and its
  answered rulings are now a source.
- **Risk:** inventing reasons. A row with no ruling on record stays out.

## QC-46: doc drift

- **Before / after:** the table in `03_EVIDENCE.md` E6; each right-hand cell is the new text. The hub's major table
  gains Compat, Role, Sim and Stepper and its count becomes 22. The version is v1.151.1, not the v1.150.0 the
  previous bundle named.
- **Ordering:** after QC-47, since a peel moves the file sizes. Do not edit inside a vendored quirks block;
  `docs/midnight-quirks.md:383` is below it.

## QC-47: the watch list

- **Before:** ten files accepted for three or more release runs; three owed splits.
- **After:** `modules/Library.lua`'s seeding and restore functions move to `modules/Library_Seed.lua`; the kept-tab
  cases of `tests/test_page_groups.lua` move to `tests/test_page_groups_kept.lua`; the token cases of
  `tests/test_callout_popup.lua` move to `tests/test_callout_popup_tokens.lua`. The other nine accepted entries
  read "already tracked as QC-47", owner the maintainer.
- **Risk:** `Library_Seed.lua` must load after `Library.lua` and stay part of the one registry writer
  `docs/ARCHITECTURE.md` names. Existing suites pin the behavior.

## QC-48: fades outside the library

- **Before:** the dial, the toast and the popup's close go around the fader with no register row.
- **After:** one row in `## Documented deviations`, citing `standalone-windows` and #134. Reasons: the dial is opened
  by a secure snippet and has its own animations; the toast card belongs to LibKa0s-Toast-1.0, whose timer hides
  it; a modal's Cancel is not delayed, as with the library's own browser and picker. Trigger: LibKa0s-Toast
  gaining a fade, or the client letting insecure code fade a secure header. The comment at
  `modules/AutoThank_Toast.lua:165` says instead that the library's toast does not route through its fader.

## QC-49: the Zoom default

- **Before:** the owner's 2026-12-22 ruling is only in a re-vendor bundle.
- **After:** a register row citing `skinning-§11`: Zoom's default and slider minimum stay 0 because the same setting
  crops glyphs and raid markers; game icons are floored at 0.08 when drawn. Decided 2026-12-22. Trigger: Zoom
  being split so that it reaches game icons only.
