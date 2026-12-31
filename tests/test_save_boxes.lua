-- tests/test_save_boxes.lua — the settings pages' text boxes are save boxes (options-ui-§36,
-- standalone-windows "Typed text is saved on Enter or Save, and the box shows whether it is";
-- Ka0sAddonsCommonTasks docs/2026-12-31-SAVE_BOXES): the two key-level boxes this addon makes itself
-- (settings/Groups_When.lua), the text rows whose member or profile the unsaved text belongs to, and
-- the callout editor's Name, which is none. Every case drives the real page through
-- tests/save_box_bench.lua, whose edit boxes behave as the client's.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

--- A page on screen: `B` the bench, `box()` the live box captioned `label`, `state(w)` its state.
local function open(title, label)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")
    local B = dofile("tests/save_box_bench.lua")(m)
    local P = dofile("tests/page_helpers.lua")(NS, m)
    P.show(title)
    local H, ace = NS.addon.Settings.Helpers, m.LibStub("AceGUI-3.0")
    local E = { NS = NS, m = m, P = P, B = B, H = H, Ed = NS.addon.Settings.Editors }
    function E.box()
        for i = #ace.__created, 1, -1 do
            local w = ace.__created[i]
            if w.type == "EditBox" and w.labelText == label and not w.__released
                and w.frame:IsShown() ~= false then return w end
        end
        error("no box captioned " .. label, 2)
    end
    E.state = H.SaveBoxState
    return E
end

local function said(E, needle) return table.concat(E.m.prints, "\n"):find(needle, 1, true) ~= nil end

-- ── the boxes this addon makes: Lowest and Highest key level ────────────────────────────────

-- A group's When tab with its Key level drawer open, on group one of two holding the same range.
local function onKeyLevel(label)
    local E = open("Groups", label)
    local NS = E.NS
    E.one = NS.Library.CreateGroup({ name = "One", when = { keyLevel = { min = 10, max = 15 } } })
    E.two = NS.Library.CreateGroup({ name = "Two", when = { keyLevel = { min = 10, max = 15 } } })
    E.P.flush()
    NS.State.whenOpen[E.one], NS.State.whenOpen[E.two] = { keyLevel = true }, { keyLevel = true }
    function E.show(gid)
        E.Ed.Select("group", gid)
        E.P.tab("groups", "When")
        E.P.flush()
    end
    function E.stored(gid) return (NS.db.profile.groups[gid].when or {}).keyLevel or {} end
    E.show(E.one)
    return E
end

local KEYS = {
    { label = "Lowest key level", field = "min", old = "10", new = "12", other = "Highest key level",
      bad = "20", why = "The lowest key level is above the highest." },
    { label = "Highest key level", field = "max", old = "15", new = "18", other = "Lowest key level",
      bad = "2", why = "The lowest key level is above the highest." },
}

for _, row in ipairs(KEYS) do
    test("save box: " .. row.label .. ": typing, leaving and a page redraw store nothing and keep the text", function()
        -- red under: a box whose redraw reads the group over unsaved text
        local E = onKeyLevel(row.label)
        local B, w = E.B, E.box()
        assertEqual(E.state(w), "saved"); assertEqual(w:GetText(), row.old); assertFalse(B.edge(w))
        B.type(w, row.new)
        assertEqual(E.state(w), "unsaved"); assertTrue(B.edge(w)); assertEqual(B.word(w), "Save")
        B.leave(w)
        assertEqual(E.state(w), "unsaved"); assertEqual(E.stored(E.one)[row.field], tonumber(row.old))
        E.H.RefreshScalars()                       -- a write elsewhere refreshes the page in place
        assertEqual(w:GetText(), row.new)
        E.Ed.RequestRefresh(); E.P.flush()         -- the page is drawn again: a new widget
        local again = E.box()
        assertTrue(again ~= w, "the redraw kept the widget, so the case proves nothing")
        assertEqual(again:GetText(), row.new); assertEqual(E.state(again), "unsaved")
        assertEqual(E.stored(E.one)[row.field], tonumber(row.old))
    end)

    test("save box: " .. row.label .. ": Enter stores the level, and so does the Save button", function()
        local E = onKeyLevel(row.label)
        local B, w = E.B, E.box()
        B.type(w, " " .. row.new .. " ")
        B.press(w, "Enter")
        assertEqual(E.stored(E.one)[row.field], tonumber(row.new))
        assertEqual(w:GetText(), row.new); assertEqual(E.state(w), "justSaved")
        assertEqual(B.word(w), "Saved"); assertTrue(B.edge(w))
        E.P.flush()                                -- the write's own redraw: a new widget
        local again = E.box()
        assertTrue(again ~= w, "the redraw kept the widget, so the case proves nothing")
        w = again
        -- red under: LibKa0s v1.151.0, whose green did not outlive the box that was saved
        assertEqual(w:GetText(), row.new); assertEqual(E.state(w), "justSaved"); assertTrue(B.edge(w))
        B.wait()
        assertEqual(E.state(w), "saved"); assertFalse(B.edge(w))
        B.type(w, row.old)
        B.click(w)
        assertEqual(E.stored(E.one)[row.field], tonumber(row.old))
        assertEqual(E.state(w), "justSaved")
    end)

    test("save box: " .. row.label .. ": Escape puts the stored level back and lets go of the keys", function()
        local E = onKeyLevel(row.label)
        local w = E.box()
        E.B.type(w, row.new)
        E.B.press(w, "Escape")
        assertEqual(w:GetText(), row.old); assertEqual(E.state(w), "saved")
        assertFalse(w.editbox:HasFocus()); assertEqual(E.stored(E.one)[row.field], tonumber(row.old))
    end)

    test("save box: " .. row.label .. ": a refused level is said in chat and stays in the box, not saved", function()
        -- red under: the stored level put back over the text, or a refusal the box takes for a save
        local E = onKeyLevel(row.label)
        for text, why in pairs({ [row.bad] = row.why, ten = "A key level is a whole number." }) do
            local w = E.box()
            E.m.prints = {}
            E.B.type(w, text)
            E.B.press(w, "Enter")
            assertTrue(said(E, why), why)
            assertEqual(w:GetText(), text); assertEqual(E.state(w), "unsaved")
            assertEqual(E.stored(E.one)[row.field], tonumber(row.old))
        end
    end)

    test("save box: " .. row.label .. ": emptied and saved, that end has no limit", function()
        local E = onKeyLevel(row.label)
        local w = E.box()
        E.B.type(w, "")
        assertEqual(E.state(w), "unsaved")
        E.B.click(w)
        E.B.wait()
        assertNil(E.stored(E.one)[row.field]); assertEqual(E.state(w), "empty")
    end)

    test("save box: " .. row.label .. ": unsaved text stays with its group and its end of the range", function()
        -- red under: no draftKey, or one that does not name the group or the end
        local E = onKeyLevel(row.label)
        E.B.type(E.box(), row.new)
        E.show(E.two)
        assertEqual(E.box():GetText(), row.old); assertEqual(E.state(E.box()), "saved")
        E.show(E.one)
        assertEqual(E.box():GetText(), row.new); assertEqual(E.state(E.box()), "unsaved")
        local w = E.P.redraw("groups")
        assertEqual(E.state(E.P.find(w, "EditBox", row.other)), "saved", "the other end is untouched")
    end)

    test("save box: " .. row.label .. ": a level written elsewhere shows, or waits under unsaved text", function()
        local E = onKeyLevel(row.label)
        local function write(text)
            assertTrue(E.NS.addon.Settings.GroupsWhen.SetKeyField(E.one, row.field, text))
            E.P.flush()
        end
        write(row.new)
        assertEqual(E.box():GetText(), row.new); assertEqual(E.state(E.box()), "saved")
        E.B.type(E.box(), "13")
        write(row.old)
        assertEqual(E.box():GetText(), "13"); assertEqual(E.state(E.box()), "unsaved")
        E.B.press(E.box(), "Escape")
        assertEqual(E.box():GetText(), row.old)
    end)
end

test("save box: a group that inherits its When shows its parent's stored levels, never unsaved text", function()
    -- red under: the parent's draftKey on the read-only drawer
    local E = onKeyLevel("Lowest key level")
    local NS = E.NS
    assertTrue(NS.SchemaRuntime.Set("group.parent", E.one, E.two))
    E.P.flush()
    E.B.type(E.box(), "12")
    E.show(E.two)
    local w = E.box()
    assertTrue(w.disabled, "the parent's drawer is read-only here")
    assertEqual(w:GetText(), "10"); assertEqual(E.state(w), "saved")
    E.show(E.one)
    assertEqual(E.box():GetText(), "12"); assertEqual(E.state(E.box()), "unsaved")
end)

-- ── the text rows: whose text it is ─────────────────────────────────────────────────────────

-- Each row's page and tab, two values, and what its member stores. `two` makes the second member.
local ROWS = {
    { title = "Groups", page = "groups", kind = "group", tab = "General", label = "Name", old = "One", new = "Omega",
      make = function(NS, name) return NS.Library.CreateGroup({ name = name }) end,
      stored = function(NS, id) return NS.db.profile.groups[id].name end },
    { title = "Pad", page = "pads", kind = "pad", tab = "General", label = "Name", old = "One", new = "Omega",
      make = function(NS, name) return NS.Library.CreateSurface("pad", name) end,
      stored = function(NS, id) return NS.db.profile.pads[id].name end },
    { title = "Dial", page = "dials", kind = "dial", tab = "General", label = "Name", old = "One", new = "Omega",
      make = function(NS, name) return NS.Library.CreateSurface("dial", name) end,
      stored = function(NS, id) return NS.db.profile.dials[id].name end },
    { title = "Pad", page = "pads", kind = "pad", tab = "Layout", label = "X offset", old = "0", new = "40",
      make = function(NS, name) return NS.Library.CreateSurface("pad", name) end,
      stored = function(NS, id) return tostring(NS.addon.Settings.Pads.Point(id)[3]) end },
    { title = "Dial", page = "dials", kind = "dial", tab = "Layout and animation", label = "Y offset", old = "0", new = "40",
      make = function(NS, name) return NS.Library.CreateSurface("dial", name) end,
      stored = function(NS, id) return tostring(NS.addon.Settings.Dials.Point(id)[4]) end },
}

for _, row in ipairs(ROWS) do
    local name = row.title .. " " .. row.label
    local function onRow()
        local E = open(row.title, row.label)
        E.one, E.two = row.make(E.NS, "One"), row.make(E.NS, "Two")
        E.P.flush()
        function E.show(id)
            E.Ed.Select(row.kind, id)
            E.P.tab(row.page, row.tab)
            E.P.flush()
        end
        E.show(E.one)
        return E
    end

    test("save box: " .. name .. ": unsaved text survives a redraw, and stays with its " .. row.kind, function()
        -- red under: a row with no draftKey, whose place the library cannot tell from the seam
        local E = onRow()
        local w = E.box()
        assertEqual(E.state(w), "saved"); assertEqual(w:GetText(), row.old)
        E.B.type(w, row.new)
        E.B.leave(w)
        E.Ed.RequestRefresh(); E.P.flush()
        assertTrue(E.box() ~= w, "the redraw kept the widget, so the case proves nothing")
        assertEqual(E.box():GetText(), row.new); assertEqual(E.state(E.box()), "unsaved")
        assertEqual(row.stored(E.NS, E.one), row.old, "nothing stored")
        E.show(E.two)
        assertEqual(E.box():GetText(), row.stored(E.NS, E.two)); assertEqual(E.state(E.box()), "saved")
        E.show(E.one)
        assertEqual(E.box():GetText(), row.new); assertEqual(E.state(E.box()), "unsaved")
        E.B.click(E.box())
        E.P.flush()
        assertEqual(row.stored(E.NS, E.one), row.new)
        assertEqual(E.box():GetText(), row.new)
        assertEqual(E.state(E.box()), "justSaved")   -- green through the save's own redraw
    end)

    test("save box: " .. name .. ": a refused value stays in the box, not saved", function()
        local E = onRow()
        local bad = row.label == "Name" and "" or "left"
        E.B.type(E.box(), bad)
        E.B.press(E.box(), "Enter")
        E.P.flush()
        assertEqual(E.box():GetText(), bad); assertEqual(E.state(E.box()), "unsaved")
        assertEqual(row.stored(E.NS, E.one), row.old)
    end)
end

test("save box: Whisper text keeps unsaved text through a redraw, and a profile switch drops it", function()
    -- red under: no DropSaveDrafts in the profile handler
    local E = open("Auto-thank", "Whisper text")
    local NS = E.NS
    local old = NS.Setting("thank.text")
    E.B.type(E.box(), "Cheers {name}")
    local w = E.box()
    E.Ed.RequestRefresh(); E.P.flush()
    assertEqual(E.box():GetText(), "Cheers {name}"); assertEqual(E.state(E.box()), "unsaved")
    assertEqual(NS.Setting("thank.text"), old)
    NS.db:SetProfile("Other")
    E.P.flush()
    assertEqual(E.box():GetText(), old); assertEqual(E.state(E.box()), "saved")
    NS.db:SetProfile("Default")
    E.P.flush()
    assertEqual(E.box():GetText(), old, "and it does not come back with the old profile")
    assertTrue(w ~= nil)
end)

test("save box: a page's Defaults drops the unsaved text of a row it puts back, and keeps a Name's", function()
    -- red under: LibKa0s v1.151.0, which dropped the text of every row of the page
    local A = open("Auto-thank", "Whisper text")
    A.B.type(A.box(), "Cheers {name}")
    A.P.ctx("autothank").panel.defaultsOnClick(); A.P.flush()
    assertEqual(A.box():GetText(), A.NS.Setting("thank.text")); assertEqual(A.state(A.box()), "saved")
    local E = open("Pad", "Name")
    local id = E.NS.Library.CreateSurface("pad", "One")
    E.P.flush(); E.Ed.Select("pad", id); E.P.tab("pads", "General"); E.P.flush()
    E.B.type(E.box(), "Omega")
    E.P.ctx("pads").panel.defaultsOnClick(); E.P.flush()
    assertEqual(E.box():GetText(), "Omega"); assertEqual(E.state(E.box()), "unsaved")
    assertEqual(E.NS.db.profile.pads[id].name, "One")
end)

test("save box: a profile switch drops a group's unsaved key level", function()
    -- red under: no DropSaveDrafts; the other profile's group carries the same id and the same range
    local E = onKeyLevel("Lowest key level")
    local NS = E.NS
    E.B.type(E.box(), "12")
    NS.db:SetProfile("Other")
    NS.db:CopyProfile("Default")
    NS.State.whenOpen[E.one] = { keyLevel = true }
    E.show(E.one)
    assertEqual(E.box():GetText(), "10"); assertEqual(E.state(E.box()), "saved")
end)

-- ── not a save box: the callout editor ──────────────────────────────────────────────────────

test("save box: the callout editor's Name is a plain box, stored by the editor's own Save", function()
    -- red under: Name drawn by the library's row maker, which reads "Saved" on a draft nobody saved
    local E = open("Groups", "Name")
    local NS, P = E.NS, E.P
    E.m.SettingsPanel:Show()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local cid = NS.Library.CreateCalloutIn(gid, { name = "Kick", text = "Kick", channel = "party" })
    local Pop = NS.addon.Settings.CalloutPopup
    local w = P.during(function() assertTrue(Pop.Open(gid, cid)) end)
    local name = P.find(w, "EditBox", "Name")
    assertNil(E.state(name), "the editor's Name is a save box")
    for _, eb in ipairs(P.all(w, "EditBox")) do assertNil(E.state(eb)) end
    E.B.type(name, "Lust")
    E.B.press(name, "Enter")
    assertEqual(Pop.Draft().name, "Lust"); assertEqual(NS.Library.Callout(cid).name, "Kick")
    E.B.type(name, "Bloodlust")                    -- typed, no Enter: the editor's Save takes it
    P.find(w, "Button", "Save"):__fire("OnClick")
    assertEqual(NS.Library.Callout(cid).name, "Bloodlust")
end)

test("save box: every EditBox a settings file makes is a save box, but the callout editor's", function()
    -- red under: a new hand-made box that sets OnEnterPressed itself (anti-pattern #151)
    local made = {}
    local files = {}
    for line in io.lines(T.root .. "/QuickComms.toc") do
        local f = line:match("^(settings\\[%w_]+%.lua)")
        if f then files[#files + 1] = (f:gsub("\\", "/")) end
    end
    assertTrue(#files > 5, "the TOC's settings files were not read")
    for _, f in ipairs(files) do
        local fh = assert(io.open(T.root .. "/" .. f, "rb"))
        local src = fh:read("*a"); fh:close()
        local n = select(2, src:gsub('Create%("EditBox"%)', ""))
        if n > 0 then made[#made + 1] = f .. ":" .. n .. ":" .. select(2, src:gsub("%.SaveBox%(eb, opts%)", "")) end
    end
    table.sort(made)
    -- the callout editor's one is exempt; the When tab's is handed over when made and on each refresh
    assertEqual(table.concat(made, ","), "settings/CalloutPopup.lua:1:0,settings/Groups_When.lua:1:2")
end)

-- ── the position resets ─────────────────────────────────────────────────────────────────────

local PLACES = {
    { title = "Pad", kind = "pad", page = "pads", tab = "Layout", reset = "Reset this pad's position" },
    { title = "Dial", kind = "dial", page = "dials", tab = "Layout and animation", reset = "Reset this dial's position" },
}

for _, row in ipairs(PLACES) do
    -- Two members of the kind, the first on screen at X 40 with `left` refused in the box, the second with
    -- 77 typed and not saved.
    local function onOffsets()
        local E = open(row.title, "X offset")
        local one, two = E.NS.Library.CreateSurface(row.kind, "One"), E.NS.Library.CreateSurface(row.kind, "Two")
        E.P.flush()
        function E.show(id)
            E.Ed.Select(row.kind, id)
            E.widgets = E.P.tab(row.page, row.tab)
            E.P.flush()
        end
        function E.x(id) return (E.NS.db.profile[row.page][id].point or {})[3] end
        E.show(two); E.B.type(E.box(), "77")
        E.show(one); E.B.type(E.box(), "40"); E.B.press(E.box(), "Enter"); E.P.flush()
        assertEqual(E.x(one), 40)
        E.B.type(E.box(), "left"); E.B.press(E.box(), "Enter")
        assertEqual(E.state(E.box()), "unsaved")
        return E, one, two
    end

    test("save box: " .. row.reset .. " drops that " .. row.kind .. "'s unsaved offsets and no other's", function()
        -- red under: a Reset that moves it and leaves the refused text orange over the new place
        local E, one, two = onOffsets()
        E.P.find(E.widgets, "Button", row.reset):__fire("OnClick"); E.P.flush()
        assertNil(E.x(one))
        assertEqual(E.box():GetText(), "0"); assertEqual(E.state(E.box()), "saved")
        E.show(two); assertEqual(E.box():GetText(), "77"); assertEqual(E.state(E.box()), "unsaved")
        E.show(one); assertEqual(E.box():GetText(), "0")
    end)

    test("save box: General's Reset position drops every " .. row.kind .. "'s unsaved offsets", function()
        -- red under: the reset of every place leaving typed offsets behind in the boxes
        local E, one, two = onOffsets()
        E.P.find(E.P.show("General"), "Button", "Reset position"):__fire("OnClick"); E.P.flush()
        E.P.show(row.title)
        for _, id in ipairs({ one, two }) do
            E.show(id)
            assertEqual(E.box():GetText(), "0"); assertEqual(E.state(E.box()), "saved")
        end
    end)
end
