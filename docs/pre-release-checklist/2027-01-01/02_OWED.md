# Quick Comms: owed before the release, 2027-01-01

## The owner, in game

- An in-game capture (B11), by performance-§7, recorded with `/dev-copilot:wow-perf-analysis`. What needs it: the `UNIT_AURA`
  handler in modules/AutoThank.lua, with core/Compat.lua `AuraCaster`, and the tooltip fills in modules/Pad_Render.lua and
  modules/Dial_Render.lua. Use `/qc perf` in the open world with auto-thank on, somewhere buffs come and go, and hover some pad
  buttons and dial slices. The bucket to read is `thankAura`. B11 is one of the two blockers the owner may waive instead,
  with a reason.
- Smoke rows (B8), 31:

- PAD-9 (docs/smoke-tests.md:402), pad growth direction (renamed row): blank; id line changed since the tag. The Result opens with a date ("2026-10-21, pass ..."), which the standard reads as blank, and the run is older than the new label
- PAD-37 (docs/smoke-tests.md:667), an empty pad under Preview as: blank; new since the tag
- DIAL-26 (docs/smoke-tests.md:1456), the slice spacing (renamed row): blank; id line changed since the tag. The Result opens with a date ("2026-10-21, pass ..."), which the standard reads as blank, and the run is older than the new label
- BUTTON-2 (docs/smoke-tests.md:1697), the button glow (renamed row): blank; id line changed since the tag. The Result opens with a date ("2026-10-21, pass ..."), which the standard reads as blank, and the run is older than the new label
- SKIN-38 (docs/smoke-tests.md:2623), a login with the addon off leaves the skin notice alone: blank; new since the tag
- FOREVER-29 (docs/smoke-tests.md:3078), Hyjal Summit and The Barrow Deeps, on WoW Forever: blank; new since the tag
- FADE-12 (docs/smoke-tests.md:3886), Tool window scale names the five windows: blank; new since the tag
- SREV-1 (docs/smoke-tests.md:4140), settings review: blank; new since the tag
- SREV-2 (docs/smoke-tests.md:4141), settings review: blank; new since the tag
- SREV-3 (docs/smoke-tests.md:4142), settings review: blank; new since the tag
- SREV-4 (docs/smoke-tests.md:4143), settings review: blank; new since the tag
- SREV-5 (docs/smoke-tests.md:4144), settings review: blank; new since the tag
- SREV-6 (docs/smoke-tests.md:4145), settings review: blank; new since the tag
- SREV-7 (docs/smoke-tests.md:4146), settings review: blank; new since the tag
- SREV-8 (docs/smoke-tests.md:4147), settings review: blank; new since the tag
- SREV-9 (docs/smoke-tests.md:4148), settings review: blank; new since the tag
- SREV-10 (docs/smoke-tests.md:4149), settings review: blank; new since the tag
- SREV-11 (docs/smoke-tests.md:4150), settings review: blank; new since the tag
- SREV-12 (docs/smoke-tests.md:4151), settings review: blank; new since the tag
- SREV-13 (docs/smoke-tests.md:4152), settings review: blank; new since the tag
- SREV-14 (docs/smoke-tests.md:4153), settings review: blank; new since the tag
- SREV-15 (docs/smoke-tests.md:4154), settings review: blank; new since the tag
- SREV-16 (docs/smoke-tests.md:4155), settings review: blank; new since the tag
- DBG-1 (docs/smoke-tests.md:4173), debug trace: blank; new since the tag
- DBG-2 (docs/smoke-tests.md:4174), debug trace: blank; new since the tag
- DBG-3 (docs/smoke-tests.md:4175), debug trace: blank; new since the tag
- DBG-4 (docs/smoke-tests.md:4176), debug trace: blank; new since the tag
- DBG-5 (docs/smoke-tests.md:4177), debug trace: blank; new since the tag
- DBG-6 (docs/smoke-tests.md:4178), debug trace: blank; new since the tag
- DBG-7 (docs/smoke-tests.md:4179), debug trace: blank; new since the tag
- DBG-8 (docs/smoke-tests.md:4180), debug trace: blank; new since the tag

- REL-LOAD-1 (B7), docs/smoke-tests.md:4186: load this build on Retail and on WoW Forever, at login and after `/reload`.
  The results on file are from 2026-12-25, before 2.2.0 was tagged. Do it last, on the final build.

## The owner, a decision

- DEAD:modules/AutoThank.lua:Accept (modules/AutoThank.lua:85): Should the auto-thank helper Accept be removed now that only tests call it, and the three comments that still name it be corrected? Recommended: Leave it for this release: no player would notice, and the change touches Lua, so the release tests would have to run again. A leave clears the docs check (B13).
- The version: 2.3.0 is proposed, see 03_VERSION.md.
- Warnings to read: W1 (235 older smoke checks), W2 (5 enhancements; #10 looks built), W3 (screenshots), W6 (QC-51, Low, its work built).

## A command

- B13, if the answer is yes: `/dev-copilot:wow-pre-release` again. Its fixes step removes `AT.Accept` and corrects the
  comments, then the battery runs again.
- W3, optional: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, only on a ready record and the owner's yes.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist with `after-bump`.
