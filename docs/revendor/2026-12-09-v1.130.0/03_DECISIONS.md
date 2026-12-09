# 03 — Decisions (LibKa0s v1.129.0 -> v1.130.0)

No owner was present. The run lead's rulings decide each candidate: adopt every candidate Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md` names for QuickComms in a consumer list, plus any other whose value clearly beats its cost; decline the rest with a reason here. This run makes no GitHub writes: a decline worth tracking is a row in that run's `plan-data/side-findings/QuickComms.md`, never an issue. Order: a live defect first, then a recorded gap, then new capability, ties by the smaller blast radius.

| # | Candidate | Decision | Basis | Record |
|---|---|---|---|---|
| B1 | `O.RefuseInCombat` on the delete and Reset all confirmations, and the public name in `settings/Groups.lua` (LG-07) | **adopt** | Live defect: `QUICKCOMMS_DELETE_MEMBER` and `QUICKCOMMS_RESET_ALL` can be accepted mid-pull past the page's combat cover, and options-ui-§2 makes the refusal a MUST from this re-vendor. GAPS.md G-37 sweeps every host with a settings-page StaticPopup. | 04 item B1 |
| B4 | Let the composer's `default = false` carry Reset all to the Test mode row (LG-03) | **adopt** | GAPS.md G-11 lists QuickComms. One redundant override removed, and the reset while off pinned silent. Smallest blast radius of the recorded gaps. | 04 item B4 |
| B3 | The test toast's label line carries TEST MODE (G-16, the Toast note of LG-10) | **adopt** | GAPS.md G-16 names QuickComms: its test mode shows a Toast sample from placeholder data, so the tag goes in `build`. Additive, the sample only. | 04 item B3 |
| B2 | `O.PageHeader{ layout = "Flow" }` for the Groups band (LG-06) | **adopt** | GAPS.md G-36 names `settings/Groups.lua:677-700`; the library names QuickComms. Replaces the hand-built bridge. | 04 item B2 |
| B5 | Composer `needs` (LG-04) | **not now** | options-ui-§21 *Dependent rows* is a SHOULD, and `needs` covers only the composed half of the dependent rows here, which mostly carry no tail at all. One sweep of every dependent row, hand and composed, with its exact parent label and location, is worth doing once rather than half now. | side-findings `QuickComms.md`, `RV130-1`, low |
| B6 | `O.Section` with `opts.parent` (LG-08) | **never** | No bespoke editor here draws its own heading into a container (`grep -rn 'Section(' --include='*.lua' settings modules core`: two calls, both on a library ctx). Structural, so no tracking row. | this file |
| B7 | Sim `d.panel.close = "session"` (LG-02) | **never** | No Sim instance; the addon reads `Sim.SampleCrowd` only. Structural, no tracking row. | this file |
| C | Callout 8 (`tag`), WaypointArrow 4 (`sampleStrip`) | **never** | Neither major is looked up and neither surface exists here (`02_CANDIDATES.md`, C). Settled at v1.129.0 for Callout. | this file |

Standard-side items GAPS.md names for QuickComms (G-17, G-19) are not library candidates and are not decided here; they are recorded as side-findings `RV130-2` and `RV130-3` so the standards follow-through carries them. Nothing was left unreached.
