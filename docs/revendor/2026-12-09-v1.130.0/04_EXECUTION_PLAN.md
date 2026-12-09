# 04 — Execution plan (LibKa0s v1.129.0 -> v1.130.0)

One commit per adopted candidate, after the re-vendor commit, each behind a characterization test and the full gate (`ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` green; no non-vendored file over 1500 lines; `docs/test-cases.md` and the README badge moved with the count; eol per `git check-attr`). Commit subjects start `LG: `.

| # | Files | Characterization first | The assertion that proves it | Commit |
|---|---|---|---|---|
| B1 | `settings/Editors.lua`, `settings/Panel.lua`, `settings/Groups.lua`, `tests/test_editors.lua`, `tests/test_schema.lua` | a delete accepted out of combat runs once; Reset all accepted out of combat resets (green before and after) | in combat, the press shows no popup, and a popup opened before the pull and accepted in it writes nothing, with the library's one notice; `/qc resetall`'s own popup is not the panel's and keeps its rule (red before) | `49c9128` |
| B4 | `settings/Panel.lua`, `tests/test_master.lua` | Reset all ends test mode (green before and after) | the composed Test mode row carries `default == false` with no host `defaults.testMode`; a reset while off calls nothing and prints nothing (red under an OptionsComposeMaster before minor 2 with the host override gone) | `e1b3357` |
| B3 | `modules/AutoThank_Toast.lua`, `tests/test_autothank_testmode.lua`, `tests/test_sample_names.lua`, `docs/smoke-tests.md` | the real toast's line is exactly `%s buffed you with %s` (green before and after) | the sample's label line leads with the localized TEST MODE in the preview color; a real toast offered while test mode is on carries no tag (red before) | `3d89d1d` |
| B2 | `settings/Groups.lua`, `tests/test_page_groups.lua` | the band draws the picker, New group and the preview toggle in one Flow block with the band's widths (green before and after) | the builder's block is the library's (`PageHeader` called with `layout = "Flow"`, no host `SimpleGroup` acquired), and a pick redraw does not release the block whose callback ran (red before) | `6730a59` |

Player-visible changes get a smoke row or an amended step, `Result:` left blank: B1 (the combat refusal of a delete and of Reset all), B3 (THANK-15's sample line). B2 and B4 draw the same pixels.
