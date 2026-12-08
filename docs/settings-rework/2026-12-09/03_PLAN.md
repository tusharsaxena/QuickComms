# Settings rework 2026-12-09: plan

`/dev-copilot:wow-settings-rework`, Phase 2b (execute). The proposal (`02_PROPOSAL.md`) and the
inventory (`01_INVENTORY.md`) are frozen from approval on (`APPROVAL.md`, decision approve-amended).
Only the ledger below moves.

**Branch.** The run works on `feat/2026-12-09-addon-polish`, the collection run's branch
(`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`, "Fences"), not on the
`feat/<date>-settings-rework` branch the command names. That is the repo-local plan convention the
command defers to.

## The approved layout

As `02_PROPOSAL.md` section 2, with the amendment applied:

- **Dial** (P1, P2, P3, P4): `[ General ][ Groups ][ Layout and animation ][ Wheel ][ Paging ][ Text ][ Icons ][ Ring map ]`.
  - *Layout and animation*: Shape and size (Slices per ring, Ring radius, Slice gap), Position (Open at,
    X offset, Y offset, Reset this dial's position), Open, Close.
  - *Wheel*: Slices (was Colors), Shine, Hub, Hub border, Hub circle, Pointer.
  - *Text* (was Labels): Slice labels, Group labels, Tooltip.
- **Pad > Layout** (P3): a *Shape and size* heading over the six shape rows, then Position.
- **General > Behavior** (P6): *Role* joins *Pads and dials*; the *Your role* heading goes.
- **Auto-thank** (P5, amended): `[ General ][ Filter ]`. Filter holds *Where* (the content kinds) and
  ***Casters and buffs*** (Mute, Raid buffs only). Not *Buffs*: Mute filters by who cast the buff.
- **Words** (P7): the Inherit when conditions and Glow style tooltips become location strings; the
  Pad and Dial Defaults tooltips are rewritten to the new names in strip order.

## Owner's answers (APPROVAL.md)

1. The Dial strip: (a), P1 and P2 together, eight tabs.
2. The merged tab's name: *Wheel*.
3. The layout tab's name: *Layout and animation*, keeping the *Open* and *Close* headings.
4. Amendment: Auto-thank > Filter's second heading is *Casters and buffs*; the key *Buffs* is not added.

## Claude's calls

- Every schema path, default, range, choice set and page stays. Only `group`, `subgroup` and
  declaration order move, plus the order `renderLayout` splices the Position block in.
- `Ed.PositionRows` takes an optional `spec.group`; the Pad keeps the default `Layout`, the Dial passes
  *Layout and animation*.
- The Dial's `renderLayout` splices X and Y straight after Open at, so *Position* stays one contiguous
  run before *Open* and *Close* and its heading draws once; the Reset hook still fires after Y.
- *Mute* is declared after the content kinds, so *Where* leads the Filter tab and *Casters and buffs*
  follows it, contiguous.
- Auto-thank keeps `untabbedSkipRender = true`; it is harmless now that Filter always draws a row.

## Side findings left alone

S1 to S4 of `02_PROPOSAL.md` section 5, unchanged. G1 to G3 are already in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/QuickComms.md`.

## Ledger

| Step | What | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | f2d17d8 |
| 2 | Rows: group, subgroup, declaration order | done | f2d17d8 |
| 3 | Hooks: Position splice and Reset hook on the Dial | done | f2d17d8 |
| 4 | Duplicates | not applicable (none in the proposal) | |
| 5 | Words: locale keys, location strings, Defaults tooltips | done | f2d17d8 |
| 6 | Tests: layout pins, strip-order cases, inventory and badge (2164 to 2166) | done | f2d17d8 |
| 7 | Docs: settings-panel, smoke rows, schema, module map, data flow, tooltip placement, the doc map's store list, code comments | done | (this commit) |
| 8 | Gate: luacheck 0/0, both client runs 2166/0, seed tests 17, line cap | done | f2d17d8, (this commit) |

Smoke rows owed: LAYOUT-1 and LAYOUT-4 (rewritten, sign-off cleared) and LAYOUT-8 (new). Repointed with
their sign-off kept: DIAL-35, ANIM-2, ANIM-3, ANIM-12, ART-1, SHINE-2, PLOOK-10, ROLE-1, THANK-7, LAYOUT-6
and the skin checks that name the Dial's Text tab. No library or standard gap was hit beyond G1 to G3.
