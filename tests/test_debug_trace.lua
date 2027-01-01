-- tests/test_debug_trace.lua — what the debug log says and what it costs (debug-logging-§4, §8 to
-- §10): a session with logging off builds no text for a debug line, each way the core flows can end in
-- nothing names its reason, and a pass that changed nothing writes nothing. The rows are DC-1 to DC-13
-- of docs/debug-coverage/2026-12-31/.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local DUNGEON = { inInstance = true, instanceType = "party", difficultyID = 1, instanceID = 1, inGroup = true }

local function combat(m, on)
    m.__setCombat(false)
    m.__fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
    m.__setCombat(on)
end

-- An enabled addon in the open world, alone, with logging on and an empty console. `opts.off` leaves
-- logging off.
local function live(opts)
    opts = opts or {}
    local NS, _, m = T.enableAddon()
    local world = {}
    NS.Situation.ReadInputs = function() return world.now or {} end
    NS.Situation.RefreshNow("test")
    NS.State.debug = not opts.off
    NS.DebugLog:Clear()
    local function go(inputs) world.now = inputs; NS.Situation.RefreshNow("test") end
    return NS, m, go
end

-- The console's lines without their clock, those under `tag` alone when one is given; then an empty
-- console. Emptied by hand: Clear would let the "said once" lines be said again.
local function drain(NS, tag)
    local out = {}
    for _, line in ipairs(NS.DebugLog.buffer) do
        local t, msg = line:match("%[(.-)%] (.*)$")
        if t and (tag == nil or t == tag) then out[#out + 1] = tag and msg or ("[" .. t .. "] " .. msg) end
    end
    for i = #NS.DebugLog.buffer, 1, -1 do NS.DebugLog.buffer[i] = nil end
    return out
end

local function has(lines, want)
    for _, line in ipairs(lines) do
        if line == want then return true end
    end
    return false
end

local function assertLine(lines, want)
    assertTrue(has(lines, want), "missing: " .. want .. "\ngot:\n" .. table.concat(lines, "\n"))
end

-- ── DC-1: nothing is built with logging off ─────────────────────────────────────────────────────

-- The lines each `NS.Debug*(...)` call of a shipped file spans, and its text: { [line] = call text }.
local function debugCalls(rel)
    local fh = assert(io.open(T.root .. "/" .. rel, "rb"))
    local src = fh:read("*a"):gsub("\r", "")
    fh:close()
    src = src:gsub("%-%-[^\n]*", "")
    local spans, from = {}, 1
    while true do
        local a, open = src:find("NS%.Debug%a*%(", from)
        if not a then return spans end
        local z = select(2, src:find("^%b()", open))
        local _, first = src:sub(1, a):gsub("\n", "")
        local _, last = src:sub(1, z):gsub("\n", "")
        for line = first + 1, last + 1 do spans[line] = src:sub(open, z) end
        from = z + 1
    end
end

local function shippedCalls()
    local out = {}
    for _, rel in ipairs(T.loadAddon.tocFiles) do out[rel] = debugCalls(rel) end
    return out
end

test("debug trace: [DC-1] no debug call joins, formats or stringifies its own arguments", function()
    -- red under: tostring(reason) back in modules/Situation.lua's call
    local bad, seen = {}, 0
    for rel, calls in pairs(shippedCalls()) do
        for line, text in pairs(calls) do
            seen = seen + 1
            local bare = text:gsub('"[^"\n]*"', '""')
            if bare:find("tostring(", 1, true) or bare:find("format(", 1, true) or bare:find("concat(", 1, true)
                or bare:find("gsub(", 1, true) or bare:find("..", 1, true) and not bare:find("...", 1, true) then
                bad[#bad + 1] = rel .. ":" .. line
            end
        end
    end
    assertTrue(seen > 40, "the reader found the calls: " .. seen)
    assertEqual(table.concat(bad, " "), "")
end)

test("debug trace: [DC-1] a session with logging off builds no text at a debug call, and writes nothing", function()
    -- red under: logShows without its DebugEnabled() test (modules/Surfaces.lua)
    local NS, m, go = live{ off = true }
    local calls, built = shippedCalls(), {}
    local real = { format = string.format, concat = table.concat, gsub = string.gsub, tostring = tostring }
    local function wrap(name)
        return function(...)
            for level = 2, 4 do
                local i = debug.getinfo(level, "Sl")
                local rel = i and i.source:match("([%a_]+/[%w_]+%.lua)$")
                if rel and calls[rel] and calls[rel][i.currentline] then built[rel .. ":" .. i.currentline] = true end
            end
            return real[name](...)
        end
    end
    local function swap(to)
        rawset(string, "format", to.format)
        rawset(string, "gsub", to.gsub)
        rawset(table, "concat", to.concat)
    end
    local tostring0 = rawget(m, "tostring")
    swap({ format = wrap("format"), concat = wrap("concat"), gsub = wrap("gsub") })
    rawset(m, "tostring", wrap("tostring"))
    local ok, err = pcall(function()
        go(DUNGEON)
        for _, b in ipairs({ NS.SendEngine.ArmedButtons()[1], NS.SendEngine.ArmedButtons()[2] }) do m.__click(b) end
        combat(m, true)
        go({})
        combat(m, false)
        NS.Surfaces.ApplyAll("test")
        NS.Preview.SetTestMode(true)
        NS.Preview.SetTestMode(false)
        local gid = NS.Library.CreateGroup({ name = "Scratch" })
        NS.Preview.SetEditPreview(gid, true)
        NS.Preview.SetEditPreview(nil)
        NS.Library.CreateCalloutIn(gid, { name = "Line", text = "hello", channel = "party" })
        NS.Library.DeleteGroup(gid)
        m.players["Player-2-00000001"] = { name = "Caster", realm = "Realm" }
        local a = m.addAura({ casterGUID = "Player-2-00000001", spellId = 1459 })
        NS.AutoThank.OnAura("player", m.auraUpdate{ addedAuras = { a } })
        NS.addon.db:SetProfile("Alt")
        NS.addon:OnSlashCommand("disable")
        NS.addon:OnSlashCommand("enable")
    end)
    swap(real)
    rawset(m, "tostring", tostring0)
    assertTrue(ok, tostring(err))
    local list = {}
    for k in pairs(built) do list[#list + 1] = k end
    table.sort(list)
    assertEqual(table.concat(list, " "), "")
    assertEqual(#NS.DebugLog.buffer, 0, "nothing written")
end)

-- ── DC-2, DC-10: a buff that brings no toast ────────────────────────────────────────────────────

local nextCaster = 100

-- A new buff on the player from a fresh stranger, `over` changing the aura's fields: the caster's GUID.
local function buff(NS, m, over)
    over = over or {}
    local guid = over.casterGUID
    if guid == nil then
        nextCaster = nextCaster + 1
        guid = ("Player-2-%08d"):format(nextCaster)
        m.players[guid] = { name = "Caster" .. nextCaster, realm = "Realm" }
    end
    local a = { casterGUID = guid, spellId = 1459 }
    for k, v in pairs(over) do a[k] = v end
    NS.AutoThank.OnAura("player", m.auraUpdate{ addedAuras = { m.addAura(a) } })
    return guid
end

test("debug trace: [DC-2] each refusal of a stranger's buff names its reason, and an offer says so", function()
    -- red under: AT.Verdict's answer dropped in consider (modules/AutoThank.lua)
    local NS, m = live()
    m.issecretvalue = T.isSecret
    local function said(over, want)
        local guid = buff(NS, m, over)
        assertLine(drain(NS, "Thank"), (m.players[guid].name .. "-Realm, spell %s: " .. want):format(over.spellId or 1459))
        return guid
    end
    local again = said({}, "toast offered")
    m.__now = (m.__now or 0) + 4
    said({ casterGUID = again }, "no toast (thanked 4 s ago)")
    said({ duration = 10 }, "no toast (10 s, under the minimum)")
    said({ duration = T.secret(3600) }, "no toast (its duration could not be read)")
    NS.SchemaRuntime.Set("thank.mute", "strangers")
    said({}, "no toast (strangers are muted)")
    NS.SchemaRuntime.Set("thank.mute", "none")
    NS.SchemaRuntime.Set("thank.raidBuffsOnly", true)
    said({ spellId = 10060 }, "no toast (not a raid buff)")
    local friend = "Player-2-00000099"
    m.players[friend] = { name = "Friend", realm = "Realm" }
    m.groupGUIDs[friend] = true
    said({ casterGUID = friend }, "no toast (in your group)")
end)

test("debug trace: [DC-2] your own, a creature's and a harmful aura write nothing, nor does a group member's repeat", function()
    local NS, m = live()
    buff(NS, m, { casterGUID = "Creature-0-1" })
    buff(NS, m, { casterGUID = m.playerGUID })
    buff(NS, m, { isHelpful = false })
    assertEqual(table.concat(drain(NS), "\n"), "")
    local friend = "Player-2-00000099"
    m.players[friend] = { name = "Friend", realm = "Realm" }
    m.groupGUIDs[friend] = true
    -- red under: NS.Debug for the group's line too (a healer's buffs renew all day)
    for _ = 1, 100 do buff(NS, m, { casterGUID = friend }) end
    assertEqual(#drain(NS), 1)
end)

test("debug trace: [DC-2] listening turning on or off, a held read and its catch-up are each one line", function()
    local NS, m, go = live()
    m.issecretvalue = T.isSecret
    go(DUNGEON)
    assertLine(drain(NS, "Thank"), "listening: no (dungeon is not switched on)")
    go({})
    assertLine(drain(NS, "Thank"), "listening: yes")
    NS.SchemaRuntime.Set("thank.enabled", false)
    assertLine(drain(NS, "Thank"), "listening: no (auto-thank is off)")
    NS.SchemaRuntime.Set("thank.enabled", true)
    drain(NS)
    -- red under: State.thankDirty set with no AT hold
    for _ = 1, 3 do NS.AutoThank.OnAura("player", T.secret({})) end
    assertEqual(table.concat(drain(NS, "Thank"), "\n"), "buffs held: the update could not be read")
    NS.AutoThank.Diff()
    assertLine(drain(NS, "Thank"), "held buffs read: 0 new, 0 looked at")
end)

test("debug trace: [DC-2] logging off, a buff's verdict reads no name for the log", function()
    local NS, m = live{ off = true }
    local friend, reads = "Player-2-00000099", 0
    m.groupGUIDs[friend] = true
    local label = NS.Compat.PlayerLabel
    NS.Compat.PlayerLabel = function(...) reads = reads + 1; return label(...) end
    buff(NS, m, { casterGUID = friend })
    NS.Compat.PlayerLabel = label
    assertEqual(reads, 0)
    assertEqual(#NS.DebugLog.buffer, 0)
end)

local function report(NS)
    NS.DebugLog:Clear()
    NS.DebugLog:RunDiagnostics()
    return drain(NS)
end

test("debug trace: [DC-10] the report's thank section: listening, the bounds, what is held, what was turned down", function()
    -- red under: no thank section in modules/Diagnostics.lua
    local NS, m = live()
    m.issecretvalue = T.isSecret
    buff(NS, m, { duration = 10 })
    buff(NS, m, { duration = 10 })
    local D = NS.C.PROFILE.thank
    local bounds = (" minimum=%s interval=%s "):format(D.minDuration, D.interval)
    local lines = report(NS)
    assertLine(lines, "[Thank] listening=yes" .. bounds .. "buffsKnown=2 held=no waiting=0")
    assertLine(lines, "[Thank] turned down: short 2")
    NS.SchemaRuntime.Set("thank.enabled", false)
    assertLine(report(NS), "[Thank] listening=no (auto-thank is off)" .. bounds .. "buffsKnown=2 held=no waiting=0")
    NS.SchemaRuntime.Set("thank.enabled", true)
    combat(m, true)
    NS.AutoThank.OnAura("player", T.secret({}))
    assertTrue(table.concat(report(NS), "\n"):find("held=until combat ends", 1, true) ~= nil, "in combat")
    combat(m, false)
    NS.addon:OnSlashCommand("disable")
    assertTrue(table.concat(report(NS), "\n"):find("listening=no (the addon is off)", 1, true) ~= nil, "stood down")
end)

-- ── DC-3, DC-5: a press that sends nothing, and a held change that fails ────────────────────────

-- A send button of the named callout, armed or not, with its slot's meta: `over` changes the callout.
local function pressed(NS, m, fields)
    local gid = NS.Library.CreateGroup({ name = "Scratch" })
    local cid = NS.Library.CreateCalloutIn(gid, fields)
    local slot = NS.Surfaces.Slot(cid, NS.Library.Callout(cid), NS.Situation.Current(), NS.Surfaces.Deps(NS.Situation.Current()))
    slot.surfaceId = "p1"
    local b = NS.SendEngine.NewButton("QuickCommsTraceButton" .. cid, m.UIParent)
    b.qcOnPress = function() end
    NS.Pad.ArmSlot(b, slot)
    drain(NS)
    m.__click(b)
    return cid, drain(NS, "Send")
end

test("debug trace: [DC-3] a press line names the chat it goes to, or why nothing is sent", function()
    -- red under: debugPress's own line, which read "-> PARTY" or "-> " and no more
    local NS, m, go = live()
    local cid, lines = pressed(NS, m, { name = "Line", text = "hello", channel = "smartGroup" })
    assertLine(lines, "press " .. cid .. " on p1: nothing to send (solo)")
    m.__targetExists = false
    cid, lines = pressed(NS, m, { name = "Mark", text = "", channel = "party", marker = 8 })
    assertTrue(lines[1]:find("press " .. cid .. " on p1 -> marker: no target", 1, true) ~= nil, lines[1])
    go(DUNGEON)
    cid, lines = pressed(NS, m, { name = "Line", text = "hello", channel = "party" })
    assertLine(lines, "press " .. cid .. " on p1 -> PARTY")
end)

test("debug trace: [DC-3] a locked chat line, a preview and a locked Thank button say so", function()
    local NS, m, go = live()
    go(DUNGEON)
    local lock0 = NS.Channels.LockState
    NS.Channels.LockState = function() return "lockdown" end
    local cid, lines = pressed(NS, m, { name = "Line", text = "hello", channel = "party" })
    assertLine(lines, "press " .. cid .. " on p1 -> PARTY: locked (lockdown)")
    local b = NS.SendEngine.NewThankButton("QuickCommsTraceThank", m.UIParent)
    b.qcArmed, b.qcMeta = true, { kind = "thank", name = "Thank", calloutId = "key", surfaceId = "thank",
        actions = { { kind = "emote", chatType = "EMOTE" } } }
    drain(NS)
    m.__click(b)
    -- red under: pressThank with no line of its own
    assertLine(drain(NS, "Thank"), "key: locked (lockdown)")
    NS.Channels.LockState = lock0
    NS.Preview.SetTestMode(true)
    drain(NS)
    m.__click(NS.Pad.Instance("p1").buttons.active[1])
    assertTrue((drain(NS, "Send")[1] or ""):find(": previewed, nothing sent", 1, true) ~= nil)
end)

test("debug trace: [DC-5] a held change that fails is said once per error, and the drain counts it", function()
    -- red under: SE.Drain printing the error in chat alone
    local NS, m = live()
    local function round()
        combat(m, true)
        NS.SendEngine.Queue("trace.bad", function() error("broken", 0) end)
        NS.SendEngine.Queue("trace.good", function() end)
        combat(m, false)
        return drain(NS, "Queue")
    end
    local first = round()
    assertLine(first, "trace.bad failed: broken")
    assertTrue(table.concat(first, "\n"):find("1 failed (", 1, true) ~= nil, table.concat(first, "\n"))
    assertTrue(not has(round(), "trace.bad failed: broken"), "the same error once")
end)

-- ── DC-4, DC-8, DC-9: a pad that is not on screen ───────────────────────────────────────────────

test("debug trace: [DC-4] a pad says why it is hidden, once per change, and the report repeats it", function()
    -- red under: finishApply with no line for its driver
    local NS = live()
    local S = NS.SchemaRuntime
    S.Set("pad.look.visibility", "never", "p1")
    NS.Surfaces.ApplyAll("test")
    assertLine(drain(NS, "Pad"), "p1 hidden: its visibility is Never")
    NS.Surfaces.ApplyAll("test")
    assertTrue(not has(drain(NS, "Pad"), "p1 hidden: its visibility is Never"), "nothing changed")
    assertTrue(table.concat(report(NS), "\n"):find("visibility=hidden: its visibility is Never", 1, true) ~= nil, "report")
    S.Set("pad.look.visibility", "inCombat", "p1")
    NS.Surfaces.ApplyAll("test")
    assertLine(drain(NS, "Pad"), "p1 shown only in combat")
    S.Set("pad.look.visibility", "always", "p1")
    NS.SlashVerbs.ClosePad("p1")
    NS.Surfaces.ApplyAll("test")
    assertLine(drain(NS, "Pad"), "p1 hidden: closed with its X")
    NS.SlashVerbs.ShowPads()
    NS.Surfaces.ApplyAll("test")
    assertLine(drain(NS, "Pad"), "p1 shown")
    S.Set("pad.enabled", false, "p1")
    NS.Surfaces.ApplyAll("test")
    assertLine(drain(NS, "Pad"), "p1 hidden: turned off or deleted")
end)

test("debug trace: [DC-8] test mode, a preview and a fold refused in combat each write a line", function()
    local NS, m = live()
    combat(m, true)
    drain(NS)
    NS.Preview.SetTestMode(true)
    NS.Preview.SetPreviewAs("world")
    NS.Pad.ToggleCollapsed("p1")
    combat(m, false)
    local lines = drain(NS, "Pad")
    -- red under: the chat print alone
    assertLine(lines, "test mode refused: in combat")
    assertLine(lines, "preview world refused: in combat")
    assertLine(lines, "p1 fold refused: in combat")
end)

test("debug trace: [DC-9] the report counts each surface's buttons that cannot send, by reason", function()
    local NS, _, go = live()
    local gid = NS.Library.CreateGroup({ name = "Scratch" })
    NS.Library.CreateCalloutIn(gid, { name = "Line", text = "hello", channel = "smartGroup" })
    NS.Library.AddGroupToSurface("pad", "p1", gid)
    NS.Surfaces.ApplyAll("test")
    -- red under: no cannotSend in the report's send section
    local text = table.concat(report(NS), "\n")
    assertTrue(text:find("%[Send%] p1 cannot send: [%w ,]*solo %d+") ~= nil, "p1's line")
    NS.Library.RemoveGroupFromSurface("pad", "p1", gid)
    go(DUNGEON)
    NS.Surfaces.ApplyAll("test")
    assertTrue(not table.concat(report(NS), "\n"):find("p1 cannot send", 1, true), "no line when every button can")
end)

-- ── DC-6, DC-7, DC-11, DC-12 ────────────────────────────────────────────────────────────────────

test("debug trace: [DC-6] deleting a profile writes a line", function()
    local NS = live()
    -- red under: the callback without its line (the mock's AceDB fires none, so the handler is called)
    NS.addon:OnProfileDeleted(nil, nil, "Alt")
    assertLine(drain(NS, "Profile"), "deleted 'Alt'")
end)

test("debug trace: [DC-7] a library act says what it did, once; a setting's write is [Set]'s alone", function()
    -- red under: announce's "callout c1" line, which never said created, moved or deleted
    local NS = live()
    local Lib = NS.Library
    local gid = Lib.CreateGroup({ name = "Scratch" })
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "created group " .. gid .. " (0 callouts)")
    local cid = Lib.CreateCalloutIn(gid, { name = "Line", text = "hello", channel = "party" })
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "created callout " .. cid .. " in " .. gid)
    local two = Lib.AddToGroup(gid, cid)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), ("copied callout %s to %s in %s"):format(cid, two, gid))
    Lib.MoveInGroup(gid, 1, 2)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "moved callout " .. cid .. " to place 2 in " .. gid)
    local dup = Lib.DuplicateGroup(gid)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), ("copied group %s to %s"):format(gid, dup))
    Lib.OfferGroup(dup)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "put group " .. dup .. " first on 2 surface(s)")
    Lib.MoveGroupOnSurface("pad", "p1", 1, 2)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "moved group " .. dup .. " to place 2 on p1")
    Lib.RemoveGroupFromSurface("pad", "p1", dup)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "took group " .. dup .. " off p1")
    Lib.RemoveFromGroup(gid, 1)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "deleted callout " .. two .. " from " .. gid)
    Lib.DeleteGroup(gid)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "deleted group " .. gid .. " (1 callouts)")
    local pid = Lib.CreateSurface("pad", "Second")
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "created pad " .. pid)
    Lib.DeleteSurface("pad", pid)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "deleted pad " .. pid)
    NS.Variants.Set(Lib.CreateCalloutIn(dup, { name = "Line", text = "hello", channel = "party" }), { "hi" })
    assertTrue(table.concat(drain(NS, "Library"), "\n"):find("wrote 1 more wording(s) of ", 1, true) ~= nil)
    NS.SchemaRuntime.Set("group.name", "Renamed", dup)
    assertEqual(table.concat(drain(NS, "Library"), "\n"), "", "[Set] has it")
end)

test("debug trace: [DC-11] a control's repaint that fails is said, once per error", function()
    -- red under: Ed.RunLive's bare pcall
    local NS = live()
    local Ed = NS.addon.Settings.Editors
    local ctx = { qcLive = { function() error("broken", 0) end } }
    Ed.RunLive(ctx)
    Ed.RunLive(ctx)
    assertEqual(table.concat(drain(NS, "Cfg"), "\n"), "live line failed: broken")
end)

test("debug trace: [DC-12] a rebuild that drew nothing says so once, and what a surface shows on change", function()
    -- red under: NS.Debug for the shows lines and the count line (modules/Surfaces.lua)
    local NS, _, go = live()
    NS.Surfaces.ApplyAll("test")
    drain(NS)
    for _ = 1, 20 do NS.Surfaces.ApplyAll("test") end
    for _, line in ipairs(drain(NS)) do
        assertTrue(not line:find(" shows g%d"), "unchanged, and said again: " .. line)
    end
    go(DUNGEON)
    NS.Surfaces.ApplyAll("test")
    assertTrue(table.concat(drain(NS, "Pad"), "\n"):find("p1 shows ", 1, true) ~= nil, "a change is said")
end)
