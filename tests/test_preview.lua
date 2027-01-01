-- tests/test_preview.lua — test mode (spec §10.4, preview-mode, options-ui-§15): session-only,
-- refused in combat with one line, ended when combat starts, ended silently by the stand-down.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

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

local function heard(NS)
    local out = {}
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.TEST_MODE_CHANGED, function(_, on) out[#out + 1] = tostring(on) end)
    return out
end

local WORLD = { inGroup = false }
local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

local function live(inputs)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return inputs or WORLD end
    NS.Situation.RefreshNow("test")
    return NS, m
end

local function arenaButton(NS)
    return NS.Pad.ButtonsFor("p1", NS.Library.Group(T.seeded(NS, "bi.arena")).callouts[1])[1]
end

test("preview: test mode turns on and off, announcing each edge once", function()
    local NS = T.enableAddon()
    local out = heard(NS)
    assertTrue(NS.Preview.SetTestMode(true))
    assertTrue(NS.Preview.IsTestMode())
    assertFalse(NS.Preview.SetTestMode(true), "already on: no edge")
    assertTrue(NS.Preview.ToggleTestMode())
    assertFalse(NS.Preview.IsTestMode())
    assertEqual(table.concat(out, ","), "true,false")
end)

test("preview: a start in combat is refused with one line", function()
    local NS, m = T.enableAddon()
    combat(m, true)
    m.prints = {}
    assertFalse(NS.Preview.SetTestMode(true))
    assertFalse(NS.Preview.IsTestMode())
    assertEqual(#m.prints, 1)
    assertTrue(m.prints[1]:find("not available in combat", 1, true) ~= nil, m.prints[1])
end)

test("preview: the start of combat ends test mode, with one line", function()
    local NS, m = T.enableAddon()
    local out = heard(NS)
    NS.Preview.SetTestMode(true)
    m.prints = {}
    combat(m, true)
    -- red under: drop the RESTRICTION_CHANGED receiver in modules/Preview.lua
    assertFalse(NS.Preview.IsTestMode())
    assertEqual(table.concat(out, ","), "true,false")
    assertEqual(#m.prints, 1)
    assertTrue(m.prints[1]:find("entered combat", 1, true) ~= nil, m.prints[1])
end)

test("preview: test mode still ends when lockdown has already begun at the combat edge", function()
    local NS, m = T.enableAddon()
    NS.Preview.SetTestMode(true)
    m.__setCombat(true)                    -- InCombatLockdown() is already true when the edge fires
    m.__fire("PLAYER_REGEN_DISABLED")
    assertFalse(NS.Preview.IsTestMode())
    assertEqual(#m.blocked, 0)
end)

test("preview: the stand-down ends test mode silently, and stood down a start is refused", function()
    local NS, m = T.enableAddon()
    NS.Preview.SetTestMode(true)
    NS.SchemaRuntime.Set("enabled", false)
    assertFalse(NS.Preview.IsTestMode())
    m.prints = {}
    assertFalse(NS.Preview.SetTestMode(true))
    assertEqual(#m.prints, 1)
    assertTrue(m.prints[1]:find("is disabled", 1, true) ~= nil, m.prints[1])
end)

test("preview: [phase 3] Preview as Arena builds the pad from the arena snapshot, every button disarmed", function()
    local NS = live()
    assertTrue(NS.SchemaRuntime.Set("locked", true))
    local out = heard(NS)
    assertTrue(NS.Preview.SetPreviewAs("arena"))
    assertEqual(table.concat(out, ","), "true")
    local plan = NS.Surfaces.Plans().p1
    assertEqual(plan.preview, "arena")
    assertEqual(plan.order[1], T.seeded(NS, "bi.arena"))
    local button = arenaButton(NS)
    assertTrue(button ~= nil, "the arena set is drawn in the open world")
    -- red under: drop `and not slot.preview` from Pad's arm (the previewed button is armed)
    assertTrue(button:GetAttribute("macrotext") == nil)
    local header = NS.Pad.Instance("p1").header
    assertEqual(header.qcSituation:GetText(), "Preview: Arena")
    -- red under: PREVIEW left in the header instead of the drag strip
    local handle = NS.Pad.Instance("p1").handle
    assertEqual(handle.label:GetText(), "Comms Pad  |cff19ff19PREVIEW|r")
    assertTrue(handle:IsShown(), "locked, the strip still shows to carry PREVIEW")
    NS.Preview.SetPreviewAs(nil)
    assertEqual(handle.label:GetText(), "Comms Pad")
    assertFalse(handle:IsShown(), "locked and live again: no strip")
end)

test("preview: [review 3] a previewed button sends nothing and reports nothing", function()
    local NS, m = live()
    NS.Preview.SetPreviewAs("arena")
    local results = 0
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SEND_RESULT, function() results = results + 1 end)
    local before = #m.sentMacros
    m.__click(arenaButton(NS))
    assertEqual(#m.sentMacros, before)
    assertEqual(results, 0)
end)

test("preview: [review 3] a previewed solo button never prints its self line, even with the self fallback", function()
    local NS, m = live()
    NS.SchemaRuntime.Set("behavior.soloFallback", "self")
    local Lib = NS.Library
    local cid = Lib.CreateCallout({ name = "Inc", text = "Incoming", channel = "smartGroup" })
    local gid = Lib.CreateGroup({ name = "Mine", callouts = { cid } })
    Lib.AddGroupToSurface("pad", "p1", gid, 1)
    assertTrue(NS.Preview.SetPreviewAs("world"))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertTrue(button ~= nil, "the user group (an empty When) shows in the previewed open world")
    m.prints = {}
    m.__click(button)
    -- red under: keep `slot.selfText` in a previewed button's meta (modules/Pad.lua arm). Since QC-07
    -- the click says why it would send nothing instead of printing nothing.
    assertEqual(#m.prints, 1)
    assertEqual(m.prints[1], NS.PREFIX .. " (nothing sent: " .. NS.PadRender.REASON_TEXT.solo .. ")")
end)

test("preview: [review 3] combat ends it with one line, and the live buttons come back armed", function()
    local NS, m = live(MPLUS)
    NS.Preview.SetPreviewAs("arena")
    m.prints = {}
    combat(m, true)
    -- red under: drop the preview branch from Preview's onRestrictionChanged
    assertTrue(NS.Preview.PreviewAs() == nil)
    assertEqual(#m.prints, 1)
    assertTrue(m.prints[1]:find("Preview ended: you entered combat.", 1, true) ~= nil, m.prints[1])
    assertEqual(NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.pull"))[1]:GetAttribute("macrotext"), "/p Pulling next pack")
    assertEqual(#m.blocked, 0)
end)

test("preview: [phase 3] refused in combat and while disabled, with one line each", function()
    local NS, m = live()
    combat(m, true)
    m.prints = {}
    assertFalse(NS.Preview.SetPreviewAs("arena"))
    assertEqual(#m.prints, 1)
    assertTrue(m.prints[1]:find("Preview is not available in combat.", 1, true) ~= nil, m.prints[1])
    combat(m, false)
    NS.addon:OnSlashCommand("disable")
    m.prints = {}
    assertFalse(NS.Preview.SetPreviewAs("arena"))
    assertEqual(#m.prints, 1)
    assertTrue(m.prints[1]:find("is disabled", 1, true) ~= nil, m.prints[1])
end)

test("preview: [review 3] the stand-down ends it silently; closing the settings window leaves it on", function()
    local NS, m = live()
    NS.Preview.SetPreviewAs("arena")
    NS.SchemaRuntime.Set("enabled", false)
    assertTrue(NS.Preview.PreviewAs() == nil)
    NS.SchemaRuntime.Set("enabled", true)
    assertTrue(NS.Preview.SetPreviewAs("arena"))
    -- red under: the WatchPanel OnHide also ending Preview as (it outlives the settings window now)
    m.SettingsPanel:__fire("OnHide")
    assertEqual(NS.Preview.PreviewAs(), "arena")
    assertTrue(arenaButton(NS) ~= nil, "still drawn as the arena")
end)

test("preview: [phase 3] test mode and Preview as are one switch at a time", function()
    local NS = live()
    local P = NS.Preview
    P.SetPreviewAs("arena")
    assertTrue(P.SetTestMode(true))
    assertTrue(P.PreviewAs() == nil, "test mode replaces the preview")
    assertTrue(P.SetPreviewAs("world"))
    assertFalse(P.IsTestMode(), "the preview replaces test mode")
    assertEqual(NS.Surfaces.Plans().p1.preview, "world")
    -- red under: `want = key ~= P.CURRENT and key or nil` (Current was the off value)
    assertTrue(P.SetPreviewAs("current"))
    assertEqual(P.PreviewAs(), "current")
    assertEqual(NS.Surfaces.Plans().p1.preview, "current")
    assertTrue(P.SetPreviewAs("off"))
    assertTrue(P.PreviewAs() == nil)
    assertFalse(P.SetPreviewAs("off"), "already off: no edge")
    assertFalse(P.SetPreviewAs("nope"))
end)

test("preview: Current previews where you are, disarmed, and follows a situation change", function()
    local NS = live(WORLD)
    local inputs = WORLD
    NS.Situation.ReadInputs = function() return inputs end
    assertTrue(NS.Preview.SetPreviewAs("current"))
    local plan = NS.Surfaces.Plans().p1
    assertEqual(plan.preview, "current")
    assertEqual(plan.order[1], T.seeded(NS, "bi.world"))
    local button = NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.world.rare"))[1]
    assertTrue(button ~= nil, "the solo set is drawn where you are")
    assertTrue(button:GetAttribute("macrotext") == nil, "disarmed")
    assertEqual(NS.Pad.Instance("p1").header.qcSituation:GetText(), "Preview: Current")
    inputs = MPLUS
    NS.Situation.RefreshNow("test")
    plan = NS.Surfaces.Plans().p1
    assertEqual(plan.preview, "current", "still a preview")
    assertEqual(plan.order[1], T.seeded(NS, "bi.mplus"))
    local pull = NS.Pad.ButtonsFor("p1", T.seeded(NS, "bi.mplus.pull"))[1]
    assertTrue(pull ~= nil, "the M+ set now")
    assertTrue(pull:GetAttribute("macrotext") == nil, "still disarmed")
end)

test("preview: the settings row's choices are Off, then every preset in order", function()
    local NS = live()
    local P = NS.Preview
    local choices = P.Choices()
    -- red under: the choices starting at Current (Current was the off value)
    assertEqual(choices[1].value, "off")
    assertEqual(choices[1].text, "Off")
    local presets = P.Presets()
    assertEqual(#choices, #presets + 1)
    for i, e in ipairs(presets) do assertEqual(choices[i + 1].value, e.key) end
    assertEqual(P.Label(nil), "Off")
    assertEqual(P.Label("off"), "Off")
end)

test("preview: the menu: Current, each season dungeon as M+, each season raid at Mythic, Arena, each battleground, Solo", function()
    local NS = live()
    local P = NS.Preview
    local keys = {}
    for i, e in ipairs(P.Presets()) do keys[i] = e.key end
    assertEqual(keys[1], "current")
    local nD, nR = #NS.GameIds.DUNGEONS, #NS.GameIds.RAIDS
    -- red under: one M+ entry, or a raid entry per difficulty (until 2026-10-25)
    for i = 2, 1 + nD do assertTrue(keys[i]:match("^mplus:%d+$") ~= nil, keys[i]) end
    for i = 2 + nD, 1 + nD + nR do assertTrue(keys[i]:match("^raid:%d+$") ~= nil, keys[i]) end
    assertEqual(keys[2 + nD + nR], "arena")
    for _, id in ipairs(NS.GameIds.DUNGEONS) do
        local e = P.FindPreset("mplus:" .. id)
        assertTrue(e ~= nil, "dungeon " .. id)
        assertEqual(e.snapshot.instanceID, id)
        assertEqual(e.snapshot.difficulty, "keystone")
    end
    for _, id in ipairs(NS.GameIds.RAIDS) do
        local e = P.FindPreset("raid:" .. id)
        assertTrue(e ~= nil, "raid " .. id)
        assertEqual(e.snapshot.instanceID, id)
        assertEqual(e.snapshot.difficulty, "mythic", "Mythic only")
    end
    for _, key in ipairs({ "arena", "bg:ab", "bg:wsg", "world" }) do
        assertTrue(P.FindPreset(key) ~= nil, key)
    end
    assertEqual(keys[#keys], "world", "Solo last")
    assertEqual(P.FindPreset("bg:ab").snapshot.instanceID, 529, "the battleground's lowest id")
    assertTrue(P.FindPreset("mplus") == nil and P.FindPreset("raid:heroic") == nil, "the old keys are gone")
    assertTrue(P.FindPreset("nope") == nil)
end)

test("preview: the menu's labels: dungeons and raids A-Z by name, Raid · Mythic · <raid>, BG - <name>, Solo", function()
    local NS = live()
    NS.Compat.SpecName = function() return "Frost" end
    local names = { [2526] = "Algeth'ar Academy", [658] = "Pit of Saron", [1753] = "Seat of the Triumvirate",
        [1209] = "Skyreach", [2805] = "Windrunner Spire", [2811] = "Magisters' Terrace",
        [2915] = "Nexus-Point Xenas", [2874] = "Maisara Caverns",
        [2912] = "The Voidspire", [2939] = "The Dreamrift", [2913] = "March on Quel'Danas" }
    NS.Compat.InstanceName = function(id) return names[id] end
    local P, DOT = NS.Preview, " \194\183 "
    local labels = {}
    for _, e in ipairs(P.Presets()) do labels[#labels + 1] = e.label end
    -- red under: the season lists' own order (Algeth'ar, Pit of Saron, ...)
    assertEqual(labels[2], "M+" .. DOT .. "Algeth'ar Academy" .. DOT .. "Frost")
    assertEqual(labels[3], "M+" .. DOT .. "Magisters' Terrace" .. DOT .. "Frost")
    assertEqual(labels[9], "M+" .. DOT .. "Windrunner Spire" .. DOT .. "Frost")
    assertEqual(labels[10], "Raid" .. DOT .. "Mythic" .. DOT .. "March on Quel'Danas")
    assertEqual(labels[11], "Raid" .. DOT .. "Mythic" .. DOT .. "The Dreamrift")
    assertEqual(labels[12], "Raid" .. DOT .. "Mythic" .. DOT .. "The Voidspire")
    assertEqual(P.FindPreset("mplus:2805").snapshot.previewDungeon, "Windrunner Spire")
    -- red under: the battleground's name alone
    assertEqual(P.FindPreset("bg:ab").label, "BG - Arathi Basin")
    -- red under: "World · Solo"
    assertEqual(P.FindPreset("world").label, "Solo")
end)

test("preview: [phase 3] the Preview as row and `/qc preview` drive the same switch", function()
    local NS, m = live()
    local S = NS.SchemaRuntime
    -- red under: the row reading "current" when off
    assertEqual(S.Get("state.previewAs"), "off")
    assertTrue(S.Set("state.previewAs", "arena"))
    assertEqual(NS.Preview.PreviewAs(), "arena")
    assertFalse((S.Set("state.previewAs", "nope")), "not a situation")
    assertTrue(S.Set("state.previewAs", "off"))
    assertTrue(NS.Preview.PreviewAs() == nil)
    assertTrue(S.Set("state.previewAs", "current"))
    assertEqual(NS.Preview.PreviewAs(), "current")
    assertEqual(S.Get("state.previewAs"), "current")
    m.prints = {}
    NS.addon:OnSlashCommand("preview off")
    assertTrue(NS.Preview.PreviewAs() == nil)
    assertTrue(m.prints[#m.prints]:find("Preview off.", 1, true) ~= nil, m.prints[#m.prints])
    m.prints = {}
    NS.addon:OnSlashCommand("preview")
    -- red under: a bare `/qc preview` that prints the menu (QC-03: it starts Current, the window up)
    assertEqual(NS.Preview.PreviewAs(), "current")
    assertTrue(m.prints[#m.prints]:find("Previewing: Current", 1, true) ~= nil, m.prints[#m.prints])
    assertTrue(NS.PreviewWindow.IsShown())
    m.prints = {}
    NS.DebugLog:Clear()
    NS.addon:OnSlashCommand("preview list")
    -- AD-79-QC (LibKa0s#79): the menu is a report, read in the console; chat holds the one pointer.
    -- Re-pinned from reading the menu in chat.
    assertEqual(#m.prints, 1, table.concat(m.prints, " | "))
    local text = table.concat(NS.DebugLog.buffer, "\n")
    assertTrue(text:find("raid:2912", 1, true) ~= nil, text)
    NS.addon:OnSlashCommand("preview bg:ab")
    assertEqual(NS.Preview.PreviewAs(), "bg:ab")
    m.prints = {}
    NS.addon:OnSlashCommand("preview nope")
    assertTrue(m.prints[1]:find("No situation named nope", 1, true) ~= nil, m.prints[1])
    assertTrue(m.prints[1]:find("Type /qc preview list for the list.", 1, true) ~= nil, m.prints[1])
end)

test("preview: [final 13] `/qc preview` reads the situation's name without regard to case", function()
    local NS, m = live()
    -- red under: FindPreset on the key as typed (Arena is not arena)
    NS.addon:OnSlashCommand("preview Arena")
    assertEqual(NS.Preview.PreviewAs(), "arena")
    m.prints = {}
    NS.addon:OnSlashCommand("preview OFF")
    assertTrue(NS.Preview.PreviewAs() == nil)
    assertTrue(m.prints[#m.prints]:find("Preview off.", 1, true) ~= nil, m.prints[#m.prints])
end)

test("preview: [final 10] a dungeon preview fills {dungeon}, and the header names the preview as its menu does", function()
    local NS = live()
    NS.Compat.InstanceName = function(id) return id == 2805 and "Windrunner Spire" or nil end
    local cid = NS.Library.CreateCallout({ name = "Go", text = "Go {dungeon} +{key}", channel = "party" })
    local gid = NS.Library.CreateGroup({ name = "Mine", callouts = { cid }, when = { content = { mythicPlus = true } } })
    NS.Library.AddGroupToSurface("pad", "p1", gid, 1)
    assertTrue(NS.Preview.SetPreviewAs("mplus:2805"))
    -- red under: Surfaces.BakeContext reads only the challengeMapID, which a preview has none of
    assertEqual(NS.Surfaces.BakeContext(NS.Preview.PreviewSnapshot()).dungeon, "Windrunner Spire")
    local slot = NS.Surfaces.Plans().p1.sections[1].slots[1]
    assertEqual(slot.line, "/p Go Windrunner Spire +10")
    local DOT = " \194\183 "
    -- red under: the preview header reads SituationText (no dungeon, and every raid reads "Raid")
    local header = NS.Pad.Instance("p1").header.qcSituation:GetText()
    assertEqual(header, "Preview: " .. NS.Preview.Label("mplus:2805"))
    assertTrue(header:find("M+" .. DOT .. "Windrunner Spire", 1, true) ~= nil, header)
    NS.Preview.SetPreviewAs("raid:2912")
    assertTrue(NS.Pad.Instance("p1").header.qcSituation:GetText():find("Preview: Raid" .. DOT .. "Mythic", 1, true) ~= nil)
end)

-- ── the preview echo (2026-10-20): a previewed press prints the line it would have sent ──────

-- A user group with one callout, shown in the previewed open world (an empty When).
local function echoGroup(NS, text, channel)
    local Lib = NS.Library
    local cid = Lib.CreateCallout({ name = "Echo", text = text, channel = channel })
    local gid = Lib.CreateGroup({ name = "Echoes", callouts = { cid } })
    Lib.AddGroupToSurface("pad", "p1", gid, 1)
    Lib.AddGroupToSurface("dial", "d2", gid, 1)
    return cid, gid
end

test("preview: [echo] a previewed button prints [QC] /<slash> <resolved text>, and still sends nothing", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Go {me}", "yell")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertTrue(button ~= nil)
    local results = 0
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SEND_RESULT, function() results = results + 1 end)
    local before = #m.sentMacros
    m.prints = {}
    m.__click(button)
    -- red under: drop `echo = preview and slot.line` from Pad's arm (modules/Pad.lua)
    assertEqual(#m.prints, 1)
    -- {me} draws the sample "you" in a preview, never your name (LibKa0s#138, RV-QC)
    assertEqual(m.prints[1], NS.PREFIX .. " /y Go " .. NS.Preview.SampleMe())
    assertEqual(#m.sentMacros, before, "nothing reaches chat")
    assertEqual(results, 0, "nothing reported")
    assertTrue(button:GetAttribute("macrotext") == nil, "still disarmed")
end)

test("preview: [QFE-E1] a previewed emote button prints [QC] /e <resolved text>", function()
    local NS, m = live()
    local cid = echoGroup(NS, "waves at {me}", "emote")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    assertEqual(m.prints[1], NS.PREFIX .. " /e waves at " .. NS.Preview.SampleMe())
end)

test("preview: [echo] the slash follows the channel the previewed situation resolves", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Incoming", "smartGroup")
    assertTrue(NS.Preview.SetPreviewAs("raid:2912"))
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    assertEqual(m.prints[1], NS.PREFIX .. " /raid Incoming")
end)

test("preview: [echo review 3] a padlocked previewed button echoes its line, naming no lock", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Pull", "raid")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertTrue(button ~= nil)
    m.prints = {}
    m.__click(button)
    -- locks read the real group, not the previewed situation: the echo is what it would send
    assertEqual(m.prints[1], NS.PREFIX .. " /raid Pull")
end)

test("preview: [echo] a live button prints nothing extra", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Hello", "say")
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertEqual(button:GetAttribute("macrotext"), "/s Hello")
    m.prints = {}
    m.__click(button)
    assertEqual(#m.prints, 0)
    assertEqual(m.sentMacros[#m.sentMacros].text, "/s Hello")
end)

test("preview: [echo] the edit preview echoes too, and a press in combat prints without writing", function()
    local NS, m = live()
    local cid, gid = echoGroup(NS, "Stack", "party")
    assertTrue(NS.Preview.SetEditPreview(gid))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    m.prints = {}
    m.__click(button)
    assertEqual(m.prints[1], NS.PREFIX .. " /p Stack")
    -- In combat (the meta is already baked): a press prints and changes no secure attribute.
    m.__setCombat(true)
    local type0, text0 = button:GetAttribute("type"), button:GetAttribute("macrotext")
    NS.SendEngine.OnClick(button, "LeftButton", false)
    NS.SendEngine.OnClick(button, "LeftButton", true)
    assertEqual(#m.prints, 2)
    assertEqual(button:GetAttribute("type"), type0)
    assertEqual(button:GetAttribute("macrotext"), text0)
    assertEqual(#m.blocked, 0)
    m.__setCombat(false)
end)

test("preview: [echo] a previewed dial wedge prints the line too", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Lust now", "instance")
    assertTrue(NS.Preview.SetPreviewAs("mplus:2805"))
    local w = NS.Dial.WedgesFor("d2", cid)[1]
    assertTrue(w ~= nil, "the previewed dial draws the wedge")
    assertTrue(w:GetAttribute("macrotext") == nil, "disarmed")
    local before = #m.sentMacros
    m.prints = {}
    m.__click(w)
    assertEqual(m.prints[#m.prints], NS.PREFIX .. " /i Lust now")
    assertEqual(#m.sentMacros, before)
end)

-- ── the click preview (QC-07, owner request 2026-10-23): what a press would send, filled or mocked ──

-- Every chat-sending API the client has, as counting spies: a preview or test click must reach none.
local function sendSpy(m)
    local calls = { n = 0 }
    local function spy(name) return function() calls.n = calls.n + 1 calls[#calls + 1] = name end end
    m.SendChatMessage = spy("SendChatMessage")
    m.SendAddonMessage = spy("SendAddonMessage")
    m.C_ChatInfo.SendChatMessage = spy("C_ChatInfo.SendChatMessage")
    m.C_ChatInfo.SendAddonMessage = spy("C_ChatInfo.SendAddonMessage")
    return calls
end

local RT8 = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_8:0|t"

test("preview: [click] a token with no value right now prints its mock", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Hit {target} at +{key}", "party")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    -- red under: echo the baked line (`/p Hit %t at +`) instead of NS.Preview.SlotEcho's mocked one
    assertEqual(m.prints[1], NS.PREFIX .. " /p Hit <target> at +<key>")
end)

test("preview: [click] tokens with a value right now print it: the target, the marker, the key", function()
    local NS, m = live()
    local cid = echoGroup(NS, "{rt8} on {target}, {me} at +{key}", "instance")
    assertTrue(NS.Preview.SetPreviewAs("mplus:2805"))
    m.__unitExists.target = true
    m.UnitName = function(unit) return unit == "target" and "Bossman" or "Testchar" end
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    local key = NS.Preview.PreviewSnapshot().keyLevel
    assertEqual(m.prints[1], NS.PREFIX .. " /i " .. RT8 .. " on Bossman, " .. NS.Preview.SampleMe() .. " at +" .. tostring(key))
end)

test("preview: [click] a group token reads as its mock outside a raid", function()
    local NS, m = live()
    local cid = echoGroup(NS, "{g2} to the left", "say")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    assertEqual(m.prints[1], NS.PREFIX .. " /s <group 2> to the left")
end)

test("preview: [click] a callout that would send nothing says why, in the Groups page's words", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Incoming", "smartGroup")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    m.prints = {}
    m.__click(button)
    -- red under: echo only a slot with a line (`echo = preview and slot.line`)
    assertEqual(#m.prints, 1)
    assertEqual(m.prints[1], NS.PREFIX .. " (nothing sent: " .. NS.PadRender.REASON_TEXT.solo .. ")")
end)

test("preview: [click] a previewed dial wedge prints the mocked line too", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Kick {focus}", "instance")
    assertTrue(NS.Preview.SetPreviewAs("mplus:2805"))
    m.prints = {}
    m.__click(NS.Dial.WedgesFor("d2", cid)[1])
    assertEqual(m.prints[#m.prints], NS.PREFIX .. " /i Kick <focus>")
end)

test("preview: [click] a test-mode placeholder prints its label and that it is a placeholder", function()
    local NS, m = live()
    assertTrue(NS.Preview.SetTestMode(true))
    local button = NS.Pad.ButtonsFor("p1", "test.1.1")[1]
    local wedge = NS.Dial.WedgesFor("d2", "test.1.2")[1]
    assertTrue(button ~= nil and wedge ~= nil, "test mode draws the placeholders")
    local names = {}
    NS.Surfaces.EachSlot(NS.Surfaces.Plans().p1, function(s) names[s.calloutId] = s.name end)
    m.prints = {}
    m.__click(button)
    m.__click(wedge)
    assertEqual(#m.prints, 2)
    assertEqual(m.prints[1], NS.PREFIX .. " " .. names["test.1.1"] .. " (test-mode placeholder: nothing sent)")
    assertEqual(m.prints[2], NS.PREFIX .. " " .. names["test.1.2"] .. " (test-mode placeholder: nothing sent)")
end)

test("preview: [click] no preview or test click reaches a send API, the guard or the echo tracker", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Pull {target}", "party")
    local calls = sendSpy(m)
    local results = 0
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SEND_RESULT, function() results = results + 1 end)
    local before = #m.sentMacros
    assertTrue(NS.Preview.SetPreviewAs("world"))
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    m.__click(NS.Dial.WedgesFor("d2", cid)[1])
    NS.Preview.SetPreviewAs("off")
    assertTrue(NS.Preview.SetTestMode(true))
    m.__click(NS.Pad.ButtonsFor("p1", "test.1.1")[1])
    m.__click(NS.Dial.WedgesFor("d2", "test.1.2")[1])
    assertEqual(calls.n, 0, "no send API: " .. table.concat(calls, ","))
    assertEqual(#m.sentMacros, before, "no macro ran")
    assertEqual(results, 0, "nothing reported")
    assertTrue(NS.State.lastSendAt == nil, "the spam guard is untouched")
    assertEqual(NS.SendEngine.EchoState().pending, 0, "no echo awaited")
end)

test("preview: [click] a live armed button is unchanged: it sends its line and prints nothing", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Hit {target} {rt8}", "say")
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertEqual(button:GetAttribute("type"), "macro")
    assertEqual(button:GetAttribute("macrotext"), "/s Hit %t {rt8}")
    assertTrue(button.qcMeta.echo == nil, "a live button carries no echo")
    m.prints = {}
    m.__click(button)
    assertEqual(#m.prints, 0)
    assertEqual(m.sentMacros[#m.sentMacros].text, "/s Hit %t {rt8}")
    assertTrue(NS.State.lastSendAt ~= nil, "a live press stamps the guard")
end)

-- ── a preview or test dial stays open on a pick (QF-01, owner 2026-10-23) ─────────────────────────

-- A mouse pick on an open dial (tests/dial_pick.lua, shared with test_edit_preview.lua).
local pickOnDial = dofile("tests/dial_pick.lua")

test("preview: [QF-01] a slice pick on a previewed, test or edit-preview dial echoes and leaves the dial open", function()
    local NS, m = live()
    local cid, gid = echoGroup(NS, "Kick {focus}", "instance")
    assertTrue(NS.Preview.SetPreviewAs("mplus:2805"))
    assertTrue(NS.Dial.IsOpen("d2"), "a preview opens the dial")
    m.prints = {}
    pickOnDial(NS, m, "d2", NS.Dial.WedgesFor("d2", cid)[1])
    assertEqual(m.prints[#m.prints], NS.PREFIX .. " /i Kick <focus>")
    -- red under: WEDGE_POST closing unconditionally (or Dial.Apply not passing plan.test to DS.Load)
    assertTrue(NS.Dial.IsOpen("d2"), "Preview as: the dial stays open")
    NS.Preview.SetPreviewAs("off")
    assertTrue(NS.Preview.SetTestMode(true))
    assertTrue(NS.Dial.IsOpen("d2"), "test mode opens the dial")
    m.prints = {}
    pickOnDial(NS, m, "d2", NS.Dial.WedgesFor("d2", "test.1.2")[1])
    assertEqual(#m.prints, 1, "the placeholder line")
    assertTrue(NS.Dial.IsOpen("d2"), "test mode: the dial stays open")
    NS.Preview.SetEditPreview(gid)
    assertTrue(NS.Dial.IsOpen("d2"), "the edit preview opens the dial")
    m.prints = {}
    pickOnDial(NS, m, "d2", NS.Dial.WedgesFor("d2", cid)[1])
    assertEqual(#m.prints, 1, "the edit preview's echo")
    assertTrue(NS.Dial.IsOpen("d2"), "the edit preview: the dial stays open")
    assertEqual(#m.blocked, 0)
end)

test("preview: [QF-01] after /qc preview off a pick on the live dial sends and closes it", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Pull now", "say")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    NS.Preview.SetPreviewAs("off")
    assertEqual(NS.Dial.Instance("d2").header:GetAttribute("qc-preview"), false, "the live rebuild clears it")
    m.__click(NS.Dial.Instance("d2").header, "Toggle")
    assertTrue(NS.Dial.IsOpen("d2"))
    local before = #m.sentMacros
    pickOnDial(NS, m, "d2", NS.Dial.WedgesFor("d2", cid)[1])
    assertEqual(#m.sentMacros, before + 1, "the live pick sends")
    assertFalse(NS.Dial.IsOpen("d2"), "and closes the dial")
end)

-- ── a ping or a marker action (CA-M1-12, combined actions §4 step 9) ───────────────────────────

local function actionGroup(NS, fields)
    local Lib = NS.Library
    fields.name, fields.text, fields.channel = fields.name or "Act", "", "gameEmote"
    local cid = Lib.CreateCallout(fields)
    local gid = Lib.CreateGroup({ name = "Actions", callouts = { cid } })
    Lib.AddGroupToSurface("pad", "p1", gid, 1)
    return cid
end

test("preview: [CA-M1-12] a previewed ping-only callout prints would ping Attack on your target", function()
    local NS, m = live()
    local cid = actionGroup(NS, { ping = "attack" })
    assertTrue(NS.Preview.SetPreviewAs("world"))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    -- red under: SlotEcho answering a string (meta.echo is always a list now)
    assertEqual(type(button.qcMeta.echo), "table")
    m.prints = {}
    m.sentMacros = {}
    m.__click(button)
    -- red under: the raw macro printed ("/ping [@target,exists] 1")
    assertEqual(#m.prints, 1)
    assertEqual(m.prints[1], NS.PREFIX .. " would ping Attack on your target")
    assertEqual(#m.sentMacros, 0)
end)

test("preview: [CA-M1-12] a previewed marker-only callout prints the marker as its icon", function()
    local NS, m = live()
    local cid = actionGroup(NS, { marker = 8 })
    assertTrue(NS.Preview.SetPreviewAs("world"))
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    assertEqual(m.prints[1], NS.PREFIX .. " would mark your target " .. RT8)
end)

test("preview: [QC-23] a previewed Clear mark callout prints that it would clear the mark", function()
    local NS, m = live()
    local cid = actionGroup(NS, { marker = 0 })
    assertTrue(NS.Preview.SetPreviewAs("world"))
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    -- red under: actionEcho drawing marker 0 as {rt0}
    assertEqual(m.prints[1], NS.PREFIX .. " would clear the mark on your target")
end)

test("preview: [CA-M1-12] a skipped action shows its reason, and every entry is its own print", function()
    local NS, m = live()
    m.SLASH_PING1 = nil
    local cid = actionGroup(NS, { ping = "warning" })
    assertTrue(NS.Preview.SetPreviewAs("world"))
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    assertEqual(#m.prints, 1)
    assertEqual(m.prints[1], NS.PREFIX .. " (nothing sent: " .. NS.PadRender.REASON_TEXT.noPing .. ")")
    local slot = NS.Surfaces.Slot(cid, NS.Library.Callout(cid), NS.Situation.Current())
    local echo = NS.Preview.SlotEcho(slot, NS.Library.Callout(cid), NS.Situation.Current())
    assertEqual(#echo, 1)
    for _, e in ipairs(echo) do assertTrue(not e:find("\n", 1, true), "no raw newline in one print") end
end)

-- ── one echo row per action (CA-M2-6, combined actions §4 step 9) ───────────────────────────────

test("preview: [CA-M2-6] a previewed combined callout prints each action, baked or skipped, in order", function()
    local NS, m = live()
    m.SLASH_TARGET_MARKER1 = nil   -- the marker is skipped: noMarker
    -- the emote is skipped too: no emote map is planted here, so POINT is not on this client
    local cid = NS.Library.CreateCallout({ name = "Kick", text = "Kick {target}", channel = "say", emote = "POINT",
        ping = "attack", marker = 8 })
    NS.Library.AddGroupToSurface("pad", "p1", NS.Library.CreateGroup({ name = "Combo", callouts = { cid } }), 1)
    assertTrue(NS.Preview.SetPreviewAs("world"))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertEqual(#button.qcMeta.echo, 4, "one entry per set action")
    m.__unitExists.target = true
    m.UnitName = function(unit) return unit == "target" and "Bossman" or "Testchar" end
    m.prints, m.sentMacros = {}, {}
    m.__click(button)
    local R = NS.PadRender.REASON_TEXT
    -- red under: SlotEcho listing the baked actions, then the skipped ones (no KIND_ORDER sort)
    assertEqual(#m.prints, 4, "each entry its own print")
    assertEqual(m.prints[1], NS.PREFIX .. " /s Kick Bossman", "the target filled at the click")
    assertEqual(m.prints[2], NS.PREFIX .. " (nothing sent: " .. R.unknownEmote .. ")")
    assertEqual(m.prints[3], NS.PREFIX .. " would ping Attack on your target")
    assertEqual(m.prints[4], NS.PREFIX .. " (nothing sent: " .. R.noMarker .. ")")
    for _, p in ipairs(m.prints) do assertTrue(not p:find("\n", 1, true), p) end
    assertEqual(#m.sentMacros, 0)
end)

test("preview: [CA-M2-6] a Line beside a marker: with no target the Line's %t prints its mock, the marker its icon", function()
    local NS, m = live()
    local cid = NS.Library.CreateCallout({ name = "Mark", text = "Skull on {target}", channel = "say",
        marker = 8 })
    NS.Library.AddGroupToSurface("pad", "p1", NS.Library.CreateGroup({ name = "Combo", callouts = { cid } }), 1)
    assertTrue(NS.Preview.SetPreviewAs("world"))
    m.prints = {}
    m.__click(NS.Pad.ButtonsFor("p1", cid)[1])
    assertEqual(#m.prints, 2)
    assertEqual(m.prints[1], NS.PREFIX .. " /s Skull on " .. NS.Preview.MOCK.target)
    assertEqual(m.prints[2], NS.PREFIX .. " would mark your target " .. RT8)
end)

-- ── the send feedback on a preview click (TS-4, test-sim 2026-12-09) ───────────────────────────────

test("preview: [TS-4] a click on a test placeholder plays the sent flash and the after-sending glow, and sends nothing", function()
    local NS, m = live()
    for kind, id in pairs({ pad = "p1", dial = "d2" }) do
        assertTrue(NS.SchemaRuntime.Set(kind .. ".icon.glowEnabled", true, id))
        assertTrue(NS.SchemaRuntime.Set(kind .. ".icon.glowWhen", "send", id))
    end
    local results = 0
    local t = NS.Bus:NewTarget()
    t:RegisterMessage(NS.MSG.SEND_RESULT, function() results = results + 1 end)
    assertTrue(NS.Preview.SetTestMode(true))
    local button = NS.Pad.ButtonsFor("p1", "test.1.1")[1]
    local other = NS.Pad.ButtonsFor("p1", "test.1.3")[1]
    local wedge = NS.Dial.WedgesFor("d2", "test.1.2")[1]
    m.__click(button)
    m.__click(wedge)
    -- red under: the echo branch returning before the paint (modules/SendEngine.lua press)
    assertTrue(button.qcFlash:IsShown(), "the pad button flashes")
    assertTrue(button.qcSending == true, "and runs its After sending glow")
    assertTrue(wedge.qcFlash:IsShown(), "the wedge flashes")
    assertTrue(wedge.qcSending == true, "and glows")
    assertFalse(other.qcFlash:IsShown(), "that button only")
    assertEqual(#m.sentMacros, 0, "nothing sent")
    assertEqual(results, 0, "no SEND_RESULT on the bus")
    assertTrue(NS.State.lastSendAt == nil, "no guard stamp")
    m.__fireTimers()
    assertFalse(button.qcFlash:IsShown(), "the flash ends")
    assertFalse(wedge.qcFlash:IsShown())
end)

test("preview: [TS-4] a previewed button flashes on a click too, and a live button's flash still waits for its result", function()
    local NS, m = live()
    local cid = echoGroup(NS, "Pull {target}", "party")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    m.__click(button)
    -- red under: a flash for test placeholders only (meta.echo covers every preview flavor)
    assertTrue(button.qcFlash:IsShown())
    NS.Preview.SetPreviewAs("off")
    m.__fireTimers()
    local liveButton = NS.Pad.ButtonsFor("p1", cid)[1]
    m.__click(liveButton)
    assertFalse(liveButton.qcFlash:IsShown(), "a live press flashes on its send result, not on the click")
end)

test("preview: [TS-1] a click on a test or previewed button plays the picked sound once with Play a sound on send on, none with it off, and sends nothing", function()
    local NS, m = live()
    local S = NS.SchemaRuntime
    local got = {}
    m.PlaySound = function(id, channel) got[#got + 1] = tostring(id) .. ":" .. tostring(channel) end
    m.PlaySoundFile = function(file, channel) got[#got + 1] = tostring(file) .. ":" .. tostring(channel) end
    local function rang(btn)
        got = {}
        m.__click(btn)
        return table.concat(got, ",")
    end
    local cid = echoGroup(NS, "Pull {target}", "party")
    assertTrue(NS.Preview.SetTestMode(true))
    local button = NS.Pad.ButtonsFor("p1", "test.1.1")[1]
    local wedge = NS.Dial.WedgesFor("d2", "test.1.2")[1]
    assertTrue(S.Set("behavior.sounds", false))
    assertEqual(rang(button), "", "silent with the setting off")
    assertEqual(rang(wedge), "", "on the dial too")
    assertTrue(S.Set("behavior.sounds", true))
    assertTrue(S.Set("behavior.soundChannel", "Music"))
    -- red under: previewSent (modules/Pad.lua) without NS.PlaySendSound
    assertEqual(rang(button), "3081:Music", "one sound on the pad, on the picked channel")
    -- red under: Dial.PreviewSent (modules/Dial.lua) without it
    assertEqual(rang(wedge), "3081:Music", "one on the dial")
    assertTrue(NS.Preview.SetPreviewAs("world"))
    assertEqual(rang(NS.Pad.ButtonsFor("p1", cid)[1]), "3081:Music", "and one under Preview as")
    assertEqual(#m.sentMacros, 0, "nothing sent")
    assertTrue(NS.State.lastSendAt == nil, "no guard stamp")
end)

test("preview: [TS-1] the send sound is heard on every preview flavor, and a click the preview cooldown holds is silent", function()
    local NS, m = live()
    local S = NS.SchemaRuntime
    local rung = 0
    m.PlaySound = function() rung = rung + 1 end
    m.PlaySoundFile = m.PlaySound
    assertTrue(S.Set("behavior.sounds", true))
    assertTrue(S.Set("behavior.calloutCooldown", 5))
    local cid, gid = echoGroup(NS, "Stack", "party")
    m.__now = 500
    for name, start in pairs({
        testMode = function() return NS.Preview.SetTestMode(true) and "test.1.1" end,
        previewAs = function() return NS.Preview.SetPreviewAs("world") and cid end,
        editPreview = function() return NS.Preview.SetEditPreview(gid) and cid end,
    }) do
        m.__now, rung = m.__now + 100, 0
        local btn = NS.Pad.ButtonsFor("p1", start())[1]
        m.__click(btn)
        assertEqual(rung, 1, name .. ": the first click is heard")
        m.__now = m.__now + 2
        m.__click(btn)
        -- red under: pressEcho (modules/SendEngine.lua) painting the feedback before it asks previewCooling
        assertEqual(rung, 1, name .. ": a held click is silent, as a held press is live")
        NS.Preview.SetEditPreview(nil)
        NS.Preview.SetPreviewAs("off")
        NS.Preview.SetTestMode(false)
    end
    assertEqual(#m.sentMacros, 0, "nothing sent")
end)

test("preview: [TS-2] a click on a previewed callout that would send nothing only says why, with no flash, no glow and no sound", function()
    local NS, m = live()
    local S = NS.SchemaRuntime
    for kind, id in pairs({ pad = "p1", dial = "d2" }) do
        assertTrue(S.Set(kind .. ".icon.glowEnabled", true, id))
        assertTrue(S.Set(kind .. ".icon.glowWhen", "send", id))
    end
    assertTrue(S.Set("behavior.sounds", true))
    local rung = 0
    m.PlaySound = function() rung = rung + 1 end
    m.PlaySoundFile = m.PlaySound
    local silent, silentGroup = echoGroup(NS, "Incoming", "smartGroup")
    local sends = echoGroup(NS, "Incoming", "say")
    local function check(what, btn, felt)
        rung, m.prints = 0, {}
        m.__click(btn)
        assertEqual(#m.prints, 1, what .. ": one line")
        assertEqual(m.prints[1]:find("(nothing sent: ", 1, true) ~= nil, not felt, what .. ": and the right one")
        -- red under: pressEcho (modules/SendEngine.lua) playing the feedback whatever the slot baked
        assertEqual(btn.qcFlash:IsShown() == true, felt, what .. ": the sent flash")
        assertEqual(btn.qcSending == true, felt, what .. ": the After sending glow")
        assertEqual(rung, felt and 1 or 0, what .. ": the send sound")
    end
    assertTrue(NS.Preview.SetPreviewAs("world"))
    check("pad, nothing to send", NS.Pad.ButtonsFor("p1", silent)[1], false)
    check("dial, nothing to send", NS.Dial.WedgesFor("d2", silent)[1], false)
    check("pad, a line to send", NS.Pad.ButtonsFor("p1", sends)[1], true)
    check("dial, a line to send", NS.Dial.WedgesFor("d2", sends)[1], true)
    -- A combined callout whose text has nowhere to go still pings, so its click is felt.
    local mixed = echoGroup(NS, "Incoming", "smartGroup")
    assertTrue(S.Set("callout.ping", "attack", mixed))
    rung, m.prints = 0, {}
    local btn = NS.Pad.ButtonsFor("p1", mixed)[1]
    m.__click(btn)
    assertEqual(#m.prints, 2, "one line for each action")
    -- red under: pressEcho staying silent because one of the actions was skipped
    assertEqual(btn.qcFlash:IsShown() == true, true, "one action of two would act: the sent flash")
    assertEqual(rung, 1, "and the send sound")
    -- The edit preview rules on its own plan, the same way.
    assertTrue(NS.Preview.SetPreviewAs("off"))
    assertTrue(NS.Preview.SetEditPreview(silentGroup))
    -- red under: pressEcho playing the feedback for every press in the edit preview
    check("edit preview, nothing to send", NS.Pad.ButtonsFor("p1", silent)[1], false)
    assertEqual(#m.sentMacros, 0, "nothing sent")
end)

-- ── an empty pad (docs/test-sim/2026-12-31, TS-4; row 11 of 2026-12-09) ─────────────────────────────

test("preview: [TS-4] a situation no group on the pad is for previews an empty pad, marked, with no button left behind", function()
    local NS = live()
    local cid = NS.Library.CreateCallout({ name = "Inc", text = "Incoming", channel = "party" })
    local gid = NS.Library.CreateGroup({ name = "Raid only", callouts = { cid }, when = { content = { raid = true } } })
    NS.db.profile.pads.p1.groups = { gid }
    for vis, liveShown in pairs({ always = true, whenActive = false }) do
        NS.db.profile.pads.p1.look.visibility = vis
        NS.Surfaces.Request("test")
        local inst = NS.Pad.Instance("p1")
        assertEqual(inst.root:IsShown(), liveShown, vis .. ": the empty pad, live")
        assertTrue(NS.Preview.SetTestMode(true))
        assertTrue(NS.Pad.ButtonsFor("p1", "test.1.1")[1] ~= nil, "placeholders first, so there is something to clear")
        assertTrue(NS.Preview.SetPreviewAs("world"))
        assertEqual(#NS.Surfaces.Plans().p1.sections, 0, "no group is active there")
        -- red under: a preview plan the visibility driver hides for having nothing active
        assertTrue(inst.root:IsShown(), vis .. ": the preview shows the empty pad, so it can be judged")
        assertEqual(#inst.buttons.active, 0, "no placeholder left on it")
        assertEqual(inst.mark, NS.L["PREVIEW"], "and it says it is a preview")
        NS.Preview.SetPreviewAs("off")
    end
end)
