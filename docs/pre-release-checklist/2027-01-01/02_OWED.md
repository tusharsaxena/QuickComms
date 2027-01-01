# Quick Comms: owed before the release, 2027-01-01

No smoke row blocks: the owner passed every open one on 2027-01-01. The in-game capture (B11) is waived for this release.

## The owner, a decision

- The version: 2.3.0 is proposed, see 03_VERSION.md.
- Warnings to read: W1 (235 smoke checks from before 2.2.0 still have no cleared result), W2 (4 enhancements), W3 (screenshots),
  W6 (QC-51, Low, its work built).

## A command

- B18: the debug check is older than e72e4936 (modules/AutoThank.lua). `/dev-copilot:wow-debug-coverage`, which
  `/dev-copilot:wow-pre-release` runs.
- B13: docs/ARCHITECTURE.md:421, `tests/test_autothank.lua` is 1179 lines, not 1176. `/dev-copilot:sync-docs`, then commit.
- B4: the commit gate of CLAUDE.md at HEAD, not run this time. This checklist runs it when it may run suites. The battery still
  holds and need not be repeated while only docs change.
- W3, optional: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, only on a ready record and the owner's yes.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist with `after-bump`.
