# Quick Comms: owed before the release, 2026-12-26

No blocker is open: every blocker is pass or n/a, and B11 is waived by the owner for this release.

## The owner, in game

- B11 (waived by the owner for this release, "Waive B11 for QuickComms too", 2026-12-26): a later in-game capture by
  performance-§7 covering the combat edge (enter combat with a test mode or Preview as on), since 1ad3663 changed
  modules/Surfaces.lua `S.Request` on the PLAYER_REGEN_DISABLED path. Recorded with `/dev-copilot:wow-perf-analysis`.
  It does not hold this release.

## The owner, a decision

- The tag: `2.2.0-release` on master's head, only on the owner's ask (releasing-§4 step 8), after this record commit
  is pushed on the owner's ask.
- Read the warnings: W1 (238 older smoke checks not cleared, by theme in 01_CHECKLIST.md), W2 (5 open
  enhancements: #12, #10, #9, #7, #5), W3 (screenshots from 2026-12-13, older than 309c34de, da057911, 3c82a478).

## A command

- W3 (optional): `/dev-copilot:wow-screenshot-showcase`.
