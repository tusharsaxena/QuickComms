-- tests/test_round8_sets.lua — owner feedback round 8's shipped sets: R8-QC2, the macro sets (Leader
-- tools, Loot and status, Focus and assist, and the Raid set's Pull in 10 gaining /countdown 10), and
-- R8-QC3, the random wordings (the In Group and Solo variants, the Social set). Seeding carries a shipped
-- callout's macro and variants, each set's contents, every bake within the 255-byte macro, the per-client
-- When, and the schema steps that touch only the copies a player left as shipped.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

-- The shipped rows of set `id`, as "short|name|channel|text|macro|glyph|color" lines.
local function rows(BI, id)
    local out = {}
    for i, cid in ipairs(BI.groups[id].callouts) do
        local c = BI.callouts[cid]
        out[i] = table.concat({ cid:match("([^%.]+)$"), c.name, c.channel, c.text, tostring(c.macro), tostring(c.glyph),
            tostring(c.iconColor) }, "|")
    end
    return out
end

local function seededCallout(NS, origin)
    return NS.db.profile.callouts[T.seeded(NS, origin)]
end

-- ── R8-QC2: the macro sets ───────────────────────────────────────────────────────────────────

test("round 8: [R8-QC2] Leader tools: seven leader chores as shipped macros, a library set in any group", function()
    local NS = T.newAddon()
    local BI, C = NS.BuiltIns, NS.BuiltIns.COLOR
    local g = BI.groups["bi.lead"]
    -- red under: no defaults/BuiltIns_Lead.lua (or no TOC line for it)
    assertTrue(g ~= nil, "the set")
    assertEqual(g.name, "Leader tools")
    assertEqual(g.glyph, "ph:crown") assertEqual(g.iconColor, C.gold)
    assertTrue(g.placed == false and not BI.Placed("bi.lead"), "a library set")
    assertTrue(g.when.group.party and g.when.group.raid and g.when.group.instance, "any group")
    assertEqual(table.concat(rows(BI, "bi.lead"), "\n"), table.concat({
        "ready|Ready check|gameEmote||/readycheck|gi:check-mark|" .. C.green,
        "pull10|Pull in 10|smartLead|Pulling in 10|/countdown 10|gi:stopwatch-lorc|" .. C.yellow,
        "pull5|Pull in 5|smartLead|Pulling in 5|/countdown 5|ph:timer|" .. C.orange,
        "cancel|Cancel pull|smartLead|Pull canceled, hold!|/countdown 0|ph:stop-circle|" .. C.red,
        "roles|Role check|gameEmote||/run InitiateRolePoll()|ph:user-check|" .. C.cyan,
        "raid|Convert to raid|gameEmote||/run C_PartyInfo.ConvertToRaid()|ph:users-four|" .. C.purple,
        "assist|Everyone assist|smartLead|Everyone has assist|/run SetEveryoneIsAssistant(true)|ph:users-three|" .. C.sky,
    }, "\n"))
end)

test("round 8: [R8-QC2] Loot and status: roll, tiebreak, AFK, DND and the stopwatch, always available", function()
    local NS = T.newAddon()
    local BI, C = NS.BuiltIns, NS.BuiltIns.COLOR
    local g = BI.groups["bi.status"]
    assertTrue(g ~= nil, "the set")
    assertEqual(g.name, "Loot and status")
    assertEqual(g.glyph, "ph:dice-five") assertEqual(g.iconColor, C.gold)
    assertNil(next(g.when), "an empty When")
    assertTrue(g.placed == false, "a library set")
    assertEqual(table.concat(rows(BI, "bi.status"), "\n"), table.concat({
        "roll|Roll|gameEmote||/roll|gi:rolling-dices|" .. C.gold,
        "tiebreak|Tiebreak roll|smartGroup|Tiebreak roll|/roll 1000|ph:dice-six|" .. C.orange,
        "afk|AFK|gameEmote||/afk|gi:sleepy|" .. C.blue,
        "dnd|DND|gameEmote||/dnd|ph:prohibit|" .. C.red,
        "stopwatch|Stopwatch|gameEmote||/stopwatch|ph:clock-counter-clockwise|" .. C.cyan,
    }, "\n"))
end)

test("round 8: [R8-QC2] Focus and assist: dungeons, keys, raids and arenas on Retail; dungeons and raids on WoW Forever", function()
    local NS = T.newAddon()
    local BI, C = NS.BuiltIns, NS.BuiltIns.COLOR
    local g = BI.groups["bi.focus"]
    assertTrue(g ~= nil, "the set")
    assertEqual(g.name, "Focus and assist")
    assertEqual(g.glyph, "ph:user-focus") assertEqual(g.iconColor, C.purple)
    assertTrue(g.placed == false, "a library set")
    assertEqual(table.concat(rows(BI, "bi.focus"), "\n"), table.concat({
        "focus|Focus target|smartGroup|Focusing {target}|/focus|ph:crosshair|" .. C.purple,
        "clear|Clear focus|gameEmote||/clearfocus|ph:x-circle|" .. C.white,
        "target|Target focus|gameEmote||/target [@focus,exists]|ph:target|" .. C.cyan,
        "assist|Assist focus|gameEmote||/assist [@focus,exists]|gi:on-target|" .. C.red,
        "skull|Mark focus skull|smartGroup|Kill {skull} {focus}|/tm [@focus,exists] !8|gi:crossed-swords|" .. C.red,
    }, "\n"))
    local G = NS.GameIds
    G.UseClient("retail")
    local w = BI.WhenOf("bi.focus").content
    assertTrue(w.dungeon and w.mythicPlus and w.raid and w.arena, "Retail: dungeons, keys, raids and arenas")
    G.UseClient("forever")
    w = BI.WhenOf("bi.focus").content
    -- red under: no BUILTIN_WHEN row for bi.focus on WoW Forever, which has no arenas
    assertTrue(w.dungeon and w.raid and not w.arena and not w.mythicPlus, "WoW Forever: dungeons and raids")
    assertTrue(BI.Ships("bi.lead") and BI.Ships("bi.status") and BI.Ships("bi.focus"), "every set ships on Forever")
    G.UseClient("retail")
end)

test("round 8: [R8-QC2] every macro callout is valid, bakes its line then its macro, within 255 bytes", function()
    local NS = T.newAddon()
    local BI, Lib = NS.BuiltIns, NS.Library
    for _, id in ipairs({ "bi.lead", "bi.status", "bi.focus" }) do
        for _, cid in ipairs(BI.groups[id].callouts) do
            local c = BI.callouts[cid]
            assertTrue(Lib.ValidCallout(c), cid)
            assertEqual(NS.Bake.CleanMacro(c.macro), c.macro, cid .. " ships clean")
            local macro, reason, info = NS.Bake.BakeActions(c, BI.SNAPSHOTS[id], { ctx = {} })
            assertTrue(macro ~= nil, cid .. ": " .. tostring(reason))
            assertTrue(info.total <= NS.Bake.MAX_MACRO, cid)
            assertEqual(info.baked[#info.baked].kind, "macro", cid .. " the macro last")
            assertEqual(#info.baked, NS.Bake.HasLine(c) and 2 or 1, cid)
        end
    end
    assertEqual((NS.Bake.BakeActions(BI.callouts["bi.lead.pull10"], BI.SNAPSHOTS["bi.lead"], { ctx = {} })),
        "/rw Pulling in 10\n/countdown 10")
    assertEqual((NS.Bake.BakeActions(BI.callouts["bi.status.roll"], BI.SNAPSHOTS["bi.status"], { ctx = {} })), "/roll")
end)

test("round 8: [R8-QC2] seeding carries the macro; an import still strips it", function()
    local NS = T.enableAddon()
    -- red under: seedCallout copying no macro
    assertEqual(seededCallout(NS, "bi.lead.roles").macro, "/run InitiateRolePoll()")
    assertEqual(seededCallout(NS, "bi.raid.pull10").macro, "/countdown 10", "the Raid set's Pull in 10")
    assertNil(NS.Library.ForImport(seededCallout(NS, "bi.lead.roles")).macro, "ForImport is unchanged")
end)

test("round 8: [R8-QC2] a fresh profile holds the macro sets after Pings; step 25 gives a stored one the library only", function()
    local NS = T.enableAddon()
    local db, Lib = NS.addon.db, NS.Library
    local p = db.profile
    local list = p.pads[p.padOrder[1]].groups
    local function at(origin)
        local id = T.seeded(NS, origin)
        for i, gid in ipairs(list) do if gid == id then return i end end
    end
    assertEqual(at("bi.lead"), at("bi.pings") + 1)
    assertEqual(at("bi.status"), at("bi.pings") + 2)
    assertEqual(at("bi.focus"), at("bi.pings") + 3)
    for _, origin in ipairs({ "bi.lead", "bi.status", "bi.focus" }) do
        Lib.DeleteGroup(T.seeded(NS, origin))
        p.seededSets[origin] = nil
    end
    local pad = table.concat(p.pads.p1.groups, ",")
    db.global.schemaVersion = 24
    NS.addon:RunMigrations()
    -- red under: no step 25 in core/Database.lua
    assertTrue(db.global.schemaVersion >= 25)
    for _, origin in ipairs({ "bi.lead", "bi.status", "bi.focus" }) do
        assertTrue(T.seeded(NS, origin) ~= nil, origin .. " in the library")
    end
    assertEqual(table.concat(p.pads.p1.groups, ","), pad, "no stored pad gains them")
end)

test("round 8: [R8-QC2] step 25 gives Pull in 10 its /countdown only where the copy is as shipped", function()
    local NS = T.enableAddon()
    local db = NS.addon.db
    local p = db.profile
    local Lib = NS.Library
    local gid = T.seeded(NS, "bi.raid")
    local shipped = seededCallout(NS, "bi.raid.pull10")
    local function copy(over)
        local id = "c" .. p.nextId
        p.nextId = p.nextId + 1
        p.callouts[id] = { name = "Pull in 10", text = "Pull in 10", channel = "smartLead", origin = "bi.raid.pull10" }
        for k, v in pairs(over or {}) do p.callouts[id][k] = v end
        table.insert(p.groups[gid].callouts, id)
        return p.callouts[id]
    end
    shipped.macro = nil                                   -- as a profile stored before R8-QC2 holds it
    local renamed = copy({ name = "Pull!" })              -- a new name is no edit of what it sends
    local edited = copy({ text = "Pull in 10, get ready" })
    local emoted = copy({ emote = "CHARGE" })
    local worded = copy({ variants = { "Pulling soon" } })
    local mine = copy({ macro = "/dbm pull 10" })
    db.global.schemaVersion = 24
    NS.addon:RunMigrations()
    -- red under: no Lib.MigrateShippedMacros in step 25
    assertEqual(shipped.macro, "/countdown 10")
    assertEqual(renamed.macro, "/countdown 10")
    assertNil(edited.macro, "edited text") assertNil(emoted.macro, "an emote added") assertNil(worded.macro, "wordings")
    assertEqual(mine.macro, "/dbm pull 10", "the player's own macro kept")
    assertEqual(shipped.text, "Pull in 10", "the first wording never changes")
    Lib.MigrateShippedMacros(p)
    assertEqual(shipped.macro, "/countdown 10", "idempotent")
    Lib.MigrateShippedMacros(nil)
    Lib.MigrateShippedMacros({ seeded = true, callouts = "damaged" })
end)
