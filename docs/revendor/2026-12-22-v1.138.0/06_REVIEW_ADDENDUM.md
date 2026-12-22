# 06 Review addendum

Written after the bundle was executed, by the run's review step (`IR-R-QuickComms: review fixes`).
Files 01 to 05 stay as they were. This file answers the one open item in `03_DECISIONS.md` and
records one place where the addon departs from the run's spec.

## #160 host half (03_DECISIONS.md: "check: this run")

Owner ruling R17 (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/inputs/OWNER_DECISIONS.md`)
says #160 keeps tab bodies across every switch in every addon. In LibKa0s v1.138.0 a body is kept only
when the host opts in (`opts.keep`, OptionsTabbed minor 5). The steps before review opted in nowhere.

| Page | Decision | Why |
|---|---|---|
| Auto-thank | kept (`keep = true`). Its structural refresh, including a profile change, runs under `ViewSwitch` (`Editors.RequestRefresh`, `Ed.keep`) | Every tab is schema rows, each with a refresher, and no host hook draws anything |
| General | kept (`keep = true`) | Master controls and Behavior are schema rows plus the library's composed tail. Skin and Keybindings are the library's own tabs and carry refreshers. PartyFrameEnhanced keeps the Skin tab the same way |
| Groups, Pad, Dial | **not kept** | Each render cancels the page's ReorderList controller (`Ed.CancelReorder`) and resets its live lines (`ctx.qcLive`). The band's picker changes what every tab draws. The long lists fill in steps through the host's own `Ed.Fill`. A re-shown body would not drag, and its live lines would go stale |

QuickComms has no rail and no section switch. Its unit switch is the editor band's picker, which
belongs to the pages that are not kept. The library runs the skin switch as a view switch. **Owner
sign-off is owed** for leaving the three editor pages unkept, because R17 asks for every page.
Re-check this when the editor pages move off ReorderList or off the host's stepped fill.

## Zoom default stays 0 (03_SPEC.md §1.4, R11)

§1.4 lists "QuickComms 0" among the defaults that rise to 0.08. The Icons tab's Zoom default
(`defaults/Icons.lua`) stays 0. Zoom crops every icon on a pad or a dial: game icons, LibKa0s glyphs
and raid markers alike. Glyphs and raid markers are exempt art under §1.2, and a 0.08 default would
clip them. The draw-time floor (`NS.IconFloor` in `IS.ApplyIcon`) already draws every game icon at
0.08 or more whatever Zoom says, so R11's visible result, game art cropped at least 0.08, holds.
§1.4 and §1.2 conflict here, and this addon follows §1.2. **Owner sign-off is owed.** If the owner
wants the default raised anyway, it is a change to `zoom = 0` in `D.For` (`defaults/Icons.lua`) plus a migration for stored profiles, and glyphs and
raid markers would then show cropped.

## Owner rulings on the two sign-offs (2026-12-22, IR follow-ups)

Added after the owner ruled (Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/inputs/OWNER_DECISIONS.md`).
The sections above stay as written; this records how each open sign-off closed.

- **#160 host half: C6, "rewrite now", option A (pool the same rows).** The sign-off for leaving the
  editor pages unkept is no longer owed: they are kept now (`FU-QC-LISTS`). `Ed.ReorderRows` is the
  library's pooled reorder list (`NS.MakeReorderPool`, WidgetsReorderPool 2), each pooled row holding
  the AceGUI row it drew before, its first build stepped (`firstRows`, `stepRows`). `Ed.TableRows`
  boxes each row with `W.RowBox` (WidgetsReorder 9). The Groups, Pad and Dial pages keep one body a
  tab a member (`keep = "member"` in `Ed.keep`, `keepKey` the member): a tab click and the band's
  picker are view switches; a list body carries its list (`O.KeepOwn`), its stepped rows
  (`O.KeepDefer`), its live lines (`Ed.Live`, among the refreshers) and a probe of the applied look
  (`O.KeepProbe`, `Ed.SkinStamp`). A library write, a profile change and Preview as… stay structural,
  so no body outlives a change to what it drew. The cost and the limit are in `docs/performance.md`
  and `docs/known-limitations.md`; smoke FU-QC-1 to FU-QC-6.
- **Zoom default stays 0: C1, ruled as written above.** No code change. The default stays 0, glyphs
  and raid markers stay whole, and the draw-time floor covers game icon art. The sign-off is no
  longer owed; smoke IR-2 checks it.
