Status: closed
Lenses: coverage, layout, words

# Settings review: plan

The decisions D-1 to D-17 of `03_PROPOSAL.md` are saved as questions in `docs/pre-release-checklist/attempt.json`, one per decision. Nothing is built before each has an answer.

## Rulings

All on 2026-12-31, from the owner's answers in the attempt file.

- D-1 to D-5 and D-7 to D-16: yes, as recommended.
- D-17: yes. The main session reports UP-1 and UP-2 on LibKa0s, and nothing changes here.
- D-6: later. The owner answered *leave*, so the one-row sections stay and are not asked again unless they change.

## Final layout

The proposal's target panel, with D-6 left as it was. Each count is rows by section.

| Page | Tab | Sections after |
|---|---|---|
| General | Behavior | Sending 7, Pads and dials 5 |
| Auto-thank | General | *Enable auto-thank* unheaded, Thank button 2, Toast 3 and the *Reset toast position* button |
| Auto-thank | Filter | Where 9 (4 on Forever), Casters and buffs 4 |

Every other tab keeps its sections and rows.

## Claude's calls

- Range and step of each new slider, and the exact words within the glossary.
- Pad and Dial share one question for the Icons tab, because both tabs come from `settings/SchemaIcons.lua`.
- The wording commits are two, not one per tab. D-7 and D-16 have row files of their own. The rows of D-8 to D-15 sit in one schema list that is finished in one place, so they went together.
- A composed glow color says "Needs Show glow." but stays live, because options-ui-§17 keeps a color pair live.
- One row changed beyond the list: the hub border's *Use the skin's color* now says it takes the thickness too.
- Byte, widget and line ceilings in `tests/perf.lua` were re-pinned for the new rows and words, each explained there. No time budget moved.
- D-10 covers five Pad tabs, because the same three wording findings run through them.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 to SC-4 | yes | settings/AutoThank.lua, modules/AutoThank_Toast.lua, defaults/Profile.lua | tests/test_settings_review.lua | SREV-1 to SREV-3 | done | 5c879c0a |
| D-2 | SC-5, SC-6 | yes | settings/AutoThank.lua, modules/AutoThank.lua, defaults/Profile.lua | tests/test_settings_review.lua | SREV-4, SREV-5 | done | 44c81e25 |
| D-3 | SC-7, SC-8 | yes | core/MediaSetup.lua, settings/SchemaRows.lua, modules/Pad.lua, modules/Dial.lua | tests/test_settings_review.lua | SREV-6, SREV-7 | done | 86ae38e8 |
| D-4 | SC-9 | yes | modules/Pad_Render.lua, modules/Dial_Render.lua, settings/SchemaRows.lua | tests/test_settings_review.lua | SREV-8 | done | 5c054fe6 |
| D-5 | SC-10 | yes, fixed | docs/settings-panel.md | none | none | done | d564dc42 |
| D-6 | SL-1 | later | none | none | none | left | none |
| D-7 | SR-1, SR-4, SR-5 | yes | settings/SchemaRows.lua, settings/Panel.lua | tests/test_settings_review.lua | SREV-11 | done | ffde05bf |
| D-8 | SR-1, SR-6 | yes | settings/SchemaMembers.lua, settings/Groups.lua, settings/Schema.lua | tests/test_settings_review.lua | SREV-11 | done | f485a02e |
| D-9 | SR-1, SR-7, SR-8 | yes | settings/SchemaMembers.lua | tests/test_settings_review.lua | SREV-10 | done | f485a02e |
| D-10 | SR-1 to SR-3, SR-9 to SR-12, SR-25 | yes | settings/SchemaMembers.lua, settings/Editors.lua | tests/test_settings_review.lua | SREV-11, SREV-12 | done | f485a02e |
| D-11 | SR-1, SR-2, SR-13 to SR-16 | yes | settings/SchemaIcons.lua | tests/test_settings_review.lua | SREV-10, SREV-12 | done | f485a02e |
| D-12 | SR-1, SR-2, SR-17 | yes | settings/SchemaMembers.lua | tests/test_settings_review.lua | SREV-12 | done | f485a02e |
| D-13 | SR-1 to SR-3, SR-18 to SR-20, SR-25 | yes | settings/SchemaMembers.lua | tests/test_settings_review.lua | SREV-11, SREV-12 | done | f485a02e |
| D-14 | SR-1 to SR-3, SR-21, SR-22 | yes | settings/SchemaMembers.lua | tests/test_settings_review.lua | SREV-11, SREV-12 | done | f485a02e |
| D-15 | SR-1 to SR-3 | yes | settings/SchemaMembers.lua | tests/test_settings_review.lua | SREV-11, SREV-12 | done | f485a02e |
| D-16 | SR-1, SR-23, SR-24 | yes | settings/AutoThank.lua | tests/test_settings_review.lua | SREV-9 | done | ffde05bf |
| D-17 | UP-1, UP-2 | yes | none here | none | none | handed off | handed to the main session |
