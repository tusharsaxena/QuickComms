# 02 — Deviations: Ka0s Quick Comms

Audited against the Ka0s WoW Addon Standard **v2.127.0** (sibling checkout `969d90b`, verified current;
see `01_CURRENT_STATE.md`) at commit `fd7df7d`. Prefix **`QC-`**, kept from the first audit
(2026-10-13); recurring deviations keep their IDs and new ones continue at QC-31. Grades are by impact
(`AUDIT.md` step 5): a doc-, test- or config-only failure is Low or Info even where the rule is a MUST,
and each entry still names the rule's strength.

## Tally

| | High | Medium | Low | Info | Total |
|---|---|---|---|---|---|
| **Headline (roots only)** | 0 | 0 | 11 | 3 | **14** |
| **Total including dependents** | 0 | 0 | 12 | 3 | **15** |
| **MUST failures (roots)** | 0 | 0 | 11 | 0 | **11** |
| **MUST failures (incl. dependents)** | 0 | 0 | 12 | 0 | **12** |

Basis: the headline counts root deviations only. One dependent is filed: **QC-16** (an angle-bracket
placeholder in the README), `derived from QC-31`, because the placeholder sits inside the paragraph
QC-31 removes; it stays Low, the same grade as its root, so it does not graduate. Of the 11 Low roots
every one fails a MUST. The three Info roots are QC-14 (stale automated-test record and a CCN 16 release
blocker, a release-process fact), QC-42 (a lint stanza naming a deleted file, convention) and QC-44
(closed issues still labeled untriaged, an observation). **Excluded from every row above:** the eight
recorded deviations QC-R1, QC-R2 and QC-R4..QC-R9, each covered by a ratified register row (Info,
accepted, listed below), and the prior IDs this run verified closed.

**Verdict: minor deviations.** Nothing a player can reach is broken. The findings are docs, a test gap,
one TOC comment, a storage-key name owed by a one-day-old rule, an uncancelable one-shot timer that shows
nothing, and one register row whose trigger has fired.

## Catalog

| ID | Rule | Grade | Strength | Description | Fix direction |
|---|---|---|---|---|---|
| QC-31 | `documentation-§1` (item 9, *`## Reporting a bug`*: "its body is exactly the following … Nothing else is added to the section") | Low | MUST | The README's `## Reporting a bug` (`README.md:162-175`) adds two Forever `/qc probe` bullets and a paragraph on where `why`, `check`, `probe` and `preview list` write, between the third bullet and the fixed closing note. | Cut the section back to the three bullets and the closing note verbatim; move the probe instructions to `docs/forever-probes.md` (QC-34), and, if a player needs them, to a Troubleshooting row. De-AI pass on the edit. |
| QC-16 | `documentation-§1` (angle-bracket placeholders MUST NOT appear in shipped README content) | Low | MUST | **Derived from QC-31.** Re-opened in a new place: `` `/qc check <id>` `` (`README.md:172`) renders on CurseForge as `` `/qc check ` ``. The line is in the paragraph QC-31 removes. | Removed with QC-31; if the sentence survives anywhere, write `/qc check id`. |
| QC-32 | `slash-commands-§2` (*`probe` … a probe that records across a session stores under `db.global.probe`*, v2.127.0); `debug-logging-§15` | Low | MUST | `/qc probe` records under `db.global.probes` (`settings/SlashVerbs.lua:456-464`, `probeStore`), and its chat lines name `QuickCommsDB.global.probes` (`:508`, `:663`); the hub's per-client row (`docs/ARCHITECTURE.md:136`) says `global.probes.retail` / `.forever`. The rule names `db.global.probe`. | Rename the store to `db.global.probe` (keyed by client as now) with a migration step in the runner that moves `global.probes` across once; update the two strings, the hub row and `slash-dispatch.md`. Or, if the plural is wanted collection-wide, raise it upstream rather than diverging. |
| QC-33 | `slash-commands-§7` (*Every timer … is canceled*; the one-shot `C_Timer.After` retry, v2.127.0) | Low | MUST | `NS.MaybeShowSkinNotice` arms `C_Timer.After(NOTICE_RETRY, …)` when the notice is refused for combat (`core/SkinSetup.lua:600-605`). `C_Timer.After` has no handle, `NS.StandDown` cannot cancel it (`core/QuickComms.lua:47-55` cancels only the login `pickerTimer` through `NS.HideSkinPicker`), and its callback, run after a stand-down, takes the stood-down branch that calls `O.SkinNotice(nil, noticeStore, true)` (`:593-597`), which can write `db.global.skinNotice`. This is the measured case the section names. Low: it needs a combat refusal at login followed by a disable inside the retry window, and nothing is shown. | Arm the retry on AceTimer (`NS.addon:ScheduleTimer`) or `C_Timer.NewTimer`, keep the handle, cancel it in the stand-down path beside `pickerTimer`; add a disabled-suite case that arms it, disables, and asserts no timer survives. |
| QC-34 | `documentation-§3` (Tier 2 `docs/forever-probes.md`, v2.127.0); `forever-quirks-§1` (*the probe sheet lives in `docs/forever-probes.md` while any probe is unanswered*) | Low | MUST | Four Forever client behaviors the code assumes are open and owner-unmeasured: PING-3 (whether Forever's servers deliver a ping), MARK-6 (`/tm` is the command on Forever), THANK-2 (the caster reads for a stranger), THANK-7 (the per-rank raid-buff ids). They live as smoke checks (`docs/smoke-tests.md:2907`, `:2948`, `:2970`, `:2990`) and Known Limitations lines (`docs/known-limitations.md:53`, `:63`, `:73`); there is no `docs/forever-probes.md` and no Conditional row for it (`docs/ARCHITECTURE.md:546-559`). | Write `docs/forever-probes.md`, one entry per open probe (verb or steps, what to read, the shipped safe default, an empty `Result:` line only the owner fills); cite it from `forever-quirks.md`'s own section; add the Conditional row (Present). |
| QC-35 | `audit-review-history` (every row's trigger evaluated; a fired trigger ended the deviation); `documentation-§3` (*MUST NOT be a graveyard … MUST be retired*) | Low | MUST | The register row `options-ui-§17` (no `disabledIf` on a color row), `docs/ARCHITECTURE.md:607`, has the trigger "WowAddonStandards#13 ruled: if it permits the gate, drop this row". #13 closed 2026-11-28, and v2.122.0's options-ui-§17 now reads "A color row wholly unread while a condition holds MAY be dimmed … its feature's own on/off row is off", naming this addon's eleven pairs as the case it makes unnecessary. The row asserts a live deviation that ended. | Confirm each of the eleven pairs is wholly unread (color and alpha) while its switch is off, then delete the row; relabel or comment issue #11 (`state:will-not-do`) to point at the ruling. A pair still read while dimmed takes its `disabledIf` off instead. |
| QC-36 | `documentation-§3` (*a spill carries … clients-§4's per-client feature table, which spills whole to `module-map.md`*, v2.124.0; the whole file SHOULD stay under ~400 lines); `clients-§4` | Low | MUST | *Module Map* has spilled ("Every file … is in [`module-map.md`]", `docs/ARCHITECTURE.md:89`) but its `### Per-client features` table (`:112-139`, 20 rows, several a paragraph long) stayed in the hub, so the section's body is split across two homes. The hub is 630 lines, past the ~400 SHOULD, carrying three non-mandated sections (`## Skins` `:283-448`, `## Tooltip placement` `:449-507`, `## The open and close animations` `:580-590`). | Move `### Per-client features` whole into `module-map.md`, leaving the summary naming it beside the one link; move `## Skins`, `## Tooltip placement` and the animations section into Tier 3 docs (registered in the Addon-specific table) or into their Tier 1 homes, leaving a line each. |
| QC-37 | `toc-file-§5` (a load-bearing position, kind (a), MUST carry a comment naming what resolves) | Low | MUST | `defaults\GameIds_Clients.lua` (`QuickComms.toc:124`) has no comment. At file scope it reads `G.CLASSES`, `G.DUNGEONS`, `G.RAIDS`, `G.INSTANCES`, `G.ARENAS` (`defaults/GameIds_Clients.lua:127`, `:131-132`), published by `defaults\GameIds.lua` and `defaults\GameIds_Instances.lua` in the same `# Defaults` section, and calls `G.UseClient(NS.Compat.ClientKey())` (`:172`). The comment above it (`:122`) belongs to `GameIds_Instances.lua` and says "read at call time". | Add `# LOAD-BEARING: reads NS.GameIds' Retail lists (defaults\GameIds.lua, defaults\GameIds_Instances.lua, above) at file scope and picks the client's own through Compat.ClientKey().` |
| QC-38 | `events-frames-taint-§11` (*a secure-macro sender … says so in a comment beside the button*, v2.127.0) | Low | MUST | The addon is a secure-macro sender (`SE.NewButton` creates a `SecureActionButtonTemplate`, `SE.Arm` writes `type = "macro"` and `macrotext`, `modules/SendEngine.lua:81-99`, `:124-137`). The header comment (`:14-16`) describes the button but does not state that the player's click meets §11's seam, player-act and hardware-event clauses by construction. The remaining clauses hold: 255-byte refusal (`modules/Bake.lua:14`, `:17`; `tests/test_bake.lua:40`), the lockdown and lock notes (`modules/SendEngine.lua:508-514`, `:530-535`), secret-guarded auto-thank payloads (`modules/AutoThank.lua:21`, `:47`), print under test mode (`tests/test_autothank_testmode.lua`). | One comment beside `SE.NewButton` (and `SE.NewThankButton`) naming events-frames-taint-§11 and the three clauses met by construction. |
| QC-39 | `slash-commands-§7` (*The conformance test every addon ships*, step 7); `debug-logging-§14` (*`tests/test_disabled.lua` dispatches both forms*) | Low | MUST | Step 7 (`tests/test_disabled.lua:339-375`) dispatches every `NS.COMMANDS` row (so `diagnostics`) and the bare `/qc`, but never `debug diagnostics` while disabled; that form is exercised only on a degraded load in `tests/test_slash.lua:119-129`. | Add `debug diagnostics` to step 7's verb list, asserting it answers (no refusal line) and reaches `RunDiagnostics` while stood down. |
| QC-40 | `options-ui-§19` (no `HookScript` on an AceGUI widget's `.frame` unless its `"OnRelease"` undoes it); anti-pattern #93 | Low | MUST | `Ed.TrackPicker` hooks `OnClick` on the `.frame` of an AceGUI ColorPicker that LibKa0s-IconBrowser-1.0 creates (`settings/Editors.lua:297-310`, reached through `settings/IconBrowser.lua:73`). A `HookScript` cannot be undone and the widget is the library's, so no `"OnRelease"` undo exists; the hook goes back into AceGUI's pool and rides the next owner's swatch, another addon's included. The body is gated on `swatchOf[self]` (weak, cleared by `Ed.ReleasePicker(…, true)`), so it does nothing for a stranger: latent, no user impact. | Ask LibKa0s for an `onPickerOpen` / `onPickerClose` callback on the browser's swatch (or a picker-owner query) and drop the hook; until then record the shape in the register citing options-ui-§19, or raise upstream that a self-gating hook on a library-owned pooled frame is the hooksecurefunc-like survivor it already is. |
| QC-41 | `documentation-§5` (keep the doc set in sync with code) | Low | MUST | (a) The hub's Conditional row for `midnight-quirks.md` gives its trigger as "Always, from standard v2.102.0" (`docs/ARCHITECTURE.md:554`); since v2.117.0 the trigger is the roster's Clients value including Retail (documentation-§3). (b) `.pkgmeta:11`'s comment says the repo "has none today" of `.claude/`; a local `.claude/` exists (untracked, git-ignored, so it owes no ignore line, packaging). | Reword the row's trigger to "Clients value `Retail · Forever` includes Retail (client-quirks-§1)"; reword the `.pkgmeta` comment to "owed only while `.claude/` is tracked". `/dev-copilot:sync-docs`. |
| QC-42 | `lint` (the config states only what the tree needs) | Info | Convention | `.luacheckrc:73-76` keeps `files["core/EUIBridge.lua"] = { read_globals = { "EllesmereUI" } }` and its comment "read only by its bridge"; `core/EUIBridge.lua` is not tracked (removed when the skin seam replaced it, `39e8eef` QC-01). The stanza grants nothing today. | Delete the stanza and its comment. |
| QC-14 | `automated-tests-§4` (the record names the commit it measured), `automated-tests-§3` (*The release gate*), `layout-§1` (band dispositions) | Info | — | Recurring. The newest bundle `20261104-042401` measured `7455a75`, **213 commits behind HEAD** (runner's own `record:` line). The sighted run today finds **1 function above CCN 15**, `AT.Macro` CCN 16 (`modules/AutoThank.lua:95-116`, dense guarding: five early returns and two `and … or` defaults, not tangled flow), which blocks the next tag, and **five files new to the 1000–1500 band** with no disposition (`core/Compat.lua` 1022, `modules/Pad_Render.lua` 1013, `settings/SchemaMembers.lua` 1026, `tests/test_autothank.lua` 1124, `tests/test_callout_popup.lua` 1369), while `locales/enUS.lua` left it. Nothing released since 1.0.0, so this is owed at the next release run. | Before the next tag: refactor `AT.Macro` (performance-§11: split the emote half and the whisper half into named helpers, characterization test first) or rule on it; cut the four-suite release bundle; give the five band files dispositions. |
| QC-44 | `audit-review-history` (the issue store's `state:` label is the decision record) | Info | — | Issues #16, #17, #18, #19 and #20 are **closed** yet labeled `state:untriaged` (built and shipped: combined actions, pings, markers, auto-thank, combo callouts). | Relabel each `state:done`. |

## Recorded deviations (ratified register rows; accepted, excluded from the tallies)

Each row was read in `docs/ARCHITECTURE.md` → `## Documented deviations` (`:592-608`), its cited rule
checked against v2.127.0, its trigger evaluated against this tree, and its evidence ids resolved.

| ID | Rule (row) | Decided | Status at this run |
|---|---|---|---|
| QC-R1 | `standalone-windows`, `library-stack-§8`: the callout popup and the icon browser close with `SettingsFrameTemplate`'s `ClosePanelButton` | 2026-10-17 | Accepted. Close-button grep returns the wrapper definition (`core/CoreSetup.lua:114`) and library files only. Trigger not fired. |
| QC-R2 | `standalone-windows`: those two windows are built from `SettingsFrameTemplate`, painted by the owner facade | 2026-10-18 | Accepted; trigger not fired. |
| QC-R4 | `testing`: `tests/run.lua` wraps the kit's AceDB fake to add `char` | 2026-10-21 | Accepted; kit 68's AceDB fake still models no `char` (`grep` of `tests/_kit/mock_record.lua` and `mock_base.lua` finds none). |
| QC-R5 | `library-stack-§7`, #47: the restriction tracker and its four readers copied from DropWatcher | 2026-10-22 | Accepted; LibKa0s#49 resolves; LibKa0s v1.124.1's Compat publishes none of the four readers; no trigger condition holds. |
| QC-R6 | `frame-layering-§1`, `frame-layering-§4`: dial header `FULLSCREEN`; preview window and modals as level bands; modals clamped, not toplevel | 2026-10-24 (widened 2026-10-25, bands 2026-11-01) | Accepted; cites commit SHAs (QC-25 closed); trigger not fired. |
| QC-R7 | `library-stack-§7`: IconStyle and the glow lifecycle kept; only the stateless driver adopted | 2026-10-22 | Accepted; LibKa0s#56 resolves; trigger not fired. |
| QC-R8 | `frame-layering-§1` T1: the Comms Pads at `DIALOG` | 2026-11-01 | Accepted; issue #14 resolves (closed, `state:done`); trigger not fired. |
| QC-R9 | `frame-layering-§4`: the dial's secure full-screen catcher | 2026-10-25 | Accepted (was QC-30); frame-layering-§4 still rules only on transient popups (`frame-layering.md:88`); trigger not fired. |

The ninth row (`options-ui-§17`) is **not** accepted: its trigger fired, QC-35.

## Adoption declines on record (for collation; no issue filed by this audit)

This audit files no GitHub issues. The library adoptions this addon declines, each already held in the
register or outside any rule's reach, for the owner's later review:

- `LibKa0s-Compat-1.0` restriction tracker and readers, kept local (LibKa0s#49) — row QC-R5.
- `LibKa0s-Glow-1.0` lifecycle and IconStyle, kept local; only the stateless driver adopted (LibKa0s#56) — row QC-R7.
- `LibKa0s-Sim-1.0` simulator: not adopted (the addon runs none; only `Sim.SampleCrowd` is read) — not a finding (library-stack-§7, a non-adopter).
- `LibKa0s-Item-1.0`: vendored, not wired — not a finding.

## Prior IDs verified closed this run

QC-03 (test_disabled steps 6 and 8 now complete), QC-08 (compat count 66 in both places), QC-17 (degraded
help row uses two spaces, `settings/Slash.lua:288`), QC-18 (now the stale-row QC-35), QC-19 (`Delete group…`,
`Delete pad…`, `Delete dial…`, `Duplicate group`), QC-20 (`.pkgmeta` ignores `media/logos/*.jpg`), QC-21
(modals clamped, register row widened), QC-22 (`taint.md` and `known-limitations.md` spilled and
registered; its hub-shape half continues as QC-36), QC-23 (named state complete in `schema.md`), QC-24
(no "Master alpha" or "share string" left in live docs), QC-25 (row cites SHAs), QC-26 (BuiltIns lines
LOAD-BEARING (b)), QC-27 (hub points at `LAYERS`), QC-28 (suite sharded, 16 shards), QC-29 (binding
`read_globals` dropped), QC-30 (ratified as row QC-R9).

## Checked and not filed

- **Disabled state** — one latch, two holds; every feature event, bus receiver, unit-filter frame and
  AceTimer handle torn down; AceDB profile callbacks kept (sanctioned, slash-commands-§7); the slash
  surface keeps every reserved verb live; `skin` and the feature verbs refuse on one line; `probe` is
  refused while disabled, which the rule allows (a host MAY list it in `liveVerbs`).
- **Clients (`Retail · Forever`)** — dual TOC, no gating line, no `WOW_PROJECT_*` outside a comment, the
  per-client feature table exists (misplaced, QC-36), both kit profiles green, smoke file covers Forever
  (103 mentions), badge and supported-clients sentence correct; seed lists re-validated per client
  (`docs/validate-seeds.md`, `docs/seed-research/`).
- **Quirks files** — both blocks whole and byte-identical to v2.127.0. The own sections file the ping,
  marker and aura entries once, in `midnight-quirks.md`, as *Client:* Retail and Forever (both read in
  both clients' source); `forever-quirks.md`'s own section says so. Recorded as a defensible single-copy
  choice, not filed.
- **Launcher, key binding, skin** — one object, brand label, roster-exact entries, no host `OnClick` or
  `OnTooltipShow`; `Bindings.xml` shaped per launcher-§6; skin seam, `mode = "test"`, no `stockDefault`,
  no `EllesmereUIDB`.
- **Vendoring** — both diffs clean (one declared `media/sounds` absence); provenance and icons lines in
  `CLAUDE.md`, none in the README; README credits match `all`; re-vendor store covers 28 of 28 tags.
- **Line endings** — pin, carve-outs, 20 binary marks, body byte-identical, 0 stragglers, kit gate wired.
- **Packaging** — checks (a), (b), (c) print nothing.
- **Notation** — 13 `§N.M` hits in live docs, all citations of the addon's own design spec
  (`spec §9.2`, "the Forever port design §4.4"), none of the standard; 536 `filename-§N` citations (117
  distinct) over the live tree, all in range; no live-doc `path:line` citation.
- **Bus, events, hooks** — no literal message; PascalCase tails; per-event pcall registration; every
  `HookScript` is on the addon's own frames except `SettingsPanel` and `ColorPickerFrame`, both present
  at `wow-ui-source@440c243`; no Blizzard handler call writing Blizzard state.
- **Settings** — no `ScrollUp-Up` arrows, no `LSM30_`, no host `SetBinding`/`Keybinding` widget, no
  absolute `SetFrameLevel`, no literal `SetFrameStrata("…")`, page jump combat-gated against the
  recorded id (`settings/Editors.lua:711-728`); display characters inside the safe set (the one `→` is a
  debug-console line).
- **README** H1 dropping the brand is allowed (documentation-§1 item 1); Usage runs past five paragraphs,
  which item 5 says is not a breach.
