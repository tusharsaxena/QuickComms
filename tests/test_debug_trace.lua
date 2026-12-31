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

-- The console's lines without their clock, those under `tag` alone when one is given; then an empty console.
local function drain(NS, tag)
    local out = {}
    for _, line in ipairs(NS.DebugLog.buffer) do
        local t, msg = line:match("%[(.-)%] (.*)$")
        if t and (tag == nil or t == tag) then out[#out + 1] = tag and msg or ("[" .. t .. "] " .. msg) end
    end
    NS.DebugLog:Clear()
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
