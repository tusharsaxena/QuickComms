# Quick Comms: owed before the release, 2026-12-31

## The owner, in game

- REL-LOAD-1 (B7), docs/smoke-tests.md:4092: load this build on Retail and on WoW Forever, at login and after `/reload`.
  The results on file are from 2026-12-25, before 2.2.0 was tagged. Do it last, on the final build.
- FADE-12 (B8), docs/smoke-tests.md:3850: blank, new since the tag. The Tool window scale tooltip names the five windows, on both clients.

## The owner, a decision

Open questions, with the recommendation of the step that asked:

- QC-39 (tests/test_disabled.lua:121): Should the disabled-state test also run `/qc debug diagnostics` (plan step 3, slash-commands-§7 and debug-logging-§14, MUST, Low)? Recommended: Yes: a one-line test change, nothing changes in game.
- QC-45 (docs/settings-panel.md:1013): Should docs/settings-panel.md get the required closing section `## Fixed by design` (plan step 5, options-ui-§27 and documentation-§3, MUST, Low)? Recommended: Yes: docs only.
- QC-46 (docs/ARCHITECTURE.md:57): Should eleven outdated spots in the docs be corrected (plan step 6, documentation-§5 and documentation-§6, MUST, Low)? Recommended: Yes, after QC-47, because that moves the file sizes.
- QC-47 (docs/automated-tests/RESULTS.md:208): Should the large-file watch list be settled by splitting three files and tracking the rest under this ID (plan step 4, automated-tests-§4 and performance-§10, MUST, Low)? Recommended: Yes, but it can wait until after this release: nothing changes in game, and Library.lua only needs its split before it grows again.
- QC-48 (settings/CalloutPopup.lua:830): Should the dial, the thank toast and the callout popup's close be recorded as allowed exceptions to the shared window fade (plan step 2, standalone-windows and documentation-§3, MUST, Low)? Recommended: Yes, record them: the dial is secure, the toast card is the library's, and a popup's Cancel should not lag.
- QC-49 (defaults/Icons.lua:64): Should your 2026-12-22 ruling that the icon Zoom default stays 0 be added to Documented deviations (plan step 1, skinning-§11 and documentation-§3, MUST, Low)? Recommended: Yes: it only records what you already decided.
- SETTINGS:gap:modules/AutoThank_Toast.lua:toast (modules/AutoThank_Toast.lua:247): Should the Auto-thank page get settings for the thank toast itself: how long it stays, its scale, a sound, and a button that puts it back? Recommended: Yes. Nothing changes until a player moves a row, and the library toast already supports all of it.
- SETTINGS:gap:core/Constants.lua:thank-thresholds (core/Constants.lua:30): Should players be able to set the shortest buff that gets a thank toast, and how long before the same player and buff shows one again? Recommended: Yes, at today's values. The tooltip warns that a low minimum lets healing spells through.
- SETTINGS:gap:modules/Pad.lua:send-sound (modules/Pad.lua:826): Should players be able to pick which sound a sent callout plays, and which volume slider it follows? Recommended: Yes, at today's sound and channel.
- SETTINGS:gap:modules/Pad_Render.lua:callout-tooltips (modules/Pad_Render.lua:326): Should there be a switch that hides the callout tooltips on pad buttons and dial slices? Recommended: Yes, as one switch for all pads and dials.
- SETTINGS:gap:docs/settings-panel.md:fixed-by-design (docs/settings/2026-12-30/03_PROPOSAL.md:191): Should the 19 timings, counts and sizes in the drafted table be recorded as fixed on purpose, each with its reason and what would reopen it? Recommended: Yes, together with QC-45.
- SETTINGS:move:Pad/Header (settings/SchemaMembers.lua:895): Should the five sections that hold a single row (Size on Pad > Header and Section titles, Page row on Dial > Paging, and Button (rotating rays) on both Icons tabs) be merged into a neighbor? Recommended: Leave. The headings say something true, and no player would notice.
- SETTINGS:words:General/Behavior (settings/SchemaRows.lua:45): Should the words on General > Behavior, and on Preview as, be brought to the standard? Recommended: Yes. Words only.
- SETTINGS:words:Groups/General (settings/SchemaMembers.lua:302): Should the words on the Groups page and in the callout editor be brought to the standard? Recommended: Yes. Words only.
- SETTINGS:words:Pad/General (settings/SchemaMembers.lua:381): Should Faded opacity on Pad > General be gray while Fade is Never (GitHub issue #10), with the tab's words brought to the standard? Recommended: Yes. It closes issue #10 when released.
- SETTINGS:words:Pad/Layout (settings/SchemaMembers.lua:398): Should the words on Pad > Layout, Window, Header, Section titles and Buttons be brought to the standard? Recommended: Yes. Words only, no stored value moves.
- SETTINGS:words:Pad/Icons (settings/SchemaIcons.lua:120): Should the words on the Icons tab of both Pad and Dial be brought to the standard? Recommended: Yes. One change covers both pages, because they share a row file.
- SETTINGS:words:Dial/Layout and animation (settings/SchemaMembers.lua:450): Should the words on Dial > Layout and animation, General and Groups be brought to the standard? Recommended: Yes. Words only.
- SETTINGS:words:Dial/Wheel (settings/SchemaMembers.lua:798): Should the words on Dial > Wheel be brought to the standard? Recommended: Yes. Words only.
- SETTINGS:words:Dial/Paging (settings/SchemaMembers.lua:895): Should the words on Dial > Paging be brought to the standard? Recommended: Yes. Words only.
- SETTINGS:words:Dial/Text (settings/SchemaMembers.lua:962): Should the words on Dial > Text be brought to the standard? Recommended: Yes. Words only.
- SETTINGS:words:Auto-thank/General (settings/AutoThank.lua:47): Should the Auto-thank page's rows be gray while auto-thank is off, with the page's words brought to the standard? Recommended: Yes.
- SETTINGS:words:LibKa0s/composed rows (libs/LibKa0s/OptionsCompose.lua:751): Should two wording faults in the shared library's color and border rows be reported on LibKa0s? Recommended: Yes, report both together.
- SEED:tool:seeds.py:fetch_table (tools/seeds/seeds.py:242): Should the seed tools accept wago.tools' new download header, which names the file without quotes, while still refusing an export of another build? Recommended: Yes: a small change to development tools, nothing changes in game. The seed step can then check Retail 12.1.7.71586 and WoW Forever 1.60.1.71619.

The version: 2.3.0 is proposed, see 03_VERSION.md.

Warnings to read: W1 (238 older smoke checks), W2 (5 enhancements), W3 (screenshots), W5 (seed lists behind on both
clients), W6 (the 6 Low audit rows, all asked above).

## A command

- `/dev-copilot:wow-pre-release` again, once the questions are ruled. It runs what this chain did not reach: the accepted
  fixes, seeds (W5), debug coverage (B18, W7), test and sim data (B15), docs (B13), README and the battery for 2.3.0 (B4).
- B13's findings on their own: `/dev-copilot:sync-docs`:
  - docs/ARCHITECTURE.md:57: says LibKa0s v1.145.0 and eighteen majors; the tree has v1.150.0 and 22
  - docs/module-map.md:5: says LibKa0s v1.145.0
  - docs/known-limitations.md:328 and :330: say v1.145.0
  - docs/midnight-quirks.md:383: says `## Interface: 120105, 16001`; the TOC has 120107
  - DEPENDENCIES.md:35: says ForeverDB.lua and RecipesForever.lua are vendored; both are pruned (`LibKa0s forever: no`)
  - docs/ARCHITECTURE.md:403: locales/enUS_Settings.lua 967 lines; it has 970
  - docs/ARCHITECTURE.md:404: settings/Editors.lua 1221 lines; it has 1223
  - docs/ARCHITECTURE.md:405: modules/Surfaces.lua 1092 lines; it has 1114
  - docs/ARCHITECTURE.md:377: cites `performance` §13; the form is `performance-§13`
  - docs/compat-layer.md:90: names `MarkerRights` as the caller of `EveryoneAssistant()`, but core/Compat.lua:760 reads the client API directly and nothing in the addon calls the shim (core/Compat.lua:742)
- W3, optional: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, only on a ready record and the owner's yes.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist with `after-bump`.
