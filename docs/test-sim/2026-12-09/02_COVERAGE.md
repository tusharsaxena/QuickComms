# Test and sim mode re-look, 2026-12-09: coverage and standards check

The rows come from `01_INVENTORY.md` section 1.1. The columns are the sources from section 1.2:

| Column | Source |
|---|---|
| **TM R** / **TM F** | Test mode's placeholders (pad `TestPlan`, dial `TestDialPlan`, the sample toast), on Retail and on Forever |
| **PV R** / **PV F** | Preview as (`PA:<preset>`) and the edit preview (`EP`), test mode's second and third flavors, on Retail and on Forever |
| **K** | The headless suites (`K:<suite>`) |
| **M** | The smoke rows (`M:<ID>`) |

There is no unlock-preview column (unlocking draws no placeholders, B) and no scenario column (no simulator, C).
Marks are as the command defines them: `T`, `P`, `K`, `M`, `—` and `n/a`. A Preview as cell reads `T:PA` or `T:EP`,
because the player turns it on from Master controls like test mode and sees it on the display.

## Comms Pad

| # | Row | TM R | TM F | PV R | PV F | K | M |
|---|---|---|---|---|---|---|---|
| 1 | Pad drawn from placeholder data, four groups | T | T | T:PA | T:PA | K:test_surfaces | M:PAD-4 (R only, see TS-6) |
| 2 | Show groups as Sections | T | T | T:PA | T:PA | K:test_pad | M:PAD |
| 3 | Show groups as Merged | T | T | T:PA | T:PA | K:test_pad | — |
| 4 | Show groups as Tabs (one at a time, wheel) | T | T | T:PA | T:PA | K:test_pad | M:PAD |
| 5 | Orientation Horizontal / Vertical / Grid, columns 1 and 12 | T | T | T:PA | T:PA | K:test_pad_layout | M:PAD |
| 6 | Growth down and up (the strip flips under) | T | T | T:PA | T:PA | K:test_pad | M:PAD |
| 7 | Button style Icon and label / Icon only / Label only | T | T | T:PA | T:PA | K:test_pad_render | M:PAD |
| 8 | Pad scale 0.5 and 2, spacing 0 and 20 | T | T | T:PA | T:PA | K:test_pad_layout | — |
| 9 | Overflow: a 16-button group at Horizontal | T (group 4) | T | T:PA (battlegrounds) | T:PA | K:test_surfaces | M:PAD-4 |
| 10 | Nested child sections side by side on a grid | — | — | T:PA (battleground sets) | T:PA | K:test_pad | M:BG |
| 11 | Empty pad (no active group, Visibility Always) | — | — | — | — | K:test_surfaces | — |
| 12 | Long pad name on the strip | T | T | T:PA | T:PA | K:test_pad | M:PAD-4 |
| 13 | Long callout label cut to the button | — | — | T:EP (a user's own) | T:EP | K:test_pad_render | — |
| 14 | Collapsed pad | T | T | T:PA | T:PA | K:test_pad | M:PAD |
| 15 | Window, Header, Section titles, Buttons, Icons looks; shine; skin; glow Always / Hover | T | T | T:PA | T:PA | K:test_pad_render, test_skin_hud | M:LOOK, SHINE, PLOOK, SKIN-5 |
| 16 | After sending glow, sent / dropped flash, spam-guard dim | — | — | — | — | K:test_glow, test_sendengine | M:SEND, ICONS |
| 17 | Padlock on a locked callout | — | — | T:PA (Solo, M+) | T:PA | K:test_surfaces | M:PAD |
| 18 | "Sends nothing here" veil | — | — | T:PA (Solo) | T:PA | K:test_pad_render | M:PREVIEW-9 |
| 19 | Lockdown chip | — | — | T:PA (M+, Arena, battleground) | T:PA (battleground) | K:test_surfaces | M:PAD |
| 20 | Stale hint (a situation change in combat) | n/a (combat) | n/a | n/a | n/a | K:test_surfaces | M:PAD |
| 21 | Situation chip text | — | — | T:PA | T:PA | K:test_pad_render | M:PAD |
| 22 | Fade Out of combat / Until mouseover, Faded opacity | T | T | T:PA | T:PA | K:test_pad | M:PAD |
| 23 | Visibility In combat / When a group is active | n/a (test mode shows every pad, `PL.VisibilityDriver`) | n/a | n/a | n/a | K:test_pad_layout | M:PAD |
| 24 | Marker: `TEST MODE` / `PREVIEW` on the drag strip, locked and unlocked | T | T | T:PA | T:PA | K:test_pad, test_preview | M:PAD-4, PAD-28 |
| 25 | A pad closed by its X shows for test mode | T | T | — | — | K:test_pad_close | M:PAD-24 |
| 26 | Combined actions in the tooltip; skipped rows (no ping on Forever) | — | — | T:PA (M+ Brez, Kick Target) | T:PA (Dungeon: "No ping") | K:test_pad_render | M:ACTION |
| 27 | Click echo (nothing sent, the line it would send) | P | P | P | P | K:test_preview | M:PREVIEW-10 |
| 28 | Placeholder names are this client's shipped callouts | T | **— (arena names, TS-5)** | n/a | n/a | K:test_surfaces (Retail order only) | — |

## Comms Dial

| # | Row | TM R | TM F | PV R | PV F | K | M |
|---|---|---|---|---|---|---|---|
| 29 | Dial opens with placeholder rings (Categories) | T | T | T:PA | T:PA | K:test_dial | M:DIAL-9 (R only, see TS-6) |
| 30 | Flat with More | T | T | T:PA | T:PA | K:test_dial | M:DIAL |
| 31 | Slices Auto / 4 / 6 / 8 / 12 | T | T | T:PA | T:PA | K:test_dial_layout | M:DIAL |
| 32 | Overflow: a ring past its slices pages | T (group 4 of 16) | T | T:PA | T:PA | K:test_dial | M:DIAL-9 |
| 33 | Ring radius 70 and 180, Auto icon size, slice gap | T | T | T:PA | T:PA | K:test_dial_look | M:DIAL |
| 34 | A group wedge opens a ring; battleground nodes | T (group wedges) | T | T:PA (Arathi Basin) | T:PA | K:test_dial | M:DIAL-9, BG |
| 35 | A lone active group opens on its callouts | — | — | T:EP | T:EP | K:test_dial | M:DIAL |
| 36 | Hub lockdown chip | — | — | T:PA (M+, Arena) | T:PA (battleground) | K:test_dial | M:DIAL |
| 37 | Hub stale hint | n/a (combat) | n/a | n/a | n/a | K:test_dial | M:DIAL |
| 38 | Open at the cursor | n/a (test mode opens dial 1 at its place by design, DIAL-9) | n/a | n/a | n/a | K:test_dial_catcher | M:DIAL |
| 39 | Open and close animations | T | T | T:PA | T:PA | K:test_anim | M:ANIM-9 |
| 40 | Marker on the dial | hub text only, **no `TestStrip` (TS-1)** | as R | hub `PREVIEW` | as R | K:test_dial | M:DIAL-9 |
| 41 | After sending glow and flashes on a wedge | — | — | — | — | K:test_glow | M:ICONS |
| 42 | Padlock, veil on a wedge | — | — | T:PA | T:PA | K:test_dial | M:DIAL |

## Auto-thank toast, the selector window, lines

| # | Row | TM R | TM F | PV R | PV F | K | M |
|---|---|---|---|---|---|---|---|
| 43 | Sample toast, caster from the library's crowd | T | T | n/a (not under previews) | n/a | K:test_autothank_testmode, test_sample_names | M:THANK-14, THANK-15 (R and F) |
| 44 | Thank sends Emote / Whisper / Both (button label) | T | T | n/a | n/a | K:test_autothank | M:THANK |
| 45 | Toast held through combat, burst queued | n/a (combat) | n/a | n/a | n/a | K:test_autothank (secrets) | M:THANK |
| 46 | Selector window with every flavor | n/a | n/a | T:PA, T:EP | T:PA | K:test_preview_window | M:PREVIEW-1..15 |
| 47 | Refusal lines (stood down, combat) and combat-end lines | — | — | — | — | K:test_preview, test_disabled | M:PAD-4, PREVIEW-5 |
| 48 | Launcher tooltip's Test mode line | n/a | n/a | n/a | n/a | K:test_setup (launcher) | M:STATE-2 |

Rows 47 and 48 are chat and chrome, not something test mode draws. Row 47 counts as K only below and row 48 as
`n/a`; neither is a gap.

## Totals

Counted over the 48 rows above, per client, by the best mark across the TM and PV columns:

| | Retail | Forever |
|---|---|---|
| Rows | 48 | 48 |
| Covered by T / P (test mode, Preview as, the edit preview, the echo) | 38 | 37 |
| K only (the player cannot see it before meeting it live) | 4 (rows 11, 16, 41, 47) | 4 |
| `—` (a gap) | 0 | 1 (row 28) |
| `n/a` (combat-only, or by design) | 6 (rows 20, 23, 37, 38, 45, 48) | 6 |

Two rows carry a standards question rather than a coverage mark: row 24 (TS-3) and row 40 (TS-1).

## Event-driven features with no scenario step

The addon ships no simulator, so none of these has a step. For each, here is what covers it now and what a step
would add.

| Feature (01, 1.1) | What covers it now | A step that would exercise it, or why not |
|---|---|---|
| 1. Stepping into content changes the groups | Statically, every Preview as preset (T:PA); K:test_surfaces, test_situation | A "zone into a key" step through a Compat seam over `Situation`'s reads. Preview as already shows every outcome without the edge, so a step adds only the transition. |
| 2. A press: flash, after-sending glow, guard dim, drop note | K only | A step would have to guard the sender, and the flash and glow can be shown more cheaply on a preview click (TS-4). The drop note needs a lost echo, which a step could fake. |
| 3. The boss-pull lockdown and its lift | Statically, Preview as M+ / Arena / battleground (T:PA); K:test_restrictions with secrets | A step through `Compat.InChatMessagingLockdown`. The lift after an encounter is the edge no static view shows. |
| 4. The stale hint after a combat situation change | K | Not as a step: the simulator refuses in combat (preview-mode), and the hint exists only in combat. |
| 5. The combat fade and visibility | K; M:PAD | Not as a step, for the same reason as 4. |
| 6. A stranger's buff offers a Thank toast | Statically, the sample toast (T); K:test_autothank | A step that fires `UNIT_AURA` through the seam with a crowd caster. The Thank press is guarded. |
| 7. A role change moves groups | K:test_identity, test_groups_when | A step through `Compat.PlayerRole`. Preview as uses the live role, so no static view shows another role. |

Steps 1, 3, 6 and 7 are possible with `LibKa0s-Sim-1.0`. Whether to adopt it is open decision D1 in `03_FIX_LIST.md`.

## The standards check (v2.128.0)

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, *Preview / test mode*: ship a test mode, session-only, ended by combat, refused in it, Master-controls row | `modules/Preview.lua:48-71`, `:579-590`; `settings/Schema.lua:48-50`; `settings/Panel.lua:51` | Compliant |
| preview-mode: not cleared by re-locking; ended by its switch, combat, *Reset all settings* | `modules/Preview.lua`; `tests/test_schema.lua:146-159` | Compliant |
| preview-mode, the launcher entry through the one handler; launcher-§2 (grayed while disabled) | `core/LauncherSetup.lua:66-67` | Compliant |
| preview-mode and skinning-§10: the picker enters test mode through the same handler and puts it back | `core/SkinSetup.lua:435-500`; `tests/test_skin_picker.lua:92-109` | Compliant |
| preview-mode: the same render path as live data | `modules/Surfaces.lua:522-530` (the plan goes through `Pad.Apply` / `Dial.Apply`) | Compliant |
| preview-mode, *A test mode MUST say so*: a localized marker readable without hovering, in every layout | Pad: the drag strip's label, shown while locked too (`modules/Pad.lua:12-14`, `:436`). Collapsed: the strip stays. Dial: hub text (`modules/Dial_Render.lua:425-431`). Toast: its note. | Localized and visible in every layout. **Placement graded below.** |
| preview-mode, *Where the strip sits* (MUST from the re-vendor of `LibKa0s v1.103.0`; vendored v1.129.0); anti-patterns #97, #118 | The **dial** is a HUD display (no title bar) that draws placeholder wedges with no `TestStrip` and no drag handle; its marker is a hub font string. | **Finding, TS-1 (#97).** |
| preview-mode, *On an unlocked HUD display, the tagged drag handle MAY be the marker* (v2.114.0) | The **pad**'s `DragHandle` label ends in `TEST MODE` or `PREVIEW`, not the bare tag `TEST`; the handle stays shown while locked to carry it, so no strip "comes back" | **Open question, TS-3.** The standard does not say whether a two-word tag, a handle kept up while locked, or Preview as's `PREVIEW` meets the MAY. A gap row was written for the standard. |
| preview-mode, *One marker per mode on screen* (SHOULD NOT) | Pad: the header carries no mode word (`modules/Pad_Render.lua:940`; `tests/test_pad_render.lua:163`) | Compliant |
| preview-mode, *The in-game simulator* (MAY), its MUSTs, anti-patterns #112 and #126 | No simulator | Not applicable (library-stack-§7: a non-adopter is not a finding) |
| preview-mode, *Sample characters*, rules 1-5 and rule 6 (binds at the re-vendor of `LibKa0s v1.113.0`; vendored v1.129.0); anti-pattern #128 | The one person is `Sim.SampleCrowd(client, 1, 1)[1]` in each client's shape (`modules/AutoThank_Toast.lua:337-346`). No own list. The suite asserts no `Sample…`/`Mock…` literal outside `tests/` (`tests/test_sample_names.lua:96`). | Compliant |
| preview-mode, *Kept current*, **coverage** | 01 and the matrix above | Three rows K only, one Forever gap; see the fix list |
| preview-mode, *Kept current*, **currency** | Preview as ids under the seed contract, re-validated 2026-11-15 on both clients; TOC 120105, 16001 | Compliant against the contract. Forever placeholders wear arena names (TS-5), which is a client-content slip, not an id error. |
| preview-mode, *Kept current*, **fidelity** | Every placeholder field a renderer reads, except `concrete` (`modules/Surfaces.lua:285`), which nothing reads for a test slot: `R.TooltipLines` reads it only with `slot.line` (`modules/Pad_Render.lua:244-247`) and `S.RefreshLocks` skips test plans (`modules/Surfaces.lua:595`) | **Finding, TS-2** (dead field). No removed option or vanished control is driven. |
| slash-commands-§3, -§7: the verb in `COMMANDS`, refused while disabled | `settings/Slash.lua:69-70`; `tests/test_disabled.lua:536`, `:555` | Compliant |
| events-frames-taint-§11: a chat sender prints instead of sending under test mode | `modules/SendEngine.lua:593-601` (`meta.echo` prints, returns before any attribute) | Compliant |
| localization-§5, and names never through `L` | `L["TEST MODE"]`, `L["PREVIEW"]`, `L["Test group %d"]`; the crowd name raw (`modules/AutoThank_Toast.lua:345`) | Compliant |
| savedvariables: session-only stores | `core/State.lua`; `docs/schema.md:139-142` | Compliant |
| testing-§12: a test that cannot fail | The cases in 01 F drive the real plan and paint | Compliant |
| clients-§6: smoke per client | No FOREVER row runs test mode for the pads and dial | **P3, TS-6** |
| automated-tests-§5, documentation-§3: where the re-look is recorded | The release `ANALYSIS.md` section exists (2026-10-26). `docs/test-sim/` is not yet registered in `## Documentation map`. | Phase 2 registers it |
