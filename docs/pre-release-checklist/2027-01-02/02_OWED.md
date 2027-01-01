# Quick Comms: owed before the release, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

No smoke row blocks: the owner passed every open one on 2027-01-01. The in-game capture (B11) is waived for this release.

## The owner, a decision

- The version: 2.3.0 is proposed, see 03_VERSION.md.
- Warnings to read: W1 (235 smoke checks from before 2.2.0 still have no cleared result), W2 (4 enhancements), W3 (screenshots),
  W6 (QC-51, Low, its work built).

## A command

- W3, optional: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, which `/dev-copilot:wow-release` runs on the owner's yes.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist with `after-bump`.
