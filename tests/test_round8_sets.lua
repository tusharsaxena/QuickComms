-- tests/test_round8_sets.lua — owner feedback round 8's shipped sets: R8-QC2, the macro sets (Leader
-- tools, Loot and status, Focus and assist, and the Raid set's Pull in 10 gaining /countdown 10), and
-- R8-QC3, the random wordings (the In Group and Solo variants, the Social set). Seeding carries a shipped
-- callout's macro and variants, each set's contents, every bake within the 255-byte macro, the per-client
-- When, and the schema steps that touch only the copies a player left as shipped. Since the 2026-12-16
-- test/sim re-look (TS-3, TS-4), what a preview echoes of them: the wordings' fresh pick and every macro.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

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

local ROUND8 = { "bi.lead", "bi.status", "bi.focus", "bi.social" }

-- Whether surface list `groups` holds the seeded group of any ROUND8 set (and which).
local function holdsRound8(NS, groups)
    local where = {}
    for _, gid in ipairs(groups) do where[gid] = true end
    for _, origin in ipairs(ROUND8) do
        if where[T.seeded(NS, origin)] then return origin end
    end
end

test("round 8: the four round 8 sets are library-only: in a fresh library, on no seeded pad or dial", function()
    local NS = T.enableAddon()
    local BI, Lib, p = NS.BuiltIns, NS.Library, NS.db.profile
    for _, origin in ipairs(ROUND8) do
        assertTrue(BI.LibraryOnly(origin) and not BI.Placed(origin), origin .. " flagged")
        assertTrue(T.seeded(NS, origin) ~= nil, origin .. " in the library")
    end
    assertFalse(BI.LibraryOnly("bi.wmarks"), "World markers stays placed as Raid marks (R8-QC1)")
    -- red under: seedNew placing a library-only set on a fresh profile's surfaces
    assertNil(holdsRound8(NS, p.pads[p.padOrder[1]].groups), "the fresh pad")
    assertNil(holdsRound8(NS, p.dials[p.dialOrder[1]].groups), "the fresh dial")
    assertTrue(T.seeded(NS, "bi.wmarks") ~= nil and table.concat(p.pads[p.padOrder[1]].groups, ","):find(T.seeded(NS, "bi.wmarks"), 1, true),
        "World markers on the fresh pad")
    -- red under: seededTops listing a library-only set for a new pad or dial
    local pid, did = Lib.CreateSurface("pad", "New pad"), Lib.CreateSurface("dial", "New dial")
    assertNil(holdsRound8(NS, p.pads[pid].groups), "a new pad")
    assertNil(holdsRound8(NS, p.dials[did].groups), "a new dial")
    -- red under: RestoreBuiltins placing a library-only set it brings back
    for _, origin in ipairs(ROUND8) do Lib.DeleteGroup(T.seeded(NS, origin)) end
    Lib.RestoreBuiltins()
    for _, origin in ipairs(ROUND8) do assertTrue(T.seeded(NS, origin) ~= nil, origin .. " restored") end
    for _, id in ipairs(p.padOrder) do assertNil(holdsRound8(NS, p.pads[id].groups), "Restore's pad " .. id) end
    for _, id in ipairs(p.dialOrder) do assertNil(holdsRound8(NS, p.dials[id].groups), "Restore's dial " .. id) end
end)

test("round 8: [R8-QC2] step 25 gives a stored profile the macro sets in its library only", function()
    local NS = T.enableAddon()
    local db, Lib = NS.addon.db, NS.Library
    local p = db.profile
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

-- ── R8-QC3: the random wordings ──────────────────────────────────────────────────────────────

-- Each R8-QC3 callout's wordings, text first, as shipped.
local WORDINGS = {
    ["bi.group.hello"] = { "Hello!", "Hi all!", "Hey everyone!", "Heya!", "Hi there, ready when you are." },
    ["bi.group.tyff"] = { "tyff", "Thanks for the food!", "ty for the feast", "Food much appreciated, ty." },
    ["bi.group.ready"] = { "Ready", "Ready to go", "Good to go", "All set." },
    ["bi.group.glhf"] = { "GLHF!", "Good luck, have fun!", "Good luck all!", "Let's do this!", "Have fun everyone!" },
    ["bi.group.ggty"] = { "ggty", "gg, thanks all!", "Thanks for the group, gg!", "gg wp, ty!", "Great run, thanks!" },
    ["bi.group.ggnt"] = { "ggnt", "gg, have a good night!", "Thanks all, good night!", "gg, take care!", "Night all, gg!" },
    ["bi.group.brb"] = { "brb", "brb, one sec", "Back in a minute", "brb, 2 min" },
    ["bi.group.summon"] = { "Summon please!", "Could I get a summon?", "Summon please, when you can." },
    ["bi.world.thanks"] = { "Thanks for the help!", "Thanks, much appreciated!", "Thank you, kind stranger!", "ty for the help!" },
    ["bi.world.invite"] = { "Invite please", "Inv please", "Could I get an invite?" },
}

local function wordings(c)
    local out = { c.text }
    for _, v in ipairs(c.variants or {}) do out[#out + 1] = v end
    return table.concat(out, " / ")
end

test("round 8: [R8-QC3] In Group and Solo callouts ship their further wordings, the first unchanged", function()
    local NS = T.newAddon()
    local BI = NS.BuiltIns
    for cid, want in pairs(WORDINGS) do
        -- red under: a row with no variants, or a first wording changed
        assertEqual(wordings(BI.callouts[cid]), table.concat(want, " / "), cid)
        assertTrue(NS.Variants.Valid(BI.callouts[cid].variants), cid .. " within Variants.MAX")
    end
    assertEqual(BI.callouts["bi.world.thanks"].channel, "say")
    assertEqual(BI.callouts["bi.world.thanks"].emote, "THANK", "the emote kept")
    assertNil(BI.callouts["bi.group.stone"].variants, "At Stone has none")
end)

test("round 8: [R8-QC3] Social: eight friendly lines on Smart group, each with wordings and its emote", function()
    local NS = T.newAddon()
    local BI, C = NS.BuiltIns, NS.BuiltIns.COLOR
    local g = BI.groups["bi.social"]
    -- red under: no defaults/BuiltIns_Social.lua (or no TOC line for it)
    assertTrue(g ~= nil, "the set")
    assertEqual(g.name, "Social")
    assertEqual(g.glyph, "ph:chat-circle-dots") assertEqual(g.iconColor, C.sky)
    assertTrue(g.placed == false, "a library set")
    assertTrue(g.when.group.party and g.when.group.raid and g.when.group.instance, "any group")
    local out = {}
    for i, cid in ipairs(g.callouts) do
        local c = BI.callouts[cid]
        assertEqual(c.channel, "smartGroup", cid)
        assertTrue(NS.Library.ValidCallout(c), cid)
        out[i] = table.concat({ cid:match("([^%.]+)$"), c.name, tostring(c.emote), c.glyph, c.iconColor, wordings(c) }, "|")
    end
    assertEqual(table.concat(out, "\n"), table.concat({
        "welcome|Welcome|WELCOME|ph:user-plus|" .. C.green
            .. "|Welcome! / Welcome to the group! / Hey, welcome aboard! / Welcome, glad to have you!",
        "nice|Nice job|APPLAUD|gi:trophy|" .. C.gold
            .. "|Nice job! / Well played! / Great work, everyone! / That was clean! / Nicely done!",
        "sorry|Sorry|APOLOGIZE|ph:smiley-sad|" .. C.orange .. "|Sorry! / My bad, sorry / Oops, my fault / Sorry about that",
        "next|Next time|nil|ph:arrows-clockwise|" .. C.cyan .. "|We'll get it next time / Close one, we've got this"
            .. " / No worries, run it back / Almost had it, again! / Shake it off, next pull",
        "thanks|Thanks|THANK|ph:hand-heart|" .. C.green .. "|Thanks! / Thank you! / Much appreciated! / ty! / Thanks a lot!",
        "wait|One sec|WAIT|ph:hourglass|" .. C.cyan
            .. "|One sec please / Hold on a moment / Give me a sec / Wait a moment please",
        "grats|Congrats|CONGRATULATE|ph:confetti|" .. C.gold .. "|Congrats! / Grats! / Grats, well deserved! / Congratulations!",
        "bye|Bye|BYE|ph:sign-out|" .. C.sky .. "|Bye all! / See you around! / Take care, all! / Cya!",
    }, "\n"))
    assertTrue(BI.Ships("bi.social"), "ships on this client")
end)

test("round 8: [R8-QC3] every wording of every R8-QC3 callout bakes within 255 bytes", function()
    local NS = T.newAddon()
    local BI = NS.BuiltIns
    local ids = {}
    for cid in pairs(WORDINGS) do ids[#ids + 1] = cid end
    for _, cid in ipairs(BI.groups["bi.social"].callouts) do ids[#ids + 1] = cid end
    for _, cid in ipairs(ids) do
        local c = BI.callouts[cid]
        local snap = BI.SNAPSHOTS[cid:match("^(bi%.%a+)")]
        for _, text in ipairs(NS.Variants.List(c)) do
            local one = {}
            for k, v in pairs(c) do one[k] = v end
            one.text, one.variants = text, nil
            local line, reason, info = NS.Bake.Bake(one, snap, { ctx = { me = "Samplehunter" } })
            assertTrue(line ~= nil, cid .. " " .. text .. ": " .. tostring(reason))
            assertTrue(info.length <= NS.Bake.MAX_BYTES, cid .. " " .. text)
        end
    end
end)

test("round 8: [R8-QC3] seeding carries the wordings, a copy of its own", function()
    local NS = T.enableAddon()
    local c = seededCallout(NS, "bi.group.hello")
    -- red under: seedCallout copying no variants
    assertEqual(wordings(c), table.concat(WORDINGS["bi.group.hello"], " / "))
    assertTrue(c.variants ~= NS.BuiltIns.callouts["bi.group.hello"].variants, "not the shipped table")
    assertEqual(#seededCallout(NS, "bi.social.next").variants, 4)
end)

test("round 8: [R8-QC3] step 26 adds Social to a stored library and wordings only to copies left as shipped", function()
    local NS = T.enableAddon()
    local db = NS.addon.db
    local p = db.profile
    local Lib = NS.Library
    Lib.DeleteGroup(T.seeded(NS, "bi.social"))
    p.seededSets["bi.social"] = nil
    local pad = table.concat(p.pads.p1.groups, ",")
    -- the stored copies as a profile saved before R8-QC3 holds them
    for cid in pairs(WORDINGS) do seededCallout(NS, cid).variants = nil end
    local hello, brb, ready = seededCallout(NS, "bi.group.hello"), seededCallout(NS, "bi.group.brb"),
        seededCallout(NS, "bi.group.ready")
    local thanks, invite = seededCallout(NS, "bi.world.thanks"), seededCallout(NS, "bi.world.invite")
    hello.name = "Hiya"                       -- a new name is no edit of what it sends
    brb.text = "brb, coffee"                  -- edited
    ready.emote = nil                         -- the shipped emote taken off: edited
    thanks.channel = "general"                -- as an older profile stores it (Solo on General until 2026-11-14)
    invite.ping = 1                           -- an action added: edited
    local glhf = seededCallout(NS, "bi.group.glhf")
    glhf.variants = { "My own" }              -- the player's own wordings
    db.global.schemaVersion = 25
    NS.addon:RunMigrations()
    -- red under: no step 26 in core/Database.lua
    assertTrue(T.seeded(NS, "bi.social") ~= nil, "Social in the library")
    assertEqual(table.concat(p.pads.p1.groups, ","), pad, "no stored pad gains it")
    -- red under: no Lib.MigrateShippedVariants in step 26
    assertEqual(wordings(hello), table.concat(WORDINGS["bi.group.hello"], " / "))
    assertEqual(wordings(thanks), table.concat(WORDINGS["bi.world.thanks"], " / "), "General or Say")
    assertEqual(wordings(seededCallout(NS, "bi.group.ggnt")), table.concat(WORDINGS["bi.group.ggnt"], " / "))
    assertNil(brb.variants, "edited text") assertNil(ready.variants, "emote off") assertNil(invite.variants, "a ping")
    assertEqual(table.concat(glhf.variants, ","), "My own", "the player's own wordings kept")
    assertEqual(hello.text, "Hello!", "the first wording never changes")
    assertTrue(hello.variants ~= NS.BuiltIns.callouts["bi.group.hello"].variants, "a copy, not the frozen table")
    Lib.MigrateShippedVariants(p)
    assertEqual(#hello.variants, 4, "idempotent")
    Lib.MigrateShippedVariants(nil)
    Lib.MigrateShippedVariants({ seeded = true, callouts = "damaged" })
end)

-- ── the round 8 sets in a preview (2026-12-16 test/sim re-look, docs/test-sim/2026-12-16) ─────────────

-- A fresh profile's previews, out of combat. Each case pins behavior that already met the rule, so its
-- falsifiability is shown by planted breaks (04_PLAN.md). `kind` is a preset key, or "dungeon" or "raid" for the menu's first of that kind (a dungeon is M+ on
-- Retail and Dungeon on WoW Forever).
local FIRST = { dungeon = { "^mplus:", "^dungeon:" }, raid = { "^raid:" } }

local function firstKey(NS, kind)
    if not FIRST[kind] then return kind end
    for _, pattern in ipairs(FIRST[kind]) do
        for _, e in ipairs(NS.Preview.Presets()) do
            if e.key:find(pattern) then return e.key end
        end
    end
end

local function previewing(kind)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local key = firstKey(NS, kind)
    assertTrue(NS.Preview.SetPreviewAs(key), tostring(key))
    return NS, m, key
end

-- The previewed slot of callout `cid` on the first pad.
local function slotOf(NS, cid)
    local found
    NS.Surfaces.EachSlot(NS.Surfaces.Plans().p1, function(s) if s.calloutId == cid then found = s end end)
    return found
end

-- One click's prints, the chat prefix taken off each.
local function clickPrints(NS, m, b)
    m.prints = {}
    m.__click(b)
    local out = {}
    for i, p in ipairs(m.prints) do out[i] = p:gsub("^" .. NS.PREFIX:gsub("%p", "%%%0") .. " ", "") end
    return out
end

test("round 8: [TS-3] a fresh profile's previewed Thanks and Hello echo their shipped wordings, a fresh one on each click, never twice running", function()
    for _, case in ipairs({ { "bi.world.thanks", "world" }, { "bi.group.hello", "dungeon" } }) do
        local origin = case[1]
        local NS, m, key = previewing(case[2])
        local cid = T.seeded(NS, origin)
        local slot = slotOf(NS, cid)
        assertTrue(slot ~= nil, origin .. " is drawn under " .. key)
        -- red under: seedCallout without Variants.Copy (the copy holds one wording, every click repeats it)
        assertTrue((slot.wordings or 0) >= 2, origin .. ": several wordings")
        local shipped = {}
        for _, w in ipairs(WORDINGS[origin]) do shipped[w] = true end
        local b = NS.Pad.ButtonsFor("p1", cid)[1]
        assertNil(b:GetAttribute("macrotext"), origin .. ": disarmed")
        local rand = math.random
        rawset(math, "random", function(n) return n or 1 end)
        local ok, err = pcall(function()
            local prev, seen = nil, {}
            for _ = 1, 6 do
                local said = clickPrints(NS, m, b)[1]
                local word = tostring(said):gsub("^/%a+ ", "")
                assertTrue(shipped[word], origin .. ": a shipped wording: " .. tostring(said))
                -- red under: MarkPreview giving the slot no echoFresh (every click echoes the baked wording)
                assertTrue(word ~= prev, origin .. ": never the same wording twice running")
                prev, seen[word] = word, true
            end
            local n = 0
            for _ in pairs(seen) do n = n + 1 end
            assertTrue(n >= 2, origin .. ": more than one wording shows")
        end)
        rawset(math, "random", rand)
        if not ok then error(err, 0) end
        assertEqual(#m.sentMacros, 0, origin .. ": nothing said")
    end
end)

test("round 8: [TS-4] every shipped macro callout previews its line with the tokens mocked, then would run your macro: and its lines, and runs nothing", function()
    local NS, m, key = previewing("raid")
    local BI, Lib, L = NS.BuiltIns, NS.Library, NS.L
    -- The library-only sets, placed by the player (C1); the Raid set's Pull in 10 is on the fresh pad already.
    for _, origin in ipairs({ "bi.lead", "bi.status", "bi.focus" }) do
        Lib.AddGroupToSurface("pad", "p1", T.seeded(NS, origin), 1)
    end
    NS.Surfaces.ApplyAll("test")
    local ids = {}
    for cid, c in pairs(BI.callouts) do
        if c.macro then ids[#ids + 1] = cid end
    end
    table.sort(ids)
    assertEqual(#ids, 18, "seven Leader tools, five Loot and status, five Focus and assist, and the Raid set's Pull in 10")
    local echoes = {}
    for _, origin in ipairs(ids) do
        local c = BI.callouts[origin]
        local cid = T.seeded(NS, origin)
        local b = NS.Pad.ButtonsFor("p1", cid)[1]
        assertTrue(b ~= nil, origin .. " is drawn under " .. key)
        assertNil(b:GetAttribute("macrotext"), origin .. ": disarmed")
        local said = clickPrints(NS, m, b)
        local lines = NS.Bake.HasLine(c) and 1 or 0
        -- red under: the macro entries dropped from Preview.SlotEcho (the click ends on the line)
        assertEqual(#said, lines + 2, origin .. ": " .. table.concat(said, " | "))
        assertEqual(said[lines + 1], L["would run your macro:"], origin)
        assertEqual(said[lines + 2], "  " .. c.macro, origin .. ": its line, drawn literally")
        if lines == 1 then
            -- red under: focus dropped from Preview.MOCK (Mark focus skull keeps the game's %f)
            assertTrue(not said[1]:find("{%a") and not said[1]:find("%%[tfg]"), origin .. ": every token mocked: " .. said[1])
        end
        echoes[origin] = said[1]
    end
    assertTrue(echoes["bi.raid.pull10"]:find(" Pull in 10$") ~= nil, echoes["bi.raid.pull10"])
    assertTrue(echoes["bi.lead.pull10"]:find(" Pulling in 10$") ~= nil, echoes["bi.lead.pull10"])
    assertTrue(echoes["bi.focus.focus"]:find("Focusing " .. L["<target>"], 1, true) ~= nil, echoes["bi.focus.focus"])
    assertTrue(echoes["bi.focus.skull"]:find(NS.Preview.FillEcho("{rt8}") .. " " .. L["<focus>"], 1, true) ~= nil,
        echoes["bi.focus.skull"])
    assertEqual(#m.sentMacros, 0, "nothing run")
    assertEqual(#m.blocked, 0)
end)
