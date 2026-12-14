-- tests/test_pad_fold.lua — the Comms Pad folds to its header row (MIN-QC, Ka0sAddonsCommonTasks
-- docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md, ruling D1 B; standalone-windows, *The minimize
-- mark*, WowAddonStandards v2.132.0). The pad keeps its own fold (a protected root, PadLayout's box by
-- the growth edge) behind the library's stock minimize mark.
--
-- The characterization cases came first, green before the change: a fold hides every button and
-- shrinks the root to its header, an expand gives the same box back, the saved point and the layout
-- are never written, the anchor stays on the growth edge, and combat refuses with one line.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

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

local function planFor(NS)
    local snap = NS.Situation.Current()
    return NS.Surfaces.BuildPlan("p1", NS.db.profile.pads.p1, snap, NS.Surfaces.Deps(snap))
end

local function applied(growth)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")
    if growth then NS.db.profile.pads.p1.layout.growth = growth end
    assertTrue(NS.Pad.Apply("p1", planFor(NS)))
    return NS, m, NS.Pad.Instance("p1")
end

local function pulls(NS) return #NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.pull")) end

local function anchor(inst)
    local p, _, rp, x, y = inst.root:GetPoint(1)
    return table.concat({ tostring(p), tostring(rp), tostring(x), tostring(y) }, ",")
end

local function snapshot(t)
    local out = {}
    for k, v in pairs(t) do out[#out + 1] = tostring(k) .. "=" .. tostring(v) end
    table.sort(out)
    return table.concat(out, ";")
end

test("pad fold: a fold hides every button and leaves the header; an expand gives the same box back", function()
    local NS, _, inst = applied()
    local w, h = inst.root.__w, inst.root.__h
    assertTrue(pulls(NS) > 0, "expanded: the buttons drawn")
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertEqual(pulls(NS), 0, "folded: no button")
    assertTrue(inst.root.__h >= inst.header.__h, "folded: the root still holds the header row")
    assertTrue(inst.root.__h < h, "folded: shorter than expanded")
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertTrue(pulls(NS) > 0, "expanded again: the buttons back")
    assertEqual(inst.root.__w, w, "the same width")
    assertEqual(inst.root.__h, h, "the same height")
end)

test("pad fold: a fold writes no saved point and no layout, and the anchor stays on the growth edge", function()
    for _, growth in ipairs({ "right", "up" }) do
        local NS, _, inst = applied(growth)
        local pad = NS.db.profile.pads.p1
        pad.point = { "TOPLEFT", "TOPLEFT", 40, -60 }
        assertTrue(NS.Pad.Apply("p1", planFor(NS)))
        local before, layout = anchor(inst), snapshot(pad.layout)
        assertTrue(NS.Pad.ToggleCollapsed("p1"))
        assertEqual(table.concat(pad.point, ","), "TOPLEFT,TOPLEFT,40,-60", growth .. ": the saved point untouched")
        assertEqual(snapshot(pad.layout), layout, growth .. ": the layout untouched")
        assertEqual(anchor(inst), before, growth .. ": the root's anchor unmoved while folded")
        assertTrue(NS.Pad.ToggleCollapsed("p1"))
        assertEqual(anchor(inst), before, growth .. ": and after the expand")
    end
end)

test("pad fold: combat refuses a fold and an expand with one line and touches no protected frame", function()
    local NS, m, inst = applied()
    local h = inst.root.__h
    combat(m, true)
    m.prints = {}
    assertFalse(NS.Pad.ToggleCollapsed("p1"))
    assertEqual(#m.prints, 1, "one line")
    assertEqual(inst.root.__h, h, "unchanged")
    assertEqual(#m.blocked, 0)
    combat(m, false)
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    combat(m, true)
    m.prints = {}
    assertFalse(NS.Pad.ToggleCollapsed("p1"), "the expand is refused too")
    assertEqual(#m.prints, 1)
    assertEqual(pulls(NS), 0, "still folded")
    assertEqual(#m.blocked, 0)
end)

test("pad fold: a left click on the header row folds and expands; another button does not", function()
    local NS, _, inst = applied()
    inst.header:__fire("OnMouseUp", "RightButton")
    assertTrue(pulls(NS) > 0, "a right click: nothing")
    inst.header:__fire("OnMouseUp", "LeftButton")
    assertEqual(pulls(NS), 0, "a left click folds")
    inst.header:__fire("OnMouseUp", "LeftButton")
    assertTrue(pulls(NS) > 0, "and expands")
end)
