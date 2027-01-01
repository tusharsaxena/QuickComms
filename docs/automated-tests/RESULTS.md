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
| [`20270101-171443`](20270101-171443/) | `fc6e1b3f` | clean | 2.2.0 → 2.3.0 | 0/0 | 212 | 2406/1/2407 | pass (budgets 75/75) | 61780 | 7075 | 8.0 | 2.5 | 15 | 0 | **green** |
| [`20270101-124443`](20270101-124443/) | `d23a70b2` | clean | 2.2.0 → 2.3.0 | 0/0 | 212 | 2406/1/2407 | pass (budgets 75/75) | 61782 | 7075 | 8.0 | 2.5 | 15 | 0 | **green** |
| [`20261226-134107`](20261226-134107/) | `5606a16` | clean | 2.1.1 → 2.2.0 | 0/0 | 207 | 2356/1/2357 | pass (budgets 75/75) | 60274 | 6901 | 8.0 | 2.4 | 15 | 0 | **green** |
| [`20261226-114034`](20261226-114034/) | `1ec5b6f` | clean | 2.1.0 → 2.1.1 | 0/0 | 207 | 2356/1/2357 | pass (budgets 75/75) | 60274 | 6901 | 8.0 | 2.4 | 15 | 0 | **green** |
| [`20261217-223628`](20261217-223628/) | `b3edb05` | clean | 2.0.0 → 2.1.0 | 0/0 | 206 | 2308/1/2309 | pass | 58189 | 6583 | 8.1 | 2.5 | 15 | 0 | **green** |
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

**2407 cases** — 2406 passed, 0 failed, 1 skipped. The generated inventory
[`20270101-171443/test-cases.md`](20270101-171443/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 2407 cases.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 212 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 7 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `docs/brainstorm/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**7 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-171443/perf.json`](20270101-171443/perf.json).

| `scenario` | `iters` | `ms/iter` | `notes/iter` | `bytes/iter` |
|---|---|---|---|---|
| `bracketCaptureOff` | 1000 | 0.00002 | 0.00 | 0.0 |
| `dialPointerCaptureOff` | 1000 | 0.00309 | 0.00 | 224.0 |
| `dialPointerNoHarness` | 1000 | 0.00494 | 0.00 | 224.0 |
| `padRebuild12` | 200 | 0.85243 | 3.00 | 81724.3 |
| `dialOpenClose` | 200 | 0.36214 | 1.00 | 46390.1 |
| `dialOpenCloseRing` | 200 | 1.39552 | 1.00 | 186746.6 |
| `situationRefresh` | 500 | 0.03955 | 1.00 | 2016.0 |

**Frame budgets: 75 of 75 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `firstBuildRequest` | frame | ok | `ms=0.103/32 bytes=7432/7600 api=11/12 draws=0/0 frames=0/0 warms=0/0 widgets=0/0` |
| `firstBuild` | step | ok | `ms=6.387/32 bytes=15337829/15644800 api=1481/1511 steps=12/12 draws=2/2 frames=443/452 warms=10/10 widgets=0/0` |
| `debugConsoleFirstOpen` | open | ok | `ms=1.935/100 bytes=332242/337400 api=71/75 frames=16/17 widgets=0/0` |
| `debugConsoleReopen` | frame | ok | `ms=0.030/32 bytes=240/250 api=0/0 frames=0/0 widgets=0/0` |
| `perfPanelFirstOpen` | open | ok | `ms=0.644/100 bytes=312224/316800 api=69/73 frames=13/14 widgets=0/0` |
| `perfPanelReopen` | frame | ok | `ms=0.063/32 bytes=7536/7600 api=0/0 frames=0/0 widgets=0/0` |
| `skinPickerFirstOpen` | open | ok | `ms=1.232/100 bytes=121889/122400 api=24/24 frames=0/0 widgets=5/6` |
| `skinPickerReopen` | frame | ok | `ms=1.404/32 bytes=118975/119800 api=24/24 frames=0/0 widgets=5/6` |
| `iconBrowserFirstOpen` | open | ok | `ms=4.436/100 bytes=2140455/2190300 api=326/335 frames=106/109 widgets=6/7` |
| `iconBrowserReopen` | frame | ok | `ms=0.376/32 bytes=20176/20500 api=0/0 frames=0/0 widgets=0/0` |
| `calloutPopupFirstOpen` | open | ok | `ms=1.308/100 bytes=823973/835400 api=37/37 frames=12/13 widgets=52/54` |
| `calloutPopupReopen` | frame | ok | `ms=1.452/32 bytes=661466/678100 api=8/8 frames=1/2 widgets=51/53` |
| `emoteMenuOpen` | frame | ok | `ms=2.913/32 bytes=416314/424700 api=5/6 rows=443/452 frames=4/5 widgets=0/0` |
| `toastFirstShow` | open | ok | `ms=0.675/100 bytes=204877/208800 api=31/38 frames=7/8 widgets=0/0` |
| `previewWindowFirstOpen` | open | ok | `ms=1.209/100 bytes=362330/428500 api=47/47 draws=0/0 frames=9/10 warms=0/0 widgets=0/0` |
| `previewStart` | transition | ok | `ms=0.942/32 bytes=216106/349800 api=20/20 draws=0/0 frames=0/0 warms=0/0 widgets=0/0` |
| `previewStartRun` | step | ok | `ms=11.199/32 bytes=2220558/5878500 api=781/921 steps=2/4 draws=2/2 frames=20/129 warms=0/2 widgets=0/0` |
| `padFold` | transition | ok | `ms=0.876/32 bytes=13691/14000 api=119/119 frames=0/0 widgets=0/0` |
| `padUnfold` | transition | ok | `ms=1.793/32 bytes=139926/141100 api=129/129 frames=0/0 widgets=0/0` |
| `padWheel` | transition | ok | `ms=0.796/32 bytes=43882/44900 api=115/118 frames=0/0 widgets=0/0` |
| `dialOpenClose` | frame | ok | `ms=1.342/32 bytes=93310/96000 api=16/17 frames=0/0 widgets=0/0` |
| `aboutPageFirstOpen` | open | ok | `ms=0.813/100 bytes=303081/308800 api=4/5 frames=0/0 widgets=29/30` |
| `generalPageFirstOpen` | open | ok | `ms=1.101/100 bytes=597457/652500 api=13/13 frames=6/7 widgets=25/26` |
| `generalPageReshow` | repaint | ok | `ms=0.021/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `padPageFirstOpen` | open | ok | `ms=1.137/100 bytes=675287/679800 api=14/14 frames=9/10 widgets=22/23` |
| `padPageReshow` | repaint | ok | `ms=0.150/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `padPageTabGeneral` | transition | ok | `ms=2.036/32 bytes=305399/381000 api=3/3 frames=0/0 widgets=20/21` |
| `padPageTabGroups` | transition | ok | `ms=3.737/32 bytes=816545/1396000 api=4/4 frames=0/0 widgets=67/68` |
| `padPageTabLayout` | transition | ok | `ms=1.723/32 bytes=474245/481000 api=3/3 frames=0/0 widgets=27/28` |
| `padPageTabWindow` | transition | ok | `ms=2.028/32 bytes=522762/523500 api=13/13 frames=0/0 widgets=27/28` |
| `padPageTabHeader` | transition | ok | `ms=2.465/32 bytes=729778/865600 api=17/17 frames=0/0 widgets=55/57` |
| `padPageTabSectiontitles` | transition | ok | `ms=3.651/32 bytes=705210/872200 api=17/17 frames=0/0 widgets=55/57` |
| `padPageTabButtons` | transition | ok | `ms=3.360/32 bytes=1006371/1031700 api=25/25 frames=0/0 widgets=85/87` |
| `padPageTabIcons` | transition | ok | `ms=4.421/32 bytes=874225/1207700 api=7/7 frames=0/0 widgets=76/78` |
| `dialPageFirstOpen` | open | ok | `ms=1.408/100 bytes=559534/563600 api=14/14 frames=9/10 widgets=13/14` |
| `dialPageReshow` | repaint | ok | `ms=0.091/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `dialPageTabGeneral` | transition | ok | `ms=1.443/32 bytes=188009/514700 api=3/3 frames=0/0 widgets=11/12` |
| `dialPageTabGroups` | transition | ok | `ms=4.162/32 bytes=911026/1492400 api=4/4 frames=0/0 widgets=67/68` |
| `dialPageTabLayoutandanimation` | transition | ok | `ms=2.807/32 bytes=624448/875000 api=3/3 frames=0/0 widgets=39/40` |
| `dialPageTabWheel` | transition | ok | `ms=3.488/32 bytes=1342666/1350300 api=15/15 frames=0/0 widgets=91/93` |
| `dialPageTabPaging` | transition | ok | `ms=3.838/32 bytes=873907/901500 api=3/3 frames=0/0 widgets=80/82` |
| `dialPageTabText` | transition | ok | `ms=3.118/32 bytes=728489/782700 api=11/11 frames=0/0 widgets=60/62` |
| `dialPageTabIcons` | transition | ok | `ms=2.984/32 bytes=913842/932200 api=7/7 frames=0/0 widgets=79/81` |
| `dialPageTabRingmap` | transition | ok | `ms=2.781/32 bytes=266764/267500 api=16/16 frames=0/0 widgets=3/4` |
| `autothankPageFirstOpen` | open | ok | `ms=1.124/100 bytes=418964/427500 api=8/8 frames=3/4 widgets=25/25` |
| `autothankPageReshow` | repaint | ok | `ms=0.057/32 bytes=0/200 api=1/2 frames=0/0 widgets=0/0` |
| `autothankPageTabGeneral` | transition | ok | `ms=1.282/32 bytes=286180/292100 api=3/3 frames=0/0 widgets=23/23` |
| `autothankPageTabFilter` | transition | ok | `ms=1.740/32 bytes=412398/418500 api=3/3 frames=0/0 widgets=33/33` |
| `groupsFirstShow` | open | ok | `ms=4.061/100 bytes=694836/700800 api=12/12 draws=0/0 frames=6/7 warms=0/0 widgets=32/33` |
| `groupsEditPreviewStart` | frame | ok | `ms=0.853/32 bytes=79392/113000 api=23/23 draws=0/0 frames=0/0 warms=0/0 widgets=0/0` |
| `groupsEditPreviewRedraw` | frame | ok | `ms=6.404/32 bytes=1330060/1348400 api=161/162 draws=0/0 frames=16/17 warms=1/1 widgets=30/31` |
| `groupsTabGeneral` | transition | ok | `ms=3.536/32 bytes=463537/467100 api=3/3 frames=0/0 widgets=30/31` |
| `groupsTabWhen` | transition | ok | `ms=3.717/32 bytes=853114/964200 api=15/15 frames=12/13 widgets=47/48` |
| `groupsCalloutsTab20` | transition | ok | `ms=12.303/32 bytes=2766815/2821800 api=62/64 filling=1/2 frames=44/45 widgets=85/86` |
| `groupsCalloutsFillFrame` | frame | ok | `ms=5.585/32 bytes=883406/901100 api=36/37 filling=-1/0 frames=18/19 widgets=30/31` |
| `groupsSendsTabBG` | transition | ok | `ms=9.906/32 bytes=1328740/1355300 api=53/55 filling=1/2 frames=8/9 widgets=45/46` |
| `groupsSendsFillFrame` | frame | ok | `ms=3.843/32 bytes=928721/949500 api=37/38 filling=0/0 frames=6/7 widgets=38/39` |
| `groupsCalloutsReshow` | transition | ok | `ms=3.457/32 bytes=197902/201800 api=5/6 frames=0/0 widgets=4/5` |
| `reportDiagnostics` | frame | ok | `ms=4.861/32 bytes=243827/286400 api=166/208 frames=1/1 lines=128/168 widgets=0/0` |
| `reportList` | frame | ok | `ms=3.707/32 bytes=231699/236000 api=341/348 frames=0/0 lines=341/348 widgets=0/0` |
| `reportWhy` | frame | ok | `ms=0.453/32 bytes=10277/10800 api=12/16 frames=0/0 lines=11/15 widgets=0/0` |
| `reportCheck` | frame | ok | `ms=0.327/32 bytes=6923/7110 api=4/5 frames=0/0 lines=3/4 widgets=0/0` |
| `reportProbe` | frame | ok | `ms=2.167/32 bytes=68120/69200 api=11/12 frames=0/0 lines=5/6 widgets=0/0` |
| `reportProbeIds` | frame | ok | `ms=0.646/32 bytes=16675/16800 api=9/10 frames=0/0 lines=6/7 widgets=0/0` |
| `reportProfileList` | frame | ok | `ms=0.282/32 bytes=3215/3300 api=5/6 frames=0/0 lines=4/5 widgets=0/0` |
| `reportPreviewList` | frame | ok | `ms=0.836/32 bytes=70304/119000 api=33/53 frames=0/0 lines=30/52 widgets=0/0` |
| `battlegroundEnter` | step | ok | `ms=10.340/32 bytes=9430873/13376100 api=1206/1380 steps=7/8 draws=2/2 frames=200/345 warms=5/6 widgets=0/0` |
| `libraryWriteUnshown` | step | ok | `ms=3.815/32 bytes=1167749/1193100 api=28/32 steps=2/2 draws=0/0 frames=0/0 warms=0/0 widgets=0/0` |
| `libraryWriteShown` | step | ok | `ms=8.977/32 bytes=2028579/2070500 api=835/854 steps=2/2 draws=2/2 frames=0/0 warms=0/0 widgets=0/0` |
| `battlegroundLeave` | step | ok | `ms=6.295/32 bytes=1356154/1381800 api=700/714 steps=2/2 draws=2/2 frames=0/0 warms=0/0 widgets=0/0` |
| `testModeOn` | step | ok | `ms=6.034/32 bytes=1700325/2109900 api=786/802 steps=3/3 draws=2/2 frames=18/34 warms=1/1 widgets=0/0` |
| `testModeOff` | step | ok | `ms=5.422/32 bytes=1360597/1387000 api=713/728 steps=2/2 draws=2/2 frames=0/0 warms=0/0 widgets=0/0` |
| `testModeStart` | transition | ok | `ms=1.157/32 bytes=14260/17700 api=13/13 draws=0/0 frames=0/0 warms=0/0 widgets=0/0` |
| `testModeStop` | transition | ok | `ms=0.440/32 bytes=6852/15200 api=8/8 draws=0/0 frames=0/0 warms=0/0 widgets=0/0` |
| `surfacesRequest` | frame | ok | `ms=0.061/32 bytes=1680/1700 api=2/3 draws=0/0 frames=0/0 warms=0/0 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-171443`](20270101-171443/) — **this run's measurement, not its diff.** Max CCN **15** across 7075
functions, **0** of them warned on; 17 file(s) in the 1000–1500 band and 0 over the 1500 cap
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
| 1000–1500 (on notice) | `core/Compat.lua` | 1050 | Newly crossed 2026-12-09. Accepted: one wrapper per version-variant or optional client read plus the secret guards (compat, events-frames-taint-§8), 91 small functions, max CCN under the gate; guarding, not tangle. If it nears 1,400, peel the role and specialization readers into `core/Compat_Role.lua`. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `locales/enUS_Settings.lua` | 1008 | Newly crossed 2027-01-01 (967 at 2.2.0-release). Accepted: one string per line for the settings panel, grown by the new settings (SET D-1 to D-4, Tool window scale) and by tooltips that say defaults and units; data, not tangle. If it nears 1,400, move the editor strings (the Groups page, the When editor, the callout popup) into a topic file of their own, `locales/enUS_Editors.lua` (localization-§6). |
| 1000–1500 (on notice) | `modules/Library.lua` | 1207 | Peeled 2026-12-31 (QC-47): the seeding and restore section moved to `modules/Library_Seed.lua` (340 lines), which leaves 1,178 here. On notice: what remains is the registry writer's membership, order, id and reference writes, held in one file by design (architecture-§5). If it nears 1,400 again, peel Prepare's repair steps into `modules/Library_Repair.lua`. |
| 1000–1500 (on notice) | `modules/Pad_Render.lua` | 1067 | Newly crossed 2026-12-09. On notice: insecure button and header paint, grown by the header-row marks (AF-HDR-QC), the skin bands (SD-SK-QC) and the tooltip adoption (RV124A-QC). No peel now; if it nears 1,400, peel the tooltip lines (`R.TooltipLines` and its helpers) into `modules/Pad_Tooltip.lua`. |
| 1000–1500 (on notice) | `modules/Surfaces.lua` | 1126 | Newly crossed 2026-12-26 (753 at 2.1.0-release). On notice: the stepped, selective rebuild (QC-PL-1: the run queue, the per-surface prints, the warm steps) and the combat-edge build (TS3-1) landed here, and the 2.1.1 complexity fix split `stepDials` into helpers; steps, not tangle. No peel now; if it nears 1,400, peel the stepper run (`S.Request`, the step functions and the warm helpers) into `modules/Surfaces_Steps.lua`. |
| 1000–1500 (on notice) | `settings/CalloutPopup.lua` | 1019 | Newly crossed 2026-12-17 (855 at 2.0.0-release). On notice: the callout editor gained a row per new member field (wordings QC-1, cooldown QC-3, macro QC-8, world marker R8-QC1) and the fade (FF-2); rows, not tangle. No peel now; if it nears 1,400, peel the action rows (ping, raid marker, world marker, macro, cooldown) into `settings/CalloutPopup_Actions.lua`. |
| 1000–1500 (on notice) | `settings/Editors.lua` | 1229 | Newly crossed 2026-12-26 (728 at 2.1.0-release). On notice: the Groups page's stepped lists (QC-PL-3) and the pooled, kept editor lists (FU-QC-LISTS) added the pool, the stepped fill and the live lines; one list machinery, not tangle. No peel now; if it nears 1,400, peel the list machinery (`Ed.Fill`, `Ed.ReorderRows`, the pool and the live lines) into `settings/Editors_Lists.lua`. |
| 1000–1500 (on notice) | `settings/SchemaMembers.lua` | 1130 | Newly crossed 2026-12-09. Accepted: schema rows (architecture-§5), one row per member field, grown by the settings rework (SR, 2026-12-09); data, not tangle. If it nears 1,400, split the pad and dial rows from the callout and group rows. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `tests/test_autothank.lua` | 1179 | Newly crossed 2026-12-09. Accepted: case count, not tangle; one Auto-thank behavior per case. Split along `AT.Verdict` / `AT.Fill` / `AT.Macro` if it nears 1,400. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `tests/test_builtins.lua` | 1024 | Newly crossed 2026-12-17 (801 at 2.0.0-release). Accepted: case count, not tangle; one built-in set or seeding rule per case, grown by the seven new sets (QC-23, QC-24, R8-QC1..3). Split the round 8 library-only sets into their own suite if it nears 1,400. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `tests/test_callout_popup.lua` | 1239 | Split 2026-12-31 (QC-47): the token and preview-line cases moved to `tests/test_callout_popup_tokens.lua` (168 lines), which leaves 1,239 here. On notice: case count, not tangle; split the action-slot and split-check cases (CA-M2-7, CA-M2-8) out if it nears 1,400. |
| 1000–1500 (on notice) | `tests/test_database.lua` | 1029 | Newly crossed 2026-12-17 (957 at 2.0.0-release). Accepted: case count, not tangle; one schema step or migration per case, grown by steps 23 to 26 for the new sets. Split the per-step migration cases into `tests/test_database_steps.lua` if it nears 1,400. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `tests/test_library.lua` | 1274 | Accepted: case count, not tangle; one registry-writer behavior per case. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `tests/test_pad.lua` | 1076 | Accepted: case count, not tangle; split it along its groupings if it nears 1,400. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `tests/test_page_groups.lua` | 1281 | Split 2026-12-31 (QC-47): the long-list cases moved to `tests/test_page_groups_kept.lua` (190 lines), which leaves 1,281 here; its nesting cases left on 2026-10-25 (RA-09) for `tests/test_page_groups_nesting.lua`. Case count, not tangle. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `tests/test_skin_flip.lua` | 1071 | Accepted: crossed 2026-11-01; case count, not tangle; one skin behavior per case. Split at its section rules if it nears 1,400. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1239 | Accepted: the addon's thin extender over the kit's mock_base, one client API per stub; it grows with the API surface the addon reads. Already tracked as QC-47 (2026-12-31; owner: the maintainer). |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

