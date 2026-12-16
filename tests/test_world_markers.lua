-- tests/test_world_markers.lua — the World marker action and the World markers set (R8-QC1, owner
-- feedback round 8: "Add support for world markers (the same way you did for raid markers). Also create
-- default set."): Compat's commands and their gate, Bake's /wm and /cwm lines, their order and budget,
-- Library's check and seeding copy, the member row, the popup, the previews, the tooltip, /qc check,
-- the press note, the Groups row, the shipped set and schema step 24; since the 2026-12-16 test/sim
-- re-look (TS-2), the shipped set's previewed buttons on both branches of the client's answer.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local PARTY = { group = "party", instanceGroup = false, lockdown = {} }

local function bake()
    local NS, env, m = T.newAddon()
    env.MAXEMOTEINDEX = 80
    env.EMOTE73_TOKEN, env.EMOTE73_CMD1 = "POINT", "/point"
    NS.Emotes.Reset()
    return NS.Bake, m, NS
end

-- A callout with no Line (channel None) and only the fields given.
local function none(over)
    local c = { name = "x", text = "", channel = "gameEmote" }
    for k, v in pairs(over or {}) do c[k] = v end
    return c
end

-- ── Compat ───────────────────────────────────────────────────────────────────────────────────

test("world markers: Compat reads /wm and /cwm with the localized ALL, nil when absent, secret or switched off", function()
    local NS, m = T.newAddon()
    m.issecretvalue = T.isSecret
    local C = NS.Compat
    -- red under: no Compat.WorldMarkerCommand / Compat.ClearWorldMarkerCommand
    assertEqual(C.WorldMarkerCommand(), "/wm")
    assertEqual(C.ClearWorldMarkerCommand(), "/cwm All")
    m.SLASH_WORLD_MARKER1, m.SLASH_CLEAR_WORLD_MARKER1, m.ALL = "/mm", "/bmm", "Todos"
    assertEqual(C.WorldMarkerCommand(), "/mm", "a localized client's command")
    assertEqual(C.ClearWorldMarkerCommand(), "/bmm Todos", "and its localized all, which /cwm compares")
    m.worldMarkersEnabled = false
    assertNil(C.WorldMarkerCommand(), "the world-marker system is off")
    assertNil(C.ClearWorldMarkerCommand())
    m.worldMarkersEnabled = T.secret(false)
    assertEqual(C.WorldMarkerCommand(), "/mm", "a secret answer leaves it to the command")
    m.IsRaidMarkerSystemEnabled = nil
    assertEqual(C.WorldMarkerCommand(), "/mm", "no such function (WoW Forever): the command decides")
    m.SLASH_WORLD_MARKER1 = T.secret("/wm")
    assertNil(C.WorldMarkerCommand(), "a secret command")
    m.SLASH_WORLD_MARKER1, m.SLASH_CLEAR_WORLD_MARKER1 = nil, nil
    assertNil(C.WorldMarkerCommand(), "no global")
    assertNil(C.ClearWorldMarkerCommand())
    m.SLASH_CLEAR_WORLD_MARKER1, m.ALL = "/cwm", nil
    assertNil(C.ClearWorldMarkerCommand(), "no ALL: no clear line a localized /cwm would take")
end)

-- ── Bake ────────────────────────────────────────────────────────────────────────────────────

test("world markers: 1 to 8 bake a bare /wm N (no @target: the player clicks the ground), 0 bakes /cwm All", function()
    local B = bake()
    for n = 1, 8 do
        local macro, reason, info = B.BakeActions(none{ worldMarker = n }, PARTY)
        -- red under: no worldMarker action in BakeActions (noAction)
        assertEqual(macro, "/wm " .. n, tostring(reason)) assertNil(reason)
        local a = info.baked[1]
        assertEqual(a.kind, "worldMarker") assertEqual(a.value, n)
        assertNil(a.chatType) assertNil(a.lock)
        assertEqual(a.length, #macro) assertEqual(info.total, #macro)
    end
    local macro, reason, info = B.BakeActions(none{ worldMarker = 0 }, PARTY)
    assertEqual(macro, "/cwm All") assertNil(reason)
    assertEqual(info.baked[1].value, 0)
end)

test("world markers: Clear all bakes the client's localized ALL", function()
    local B, m = bake()
    m.ALL = "Tout"
    assertEqual((B.BakeActions(none{ worldMarker = 0 }, PARTY)), "/cwm Tout")
end)

test("world markers: the gate drops only this action, with noWorldMarker; a bad number is badWorldMarker", function()
    local B, m = bake()
    m.worldMarkersEnabled = false
    local macro, reason, info = B.BakeActions(none{ worldMarker = 5 }, PARTY)
    assertNil(macro) assertEqual(reason, "noWorldMarker")
    assertEqual(info.actions[1].kind, "worldMarker") assertEqual(#info.baked, 0)
    assertEqual(select(2, B.BakeActions(none{ worldMarker = 0 }, PARTY)), "noWorldMarker", "Clear all too")
    -- a Line beside it still sends
    macro = B.BakeActions({ name = "x", text = "Stack", channel = "party", worldMarker = 5 }, PARTY)
    assertEqual(macro, "/p Stack")
    m.worldMarkersEnabled = true
    m.SLASH_WORLD_MARKER1 = nil
    assertEqual(select(2, B.BakeActions(none{ worldMarker = 5 }, PARTY)), "noWorldMarker", "no /wm on this client")
    m.SLASH_WORLD_MARKER1 = "/wm"
    assertEqual(select(2, B.BakeActions(none{ worldMarker = 9 }, PARTY)), "badWorldMarker")
end)

test("world markers: the order is line, emote, ping, marker, world marker, macro", function()
    local B = bake()
    local macro, reason, info = B.BakeActions({ name = "x", text = "Kick", channel = "party", emote = "POINT",
        ping = "attack", marker = 8, worldMarker = 5, macro = "/cast Kick" }, PARTY)
    assertNil(reason)
    assertEqual(macro, "/p Kick\n/point\n/ping [@target,exists] 1\n/tm [@target,exists] !8\n/wm 5\n/cast Kick")
    local kinds = {}
    for i, a in ipairs(info.baked) do kinds[i] = a.kind end
    -- red under: the world marker baked after the macro, or not at all
    assertEqual(table.concat(kinds, ","), "line,emote,ping,marker,worldMarker,macro")
end)

test("world markers: the world marker counts against the Line's share of the 255-byte macro", function()
    local B = bake()
    local others = #"/wm 5" + 1
    local fits = string.rep("a", B.MAX_MACRO - others - 3)       -- "/p " + text
    local macro, reason, info = B.BakeActions({ name = "x", text = fits, channel = "party", worldMarker = 5 }, PARTY)
    assertNil(reason) assertEqual(info.total, B.MAX_MACRO)
    assertEqual(info.actions[1].budget, B.MAX_MACRO - others)
    assertTrue(macro:find("\n/wm 5$") ~= nil)
    -- one byte more and the Line fails tooLong; the world marker still bakes
    macro, reason, info = B.BakeActions({ name = "x", text = fits .. "a", channel = "party", worldMarker = 5 }, PARTY)
    assertNil(reason) assertEqual(info.actions[1].reason, "tooLong")
    assertEqual(macro, "/wm 5")
    -- and a macro takes only what the line and the world marker leave
    local _, _, minfo = B.BakeActions({ name = "x", text = "", channel = "gameEmote", worldMarker = 0,
        macro = string.rep("b", B.MAX_MACRO - #"/cwm All") }, PARTY)
    assertEqual(minfo.actions[2].reason, "macroTooLong", "one newline over")
    assertEqual(minfo.actions[2].budget, B.MAX_MACRO - #"/cwm All" - 1)
end)

-- ── Library ──────────────────────────────────────────────────────────────────────────────────

test("world markers: Library checks the number, counts it as an action, creates, copies and seeds it", function()
    local NS = T.enableAddon()
    local Lib = NS.Library
    -- red under: no Lib.ValidWorldMarker
    assertTrue(Lib.ValidWorldMarker(nil)) assertTrue(Lib.ValidWorldMarker(false))
    for n = 0, 8 do assertTrue(Lib.ValidWorldMarker(n), n) end
    assertFalse(Lib.ValidWorldMarker(9)) assertFalse(Lib.ValidWorldMarker(1.5)) assertFalse(Lib.ValidWorldMarker("5"))
    local has, n = Lib.HasAction(none{ worldMarker = 0 })
    assertTrue(has) assertEqual(n, 1)
    assertEqual(select(2, Lib.ValidCallout(none{ worldMarker = 12 })), "badWorldMarker")
    assertTrue(Lib.TEMPLATES.callout.worldMarker == false, "the member template holds the key")
    local id = Lib.CreateCallout(none{ worldMarker = 5 })
    assertTrue(id ~= nil, "a world-marker-only callout is a callout")
    assertEqual(NS.db.profile.callouts[id].worldMarker, 5)
    local gid = Lib.CreateGroup({ name = "Mine", callouts = { id } })
    local copy = Lib.CreateGroup({ name = "Again", callouts = { id } })
    local cid = NS.db.profile.groups[copy].callouts[1]
    assertTrue(cid ~= id and NS.db.profile.groups[gid].callouts[1] == id, "a held callout is copied")
    assertEqual(NS.db.profile.callouts[cid].worldMarker, 5, "the copy keeps it")
    -- the seeding copy (seedCallout): a seeded World markers callout carries its number
    assertEqual(NS.db.profile.callouts[T.seeded(NS, "bi.wmarks.star")].worldMarker, 5)
    assertEqual(NS.db.profile.callouts[T.seeded(NS, "bi.wmarks.clear")].worldMarker, 0)
end)

test("world markers: /qc set callout.worldMarker stores it, -1 clears it, and the last action is kept", function()
    local NS = T.enableAddon()
    local S, Lib = NS.SchemaRuntime, NS.Library
    local id = Lib.CreateCallout({ name = "x", text = "Go", channel = "party" })
    assertTrue((S.Set("callout.worldMarker", 3, id)))
    assertEqual(NS.db.profile.callouts[id].worldMarker, 3)
    local ok, _, why = S.Set("callout.worldMarker", 9, id)
    assertFalse(ok)
    assertEqual(why, NS.L["A world marker is a number from 1 to 8 (as /wm numbers them), 0 to clear them all, or -1 for none."])
    assertTrue((S.Set("callout.worldMarker", -1, id)))
    assertTrue(not NS.db.profile.callouts[id].worldMarker, "-1 is none")
    local only = Lib.CreateCallout(none{ worldMarker = 0 })
    ok = S.Set("callout.worldMarker", -1, only)
    assertFalse(ok, "taking the last action off is refused")
end)

test("world markers: the popup draws World marker with none, Clear all and 1 to 8 as icons; Save stores the pick", function()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    m.SettingsPanel:Show()
    local Pop = NS.addon.Settings.CalloutPopup
    local row = NS.SchemaRuntime.FindRow("callout.worldMarker")
    -- red under: no callout.worldMarker row
    assertTrue(row ~= nil)
    local values = {}
    for i, v in ipairs(row.values) do values[i] = tostring(v.value) end
    assertEqual(table.concat(values, ","), "-1,0,1,2,3,4,5,6,7,8")
    assertEqual(row.values[2].text, NS.L["Clear all"])
    assertEqual(row.values[3].text, "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_6:0|t", "/wm 1 is the blue square")
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local cid = NS.Library.CreateCalloutIn(gid, { name = "Stack", text = "Stack", channel = "party" })
    local w = P.during(function() Pop.Open(gid, cid) end)
    local dd = P.find(w, "Dropdown", NS.L["World marker"])
    assertTrue(dd ~= nil, "a World marker dropdown")
    dd:__fire("OnValueChanged", 5)
    assertEqual(Pop.Draft().worldMarker, 5)
    assertTrue(Pop.Save())
    assertEqual(NS.db.profile.callouts[cid].worldMarker, 5)
    w = P.during(function() Pop.Open(gid, cid) end)
    P.find(w, "Dropdown", NS.L["World marker"]):__fire("OnValueChanged", -1)
    assertNil(Pop.Draft().worldMarker, "None")
    assertTrue(Pop.Save())
    assertTrue(not NS.db.profile.callouts[cid].worldMarker)
end)

-- ── what the player reads ────────────────────────────────────────────────────────────────────

test("world markers: the tooltip, What it sends, the preview echo, /qc check and the Groups row name it", function()
    local NS = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local Lib, L = NS.Library, NS.L
    local cid = Lib.CreateCallout(none{ name = "Star", worldMarker = 5 })
    local gid = Lib.CreateGroup({ name = "Mine", callouts = { cid } })
    Lib.AddGroupToSurface("pad", "p1", gid, 1)
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertEqual(button:GetAttribute("macrotext"), "/wm 5")
    local tip = table.concat(NS.PadRender.TooltipLines(button.qcSlot), "\n")
    assertTrue(tip:find("/wm 5", 1, true) ~= nil, tip)
    local sends = table.concat(NS.addon.Settings.Callouts.PreviewLines(Lib.Callout(cid)), "\n")
    assertTrue(sends:find(L["World marker: %s"]:format("Yellow star"), 1, true) ~= nil, sends)
    assertTrue(sends:find(L["Click the ground to place the world marker when pressed."], 1, true) ~= nil, sends)
    local slot = NS.Surfaces.Slot(cid, Lib.Callout(cid), NS.Situation.Current())
    local echo = table.concat(NS.Preview.SlotEcho(slot, Lib.Callout(cid), NS.Situation.Current()), "|")
    assertEqual(echo, "would place the Yellow star world marker {rt1} where you click")
    local check = table.concat(NS.SlashVerbs.CheckLines(cid), "\n")
    assertTrue(check:find(cid .. " -> /wm 5", 1, true) ~= nil, check)
    local G = NS.addon.Settings.Groups
    assertEqual(G.CalloutSummary(none{ worldMarker = 5 }), "+ World marker {rt1}")
    assertEqual(G.CalloutSummary(none{ worldMarker = 0 }), "+ Clear world markers")
    -- the words a tooltip and What it sends use when this client has no world markers
    assertEqual(NS.PadRender.REASON_TEXT.noWorldMarker, L["World markers are not on this client."])
    assertEqual(NS.PadRender.SKIPPED_TEXT.worldMarker, L["No world marker: %s"])
end)

-- The 2026-12-16 re-look (docs/test-sim/2026-12-16, TS-2): the shipped set's own buttons, drawn by Preview as on
-- a fresh profile and clicked, on both branches of the client's answer (WM-F1 has not said which WoW Forever
-- takes). It pins behavior that already met the rule, so its falsifiability is shown by planted breaks
-- (04_PLAN.md).
test("world markers: [TS-2] a fresh profile's previewed World markers buttons echo their marker or Clear all, and the not-on-this-client line where the client has none", function()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local L = NS.L
    local star, clear = T.seeded(NS, "bi.wmarks.star"), T.seeded(NS, "bi.wmarks.clear")
    assertTrue(NS.Preview.SetPreviewAs("world"), "Preview as Solo (World markers has an empty When)")
    local function click(cid)
        local b = NS.Pad.ButtonsFor("p1", cid)[1]
        assertTrue(b ~= nil, tostring(cid) .. ": drawn by the preview")
        assertNil(b:GetAttribute("macrotext"), tostring(cid) .. ": disarmed")
        m.prints = {}
        m.__click(b)
        return table.concat(m.prints, "|")
    end
    local before = #m.sentMacros
    local starIcon = NS.Preview.FillEcho("{rt1}")
    -- red under: the world-marker branch of actionEcho dropped (the star reads as a raid marker's "would
    -- mark your target {rt5}", and Clear all, value 0, as "would clear the mark on your target")
    assertEqual(click(star), NS.PREFIX .. " " .. L["would place the %s world marker %s where you click"]:format(
        "Yellow star", starIcon))
    assertEqual(click(clear), NS.PREFIX .. " " .. L["would clear every world marker"])
    -- No world markers on this client: each button bakes nothing and says why.
    m.worldMarkersEnabled = false
    NS.Surfaces.ApplyAll("test")
    -- red under: noWorldMarker dropped from PadRender.REASON_TEXT (the generic "Not available here.")
    local notHere = NS.PREFIX .. " " .. L["(nothing sent: %s)"]:format(L["World markers are not on this client."])
    assertEqual(click(star), notHere)
    assertEqual(click(clear), notHere)
    assertEqual(#m.sentMacros, before, "nothing sent")
    assertEqual(#m.blocked, 0)
end)

test("world markers: in a raid without leader or assist a press says so; in a party it says nothing", function()
    local NS, m = T.enableAddon()
    local L = NS.L
    local meta = { calloutId = "c7", surfaceId = "p1", name = "Star", chatTypes = {},
        actions = { { kind = "worldMarker", line = "/wm 5", value = 5 } } }
    local b = NS.SendEngine.NewButton(m.UIParent)
    NS.SendEngine.Arm(b, "/wm 5", meta)
    local want = L["%s: you need leader or assist to place world markers in a raid."]:format("Star")
    local function said()
        local n = 0
        for _, p in ipairs(m.prints) do if p:find(want, 1, true) then n = n + 1 end end
        return n
    end
    m.prints = {}
    m.__click(b)
    assertEqual(#m.prints, 0, "solo or a party: no target needed, nothing to say")
    m.__context.inGroup, m.__context.inRaid = true, true
    m.prints = {}
    m.__click(b)
    -- red under: no world-marker press note
    assertEqual(said(), 1)
    m.isAssist = true
    m.prints = {}
    m.__click(b)
    assertEqual(#m.prints, 0, "an assistant may place them")
end)

-- ── the World markers set ────────────────────────────────────────────────────────────────────

test("world markers: the set is the Raid marks' order with /wm's numbers, then Clear all, a library set", function()
    local NS = T.newAddon()
    local BI = NS.BuiltIns
    local g = BI.groups["bi.wmarks"]
    -- red under: no defaults/BuiltIns_WorldMarks.lua (or no TOC line for it)
    assertTrue(g ~= nil, "the set")
    assertEqual(g.name, "World markers")
    assertEqual(g.glyph, "ph:map-pin-area")
    assertNil(next(g.when), "an empty When")
    assertTrue(g.placed == false and not BI.Placed("bi.wmarks"), "a library set")
    local want = {
        { "star", 5, "Yellow star", 1 }, { "circle", 6, "Orange circle", 2 }, { "diamond", 3, "Purple diamond", 3 },
        { "triangle", 2, "Green triangle", 4 }, { "moon", 7, "Silver moon", 5 }, { "square", 1, "Blue square", 6 },
        { "cross", 4, "Red cross", 7 }, { "skull", 8, "White skull", 8 }, { "clear", 0, "Clear all" },
    }
    assertEqual(#g.callouts, #want)
    local snap = BI.SNAPSHOTS["bi.wmarks"]
    assertEqual(snap.group, "party", "the bake audit's snapshot: a party")
    for i, w in ipairs(want) do
        local cid = g.callouts[i]
        local c = BI.callouts[cid]
        assertEqual(cid, "bi.wmarks." .. w[1])
        assertEqual(c.worldMarker, w[2], cid)
        assertEqual(c.name, w[3], cid)
        assertEqual(c.channel, "gameEmote", cid) assertEqual(c.text, "", cid)
        assertNil(c.emote) assertNil(c.ping) assertNil(c.marker)
        assertTrue(NS.Library.ValidCallout(c), cid)
        if w[4] then
            assertEqual(c.icon, "Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. w[4], cid .. " the marker's own art")
            assertNil(c.iconColor) assertNil(c.glyph)
        end
        local macro = NS.Bake.BakeActions(c, snap)
        assertEqual(macro, w[2] == 0 and "/cwm All" or ("/wm " .. w[2]), cid)
    end
    assertEqual(BI.callouts["bi.wmarks.clear"].glyph, "ph:broom")
    assertEqual(BI.callouts["bi.wmarks.clear"].iconColor, BI.COLOR.white)
end)

test("world markers: a fresh profile's pad holds World markers between Raid marks and Pings", function()
    local NS = T.enableAddon()
    local p = NS.db.profile
    local list = p.pads[p.padOrder[1]].groups
    local function at(origin)
        local id = T.seeded(NS, origin)
        for i, gid in ipairs(list) do if gid == id then return i end end
    end
    assertEqual(at("bi.wmarks"), at("bi.marks") + 1)
    assertEqual(at("bi.pings"), at("bi.wmarks") + 1)
    assertEqual(#p.groups[T.seeded(NS, "bi.wmarks")].callouts, 9)
end)

test("world markers: schema step 24 gives a stored profile the set in its library only, once", function()
    local NS = T.enableAddon()
    local db, Lib = NS.addon.db, NS.Library
    local p = db.profile
    -- as a profile stored before R8-QC1: prepared, never given the set
    Lib.DeleteGroup(T.seeded(NS, "bi.wmarks"))
    p.seededSets["bi.wmarks"] = nil
    local pad, dial = table.concat(p.pads.p1.groups, ","), table.concat(p.dials[p.dialOrder[1]].groups, ",")
    db.global.schemaVersion = 23
    NS.addon:RunMigrations()
    -- red under: no step 24 in core/Database.lua
    assertEqual(db.global.schemaVersion, NS.SCHEMA_VERSION, "every step after 23 ran")
    local gid = T.seeded(NS, "bi.wmarks")
    assertTrue(gid ~= nil, "seeded into the library")
    assertEqual(#p.groups[gid].callouts, 9)
    assertEqual(table.concat(p.pads.p1.groups, ","), pad, "no stored pad gains it")
    assertEqual(table.concat(p.dials[p.dialOrder[1]].groups, ","), dial, "no stored dial gains it")
    -- deleted after, it stays deleted
    Lib.DeleteGroup(gid)
    db.global.schemaVersion = 23
    NS.addon:RunMigrations()
    assertNil(T.seeded(NS, "bi.wmarks"), "a deleted set stays deleted")
end)
