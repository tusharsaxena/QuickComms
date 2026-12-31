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
