# Analysis — 20261210-121720

- **Addon:** QuickComms 1.0.0 (record schema 2, client interface 16001 — WoW Forever)
- **Record validated:** dump `addon` = `QuickComms`, the repository this bundle sits in; dump
  `version` = `1.0.0`, matching `QuickComms.toc:5` (`## Version: 1.0.0`); dump `schema` = 2, matching
  the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`); dump `interface` 16001 is the Forever
  half of the TOC's `## Interface: 120105, 16001` (`QuickComms.toc:1`). Both arms have frames (5097
  and 6643), so the delta was computed rather than zeroed. Every rounded figure in
  [`report.md`](report.md) reconciles with the four-decimal figure in [`dump.json`](dump.json):
  39.1890 → 39.2 s, 130.0620 → 130.1 fps, 7.6886 → 7.69 ms/frame; 33.6460 → 33.6 s, 197.4380 → 197.4
  fps, 5.0649 → 5.06 ms/frame; 2.6238 → +2.62 ms/frame (the four-decimal arms subtract to 2.6237, so
  the dump's delta comes from the unrounded arms); `situationRefresh` 1.0861 → 1.09 ms, 0.4061 →
  0.406 ms, and 1.0861 / 39.1890 = 0.0277 → 0.028 ms/s. Nothing failed. The lead session that split
  the paste ran these checks first; they were re-run here.
- **Captured:** 2026-12-10 12:17 local (the record's `timestamp`, which is when the run finished),
  label `2026-12-10 12:15`
- **Who / where:** Traxex (realm blank in the record), level 48 Hunter · Desolace — Sargeron · solo
- **Delta:** +2.62 ms/frame — **nominally above the floor, and not attributable to the addon** (see
  The arms)
- **Previous capture:** [20261025-213356](../20261025-213356/ANALYSIS.md)

## Headline

The first QuickComms capture on WoW Forever, and the first on 1.0.0. The addon's bracketed code cost
**0.0277 ms per second of combat** (1.0861 ms of Lua over a 39.189 s arm, [`dump.json`](dump.json)),
all of it four situation re-reads. Nothing interactive ran: no pad was pressed, no dial was opened and
no callout was sent, so the addon's main combat path (send, echo, dial pointer) is **unmeasured on
Forever**. The frame-time delta of +2.62 ms/frame is about 12,300 times what the buckets account for,
on arms about half the length the floor was calibrated on, and it reads as the environment, not the
addon. The actionable result is coverage: the next Forever capture should press pads and open the
dial in arm A.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 39.1890 | 5097 | 130.0620 | 7.6886 |
| suspended (addon inert) | 33.6460 | 6643 | 197.4380 | 5.0649 |
| **delta** (active − suspended) | +5.543 | −1546 | −67.376 | **+2.6238** |

The magnitude is well above the ~0.5 ms/frame line at which `performance-§8` says a delta starts to
carry information, so "unresolved" is not the right word. "Not attributable" is, for three reasons:

1. **The buckets account for almost none of it.** The addon's bracketed Lua cost 0.000213 ms/frame in
   arm A (1.0861 ms over 5097 frames). The delta is about 12,300 times that. A delta that much larger
   than the bucket total is not the addon's Lua.
2. **The arms are short, and the floor was not measured on arms this short.** The ±0.3 ms/frame
   run-to-run spread behind the 0.5 ms line was calibrated on 60–80 s arms. These are 39.2 s and
   33.6 s, roughly half that, so the spread here is wider by an amount no capture has measured.
   ~30–40 s arms are what the owner can take on Forever, so this is the protocol's real limit on that
   client, and every Forever delta has to be judged against a floor of unknown width.
3. **The two arms ran at very different frame rates.** 130.1 fps against 197.4 fps is a 52% swing.
   For comparison, AbsorbTracker's Forever capture on the same character in Desolace, 26 minutes
   earlier (its own `docs/perf-analysis/20261210-115114/`), read +1.58 ms/frame with a bucket total
   just as small. Large positive deltas from two different addons, both far beyond their buckets, say
   the fights and the scene moved, not either addon.

Suspend does remove one thing the buckets cannot see: the engine's cost of drawing the addon's frames.
Here that is small. The lead's notes from the post-run diagnostics (debug turned on at 12:17:21, after
the run) say pad p1 was built but hidden on this character (`padsHidden=true`) and dial d2 was closed,
so in arm A there was little or nothing of QuickComms on screen to draw. The arms differ by 14.1% in
length (B shorter) and ran 20 s apart.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
39.1890 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `situationRefresh` | 4 | 1.0861 | 0.0277 | 0.4061 | none declared — a root (`core/PerfSetup.lua:24`) |
| `bakeSurface` | — | — | — | — | none declared (`core/PerfSetup.lua:25`); **absent: never fired** |
| `resolverResolve` | — | — | — | — | declares `within: bakeSurface` (`core/PerfSetup.lua:26`); **absent**, so the nesting stays **unverified** |
| `sendClick` | — | — | — | — | none declared (`core/PerfSetup.lua:27`); **absent: never fired** |
| `padLayout` | — | — | — | — | none declared (`core/PerfSetup.lua:28`); **absent: never fired** |
| `echoMatch` | — | — | — | — | none declared (`core/PerfSetup.lua:29`); **absent: never fired** |
| `dialRender` | — | — | — | — | none declared (`core/PerfSetup.lua:30`); **absent: never fired** |
| `glowStart` | — | — | — | — | none declared (`core/PerfSetup.lua:31`); **absent: never fired** |
| `coordsRebake` | — | — | — | — | none declared (`core/PerfSetup.lua:32`); **absent: never fired** |

**Total accounted cost: 0.0277 ms per second of combat**, 1.0861 ms over 39.1890 s, from the one root
that fired. There is no nesting to bound: `situationRefresh` declares no parent, the record gives it
no `within`, `observedWithin` or `observedMixed` field, and no child of it fired. That is
0.000213 ms per frame against a 7.6886 ms frame, or 0.003%.

The ratios that survive a change of combat duration:

- **0.2715 ms per refresh** (1.0861 / 4). The worst was 0.4061 ms; the other three averaged
  0.2267 ms. The worst call is 5.3% of one 7.69 ms frame.
- **0.102 refreshes per second of combat** (4 in 39.189 s), about one every ten seconds.

### Why `situationRefresh` costs what it costs, and when it ran

`Sit.RefreshNow` (`modules/Situation.lua:145-150`) brackets one call of the local `refresh`
(`modules/Situation.lua:127-137`). `Sit.ReadInputs` (`modules/Situation.lua:92-108`) reads the
instance, keystone, group shape, leadership, player identity and role, housing, combat and General
channel state through the Compat layer; `Sit.Classify` and `Sit.Signature`
(`modules/Situation.lua:49`, `:84`) turn that into a content kind and a signature string; and
`withRestrictions` (`modules/Situation.lua:112-123`) stamps the lockdown set. A dozen API reads, a
table and a string per call make 0.2–0.4 ms plausible. The `SITUATION_CHANGED` publish sits outside
the bracket (`modules/Situation.lua:149`).

All four calls ran in **arm A**. The record carries one aggregate `buckets` object, so this comes from
the code rather than from the record:

- The brackets record only while a window is open: `P.on` is set when a window opens and cleared when
  it closes (`libs/LibKa0s/PerfSampler.lua:228`, `:238`) and at `P.Stop` (`:331`).
- In arm B the addon was stood down. `OnSituationEvent` returns at once when stood down
  (`modules/Situation.lua:213-214`), and the stand-down cancels any pending coalesce timer
  (`modules/Situation.lua:245-250`).
- The stand-up's `Sit.RefreshNow("standUp")` (`modules/Situation.lua:251-253`) ran at 12:17:19, after
  `run finished` had cleared `P.on`, so it is not in the bucket.

So four `OnSituationEvent` dispatches (each coalesced over 0.1 s, `modules/Situation.lua:17`,
`:154-161`) reached the addon in 39 s of solo open-world combat. The capture cannot say which of the
events listed at `modules/Situation.lua:192-206` they were. Debug logging was off during the run, so
`refresh`'s debug line (`modules/Situation.lua:135`) was not recorded. In a solo open-world fight the
likely candidates are the channel notices (`CHANNEL_UI_UPDATE`, `CHAT_MSG_CHANNEL_NOTICE`) and the
talent events (`PLAYER_TALENT_UPDATE` and its neighbours). Whether the signature moved is not recorded
either. If it did, the rebuild that follows (`modules/Surfaces.lua:646`, `S.Request` at `:571-588`)
is queued for combat end through `SendEngine.RunOrQueue` (`modules/SendEngine.lua:332-339`), so it ran
after the window closed. That is why `bakeSurface`, `resolverResolve` and `padLayout` cannot fire
inside a combat-gated arm.

### What the run did not exercise

Each absent bucket is a result about the run, not a gap in the brackets:

- **`sendClick`, `echoMatch`, `coordsRebake`:** no pad or dial button was pressed. The post-run
  diagnostics record `echo sent=0` and an empty queue. This is QuickComms' main combat path, and it is
  unmeasured on Forever.
- **`dialRender`:** the dial's pointer update (`modules/Dial_Render.lua:152`) runs only while a dial
  is open. The post-run diagnostics have dial d2 `open=false`, and nothing in the run says it was
  opened.
- **`padLayout`, `bakeSurface`, `resolverResolve`:** a rebuild requested in combat waits for combat
  end (above), and the pad is hidden on this character anyway.
- **`glowStart`:** no icon glow started (`modules/Glow.lua:84`), which needs a pad or dial on screen.

One path that may have run is **not bracketed at all**: auto-thank's `UNIT_AURA` handler
(`modules/AutoThank.lua:281-303`). The post-run diagnostics show auto-thank buttons configured for two
buffs, so the handler may have been registered (`AT.Rewire`, `modules/AutoThank.lua:310-322`). In
combat it only marks the set dirty and files one queued diff (`modules/AutoThank.lua:283-287`), which
is cheap, but `UNIT_AURA` on the player fires often in combat and no bucket would show it. See
Action 3.

## What the capture did not hold constant

From the context block and run log in [`report.md`](report.md):

- **Arm length.** A ran 39.189 s, B ran 33.646 s, 14.1% shorter. Both are about half the 60–80 s the
  resolution figure assumes; on Forever that is the practical limit.
- **The pulls.** Nothing ties the two arms to the same mob. A 20 s gap separates them (`Experiment A
  ENDED` 12:16:17, `Experiment B RECORDING` 12:16:37), with the suspend landing at 12:16:35.
- **The frame rate.** 130.1 fps against 197.4 fps, a swing too large to be the addon's 0.000213
  ms/frame.
- **No `/reload` and no zone change.** One `run started` banner and no world transition in the log.
  The `where:` line (Desolace — Sargeron) is taken once, at 12:15:19, so arm B's subzone is inferred
  from the absence of a transition. The lead's notes add that Sargeron differs from the subzone of the
  other Desolace captures taken today (context from the post-run diagnostics, not from this record).
- **Solo, open world, both arms.** Situation `openWorld`, `solo`, role `DAMAGER`, per the post-run
  diagnostics.
- **The suspend is clean in the log.** `addon SUSPENDED — inert` before arm B armed and `addon
  RESUMED — events and frames restored` before the save, as `performance-§6` requires.
- **Debug logging was off during the run.** Every run line is `[Perf]`; the lead's notes say debug
  went on at 12:17:21, after the report.

## What moved

Compared against [20261025-213356](../20261025-213356/dump.json) on `ms/s` and per-call ratios. The
comparison is weak on every axis: different client (Forever 16001 against Retail 120105), different
addon version (1.0.0 against 0.1.0), different character and situation (a solo level-48 hunter in
Desolace against a level-90 Protection paladin in a party of five in Murder Row), and a different
exercise (nothing pressed here; six presses and an open dial there).

| Figure | 20261025-213356 | 20261210-121720 | Movement |
|---|---|---|---|
| Accounted cost | 0.1232 ms/s | 0.0277 ms/s | not comparable: no bucket fired in both |
| `situationRefresh` | absent | 4 calls, 0.2715 ms/call | first reading |
| `dialRender` / `sendClick` / `echoMatch` | 223 / 6 / 6 calls | absent | the path did not run |
| Worst single call | 0.2272 ms (`dialRender`) | 0.4061 ms (`situationRefresh`) | different buckets |
| Delta | +0.6109 ms/frame | +2.6238 ms/frame | both read as environment |

- **The lower accounted cost is not an improvement.** It is the interactive path not running.
- **`situationRefresh` gets its first reading.** It was absent from both earlier captures, where
  nothing changed the situation in combat.
- **No like-for-like per-call figure exists** between the two runs, because no bucket fired in both.
- **The previous bundle's Action 1 (exercise `coordsRebake` and `glowStart`) is still open.** Coverage
  went backwards here: the three buckets that fired there are absent.

## Actions

1. **Retake the Forever capture with the interactive path exercised.** Show the pad on this character
   (it is hidden, `padsHidden=true` per the post-run diagnostics), press several callouts and open the
   dial during arm A, so `sendClick`, `echoMatch` and `dialRender` get their first Forever readings.
   Keep the ~30–40 s arms the client allows, and judge the delta against a floor that is wider than
   ±0.3 ms/frame by an unmeasured amount. **New here.**
2. **Press one `{coordinates}` callout and turn on a hover or after-sending glow** in the same arm, so
   `coordsRebake` and `glowStart` (`core/PerfSetup.lua:31-32`) get a first reading on either client.
   **Carried forward from 20261025-213356's Action 1, still open.** `resolverResolve` within
   `bakeSurface` stays unverifiable inside a combat-gated arm (the rebuild waits for combat end), as
   that bundle said.
3. **Consider a bracket on auto-thank's `UNIT_AURA` handler** (`modules/AutoThank.lua:281`). It is the
   one combat-time event path with no bucket, and measuring it is the only way to confirm that its
   in-combat dirty-mark is as cheap as the code suggests. It needs a new declared bucket in
   `core/PerfSetup.lua` and the gated bracket form from `core/PerfSetup.lua:7-9`. **New here**; no
   issue owns it.
4. **Optional: take one capture with debug logging on**, so `refresh`'s debug line
   (`modules/Situation.lua:135`) names the events behind the in-combat situation refreshes and whether
   the signature moved. Debug logging adds its own cost, so treat that run as a diagnostic, not a
   baseline. **New here.**

**Baseline for Forever (idle: nothing pressed, pad hidden, dial closed):** 0.0277 ms/s accounted cost,
0.2715 ms per situation refresh, 0.102 refreshes per second of combat, 0.4061 ms worst call.
