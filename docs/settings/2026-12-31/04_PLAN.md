Status: closed
Lenses: coverage, layout, words

# Settings review: plan

The two decisions of `03_PROPOSAL.md` are saved as questions in `docs/pre-release-checklist/attempt.json`. Nothing is built before each has an answer.

## Rulings

The owner took every recommendation of the second list on 2026-12-31.

| Decision | Ruling | Date |
|---|---|---|
| D-1, Sparkle size becomes Sparkle scale | yes, as recommended | 2026-12-31 |
| D-2, the library's dependent tails (UP-3) | yes, as recommended: report it on LibKa0s | 2026-12-31 |

## Final layout

As `01_INVENTORY.md` lists it. Neither decision moves a row.

## Claude's calls

- The standard's v2.154.0 is not published, so its save box section was not reviewed against, though the boxes already follow it.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SR-1 | yes | `settings/SchemaIcons.lua`, `locales/enUS_Settings.lua` | `tests/test_settings_review.lua`, [SR-1] | SREV-15 | done | this commit |
| D-2 | UP-3 | yes | none here | none | none | handed off to the main session, for LibKa0s | none |
