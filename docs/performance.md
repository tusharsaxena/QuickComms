# Performance — Ka0s Quick Comms

How much this addon costs, and how to find out. The shared protocol, the record contract and the
step panel are `LibKa0s-Perf-1.0`'s and are documented in the library repo's `docs/api/Perf/`; this
page covers what is this addon's.

## The harness

`core/PerfSetup.lua` builds one instance at load (performance-§1): `QuickCommsPerfDB` is the
capture ring, the latch from `core/LifecycleSetup.lua` is handed over so Suspend and Resume take and
release its `perf` hold, and the `perf` verb is the addon's (`settings/Slash.lua`), printing the
lines the library returns. A suspended addon is inert through the same stand-down the disabled
state uses. During a capture, `/qc toggle`, `/qc test`, `/qc preview` and the Toggle Comms Pads key
answer `Not available during a performance capture.` rather than the disabled line
(`NS.StoodDownRefusal`).

The harness is wired from the scaffold rather than exempted: the design sends from secure buttons
during combat and runs an `OnUpdate` while the dial is open, so performance-§12's no-combat-path
exemption will never apply.

## The buckets

Ten are declared, the design's seven, the Icons tab's `glowStart`, the `{coordinates}` re-bake's `coordsRebake` and auto-thank's `thankAura`, in `core/PerfSetup.lua`, in report order, each with the file that brackets it:

| Bucket | Bracketed in | Measures |
|---|---|---|
| `situationRefresh` | `modules/Situation.lua` | one situation read: inputs, classify, signature. The `SITUATION_CHANGED` publish runs after the bracket closes; the rebuild it triggers is in `bakeSurface`, `resolverResolve` and `padLayout` |
| `bakeSurface` | `modules/Surfaces.lua` | one pad's or dial's plan: resolve, order, bake every slot (and, for a dial, the ring layout); the Dial page's own looks at a plan (`deps.unmeasured`) are not counted |
| `resolverResolve` | `modules/Surfaces.lua` | a plan's active groups and their order; declared and noted within `bakeSurface` |
| `sendClick` | `modules/SendEngine.lua` | the `OnClick` hook on a send button |
| `padLayout` | `modules/Pad.lua` | one pad's rebuild: geometry, buttons, arm |
| `echoMatch` | `modules/SendEngine.lua` | a `CHAT_MSG_*` echo while a press waits. Since QF-04 the handler hears every channel line (`CHAT_MSG_CHANNEL`: General, Trade, custom channels); with no press waiting it returns at its first test, a table lookup, and a waiting press reads the channel index before the bracket, so a line on another channel is dropped unmeasured |
| `dialRender` | `modules/Dial_Render.lua` | the pointer's `OnUpdate` while a dial is open: one cursor read, one angle, one texture move |
| `glowStart` | `modules/Glow.lua` | one icon glow's start (the Icons tab, B9): an effect started or restarted on a button's or a wedge's icon; an unchanged rebuild starts none. The pixel and auto cast styles then run LibCustomGlow-1.0's own `OnUpdate` on every glowing icon while it shows, which this addon does not bracket; smoke step ICONS-2 watches the frame rate with a full pad glowing |
| `coordsRebake` | `modules/SendEngine.lua` | a `{coordinates}` button's press-time re-bake in its `PreClick` hook, and each one at the combat edge (QF-03): one position read, one bake, at most one re-arm; only buttons whose text uses the token, and never in combat |
| `thankAura` | `modules/AutoThank.lua` | one `UNIT_AURA` on the player, every path of the handler: in combat a flag and at most one queued diff, out of combat the payload's added and removed auras (and any toast offered). Bracketed after the 2026-12-10 Forever capture (`20261210-121720`, Action 3) found it the one combat-time event path with no bucket |

Auto-thank (#19) has the one bucket, `thankAura`. Its one event, `UNIT_AURA`, is registered for one unit, the
player, on its own frame (the client filters the unit), and only while auto-thank is on for the current
content kind: by default the open world alone, so in an instance it costs nothing. Out of combat each
event walks the payload's added auras and drops the removed ids; in combat it sets a flag and queues one
diff for the end of the fight. The toast does its own work only while one is on screen.

Keys are lowerCamelCase, named for the path they time (naming-cheatsheet); until audit QC-12 they
were dotted (`situation.refresh`, `bake.surface`, …), and no capture under `docs/perf-analysis/` names
the old form. The `situationRefresh` scenario below shares its bucket's name because it times that
bucket's path alone.

Each bucket is declared together with the bracket that reaches it, and `tests/test_setup.lua` fails
if a declared bucket has no bracket, or a bracket no bucket. Every
bracket is the gated form (performance-§2): one upvalue read, one field read and one boolean test
when capture is off.

## Offline scenarios

`lua tests/perf.lua`, then `KA0S_KIT_CLIENT=forever lua tests/perf.lua`, outside the green gate
(performance-§9), asserting bytes per iteration and notes per iteration, never time. Every scenario
must pass under both kit profiles, so a scenario whose shape the client's seed data would decide
pins that shape by hand:

| Scenario | What it shows | Ceiling | Retail, 2026-12-08 | WoW Forever, 2026-12-08 |
|---|---|---|---|---|
| `bracketCaptureOff` | the gated bracket shape, capture off, notes nothing and allocates nothing | 0 bytes, 0 notes | 0.0 B | 0.0 B |
| `dialPointerCaptureOff` | the hottest bracketed path, the open dial's pointer `OnUpdate`, capture off | 1 KiB, 0 notes | 224.0 B | 224.0 B |
| `dialPointerNoHarness` | the same path on an instance with no Perf library; the run fails if capture off allocates more (zero overhead, performance-§9) | 1 KiB, 0 notes | 224.0 B | 224.0 B |
| `padRebuild12` | a 12-button pad built from its plan and applied, capture on | 85 KiB, 3 notes (raised from 69 KiB for the combined actions' per-action lists, 2026-11-11) | 86688.1 B (352 B under the ceiling; see below) | 80088.9 B |
| `dialOpenClose` | dial `d2` pinned to two six-callout groups, so it opens onto a ring of groups; opened, one pointer frame (which lights a slice and shows its wedge's tooltip), closed | 52 KiB, 1 note | 45924.9 B (most of it the capture and the mock's tables, `tests/perf.lua`) | 45924.9 B |
| `dialOpenCloseRing` | the same with `d2` pinned to one twelve-callout group, so it opens straight onto a callout ring | 183 KiB, 1 note | 186762.1 B (twelve slices captured onto the ghost per open and close, against the groups ring's two) | 186762.1 B |
| `situationRefresh` | a situation read whose signature did not move | 2 KiB, 1 note | 2016.0 B | 2016.0 B |

The ceilings are the headless mock's figures, rounded up to the next KiB; its catch-all methods allocate a closure per call, so compare runs with runs, never with the client.

**The 2026-10-25 re-measure (review F-001).** Both rebuild scenarios had crept over their ceilings
without a note. `padRebuild12` stood at 87026.8 B: the shipped Gloss fade shine (owner, 2026-10-22)
was repainted on every button at every rebuild, outside the look signature. `R.ApplyButtonLook` now
paints it only when the shine table (reused while the button look's signature holds) or the button's
drawn size moved, which took the scenario back to 66290.8 B, the figure with the shine off.
`dialOpenClose` stood at 2317.1 B. Bisected over `239b665..71c85f2`, the rise came from the dial polish
work rather than the shine merge: `22283b7` (+320 B, the slice gap's placement) and `c8a8994` (+720 B,
the pointer's per-frame tracking, which now lights the slice under the cursor and hovers its wedge,
tooltip included). `DialSlices.Track` now moves the highlight only to another slice or another ring
shape, so the scenario is 1997.1 B; the wedge tooltip it builds is the feature's own cost. No ceiling
was raised.

A rebuild also stopped disarming every button and wedge before arming it again (review F-006): a
released one is parked armed, and only the ones the rebuild does not take back are disarmed, so an
unchanged line costs no secure write. The mock's `SetAttribute` allocates nothing, so the byte
figures above do not show it; `tests/test_pad.lua` and `tests/test_dial.lua` count the writes.

**The 2026-10-31 re-measure (findings remediation).** The recorded run `20261031-202243` showed every
timing up against `20261026-113818` and `padRebuild12` up by 337 B. The timings were load: ten
interleaved runs of `cdfb373` and `2d6213e` on the same machine at the same load gave medians within 11%
either way (`padRebuild12` 0.434 and 0.437 ms, `dialOpenClose` 0.046 and 0.043 ms), where the recorded
pair differed by 71%. The bytes were real: `5df98bd` (+128 B, the window's `win.inner` read), the LibKa0s
v1.81.0 re-vendor (+176 B) and v1.82.0 (+32 B), all spent building a window skin no rebuild had changed.
`R.WindowLook` now keeps the pad root's skin while its signature holds, as the header, section and
button looks do, so `padRebuild12` is 65516.8 B, below where it started. No ceiling was raised.

**The 2026-11-11 re-measure (combined actions, review F-001).** `padRebuild12` stood at 91773.6 B, over
its 69 KiB ceiling, against 68156.2 B on `master`. Bisected over the branch, the rise came at `737931b`
(CA-M1-8, 68145.5 to 92349.6 B), where each slot began to bake through `B.BakeActions` and carry its
per-action lists (`actions`, `skipped`, `chatTypes`, `locks`) into the button's press meta. Four cuts
that change no behavior took it to 86205.6 B: the Line's entry is `B.Bake`'s own `info`, not a copy;
`B.HasLine` answers without cleaning the text (`tests/test_bake.lua` pins it to `B.CleanText`'s verdict);
a single baked action makes no join table; and `S.SlotLockdown` makes no empty table. The rest is the
design's own cost, one set of action lists per slot (spec §3), so the ceiling was raised to 85 KiB.

**The 2026-12-08 re-pin (QCS-1, QCS-12).** `dialOpenClose` opened the default dial `d2`, whose shape is
the client's seed data: Retail's opens onto a ring of groups, WoW Forever's onto a callout ring. The
suite ran under Retail's profile only, so nothing measured the Forever shape, which stood at
193289.7 B against the 52 KiB ceiling. `modules/Anim_Ghost.lua`'s `resetSub` first stopped making an
empty table per captured texture (QCS-12): Retail's default 47333.7 -> 45925.7 B, Forever's
193289.7 -> 186761.7 B. Then both shapes were pinned by hand, `dialOpenClose` (two groups, 45924.9 B,
the ceiling unchanged) and the new `dialOpenCloseRing` (one group, 186762.1 B, its ceiling the next
KiB up), and the perf suite runs under both profiles.

**The 2026-12-08 record (QCS-13, review F-003).** The table above is one fresh run of each profile,
`lua tests/perf.lua` and `KA0S_KIT_CLIENT=forever lua tests/perf.lua`, at the QCS-14 commit; the
figures it replaced were Retail's alone, `padRebuild12`'s from 2026-11-15 (86193.5 B). `padRebuild12`
has crept 494.6 B since then and now sits 352 B (0.4%) under its 85 KiB ceiling on Retail; WoW Forever's
run of the same pinned pad is 80088.9 B. The ceiling stays where it is: it was set on 2026-11-11 to the
per-action design's own cost (one set of action lists per slot, spec §3), and nothing since has added a
per-slot list. The headroom is the point of a ceiling, not a margin to spend: the next change that takes
the scenario over 87040 B fails the suite, and that rise is a finding to bisect and cut, as on
2026-10-25, 2026-10-31 and 2026-11-11, never a reason to raise the ceiling unexamined.

### Frame budgets (performance-§13)

After the scenarios above, `tests/perf.lua` holds every surface the addon opens to the owner's frame
budgets through the kit's `tests/_kit/perf_budget.lua`, on a fresh instance standing in a Mythic+ key.
Each check prints one `budget:` line, and the run exits non-zero on any breach. `ms` is the largest
iteration, held to the budget times the kit's machine factor (2): a first open 50 ms, a transition or
repaint 16 ms, any other frame 16 ms. The deterministic figures are held strictly to `BUDGET_CEIL` in
`tests/perf.lua`, the figures measured on both kit profiles plus about 2%: bytes allocated, client API
calls, AceGUI widgets acquired, frames created and, where it applies, rows built (the emote menu) and
the lines a report wrote. The AceGUI is the kit's mock, so the widget and frame counts carry the
in-client cost. The emote menu runs over an invented table of 400 emotes (`QCPERFn`), no client data.

| Group | Checks |
|-------|--------|
| Library windows the addon configures | debug console, perf panel, skin picker (`/qc skin`), icon browser: first open and re-open |
| The addon's own windows | callout popup (first open, re-open), its emote menu, the Preview-as window's first open, the auto-thank toast's first show |
| HUD transitions | pad fold, unfold and tab wheel; dial open and close |
| Settings pages it builds | the landing page; General, Pad, Dial and Auto-thank: first draw, re-show and each tab; the Groups page's General and When tabs |
| Report verbs | `/qc diagnostics`, `list`, `why`, `check <id>`, `probe`, `probe ids`, `profile list`, `preview list` |
| Mode starts | `/qc preview <name>` |

Not yet covered, on purpose: the rows the 2026-12-19 perf audit ranks over budget (the first surfaces
build after login, `Surfaces.ApplyAll` in a battleground and on a library write, test mode on and off,
the Groups page's first show, group switch, Callouts tab and What it sends tab). The kit has no
expected-OVER mark, so each of these checks lands with its fix. Not covered at all: the Profiles page
(AceDBOptions is not mocked, so the page self-skips offline). Nothing in the addon is stepped yet, so
there is no stepped check.

## In game

`/qc perf` opens the step panel; [`perf-analysis/README.md`](perf-analysis/README.md) is the
capture store and says how a capture becomes a bundle.

The first two captures were taken on 2026-10-25, in Murder Row with a party of five. With nothing
pressed (`20261025-212400`) no bucket fired. With pad and dial presses in arm A (`20261025-213356`),
`dialRender`, `sendClick` and `echoMatch` cost 0.123 ms per second of combat in all, about 0.3% of
that run's +0.61 ms/frame delta. `coordsRebake`, `glowStart` and the rebuild buckets have no in-game
reading yet; a combat-gated arm never records a rebuild, because one waits for combat to end.
