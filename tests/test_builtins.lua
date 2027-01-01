-- tests/test_builtins.lua — defaults/BuiltIns*.lua (spec §12): integrity and the bake audit.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

local function bi() local NS = T.newAddon() return NS, NS.BuiltIns end

-- The Emotes set's fixture (tests/emote_tokens.lua) and the client this kit profile runs.
local EMOTES = dofile("tests/emote_tokens.lua")
local CLIENT = dofile("tests/_kit/mock_client.lua").current() == "forever" and "forever" or "retail"

-- The client's EMOTEn_TOKEN and EMOTEn_CMD1 globals for the seeded tokens, from the fixture.
local function plantEmotes(NS, env)
    env.MAXEMOTEINDEX = 628
    for token, i in pairs(EMOTES[CLIENT]) do
        env["EMOTE" .. i .. "_TOKEN"], env["EMOTE" .. i .. "_CMD1"] = token, EMOTES.commands[i]
    end
    NS.Emotes.Reset()
end

-- Whether shipped callout `c` draws a raid marker's own art (QC-23): no glyph, a marker texture.
local function markerArt(c)
    return c.glyph == nil and type(c.icon) == "string" and c.icon:find("UI%-RaidTargetingIcon_%d$") ~= nil
end

test("builtins: the expected top-level sets exist in order", function()
    local _, BI = bi()
    assertEqual(BI.order[1], "bi.mplus")
    assertEqual(BI.order[2], "bi.raid")
    assertEqual(BI.order[3], "bi.arena")
    assertEqual(BI.order[4], "bi.world")
    -- red under: no defaults/BuiltIns_Emotes.lua after BuiltIns_World.lua in the TOC (QFE-E3)
    assertEqual(BI.order[5], "bi.emotes", "Emotes after the World set")
    -- A battleground's own set comes before the generic one, so the dial opens into it (D9, phase 4).
    assertEqual(BI.order[6], "bi.bg.ab")
    -- the generic battleground set after every battleground's own, and In Group after it (bg
    -- buttons): in a battleground the map's own set is the first active group (D9)
    -- the library sets after Pings (R8-QC2): Leader tools, Loot and status, Focus and assist; then
    -- Social (R8-QC3)
    local LIB = 4
    assertEqual(BI.order[#BI.order - 4 - LIB], "bi.bg")
    assertEqual(BI.order[#BI.order - 3 - LIB], "bi.group")
    -- red under: no defaults/BuiltIns_Marks.lua after BuiltIns_Group.lua in the TOC (QC-23): a library
    -- set, after the placed sets, so it moves no seeded set's place
    assertEqual(BI.order[#BI.order - 2 - LIB], "bi.marks")
    -- red under: no defaults/BuiltIns_WorldMarks.lua between BuiltIns_Marks.lua and BuiltIns_Pings.lua in
    -- the TOC (R8-QC1), likewise
    assertEqual(BI.order[#BI.order - 1 - LIB], "bi.wmarks")
    -- red under: no defaults/BuiltIns_Pings.lua after BuiltIns_WorldMarks.lua in the TOC (QC-24), likewise
    assertEqual(BI.order[#BI.order - LIB], "bi.pings")
    -- red under: the R8-QC2 and R8-QC3 files missing from the TOC, or out of this order
    assertEqual(table.concat({ BI.order[#BI.order - 3], BI.order[#BI.order - 2], BI.order[#BI.order - 1],
        BI.order[#BI.order] }, ","), "bi.lead,bi.status,bi.focus,bi.social")
    for i = 6, #BI.order - 5 - LIB do assertTrue(BI.order[i]:match("^bi%.bg%.") ~= nil, BI.order[i]) end
    assertTrue(#BI.order >= 20, "generic sets plus one per battleground")
end)

test("builtins: ids are unique, referenced and well formed", function()
    local _, BI = bi()
    local seen = {}
    for id, g in pairs(BI.groups) do
        assertTrue(id:match("^bi%.[%w%.]+$") ~= nil, "group id " .. id)
        for _, cid in ipairs(g.callouts or {}) do
            assertTrue(BI.callouts[cid] ~= nil, id .. " -> " .. cid)
            assertTrue(not seen[cid], "callout in two groups: " .. cid)
            seen[cid] = true
        end
        for _, child in ipairs(g.children or {}) do
            assertEqual(BI.groups[child].parent, id, "parent of " .. child)
        end
    end
    for cid in pairs(BI.callouts) do assertTrue(seen[cid], "orphan callout " .. cid) end
end)

test("builtins: only top-level groups are in the order, and every top-level group is", function()
    local _, BI = bi()
    local inOrder = {}
    for _, id in ipairs(BI.order) do inOrder[id] = true assertTrue(BI.groups[id].parent == nil, id) end
    for id, g in pairs(BI.groups) do if g.parent == nil then assertTrue(inOrder[id], "missing " .. id) end end
end)

test("builtins: node sets nest one level", function()
    local _, BI = bi()
    local ab = BI.groups["bi.bg.ab"]
    assertNil(ab.openInto, "no group carries the retired Open into (dial rework)")
    assertEqual(#ab.children, 5)
    assertTrue(#ab.callouts >= 4, "and map-wide callouts of its own")
    local stables = BI.groups[ab.children[1]]
    assertEqual(#stables.callouts, 4)
    assertEqual(BI.callouts[stables.callouts[3]].text, "INC Stables")
end)

test("builtins: bake audit, every callout bakes under its set's snapshot", function()
    local NS, env = T.newAddon()
    local BI = NS.BuiltIns
    plantEmotes(NS, env)
    local function topOf(id) local g = BI.groups[id] while g.parent do id = g.parent g = BI.groups[id] end return id end
    for gid, g in pairs(BI.groups) do
        local snap = BI.SNAPSHOTS[topOf(gid)]
        assertTrue(snap ~= nil, "snapshot for " .. topOf(gid))
        for _, cid in ipairs(g.callouts or {}) do
            local c = BI.callouts[cid]
            -- the Line (or a game emote), where the callout has one: a marker-only callout (QC-23) has neither
            if NS.Bake.HasLine(c) or c.emote then
                local line, reason, info = NS.Bake.Bake(c, snap, { ctx = { me = "Samplehunter" } })
                assertTrue(line ~= nil, cid .. ": " .. tostring(reason))
                assertTrue(info.length <= 255, cid .. " length")
                assertTrue(#(info.unknown or {}) == 0, cid .. " unknown token")
                assertTrue(info.lock == nil, cid .. " locked under its own snapshot: " .. tostring(info.lock))
            end
            -- every action, not only the Line (CA-M3-1): an emote beside a line bakes, fits, and is
            -- not padlocked under its own set's snapshot
            local _, why, all = NS.Bake.BakeActions(BI.callouts[cid], snap, { ctx = { me = "Samplehunter" } })
            assertTrue(#all.baked == #all.actions, cid .. ": an action skipped: " .. tostring(why))
            assertTrue(all.total <= NS.Bake.MAX_MACRO, cid .. " macro length")
            for _, a in ipairs(all.baked) do
                assertTrue(a.lock == nil, cid .. " " .. a.kind .. " locked: " .. tostring(a.lock))
            end
        end
    end
end)

test("builtins: battlegrounds use smart group; arena uses party; raid lead uses smart lead", function()
    local _, BI = bi()
    for cid, c in pairs(BI.callouts) do
        if cid:match("^bi%.bg") then assertEqual(c.channel, "smartGroup", cid) end
        if cid:match("^bi%.arena") then assertEqual(c.channel, "party", cid) end
    end
    assertEqual(BI.callouts["bi.raid.pull10"].channel, "smartLead")
end)

test("builtins: [phase 5] the node sets, Deepwind Gorge's five nodes included; no node carries a wind", function()
    local _, BI = bi()
    local sets = 0
    for _, gid in ipairs(BI.order) do
        local def = BI.groups[gid]
        if def.children then
            sets = sets + 1
            for _, child in ipairs(def.children) do
                -- red under: a node row keeping its compass wind (retired 2026-10-25)
                assertNil(BI.groups[child].compass, child)
            end
        end
    end
    -- the five node sets, the seven with objectives (bg subgroups), Silvershard Mines and Temple of
    -- Kotmogu (bg buttons)
    assertEqual(sets, 14)
    assertEqual(#BI.groups["bi.bg.dwg"].children, 5)
    assertEqual(BI.callouts["bi.bg.dwg.shrine.inc"].text, "INC Shrine")
end)

test("builtins: [B7] every callout ships a catalog glyph, with a color only where it is a glyph", function()
    local NS, BI = bi()
    local Lib = NS.Library
    for cid, c in pairs(BI.callouts) do
      -- a raid marker's own art (QC-23, BI.Callout's `texture`) is the one icon that is not a glyph
      if not markerArt(c) then
        -- red under: a callout row without its glyph name in defaults/BuiltIns_*.lua
        assertTrue(type(c.glyph) == "string", cid .. " names a glyph")
        assertTrue(NS.Icon(c.glyph) ~= nil, cid .. ": the vendored catalog carries " .. tostring(c.glyph))
        assertEqual(c.icon, NS.Icon(c.glyph), cid .. " stores the glyph's path")
        assertEqual(Lib.IsGlyph(c.icon), c.glyph, cid .. " reads back as its glyph")
        assertTrue(Lib.ValidIconColor(c.iconColor), cid .. " color")
      end
    end
    assertEqual(BI.callouts["bi.arena.kill"].iconColor, "ff4040", "a kill is red")
    assertEqual(BI.callouts["bi.bg.ab.stables.clear"].iconColor, "40d040", "a node clear is green")
    assertEqual(BI.callouts["bi.mplus.lust"].glyph, "gi:enrage")
end)

test("builtins: [B7] the generic dungeon set is Dungeon, active in a dungeon and in M+", function()
    local _, BI = bi()
    local g = BI.groups["bi.mplus"]
    assertEqual(g.name, "Dungeon")
    assertTrue(g.when.content.dungeon and g.when.content.mythicPlus)
end)

-- The white the glyphs draw when no color is set; a set must not be all of it.
local WHITE = "ffffff"

test("builtins: [polish] Solo is a solo open-world set: sightings on General (/1), asks on Say", function()
    local NS, BI = bi()
    local g = BI.groups["bi.world"]
    -- red under: no defaults/BuiltIns_World.lua
    assertTrue(g ~= nil, "the set exists")
    assertEqual(g.name, "Solo")
    assertTrue(g.when.content.openWorld and g.when.group.solo, "World, Solo")
    assertTrue(#g.callouts >= 7, "about seven callouts")
    -- the sightings on General (owner, 2026-10-23), the asks on Say (owner, 2026-11-14)
    local want = { rare = "general", elite = "general", boss = "general", event = "general",
        quest = "say", invite = "say", thanks = "say" }
    local order = {}
    for _, cid in ipairs(g.callouts) do
        local short = cid:match("^bi%.world%.(.+)$")
        order[#order + 1] = short
        assertEqual(BI.callouts[cid].channel, want[short], cid)
    end
    assertEqual(table.concat(order, ","), "rare,elite,boss,event,quest,invite,thanks")
    assertEqual(BI.SNAPSHOTS["bi.world"].content, "openWorld", "the bake audit checks it solo")
    assertEqual(BI.SNAPSHOTS["bi.world"].group, "solo")
    assertTrue(BI.SNAPSHOTS["bi.world"].general, "the bake audit has channel 1 joined")
    local line = NS.Bake.Bake(BI.callouts["bi.world.boss"], BI.SNAPSHOTS["bi.world"], { ctx = {} })
    assertTrue(line:find("^/1 World boss up: "), line)
    local off = { content = "openWorld", group = "solo", instanceGroup = false, lockdown = {} }
    line = NS.Bake.Bake(BI.callouts["bi.world.boss"], off, { ctx = {} })
    assertTrue(line:find("^/s World boss up: "), "Say when channel 1 is not joined: " .. line)
    assertEqual(NS.Bake.Bake(BI.callouts["bi.world.thanks"], BI.SNAPSHOTS["bi.world"], { ctx = {} }),
        "/s Thanks for the help!", "an ask is on Say")
end)

test("builtins: [QF-05] Solo's place lines carry {coordinates}", function()
    local _, BI = bi()
    -- red under: the Solo texts without @ {coordinates} (owner, 2026-10-23: "{target} @ {coordinates}")
    assertEqual(BI.callouts["bi.world.rare"].text, "Rare spotted: {target} @ {coordinates}")
    assertEqual(BI.callouts["bi.world.elite"].text, "Can anyone help with this elite? {target} @ {coordinates}")
    assertEqual(BI.callouts["bi.world.boss"].text, "World boss up: {target} @ {coordinates}")
    assertEqual(BI.callouts["bi.world.event"].text, "World event starting @ {coordinates}, come join")
    assertEqual(BI.callouts["bi.world.quest"].text, "Anyone want to group up for this quest?", "no fixed place")
end)

test("builtins: [QF-05] the owner's edits are the shipped look, with no schema step", function()
    local NS, BI = bi()
    -- red under: Pulling not yellow, Hello still gold (owner's SavedVariables, 2026-10-23 and 2026-11-14)
    assertEqual(BI.COLOR.yellow, "fff468")
    assertEqual(BI.COLOR.sky, "3fc7eb")
    assertEqual(BI.COLOR.amber, "ff7c0a")
    assertEqual(BI.callouts["bi.mplus.pull"].iconColor, "fff468")
    assertEqual(BI.callouts["bi.group.hello"].iconColor, "3fc7eb")
    assertEqual(BI.callouts["bi.group.hello"].text, "Hello!", "the owner's exception: not Hello there!")
    -- red under: no bi.group.stone in defaults/BuiltIns_Group.lua
    local stone = BI.callouts["bi.group.stone"]
    assertTrue(stone ~= nil, "At Stone is shipped")
    assertEqual(stone.channel, "smartGroup")
    assertEqual(stone.glyph, "gi:tombstone-sbed")
    assertEqual(stone.iconColor, "ff7c0a")
    assertEqual(BI.groups["bi.group"].callouts[2], "bi.group.stone", "2nd in In Group")
    -- red under: a migration step added for these prebuilt changes (D4c: no migration). Step 10 is
    -- QC-03's reset onto the skin and step 11 the Font flags' move to From skin (LibKa0s v1.82.0);
    -- neither touches a prebuilt, nor does step 18, the Friz move (R3-FRIZ), nor step 19, which only
    -- adds the new Emotes set (QFE-E3). Step 20 does touch prebuilts (combined actions §8): it gives
    -- unedited shipped callouts their emote and adds the two Heal me rows, not these colors or At Stone.
    -- Step 21 (AD-92-QC) moves only a dial's tooltip side and offset, step 22 (QCS-4) only the probe
    -- store's name. Step 23 (QC-23) only seeds the new Raid marks set into the library, and step 24
    -- (R8-QC1) the World markers set. Re-pinned 20 -> 21 -> 22 -> 23 -> 24.
    assertEqual(NS.MIGRATIONS[#NS.MIGRATIONS].to, 26)   -- 24 -> 25 by R8-QC2 (the macro sets), 25 -> 26 by R8-QC3
end)

test("builtins: [polish] every battleground node set has map-wide callouts of its own", function()
    local _, BI = bi()
    for _, key in ipairs({ "ab", "eots", "bfg", "dwg", "ioc" }) do
        local g = BI.groups["bi.bg." .. key]
        -- red under: a node set with no `callouts` rows in defaults/BuiltIns_Battlegrounds.lua
        assertTrue(#g.callouts >= 4 and #g.callouts <= 6, key .. " has four to six")
        for _, cid in ipairs(g.callouts) do assertEqual(BI.callouts[cid].channel, "smartGroup", cid) end
    end
    assertEqual(BI.callouts["bi.bg.ioc.siege"].text, "Escort our siege engine")
end)

test("builtins: [polish] every callout icon has a color, and no group is white only", function()
    local _, BI = bi()
    for cid, c in pairs(BI.callouts) do
        -- red under: a callout row without its color in defaults/BuiltIns_*.lua (a raid marker's own
        -- art is drawn untinted, QC-23)
        if not markerArt(c) then assertTrue(type(c.iconColor) == "string", cid .. " has a color") end
    end
    for gid, g in pairs(BI.groups) do
        local colors, n, art = {}, 0, 0
        for _, cid in ipairs(g.callouts) do
            local color = BI.callouts[cid].iconColor
            if markerArt(BI.callouts[cid]) then
                art = art + 1
            elseif not colors[color] then
                colors[color], n = true, n + 1
            end
        end
        if #g.callouts - art > 1 then
            assertTrue(n >= 2, gid .. " uses more than one color")
            assertTrue(not (n == 1 and colors[WHITE]), gid .. " is not white only")
        end
    end
    assertEqual(BI.callouts["bi.mplus.pull"].iconColor, BI.COLOR.yellow, "the owner's pull (2026-11-14)")
    assertEqual(BI.callouts["bi.raid.stack"].iconColor, BI.COLOR.cyan, "the owner's stack (2026-11-14)")
end)

test("builtins: [polish] every group has a colored catalog glyph for its icon", function()
    local NS, BI = bi()
    local Lib = NS.Library
    for gid, g in pairs(BI.groups) do
        -- red under: a group declared without `glyph` in defaults/BuiltIns_*.lua
        assertTrue(type(g.glyph) == "string", gid .. " names a glyph")
        assertTrue(NS.Icon(g.glyph) ~= nil, gid .. ": the vendored catalog carries " .. tostring(g.glyph))
        assertEqual(g.icon, NS.Icon(g.glyph), gid .. " stores the glyph's path")
        assertEqual(Lib.IsGlyph(g.icon), g.glyph, gid .. " reads back as its glyph")
        assertTrue(type(g.iconColor) == "string" and Lib.ValidIconColor(g.iconColor), gid .. " color")
    end
    assertEqual(BI.groups["bi.bg.bfg.lighthouse"].glyph, "gi:lighthouse", "a node's icon is its name")
    assertEqual(BI.groups["bi.world"].glyph, "gi:world")
end)

-- ── battleground sub-groups (2026-10-20) ─────────────────────────────────────────────────────

local function childNames(BI, gid)
    local out = {}
    for i, child in ipairs(BI.groups[gid].children or {}) do out[i] = BI.groups[child].name end
    return table.concat(out, ",")
end

test("builtins: [bg subgroups] Alterac Valley has every general, captain, bunker, tower and graveyard, north to south", function()
    local _, BI = bi()
    local av = BI.groups["bi.bg.av"]
    -- red under: Alterac Valley declared flat in defaults/BuiltIns_Battlegrounds.lua
    assertEqual(#(av.children or {}), 19)
    assertEqual(childNames(BI, "bi.bg.av"), "Vanndar,DB North Bunker,Stormpike GY,Aid Station,DB South Bunker,"
        .. "Icewing Bunker,Stonehearth GY,Balinda,Stonehearth Bunker,Snowfall GY,Iceblood GY,Galvangar,"
        .. "Iceblood Tower,Tower Point,Frostwolf GY,FW West Tower,FW East Tower,Relief Hut,Drek'Thar")
    for _, child in ipairs(av.children) do
        local g = BI.groups[child]
        assertEqual(#g.callouts, 2, child .. " has exactly two")
        local attack, defend = BI.callouts[g.callouts[1]], BI.callouts[g.callouts[2]]
        assertEqual(attack.name .. "/" .. defend.name, "Attack/Defend", child)
        assertTrue(attack.text:match("^Attack %S") ~= nil and defend.text:match("^Defend %S") ~= nil, child)
        assertEqual(attack.text:sub(8), defend.text:sub(8), child .. " names one objective")
    end
    assertEqual(BI.callouts["bi.bg.av.ibtower.attack"].text, "Attack Iceblood Tower")
    assertEqual(BI.callouts["bi.bg.av.wfw.defend"].text, "Defend West Frostwolf Tower", "the message names it in full")
    assertEqual(BI.callouts["bi.bg.av.drekthar.attack"].text, "Attack Drek'Thar")
    assertEqual(BI.callouts["bi.bg.av.balinda.defend"].text, "Defend Balinda Stonehearth")
    assertEqual(BI.callouts["bi.bg.av.general"].text, "Defend our general", "the map-wide callouts stay")
end)

test("builtins: [bg subgroups] Isle of Conquest gains Our base and Enemy base beside its five nodes", function()
    local _, BI = bi()
    -- red under: no base children on Isle of Conquest in defaults/BuiltIns_Battlegrounds.lua
    assertEqual(childNames(BI, "bi.bg.ioc"), "Docks,Hangar,Workshop,Quarry,Refinery,Our base,Enemy base")
    local function texts(gid)
        local out = {}
        for i, cid in ipairs(BI.groups[gid].callouts) do out[i] = BI.callouts[cid].text end
        return table.concat(out, "|")
    end
    assertEqual(texts("bi.bg.ioc.base"), "Fight at our base|Defend our base|INC our base|Our base is clear")
    assertEqual(texts("bi.bg.ioc.enemybase"),
        "Attack the enemy base|Hold the enemy base|INC at the enemy base|The enemy base is clear")
end)

test("builtins: [bg subgroups] the flag maps, Wintergrasp, Ashran, Deephaul Ravine and Seething Shore have objective children", function()
    local _, BI = bi()
    local want = {
        ["bi.bg.wsg"] = "Our flag,Enemy flag,Our FC,Midfield",
        ["bi.bg.tp"] = "Our flag,Enemy flag,Our FC,Bridge",
        ["bi.bg.wg"] = "Fortress,Broken Temple,Sunken Ring,Westspark,Eastspark,Towers",
        ["bi.bg.ashran"] = "Road of Glory,Our base,Enemy base,Events,Bosses",
        ["bi.bg.dhr"] = "Crystal,Carts",
        ["bi.bg.ss"] = "Azerite node,New nodes",
    }
    for gid, names in pairs(want) do
        -- red under: a set left flat in defaults/BuiltIns_Battlegrounds.lua
        assertEqual(childNames(BI, gid), names, gid)
        assertTrue(#BI.groups[gid].callouts >= 3, gid .. " keeps its map-wide callouts")
        for _, child in ipairs(BI.groups[gid].children) do
            local n = #BI.groups[child].callouts
            assertTrue(n >= 2 and n <= 6, child .. " has two to six callouts")
        end
    end
    assertEqual(BI.callouts["bi.bg.wsg.ourflag.inc"].text, "INC our flag room")
    assertEqual(BI.callouts["bi.bg.tp.mid.inc"].text, "INC bridge")
    assertEqual(BI.callouts["bi.bg.wg.westspark.attack"].text, "Attack Westspark")
end)

test("builtins: [bg subgroups] no callout names a faction", function()
    local _, BI = bi()
    for cid, c in pairs(BI.callouts) do
        if cid:match("^bi%.bg") then
            -- red under: a callout reading "Alliance" or "Horde" in defaults/BuiltIns_Battlegrounds.lua
            assertTrue(not (c.text:find("Alliance") or c.text:find("Horde")), cid .. " is faction neutral")
        end
    end
end)

-- ── bg buttons (2026-10-20): Attack, Defend, INC and Clear on every base-capture node ─────────

-- A group's callouts as "name=text" pairs, joined.
local function rows(BI, gid)
    local out = {}
    for i, cid in ipairs(BI.groups[gid].callouts) do
        local c = BI.callouts[cid]
        out[i] = c.name .. "=" .. c.text
    end
    return table.concat(out, "|")
end

test("builtins: [bg buttons] every base-capture node has Attack, Defend, INC and Clear, as Wintergrasp's workshops do", function()
    local _, BI = bi()
    for _, key in ipairs({ "ab", "eots", "bfg", "dwg", "ioc" }) do
        for _, child in ipairs(BI.groups["bi.bg." .. key].children) do
            local g = BI.groups[child]
            -- red under: a node still on the INC 1/2/3/Many/Clear/Help rows in defaults/BuiltIns_Battlegrounds.lua
            assertEqual(#g.callouts, 4, child .. " has exactly four")
            local want = { attack = "gi:crossed-swords", defend = "gi:checked-shield", inc = "gi:charging",
                clear = "gi:check-mark" }
            for i, short in ipairs({ "attack", "defend", "inc", "clear" }) do
                assertEqual(g.callouts[i], child .. "." .. short, child)
                assertEqual(BI.callouts[g.callouts[i]].glyph, want[short], child .. " " .. short)
            end
        end
    end
    assertEqual(rows(BI, "bi.bg.ab.lumbermill"),
        "Attack=Attack Lumber Mill|Defend=Defend Lumber Mill|INC=INC Lumber Mill|Clear=Lumber Mill is clear")
    assertEqual(rows(BI, "bi.bg.eots.flag"),
        "Take flag=Take the flag|Defend flag=Defend the flag|INC=INC the flag|Clear=The flag is clear")
    assertEqual(BI.callouts["bi.bg.wg.eastspark.clear"].text, "Eastspark is clear", "Wintergrasp shares the template")
    -- red under: Attack red and Defend blue, which read as Horde and Alliance beside the locations
    assertEqual(BI.callouts["bi.bg.ab.farm.attack"].iconColor, BI.COLOR.crimson)
    assertEqual(BI.callouts["bi.bg.ab.farm.defend"].iconColor, BI.COLOR.cyan)
    assertEqual(BI.callouts["bi.bg.ab.farm.inc"].iconColor, BI.COLOR.orange)
    assertEqual(BI.callouts["bi.bg.ab.farm.clear"].iconColor, BI.COLOR.green)
    assertEqual(BI.callouts["bi.bg.ab.hold"].text, "Hold what we have, defend our bases", "the map-wide callouts stay")
end)

test("builtins: [bg buttons] Silvershard Mines has its three tracks and the switches, each with four", function()
    local _, BI = bi()
    -- red under: Silvershard Mines left flat in defaults/BuiltIns_Battlegrounds.lua
    assertEqual(childNames(BI, "bi.bg.ssm"), "Lava track,Water track,North track,Switches")
    assertEqual(rows(BI, "bi.bg.ssm.lava"), "Contest=Contest their cart on the lava track|"
        .. "Escort=Escort our cart on the lava track|INC=INC on the lava track|Clear=Clear on the lava track")
    assertEqual(rows(BI, "bi.bg.ssm.switch"), "Flip switch=Flip the track switch|Hold switch=Hold the track switch|"
        .. "INC=INC at the track switch|Clear=The track switch is clear")
    assertEqual(BI.callouts["bi.bg.ssm.escort"].text, "Escort the cart", "the map-wide callouts stay")
end)

test("builtins: [bg buttons] Temple of Kotmogu has its four orbs and the center", function()
    local NS, BI = bi()
    -- red under: Temple of Kotmogu left flat in defaults/BuiltIns_Battlegrounds.lua
    assertEqual(childNames(BI, "bi.bg.tok"), "Orange orb,Blue orb,Green orb,Purple orb,Center")
    assertEqual(rows(BI, "bi.bg.tok.blue"), "Take orb=Take the blue orb|Peel=Peel for our blue orb carrier|"
        .. "Kill carrier=Kill their blue orb carrier {target}|Heals=Our blue orb carrier needs heals")
    assertEqual(rows(BI, "bi.bg.tok.center"), "Go center=Bring the orbs to the center|Hold center=Hold the center|"
        .. "INC=INC center|Clear=The center is clear")
    for _, color in ipairs({ "orange", "blue", "green", "purple" }) do
        assertEqual(BI.groups["bi.bg.tok." .. color].iconColor, BI.COLOR[color], color .. " orb draws its color")
    end
    -- the {target} a row's %s fill leaves for the bake
    local line = NS.Bake.Bake(BI.callouts["bi.bg.tok.green.kill"], BI.SNAPSHOTS["bi.bg.tok"],
        { ctx = { target = "Samplehunter" } })
    assertTrue(line:find("Kill their green orb carrier", 1, true) ~= nil, line)
    assertEqual(BI.callouts["bi.bg.tok.mid"].text, "Orbs to the middle", "the map-wide callouts stay")
end)

test("builtins: no shipped callout types a raw %t or %f: each uses the {target} / {focus} chip", function()
    local _, BI = bi()
    local raw = {}
    for cid, c in pairs(BI.callouts) do
        -- red under: a shipped text with a typed %t (owner, 2026-10-22: {target})
        if c.text:find("%%[tf]") then raw[#raw + 1] = cid end
    end
    table.sort(raw)
    assertEqual(table.concat(raw, ","), "", "every target token is the chip")
end)

test("builtins: [bg buttons] In Group is a party, raid and instance group set of short smart-group lines", function()
    local NS, BI = bi()
    local g = BI.groups["bi.group"]
    -- red under: no defaults/BuiltIns_Group.lua (or no TOC line for it)
    assertTrue(g ~= nil, "the set exists")
    assertEqual(g.name, "In Group")
    assertTrue(g.when.group.party and g.when.group.raid and g.when.group.instance, "Party, Raid, Instance group")
    assertNil(g.when.group.solo)
    assertNil(g.when.content, "no content condition")
    assertEqual(rows(BI, "bi.group"), "Hello=Hello!|At Stone=At stone, WM off.|Summon=Summon please!|Buffs please=Buffs please!|"
        .. "Food please=Food please!|Healthstone=Healthstone please!|tyff=tyff|brb=brb|Ready=Ready|GLHF=GLHF!|ggty=ggty|ggnt=ggnt")
    for _, cid in ipairs(g.callouts) do assertEqual(BI.callouts[cid].channel, "smartGroup", cid) end
    assertEqual(g.glyph, "ph:users-three")
    local snap = BI.SNAPSHOTS["bi.group"]
    assertEqual(snap.group, "party", "the bake audit checks it in a party")
    assertEqual(NS.Bake.Bake(BI.callouts["bi.group.glhf"], snap, { ctx = {} }), "/p GLHF!")
    -- active in a party, a raid and a battleground's instance group; not solo
    local R = NS.Resolver
    assertTrue(R.Matches(g.when, { group = "party" }))
    assertTrue(R.Matches(g.when, { group = "raid" }))
    assertTrue(R.Matches(g.when, { group = "raid", instanceGroup = true, content = "battleground" }))
    assertTrue(not R.Matches(g.when, { group = "solo" }), "not solo")
end)

test("builtins: a faction-themed battleground's locations take the faction's color, neutral ones gold", function()
    local _, BI = bi()
    local C = BI.COLOR
    assertEqual(C.alliance, "2aa2ff")
    assertEqual(C.horde, "ff4040")
    assertEqual(C.neutral, "ffd100")
    local function color(id) return BI.groups[id].iconColor end
    local want = {
        alliance = { "vanndar", "balinda", "dbnorth", "dbsouth", "icewing", "shbunker", "spgy", "shgy", "aidstation" },
        horde = { "drekthar", "galvangar", "ibtower", "towerpoint", "wfw", "efw", "ibgy", "fwgy", "reliefhut" },
        neutral = { "snowfall" },
    }
    local n = 0
    for side, keys in pairs(want) do
        for _, key in ipairs(keys) do
            n = n + 1
            -- red under: an Alterac Valley location left white or green
            assertEqual(color("bi.bg.av." .. key), C[side], key)
        end
    end
    assertEqual(n, #BI.groups["bi.bg.av"].children, "every Alterac Valley location is themed")
    assertEqual(color("bi.bg.eots.draenei"), C.alliance)
    assertEqual(color("bi.bg.eots.bloodelf"), C.horde)
    assertEqual(color("bi.bg.eots.felreaver"), C.horde, "Horde-owned")
    assertEqual(color("bi.bg.eots.magetower"), C.alliance, "Alliance-owned")
    assertEqual(color("bi.bg.ashran.glory"), C.neutral)
    -- the actions under a location keep their own tints
    assertEqual(BI.callouts["bi.bg.av.dbnorth.attack"].iconColor, C.crimson)
    assertEqual(BI.callouts["bi.bg.av.dbnorth.defend"].iconColor, C.cyan)
end)

test("builtins: a neutral battleground's locations take a color for what they are, never white", function()
    local _, BI = bi()
    local C = BI.COLOR
    local function color(id) return BI.groups[id].iconColor end
    assertEqual(color("bi.bg.ab.stables"), C.brown, "a horse")
    assertEqual(color("bi.bg.dwg.quarry"), C.stone)
    assertEqual(color("bi.bg.ioc.quarry"), C.stone)
    assertEqual(color("bi.bg.ioc.hangar"), C.sky, "an airplane")
    assertEqual(color("bi.bg.wsg.mid"), C.brown, "a road")
    assertEqual(color("bi.bg.tp.mid"), C.stone, "a stone bridge")
    for id, g in pairs(BI.groups) do
        -- red under: any battleground location shipped white
        if id:match("^bi%.bg%.") then assertTrue(g.iconColor ~= C.white, id) end
    end
    for id, c in pairs(BI.callouts) do
        if id:match("^bi%.bg%.") then assertTrue(c.iconColor ~= C.white, id) end
    end
end)

-- ── the Emotes set (QFE-E3, QuickComms#15, design 5.3) ──────────────────────────────────────

-- The seed, voice then social (design 5.3), by token.
local VOICE = { "INCOMING", "CHARGE", "ATTACKMYTARGET", "OPENFIRE", "OOM", "HEALME", "HELPME", "FLEE", "WAIT",
    "FOLLOW" }
local SOCIAL = { "WAVE", "HELLO", "THANK", "CHEER", "BOW", "POINT", "DANCE", "READY", "LAUGH", "BYE" }

test("builtins: [QFE-E3] Emotes is an open-world set of game emotes, voice then social, no text", function()
    local _, BI = bi()
    local g = BI.groups["bi.emotes"]
    -- red under: no defaults/BuiltIns_Emotes.lua
    assertTrue(g ~= nil, "the set exists")
    assertEqual(g.name, "Emotes")
    assertTrue(g.when.content.openWorld, "the open world")
    assertNil(g.when.group, "in any group size")
    assertEqual(#g.callouts, #VOICE + #SOCIAL)
    for n, cid in ipairs(g.callouts) do
        local c = BI.callouts[cid]
        assertEqual(c.emote, n <= #VOICE and VOICE[n] or SOCIAL[n - #VOICE], cid)
        assertEqual(c.channel, "gameEmote", cid)
        assertEqual(c.text, "", cid .. ": one action, no text (R7)")
    end
end)

test("builtins: [QFE-E3] every seeded emote token exists on both clients; the voice ones are speech emotes", function()
    local _, BI = bi()
    local speech = {}
    for _, token in ipairs(EMOTES.speech) do speech[token] = true end
    for n, cid in ipairs(BI.groups["bi.emotes"].callouts) do
        if n <= #VOICE then assertTrue(speech[BI.callouts[cid].emote], cid .. " plays a voice line") end
    end
    -- every shipped emote, the Emotes set's and those beside a line (CA-M3-1, spec §8)
    local n = 0
    for cid, c in pairs(BI.callouts) do
        local token = c.emote
        if token then
            n = n + 1
            -- red under: a token only one client's ChatEmoteConstants.lua has (ATTACKTARGET, LOL)
            assertTrue(EMOTES.retail[token] ~= nil, cid .. " " .. token .. " on Retail")
            assertTrue(EMOTES.forever[token] ~= nil, cid .. " " .. token .. " on WoW Forever")
            assertEqual(EMOTES.retail[token], EMOTES.forever[token], token .. " at the same index")
        end
    end
    assertTrue(n > #VOICE + #SOCIAL, "the emotes beside a line are checked too")
end)

-- The set a shipped group sits under, and its snapshot.
local function topOf(BI, id) local g = BI.groups[id] while g.parent do id = g.parent g = BI.groups[id] end return id end

test("builtins: [QFE-E3] each seeded emote bakes to the client's own command", function()
    local NS, env = T.newAddon()
    plantEmotes(NS, env)
    local BI, snap = NS.BuiltIns, NS.BuiltIns.SNAPSHOTS["bi.emotes"]
    for _, cid in ipairs(BI.groups["bi.emotes"].callouts) do
        local c = BI.callouts[cid]
        local line = NS.Bake.Bake(c, snap, { ctx = {} })
        assertEqual(line, EMOTES.commands[EMOTES[CLIENT][c.emote]], cid)
    end
    -- and every emote beside a line, as its own action under its set's snapshot (CA-M3-1)
    for gid, g in pairs(BI.groups) do
        for _, cid in ipairs(g.callouts or {}) do
            local c = BI.callouts[cid]
            if c.emote then
                local _, _, info = NS.Bake.BakeActions(c, BI.SNAPSHOTS[topOf(BI, gid)], { ctx = {} })
                local emote
                for _, a in ipairs(info.actions) do if a.kind == "emote" then emote = a end end
                assertTrue(emote ~= nil, cid .. " has an emote action")
                assertEqual(emote.line, EMOTES.commands[EMOTES[CLIENT][c.emote]], cid)
            end
        end
    end
    assertEqual(NS.Bake.Bake(BI.callouts["bi.emotes.oom"], snap, { ctx = {} }), "/oom")
    assertEqual(NS.Bake.Bake(BI.callouts["bi.emotes.follow"], snap, { ctx = {} }), "/followme", "FOLLOW's own first command")
end)

test("builtins: [QFE-E3] a fresh profile seeds Emotes after Solo; Restore built-in groups brings it back", function()
    local NS = T.enableAddon()
    local p, Lib = NS.db.profile, NS.Library
    local id, world = T.seeded(NS, "bi.emotes"), T.seeded(NS, "bi.world")
    assertTrue(id ~= nil, "seeded")
    local list = p.pads[p.padOrder[1]].groups
    local at, worldAt
    for i, gid in ipairs(list) do
        if gid == id then at = i elseif gid == world then worldAt = i end
    end
    assertEqual(at, worldAt + 1, "right after the World set on the pad")
    assertEqual(p.callouts[p.groups[id].callouts[1]].emote, "INCOMING", "the callout keeps its token")
    assertTrue(Lib.DeleteGroup(id))
    Lib.Prepare()
    assertNil(T.seeded(NS, "bi.emotes"), "deleted stays deleted")
    local n = Lib.RestoreBuiltins()
    -- red under: Restore walking a list that leaves bi.emotes out
    assertEqual(n.groups, 1, "the one set back")
    local back = T.seeded(NS, "bi.emotes")
    assertTrue(back ~= nil, "back")
    assertEqual(#p.groups[back].callouts, #VOICE + #SOCIAL, "with every callout")
    assertEqual(p.callouts[p.groups[back].callouts[#VOICE + #SOCIAL]].emote, "BYE")
end)

-- ── extra action fields and the integrity row (CA-M1-6, spec §2) ──────────────────────────────

-- One line per shipped callout of `prefix`, every field in key order, for a byte-for-byte pin.
local function fingerprint(BI, prefix)
    local ids = {}
    for id in pairs(BI.callouts) do if id:sub(1, #prefix) == prefix then ids[#ids + 1] = id end end
    table.sort(ids)
    local lines = {}
    for _, id in ipairs(ids) do
        local c, keys = BI.callouts[id], {}
        for k in pairs(c) do keys[#keys + 1] = k end
        table.sort(keys)
        local parts = { id }
        for _, k in ipairs(keys) do parts[#parts + 1] = k .. "=" .. tostring(c[k]) end
        lines[#lines + 1] = table.concat(parts, ";")
    end
    local text = table.concat(lines, "\n")
    local a, b = 1, 0
    for i = 1, #text do a = (a + text:byte(i)) % 65521; b = (b + a) % 65521 end
    return #ids, #text, b * 65536 + a
end

test("builtins: [CA-M1-6] BI.Callout takes extra action fields, and BI.Callouts rows take them as r[6]", function()
    local _, BI = bi()
    -- red under: BI.Callout without its `extra` argument
    local id = BI.Callout("bi.test", "ping", "Ping", "", "gameEmote", nil, nil, { ping = "attack", marker = 8 })
    assertEqual(BI.callouts[id].ping, "attack")
    assertEqual(BI.callouts[id].marker, 8)
    local ids = BI.Callouts("bi.test", "gameEmote", { { "wave", "Wave", "", nil, nil, { emote = "WAVE" } } })
    assertEqual(BI.callouts[ids[1]].emote, "WAVE")
    assertNil(BI.callouts[ids[1]].extra, "the fields, not the table")
    BI.callouts[id], BI.callouts[ids[1]] = nil, nil
end)

test("builtins: [CA-M1-6] the Emotes set's data is as it shipped", function()
    local _, BI = bi()
    local n, len, sum = fingerprint(BI, "bi.emotes.")
    -- red under: any change to a shipped emote callout's fields (the move to `extra` changes none)
    -- Taken before the move, on both kit profiles (the icon paths are one catalog's).
    assertEqual(n .. "/" .. len .. "/" .. sum, "20/3604/676677894")
end)

test("builtins: [CA-M1-6] every shipped callout passes the callout check and holds an action", function()
    local NS, BI = bi()
    for id, c in pairs(BI.callouts) do
        -- red under: a shipped callout with no Line, emote, ping or marker, or a bad ping or marker
        local ok, why = NS.Library.ValidCallout(c)
        assertTrue(ok, id .. ": " .. tostring(why))
        assertTrue(NS.Library.HasAction(c), id .. " holds an action")
        assertTrue(NS.Library.ValidPing(c.ping) and NS.Library.ValidMarker(c.marker), id)
    end
end)

test("builtins: [CA-M1-6] no seeded callout keeps the catalog glyph name", function()
    local NS = T.bootAddon()
    for id, c in pairs(NS.db.profile.callouts) do
        assertNil(c.glyph, id)
    end
end)

-- ── #20: shipped callouts gain an emote (CA-M3-1, spec §8) ──────────────────────────────────────

-- The 12 additions, exactly the spec's §8 table, and Dungeon's Wipe (owner, 2026-11-14).
local COMBO = {
    ["bi.world.rare"] = "POINT", ["bi.world.elite"] = "HELPME", ["bi.world.thanks"] = "THANK",
    ["bi.group.hello"] = "WAVE", ["bi.group.ready"] = "READY", ["bi.group.glhf"] = "CHEER",
    ["bi.group.tyff"] = "THANK", ["bi.group.ggty"] = "THANK", ["bi.group.ggnt"] = "BYE",
    ["bi.mplus.pull"] = "CHARGE", ["bi.mplus.mana"] = "OOM", ["bi.raid.wipe"] = "FLEE",
    ["bi.mplus.wipe"] = "FLEE",
}

test("builtins: [CA-M3-1] thirteen shipped callouts carry an emote beside their line, exactly the list", function()
    local _, BI = bi()
    local got = {}
    for cid, c in pairs(BI.callouts) do
        -- the Social set's (R8-QC3) are pinned in tests/test_round8_sets.lua
        if c.emote and not cid:match("^bi%.emotes%.") and not cid:match("^bi%.social%.") and not cid:match("%.healme$") then
            got[#got + 1] = cid .. "=" .. c.emote
        end
    end
    table.sort(got)
    local want = {}
    for cid, token in pairs(COMBO) do want[#want + 1] = cid .. "=" .. token end
    table.sort(want)
    -- red under: a listed row without its `extra = { emote = ... }`, or an emote the list does not name
    assertEqual(table.concat(got, ","), table.concat(want, ","))
    for cid in pairs(COMBO) do
        local c = BI.callouts[cid]
        assertTrue(c.text ~= "", cid .. " keeps its line")
        assertNil(c.ping, cid) assertNil(c.marker, cid)
    end
    assertEqual(BI.callouts["bi.group.hello"].text, "Hello!", "no shipped line changes")
    assertEqual(BI.callouts["bi.raid.wipe"].channel, "smartLead")
    assertEqual(BI.callouts["bi.mplus.wipe"].channel, "smartLead")
end)

test("builtins: [CA-M3-1] Arena and every battleground set carry no emote (F4b: pvpMatch padlocks one)", function()
    local _, BI = bi()
    for cid, c in pairs(BI.callouts) do
        -- red under: an emote added to a set whose snapshot is pvpMatch-locked
        if cid:match("^bi%.arena%.") or cid:match("^bi%.bg%.") or cid:match("^bi%.bg$") then
            assertNil(c.emote, cid)
        end
    end
end)

test("builtins: [CA-M3-1] #20: Hello in a party sends its line, then its wave, on one press", function()
    local NS, env, m = T.enableAddon()
    plantEmotes(NS, env)
    NS.Situation.ReadInputs = function() return { inGroup = true } end
    NS.Situation.RefreshNow("test")
    local b = NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.group.hello"))[1]
    assertTrue(b ~= nil, "In Group is on the pad in a party")
    m.__click(b)
    local lines = m.sentLines()
    -- red under: bi.group.hello shipped without its emote
    assertEqual(#lines, 2)
    -- one of its wordings (R8-QC3: Hello! is wording 1 of five)
    local said = {}
    for _, text in ipairs(NS.Variants.List(NS.BuiltIns.callouts["bi.group.hello"])) do said["/p " .. text] = true end
    assertTrue(said[lines[1]], lines[1])
    assertEqual(lines[2], EMOTES.commands[EMOTES[CLIENT].WAVE])
end)

-- The owner's own Dungeon and Raid sets (2026-11-14, from their SavedVariables): name=text, channel,
-- emote, ping and marker per callout, in order.
local function actions(BI, gid)
    local out = {}
    for _, cid in ipairs(BI.groups[gid].callouts) do
        local c = BI.callouts[cid]
        out[#out + 1] = table.concat({ cid:match("([^.]+)$"), c.name .. "=" .. c.text, c.channel,
            tostring(c.emote or "-"), tostring(c.ping or "-"), tostring(c.marker or "-") }, " ")
    end
    return table.concat(out, " | ")
end

test("builtins: [owner 2026-11-14] Dungeon and Raid are the owner's own sets, in their order", function()
    local _, BI = bi()
    -- red under: the sets as they shipped before (Chain pull, Heal me, Kick order; Healthstones)
    assertEqual(actions(BI, "bi.mplus"), table.concat({
        "pull Pulling=Pulling next pack smartGroup CHARGE - -",
        "lust Lust=Lust on this pack smartGroup - - -",
        "mana Need mana=Wait, need mana smartGroup OOM - -",
        "skip Skipping=Skipping with invis/shroud smartGroup - - -",
        "res Brez=Brez {target} smartGroup - assist -",
        "soak Soak=Soak! smartGroup - - -",
        "spread Spread=Spread! smartGroup - - -",
        "stack Stack=Stack! smartGroup - - -",
        "offensive Offensive=Use offensive cooldowns! smartGroup - - -",
        "defensive Defensive=Use personal defensives! smartGroup - - -",
        "kicks Kick Target=Kick {skull} {target} smartGroup - warning 8",
        "wipe Wipe=Wipe it! smartLead FLEE - -" }, " | "))
    assertEqual(actions(BI, "bi.raid"), table.concat({
        "pull10 Pull in 10=Pull in 10 smartLead - - -",
        "lust Lust=Lust now! smartLead - - -",
        "brez Battle rez=Battle rez used on {target} smartLead - - -",
        "healme Heal me=Need heals on me! raid HEALME - -",
        "soak Soak=Soak! smartLead - - -",
        "spread Spread=Spread! smartLead - - -",
        "stack Stack=Stack! smartLead - - -",
        "offensive Offensive=Use offensive cooldowns! smartLead - - -",
        "defensive Defensive=Use personal defensives! smartLead - - -",
        "kick Kick Target=Kick {skull} {target} smartLead - warning 8",
        "wipe Wipe=Wipe it! smartLead FLEE - -" }, " | "))
    -- the retired ids are gone, never reused
    for _, cid in ipairs({ "bi.mplus.chain", "bi.mplus.healme", "bi.raid.stones" }) do
        assertNil(BI.callouts[cid], cid .. " is retired")
    end
    assertEqual(BI.callouts["bi.mplus.defensive"].glyph, "shield", "the owner's open-iconic shield")
end)

test("builtins: [CA-M3-2] set sizes: Solo 7, In Group 12, Dungeon 12, Raid 11; none over a dial's slices", function()
    local NS, BI = bi()
    local sizes = { ["bi.world"] = 7, ["bi.group"] = 12, ["bi.mplus"] = 12, ["bi.raid"] = 11 }
    for gid, n in pairs(sizes) do assertEqual(#BI.groups[gid].callouts, n, gid) end
    for gid in pairs(sizes) do
        assertTrue(#BI.groups[gid].callouts <= NS.DialLayout.MAX_SLICES, gid .. " fits one Auto page")
    end
end)

test("builtins: [CA-M3-2] a fresh profile seeds Raid's Heal me in place; no Auto dial gains a page", function()
    local NS = T.enableAddon()
    local p, Lib = NS.db.profile, NS.Library
    local snap = NS.Situation.Current()
    for _, set in ipairs({ "bi.world", "bi.group", "bi.mplus", "bi.raid" }) do
        local gid = T.seeded(NS, set)
        local group = { id = gid, title = set, slots = {} }
        for _, cid in ipairs(Lib.Group(gid).callouts) do
            group.slots[#group.slots + 1] = NS.Surfaces.Slot(cid, Lib.Callout(cid), snap, { soloFallback = "none", ctx = {} })
        end
        local rings, open = NS.DialLayout.Rings({ group }, { slices = NS.DialLayout.AUTO, title = "Comms Dial" })
        assertEqual(rings[open].pages, 1, set .. " on one Auto page")
    end
    local id = T.seeded(NS, "bi.raid.healme")
    assertTrue(id ~= nil, "bi.raid.healme seeded")
    local c = p.callouts[id]
    assertEqual(c.emote, "HEALME")
    assertEqual(c.icon, NS.Icon("gi:heart-plus"))
    assertNil(c.glyph)
    assertNil(T.seeded(NS, "bi.mplus.healme"), "Dungeon's Heal me is retired")
    local list = p.groups[T.seeded(NS, "bi.raid")].callouts
    assertEqual(p.callouts[list[4]].origin, "bi.raid.healme", "seeded in shipped order")
    local kick = p.callouts[T.seeded(NS, "bi.mplus.kicks")]
    assertEqual(kick.ping, "warning")
    assertEqual(kick.marker, 8)
end)

-- ── QC-23: the Raid marks set, a library set (owner ruling for #23 and #24) ─────────────────────

test("builtins: [QC-23] Raid marks is Star to Skull then Clear mark, marker-only, always available, a library set", function()
    local NS, BI = bi()
    local g = BI.groups["bi.marks"]
    -- red under: no defaults/BuiltIns_Marks.lua (or no TOC line for it)
    assertTrue(g ~= nil, "the set")
    assertEqual(g.name, "Raid marks")
    assertEqual(g.glyph, "ph:crosshair")
    assertNil(next(g.when), "an empty When: no group or content gate")
    assertTrue(g.placed == false and not BI.Placed("bi.marks"), "a library set")
    assertTrue(BI.Placed("bi.group") and BI.Placed("bi.emotes"), "every other set is placed")
    local want = { "star", "circle", "diamond", "triangle", "moon", "square", "cross", "skull", "clear" }
    assertEqual(#g.callouts, #want)
    for i, short in ipairs(want) do
        local cid = g.callouts[i]
        local c = BI.callouts[cid]
        assertEqual(cid, "bi.marks." .. short)
        assertEqual(c.marker, i < 9 and i or 0, cid)
        assertEqual(c.channel, "gameEmote", cid .. " sends no chat line")
        assertEqual(c.text, "", cid)
        assertNil(c.emote) assertNil(c.ping)
        assertTrue(not NS.Bake.HasLine(c), cid .. " has no Line")
        if i < 9 then
            assertEqual(c.icon, "Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. i, cid .. " the marker's art")
            assertNil(c.iconColor, cid .. " untinted") assertNil(c.glyph)
            assertTrue(NS.Library.ValidIcon(c.icon), cid .. " a valid icon")
        end
    end
    assertEqual(BI.callouts["bi.marks.clear"].glyph, "ph:eraser")
    assertEqual(BI.callouts["bi.marks.star"].name, "Star")
    assertEqual(BI.callouts["bi.marks.clear"].name, "Clear mark")
end)

test("builtins: [QC-23] each Raid marks callout bakes one /tm on the target: !N for a marker, 0 to clear", function()
    local NS, BI = bi()
    local snap = BI.SNAPSHOTS["bi.marks"]
    for _, cid in ipairs(BI.groups["bi.marks"].callouts) do
        local c = BI.callouts[cid]
        local macro, reason, info = NS.Bake.BakeActions(c, snap)
        local arg = c.marker == 0 and "0" or ("!" .. c.marker)
        assertEqual(macro, "/tm [@target,exists] " .. arg, cid .. ": " .. tostring(reason))
        assertEqual(#info.actions, 1, cid .. " one action, no chat line")
    end
end)

-- Where seeded set `origin` sits in `list` (its index), or nil.
local function listedAt(NS, list, origin)
    local id = T.seeded(NS, origin)
    for i, gid in ipairs(list) do if gid == id then return i end end
    return nil
end

-- QC-23b (owner ruling 2026-12-14, "i want them as a new group on new profiles"): a fresh profile's
-- pad and dial hold Raid marks and Pings, after In Group, as every other seeded set is placed.
test("builtins: [QC-23b] a fresh profile's pad and dial hold Raid marks, World markers, then Pings, last, after In Group", function()
    local NS = T.enableAddon()
    local p = NS.db.profile
    for _, s in ipairs({ p.pads[p.padOrder[1]], p.dials[p.dialOrder[1]] }) do
        local group = listedAt(NS, s.groups, "bi.group")
        -- red under: Seeding.SeedNew placing only BuiltIns.Placed sets on a fresh profile (QC-23)
        assertEqual(listedAt(NS, s.groups, "bi.marks"), group + 1, "Raid marks right after In Group")
        -- red under: no World markers set (R8-QC1) between them
        assertEqual(listedAt(NS, s.groups, "bi.wmarks"), group + 2, "then World markers")
        assertEqual(listedAt(NS, s.groups, "bi.pings"), group + 3, "then Pings")
        -- red under: a library-only set (R8-QC2/QC3) placed on a fresh surface
        assertEqual(#s.groups, group + 3, "the last three")
    end
    assertEqual(#p.groups[T.seeded(NS, "bi.marks")].callouts, 9)
    assertEqual(#p.groups[T.seeded(NS, "bi.pings")].callouts, 4)
end)

test("builtins: [QC-23b] a new pad or dial holds Raid marks and Pings, as it holds every seeded set", function()
    local NS = T.enableAddon()
    local p, Lib = NS.db.profile, NS.Library
    local pad, dial = Lib.CreateSurface("pad", "Two"), Lib.CreateSurface("dial", "Three")
    -- red under: Seeding.SeededTops listing BuiltIns.OnSurfaces (QC-23: the library sets left out)
    assertTrue(listedAt(NS, p.pads[pad].groups, "bi.marks") ~= nil, "on a new pad")
    assertTrue(listedAt(NS, p.dials[dial].groups, "bi.pings") ~= nil, "on a new dial")
    assertEqual(table.concat(p.pads[pad].groups, ","), table.concat(p.pads.p1.groups, ","),
        "the same sets in the same order as the first pad")
end)

test("builtins: [QC-23b] Restore puts a deleted Raid marks or Pings set back on every pad and dial", function()
    local NS = T.enableAddon()
    local p, Lib = NS.db.profile, NS.Library
    local pad = Lib.CreateSurface("pad", "Two")
    assertTrue(Lib.DeleteGroup(T.seeded(NS, "bi.marks")))
    assertTrue(Lib.DeleteGroup(T.seeded(NS, "bi.pings")))
    Lib.Prepare()
    assertNil(T.seeded(NS, "bi.marks"), "deleted stays deleted")
    assertNil(T.seeded(NS, "bi.pings"), "deleted stays deleted")
    local n = Lib.RestoreBuiltins()
    assertEqual(n.groups, 2, "the two sets back")
    assertEqual(#p.groups[T.seeded(NS, "bi.marks")].callouts, 9, "with every callout")
    for _, s in ipairs({ p.pads.p1, p.pads[pad], p.dials[p.dialOrder[1]] }) do
        -- red under: Restore placing only BuiltIns.Placed sets (QC-23)
        assertTrue(listedAt(NS, s.groups, "bi.marks") ~= nil, "Raid marks back on the surface")
        assertTrue(listedAt(NS, s.groups, "bi.pings") ~= nil, "Pings back on the surface")
    end
end)

test("builtins: [QC-23b] an already-prepared profile that gains the sets gets them in the library only", function()
    local NS = T.enableAddon()
    local p, Lib = NS.db.profile, NS.Library
    -- as a profile stored before QC-23: prepared, never given the two sets
    Lib.DeleteGroup(T.seeded(NS, "bi.marks"))
    Lib.DeleteGroup(T.seeded(NS, "bi.pings"))
    p.seededSets["bi.marks"], p.seededSets["bi.pings"] = nil, nil
    local before = table.concat(p.pads.p1.groups, ",")
    Lib.Prepare()
    assertTrue(T.seeded(NS, "bi.marks") ~= nil and T.seeded(NS, "bi.pings") ~= nil, "seeded into the library")
    assertEqual(table.concat(p.pads.p1.groups, ","), before, "the stored pad is unchanged")
    assertNil(listedAt(NS, p.dials[p.dialOrder[1]].groups, "bi.marks"), "the stored dial is unchanged")
end)

test("builtins: [QC-23] Raid marks with a line added sends the line and marks on one press", function()
    local NS, BI = bi()
    local c = {}
    for k, v in pairs(BI.callouts["bi.marks.skull"]) do c[k] = v end
    c.channel, c.text = "smartGroup", "Kill {skull} first"
    local macro = NS.Bake.BakeActions(c, BI.SNAPSHOTS["bi.marks"], { ctx = {} })
    assertEqual(macro, "/p Kill {rt8} first\n/tm [@target,exists] !8")
end)

-- ── QC-24: the Pings set, a library set (owner ruling for #23 and #24) ─────────────────────────

test("builtins: [QC-24] Pings is Attack, Warning, On my way, Assist, ping-only, always available, a library set", function()
    local NS, BI = bi()
    local g = BI.groups["bi.pings"]
    -- red under: no defaults/BuiltIns_Pings.lua (or no TOC line for it)
    assertTrue(g ~= nil, "the set")
    assertEqual(g.name, "Pings")
    assertEqual(g.glyph, "ph:map-pin")
    assertNil(next(g.when), "an empty When: no group or content gate")
    assertTrue(g.placed == false and not BI.Placed("bi.pings"), "a library set")
    local want = { attack = { "Attack", "ff4040" }, warning = { "Warning", "ff9933" },
        onmyway = { "On my way", "40d8e0" }, assist = { "Assist", "40d040" } }
    local order = { "attack", "warning", "onmyway", "assist" }
    assertEqual(#g.callouts, #order, "the four types /ping takes, nothing else")
    for i, ping in ipairs(order) do
        local cid = g.callouts[i]
        local c = BI.callouts[cid]
        assertEqual(cid, "bi.pings." .. ping)
        assertEqual(c.ping, ping, cid)
        assertEqual(c.name, want[ping][1], cid)
        assertEqual(c.iconColor, want[ping][2], cid .. " tinted by meaning")
        assertEqual(c.channel, "gameEmote", cid .. " sends no chat line")
        assertEqual(c.text, "", cid)
        assertNil(c.emote) assertNil(c.marker)
        assertTrue(not NS.Bake.HasLine(c), cid .. " has no Line")
        assertTrue(NS.Library.ValidPing(c.ping), cid)
    end
end)

test("builtins: [QC-24] each Pings callout bakes one /ping on the target, keyword 1 to 4", function()
    local NS, BI = bi()
    local snap = BI.SNAPSHOTS["bi.pings"]
    for n, cid in ipairs(BI.groups["bi.pings"].callouts) do
        local macro, reason, info = NS.Bake.BakeActions(BI.callouts[cid], snap)
        -- red under: a Pings row without its `extra = { ping = ... }`
        assertEqual(macro, "/ping [@target,exists] " .. n, cid .. ": " .. tostring(reason))
        assertEqual(#info.actions, 1, cid .. " one action, no chat line")
    end
end)

test("builtins: [QC-24] Pings with a line added sends the line and pings on one press", function()
    local NS, BI = bi()
    local c = {}
    for k, v in pairs(BI.callouts["bi.pings.attack"]) do c[k] = v end
    c.channel, c.text = "smartGroup", "Attack {target}"
    local macro = NS.Bake.BakeActions(c, BI.SNAPSHOTS["bi.pings"], { ctx = {} })
    assertEqual(macro, "/p Attack %t\n/ping [@target,exists] 1")
end)

test("builtins: [QC-24] a Pings callout in a party pings the target on a press, with no chat line", function()
    local NS, _, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return { inGroup = true } end
    NS.Situation.RefreshNow("test")
    local b = NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.pings.warning"))[1]
    assertTrue(b ~= nil, "on a fresh profile's pad (QC-23b)")
    m.__click(b)
    local lines = m.sentLines()
    assertEqual(#lines, 1)
    assertEqual(lines[1], "/ping [@target,exists] 2")
end)
