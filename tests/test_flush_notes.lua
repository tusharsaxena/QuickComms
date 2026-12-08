-- tests/test_flush_notes.lua — no note on an editor page sits flush on the control under it
-- (LibKa0s#127, the kit's Kit.flushNotes, kit revision 72; options-ui-§1's ROW_VSPACER rhythm).
--
-- A schema row gets ROW_VSPACER after its line from the library's flow; a note this addon draws with
-- O.TextRow got nothing, so where the next child was a control the page drew itself (a button pair, a
-- RenderGrid line, the reorder list, the Preview table, a When drawer) the text sat on it. Since
-- LibKa0s v1.129.0 (OptionsWidgets minor 47) `TextRow(ctx, text, { gapBelow = true })` gives the gap.
-- Each case draws one page tab headlessly through tests/page_helpers.lua and walks its scroll with
-- the kit's check, handed this load's own library spacer record (each T.enableAddon builds its own
-- mock and library, so the kit's default, read from the LibStub Kit.expose was given, is another copy).

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local isSpacerOf = setmetatable({}, { __mode = "k" })   -- P -> this load's lib.__isSpacer

local function boot(page)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    P.show(page)
    isSpacerOf[P] = NS.addon.Settings.Helpers.__isSpacer   -- the instance's O.__isSpacer
    return NS, m, P
end

--- The page's flush notes, as one readable line per note (empty when clean).
local function flush(P, pageKey)
    local scroll = P.ctx(pageKey).scroll
    assertEqual(type(isSpacerOf[P]), "function", "this load's Options library records its spacers")
    assertTrue(scroll ~= nil and scroll.children ~= nil, pageKey .. " drew into a scroll")
    local out = {}
    for _, f in ipairs(T.flushNotes(scroll, nil, isSpacerOf[P])) do
        out[#out + 1] = ("#%d %q on %s"):format(f.index, tostring(f.text), tostring(f.next))
    end
    return out
end

local function clean(P, pageKey, what)
    local found = flush(P, pageKey)
    assertEqual(#found, 0, what .. " has a flush note:\n  " .. table.concat(found, "\n  "))
end

test("flush notes: the Dial page's General tab (the key line over Delete dial)", function()
    local NS, _, P = boot("Dial")
    NS.addon.Settings.Editors.Select("dial", "d2")
    P.tab("dials", "General")
    -- red under: TextRow without gapBelow above the InlineButtonPair (settings/Dials.lua renderGeneral)
    clean(P, "dials", "Dial > General")
end)

test("flush notes: the Dial page's Groups tab (Drag to reorder over the list)", function()
    local NS, _, P = boot("Dial")
    NS.addon.Settings.Editors.Select("dial", "d2")
    assertTrue(#NS.db.profile.dials.d2.groups > 0, "the dial lists groups, so the reorder list draws")
    P.tab("dials", "Groups")
    clean(P, "dials", "Dial > Groups")
end)

test("flush notes: the Pad page's General tab, with the pad closed (the closed line over Show this pad)", function()
    local NS, _, P = boot("Pad")
    local id = NS.State.editing.pad or "p1"
    NS.addon.Settings.Editors.Select("pad", id)
    NS.SlashVerbs.ClosePad(id)
    assertTrue(NS.SlashVerbs.PadClosed(id), "the pad is closed on this character")
    P.tab("pads", "General")
    clean(P, "pads", "Pad > General")
end)

test("flush notes: the Pad page's Groups tab (Drag to reorder over the list)", function()
    local NS, _, P = boot("Pad")
    local id = NS.State.editing.pad or "p1"
    NS.addon.Settings.Editors.Select("pad", id)
    assertTrue(#NS.db.profile.pads[id].groups > 0, "the pad lists groups, so the reorder list draws")
    P.tab("pads", "Groups")
    clean(P, "pads", "Pad > Groups")
end)

test("flush notes: the Groups page's General tab (the Restore line over its button)", function()
    local NS, _, P = boot("Groups")
    NS.addon.Settings.Editors.Select("group", T.seeded(NS, "bi.mplus"))
    P.tab("groups", "General")
    clean(P, "groups", "Groups > General")
end)

test("flush notes: the Groups page's Preview tab (the active line over the table)", function()
    local NS, _, P = boot("Groups")
    local cid = NS.Library.CreateCallout({ name = "Pull", text = "Pulling", channel = "party" })
    NS.addon.Settings.Editors.Select("group", NS.Library.CreateGroup({ name = "Mine", callouts = { cid } }))
    P.tab("groups", "preview")
    clean(P, "groups", "Groups > Preview")
end)

test("flush notes: the Groups page's When tab (the active line over Inherit; the hint over the drawers)", function()
    local NS, _, P = boot("Groups")
    NS.addon.Settings.Editors.Select("group", NS.Library.CreateGroup({ name = "Mine" }))
    P.tab("groups", "When")
    clean(P, "groups", "Groups > When")
end)
