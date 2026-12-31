# 01 — Current state: Ka0s Quick Comms

## What was measured, and against what

- **Repository:** QuickComms at `b5a23d7f4b3b59a4ecb2f27ac0e2846609474171`, branch
  `feat/2026-12-30-pre-release`, tree clean. Addon version 2.2.0 (`QuickComms.toc:5`).
- **Standard:** Ka0s WoW Addon Standard **v2.153.1 (2026-12-30)**. **Source: network fetch** (raw GitHub,
  `master`): `AUDIT.md`, `STANDARDS.md`, `ADDONS.md` and every section file the index links. The sibling
  checkout `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8` is clean, equals
  `ls-remote origin refs/heads/master`, and every fetched file is byte-equal to it.
- **Kind:** addon (`dev-copilot-profile`: `profile=wow`, `kind=addon`). Roster row: Clients
  `Retail · Forever`, launcher entries `Enabled · Locked · Test mode · Show window (its Comms Pads)`.
- **Previous audit:** `docs/audits/2026-12-30/`, against the same standard version, at `7dcb724`. Its IDs are kept.
- **LibKa0s:** v1.151.1 (`CLAUDE.md:48`); test kit revision 84. The tag is local to the sibling checkout and not
  pushed yet, by the run's own statement; the diff below is against that local tag.

## What changed since the previous audit

Fourteen commits: the re-vendors to LibKa0s v1.151.0 and v1.151.1, the text boxes that store on Enter or Save,
the seed tools' header fix, and records (settings review, release checklist, seeds). Ten addon Lua files changed
under `core/`, `settings/` and `locales/`.

**The re-vendor step is complete.** The payload and the kit match the tag; both re-vendor bundles have all five
files; `saveBox = false` is set for the callout editor's name (`settings/CalloutPopup.lua:210`), described in
`docs/settings-panel.md:571` on, and has its smoke row SAVE-7 (`docs/smoke-tests.md:4107`, Result blank); the
library-absent stubs answer the new members (`settings/OptionsSetup.lua:149-151`).

## Section by section

| Section | State | Where |
|---|---|---|
| toc-file | Two-number interface line, brand title, `OptionalDeps` with EllesmereUI, project id | `QuickComms.toc:1-13` |
| clients | One codebase; client differences go through `core/Compat.lua` | `core/Compat.lua:934`, `docs/module-map.md:206` |
| layout | 0 authored files over 1,500 lines, 16 in the 1,000-1,500 band | `03_EVIDENCE.md` E4 |
| library-stack | Whole LibKa0s folder vendored, one setup file per descriptor major, stubs present | `core/CoreSetup.lua:19`, `core/WidgetsSetup.lua:28` |
| architecture | One write seam (`NS.SchemaRuntime`), one registry writer (`modules/Library.lua`), a tracked bus | `settings/SchemaSetup.lua:213`, `core/Bus.lua:17` |
| savedvariables | Schema steps in one runner; no age-based deletion, so no retention default is owed | `core/Database.lua:133` |
| options-ui | Library landing page, Master controls, Window, Skin and Keybindings tabs | `settings/Panel.lua:27`, `:49`, `:106`; `settings/SchemaRows.lua:139` |
| slash-commands | Library dispatcher; `liveVerbs` is built on `lib.LIVE_VERBS` | `settings/Slash.lua:80`, `:343-345` |
| slash-commands-§7 | One latch, two holds; a real stand-down. One timer is armed after it at login (QC-50) | `core/LifecycleSetup.lua:64-70`, `core/QuickComms.lua:47-55`, `:178` |
| launcher | Library launcher; brand label | `core/LauncherSetup.lua:11`, `:50` |
| debug-logging | Library console, `diagnostics` sections | `core/DebugLogSetup.lua:11`, `:161` |
| performance | Harness wired; 75 budget checks, 0 over | `core/PerfSetup.lua:15` |
| standalone-windows | Fader registered; Preview window and pads routed; three hosts outside it (QC-48) | `core/QuickComms.lua:145` |
| skinning | Owner facade, 0.08 icon floor when drawn; Zoom default 0 (QC-49) | `core/SkinSetup.lua:116`, `defaults/Icons.lua:64` |
| frame-layering | `LAYERS` table; three ratified rows | `core/Constants.lua:117` |
| localization | Strings through `L`; topic files | `locales/enUS.lua`, `locales/enUS_Settings.lua` |
| testing | 2,396 pass on each client, 1 declared skip | `03_EVIDENCE.md` E1 |
| automated-tests | Newest bundle `20261226-134107`, the 2.2.0 release run | `docs/automated-tests/RESULTS.md` |
| documentation | Tier 1 complete, Tier 2 answered, map covers every page once; hub 412 lines | `docs/ARCHITECTURE.md` |
| line-endings, packaging, lint | Clean | `03_EVIDENCE.md` E1, E3 |

## docs/ against documentation-§3

All six Tier 1 pages are present under their exact names. Every Tier 2 trigger is answered: ten pages
present, `message-bus.md` a *Not applicable* row. Both quirks files are required by the roster's Clients value
and present, each opening with its own client's catalog at v2.153.1, equal to the fetched section apart from line
endings. No page is missing from the map and no row dangles. No retired page name is in use.
