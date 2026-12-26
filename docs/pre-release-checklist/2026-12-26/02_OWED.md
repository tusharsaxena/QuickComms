# Quick Comms: owed before the release, 2026-12-26

## The owner, in game

- B11 (waived for this release by the lead's extension of the owner's 2026-12-26 waiver): a later in-game capture by
  performance-§7 covering the combat edge (enter combat with a test mode or Preview as on), since 1ad3663 changed
  modules/Surfaces.lua `S.Request` on the PLAYER_REGEN_DISABLED path. Recorded with `/dev-copilot:wow-perf-analysis`.

## The owner, a decision

- Confirm the version: 2.1.1 proposed (patch), see 03_VERSION.md.
- Confirm the B11 waiver extended to Quick Comms (not one of the nine addons the owner named).
- Read the warnings: W1 (238 older smoke checks not cleared, by theme in 01_CHECKLIST.md), W2 (5 open
  enhancements: #12, #10, #9, #7, #5), W3 (screenshots from 2026-12-13, older than 309c34de, da057911, 3c82a478).

## A command

- W3 (optional): `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B4 (the four-suite battery), B12 (the version named everywhere) and B15 (the test and sim re-look):
  `/dev-copilot:bump-version 2.1.1`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` once the bump commit is on master and pushed
  (releasing-§4 step 6), then a re-run of this check.
