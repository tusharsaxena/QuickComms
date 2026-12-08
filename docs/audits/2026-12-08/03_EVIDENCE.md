# 03 — Evidence: Ka0s Quick Comms

Every citation below was re-read at `fd7df7d` before it was written; quoted text is what the line holds
(CR stripped). Every count names its command and its scope. Commands ran from the repo root unless a
path says otherwise. `S` is the run's scratch directory outside the repo.

## E-0 — Run identity and standard source

```
$ dev-copilot-profile
profile=wow  kind=addon  repo=…/QuickComms  name=QuickComms  reason=toc:## Interface
$ git status --porcelain            # (empty)
$ git rev-parse HEAD                # fd7df7dc9b4cc706b73cb4ecca4589c6b842b885
$ git -C ../WowAddonStandards status --porcelain                 # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD                     # 969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master # 969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
```

`ADDONS.md:35`: `| Ka0s Quick Comms | … | Retail · Forever | Enabled · Locked · Test mode · Show window (its Comms Pads) | test | none |`

## E-MECH — The mechanical checks

### Headless suite, both kit profiles (bounded)

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
2147 passed, 0 failed, 1 skipped, 2148 total (16 shards)        exit=0   (101.8 s wall)
$ KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
2147 passed, 0 failed, 1 skipped, 2148 total (16 shards)        exit=0   (126.5 s wall)
```

The skip (retail run, output line 2092): `SKIP diagnostics contract: an addon that opts out lands the report
and leaves logging off — this addon keeps the default (Kit.diagnostics.enablesLogging is not false) …`.
README badge `Tests-2147%2F2147_passing` agrees with the passed count.

### Lint (bounded)

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 189 files                       exit=0
```

Scope, from `.luacheckrc:12-13`: `exclude_files = { "libs/", "docs/audits/", "docs/reviews/", "docs/revendor/",
"docs/brainstorm/", "_dev/", "tests/_kit/" }` — narrows to the vendored kit, the test tree is linted.
`.luacheckrc:15`: `-- No top-level \`ignore\`: a blanket suppression reaches every file (lint).` The only
`ignore` is the per-file `files["settings/Slash.lua"] = { ignore = { "212/self" } }`.

### Complexity (sighted runner, verbatim, bounded)

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
QuickComms 1.0.0 — automated tests — 20261208-013746
  complexity  pass  — 1 warnings (fun rate 0.00), 53628 NLOC / 6154 funcs, avg NLOC 8.0, avg CCN 2.4 (max 16) …
  verdict: green
  record:  newest bundle 20261104-042401 measured 7455a75, 213 commit(s) behind HEAD — its figures describe a tree this one is no longer
```

To name the warned function without writing into the repo, the same runner was run **with** a bundle on a
throwaway `git archive HEAD` copy under `S/copy` (its own one-commit history, so its `record:` line reads
"not an ancestor"); its regenerated `RESULTS.md` watch list:

```
| `AT.Macro` | 16 | `modules/AutoThank.lua` |  |
1000–1500: core/Compat.lua 1022 · modules/Library.lua 1458 · modules/Pad_Render.lua 1013 ·
settings/SchemaMembers.lua 1026 · tests/test_autothank.lua 1124 · tests/test_callout_popup.lua 1369 ·
tests/test_library.lua 1271 · tests/test_pad.lua 1069 · tests/test_page_groups.lua 1260 ·
tests/test_skin_flip.lua 1071 · tests/wow_mock.lua 1214
```

Committed watch list (`docs/automated-tests/RESULTS.md`, run `20261104-042401`): "Max CCN **15** … **0** of
them warned on; 7 file(s) in the 1000–1500 band", with `locales/enUS.lua` 1431 among them. Drift: `AT.Macro`
crossed 15; `core/Compat.lua`, `modules/Pad_Render.lua`, `settings/SchemaMembers.lua`,
`tests/test_autothank.lua`, `tests/test_callout_popup.lua` entered the band; `locales/enUS.lua` (now 744)
left it. `Kit.VERSION = 68` (sighted, crash bucket present); the run raised no blind or crashed file.

Release runs (`manifest.json` with a non-null `release`): `20261013-094801` (`"release": "0.1.0"`) and
`20261026-113818` (`"release": "1.0.0"`), whose `ANALYSIS.md:85` carries `## Preview and simulation data`.
Only one release run carries the watch list's *Accepted* entries, so none has held it across three release
runs (anti-pattern #53 not met).

### Vendored LibKa0s, against the provenance tag

```
$ git -C ../LibKa0s rev-parse v1.124.1        # 4b3d69b40345326510728e62fefcd3bbf177d8ef
$ git -C ../LibKa0s ls-remote --tags origin v1.124.1   # 4b3d69b… refs/tags/v1.124.1
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C S/lk
$ diff -r S/lk/LibKa0s libs/LibKa0s           # exit 1, one line:
Only in S/lk/LibKa0s/media/sounds: callout
$ diff -r S/lk/testkit tests/_kit             # exit 0, empty
$ grep -n 'Bundles \[LibKa0s\]' CLAUDE.md     # 1 hit: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
$ grep -n -A3 'Bundles \[LibKa0s\]' CLAUDE.md # next line: LibKa0s icons: all (icon browser).   (no sounds line = none)
$ grep -n 'Bundles \[LibKa0s\]' README.md     # none
$ grep -nE '^## (Libraries|Bundled libraries|…)' README.md   # none
$ grep -n 'WoW_Addon_Standard' README.md      # 6: ![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)  (bare)
```

### Line endings (`line-endings`)

```
(a) .gitattributes present
(b) 26:* text=auto eol=crlf
(c) 36:*.sh text eol=lf     37:*.py text eol=lf
(d) 20 binary marks
(e) git ls-files -z | xargs -0 sh -c '…' (the prompt's NUL-safe form, verbatim) | tr -cd "\0" | wc -c   →  0
body: diff <(head -84 CR-stripped .gitattributes) <line-endings-§5 client-bound body>  →  empty; file is 84 lines, no tail
```

Scope of (e): the whole tracked set, no exclusions (6,759 paths). The kit's EOL gate (kit 68) is in the suite.

### Packaging (`packaging`)

Checks (a), (b) and (c) from `AUDIT.md` step 4, run over a CR-stripped `.pkgmeta`: no output. `.claude`,
`.superpowers` and `.pytest_cache` are untracked and git-ignored, so (b) skips them.

### Re-vendor store (`audit-review-history`)

```
horizon=2026-10-22   vendored tags (payload walk, libs/LibKa0s + tests/_kit) = 28   recorded = 28
grep -vxF -f recorded vendored   → (empty)
```

### Layout census (`layout-§1`)

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | wc -l                     → 190
$ … | xargs wc -l | sort -n | tail -3      → 1369 tests/test_callout_popup.lua · 1458 modules/Library.lua · 68959 total
$ … | xargs wc -l | awk '$1>=1000 && $2!="total"' | wc -l                        → 11
```

Scope: the default denominator (tests/, tools/ and `docs/brainstorm/go-no-go/harness/QCTest.lua` in;
`libs/`, `tests/_kit/` out). No generated-data exemption is declared. Hub census:
`docs/ARCHITECTURE.md:609` `### Files over the 1500-line cap` … "Nothing is over the cap today." and the same
eleven band files, "recounted 2026-12-02".

### Registration census (TOC-derived load list, 89 authored `.lua`)

```
$ loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent' | grep -v ':\s*--' | wc -l   → 30
$ loadlist | xargs grep -nE 'Unregister(All)?Events?|UnregisterMessage|UnregisterBucket|CancelTimer|CancelAllTimers|:Cancel\(|SetScript\("OnUpdate", *nil\)' | wc -l → 38
```

### Notation and citation ranges (`documentation-§6`)

```
$ git ls-files -z -- '*.md' ':!:docs/audits/**' ':!:docs/reviews/**' ':!:docs/automated-tests/*/**' \
    ':!:docs/perf-analysis/*/**' ':!:docs/revendor/*/**' ':!:docs/seed-research/**' ':!:docs/superpowers/**' \
    ':!:docs/investigations/**' ':!:docs/brainstorm/**' ':!:libs/**' ':!:tests/_kit/**' | xargs -0 grep -nE '§[0-9]+\.[0-9]'
→ 13 hits, 12 "spec §…" and docs/settings-panel.md:80 "the Forever port design §4.4": the addon's own design docs, none of the standard
```

`filename-§N` ranges: every `\b[a-z][a-z-]+-§[0-9]+` over tracked `*.md`, `*.lua`, `*.toc`, `.luacheckrc`,
`.pkgmeta` (frozen stores, `docs/brainstorm/`, `libs/`, `tests/_kit/` excluded) — **536** citations, **117**
distinct — checked against `grep -c '^### [0-9]' standards/standards/<file>`: none out of range, none against
one of the eleven unnumbered files. Live-doc `path:line` citations (`[A-Za-z_/]+\.(lua|toc|xml|md|py):[0-9]+`
over the 26 live `.md`): **0**.

### Issue store

```
$ gh issue list --state all --limit 200 --json number,title,state,labels
25 issues; every one carries a state: and a severity: label; no "[status]" title prefix.
#11 CLOSED state:will-not-do  "Stop graying color pairs (options-ui-§17, anti-pattern #74)"
#16 #17 #18 #19 #20 CLOSED state:untriaged
$ gh issue view 13 --repo tusharsaxena/WowAddonStandards --json state,closedAt
{"closedAt":"2026-11-28T11:35:03Z","state":"CLOSED", …}
```

`docs/pending/` does not exist.

## E-31 — `## Reporting a bug` carries added text (QC-31, QC-16)

`README.md:162-175`:

```
162 ## Reporting a bug
164 - Type `/qc debug on` and reproduce the bug.
165 - Type `/qc diagnostics`.
166 - If the debug window isn't open, open it with `/qc debug`. Press **Copy**, copy the entire output, and include it with your bug report.
167 - On WoW Forever, if a dungeon, raid or battleground shows the wrong callouts, type `/qc probe` while
169 - On WoW Forever, if a dungeon or raid is missing from Preview as... or carries the wrong name, type
172 `/qc why`, `/qc check <id>`, `/qc probe` and `/qc preview list` write their read-outs to the debug
175 The report is added after the debug trace in the same window, so one copy carries both.
```

Rule: `documentation.md:82-94`, "Its body is **exactly** the following … Nothing else is added to the
section". Placeholder sweep: `tr -d '\r' < README.md | grep -nE '<[a-zA-Z][^>]*>' | grep -v '<br>'` → line 172
(`<id>`) plus the three `<https://…>` autolinks in Credits (links, not placeholders).

## E-32 — the probe store's key (QC-32)

`settings/SlashVerbs.lua:456-464`:

```
456 -- The probe store, `db.global.probes`, made on first use when `create`; nil before the database.
457 local function probeStore(create)
460     if type(g.probes) ~= "table" then
462         g.probes = {}
464     return g.probes
```

`:508` `L["Probe %d saved for %s (QuickCommsDB.global.probes; /qc probe clear empties it)."]`; `:663` the ids
probe's twin; `:681` `if store then NS.db.global.probes = nil end`. Rule:
`slash-commands.md:40` "a probe that records across a session stores under `db.global.probe`, **never** in a
SavedVariables global of its own"; `debug-logging.md:540` the same. `probe` is top-level
(`settings/Slash.lua:75`) and reports through `V.Answer` → `D:Report` (hub `docs/ARCHITECTURE.md:200-202`):
those two halves comply.

## E-33 — the uncancelable skin-notice retry (QC-33)

`core/SkinSetup.lua:593-605`:

```
593     if NS.IsStoodDown and NS.IsStoodDown() then
594         -- A stood-down addon shows nothing, but a seen record still silences the rest (SG-L3).
595         O.SkinNotice(nil, noticeStore, true)
596         return nil, "standdown"
600     if why == "combat" and not noticeWaiting and type(_G.C_Timer) == "table" and _G.C_Timer.After then
601         noticeWaiting = true
602         _G.C_Timer.After(NOTICE_RETRY, function()
603             noticeWaiting = false
604             NS.MaybeShowSkinNotice()
```

`noticeStore.set` writes `g.skinNotice` (`:587`). The stand-down cancels only the login timer:
`core/SkinSetup.lua:510` `if pickerTimer and NS.addon and NS.addon.CancelTimer then NS.addon:CancelTimer(pickerTimer) end`,
reached through `NS.HideSkinPicker` from `NS.StandDown` (`core/QuickComms.lua:54`). Rule:
`slash-commands.md:216`, "The skin notice's combat retry in the per-addon `core/SkinSetup.lua` … is the
measured case … Those copies are audit debt, filed against this bullet."

## E-34 — open Forever probes, no sheet (QC-34)

```
docs/smoke-tests.md:2907  - **PING-3. WoW Forever: the ping is placed and seen (R5).**
docs/smoke-tests.md:2948  - **MARK-6. WoW Forever: `/tm` is the command (UNVERIFIED).**
docs/smoke-tests.md:2970  - **THANK-2. Whether the caster reads for a stranger (R1).**
docs/smoke-tests.md:2990  - **THANK-7. Raid buffs only.** …
docs/known-limitations.md:53  - Whether WoW Forever's servers deliver a ping (PING-3), and whether a mark lands in combat or during an
docs/known-limitations.md:63    yet checked in game (THANK-7). …
docs/known-limitations.md:73    off is not yet measured (THANK-2); a buff whose caster cannot be read shows no toast.
$ test -f docs/forever-probes.md   → absent
```

Hub Conditional table `docs/ARCHITECTURE.md:546-559` has no `forever-probes.md` row. Rule:
`documentation.md:299` (Tier 2 row, v2.127.0) and `forever-quirks.md` §1 ("The probe sheet lives in
`docs/forever-probes.md` while any probe is unanswered").

## E-35 — a register row whose trigger fired (QC-35)

`docs/ARCHITECTURE.md:607` (Rule cell) `` `options-ui-§17` (no `disabledIf` on a color row), anti-pattern #74 ``;
Re-check trigger: "WowAddonStandards#13 ruled: if it permits the gate, drop this row; if it refuses, take
`disabledIf` off the color rows". `options-ui.md:501`: "**A color row wholly unread while a condition holds MAY
be dimmed (v2.122.0, owner ruling of 2026-11-28, WowAddonStandards#17, settling #13).** … QuickComms held a
deviation row on 2026-11-28 for eleven color pairs gated on their feature's own switch, which this bullet
makes unnecessary." WowAddonStandards#13 closed 2026-11-28 (E-MECH, issue store).

## E-36 — the per-client table left in the hub; hub length (QC-36)

```
$ wc -l docs/ARCHITECTURE.md   → 630
89   Every file, its kind, its TOC position and what it does is in [`module-map.md`](module-map.md). In
112  ### Per-client features
120  | Feature | Retail | WoW Forever | Where |
139  | A callout's Ping (#17) and Raid marker (#18) actions, on the target | …
283  ## Skins            (to 448)
449  ## Tooltip placement (to 507)
580  ## The open and close animations (to 590)
```

`grep -n -i 'per-client' docs/module-map.md` → only file rows (`:43`, `:187`), no table. Rule:
`documentation.md:386-389` ("For *Module Map* that is clients-§4's per-client feature table, which spills
whole to `module-map.md` with the rest of the section (v2.124.0)"; "The whole file SHOULD stay under roughly
400 lines"); `clients.md:49`.

## E-37 — an unannotated load-bearing TOC line (QC-37)

`QuickComms.toc:120-124`:

```
120 # Conventional: data (the editors' and Preview as's shipped ids), read at call time
121 defaults\GameIds.lua
122 # Conventional: data (the When editor's instance and arena lists), read at call time
123 defaults\GameIds_Instances.lua
124 defaults\GameIds_Clients.lua
```

`defaults/GameIds_Clients.lua:127` `G.ALL_CLASSES = G.CLASSES`; `:131-132` `DUNGEONS = G.DUNGEONS, RAIDS = G.RAIDS,
INSTANCES = G.INSTANCES, ARENAS = G.ARENAS, CLASSES = G.ALL_CLASSES,`; `:172` `G.UseClient(NS.Compat.ClientKey())`
— file-scope reads of what lines 121 and 123 publish, in the same `# Defaults` section (toc-file-§5 kind (a)).

## E-38 — the secure-macro sender's comment (QC-38)

`modules/SendEngine.lua:14-16`:

```
14 -- Send buttons (spec §9.1): SecureActionButtonTemplate, RegisterForClicks("AnyUp", "AnyDown") as the
15 -- go/no-go test needed for type=macro, named QuickCommsSend<n>. Arm writes type=macro and the baked
16 -- line as macrotext; Disarm writes both to nil and never calls :Disable() (the WhatGroup pattern).
```

`grep -rn 'events-frames-taint-§11\|by construction' --include='*.lua' core modules settings` → one unrelated
hit (`modules/Library.lua:479`, the action rule). `:87` `CreateFrame("Button", "QuickCommsSend" .. seq, parent,
"SecureActionButtonTemplate")`; `:133-134` `b:SetAttribute("type", "macro")` / `b:SetAttribute("macrotext", line)`.
The other clauses: `modules/Bake.lua:14` `B.MAX_BYTES = 255`, `:17` `B.MAX_MACRO = 255`; `tests/test_bake.lua:40`
"the 255-byte boundary counts the whole line"; `modules/SendEngine.lua:508-514` `lockNotes` printing
"%s may not have been sent. %s"; `:530-535` `thankLock` (whisper locked under `InChatMessagingLockdown`);
`modules/AutoThank.lua:21` `if NS.Compat.IsSecret(v) then return nil end`; `:47` the aura secret refusal.
Rule: `events-frames-taint.md` §11, "A secure-macro sender … says so in a comment beside the button."

## E-39 — step 7 omits `debug diagnostics` (QC-39)

`tests/test_disabled.lua:346-349`:

```
346     local verbs = { "" }
347     for _, row in ipairs(NS.COMMANDS) do
348         if row[1] ~= "enable" then verbs[#verbs + 1] = row[1] end
349     end
```

`grep -n 'debug diagnostics' tests/*.lua` → `tests/test_slash.lua:119` (a degraded-load case) and `:129`
only. Rule: `AUDIT.md` step 4 diagnostics check item 3 ("`tests/test_disabled.lua` dispatches **both**
forms") and step 7 ("`diagnostics` in both forms").

## E-40 — a hook on a library-owned pooled AceGUI frame (QC-40)

`settings/Editors.lua:297-310`:

```
297 function Ed.TrackPicker(swatch)
298     local frame = swatch.frame
299     swatchOf[frame] = swatch
300     if hooked[frame] or not frame.HookScript then return end
301     hooked[frame] = true
302     frame:HookScript("OnClick", function(self)
303         local w, picker = swatchOf[self], ColorPickerFrame
```

`settings/IconBrowser.lua:73` `trackPicker = function(swatch) Settings.Editors.TrackPicker(swatch) end,` (the
swatch is the IconBrowser's). Comment `settings/Editors.lua:291` "AceGUI pools the frame, so its OnClick is
hooked once and answers only while it is ours." Rule: `options-ui.md` §19, "MUST NOT set a script on either
(`SetScript`, `HookScript`), unless that widget's `"OnRelease"` callback undoes it … and a widget a library
maker returned does not get its `"OnRelease"` overwritten".

## E-41 — doc and config drift (QC-41)

`docs/ARCHITECTURE.md:554` `| \`midnight-quirks.md\` | Present | Always, from standard v2.102.0: the vendored
client-quirks catalog …`; rule `documentation.md:297` (trigger is the Clients value since v2.117.0).
`.pkgmeta:11` `  # - .claude        # ONLY once the repo HAS a .claude/ (packaging); it has none today`;
`ls -d .[!.]*` lists `.claude` (untracked, ignored).

## E-42 — a lint stanza for a deleted file (QC-42)

`.luacheckrc:73-76`: `-- EllesmereUI (## OptionalDeps), read only by its bridge: lint keeps every other file
off it.` / `files["core/EUIBridge.lua"] = {` / `read_globals = { "EllesmereUI" },` / `}`.
`git ls-files core/EUIBridge.lua` → nothing; `git log --diff-filter=D --oneline -- core/EUIBridge.lua` →
`39e8eef QC-01: The skin seam: register the owner, its qc.* tokens, the skin.* rows, the Skin tab`.

## E-14 — `AT.Macro` (QC-14)

`modules/AutoThank.lua:95-116`, `function AT.Macro(caster, buff, settings)`: early returns at `:96`, `:102`,
`:106`, `:109`, `:113`, two `and … or` defaults (`:103-104`, `:111`) and two branch returns (`:114-115`).
Guarding and defaulting; one decision tree, not tangled.

## E-44 — closed issues labeled untriaged (QC-44)

From the issue list above: `16 CLOSED … state:untriaged … Combine actions in one callout`, `17 … Ping callouts`,
`18 … Raid target marker callouts`, `19 … Auto-thank buffers`, `20 … New default callouts that send a message
and an emote together`.

## E-R — the register rows accepted

`docs/ARCHITECTURE.md:592-608` read whole. Triggers evaluated:
- QC-R4: `grep -rn '"char"\|\.char\b' tests/_kit/*.lua` → only `glyphs.lua` string helpers; the AceDB fake
  models no `char`.
- QC-R5: `grep -n 'InChatMessagingLockdown\|RestrictionTypes\|IsRestrictionStateActive' libs/LibKa0s/*.lua` → none.
- QC-R9: `frame-layering.md:88`, the no-catcher rule binds "a transient popup"; nothing on secure HUD popups.
- QC-R1: close-button grep, `grep -rn 'MakeCloseButton(' --include='*.lua' . | grep -v '/libs/' | grep -v '/tests/'`
  → `core/CoreSetup.lua:114: return lib.MakeCloseButton(parent, onClick, addonName)` only.

## E-COMPLY — compliance claims cited in 01/02

- Stand-down: `core/QuickComms.lua:47-55` (`NS.StandDown`: `QC:UnregisterEvent` per `NS.FEATURE_EVENTS` row,
  `NS.Bus:StandDown()`, `runAll(NS.STAND_DOWN)`); `core/LifecycleSetup.lua:56-57` `NS.HOLD_DISABLED = "disabled"`,
  `NS.HOLD_PERF = "perf"`.
- `tests/test_disabled.lua:320` `assertTrue(m.__fireUnconditional(r.target or NS.addon, r.event) >= 1, r.event .. " reached its handler")`;
  `:412-421` the disabled key press; `:480`, `:485` the two latch orders; `-- red under:` at `:99`, `:282`, `:308`, `:477`.
- Launcher: `core/LauncherSetup.lua:50` `label = NS.BRAND,`; `:59-71` the four accessor/toggle pairs; `:74-75`
  `debug` and `debugAtEnable`; `core/Namespace.lua:13` `NS.BRAND = "Ka0s Quick Comms"`.
- Skin preview mode: `core/SkinSetup.lua:470` `mode = "test",`.
- Compat count: `cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` → 66;
  `docs/compat-layer.md:9` "**Sixty-six shims**".
- Commands: `grep -cE '^\s*\{"' settings/Slash.lua` → 24; `liveVerbs` built on `lib.LIVE_VERBS` plus `profile`
  (`settings/Slash.lua:343-345`); degraded help row `settings/Slash.lua:288` `… .. entry[1] .. "  " .. entry[2]`.
- Hooks against `wow-ui-source@440c243e015489ff216f2f57a92530ee10643c2d` (live branch head at run time):
  `Interface/AddOns/Blizzard_Settings_Shared/Blizzard_SettingsPanel.xml:4` `<Frame name="SettingsPanel" …>`;
  `Interface/AddOns/Blizzard_ColorPickerFrame/Mainline/ColorPickerFrame.xml:75` `<Frame name="ColorPickerFrame" …>`.
- Quirks blocks: `docs/forever-quirks.md:11` `<!-- BEGIN VENDORED: forever quirks catalog v2.127.0 (source: WowAddonStandards) -->`,
  lines 12-318 `diff`-identical to `standards/standards/forever-quirks.md`; `docs/midnight-quirks.md:5`
  `<!-- BEGIN VENDORED: quirks catalog v2.127.0 (source: WowAddonStandards) -->`, lines 6-324 identical to
  `client-quirks.md`.
- TGA headers: `od` → `quickcomms.logo.128.tga 2 w=128 h=128 bpp=32`; `quickcomms.logo.tga 2 w=300 h=300 bpp=32`.
- Greps that came back empty (code only, `libs/` and `tests/` excluded): literal bus messages; `WOW_PROJECT_`
  outside a comment (one hit, `core/Compat.lua:897`, is a `---` comment); ForeverDB reads; `ScrollUp-Up`;
  `LSM30_`; host `SetBinding`/`SaveBindings`/`Create("Keybinding")`; `SetFrameStrata("`; absolute
  `SetFrameLevel(<n>)`; `DevTools_Dump`; `OnTooltipShow`; `stockDefault`; `EllesmereUIDB`; `SendChatMessage`.
