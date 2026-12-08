# 04 — Technical design: Ka0s Quick Comms

How to close each deviation in `02_DEVIATIONS.md`, keyed by ID. Nothing here changes player-visible
behavior except QC-32's storage path (with a migration) and QC-33's retry (same behavior, cancelable).
Every Lua change is gated by both kit profiles and `luacheck .` (0/0), per the root `CLAUDE.md` gate.

## Code

### QC-33 — the skin-notice retry on a cancelable timer (`core/SkinSetup.lua`)

- Replace `noticeWaiting` + `_G.C_Timer.After(NOTICE_RETRY, …)` in `NS.MaybeShowSkinNotice` with an
  AceTimer handle beside `pickerTimer`: `noticeTimer = NS.addon:ScheduleTimer(function() noticeTimer = nil;
  NS.MaybeShowSkinNotice() end, NOTICE_RETRY)`, guarded by `if not noticeTimer`.
- Cancel it where the login timer is canceled (`core/SkinSetup.lua:510`, reached from `NS.HideSkinPicker`,
  which `NS.StandDown` already calls), so the stand-down takes both.
- Keep the stood-down branch at `:593-597` as it is: once the timer cannot fire after a stand-down, the
  `skinNotice` write it can make is reached only from a player's act or a stand-up.
- Test: in `tests/test_disabled.lua` (or the skin-notice suite) force the combat refusal, assert one armed
  AceTimer, disable through the seam, assert `#m.__timers() == 0` and no `global.skinNotice` write; comment
  `-- red under: restore C_Timer.After in NS.MaybeShowSkinNotice`.
- Risk: none for players; AceTimer is already embedded (`NS.addon:ScheduleTimer` is used at `:636`).

### QC-32 — `db.global.probe` (`settings/SlashVerbs.lua`, `core/Database.lua` / migrations)

- `probeStore` reads and creates `g.probe` (keyed by client key as today: `g.probe.retail`, `g.probe.forever`).
- Add one migration step to `NS.MIGRATIONS` (raising `NS.SCHEMA_VERSION`) that, when `g.probes` is a table
  and `g.probe` is nil, moves it across (`g.probe = g.probes; g.probes = nil`). It touches `global`, so it
  runs once per account; it must be idempotent under the profile callbacks that also run the runner.
- Strings `:508`, `:663` name `QuickCommsDB.global.probe`; `probe clear` (`:681`) clears `g.probe`.
- Docs: hub row `docs/ARCHITECTURE.md:136`, `docs/slash-dispatch.md`, `docs/schema.md` (named state list).
- Tests: existing probe cases re-pointed; one migration case (a saved root with `global.probes` comes back
  under `global.probe`, the old key gone).
- Alternative, if the owner prefers the plural: do not diverge locally; ask upstream to amend
  slash-commands-§2 and debug-logging-§15, then conform.

### QC-40 — the color-picker hook (`settings/Editors.lua`)

- Preferred: ask LibKa0s-IconBrowser-1.0 for a picker-owner seam (an `onPickerOpen(swatch)` /
  `onPickerClosed` callback on the lease spec, or `IB.PickerOwner()`), then drop `Ed.TrackPicker`'s
  `HookScript` and drive `pickerOwner` from the callback. Upstream item, not a local fix to `libs/`.
- Until the library answers: record a register row citing `options-ui-§19` (what differs: one self-gating
  `OnClick` hook on the browser's pooled ColorPicker frame; why: the widget is the library's, so no
  `"OnRelease"` is ours to overwrite, and the body answers only while `swatchOf` names it; trigger: the
  library's picker-owner seam). That turns the finding into a ratified state, which the standard requires
  of any decline.

## Tests

### QC-39 — `debug diagnostics` while disabled (`tests/test_disabled.lua`)

- In step 7, after the `NS.COMMANDS` loop, dispatch `debug diagnostics` while stood down and assert: no
  refusal line, `RunDiagnostics` reached (spy on `NS.DebugLog.RunDiagnostics` or count `D:Report` calls),
  addon still stood down. Comment `-- red under: test "diagnostics" after the stood-down guard in the debug handler`.

## Docs and TOC

### QC-31 (+QC-16) — `## Reporting a bug` (`README.md`)

- Restore the body to the three bullets and the closing note, verbatim, with `/qc`. Delete lines 167-173;
  that also removes the `<id>` placeholder (QC-16).
- Where the probe instructions go: `docs/forever-probes.md` (QC-34) is their home for the owner; if players
  should see them, one Troubleshooting row ("On WoW Forever a place shows the wrong callouts | Type `/qc probe`
  inside it and include its lines with your report") keeps them player-facing without touching the fixed
  section. The `why`/`check`/`preview list` sentence belongs in Usage, written without a placeholder.
- De-AI pass on the edit (documentation-§1).

### QC-34 — `docs/forever-probes.md`

- One entry per open probe: PING-3, MARK-6, THANK-2, THANK-7 (and any other Forever entry in
  `docs/smoke-tests.md` marked UNVERIFIED for Forever). Each: what to type (`/qc probe`, `/qc check <id>`, or
  the steps), what to read, the safe default the code ships (e.g. PING-3: the Ping action is baked anyway and
  a client with no `C_Ping` drops it; THANK-7: the per-rank ids ship and an empty list would hide the toggle),
  and a blank `Result:` line the owner alone fills, dated with the build.
- `docs/forever-quirks.md`'s own section cites the sheet; `docs/known-limitations.md` lines keep their summary
  and link it; the hub's Conditional table gains `| forever-probes.md | Present | Clients includes Forever
  and four Forever probes are unanswered (documentation-§3) |`.

### QC-35 — retire the `options-ui-§17` register row

- Walk the eleven pairs in `settings/SchemaMembers.lua` (the Shine tint and both bloom pairs on Buttons and
  Slices, Pointer color, Dot border color, Indicator background, the font color in the Slice labels and
  Group labels blocks): for each, confirm that while its `disabledIf` holds nothing reads the swatch's color
  or alpha (the render path skips the feature). All confirmed → delete the row (`docs/ARCHITECTURE.md:607`).
  Any pair read while dimmed (an alpha that still applies) → drop that pair's `disabledIf` instead.
- Comment on issue #11 with the ruling (WowAddonStandards#13 → #17, v2.122.0) so the `state:will-not-do`
  reads as superseded.

### QC-36 — hub shape

- Move `### Per-client features` (`docs/ARCHITECTURE.md:112-139`) whole into `docs/module-map.md`; the hub's
  Module Map summary names the table beside its one link (clients-§4, v2.124.0).
- Move `## Skins`, `## Tooltip placement` and `## The open and close animations` out of the hub: into Tier 3
  docs (`skins.md`, `tooltip-placement.md`, `animations.md`, each registered in the Addon-specific table) or
  their natural Tier 1 homes (`data-flow.md`, `settings-panel.md`), leaving a one-line pointer if a pointer
  is wanted. Target: the hub under ~400 lines.

### QC-37 — the TOC comment

- Above `defaults\GameIds_Clients.lua` (`QuickComms.toc:124`): `# LOAD-BEARING: reads NS.GameIds' Retail lists
  (defaults\GameIds.lua and defaults\GameIds_Instances.lua, above) at file scope and picks the client's own
  through Compat.ClientKey().` The kit's `test_toc_paths` checks the paths it names.

### QC-38 — the §11 comment

- Beside `SE.NewButton` and `SE.NewThankButton` (`modules/SendEngine.lua`): "A secure-macro sender
  (events-frames-taint-§11): the player's click runs the macro, so the seam, player-act and hardware-event
  clauses hold by construction; length (Bake's 255-byte refusal), lockdown (lock notes) and test mode
  (disarmed, printed) are enforced in code."

### QC-41 — doc and config drift

- `docs/ARCHITECTURE.md:554` trigger → "Clients value `Retail · Forever` includes Retail (client-quirks-§1,
  documentation-§3 since v2.117.0)".
- `.pkgmeta:11` comment → "owed only while a `.claude/` is tracked (packaging); untracked and ignored today".

### QC-42 — `.luacheckrc`

- Delete `.luacheckrc:73-76` (the `core/EUIBridge.lua` stanza and its comment). Lint stays 0/0.

## Release process

### QC-14 — before the next tag

- `AT.Macro` (`modules/AutoThank.lua:95-116`, CCN 16): characterization test first (`tests/test_autothank.lua`
  already pins its outputs; add the missing branches: no whisper command, the cap leaving no room), then split
  into `emotePart(caster)` and `whisperPart(caster, buff, settings, room)` named for what they build
  (performance-§11; no anonymous helper, no per-call table).
- Cut the release run (`bash tests/_kit/run-automated-tests.sh --release <version>`), which writes the
  four-suite bundle; give the five new band files dispositions in `RESULTS.md`.

### QC-44 — labels

- `gh issue edit 16 --remove-label state:untriaged --add-label state:done`, and the same for 17-20.

## Ordering constraints

- QC-31 before or with QC-34: the README probe text moves into the sheet, so write the sheet first.
- QC-32's migration lands in the same commit as the key change (savedvariables).
- QC-36 before the next `/dev-copilot:sync-docs`, so the sync runs over the final hub shape.
- QC-14 last: the release run measures the tree the other fixes leave.
