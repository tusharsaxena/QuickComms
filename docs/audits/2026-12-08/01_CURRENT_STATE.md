# 01 — Current state: Ka0s Quick Comms

Audit run **2026-12-08**, read-only, on branch `feat/2026-12-08-collection-sweep` at
**`fd7df7d`** (`fd7df7dc9b4cc706b73cb4ecca4589c6b842b885`, clean tree: `git status --porcelain` printed
nothing at the start of the run). Nothing outside this folder was written.

## What this was measured against

| Item | Value |
|---|---|
| Repo kind | **Addon.** `dev-copilot-profile` reported `profile=wow`, `kind=addon`, `reason=toc:## Interface`; the discriminator agrees (root `QuickComms.toc`) and `standards/ADDONS.md` lists it in the addon table (row *Ka0s Quick Comms*). The whole addon rule set applies. |
| Standard | **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**, `standards/STANDARDS.md` line 1 |
| Source | **Sibling checkout** `../WowAddonStandards` at **`969d90b`** (`969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`). All three currency checks passed: `git status --porcelain` empty; `HEAD` equal to the hash `git ls-remote origin refs/heads/master` reports (`969d90b…`); no network copy fetched, so no `diff -rq` was owed. `AUDIT.md`, `standards/STANDARDS.md`, the section files under `standards/standards/` and `standards/ADDONS.md` were read from it. |
| Playbook | `AUDIT.md` from the same checkout (step 1 to step 8, the hard rules) |
| Roster row | `ADDONS.md`: Clients **`Retail · Forever`**; Launcher menu entries **Enabled · Locked · Test mode · Show window (its Comms Pads)**; Skin picker preview **test**; Sim mode checkbox **none** |
| Prior audits | `docs/audits/2026-10-13/` (v2.80.0) and `docs/audits/2026-10-25/` (v2.88.0), prefix **`QC-`**. Recurring IDs are reused; new ones continue at **QC-31**. |
| Library | LibKa0s **v1.124.1** (root `CLAUDE.md`, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`), sibling `../LibKa0s` tag `v1.124.1` = `4b3d69b`, the same hash `origin` reports for the tag. Test kit `Kit.VERSION = 68` (`tests/_kit/framework.lua:20`). |

The addon is **released**: tag `1.0.0-release`, `## Version: 1.0.0`, `## X-Curse-Project-ID: 1765410`,
README `| 1.0.0 | 2026-10-26 |`. 393 commits have landed since 2026-10-25 and none is released yet, so
every rule that commences "at the addon's next release" binds the next tag, which has not been cut.

## Layout (layout)

- Source folders `core/ defaults/ locales/ modules/ settings/`, plus `tests/`, `tools/`, `docs/`, `media/`,
  `libs/`. Root: `QuickComms.toc`, `Bindings.xml`, `README.md`, `CLAUDE.md`, `DEPENDENCIES.md`, `LICENSE`,
  `.luacheckrc`, `.pkgmeta`, `.gitattributes`, `.gitignore`. `.claude/`, `.superpowers/` and
  `.pytest_cache/` exist on disk, untracked and git-ignored.
- **Cap census** (default scope, `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`): 190 files,
  68,959 lines; largest `modules/Library.lua` 1458; **nothing over 1500**; **eleven** files in the
  1000–1500 band. The hub's `### Files over the 1500-line cap` (under `## Documented deviations`) says
  "Nothing is over the cap today" and names the same eleven, "recounted 2026-12-02". The kit gate
  `test_layout_cap` runs green in the suite.
- `tools/` holds the Python derivation tools (`tools/seeds/`, `tools/derive-gameids.py`), the texture
  generators and `render-shine-preview.lua`; `.pkgmeta` ignores `tools`; none is in the TOC.
- `Bindings.xml` at the root beside the TOC, five `CLICK` bindings, every one
  `category="BINDING_HEADER_QUICKCOMMS"`, no `header`, no `default`, no Lua; Toggle Comms Pads first. The TOC
  names it only inside a comment (`QuickComms.toc:239`), never as a load line; `.pkgmeta` does not ignore it.
- Logos, TGA header read with `od` (not `file`): `media/logos/quickcomms.logo.128.tga` type 2, 128×128,
  32 bpp; `media/logos/quickcomms.logo.tga` type 2, 300×300, 32 bpp. `.png` and `.jpg` sources are
  committed and ignored by `.pkgmeta`.

## TOC (toc-file)

`## Interface: 120105, 16001` (Retail 12.1.5 and Forever 1.60.1) with **no** load-gating line, as a
`Retail · Forever` row requires (toc-file-§3). Title `Ka0s Quick Comms`; `## IconTexture` names the
128 logo; `## SavedVariables: QuickCommsDB, QuickCommsPerfDB`; `## OptionalDeps` carries `EllesmereUI` and
no `## Dependencies`; `## X-Standard` present; `## X-Curse-Project-ID: 1765410`. The six groups are in
order, LibKa0s as one `libs\LibKa0s\LibKa0s.xml` line after Ace3. Every listed line carries a
`LOAD-BEARING` or `Conventional` comment **except `defaults\GameIds_Clients.lua` (`:124`)**, whose position
is load-bearing (QC-37). The kit's `test_toc_paths` suite (kit 68) is declared and green.

## Libraries (library-stack)

- Ace3 set, LibSharedMedia, LibDataBroker, LibDBIcon, LibCustomGlow and LibKa0s, all vendored.
- **Vendor drift**, against `git archive v1.124.1` of the sibling: `diff -r <tag>/LibKa0s libs/LibKa0s`
  prints exactly one line, `Only in …/LibKa0s/media/sounds: callout`; root `CLAUDE.md` carries no
  `LibKa0s sounds:` line, which means `none`, so that line is the declaration working. `diff -r
  <tag>/testkit tests/_kit` is **empty**. `LibKa0s icons: all (icon browser).` and every icon ships.
- Eighteen majors wired, each through one setup file with a descriptor and a degradation stub
  (`core/CoreSetup.lua`, `core/DebugLogSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`,
  `core/PerfSetup.lua`, `core/LifecycleSetup.lua`, …); `tests/test_surface_parity.lua` holds the stubs to
  the live surfaces. Library-stack-§7 adoption declines are held in two register rows (restriction
  tracker, LibKa0s#49; IconStyle and the glow lifecycle, LibKa0s#56). `LibKa0s-Sim-1.0` is read only for
  the sample crowd and the addon runs no simulator (a non-adopter is not a finding).

## Architecture, bus, events, compat

- AceAddon object in `core/QuickComms.lua`; the stand-down latch is `core/LifecycleSetup.lua` (one latch,
  holds `disabled` and `perf`); `NS.StandDown` unregisters every `NS.FEATURE_EVENTS` row, stands the bus
  down and runs every module's `NS.STAND_DOWN` step (`core/QuickComms.lua:47-55`).
- Bus: `core/Bus.lua` declares nine `Ka0s_QuickComms_<Event>` wire names, PascalCase tails; no literal at a
  call site (grep empty).
- Events registered per event through `NS.SafeRegisterEvent` / `SafeRegisterUnitEvent`; rejected names
  kept in `NS.rejectedEvents` and reported by the `[Init]` line and the diagnostics report. Auto-thank's
  `UNIT_AURA` sits on a private unit-filter frame (events-frames-taint-§1's carve-out), unregistered at
  stand-down.
- Compat: `core/Compat.lua` publishes **66** shims by documentation-§3's grep, the number
  `docs/compat-layer.md` states. No `WOW_PROJECT_*` / `GetBuildInfo` read outside a comment; no ForeverDB
  read (clients-§11 grep empty).
- Chat sent as the player: every send is a secure macro (`modules/SendEngine.lua` `SE.Arm`,
  `type = "macro"`, `macrotext`) on a `SecureActionButtonTemplate` the player clicks, plus auto-thank's
  Thank button (`SE.NewThankButton`). No `SendChatMessage` anywhere.

## Settings, slash, launcher, skin

- Write seam `NS.SchemaRuntime.Set` (LibKa0s-Schema); registry writer `modules/Library.lua`; named
  non-setting state listed with owner modules and writers in `docs/schema.md` (QC-23 closed).
- `/qc` dispatcher on LibKa0s-Slash with 24 `NS.COMMANDS` rows; `probe` is a top-level row
  (`settings/Slash.lua:75`) whose reports go through `D:Report`, and which stores under
  `db.global.probes` (QC-32). `liveVerbs` is `SlashLib.LIVE_VERBS` plus `profile`.
- Launcher: one object, `label = NS.BRAND` ("Ka0s Quick Comms"), `isEnabled`/`setEnabled`,
  `isLocked`/`toggleLock`, `isTestMode`/`toggleTestMode`, `isWindowShown`/`toggleWindow`, matching the
  roster column; `debug` and `debugAtEnable` passed (`core/LauncherSetup.lua:50-75`).
- Skins adopted (`core/SkinSetup.lua`, owner `QuickComms`), picker preview `mode = "test"` (`:470`) as
  the roster records.

## Disabled state (slash-commands-§7)

One latch with two holds; 30 registration lines and 38 unregister/cancel lines over the TOC-derived load
list. `tests/test_disabled.lua` (573 lines) walks the ten steps with `-- red under:` comments, including
`__fireUnconditional` per event (step 6) and the disabled key press (step 8); QC-03 is closed. Two gaps
remain: the skin notice's `C_Timer.After` retry (QC-33) and the `debug diagnostics` form not dispatched
while disabled (QC-39).

## Tests, lint, complexity, performance

- `ka0s-bounded lua tests/run.lua`: **2147 passed, 0 failed, 1 skipped, 2148 total (16 shards)**, exit 0.
  Under `KA0S_KIT_CLIENT=forever`: the same counts, exit 0. The skip is the kit's diagnostics opt-out
  case, which does not apply to an addon keeping the default.
- `ka0s-bounded luacheck .`: **0 warnings / 0 errors in 189 files**. `.luacheckrc` excludes `libs/`, the
  frozen stores, `docs/brainstorm/`, `_dev/` and `tests/_kit/`; the test tree is linted; no top-level
  `ignore`; one stanza names a deleted file (QC-42).
- Complexity (sighted runner, `--no-bundle`): **1 warning, max CCN 16**, 6154 functions, 53,628 NLOC;
  the runner reports the newest bundle `20261104-042401` (`7455a75`) **213 commits behind HEAD**. The warned
  function is `AT.Macro` (`modules/AutoThank.lua:95`), CCN 16 (QC-14).
- Perf harness wired (`core/PerfSetup.lua`), `docs/performance.md` and `docs/perf-analysis/README.md`
  present.

## Packaging and line endings

- `.pkgmeta`: `package-as: QuickComms`, no `externals:`, every unconditional and conditional entry
  ignored; checks (a), (b), (c) print nothing.
- `.gitattributes` (`line-endings`): pin `* text=auto eol=crlf` (line 26), `*.sh text eol=lf` and
  `*.py text eol=lf` (36-37), 20 `binary` marks; the 84-line body is **byte-identical** to
  line-endings-§5's client-bound canonical body (CR-stripped diff empty), no tail. Working-tree check (e):
  **0** tracked files disagree with the pin. The kit's EOL gate (kit 68) runs in the suite.

## Root docs and docs/

- `README.md`: H1 `# Quick Comms` (allowed: TOC title and launcher label carry the brand); the five
  badges, standard badge bare, WoW badge `Midnight_12.1.5_and_Forever_1.60.1`; "Supports Retail and WoW
  Forever." opens the description; Screenshots, Usage (names `/qc skin`), How the callouts work,
  Auto-thank, FAQ, Troubleshooting (with the report row), Reporting a bug, Issues, Version History,
  Credits (Game-icons with authors and the modified-marks statement; Open Iconic; Phosphor). No logo, no
  library inventory, no numbered list, no font text. **Reporting a bug carries two extra bullets and an
  extra paragraph (QC-31), one of them with an angle-bracket placeholder (QC-16).**
- `CLAUDE.md`: stub shape, `## Standards compliance (read first)`, green-gate line, provenance line with
  the icons line directly under it.
- `DEPENDENCIES.md`: runtime, development (lua5.1, luacheck, lizard via pipx, python3 + pytest),
  release; verify commands.
- `docs/`: the trio; Tier 1 all six; Tier 2 present: `perf-analysis/README.md`, `slash-dispatch.md`,
  `profiles.md`, `debug.md`, `midnight-quirks.md`, `forever-quirks.md`, `compat-layer.md`, `taint.md`,
  `known-limitations.md`; `message-bus.md` *Not applicable* (9 messages). **`forever-probes.md` absent**
  although four Forever probes are open (QC-34). Both quirks files carry their own catalog's block,
  stamped v2.127.0, byte-identical to the section file (`forever-quirks.md` lines 12-318 vs
  `forever-quirks.md` of the standard; `midnight-quirks.md` lines 6-324 vs `client-quirks.md`). No retired
  doc, no non-canonical Tier 1/2 filename, no `docs/pending/`.
- `docs/ARCHITECTURE.md`: **630 lines**, the ten mandated sections plus `## Skins` (166 lines),
  `## Tooltip placement` and `## The open and close animations`; the `## Documentation map` has the four
  tables and covers every live `.md` under `docs/` exactly once; Module Map has spilled to
  `module-map.md` but the per-client feature table stayed in the hub (QC-36).
- `## Documented deviations`: nine rows; eight accepted (QC-R1, QC-R2, QC-R4..QC-R9), one whose trigger has
  fired (QC-35).
- Issue store (`gh issue list --state all`): 25 issues, `state:`/`severity:` labels, no `[status]`
  prefixes; #11 is `state:will-not-do` and carries the stale register row; #16–#20 are closed but still
  labeled `state:untriaged` (QC-44).
- Re-vendor store: 28 tags vendored since the store opened (2026-10-22), 28 recorded, none unrecorded.
- `docs/superpowers/` files added after 2026-10-25: three specs and two plans, all date-and-topic named;
  both plans pair with a spec.
