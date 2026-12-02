-- tests/test_pad_place.lua — the pad's drag strip on the DragHandle place spec (PS-QC, LibKa0s#120,
-- WidgetsDragPlace minor 1). The library places the strip on the pad's growth edge, spans it at the
-- pad's width and flips it to the other side when it would leave the screen; the pad still says when
-- it shows and still saves its own point (no onDrop, no snap). Because the place spec has no onDrop,
-- the library re-places only on the strip's show and hide and on the root's size change, so every
-- host move path calls handle:Place(): a drag stop, a position reset, the layout pass and a profile
-- change (through the layout pass). test_pad.lua's [B2], [R3] and [bg buttons] cases pin where the
-- strip sits and how wide it is, test_pad_close.lua its three marks; these pin who places it and the flip.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

local function live()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")
    NS.SchemaRuntime.Set("locked", false)
    return NS, m
end

local function planFor(NS)
    local snap = NS.Situation.Current()
    return NS.Surfaces.BuildPlan("p1", NS.db.profile.pads.p1, snap, NS.Surfaces.Deps(snap))
end

local function pointsOf(frame)
    local out = {}
    for i = 1, #(frame.__points or {}) do
        local p, rel, relPoint, x, y = frame:GetPoint(i)
        out[#out + 1] = table.concat({ tostring(p), rel == nil and "nil" or (rel.__name or "frame"),
            tostring(relPoint), tostring(x), tostring(y) }, ",")
    end
    return table.concat(out, " | ")
end

-- The gap between the drag strip and the pad: the library's DRAG_HANDLE.GAP (2 px).
local function gap(m) return m.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE.GAP end

-- Count the host's handle:Place() calls while `fn` runs.
local function placesDuring(inst, fn)
    local n, place = 0, inst.handle.Place
    inst.handle.Place = function(self, ...)
        n = n + 1
        return place(self, ...)
    end
    fn()
    inst.handle.Place = place
    return n
end

-- A 1920 x 1080 screen at scale 1, and the pad's root at `top` (its top edge) and `height` tall.
local function screen(m, inst, top, height)
    rawset(m.UIParent, "GetTop", function() return 1080 end)
    rawset(m.UIParent, "GetBottom", function() return 0 end)
    rawset(m.UIParent, "GetEffectiveScale", function() return 1 end)
    inst.root.GetTop = function() return top end
    inst.root.GetBottom = function() return top - height end
end

test("pad place: the strip is built on the place spec, its extent the pad's root, its side the growth's", function()
    local NS, m = live()
    NS.Pad.Apply("p1", planFor(NS))
    local inst = NS.Pad.Instance("p1")
    -- red under: MakeDragHandle without `place` (the handle has no Place, Extent or Side)
    assertEqual(type(inst.handle.Place), "function", "a place-spec handle")
    assertTrue(inst.handle:Extent() == inst.root, "the extent is the whole pad")
    assertEqual(inst.handle:Side(), "TOP", "down growth: the strip on top")
    assertFalse(inst.handle:IsFlipped())
    NS.db.profile.pads.p1.layout.growth = "rightUp"
    NS.Pad.Apply("p1", planFor(NS))
    assertEqual(inst.handle:Side(), "BOTTOM", "up growth: the strip below")
    assertEqual(pointsOf(inst.handle), "TOP,QuickCommsPadp1,BOTTOM,0," .. -gap(m))
end)

-- `fn` with the rebuild a save sends held off: a save broadcasts LIBRARY_CHANGED, and the rebuild it
-- runs places the strip too, which would hide a move path that forgot to.
local function withoutRebuild(NS, fn)
    local apply = NS.Pad.Apply
    NS.Pad.Apply = function() return false end
    fn()
    NS.Pad.Apply = apply
end

test("pad place: every move path places the strip: the layout pass, a drag stop, a reset, a profile change", function()
    local NS, m = live()
    NS.Pad.Apply("p1", planFor(NS))
    local inst = NS.Pad.Instance("p1")
    -- red under: Pad.ApplyLock showing the strip without handle:Place()
    assertTrue(placesDuring(inst, function() NS.Pad.Apply("p1", planFor(NS)) end) >= 1, "the layout pass")
    -- red under: savePoint saving the point without handle:Place()
    withoutRebuild(NS, function()
        assertEqual(placesDuring(inst, function()
            inst.handle:__fire("OnDragStart")
            inst.root:ClearAllPoints()
            inst.root:SetPoint("TOPLEFT", m.UIParent, "TOPLEFT", 25, -35)
            inst.handle:__fire("OnDragStop")
        end), 1, "a drag stop")
    end)
    assertEqual(table.concat(NS.db.profile.pads.p1.point, ","), "TOPLEFT,TOPLEFT,25,-35", "the pad still saves its point")
    -- red under: Pad.ResetPositions re-anchoring the root without handle:Place()
    withoutRebuild(NS, function()
        assertEqual(placesDuring(inst, function() NS.Pad.ResetPositions(true) end), 1, "a position reset")
    end)
    assertNil(NS.db.profile.pads.p1.point)
    assertTrue(placesDuring(inst, function() NS.addon.db:SetProfile("Other") end) >= 1, "a profile change")
end)

test("pad place: a down-growing pad at the top of the screen flips its strip below; a drag away flips it back", function()
    local NS, m = live()
    NS.Pad.Apply("p1", planFor(NS))
    local inst = NS.Pad.Instance("p1")
    -- The pad's top edge 5 px under the screen's: the strip (2 + 18 px above it) would leave the screen.
    screen(m, inst, 1075, 200)
    inst.handle:__fire("OnDragStart")
    inst.root:ClearAllPoints()
    inst.root:SetPoint("TOPLEFT", m.UIParent, "TOPLEFT", 25, -5)
    inst.handle:__fire("OnDragStop")
    -- red under: the drag stop not calling handle:Place() (the strip stays above, off the screen)
    assertTrue(inst.handle:IsFlipped(), "flipped")
    assertEqual(inst.handle:Side(), "BOTTOM")
    assertEqual(pointsOf(inst.handle), "TOP,QuickCommsPadp1,BOTTOM,0," .. -gap(m))
    assertEqual(table.concat(NS.db.profile.pads.p1.point, ","), "TOPLEFT,TOPLEFT,25,-5",
        "the flip moves the strip, never the saved point")
    -- The header row stays on the growth edge: the flip is the strip's alone.
    assertEqual(pointsOf(inst.header), "TOPLEFT,QuickCommsPadp1,TOPLEFT,2,-2 | TOPRIGHT,QuickCommsPadp1,TOPRIGHT,-2,-2")
    screen(m, inst, 700, 200)
    inst.handle:__fire("OnDragStart")
    inst.handle:__fire("OnDragStop")
    assertFalse(inst.handle:IsFlipped(), "room above again")
    assertEqual(pointsOf(inst.handle), "BOTTOM,QuickCommsPadp1,TOP,0," .. gap(m))
end)

test("pad place: a position reset re-places the strip off a flipped side", function()
    local NS, m = live()
    NS.Pad.Apply("p1", planFor(NS))
    local inst = NS.Pad.Instance("p1")
    screen(m, inst, 1075, 200)
    NS.Pad.Instance("p1").handle:Place()
    assertTrue(inst.handle:IsFlipped())
    -- The default point (TOP, CENTER, 0, -150) has room above.
    screen(m, inst, 390, 200)
    NS.Pad.ResetPositions(true)
    -- red under: Pad.ResetPositions not calling handle:Place()
    assertFalse(inst.handle:IsFlipped(), "back on top")
    assertEqual(pointsOf(inst.handle), "BOTTOM,QuickCommsPadp1,TOP,0," .. gap(m))
end)
