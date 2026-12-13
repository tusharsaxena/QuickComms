-- tests/test_macro.lua — the Macro action (QC-8, QuickComms#8; owner ruling 2026-12-13: a fifth
-- "Macro" action, raw multi-line text baked last into the secure macro within what the other actions
-- leave of its 255 bytes, /cast allowed, no {token} expansion; imported or shared callouts have their
-- macro text stripped): Bake's clean, bake and budget, Library's check, create, copy and import
-- policy, the member row, the popup's box, the previews, the tooltip, /qc check and the pad's arm.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local PARTY = { group = "party", instanceGroup = false, lockdown = {} }

local function bake()
    local NS, env, m = T.newAddon()
    env.MAXEMOTEINDEX = 80
    env.EMOTE73_TOKEN, env.EMOTE73_CMD1 = "POINT", "/point"
    NS.Emotes.Reset()
    return NS.Bake, m
end

-- A callout with no Line (channel None) and only the fields given.
local function none(over)
    local c = { name = "x", text = "", channel = "gameEmote" }
    for k, v in pairs(over or {}) do c[k] = v end
    return c
end

local PING, MARK = "/ping [@target,exists] 1", "/tm [@target,exists] !8"

-- ── Bake ────────────────────────────────────────────────────────────────────────────────────

test("macro: CleanMacro keeps the lines as typed, a leading / too, and drops blank lines and stray spaces", function()
    local B = bake()
    assertEqual(B.CleanMacro("/cast Kick\r\n\r\n  /say {target} a|b  \r/use 13\t\n"),
        "/cast Kick\n/say {target} a|b\n/use 13")
    -- red under: CleanText's flattening (one line) or its startsWithSlash refusal
    assertEqual(B.CleanMacro("/run x()"), "/run x()")
    assertEqual(B.CleanMacro("a\1b"), "a b", "a control character inside a line is a space")
    assertNil(B.CleanMacro(""))
    assertNil(B.CleanMacro(" \n\t\r\n "))
    assertNil(B.CleanMacro(false))
    assertTrue(B.HasMacro({ macro = "/cast Kick" }))
    assertFalse(B.HasMacro({ macro = "\n \n" }))
    assertFalse(B.HasMacro({}))
end)

test("macro: ValidMacro takes none and text whose lines fit 255 bytes on their own", function()
    local B = bake()
    assertTrue(B.ValidMacro(nil)) assertTrue(B.ValidMacro(false)) assertTrue(B.ValidMacro(""))
    assertTrue(B.ValidMacro(string.rep("a", 255)))
    -- the bytes are counted after the clean: blank lines and trailing spaces are free
    assertTrue(B.ValidMacro(string.rep("a", 255) .. "\n\n   "))
    local ok, why = B.ValidMacro(string.rep("a", 256))
    assertFalse(ok) assertEqual(why, "macroTooLong")
    ok, why = B.ValidMacro(42)
    assertFalse(ok) assertEqual(why, "badMacro")
end)

test("macro: a macro-only callout bakes its lines raw: no token filled in, no pipe escaped, no chat type", function()
    local B = bake()
    local macro, reason, info = B.BakeActions(none{ macro = "/cast [@focus] Kick\n/say {target} a|b" }, PARTY)
    assertNil(reason)
    -- red under: the macro run through Tokens.Expand or Sanitize
    assertEqual(macro, "/cast [@focus] Kick\n/say {target} a|b")
    assertEqual(#info.baked, 1)
    local a = info.baked[1]
    assertEqual(a.kind, "macro") assertNil(a.chatType) assertNil(a.lock)
    assertEqual(a.length, #macro) assertEqual(a.budget, 255)
    assertEqual(info.total, #macro)
end)

test("macro: the Macro bakes last, after line, emote, ping and marker", function()
    local B = bake()
    local macro, reason, info = B.BakeActions({ name = "x", text = "Kick", channel = "party", emote = "POINT",
        ping = "attack", marker = 8, macro = "/cast Kick" }, PARTY)
    assertNil(reason)
    assertEqual(macro, "/p Kick\n/point\n" .. PING .. "\n" .. MARK .. "\n/cast Kick")
    local kinds = {}
    for i, a in ipairs(info.baked) do kinds[i] = a.kind end
    assertEqual(table.concat(kinds, ","), "line,emote,ping,marker,macro")
    assertEqual(info.total, #macro)
end)

test("macro: the Macro gets what the other actions leave of 255; over it, only the Macro drops", function()
    local B = bake()
    local others = #"/p Kick" + #PING + #MARK + 3   -- each other line and the newline after it
    local budget = B.MAX_MACRO - others
    local fits = "/cast " .. string.rep("a", budget - 6)
    local c = { name = "x", text = "Kick", channel = "party", ping = "attack", marker = 8, macro = fits }
    local macro, reason, info = B.BakeActions(c, PARTY)
    assertNil(reason)
    assertEqual(info.total, B.MAX_MACRO)
    assertEqual(info.actions[4].kind, "macro") assertEqual(info.actions[4].budget, budget)
    assertTrue(macro:sub(-#fits) == fits)
    c.macro = fits .. "a"
    macro, reason, info = B.BakeActions(c, PARTY)
    -- red under: no holdMacro (the macro would run past 255)
    assertNil(reason, "the others still bake")
    assertEqual(info.actions[4].reason, "macroTooLong")
    assertNil(info.actions[4].line)
    assertEqual(macro, "/p Kick\n" .. PING .. "\n" .. MARK)
    -- red under: holdLine counting the Macro against the Line (the Line would drop instead)
    assertEqual(info.actions[1].budget, math.min(B.MAX_BYTES, B.MAX_MACRO - #PING - #MARK - 2))
    assertTrue(info.actions[1].line ~= nil, "the Line keeps its own budget")
end)

test("macro: a macro alone over 255 bytes bakes nothing and says why", function()
    local B = bake()
    local macro, reason, info = B.BakeActions(none{ macro = string.rep("a", 256) }, PARTY)
    assertNil(macro) assertEqual(reason, "macroTooLong")
    assertEqual(info.actions[1].budget, 255)
end)

-- ── Library and the member row ──────────────────────────────────────────────────────────────

test("macro: a created callout keeps its macro cleaned, a macro-only callout passes the action rule", function()
    local NS = T.enableAddon()
    local Lib = NS.Library
    local id = Lib.CreateCallout({ name = "Kick", text = "", channel = "gameEmote", macro = "/cast Kick\n\n " })
    assertTrue(id ~= nil, "a macro is an action")
    assertEqual(NS.db.profile.callouts[id].macro, "/cast Kick")
    local has, n = Lib.HasAction({ text = "", channel = "gameEmote", macro = "/cast Kick" })
    assertTrue(has) assertEqual(n, 1)
    assertFalse((Lib.HasAction({ text = "", channel = "gameEmote", macro = " \n " })), "a blank box is no macro")
    local _, why = Lib.CreateCallout({ name = "Big", text = "x", channel = "party", macro = string.rep("a", 300) })
    assertEqual(why, "macroTooLong")
    _, why = Lib.CreateCallout({ name = "Bad", text = "x", channel = "party", macro = 7 })
    assertEqual(why, "badMacro")
    assertTrue(Lib.TEMPLATES.callout.macro == false)
    -- a copy into another group keeps it
    local gid = Lib.CreateGroup({ name = "A", callouts = { id } })
    local other = Lib.CreateGroup({ name = "B" })
    local copy = Lib.AddToGroup(other, id)
    assertTrue(copy ~= nil and copy ~= id, "a copy")
    -- red under: copyCallout leaving the macro behind
    assertEqual(NS.db.profile.callouts[copy].macro, "/cast Kick")
    assertTrue(gid ~= nil)
end)

test("macro: ForImport strips the macro, so a shared or imported callout never brings one", function()
    local NS = T.enableAddon()
    local Lib = NS.Library
    local src = { name = "Kick", text = "Kick", channel = "party", macro = "/run Evil()", ping = "attack" }
    local f = Lib.ForImport(src)
    -- red under: no import policy (the macro rides along)
    assertNil(f.macro)
    assertEqual(f.ping, "attack") assertEqual(f.text, "Kick")
    assertEqual(src.macro, "/run Evil()", "the source is not changed")
    local id = Lib.CreateCallout(f)
    assertNil(NS.db.profile.callouts[id].macro)
    assertNil(Lib.ForImport(nil))
end)

test("macro: /qc set callout.macro stores the cleaned lines; clearing the last action is refused", function()
    local NS = T.enableAddon()
    local S = NS.SchemaRuntime
    local id = NS.Library.CreateCallout({ name = "Kick", text = "Kick", channel = "party" })
    assertTrue((S.Set("callout.macro", "  /cast Kick  ", id)))
    assertEqual(NS.db.profile.callouts[id].macro, "/cast Kick")
    assertFalse((S.Set("callout.macro", string.rep("a", 256), id)), "past 255 is refused")
    -- the Line goes; the macro is now the last action, so clearing it is refused
    assertTrue((S.Set("callout.channel", "gameEmote", id)))
    local ok = S.Set("callout.macro", "", id)
    assertFalse(ok, "the macro is the callout's last action")
    assertEqual(NS.db.profile.callouts[id].macro, "/cast Kick")
end)

-- ── what the player sees ────────────────────────────────────────────────────────────────────

local function open()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    m.SettingsPanel:Show()
    return NS, m, P, NS.addon.Settings.CalloutPopup
end

test("macro: the popup's Macro box sits after Ping and Raid marker; typing writes the draft, Save stores it", function()
    local NS, _, P, Pop = open()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local cid = NS.Library.CreateCalloutIn(gid, { name = "Kick", text = "Kick", channel = "party" })
    local w = P.during(function() Pop.Open(gid, cid) end)
    local box = P.find(w, "MultiLineEditBox", NS.L["Macro"])
    assertTrue(box ~= nil, "a Macro box")
    assertTrue(box.fullWidth, "across both columns")
    box:__fire("OnTextChanged", "/cast Kick\n/use 13\n")
    assertEqual(Pop.Draft().macro, "/cast Kick\n/use 13\n", "kept as typed until Save")
    assertTrue(Pop.Save())
    assertEqual(NS.db.profile.callouts[cid].macro, "/cast Kick\n/use 13")
    -- reopened, it shows the stored macro; emptied, Save takes it off
    w = P.during(function() Pop.Open(gid, cid) end)
    box = P.find(w, "MultiLineEditBox", NS.L["Macro"])
    assertEqual(box:GetText(), "/cast Kick\n/use 13")
    box:__fire("OnTextChanged", "  \n")
    assertNil(Pop.Draft().macro)
    assertTrue(Pop.Save())
    assertTrue(not NS.db.profile.callouts[cid].macro)
end)

test("macro: Add saves a macro-only callout; a macro past 255 bytes is refused by name", function()
    local NS, _, P, Pop = open()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local w = P.during(function() Pop.Open(gid) end)
    P.find(w, "EditBox", "Name"):__fire("OnEnterPressed", "Focus kick")
    w = P.during(function() P.find(w, "Dropdown", "Channel"):__fire("OnValueChanged", "gameEmote") end)
    local box = P.find(w, "MultiLineEditBox", NS.L["Macro"])
    box:__fire("OnTextChanged", string.rep("a", 256))
    local ok, field = Pop.Save()
    assertFalse(ok) assertEqual(field, "macro")
    box:__fire("OnTextChanged", "/cast [@focus] Kick")
    assertTrue(Pop.Save())
    local found
    for _, c in pairs(NS.db.profile.callouts) do
        if c.name == "Focus kick" then found = c end
    end
    assertTrue(found ~= nil)
    assertEqual(found.macro, "/cast [@focus] Kick")
end)

test("macro: What it sends lists the macro's lines, its bytes, and a macro the others crowd out", function()
    local NS = open()
    local C = NS.addon.Settings.Callouts
    local text = table.concat(C.PreviewLines(none{ macro = "/cast Kick\n/say a|b" }), "\n")
    assertTrue(text:find("Runs this macro:", 1, true) ~= nil, text)
    assertTrue(text:find("  /cast Kick", 1, true) ~= nil)
    -- red under: the lines drawn raw (a typed | would start an escape)
    assertTrue(text:find("  /say a||b", 1, true) ~= nil)
    text = table.concat(C.PreviewLines({ name = "x", text = string.rep("a", 200), channel = "party",
        macro = "/cast " .. string.rep("b", 60) }), "\n")
    assertTrue(text:find("No macro: Too long to send with its other actions.", 1, true) ~= nil, text)
    assertTrue(text:find("66 of 51 bytes", 1, true) ~= nil, text)
end)

test("macro: a pad button arms the macro and its tooltip lists the lines", function()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local Lib = NS.Library
    local cid = Lib.CreateCallout({ name = "Kick", text = "", channel = "gameEmote", macro = "/cast Kick\n/say a|b" })
    local gid = Lib.CreateGroup({ name = "Macros", callouts = { cid } })
    Lib.AddGroupToSurface("pad", "p1", gid, 1)
    local button = NS.Pad.ButtonsFor("p1", cid)[1]
    assertTrue(button ~= nil)
    assertEqual(button:GetAttribute("type"), "macro")
    assertEqual(button:GetAttribute("macrotext"), "/cast Kick\n/say a|b")
    local tip = table.concat(NS.PadRender.TooltipLines(button.qcSlot), "\n")
    assertTrue(tip:find("Macro:\n  /cast Kick\n  /say a||b", 1, true) ~= nil, tip)
    m.__click(button)
    assertEqual(m.sentMacros[#m.sentMacros].text, "/cast Kick\n/say a|b")
end)

test("macro: a previewed press prints that it would run the macro, one print per line", function()
    local NS = T.enableAddon()
    local Lib = NS.Library
    local cid = Lib.CreateCallout({ name = "Kick", text = "", channel = "gameEmote", macro = "/cast Kick\n/use 13" })
    local slot = NS.Surfaces.Slot(cid, Lib.Callout(cid), NS.Situation.Current())
    local echo = NS.Preview.SlotEcho(slot, Lib.Callout(cid), NS.Situation.Current())
    assertEqual(table.concat(echo, "|"), "would run your macro:|  /cast Kick|  /use 13")
end)

test("macro: /qc check lists the macro's lines and bytes", function()
    local NS = T.enableAddon()
    local id = NS.Library.CreateCallout({ name = "Kick", text = "Kick", channel = "party", macro = "/cast Kick\n/use 13" })
    local text = table.concat(NS.SlashVerbs.CheckLines(id), "\n")
    assertTrue(text:find("  macro: 2 lines, 18 of 255 bytes\n    /cast Kick\n    /use 13", 1, true) ~= nil, text)
    id = NS.Library.CreateCallout({ name = "Solo", text = "", channel = "gameEmote", macro = "/cast Kick" })
    text = table.concat(NS.SlashVerbs.CheckLines(id), "\n")
    assertTrue(text:find("    /cast Kick", 1, true) ~= nil, text)
end)

test("macro: a callout row's summary names the macro", function()
    local NS = T.enableAddon()
    local G = NS.addon.Settings.Groups
    assertEqual(G.CalloutSummary(none{ macro = "/cast Kick" }), "+ macro")
    assertEqual(G.CalloutSummary({ name = "x", text = "Kick", channel = "party", ping = "attack", macro = "/cast Kick" }),
        "Kick + ping Attack + macro")
end)
