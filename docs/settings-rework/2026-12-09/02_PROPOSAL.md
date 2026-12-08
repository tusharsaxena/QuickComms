# Settings rework 2026-12-09: proposal

`/dev-copilot:wow-settings-rework`, Phase 2a (propose). Checked against the Ka0s WoW Addon Standard
**v2.128.0** and LibKa0s v1.129.0 as vendored. The evidence for every point is in
[`01_INVENTORY.md`](01_INVENTORY.md). Nothing in the addon changes in this phase, and Phase 2b runs only
after the owner approves.

**Every schema path stays.** Rows change only `group`, `subgroup` and declaration order, and one host
render function changes the order it appends the Position block in. No stored value, default, range,
choice set or session flag moves, so `tests/schema_pins.lua` stays as it is and nothing migrates. No
row changes page, so no Defaults button resets a different set of rows.

## 1. What is confusing now

| # | What | Rows, the tab they sit on, and the surface they change | Evidence |
|---|---|---|---|
| D-1 | The Dial strip has ten tabs and wraps to two rows | Slices (the slices' fill and shine) and Hub (the hub and the pointer) are both the wheel's paint, on two tabs. Animation (how the dial opens and closes) sits five tabs away from *Open at* (Layout > Position) | `settings/Dials.lua:287-299`; item 020 QUI-P23 |
| D-2 | Headings that restate their tab | *Hub*, *Hub border* and *Hub circle* on Hub; *Slice labels* and *Group labels* on Labels; *Button glow* on Buttons; *Icon glow* on Icons; *Page row* and *Page indicator* on Paging | `settings/SchemaMembers.lua:699`, `:871`, `:918`, `:640`, `:807`, `:821`; `settings/SchemaIcons.lua:45` |
| D-3 | The tab that styles the dial's text is not named *Text* | Dial > Labels: the show toggles and font blocks of the slice labels and the ring title | `SchemaMembers.lua:870-930` |
| D-4 | Rows lead a tab unheaded | Pad > Layout's six shape rows and Dial > Layout's three sit above a *Position* heading with none of their own | `SchemaMembers.lua:327-348`, `:370-384` |
| D-5 | Auto-thank's "why did this toast?" is split across two tabs, one of them a single row | *Mute* is on General, the nine content kinds on Where, *Raid buffs only* alone on Filter | `settings/AutoThank.lua:50-52`, `:62-66`, `:68-70` |
| D-6 | A one-row subsection | General > Behavior > *Your role* holds *Role* alone, and Role is an input to which groups show (the *Pads and dials* subject) | `settings/SchemaRows.lua:90-98` |
| D-7 | Two tooltips name a tab in words that are not a location string | *Inherit when conditions*: "Set the parent on the General tab."; Buttons' *Glow style*: "Drawn at the Icons tab's default knobs." | `locales/enUS_Settings.lua:236`, `:785` |
| D-8 | Pad's Defaults tooltip lists tabs out of strip order | "…layout, header, section titles, window, buttons and icons…" against the strip's Window, Header, Section titles | `settings/Pads.lua:295` |

## 2. The proposed layout

Only the Dial page, Pad > Layout, General > Behavior and the Auto-thank page change. Anything not
listed here stays exactly as it is, and section 2.5 says why.

### 2.1 Dial: ten tabs to eight (P1, P2, P3, P4)

```
before  [ General ][ Groups ][ Layout ][ Slices ][ Hub ][ Paging ][ Labels ][ Icons ][ Animation ][ Ring map ]
after   [ General ][ Groups ][ Layout and animation ][ Wheel ][ Paging ][ Text ][ Icons ][ Ring map ]
```

| Tab | Subsection | Rows | Change |
|---|---|---|---|
| General | none | Name, Enable this dial, the Keybindings line, Delete dial… | stays |
| Groups | none | Show groups as, Add group, the reorder list | stays |
| **Layout and animation** (was *Layout*) | **Shape and size** (new heading, P3) | Slices per ring \| Ring radius, Slice gap | gains a heading (options-ui-§7) |
| | Position | Open at, X offset \| Y offset, Reset this dial's position | stays |
| | **Open** (from the Animation tab, P2) | Style, Duration (seconds), Direction | moves: `dial.anim.open*` take this tab's `group`; their heading and `shownWhen` are kept |
| | **Close** (from the Animation tab, P2) | Style, Duration (seconds), Direction | moves: `dial.anim.close*`, the same way |
| **Wheel** (new; Slices and Hub merged, P1) | **Slices** (was *Colors*) | Slice color \| Use class color, Use the skin's color; Highlight color \| … | moves from Slices; the heading is renamed, since *Colors* alone is ambiguous beside the hub's colors |
| | Shine | Shine look, Shine strength, Shine tint, Bloom color A and B | moves from Slices |
| | Hub | Hub style \| Hub size, Backdrop color \| … | moves from Hub; under *Wheel* the heading no longer restates its tab |
| | Hub border | Hub border size, Hub border color \| … | moves from Hub |
| | Hub circle | Circle size \| Line width, Circle color \| … | moves from Hub |
| | Pointer | Show pointer \| Pointer size, Pointer offset, Pointer color \| … | moves from Hub |
| Paging | Page row, Arrows, Page indicator, Indicator border, Indicator background | as now | stays (on the heading stem, see gap G2) |
| **Text** (was *Labels*, P4) | Slice labels, Group labels, Tooltip | as now | tab renamed only (options-ui-§16 U-10d). Under *Text* the two label headings stop restating the tab. Tooltip stays last (QUI-L20) |
| Icons | Size, offset and crop, Color, Border, Icon glow, the selected style's knobs | as now | stays (on *Icon glow*, see G2) |
| Ring map | the listing | as now | stays (QUI-L33) |

The strip order follows each group's first declared row (`libs/LibKa0s/OptionsTabbed.lua:44-55`).
*Layout and animation*'s first row (`dial.slices`) comes before *Wheel*'s (`dial.slice.background`),
*Wheel*'s before *Paging*'s, and so on. The order above is what the library will draw, with no rows
re-declared across files.

The Dial Defaults tooltip is rewritten in the same change for the new tab names. It resets the same
set of rows (options-ui-§13: rewritten with any row move): *"Put the selected dial's groups-as, layout
and animation, wheel, paging, text with the tooltip placement, and icons back to their defaults, and
turn it on. Its name, groups, position and key are kept."*

### 2.2 Pad > Layout (P3)

| Subsection | Rows | Change |
|---|---|---|
| **Shape and size** (new heading) | Orientation \| Grid columns, Growth \| Button style, Pad scale \| Button spacing | gains a heading; row order kept |
| Position | X offset \| Y offset, Reset this pad's position | stays |

The Pad strip stays at eight tabs. The Defaults tooltip is reordered to the strip, with the same reset
set (D-8): *"Put the selected pad's visibility, groups-as, layout, window, header, section titles,
buttons and icons back to their defaults, and turn it on. Its name, groups and position are kept."*

### 2.3 General > Behavior (P6)

| Subsection | Rows | Change |
|---|---|---|
| Sending | When you are solo \| Spam guard (seconds), Play a sound on send \| Note dropped callouts in chat | stays |
| Pads and dials | Put instance-specific groups first \| Show the LOCKDOWN tag, Explain why groups show (tooltips) \| **Role** | *Role* joins from *Your role*, and the *Your role* heading goes |

Role's tooltip already says "on this character". It is the one per-character row on the tab, and it
keeps saying so.

### 2.4 Auto-thank: three tabs to two (P5)

```
before  [ General ][ Where ][ Filter ]
after   [ General ][ Filter ]
```

| Tab | Subsection | Rows | Change |
|---|---|---|---|
| General | none | Enable auto-thank (the leading switch), Thank button sends \| Whisper text | *Mute* leaves |
| **Filter** | **Where** (new heading; the old Where tab) | the content kinds this client offers (World, Dungeon, M+, Raid, …) | moves from the Where tab; the per-client `skipRender` is kept |
| | **Buffs** (new heading) | Mute \| Raid buffs only | *Mute* moves from General; *Raid buffs only* stays. On a client with no raid-buff list its row hides and *Mute* stays |

Every input of "why did this buff toast, or not?" is then on one tab, and no tab is one line. The
Filter tab always draws a row now, so `untabbedSkipRender` stops mattering. It stays harmless.

### 2.5 Words (P7)

| Where | Now | Proposed |
|---|---|---|
| Groups > When > Inherit when conditions (tooltip's last sentence) | "Set the parent on the General tab." | "Needs Parent group (Groups > General)." |
| Pad > Buttons > Button glow > Glow style (tooltip) | "How the glow looks. Drawn at the Icons tab's default knobs." | "How the glow looks. Drawn at the default knobs on Pad > Icons." |
| Pad and Dial Defaults tooltips | as in 2.1 and 2.2 | as in 2.1 and 2.2 |

New locale keys: *Wheel*, *Layout and animation*, *Shape and size*, *Buffs* and the three rewritten
tooltips. Keys left unused, which the unused-key case catches: *Colors*, *Labels* (once the Dial
constant moves), *Animation* (once its tab goes) and *Your role*, plus the three old tooltips. *Hub*,
*Slices*, *Where* and *Filter* stay in use as headings or tabs.

### 2.6 What stays, and the rule or ruling that keeps it

- **The landing page.** Not reorganized (options-ui-§5).
- **General: Master controls, Behavior, Skin, Keybindings.** The canonical order (options-ui-§15,
  skinning-§3, options-ui-§20).
- **Groups.** Its band (one row) and General, Callouts, When and What it sends were settled in item 020.
  Every input of a group's showing is on this page.
- **Pad.** Eight tabs, outside in (QUI-L09). *Unlock all pads* stays on General (QUI-L15). *Button
  style* stays on Layout (QUI-L17). *Button glow* and *Icon glow* keep their names (QUI-L13; see G2).
- **Dial.** *Tooltip side* and *Tooltip offset* stay last on the text tab (QUI-L20). *Ring map* stays a
  tab (QUI-L33). The sidebar names stay *Pad* and *Dial* (QUI-L31).
- **Profiles.** AceDBOptions, untabbed (options-ui-§3, §13).

## 3. Why it stays inside the standard

| Check | Section | Verdict |
|---|---|---|
| Landing page | options-ui-§5 | Untouched. |
| General page, Master controls first, canonical set | options-ui-§15, anti-pattern #68 | Untouched. Behavior loses a heading only. |
| Keybindings tab, last on General, one intro line | options-ui-§20, anti-pattern #98 | Untouched. |
| Profiles page | options-ui-§3 | Untouched. |
| Tab strip | options-ui-§13, anti-pattern #69 | The Dial goes from 10 tabs to 8, inside the SHOULD ceiling. Auto-thank's one-line Filter tab goes. Every row keeps a `group`. Each page's Defaults stays page-wide and resets the same rows, and its tooltip is rewritten to the new names. Tab state stays session-only: a renamed key heals to the first tab, with no migration. |
| Subsection headings | options-ui-§7, anti-pattern #71 | P3 removes the multi-row unheaded leads. P1 and P4 end the *Hub* and *Labels* stem restatements. P6 merges a one-row subsection. Every new heading is declared by a row's `subgroup`, and the Position heading stays the library's `PositionBlock` row. No heading is drawn by the host. |
| Sub-page count against load-on-demand | options-ui-§4 | Unchanged at six counting Profiles (General, Groups, Pad, Dial, Auto-thank, Profiles). Already at the SHOULD threshold; side finding S1. |
| Labels: case, 'and', location strings, dependent rows | options-ui-§21 | The new labels (*Layout and animation*, *Wheel*, *Text*, *Shape and size*, *Buffs*) are sentence case and join with 'and'. P7 brings two strings to `<Page> > <Tab>` with the exact label. No location string names a renamed tab (grep of `locales/`, `core/`, `modules/` and `settings/`). |
| Hidden sections | options-ui-§22 | Every `shownWhen` moves with its row: the animation Duration and Direction, the Bloom colors, the glow-style knobs. No gate changes. |
| Color swatches and companions | options-ui-§17 | Untouched. Pairs move whole. |
| Reorder lists | options-ui-§18, anti-pattern #75 | Untouched. |
| A row stamped to the page that draws it | options-ui-§14 | No row changes page. |
| Composed blocks and their words | options-ui-§15, §16, anti-patterns #73, #106 | No composed label or tooltip is touched. Only the host's `group` and `subgroup` passed to the composers change. |
| Skin tab | skinning-§3 | Untouched. |
| Test mode switch | preview-mode, options-ui-§15 | Untouched. |
| Default keys | launcher-§6 | Untouched. |
| Defaults and stored values | savedvariables-§1, §2 | No path, default or range moves. `tests/schema_pins.lua` unchanged. |
| Case inventory and badge | testing-§5 | Phase 2b adds strip-order cases, so it regenerates `docs/test-cases.md` and the README badge. |
| Doc homes | documentation-§3 | `docs/settings-panel.md` (the page table and each tab), `docs/smoke-tests.md`, the settings files' header comments and the README's settings lines move together in Phase 2b. |

No proposed change deviates. Nothing needs a register row.

## 4. Trade-offs

| Trade-off | Choice | Why |
|---|---|---|
| Page count against load-on-demand | No new page | The fix is tabs and subsections on existing pages. Splitting the Dial page would cross further past options-ui-§4's threshold. |
| What each Defaults resets | Unchanged | No row changes page. The Dial and Pad tooltips are reworded, not re-scoped. No cheap cosmetic row lands on a page with costly data. |
| Tabs against subsections | Fewer tabs on the Dial | *Wheel* becomes 35 rows under six headings, the same size as Pad > Buttons. *Layout and animation* is 12 rows and the Reset button under four headings. Both are long enough to scroll, and both keep one subject per heading. |
| Cross-page consistency | Accepted, stated | Pad keeps *Layout* while the Dial's tab becomes *Layout and animation*: a pad has no animation, by ruling. *Wheel* was the Dial's Layout tab name until item 020 (QUI-L22), so a returning player who remembers it will now find the paint there, not the geometry. |
| Library-owned words | None touched | The Master controls rows, the Skin tab, the Keybindings tab and the composed blocks' labels stay the library's. No upstream issue is needed for this layout. |
| Test churn | Moderate | Cases that pin tab names, headings or row groups move: `tests/test_page_dials.lua` (about 20 lookups of the Slices and Hub tabs), `tests/test_layout.lua` (Your role, Slices and Hub headings, the Auto-thank Where and Filter tabs), `tests/test_identity.lua:199` (the Role row's subgroup), `tests/test_anim.lua:401` and `tests/test_anim_styles.lua:198` (the Animation group), and Pad > Layout's heading cases in `tests/test_page_pads.lua`. Any case that drew the Slices or Hub tab only through its first-tab default must select *Wheel* first. One strip-order case per changed page (Dial, Auto-thank) with a `-- red under:` line. |
| Smoke records | One layout row rewritten per page, the rest repointed | Rewritten, owing a new sign-off: LAYOUT-4 (the Dial strip) and LAYOUT-1 (Behavior's headings). LAYOUT-3 gains the Pad's *Shape and size* heading. Repointed, keeping their sign-off: DIAL-35 (Hub tab → Wheel), ANIM-3 and ANIM-12 (Animation tab → Layout and animation), SHINE-2 and PLOOK-10 (Dial > Slices → Wheel), ROLE-1 (Behavior > Your role → Pads and dials), THANK-7 (Filter, unchanged path; Mute's step now on Filter). |

**Implementation notes for Phase 2b.** These are not decisions. They are the traps the library's rules
set.
- `Ed.PositionRows` hard-codes `group = L["Layout"]` (`settings/Editors.lua:216`). It takes the
  Dial's group from its `spec`, and the Pad keeps the default.
- The Dial's `renderLayout` (`settings/Dials.lua:236-260`) appends X and Y at the end of the tab's
  rows. With the Open and Close rows on the tab, they must instead be spliced straight after the
  Position rows (Open at). Otherwise *Position* is a subgroup that comes back after *Close*, and the
  library draws its heading twice (`libs/LibKa0s/OptionsFlow.lua:107-112`). The `afterSubgroup` Reset
  hook then still fires after Y.
- Keep each subgroup's rows contiguous in declaration order: the Hub block straight after Shine,
  *Mute* declared after the content kinds, and *Role* straight after *Explain why groups show* on the
  General page.

## 5. Side findings, reported only

| # | Finding | Evidence | Left alone because |
|---|---|---|---|
| S1 | Six options sub-pages counting Profiles (General, Groups, Pad, Dial, Auto-thank, Profiles). Options-ui-§4 says an addon with five or more SHOULD ship its options as a load-on-demand sibling addon. Nothing records it in `docs/ARCHITECTURE.md`'s register, and the 2026-12-08 audit did not grade it. | the registered pages: `settings/Panel.lua:135`, `settings/Groups.lua:869`, `settings/Pads.lua:294`, `settings/Dials.lua:302`, `settings/AutoThank.lua:117`, `settings/Profiles.lua:54` | Out of a layout rework's scope; the owner rules or the standard does (gap G3). |
| S2 | Pad > General leads with *Name* and *Enable this pad*, unheaded, above its *Visibility* heading. Options-ui-§7 lets one leading master switch sit unheaded. | `settings/SchemaMembers.lua:302-322` | The standard prescribes this tab's shape and then forbids it (gap G1). |
| S3 | *Button glow* (Buttons), *Icon glow* (Icons, both pages), *Page row* and *Page indicator* (Paging) carry their tab's stem. | `SchemaMembers.lua:640`, `:807`, `:821`; `settings/SchemaIcons.lua:45` | Owner rulings QUI-L13, L26 from the same day as the stem sentence; the standard's reach is unclear (gap G2). |
| S4 | The master lock is drawn on an instance page (*Unlock all pads*). | `settings/Pads.lua:189-199` | Owner ruling QUI-L15. |

**Gaps raised upstream.** These are written to
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/gaps/QuickComms.md` for the standard's
v2.129.0. None blocks this proposal. LibKa0s v1.129.0 can express every move above, so no library gap
is raised.
- **G1** (options-ui-§7 against §13 and §21): the instance General tab's identity rows (S2).
- **G2** (options-ui-§7, "stems included"): whether a heading that names a part of its tab's surface
  restates the tab (S3).
- **G3** (options-ui-§4): the standard still says no Ka0s addon needs load-on-demand options, and this
  one has six sub-pages (S1).

## 6. Open decisions

Everything else above is Claude's call: P3, P4, P5, P6 and P7. The owner decides these:

1. **The Dial strip.** *Recommended: (a).*
   - (a) P1 and P2 together: Slices and Hub become one tab, and Animation joins Layout. Eight tabs.
   - (b) P1 only: nine tabs, still one over the ceiling.
   - (c) Keep ten tabs and record a deviation row against options-ui-§13's eight-tab SHOULD.
   - (d) Adopt a nav rail on the Dial page (and the Pad page, for consistency): *General* (General,
     Groups, Layout, Ring map) and *Look* (Slices, Hub, Paging, Labels, Icons, Animation). This is
     larger: each page's Defaults narrows to the active rail entry and takes the rail tooltip
     verbatim (options-ui-§13), and the Groups page would stay rail-less.
2. **The merged slices-and-hub tab's name.** *Recommended: Wheel.*
   - *Wheel*: none of the six headings restates it, and the tooltips already say "wheel".
   - *Slices and hub*: four of its headings would then restate it, and the hub's would need renaming.
   - *Disc*: it collides with the Hub style *Rimmed disc*.
3. **The layout-and-animation tab's name.** *Recommended: Layout and animation*, with the *Open* and
   *Close* headings kept.
   - The alternative keeps *Layout*, to match the Pad, and renames the headings *Open animation* and
     *Close animation*. Under a tab named *Layout and animation* those two would restate the stem, so
     the headings and the tab name are one choice.
