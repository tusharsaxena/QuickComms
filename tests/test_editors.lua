-- tests/test_editors.lua — settings/Editors.lua: what the editor pages share. The selection heals to a
-- member that exists and a profile switch clears it; a change that alters a page's shape asks for ONE
-- structural repaint on the next frame, and a scalar write or a situation change that leaves the
-- active groups alone repaints nothing (options-ui-§11); no page built, no timer; the delete
-- confirmation runs its act only when accepted; the jump opens a page.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

local function enabled()
    local NS, m = T.enableAddon()
    return NS, m, NS.addon.Settings.Editors
end

-- Count the structural refreshes of a probe page registered as built.
local function probe(NS, Ed)
    local H = NS.addon.Settings.Helpers
    local page, counts = { qcLive = {} }, { structural = 0 }
    Ed.built.probe = page
    local refresh = H.RefreshPanel
    H.RefreshPanel = function(ctx, structural)
        if ctx == page and structural then counts.structural = counts.structural + 1 end
    end
    return page, counts, function()
        H.RefreshPanel = refresh
        Ed.built.probe = nil
    end
end

test("editors: [review 2] Select keeps the selection, and nothing else; Heal keeps a member that exists", function()
    local NS, _, Ed = enabled()
    Ed.Select("group", "g9")
    assertEqual(NS.State.editing.group, "g9")
    assertNil(NS.State.editing.builtin, "no overlay selection")
    Ed.Select("callout", "c5")
    assertEqual(Ed.Heal("callout", { "c1", "c5" }), "c5")
    assertEqual(Ed.Heal("callout", { "c1" }), "c1")
    assertEqual(NS.State.editing.callout, "c1")
    assertNil(Ed.Heal("callout", {}))
    assertNil(NS.State.editing.callout)
end)

test("editors: every membership change asks for one structural repaint, on the next frame", function()
    local NS, m, Ed = enabled()
    local _, counts, done = probe(NS, Ed)
    NS.Library.Touch("callout", "c1")
    NS.Library.Touch("group", "g2")
    assertEqual(counts.structural, 0, "deferred: never under the widget whose callback is running")
    m.__fireTimers()
    -- red under: drop the `pending` check in Ed.RequestRefresh (two repaints)
    assertEqual(counts.structural, 1)
    done()
end)

test("editors: [phase 3] a scalar member write repaints nothing; a name does", function()
    local NS, m, Ed = enabled()
    local _, counts, done = probe(NS, Ed)
    assertTrue(NS.SchemaRuntime.Set("pad.layout.scale", 1.5, "p1"))
    m.__fireTimers()
    -- red under: drop the Ed.STRUCTURAL check from Editors' LIBRARY_CHANGED handler
    assertEqual(counts.structural, 0, "a slider write refreshes in place (options-ui-§11)")
    assertTrue(NS.SchemaRuntime.Set("pad.name", "Main", "p1"))
    m.__fireTimers()
    assertEqual(counts.structural, 1, "a name is a picker label")
    done()
end)

test("editors: [phase 3] a situation change repaints only when the set of active groups changes", function()
    local NS, m, Ed = enabled()
    local page, counts, done = probe(NS, Ed)
    local live = 0
    page.qcLive[1] = function() live = live + 1 end
    NS.addon:SendMessage(NS.MSG.SITUATION_CHANGED)
    m.__fireTimers()
    assertEqual(counts.structural, 1, "the first change primes the active set")
    NS.addon:SendMessage(NS.MSG.SITUATION_CHANGED)
    m.__fireTimers()
    -- red under: drop the active-set comparison from Editors' SITUATION_CHANGED handler
    assertEqual(counts.structural, 1, "the same active groups: no repaint")
    assertEqual(live, 1, "the live lines refresh in place")
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")
    m.__fireTimers()
    assertEqual(counts.structural, 2, "a key started: the M+ set is active now")
    done()
end)

test("editors: [phase 3] with no page body built, no change schedules a repaint", function()
    local NS, _, Ed = enabled()
    NS.Library.Touch("callout", "c1")
    NS.addon:SendMessage(NS.MSG.SITUATION_CHANGED)
    -- red under: drop `next(Ed.built) == nil` from Ed.RequestRefresh (a timer for a player who never opens the settings)
    assertFalse(Ed.Pending())
end)

test("editors: a profile switch clears every selection", function()
    local NS, _, Ed = enabled()
    Ed.Select("callout", "c1")
    Ed.Select("pad", "p1")
    NS.addon.db:SetProfile("Other")
    assertNil(NS.State.editing.callout)
    assertNil(NS.State.editing.pad)
end)

test("editors: the stand-down cancels a pending repaint", function()
    local NS, m, Ed = enabled()
    local _, counts, done = probe(NS, Ed)
    NS.Library.Touch("callout", "c1")
    assertTrue(Ed.Pending())
    NS.SchemaRuntime.Set("enabled", false)
    m.__fireTimers()
    assertEqual(counts.structural, 0)
    assertFalse(Ed.Pending())
    done()
end)

test("editors: ConfirmDelete asks first, and only the accepted popup runs the act, once", function()
    local _, m, Ed = enabled()
    local ran = 0
    Ed.ConfirmDelete("Lust", function() ran = ran + 1 end)
    local shown = m.popupsShown[#m.popupsShown]
    assertEqual(shown[1], "QUICKCOMMS_DELETE_MEMBER")
    assertEqual(shown[2], "Lust")
    assertEqual(ran, 0)
    m.StaticPopupDialogs[shown[1]].OnAccept(nil, shown[4])
    assertEqual(ran, 1)
    assertTrue(m.StaticPopupDialogs[shown[1]].text:find("%s", 1, true) ~= nil, "names what is deleted")
end)

test("editors: [LG-07] a delete is refused in combat, on the press and again at Yes", function()
    local _, m, Ed = enabled()
    local ran = 0
    local function act() ran = ran + 1 end
    m.__setCombat(true)
    m.prints = {}
    local asked = #m.popupsShown
    Ed.ConfirmDelete("Lust", act)
    -- red under: ConfirmDelete without its O.RefuseInCombat press check (the popup opens mid-pull)
    assertEqual(#m.popupsShown, asked, "no popup in combat")
    assertEqual(#m.prints, 1, "the library's one notice, and no sentence of the addon's own")
    m.__setCombat(false)
    Ed.ConfirmDelete("Lust", act)
    local shown = m.popupsShown[#m.popupsShown]
    m.__setCombat(true)
    -- red under: an OnAccept that runs its data without asking (a popup opened before the pull)
    m.StaticPopupDialogs[shown[1]].OnAccept(nil, shown[4])
    assertEqual(ran, 0, "a Yes in combat writes nothing")
    m.__setCombat(false)
    m.StaticPopupDialogs[shown[1]].OnAccept(nil, shown[4])
    assertEqual(ran, 1, "the same Yes after combat deletes, once")
end)

-- A dialog frame as the client hands it to the definition's OnShow / OnHide: DIALOG, Blizzard's.
local function dialogFrame()
    return { strata = "DIALOG",
        SetFrameStrata = function(self, v) self.strata = v end,
        GetFrameStrata = function(self) return self.strata end }
end

test("editors: [QC-06] the delete confirm lifts its dialog over the dial and the modals, then hands it back", function()
    local NS, m, Ed = enabled()
    Ed.ConfirmDelete("Lust", function() end)
    local def = m.StaticPopupDialogs[m.popupsShown[#m.popupsShown][1]]
    local d = dialogFrame()
    -- red under: leave the confirm in Blizzard's DIALOG, under the pads' band and the dial,
    -- and under the popup's and the browser's FULLSCREEN catchers
    assertTrue(type(def.OnShow) == "function", "an OnShow")
    def.OnShow(d)
    assertEqual(d.strata, NS.addon.Settings.ModalWindow.CONFIRM_STRATA)
    assertEqual(d.strata, "FULLSCREEN_DIALOG")
    -- red under: no OnHide (the shared dialog frame would keep the strata for Blizzard's next popup)
    def.OnHide(d)
    assertEqual(d.strata, "DIALOG", "the shared frame is handed back as it came")
    -- A second ask reuses the definition: still lifted, once.
    Ed.ConfirmDelete("Lust", function() end)
    def.OnShow(d)
    assertEqual(d.strata, "FULLSCREEN_DIALOG")
    def.OnHide(d)
    assertEqual(d.strata, "DIALOG")
end)

test("editors: [QFE-F1] a confirm whose dialog strata reads secret is handed back in Blizzard's DIALOG", function()
    local NS, m, Ed = enabled()
    m.issecretvalue = T.isSecret
    Ed.ConfirmDelete("Lust", function() end)
    local def = m.StaticPopupDialogs[m.popupsShown[#m.popupsShown][1]]
    local d = dialogFrame()
    d.strata = T.secret("DIALOG")
    def.OnShow(d)
    assertEqual(d.strata, NS.addon.Settings.ModalWindow.CONFIRM_STRATA)
    def.OnHide(d)
    -- red under: the secret read kept and handed back to SetFrameStrata
    assertEqual(d.strata, NS.Constants.LAYERS.STRATA.STATIC_POPUP)
    assertFalse(T.isSecret(d.strata), "a plain strata")
end)

test("editors: Scalar keeps the rows the flow engine draws", function()
    local _, _, Ed = enabled()
    local rows = Ed.Scalar({ { path = "a", type = "string" }, { path = "b", type = "when" }, { path = "c", type = "number" } })
    assertEqual(#rows, 2)
    assertEqual(rows[2].path, "c")
end)

-- One probe list drawn on the pads page's scroll: answers the widgets it drew.
-- `entries` may be a function of NS, for entries that name a catalog path.
local function probeRows(entries)
    local NS, m, Ed = enabled()
    if type(entries) == "function" then entries = entries(NS, m) end
    local P = dofile("tests/page_helpers.lua")(NS, m)
    P.show("Pad")
    local w = P.during(function() Ed.ReorderRows(P.ctx("pads"), "probe", entries) end)
    return NS, P, w
end

test("editors: a row's remove is a glyph, not a button", function()
    local removed = 0
    local _, P, w = probeRows({ { id = "a", label = "A", removeTooltip = "Take A off.",
        remove = function() removed = removed + 1 end } })
    -- red under: draw the remove as the red L["Remove"] Button in Ed.ReorderRows
    assertNil(P.find(w, "Button", "Remove"), "no red button remains")
    local glyph = P.glyph(w, "remove")
    assertTrue(glyph ~= nil, "the remove glyph")
    assertEqual(glyph.image.atlas, "transmog-icon-remove")
    -- red under: keep the 22px glyphs
    assertEqual(glyph.imageSize[1], 16)
    assertTrue(glyph.callbacks.OnEnter ~= nil, "it carries a tooltip")
    assertNil(P.glyph(w, "edit"), "no edit glyph without edit")
    glyph:__fire("OnClick")
    assertEqual(removed, 1)
end)

test("editors: a row with edit shows the edit glyph and fires it", function()
    local edited = 0
    local NS, P, w = probeRows({ { id = "a", label = "A", icon = "Interface\\Icons\\Ability_Hunter_Pet_Bear",
        edit = function() edited = edited + 1 end, editTooltip = "Edit A.", remove = function() end } })
    local glyph = P.glyph(w, "edit")
    -- red under: drop the edit glyph from Ed.ReorderRows
    assertTrue(glyph ~= nil, "the edit glyph")
    assertEqual(glyph.image[1], NS.Icon("edit"))
    assertTrue(glyph.callbacks.OnEnter ~= nil, "it carries a tooltip")
    assertTrue(P.glyph(w, "remove") ~= nil, "remove sits beside it")
    glyph:__fire("OnClick")
    assertEqual(edited, 1)
    local label = P.find(w, "Label", "A")
    -- red under: ignore the entry's icon
    assertEqual(label.image and label.image[1], "Interface\\Icons\\Ability_Hunter_Pet_Bear")
end)

test("editors: a row centers its widgets and puts the glyphs at its right edge", function()
    local NS, P, w = probeRows({ { id = "a", label = "A", edit = function() end, remove = function() end },
        { id = "b", label = "B", remove = function() end } })
    local Ed = NS.addon.Settings.Editors
    local label = P.find(w, "Label", "A")
    local row
    for _, x in ipairs(w) do
        for _, c in ipairs(x.children or {}) do if c == label then row = x end end
    end
    assertTrue(row ~= nil, "the label's row")
    -- red under: lay the row out in Flow (its 3px row offset sets everything low)
    assertEqual(row.layout, "Table")
    local t = row.userdata.table
    assertEqual(t.alignV, Ed.RowAlignV)
    assertEqual(Ed.RowAlignV(26), (Ed.ROW_H - 26) / 2, "a glyph is centered in the row")
    assertEqual(Ed.RowAlignV(18), (Ed.ROW_H - 18) / 2, "an icon label is centered in the row")
    -- the handle's gutter, the label filling what is left, a cell per glyph, then a small pad
    local cols = t.columns
    assertEqual(#cols, 5)
    assertEqual(cols[1].width, Ed.HANDLE_W)
    assertEqual(cols[2].weight, 1)
    assertEqual(cols[2].alignH, "fill")
    assertEqual(cols[3].width, 24)
    assertEqual(cols[4].width, 24)
    -- red under a bare 3: AceGUI's Table layout reads 1 <= n < 10 as a weight, not a width
    assertEqual(cols[5].width, 3, "the glyphs sit close to the right edge")
    assertNil(cols[5].weight)
    assertEqual(#Ed.RowColumns(1), 4, "one glyph, one cell")
    -- red under: force the glyph to the row's height (its art then sits at the top of a taller frame)
    assertNil(P.glyph(w, "edit").height, "the glyph keeps its own height, its art centered in it")
end)

test("editors: [layout] under AceGUI's column rule only the label's column is weighted", function()
    local _, _, Ed = enabled()
    -- AceGUI-3.0's Table layout: a bare number n is a weight when 1 <= n < 10, a width otherwise
    local function resolve(c)
        if type(c) == "number" then return { [(c >= 1 and c < 10) and "weight" or "width"] = c } end
        return c
    end
    for glyphs = 1, 2 do
        local weighted, fixed = {}, 0
        for i, c in ipairs(Ed.RowColumns(glyphs)) do
            local r = resolve(c)
            if r.weight then weighted[#weighted + 1] = i else fixed = fixed + r.width end
        end
        assertEqual(#weighted, 1, "one weighted column")
        assertEqual(weighted[1], 2, "the label's")
        -- the glyphs end GLYPH_PAD from the right edge: all fixed widths sum to handle + cells + pad
        assertEqual(fixed, Ed.HANDLE_W + 24 * glyphs + 3)
    end
end)

test("editors: Snapshot is the preview's while Preview as is on", function()
    local NS, _, Ed = enabled()
    NS.Situation.RefreshNow("test")
    assertEqual(Ed.Snapshot().content, NS.Situation.Current().content)
    NS.Preview.SetPreviewAs("arena")
    assertEqual(Ed.Snapshot().content, "arena")
end)

test("editors: [icons] a row's glyph is drawn in its color; a row with none is white", function()
    local _, P, w = probeRows(function(NS, m)
        -- AceGUI's pool hands a Label back with the tint it last had: model that by giving every
        -- new Label a red image, so the white row passes only if the row sets it white itself.
        local AceGUI = m.LibStub("AceGUI-3.0")
        local create = AceGUI.Create
        AceGUI.Create = function(self, wtype)
            local w = create(self, wtype)
            if wtype == "Label" and w.image then w.image:SetVertexColor(1, 0, 0) end
            return w
        end
        local star = NS.Icon("star")
        return { { id = "a", label = "A", icon = star, iconColor = "ff0000" }, { id = "b", label = "B", icon = star } }
    end)
    local a, b = P.find(w, "Label", "A"), P.find(w, "Label", "B")
    -- red under: Ed.ReorderRows setting the image only
    assertEqual(table.concat(a.image.vertexColor, ","), "1,0,0")
    -- red under: tint only a row with a color (AceGUI pools the Label, so a white row must be set white)
    assertEqual(table.concat(b.image.vertexColor, ","), "1,1,1")
end)

-- ── the table (2026-10-18-builtins-as-groups-design.md, goal 3: the Groups page's Preview) ──────

local function probeTable(blocks, header)
    local NS, m, Ed = enabled()
    if type(blocks) == "function" then blocks = blocks(NS) end
    local P = dofile("tests/page_helpers.lua")(NS, m)
    P.show("Pad")
    local lists = P.reorderSpy()
    local w = P.during(function() Ed.TableRows(P.ctx("pads"), "probe", blocks, header) end)
    return NS, P, w, lists, Ed
end

-- The widget among `widgets` whose children hold `child`.
local function rowOf(widgets, child)
    for _, x in ipairs(widgets) do
        for _, c in ipairs(x.children or {}) do if c == child then return x end end
    end
    return nil
end

test("editors: [preview table] TableRows draws a header, then a boxed row per entry: its name in one cell, its text in the other", function()
    local star
    local _, P, w, lists, Ed = probeTable(function(NS)
        star = NS.Icon("star")
        return { { rows = {
            { label = "Pull", icon = star, iconColor = "00ff00", text = function() return "Sends: /p Pulling" end },
            { label = "Lust", text = function() return "Solo" end } } } }
    end, { name = "Callout", text = "What it sends here" })
    local name, sends = P.find(w, "Label", "Pull"), P.find(w, "Label", "Sends: /p Pulling")
    assertTrue(name ~= nil and sends ~= nil, "the name and the text are separate labels")
    local row = rowOf(w, name)
    -- red under: one "<name>: <text>" label per row
    assertEqual(row.children[1], name)
    assertEqual(row.children[2], sends, "the text is the same row's second cell")
    assertEqual(row.layout, Ed.TABLE_LAYOUT)
    assertEqual(name.image and name.image[1], star, "the name keeps the entry's icon")
    assertEqual(table.concat(name.image.vertexColor, ","), "0,1,0", "in its color")
    local head = P.find(w, "Label", "Callout")
    assertTrue(head ~= nil and P.find(w, "Label", "What it sends here") ~= nil, "the header's two cells")
    assertEqual(rowOf(w, head).layout, Ed.TABLE_LAYOUT, "the header lines up with the rows")
    assertEqual(head.color.r, 1)
    assertEqual(head.color.g, 0.82, "the header in gold")
    -- the box under each row is the Callouts table's (the library's ROW_BOX, through W.RowBox), with
    -- nothing to drag
    assertEqual(#lists, 1)
    assertTrue(lists[1].table, "a table, not a reorder list")
    assertEqual(lists[1].rows, 2, "a box per entry, none for the header")
end)

test("editors: [FU-QC-LISTS] a table row's box is given back when the row goes back to AceGUI", function()
    local NS, P, w = probeTable(function() return { { rows = {
        { label = "Pull", text = function() return "go" end } } } } end, { name = "Callout", text = "Sends" })
    local given = 0
    local real = NS.ReleaseRowBox
    NS.ReleaseRowBox = function(box) given = given + 1; return real(box) end
    local row = rowOf(w, P.find(w, "Label", "Pull"))
    assertTrue(row ~= nil, "the boxed row")
    row:Release()
    NS.ReleaseRowBox = real
    -- red under: a box made with W.RowBox and never given back (it would ride the pooled row)
    assertEqual(given, 1, "the row's box, once")
end)

test("editors: [preview table] a table row gives its text the width the name leaves, and grows with the text", function()
    local _, _, Ed = enabled()
    -- A cell as AceGUI's Label behaves: SetWidth sets its frame's height from the wrapped text.
    local function cell(heightAt)
        local c = { frame = { points = {} } }
        function c:SetWidth(width) self.width = width; self.frame.height = heightAt(width) end
        function c.frame:ClearAllPoints() self.points = {} end
        function c.frame:SetPoint(...) self.points[#self.points + 1] = { ... } end
        c.frame.Show = function() end
        return c
    end
    local finished
    local content = { width = 700, obj = { LayoutFinished = function(_, _, height) finished = height end } }
    local name = cell(function() return 14 end)
    local text = cell(function(width) return width < 300 and 42 or 14 end)
    Ed.LayoutTableRow(content, { name, text })
    assertEqual(name.width, Ed.TABLE_NAME_W)
    -- red under: leave the text the width it was made with (it would wrap at the wrong edge)
    assertEqual(text.width, 700 - 2 * Ed.TABLE_PAD - Ed.TABLE_NAME_W - Ed.TABLE_GAP)
    assertEqual(finished, Ed.ROW_H, "one line: the Callouts table's row height")
    local p = name.frame.points[1]
    assertEqual(p[1], "TOPLEFT")
    assertEqual(p[2], content)
    assertEqual(p[4], Ed.TABLE_PAD)
    assertEqual(p[5], -(Ed.ROW_H - 14) / 2, "centered in the row")
    assertEqual(text.frame.points[1][4], Ed.TABLE_PAD + Ed.TABLE_NAME_W + Ed.TABLE_GAP)
    content.width = 500
    Ed.LayoutTableRow(content, { name, text })
    -- red under: a fixed ROW_H (wrapped text would spill out of its box)
    assertEqual(finished, 42 + 2 * Ed.TABLE_VPAD, "three lines: the row grows to hold them")
    assertEqual(name.frame.points[1][5], -(42 + 2 * Ed.TABLE_VPAD - 14) / 2)
    assertEqual(text.frame.points[1][5], -Ed.TABLE_VPAD)
end)

-- ── what a callout sends, one row per action (CA-M2-9, combined actions §7) ──────────────────

local KICK = { name = "Kick", text = "Kick on me", channel = "party", emote = "POINT", ping = "attack", marker = 8 }

-- The client's /point, as ChatEmoteConstants.lua defines it (tests/test_emotes.lua plants more).
local function plantPoint(NS, env)
    env.MAXEMOTEINDEX, env.EMOTE73_TOKEN, env.EMOTE73_CMD1 = 80, "POINT", "/point"
    NS.Emotes.Reset()
end

local function previewIn(inputs, callout)
    local NS, env = T.enableAddon()
    plantPoint(NS, env)
    NS.Situation.ReadInputs = function() return inputs end
    NS.Situation.RefreshNow("test")
    return NS, NS.addon.Settings.Callouts.PreviewLines(callout)
end

local function has(lines, s)
    for _, l in ipairs(lines) do if l == s then return true end end
    return false
end

test("editors: [CA-M2-9] PreviewLines' first line sums up every action on one line", function()
    local _, lines = previewIn(MPLUS, KICK)
    -- red under: [1] still the Line's own row (Sends: /p Kick on me)
    assertEqual(lines[1], '"Kick on me" in Party, /point, ping Attack, mark Skull')
end)

test("editors: [CA-M2-9] PreviewLines lists each action with its bytes, the macro total and the target note", function()
    local NS, lines = previewIn(MPLUS, KICK)
    local _, _, info = NS.Bake.BakeActions(KICK, NS.addon.Settings.Editors.Snapshot(), {})
    local rows = {}
    for _, a in ipairs(info.actions) do rows[a.kind] = a end
    -- red under: one action's rows only
    for _, want in ipairs({ "Sends: /p Kick on me", "Emotes: /point", "Pings: Attack", "Marks: Skull",
        ("%d of 255 bytes"):format(rows.line.length), ("%d of 255 bytes"):format(rows.ping.length),
        ("%d of 255 bytes"):format(rows.marker.length), ("Macro: %d of 255 bytes"):format(info.total),
        "Needs a target when pressed." }) do
        assertTrue(has(lines, want), want .. " in: " .. table.concat(lines, " | "))
    end
    local notes = 0
    for _, l in ipairs(lines) do if l == "Needs a target when pressed." then notes = notes + 1 end end
    assertEqual(notes, 1, "the target note once, for the ping and the marker together")
end)

test("editors: [QC-23] PreviewLines words Clear mark as clearing the mark, never as {rt0}", function()
    local _, lines = previewIn(MPLUS, { name = "Clear", text = "Next", channel = "party", marker = 0 })
    -- red under: markerName(0) answering "0" ("mark 0", "Marks: 0")
    assertEqual(lines[1], '"Next" in Party, clear the mark')
    assertTrue(has(lines, "Marks: Clear"), table.concat(lines, " | "))
end)

test("editors: [CA-M2-9] one action keeps today's rows: no summary, no macro total", function()
    local _, lines = previewIn(MPLUS, { name = "Kick", text = "Kick", channel = "party" })
    assertEqual(lines[1], "Sends: /p Kick")
    assertEqual(lines[2], "7 of 255 bytes")
    for _, l in ipairs(lines) do assertTrue(not l:find("^Macro:"), l) end
end)

test("editors: [CA-M2-9] a skipped action says why; a locked Line gets its own lock row", function()
    local long = ("x"):rep(250)
    local _, lines = previewIn(MPLUS, { name = "Long", text = long, channel = "party", ping = "attack" })
    -- the Line over its share of the macro is skipped; the ping still bakes
    assertEqual(lines[1], "ping Attack", "the summary names what bakes")
    -- red under: a skipped action left out of the rows
    assertTrue(has(lines, "No line: Too long to send with its other actions."), table.concat(lines, " | "))
    local NS
    NS, lines = previewIn({}, { name = "Stack", text = "Stack", channel = "raid", emote = "POINT" })
    local R = NS.PadRender
    local lockRows = 0
    for _, l in ipairs(lines) do if l == R.LOCK_TEXT.notInRaid then lockRows = lockRows + 1 end end
    assertEqual(lockRows, 1, "one lock row for the locked Line: " .. table.concat(lines, " | "))
end)

test("editors: [CA-M2-R2] the summary draws a stored pipe literal, never as a UI escape", function()
    local _, lines = previewIn(MPLUS, { name = "Pipe", text = "go |cffff0000now", channel = "party", ping = "attack" })
    -- red under: short() quoting NS.Bake.CleanText, which leaves the pipe single
    assertEqual(lines[1], '"go ||cffff0000now" in Party, ping Attack')
end)

test("editors: [CA-M2-R2] a Line skipped for the macro's budget is measured against that budget", function()
    -- "/p " + 250 is 253 bytes; the ping's 24 and its newline leave the Line 230
    local _, lines = previewIn(MPLUS, { name = "Long", text = ("x"):rep(250), channel = "party", ping = "attack" })
    -- red under: the skip worded as the 255-byte line cap, and its bytes counted against 255
    assertTrue(has(lines, "No line: Too long to send with its other actions."), table.concat(lines, " | "))
    assertTrue(has(lines, "253 of 230 bytes"), table.concat(lines, " | "))
    assertTrue(not has(lines, "253 of 255 bytes"), "never against the line cap")
end)

-- ── LibKa0s#161 and the owner's C6: the reorder lists are pooled ──────────────────────────────────
--
-- The owner's C6 (Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS, "pool the same rows"): the
-- editor pages' reorder lists are the library's ReorderPool, each pooled row holding the AceGUI row it
-- drew before (NS.MakeReorderPool, core/WidgetsSetup.lua). A list's drag is read through the
-- documented IsDragging() only, never the internal `.dragging` alias.

test("editors: [#161] no settings file reads a reorder list's internal .dragging alias", function()
    for _, rel in ipairs(T.loadAddon.tocFiles) do
        if rel:sub(1, 9) == "settings/" or rel == "core/WidgetsSetup.lua" then
            local fh = assert(io.open(rel, "rb"))
            local src = fh:read("*a"):gsub("%-%-[^\r\n]*", "")   -- comments may name the alias
            fh:close()
            -- red under: a page reading `ctx.qcPool.dragging` (or any list's) to ask for a drag
            assertTrue(src:find("%.dragging") == nil, rel .. " reads .dragging")
        end
    end
end)

test("editors: [#161] NS.MakeReorderPool answers a pooled list with the documented IsDragging(), false at rest", function()
    local NS, m = enabled()
    assertTrue(NS.HasReorderPool(), "WidgetsReorderPool 2 is vendored")
    local r = NS.MakeReorderPool(m.CreateFrame("Frame"), { stride = 30, bind = function() end })
    assertTrue(r ~= nil, "the library's ReorderPool")
    -- red under: a Widgets major older than WidgetsReorder 8 (no documented read)
    assertTrue(type(r.IsDragging) == "function", "the documented read is there")
    assertFalse((r:IsDragging()), "no drag in flight")
end)

-- ── FU-QC-LISTS: one pooled list a body (the owner's C6) ─────────────────────────────────────────

test("editors: [FU-QC-LISTS] a row is the AceGUI row it was, held by the pooled list's row, and binds again with no widget made", function()
    local entries = { { id = "a", label = "A", remove = function() end }, { id = "b", label = "B", remove = function() end } }
    local NS, P, w = probeRows(entries)
    local Ed = NS.addon.Settings.Editors
    local rl = P.ctx("pads").qcPool
    -- red under: Ed.ReorderRows on ReorderList (no pooled list on the page)
    assertTrue(rl ~= nil, "the page's list is a pooled list")
    assertEqual(rl:Stats().count, 2)
    local row = rl:RowFor(1)
    local label = P.find(w, "Label", "A")
    assertTrue(row.qcParts.label == label, "the row holds the label it drew")
    local scroll = NS.addon.Settings.Helpers.EnsureScroll(P.ctx("pads"))
    for _, kid in ipairs(scroll.children) do
        -- red under: rows added to the page's scroll (its ReleaseChildren would take them)
        assertTrue(kid ~= row.qcParts.hold, "the row's widgets are never the scroll's children")
    end
    entries[1].label = "A2"
    local made = P.during(function() rl:Refresh() end)
    assertEqual(#made, 0, "a re-bind makes no widget")
    assertEqual(label.text, "A2", "and reads the entry again")
    assertTrue(Ed.RowSpec(entries[1]).ghostText == "A2")
end)

test("editors: [FU-QC-LISTS] a list drawn outside a kept body goes back at the page's next draw, its rows' widgets to AceGUI", function()
    local NS, P, w = probeRows({ { id = "a", label = "A", remove = function() end } })
    local Ed = NS.addon.Settings.Editors
    local ctx = P.ctx("pads")
    local rl = ctx.qcPool
    local hold = rl:RowFor(1).qcParts.hold
    assertTrue(P.find(w, "SimpleGroup", nil) ~= nil)
    -- red under: no loose list on the ctx (a list nobody gives back holds its widgets for the session)
    assertTrue(ctx.qcLoose ~= nil and #ctx.qcLoose == 1, "noted as loose")
    P.redraw("pads")
    assertTrue(hold.__released == true, "its row's widgets went back to AceGUI")
    assertNil(ctx.qcLoose)
    local free = Ed.free["probe|remove"]
    assertTrue(free ~= nil and free[1] == rl, "the list waits for the next body, its frames kept")
    Ed.ParkLoose(ctx)   -- nothing left: a no-op
    assertEqual(#free, 1)
end)

test("editors: [FU-QC-LISTS] a view refresh runs a member-kept page as a switch; any structural ask in the frame wins", function()
    local NS, m, Ed = enabled()
    local H = NS.addon.Settings.Helpers
    local page, counts, done = probe(NS, Ed)
    Ed.keep.probe = "member"
    local switched = 0
    local view = H.ViewSwitch
    H.ViewSwitch = function(ctx, fn) if ctx == page then switched = switched + 1 end return fn(ctx) end
    Ed.RequestRefresh(true)
    m.__fireTimers()
    -- red under: Ed.RequestRefresh with no `view` (every refresh of a kept page a switch, or none)
    assertEqual(switched, 1, "the picker's refresh is a view switch")
    Ed.RequestRefresh(true)
    Ed.RequestRefresh()
    m.__fireTimers()
    assertEqual(switched, 1, "a structural ask in the same frame: no switch, so the kept bodies go")
    assertEqual(counts.structural, 2)
    Ed.keep.probe = true
    NS.Library.Touch("callout", "c1")
    m.__fireTimers()
    assertEqual(switched, 2, "a page kept with `true` (Auto-thank) runs a structural refresh as a switch")
    H.ViewSwitch = view
    Ed.keep.probe = nil
    done()
end)

test("editors: [FU-QC-LISTS] RefreshLive reaches a live line among the page's refreshers, and no library refresher", function()
    local _, _, Ed = enabled()
    local live, other = 0, 0
    local page = { refreshers = {} }
    page.refreshers[1] = function() other = other + 1 end
    Ed.Live(page, function() live = live + 1 end)
    Ed.built.probe = page
    Ed.RefreshLive()
    Ed.built.probe = nil
    -- red under: RefreshLive walking ctx.qcLive (a re-shown body's lines are on its refreshers)
    assertEqual(live, 1, "the live line ran")
    assertEqual(other, 0, "a library refresher did not")
end)
