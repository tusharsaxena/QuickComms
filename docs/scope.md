# Scope — Ka0s Quick Comms

## What it is for

Quick Comms puts predefined group callouts one click or one keypress away, on a Comms Pad (a strip
of buttons) or a ping-wheel-style Comms Dial, and shows the callouts that fit where the player is
and what they are doing. Every send goes through a secure button, the one path Midnight leaves open
during chat lockdown, so it works for the whole of a Mythic+ key, a boss pull and a PvP match
(design spec §1, in
[`superpowers/specs/2026-10-11-quickcomms-v1-design.md`](superpowers/specs/2026-10-11-quickcomms-v1-design.md)).

v1.0.0's design carries the callout library (each callout owned by one group, a reuse making a copy;
the 2026-10-17 amendment, which retired callouts shared between groups by reference), the
situation engine and the resolver, the secure send engine with a soft spam guard (dimming and
drop notes; no hard guard in combat, spec §9.2), any number of pads and dials, built-in sets for
dungeons and Mythic+, raid, arena, battlegrounds, the solo open world, any group (In Group) and game emotes (seeded into each profile as ordinary, editable groups; the
2026-10-18 amendment, which retired the read-only built-ins and their Customize), groups nested one
level, the settings panel with *Preview as…* and *Why is this showing?*. Export and import strings were built in phase 5 and
removed on 2026-10-25, before release, to be rebuilt later (tracked in the GitHub issues).

It serves **Retail Midnight and WoW Forever** (Interface 120107, 16001) from one codebase
([`module-map.md`](module-map.md#per-client-features) → *Per-client features*). On WoW Forever the content kinds are
the open world, dungeons, raids and battlegrounds: Mythic+, arenas, delves, scenarios and housing are
Retail only. Forever seeds no Arena set and only three battlegrounds, and its Dungeon set matches
dungeons alone. The role comes from the talent tree with the most points spent, the character is
named without a realm, and emote callouts and `/qc probe` work the same on both clients.

## What exists at the end of phase 5

The data layer: the situation snapshot and the restriction state, the token and channel rules, the
bake (one sanitized macro line per callout), the resolver, the library (the registry writer and its
load pass), the four shipped built-in sets, the Behavior defaults and `/qc check <id>`, which prints
what a callout would send and never sends. On top of it, phase 2 built the send engine (secure
buttons, the soft spam guard, the echo tracker, the combat-end queue), the default Comms Pad showing
the active built-in sets, test mode, the lock and the saved position. Phase 3 added the editors: the
Callouts, Groups (with the When editor and a Preview tab), Comms Pad and Share (then with a Built-in tab; removed 2026-10-25) pages
(since 2026-10-17 a group owns its callouts, and the callout popup on its Callouts tab replaces the
Callouts page),
"Preview as…" on the pads and `/qc preview` (since 2026-10-23 in a small window of its own, whose dropdown switches the situation and whose End preview ends it), and "Why is this showing?" on the pad header and
`/qc why`. Phase 4 added the Comms Dial in Relaxed mode: a key (or WoW's key bindings menu) opens it, a click on a wedge sends, a group wedge opens its ring, battleground node sets open straight on their nodes, and the Dial page sets it up. Phase 5 added sharing (an export string and an import; removed 2026-10-25, before release), the pad's Look font, border and background with class colors, the icon picker, battleground node sets (pinned to their compass winds until 2026-10-25), and the instance ids matched against the client's data (their in-game confirmation is the smoke test's); since 2026-10-18 the icon browser replaces the inline icon picker (the raid markers, every icon the macro icon selector offers, and every LibKa0s glyph, drawn in a color the player picks); since 2026-10-18 too, the built-in sets are seeded into each profile as ordinary groups (a battleground's nodes as groups inside its set) with Restore built-in groups in place of the Share page's Built-in tab and Customize, any group can sit inside a top-level group (one level), and a group's Preview tab is a table of each callout's name beside what it sends ([`superpowers/plans/2026-10-18-builtins-as-groups.md`](superpowers/plans/2026-10-18-builtins-as-groups.md)); since 2026-10-19 a Solo set ships too, the five node battlegrounds carry map-wide callouts of their own (a wedge of their own on the set's ring), every built-in callout and group draws a colored catalog glyph, the Groups page previews the group it edits on every pad and dial (Preview while editing, on by default), PREVIEW and TEST MODE ride the pad's drag strip, and right-clicking a pad's group title opens that group on the Groups page ([`superpowers/plans/2026-10-19-groups-polish.md`](superpowers/plans/2026-10-19-groups-polish.md)); since 2026-10-20 the battleground sets hold a group per objective, worded the same for either faction (every Alterac Valley general, captain, bunker, tower and graveyard with Attack and Defend, Isle of Conquest's Our base and Enemy base, and objective groups for Warsong Gulch, Twin Peaks, Wintergrasp, Ashran, Deephaul Ravine and Seething Shore), a grid pad sets a parent's small child sections side by side, and schema step 7 brings them to stored profiles ([`superpowers/plans/2026-10-20-bg-subgroups.md`](superpowers/plans/2026-10-20-bg-subgroups.md)); since 2026-10-20 too, every base-capture node (and Isle of Conquest's bases) holds Attack, Defend, INC and Clear as Wintergrasp's workshops do, Silvershard Mines holds its tracks and switches and Temple of Kotmogu its orbs and center, an In Group set (Hello, tyff, GLHF, ggty and the like) is active in any party, raid or instance group, and a pad's drag strip is as wide as the pad; since 2026-10-21 the Dial page sets the dial's look on tabs of its own (Wheel, Slices, Hub, Paging, Slice labels, Group labels, Icons), the dial is drawn as its slices on round art of its own, generated by `tools/gen-dial-textures.py` ([`superpowers/plans/2026-10-21-dial-polish.md`](superpowers/plans/2026-10-21-dial-polish.md)), and an optional shine in seven looks dresses the pad's buttons and the dial's slices, each surface its own ([`superpowers/plans/2026-10-21-shine-overlay.md`](superpowers/plans/2026-10-21-shine-overlay.md)); the review and audit fixes of 2026-10-25 brought the offline perf scenarios back under their ceilings with none raised (`padRebuild12` 66290.8 B/iter against 70656, `dialOpenClose` 1997.1 against 2048) and every function to CCN 15 or below in the sighted shadow; the release gate is read from the next automated-test bundle ([`automated-tests/RESULTS.md`](automated-tests/RESULTS.md)), and v1.0.0 shipped on 2026-10-26. The frame they plug into: the settings panel's
landing page, General page (Master controls) and Profiles page, the `/qc` command with the reserved verbs, the launcher, the debug console and
the diagnostics report, the performance harness, the stand-down latch, the message catalog and the
migration runner. The paragraph above was built in the plan's phases ([`superpowers/plans/2026-10-11-quickcomms-phase-0-1.md`](superpowers/plans/2026-10-11-quickcomms-phase-0-1.md)
for phases 0 and 1, [`superpowers/plans/2026-10-13-quickcomms-phase-2.md`](superpowers/plans/2026-10-13-quickcomms-phase-2.md)
for phase 2, [`superpowers/plans/2026-10-13-quickcomms-phase-3.md`](superpowers/plans/2026-10-13-quickcomms-phase-3.md)
for phase 3, [`superpowers/plans/2026-10-13-quickcomms-phase-4.md`](superpowers/plans/2026-10-13-quickcomms-phase-4.md)
for phase 4, [`superpowers/plans/2026-10-13-quickcomms-phase-5.md`](superpowers/plans/2026-10-13-quickcomms-phase-5.md)
for phase 5).

Since v1.0.0 (the combined-actions run, merged 2026-11-14): one press can send a callout's line,
perform a game emote (#16, #20), ping its target (#17) and mark it (#18), or any of those without a
line (Channel None); the callout popup picks the emote from an A–Z cascading dropdown; thirteen shipped
callouts carry an emote and the Emotes set ships twenty (#15, #20); and auto-thank (#19) toasts a
stranger's buff in the open world with a Thank button, on its own Auto-thank page. On 2026-11-14 the
Solo, In Group, Dungeon and Raid sets became the owner's (no migration: a new profile and Restore
built-in groups get them). The 2026-12-13 issue batch adds a callout's wordings (QC-1, #1: one
picked at random on each send), the callout cooldown (QC-3, #3), the Macro action (QC-8, #8: the
player's own macro lines, baked last) and a Comms Pad that folds to its header (MIN-QC); the window
fade (LibKa0s#98, General → Window) followed on 2026-12-15. In that batch (QC-23, #23) a callout's marker can be Clear
mark, and the Raid marks set (Star to Skull, then Clear mark, no chat line) is seeded into every
profile, always available; the Pings set (QC-24, #24: Attack, Warning, On my way and Assist, ping-only,
no chat line) ships the same way. A new profile has both on its pad and dial (QC-23b, owner ruling
2026-12-14); a stored profile gains them in its library only, and the player adds them to a surface.
Owner feedback round 8 (R8-QC1, 2026-12-15) adds the World marker action (`/wm`, the player clicks the
ground; Clear all is `/cwm`) and the World markers set, shipped as Raid marks is, between it and Pings;
on WoW Forever it waits on an in-game probe (WM-F1). R8-QC2 adds three library sets of shipped macros
(owner ruling 2026-12-15: a shipped macro may use `/run`): Leader tools (ready check, pull timers, role
check, convert to raid, everyone assist), Loot and status (rolls, AFK, DND, the stopwatch) and Focus and
assist. They are library-only (`libraryOnly`, coordinator ruling 2026-12-15): seeding puts them on no pad
or dial, a fresh profile's, a new surface's and Restore's included, and a stored profile gains them in its
library (step 25); the player adds them to a surface. The Raid set's Pull in 10 gains `/countdown 10` where the copy is unedited. Forever ships them all,
pending probe MS-F1. R8-QC3 gives eight In Group callouts and Solo's Thanks and Invite me further wordings
(the first never changes; a stored copy gains them only where unedited, step 26) and adds the Social set
(eight friendly lines, each with several wordings, most with an emote), library-only the same way.
Test mode and the previews show the batch (the 2026-12-14 test/sim re-look). Test group 4 wears the Raid marks
and Pings faces, a placeholder or previewed click plays the cooldown sweep without sending, and each previewed
click of a callout with several wordings echoes a fresh pick. The release is in the modes too (the 2026-12-16
re-look): Test group 4 adds the World markers' broom, and a preview echoes the world markers (or says the
client has none), the shipped wordings' fresh pick and every shipped macro without running it. Test mode and
Preview as fade in a pad its visibility hid.

Since 2.2.0 (the settings review of 2026-12-30, `settings/2026-12-30`): the thank toast has a duration, a scale, a
sound and a button that puts it back, and auto-thank a minimum buff duration and a thanks interval; the
player picks which sound a sent callout plays and the volume slider it follows; callout tooltips can be
turned off; and Tool window scale sizes the library's own windows (LibKa0s#167). A stored text box saves on
Enter or its Save button and shows whether it is saved (options-ui-§36, 2026-12-31).

## What it deliberately does not do

- Send anything the player did not press a button or a key for. There is no automatic callout and
  no addon-side send path besides the secure buttons (design decision D12); `/qc check` prints what
  a callout would send and never sends it.
- Read combat-only data (unit health, other units' auras, cooldowns): those are secret values in
  Midnight, and the situation engine reads only non-secret inputs. The one read of auras is auto-thank's
  (#19, F2): your own helpful auras, through a unit-filter frame for the player, acted on only out of
  combat; in combat it reads nothing and diffs after the fight. A toast never sends anything: the Thank
  button is a secure button you press.
- In v1.0.0: callout variants, confirmations, per-callout cooldowns, a key per callout,
  gamepad support, countdown callouts, an arc layout for pads, analytics, faction-aware wording,
  per-dungeon built-in sets, and any locale beyond enUS (design spec §1), and the hold, flick and
  release dial (C7). Groups nest one level only (2026-10-18 amendment): no group inside a group
  inside a group. Each is recorded here and in the design spec rather than left as a silent
  omission; those with a GitHub issue so far are callout variants (#1), confirmations (#2),
  per-callout cooldowns (#3) and a key per callout (#5). Variants (#1) and per-callout cooldowns (#3) have since
  shipped (the 2026-12-13 issue batch, above), and confirmations (#2) were closed as will-not-do (owner,
  2026-12-13). Countdown callouts have no feature of their own, but shipped macros start one (R8-QC2):
  the Leader tools set's Pull in 10, Pull in 5 and Cancel pull run `/countdown 10`, `5` and `0`, and
  the Raid set's Pull in 10 runs `/countdown 10` (schema step 25). Marks (#4) are no longer on this list: a
  callout can ping its target (#17) or put a raid target marker on it (#18), through the client's own
  `/ping` and `/tm` in the secure macro. The C7 upgrade has no issue
  yet: its record is the design spec §11.2 (*Upgrade (C7)*) and
  `docs/brainstorm/go-no-go/round-4-build-checks.md`.
