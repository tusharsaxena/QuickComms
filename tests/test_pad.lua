-- tests/test_pad.lua — modules/Pad.lua (spec §10): the pad's frames and buttons. Each button is a pooled
-- secure send button armed with its baked line; a refused button is disarmed; visibility goes through
-- the state driver; the drag strip shows while unlocked, and will not drag while locked or in combat.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }
local AB = { inInstance = true, instanceType = "pvp", instanceID = 2107, inGroup = true, inRaid = true,
    inInstanceGroup = true }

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

local function live(inputs)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return inputs or MPLUS end
    NS.Situation.RefreshNow("test")
    return NS, m
end

local function planFor(NS)
    local snap = NS.Situation.Current()
    return NS.Surfaces.BuildPlan("p1", NS.db.profile.pads.p1, snap, NS.Surfaces.Deps(snap))
end

local function applied(inputs)
    local NS, m = live(inputs)
    assertTrue(NS.Pad.Apply("p1", planFor(NS)))
    return NS, m
end

local function pull(NS) return NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.pull"))[1] end

test("pad: the default pad shows the M+ callouts, each button armed with its baked line", function()
    local NS, m = applied()
    local inst = NS.Pad.Instance("p1")
    assertEqual(inst.root.__name, "QuickCommsPadp1")
    assertTrue(inst.root:IsShown())
    local _, active = NS.Pool.Counts(inst.buttons)
    -- Raid marks' nine and Pings' four after them: always available, on a fresh profile's pad (QC-23b)
    -- and the R8-QC2 library sets active in a key: Leader tools' seven, Loot and status' five, Focus and assist's five;
    -- Social's eight (R8-QC3)
    assertEqual(active, 71, "Dungeon's twelve and In Group's twelve (owner, 2026-11-14), Raid marks', World markers' (R8-QC1), Pings', R8-QC2's")
    local button = pull(NS)
    assertEqual(button:GetAttribute("type"), "macro")
    assertEqual(button:GetAttribute("macrotext"), "/p Pulling next pack")
    assertEqual(button.qcLabel:GetText(), "Pulling")
    assertTrue(button.qcTag == nil, "no channel letter on the button")
    assertEqual(NS.PadRender.TooltipLines(button.qcSlot)[3], "Channel: |cffababffParty|r", "the tooltip names it")
    m.__click(button)
    assertEqual(m.sentMacros[#m.sentMacros].text, "/p Pulling next pack")
    assertEqual(inst.header.qcSituation:GetText(), "Quick Comms: M+ +12")
end)

test("pad: [review 5] a refused button is dimmed and disarmed: a click sends and reports nothing", function()
    local NS, m = live()
    local cid = NS.Library.CreateCallout({ name = "Bad", text = "/run x", channel = "party" })
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    cid = NS.Library.AddToGroup(gid, cid)
    NS.Library.AddGroupToSurface("pad", "p1", gid, 1)
    NS.Pad.Apply("p1", planFor(NS))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertNil(button:GetAttribute("type"))
    assertNil(button:GetAttribute("macrotext"))
    assertTrue(button.qcDim:IsShown())
    assertEqual(NS.PadRender.TooltipLines(button.qcSlot)[2], "Callout text cannot start with /.")
    local heard = 0
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SEND_RESULT, function() heard = heard + 1 end)
    local before = #m.sentMacros
    m.__click(button)
    assertEqual(#m.sentMacros, before)
    assertEqual(heard, 0)
    assertEqual(pull(NS):GetAttribute("type"), "macro", "the other buttons still send")
end)

test("pad: [review 4] a hidden or locked pad still rebuilds; the driver hides; the strip stays hidden", function()
    local NS, m = live()
    NS.SchemaRuntime.Set("locked", true)   -- a new profile starts unlocked (owner, 2026-10-22)
    NS.SchemaRuntime.Set("visibility", "never")
    NS.Pad.Apply("p1", planFor(NS))
    local inst = NS.Pad.Instance("p1")
    assertFalse(inst.root:IsShown())
    assertEqual(m.stateDrivers[inst.root].visibility, "hide")
    assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack", "re-armed while hidden")
    assertTrue(NS.Setting("locked"))
    assertFalse(inst.handle:IsShown(), "locked: no drag strip")
    NS.SchemaRuntime.Set("visibility", "always")
    NS.Pad.Apply("p1", planFor(NS))
    assertTrue(inst.root:IsShown())
    NS.SchemaRuntime.Set("locked", false)
    NS.Pad.ApplyLock()
    assertTrue(inst.handle:IsShown())
    NS.db.profile.pads.p1.look.visibility = "outOfCombat"
    NS.Pad.Apply("p1", planFor(NS))
    combat(m, true)
    assertFalse(inst.root:IsShown(), "the driver hides it in combat")
    assertEqual(#m.blocked, 0)
end)

test("pad: a rebuild with fewer buttons parks the rest, disarmed, for the next", function()
    local NS = applied()
    local inst = NS.Pad.Instance("p1")
    -- M+ alone: In Group (active in any party, bg buttons), Raid marks and Pings off before the count
    NS.SchemaRuntime.Set("group.enabled", false, T.seeded(NS, "bi.group"))
    T.alwaysOff(NS)
    NS.Pad.Apply("p1", planFor(NS))
    local before = NS.SendEngine.ButtonCount()   -- the pad's twelve buttons and the default dial's wedges
    NS.SchemaRuntime.Set("group.enabled", false, T.seeded(NS, "bi.mplus"))
    NS.Pad.Apply("p1", planFor(NS))
    local free, active = NS.Pool.Counts(inst.buttons)
    assertEqual(active, 0)
    assertEqual(free, 71, "the buttons Dungeon, In Group, Raid marks, World markers, Pings and the R8 sets drew, parked")
    assertEqual(#NS.SendEngine.ArmedButtons(), 0)
    NS.SchemaRuntime.Set("group.enabled", true, T.seeded(NS, "bi.mplus"))
    NS.Pad.Apply("p1", planFor(NS))
    assertEqual(NS.SendEngine.ButtonCount(), before, "the same buttons, reused")
end)

test("pad: [registry] no file but Library writes a surface's point", function()
    for _, rel in ipairs(T.loadAddon.tocFiles) do
        if rel ~= "modules/Library.lua" then
            local fh = assert(io.open(T.root .. "/" .. rel, "rb"))
            local src = fh:read("*a"):gsub("%-%-[^\r\n]*", "")
            fh:close()
            -- red under: write `pad.point = …` in modules/Pad.lua instead of calling SetSurfacePoint
            assertTrue(not src:find("%.point%s*=[^=]"), rel .. " writes a surface's point")
        end
    end
end)

test("pad: the drag saves the point; locked or in combat it does not move; Reset position clears it", function()
    local NS, m = applied()
    NS.SchemaRuntime.Set("locked", true)   -- a new profile starts unlocked (owner, 2026-10-22)
    local inst = NS.Pad.Instance("p1")
    local p, _, _, _, y = inst.root:GetPoint(1)
    assertEqual(p, "TOP")
    assertEqual(y, -150)
    local function drag(x, yy)
        inst.handle:__fire("OnDragStart")
        inst.root:ClearAllPoints()
        inst.root:SetPoint("TOPLEFT", m.UIParent, "TOPLEFT", x, yy)
        inst.handle:__fire("OnDragStop")
    end
    drag(10, -10)
    assertNil(NS.db.profile.pads.p1.point, "locked: canDrag refuses")
    NS.SchemaRuntime.Set("locked", false)
    drag(40, -60)
    assertEqual(table.concat(NS.db.profile.pads.p1.point, ","), "TOPLEFT,TOPLEFT,40,-60")
    NS.Pad.ResetPositions()
    assertNil(NS.db.profile.pads.p1.point)
    p = inst.root:GetPoint(1)
    assertEqual(p, "TOP")
end)

-- Combat can begin while the player is already dragging: canDrag only guards the start. The pad
-- ends the drag itself on the combat edge, so the strip's OnDragStop never calls the protected
-- root's StopMovingOrSizing in combat.
local function startDrag(NS, m)
    NS.SchemaRuntime.Set("locked", false)
    local inst = NS.Pad.Instance("p1")
    inst.handle:__fire("OnDragStart")
    inst.root:ClearAllPoints()
    inst.root:SetPoint("TOPLEFT", m.UIParent, "TOPLEFT", 25, -35)
    return inst
end

test("pad: [fix 1] combat starting mid-drag ends the drag on the edge; the stop is never blocked", function()
    local NS, m = applied()
    local inst = startDrag(NS, m)
    combat(m, true)
    -- red under: drop the pad's RESTRICTION_CHANGED receiver (the strip then stops the root in combat)
    inst.handle:__fire("OnDragStop")
    assertEqual(#m.blocked, 0)
    assertEqual(table.concat(NS.db.profile.pads.p1.point, ","), "TOPLEFT,TOPLEFT,25,-35")
    assertNil(inst.dragging)
end)

test("pad: [fix 1] a drag caught after lockdown began is stopped and saved when combat ends", function()
    local NS, m = applied()
    local inst = startDrag(NS, m)
    m.__setCombat(true)
    m.__fire("PLAYER_REGEN_DISABLED")
    inst.handle:__fire("OnDragStop")
    assertEqual(#m.blocked, 0)
    assertNil(NS.db.profile.pads.p1.point, "deferred until combat ends")
    combat(m, false)
    assertEqual(#m.blocked, 0)
    assertEqual(table.concat(NS.db.profile.pads.p1.point, ","), "TOPLEFT,TOPLEFT,25,-35")
end)

test("pad: tabs show one section; the wheel steps them out of combat and is refused in it", function()
    local NS, m = live(AB)
    NS.db.profile.pads.p1.groupsAs = "tabs"
    NS.Pad.Apply("p1", planFor(NS))
    -- Arathi Basin's own set comes first (phase 4), so its own map-wide callouts are the first tab
    -- (groups polish), then its first node by name.
    assertEqual(#NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.bg.ab.hold")), 1)
    assertEqual(#NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.bg.ab.blacksmith.attack")), 0)
    assertTrue(NS.Pad.Wheel("p1", -1))
    assertEqual(#NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.bg.ab.blacksmith.attack")), 1)
    assertTrue(NS.Pad.Wheel("p1", -1))
    assertEqual(#NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.bg.ab.farm.attack")), 1)
    combat(m, true)
    assertFalse(NS.Pad.Wheel("p1", -1))
    assertEqual(#NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.bg.ab.farm.attack")), 1, "unchanged in combat")
    assertEqual(#m.blocked, 0)
end)

test("pad: collapse hides the buttons out of combat and is refused, with one line, in it", function()
    local NS, m = applied()
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    assertEqual(#NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.pull")), 0)
    assertTrue(NS.Pad.Instance("p1").header.qcCollapse:GetMinimized(), "the mark's expand face (MIN-QC)")
    assertTrue(NS.Pad.ToggleCollapsed("p1"))
    combat(m, true)
    m.prints = {}
    assertFalse(NS.Pad.ToggleCollapsed("p1"))
    assertEqual(#m.prints, 1)
    assertEqual(#m.blocked, 0)
end)

test("pad: a send result flashes its buttons; a press dims every button for the guard window", function()
    local NS, m = applied()
    local button = pull(NS)
    NS.addon:SendMessage(NS.MSG.SEND_RESULT, T.seeded(NS, "bi.mplus.pull"), "p1", "dropped")
    assertTrue(button.qcFlash:IsShown())
    m.__fireTimers()
    assertFalse(button.qcFlash:IsShown())
    m.__click(button)
    local other = NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.lust"))[1]
    assertTrue(other.qcCool:IsShown(), "the guard is global: every button dims")
    m.__fireTimers()
    assertFalse(other.qcCool:IsShown())
end)

test("pad: the fade follows the mouse and combat through SetAlpha alone", function()
    local NS, m = applied()
    local inst = NS.Pad.Instance("p1")
    NS.db.profile.pads.p1.look.fade = "mouseover"
    NS.Pad.ApplyAlpha("p1")
    assertEqual(inst.root:GetAlpha(), 0.4)
    NS.Pad.SetHover("p1", true)
    assertEqual(inst.root:GetAlpha(), 1)
    NS.Pad.SetHover("p1", false)
    assertEqual(inst.root:GetAlpha(), 0.4)
    combat(m, true)
    NS.Pad.SetHover("p1", true)
    assertEqual(inst.root:GetAlpha(), 1, "SetAlpha is allowed in combat")
    assertEqual(#m.blocked, 0)
end)

test("pad: Sync releases a pad no plan names: hidden, its buttons disarmed", function()
    local NS = applied()
    NS.Pad.Sync({})
    local inst = NS.Pad.Instance("p1")
    assertFalse(inst.root:IsShown())
    for _, b in ipairs(NS.SendEngine.ArmedButtons()) do assertTrue(b.qcMeta.surfaceId ~= "p1", "only the dial's stay armed") end
    assertFalse(inst.live)
end)

-- ── the fix wave ────────────────────────────────────────────────────────────────────────────

local function pointOf(inst)
    local p, _, rel, x, y = inst.root:GetPoint(1)
    return table.concat({ tostring(p), tostring(rel), tostring(x), tostring(y) }, ",")
end

local function userGroup(NS, fields)
    local cid = assert(NS.Library.CreateCallout(fields))
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    cid = NS.Library.AddToGroup(gid, cid)
    NS.Library.AddGroupToSurface("pad", "p1", gid, 1)
    return cid
end

test("pad: [fix wave] a profile switch, a switch back and a profile reset each move the pad to that profile's point", function()
    local NS = live()
    local inst = NS.Pad.Instance("p1")
    NS.Library.SetSurfacePoint("pad", "p1", { "TOPLEFT", "TOPLEFT", 40, -60 })
    NS.Pad.Apply("p1", planFor(NS))
    assertEqual(pointOf(inst), "TOPLEFT,TOPLEFT,40,-60")
    NS.addon.db:SetProfile("Other")
    -- red under: drop the applyPoint in Pad.Apply (the frame keeps Default's place)
    assertEqual(pointOf(inst), "TOP,CENTER,0,-150", "Other has no point: the default")
    NS.addon.db:SetProfile("Default")
    assertEqual(pointOf(inst), "TOPLEFT,TOPLEFT,40,-60", "back to Default's own point")
    NS.addon.db:ResetProfile()
    assertNil(NS.db.profile.pads.p1.point)
    assertEqual(pointOf(inst), "TOP,CENTER,0,-150", "reset: the default")
end)

test("pad: [fix wave] a rebuild during a drag leaves the dragged frame where the cursor has it", function()
    local NS, m = applied()
    local inst = startDrag(NS, m)
    NS.Pad.Apply("p1", planFor(NS))
    assertEqual(pointOf(inst), "TOPLEFT,TOPLEFT,25,-35")
    inst.handle:__fire("OnDragStop")
    assertEqual(table.concat(NS.db.profile.pads.p1.point, ","), "TOPLEFT,TOPLEFT,25,-35")
end)

local function countStops(inst)
    local n = { 0 }
    local orig = inst.root.StopMovingOrSizing
    inst.root.StopMovingOrSizing = function(self, ...)
        n[1] = n[1] + 1
        return orig(self, ...)
    end
    return n
end

test("pad: [fix wave] a held drag survives a profile switch in combat: stopped at combat end, nothing blocked", function()
    local NS, m = applied()
    local inst = startDrag(NS, m)
    local stops = countStops(inst)
    m.__setCombat(true)
    m.__fire("PLAYER_REGEN_DISABLED")
    NS.addon.db:SetProfile("Other")
    -- red under: the profile switch drops the whole combat-end queue (padDrag with it)
    assertTrue(NS.SendEngine.Snapshot()[1] == "padDrag", "padDrag kept")
    combat(m, false)
    assertEqual(stops[1], 1, "the root is stopped once combat ends")
    assertEqual(#m.blocked, 0)
    assertNil(NS.db.profile.pads.p1.point, "the old profile's drag is not saved into Other")
    assertEqual(pointOf(inst), "TOP,CENTER,0,-150", "Other's place")
end)

test("pad: [fix wave] a held drag on a stand-down in combat is stopped by the held teardown", function()
    local NS, m = applied()
    local inst = startDrag(NS, m)
    local stops = countStops(inst)
    m.__setCombat(true)
    m.__fire("PLAYER_REGEN_DISABLED")
    NS.SchemaRuntime.Set("enabled", false)
    combat(m, false)
    -- red under: drop the held-drag stop in Pad.Release
    assertEqual(stops[1], 1)
    assertEqual(#m.blocked, 0)
end)

test("pad: [fix wave] a locked button's press is not tracked: no guard, no drop, one lock note", function()
    local NS, m = live({})
    local cid = userGroup(NS, { name = "Inc", text = "Incoming", channel = "party" })
    NS.Pad.Apply("p1", planFor(NS))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertEqual(button:GetAttribute("macrotext"), "/p Incoming", "locked, still armed")
    assertTrue(button.qcLock:IsShown())
    local heard = {}
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SEND_RESULT, function(_, _, _, what) heard[#heard + 1] = what end)
    m.prints = {}
    m.__now = 100
    m.__click(button)
    -- red under: track a locked press like any other (a 'dropped' blaming the spam guard)
    assertEqual(NS.SendEngine.EchoState().pending, 0)
    assertNil(NS.SendEngine.GuardState().last, "no guard stamp")
    assertFalse(button.qcCool:IsShown(), "no dim")
    m.__now = 103
    m.__fireTimers()
    assertEqual(#heard, 0)
    assertEqual(#m.prints, 1)
    assertTrue(m.prints[1]:find("Locked: you are not in a group.", 1, true) ~= nil, m.prints[1])
end)

test("pad: [fix wave] tabs switch on a wheel over a button or the pad, not only the header", function()
    local NS = live(AB)
    NS.db.profile.pads.p1.groupsAs = "tabs"
    NS.Pad.Apply("p1", planFor(NS))
    local button = NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.bg.ab.hold"))[1]
    -- red under: enable the wheel on the header alone
    button:__fire("OnMouseWheel", -1)
    assertEqual(#NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.bg.ab.blacksmith.attack")), 1)
    NS.Pad.Instance("p1").root:__fire("OnMouseWheel", 1)
    assertEqual(#NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.bg.ab.hold")), 1, "back to the set's own tab")
end)

test("pad: [fix wave] in combat Reset position, Apply and Release do no protected work; combat end anchors", function()
    local NS, m = applied()
    local inst = NS.Pad.Instance("p1")
    NS.Library.SetSurfacePoint("pad", "p1", { "TOPLEFT", "TOPLEFT", 40, -60 })
    NS.Pad.Apply("p1", planFor(NS))
    combat(m, true)
    NS.Pad.ResetPositions()
    -- red under: anchor directly in ResetPositions (no RunOrQueue)
    assertEqual(#m.blocked, 0)
    assertEqual(pointOf(inst), "TOPLEFT,TOPLEFT,40,-60", "unchanged in combat")
    -- red under: drop the inCombat guard in Pad.Apply / Pad.Release
    assertFalse(NS.Pad.Apply("p1", planFor(NS)))
    assertFalse(NS.Pad.Release("p1"))
    assertEqual(#m.blocked, 0)
    combat(m, false)
    assertEqual(pointOf(inst), "TOP,CENTER,0,-150")
    assertEqual(#m.blocked, 0)
end)

test("pad: [review 5] too long, and solo with no fallback: dimmed, disarmed, the reason shown, a click does nothing", function()
    local NS, m = live({})
    NS.SchemaRuntime.Set("behavior.soloFallback", "none")
    local long = userGroup(NS, { name = "Long", text = string.rep("x", 300), channel = "say" })
    local solo = userGroup(NS, { name = "Solo", text = "Hi", channel = "smartGroup" })
    NS.Pad.Apply("p1", planFor(NS))
    local heard = 0
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SEND_RESULT, function() heard = heard + 1 end)
    for cid, reason in pairs({ [long] = "Too long: a chat line holds 255 bytes.", [solo] = "You are not in a group." }) do
        local button = NS.Pad.ButtonsFor("p1", cid)[1]
        assertNil(button:GetAttribute("type"), cid)
        assertTrue(button.qcDim:IsShown(), cid)
        assertEqual(NS.PadRender.TooltipLines(button.qcSlot)[2], reason)
        local before = #m.sentMacros
        m.prints = {}
        m.__click(button)
        assertEqual(#m.sentMacros, before)
        assertEqual(#m.prints, 0)
    end
    assertEqual(heard, 0)
end)

test("pad: [phase 3] a held drag whose stand-down is canceled in the same combat is stopped at combat end", function()
    local NS, m = applied()
    local inst = startDrag(NS, m)
    local stops = countStops(inst)
    m.__setCombat(true)
    m.__fire("PLAYER_REGEN_DISABLED")
    NS.SchemaRuntime.Set("enabled", false)   -- the stand-down drops `padDrag` and holds the teardown
    NS.SchemaRuntime.Set("enabled", true)    -- the stand-up cancels the held teardown
    assertTrue(inst.dragHeld == true, "still held while combat lasts")
    combat(m, false)
    -- red under: drop refileHeldDrags from Pad's NS.STAND_UP step (dragHeld sticks; the root is never stopped)
    assertEqual(stops[1], 1)
    assertNil(inst.dragHeld)
    assertEqual(#m.blocked, 0)
    assertEqual(pointOf(inst), "TOP,CENTER,0,-150", "the drop was never saved: back to the saved point")
end)

test("pad: [phase 3] a new drag clears a stale held stop, so the next rebuild re-anchors", function()
    local NS, m = applied()
    local inst = NS.Pad.Instance("p1")
    inst.dragHeld = true
    startDrag(NS, m)
    -- red under: drop `inst.dragHeld = nil` from the strip's onDragStart in modules/Pad.lua
    assertNil(inst.dragHeld)
    inst.handle:__fire("OnDragStop")
    assertEqual(table.concat(NS.db.profile.pads.p1.point, ","), "TOPLEFT,TOPLEFT,25,-35")
    NS.Library.SetSurfacePoint("pad", "p1", { "TOPLEFT", "TOPLEFT", 40, -60 })
    NS.Pad.Apply("p1", planFor(NS))
    assertEqual(pointOf(inst), "TOPLEFT,TOPLEFT,40,-60")
end)

test("pad: [phase 3] the header's tooltip says why each group shows, unless the player turned it off", function()
    local NS = applied()
    local shown = {}
    NS.PadRender.ShowLines = function(_, title, lines) shown[#shown + 1] = { title = title, lines = lines } end
    local header = NS.Pad.Instance("p1").header
    header:__fire("OnEnter")
    -- red under: drop the Pad.ShowWhy call from the header's OnEnter
    assertEqual(#shown, 1)
    assertEqual(shown[1].title, "Why is this showing?")
    assertEqual(shown[1].lines[1], "Dungeon: Content")
    header:__fire("OnLeave")
    NS.SchemaRuntime.Set("behavior.whyTooltips", false)
    header:__fire("OnEnter")
    assertEqual(#shown, 1, "behavior.whyTooltips off: no tooltip")
end)

-- A LibSharedMedia with one font and one border, loaded before the addon reads it (core/MediaSetup.lua).
local function withMedia(mm)
    local lsm = mm.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
    local media = { font = { Arial = "Fonts\\ARIALN.TTF" }, border = { Tooltip = "Interface\\Tooltips\\UI-Tooltip-Border" } }
    function lsm.Register() end
    function lsm.IsValid() return true end
    function lsm.HashTable(_, kind) return media[kind] or {} end
    function lsm.Fetch(_, kind, name) return media[kind] and media[kind][name] end
    lsm.MediaType = {}
end

test("pad: [phase 5] the pad wears its Section header and Main window tabs: the titles' font, the edge and body", function()
    local NS = T.enableAddon{ mock = withMedia }
    T.ownLooks(NS)
    NS.Situation.ReadInputs = function() return AB end
    NS.Situation.RefreshNow("test")
    local skins = {}
    local apply = NS.ApplySkin
    NS.ApplySkin = function(frame, skin) skins[frame] = skin return apply(frame, skin) end
    local S = NS.SchemaRuntime
    -- the player's picks, not the skin's (QC-03: the companions default on)
    assertTrue(S.Set("pad.section.fontFromSkin", false, "p1"))
    assertTrue(S.Set("pad.look.borderStyleFromSkin", false, "p1"))
    assertTrue(S.Set("pad.section.font", "Arial", "p1"))
    assertTrue(S.Set("pad.section.fontSize", 13, "p1"))
    assertTrue(S.Set("pad.look.borderStyle", "Tooltip", "p1"))
    assertTrue(S.Set("pad.look.background", { r = 0.2, g = 0.1, b = 0, a = 1 }, "p1"))
    local title = NS.Pad.Instance("p1").titles.active[1]
    assertEqual(title.__font[1] .. "," .. title.__font[2], "Fonts\\ARIALN.TTF,13")
    local label = NS.Pad.Instance("p1").buttons.active[1].qcLabel
    -- red under: Pad.Apply drawing the buttons' labels in the Section header tab's font
    assertTrue(label.__font[2] == 10, "a button's label keeps the Buttons tab's font")
    local skin = skins[NS.Pad.Instance("p1").root]
    assertEqual(skin.edgeFile, "Interface\\Tooltips\\UI-Tooltip-Border")
    assertEqual(table.concat(skin.bg, ","), "0.2,0.1,0,1")
end)

test("pad: [window] the header wears its own block: gold outlined 16-point text over nothing by default, then what it is given", function()
    local NS = T.enableAddon{ mock = withMedia }
    T.ownLooks(NS)
    local skins = {}
    local apply = NS.ApplySkin
    NS.ApplySkin = function(frame, skin) skins[frame] = skin return apply(frame, skin) end
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")   -- the pad's first build, under the spy
    local header = NS.Pad.Instance("p1").header
    local sit = header.qcSituation
    assertEqual(table.concat(sit.__color, ","), "1,0.82,0,1", "the owner's default: gold")
    assertEqual(sit.__font[2], 16, "16 points")
    assertEqual(sit.__font[3], "OUTLINE", "outlined")
    assertEqual(table.concat(sit.__shadow, ","), "1,-1")
    assertEqual(header.__h, 24, "the owner's 24-pixel header (it was 18)")
    -- red under: Pad.Apply skinning the header with the pad's own Look (a second edge and body)
    assertNil(skins[header].edgeFile, "no edge by default")
    assertEqual(skins[header].bg[4], 0, "no background by default")
    local S = NS.SchemaRuntime
    assertTrue(S.Set("pad.header.fontSize", 14, "p1"))
    assertTrue(S.Set("pad.header.fontFromSkin", false, "p1"))   -- the player's face (QC-03)
    assertTrue(S.Set("pad.header.font", "Arial", "p1"))
    assertTrue(S.Set("pad.header.background", { r = 0.1, g = 0.2, b = 0.3, a = 0.5 }, "p1"))
    assertTrue(S.Set("pad.header.borderSize", 2, "p1"))
    assertEqual(sit.__font[1] .. "," .. sit.__font[2], "Fonts\\ARIALN.TTF,14")
    assertEqual(header.qcLockdown.__font[2], 14, "the lockdown chip takes the header's size")
    assertEqual(table.concat(header.qcLockdown.__color, ","), "1,0.1,0.1,1", "and keeps its red")
    assertEqual(table.concat(skins[header].bg, ","), "0.1,0.2,0.3,0.5")
    assertEqual(skins[header].edgeFile, "Interface\\Buttons\\WHITE8x8")
    assertEqual(skins[header].edgeSize, 2)
    assertEqual(skins[header].innerBorder[4], 0, "never the Ka0s inner line")
end)

test("pad: [window] the header's text starts at the section titles' left edge, in every growth", function()
    local NS = live(AB)
    local PL = NS.PadLayout
    local inst = NS.Pad.Instance("p1")
    for _, growth in ipairs({ "right", "left", "rightUp", "leftUp" }) do
        assertTrue(NS.SchemaRuntime.Set("pad.layout.growth", growth, "p1"))
        local point, rel, relPoint, x = inst.header.qcSituation:GetPoint(1)
        -- red under: the situation anchored at LEFT 6 (a few pixels right of the titles)
        assertEqual(point .. "," .. relPoint .. "," .. x, "LEFT,LEFT," .. PL.PAD, growth)
        assertTrue(rel == inst.header, "on the header, which spans the pad")
        -- A title's text sits on its band's left edge (no border by default), the band at PL.PAD.
        local titles = 0
        for _, fs in ipairs(inst.titles.active) do
            local p, r, rp, tx = fs.qcBand:GetPoint(1)
            local fp, fr, _, fx = fs:GetPoint(1)
            if p == "TOPLEFT" and r == inst.root and rp == "TOPLEFT" and tx == PL.PAD and fp == "LEFT"
                and fr == fs.qcBand and fx == 0 then
                titles = titles + 1
            end
        end
        assertTrue(titles > 0, growth .. ": a section title on the same left edge")
    end
end)

test("pad: [icon only] the pad is as wide as its buttons when the header is narrower, else as the header needs", function()
    local NS = live()
    local PL = NS.PadLayout
    local inst = NS.Pad.Instance("p1")
    local sit = inst.header.qcSituation
    -- a narrow header (0 pixels: no situation text). Since AF-HDR-QC the row carries four marks, so
    -- six columns are needed for the buttons to be the wider of the two.
    sit.GetStringWidth = function() return 0 end
    assertTrue(NS.SchemaRuntime.Set("pad.layout.style", "icon", "p1"))
    assertTrue(NS.SchemaRuntime.Set("pad.layout.columns", 6, "p1"))
    assertTrue(NS.SchemaRuntime.Set("pad.layout.orientation", "grid", "p1"))
    local cw = PL.ICON_ONLY
    local cols = math.min(6, #inst.buttons.active)
    local contentW = cols * cw + (cols - 1) * 4
    assertTrue(contentW + 2 * PL.PAD > NS.PadRender.HeaderMinWidth(inst.header) + 4, "the buttons are wider than the row")
    -- red under: PL.Compute's fixed 120-pixel floor (116 of buttons left 4 spare pixels at the right edge)
    assertEqual(inst.root.__w, contentW + 2 * PL.PAD, "the columns and the pad's padding")
    sit.GetStringWidth = function() return 200 end
    NS.Pad.Apply("p1", planFor(NS))
    -- The header row stands inside the window's edge on both sides (R5-QC1: Ka0s Default's 1 px edge
    -- and its inner rule, 2 px a side), so the pad is that much wider than the row.
    assertEqual(inst.wlook.edge, 2, "Ka0s Default's header inset")
    assertEqual(inst.root.__w, NS.PadRender.HeaderMinWidth(inst.header) + 4, "a wide header widens the pad")
    -- Re-pinned at AD-86-QC (LibKa0s#86): the collapse button is the header strip's mark, 18 px at the
    -- strip's 6 px corner inset (W.HEADER), where the hand-built one was 16 at 2. Re-pinned at AF-HDR-QC:
    -- the row's marks are collapse · lock · settings · close, four 18 px slots 6 px apart.
    local H = NS.HEADER
    local marks = H.PAD + 4 * H.SIZE + 3 * H.GAP
    assertEqual(inst.header.qcMarksW, marks, "the marks from the collapse toggle to the corner")
    assertEqual(inst.root.__w, PL.PAD + 200 + 4 + marks + 4,
        "its text, a gap and the marks at their inset, inside the edges")
end)

test("pad: [icon only] a PvP match's lockdown chip, shown out of combat, widens the header row by itself", function()
    local NS = live()
    local PL = NS.PadLayout
    local inst = NS.Pad.Instance("p1")
    inst.header.qcSituation.GetStringWidth = function() return 70 end
    inst.header.qcLockdown.GetStringWidth = function() return 60 end
    assertTrue(NS.SchemaRuntime.Set("pad.layout.style", "icon", "p1"))
    local plan = planFor(NS)
    plan.lockdownChip = true -- a say or yell slot locked by lockdown.pvpMatch (Channels' LOCKS.say)
    assertTrue(NS.Pad.Apply("p1", plan))
    assertTrue(inst.header.qcLockdown:IsShown(), "the lockdown chip is shown")
    -- red under: the lockdown chip left out (it would run under the collapse button and past the edge)
    -- The marks at the header strip's 18 px and 6 px inset (re-pinned at AD-86-QC, LibKa0s#86, and at
    -- AF-HDR-QC for collapse · lock · settings · close).
    local H = NS.HEADER
    assertEqual(inst.root.__w, PL.PAD + 70 + 6 + 60 + 4 + H.PAD + 4 * H.SIZE + 3 * H.GAP + 2 * inst.wlook.edge,
        "the text, the lockdown chip at its gap, then the button, inside the edges (R5-QC1)")
end)

test("pad: [button] a button wears the Buttons tab: the owner's default body, edge, label and size, then what it is given", function()
    local NS = T.enableAddon{ mock = withMedia }
    T.ownLooks(NS)
    local skins = {}
    local apply = NS.ApplySkin
    NS.ApplySkin = function(frame, skin) skins[frame] = skin return apply(frame, skin) end
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")   -- the pad's first build, under the spy
    local S = NS.SchemaRuntime
    local btn = pull(NS)
    local gray = 0x3F / 255
    assertEqual(table.concat(btn.qcBg.__color, ","), table.concat({ gray, gray, gray, 0.25 }, ","),
        "the owner's default body: #3F3F3F at 25%")
    -- the owner's default edge: style None is no border art, so its 1 px draws flat
    assertEqual(skins[btn.qcEdge].edgeFile, "Interface\\Buttons\\WHITE8x8", "a flat edge by default")
    assertEqual(skins[btn.qcEdge].edgeSize, 1, "1 pixel")
    assertEqual(table.concat(skins[btn.qcEdge].border, ","), table.concat({ 0x3F / 255, 0x3F / 255, 0x3F / 255, 0.10 }, ","),
        "#3F3F3F at 10% (owner, 2026-10-22; #EAEAEA before)")
    assertEqual(table.concat(btn.qcLabel.__color, ","), "1,1,1,1", "the small white label")
    assertEqual(btn.__w .. "x" .. btn.__h, "100x24", "the button's shipped size")
    assertTrue(S.Set("pad.button.background", { r = 0.3, g = 0, b = 0, a = 0.5 }, "p1"))
    assertTrue(S.Set("pad.button.borderSize", 2, "p1"))
    assertTrue(S.Set("pad.button.fontFromSkin", false, "p1"))   -- the player's face (QC-03)
    assertTrue(S.Set("pad.button.font", "Arial", "p1"))
    assertTrue(S.Set("pad.button.width", 150, "p1"))
    assertTrue(S.Set("pad.button.height", 40, "p1"))
    btn = pull(NS)
    assertEqual(table.concat(btn.qcBg.__color, ","), "0.3,0,0,0.5")
    -- red under: R.ApplyButtonLook skipping the edge (the Border block wired to nothing)
    assertEqual(skins[btn.qcEdge].edgeFile, "Interface\\Buttons\\WHITE8x8")
    assertEqual(skins[btn.qcEdge].edgeSize, 2)
    assertEqual(skins[btn.qcEdge].bg[4], 0, "the edge draws over the button, never a second body")
    assertEqual(btn.qcLabel.__font[1], "Fonts\\ARIALN.TTF")
    assertEqual(btn.__w .. "x" .. btn.__h, "150x40", "Button width and Button height")
    skins[btn.qcEdge] = nil
    assertTrue(S.Set("pad.layout.spacing", 6, "p1"))
    -- red under: R.ApplyButtonLook skinning every button on every rebuild (the look did not change)
    assertNil(skins[pull(NS).qcEdge], "a rebuild that changed no button setting repaints no button")
end)

test("pad: [button] the button glow is off by default, then wraps the whole button in its style, and goes with the button", function()
    local NS = live()
    local S = NS.SchemaRuntime
    local btn = pull(NS)
    assertNil(btn.qcButtonGlowStyle, "off by default")
    assertTrue(S.Set("pad.button.glowEnabled", true, "p1"))
    btn = pull(NS)
    -- red under: R.ApplyButtonLook never calling Glow.Button
    assertEqual(btn.qcButtonGlowStyle, "pixel")
    assertNil(btn.qcGlowStyle, "the icon's own glow is untouched")
    local sig = btn.qcButtonGlowSig
    assertTrue(S.Set("pad.button.glowType", "autocast", "p1"))
    btn = pull(NS)
    assertEqual(btn.qcButtonGlowStyle, "autocast")
    assertTrue(btn.qcButtonGlowSig ~= sig, "a new style is a new signature")
    sig = btn.qcButtonGlowSig
    assertTrue(S.Set("pad.layout.style", "icon", "p1"))
    btn = pull(NS)
    -- red under: the signature built from Button width x Button height, not the button's drawn size
    assertTrue(btn.__w .. "x" .. btn.__h ~= "100x24", "icon only draws the button another size")
    assertTrue(btn.qcButtonGlowSig ~= sig, "a resized button restarts its glow")
    NS.Glow.Release(btn)
    assertNil(btn.qcButtonGlowStyle, "released with the button")
    assertTrue(S.Set("pad.button.glowEnabled", false, "p1"))
    assertNil(pull(NS).qcButtonGlowStyle)
end)

test("pad: [review 5] a font or border this machine does not have draws the default, with no error", function()
    local NS, m = T.enableAddon{ mock = withMedia }
    m.STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")
    local skins = {}
    local apply = NS.ApplySkin
    NS.ApplySkin = function(frame, skin) skins[frame] = skin return apply(frame, skin) end
    -- a shared pad, or a media addon since removed: the names are stored, the media is not here
    assertTrue(NS.SchemaRuntime.Set("pad.button.font", "Gone Font", "p1"))
    assertTrue(NS.SchemaRuntime.Set("pad.look.borderStyle", "Gone Border", "p1"))
    local label = NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.pull"))[1].qcLabel
    assertEqual(label.__font[1], "Fonts\\FRIZQT__.TTF")
    assertEqual(skins[NS.Pad.Instance("p1").root].edgeFile, "Interface\\Buttons\\WHITE8x8")
end)

-- ── icons and polish (2026-10-19): the title, the growth edge ───────────────────────────────

-- The gap between the drag strip and the pad: the library's DRAG_HANDLE.GAP (2 px).
local function gap(m) return m.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE.GAP end

local function pointsOf(frame)
    local out = {}
    for i = 1, #(frame.__points or {}) do
        local p, rel, relPoint, x, y = frame:GetPoint(i)
        out[#out + 1] = table.concat({ tostring(p), rel == nil and "nil" or (rel.__name or "frame"),
            tostring(relPoint), tostring(x), tostring(y) }, ",")
    end
    return table.concat(out, " | ")
end

test("pad: [B1] a group named as the header's situation draws no title row of its own", function()
    local NS = live()
    local cid = assert(NS.Library.CreateCallout({ name = "Go", text = "Go", channel = "party" }))
    local gid = NS.Library.CreateGroup({ name = "m+ +12" })
    NS.Library.AddToGroup(gid, cid)
    NS.Library.AddGroupToSurface("pad", "p1", gid, 1)
    NS.Pad.Apply("p1", planFor(NS))
    local inst = NS.Pad.Instance("p1")
    assertEqual(inst.header.qcSituation:GetText(), "Quick Comms: M+ +12")
    -- red under: Pad.Apply not passing the situation to PL.Compute
    for _, fs in ipairs(inst.titles.active) do
        assertTrue(fs:GetText() ~= "m+ +12", "the situation is not drawn twice")
    end
end)

test("pad: [B2] down growth pins the pad's top edge; the header is on top and the strip above", function()
    local NS, m = applied()
    local inst = NS.Pad.Instance("p1")
    -- red under: applyPoint anchoring the stored CENTER point (a resize drifts both ways)
    assertEqual(pointOf(inst), "TOP,CENTER,0,-150")
    -- Inside the window's edge and its inner rule (R5-QC1; round 4 had it at 0,0, over the edge).
    assertEqual(pointsOf(inst.header), "TOPLEFT,QuickCommsPadp1,TOPLEFT,2,-2 | TOPRIGHT,QuickCommsPadp1,TOPRIGHT,-2,-2")
    -- The strip's gap is the library's (DRAG_HANDLE.GAP); the place spec puts it there (PS-QC).
    assertEqual(pointsOf(inst.handle), "BOTTOM,QuickCommsPadp1,TOP,0," .. gap(m))
end)

test("pad: [B2] up growth pins the bottom edge, puts the header at the bottom and the strip below", function()
    local NS, m = live()
    NS.db.profile.pads.p1.layout.growth = "rightUp"
    NS.Pad.Apply("p1", planFor(NS))
    local inst = NS.Pad.Instance("p1")
    assertEqual(pointOf(inst), "BOTTOM,CENTER,0,-150")
    assertEqual(pointsOf(inst.header),
        "BOTTOMLEFT,QuickCommsPadp1,BOTTOMLEFT,2,2 | BOTTOMRIGHT,QuickCommsPadp1,BOTTOMRIGHT,-2,2")
    assertEqual(pointsOf(inst.handle), "TOP,QuickCommsPadp1,BOTTOM,0," .. -gap(m))
    -- A drop is saved as the bottom edge, so the reload and every resize keep the strip where it was.
    local h = inst.root.__h
    startDrag(NS, m)
    inst.handle:__fire("OnDragStop")
    assertEqual(table.concat(NS.db.profile.pads.p1.point, ","), "BOTTOMLEFT,TOPLEFT,25," .. (-35 - h))
    NS.Pad.ToggleCollapsed("p1")
    assertEqual(pointOf(inst), "BOTTOMLEFT,TOPLEFT,25," .. (-35 - h), "a resize keeps the bottom edge")
    assertTrue(inst.root.__h < h, "collapsed is shorter")
    NS.db.profile.pads.p1.layout.growth = "right"
    NS.Pad.ToggleCollapsed("p1")
    assertEqual(pointsOf(inst.header), "TOPLEFT,QuickCommsPadp1,TOPLEFT,2,-2 | TOPRIGHT,QuickCommsPadp1,TOPRIGHT,-2,-2",
        "a growth change re-anchors the header, inside the edge (R5-QC1)")
end)

-- The client measures a string without its color escapes; the stand-in does the same, 6 per letter.
local function measureLikeTheClient(m)
    local fs = { text = "" }
    function fs.SetText(self, v) self.text = v or "" end
    function fs.GetStringWidth(self)
        return 6 * #(self.text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
    end
    m.LibStub("LibKa0s-Widgets-1.0").__DragHandleMeasurer = function() return fs end
end

test("pad: [R3] the strip reads the pad's name and PREVIEW / TEST MODE, spans the pad, and shows while locked", function()
    local NS, m = live()
    measureLikeTheClient(m)
    NS.db.profile.pads.p1.name = "A rather long raid pad name"
    NS.SchemaRuntime.Set("locked", true)   -- a new profile starts unlocked (owner, 2026-10-22)
    local inst = NS.Pad.Instance("p1")
    local widths = {}
    inst.handle.SetWidth = function(_, w) widths[#widths + 1] = w end
    NS.Pad.Apply("p1", planFor(NS))
    -- red under: the strip keeping the label it was built with (a rename never reached it)
    assertEqual(inst.handle.label:GetText(), "A rather long raid pad name")
    assertTrue(NS.Setting("locked"))
    assertFalse(inst.handle:IsShown(), "locked and live: no strip")
    NS.Preview.SetTestMode(true)
    assertEqual(inst.handle.label:GetText(), "A rather long raid pad name  |cff19ff19TEST MODE|r")
    -- red under: ApplyLock hiding the strip on a locked pad in test mode (the marker would vanish)
    assertTrue(inst.handle:IsShown(), "locked, test mode still shows the strip that carries the marker")
    local reserve = inst.handle:Reserve() * 2
    assertTrue(6 * #"A rather long raid pad name  TEST MODE" + reserve < inst.root.__w, "the label fits the pad")
    -- red under: a place spec with no extent (the strip shrinks to its label, narrower than the pad)
    assertEqual(widths[#widths], inst.root.__w, "the strip spans the pad")
    -- red under: canDrag ignoring the lock now that the strip shows while locked
    inst.handle:__fire("OnDragStart")
    assertFalse(inst.dragging == true, "a locked strip does not drag")
    NS.Preview.SetTestMode(false)
    assertEqual(inst.handle.label:GetText(), "A rather long raid pad name")
    assertFalse(inst.handle:IsShown())
    NS.SchemaRuntime.Set("locked", false)
    NS.Pad.ApplyLock()
    assertTrue(inst.handle:IsShown())
    assertEqual(widths[#widths], inst.root.__w, "unlocked, it still spans the pad")
    -- A name longer than the pad widens the strip past it, as the widget's floor allows: never cut off.
    local long = string.rep("Long name ", 8)
    NS.db.profile.pads.p1.name = long
    NS.Pad.Apply("p1", planFor(NS))
    assertTrue(6 * #long + reserve > inst.root.__w, "this one is wider than the pad")
    -- LibKa0s v1.82.0 (WidgetsDragHandle minor 8): the natural width carries FIT_SLACK, 2 px.
    local slack = m.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE.FIT_SLACK
    assertEqual(widths[#widths], 6 * #long + slack + reserve, "the strip grows to fit a label wider than the pad")
    assertNil(inst.header.qcTest, "the header carries no marker of its own")
end)

test("pad: [bg buttons] the strip matches the pad's width through a resize, and below an up-growing pad", function()
    local NS, m = live()
    NS.SchemaRuntime.Set("locked", false)
    local inst = NS.Pad.Instance("p1")
    local widths = {}
    inst.handle.SetWidth = function(_, w) widths[#widths + 1] = w end
    NS.Pad.Apply("p1", planFor(NS))
    assertTrue(inst.handle:IsShown())
    local wide = inst.root.__w
    -- red under: a place spec with no extent (the strip shrinks to its label)
    assertEqual(widths[#widths], wide, "the strip spans the pad")
    -- a resize: one column narrows the pad, and the strip follows it
    NS.db.profile.pads.p1.layout.orientation = "vertical"
    NS.Pad.Apply("p1", planFor(NS))
    assertTrue(inst.root.__w < wide, "the pad is narrower")
    -- AF-STRIP-QC: the strip's three marks ([?][settings][close], DragHandle minor 15) reserve their room
    -- on both sides of the label, so a strip narrower than its own natural width keeps that width.
    assertEqual(widths[#widths], math.max(inst.root.__w, inst.handle:Measure()), "the strip follows the resize")
    -- up growth: the strip sits below the pad, the same width
    NS.db.profile.pads.p1.layout.growth = "rightUp"
    NS.Pad.Apply("p1", planFor(NS))
    assertEqual(pointsOf(inst.handle), "TOP,QuickCommsPadp1,BOTTOM,0," .. -gap(m))
    assertEqual(widths[#widths], math.max(inst.root.__w, inst.handle:Measure()), "below the pad, still its width")
end)

-- ── groups polish (2026-10-19) R4: right-click a section title to edit its group ─────────────

local function hits(NS)
    return NS.Pad.Instance("p1").titleHits.active
end

test("pad: [section header] each title sits on a band its row wide, dressed by the Section header tab", function()
    local NS = live(AB)
    T.ownLooks(NS)
    local S = NS.SchemaRuntime
    local skins = {}
    local apply = NS.ApplySkin
    NS.ApplySkin = function(frame, skin) skins[frame] = skin return apply(frame, skin) end
    assertTrue(S.Set("pad.section.borderSize", 2, "p1"))
    assertTrue(S.Set("pad.section.background", { r = 0, g = 0, b = 1, a = 0.5 }, "p1"))
    assertTrue(S.Set("pad.section.height", 26, "p1"))
    local inst = NS.Pad.Instance("p1")
    assertTrue(#inst.titles.active > 0)
    for _, fs in ipairs(inst.titles.active) do
        local band = fs.qcBand
        -- red under: Pad.lua drawing the title on the root with no band
        assertTrue(band ~= nil and band:IsShown(), "the band shows with its title")
        assertEqual(band.__h, 26, "Section header height sets the row")
        assertEqual(table.concat(skins[band].bg, ","), "0,0,1,0.5", "the band wears the tab's background")
        local _, _, _, x = fs:GetPoint(1)
        assertEqual(x, 2, "the text keeps clear of the 2-pixel edge")
    end
    local fs = inst.titles.active[1]
    local _, _, _, bx = fs.qcBand:GetPoint(1)
    assertEqual(fs.qcBand.__w, inst.root.__w - 2 * bx, "the band spans the row")
    local hit = hits(NS)[1]
    assertEqual(hit.__w .. "x" .. hit.__h, fs.qcBand.__w .. "x" .. fs.qcBand.__h, "as the title's hit frame does")
    NS.Pad.Release("p1")
    assertFalse(fs.qcBand:IsShown(), "a released title's band goes with it")
end)

local function spyEdit(NS)
    local opened = {}
    NS.addon.EditGroup = function(_, gid) opened[#opened + 1] = gid return true end
    return opened
end

test("pad: [R4] each drawn title takes a right-click to edit its group; a left-click does nothing", function()
    local NS = live(AB)
    local opened = spyEdit(NS)
    local plan = planFor(NS)
    NS.Pad.Apply("p1", plan)
    local inst = NS.Pad.Instance("p1")
    -- red under: titles drawn as font strings alone, with nothing to click
    assertTrue(#hits(NS) > 0, "a hit frame per title")
    assertEqual(#hits(NS), #inst.titles.active, "one per drawn title")
    local ids = {}
    for _, sec in ipairs(plan.sections) do ids[sec.groupId] = true end
    for _, hit in ipairs(hits(NS)) do
        assertTrue(ids[hit.qcGroupId], "names a section's group")
        assertTrue(hit:IsShown())
    end
    local hit = hits(NS)[1]
    hit:__fire("OnClick", "LeftButton")
    assertEqual(#opened, 0, "left-click is unchanged: nothing")
    hit:__fire("OnClick", "RightButton")
    assertEqual(opened[1], hit.qcGroupId)
end)

test("pad: [R4] the title's tooltip says Right-click to edit this group", function()
    local NS = live(AB)
    NS.Pad.Apply("p1", planFor(NS))
    local shown = {}
    NS.PadRender.ShowLines = function(_, title, lines) shown[#shown + 1] = { title = title, lines = lines } end
    local hit = hits(NS)[1]
    hit:__fire("OnEnter")
    assertEqual(shown[1].title, NS.Library.Group(hit.qcGroupId).name)
    assertEqual(shown[1].lines[1], "Right-click to edit this group.")
end)

test("pad: [R4] in tabs mode the tab's title edits the group the tab shows; the wheel moves it", function()
    local NS = live(AB)
    local opened = spyEdit(NS)
    NS.db.profile.pads.p1.groupsAs = "tabs"
    local plan = planFor(NS)
    NS.Pad.Apply("p1", plan)
    assertEqual(#hits(NS), 1)
    assertEqual(hits(NS)[1].qcGroupId, plan.sections[1].groupId)
    assertTrue(NS.Pad.Wheel("p1", -1))
    assertEqual(#hits(NS), 1, "the last tab's hit frame went back to the pool")
    hits(NS)[1]:__fire("OnClick", "RightButton")
    assertEqual(opened[1], plan.sections[2].groupId, "a nested node's own group")
end)

test("pad: [R4] merged pads, collapsed pads and test mode's placeholder groups have no title to click", function()
    local NS = live(AB)
    NS.db.profile.pads.p1.groupsAs = "merged"
    NS.Pad.Apply("p1", planFor(NS))
    assertEqual(#hits(NS), 0, "merged draws no titles")
    NS.db.profile.pads.p1.groupsAs = "sections"
    NS.Pad.Apply("p1", planFor(NS))
    assertTrue(#hits(NS) > 0)
    NS.Pad.ToggleCollapsed("p1")
    assertEqual(#hits(NS), 0, "collapsed")
    NS.Pad.ToggleCollapsed("p1")
    NS.Preview.SetTestMode(true)
    -- red under: a hit frame on a "test.N" placeholder that names no group
    assertEqual(#hits(NS), 0, "test mode's groups are placeholders")
    NS.Preview.SetTestMode(false)
    NS.Pad.Release("p1")
    assertEqual(#hits(NS), 0, "a released pad keeps none")
end)

-- ── bg subgroups (2026-10-20): Alterac Valley's objectives side by side ──────────────────────

local AV = { inInstance = true, instanceType = "pvp", instanceID = 30, inGroup = true, inRaid = true,
    inInstanceGroup = true }

test("pad: [bg subgroups] Alterac Valley draws its nineteen objectives two to a row, each title its block wide", function()
    local NS = live(AV)
    local plan = planFor(NS)
    local av = T.seeded(NS, "bi.bg.av")
    local kids = 0
    for _, sec in ipairs(plan.sections) do if sec.parentId == av then kids = kids + 1 end end
    -- red under: no parentId on a child's section in modules/Surfaces.lua
    assertEqual(kids, 19, "each objective's section names its set")
    assertTrue(NS.Pad.Apply("p1", plan))
    local inst = NS.Pad.Instance("p1")
    -- record the size and width each pooled title and hit frame is given (the mock answers none),
    -- then draw the same plan again on the same pooled frames
    for _, hit in ipairs(hits(NS)) do rawset(hit, "SetSize", function(self, w, h) self.__sz = { w, h } end) end
    for _, fs in ipairs(inst.titles.active) do rawset(fs, "SetWidth", function(self, w) self.__w = w end) end
    assertTrue(NS.Pad.Apply("p1", plan))
    local byGroup = {}
    for _, hit in ipairs(hits(NS)) do byGroup[hit.qcGroupId] = hit end
    -- A-Z (2026-10-25): Aid Station and Balinda pair first; Vanndar, the nineteenth, has a row to itself
    local first, second = byGroup[T.seeded(NS, "bi.bg.av.aidstation")], byGroup[T.seeded(NS, "bi.bg.av.balinda")]
    assertTrue(first ~= nil and second ~= nil, "each objective's title takes a right-click")
    -- the default pad: a four-column grid of 100-pixel buttons, 4 apart
    assertEqual(second.__sz[1], 204, "the second's hit frame is its block wide")
    assertEqual(first.__sz[1], 204)
    assertTrue(byGroup[av].__sz[1] > 204, "the set's own title row spans the pad")
    assertTrue(byGroup[T.seeded(NS, "bi.bg.av.vanndar")].__sz[1] > 204, "the lone last objective spans its row")
    local sized, auto = 0, 0
    for _, fs in ipairs(inst.titles.active) do
        if fs.__w == 204 then sized = sized + 1 elseif fs.__w == 0 then auto = auto + 1 end
    end
    assertEqual(sized, 18, "each paired objective's title stops at its block; the nineteenth has a row to itself")
    assertEqual(sized + auto, #inst.titles.active, "every other title sizes to its text")
end)

-- ── the header text (dial polish T7) ──────────────────────────────────────────────────────
test("pad: [polish] header reads Quick Comms: World", function()
    local NS = applied({})
    -- red under: Pad.lua's headerState passing R.SituationText bare, with no L["Quick Comms: %s"]
    assertEqual(NS.Pad.Instance("p1").header.qcSituation:GetText(), "Quick Comms: World")
end)

test("pad: [polish] header reads Quick Comms: M+ · Windrunner Spire +14", function()
    local NS = live({ inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
        keyLevel = 14, challengeMapID = 999, inGroup = true })
    NS.Compat.DungeonName = function(id) return id == 999 and "Windrunner Spire" or nil end
    assertTrue(NS.Pad.Apply("p1", planFor(NS)))
    -- red under: the prefix missing, or wrapped around the dungeon alone rather than SituationText
    assertEqual(NS.Pad.Instance("p1").header.qcSituation:GetText(), "Quick Comms: M+ \194\183 Windrunner Spire +14")
end)

-- Every secure write of `key` on the pad's buttons while `fn` runs, counted (F-006).
local function writesDuring(NS, keys, fn)
    local n, wrapped = 0, {}
    for _, btn in ipairs(NS.SendEngine.ArmedButtons()) do
        if not wrapped[btn] then
            local real = btn.SetAttribute
            wrapped[btn] = real
            btn.SetAttribute = function(self, k, v)
                if keys[k] then n = n + 1 end
                return real(self, k, v)
            end
        end
    end
    fn()
    for btn, real in pairs(wrapped) do btn.SetAttribute = real end
    return n
end

test("pad: [F-006] a rebuild that moved no line rewrites no button's type or macrotext", function()
    local NS = live()
    -- one wording each: a callout with several re-picks its line at every bake (QC-1), and the shipped
    -- In Group and Social callouts carry several since R8-QC3, so this case settles them first
    for _, c in pairs(NS.db.profile.callouts) do c.variants = nil end
    assertTrue(NS.SchemaRuntime.Set("pad.layout.spacing", 5, "p1"))
    local before = pull(NS):GetAttribute("macrotext")
    local writes = writesDuring(NS, { type = true, macrotext = true }, function()
        assertTrue(NS.SchemaRuntime.Set("pad.layout.spacing", 6, "p1"))
    end)
    -- red under: releaseButton disarming every button before the rebuild arms it again (SE.Arm's
    -- unchanged-line fast path never firing)
    assertEqual(writes, 0, "every button kept its line, so none was written")
    local button = pull(NS)
    assertEqual(button:GetAttribute("type"), "macro", "still armed")
    assertEqual(button:GetAttribute("macrotext"), before)
end)

test("pad: [F-006] after a rebuild, every button outside the active set carries no type and is not armed", function()
    local inputs = MPLUS
    local NS, m = T.enableAddon()
    -- the Emotes set (QFE-E3) is open-world too; without it the solo pad is Solo's seven alone
    assertTrue(NS.Library.DeleteGroup(T.seeded(NS, "bi.emotes")))
    NS.Situation.ReadInputs = function() return inputs end
    NS.Situation.RefreshNow("test")
    local inst = NS.Pad.Instance("p1")
    local _, wide = NS.Pool.Counts(inst.buttons)
    inputs = { inInstance = false }
    NS.Situation.RefreshNow("test")
    local free, active = NS.Pool.Counts(inst.buttons)
    assertTrue(active < wide and free > 0, "the solo pad parks buttons the M+ pad used")
    for _, btn in ipairs(inst.buttons.free) do
        -- red under: the rebuild parking buttons armed and never disarming the ones it did not take again
        assertNil(btn:GetAttribute("type"), "a parked button sends nothing")
        assertNil(btn:GetAttribute("macrotext"))
        assertFalse(btn.qcArmed)
        assertFalse(btn:IsShown(), "and is hidden")
    end
    local inActive = {}
    for _, btn in ipairs(inst.buttons.active) do inActive[btn] = true end
    for _, btn in ipairs(NS.SendEngine.ArmedButtons()) do
        if btn:GetParent() == inst.root then assertTrue(inActive[btn], "only an active button is armed") end
    end
    assertEqual(#m.blocked, 0, "every write out of combat")
    assertTrue(NS.Pad.Release("p1"))
    for _, btn in ipairs(inst.buttons.free) do
        -- red under: Pad.Release parking its buttons without the disarm
        assertNil(btn:GetAttribute("type"), "a released pad's buttons send nothing")
        assertFalse(btn.qcArmed)
    end
end)
