-- tests/test_database.lua — the defaults tree and the migration runner (savedvariables-§1).

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

test("database: the defaults stamp schemaVersion 0, and the runner moves it to the code's target", function()
    local NS = T.newAddon()
    local defaults = NS.addon.Settings.BuildDefaults()
    -- red under: default schemaVersion to NS.SCHEMA_VERSION (AceDB would strip it at logout)
    assertEqual(defaults.global.schemaVersion, 0)
    NS.addon:OnInitialize()
    assertEqual(NS.addon.db.global.schemaVersion, NS.SCHEMA_VERSION)
end)

test("database: the target is the last step's `to`, and the steps climb in order", function()
    local NS = T.newAddon()
    assertEqual(NS.SCHEMA_VERSION, NS.MIGRATIONS[#NS.MIGRATIONS].to)
    local last = 0
    for i, step in ipairs(NS.MIGRATIONS) do
        assertTrue(type(step.run) == "function", "step " .. i .. " runs")
        assertTrue(step.to > last, "step " .. i .. " climbs")
        last = step.to
    end
end)

test("database: the runner is idempotent, and a stored stamp at the target runs no step", function()
    local NS = T.bootAddon()
    local ran = 0
    local step = NS.MIGRATIONS[1]
    local real = step.run
    step.run = function(...) ran = ran + 1; return real(...) end
    NS.addon:RunMigrations()
    NS.addon:RunMigrations()
    step.run = real
    assertEqual(ran, 0)
end)

test("database: a step that raises leaves the stamp where it was", function()
    local NS = T.newAddon()
    local step = NS.MIGRATIONS[1]
    local real = step.run
    step.run = function() error("boom") end
    -- red under: stamp the version before running the step
    T.assertError(function() NS.addon:OnInitialize() end, "the step's error propagates")
    step.run = real
    assertEqual(NS.addon.db.global.schemaVersion, 0)
end)

test("database: a perProfile step runs once for every stored profile", function()
    local NS = T.bootAddon()
    NS.addon.db:SetProfile("Second")
    local target = NS.SCHEMA_VERSION + 1
    NS.addon.db.global.schemaVersion = NS.SCHEMA_VERSION
    local seen = {}
    NS.MIGRATIONS[#NS.MIGRATIONS + 1] = { to = target, perProfile = true,
        run = function(_, profile) seen[#seen + 1] = profile end }
    NS.addon:RunMigrations()
    NS.MIGRATIONS[#NS.MIGRATIONS] = nil
    assertEqual(#seen, 2, "Default and Second")
    assertEqual(NS.addon.db.global.schemaVersion, target)
end)

test("database: [phase 4] step 2 moves the generic battleground set below the per-battleground sets", function()
    local NS = T.bootAddon()
    local p = NS.addon.db.profile
    p.pads[p.padOrder[1]].groups = { "bi.mplus", "bi.bg", "bi.bg.ab", "bi.bg.wsg" }
    NS.addon.db.global.schemaVersion = 1
    NS.addon:RunMigrations()
    assertEqual(NS.addon.db.global.schemaVersion, NS.SCHEMA_VERSION)
    -- Step 3 leaves this profile alone: it was given its seeded groups at boot (seededSets).
    assertEqual(table.concat(p.pads[p.padOrder[1]].groups, ","), "bi.mplus,bi.bg.ab,bi.bg.wsg,bi.bg")
end)

-- A profile as builds before step 3 stored it: built-in references on its pad and dial, an overlay
-- with one set off and a callout hidden, a customized set whose copy took its place, a node and a
-- stale id on the pad, and no seeded groups.
local function overlayProfile(NS)
    local seen = {}
    for _, top in ipairs(NS.BuiltIns.order) do seen[top] = true end
    return {
        seeded = true, nextId = 6,
        callouts = { c3 = { name = "Bloodlust", text = "Bloodlust now", channel = "raid" } },
        groups = { g4 = { name = "Raid (custom)", callouts = { "c3" }, when = {} } },
        builtins = { ["bi.arena"] = { enabled = false, hidden = { ["bi.arena.cc"] = true } },
                     ["bi.raid"] = { enabled = false, hidden = {}, customizedAs = "g4" } },
        pads = { p1 = { name = "Comms Pad", seenBuiltins = seen,
            groups = { "g4", "bi.arena", "bi.bg.ab", "bi.bg.ab.stables", "bi.gone" } } },
        dials = { d2 = { name = "Comms Dial", groups = { "bi.mplus", "bi.raid" } } },
        padOrder = { "p1" }, dialOrder = { "d2" },
    }
end

local function originOf(p, origin)
    for id, g in pairs(p.groups) do
        if g.origin == origin then return id, g end
    end
end

local function count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

test("database: step 3 turns the built-in overlay into seeded groups, each in its set's place", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    db.sv.profiles.Old = overlayProfile(NS)
    db.global.schemaVersion = 2
    NS.addon:RunMigrations()
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION)
    local p = db.sv.profiles.Old
    -- red under: run = function() end for step 3 in core/Database.lua
    assertNil(p.builtins, "the overlay is gone")
    local arena, ag = originOf(p, "bi.arena")
    local ab = originOf(p, "bi.bg.ab")
    assertEqual(table.concat(p.pads.p1.groups, ","), table.concat({ "g4", arena, ab }, ","),
        "each set in its place; a node and a stale id left out")
    assertNil(p.pads.p1.seenBuiltins)
    assertEqual(table.concat(p.dials.d2.groups, ","), originOf(p, "bi.mplus"), "a customized set's reference goes")
    assertTrue(ag.enabled == false, "a set that was off is a group that is off")
    assertEqual(#ag.callouts, #NS.BuiltIns.groups["bi.arena"].callouts - 1, "its hidden callout is left out")
    for _, cid in ipairs(ag.callouts) do assertTrue(p.callouts[cid].origin ~= "bi.arena.cc") end
    assertNil(originOf(p, "bi.raid"), "a customized set is not seeded: its copy stands in")
    assertTrue(p.seededSets["bi.raid"] == true, "and it counts as given")
    assertEqual(p.groups.g4.name, "Raid (custom)", "the copy is kept as it was")
    local _, stables = originOf(p, "bi.bg.ab.stables")
    assertEqual(stables.parent, ab, "a node sits inside its set")
    assertTrue(p.nextId > 6 and p.callouts.c3.name == "Bloodlust", "fresh ids: nothing stored is overwritten")
end)

test("database: [review] step 3 puts a set the pad has not seen at the pad's end", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    local old = overlayProfile(NS)
    old.pads.p1.seenBuiltins["bi.mplus"] = nil
    db.sv.profiles.Old = old
    db.global.schemaVersion = 2
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    local mplus = originOf(p, "bi.mplus")
    -- red under: drop the seenBuiltins append from Lib.SeedFromOverlay
    assertEqual(p.pads.p1.groups[#p.pads.p1.groups], mplus, "a set shipped after the pad last loaded")
    assertEqual(#p.pads.p1.groups, 4, "and only that one: every other set was seen")
    assertNil(p.pads.p1.seenBuiltins)
    assertEqual(table.concat(p.dials.d2.groups, ","), mplus, "a surface with no seenBuiltins gets nothing more")
end)

test("database: [review] step 3 lifts a stale id counter before it seeds", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    local old = overlayProfile(NS)
    old.nextId = 2
    db.sv.profiles.Old = old
    db.global.schemaVersion = 2
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    -- red under: drop liftNextId from Lib.SeedFromOverlay
    assertEqual(p.callouts.c3.name, "Bloodlust", "a stored callout is not overwritten")
    assertEqual(p.callouts.c3.origin, nil)
    assertEqual(p.groups.g4.name, "Raid (custom)", "a stored group is not overwritten")
    for _, key in ipairs({ "callouts", "groups" }) do
        for id, m in pairs(p[key]) do
            if m.origin then assertTrue(tonumber(id:match("%d+")) > 4, "seeded id " .. id .. " is above 4") end
        end
    end
end)

test("database: step 3 runs once, and the profile loads without duplicates", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    db.sv.profiles.Old = overlayProfile(NS)
    db.global.schemaVersion = 2
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    local groups, callouts = count(p.groups), count(p.callouts)
    db.global.schemaVersion = 2
    NS.addon:RunMigrations()
    assertEqual(count(p.groups), groups, "a second run seeds nothing")
    db:SetProfile("Old")
    assertEqual(count(NS.db.profile.groups), groups, "Prepare seeds nothing more on load")
    assertEqual(count(NS.db.profile.callouts), callouts)
end)

test("database: step 3 leaves a profile never prepared to Prepare, which seeds it once", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    db.sv.profiles.Fresh = { builtins = { ["bi.mplus"] = { enabled = false } } }
    db.global.schemaVersion = 2
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Fresh
    assertNil(p.builtins)
    assertNil(p.groups, "nothing seeded by the step")
    db:SetProfile("Fresh")
    local _, mplus = originOf(NS.db.profile, "bi.mplus")
    assertTrue(mplus ~= nil and mplus.enabled, "Prepare seeds it as a new profile is seeded")
end)

test("database: [review] step 3 repairs a raw profile's registry and passes over a junk surface", function()
    local NS = T.bootAddon()
    local Lib = NS.Library
    assertEqual(Lib.SeedFromOverlay("junk"), 0, "a profile that is not a table")
    local p = { seeded = true, groups = "junk", pads = { p1 = "junk", p2 = { seenBuiltins = {} } } }
    -- red under: SeedFromOverlay indexes a missing registry key or a surface that is not a table
    assertEqual(Lib.SeedFromOverlay(p), #NS.BuiltIns.order, "every set is seeded")
    assertEqual(type(p.callouts), "table")
    assertEqual(type(p.dials), "table")
    assertEqual(p.pads.p1, "junk", "a junk surface is left as it is")
    assertNil(p.pads.p2.groups, "a surface with no list is given none")
    assertNil(p.pads.p2.seenBuiltins, "and loses its seenBuiltins")
    assertEqual(Lib.SeedFromOverlay(p), 0, "given its sets: a second call seeds nothing")
end)

test("database: the profile defaults carry the Master controls value, and no debug flag", function()
    local NS = T.bootAddon()
    local p = NS.addon.db.profile
    assertEqual(p.enabled, true)
    -- The debug flag is session-only (debug-logging-§5).
    assertTrue(p.debug == nil and p.state == nil)
    assertEqual(NS.addon.db.global.minimap.hide, false)
end)

test("database: [B2] step 4 rewrites a pad's retired Upward growth as Right and up, once", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    db.sv.profiles.Old = { pads = { p1 = { layout = { growth = "up", columns = 3 } },
        p2 = { layout = { growth = "left" } }, p3 = {}, p4 = { layout = "damaged" } } }
    db.global.schemaVersion = 3
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    -- red under: no step 4 in core/Database.lua
    assertEqual(p.pads.p1.layout.growth, "rightUp")
    assertEqual(p.pads.p1.layout.columns, 3, "nothing else moves")
    assertEqual(p.pads.p2.layout.growth, "left")
    assertNil(p.pads.p3.layout, "a pad with no layout stays without one")
    assertEqual(p.pads.p4.layout, "damaged")
    assertTrue(db.global.schemaVersion >= 4)
    p.pads.p2.layout.growth = "leftUp"
    db.global.schemaVersion = 3
    NS.addon:RunMigrations()
    assertEqual(p.pads.p1.layout.growth, "rightUp", "a second run changes nothing")
    assertEqual(p.pads.p2.layout.growth, "leftUp")
    local fresh = {}
    NS.Library.MigrateGrowth(fresh)
    assertNil(next(fresh), "a fresh profile is left as it is")
end)

-- A profile as builds before step 5 stored it: the generic dungeon set under its old name and M+
-- only When, and the seeded callouts with the icons they shipped with then (none, or a game icon).
local OLD_LUST = "Interface\\Icons\\Spell_Nature_Bloodlust"
local function preIconProfile()
    return {
        groups = {
            g1 = { name = "M+ (generic)", when = { content = { mythicPlus = true } }, origin = "bi.mplus" },
            g2 = { name = "My keys", when = { content = { mythicPlus = true } }, origin = "bi.mplus" },
            g3 = { name = "M+ (generic)", when = { content = { mythicPlus = true }, keyLevel = { min = 10 } },
                origin = "bi.mplus" },
            g4 = { name = "M+ (generic)", when = { content = { mythicPlus = true } } },
        },
        callouts = {
            c1 = { name = "Lust", text = "x", origin = "bi.mplus.lust", icon = OLD_LUST },
            c2 = { name = "Pulling", text = "x", origin = "bi.mplus.pull" },
            c3 = { name = "Kill", text = "x", origin = "bi.arena.kill", icon = false },
            c4 = { name = "Kick", text = "x", origin = "bi.mplus.kicks", icon = 136012 },
            c5 = { name = "Mine", text = "x", icon = OLD_LUST },
            c6 = { name = "Gone", text = "x", origin = "bi.nothing" },
            c7 = { name = "Res", text = "x", origin = "bi.mplus.res", icon = "Interface\\Icons\\Spell_Nature_Reincarnation" },
        },
    }
end

test("database: [B7] step 5 renames the dungeon set, widens its When and gives seeded callouts their glyphs, once", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    local BI = NS.BuiltIns
    db.sv.profiles.Old = preIconProfile()
    db.global.schemaVersion = 4
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    -- red under: no step 5 in core/Database.lua
    assertEqual(p.groups.g1.name, "Dungeon", "an un-renamed set takes the new name")
    assertTrue(p.groups.g1.when.content.dungeon and p.groups.g1.when.content.mythicPlus, "and the wider When")
    assertEqual(p.groups.g2.name, "My keys", "a renamed set keeps its name")
    assertTrue(p.groups.g2.when.content.dungeon, "its unedited When still widens")
    assertEqual(p.groups.g3.name, "Dungeon")
    assertNil(p.groups.g3.when.content.dungeon, "an edited When is the player's")
    assertEqual(p.groups.g4.name, "M+ (generic)", "a group of the player's own is not the shipped set")
    assertNil(p.groups.g4.when.content.dungeon)
    local lust, pull, res = BI.callouts["bi.mplus.lust"], BI.callouts["bi.mplus.pull"], BI.callouts["bi.mplus.res"]
    assertEqual(p.callouts.c1.icon, lust.icon, "the old shipped icon becomes the glyph")
    assertEqual(p.callouts.c1.iconColor, lust.iconColor)
    assertEqual(p.callouts.c2.icon, pull.icon, "no icon becomes the glyph")
    assertEqual(p.callouts.c7.icon, res.icon)
    assertTrue(p.callouts.c3.icon == false, "a cleared icon stays cleared")
    assertNil(p.callouts.c3.iconColor)
    assertEqual(p.callouts.c4.icon, 136012, "a picked icon is the player's")
    assertEqual(p.callouts.c5.icon, OLD_LUST, "a callout of the player's own is untouched")
    assertNil(p.callouts.c6.icon, "an origin no longer shipped is left alone")
    assertTrue(db.global.schemaVersion >= 5)
    -- a second run changes nothing, edits since included
    p.groups.g1.name = "Keys"
    p.callouts.c2.iconColor = "123456"
    db.global.schemaVersion = 4
    NS.addon:RunMigrations()
    assertEqual(p.groups.g1.name, "Keys")
    assertEqual(p.callouts.c2.iconColor, "123456")
    assertEqual(p.callouts.c1.icon, lust.icon)
    local fresh = {}
    NS.Library.MigrateBuiltins(fresh)
    assertNil(next(fresh), "a fresh profile is left as it is")
    NS.Library.MigrateBuiltins({ groups = "damaged", callouts = { c1 = "damaged" } })
end)

test("database: [review] step 5 reads a When as the shipped M+ one only when M+ is its one setting", function()
    local NS = T.bootAddon()
    local function set(when) return { name = "Dungeon", origin = "bi.mplus", when = when } end
    local p = { groups = {
        g1 = set({ content = { mythicPlus = true }, role = {} }),
        g2 = set({ content = { mythicPlus = true, raid = true } }),
        g3 = set({ content = { mythicPlus = true, raid = false } }),
        g4 = set({ content = { raid = true } }),
        g5 = set({ content = {} }),
        g6 = set({ content = { mythicPlus = true }, role = "junk" }),
        g7 = set("junk"),
        g8 = set({ content = "junk" }),
    } }
    NS.Library.MigrateBuiltins(p)
    local g = p.groups
    -- red under: oldDungeonWhen counts an empty row as set, or a content key that is off as on
    assertTrue(g.g1.when.content.dungeon, "an empty row is no setting")
    assertNil(g.g2.when.content.dungeon, "a second content on is the player's")
    assertTrue(g.g3.when.content.dungeon, "a content key that is off is no setting")
    assertNil(g.g4.when.content.dungeon, "M+ off is the player's")
    assertNil(g.g5.when.content.dungeon)
    assertNil(g.g6.when.content.dungeon, "a malformed row counts as set")
    assertEqual(g.g7.when, "junk", "a malformed When is left as it is")
    assertEqual(g.g8.when.content, "junk")
end)

-- A profile as builds before step 6 stored it: the seeded sets' game icons and uncolored glyphs, and
-- Arathi Basin's set with no callouts of its own.
local function prePolishProfile(BI)
    local pull = BI.callouts["bi.mplus.pull"]
    return {
        nextId = 9,
        groups = {
            g1 = { name = "Dungeon (generic)", icon = "Interface\\Icons\\INV_Relics_Hourglass", origin = "bi.mplus",
                callouts = { "c1", "c2", "c3", "c4" } },
            g2 = { name = "Raid", icon = 136012, origin = "bi.raid", callouts = {} },
            g3 = { name = "Arathi Basin", origin = "bi.bg.ab", callouts = {} },
            g4 = { name = "Eye", origin = "bi.bg.eots", icon = false, callouts = { "c5" } },
            g5 = { name = "Stables", origin = "bi.bg.ab.stables", parent = "g3", callouts = {} },
            g8 = { name = "Mine", callouts = {} },
        },
        callouts = {
            c1 = { name = "Pulling", text = "x", origin = "bi.mplus.pull", icon = pull.icon },
            c2 = { name = "Kick", text = "x", origin = "bi.mplus.kicks", icon = BI.callouts["bi.mplus.kicks"].icon,
                iconColor = "123456" },
            c3 = { name = "Skip", text = "x", origin = "bi.mplus.skip", icon = false },
            c4 = { name = "Lust", text = "x", origin = "bi.mplus.lust", icon = 136012 },
            c5 = { name = "Flag", text = "x", origin = "bi.bg.eots.flagcap" },
        },
    }
end

test("database: [polish] step 6 colors untouched seeded icons and adds the node sets' own callouts, once", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    local BI = NS.BuiltIns
    db.sv.profiles.Old = prePolishProfile(BI)
    db.global.schemaVersion = 5
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    -- red under: no step 6 in core/Database.lua
    assertTrue(db.global.schemaVersion >= 6)
    local mplus, ab = BI.groups["bi.mplus"], BI.groups["bi.bg.ab"]
    assertEqual(p.groups.g1.icon, mplus.icon, "the old shipped game icon becomes the glyph")
    assertEqual(p.groups.g1.iconColor, mplus.iconColor)
    assertEqual(p.groups.g2.icon, 136012, "a picked icon is the player's")
    assertNil(p.groups.g2.iconColor)
    assertEqual(p.groups.g3.icon, ab.icon, "no icon becomes the glyph")
    assertTrue(p.groups.g4.icon == false, "a cleared icon stays cleared")
    assertEqual(p.groups.g5.icon, BI.groups["bi.bg.ab.stables"].icon, "a node takes its glyph")
    assertNil(p.groups.g8.icon, "a group of the player's own is untouched")
    assertEqual(p.callouts.c1.iconColor, BI.callouts["bi.mplus.pull"].iconColor, "an uncolored glyph takes its color")
    assertEqual(p.callouts.c2.iconColor, "123456", "a picked color is the player's")
    assertTrue(p.callouts.c3.icon == false and p.callouts.c3.iconColor == nil, "a cleared icon takes no color")
    assertNil(p.callouts.c4.iconColor, "a picked icon takes no color")
    -- Arathi Basin's own callouts arrive at the end of its group, each once, under fresh ids.
    assertEqual(#p.groups.g3.callouts, #ab.callouts)
    for i, cid in ipairs(p.groups.g3.callouts) do
        assertEqual(p.callouts[cid].origin, ab.callouts[i], "in shipped order")
        assertEqual(p.callouts[cid].text, BI.callouts[ab.callouts[i]].text)
        assertEqual(p.callouts[cid].iconColor, BI.callouts[ab.callouts[i]].iconColor)
        assertTrue(cid:match("^c%d+$") and tonumber(cid:sub(2)) >= 9, "a fresh id: " .. cid)
    end
    local eots = BI.groups["bi.bg.eots"].callouts
    assertEqual(#p.groups.g4.callouts, #eots, "one already held is not added twice")
    assertEqual(p.groups.g4.callouts[1], "c5")
    assertEqual(#p.groups.g5.callouts, 0, "a node gains nothing")
    for _, g in pairs(p.groups) do assertTrue(g.origin ~= "bi.bg.dwg", "a deleted set is not brought back") end
    assertNil(p.groups.g6)
    assertTrue(p.nextId > 9)
    -- a second run changes nothing, edits since included
    local held = #p.groups.g3.callouts
    p.groups.g3.iconColor = "654321"
    db.global.schemaVersion = 5
    NS.addon:RunMigrations()
    assertEqual(#p.groups.g3.callouts, held, "nothing is added twice")
    assertEqual(p.groups.g3.iconColor, "654321")
    local fresh = {}
    NS.Library.MigrateBuiltinsPolish(fresh)
    assertNil(next(fresh), "a fresh profile is left as it is")
    NS.Library.MigrateBuiltinsPolish({ groups = { g1 = { origin = "bi.bg.ab", callouts = "damaged" } },
        callouts = "damaged" })
    NS.Library.MigrateBuiltinsPolish({ groups = "damaged", callouts = { c1 = "damaged" } })
end)

-- ── step 7 (bg subgroups, 2026-10-20) ─────────────────────────────────────────────────────────

-- A profile as builds before step 7 stored it: Alterac Valley, Warsong Gulch and Twin Peaks flat with
-- Open into off, Isle of Conquest with its five nodes and no bases, Twin Peaks deleted by the player,
-- one of AV's map-wide callouts edited, and Wintergrasp nested inside a group of the player's own.
local function preSubgroupsProfile(BI)
    local seeded = {}
    for _, top in ipairs(BI.order) do seeded[top] = true end
    local p = { nextId = 30, seeded = true, seededSets = seeded, pads = { p1 = { groups = { "g1", "g2", "g3" } } },
        dials = {}, groups = {}, callouts = {} }
    local function callout(id, origin, text)
        local c = BI.callouts[origin]
        p.callouts[id] = { name = c.name, text = text or c.text, channel = c.channel, origin = origin }
        return id
    end
    p.groups.g1 = { name = "Alterac Valley", origin = "bi.bg.av", openInto = false, enabled = true, when = {},
        callouts = { callout("c1", "bi.bg.av.general", "Guard Vann!"), callout("c2", "bi.bg.av.push") } }
    p.groups.g2 = { name = "Isle of Conquest", origin = "bi.bg.ioc", openInto = true, enabled = true, when = {},
        callouts = {} }
    p.groups.g3 = { name = "Warsong Gulch", origin = "bi.bg.wsg", openInto = false, enabled = true, when = {},
        callouts = { callout("c3", "bi.bg.wsg.efcmid") } }
    for i, child in ipairs(BI.groups["bi.bg.ioc"].children) do
        if child ~= "bi.bg.ioc.base" and child ~= "bi.bg.ioc.enemybase" then
            seeded[child] = true
            p.groups["g" .. (10 + i)] = { name = BI.groups[child].name, origin = child, parent = "g2", callouts = {},
                when = {}, enabled = true }
        end
    end
    p.groups.g20 = { name = "My PvP", callouts = {}, when = {}, enabled = true }
    p.groups.g21 = { name = "Wintergrasp", origin = "bi.bg.wg", parent = "g20", openInto = false, callouts = {},
        when = {}, enabled = true }
    return p
end

local function kidsOf(p, gid)
    local out = {}
    for id, g in pairs(p.groups) do if g.parent == gid then out[#out + 1] = id end end
    table.sort(out, function(a, b) return tonumber(a:sub(2)) < tonumber(b:sub(2)) end)
    return out
end

local function originCount(p, origin)
    local n = 0
    for _, g in pairs(p.groups) do if g.origin == origin then n = n + 1 end end
    return n
end

test("database: [bg subgroups] step 7 seeds the new objective nodes by origin, once; step 8 drops the retired dial fields", function()
    local NS = T.bootAddon()
    local db, BI = NS.addon.db, NS.BuiltIns
    db.sv.profiles.Old = preSubgroupsProfile(BI)
    db.global.schemaVersion = 6
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    -- red under: no step 7 in core/Database.lua
    assertTrue(db.global.schemaVersion >= 7, "stamped")
    local av = kidsOf(p, "g1")
    assertEqual(#av, 19, "every AV objective, inside AV's copy")
    for i, kid in ipairs(av) do
        local g, def = p.groups[kid], BI.groups[BI.groups["bi.bg.av"].children[i]]
        assertEqual(g.origin, BI.groups["bi.bg.av"].children[i], "in shipped order")
        assertEqual(g.name, def.name)
        assertEqual(#g.callouts, 2)
        assertEqual(p.callouts[g.callouts[1]].origin, def.callouts[1])
        assertEqual(p.callouts[g.callouts[1]].iconColor, BI.callouts[def.callouts[1]].iconColor)
        assertTrue(tonumber(kid:sub(2)) >= 30, "a fresh id above the stored counter: " .. kid)
    end
    assertEqual(p.callouts[p.groups[av[13]].callouts[1]].text, "Attack Iceblood Tower")
    -- red under: no step 8 in core/Database.lua (dial rework: Open into and Skip on the dial retire)
    assertNil(p.groups.g1.openInto, "the retired field is gone")
    assertNil(p.groups.g2.openInto)
    assertEqual(#kidsOf(p, "g3"), 4, "Warsong Gulch's four")
    local ioc = kidsOf(p, "g2")
    assertEqual(#ioc, 7, "Isle of Conquest's five nodes and its two bases")
    assertEqual(p.groups[ioc[6]].origin .. "," .. p.groups[ioc[7]].origin, "bi.bg.ioc.base,bi.bg.ioc.enemybase",
        "after the nodes already there")
    assertEqual(p.callouts.c1.text, "Guard Vann!", "an edited callout is the player's")
    assertEqual(#p.groups.g1.callouts, 2, "the set's own list is left as it is")
    assertEqual(originCount(p, "bi.bg.tp"), 0, "a set the player deleted stays deleted")
    assertEqual(originCount(p, "bi.bg.tp.ourflag"), 0, "and gains no nodes")
    assertEqual(#kidsOf(p, "g21"), 0, "a set nested in another group takes no nodes (one level)")
    assertNil(p.groups.g21.openInto, "a nested copy drops it too")
    assertTrue(p.seededSets["bi.bg.wg.fortress"], "they are given all the same, so Prepare adds none later")
    -- the player deletes an AV objective; a second run changes nothing
    local held, callouts = 0, 0
    p.groups[av[1]] = nil
    for _ in pairs(p.groups) do held = held + 1 end
    for _ in pairs(p.callouts) do callouts = callouts + 1 end
    db.global.schemaVersion = 6
    NS.addon:RunMigrations()
    local after, afterCallouts = 0, 0
    for _ in pairs(p.groups) do after = after + 1 end
    for _ in pairs(p.callouts) do afterCallouts = afterCallouts + 1 end
    assertEqual(after, held, "a deleted objective stays deleted, and nothing is added twice")
    assertEqual(afterCallouts, callouts)
    assertEqual(originCount(p, "bi.bg.av.vanndar"), 0)
    NS.Library.MigrateDialFields({})
    NS.Library.MigrateDialFields({ groups = "damaged" })
    local stray = { groups = { g1 = { dialYield = true, openInto = true, name = "X" }, g2 = "damaged" } }
    NS.Library.MigrateDialFields(stray)
    assertNil(stray.groups.g1.dialYield)
    assertEqual(stray.groups.g1.name, "X", "nothing else is touched")
    NS.Library.MigrateBattlegroundNodes({})
    NS.Library.MigrateBattlegroundNodes({ groups = "damaged" })
    NS.Library.MigrateBattlegroundNodes({ groups = { g1 = { origin = "bi.bg.av" } }, seededSets = { ["bi.bg.av"] = true } })
end)

test("database: [polish] migrate: step 9 drops the retired slice border", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    local white = { r = 1, g = 1, b = 1, a = 0.12 }
    db.sv.profiles.Old = { dials = {
        d1 = { name = "Mine", slice = { borderSize = 3, borderColor = white, useClassColorBorder = true,
            pointerSize = 30, highlight = { r = 0, g = 1, b = 0, a = 1 } } },
        d2 = { slice = { borderSize = 0 } }, d3 = {}, d4 = { slice = "damaged" }, d5 = "damaged" } }
    db.global.schemaVersion = 8
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    -- red under: no step 9 in core/Database.lua
    assertTrue(db.global.schemaVersion >= 9, "stamped")
    local s = p.dials.d1.slice
    assertNil(s.borderSize)
    assertNil(s.borderColor)
    assertNil(s.useClassColorBorder)
    assertEqual(s.pointerSize, 30, "the other leaves are kept")
    assertEqual(s.highlight.g, 1)
    assertEqual(p.dials.d1.name, "Mine")
    assertNil(p.dials.d2.slice.borderSize)
    assertNil(p.dials.d3.slice, "a dial with no slice table stays without one")
    assertEqual(p.dials.d4.slice, "damaged")
    assertEqual(p.dials.d5, "damaged")
    -- a second run changes nothing
    db.global.schemaVersion = 8
    NS.addon:RunMigrations()
    assertNil(p.dials.d1.slice.borderSize)
    assertEqual(p.dials.d1.slice.pointerSize, 30)
    NS.Library.MigrateSliceBorder({})
    NS.Library.MigrateSliceBorder({ dials = "damaged" })
    NS.Library.MigrateSliceBorder(nil)
end)

test("database: [bg subgroups] a fresh profile seeds every objective node once, and step 7 leaves it as it is", function()
    local NS = T.enableAddon()
    local p, BI, Lib = NS.db.profile, NS.BuiltIns, NS.Library
    local av = T.seeded(NS, "bi.bg.av")
    -- red under: Alterac Valley shipped flat
    assertEqual(#Lib.Children(av), 19)
    assertNil(p.groups[av].openInto, "no seeded group carries the retired field")
    assertEqual(#Lib.Children(T.seeded(NS, "bi.bg.ioc")), 7)
    local groups = 0
    for _ in pairs(p.groups) do groups = groups + 1 end
    local shipped = 0
    for _ in pairs(BI.groups) do shipped = shipped + 1 end
    assertEqual(groups, shipped, "one group per shipped set and node")
    NS.Library.MigrateBattlegroundNodes(p)
    Lib.Prepare()
    local again = 0
    for _ in pairs(p.groups) do again = again + 1 end
    assertEqual(again, groups, "nothing seeded twice")
end)

-- ── step 19 (QFE-E3, the Emotes set) ──────────────────────────────────────────────────────────

-- A profile as builds before step 19 stored it: every set given but Emotes, the Solo set's copy with
-- an edited callout, a group of the player's own, a pad listing Solo, a dial that does not, and two
-- damaged surfaces.
local function preEmotesProfile(BI)
    local seeded = {}
    for _, top in ipairs(BI.order) do seeded[top] = true end
    seeded["bi.emotes"] = nil
    return { nextId = 10, seeded = true, seededSets = seeded,
        groups = { g1 = { name = "Solo", origin = "bi.world", callouts = { "c1" }, when = {}, enabled = true },
            g2 = { name = "Mine", callouts = {}, when = {}, enabled = true } },
        callouts = { c1 = { name = "Thanks", text = "Cheers all!", channel = "general", origin = "bi.world.thanks" } },
        pads = { p1 = { groups = { "g1", "g2" } }, p2 = "damaged" }, dials = { d1 = { groups = { "g2" } },
            d2 = { groups = "damaged" } } }
end

test("database: [QFE-E3] step 19 adds the Emotes set to a stored profile once, after Solo, touching nothing else", function()
    local NS = T.bootAddon()
    local db, BI = NS.addon.db, NS.BuiltIns
    db.sv.profiles.Old = preEmotesProfile(BI)
    db.sv.profiles.Never = { pads = {}, dials = {}, groups = {}, callouts = {}, seededSets = {} }
    db.global.schemaVersion = 18
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    -- red under: no step 19 in core/Database.lua
    assertTrue(db.global.schemaVersion >= 19, "stamped")
    assertEqual(originCount(p, "bi.emotes"), 1, "the set, once")
    local id = p.pads.p1.groups[2]
    local g = p.groups[id]
    -- red under: the set put at the pad's end, as Prepare puts a newly shipped set
    assertEqual(g.origin, "bi.emotes", "right after the Solo set on the pad")
    assertEqual(p.pads.p1.groups[3], "g2", "the player's own group after it")
    assertTrue(tonumber(id:sub(2)) >= 10, "a fresh id above the stored counter: " .. id)
    assertEqual(g.name, "Emotes")
    assertTrue(g.when.content.openWorld)
    assertEqual(#g.callouts, #BI.groups["bi.emotes"].callouts, "every callout")
    local first = p.callouts[g.callouts[1]]
    assertEqual(first.emote, "INCOMING")
    assertEqual(first.channel, "gameEmote")
    assertEqual(first.origin, "bi.emotes.incoming")
    assertEqual(p.dials.d1.groups[1] .. "," .. p.dials.d1.groups[2], "g2," .. id, "at the end of a dial without Solo")
    assertEqual(p.pads.p2, "damaged")
    assertEqual(p.dials.d2.groups, "damaged")
    assertEqual(p.callouts.c1.text, "Cheers all!", "an edited callout is the player's")
    assertEqual(#p.groups.g1.callouts, 1, "Solo's own list is left as it is")
    -- the replay from 18 runs step 20 too: the edited Solo callout gains no emote, and this profile
    -- holds no Dungeon or Raid set, so no Heal me row is added anywhere
    assertNil(p.callouts.c1.emote, "an edited Solo callout is the player's")
    local heal = 0
    for _, c in pairs(p.callouts) do
        if c.origin == "bi.mplus.healme" or c.origin == "bi.raid.healme" then heal = heal + 1 end
    end
    assertEqual(heal, 0, "no Dungeon or Raid set: no Heal me row")
    assertTrue(p.seededSets["bi.emotes"], "given, so Prepare adds none later")
    assertNil(next(db.sv.profiles.Never.groups), "a profile never prepared is left to Prepare")
    -- a second run adds nothing; nor does one after the player deleted the set
    db.global.schemaVersion = 18
    NS.addon:RunMigrations()
    assertEqual(originCount(p, "bi.emotes"), 1, "idempotent")
    assertEqual(#p.pads.p1.groups, 3)
    p.groups[id] = nil
    p.pads.p1.groups = { "g1", "g2" }
    db.global.schemaVersion = 18
    NS.addon:RunMigrations()
    assertEqual(originCount(p, "bi.emotes"), 0, "a deleted set stays deleted")
    NS.Library.MigrateEmotesSet(nil)
    NS.Library.MigrateEmotesSet({})
    NS.Library.MigrateEmotesSet({ seeded = true, seededSets = {}, groups = "damaged" })
end)

-- ── step 23 (QC-23, the Raid marks set: a library set) ────────────────────────────────────────

-- preEmotesProfile with Raid marks and Pings not yet given either (and Emotes given when `emotes`).
local function preMarksProfile(BI, emotes)
    local p = preEmotesProfile(BI)
    p.seededSets["bi.marks"], p.seededSets["bi.pings"] = nil, nil
    if emotes then p.seededSets["bi.emotes"] = true end
    return p
end

test("database: [QC-23] step 23 seeds Raid marks into a stored profile's library once, on no pad or dial", function()
    local NS = T.bootAddon()
    local db, BI = NS.addon.db, NS.BuiltIns
    db.sv.profiles.Old = preMarksProfile(BI, true)
    db.sv.profiles.Never = { pads = {}, dials = {}, groups = {}, callouts = {}, seededSets = {} }
    db.global.schemaVersion = 22
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    -- red under: no step 23 in core/Database.lua (re-pinned 23 -> 24 by R8-QC1, the World markers set)
    assertEqual(db.global.schemaVersion, 26)   -- 24 -> 25 by R8-QC2 (the macro sets), 25 -> 26 by R8-QC3
    assertEqual(originCount(p, "bi.marks"), 1, "the set, once")
    -- red under: Lib.MigrateNewSets placing a library set as it places Emotes (the owner's ruling)
    assertEqual(table.concat(p.pads.p1.groups, ","), "g1,g2", "the pad is left as it was")
    assertEqual(table.concat(p.dials.d1.groups, ","), "g2", "the dial too")
    local id
    for gid, g in pairs(p.groups) do if g.origin == "bi.marks" then id = gid end end
    local g = p.groups[id]
    assertEqual(g.name, "Raid marks")
    assertNil(next(g.when), "always available: an empty When")
    assertEqual(#g.callouts, 9, "Star to Skull, then Clear mark")
    local star, clear = p.callouts[g.callouts[1]], p.callouts[g.callouts[9]]
    assertEqual(star.marker, 1)
    assertEqual(star.channel, "gameEmote")
    assertEqual(star.text, "")
    assertEqual(star.icon, "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
    assertNil(star.iconColor, "the marker's own art, untinted")
    assertEqual(clear.marker, 0)
    assertEqual(clear.origin, "bi.marks.clear")
    assertTrue(p.seededSets["bi.marks"], "given, so Prepare adds none later")
    -- red under: bi.pings not a library set riding step 23 (QC-24, one step for both sets)
    assertEqual(originCount(p, "bi.pings"), 1, "Pings, once, in the same step")
    local pid
    for gid, pg in pairs(p.groups) do if pg.origin == "bi.pings" then pid = gid end end
    assertEqual(#p.groups[pid].callouts, 4, "Attack, Warning, On my way, Assist")
    assertEqual(p.callouts[p.groups[pid].callouts[1]].ping, "attack")
    assertNil(next(db.sv.profiles.Never.groups), "a profile never prepared is left to Prepare")
    db.global.schemaVersion = 22
    NS.addon:RunMigrations()
    assertEqual(originCount(p, "bi.marks"), 1, "idempotent")
    p.groups[id] = nil
    db.global.schemaVersion = 22
    NS.addon:RunMigrations()
    assertEqual(originCount(p, "bi.marks"), 0, "a deleted set stays deleted")
    assertEqual(originCount(p, "bi.pings"), 1, "the other set untouched")
end)

test("database: [QC-23] a replay from 18 places Emotes after Solo and Raid marks on no surface", function()
    local NS = T.bootAddon()
    local db, BI = NS.addon.db, NS.BuiltIns
    db.sv.profiles.Old = preMarksProfile(BI, false)
    db.global.schemaVersion = 18
    NS.addon:RunMigrations()
    local p = db.sv.profiles.Old
    assertEqual(originCount(p, "bi.emotes"), 1)
    assertEqual(originCount(p, "bi.marks"), 1)
    assertEqual(originCount(p, "bi.pings"), 1)
    -- red under: step 19's MigrateEmotesSet placing every set SeedNewSets returns
    assertEqual(#p.pads.p1.groups, 3, "Solo, Emotes, the player's own")
    assertEqual(p.groups[p.pads.p1.groups[2]].origin, "bi.emotes")
    assertEqual(#p.dials.d1.groups, 2, "the player's own, then Emotes")
end)

-- ── step 6 carries ping and marker (CA-M1-4) ──────────────────────────────────────────────────

test("database: [CA-M1-4] step 6's raw copy keeps a shipped callout's ping and marker", function()
    local NS = T.bootAddon()
    local db, BI = NS.addon.db, NS.BuiltIns
    local first = BI.groups["bi.bg.ab"].callouts[1]
    local c = BI.callouts[first]
    c.ping, c.marker = "attack", 2
    db.sv.profiles.Old = prePolishProfile(BI)
    db.global.schemaVersion = 5
    NS.addon:RunMigrations()
    c.ping, c.marker = nil, nil
    local p = db.sv.profiles.Old
    local copy = p.callouts[p.groups.g3.callouts[1]]
    assertEqual(copy.origin, first)
    -- red under: addOwnCallouts' field list without ping and marker
    assertEqual(copy.ping, "attack")
    assertEqual(copy.marker, 2)
end)

-- ── step 20 part 1: emotes on unedited shipped callouts (CA-M3-3, combined actions §8) ────────

-- A stored profile as builds before step 20 seeded it: Hello and Rare unedited, as shipped.
local function preComboProfile()
    return { seeded = true, nextId = 10,
        groups = { g1 = { name = "In Group", origin = "bi.group", callouts = { "c1", "c2" }, when = {} } },
        callouts = {
            c1 = { name = "Hello", text = "Hello!", channel = "smartGroup", origin = "bi.group.hello" },
            c2 = { name = "Rare spotted", text = "Rare spotted: {target} @ {coordinates}", channel = "general",
                origin = "bi.world.rare" },
        } }
end

test("database: [CA-M3-3] step 20 gives an unedited shipped callout its emote, once, and writes nothing else", function()
    local NS = T.newAddon()
    local p = preComboProfile()
    -- red under: no Lib.MigrateComboCallouts in modules/Library_Migrate.lua
    NS.Library.MigrateComboCallouts(p)
    assertEqual(p.callouts.c1.emote, "WAVE")
    assertEqual(p.callouts.c2.emote, "POINT")
    assertEqual(p.callouts.c1.text, "Hello!")
    assertEqual(p.callouts.c1.channel, "smartGroup")
    assertNil(p.callouts.c1.ping) assertNil(p.callouts.c1.marker)
    local keys = 0
    for _ in pairs(p.callouts.c1) do keys = keys + 1 end
    assertEqual(keys, 5, "name, text, channel, origin and the emote")
    NS.Library.MigrateComboCallouts(p)
    assertEqual(p.callouts.c1.emote, "WAVE", "a re-run is a no-op")
end)

test("database: [CA-M3-3] step 20 leaves an edited callout alone: text, channel, emote, ping or marker", function()
    local NS = T.newAddon()
    local edits = {
        text = function(c) c.text = "Hi all!" end,
        locale = function(c) c.text = "Hallo!" end,   -- seeded under another client language
        channel = function(c) c.channel = "say" end,
        emote = function(c) c.emote = "BOW" end,
        ping = function(c) c.ping = "attack" end,
        marker = function(c) c.marker = 8 end,
    }
    for what, edit in pairs(edits) do
        local p = preComboProfile()
        edit(p.callouts.c1)
        local before = {}
        for k, v in pairs(p.callouts.c1) do before[k] = v end
        NS.Library.MigrateComboCallouts(p)
        -- red under: an "unedited" test that skips this field
        for k, v in pairs(before) do assertEqual(p.callouts.c1[k], v, what .. ": " .. k) end
        if what ~= "emote" then assertNil(p.callouts.c1.emote, what) end
        assertEqual(p.callouts.c2.emote, "POINT", what .. ": the unedited one still gains")
    end
end)

test("database: [CA-M3-3] step 20: renamed or recolored still gains (F4a); no origin gains nothing", function()
    local NS = T.newAddon()
    local p = preComboProfile()
    p.callouts.c1.name, p.callouts.c1.icon, p.callouts.c1.iconColor = "Hiya", 1234, "ff0000"
    p.callouts.c3 = { name = "Hello", text = "Hello!", channel = "smartGroup" }   -- a copy: no origin
    p.callouts.c4 = { name = "Hs", text = "Healthstone please!", channel = "smartGroup", origin = "bi.group.hs" }
    p.callouts.c5 = "damaged"
    NS.Library.MigrateComboCallouts(p)
    -- red under: name, icon or icon color compared
    assertEqual(p.callouts.c1.emote, "WAVE", "name, icon and icon color are not compared")
    assertEqual(p.callouts.c1.name, "Hiya")
    assertNil(p.callouts.c3.emote, "a copy carries no origin")
    assertNil(p.callouts.c4.emote, "a shipped callout the list does not name")
    assertEqual(p.callouts.c5, "damaged")
end)

test("database: [CA-M3-3] step 20 is safe on nil, empty, unseeded and damaged profiles", function()
    local NS = T.newAddon()
    local M = NS.Library.MigrateComboCallouts
    M(nil) M({}) M("junk")
    local unseeded = preComboProfile()
    unseeded.seeded = nil
    M(unseeded)
    assertNil(unseeded.callouts.c1.emote, "an unprepared profile is left to Prepare")
    for _, field in ipairs({ "groups", "callouts", "nextId" }) do
        local p = preComboProfile()
        p[field] = "damaged"
        M(p)
        assertEqual(p[field], "damaged", field)
        if field ~= "callouts" then assertNil(p.callouts.c1.emote, field .. " damaged: nothing written") end
    end
end)

-- ── step 20 part 2: the two Heal me rows (CA-M3-4, combined actions §8) ──────────────────────

-- A stored profile as builds before step 20 seeded the Dungeon and Raid sets: Dungeon ending on
-- Kick order, Raid's raid list ending on Healthstones before its lead list.
local function preHealProfile()
    return { seeded = true, nextId = 20,
        groups = {
            g1 = { name = "Dungeon", origin = "bi.mplus", callouts = { "c1", "c2" }, when = {} },
            g2 = { name = "Raid", origin = "bi.raid", callouts = { "c3", "c4", "c5" }, when = {} },
        },
        callouts = {
            c1 = { name = "Pulling", text = "Pulling next pack", channel = "smartGroup", origin = "bi.mplus.pull" },
            c2 = { name = "Kick order", text = "Kick order: {rt1} {rt2} {rt3}", channel = "smartGroup",
                origin = "bi.mplus.kicks" },
            c3 = { name = "Healthstones", text = "Healthstones/cauldron down", channel = "raid", origin = "bi.raid.stones" },
            c4 = { name = "Pull in 10", text = "Pull in 10", channel = "smartLead", origin = "bi.raid.pull10" },
            c5 = { name = "Wipe", text = "Wipe it, run back", channel = "smartLead", origin = "bi.raid.wipe" },
        } }
end

local function heldOrigin(p, gid, origin)
    local n = 0
    for _, cid in ipairs(p.groups[gid].callouts) do
        local c = p.callouts[cid]
        if type(c) == "table" and c.origin == origin then n = n + 1 end
    end
    return n
end

test("database: [CA-M3-4] step 20 inserts each Heal me row once, after its predecessor, from the frozen row", function()
    local NS = T.newAddon()
    local BI = NS.BuiltIns
    -- a later change to BuiltIns must not change what step 20 writes
    -- Dungeon's Heal me is retired from the shipped set (owner, 2026-11-14): a decoy stands in for it,
    -- so a step that read BuiltIns would still write the changed values
    local planted = BI.callouts["bi.mplus.healme"] == nil
    if planted then BI.callouts["bi.mplus.healme"] = { text = "Need heals!" } end
    local shipped = BI.callouts["bi.mplus.healme"]
    local fields = { "text", "channel", "emote", "icon", "iconColor" }
    local saved = {}
    for _, f in ipairs(fields) do saved[f] = shipped[f] end
    shipped.text, shipped.channel, shipped.emote = "changed after load", "party", "WAVE"
    shipped.icon, shipped.iconColor = "changed icon", "ff0000"
    local p = preHealProfile()
    NS.Library.MigrateComboCallouts(p)
    for _, f in ipairs(fields) do shipped[f] = saved[f] end
    if planted then BI.callouts["bi.mplus.healme"] = nil end
    -- red under: no part 2 in Lib.MigrateComboCallouts
    local d = p.groups.g1.callouts
    assertEqual(#d, 3, "Dungeon gains one")
    local heal = p.callouts[d[3]]
    assertEqual(heal.origin, "bi.mplus.healme")
    assertEqual(heal.name, "Heal me")
    assertEqual(heal.text, "Need heals!", "the frozen row, not BI at run time")
    assertEqual(heal.channel, "smartGroup", "the frozen channel")
    assertEqual(heal.emote, "HEALME", "the frozen emote")
    assertEqual(heal.icon, NS.Icon("gi:heart-plus"), "the frozen glyph")
    assertEqual(heal.iconColor, "40d040", "the frozen color")
    assertNil(heal.glyph, "glyph is not a stored field")
    assertNil(heal.ping) assertNil(heal.marker)
    local r = p.groups.g2.callouts
    assertEqual(#r, 4, "Raid gains one")
    local rheal = p.callouts[r[2]]
    assertEqual(rheal.origin, "bi.raid.healme", "after Healthstones, before the lead list")
    assertEqual(rheal.text, "Need heals on me!")
    assertEqual(rheal.channel, "raid")
    assertEqual(rheal.emote, "HEALME")
    assertTrue(tonumber(d[3]:sub(2)) >= 20 and tonumber(r[2]:sub(2)) >= 20, "fresh ids above the counter")
    assertTrue(tonumber(d[3]:sub(2)) < tonumber(r[2]:sub(2)), "shipped order: Dungeon first")
    assertTrue(p.nextId > tonumber(r[2]:sub(2)), "the counter moves past both")
    -- idempotent
    NS.Library.MigrateComboCallouts(p)
    assertEqual(#p.groups.g1.callouts, 3)
    assertEqual(#p.groups.g2.callouts, 4)
end)

test("database: [CA-M3-4] step 20 part 2: appended without a predecessor; a renamed or reordered set still gains", function()
    local NS = T.newAddon()
    local p = preHealProfile()
    p.groups.g1.name = "My dungeon"
    p.groups.g1.callouts = { "c2", "c1" }        -- reordered
    p.groups.g2.callouts = { "c4", "c5" }        -- Healthstones removed from the list
    p.callouts.c3 = nil                          -- and deleted
    NS.Library.MigrateComboCallouts(p)
    assertEqual(p.callouts[p.groups.g1.callouts[2]].origin, "bi.mplus.healme", "right after Kick order")
    assertEqual(p.callouts[p.groups.g1.callouts[3]].origin, "bi.mplus.pull")
    assertEqual(#p.groups.g2.callouts, 3)
    assertEqual(p.callouts[p.groups.g2.callouts[3]].origin, "bi.raid.healme", "no predecessor: appended")
    assertNil(p.callouts.c3, "a deleted callout is not brought back")
    assertEqual(heldOrigin(p, "g2", "bi.raid.stones"), 0)
end)

test("database: [CA-M3-4] step 20 part 2: a deleted or duplicated set gains nothing; a held row is not added twice", function()
    local NS = T.newAddon()
    local p = preHealProfile()
    p.groups.g2 = nil                                                -- Raid deleted
    p.groups.g3 = { name = "Dungeon copy", callouts = { "c6" }, when = {} }  -- a copy: no origin
    p.callouts.c6 = { name = "Kick order", text = "x", channel = "smartGroup" }
    p.callouts.c7 = { name = "Heal me", text = "mine", channel = "party", origin = "bi.mplus.healme" }
    p.groups.g1.callouts[#p.groups.g1.callouts + 1] = "c7"          -- the row is held already
    NS.Library.MigrateComboCallouts(p)
    assertEqual(#p.groups.g1.callouts, 3, "held already: nothing added")
    assertEqual(p.callouts.c7.text, "mine")
    assertEqual(#p.groups.g3.callouts, 1, "a copy gains nothing")
    local raid = 0
    for _, c in pairs(p.callouts) do if c.origin == "bi.raid.healme" then raid = raid + 1 end end
    assertEqual(raid, 0, "a deleted set stays deleted")
end)

test("database: [CA-M3-4] step 20 part 2: a stale counter whose fresh id the list holds already adds it once", function()
    local NS = T.newAddon()
    local p = preHealProfile()
    -- nextId 20 is stale: Dungeon's list holds a dangling "c20", and no callout c20 is stored, so the
    -- id step 20 takes for Heal me is one the list holds already
    p.groups.g1.callouts[#p.groups.g1.callouts + 1] = "c20"
    NS.Library.MigrateComboCallouts(p)
    -- red under: placeCalloutAfter without its held-already return
    local n = 0
    for _, cid in ipairs(p.groups.g1.callouts) do if cid == "c20" then n = n + 1 end end
    assertEqual(n, 1, "the list does not gain a second c20")
    assertEqual(#p.groups.g1.callouts, 3)
    assertEqual(p.callouts.c20.origin, "bi.mplus.healme", "the held entry now names the new callout")
end)

test("database: [CA-M3-4] step 20 part 2 skips a damaged group and a dangling or damaged list entry", function()
    local NS = T.newAddon()
    local p = preHealProfile()
    p.groups.g2.callouts = "damaged"
    p.groups.g1.callouts = { "c9", "c1", "c2" }   -- c9 is not stored
    p.callouts.c1 = "damaged"
    NS.Library.MigrateComboCallouts(p)
    assertEqual(p.groups.g2.callouts, "damaged", "a damaged group is skipped")
    local d = p.groups.g1.callouts
    assertEqual(#d, 4)
    assertEqual(d[1] .. "," .. d[2] .. "," .. d[3], "c9,c1,c2")
    assertEqual(p.callouts[d[4]].origin, "bi.mplus.healme", "after Kick order, past the dangling and damaged ids")
end)

-- ── step 20 registered (CA-M3-5) ─────────────────────────────────────────────────────────────

test("database: [CA-M3-5] the runner from 19 runs step 20 on every stored profile once", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    db.sv.profiles.Old = preComboProfile()
    db.sv.profiles.Heal = preHealProfile()
    db.global.schemaVersion = 19
    NS.addon:RunMigrations()
    -- red under: no step 20 in core/Database.lua NS.MIGRATIONS
    assertEqual(db.global.schemaVersion, 26)   -- re-pinned 20 -> 21 by AD-92-QC (step 21), 21 -> 22 by QCS-4, 22 -> 23 by QC-23, 23 -> 24 by R8-QC1, 24 -> 25 by R8-QC2, 25 -> 26 by R8-QC3
    local old, heal = db.sv.profiles.Old, db.sv.profiles.Heal
    assertEqual(old.callouts.c1.emote, "WAVE", "part 1 on a stored profile")
    assertEqual(heal.callouts.c1.emote, "CHARGE", "Pulling next pack gains CHARGE")
    assertEqual(#heal.groups.g1.callouts, 3, "part 2: Dungeon's Heal me")
    assertEqual(#heal.groups.g2.callouts, 4, "part 2: Raid's Heal me")
    db.global.schemaVersion = 19
    NS.addon:RunMigrations()
    assertEqual(#heal.groups.g1.callouts, 3, "a re-stamp adds nothing twice")
    assertEqual(#heal.groups.g2.callouts, 4)
end)

-- ── step 22: global.probes -> global.probe (QCS-4, slash-commands-§2, debug-logging-§15) ──────────

test("database: [QCS-4] NS.MoveProbeStore moves global.probes into global.probe, keeps a client already there, and is idempotent", function()
    local NS = T.newAddon()
    local g = { probes = { retail = { { a = 1 } }, forever = { { b = 2 } } } }
    -- red under: no NS.MoveProbeStore in core/Database.lua
    NS.MoveProbeStore(g)
    assertNil(g.probes, "the old key goes")
    assertEqual(g.probe.retail[1].a, 1, "moved, keyed by client")
    assertEqual(g.probe.forever[1].b, 2)
    local kept = { { new = true } }
    g = { probe = { retail = kept }, probes = { retail = { { old = true } }, forever = { { b = 2 } } } }
    NS.MoveProbeStore(g)
    assertTrue(g.probe.retail == kept, "a client's list already under the new key is kept")
    assertEqual(g.probe.forever[1].b, 2, "a client only the old key had moves")
    assertNil(g.probes)
    NS.MoveProbeStore(g)
    assertTrue(g.probe.retail == kept, "a second run changes nothing")
    assertEqual(#g.probe.forever, 1)
    g = {}
    NS.MoveProbeStore(g)
    assertNil(g.probe, "nothing to move makes nothing")
    g = { probes = "damaged" }
    NS.MoveProbeStore(g)
    assertNil(g.probes, "a damaged old key goes")
    assertNil(g.probe)
end)

test("database: [QCS-4] the runner from 21 runs step 22 once, moving the stored probes", function()
    local NS = T.bootAddon()
    local db = NS.addon.db
    db.global.probe = nil
    db.global.probes = { retail = { { a = 1 } } }
    db.global.schemaVersion = 21
    NS.addon:RunMigrations()
    -- red under: no step 22 in core/Database.lua NS.MIGRATIONS
    assertEqual(db.global.schemaVersion, 26)   -- re-pinned 22 -> 23 by QC-23 (the Raid marks set), 23 -> 24 by R8-QC1 (World markers), 24 -> 25 by R8-QC2, 25 -> 26 by R8-QC3
    assertEqual(NS.SCHEMA_VERSION, 26)   -- re-pinned 23 -> 24 by R8-QC1 (World markers), 24 -> 25 by R8-QC2, 25 -> 26 by R8-QC3
    assertNil(db.global.probes)
    assertEqual(db.global.probe.retail[1].a, 1)
end)
