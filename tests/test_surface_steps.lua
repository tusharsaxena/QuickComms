-- tests/test_surface_steps.lua — modules/Surfaces.lua's stepped rebuild (Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS, QC-PL-1; performance-§13/§14): Request files the work and a
-- LibKa0s-Stepper-1.0 stepper draws one surface a frame from the next, pads first; a surface whose
-- print did not move is kept on a library write or a situation change; the combat-end drain and the
-- first build after a loading screen draw nothing in their own frame. Every case boots with
-- `stepped = true`, so the rebuild is not flushed in the caller's frame (tests/run.lua newAddon), and
-- drives the frames itself (`frame`, one m.__fireTimers()).

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

local function frame(m)
    m.__now = (m.__now or 0) + 0.02
    m.__fireTimers()
end

local function settle(NS, m)
    local n = 0
    while NS.Surfaces.Pending() and n < 50 do
        frame(m)
        n = n + 1
    end
    return n
end

-- Counts every pad and dial draw: Pad.Apply and Dial.Apply, by id.
local function countDraws(NS)
    local n = { pad = 0, dial = 0, ids = {} }
    local pad, dial = NS.Pad.Apply, NS.Dial.Apply
    NS.Pad.Apply = function(id, ...)
        n.pad = n.pad + 1
        n.ids[#n.ids + 1] = id
        return pad(id, ...)
    end
    NS.Dial.Apply = function(index, id, ...)
        n.dial = n.dial + 1
        n.ids[#n.ids + 1] = id
        return dial(index, id, ...)
    end
    n.stop = function() NS.Pad.Apply, NS.Dial.Apply = pad, dial end
    return n
end

local function stepped()
    local NS, _, m = T.enableAddon({ stepped = true })
    NS.Situation.ReadInputs = function() return MPLUS end
    return NS, m
end

-- Booted, the first build drawn to the end.
local function drawn()
    local NS, m = stepped()
    NS.Situation.RefreshNow("test")
    settle(NS, m)
    return NS, m
end

local function combat(m, on)
    m.__setCombat(false)
    m.__fire(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
    m.__setCombat(on)
end

test("surface steps: the first build draws nothing in its own frame, then its frames a few a step, then a pad, then the dials", function()
    local NS, m = stepped()
    local n = countDraws(NS)
    NS.Situation.RefreshNow("test")
    -- red under: S.Request running S.ApplyAll in the caller's frame (the build before this run)
    assertEqual(n.pad + n.dial, 0, "nothing drawn in the frame that asked")
    assertTrue(NS.Surfaces.Pending())
    frame(m)
    assertEqual(n.pad + n.dial, 0, "the first step makes the pad's frame, and draws nothing")
    local inst = NS.Pad.Instance("p1")
    assertTrue(inst ~= nil)
    assertFalse(inst.root:IsShown(), "made hidden: no empty pad before its first draw")
    local frames, most = 1, 0
    while NS.Surfaces.Pending() and frames < 60 do
        local before = n.pad + n.dial
        frame(m)
        frames = frames + 1
        most = math.max(most, n.pad + n.dial - before)
    end
    assertEqual(table.concat(n.ids, ","), "p1,d2", "the pad, then the dials")
    assertEqual(most, 1, "never two surfaces in one frame")
    -- red under: drop the Pad.Warm / Dial.Warm steps (the frames made inside the draws)
    assertTrue(frames > 4, "the frames were made over steps of their own")
    assertTrue(inst.root:IsShown(), "drawn: shown")
    assertTrue(NS.Dial.Instance("d2") ~= nil)
    n.stop()
end)

test("surface steps: a warm step makes at most Pad.WARM_CAP frames, and a warm pad draws making none", function()
    local NS, m = stepped()
    NS.Situation.RefreshNow("test")
    local made = 0
    local real = m.CreateFrame
    m.CreateFrame = function(...) made = made + 1 return real(...) end
    frame(m)                                     -- the pad's own frames
    local first = made
    made = 0
    frame(m)
    assertTrue(made > 0, "the second step makes pooled frames")
    local perStep = made
    while NS.Surfaces.Pending() and NS.Dial.Instance("d2") == nil do
        made = 0
        frame(m)
        perStep = math.max(perStep, NS.Pad.Instance("p1").live and 0 or made)
    end
    m.CreateFrame = real
    assertTrue(first > 0)
    -- A pooled button is a few frames (its cooldown and glow among them): the cap counts pool entries.
    assertTrue(perStep <= NS.Pad.WARM_CAP * 4, "a warm step stays small: " .. perStep)
    settle(NS, m)
end)

test("surface steps: a burst of library writes in one frame is one run, and a write no surface shows draws nothing", function()
    local NS, m = drawn()
    local n = countDraws(NS)
    local filed = 0
    local schedule = NS.Surfaces.Schedule
    NS.Surfaces.Schedule = function(...) filed = filed + 1 return schedule(...) end
    -- A loose callout in no group: on no pad and no dial.
    local cid = NS.Library.CreateCallout({ name = "Loose", text = "hi", channel = "party" })
    NS.SchemaRuntime.Set("callout.name", "Looser", cid)
    NS.SchemaRuntime.Set("callout.name", "Loosest", cid)
    assertTrue(filed >= 2, "each write asked")
    assertEqual(n.pad + n.dial, 0, "nothing in the writes' frame")
    local frames = settle(NS, m)
    -- red under: drop the print check in stepPad and stepDials (every surface redrawn)
    assertEqual(n.pad + n.dial, 0, "no surface shows the callout: every one kept")
    assertEqual(frames, 2, "one run for the burst: a step to keep the pad, one to keep the dials")
    NS.Surfaces.Schedule = schedule
    n.stop()
end)

test("surface steps: a write to a callout the pad shows redraws the pad once, and keeps the dial when it does not show it", function()
    local NS, m = drawn()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local cid = NS.Library.AddToGroup(gid, assert(NS.Library.CreateCallout({ name = "Mine", text = "one", channel = "party" })))
    NS.Library.AddGroupToSurface("pad", "p1", gid, 1)
    settle(NS, m)
    local n = countDraws(NS)
    NS.SchemaRuntime.Set("callout.text", "two", cid)
    NS.SchemaRuntime.Set("callout.text", "three", cid)
    settle(NS, m)
    assertEqual(n.pad, 1, "the pad once for both writes")
    assertEqual(n.dial, 0, "the dial does not show the group: kept")
    local btn = NS.Pad.ButtonsFor("p1", cid)[1]
    assertEqual(btn:GetAttribute("macrotext"), "/p three", "drawn from the newest write")
    n.stop()
end)

test("surface steps: a forced reason (test mode) redraws every surface, moved or not", function()
    local NS, m = drawn()
    local n = countDraws(NS)
    NS.Surfaces.Request("settings")
    settle(NS, m)
    assertEqual(table.concat(n.ids, ","), "p1,d2", "a Master controls write reaches past the print")
    n.stop()
end)

test("surface steps: the combat-end drain draws nothing in the PLAYER_REGEN_ENABLED frame; the steps clear the hints", function()
    local NS, m = drawn()
    local n = countDraws(NS)
    combat(m, true)
    NS.Situation.ReadInputs = function() return { inInstance = false, inGroup = true } end
    NS.Situation.RefreshNow("test")
    assertTrue(NS.Pad.Instance("p1").header.qcStale:IsShown(), "the stale hint in combat")
    combat(m, false)
    -- red under: the queued entry running S.ApplyAll (the drain drew in the regen frame)
    assertEqual(n.pad + n.dial, 0, "nothing drawn in the regen frame")
    assertTrue(NS.Surfaces.Pending())
    assertTrue(NS.Pad.Instance("p1").header.qcStale:IsShown(), "the hint stays until its pad is drawn")
    local guard = 0
    while n.pad == 0 and guard < 20 do
        assertTrue(NS.Pad.Instance("p1").header.qcStale:IsShown(), "the hint stays until its pad is drawn")
        frame(m)
        guard = guard + 1
    end
    assertEqual(n.pad, 1)
    assertFalse(NS.Pad.Instance("p1").header.qcStale:IsShown(), "drawn: the hint clears")
    settle(NS, m)
    assertEqual(n.dial, 1)
    n.stop()
end)

test("surface steps: combat under a filed run holds the rest for combat's end, with the stale hint", function()
    local NS, m = drawn()
    local n = countDraws(NS)
    NS.Surfaces.Request("settings")
    combat(m, true)
    frame(m)
    assertEqual(n.pad + n.dial, 0, "no draw in combat")
    assertFalse(NS.Surfaces.Pending(), "the run ended; its work is in the combat-end queue")
    assertTrue(NS.SendEngine.Queued("surfaces"))
    assertTrue(NS.Pad.Instance("p1").header.qcStale:IsShown())
    combat(m, false)
    settle(NS, m)
    assertEqual(table.concat(n.ids, ","), "p1,d2")
    assertFalse(NS.Pad.Instance("p1").header.qcStale:IsShown())
    n.stop()
end)

test("surface steps: the stand-down cancels a filed run", function()
    local NS, m = drawn()
    local n = countDraws(NS)
    NS.Surfaces.Request("settings")
    NS.StandDown("test")
    assertFalse(NS.Surfaces.Pending())
    settle(NS, m)
    assertEqual(n.pad + n.dial, 0)
    n.stop()
end)

test("surface steps: a request under a run files every surface again, drawn from the newest state", function()
    local NS, m = drawn()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local cid = NS.Library.AddToGroup(gid, assert(NS.Library.CreateCallout({ name = "Mine", text = "one", channel = "party" })))
    NS.Library.AddGroupToSurface("pad", "p1", gid, 1)
    settle(NS, m)
    local n = countDraws(NS)
    NS.Surfaces.Request("settings")
    frame(m)                                     -- the pad drawn, the dials left
    NS.SchemaRuntime.Set("callout.text", "two", cid)
    settle(NS, m)
    assertEqual(table.concat(n.ids, ","), "p1,p1,d2", "the pad again for the write, then the dials once")
    assertEqual(NS.Pad.ButtonsFor("p1", cid)[1]:GetAttribute("macrotext"), "/p two")
    n.stop()
end)

test("surface steps: Flush takes every step left in the caller's frame; S.Print is the same for two builds", function()
    local NS = stepped()
    NS.Situation.RefreshNow("test")
    assertTrue(NS.Surfaces.Flush())
    assertFalse(NS.Surfaces.Pending())
    assertTrue(NS.Pad.Instance("p1") ~= nil and NS.Dial.Instance("d2") ~= nil)
    assertFalse(NS.Surfaces.Flush(), "nothing filed")
    local snap = NS.Situation.Current()
    local pad = NS.db.profile.pads.p1
    local a = NS.Surfaces.BuildPlan("p1", pad, snap, NS.Surfaces.Deps(snap))
    local b = NS.Surfaces.BuildPlan("p1", pad, snap, NS.Surfaces.Deps(snap))
    assertEqual(NS.Surfaces.Print(a, pad), NS.Surfaces.Print(b, pad))
end)

test("surface steps: a pad disabled under a run already pruned is released when the run takes the request in", function()
    local NS, m = drawn()
    NS.Surfaces.Request("settings")
    frame(m)                                     -- the run's first step: pruned, the pad drawn, the dials left
    assertTrue(NS.Surfaces.Pending())
    assertTrue(NS.Pad.Instance("p1").live)
    NS.SchemaRuntime.Set("pad.enabled", false, "p1")
    settle(NS, m)
    -- red under: S.Schedule refiling a run without resetting r.pruned (prunePads once a run)
    assertFalse(NS.Pad.Instance("p1").live, "the disabled pad is released")
    assertTrue(NS.Surfaces.Plans().p1 == nil, "its plan forgotten")
end)

test("surface steps: [TS-1] a mode ended at the combat edge draws the live surfaces before lockdown", function()
    -- red under: S.Request filing the edge's rebuild for a later frame (S.Schedule), which the
    -- stepper then holds for combat's end: the pad and dial keep the mode's disarmed plan for the fight
    -- (docs/test-sim/2026-12-26 TS-1).
    local pull = function(NS)
        return NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.pull"))[1]
    end
    local function ended(NS, m, label)
        frame(m)
        assertTrue(NS.Surfaces.Plans().p1.test ~= true, label .. ": the pad's plan is live")
        assertTrue(NS.Surfaces.DialPlans().d2.test ~= true, label .. ": the dial's plan is live")
        assertFalse(NS.Pad.Instance("p1").handle:IsShown(), label .. ": locked and live, no strip")
        assertEqual(pull(NS):GetAttribute("macrotext"), "/p Pulling next pack", label .. ": armed")
        assertEqual(#m.blocked, 0, label .. ": nothing blocked")
    end
    local NS, m = drawn()
    assertTrue(NS.SchemaRuntime.Set("locked", true))
    settle(NS, m)
    assertTrue(NS.Preview.SetTestMode(true))
    settle(NS, m)
    assertTrue(NS.Surfaces.Plans().p1.test == true, "test mode drawn")
    assertTrue(NS.Surfaces.DialPlans().d2.test == true, "test mode opens the dial")
    combat(m, true)
    assertFalse(NS.Preview.IsTestMode())
    ended(NS, m, "test mode")
    combat(m, false)
    settle(NS, m)
    assertTrue(NS.Preview.SetPreviewAs("arena"))
    settle(NS, m)
    assertEqual(NS.Surfaces.Plans().p1.preview, "arena", "Preview as drawn")
    assertTrue(pull(NS) == nil or pull(NS):GetAttribute("macrotext") == nil, "previewed: disarmed")
    combat(m, true)
    assertTrue(NS.Preview.PreviewAs() == nil)
    ended(NS, m, "Preview as")
end)
