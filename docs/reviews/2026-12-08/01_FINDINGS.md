# 01 — Findings (review of 2026-12-08)

**Verdict: minor issues.** No correctness, taint or secret-value defect found in the shipped code. The
offline perf runner fails under the Forever profile. One new function sits above CCN 15, which blocks
the next release tag. The rest is evidence drift and small allocation nits.

**Scope:** `all`, the whole repository at `fd7df7d` (`feat/2026-12-08-collection-sweep`, clean tree).
The measurement ran over the whole addon. I read the code with most of the time on the secure writer
and the press path (`modules/SendEngine.lua`), the combat and restriction edge (`modules/Restrictions.lua`,
`modules/Situation.lua`), auto-thank and its toast (`modules/AutoThank.lua`,
`modules/AutoThank_Toast.lua`), the secret guards in `core/Compat.lua`, the migration runner
(`core/Database.lua`), the entry and latch (`core/QuickComms.lua`), the seams and stubs
(`core/CoreSetup.lua`, `core/DebugLogSetup.lua`, `core/TooltipSetup.lua`), and the code that changed
since the 2026-11-11 review (`git diff e76781d HEAD`, 102 files outside `docs/`). That code is the pad
close and settings marks, `/qc show`, the drag-strip place spec, the tooltip seam, the test-mode sample
toast, the emote browse tree, schema step 21 and `tools/seeds/seeds.py`. I read the settings pages and
the dial render path less closely.

Detected repo profile: `profile=wow kind=addon` (`dev-copilot-profile`, `reason=toc:## Interface`).
Clients: `Retail · Forever` (`WowAddonStandards/standards/ADDONS.md:35`).

## Measurement run

All Lua runs went through `~/.claude/dev-copilot/bin/ka0s-bounded`. Output was written to the session
scratchpad, not the repo. Kit revision 68 (`tests/_kit/framework.lua:20`, `Kit.VERSION = 68`), so the
complexity run is sighted.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 189 files | `ka0s-bounded luacheck .` |
| Headless suite, Retail | **pass**: 2147 passed, 0 failed, 1 skipped (2148 total, 16 shards) | `ka0s-bounded lua tests/run.lua` |
| Headless suite, Forever | **pass**: 2147 passed, 0 failed, 1 skipped (2148 total, 16 shards) | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` |
| The one skip | declared: `diagnostics contract: an addon that opts out ...` (this addon keeps the default) | same run |
| Test-case inventory | ran: **Total 2147**, Skipped 1 | `ka0s-bounded lua tests/run.lua --list` (to scratch) |
| Seed tool tests | **pass**: 17 passed | `ka0s-bounded python3 -m pytest -q tools/seeds -p no:cacheprovider` |
| Offline perf, Retail | **pass**: `bracketCaptureOff` 0.0 B, `dialPointerCaptureOff` 224.0, `dialPointerNoHarness` 224.0, `padRebuild12` 86676.4, `dialOpenClose` 47333.7, `situationRefresh` 2016.0 B/iter | `ka0s-bounded lua tests/perf.lua` |
| Offline perf, Forever | **fail**, 1 assertion: `dialOpenClose allocated 193289.7 bytes/iter, over its 53248-byte ceiling` (`padRebuild12` 80089.3). Same figure on a second run | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/perf.lua` |
| Complexity (sighted) | **pass** by the runner's verdict (non-gating): **1 warning**, max CCN 16, 6154 functions, 53628 NLOC, no blind or crashed files reported | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| Complexity, warned function | `./modules/AutoThank.lua:95: AT.Macro has 22 NLOC, 16 CCN` | the runner's shadow (`lizard_sighted.lua shadow`), then its fixed `lizard -l lua -L 1500 ...` invocation from the shadow, in scratch |
| `make test` | not applicable (no root `Makefile`) | — |
| Vendor sync | **clean**: `libs/LibKa0s/` and `tests/_kit/` equal LibKa0s `v1.124.1`'s `LibKa0s/` and `testkit/` (CR-normalized). The only difference is `media/sounds/callout`, which is absent here by declaration: `CLAUDE.md` carries no `LibKa0s sounds:` line, so none (library-stack) | `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit`, then `diff -rq --strip-trailing-cr` |
| Cross-addon, roster | 21 addons, derived from `ADDONS.md`'s *In-scope addons* table | the overlay's `set --` derivation |
| Cross-addon, class 1 (slash tokens) | **clean**: 40 roots, no collision, no raw `SLASH_*` in loaded source. QuickComms holds `qc`, `quickcomms` | the two loops, TOC-derived load lists |
| Cross-addon, class 2 (major minors) | **2 lines**: 19 addons on one set; LootHistory (`v1.128.0`) and TradeCraft (`v1.127.0`) on `Feed:5 ForeverDB:5 Recipes:1`. This is a re-vendor sweep in progress, not a QuickComms fault. QuickComms leases none of those three majors (grep of the load list for `LibKa0s-(Feed\|ForeverDB\|Recipes)` is empty) | the class-2 loop; tags from each `CLAUDE.md` |
| Cross-addon, class 3 (bytes) | **clean** among the 19 `v1.124.1` consumers: 0 CR-normalized content diffs in shared paths (raw `diff -rq` line counts are icon and sound subsets plus CR-only). Against the two newer-tag consumers, 12 paths differ, including `DebugLogDiagnostics.lua` (`DIAG_MINOR` 15 vs 16) and `WidgetsHeader.lua` (`HEADER_MINOR` 3 vs 4). LibStub keeps the higher minor, so with LootHistory or TradeCraft loaded, QuickComms runs those two newer files. That is the normal additive upgrade between releases, which the next re-vendor closes | `diff -rq --strip-trailing-cr QuickComms/libs/LibKa0s <a>/libs/LibKa0s`, art excluded |
| Cross-addon, class 4 (`## Interface:`) | **clean per slot**: Retail `120105` everywhere, Forever `16001` everywhere (15 dual, 3 Retail-only, 3 Forever-only) | the class-4 loop |

Committed artifacts that disagree with the fresh run:

- `docs/test-cases.md` matches the fresh `--list` byte for byte (CR-normalized). Total 2147, and the
  README badge (`README.md:7`, `Tests-2147%2F2147_passing`) agrees. **No drift.**
- `docs/performance.md:63-64` records `padRebuild12` at 86193.5 B and `dialOpenClose` at 46214.0 B
  (2026-11-15). Today's figures are 86676.4 and 47333.7, and Forever is not covered. See F-001 and F-003.
- `docs/automated-tests/RESULTS.md:89-90` (newest bundle `20261104-042401`, measured `7455a75`) says
  *Max CCN 15 across 4977 functions, 0 of them warned on*. Today: 16 and 1 warned. The runner's own line
  says the record is 213 commits behind HEAD. Being stale is not a finding by itself, because
  regeneration belongs to release. The warned function is F-002.

Standard: the sibling `../WowAddonStandards` checkout, clean, at `969d90b`, which equals `origin/master`
(`git ls-remote`). That is **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**. It is used as a guardrail
on the fix directions only.

## Medium

### F-001 — The offline perf runner is red under the Forever profile, and its dial scenario bounds only a ring of groups `[perf]` `[tests]`

- **Where:** `tests/perf.lua:65` (`padRebuild12 = 87040, dialOpenClose = 53248, situationRefresh = 2048,`),
  and the scenario at `tests/perf.lua:198` (`measure("dialOpenClose", 200, function()`).
  `docs/testing.md:146` names the perf suite as `lua tests/perf.lua` only (`| \`perf\` | \`lua tests/perf.lua\` ... | gates |`),
  while the `tests` row above it runs both profiles.
- **Problem:** under `KA0S_KIT_CLIENT=forever`, `dialOpenClose` allocates 193289.7 B per iteration,
  3.6x its ceiling and 4.1x the Retail figure from the same tree (47333.7). The scenario opens dial
  `d2` in a forced Mythic+ situation. On Retail that plan has 2 sections, so the dial opens on a ring of
  two groups. On Forever it has 1 section, so the dial opens straight onto that group's callout ring
  (a scratch probe of `NS.Surfaces.BuildPlan("d2", ...)` under each profile). A line hook on
  `modules/Anim_Ghost.lua:97` measured about 5x the ghost-captured textures per open and close on
  Forever: 102 against 22 line hits per iteration. The ceiling was calibrated on the Retail ring of
  groups alone, so the runner never measures a callout-ring open on Retail at all.
- **Impact:** the only number that bounds the open and close animations' cost covers the cheaper of
  the two shapes a dial opens in. The Forever profile shows the other shape costs about four times as
  much in the mock. Nothing gates it, because the documented perf command runs the Retail profile only.
  The mock inflates every figure (`tests/perf.lua:24-26`), so the real client's cost is **unverified**.
- **Reachability:** any Forever player who opens the default dial in a dungeon, and any Retail player
  whose dial opens on a single active group. Both happen on every open and close, out of and in combat.
  The bytes are the client's to collect.

### F-002 — `AT.Macro` is above CCN 15, so the next release tag is gated red `[complexity]`

- **Where:** `modules/AutoThank.lua:95` (`function AT.Macro(caster, buff, settings)`), CCN 16 and 22 NLOC
  in today's sighted run. It came in with `9cd7c4d` (CA-THX-2, 2026-11-11), after the 2026-11-11
  review's run.
- **Problem:** the release gate is zero functions above CCN 15 (`docs/automated-tests/RESULTS.md:14`,
  *The tag is gated on all four suites at `pass`, plus zero functions above CCN 15*). The committed watch
  list still says 0 warned (`RESULTS.md:89-90`), so the file on disk does not show the blocker.
- **Impact:** `/dev-copilot:bump-version` will refuse the tag until the function is split. Most of the
  CCN is defaulting (`or`/`and` on `send`, `emoteName`, the emote and whisper caps), not tangled flow.
- **Reachability:** maintainers, at the next release. No runtime effect.

## Low

### F-003 — `docs/performance.md` figures are stale, and `padRebuild12` has 0.4% headroom `[perf]` `[docs]`

- **Where:** `docs/performance.md:63` (`| \`padRebuild12\` | ... | 85 KiB, 3 notes ... | 86193.5 B (2026-11-15) |`)
  and `:64` (`| \`dialOpenClose\` | ... | 52 KiB, 1 note | 46214.0 B (2026-11-15; ...) |`).
- **Problem:** today's Retail run gives 86676.4 B (+482.9) and 47333.7 B (+1119.7). `padRebuild12` now
  sits 363.6 B under its 87040-byte ceiling, which is 99.6% of it. The write-up says nothing about the
  Forever profile (`grep -i forever docs/performance.md` is empty).
- **Impact:** the next small addition to a pad rebuild turns the runner red. The write-up reads as
  current when it is not.
- **Reachability:** maintainers reading the perf record. No runtime effect.

### F-004 — Debug-line arguments are built eagerly on the press and caster paths `[perf]`

- **Where:** `modules/SendEngine.lua:584-585`
  (`NS.Debug(TAG_S, "press %s on %s -> %s%s", tostring(meta.calloutId), tostring(meta.surfaceId),` /
  `table.concat(meta.chatTypes or {}, "+"), b.qcArmed and "" or " (disarmed)")`). Also
  `modules/SendEngine.lua:619-625` (`debugThank`: ten `tostring` and two `GetAttribute` reads on every
  click edge of a Thank button, called from `SE.OnClick` at `:630` before `actingPress`), and
  `core/Compat.lua:818-822` (`NS.Debug("Thank", "caster %s: name=%q ...", ...)`, five `tostring`/`PlainString`
  calls per considered aura).
- **Problem:** `NS.Debug` is the gated sink, but Lua evaluates its arguments before the gate. Every
  press concatenates its chat types (plus an empty table when there are none) inside the `sendClick`
  bracket, with logging off.
- **Impact:** small garbage per press and per stranger's buff. It also adds a little to the
  `sendClick` bucket figure that a capture reports.
- **Reachability:** every press of a pad button or dial wedge; every Thank click (two edges); every
  stranger's buff while auto-thank is on (default: the open world).

### F-005 — The ghost's reset allocates an empty table per texture that carries no mask `[perf]`

- **Where:** `modules/Anim_Ghost.lua:97` (`for _, mask in ipairs(t.qcMasks or {}) do t:RemoveMaskTexture(mask) end`),
  inside `resetSub`, which runs for every used sub-frame on every capture (`:307-308`).
- **Problem:** a texture with no masks makes a fresh `{}` just to be iterated.
- **Impact:** one table per captured texture on every open and close. That is about 11 per
  `dialOpenClose` iteration on Retail and about 51 on Forever (the F-001 line-hook figures halved for
  the loop's two line hits). It is a small share of F-001's bytes, and trivially avoidable.
- **Reachability:** any player who opens and closes a dial with an animation on (the shipped defaults).

## Non-findings worth recording

- **Taint / secure path.** Every attribute, state-driver, frame-ref, snippet and secure-frame write is
  in `modules/SendEngine.lua` and refuses in combat (`SE.Arm` `:124-137`, `SE.Disarm` `:142-153`,
  `SE.SetAttributes` `:292-300`, `SE.RunSnippet` `:312-316`). The PreClick re-bake returns in combat
  before writing (`:678`). The click hooks are `HookScript`, added after the header's `WrapScript`
  (`:93-98`). No `hooksecurefunc` / `SecureHook` on a Blizzard function exists in loaded source (grep
  over the TOC load list is empty), so `events-frames-taint-§9/§10` has nothing to check.
- **Secret values.** Every read in `core/Compat.lua` that feeds a comparison, a key or a format goes
  through `PlainString`/`PlainNumber`/`plainBool`/`IsSecret` first. That covers `SenderIsPlayer`
  `:747-766`, `AuraCaster` `:810-829`, `HelpfulAuraIds` `:842-854` (a partial list reads as `nil`),
  `InChatMessagingLockdown` (secret reads as locked) and `IsRestrictionStateActive`. `AT.OnAura` tests
  `IsSecret(info)` and `IsSecret(info.isFullUpdate)` before indexing further
  (`modules/AutoThank.lua:273-280`). The echo matcher never reads a chat line's text
  (`modules/SendEngine.lua:696-711`).
- **UNIT_AURA.** It is registered through `SafeRegisterUnitEvent(..., "player")` on a private frame,
  only while auto-thank is wanted (`modules/AutoThank.lua:295-306`). In combat it files one keyed entry
  per fight (`:268-271`), which closes the 2026-11-11 review's F-005. The toast's drag now writes
  through the schema seam (`modules/AutoThank_Toast.lua:226-230`), which closes that review's F-004.
- **Stand-down.** `NS.StandDown` unregisters every `NS.FEATURE_EVENTS` row and the tracked bus
  (`core/QuickComms.lua:47-55`). Each module's `STAND_DOWN` cancels its timers (Restrictions `:227-233`,
  Situation `:245-250`, SendEngine `:714-717`, the toast host `:402-415`). `tests/test_disabled.lua`
  walks `slash-commands-§7` steps 1-10, with `-- red under:` comments on steps 2-4, 5, 6, 7, 8, 9 and the
  latch. The new `/qc show` and the pad's close mark both refuse by hold (`settings/SlashVerbs.lua`
  `V.ShowPads`). The close mark is unreachable while stood down, because the pads are hidden.
- **Migrations.** The runner advances `schemaVersion` only after a step returns
  (`core/Database.lua:104-113`). Step 21 (`modules/Library_Migrate.lua`, `Lib.MigrateDialTipSide`) is
  idempotent and keeps any offset the player chose.
- **Seams and stubs.** The DebugLog stub answers `Report` and `Serialize`, which the new report verbs
  call (`core/DebugLogSetup.lua:76-85`). The tooltip seam reads the library at call time and attaches
  above the element without it (`core/TooltipSetup.lua:43-77`), and its fallback uses `NS.SkinColor`,
  which both skin paths define (`core/SkinSetup.lua:267`).
- **Seed tool.** `tools/seeds/seeds.py` fetches only over `urllib` with a fixed User-Agent and a 180 s
  timeout. It URL-quotes the build, checks the export's `Content-Disposition` build, and writes the
  cache through a `.part` rename. Nothing is evaluated or shelled out.
- **Anti-pattern greps (TOC load list, `git ls-files '*.lua'` minus `libs/`, `tests/`, `docs/`, `tools/`):**
  no literal `SetFrameStrata("`, no numeric `SetFrameLevel(`, no `GetBuildInfo` or `WOW_PROJECT_*` outside
  a Compat comment, no deprecated `GetSpellInfo`/`UnitAura`/`IsAddOnLoaded`/`GetContainer*`. The only raw
  `print(` calls are the printer's own sink and its pre-library fallback (`core/CoreSetup.lua:37,41,120`).
