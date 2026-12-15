-- tests/test_page_dials.lua — settings/Dials.lua (spec §11, §13.1): the dial picker and New dial,
-- General's acts, Groups (Categories or Flat, the priority list), Layout with the ring radius and the
-- X/Y position, Labels, and the Ring map tab. No Binding tab: the key is set in Options -> Keybindings. Driven headlessly through
-- tests/page_helpers.lua.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }
local AB = { inInstance = true, instanceType = "pvp", instanceID = 2107, inGroup = true, inRaid = true,
    inInstanceGroup = true }

local function open(inputs)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return inputs or MPLUS end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    P.show("Dial")
    NS.addon.Settings.Editors.Select("dial", "d2")
    return NS, m, P
end

test("dials page: New dial makes a second dial holding every built-in, selects it, and builds QuickCommsDial2", function()
    local NS, _, P = open()
    P.bannerAction(P.ctx("dials")):__fire("OnClick")
    P.flush()
    local id = NS.State.editing.dial
    assertTrue(id ~= "d2" and NS.db.profile.dials[id] ~= nil)
    assertEqual(NS.db.profile.dials[id].name, "Comms Dial 2")
    assertEqual(#NS.db.profile.dials[id].groups, T.placedSets(NS))
    assertEqual(NS.Dial.Instance(id).header:GetName(), "QuickCommsDial2")
end)

test("dials page: New dial takes the lowest free number, so a delete never leads to two names alike", function()
    local NS = open()
    local Dials = NS.addon.Settings.Dials
    local two = Dials.Create()
    local three = Dials.Create()
    assertEqual(NS.db.profile.dials[three].name, "Comms Dial 3")
    NS.Library.DeleteSurface("dial", two)
    -- red under: name a new dial after the dial count ("Comms Dial 3" twice)
    local again = Dials.Create()
    assertEqual(NS.db.profile.dials[again].name, "Comms Dial 2")
end)

test("dials page: General has no Preview as (it is in Master controls); Enabled off takes the dial down", function()
    local NS, _, P = open()
    local w = P.redraw("dials")
    -- red under: draw state.previewAs on the dial's General tab again
    assertTrue(P.find(w, "Dropdown", "Preview as") == nil, "Preview as is in General › Master controls")
    P.find(w, "CheckBox", "Enable this dial"):__fire("OnValueChanged", false)
    assertFalse(NS.db.profile.dials.d2.enabled)
    assertNil(NS.Dial.Instance("d2"), "a disabled dial is not built")
end)

test("dials page: Layout and animation writes slices per ring and where it opens; X and Y move the dial; Reset puts it back", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Layout and animation")
    assertEqual(NS.db.profile.dials.d2.slices, 0, "Auto by default")
    P.find(w, "Dropdown", "Slices per ring"):__fire("OnValueChanged", 8)
    w = P.tab("dials", "Layout and animation")
    P.find(w, "Slider", "Ring radius"):__fire("OnMouseUp", 140)
    assertEqual(NS.db.profile.dials.d2.radius, 140)
    assertEqual(NS.Surfaces.DialPlans().d2.radius, 140, "the dial rebuilds at its new radius")
    w = P.tab("dials", "Layout and animation")
    P.find(w, "Dropdown", "Open at"):__fire("OnValueChanged", "cursor")
    assertEqual(NS.db.profile.dials.d2.slices, 8)
    assertEqual(NS.db.profile.dials.d2.openAt, "cursor")
    w = P.tab("dials", "Layout and animation")
    P.find(w, "EditBox", "Y offset"):__fire("OnEnterPressed", "120")
    assertEqual(table.concat(NS.db.profile.dials.d2.point, ","), "CENTER,CENTER,0,120")
    assertEqual(select(5, NS.Dial.Instance("d2").header:GetPoint(1)), 120)
    w = P.tab("dials", "Layout and animation")
    P.find(w, "Button", "Reset this dial's position"):__fire("OnClick")
    assertNil(NS.db.profile.dials.d2.point)
end)

test("dials page: a refused X or Y says why and puts the box back to the stored offset", function()
    local NS, m, P = open()
    P.find(P.tab("dials", "Layout and animation"), "EditBox", "X offset"):__fire("OnEnterPressed", "40")
    local xbox = P.find(P.tab("dials", "Layout and animation"), "EditBox", "X offset")
    m.prints = {}
    xbox:SetText("90000")   -- as the player's typing leaves it
    xbox:__fire("OnEnterPressed", "90000")
    assertEqual(NS.db.profile.dials.d2.point[3], 40, "off the screen: refused")
    assertTrue(table.concat(m.prints, "\n"):find("off the screen", 1, true) ~= nil, "with its reason")
    -- red under: leave a refused box holding the refused text
    assertEqual(xbox.text, "40")
end)

test("dials page: Defaults puts the dial's rows back as one act, and keeps its key and position", function()
    local NS, m, P = open()
    local S = NS.SchemaRuntime
    S.Set("dial.slices", 8, "d2")
    S.Set("dial.radius", 150, "d2")
    S.Set("dial.label.show", false, "d2")
    S.Set("dial.mode", "flat", "d2")
    m.SetBinding("G", "CLICK QuickCommsDial1:Toggle")
    S.Set("dial.point", { "CENTER", "CENTER", 0, 120 }, "d2")
    local applied = 0
    local apply = NS.Surfaces.ApplyAll
    NS.Surfaces.ApplyAll = function(...) applied = applied + 1 return apply(...) end
    P.ctx("dials").panel.defaultsOnClick()
    NS.Surfaces.ApplyAll = apply
    assertEqual(NS.db.profile.dials.d2.slices, 0)
    assertEqual(NS.db.profile.dials.d2.radius, 120)
    assertTrue(NS.db.profile.dials.d2.label.show)
    assertEqual(NS.db.profile.dials.d2.mode, "categories")
    -- red under: drop Library.Batch from the page's Defaults (one rebuild per row)
    assertEqual(applied, 1)
    -- red under: drop dial.point from settings/Schema.lua's resetExempt
    assertEqual(m.bindingActions.G, "CLICK QuickCommsDial1:Toggle", "WoW's binding: no row, nothing to reset")
    assertEqual(table.concat(NS.db.profile.dials.d2.point, ","), "CENTER,CENTER,0,120")
end)

test("dials page: [dial rework] no Binding tab: the key is set in Options -> Keybindings alone", function()
    local NS, _, P = open()
    -- red under: keep { key = BINDING, render = renderBinding } in settings/Dials.lua
    assertEqual(#P.all(P.tab("dials", "Binding"), "Keybinding", "Key"), 0, "no key capture anywhere")
    assertNil(NS.addon.Settings.Dials.SetKey)
end)


test("dials page: Groups switches Categories and Flat, and reorders the dial's groups", function()
    local NS, _, P = open()
    local lists = P.reorderSpy()
    local w = P.tab("dials", "Groups")
    P.find(w, "Dropdown", "Show groups as"):__fire("OnValueChanged", "flat")
    assertEqual(NS.db.profile.dials.d2.mode, "flat")
    local groups = NS.db.profile.dials.d2.groups
    local count, last = #groups, groups[#groups]
    P.tab("dials", "Groups")
    lists[#lists].opts.onMove(count, 1)
    assertEqual(NS.db.profile.dials.d2.groups[1], last)
end)

test("dials page: the remove glyph takes a group off the dial without asking and keeps the group", function()
    local NS, m, P = open()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    NS.Library.AddGroupToSurface("dial", "d2", gid)
    P.flush()
    local groups = NS.db.profile.dials.d2.groups
    local count, asked = #groups, #m.popupsShown
    local w = P.tab("dials", "Groups")
    assertNil(P.find(w, "Button", "Remove"), "no red button remains")
    assertNil(P.glyph(w, "edit"), "a dial's group row has no edit glyph")
    -- red under: draw the remove as the red L["Remove"] Button in Ed.ReorderRows
    P.glyph(w, "remove", count):__fire("OnClick")
    assertEqual(#NS.db.profile.dials.d2.groups, count - 1)
    assertEqual(#m.popupsShown, asked, "it does not ask first")
    assertTrue(NS.Library.Group(gid) ~= nil, "the group is kept")
end)


test("dials page: Ring map lists the rings wedge by wedge, marking the one the dial opens on", function()
    local NS, _, P = open(AB)
    -- Social (R8-QC3) off: a ninth group would page the ring, and this case reads one page's winds
    assertTrue(NS.SchemaRuntime.Set("group.enabled", false, T.seeded(NS, "bi.social")))
    NS.Situation.RefreshNow("test")
    local w = P.tab("dials", "preview")
    -- dial rework: In Group is active in a battleground too, so the dial opens on the groups (Auto: N
    -- first, clockwise, evenly spaced: eight groups are eighths); Raid marks, World markers (R8-QC1),
    -- Pings (QC-23b), then the R8-QC2 library sets active in a battleground group
    local lines = table.concat(NS.addon.Settings.Dials.PreviewLines("d2"), "\n")
    assertTrue(P.hasText(w, "Comms Dial (opens here)"), lines)
    assertTrue(P.hasText(w, "  1 N: Arathi Basin, opens a ring"), lines)
    assertTrue(P.hasText(w, "  2 NE: Battleground, opens a ring"))
    assertTrue(P.hasText(w, "  3 E: In Group, opens a ring"))
    assertTrue(P.hasText(w, "  4 SE: Raid marks, opens a ring"))
    assertTrue(P.hasText(w, "  5 S: World markers, opens a ring"))
    assertTrue(P.hasText(w, "  6 SW: Pings, opens a ring"))
    assertTrue(P.hasText(w, "  7 W: Leader tools, opens a ring"))
    assertTrue(P.hasText(w, "  8 NW: Loot and status, opens a ring"))
    -- the set's own map-wide callouts take the first wedge (groups polish), then the nodes A-Z, one
    -- slice each (2026-10-25: no longer pinned to eight winds)
    assertTrue(P.hasText(w, "  2 NE: Blacksmith, opens a ring"))
    assertTrue(P.hasText(w, "  5 SW: Lumber Mill, opens a ring"))
    assertTrue(P.hasText(w, "  6 NW: Stables, opens a ring"))
end)

test("dials page: [final 20] at 12 slices per ring the Ring map names each wedge by its clock position", function()
    local NS, _, P = open()
    assertTrue(NS.SchemaRuntime.Set("dial.mode", "flat", "d2"))
    assertTrue(NS.SchemaRuntime.Set("dial.slices", 12, "d2"))
    -- M+ alone (In Group's twelve would page the ring, and a paged ring holds eight)
    assertTrue(NS.SchemaRuntime.Set("group.enabled", false, T.seeded(NS, "bi.group")))
    local w = P.tab("dials", "preview")
    -- red under: START at W (270) in modules/Dial_Layout.lua (wedge 1 at 9 o'clock)
    assertTrue(P.hasText(w, "  1 12 o'clock: "), "wedge 1 at N, 12 o'clock")
    assertTrue(P.hasText(w, "  2 1 o'clock: "), "wedge 2 at 1 o'clock")
    assertTrue(P.hasText(w, "  3 2 o'clock: "))
end)

test("dials page: Delete dial asks, then the dial is gone, its header released, and the page heals", function()
    local NS, _, P = open()
    local id = NS.addon.Settings.Dials.Create()
    P.flush()
    assertTrue(NS.Dial.Instance(id) ~= nil)
    local w = P.redraw("dials")
    P.find(w, "Button", "Delete dial…"):__fire("OnClick")
    assertTrue(NS.db.profile.dials[id] ~= nil, "asks first")
    P.accept()
    assertNil(NS.db.profile.dials[id])
    assertNil(NS.Dial.Instance(id), "released by Dial.Sync")
    P.flush()
    P.redraw("dials")
    assertEqual(NS.State.editing.dial, "d2")
end)

-- ── final review fixes ──────────────────────────────────────────────────────────────────────



test("dials page: [final 11] the page's own plan builds are not timed as a surface's bake", function()
    local NS = open(AB)
    local Dials = NS.addon.Settings.Dials
    local notes = 0
    NS.Perf.on = true
    local note = NS.Perf.Note
    NS.Perf.Note = function(k, ...)
        if k == "bakeSurface" then notes = notes + 1 end
        return note(k, ...)
    end
    local ok, err = pcall(function()
        NS.Library.MoveGroupOnSurface("dial", "d2", #NS.db.profile.dials.d2.groups, 1)
        notes = 0
        Dials.PreviewLines("d2")
    end)
    NS.Perf.Note, NS.Perf.on = note, false
    assertTrue(ok, tostring(err))
    -- red under: build the page's plans through S.BuildDialPlan's bracket
    assertEqual(notes, 0)
end)

-- ── the Icons tab (B9) ──────────────────────────────────────────────────────────────────────

test("dials page: [B9] Icons follows Text, carries its headings once each, and writes the dial", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Icons")
    for _, heading in ipairs({ "Size, offset and crop", "Color", "Border", "Icon glow" }) do
        assertEqual(#P.all(w, "Heading", heading), 1, heading .. " drawn once")
    end
    -- red under: no shownWhen on a style's knob
    assertEqual(#P.all(w, "Heading", "Pixel border"), 1, "the glow is off by default: the picked style's knobs, grayed")
    assertEqual(#P.all(w, "Heading", "Auto cast sparkles"), 0)
    assertTrue(P.find(w, "Slider", "Lines").disabled)
    assertEqual(#P.all(w, "CheckBox", "Use class color"), 3)
    local order, seen = {}, {}
    for _, row in ipairs(NS.addon.Settings.RowsForPage("dials")) do
        if row.group and not seen[row.group] then seen[row.group] = true order[#order + 1] = row.group end
    end
    assertEqual(table.concat(order, ","), "General,Groups,Layout and animation,Wheel,Paging,Text,Icons",
        "the rows' tabs, in order")
    P.find(w, "Slider", "Icon size (0 = automatic)"):__fire("OnMouseUp", 24)
    P.find(w, "CheckBox", "Show border"):__fire("OnValueChanged", true)
    assertEqual(NS.db.profile.dials.d2.icon.size, 24)
    assertTrue(NS.db.profile.dials.d2.icon.borderShow)
    NS.SchemaRuntime.Set("dial.icon.zoom", 0.1, "d2")
    P.ctx("dials").panel.defaultsOnClick()
    assertEqual(NS.db.profile.dials.d2.icon.zoom, 0)
    assertTrue(P.ctx("dials").panel.defaultsTooltip:find("icons", 1, true) ~= nil)
end)

test("dials page: [glow knobs] a Glow style write drops the old style's knobs and brings its own (LibKa0s#67)", function()
    local _, _, P = open()
    local w = P.tab("dials", "Icons")
    P.find(w, "CheckBox", "Glow"):__fire("OnValueChanged", true)
    assertFalse(P.find(w, "Slider", "Lines").disabled, "the box lifts the gray in place")
    P.find(w, "Dropdown", "Glow style"):__fire("OnValueChanged", "autocast")
    w = P.during(P.flush)
    assertEqual(#P.all(w, "Heading", "Auto cast sparkles"), 1)
    assertEqual(#P.all(w, "Heading", "Pixel border"), 0)
    assertEqual(#P.all(w, "Heading", "Icon glow"), 1, "the offsets always show, under Icon glow")
end)

-- ── the Text tab (dial rework, 2026-10-21; Labels until settings rework 2026-12-09) ─────────

test("dials page: [labels] Text shows or hides the wedges' names and styles them; off grays the font", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Text")
    for _, label in ipairs({ "Show slice labels", "Use class color" }) do assertTrue(P.find(w, "CheckBox", label) ~= nil, label) end
    local wedge = NS.Dial.RingWedges("d2", 1)[1]
    assertTrue(wedge.qcLabel:IsShown())
    P.find(w, "CheckBox", "Show slice labels"):__fire("OnValueChanged", false)
    assertFalse(NS.db.profile.dials.d2.label.show)
    -- red under: drop SetShown from R.PaintWedge's label
    assertFalse(NS.Dial.RingWedges("d2", 1)[1].qcLabel:IsShown(), "the dial rebuilt without names")
    w = P.tab("dials", "Text")
    assertTrue(P.find(w, "Slider", "Font size").disabled, "the font block waits for labels")
    assertTrue(NS.SchemaRuntime.Set("dial.label.show", true, "d2"))
    assertTrue(NS.SchemaRuntime.Set("dial.label.fontSize", 18, "d2"))
    assertEqual(NS.Dial.RingWedges("d2", 1)[1].qcLabel.__font[2], 18)
end)

test("dials page: [slices] Wheel writes the fill and highlight and the pointer, Layout and animation the gap, each color with its class color", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Wheel")
    for _, heading in ipairs({ "Slices", "Shine", "Hub", "Hub border", "Hub circle", "Pointer" }) do
        assertEqual(#P.all(w, "Heading", heading), 1, heading .. " drawn once")
    end
    -- red under: the Hub and Pointer rows on a tab of their own (the Hub tab until settings rework P1)
    assertEqual(#P.all(w, "CheckBox", "Use class color"), 7,
        "fill, highlight, the shine's tint (the blooms are Fluid glass's), then hub backdrop, border, circle and pointer")
    P.find(P.tab("dials", "Layout and animation"), "Slider", "Slice gap"):__fire("OnMouseUp", 3)
    assertEqual(NS.db.profile.dials.d2.slice.gap, 3)
    w = P.tab("dials", "Wheel")
    P.find(w, "CheckBox", "Show pointer"):__fire("OnValueChanged", false)
    w = P.tab("dials", "Wheel")
    -- red under: no disabledIf on the pointer rows
    assertTrue(P.find(w, "Slider", "Pointer size").disabled)
    local l = P.tab("dials", "Text")
    -- AD-92-QC re-pin: the sides are Beside the dial (right, the default) and Beside, prefer left.
    P.find(l, "Dropdown", "Tooltip side"):__fire("OnValueChanged", "left")
    assertEqual(NS.db.profile.dials.d2.label.tooltipSide, "left")
    P.ctx("dials").panel.defaultsOnClick()
    assertEqual(NS.db.profile.dials.d2.slice.gap, 0)
    assertTrue(NS.db.profile.dials.d2.slice.pointerShow)
    assertEqual(NS.db.profile.dials.d2.label.tooltipSide, "right")
end)

test("page dials: [polish] Wheel tab has no Border heading; Slice gap is on Layout and animation", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Wheel")
    -- red under: keep the Border rows in settings/SchemaMembers.lua sliceRows
    assertEqual(#P.all(w, "Heading", "Border"), 0, "the Border heading is gone")
    assertNil(P.find(w, "Slider", "Border size"), "and its size")
    -- red under: no dial.slice.gap row
    local gap = P.find(P.tab("dials", "Layout and animation"), "Slider", "Slice gap")
    assertTrue(gap ~= nil, "Slice gap is drawn")
    gap:__fire("OnMouseUp", 20)
    assertEqual(NS.db.profile.dials.d2.slice.gap, 20)
    NS.SchemaRuntime.Set("dial.slice.gap", 21, "d2")
    assertEqual(NS.db.profile.dials.d2.slice.gap, 20, "the gap stops at 20")
    assertFalse((NS.SchemaRuntime.Set("dial.slice.borderSize", 2, "d2")), "the retired row is refused")
end)

test("page dials: [polish] Hub heading rows on the Wheel tab", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Wheel")
    -- red under: no hubRows() in settings/SchemaMembers.lua sliceRows
    assertEqual(#P.all(w, "Heading", "Hub"), 1, "the Hub heading, drawn once")
    for _, label in ipairs({ "Hub size", "Circle size", "Line width", "Hub border size" }) do
        assertTrue(P.find(w, "Slider", label) ~= nil, label)
    end
    local style = P.find(w, "Dropdown", "Hub style")
    assertTrue(style ~= nil, "Hub style")
    -- red under: no disabledIf on Line width (the solid circle has no line)
    assertTrue(P.find(w, "Slider", "Line width").disabled, "solid: no line width")
    style:__fire("OnValueChanged", "target")
    assertEqual(NS.db.profile.dials.d2.hub.style, "target")
    w = P.tab("dials", "Wheel")
    assertFalse(P.find(w, "Slider", "Line width").disabled, "target: line width")
    style = P.find(w, "Dropdown", "Hub style")
    -- red under: Line width's disabledIf naming only Solid circle (Rimmed disc draws no ring either)
    style:__fire("OnValueChanged", "rimmed")
    w = P.tab("dials", "Wheel")
    assertTrue(P.find(w, "Slider", "Line width").disabled, "rimmed: no line width")
    P.find(w, "Dropdown", "Hub style"):__fire("OnValueChanged", "ring")
    w = P.tab("dials", "Wheel")
    assertFalse(P.find(w, "Slider", "Line width").disabled, "ring: line width")
    P.find(w, "Slider", "Hub size"):__fire("OnMouseUp", 60)
    assertEqual(NS.db.profile.dials.d2.hub.size, 60)
    assertEqual(NS.Dial.Instance("d2").header.__w, 60, "the dial rebuilt with the hub")
    NS.SchemaRuntime.Set("dial.hub.size", 200, "d2")
    assertEqual(NS.db.profile.dials.d2.hub.size, 80, "the hub stops at 80")
    assertFalse((NS.SchemaRuntime.Set("dial.hub.style", "square", "d2")), "an unknown style is refused")
    P.ctx("dials").panel.defaultsOnClick()
    assertEqual(NS.db.profile.dials.d2.hub.style, "solid")
    assertEqual(NS.db.profile.dials.d2.hub.size, 32)
end)

test("dials page: [slices] every slice texture the dial names ships under media/textures", function()
    local NS = open()
    for n = 2, 12 do
        local rel = NS.DialSlices.SectorTexture(n):gsub("^Interface\\AddOns\\QuickComms\\", ""):gsub("\\", "/")
        local fh = io.open(T.root .. "/" .. rel .. ".tga", "rb")
        -- red under: a sector count tools/gen-dial-textures.py does not write
        assertTrue(fh ~= nil, rel)
        if fh then fh:close() end
    end
    local disc = NS.DialSlices.DISC:gsub("^Interface\\AddOns\\QuickComms\\", ""):gsub("\\", "/")
    assertTrue(io.open(T.root .. "/" .. disc .. ".tga", "rb") ~= nil, disc)
end)

test("dials page: [paging] Paging sizes, spaces and colors the arrows and page indicators; the dial follows", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Paging")
    for _, heading in ipairs({ "Page row", "Arrows", "Page indicator", "Indicator border", "Indicator background" }) do
        assertEqual(#P.all(w, "Heading", heading), 1, heading .. " drawn once")
    end
    assertEqual(#P.all(w, "CheckBox", "Use class color"), 6, "arrow, background, current, other pages, indicator background and dot border")
    P.find(w, "Slider", "Arrow size"):__fire("OnMouseUp", 36)
    assertEqual(NS.db.profile.dials.d2.page.arrowSize, 36)
    -- red under: size the arrows from DL.ARROW in modules/Dial.lua placeArrows
    local ring = NS.Dial.Instance("d2").rings.active[1]
    assertEqual(ring.qcPrev.qcPlate.__size[1], 36)
    w = P.tab("dials", "Paging")
    P.find(w, "Slider", "Dot size"):__fire("OnMouseUp", 9)
    assertEqual(NS.db.profile.dials.d2.page.dotSize, 9)
    P.ctx("dials").panel.defaultsOnClick()
    assertEqual(NS.db.profile.dials.d2.page.arrowSize, 24)
end)

test("page dials: [paging] the indicator's background and border rows, their headings, ranges and defaults", function()
    local NS, _, P = open()
    local rows = {}
    for _, r in ipairs(NS.addon.Settings.RowsForPage("dials")) do rows[r.path] = r end
    -- red under: no dotBack/dotBorder rows in settings/SchemaMembers.lua pagingRows
    for path, want in pairs({ ["dial.page.dotBackShow"] = "Show indicator background",
        ["dial.page.dotBackColor"] = "Indicator background", ["dial.page.dotBackPadding"] = "Background padding",
        ["dial.page.dotBorder"] = "Dot border (0 = none)", ["dial.page.dotBorderColor"] = "Dot border color" }) do
        local r = rows[path]
        assertTrue(r ~= nil, path)
        assertEqual(r.label, want, path .. " label")
        assertEqual(r.group, "Paging", path .. " tab")
        assertEqual(r.subgroup, path:find("dotBack", 1, true) and "Indicator background" or "Indicator border",
            path .. " heading")
    end
    assertTrue(rows["dial.page.dotBackShow"].default)
    assertEqual(table.concat({ rows["dial.page.dotBackPadding"].min, rows["dial.page.dotBackPadding"].max,
        rows["dial.page.dotBackPadding"].default }, ","), "0,20,4")
    assertEqual(table.concat({ rows["dial.page.dotBorder"].min, rows["dial.page.dotBorder"].max,
        rows["dial.page.dotBorder"].default }, ","), "0,4,2")
    assertEqual(rows["dial.page.dotBorder"].zeroText, "None")
    assertTrue(rows["dial.page.useClassColorDotBack"] ~= nil and rows["dial.page.useClassColorDotBorder"] ~= nil,
        "each color with its class color")
    local page = NS.db.profile.dials.d2.page
    assertTrue(page.dotBackShow, "a new dial's background is on")
    assertEqual(page.dotBackPadding, 4)
    assertEqual(page.dotBorder, 2)
    local w = P.tab("dials", "Paging")
    assertEqual(#P.all(w, "CheckBox", "Use class color"), 6, "four, then the background's and the border's")
    assertFalse(P.find(w, "Slider", "Background padding").disabled)
    P.find(w, "CheckBox", "Show indicator background"):__fire("OnValueChanged", false)
    assertFalse(NS.db.profile.dials.d2.page.dotBackShow)
    w = P.tab("dials", "Paging")
    -- red under: no disabledIf on the background rows
    assertTrue(P.find(w, "Slider", "Background padding").disabled, "off grays the padding")
    NS.SchemaRuntime.Set("dial.page.dotBorder", 9, "d2")
    assertEqual(NS.db.profile.dials.d2.page.dotBorder, 4, "the border stops at 4")
    P.ctx("dials").panel.defaultsOnClick()
    assertTrue(NS.db.profile.dials.d2.page.dotBackShow)
    assertEqual(NS.db.profile.dials.d2.page.dotBorder, 2)
end)

test("dials page: [wheel] Icon offset moves the icons in or out; 0 is the ring radius", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Icons")   -- dial polish T6: the row moved from Wheel to Icons
    P.find(w, "Slider", "Icon offset (0 = automatic)"):__fire("OnMouseUp", 70)
    assertEqual(NS.db.profile.dials.d2.iconOffset, 70)
    local wedge = NS.Dial.RingWedges("d2", 1)[1]
    local _, _, _, x, y = wedge:GetPoint(1)
    -- red under: drop `at` from DL.Wedge (the icon stays on the radius)
    assertEqual(math.floor(math.sqrt(x * x + y * y) + 0.5), 70)
end)

test("page dials: [polish] the Wheel tab holds the slices' paint, then the Hub and Pointer headings (settings rework P1)", function()
    local NS, _, P = open()
    local order, seen = {}, {}
    for _, row in ipairs(NS.addon.Settings.RowsForPage("dials")) do
        if row.group and not seen[row.group] then seen[row.group] = true order[#order + 1] = row.group end
    end
    -- red under: the dial.hub.* and pointer rows in a Hub group of their own after a Slices group
    local at
    for i, g in ipairs(order) do if g == "Wheel" then at = i end end
    assertTrue(at ~= nil, "a Wheel tab")
    assertEqual(order[at - 1], "Layout and animation", "Wheel follows Layout and animation")
    assertEqual(order[at + 1], "Paging", "and Paging follows Wheel")
    local w = P.tab("dials", "Wheel")
    assertEqual(#P.all(w, "Heading", "Hub"), 1, "the Hub heading")
    assertEqual(#P.all(w, "Heading", "Pointer"), 1, "the Pointer heading")
    assertTrue(P.find(w, "Dropdown", "Hub style") ~= nil and P.find(w, "CheckBox", "Show pointer") ~= nil)
    local function index(wtype, label)
        local target = P.find(w, wtype, label)
        for i, x in ipairs(w) do if x == target then return i end end
    end
    assertTrue(index("ColorPicker", "Slice color") < index("Heading", "Shine"), "the slices' paint first")
    assertTrue(index("Heading", "Shine") < index("Heading", "Hub") and index("Heading", "Hub") < index("Heading", "Pointer"))
    P.find(w, "Slider", "Pointer size"):__fire("OnMouseUp", 30)
    assertEqual(NS.db.profile.dials.d2.slice.pointerSize, 30, "the paths are kept")
    for id in pairs(NS.db.profile.dials) do NS.Library.DeleteSurface("dial", id) end
    P.flush()
    -- red under: no Wheel entry in settings/Dials.lua's Ed.Tabs (renderStyled)
    assertTrue(P.hasText(P.tab("dials", "Wheel"), "No dials yet"), "no dial: Wheel says so")
end)

-- ── labels and icons (dial polish T6) ──────────────────────────────────────────────────────

test("page dials: [polish] tabs read Layout and animation, Wheel, Paging, Text, Icons (settings rework)", function()
    local NS, _, P = open()
    local order, seen = {}, {}
    for _, row in ipairs(NS.addon.Settings.RowsForPage("dials")) do
        if row.group and not seen[row.group] then seen[row.group] = true order[#order + 1] = row.group end
    end
    -- red under: the Slice labels and Group labels tabs apart (item 020, QUI-L19), or the ten-tab
    -- strip before settings rework 2026-12-09 (Layout, Slices, Hub, Paging, Labels, Icons, Animation)
    assertEqual(table.concat(order, ","), "General,Groups,Layout and animation,Wheel,Paging,Text,Icons")
    local w = P.tab("dials", "Text")
    assertTrue(P.find(w, "CheckBox", "Show slice labels") ~= nil, "Text keeps the dial.label rows")
    local show = P.find(w, "CheckBox", "Show group labels")
    assertTrue(show ~= nil, "Show group labels")
    assertEqual(#P.all(w, "Heading", "Group labels"), 1, "the composed Font block under its heading, once")
    assertFalse(P.find(w, "Slider", "Font size").disabled, "on by default: the font block is live")
    show:__fire("OnValueChanged", false)
    assertFalse(NS.db.profile.dials.d2.title.show)
    -- the Text tab draws two Font size sliders: the slice labels' first, then the group labels'
    w = P.tab("dials", "Text")
    -- red under: no disabledIf on the Group labels font rows
    assertTrue(P.all(w, "Slider", "Font size")[2].disabled, "off grays the font block")
    assertTrue(NS.SchemaRuntime.Set("dial.title.show", true, "d2"))
    w = P.tab("dials", "Text")
    P.all(w, "Slider", "Font size")[2]:__fire("OnMouseUp", 20)
    assertEqual(NS.db.profile.dials.d2.title.fontSize, 20, "the size writes dial.title")
    assertEqual(NS.db.profile.dials.d2.label.fontSize, 12, "and leaves the slice labels alone")
    P.ctx("dials").panel.defaultsOnClick()
    assertTrue(NS.db.profile.dials.d2.title.show)
    assertEqual(NS.db.profile.dials.d2.title.fontSize, 16)
end)

test("page dials: [polish] Icon offset is on the Icons tab, not Layout and animation", function()
    local NS, _, P = open()
    local w = P.tab("dials", "Layout and animation")
    -- red under: dial.iconOffset's row left in the Layout and animation group
    assertNil(P.find(w, "Slider", "Icon offset (0 = automatic)"), "not on Layout and animation")
    w = P.tab("dials", "Icons")
    local row = P.find(w, "Slider", "Icon offset (0 = automatic)")
    assertTrue(row ~= nil, "on Icons")
    assertEqual(#P.all(w, "Heading", "Size, offset and crop"), 1, "under Size, offset and crop, its heading once")
    local first
    for _, r in ipairs(NS.addon.Settings.RowsForPage("dials")) do
        if r.group == "Icons" then first = first or r end
    end
    -- item 020 (QUI-L27): Icon size first, then Icon offset beside it
    assertEqual(first.path, "dial.icon.size", "the tab's first row")
    assertEqual(first.subgroup, "Size, offset and crop")
    row:__fire("OnMouseUp", 40)
    assertEqual(NS.db.profile.dials.d2.iconOffset, 40, "the path is kept")
end)

-- ── renames (dial polish T7) ──────────────────────────────────────────────────────────────
test("page dials: [polish] the page is titled Dial", function()
    local NS, m = T.enableAddon()
    -- red under: settings/Dials.lua still registering the page as L["Comms Dial"]
    assertTrue(m.__subcategories["Dial"] ~= nil, "the sidebar reads Dial")
    assertNil(m.__subcategories["Comms Dial"], "no Comms Dial page")
    -- the default member's name is unchanged (a page title only)
    assertEqual(NS.db.profile.dials.d2.name, "Comms Dial")
end)

test("page dials: [shine] the Wheel tab has a Shine heading", function()
    local NS, _, P = open()
    local rows = {}
    for _, r in ipairs(NS.addon.Settings.RowsForPage("dials")) do rows[r.path] = r end
    -- red under: no shine rows in settings/SchemaMembers.lua sliceRows
    for path, want in pairs({ ["dial.slice.shineLook"] = "Shine look", ["dial.slice.shineStrength"] = "Shine strength",
        ["dial.slice.shineTint"] = "Shine tint", ["dial.slice.shineBloomA"] = "Bloom color A",
        ["dial.slice.shineBloomB"] = "Bloom color B" }) do
        local r = rows[path]
        assertTrue(r ~= nil, path)
        assertEqual(r.label, want, path .. " label")
        assertEqual(r.group, "Wheel", path .. " tab")
        assertEqual(r.subgroup, "Shine", path .. " heading")
        assertEqual(r.instance, "dial", path .. ": a dial member row")
    end
    for _, c in ipairs({ "useClassColorShineTint", "useClassColorShineBloomA", "useClassColorShineBloomB" }) do
        assertTrue(rows["dial.slice." .. c] ~= nil, c .. ": each color with its class color")
    end
    local look = rows["dial.slice.shineLook"]
    local ids = {}
    for i, v in ipairs(look.values) do ids[i] = v.value end
    assertEqual(table.concat(ids, ","), "none,gloss,glossfade,orb,frost,fluid,bevel,rim",
        "the eight choices, in order (Gloss fade after Gloss cap, owner 2026-10-21)")
    assertEqual(look.default, "orb", "the owner's look (2026-10-22)")
    local st = rows["dial.slice.shineStrength"]
    assertEqual(table.concat({ st.min, st.max, st.step, st.default }, ","), "0,100,5,85")
    local slice = NS.db.profile.dials.d2.slice
    assertEqual(slice.shineLook, "orb", "a new dial wears the orb")
    assertEqual(slice.shineStrength, 85)
    assertTrue(NS.SchemaRuntime.Set("dial.slice.shineLook", "none", "d2"))
    assertTrue(NS.SchemaRuntime.Set("dial.slice.shineFromSkin", false, "d2"))   -- the stored look draws
    local w = P.tab("dials", "Wheel")
    assertEqual(#P.all(w, "Heading", "Shine"), 1, "Shine drawn once")
    -- red under: no disabledIf on the shine rows
    assertTrue(P.find(w, "Slider", "Shine strength").disabled, "None grays Strength")
    assertTrue(P.find(w, "ColorPicker", "Shine tint").disabled, "and Tint")
    assertNil(P.find(w, "ColorPicker", "Bloom color A"), "the blooms are not drawn at all")
    P.find(w, "Dropdown", "Shine look"):__fire("OnValueChanged", "rim")
    assertEqual(NS.db.profile.dials.d2.slice.shineLook, "rim")
    w = P.tab("dials", "Wheel")
    assertFalse(P.find(w, "Slider", "Shine strength").disabled)
    assertFalse(P.find(w, "ColorPicker", "Shine tint").disabled)
    assertNil(P.find(w, "ColorPicker", "Bloom color A"), "the blooms are Fluid glass's only")
    assertNil(P.find(w, "ColorPicker", "Bloom color B"))
    NS.SchemaRuntime.Set("dial.slice.shineLook", "fluid", "d2")
    w = P.tab("dials", "Wheel")
    assertFalse(P.find(w, "ColorPicker", "Bloom color A").disabled)
    assertFalse(P.find(w, "ColorPicker", "Bloom color B").disabled)
    assertFalse(NS.SchemaRuntime.Set("dial.slice.shineLook", "satin", "d2"), "Satin sheen is not a look")
    NS.SchemaRuntime.Set("dial.slice.shineStrength", 140, "d2")
    assertEqual(NS.db.profile.dials.d2.slice.shineStrength, 100, "Strength stops at 100")
    assertEqual(NS.db.profile.pads.p1.button.shineLook, "glossfade", "the dial's look is its own")
end)
