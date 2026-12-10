# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261210-234250`](20261210-234250/) | `6e46b04` | clean | 1.0.0 → 2.0.0 | 0/0 | 190 | 2182/1/2183 | pass | 54318 | 6219 | 8.0 | 2.4 | 15 | 0 | **green** |
| [`20261209-202927`](20261209-202927/) | `928828e` | clean | 1.0.0 | 0/0 | 190 | 2180/1/2181 | pass | 54279 | 6215 | 8.0 | 2.4 | 15 | 0 | **green** |
| [`20261104-042401`](20261104-042401/) | `7455a75` | clean | 1.0.0 | 0/0 | 164 | 1729/1/1730 | pass | 44043 | 4977 | 8.0 | 2.4 | 15 | 0 | **green** |
| [`20261102-005112`](20261102-005112/) | `e015b6d` | clean | 1.0.0 | 0/0 | 161 | 1698/1/1699 | pass | 43233 | 4880 | 8.0 | 2.4 | 15 | 0 | **green** |
| [`20261101-210705`](20261101-210705/) | `32bf98d` | clean | 1.0.0 | 0/0 | 161 | 1710/1/1711 | pass | 43181 | 4878 | 8.0 | 2.4 | 15 | 0 | **green** |
| [`20261101-203759`](20261101-203759/) | `00db040` | clean | 1.0.0 | 0/0 | 160 | 1690/1/1691 | pass | 42988 | 4851 | 8.0 | 2.4 | 15 | 0 | **green** |
| [`20261101-160020`](20261101-160020/) | `12afcd3` | clean | 1.0.0 | 0/0 | 157 | 1420/1/1421 | pass | 40490 | 4552 | 8.0 | 2.5 | 15 | 0 | **green** |
| [`20261101-030530`](20261101-030530/) | `d16c027` | clean | 1.0.0 | 0/0 | 151 | 1303/1/1304 | pass | 37829 | 4230 | 8.0 | 2.5 | 15 | 0 | **green** |
| [`20261101-011157`](20261101-011157/) | `7519cd5` | clean | 1.0.0 | 0/0 | 151 | 1303/1/1304 | pass | 37829 | 4230 | 8.0 | 2.5 | 15 | 0 | **green** |
| [`20261031-213820`](20261031-213820/) | `e63dad2` | clean | 1.0.0 | 0/0 | 151 | 1298/1/1299 | pass | 37776 | 4226 | 8.0 | 2.5 | 15 | 0 | **green** |
| [`20261031-202243`](20261031-202243/) | `15dde36` | clean | 1.0.0 | 0/0 | 148 | 1297/1/1298 | pass | 37722 | 4221 | 8.0 | 2.5 | 15 | 0 | **green** |
| [`20261026-113818`](20261026-113818/) | `cdfb373` | clean | 0.1.0 → 1.0.0 | 0/0 | 140 | 1176/1/1177 | pass | 35391 | 3903 | 8.1 | 2.6 | 15 | 0 | **green** |
| [`20261025-214031`](20261025-214031/) | `a3afba3` | **dirty** | 0.1.0 | 0/0 | 140 | 1176/1/1177 | pass | 35391 | 3903 | 8.1 | 2.6 | 15 | 0 | **green** |
| [`20261025-200510`](20261025-200510/) | `aacdc1d` | clean | 0.1.0 | 0/0 | 140 | 1175/1/1176 | pass | 35364 | 3900 | 8.1 | 2.6 | 15 | 0 | **green** |
| [`20261014-002540`](20261014-002540/) | `6cc22be` | clean | 0.1.0 | 0/0 | 109 | 686/1/687 | pass | 19073 | 2364 | 7.2 | 2.5 | 15 | 0 | **green** |
| [`20261013-094801`](20261013-094801/) | `fdf7756` | clean | 0.1.0 → 0.1.0 | 0/0 | 37 | 136/1/137 | pass | 2632 | 477 | 4.4 | 2.0 | 13 | 0 | **green** |

## Test suite

**2183 cases** — 2182 passed, 0 failed, 1 skipped. The generated inventory
[`20261210-234250/test-cases.md`](20261210-234250/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **2181 → 2183** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 190 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 7 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `docs/brainstorm/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**7 scenarios** from `tests/perf.lua`; the measurements are in
[`20261210-234250/perf.json`](20261210-234250/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `bracketCaptureOff` | 1000 | 0.00002 | 0.00 | 0.0 |
| `dialPointerCaptureOff` | 1000 | 0.00430 | 0.00 | 224.0 |
| `dialPointerNoHarness` | 1000 | 0.00534 | 0.00 | 224.0 |
| `padRebuild12` | 200 | 0.81411 | 3.00 | 86687.8 |
| `dialOpenClose` | 200 | 0.43379 | 1.00 | 45924.6 |
| `dialOpenCloseRing` | 200 | 1.72388 | 1.00 | 186761.7 |
| `situationRefresh` | 500 | 0.06583 | 1.00 | 2016.0 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261210-234250`](20261210-234250/) — **this run's measurement, not its diff.** Max CCN **15** across 6219
functions, **0** of them warned on; 11 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Compat.lua` | 1026 | Newly crossed 2026-12-09. Accepted: one wrapper per version-variant or optional client read plus the secret guards (compat, events-frames-taint-§8), 91 small functions, max CCN under the gate; guarding, not tangle. If it nears 1,400, peel the role and specialization readers into `core/Compat_Role.lua`. |
| 1000–1500 (on notice) | `modules/Library.lua` | 1458 | Peel next (2026-12-09: 1,342 → 1,458, now near the cap; the peel this entry named is owed). Was on notice: the registry writer holds every membership, order, id and reference write by design (architecture-§5); the import section is gone with Share (2026-10-25), so it shrank. No peel planned for v1.0.0; if it nears 1,500, peel the seeding and restore section (`seedGroup`, `seedNew`, `Lib.RestoreBuiltins`, `Lib.SeedFromOverlay`) into `modules/Library_Seed.lua`. |
| 1000–1500 (on notice) | `modules/Pad_Render.lua` | 1013 | Newly crossed 2026-12-09. On notice: insecure button and header paint, grown by the header-row marks (AF-HDR-QC), the skin bands (SD-SK-QC) and the tooltip adoption (RV124A-QC). No peel now; if it nears 1,400, peel the tooltip lines (`R.TooltipLines` and its helpers) into `modules/Pad_Tooltip.lua`. |
| 1000–1500 (on notice) | `settings/SchemaMembers.lua` | 1036 | Newly crossed 2026-12-09. Accepted: schema rows (architecture-§5), one row per member field, grown by the settings rework (SR, 2026-12-09); data, not tangle. If it nears 1,400, split the pad and dial rows from the callout and group rows. |
| 1000–1500 (on notice) | `tests/test_autothank.lua` | 1185 | Newly crossed 2026-12-09. Accepted: case count, not tangle; one Auto-thank behavior per case. Split along `AT.Accept` / `AT.Fill` / `AT.Macro` if it nears 1,400. |
| 1000–1500 (on notice) | `tests/test_callout_popup.lua` | 1378 | Newly crossed 2026-12-09. Peel next: case count, not tangle, but it is already at 1,378, at the 1,400 split line the other suites use; split the token list and preview-line cases (what `settings/Callouts.lua` keeps) into `tests/test_callout_popup_tokens.lua` before it grows again. |
| 1000–1500 (on notice) | `tests/test_library.lua` | 1271 | Accepted: case count, not tangle; one registry-writer behavior per case. |
| 1000–1500 (on notice) | `tests/test_pad.lua` | 1069 | Accepted: case count, not tangle; split it along its groupings if it nears 1,400. |
| 1000–1500 (on notice) | `tests/test_page_groups.lua` | 1276 | Accepted: split on 2026-10-25 (RA-09) from 1,500 to 1,131; its nesting cases now live in `tests/test_page_groups_nesting.lua`. |
| 1000–1500 (on notice) | `tests/test_skin_flip.lua` | 1071 | Accepted: crossed 2026-11-01; case count, not tangle; one skin behavior per case. Split at its section rules if it nears 1,400. |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1214 | Accepted: the addon's thin extender over the kit's mock_base, one client API per stub; it grows with the API surface the addon reads. |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

