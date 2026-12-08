# 03 — Smoke tests (review of 2026-12-08)

These are in-client checks for the changes in `02_PROPOSED_CHANGES.md`. Everything headless already ran
in `01_FINDINGS.md`'s measurement block.

## Pre-flight

- Headless, once the changes land: `lua tests/run.lua`, `KA0S_KIT_CLIENT=forever lua tests/run.lua`,
  `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, `python3 -m pytest -q tools/seeds`,
  `lua tests/perf.lua` and `KA0S_KIT_CLIENT=forever lua tests/perf.lua`. All green.
- Clients: Retail `120105` and WoW Forever `16001`, with the same build of the addon on each.
- `/console scriptErrors 1` on both. Have BugSack or the default error frame visible.
- Characters: one on each client that can enter a dungeon (a key on Retail for SMOKE-1b), plus a second
  character or a stranger who can buff you (SMOKE-3).

## Per-change tests

### SMOKE-1 — C-01 / C-02: the dial's open and close cost, both shapes, both clients

- **Change covered:** C-01, the callout-ring scenario, and C-02, the Forever perf record.
- **Setup:** default profile. Retail: in a Mythic+ key (the dial opens on a ring of groups). Forever:
  in a dungeon (the dial opens on its one group's callout ring).
- **Steps:**
  1. `/qc perf` and start a capture, following `performance`'s two-arm protocol (clean arm first, then
     the suspended arm; no `/reload` between arms; windows opened on the combat *state*).
  2. In the clean arm, open and close the default dial 20 times with its key, out of combat, then 20
     times in combat on a dummy.
  3. Finish both arms and record the capture as a frozen bundle with `/dev-copilot:wow-perf-analysis`.
  4. Repeat on the other client.
- **Expected:** the dial's buckets (`dialRender` and the open and close notes) are present on both
  clients. The Forever bucket figures are of the same order as Retail's for the same number of opens,
  or the analysis explains the gap by ring shape. Read bucket figures, never the frame-time delta.
- **Pass / Fail:** pass when both bundles exist and their `ANALYSIS.md` states the per-shape figures;
  fail on a Lua error or a missing bucket.

### SMOKE-2 — C-03: the Thank button's macro is unchanged by the split

- **Change covered:** C-03, `AT.Macro` split into the emote and whisper helpers.
- **Setup:** open world, not grouped, auto-thank on. Turn the debug console on (`/qc debug on`), so the
  `Thank` trail shows the armed macro.
- **Steps:**
  1. Set **Thank button sends** to Emote. A stranger buffs you; click **Thank**.
  2. Set it to Whisper; repeat.
  3. Set it to Both; repeat.
  4. On Forever, repeat 1–3 with a "First Surname" caster.
- **Expected:** step 1 posts `/thank <Name>` (the client's emote line). Step 2 whispers *Thanks for the
  <buff>, <name>!* with no drop note. Step 3 does both from one click. The console's `arm ...: macro=[...]`
  lines read exactly as they did before the change, compared against a capture taken before it.
- **Pass / Fail:** pass when all three modes act on both clients and the armed macro text is
  byte-identical to the pre-change capture.

### SMOKE-3 — C-04: presses and buffs still log when logging is on, and still work when it is off

- **Change covered:** C-04, the guarded debug arguments.
- **Steps:**
  1. With `/qc debug off`, press a pad button and a dial wedge in a party, and click a Thank toast.
  2. `/qc debug on` and repeat.
- **Expected:** step 1 sends normally, and no new console lines appear. Step 2 shows the `Send` press
  line (`press <id> on <surface> -> PARTY`), the `Thank` click trail and the `Thank` caster line, as
  before the change.
- **Pass / Fail:** pass when sends behave the same in both states and the lines appear only with
  logging on.

### SMOKE-4 — C-05: ghost reset with masked art

- **Change covered:** C-05, the empty table dropped from `resetSub`.
- **Setup:** a dial whose look uses a shine with a mask (any Gloss look on the Slices tab).
- **Steps:** open and close the dial 10 times, then interrupt an open with a close 5 times.
- **Expected:** no Lua error, and no leftover masked art after the close. The ghost shows nothing once
  the animation ends.
- **Pass / Fail:** pass when nothing lingers and no error shows.

## Regression suite

- `/reload` on each client: no error, and the `[Init]` line on `/qc debug on` reads
  `QuickComms v1.0.0, schema v21`.
- Log in on a character with a fresh SavedVariables: defaults populate, and the first-run skin picker
  shows after about 2 s.
- Enter and leave combat with a pad and the dial visible. The pad stays put, a press in combat sends,
  and the Thank toast goes at the pull and comes back after it.
- `/qc disable`, then pull a mob: nothing prints and nothing shows. `/qc config` still opens the
  panel. `/qc enable`: the pads come back as configured.
- Switch profile from the Profiles page: the pads rebuild, and a pad closed with its X in the other
  profile stays shown here.
- Open the settings panel and toggle at least one row on each page (General, Groups, Comms Pad, Comms
  Dial, Auto-thank).

## Cross-addon (in-client half of the measured pass)

With every roster addon loaded in one session: type each addon's root (QuickComms: `/qc` and
`/quickcomms`) and confirm it reaches its own addon. Then open **Settings → AddOns** and confirm each
addon appears exactly once, and each multi-page addon's pages appear once each. With LootHistory or
TradeCraft loaded, open a Comms Pad's header and the debug console's diagnostics (`/qc diagnostics`).
Both are drawn by the newer `WidgetsHeader` / `DebugLogDiagnostics` minors those addons ship. Confirm no
error and the same marks.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| SMOKE-1 (C-01, C-02) | | | |
| SMOKE-2 (C-03) | | | |
| SMOKE-3 (C-04) | | | |
| SMOKE-4 (C-05) | | | |
| Regression | | | |
| Cross-addon | | | |
