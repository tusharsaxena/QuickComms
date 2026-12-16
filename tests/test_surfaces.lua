-- tests/test_surfaces.lua — modules/Surfaces.lua: a pad's plan (spec §7, §8, §10) and, from Task 11,
-- the rebuild edge: queued in combat, the stale hint, the stand-down.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

-- A keyed dungeon in a party: the seeded M+ set is active and smart channels resolve to /p.
local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }
-- Arathi Basin (instanceID 2107) in its instance group: the generic battleground set and the node set.
local AB = { inInstance = true, instanceType = "pvp", instanceID = 2107, inGroup = true, inRaid = true,
    inInstanceGroup = true }

local function live(inputs)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return inputs or MPLUS end
    NS.Situation.RefreshNow("test")
    return NS, m
end

local function planFor(NS, snap)
    snap = snap or NS.Situation.Current()
    return NS.Surfaces.BuildPlan("p1", NS.db.profile.pads.p1, snap, NS.Surfaces.Deps(snap))
end

-- A user group (an empty When is always active) holding one new callout, first on the default pad.
local function userCallout(NS, fields)
    local cid = assert(NS.Library.CreateCallout(fields))
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    cid = NS.Library.AddToGroup(gid, cid)
    NS.Library.AddGroupToSurface("pad", "p1", gid, 1)
    return cid, gid
end

local function slotOf(plan, cid)
    for _, sec in ipairs(plan.sections) do
        for _, slot in ipairs(sec.slots) do
            if slot.calloutId == cid then return slot end
        end
    end
    return nil
end

test("surfaces: in a key the default pad's plan is the M+ set, baked to /p", function()
    local NS = live()
    local plan = planFor(NS)
    -- In Group is active in any party too (bg buttons), after the shipped content sets; then Raid marks
    -- and Pings, always available and on a fresh profile's pad (QC-23b)
    assertEqual(table.concat(plan.order, ","), T.seeded(NS, "bi.mplus") .. "," .. T.seeded(NS, "bi.group")
        .. "," .. T.seeded(NS, "bi.marks") .. "," .. T.seeded(NS, "bi.wmarks")
        .. "," .. T.seeded(NS, "bi.pings"))
    assertTrue(plan.hasActive)
    assertEqual(plan.sections[1].title, "Dungeon")
    assertEqual(plan.sections[2].title, "In Group")
    assertEqual(#plan.sections[1].slots, 12, "the owner's twelve (2026-11-14)")
    local pull = plan.sections[1].slots[1]
    assertEqual(pull.calloutId, T.seeded(NS, "bi.mplus.pull"))
    assertEqual(pull.line, "/p Pulling next pack")
    assertEqual(table.concat(pull.chatTypes, ","), "PARTY")
    assertEqual(pull.surfaceId, "p1")
    assertEqual(pull.name, "Pulling")
end)

test("surfaces: [review 5] a refused callout is a slot with its reason and no line", function()
    local NS = live()
    local cid = userCallout(NS, { name = "Bad", text = "/run x", channel = "party" })
    local slot = slotOf(planFor(NS), cid)
    assertNil(slot.line)
    assertEqual(#slot.chatTypes, 0)
    assertEqual(slot.reason, "startsWithSlash")
    assertEqual(slotOf(planFor(NS), T.seeded(NS, "bi.mplus.pull")).line, "/p Pulling next pack", "the others still bake")
end)

test("surfaces: a node battleground gives one section per node, baked to /i", function()
    local NS = live(AB)
    local plan = planFor(NS)
    -- In Group, then Raid marks, World markers (R8-QC1) and Pings (QC-23b) last: the battleground's own set stays first (D9)
    assertEqual(table.concat(plan.order, ","), T.seeded(NS, "bi.bg.ab") .. "," .. T.seeded(NS, "bi.bg")
        .. "," .. T.seeded(NS, "bi.group") .. "," .. T.seeded(NS, "bi.marks") .. "," .. T.seeded(NS, "bi.wmarks")
        .. "," .. T.seeded(NS, "bi.pings"))
    -- the set's own map-wide callouts first (groups polish), then a section per node
    assertEqual(#plan.sections, 11)
    assertEqual(plan.sections[1].title, "Arathi Basin")
    -- red under: the nodes in made order (Stables, Lumber Mill, ...; until 2026-10-25)
    assertEqual(plan.sections[2].title, "Blacksmith")
    assertEqual(plan.sections[5].title, "Lumber Mill")
    assertEqual(plan.sections[5].slots[3].line, "/i INC Lumber Mill")
    assertEqual(plan.sections[7].title, "Battleground")
end)

test("surfaces: a Say callout locked by an encounter lights the plan's lockdown chip", function()
    local NS = live()
    local cid = userCallout(NS, { name = "Shout", text = "Go go", channel = "say" })
    local snap = { content = "mythicPlus", group = "party", instanceGroup = false, lockdown = { encounter = true } }
    local plan = planFor(NS, snap)
    assertEqual(slotOf(plan, cid).lock, "lockdown")
    assertEqual(slotOf(plan, cid).line, "/s Go go", "locked, still baked")
    assertTrue(plan.lockdownChip)
end)

test("surfaces: solo with the self fallback, a smart callout carries the text to print", function()
    local NS = live({})
    NS.SchemaRuntime.Set("behavior.soloFallback", "self")
    local cid = userCallout(NS, { name = "Hi", text = "Hello {rt8}", channel = "smartGroup" })
    local slot = slotOf(planFor(NS), cid)
    assertNil(slot.line)
    assertEqual(slot.reason, "solo")
    assertEqual(slot.selfText, "Hello {rt8}")
end)

test("surfaces: the bake context fills {me} from the client", function()
    local NS = live()
    local cid = userCallout(NS, { name = "Me", text = "{me} pulling", channel = "party" })
    assertEqual(slotOf(planFor(NS), cid).line, "/p Testchar pulling")
end)

test("surfaces: a disabled seeded set leaves the plan", function()
    local NS = live()
    NS.SchemaRuntime.Set("group.enabled", false, T.seeded(NS, "bi.mplus"))
    NS.SchemaRuntime.Set("group.enabled", false, T.seeded(NS, "bi.group"))
    T.alwaysOff(NS)
    local plan = planFor(NS)
    assertEqual(#plan.order, 0)
    assertFalse(plan.hasActive)
    assertEqual(#plan.sections, 0)
end)

test("surfaces: the test plan is placeholder buttons that carry no line", function()
    local NS = live()
    local plan = NS.Surfaces.TestPlan("p1")
    assertTrue(plan.test)
    assertTrue(plan.hasActive)
    -- red under: two groups of four (owner, 2026-10-21: four groups of 4, 8, 12 and 16)
    assertEqual(#plan.sections, 4)
    for s, sec in ipairs(plan.sections) do
        assertEqual(#sec.slots, 4 * s, "test group " .. s)
        assertEqual(sec.title, ("Test group %d"):format(s))
        for _, slot in ipairs(sec.slots) do
            assertNil(slot.line)
            assertEqual(slot.reason, "testMode")
            -- red under: testSlots setting `concrete` (TS-2: no renderer reads it on a placeholder;
            -- R.TooltipLines reads it only with a line, and S.RefreshLocks skips a test plan)
            assertNil(slot.concrete)
        end
    end
end)

test("surfaces: test mode's placeholders wear the built-in callouts' names and icons", function()
    local NS = live()
    local BI, seen = NS.BuiltIns, {}
    -- Every built-in callout per name: a name may be shared (Pings' Attack and the battleground
    -- sets' Attack, TS-1), so a placeholder matches the one whose face it wears.
    local byName = {}
    for _, c in pairs(BI.callouts) do
        byName[c.name] = byName[c.name] or {}
        table.insert(byName[c.name], c)
    end
    local function wearing(slot)
        for _, c in ipairs(byName[slot.name] or {}) do
            if c.icon == slot.icon and c.iconColor == slot.iconColor then return c end
        end
    end
    for _, plan in ipairs({ NS.Surfaces.TestPlan("p1"), NS.Surfaces.TestDialPlan("d2", NS.db.profile.dials.d2) }) do
        local n = 0
        NS.Surfaces.EachSlot(plan, function(slot)
            n = n + 1
            -- red under: "Callout N" placeholders with no icon
            assertTrue(byName[slot.name] ~= nil, tostring(slot.name) .. ": a built-in callout's name")
            assertTrue(slot.icon ~= nil, slot.name .. ": an icon")
            assertTrue(wearing(slot) ~= nil, slot.name .. ": a built-in callout's own icon and icon color")
            assertTrue(slot.calloutId:find("^test%.") ~= nil, slot.name .. ": a placeholder id, no library callout")
            assertNil(slot.line, slot.name .. ": sends nothing")
            if plan.kind ~= "dial" then
                assertTrue(not seen[slot.name], slot.name .. ": each name once across the pad's groups")
                seen[slot.name] = true
            end
        end)
        assertEqual(n, 40, (plan.kind or "pad") .. ": 4 + 8 + 12 + 16 placeholders")
    end
end)

test("surfaces: [TS-5] test mode's placeholders wear only the sets this client seeds", function()
    local NS = live()
    -- The harness pins Retail's lists (tests/run.lua); Forever's are picked here, before the first
    -- TestPlan builds the placeholders' names (Surfaces caches them once per load).
    NS.GameIds.UseClient("forever")
    local BI, seeded = NS.BuiltIns, {}
    local function walk(id)
        local g = BI.groups[id]
        for _, cid in ipairs(g.callouts or {}) do seeded[BI.callouts[cid].name] = true end
        for _, child in ipairs(g.children or {}) do walk(child) end
    end
    for _, id in ipairs(BI.Seeded()) do walk(id) end
    local n = 0
    NS.Surfaces.EachSlot(NS.Surfaces.TestPlan("p1"), function(slot)
        n = n + 1
        -- red under: walking BI.order, so Forever's Test group 3 wears the Arena set's callouts
        -- (Trinket used, CC, Drink), a set Forever does not ship
        assertTrue(seeded[slot.name] == true, tostring(slot.name) .. ": a callout of a set this client seeds")
    end)
    assertEqual(n, 40)
    NS.GameIds.UseClient("retail")
end)

test("surfaces: [TS-1] Test group 4 wears the Raid marks then the Pings faces, pad and dial", function()
    local NS = live()
    local BI = NS.BuiltIns
    local want = {}
    for _, id in ipairs({ "bi.marks", "bi.pings" }) do
        for _, cid in ipairs(BI.groups[id].callouts) do want[#want + 1] = BI.callouts[cid] end
    end
    assertEqual(#want, 13, "nine Raid marks, then four Pings")
    for _, plan in ipairs({ NS.Surfaces.TestPlan("p1"), NS.Surfaces.TestDialPlan("d2", NS.db.profile.dials.d2) }) do
        local group4, total = {}, 0
        NS.Surfaces.EachSlot(plan, function(slot)
            total = total + 1
            local n = tonumber(slot.calloutId:match("^test%.4%.(%d+)$"))
            if n then group4[n] = slot end
        end)
        local kind = plan.kind or "pad"
        for i, c in ipairs(want) do
            local slot = group4[i]
            -- red under: the plain seed walk, whose Test group 4 wears the open-world and In Group
            -- callouts (Event here, Group quest, ...) and never a marker's art or a ping glyph
            assertTrue(slot ~= nil, kind .. ": slot " .. i)
            assertEqual(slot.name, c.name, kind .. ": slot " .. i .. "'s name")
            assertEqual(slot.icon, c.icon, kind .. ": " .. c.name .. "'s face")
            assertEqual(slot.iconColor, c.iconColor, kind .. ": " .. c.name .. "'s tint")
            assertNil(slot.line, kind .. ": " .. c.name .. " sends nothing")
        end
        assertTrue(group4[1].icon:find("UI%-RaidTargetingIcon_1$") ~= nil, kind .. ": Star is the marker's own art")
        assertNil(group4[1].iconColor, kind .. ": a marker's art is untinted")
        for i = 14, 16 do
            assertTrue(group4[i] ~= nil and group4[i].name ~= nil, kind .. ": slot " .. i .. " continues the seed walk")
        end
        assertEqual(total, 40, kind .. ": still 4 + 8 + 12 + 16 placeholders")
    end
end)

-- The 2026-12-16 re-look (docs/test-sim/2026-12-16, TS-1): the World markers set (R8-QC1) wears the Raid
-- marks' eight arts, so testFaces wears only its Clear all broom, at slot 14, after the four Pings.
-- It pins behavior that already met the rule, so its falsifiability is shown by planted breaks
-- (04_PLAN.md).
test("surfaces: [TS-1] Test group 4's fourteenth face is the World markers' Clear all broom, and no marker art is worn twice", function()
    local NS = live()
    local L, BI = NS.L, NS.BuiltIns
    local broom = BI.callouts["bi.wmarks.clear"]
    for _, plan in ipairs({ NS.Surfaces.TestPlan("p1"), NS.Surfaces.TestDialPlan("d2", NS.db.profile.dials.d2) }) do
        local kind, group4 = plan.kind or "pad", {}
        NS.Surfaces.EachSlot(plan, function(slot)
            local n = tonumber(slot.calloutId:match("^test%.4%.(%d+)$"))
            if n then group4[n] = slot end
        end)
        local slot = group4[14]
        -- red under: bi.wmarks dropped from FACE_SETS (slot 14 becomes a seed-walk name)
        assertTrue(slot ~= nil, kind .. ": slot 14")
        assertEqual(slot.name, L["Clear all"], kind .. ": slot 14 is World markers' Clear all")
        assertEqual(slot.icon, NS.Icon("ph:broom"), kind .. ": the broom")
        assertEqual(slot.icon, broom.icon, kind .. ": the shipped callout's own face")
        assertEqual(slot.iconColor, BI.COLOR.white, kind .. ": in white")
        assertNil(slot.line, kind .. ": sends nothing")
        assertEqual(slot.echo, NS.Preview.TestEcho(L["Clear all"]), kind .. ": its click says it is a placeholder")
        -- red under: the worn dedupe removed (slots 14 to 16 repeat the Yellow star, Orange circle and
        -- Purple diamond arts, and the broom never fits in group 4)
        local seen = {}
        for i = 1, 14 do
            local icon = group4[i] and group4[i].icon
            assertTrue(icon ~= nil, kind .. ": slot " .. i .. " wears a face")
            assertTrue(not seen[icon], kind .. ": slot " .. i .. "'s face is worn once: " .. tostring(icon))
            seen[icon] = true
        end
    end
end)

test("surfaces: test mode's dial holds the four test groups", function()
    local NS = live()
    local plan = NS.Surfaces.TestDialPlan("d2", NS.db.profile.dials.d2)
    assertTrue(plan.test)
    local perGroup = {}
    for _, ring in ipairs(plan.rings) do
        for _, item in ipairs(ring.items) do
            if item.slot then
                local g = item.slot.calloutId:match("^test%.(%d+)%.")
                perGroup[g] = (perGroup[g] or 0) + 1
            end
        end
    end
    for s = 1, 4 do assertEqual(perGroup[tostring(s)], 4 * s, "dial test group " .. s) end
end)

test("surfaces: test mode writes nothing to the profile", function()
    local NS = live()
    -- The profile as text, keys sorted, so any write shows.
    local function dump(v, out)
        if type(v) ~= "table" then
            out[#out + 1] = type(v) .. ":" .. tostring(v)
            return out
        end
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(x, y) return tostring(x) < tostring(y) end)
        out[#out + 1] = "{"
        for _, k in ipairs(keys) do
            out[#out + 1] = tostring(k) .. "="
            dump(v[k], out)
        end
        out[#out + 1] = "}"
        return out
    end
    local before = table.concat(dump(NS.db.profile, {}), " ")
    assertTrue(NS.Preview.SetTestMode(true), "test mode on")
    assertTrue(NS.Surfaces.Request("test"), "the surfaces rebuilt in test mode")
    NS.Surfaces.TestPlan("p1")
    NS.Surfaces.TestDialPlan("d2", NS.db.profile.dials.d2)
    for id in pairs(NS.db.profile.callouts) do
        assertTrue(not tostring(id):find("^test%."), "no test callout saved: " .. tostring(id))
    end
    for id in pairs(NS.db.profile.groups) do
        assertTrue(not tostring(id):find("^test%."), "no test group saved: " .. tostring(id))
    end
    assertTrue(NS.Preview.SetTestMode(false), "test mode off")
    -- red under: the placeholders seeded into the library
    assertEqual(table.concat(dump(NS.db.profile, {}), " "), before, "the profile unchanged")
end)

-- ── the rebuild edge (Task 11) ──────────────────────────────────────────────────────────────

local function combat(m, on)
    if on then
        m.__setCombat(false)
        m.__fire("PLAYER_REGEN_DISABLED")
        m.__setCombat(true)
    else
        m.__setCombat(false)
        m.__fire("PLAYER_REGEN_ENABLED")
    end
end

local function pull(NS) return NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.pull"))[1] end
local function staleShown(NS) return NS.Pad.Instance("p1").header.qcStale:IsShown() end

local function nonMessages(m)
    local out = {}
    for _, r in ipairs(m.__registrations()) do
        if r.kind ~= "message" then out[#out + 1] = r.event end
    end
    table.sort(out)
    return table.concat(out, ",")
end

local function withInputs(base, extra)
    local i = {}
    for k, v in pairs(base) do i[k] = v end
    for k, v in pairs(extra) do i[k] = v end
    return i
end

test("surfaces: the first situation read builds the default pad, armed and shown", function()
    local NS = live()
    local inst = NS.Pad.Instance("p1")
    assertTrue(inst ~= nil)
    assertTrue(inst.root:IsShown())
    assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack")
end)

test("surfaces: ACTIVE_GROUPS_CHANGED is sent once per real change of a pad's active groups", function()
    local NS = live()
    local heard = {}
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.ACTIVE_GROUPS_CHANGED, function(_, id) heard[#heard + 1] = id end)
    NS.Library.CreateCallout({ name = "Loose", text = "hi", channel = "party" })
    assertEqual(#heard, 0, "a library write that moves no group")
    NS.Situation.ReadInputs = function() return AB end
    NS.Situation.RefreshNow("test")
    assertEqual(table.concat(heard, ","), "p1,d2", "the pad, then the dial")
    NS.Surfaces.Request("again")
    NS.Surfaces.Request("and again")
    -- red under: drop the `sig ~= State.surfaceOrder[id]` check in S.ApplyAll
    assertEqual(table.concat(heard, ","), "p1,d2", "a rebuild with the same groups sends nothing")
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")
    assertEqual(table.concat(heard, ","), "p1,d2,p1,d2", "back to M+ is a second real change")
end)

test("surfaces: [review 1] a situation change in combat queues: nothing blocked, stale shows, combat end rebuilds", function()
    local NS, m = live()
    local button = pull(NS)
    local rebuilt = {}
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SURFACE_REBUILT, function(_, id, stale) rebuilt[#rebuilt + 1] = id .. ":" .. tostring(stale) end)
    combat(m, true)
    NS.Situation.ReadInputs = function() return withInputs(MPLUS, { inInstanceGroup = true }) end
    NS.Situation.RefreshNow("test")
    assertEqual(#m.blocked, 0)
    assertEqual(button:GetAttribute("macrotext"), "/p Pulling next pack", "frozen in combat")
    assertTrue(staleShown(NS))
    assertEqual(table.concat(rebuilt, ","), "p1:true,d2:true")
    combat(m, false)
    -- red under: drop the RunOrQueue in S.Request (the rebuild would run, and be blocked, in combat)
    assertEqual(pull(NS):GetAttribute("macrotext"), "/i Pulling next pack")
    assertFalse(staleShown(NS))
    assertEqual(table.concat(rebuilt, ","), "p1:true,d2:true,p1:false,d2:false")
    assertEqual(#m.blocked, 0)
end)

test("surfaces: [review 1] a profile switch in combat queues the new profile's pads", function()
    local NS, m = live()
    -- "Other" differs from Default: a group of its own, first on the pad, and a saved position.
    NS.addon.db:SetProfile("Other")
    local cid = userCallout(NS, { name = "Theirs", text = "Other line", channel = "party" })
    NS.Library.SetSurfacePoint("pad", "p1", { "TOPLEFT", "TOPLEFT", 40, -60 })
    NS.addon.db:SetProfile("Default")
    local root = NS.Pad.Instance("p1").root
    assertEqual(#NS.Pad.ButtonsFor("p1", cid), 0, "Default does not carry Other's group")
    assertEqual((root:GetPoint(1)), "TOP", "the default point, on the growth edge")
    combat(m, true)
    NS.addon.db:SetProfile("Other")
    assertEqual(#m.blocked, 0)
    assertTrue(staleShown(NS))
    assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack", "the buttons keep their old lines")
    assertEqual(#NS.Pad.ButtonsFor("p1", cid), 0, "nothing of the new profile until combat ends")
    assertEqual((root:GetPoint(1)), "TOP")
    combat(m, false)
    assertEqual(#m.blocked, 0)
    assertEqual(NS.Pad.ButtonsFor("p1", cid)[1]:GetAttribute("macrotext"), "/p Other line")
    -- red under: drop the applyPoint in Pad.Apply (the pad keeps Default's place)
    local p, _, rel, x, y = root:GetPoint(1)
    assertEqual(table.concat({ p, rel, x, y }, ","), "TOPLEFT,TOPLEFT,40,-60")
    assertFalse(staleShown(NS))
end)

test("surfaces: [fix wave] enabled in combat (a /reload mid-pull): combat end builds the pad, the queue empties", function()
    local NS, _, m = T.bootAddon()
    m.__setCombat(true)
    NS.addon:OnEnable()
    m.__fire("PLAYER_ENTERING_WORLD")
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")
    assertEqual(table.concat(NS.SendEngine.Snapshot(), ","), "surfaces")
    assertNil(NS.Pad.Instance("p1"))
    m.__setCombat(false)
    m.__fire("PLAYER_REGEN_ENABLED")
    -- red under: drain only on a RESTRICTION_CHANGED (the edge's signature equals the unseeded default)
    assertEqual(#NS.SendEngine.Snapshot(), 0)
    assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack")
    assertTrue(NS.Pad.Instance("p1").root:IsShown())
    assertEqual(#m.blocked, 0)
end)

test("surfaces: a setting written in combat waits for combat end, with the stale hint", function()
    local NS, m = live()
    combat(m, true)
    NS.SchemaRuntime.Set("behavior.autoPromote", true)
    assertTrue(staleShown(NS))
    combat(m, false)
    assertFalse(staleShown(NS))
    assertEqual(#m.blocked, 0)
end)

test("surfaces: an encounter lockdown in combat padlocks a Say button and lights the lockdown chip, nothing blocked", function()
    local NS, m = live()
    local cid = userCallout(NS, { name = "Shout", text = "Go go", channel = "say" })
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertFalse(button.qcLock:IsShown())
    combat(m, true)
    local enc = m.Enum.AddOnRestrictionType.Encounter
    m.restrictionStates[enc] = m.Enum.AddOnRestrictionState.Active
    m.__fire("ADDON_RESTRICTION_STATE_CHANGED", enc, m.Enum.AddOnRestrictionState.Active)
    assertTrue(button.qcLock:IsShown())
    assertTrue(NS.Pad.Instance("p1").header.qcLockdown:IsShown())
    assertEqual(button:GetAttribute("macrotext"), "/s Go go", "a lock never disarms")
    assertEqual(#m.blocked, 0)
end)

test("surfaces: test mode draws placeholders that send nothing; combat start brings the live buttons back", function()
    local NS, m = live()
    NS.Preview.SetTestMode(true)
    local inst = NS.Pad.Instance("p1")
    assertEqual(inst.handle.label:GetText(), "Comms Pad  |cff19ff19TEST MODE|r")
    assertEqual(#NS.SendEngine.ArmedButtons(), 0, "placeholders are disarmed")
    m.__click(NS.Pad.ButtonsFor("p1", "test.1.1")[1])
    assertEqual(#m.sentMacros, 0)
    combat(m, true)
    assertFalse(NS.Preview.IsTestMode())
    assertEqual(inst.handle.label:GetText(), "Comms Pad")
    assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack")
    assertEqual(#m.blocked, 0)
end)

test("surfaces: if lockdown has already begun at the combat edge, test mode's end is queued, not blocked", function()
    local NS, m = live()
    NS.Preview.SetTestMode(true)
    m.__setCombat(true)                    -- InCombatLockdown() is already true when the edge fires
    m.__fire("PLAYER_REGEN_DISABLED")
    assertFalse(NS.Preview.IsTestMode())
    assertEqual(#m.blocked, 0)
    assertTrue(staleShown(NS))
    assertEqual(#NS.SendEngine.ArmedButtons(), 0, "the placeholders stay, disarmed, until combat ends")
    combat(m, false)
    assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack")
    assertFalse(staleShown(NS))
    assertEqual(NS.Pad.Instance("p1").handle.label:GetText(), "Comms Pad")
end)

test("surfaces: disabled out of combat, every pad hides and every button disarms; enabled, they return", function()
    local NS = live()
    local inst = NS.Pad.Instance("p1")
    NS.SchemaRuntime.Set("enabled", false)
    assertFalse(inst.root:IsShown())
    assertEqual(#NS.SendEngine.ArmedButtons(), 0)
    NS.SchemaRuntime.Set("enabled", true)
    assertTrue(inst.root:IsShown())
    assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack")
end)

test("surfaces: [review 2] disabled mid-combat: nothing blocked, one held registration, finished at combat end", function()
    local NS, m = live()
    local inst = NS.Pad.Instance("p1")
    combat(m, true)
    NS.SchemaRuntime.Set("enabled", false)
    assertTrue(NS.IsStoodDown())
    assertEqual(#m.blocked, 0)
    assertTrue(inst.root:IsShown(), "held: no protected call in combat")
    -- red under: register the held teardown on NS.addon instead of SendEngine's own target
    assertEqual(nonMessages(m), "PLAYER_REGEN_ENABLED", "the one permitted registration")
    -- A click on the still-armed pad: the game may send it, the addon tracks and reports nothing.
    local heard = 0
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SEND_RESULT, function() heard = heard + 1 end)
    local timers = #m.__timers
    m.prints = {}
    m.__click(pull(NS))
    -- red under: drop the IsStoodDown check in SendEngine's press
    assertEqual(#m.__timers, timers, "no timer from a disabled addon")
    assertEqual(NS.SendEngine.EchoState().pending, 0)
    assertEqual(heard, 0)
    assertEqual(#m.prints, 0)
    combat(m, false)
    assertFalse(inst.root:IsShown())
    assertEqual(#NS.SendEngine.ArmedButtons(), 0)
    assertEqual(nonMessages(m), "", "released the moment it fired")
    assertEqual(#m.blocked, 0)
end)

test("surfaces: [fix wave] disabled then enabled inside one combat: the pad is shown and armed after it", function()
    local NS, m = live()
    local inst = NS.Pad.Instance("p1")
    combat(m, true)
    NS.SchemaRuntime.Set("enabled", false)
    NS.SchemaRuntime.Set("enabled", true)
    assertEqual(#m.blocked, 0)
    local regen = 0
    for ev in nonMessages(m):gmatch("[^,]+") do
        if ev == "PLAYER_REGEN_ENABLED" then regen = regen + 1 end
    end
    -- red under: drop SendEngine.CancelTeardown from the stand-up (the held hide stays registered)
    assertEqual(regen, 1, "Restrictions' edge only: the held stand-down is released")
    assertNil(NS.State.pendingTeardown)
    combat(m, false)
    assertTrue(inst.root:IsShown())
    assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack")
    assertEqual(#m.blocked, 0)
end)

test("surfaces: [phase 3] WhyLines names each shown group in order, then the locks", function()
    local NS = live({})
    local cid = userCallout(NS, { name = "Ask", text = "Raid stack", channel = "raid" })
    local lines = NS.Surfaces.WhyLines("p1")
    -- the open world, solo: only the user group (an empty When) is active, and /raid is locked
    assertEqual(lines[1], "Mine: always on")
    assertEqual(lines[#lines], "Locked: you are not in a raid.")
    assertTrue(cid ~= nil)
end)

test("surfaces: [phase 3] WhyLines in a key explains the seeded set's matched row; a preview says so", function()
    local NS = live()
    assertEqual(NS.Surfaces.WhyLines("p1")[1], "Dungeon: Content")
    NS.Preview.SetPreviewAs("arena")
    local lines = NS.Surfaces.WhyLines("p1")
    assertEqual(lines[1], "Preview as: Arena")
    assertEqual(lines[2], "Arena: Content")
    NS.Preview.SetPreviewAs("off")
    NS.Preview.SetTestMode(true)
    assertEqual(NS.Surfaces.WhyLines("p1")[1], "Test mode: placeholder buttons that send nothing.")
    assertEqual(NS.Surfaces.WhyLines("p9")[1], "This pad has not been built yet.")
end)

test("surfaces: [icons] a slot carries its callout's icon color, a dial's group entry its group's", function()
    local NS = live()
    local star = NS.Icon("star")
    local cid, gid = userCallout(NS, { name = "Star", text = "go", channel = "party", icon = star,
        iconColor = "ff0000" })
    NS.Library.SetIcon("group", gid, star, "0000ff")
    -- red under: S.Slot copying name and icon only
    assertEqual(slotOf(planFor(NS), cid).iconColor, "ff0000")
    NS.Library.AddGroupToSurface("dial", "d2", gid, 1)
    local snap = NS.Situation.Current()
    local plan = NS.Surfaces.BuildDialPlan("d2", NS.db.profile.dials.d2, snap, NS.Surfaces.Deps(snap))
    local ring
    for _, r in ipairs(plan.rings) do
        for _, item in ipairs(r.items) do
            if item.kind == "ring" and item.title == "Mine" then ring = item end
        end
    end
    -- red under: the dial's group entry built without iconColor
    assertEqual(ring and ring.iconColor, "0000ff")
end)

-- ── nested groups (2026-10-18-builtins-as-groups-design.md, goal 2) ──────────────────────────

-- A parent with a callout of its own on the default pad and dial, a child active in a key and a
-- child for arenas only, each with one callout. Each child keeps its own When (inheritWhen false,
-- 2026-10-18-when-drawers-design.md §3), so its own gates it.
local function family(NS)
    local Lib = NS.Library
    local parent = Lib.CreateGroup({ name = "Raid night" })
    Lib.CreateCalloutIn(parent, { name = "Own", text = "own", channel = "party" })
    local keyed = Lib.CreateGroup({ name = "Keyed", when = { content = { mythicPlus = true } }, inheritWhen = false })
    Lib.CreateCalloutIn(keyed, { name = "Go", text = "go", channel = "party" })
    local arena = Lib.CreateGroup({ name = "Arena only", when = { content = { arena = true } }, inheritWhen = false })
    Lib.CreateCalloutIn(arena, { name = "Swap", text = "swap", channel = "party" })
    NS.SchemaRuntime.Set("group.parent", parent, keyed)
    NS.SchemaRuntime.Set("group.parent", parent, arena)
    Lib.AddGroupToSurface("pad", "p1", parent, 1)
    Lib.AddGroupToSurface("dial", "d2", parent, 1)
    return parent, keyed, arena
end

test("surfaces: [nesting] a parent draws its own section, then one per child whose When matches", function()
    local NS = live()
    local parent, keyed = family(NS)
    local plan = planFor(NS)
    assertEqual(plan.order[1], parent, "the parent is the surface's group")
    -- red under: S.Sections reading only a built-in's children
    assertEqual(plan.sections[1].groupId, parent)
    assertEqual(plan.sections[1].title, "Raid night")
    assertEqual(plan.sections[2].groupId, keyed)
    assertEqual(plan.sections[2].slots[1].line, "/p go")
    assertEqual(plan.sections[3].groupId, T.seeded(NS, "bi.mplus"), "the arena child is not active in a key")
    NS.SchemaRuntime.Set("group.enabled", false, keyed)
    plan = planFor(NS)
    assertEqual(plan.sections[2].groupId, T.seeded(NS, "bi.mplus"), "a disabled child leaves the plan")
    NS.SchemaRuntime.Set("group.enabled", false, parent)
    assertTrue(planFor(NS).order[1] ~= parent, "the parent's own gate is the whole family's")
end)

test("surfaces: [nesting] a dial draws a parent's own callouts and a ring per child whose When matches", function()
    local NS = live()
    family(NS)
    local snap = NS.Situation.Current()
    local plan = NS.Surfaces.BuildDialPlan("d2", NS.db.profile.dials.d2, snap, NS.Surfaces.Deps(snap))
    local titles, sends = {}, {}
    for _, r in ipairs(plan.rings) do
        for _, item in ipairs(r.items) do
            if item.kind == "ring" then titles[item.title] = true end
            if item.kind == "send" then sends[item.title] = r.title end
        end
    end
    assertTrue(titles["Raid night"], "the parent's ring")
    -- red under: S.BuildDialPlan reading only a built-in's children
    assertTrue(titles["Keyed"], "the active child's ring")
    assertNil(titles["Arena only"], "no ring for the child that is not active")
    assertEqual(sends["Own"], "Raid night", "the parent's own callout sits in its ring")
    assertEqual(sends["Go"], "Keyed")
end)

test("surfaces: [nesting] a parent that draws nothing leaves its surface with nothing active", function()
    local NS = live()
    local Lib, p = NS.Library, NS.db.profile
    p.pads.p1.groups, p.dials.d2.groups = {}, {}
    local parent = Lib.CreateGroup({ name = "Empty parent" })
    local arena = Lib.CreateGroup({ name = "Arena only", when = { content = { arena = true } }, inheritWhen = false })
    Lib.CreateCalloutIn(arena, { name = "Swap", text = "swap", channel = "party" })
    NS.SchemaRuntime.Set("group.parent", parent, arena)
    Lib.AddGroupToSurface("pad", "p1", parent, 1)
    Lib.AddGroupToSurface("dial", "d2", parent, 1)
    local snap = NS.Situation.Current()
    local plan = planFor(NS, snap)
    assertEqual(table.concat(plan.order, ","), parent, "the parent is active")
    assertEqual(#plan.sections, 0, "and draws nothing in a key")
    -- red under: hasActive counted from the order (#order > 0)
    assertFalse(plan.hasActive)
    assertEqual(NS.PadLayout.VisibilityDriver("always", "whenActive", plan.hasActive, false), "hide",
        "a whenActive pad hides")
    local dial = NS.Surfaces.BuildDialPlan("d2", p.dials.d2, snap, NS.Surfaces.Deps(snap))
    assertEqual(#dial.rings, 0)
    assertFalse(dial.hasActive)
    Lib.CreateCalloutIn(parent, { name = "Own", text = "own", channel = "party" })
    assertTrue(planFor(NS, snap).hasActive, "a callout of its own draws a section")
end)

test("surfaces: [inherit] a child that inherits shows wherever its parent's When matches, whatever its own says", function()
    local NS = live()
    local Lib = NS.Library
    local parent = Lib.CreateGroup({ name = "Keys", when = { content = { mythicPlus = true } } })
    local kid = Lib.CreateGroup({ name = "Arena-only node", when = { content = { arena = true } } })
    Lib.CreateCalloutIn(kid, { name = "Go", text = "go", channel = "party" })
    NS.SchemaRuntime.Set("group.parent", parent, kid)
    Lib.AddGroupToSurface("pad", "p1", parent, 1)
    local plan = planFor(NS)
    local shown = false
    for _, sec in ipairs(plan.sections) do shown = shown or sec.groupId == kid end
    -- red under: R.ActiveGroups judging the child by its own arena When
    assertTrue(shown, "in a key, by its parent's When")
end)

-- ── the slot's action lists and the arm gate (CA-M1-8, combined actions §3) ─────────────────────

local function none(fields)
    local c = { name = "Act", text = "", channel = "gameEmote", emote = false, ping = false, marker = false }
    for k, v in pairs(fields) do c[k] = v end
    return c
end

test("surfaces: [CA-M1-8] a slot carries its baked actions, chat types and locks; the skipped ones apart", function()
    local NS, m = live()
    local snap = { group = "party", instanceGroup = false, lockdown = { encounter = true } }
    m.SLASH_TARGET_MARKER1 = nil
    -- S.Slot bakes any table: a Line beside a ping (M2 lets a callout hold both; the slot already does)
    local slot = NS.Surfaces.Slot("c1", { name = "Go", text = "go", channel = "say", ping = "attack", marker = 8 },
        snap, {})
    -- red under: S.Slot baking the Line alone
    assertEqual(slot.line, "/s go\n/ping [@target,exists] 1")
    assertEqual(#slot.actions, 2)
    assertEqual(slot.actions[1].kind, "line") assertEqual(slot.actions[2].kind, "ping")
    assertEqual(#slot.skipped, 1) assertEqual(slot.skipped[1].kind, "marker")
    assertEqual(slot.skipped[1].reason, "noMarker")
    assertEqual(table.concat(slot.chatTypes, ","), "SAY")
    -- red under: S.ApplyActions still writing the single t.chatType (CA-M2-11 retires it)
    assertNil(slot.chatType)
    assertEqual(table.concat(slot.locks, ","), "lockdown")
    assertEqual(slot.lock, "lockdown")
    assertNil(slot.reason)
end)

test("surfaces: [CA-M1-8] a ping-only and a marker-only callout arm; one whose only action was skipped does not", function()
    local NS, m = live()
    local ping = userCallout(NS, none{ name = "Ping", ping = "attack" })
    local mark = userCallout(NS, none{ name = "Mark", marker = 8 })
    local pb, mb = NS.Pad.ButtonsFor("p1", ping)[1], NS.Pad.ButtonsFor("p1", mark)[1]
    -- red under: arm() gating on slot.chatType
    assertTrue(pb.qcArmed, "ping-only arms")
    assertEqual(pb:GetAttribute("macrotext"), "/ping [@target,exists] 1")
    assertTrue(mb.qcArmed, "marker-only arms")
    assertEqual(mb:GetAttribute("macrotext"), "/tm [@target,exists] !8")
    assertEqual(#pb.qcMeta.actions, 1)
    assertEqual(pb.qcMeta.actions[1].kind, "ping")
    m.SLASH_PING1 = nil
    local gone = userCallout(NS, none{ name = "NoPing", ping = "warning" })
    local slot = slotOf(planFor(NS), gone)
    assertNil(slot.line) assertEqual(slot.reason, "noPing")
    assertEqual(#slot.actions, 0) assertEqual(slot.skipped[1].reason, "noPing")
    assertFalse(NS.Pad.ButtonsFor("p1", gone)[1].qcArmed, "nothing baked, nothing armed")
end)

test("surfaces: [CA-M1-8] RefreshLocks relocks each action and lights the chip when any is lockdown", function()
    local NS = live()
    local snap = { group = "party", instanceGroup = false, lockdown = {} }
    local slot = NS.Surfaces.Slot("c1", { name = "Go", text = "go", channel = "say", ping = "attack" }, snap, {})
    assertNil(slot.lock)
    assertEqual(#slot.locks, 0)
    local plan = { sections = { { slots = { slot } } } }
    NS.State.surfacePlans = { p1 = plan }
    NS.Situation.Current = function() return { group = "party", instanceGroup = false, lockdown = { encounter = true } } end
    NS.Situation.Restamp = function() end
    NS.Surfaces.RefreshLocks()
    -- red under: RefreshLocks reading slot.concrete alone
    assertEqual(slot.lock, "lockdown")
    assertEqual(table.concat(slot.locks, ","), "lockdown")
    assertTrue(plan.lockdownChip)
end)

test("surfaces: [CA-M1-R4] the chip lights when a later action is lockdown and the first lock is not", function()
    local NS, m = live()
    m.MAXEMOTEINDEX = 80
    m.EMOTE73_TOKEN, m.EMOTE73_CMD1 = "POINT", "/point"
    NS.Emotes.Reset()
    local snap = {}
    for k, v in pairs(NS.Situation.Current()) do snap[k] = v end
    snap.lockdown = { encounter = true }
    -- a raid Line in a party (padlock notInRaid) beside an emote under the encounter lockdown
    local slot = NS.Surfaces.Slot("c1", { name = "Go", text = "go", channel = "raid", emote = "POINT" }, snap, {})
    assertEqual(table.concat(slot.locks, ","), "notInRaid,lockdown")
    assertEqual(slot.lock, "notInRaid")
    -- red under: S.SlotLockdown reading slot.lock alone
    assertTrue(NS.Surfaces.SlotLockdown(slot))
    local cid, gid = userCallout(NS, { name = "Go", text = "go", channel = "raid" })
    NS.Library.AddGroupToSurface("dial", "d2", gid, 1)
    local function dialChip(s)
        return NS.Surfaces.BuildDialPlan("d2", NS.db.profile.dials.d2, s, NS.Surfaces.Deps(s)).lockdownChip
    end
    assertFalse(planFor(NS, snap).lockdownChip, "the raid Line alone is no lockdown")
    assertFalse(dialChip(snap), "nor on the dial")
    NS.db.profile.callouts[cid].emote = "POINT"   -- two actions, as M2 allows; the slot bakes both
    local plan = planFor(NS, snap)
    assertEqual(slotOf(plan, cid).lock, "notInRaid")
    -- red under: BuildPlan or BuildDialPlan lighting the chip on slot.lock == "lockdown"
    assertTrue(plan.lockdownChip)
    assertTrue(dialChip(snap))
    NS.State.surfacePlans = { p1 = planFor(NS) }
    assertFalse(NS.State.surfacePlans.p1.lockdownChip, "no lockdown outside the encounter")
    NS.Situation.Current = function() return snap end
    NS.Situation.Restamp = function() end
    NS.Surfaces.RefreshLocks()
    -- red under: RefreshLocks lighting the chip on slot.lock == "lockdown"
    assertTrue(NS.State.surfacePlans.p1.lockdownChip)
end)

-- ── the single chatType is retired (CA-M2-11, combined actions §3) ─────────────────────────────

test("surfaces: [CA-M2-11] no addon file reads or writes slot.chatType or meta.chatType", function()
    local hits = {}
    for _, rel in ipairs(T.loadAddon.tocFiles) do
        if rel:match("%.lua$") then
            local fh = assert(io.open(T.root .. "/" .. rel, "rb"))
            local src = fh:read("*a")
            fh:close()
            local n = 0
            for line in src:gmatch("[^\n]+") do
                n = n + 1
                -- red under: Surfaces' t.chatType = t.chatTypes[1], Pad's meta chatType = slot.chatType
                for _, pat in ipairs({ "slot%.chatType%f[^%w_]", "meta%.chatType%f[^%w_]", "t%.chatType%f[^%w_]",
                    "chatType = slot%.", "chatType = t%." }) do
                    if line:find(pat) then hits[#hits + 1] = rel .. ":" .. n end
                end
            end
        end
    end
    assertEqual(#hits, 0, table.concat(hits, ", "))
end)

test("surfaces: [CA-M2-11] an armed button's meta carries chatTypes and no single chatType", function()
    local NS = live()
    local cid = userCallout(NS, { name = "Go", text = "go", channel = "party" })
    local b = NS.Pad.ButtonsFor("p1", cid)[1]
    assertTrue(b.qcArmed)
    assertEqual(table.concat(b.qcMeta.chatTypes, ","), "PARTY")
    assertNil(b.qcMeta.chatType)
end)
