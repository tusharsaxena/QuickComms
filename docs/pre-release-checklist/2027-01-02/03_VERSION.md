# Quick Comms: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

- Base: 2.2.0 (QuickComms.toc at 2.2.0-release)
- Level: minor
- Proposed: **2.3.0**. The owner confirms it.

Checked against the diffs: the five minor commits each add a setting a player can use (defaults/Profile.lua). No level was
raised or lowered. No stored setting was removed, no slash verb changed, no migration step was added, and
`proposal.flags` is empty, so nothing calls for a major version.

| Commit | Level | Reason |
|---|---|---|
| a63c89a4 Debug coverage check 2027-01-01, third: nothing to fix | none | touches only paths .pkgmeta ignores |
| 574695d6 Docs: test_autothank.lua's line count | none | touches only paths .pkgmeta ignores |
| 3ad7ad37 Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 32ac6516 Smoke tests: the open release checks passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| a6cbb868 Record automated tests 20270101-171443 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| fc6e1b3f Pre-release: the owner waives the in-game capture for this release, 2027-01-01 | none | touches only paths .pkgmeta ignores |
| e72e4936 Auto-thank: remove AT.Accept, which only the tests called | patch | player files changed, nothing new named |
| 87b4e225 Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 24e811e5 Record automated tests 20270101-124443 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| d23a70b2 PERF:tests/perf.lua:forever-raids: fit five ceilings to the two new Forever raids | none | touches only paths .pkgmeta ignores |
| 4feae9de Pre-release: raise the five Forever work ceilings under the standing ruling | none | touches only paths .pkgmeta ignores |
| e0f6ce06 README: Auto-thank sits under How the callouts work (documentation-§1) | patch | player files changed, nothing new named |
| d3e6acd1 Docs: sync with the silent preview click | none | touches only paths .pkgmeta ignores |
| 0d62b37b Test/sim re-look 2027-01-01, second: the silent preview click is proven everywhere | none | touches only paths .pkgmeta ignores |
| 92add57a Debug coverage check 2027-01-01, second: nothing to fix | none | touches only paths .pkgmeta ignores |
| 994377e9 docs(settings): review the settings panel again, with nothing to change | none | touches only paths .pkgmeta ignores |
| 24e1b217 SIM:2027-01-01:TS-2: a previewed callout that would send nothing only says why | patch | player files changed, nothing new named |
| 1b2cf8be Pre-release: the owner's answers to the last list, 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 7ea44d54 README: pad visibility, callout tooltips, send sound, solo sends and tool window scale; no shared strings | patch | player files changed, nothing new named |
| 94e96578 Docs: sync with the debug, settings and seed work of 2026-12-31 | patch | player files changed, nothing new named |
| d9ce2c9c Test/sim re-look 2027-01-01: the send sound is proven on every preview | patch | player files changed, nothing new named |
| 80a2249f Debug coverage check 2027-01-01: nothing to fix | none | touches only paths .pkgmeta ignores |
| 4f771236 Debug coverage 2026-12-31: close the plan, all 13 rows built | none | touches only paths .pkgmeta ignores |
| 4ed29773 DC-3 to DC-9, DC-11 to DC-13: say why nothing happened, once | patch | player files changed, nothing new named |
| 5c31c6b8 DC-2: say why a buff brought no toast | patch | player files changed, nothing new named |
| d30ed869 DC-1: build no debug text with logging off | patch | player files changed, nothing new named |
| b56ef528 Seeds (forever): re-validated against 1.60.1.71619 (2026-12-31) | patch | player files changed, nothing new named |
| 57ef1943 Seeds (retail): Traveler stays out, with a reason that is true again (2026-12-31) | none | touches only paths .pkgmeta ignores |
| e64aec41 docs(settings): review the settings panel again against standard v2.154.0 | none | touches only paths .pkgmeta ignores |
| b4185f4b SETTINGS:words:Pad/Icons:sparkle-scale: Sparkle size reads Sparkle scale | patch | player files changed, nothing new named |
| 90875a51 DEAD:modules/Library.lua:IconColorFrom: remove the unused alias | patch | player files changed, nothing new named |
| 2ce13d65 DEAD:core/Compat.lua:EveryoneAssistant: remove the unused reader | patch | player files changed, nothing new named |
| 48af7cb4 SIM:2026-12-31:TS-1: a test or preview click plays the send sound too | patch | player files changed, nothing new named |
| e1dc7697 QC-50: arm no skin picker timer at a login with the addon off | patch | player files changed, nothing new named |
| 67a4e030 Audit 2026-12-31 (second run) against standard v2.154.0: minor deviations | none | touches only paths .pkgmeta ignores |
| c86b09a6 Docs: quirks catalogs stamped at standard v2.154.0 | none | touches only paths .pkgmeta ignores |
| e369dea3 Pre-release: the owner's answers to the second list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 02f78e17 SB-SET: LibKa0s v1.152.0, and the settings pages' text boxes are plain again | patch | player files changed, nothing new named |
| 17a237a6 Pre-release: save six README questions for the owner | none | touches only paths .pkgmeta ignores |
| e6e0d12b Docs: match the settings review, the save boxes and today's defaults | none | touches only paths .pkgmeta ignores |
| 25c7c936 Test and sim re-look 2026-12-31: pin what the modes show of this release | patch | player files changed, nothing new named |
| 8c541acb Pre-release: name the right flows in debug coverage row DC-1 | none | touches only paths .pkgmeta ignores |
| cd366e96 Pre-release: debug coverage check, thirteen rows for the owner | none | touches only paths .pkgmeta ignores |
| 8ffc8bf1 Pre-release: save the three seed questions for the owner | none | touches only paths .pkgmeta ignores |
| 0cd7aa73 Seeds (forever): freeze 1.60.1.71619 with two raids to rule on (2026-12-31) | none | touches only paths .pkgmeta ignores |
| a5efb42b Seeds (retail): re-validated against 12.1.7.71586 (2026-12-31) | patch | player files changed, nothing new named |
| 112c051d docs(settings): close the 2026-12-30 review and review the panel again | none | touches only paths .pkgmeta ignores |
| f485a02e SET D-8 to D-15: say each group, pad and dial row's default, unit and parent | patch | player files changed, nothing new named |
| ffde05bf SET D-7 + D-16: say each General and Auto-thank row's default, and gray what waits | patch | player files changed, nothing new named |
| d564dc42 SET D-5: record what stays fixed by design | none | touches only paths .pkgmeta ignores |
| 5c054fe6 SET D-4: let the player turn callout tooltips off | minor | adds default key(s) calloutTooltips |
| 86ae38e8 SET D-3: let the player pick the send sound and its channel | minor | adds default key(s) sound, soundChannel |
| 44c81e25 SET D-2: let the player set when a buff is worth a thank | minor | adds default key(s) minDuration |
| 5c879c0a SET D-1: give the thank toast a duration, a scale, a sound and a way back | minor | adds default key(s) duration |
| 12eb1cd4 QC-46: correct thirteen outdated spots in the docs | none | touches only paths .pkgmeta ignores |
| 603c4bce QC-45: end docs/settings-panel.md in Fixed by design | none | touches only paths .pkgmeta ignores |
| c01c21c4 QC-47: split the three files nearest the line cap, track the rest | patch | player files changed, nothing new named |
| 89f29b2f QC-39: run /qc debug diagnostics in the disabled-state suite | none | touches only paths .pkgmeta ignores |
| c214ef67 QC-48: register the three displays the shared window fade does not drive | patch | player files changed, nothing new named |
| c7171e91 QC-49: register the owner's ruling that the icon Zoom default stays 0 | none | touches only paths .pkgmeta ignores |
| 2fcf0e08 Audit 2026-12-31 against standard v2.153.1: minor deviations | none | touches only paths .pkgmeta ignores |
| b5a23d7f SB-QC-03: the callout editor's Name is a plain box by saveBox = false | patch | player files changed, nothing new named |
| 1f513dc8 Re-vendor LibKa0s v1.151.1 | patch | reads as a fix, re-vendor or wording change |
| a13ecafc SB-REV: A position reset drops the unsaved offsets it resets | patch | player files changed, nothing new named |
| bf719d9e SB-QC-02: the text boxes store on Enter or Save and show whether they did | patch | player files changed, nothing new named |
| 3a5651f9 SB-QC-01: re-vendor LibKa0s v1.151.0 | patch | reads as a fix, re-vendor or wording change |
| 9e8251cb Pre-release: the seed tools' header fix is done | none | touches only paths .pkgmeta ignores |
| 73445cf3 Tools: the game-id fetch reads wago.tools' export name quoted or bare | none | touches only paths .pkgmeta ignores |
| e8a18050 Pre-release: LibKa0s finding filed upstream | none | touches only paths .pkgmeta ignores |
| cdcfbc1c Pre-release: the owner's answers of 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 84ce47a1 Seeds: read wago.tools' export name quoted or bare | none | touches only paths .pkgmeta ignores |
| a5197584 Record release checklist 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 10b504ef Seeds: record the wago.tools header change that stops the seed check | none | touches only paths .pkgmeta ignores |
| ce7626c2 docs(settings): review the settings panel for 2.2.0's successor | none | touches only paths .pkgmeta ignores |
| 9f27cf4f Audit 2026-12-30 against standard v2.153.1: minor deviations | none | touches only paths .pkgmeta ignores |
| 7dcb7246 Re-vendor LibKa0s v1.150.0 | none | touches only paths .pkgmeta ignores |
| 5991872a Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 113e4bde R2-QC: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| 3185d6d1 Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| 9e4c5d31 RV-QC-F: the icon Show border rows say their default | patch | player files changed, nothing new named |
| 099fd641 RV-QC: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | reads as something new a player can use |
| de6b6270 Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 77ee2376 Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| e185a463 Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| 3166003a Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 15ed1a1c Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 36665de0 Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

## Release notes (drafted by the version step)

- Added settings for the auto-thank toast: how long it stays, its scale and a sound, plus a button that moves it back to where it started<br>- Added a minimum buff duration for auto-thank, and a setting for how long it waits before the same player and buff can show a toast again<br>- You can now pick the sound a sent callout plays and the volume slider it follows, and hear it when you click in test mode or Preview as<br>- Added a switch that hides the callout tooltips, and Tool window scale, which resizes the debug, copy, performance, icon and skin picker windows<br>- On WoW Forever, added Hyjal Summit and The Barrow Deeps to the raids in Preview as and in a group's When settings

Where each line comes from:

- The toast settings: 5c879c0a
- The buff duration and the interval: 44c81e25
- The send sound: 86ae38e8, 48af7cb4
- Callout tooltips and Tool window scale: 5c054fe6, 099fd641, 113e4bde
- The two Forever raids: b56ef528

Perf sentence: none. The perf suite ran and passed in docs/automated-tests/20270101-171443.
