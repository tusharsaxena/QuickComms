# Ka0s Quick Comms: debug coverage, coverage and counts (2027-01-01, third check)

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`, `[Migrate]`, `[Library]` | identity, library | |
| F2 situation | `[Situation]` | situation | |
| F3 what fits, what can send | `[Pad]`, `[Dial]` | library, send | |
| F4 pads and dials | `[Pad]`, `[Dial]`, `[Pads]` | surfaces, dials | |
| F5 held work | `[Queue]`, `[Pad]` | send | |
| F6 a press | `[Send]`, `[Guard]`, `[Echo]` | send | |
| F7 a dial | `[Dial]` | dials, bindings | |
| F8 restrictions | `[RES]` | restrictions | |
| F9 auto-thank | `[Thank]` | thank | |
| F10 the library | `[Library]`, `[Set]` | library | |
| F11 settings and profiles | `[Set]`, `[Profile]` | settings, identity | |
| F12 off and on | `[Lifecycle]`, `[Queue]` | identity | |
| F13 test mode and previews | `[Pad]` | surfaces | |
| F14 settings pages | `[TIMING]`, `[Cfg]` | timing | |

## Bug reports tried

The seven of the second check, which are the likeliest reports and not real ones. The auto-thank one was read again in the code;
the others are carried over.

| Report | From the log and the report |
|---|---|
| "I pressed a callout and nothing happened" | Yes. The press line names the lock, the missing target or the reason nothing could be sent. |
| "The wrong callouts show here" | Yes. `[Situation]` gives the place and the event, and the `shows` line gives the groups. |
| "My pad disappeared" | Yes. The pad's line and the report both say what hides it. |
| "A stranger buffed me and no toast came" | Yes. Each new buff gets a verdict, the listening line says where it is off, and the report counts the refusals. |
| "The dial does not open" | Yes. The key is in the report, and each open writes a line. |
| "I clicked a previewed callout and it did not flash" | Yes, in outline. `press c564 on p1: previewed, nothing sent` names no target, so it would send nothing; one that would send reads `press c566 on p1 -> SAY: previewed, nothing sent`. The reason itself is in chat only (`docs/debug-coverage/2027-01-01-2/03_FIX_LIST.md`). |
| "My group is gone" | Yes. The line says it was deleted, and with how many callouts. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game.

| | Retail | WoW Forever | On 2026-12-31 |
|---|---|---|---|
| A normal session (steps 1 to 3) | 189 | 189 | 195 |
| Steady state (step 4) | 502 | 502 | 900 |
| The report, lines of 1200 | 152 | 152 | 148 |
| The report while disabled | 74 | 74 | 72 |
| Lines written with logging off | 0 | 0 | 0 |
| Texts built at the addon's debug calls with logging off | 0 | 0 | 951 |

| Step | Retail | WoW Forever |
|---|---|---|
| 1a debug on | 4 | 4 |
| 1b the world entered: the first build | 11 | 11 |
| 2a a dungeon entered in a group | 7 | 7 |
| 2b a callout pressed, and its echo | 2 | 2 |
| 2c a callout pressed, no echo: dropped | 2 | 2 |
| 2d two presses at once: the second guarded | 5 | 5 |
| 2e a callout pressed again while it cools down | 4 | 4 |
| 2f a ping with no target | 2 | 2 |
| 2k the keystone starts | 5 | 5 |
| 2l the dial opened | 2 | 2 |
| 2m the dial closed | 1 | 1 |
| 2n combat starts | 2 | 2 |
| 2o the dial opened and closed in combat | 3 | 3 |
| 2p a callout pressed in combat | 2 | 2 |
| 2q the situation changes in combat | 4 | 4 |
| 2r combat ends | 5 | 5 |
| 2s back in the world, alone | 7 | 7 |
| 2g a callout made | 4 | 4 |
| 2h a button with nothing to send here pressed (armed: false) | 1 | 1 |
| 2i a callout whose channel is locked pressed (armed: true) | 1 | 1 |
| 2j a group deleted | 4 | 4 |
| 2t a stranger's buff: the toast | 2 | 2 |
| 2u Thank pressed | 3 | 3 |
| 2v a buff too short to thank | 1 | 1 |
| 2w a buff from no player | 0 | 0 |
| 2x a group member's buff | 1 | 1 |
| 2y the same caster again, inside the interval | 1 | 1 |
| 2z a buff whose values are secret | 1 | 1 |
| 2za a buff in combat | 1 | 1 |
| 2zb combat ends: it is caught up | 4 | 4 |
| 2zc auto-thank switched off | 2 | 2 |
| 2zd a buff with auto-thank off | 0 | 0 |
| 3a page General | 1 | 1 |
| 3a page Pad | 1 | 1 |
| 3a page Dial | 1 | 1 |
| 3a page Groups | 11 | 11 |
| 3a page Auto-thank | 1 | 1 |
| 3b the callout editor opened | 1 | 1 |
| 3c Save with nothing filled in: refused | 0 | 0 |
| 3d the editor closed | 0 | 0 |
| 3e test mode on | 9 | 9 |
| 3f test mode off | 8 | 8 |
| 3g a situation previewed | 9 | 9 |
| 3h the preview off | 7 | 7 |
| 3i a setting changed | 4 | 4 |
| 3j the pads hidden | 5 | 5 |
| 3k the pads shown | 5 | 5 |
| 3l a pad closed with its X | 4 | 4 |
| 3m /qc show | 4 | 4 |
| 3n the skin picker | 1 | 1 |
| 3o test mode in combat: refused | 1 | 1 |
| 3p a pad folded in combat: refused | 1 | 1 |
| 3q a preview in combat: refused | 1 | 1 |
| 3r a held update that raises | 3 | 3 |
| 3s a profile switched to | 7 | 7 |
| 3t stand-down | 3 | 3 |
| 3u /qc toggle while disabled | 1 | 1 |
| 3v stand-up | 6 | 6 |
| 4a 100 roster updates, nothing changed | 0 | 0 |
| 4b 100 writes to a callout no surface shows | 101 | 101 |
| 4c 100 pulls | 300 | 300 |
| 4d 100 chat lines with nothing awaited | 0 | 0 |
| 4e 100 aura updates, no new buff | 0 | 0 |
| 4f 100 short buffs from strangers | 100 | 100 |
| 4g 100 aura updates in combat | 1 | 1 |
| 4h five idle minutes | 0 | 0 |
| 5a a previewed callout that would send nothing clicked | 1 | 1 |
| 5b the same on a dial | 1 | 1 |
| 5c a previewed callout that would send clicked | 1 | 1 |
| 5d a previewed callout clicked twice, cooling down the second time | 2 | 2 |
| 5e a test button clicked | 1 | 1 |

The session was played again on both clients for this check. Every count, step by step, is the same as in the second check. Steps 5a
to 5e are outside both totals.

Notes:

- The report's 152 lines are measured without step 5. With its three sample callouts left in the library the same report has 159.
- The steady state's 502 lines are real changes. 300 are combat starting and ending a hundred times, three lines a fight. 100 are a
  verdict for each of a hundred strangers' buffs, and 100 are the library's timing line, one for each of a hundred stored changes.
- Step 2f still logs `sent` after a ping with no target, because the game confirms no ping. The press line before it says `no target`.
- Step 2k plays a keystone on both clients. WoW Forever has none in the game; there the row only shows that the code path is shared.
- The fakes know few emotes, so the measured report counts 19 `unknownEmote` callouts. That is the fakes, not the seed lists.
- The Thank button's two `click` lines a press were asked for by the owner on 2026-11-11, so they are not called noise.
- `tests/test_debug_trace.lua` now holds the last row of the table: it reads every debug call and plays a session with logging off.

## Steps for the game

For the owner, if a count from the game is wanted, on either client:

1. `/qc debug on`, then enter a dungeon with a group. Press two callouts, one of them twice quickly, and open and close the dial.
2. Pull once, and press a callout in the fight.
3. Leave, stand in a city for five minutes, and let someone buff you.
4. `/qc diagnostics`, then **Copy**. The line counter gives the total.

## The measuring script

The script of the second check, unchanged. From the addon's root: `[KA0S_KIT_CLIENT=forever] ka0s-bounded lua measure.lua on|off [verbose]`.

```lua
-- measure.lua: one normal session of Quick Comms with debug logging on, then off (fakes throughout).
-- From the addon's root: [KA0S_KIT_CLIENT=forever] ka0s-bounded lua <this file> on|off [verbose]
local MODE, VERBOSE = arg[1] or "on", arg[2] == "verbose"
local out = print
arg = {}
local f = assert(io.open("tests/run.lua")); local src = f:read("*a"); f:close()
src = src:gsub("^#[^\n]*", ""):gsub("Kit%.run%s*[{(].*$", "")   -- the runner's set-up without its last call
assert(loadstring(src, "@tests/run.lua"))()
local T = _G.QUICKCOMMS_TEST
local WORLD = {}
local DUNGEON = { inInstance = true, instanceType = "party", difficultyID = 1, instanceID = 1, inGroup = true }
local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true, keyLevel = 12, inGroup = true }
local NS, _, m = T.enableAddon({ stepped = true })
m.issecretvalue = T.isSecret
m.EMOTE98_TOKEN, m.EMOTE98_CMD1 = "THANK", "/thank"
NS.Emotes.Reset()
local D, inputs = NS.DebugLog, WORLD
NS.Situation.ReadInputs = function() return inputs end
m.__now = 1000

-- text built by the addon's own files, by line
local real = { format = string.format, concat = table.concat, tostring = tostring, gsub = string.gsub }
local built
local function wrap(name)
    return function(...)
        if built then
            for level = 2, 3 do
                local i = debug.getinfo(level, "Sl")
                local s = i and i.source or ""
                if (s:find("core/", 1, true) or s:find("modules/", 1, true) or s:find("settings/", 1, true)
                    or s:find("DebugLogTiming", 1, true) or s:find("Stepper", 1, true)) and not s:find("tests/", 1, true) then
                    local k = real.gsub(s, "^@", "") .. ":" .. i.currentline
                    built[k] = (built[k] or 0) + 1
                    break
                end
            end
        end
        return real[name](...)
    end
end
string.format, table.concat, string.gsub = wrap("format"), wrap("concat"), wrap("gsub")
_G.tostring = wrap("tostring"); rawset(m, "tostring", _G.tostring)

local seq, last, steps, lines, chatAt = 0, 0, {}, {}, #m.prints
local add = D.Add                              -- counted at the sink, so a folded repeat cannot hide a line
function D.Add(self, tag, msg, ...)
    -- The fakes fire a ring's OnShow under a hidden dial; the client does not. Those lines are left out.
    local ring = tag == "Dial" and real.tostring(msg):match("^d%d+ shows (.+)$")
    if ring and not ring:match("^g%d") and ring ~= "nothing" and not NS.Dial.IsOpen("d2") then return end
    seq = seq + 1; lines[seq] = "[" .. real.tostring(tag) .. "] " .. real.tostring(msg)
    return add(self, tag, msg, ...)
end
-- the fakes' timer queue ignores delays, so each timer is given its due time here
local fireAll = m.__fireTimers
local function tick(dt)
    for _, t in ipairs(m.__timers) do t.qcDue = t.qcDue or (m.__now + (t.delay or 0)) end
    m.__now = m.__now + dt
    local due, later = {}, {}
    for _, t in ipairs(m.__timers) do
        if t.qcDue <= m.__now + 1e-6 then due[#due + 1] = t else later[#later + 1] = t end
    end
    for i = #m.__timers, 1, -1 do m.__timers[i] = nil end
    for i, t in ipairs(due) do m.__timers[i] = t end
    fireAll()
    for _, t in ipairs(later) do m.__timers[#m.__timers + 1] = t end
end
local function wait(s) for _ = 1, math.ceil((s or 1) / 0.05 - 1e-6) do tick(0.05) end end
local function settle() for _ = 1, 60 do if not NS.Surfaces.Pending() then return end; tick(0.02) end end
local function step(name)
    settle()
    local chat = {}
    for i = chatAt + 1, #m.prints do chat[#chat + 1] = m.prints[i] end
    chatAt = #m.prints
    steps[#steps + 1] = { name = name, n = seq - last, from = last + 1, to = seq, chat = chat }; last = seq
end
local function skip() settle(); last, chatAt = seq, #m.prints end
local function slash(s) NS.addon:OnSlashCommand(s) end
local function set(p, v, id) return NS.SchemaRuntime.Set(p, v, id) end
local function go(i, event) inputs = i; m.__fire(event or "ZONE_CHANGED_NEW_AREA"); wait(0.2) end
local function combat(on)
    m.__setCombat(false)
    m.__fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
    m.__setCombat(on); settle()
end
local function try(name, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then out("  !! " .. name .. ": " .. real.tostring(err):sub(1, 300)) end
end
local function echo(event) m.__fire(event or "CHAT_MSG_PARTY", "x", "Testchar-Testrealm", "", "", "", "", 0, 0, "", 0, 1, m.playerGUID) end
local function button(origin) return NS.Pad.ButtonsFor("p1", T.seeded(NS, origin))[1] end
local function press(b) assert(b, "no button"); m.__click(b); wait(0.05) end
local n = 0
local function buff(over, player)
    n = n + 1
    local guid = real.format("Player-2-%08d", n)
    m.players[guid] = player or { name = "Sample" .. n, realm = "Samplerealm" }
    local a = { casterGUID = guid, spellId = 1459 }
    for k, v in pairs(over or {}) do a[k] = v end
    a = m.addAura(a)
    NS.AutoThank.OnAura("player", m.auraUpdate{ addedAuras = { a } })
    return guid, a
end
local first = {}    -- a callout of the dungeon set that sends a party line
local function findLine()
    for _, b in ipairs(NS.SendEngine.ArmedButtons()) do
        local meta = b.qcMeta
        if meta and meta.surfaceId == "p1" and meta.actions and #meta.actions == 1 and meta.actions[1].chatType == "PARTY" then
            first[#first + 1] = b
        end
    end
end

D:Clear(); seq, last = 0, 0
if MODE == "on" then slash("debug on") else built = {} end
step("1a debug on")
m.__fire("PLAYER_ENTERING_WORLD"); wait(0.2); step("1b the world entered: the first build")
go(DUNGEON); step("2a a dungeon entered in a group")
findLine(); local b1, b2 = first[1], first[2]
press(b1); wait(0.5); echo(); step("2b a callout pressed, and its echo")
wait(5); press(b2); wait(3); step("2c a callout pressed, no echo: dropped")
wait(5); press(b1); press(b2); echo(); echo(); wait(3); step("2d two presses at once: the second guarded")
set("behavior.calloutCooldown", 10); settle(); wait(5); skip(); findLine(); b1 = first[#first]
press(b1); echo(); wait(3); press(b1); wait(3); step("2e a callout pressed again while it cools down"); set("behavior.calloutCooldown", 0); settle(); skip()
do  -- an armed ping with no target
    local ping
    for _, b in ipairs(NS.Pad.Instance("p1").buttons.active) do
        local meta = b.qcMeta
        if b.qcArmed and meta and meta.actions and meta.actions[1] and meta.actions[1].kind == "ping" then ping = ping or b end
    end
    m.__unitExists = m.__unitExists or {}; m.__unitExists.target = false; press(ping); wait(3)
    step("2f a ping with no target")
end
go(MPLUS, "CHALLENGE_MODE_START"); step("2k the keystone starts")
m.SetBinding("G", "CLICK QuickCommsDial1:Toggle"); skip()
m.__pressKey("G"); step("2l the dial opened"); m.__pressKey("G"); step("2m the dial closed")
combat(true); step("2n combat starts"); m.__pressKey("G"); m.__pressKey("G"); step("2o the dial opened and closed in combat")
wait(20); press(first[1]); echo(); step("2p a callout pressed in combat")
go(DUNGEON); step("2q the situation changes in combat"); combat(false); step("2r combat ends")
go(WORLD, "GROUP_ROSTER_UPDATE"); step("2s back in the world, alone")
do
    local world = NS.Surfaces.Plans().p1.order[1]
    local party = NS.Library.CreateCalloutIn(world, { name = "Party line", text = "hello", channel = "party" })
    step("2g a callout made")
    local solo = NS.Library.CreateCalloutIn(world, { name = "Group line", text = "hello", channel = "smartGroup" }); skip()
    local b = NS.Pad.ButtonsFor("p1", solo)[1]
    press(b); wait(3); step("2h a button with nothing to send here pressed (armed: " .. real.tostring(b.qcArmed) .. ")")
    b = NS.Pad.ButtonsFor("p1", party)[1]
    press(b); wait(3); step("2i a callout whose channel is locked pressed (armed: " .. real.tostring(b.qcArmed) .. ")")
    local g = NS.Library.CreateGroup({ name = "Scratch" }); settle(); skip()
    NS.Library.DeleteGroup(g); step("2j a group deleted")
end
local _, a1 = buff(); step("2t a stranger's buff: the toast")
do local key = NS.AutoThankToast.toast; local fr
   for _, b in ipairs(NS.SendEngine.ArmedButtons()) do if b.qcMeta and b.qcMeta.kind == "thank" then fr = b end end
   if fr then press(fr) else out("  !! no thank button") end; wait(3) end
step("2u Thank pressed")
buff({ duration = 10 }); wait(2); step("2v a buff too short to thank")
buff({ casterGUID = "Creature-0-1" }); wait(2); step("2w a buff from no player")
do local g = "Player-2-00000099"; m.players[g] = { name = "Friend", realm = "Samplerealm" }; m.groupGUIDs[g] = true; buff({ casterGUID = g }); wait(2) end; step("2x a group member's buff")
buff({ spellId = 1459, casterGUID = "Player-2-00000001" }); wait(2); step("2y the same caster again, inside the interval")
buff({ name = T.secret("Hidden"), duration = T.secret(3600) }); wait(2); step("2z a buff whose values are secret")
combat(true); skip(); buff(); step("2za a buff in combat"); combat(false); wait(2); step("2zb combat ends: it is caught up")
set("thank.enabled", false); step("2zc auto-thank switched off"); buff(); step("2zd a buff with auto-thank off"); set("thank.enabled", true); skip()

local P = dofile("tests/page_helpers.lua")(NS, m)
for _, page in ipairs({ "General", "Pad", "Dial", "Groups", "Auto-thank" }) do
    try(page, function() P.show(page); if P.flush then P.flush() end end)
    step("3a page " .. page)
    try("hide", function() P.ctx(page == "Auto-thank" and "autothank" or page == "Groups" and "groups" or page == "Pad" and "pads" or page == "Dial" and "dials" or "general").panel:Hide() end)
    try("end", NS.Preview.EndPreview); skip()
end
try("popup", function() NS.addon.Settings.CalloutPopup.Open(T.seeded(NS, "bi.mplus"), nil) end); step("3b the callout editor opened")
try("popup", function() NS.addon.Settings.CalloutPopup.Save() end); step("3c Save with nothing filled in: refused")
try("popup", function() NS.addon.Settings.CalloutPopup.Cancel() end); step("3d the editor closed")
slash("test"); wait(1); step("3e test mode on"); slash("test"); wait(1); step("3f test mode off")
slash("preview arena"); wait(1); step("3g a situation previewed"); slash("preview off"); wait(1); step("3h the preview off")
set("alpha", 0.8); step("3i a setting changed")
slash("toggle"); step("3j the pads hidden"); slash("toggle"); step("3k the pads shown")
try("close", function() NS.SlashVerbs.ClosePad("p1") end); step("3l a pad closed with its X"); slash("show"); step("3m /qc show")
try("skin", function() slash("skin"); wait(1) end); step("3n the skin picker"); try("skin", NS.HideSkinPicker); skip()
combat(true); skip(); slash("test"); step("3o test mode in combat: refused"); try("fold", function() NS.Pad.ToggleCollapsed("p1") end); step("3p a pad folded in combat: refused")
slash("preview arena"); step("3q a preview in combat: refused"); combat(false); skip()
NS.SendEngine.Queue("surfaces", function() error("a deferred update that raises") end); NS.SendEngine.Drain("probe"); step("3r a held update that raises")
NS.addon.db:SetProfile("Alt"); wait(1); step("3s a profile switched to"); try("end", NS.Preview.EndPreview); NS.addon.db:SetProfile("Default"); wait(1); skip()
slash("disable"); step("3t stand-down"); slash("toggle"); step("3u /qc toggle while disabled"); slash("enable"); wait(1); step("3v stand-up")
local normal = 0; for _, s in ipairs(steps) do normal = normal + s.n end

go(DUNGEON); wait(30); skip()
for _ = 1, 100 do m.__fire("GROUP_ROSTER_UPDATE"); wait(0.2) end; step("4a 100 roster updates, nothing changed")
for _ = 1, 100 do NS.Library.Touch("callout", T.seeded(NS, "bi.arena") or NS.Library.MemberIds("callout")[1], "text"); settle() end; step("4b 100 writes to a callout no surface shows")
for _ = 1, 100 do combat(true); combat(false) end; step("4c 100 pulls")
for _ = 1, 100 do echo("CHAT_MSG_SAY") end; step("4d 100 chat lines with nothing awaited")
go(WORLD); skip(); for _ = 1, 100 do NS.AutoThank.OnAura("player", m.auraUpdate{ updatedAuraInstanceIDs = { 1 } }) end; step("4e 100 aura updates, no new buff")
for _ = 1, 100 do buff({ duration = 10 }) end; step("4f 100 short buffs from strangers")
combat(true); skip(); for _ = 1, 100 do NS.AutoThank.OnAura("player", m.secretAuraUpdate{}) end; step("4g 100 aura updates in combat"); combat(false); skip()
wait(300); step("4h five idle minutes")

-- 5: clicks on what a preview shows (added 2027-01-01), outside both totals
local function sample(channel, seconds)
    local cid = NS.Library.CreateCallout({ name = "Clicked", text = "Incoming", channel = channel })
    if seconds then set("callout.cooldown", seconds, cid) end
    local gid = NS.Library.CreateGroup({ name = "Clicks", callouts = { cid } })
    NS.Library.AddGroupToSurface("pad", "p1", gid, 1); NS.Library.AddGroupToSurface("dial", "d2", gid, 1)
    return cid
end
local silent, sends, cools = sample("smartGroup"), sample("say"), sample("say", 30)
slash("preview world"); wait(1); skip()
local function pad(id) return NS.Pad.ButtonsFor("p1", id)[1] end
press(pad(silent)); step("5a a previewed callout that would send nothing clicked")
press(NS.Dial.WedgesFor("d2", silent)[1]); step("5b the same on a dial")
press(pad(sends)); step("5c a previewed callout that would send clicked")
press(pad(cools)); press(pad(cools)); step("5d a previewed callout clicked twice, cooling down the second time")
slash("preview off"); wait(1); slash("test"); wait(1); skip()
press(pad("test.1.1")); step("5e a test button clicked"); slash("test"); wait(1); skip()

local eager = built; built = nil
out("== client " .. (NS.Compat.ClientKey()) .. ", logging " .. MODE)
local steady = 0
for _, s in ipairs(steps) do
    if s.name:sub(1, 1) == "4" then steady = steady + s.n end
    if MODE == "on" then
        out(real.format("%5d  %s", s.n, s.name))
        if VERBOSE then
            for i = s.from, math.min(s.to, s.from + 24) do out("         " .. lines[i]) end
            for i = 1, math.min(#s.chat, 3) do out("         chat: " .. s.chat[i]) end
        end
    end
end
out("normal session " .. normal .. ", steady state " .. steady .. ", buffer " .. #D.buffer)
if MODE == "on" then
    for _, down in ipairs({ false, true }) do
        if down then slash("disable") end
        local r = D:BuildDiagnostics()
        out("report" .. (down and " stood down" or "") .. ": " .. #r.lines .. " lines of "
            .. real.tostring(m.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))
        local by, order = {}, {}
        for _, l in ipairs(r.lines) do local t = real.tostring(l[1]); if not by[t] then by[t] = 0; order[#order + 1] = t end; by[t] = by[t] + 1 end
        for _, t in ipairs(order) do out("    " .. t .. " " .. by[t]) end
        if VERBOSE and not down then for _, l in ipairs(r.lines) do out("    " .. real.tostring(l[2])) end end
    end
else
    local keys = {}
    for k in pairs(eager) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do out(real.format("%6d  %s", eager[k], k)) end
end
```
