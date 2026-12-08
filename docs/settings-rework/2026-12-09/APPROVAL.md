# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.**

The run lead's delegate decides on the owner's behalf (owner ruling, `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`).
I read the proposal (`02_PROPOSAL.md`) and the inventory (`01_INVENTORY.md`), checked them against the
addon's settings code (`settings/Dials.lua`, `settings/AutoThank.lua`, `settings/Editors.lua`,
`libs/LibKa0s/OptionsTabbed.lua`), and checked them against options-ui in Standard v2.128.0.

## The four questions

| Question | Answer |
|---|---|
| Does it make settings easier to find? | Yes. The Dial strip goes from ten tabs on two rows to eight on one. The wheel's paint (slices, shine, hub, pointer) ends up on one tab, and how the dial opens sits beside where it opens. Auto-thank's "why did this toast, or not?" inputs end up on one tab, and the one-row Filter tab is gone. |
| Does it keep every schema path? | Yes. Only `group`, `subgroup` and declaration order change, and the Dial layout renderer splices its rows in a new order. No path, default, range, choice set or page moves, so `tests/schema_pins.lua` stays as it is and each Defaults button resets the same rows. |
| Does it break the standard or muscle memory for no gain? | No. Ten Dial tabs are over options-ui-§13's eight-label SHOULD, and the change brings the page back under it without a deviation row. The unheaded leads (D-4) and the one-row subsection (D-6) are options-ui-§7 findings. The two tooltips (D-7) fix options-ui-§21 location strings. The *Wheel* tab name is reused, but the old *Wheel* (the Dial's geometry tab) was renamed *Layout* in item 020 before `1.0.0-release` was tagged (`git merge-base --is-ancestor e364d64f 1.0.0-release`), so no released player ever learned it. |
| Is it churn for its own sake? | No. Every move answers a cited diagnosis (D-1 to D-8). The proposal leaves alone everything an earlier ruling settled (QUI-L09, L13, L15, L17, L20, L31, L33) and reports S1 to S4 without acting on them. |

I verified the strip-order claim in the code. `OptionsTabbed.lua` `collectTabs` builds the strip from
the groups in their declaration order. A host tab keyed by a group takes that group's place, so the
explicit `Ed.Tabs` list in `settings/Dials.lua:289-298` does not reorder the strip. The proposed order
(*Layout and animation* before *Wheel* before *Paging* …) follows from the first declared row of each group.

## Open decisions (section 6), resolved

1. **The Dial strip: (a).** P1 and P2 together, eight tabs. (b) is still over the ceiling, (c) records a
   deviation that a merge can avoid, and (d) narrows the Defaults button's reach to one rail entry
   and adds a second navigation level to a page that needs neither.
2. **The merged tab's name: Wheel.** None of its six headings restates it. Nothing released ever
   carried the old *Wheel* (see above).
3. **The layout tab's name: Layout and animation**, keeping the *Open* and *Close* headings.

## Amendments

1. **Auto-thank > Filter: name the second heading *Casters and buffs*, not *Buffs* (section 2.4).**
   *Mute* filters by who cast the buff (no one, strangers, friends and guild). It does not filter by
   which buff, so a *Buffs* heading mislabels the first of its two rows. *Casters and buffs* covers
   both rows, is in sentence case, joins with 'and' (options-ui-§21) and does not restate *Filter*.
   The locale-key list in section 2.5 changes to match: the new key is *Casters and buffs*, and
   *Buffs* is not added.

Everything else is approved as written: P1 to P7, the Defaults tooltip rewrites, the implementation
notes (the `Ed.PositionRows` group, splicing the Open and Close rows after Position in `renderLayout`,
contiguous subgroups) and the test and smoke-record churn listed in section 4. Phase 2b may proceed.
