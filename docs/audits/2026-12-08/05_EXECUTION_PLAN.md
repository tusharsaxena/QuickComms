# 05 — Execution plan: Ka0s Quick Comms

Ordered, checkable steps for the remediation engagement, each tied to its deviation ID in
`02_DEVIATIONS.md` and designed in `04_TECHNICAL_DESIGN.md`. Counts here match `02`: **14 roots** (11 Low,
3 Info) and **15 including the one dependent** (QC-16, derived from QC-31); **11 MUST roots**, 12 with the
dependent. Every sprint ends on the green gate: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua`,
`luacheck .` (0/0), `python3 -m pytest -q tools/seeds`, each through `ka0s-bounded`. No commit, push or
version bump without the owner's word.

## Sprint 1 — code and its tests

- [ ] **QC-33** Re-arm the skin-notice combat retry on AceTimer in `core/SkinSetup.lua`
      `NS.MaybeShowSkinNotice`; cancel the handle beside `pickerTimer`; add the disabled-suite case that arms
      it, disables, and finds no timer and no `global.skinNotice` write (with `-- red under:`).
- [ ] **QC-32** Move the probe store to `db.global.probe` in `settings/SlashVerbs.lua` (`probeStore`, the
      two save lines, `probe clear`); add the one-time migration step moving `global.probes`; re-point the
      probe tests and add the migration case. (Or, by owner decision, raise the plural upstream instead.)
- [ ] **QC-39** Add `debug diagnostics` to `tests/test_disabled.lua` step 7 with its assertion and
      `-- red under:` comment.
- [ ] **QC-38** Add the events-frames-taint-§11 comment beside `SE.NewButton` and `SE.NewThankButton`.
- [ ] **QC-37** Add the `LOAD-BEARING` comment above `defaults\GameIds_Clients.lua` in `QuickComms.toc`.
- [ ] **QC-42** Delete the `core/EUIBridge.lua` stanza from `.luacheckrc`.
- [ ] Gate green under both kit profiles and lint.

## Sprint 2 — docs and the register

- [ ] **QC-34** Write `docs/forever-probes.md` (PING-3, MARK-6, THANK-2, THANK-7; blank `Result:` lines);
      cite it from `docs/forever-quirks.md`'s own section and `docs/known-limitations.md`; add the
      Conditional row to the hub's `## Documentation map`.
- [ ] **QC-31 / QC-16** Restore `README.md`'s `## Reporting a bug` to the fixed body; move the probe
      instructions to the sheet (and a Troubleshooting row if wanted) and the `why`/`check` sentence to Usage,
      with no angle-bracket placeholder; de-AI pass on the edit.
- [ ] **QC-35** Verify the eleven dimmed color pairs are wholly unread while dimmed; delete the
      `options-ui-§17` register row (or drop `disabledIf` from any pair still read); comment on issue #11.
- [ ] **QC-36** Move `### Per-client features` into `docs/module-map.md`; move `## Skins`,
      `## Tooltip placement` and the animations section out of the hub (Tier 3 docs registered in the
      Addon-specific table, or their Tier 1 homes); hub under ~400 lines.
- [ ] **QC-41** Fix the `midnight-quirks.md` trigger cell (`docs/ARCHITECTURE.md`) and the `.pkgmeta`
      `.claude` comment.
- [ ] **QC-40** Open the LibKa0s request for an IconBrowser picker-owner seam; until it ships, add the
      `options-ui-§19` register row naming the self-gating hook and the trigger.
- [ ] `/dev-copilot:sync-docs` over the result; regenerate `docs/test-cases.md` and the README `[tests]`
      badge in the same change as any case added in sprint 1.

## Sprint 3 — housekeeping and the release run

- [ ] **QC-44** Relabel issues #16-#20 `state:done`.
- [ ] **QC-14** Characterize and refactor `AT.Macro` (or record the owner's ruling on it); then, at the next
      release, cut the four-suite bundle (`bash tests/_kit/run-automated-tests.sh --release <version>`) and give
      the five new 1000–1500 band files their dispositions in `RESULTS.md`. The tag waits for zero functions
      above CCN 15 (automated-tests-§3).

## Not in this plan

The eight accepted register rows (QC-R1, QC-R2, QC-R4..QC-R9) stay as they are; each trigger was evaluated
and none has fired.

## Adoption declines, collated for the owner's review (no issues filed)

This audit filed no GitHub issue. The adoption declines on record, for one place to review later:

| Library surface | State | Where it is recorded |
|---|---|---|
| `LibKa0s-Compat-1.0` restriction tracker and its four readers (LibKa0s#49) | kept local, copied from DropWatcher | register row QC-R5 |
| `LibKa0s-Glow-1.0` lifecycle and IconStyle (LibKa0s#56) | kept local; only the stateless driver adopted | register row QC-R7 |
| `LibKa0s-Sim-1.0` simulator | not adopted (no simulator; `Sim.SampleCrowd` read only) | not a finding (library-stack-§7) |
| `LibKa0s-Item-1.0` | vendored, not wired | not a finding |
| IconBrowser picker-owner seam (new, QC-40) | to be requested upstream | this bundle |
