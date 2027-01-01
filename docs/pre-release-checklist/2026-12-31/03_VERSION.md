# Quick Comms: version proposal, 2026-12-31

- Base: 2.2.0 (QuickComms.toc at 2.2.0-release)
- Level: minor
- Proposed: **2.3.0**. The owner confirms it.

| Commit | Level | Reason |
|---|---|---|
| 10b504e Seeds: record the wago.tools header change that stops the seed check | none | touches only paths .pkgmeta ignores |
| ce7626c docs(settings): review the settings panel for 2.2.0's successor | none | touches only paths .pkgmeta ignores |
| 9f27cf4 Audit 2026-12-30 against standard v2.153.1: minor deviations | none | touches only paths .pkgmeta ignores |
| 7dcb724 Re-vendor LibKa0s v1.150.0 | none | touches only paths .pkgmeta ignores |
| 5991872 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 113e4bd R2-QC: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| 3185d6d Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| 9e4c5d3 RV-QC-F: the icon Show border rows say their default | patch | player files changed, nothing new named |
| 099fd64 RV-QC: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | reads as something new a player can use |
| de6b627 Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 77ee237 Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| e185a46 Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| 3166003 Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 15ed1a1 Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 36665de Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

Checked against the diffs: 099fd64 adds the Tool window scale row (settings/SchemaRows.lua, `window.toolScale` in
defaults/Profile.lua), a new setting, so minor stands. No level was raised or lowered. No setting was removed or renamed,
no slash verb changed, and `proposal.flags` is empty. The accepted settings questions would add more rows and keep it at minor.

## Release notes (drafted by this checklist)

Range: 2.2.0-release..10b504e, 15 commits. The de-AI pass was a read against the standard's list of tells. Two
highlights, not three: nothing else in the range reaches a player. Draft them again if accepted questions add more.

- Added Tool window scale under General > Window: it resizes the debug console, copy, performance, icon and skin picker windows, from half to double size<br>- More settings give their default value in their tooltip

- "Tool window scale": 099fd64, 113e4bd
- "default value in their tooltip": 099fd64, 9e4c5d3

Perf sentence: none yet. It depends on the battery for 2.3.0, which has not run.
