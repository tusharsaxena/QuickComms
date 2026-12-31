-- tests/test_page_groups_kept.lua — settings/Groups.lua, split off tests/test_page_groups.lua at the
-- layout-§1 cap (QC-47): the Groups page's long lists, drawn a screen first and the rest in steps, and
-- the Reuse list kept between draws (QC-PL-3, FU-QC-REV). Driven headlessly through
-- tests/page_helpers.lua, as its parent suite is.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function open()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    P.show("Groups")
    return NS, m, P
end

local function pick(NS, gid) NS.addon.Settings.Editors.Select("group", gid) end

local function withCallouts(NS)
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local kick = NS.Library.CreateCalloutIn(gid, { name = "Kick", text = "Kick it", channel = "party" })
    local other = NS.Library.CreateGroup({ name = "Other" })
    local lust = NS.Library.CreateCalloutIn(other, { name = "Lust", text = "Lust now", channel = "raid" })
    return gid, kick, other, lust
end

-- ── QC-PL-3 (Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS): the long lists ──────────

-- A user group of `n` callouts, picked, on the page.
local function longGroup(NS, n)
    local gid = NS.Library.CreateGroup({ name = "Long" })
    for i = 1, n do NS.Library.CreateCalloutIn(gid, { name = "C" .. i, text = "Line " .. i, channel = "party" }) end
    pick(NS, gid)
    return gid
end

test("groups page: [QC-PL-3] Reuse's list is built once per group and kept until the library or the profile changes", function()
    local NS = open()
    local G = NS.addon.Settings.Groups
    local gid = longGroup(NS, 2)
    local a = G.ReusableCallouts(gid)
    -- red under: G.ReusableCallouts walking and sorting every callout on each call (no reuseCache)
    assertTrue(rawequal(a, G.ReusableCallouts(gid)), "the same list for the next draw")
    local list, order = G.ReuseList(gid)
    local list2 = G.ReuseList(gid)
    assertTrue(rawequal(list, list2) and #order == #a, "the dropdown's list kept with it")
    NS.Library.CreateCalloutIn(gid, { name = "New", text = "n", channel = "party" })
    assertFalse(rawequal(a, G.ReusableCallouts(gid)), "a library write forgets it")
    local b = G.ReusableCallouts(gid)
    NS.addon.db:SetProfile("Other")
    NS.addon.db:SetProfile("Default")
    assertFalse(rawequal(b, G.ReusableCallouts(gid)), "a profile switch forgets it")
end)

test("groups page: [QC-PL-3] What it sends draws a screen of rows, then the rest a frame at a time under the loading state", function()
    local NS, _, P = open()
    local Ed = NS.addon.Settings.Editors
    longGroup(NS, 40)
    P.stepFill()
    local lists = P.reorderSpy()
    P.tab("groups", "preview")
    local ctx = P.ctx("groups")
    local first = lists[#lists].rows
    -- red under: Ed.TableRows drawing every row in the tab's frame (no Ed.Fill)
    assertTrue(first > 0 and first < 40, "a screen first: " .. first)
    assertTrue(Ed.Filling(ctx))
    assertTrue(ctx.qcLoading ~= nil and ctx.qcLoading:IsShown(), "the loading state while the rest fill")
    local frames = 0
    while Ed.Filling(ctx) and frames < 20 do
        P.flush()
        frames = frames + 1
    end
    assertEqual(lists[#lists].rows, 40, "every row in the end")
    assertTrue(frames >= 2, "over frames of their own")
    assertFalse(ctx.qcLoading:IsShown(), "hidden once full")
end)

test("groups page: [QC-PL-3] the Callouts rows fill the same way, each joining the drag list as it is drawn; a redraw stops a fill", function()
    local NS, _, P = open()
    local Ed = NS.addon.Settings.Editors
    longGroup(NS, 40)
    P.stepFill()
    local lists = P.reorderSpy()
    P.tab("groups", "callouts")
    local ctx = P.ctx("groups")
    local list = lists[#lists]
    assertTrue(list.rows > 0 and list.rows < 40, "a screen of draggable rows first: " .. list.rows)
    P.flush()
    local grown = list.rows
    assertTrue(grown > Ed.FILL_FIRST - 3, "the next frame adds the next rows")
    P.tab("groups", "General")
    assertFalse(Ed.Filling(ctx), "the redraw stopped it")
    for _ = 1, 5 do P.flush() end
    assertEqual(list.rows, grown, "no row of the old list drawn after the redraw")
end)

test("groups page: [PL-R review] a kept Reuse list follows a skin switch", function()
    local NS, m = open()
    local Skin = m.LibStub("LibKa0s-Skin-1.0")
    Skin:SetIgnore("QuickComms", false, false)
    local _, kick, other = withCallouts(NS)
    local G = NS.addon.Settings.Groups
    local function label()
        for _, e in ipairs(G.ReusableCallouts(other)) do if e.id == kick then return e.label end end
    end
    assertEqual(label(), G.MutedGold() .. "Mine|r: Kick")
    local gold = G.MutedGold()
    Skin:SetChoice("QuickComms", "ka0s", "obsidian")
    assertTrue(G.MutedGold() ~= gold, "the skin moved the gold")
    -- red under: reuseCache keeping the labels baked in the old skin's gold (no skin key)
    assertEqual(label(), G.MutedGold() .. "Mine|r: Kick", "the kept list drawn in the new skin's gold")
    local list = G.ReuseList(other)
    local colored
    for _, v in pairs(list) do if tostring(v):find("Kick", 1, true) and tostring(v):find(G.MutedGold(), 1, true) then colored = true end end
    assertTrue(colored, "the dropdown's list in the new gold too")
end)

test("groups page: [PL-R review] a list that fits its first screen leaves no fill under way", function()
    local NS, _, P = open()
    local Ed = NS.addon.Settings.Editors
    longGroup(NS, 3)
    P.stepFill()
    P.tab("groups", "callouts")
    -- red under: Ed.Fill returning on a list drawn whole without clearing ctx.qcFill
    assertFalse(Ed.Filling(P.ctx("groups")), "nothing left to fill")
end)

test("groups page: [PL-R review] hiding the page stops a fill under way, and the next show draws it whole", function()
    local NS, m, P = open()
    local Ed = NS.addon.Settings.Editors
    longGroup(NS, 40)
    P.stepFill()
    local lists = P.reorderSpy()
    P.tab("groups", "callouts")
    local ctx = P.ctx("groups")
    local list = lists[#lists]
    assertTrue(Ed.Filling(ctx))
    local panel = m.__subcategories["Groups"]
    panel:Hide()
    panel:__fire("OnHide")
    -- red under: no cut on hide (the fill's timer drawing rows into the hidden page)
    assertFalse(Ed.Filling(ctx), "the hide stopped it")
    local drawn = list.rows
    for _ = 1, 5 do P.flush() end
    assertEqual(list.rows, drawn, "no row drawn into the hidden page")
    P.show("Groups")
    for _ = 1, 10 do P.flush() end
    assertEqual(lists[#lists].rows, 40, "the next show draws the list whole")
end)

test("groups page: [FU-QC-REV] a stand-down with the page on screen leaves its list's first build to finish", function()
    local NS, _, P = open()
    local Ed = NS.addon.Settings.Editors
    longGroup(NS, 40)
    P.stepFill()
    local lists = P.reorderSpy()
    P.tab("groups", "callouts")
    local ctx = P.ctx("groups")
    local list = lists[#lists]
    assertTrue(Ed.Filling(ctx) and list.rows < 40, "a screen first")
    NS.SchemaRuntime.Set("enabled", false)
    for _ = 1, 20 do P.flush() end
    -- red under: Ed.CancelLists canceling the on-screen list's build with nothing to take it up again
    assertEqual(list.rows, 40, "every row in the end")
    assertFalse(Ed.Filling(ctx), "nothing left under way")
    assertFalse(ctx.qcLoading:IsShown(), "the loading state gone")
end)

test("groups page: [FU-QC-REV] with no pooled list in the library, the Callouts rows are plain rows, a screen first", function()
    local NS, _, P = open()
    local Ed = NS.addon.Settings.Editors
    longGroup(NS, 40)
    P.flush()   -- the library writes' own repaint, before the tab is drawn
    P.stepFill()
    NS.HasReorderPool = function() return false end
    local ctx = P.ctx("groups")
    local function edits(w)
        local n = 0
        for _, x in ipairs(w) do if x.type == "Icon" and x.userdata and x.userdata.qcGlyph == "edit" then n = n + 1 end end
        return n
    end
    local first = edits(P.tab("groups", "callouts"))
    -- red under: plainRows drawing every row in the tab's frame, or none (Ed.Fill's arguments crossed)
    assertTrue(first > 0 and first < 40, "a screen of rows first: " .. first)
    assertTrue(Ed.Filling(ctx) and ctx.qcPool == nil, "the host's own fill, no pooled list")
    local rest = P.during(function() for _ = 1, 20 do P.flush() end end)
    assertEqual(first + edits(rest), 40, "every row in the end, each drawn once")
    assertFalse(Ed.Filling(ctx), "the fill done")
end)
