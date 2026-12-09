# 06 — GAPS follow-through and the standards re-vendor (standard v2.129.0)

These are the notes for the 2026-12-09 addon polish run's last QuickComms step (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, P4). Standard v2.129.0 and LibKa0s v1.130.0 both exist now, so this step works through every GAPS.md cluster whose consumer list or member rows name QuickComms. The Late rows table (G-02 joined, G-48) does not name it. The step then re-vendors the standard reference.

The outcomes are recorded here because `docs/test-sim/2026-12-09/` and `docs/settings-rework/2026-12-09/` are frozen: both were committed and acted on earlier in the run.

## Per cluster

| Cluster | What the consumer note asks | Outcome | Record |
|---|---|---|---|
| G-01 options-ui-§4 | No code change; close the row as resolved by v2.129.0 | **Closed.** The row is settings-rework S1 / gap G3 (`docs/settings-rework/2026-12-09/02_PROPOSAL.md:185`, `:197`). v2.129.0 retires the five-sub-panel SHOULD: a LoadOnDemand `_Options` addon is now a MAY, allowed only on measured load cost, and its absence is never a finding. With six sub-pages and no measurement, nothing is owed and no deviation row is written. | this file |
| G-07 options-ui-§7 stems | No rename; re-vendor the standard reference | **Nothing owed.** *Button glow*, *Icon glow*, *Page row* and *Page indicator* comply as part names under v2.129.0 (settings-rework S3 / G2). The reference moved in `ab09627`. | this file |
| G-09 options-ui-§7/§13 Name row | Compliant as is; cite options-ui-§7 v2.129.0 at the next standards re-vendor | **Nothing owed.** Pad > General's unheaded *Name*, then *Enable this pad*, then the *Visibility* subsection (`settings/SchemaMembers.lua:306-312`) is the widened lone-switch exception (settings-rework S2 / G1). The standards re-vendor `ab09627` cites it here. No code comment calls the shape a deviation, so there is none to rewrite. | this file |
| G-11 Test mode row default | Pick up on re-vendor; check the value-based set and the Reset all test | **Done in the re-vendor**, `e1b3357` (B4). | `03_DECISIONS.md` B4 |
| G-16 toast tag | Tag test-mode Toast previews in build | **Done in the re-vendor**, `3d89d1d` (B3). | `03_DECISIONS.md` B3 |
| G-17 preview flavors owe the strip | Preview as and the edit preview on pads and dials wear the amber TestStrip with a PREVIEW line | **Done**, `210b926`. Dial 1 docks the amber strip under every flavor. Its line is `PREVIEW: <situation or group>` (`modules/Dial.lua` hubState, `modules/Dial_Render.lua` R.PaintHub), and the hub's PREVIEW stays only when the library is absent. It is a HUD strip, which takes no mouse, so it carries no `onEnd`: a preview still ends at End preview or Off. The pad needed no change: its drag strip, kept shown while locked to carry `PREVIEW`, is the marker under G-19's clause. Test-sim D2 (*test mode only, pending the standard*) is superseded. Smoke: DIAL-46 is new; PREVIEW-9 lost its pass mark. Side finding RV130-2 is closed by this commit. | this file |
| G-19 tagged handle kept shown while locked | No code change; re-cite the v2.129.0 clause in `modules/Pad.lua`'s header and Pad.ApplyLock comments in place of KickCD | **Done**, `077eaeb`, comment only. Test-sim TS-3 / D3 (*keep it, and ask v2.129.0 to ratify it*) is ratified. Side finding RV130-3 is closed by this commit. | this file |
| G-23 kit SKIPPED_DIRS | Pick up the kit; name both stores in the Documentation map's out-of-scope sentence | **Done in the re-vendor.** Kit 73 arrived in `7af213a`, and `docs/ARCHITECTURE.md` already names both stores. | `02_CANDIDATES.md` A |
| G-36 PageHeader layout | Adopt for `settings/Groups.lua`'s bridge | **Done in the re-vendor**, `6730a59` (B2). | `03_DECISIONS.md` B2 |
| G-37 RefuseInCombat | Sweep the settings-page StaticPopups | **Done in the re-vendor**, `49c9128` (B1). | `03_DECISIONS.md` B1 |

Still open: side finding RV130-1 (composer `needs`, a low-severity not-now decline), carried in `plan-data/side-findings/QuickComms.md`.

## The standards re-vendor (`ab09627`)

`/dev-copilot:wow-revendor-standards`, run for this repo alone. RAW was set to the run branch (`https://raw.githubusercontent.com/tusharsaxena/WowAddonStandards/feat/2026-12-09-addon-polish`), because v2.129.0 is not on master yet. The fetched `STANDARDS.md` reads **v2.129.0, 2026-12-09**, and its Sections list linked 32 section files, all of which were fetched.

- **3a, the three-place reference.** The TOC's `## X-Standard:`, the bare README badge and `CLAUDE.md`'s *Standards compliance (read first)* block are all present and canonical. None of them carries a version, so none needed an edit.
- **3b, section references.** The command was `grep -rEn '§[0-9]+\.[0-9]' . --exclude-dir=.git --exclude-dir=libs --exclude-dir=_kit --exclude-dir=audits --exclude-dir=reviews --exclude-dir=automated-tests`, and it found 651 lines. Every hit is the addon's own design-spec or plan citation (`spec §10.4`, `design §4.4`, most of them under `docs/superpowers/`). None cites the standard, so none was rewritten. A range check of every `filename-§N` against the fetched files' `### N.` counts found 0 out-of-range and 0 malformed references. It covered the whole repo except `libs/`, `tests/_kit/` and the frozen and history stores.
- **3c, the doc set.** The root holds `README.md`, `CLAUDE.md`, `DEPENDENCIES.md` and `LICENSE`. The canonical trio, the five verification-and-record docs and the six Tier 1 docs are all present. The two Tier 2 docs that are not present, `message-bus.md` and `forever-probes.md`, are registered *Not applicable*.
- **3d, quirks.** Clients is `retail+forever`. Both vendored blocks are byte-identical to the v2.129.0 `client-quirks` and `forever-quirks` sections, so each was restamped from v2.127.0 to v2.129.0 with no content change. Nothing was pruned and nothing was misfiled.
- **3f, gate statements.** `docs/testing.md` and `docs/automated-tests/README.md` already name their checkpoints, so neither was edited. The lead-in of `docs/automated-tests/RESULTS.md` is written by the runner (`tests/_kit/run-automated-tests.sh`), so this sweep did not touch it.
- **3g, line endings.** `.gitattributes` carries the CRLF client body with the `*.sh` and `*.py` carve-outs and the binary list. The straggler count is 0, from the command in the spec. No renormalization was run.
