# 04 — Execution plan (M2: adoptions)

Milestone M1's commit `RV124-QC` re-vendored LibKa0s v1.124.0 (`01_DELTA.md`, `05_SUMMARY.md`). Milestone M2
is one sequential chain in this repo, on `feat/2026-12-01-revendor-libka0s-v1-124`. Each item writes its
characterization tests first (asserting what is drawn or stored), keeps the gate green and lands as its own
commit, `<ID>: <what>`; each item's in-game checks go in `docs/smoke-tests.md`.

| Order | Item | What | Depends on | Smoke |
|---|---|---|---|---|
| 1 | RV124A-QC | The six clear wins: placeor, showlines, hidefor, iblease, kitmock, headerart (03). This bundle's 02 to 04 land with it. | RV124-QC | TIP-7, TIP-8, PAD-26, ICON-6 |
| 2 | IC-QC | The Groups page's icon row as `O.IconChooser` on `B.Lease()`; the callout popup's two-column row kept as a host row only if the library row cannot lay it out (recorded). | RV124A-QC | IC-QC's own |
| 3 | PS-QC | The pad's drag strip on the DragHandle place spec: `place = { extent = root, grow = ... }`, no `onDrop`, no snap; every move path calls `handle:Place()`; the strip's three marks kept. | RV124A-QC | PS-QC's own |

Gate for each: `ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua` and
`KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` green; `python3 -m pytest -q tools/seeds`; no
non-vendored Lua file above 1500 lines; `tests/perf.lua` under its ceilings; `docs/test-cases.md`
regenerated and the README test badge on its Total.

Milestone M3 (`SD124-QC`) then syncs the docs for the adopted surfaces.
