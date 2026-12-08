# Test and sim mode re-look, 2026-12-09: fix list

This is Phase 2a, the proposal. Nothing here has been executed. Matrix rows refer to `02_COVERAGE.md`.

## Coverage now

Quick Comms ships a test mode with three data sets: four placeholder groups on every pad, the same groups on dial
1, and one sample toast. Two preview flavors draw the real engine's plans from synthetic situations: Preview as
(every season dungeon and raid, Arena, each battleground set, Solo) and the edit preview. There is no simulator.
Every data set is deterministic and session-only, and all of them go through the live render path. Preview as
carries most of the per-slot states that the placeholders cannot: padlocks, veils, the lockdown chip, combined
actions and nested rings.

Out of 48 rows:

| | Retail | Forever |
|---|---|---|
| Covered by T / P | 38 | 37 |
| K only | 4 | 4 |
| Gaps (`—`) | 0 | 1 |
| `n/a` | 6 | 6 |

The gaps that matter are:

- **The dial's marker placement** (a standards finding).
- **The pad marker's spelling** (a standards question).
- **The send feedback** (flash, after-sending glow), which nothing a player can turn on shows.
- **Forever's placeholders**, which wear arena callout names that Forever does not ship.

## The fix list

| ID | Pri | Gap | Cells | Fix kind | Files | Characterization test (red under) | Smoke | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P1 | **The dial has no test strip.** It is a HUD display (no title bar, no drag handle) that draws placeholder and previewed wedges with only a hub font string as the marker (`modules/Dial.lua:249`, `modules/Dial_Render.lua:215-217`, `:425-431`). preview-mode, *Where the strip sits* (MUST from the re-vendor of `LibKa0s v1.103.0`; vendored v1.129.0); anti-pattern #97. The library expresses it: `TestStrip(header, { dock = "hud" })` (Widgets docs at v1.129.0, *The strip's docking*, Since 27). | 40 | standard | `modules/Dial_Render.lua` (build the strip once per header, amber), `modules/Dial.lua` (`hubState`: show the strip while `plan.test` and not `plan.preview`; drop the hub's `TEST MODE` in that state, under the one-marker rule), `tests/test_dial.lua` | `test_dial`: "[TS-1] test mode docks the library's TestStrip on dial 1's top edge, outside it, and the hub drops TEST MODE". It asserts `inst.qcStrip:IsShown()`, `strip.kind == nil` (amber) and an empty hub `qcTest`. Red under: no strip built. | DIAL-44 (new): `/qc test`, so the amber strip sits above dial 1 and takes no click; it flips under near the top of the screen; a radius change keeps it spanning the disc; turning test mode off hides it. | Retail, Forever |
| TS-2 | P1 | **A field that nothing reads.** Test placeholders carry `concrete = party/raid` (`modules/Surfaces.lua:285`), which no renderer reads for a test slot. `R.TooltipLines` reads it only with a `line` (`modules/Pad_Render.lua:244-247`), and `S.RefreshLocks` skips test plans (`modules/Surfaces.lua:595`). preview-mode, *Kept current*, fidelity. | 1 | data | `modules/Surfaces.lua` (`testSlots`), `tests/test_surfaces.lua` | `test_surfaces`, the existing "the test plan is placeholder buttons that carry no line" case gains `assertNil(slot.concrete)`. Red under: `testSlots` setting `concrete`. | none (nothing a player sees changes) | Both |
| TS-3 | P1 (standards question) | **The pad's marker is the drag handle's label `<name>  TEST MODE` / `PREVIEW`.** The handle stays shown while the pad is locked so that it can carry the label (`modules/Pad.lua:12-14`, `:436`, `:575`). The v2.114.0 MAY names the tag `TEST` and speaks of an *unlocked* display whose strip "comes back" when the handle hides. It does not say whether a handle kept up while locked, a two-word tag, or the `PREVIEW` flavor qualifies. Earlier re-vendors called the strip "not applicable" with no register row (`docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md:81-83`). | 24 | standard | none now: gap row written for standard v2.129.0. If the ruling goes the other way, `modules/Pad.lua` docks `TestStrip(root, { dock = "anchor", handle = inst.handle })` and the label drops its mark (one marker per mode). | If a code change is ruled: `test_pad`, "[TS-3] test mode docks the strip beyond the drag handle; the label carries no mark". Red under: no strip. | PAD-4 changes if the code changes (its Result is cleared) | Both |
| TS-4 | P2 | **The send feedback cannot be previewed.** A player who sets Icons → Glow → When: After sending, or who wants to see the sent and dropped flash and the guard dim, has to send a live line to see them. A click on a placeholder or previewed button only prints the echo (`modules/SendEngine.lua:593-601`). The flash (`R.Flash`, `modules/Pad_Render.lua:838-843`) and `Glow.Sent` (`modules/Glow.lua:131-150`) are insecure paint. | 16, 41 | state | `modules/SendEngine.lua` (the `meta.echo` branch also plays the sent flash for the pad's and dial's own flash time (`modules/Dial.lua:48` `FLASH_SECONDS`) and `Glow.Sent` on the clicked button or wedge; no `SEND_RESULT` on the bus, no guard stamp), `tests/test_preview.lua` | `test_preview`: "[TS-4] a click on a test placeholder plays the sent flash and the after-sending glow, and sends nothing". It asserts `btn.qcFlash:IsShown()`, `btn.qcSending` with `glowWhen = "send"`, no `SEND_RESULT` message, and no `State.lastSendAt`. Red under: the echo branch returning before the paint. | PAD-29 and DIAL-45 (new): in test mode and in Preview as, with After sending on, a click flashes and glows that button only, and chat shows the echo; nothing is sent. | Both |
| TS-5 | P3 | **Forever's placeholders wear arena callouts.** `testSamples` walks `BI.order` (`modules/Surfaces.lua:254-271`), which keeps every set on every client (`defaults/BuiltIns.lua:58-59`). Forever skips `bi.arena` (`defaults/GameIds_Clients.lua:147`), yet "Test group 3" on Forever shows Trinket used, CC, Swap, I'm in CC, Kill and Drink. preview-mode, *Kept current*, currency per client. | 28 | data | `modules/Surfaces.lua` (walk `BI.Seeded()`), `tests/test_surfaces.lua` | `test_surfaces`: "[TS-5] test mode's placeholders wear only the sets this client seeds". Under `KA0S_KIT_CLIENT=forever`, no placeholder name belongs to `bi.arena`'s callouts; under Retail the order is unchanged. Red under: walking `BI.order`. The existing names-and-icons case keeps passing on Retail. | Folded into TS-6's row | Forever (Retail unchanged) |
| TS-6 | P3 | **No Forever smoke row runs test mode.** No FOREVER row runs `/qc test` for the pads and the dial; only THANK-15 runs it, for the toast. clients-§6. | 1, 29 | smoke | `docs/smoke-tests.md` (the WoW Forever section and its index row) | none (smoke only) | FOREVER-28 (new): on Forever, `/qc test` shows four numbered groups on the pad with no arena callout, `Comms Pad  TEST MODE` on the strip, dial 1 open with paging on group 4, and the sample toast; combat ends it. | Forever |
| TS-7 | P3 | **No doc records the missing simulator or why.** No doc says the addon ships no simulator, which event-driven features nothing in test mode shows, or why (preview-mode, *Kept current*, coverage: "or the scenario list says why it is not"). | the event table in 02 | doc | `docs/testing.md` (a short *Test mode, previews and no simulator* paragraph pointing at this bundle), `docs/ARCHITECTURE.md` `## Documentation map` (register `docs/test-sim/` once, as a frozen store) | none (doc) | none | Both |

## Trade-offs, and the choice made

- **One data set or many states.** No state word is added. Preview as already shows the per-slot states on demand
  (the lockdown chip, padlocks, veils, combined actions), so a `/qc test <state>` would duplicate it. The default
  placeholders stay plain.
- **Overflow without noise.** The 16-button group already overflows a horizontal pad and pages a 12-slice ring at
  the default size. Nothing more is added. The data is tuned to the default button width (100) and ring radius
  (120).
- **Determinism.** Every builder is already deterministic: the seed order, and the crowd's seed 1. TS-5 keeps
  that, because `BI.Seeded()` is ordered.
- **A scenario or a suite case.** The send feedback (TS-4) is shown on a preview click, not in a scenario. That is
  cheaper, needs no guarded sender, and is what a player tuning the glow wants. The combat-only rows (20, 37, 45)
  stay K with secrets, because a simulator refuses in combat.
- **Per-client data.** TS-5 makes Forever's placeholders Forever's own. No scenario is involved.
- **Test churn.** TS-1 adds a case and changes the `test_dial` hub-text assertions (`tests/test_dial.lua:73`, `:235-282`:
  `TEST MODE` leaves the hub in test mode; `PREVIEW` stays). TS-2 adds one assertion. TS-4 adds one case. TS-5
  adds one case and leaves the Retail names case unchanged. The case count moves by about three, so
  `docs/test-cases.md` and the README badge are regenerated.

## Open decisions (for the owner)

| # | Question | Recommendation |
|---|---|---|
| D1 | Adopt `LibKa0s-Sim-1.0` and ship a simulator? It would play steps for 1, 3, 6 and 7 of the event table: zone into a key, a boss-pull lockdown and its lift, a stranger's buff, a role change. It brings the Master-controls *Sim mode* row, the launcher entry, the `sim` verb, the seam over `NS.Compat` and its `Unwrapped()` assertion. | **Not in this pass.** Record it as Deferred (TS-7's doc line says why): Preview as already draws every outcome statically, and the edges a simulator adds are a feature-sized change for an addon whose live risk is in combat, where a simulator refuses. Revisit if the owner wants the lockdown lift watchable. |
| D2 | TS-1 on the dial: the amber strip in test mode only, or also a strip for Preview as? | **Test mode only.** The rule covers the explicit test mode. Keep `PREVIEW` on the hub for the preview flavors, pending the standard's answer (gap row 2). |
| D3 | TS-3 on the pad: keep the handle-label marker and ask the standard to say it qualifies, or dock a `TestStrip` beyond the handle? | **Keep it, and ask v2.129.0 to ratify it.** The label is text, localized, readable without hovering, and on screen in every layout, which is exactly the MAY's reasoning, and it avoids two strips stacked above every pad. |
| D4 | Take TS-4 (send feedback on a preview click)? | **Take it.** It is the only K-only state a player configures. |
| D5 | Take TS-5 to TS-7 (P3)? | **Take all three.** Each is small and touches its own files. |

## Rows left for later

- Row 11, the empty pad (Visibility Always, no group). It is K only. It shows only after the player deletes every
  group on a pad, and a placeholder for it would crowd test mode.
- Row 13, a long callout label. It is K only, plus any user callout under the edit preview. Not worth a sample.

## Side findings (reported, left alone)

None. No render defect turned up on these surfaces.

## Upstream items

None for LibKa0s. `TestStrip`'s `dock = "hud"` and `dock = "anchor"` express both TS-1 and TS-3's alternative,
and `Sim.SampleCrowd` already serves the one sample person.

Two **standard** items were written to the run's gaps file
(`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/QuickComms.md`):

1. Whether the v2.114.0 MAY covers a drag handle kept shown while locked to carry the marker, and a tag spelled
   `TEST MODE` or `PREVIEW`.
2. Whether test mode's other flavors (Quick Comms' Preview as and edit preview, which draw synthetic plans)
   owe the strip, since *A test mode MUST say so* covers "the explicit test mode only".

## Deferred carry-overs

None. This is the first bundle, and the last release answer (2026-10-26) was Current.
