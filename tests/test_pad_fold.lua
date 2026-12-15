-- tests/test_pad_fold.lua — the Comms Pad folds to its header row (MIN-QC, Ka0sAddonsCommonTasks
-- docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md, ruling D1 B; standalone-windows, *The minimize
-- mark*, WowAddonStandards v2.132.0). The pad keeps its own fold (a protected root, PadLayout's box by
-- the growth edge) behind the library's stock minimize mark.
--
-- The characterization cases came first, green before the change: a fold hides every button and
-- shrinks the root to its header, an expand gives the same box back, the saved point and the layout
-- are never written, the anchor stays on the growth edge, and combat refuses with one line. The rest
-- came with the change, each red before it: the mark is the library's stock `spec.minimize`, the state
-- is the `pad.collapsed` profile row (a pad stored before it reads expanded), the face turns only on a
-- change of state, and a `/qc set` in combat waits for its end. The pad has no resize grip: its size is
-- PadLayout's, from its buttons, so there is no grip to hide.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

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

-- ── the stock mark and the stored state (MIN-QC) ──────────────────────────────────────────────────

test("pad fold: the header's minimize mark is the library's stock mark, and a click folds and expands", function()
    local NS, _, inst = applied()
    local hb = inst.header.headerButtons
    -- red under: the "-" word extra keyed "collapse" (before MIN-QC)
    assertTrue(hb.minimize ~= nil and hb.minimize == inst.header.qcCollapse, "spec.minimize's mark")
    assertNil(hb.extras.collapse, "no word extra of the pad's own")
    assertFalse(hb.minimize:GetMinimized(), "expanded: the minimize face")
    hb.minimize:__fire("OnClick", "LeftButton")
    assertEqual(pulls(NS), 0, "a click folds")
    assertTrue(hb.minimize:GetMinimized(), "folded: the expand face")
    hb.minimize:__fire("OnClick", "LeftButton")
    assertTrue(pulls(NS) > 0, "a second click expands")
    assertFalse(hb.minimize:GetMinimized())
end)

test("pad fold: the folded state is the pad.collapsed profile row, and a stored fold comes back folded", function()
    local NS, _, inst = applied()
    local pad = NS.db.profile.pads.p1
    assertEqual(pad.collapsed, false, "a new pad is made expanded")
    pad.collapsed = nil   -- a pad stored before the row: no key
    assertFalse(NS.Pad.IsCollapsed("p1"), "no key reads expanded")
    -- red under: the session table NS.State.padCollapsed (before MIN-QC)
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertEqual(pad.collapsed, true, "stored in the profile")
    assertEqual(NS.SchemaRuntime.Get("pad.collapsed", "p1"), true, "through the seam")
    -- a rebuild from the profile (a /reload, a profile switch) draws what is stored
    assertTrue(NS.Pad.Apply("p1", planFor(NS)))
    assertEqual(pulls(NS), 0, "still folded after a rebuild")
    assertTrue(inst.header.qcCollapse:GetMinimized())
    pad.collapsed = nil
    assertTrue(NS.Pad.Apply("p1", planFor(NS)))
    assertTrue(pulls(NS) > 0, "no key: expanded")
    assertFalse(inst.header.qcCollapse:GetMinimized())
end)

test("pad fold: a fold writes the collapsed key alone, never the pad's size, point or look", function()
    local NS = applied()
    local pad = NS.db.profile.pads.p1
    pad.point = { "TOP", "TOP", 0, -200 }
    local before = {}
    for k, v in pairs(pad) do
        if k ~= "collapsed" then before[k] = type(v) == "table" and snapshot(v) or tostring(v) end
    end
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    for k, v in pairs(before) do
        local now = pad[k]
        assertEqual(type(now) == "table" and snapshot(now) or tostring(now), v, k .. " untouched")
    end
end)

test("pad fold: the mark's face turns only when the state changes, not on every rebuild", function()
    local NS, _, inst = applied()
    local c = inst.header.qcCollapse
    local set, calls = c.SetMinimized, 0
    c.SetMinimized = function(self, on)
        calls = calls + 1
        return set(self, on)
    end
    for _ = 1, 3 do assertTrue(NS.Pad.Apply("p1", planFor(NS))) end
    -- red under: PaintHeader calling SetMinimized on every pass
    assertEqual(calls, 0, "three rebuilds, no repaint of the mark")
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertEqual(calls, 1, "a fold turns it once")
    assertTrue(NS.Pad.Apply("p1", planFor(NS)))
    assertEqual(calls, 1, "a rebuild after it, none")
end)

test("pad fold: /qc set pad.collapsed in combat is stored and laid out when combat ends", function()
    local NS, m = applied()
    combat(m, true)
    assertTrue(NS.SchemaRuntime.Set("pad.collapsed", true, "p1"))
    assertEqual(NS.db.profile.pads.p1.collapsed, true, "stored at once")
    assertTrue(pulls(NS) > 0, "the protected root waits")
    assertEqual(#m.blocked, 0)
    combat(m, false)
    assertEqual(pulls(NS), 0, "folded when combat ends")
    assertEqual(#m.blocked, 0)
end)

-- ── test mode and the previews (TS-4, 2026-12-14 test/sim re-look) ─────────────────────────────────

-- A characterization case: it passed on arrival. Its red-under was checked by planting each break named
-- below in modules/Pad.lua and seeing it fail (docs/test-sim/2026-12-14/04_PLAN.md).
test("pad fold: [TS-4] a folded pad keeps the TEST MODE handle label in test mode and PREVIEW under Preview as, shows no placeholder, and test mode writes no pad.collapsed", function()
    local NS, m, inst = applied()
    local pad = NS.db.profile.pads.p1
    local function placeholders() return #NS.Pad.ButtonsFor("p1", "test.1.1") end
    -- expanded: test mode draws its placeholders and leaves the fold alone
    assertTrue(NS.Preview.SetTestMode(true))
    assertTrue(placeholders() > 0, "expanded: the placeholders drawn")
    assertEqual(pad.collapsed, false, "test mode writes no fold")
    assertTrue(NS.Preview.SetTestMode(false))
    -- folded, then test mode
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertTrue(NS.Preview.SetTestMode(true))
    -- red under: finishApply skipping the handle's label while the pad is folded
    assertTrue(inst.handle.label:GetText():find("TEST MODE", 1, true) ~= nil, inst.handle.label:GetText())
    -- red under: a test plan laying out its buttons whatever the fold says
    assertEqual(placeholders(), 0, "folded: no placeholder")
    -- red under: SetTestMode expanding the pad (writing pad.collapsed = false)
    assertEqual(pad.collapsed, true, "the fold stays stored")
    assertTrue(inst.header.qcCollapse:GetMinimized(), "the mark shows the expand face")
    -- expanding under test mode shows the four test groups, and the player's fold is what is stored
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertTrue(placeholders() > 0, "expanded under test mode: the placeholders")
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertTrue(NS.Preview.SetTestMode(false))
    assertEqual(pad.collapsed, true, "test mode off: the fold the player left")
    -- folded under Preview as: the PREVIEW mark, no previewed button
    assertTrue(NS.Preview.SetPreviewAs("world"))
    assertTrue(inst.handle.label:GetText():find("PREVIEW", 1, true) ~= nil, inst.handle.label:GetText())
    local shown = 0
    for _, cid in pairs(NS.db.profile.groups[NS.db.profile.pads.p1.groups[1]].callouts or {}) do
        shown = shown + #NS.Pad.ButtonsFor("p1", cid)
    end
    assertEqual(shown, 0, "folded: no previewed button")
    assertTrue(NS.Preview.SetPreviewAs(nil))
    assertEqual(pad.collapsed, true)
    assertEqual(#m.blocked, 0)
end)
