# 01 — Current state: Ka0s Quick Comms

## What was measured, and against what

- **Repository:** QuickComms at `c86b09a6a8185315797306bee088e5104ba5979f`, branch
  `feat/2026-12-30-pre-release`, tree clean. Addon version 2.2.0 (`QuickComms.toc:5`).
- **Standard:** Ka0s WoW Addon Standard **v2.154.0 (2026-12-31)**. **Source: network fetch** (raw GitHub,
  `master`): `AUDIT.md`, `STANDARDS.md`, `ADDONS.md` and the 33 section files the index links. The sibling
  checkout `../WowAddonStandards` at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60` is clean, equals
  `ls-remote origin refs/heads/master`, and does not differ from the fetched files.
- **Kind:** addon (`dev-copilot-profile`: `profile=wow`, `kind=addon`). Roster row: Clients
  `Retail · Forever`, launcher entries `Enabled · Locked · Test mode · Show window (its Comms Pads)`.
- **Previous audit:** `docs/audits/2026-12-31/`, earlier the same day, against v2.153.1 at `b5a23d7`. Its IDs are
  kept. It no longer holds because the standard moved to v2.154.0.
- **LibKa0s:** v1.152.0 (`CLAUDE.md:48`), a published tag; test kit revision 84.

## What changed since the previous audit

Twenty-six commits. The six recurring deviations QC-39 and QC-45 to QC-49 were fixed or registered, eight settings
were added by the settings review, a debug-coverage bundle was written, both seed flavors were re-validated, and
LibKa0s went to v1.152.0.

**What v2.154.0 adds is the save box** (`options-ui-§36`, `standalone-windows`, anti-pattern #151): for an addon's own
windows, never for a settings page. Quick Comms has none to convert. Its remaining text boxes are plain AceGUI
boxes on settings pages, or sit in the callout editor, which holds a draft and has its own Save button.
`git grep -nE 'SaveBox|saveBox|DropSaveDrafts' -- core modules settings` finds nothing.

## Section by section

| Section | State | Where |
|---|---|---|
| toc-file | Two-number interface line, brand title, project id | `QuickComms.toc:1` |
| clients | One codebase; client differences go through `core/Compat.lua` | `core/Compat.lua:934` |
| layout | 0 authored files over 1,500 lines, 17 in the 1,000-1,500 band | `03_EVIDENCE.md` E4 |
| library-stack | Whole LibKa0s folder vendored, a setup file per descriptor major, stubs present | `core/CoreSetup.lua:142`, `03_EVIDENCE.md` E2 |
| architecture | One write seam, one registry writer, a tracked bus | `settings/SchemaSetup.lua:213`, `core/Bus.lua:17` |
| savedvariables | Schema steps in one runner | `core/Database.lua:133` |
| options-ui | Library page builder; `docs/settings-panel.md` ends in `## Fixed by design` | `settings/OptionsSetup.lua:11`, `docs/settings-panel.md:1056` |
| slash-commands | Library dispatcher; every reserved verb answers while disabled | `settings/Slash.lua:80`, `03_EVIDENCE.md` E5 |
| slash-commands-§7 | One latch, two holds; a real stand-down. One timer is armed after it at login (QC-50) | `core/LifecycleSetup.lua:64-70`, `core/QuickComms.lua:47-55`, `:176` |
| launcher | Library launcher | `core/LauncherSetup.lua:11` |
| debug-logging | Library console and report; the call sites have gaps (QC-51) | `core/DebugLogSetup.lua:11` |
| performance | Harness wired; 75 budget checks, 0 over | `core/PerfSetup.lua:15` |
| standalone-windows | Fader registered; the three displays outside it are a register row | `core/QuickComms.lua:143` |
| skinning | Owner facade; the Zoom default is a register row | `core/SkinSetup.lua:116` |
| frame-layering | `LAYERS` table; ratified rows | `core/Constants.lua:117` |
| localization | Strings through `L`; topic files | `locales/enUS.lua`, `locales/enUS_Settings.lua` |
| testing | 2,385 pass on each client, 1 declared skip | `03_EVIDENCE.md` E1 |
| automated-tests | Newest bundle `20261226-134107`, the 2.2.0 release run, 62 commits behind HEAD | `docs/automated-tests/RESULTS.md:35` |
| documentation | Tier 1 complete, Tier 2 answered, the map covers every page once; hub 425 lines | `docs/ARCHITECTURE.md` |
| line-endings, packaging, lint | Clean | `03_EVIDENCE.md` E1, E3 |

## docs/ against documentation-§3

All six Tier 1 pages are present under their exact names. Every Tier 2 trigger is answered by a page or a *Not
applicable* row. The Clients value requires both quirks files; both are present, each opening with its own client's
catalog stamped v2.154.0 and equal to the fetched text. No row dangles and no retired page name is in use.
