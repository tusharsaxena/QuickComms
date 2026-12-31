-- tests/test_layout.lua — item 020, the settings layout (QC-LY, 2026-10-24): every page's rows moved,
-- regrouped and relabeled, never a setting changed (tests/test_schema.lua's layout guard pins that).
-- One case per page or tab group: the General page's Behavior and Defaults, the Groups page's band,
-- General, When and What it sends, the Pad page's strip and tabs, and the Dial page's strip and tabs.
-- Driven headlessly through tests/page_helpers.lua.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

local function open(title, select)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return MPLUS end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    P.show(title)
    if select then NS.addon.Settings.Editors.Select(select[1], select[2]) end
    return NS, m, P
end

-- The page's tabs in strip order: each group's first row (the options library's rule).
local function strip(NS, page)
    local order, seen = {}, {}
    for _, row in ipairs(NS.addon.Settings.RowsForPage(page)) do
        if row.group and not seen[row.group] then
            seen[row.group] = true
            order[#order + 1] = row.group
        end
    end
    return table.concat(order, ",")
end

-- A tab's rows as "label [subgroup]", in schema order.
local function rowsOf(NS, page, group)
    local out = {}
    for _, row in ipairs(NS.addon.Settings.RowsForPage(page)) do
        if row.group == group then out[#out + 1] = row end
    end
    return out
end

local function paths(rows)
    local out = {}
    for i, r in ipairs(rows) do out[i] = r.path end
    return table.concat(out, ",")
end

-- The draw index of the first widget of `wtype` labeled `label` (nil type: any).
local function at(P, w, wtype, label)
    local target = P.find(w, wtype, label)
    for i, x in ipairs(w) do
        if x == target then return i end
    end
    return nil
end

local function textAt(w, needle)
    for i, x in ipairs(w) do
        if (x.type == "Label" or x.type == "InteractiveLabel") and x.text and x.text:find(needle, 1, true) then
            return i
        end
    end
    return nil
end

local function row(NS, path) return NS.addon.Settings.Editors.Row(path) end

-- The host tabs a page hands the tabbed renderer (Ed.Tabs' opts.tabs), by key.
local function hostTabs(NS, P, page)
    local H = NS.addon.Settings.Helpers
    local render, seen = H.RenderTabbedSchema, {}
    H.RenderTabbedSchema = function(ctx, key, a, b, opts)
        for _, t in ipairs(opts and opts.tabs or {}) do seen[t.key] = t end
        return render(ctx, key, a, b, opts)
    end
    local ok, err = pcall(P.redraw, page)
    H.RenderTabbedSchema = render
    assert(ok, err)
    return seen
end

-- ── General page ────────────────────────────────────────────────────────────────────────────

test("layout: [general] Behavior reads Sending, then Pads and dials with Role last (QUI-L01, L02; settings rework P6)", function()
    local NS = open("General")
    local rows = rowsOf(NS, "general", "Behavior")
    -- red under: the old order (soloFallback, spamGuard, dropNotes, whyTooltips, lockdownChip, ...)
    -- QFE-F4 adds Role last (this character's); settings rework 2026-12-09 P6 folds its one-row Your
    -- role heading into Pads and dials. QC-3 puts the callout cooldown under the spam guard.
    assertEqual(paths(rows), "behavior.soloFallback,behavior.spamGuard,behavior.calloutCooldown,behavior.sounds,"
        .. "behavior.sound,behavior.soundChannel,behavior.dropNotes,behavior.autoPromote,behavior.lockdownChip,behavior.whyTooltips,"
        .. "behavior.calloutTooltips,role")
    for i = 1, 7 do assertEqual(rows[i].subgroup, "Sending", rows[i].path) end
    -- red under: Role back under its own Your role heading
    for i = 8, 12 do assertEqual(rows[i].subgroup, "Pads and dials", rows[i].path) end
    assertEqual(row(NS, "behavior.autoPromote").label, "Put instance-specific groups first")
    assertEqual(row(NS, "behavior.whyTooltips").label, "Explain why groups show (tooltips)")
    assertEqual(row(NS, "behavior.lockdownChip").label, "Show the LOCKDOWN tag")
end)

test("layout: [general] the header Defaults carries the library's Reset all settings tooltip (QUI-L-new2)", function()
    local NS, _, P = open("General")
    local H = NS.addon.Settings.Helpers
    -- red under: the host's own "Reset every %s setting to its default." lead
    assertEqual(P.ctx("general").panel.defaultsTooltip, H.ResetAllTooltip(H.KEYBINDS_UNCHANGED))
end)

-- ── Groups page ─────────────────────────────────────────────────────────────────────────────

local function groupsPage()
    local NS, m, P = open("Groups")
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    NS.addon.Settings.Editors.Select("group", gid)
    return NS, m, P, gid
end

test("layout: [groups] the band is one row: picker, New group and Preview while editing (QUI-L34)", function()
    local NS, _, P = groupsPage()
    P.redraw("groups")
    local band = P.ctx("groups").qcBand
    local H = NS.addon.Settings.Helpers
    -- red under: G.BAND_H = 72 (two rows)
    assertEqual(NS.addon.Settings.Groups.BAND_H, H.BANNER_H, "the one-row height Pad and Dial use")
    local sum = (band.picker.relativeWidth or 0) + (band.action.relativeWidth or 0) + (band.toggle.relativeWidth or 0)
    assertTrue(sum <= 1.0001, "the three fit one Flow row: " .. sum)
    assertEqual(band.toggle.labelText, "Preview while editing")
end)

test("layout: [groups] General: Name | Enable this group, the icon, Parent group, Duplicate | Delete group, then Restore (QUI-L04, L05, L-new3)", function()
    local _, _, P = groupsPage()
    local w = P.redraw("groups")
    local name, enable = at(P, w, "EditBox", "Name"), at(P, w, "CheckBox", "Enable this group")
    local icon, parent = at(P, w, "Button", "Choose icon…"), at(P, w, "Dropdown", "Parent group")
    local dup, del = at(P, w, "Button", "Duplicate group"), at(P, w, "Button", "Delete group…")
    local hint = textAt(w, "Adds back the built-in groups and callouts you deleted. Changes nothing you have.")
    local restore = at(P, w, "Button", "Restore built-in groups")
    assertTrue(name and enable and icon and parent and dup and del and hint and restore, "every control drawn")
    assertTrue(name < enable and enable < icon and icon < parent and parent < dup and dup < del, "identity, then placement, then acts")
    assertTrue(del < hint and hint < restore, "the hint above the button it describes")
    -- red under: Inherit when conditions left beside Parent group (QUI-L03)
    assertNil(P.find(w, "CheckBox", "Inherit when conditions"), "Inherit is on When now")
    assertNil(P.find(w, "Button", "Delete"), "the delete names its object")
end)

test("layout: [groups] When opens with Inherit when conditions, above the hint, grayed with no parent (QUI-L03)", function()
    local NS, _, P = groupsPage()
    local w = P.tab("groups", "When")
    local cb = at(P, w, "CheckBox", "Inherit when conditions")
    local hint = textAt(w, "Every condition you set must match.")
    assertTrue(cb ~= nil and hint ~= nil and cb < hint, "Inherit sits above the gray hint")
    assertTrue(w[cb].disabled, "no parent: nothing to inherit")
    assertEqual(row(NS, "group.inheritWhen").group, "When")
    assertTrue(row(NS, "group.inheritWhen").tooltip:find("Needs Parent group (Groups > General).", 1, true) ~= nil)
    assertEqual(strip(NS, "groups"), "General,When", "the schema strip (Callouts and the listing are host tabs)")
end)

test("layout: [groups] an inheriting group's When says untick Inherit above (QUI-L03)", function()
    local NS, _, P, gid = groupsPage()
    local top = NS.Library.CreateGroup({ name = "Raid night" })
    NS.SchemaRuntime.Set("group.parent", top, gid)
    local w = P.tab("groups", "When")
    assertTrue(P.hasText(w, "Uses Raid night's conditions. Untick Inherit when conditions above to set this group's own."))
    assertFalse(w[at(P, w, "CheckBox", "Inherit when conditions")].disabled)
end)

test("layout: [groups] the listing tab is What it sends, and Defaults names what it keeps (QUI-L06, L08)", function()
    local NS, _, P = groupsPage()
    local tip = P.ctx("groups").panel.defaultsTooltip
    -- red under: the stale "stop it opening the dial"
    assertEqual(tip, "Turn the selected group back on, turn Inherit when conditions back on, and turn Preview while editing back on. Its name, icon, parent, callouts and own When are kept.")
    -- red under: the tab labeled Preview
    assertEqual(hostTabs(NS, P, "groups").preview.label, "What it sends")
end)

-- ── Pad page ────────────────────────────────────────────────────────────────────────────────

test("layout: [pads] the strip runs outside in: Window, Header, Section titles, Buttons, Icons (QUI-L09, L10)", function()
    local NS = open("Pad", { "pad", "p1" })
    -- red under: the header rows left ahead of the window rows in windowRows()
    assertEqual(strip(NS, "pads"), "General,Groups,Layout,Window,Header,Section titles,Buttons,Icons")
    assertEqual(row(NS, "pad.section.height").label, "Section title height (px, 0 = automatic)")
end)

test("layout: [pads] General: Enable this pad, Faded opacity, Unlock all pads (QUI-L-new1, L-new3, L15)", function()
    local _, _, P = open("Pad", { "pad", "p1" })
    local w = P.tab("pads", "General")
    assertTrue(P.find(w, "CheckBox", "Enable this pad") ~= nil)
    assertTrue(P.find(w, "Slider", "Faded opacity") ~= nil)
    local lock = P.find(w, "Button", "Unlock all pads") or P.find(w, "Button", "Lock all pads")
    assertTrue(lock ~= nil, "the master lock says it moves every pad")
end)

test("layout: [pads] Groups draws Add group above the hint and the list (QUI-L07)", function()
    local NS, _, P = open("Pad", { "pad", "p1" })
    local w = P.tab("pads", "Groups")
    local add, hint = at(P, w, "Dropdown", "Add group"), textAt(w, "Higher groups come first on the pad.")
    assertTrue(add ~= nil and hint ~= nil and add < hint, "the add control above the list")
    assertTrue(add > at(P, w, "Dropdown", "Show groups as"))
    NS.db.profile.pads.p1.groups = {}
    w = P.tab("pads", "Groups")
    assertTrue(P.hasText(w, "This pad lists no group. Add one above."))
end)

test("layout: [pads] Layout names Pad scale and Button spacing (QUI-L36)", function()
    local NS, _, P = open("Pad", { "pad", "p1" })
    local w = P.tab("pads", "Layout")
    assertTrue(P.find(w, "Slider", "Pad scale") ~= nil and P.find(w, "Slider", "Button spacing (px)") ~= nil)
    assertEqual(row(NS, "pad.layout.scale").desc, "Scales this pad.")
    assertEqual(row(NS, "pad.layout.scale").tooltip, "Scales this pad. Multiplied by Master scale on the General page > Master controls.")
end)

test("layout: [pads] Buttons runs Size, Font, Background, Border, Button glow, Shine (QUI-L12, L13)", function()
    local NS, _, P = open("Pad", { "pad", "p1" })
    local order, seen = {}, {}
    for _, r in ipairs(rowsOf(NS, "pads", "Buttons")) do
        if not seen[r.subgroup] then seen[r.subgroup] = true order[#order + 1] = r.subgroup end
    end
    assertEqual(table.concat(order, ","), "Size,Font,Background,Border,Button glow,Shine")
    assertEqual(row(NS, "pad.button.glowType").desc, "How the glow looks. Drawn at the default knobs on Pad > Icons.")
    for _, tab in ipairs({ "Window", "Header", "Section titles", "Buttons" }) do
        local w = P.tab("pads", tab)
        assertTrue(P.find(w, "ColorPicker", "Background color") ~= nil, tab .. " labels its swatch Background color")
    end
end)

test("layout: [pads] Icons folds the glow offsets under Icon glow (QUI-L13, L14)", function()
    local _, _, P = open("Pad", { "pad", "p1" })
    local w = P.tab("pads", "Icons")
    assertEqual(#P.all(w, "Heading", "Icon glow"), 1)
    assertEqual(#P.all(w, "Heading", "Offset"), 0, "no separate Offset heading")
    assertEqual(#P.all(w, "Heading", "Size and crop"), 1, "the pad keeps Size and crop")
    assertTrue(at(P, w, "Slider", "Glow X offset (px)") > at(P, w, "Heading", "Icon glow"))
end)

test("layout: [pads] the Defaults tooltip names every tab it resets, in strip order (QUI-L18; settings rework D-8)", function()
    local _, _, P = open("Pad", { "pad", "p1" })
    -- red under: header and section titles listed ahead of window, against the strip
    assertEqual(P.ctx("pads").panel.defaultsTooltip, "Put the selected pad's visibility, groups-as, layout, window, header, section titles, buttons and icons back to their defaults, and turn it on. Its name, groups and position are kept.")
end)

test("layout: the Defaults tooltips are real locale rows, not the key falling through (#13)", function()
    local NS, _, P = open("Pad", { "pad", "p1" })
    local pad = P.ctx("pads").panel.defaultsTooltip
    assertEqual(rawget(NS.L, pad), pad)
    local _, _, D = open("Dial", { "dial", "d2" })
    local dial = D.ctx("dials").panel.defaultsTooltip
    assertEqual(rawget(NS.L, dial), dial)
end)

-- ── Dial page ───────────────────────────────────────────────────────────────────────────────

test("layout: [dials] the strip: eight tabs, Layout and animation, Wheel, Text, and Ring map (settings rework P1, P2, P4)", function()
    local NS, _, P = open("Dial", { "dial", "d2" })
    -- red under: the ten-tab strip (Layout, Slices, Hub, Paging, Labels, Icons, Animation), over
    -- options-ui-§13's eight-label ceiling
    assertEqual(strip(NS, "dials"), "General,Groups,Layout and animation,Wheel,Paging,Text,Icons")
    assertEqual(hostTabs(NS, P, "dials").preview.label, "Ring map")
    local keys = {}
    for k in pairs(hostTabs(NS, P, "dials")) do keys[#keys + 1] = k end
    table.sort(keys)
    assertEqual(table.concat(keys, ","), "General,Groups,Icons,Layout and animation,Paging,Text,Wheel,preview")
    assertEqual(P.ctx("dials").panel.defaultsTooltip, "Put the selected dial's groups-as, layout and animation, wheel, paging, text with the tooltip placement, and icons back to their defaults, and turn it on. Its name, groups, position and key are kept.")
end)

test("layout: [dials] General: Enable this dial, then the key line (QUI-L29, L-new3)", function()
    local _, _, P = open("Dial", { "dial", "d2" })
    local w = P.tab("dials", "General")
    local enable = at(P, w, "CheckBox", "Enable this dial")
    local line = textAt(w, "Set this dial's key on the General page > Keybindings. A dial's key follows its place in the dial order.")
    assertTrue(enable ~= nil and line ~= nil and enable < line and line < at(P, w, "Button", "Delete dial…"))
    assertEqual(#P.all(w, "Keybinding"), 0, "no key box here")
end)

test("layout: [dials] Groups draws Add group above the hint (QUI-L07)", function()
    local NS, _, P = open("Dial", { "dial", "d2" })
    local w = P.tab("dials", "Groups")
    local add, hint = at(P, w, "Dropdown", "Add group"), textAt(w, "Higher groups come first on the dial.")
    assertTrue(add ~= nil and hint ~= nil and add < hint)
    NS.db.profile.dials.d2.groups = {}
    assertTrue(P.hasText(P.tab("dials", "Groups"), "This dial lists no group. Add one above."))
end)

test("layout: [dials] Layout and animation: Shape and size, Position with Open at, then Open and Close (QUI-L21, L35; settings rework P2, P3)", function()
    local NS, _, P = open("Dial", { "dial", "d2" })
    assertEqual(paths(rowsOf(NS, "dials", "Layout and animation")), "dial.slices,dial.radius,dial.slice.gap,dial.openAt,dial.point,"
        .. "dial.anim.openStyle,dial.anim.openDuration,dial.anim.openDirection,"
        .. "dial.anim.closeStyle,dial.anim.closeDuration,dial.anim.closeDirection")
    for _, path in ipairs({ "dial.slices", "dial.radius", "dial.slice.gap" }) do
        assertEqual(row(NS, path).subgroup, "Shape and size", path)
    end
    local w = P.tab("dials", "Layout and animation")
    local shape = at(P, w, "Heading", "Shape and size")
    local slices, gap = at(P, w, "Dropdown", "Slices per ring"), at(P, w, "Slider", "Slice spacing (px)")
    local pos, openAt = at(P, w, "Heading", "Position"), at(P, w, "Dropdown", "Open at")
    local reset, openH, closeH = at(P, w, "Button", "Reset this dial's position"), at(P, w, "Heading", "Open"), at(P, w, "Heading", "Close")
    assertTrue(shape and slices and gap and pos and openAt and reset and openH and closeH, "every control drawn")
    -- red under: X and Y appended after Close, so Position comes back and draws its heading twice
    assertTrue(shape < slices and slices < gap and gap < pos and pos < openAt and openAt < at(P, w, "EditBox", "X offset (px)"))
    assertTrue(at(P, w, "EditBox", "Y offset (px)") < reset and reset < openH and openH < closeH, "Reset under Y, then Open, then Close")
    assertEqual(#P.all(w, "Heading", "Position"), 1, "Position drawn once")
    assertTrue(row(NS, "dial.slices").desc:find("wedge", 1, true) == nil, "one word: slice")
end)

test("layout: [dials] Wheel: one Slices heading, then Shine, then the hub (QUI-L23; settings rework P1)", function()
    local NS, _, P = open("Dial", { "dial", "d2" })
    local w = P.tab("dials", "Wheel")
    -- red under: the old Colors heading, ambiguous beside the hub's colors
    assertEqual(#P.all(w, "Heading", "Slices"), 1)
    for _, gone in ipairs({ "Colors", "Background", "Highlight", "Gap" }) do assertEqual(#P.all(w, "Heading", gone), 0, gone) end
    assertTrue(at(P, w, "ColorPicker", "Slice color") < at(P, w, "ColorPicker", "Highlight color"))
    assertTrue(at(P, w, "ColorPicker", "Highlight color") < at(P, w, "Heading", "Shine"))
    assertTrue(at(P, w, "Heading", "Shine") < at(P, w, "Heading", "Hub"))
    local order, seen = {}, {}
    for _, r in ipairs(rowsOf(NS, "dials", "Wheel")) do
        if not seen[r.subgroup] then seen[r.subgroup] = true order[#order + 1] = r.subgroup end
    end
    assertEqual(table.concat(order, ","), "Slices,Shine,Hub,Hub border,Hub circle,Pointer")
end)

test("layout: [dials] Wheel's hub: Hub, Hub border, Hub circle, Pointer, each size beside its color (QUI-L24)", function()
    local NS = open("Dial", { "dial", "d2" })
    local got, hub = {}, { Hub = true, ["Hub border"] = true, ["Hub circle"] = true, Pointer = true }
    for _, r in ipairs(rowsOf(NS, "dials", "Wheel")) do
        if hub[r.subgroup] then
            got[#got + 1] = r.path:match("[^.]+$") .. "@" .. r.subgroup
        end
    end
    assertEqual(table.concat(got, ","), "style@Hub,size@Hub,background@Hub,useClassColorBackground@Hub,backgroundFromSkin@Hub,"
        .. "borderSize@Hub border,borderColor@Hub border,useClassColorBorder@Hub border,borderColorFromSkin@Hub border,"
        .. "circleSize@Hub circle,lineWidth@Hub circle,circleColor@Hub circle,useClassColorCircle@Hub circle,circleColorFromSkin@Hub circle,"
        .. "pointerShow@Pointer,pointerSize@Pointer,pointerOffset@Pointer,pointerColor@Pointer,useClassColorPointer@Pointer,pointerColorFromSkin@Pointer")
end)

test("layout: [dials] Paging: Page row, Arrows, Page indicator, Indicator border, Indicator background (QUI-L25, L26)", function()
    local NS = open("Dial", { "dial", "d2" })
    local got = {}
    for _, r in ipairs(rowsOf(NS, "dials", "Paging")) do got[#got + 1] = r.path:match("[^.]+$") .. "@" .. r.subgroup end
    assertEqual(table.concat(got, ","), "offset@Page row,arrowSize@Arrows,arrowGap@Arrows,arrowColor@Arrows,"
        .. "useClassColorArrow@Arrows,arrowColorFromSkin@Arrows,plateColor@Arrows,useClassColorPlate@Arrows,plateColorFromSkin@Arrows,"
        .. "dotSize@Page indicator,pillWidth@Page indicator,dotGap@Page indicator,currentColor@Page indicator,"
        .. "useClassColorCurrent@Page indicator,currentColorFromSkin@Page indicator,dotColor@Page indicator,useClassColorDot@Page indicator,dotColorFromSkin@Page indicator,"
        .. "dotBorder@Indicator border,dotBorderColor@Indicator border,useClassColorDotBorder@Indicator border,dotBorderColorFromSkin@Indicator border,"
        .. "dotBackShow@Indicator background,dotBackPadding@Indicator background,dotBackColor@Indicator background,"
        .. "useClassColorDotBack@Indicator background,dotBackColorFromSkin@Indicator background")
    assertEqual(row(NS, "dial.page.offset").label, "Distance below labels (px)")
    assertFalse(row(NS, "dial.page.dotBackPadding").startsLine == true, "padding pairs with its toggle")
end)

test("layout: [dials] Text: Slice labels, Group labels, then Tooltip (QUI-L19; settings rework P4)", function()
    local NS, _, P = open("Dial", { "dial", "d2" })
    local got, seen = {}, {}
    for _, r in ipairs(rowsOf(NS, "dials", "Text")) do
        if not seen[r.subgroup] then seen[r.subgroup] = true got[#got + 1] = r.subgroup end
    end
    assertEqual(table.concat(got, ","), "Slice labels,Group labels,Tooltip")
    local w = P.tab("dials", "Text")
    assertTrue(at(P, w, "CheckBox", "Show slice labels") < at(P, w, "CheckBox", "Show group labels"))
    assertTrue(at(P, w, "CheckBox", "Show group labels") < at(P, w, "Dropdown", "Tooltip side"))
    assertEqual(#P.all(w, "Heading", "Font"), 0, "each font block sits under its labels' heading")
end)

test("layout: [dials] Icons: Size, offset and crop holds Icon size | Icon offset, then Zoom (QUI-L27)", function()
    local NS, _, P = open("Dial", { "dial", "d2" })
    local rows = rowsOf(NS, "dials", "Icons")
    assertEqual(rows[1].path .. "," .. rows[2].path .. "," .. rows[3].path, "dial.icon.size,dial.iconOffset,dial.icon.zoom")
    for i = 1, 3 do assertEqual(rows[i].subgroup, "Size, offset and crop", rows[i].path) end
    local w = P.tab("dials", "Icons")
    assertEqual(#P.all(w, "Heading", "Icon glow"), 1)
    assertTrue(row(NS, "dial.icon.size").desc:find("wedge", 1, true) == nil, "one word: slice")
end)

-- ── the Position block (LibKa0s#59, QC-ADOPT): pinned on the hand-built block before it moved ─────

-- The block as the player meets it, heading to Reset: "type:label", up to the next heading (the
-- Dial's Open, settings rework 2026-12-09).
local function positionBlock(w)
    local out, on = {}, false
    for _, x in ipairs(w) do
        if x.type == "Heading" then
            if on then break end
            on = x.text == "Position"
        end
        if on and x.type ~= "SimpleGroup" and x.type ~= "Label" then
            out[#out + 1] = x.type .. ":" .. tostring(x.labelText or x.text)
        end
    end
    return table.concat(out, ",")
end

local function tipOf(m, widget)
    widget:__fire("OnEnter")
    local out = {}
    for i, line in ipairs(m.GameTooltip.__lines) do out[i] = line[1] end
    return table.concat(out, "|")
end

test("layout: [position] the pad's block is typed boxes under one heading, with their tooltip and Reset", function()
    local _, m, P = open("Pad", { "pad", "p1" })
    local w = P.tab("pads", "Layout")
    assertEqual(positionBlock(w), "Heading:Position,EditBox:X offset (px),EditBox:Y offset (px),Button:Reset this pad's position")
    assertEqual(#P.all(w, "Heading", "Position"), 1, "one heading")
    local x, y = P.find(w, "EditBox", "X offset (px)"), P.find(w, "EditBox", "Y offset (px)")
    assertEqual(x.text, "0")
    assertEqual(y.text, "-150")
    assertEqual(x.relativeWidth, 0.5)
    assertEqual(y.relativeWidth, 0.5)
    assertEqual(tipOf(m, y), "Y offset (px)|Pixels from the pad's anchor. Press Enter or click Save to store it. Default: -150 px.",
        "the default is where Reset puts the pad (LibKa0s#168), not the composer's 0")
end)

test("layout: [position] the dial's block holds Open at, then the boxes, with their tooltip and Reset", function()
    local _, m, P = open("Dial", { "dial", "d2" })
    local w = P.tab("dials", "Layout and animation")
    assertEqual(positionBlock(w),
        "Heading:Position,Dropdown:Open at,EditBox:X offset (px),EditBox:Y offset (px),Button:Reset this dial's position")
    assertEqual(#P.all(w, "Heading", "Position"), 1, "one heading")
    local x = P.find(w, "EditBox", "X offset (px)")
    assertEqual(x.text, "0")
    assertEqual(x.relativeWidth, 0.5)
    assertEqual(tipOf(m, x), "X offset (px)|Pixels from the middle of the screen. Press Enter or click Save to store it. Default: 0 px.")
end)

test("layout: [position] the box follows the stored point on a refresh", function()
    local NS, _, P = open("Pad", { "pad", "p1" })
    local x = P.find(P.tab("pads", "Layout"), "EditBox", "X offset (px)")
    assertTrue(NS.SchemaRuntime.Set("pad.point", { "CENTER", "CENTER", 77, -150 }, "p1"))
    NS.addon.Settings.Helpers.RefreshScalars()
    assertEqual(x.text, "77", "the box follows the stored point on any refresh")
end)

test("layout: [position] both blocks come from the library's composer", function()
    local NS, _, P = open("Pad", { "pad", "p1" })
    local H, calls = NS.addon.Settings.Helpers, {}
    local compose = H.PositionBlock
    H.PositionBlock = function(spec)
        calls[#calls + 1] = spec.page .. ":" .. spec.subgroup
        return compose(spec)
    end
    P.tab("pads", "Layout")
    P.show("Dial")
    P.tab("dials", "Layout and animation")
    H.PositionBlock = compose
    -- red under: the hand-built offset boxes
    assertEqual(table.concat(calls, ","), "pads:Position,dials:Position")
end)

-- ── Auto-thank page (CA-M4-14, spec §9 Settings page) ───────────────────────────────────────

local function labels(P, widgets)
    local out = {}
    for _, w in ipairs(P.all(widgets, "CheckBox")) do out[#out + 1] = w.labelText or w.text end
    return table.concat(out, ",")
end

test("layout: [autothank] the page's tabs are General and Filter, with a Defaults that keeps the position (settings rework P5)", function()
    local NS, _, P = open("Auto-thank")
    -- red under: no Auto-thank page registered by settings/AutoThank.lua
    assertTrue(P.ctx("autothank") ~= nil, "the page")
    -- red under: the three-tab strip (General, Where, Filter) with a one-row Filter tab
    assertEqual(strip(NS, "autothank"), "General,Filter")
    assertEqual(paths(rowsOf(NS, "autothank", "General")), "thank.enabled,thank.send,thank.text,"
        .. "thank.duration,thank.scale,thank.sound,thank.position")
    assertEqual(P.ctx("autothank").panel.defaultsTooltip,
        "Put auto-thank's settings back to their defaults. The toast's position is kept.")
    local w = P.tab("autothank", "General")
    assertTrue(P.find(w, "CheckBox", "Enable auto-thank") ~= nil, "General draws Enable auto-thank")
    assertTrue(P.find(w, nil, "Thank button sends") ~= nil)
    assertNil(P.find(w, nil, "Toast position"), "the position is the toast's drag, never a widget")
end)

test("layout: [autothank] Filter's Where draws one check box per content kind this client offers", function()
    local NS, _, P = open("Auto-thank")
    local w = P.tab("autothank", "Filter")
    assertEqual(labels(P, w), "World,Dungeon,M+,Raid,Delve,Scenario,Battleground,Arena,Housing,Raid buffs only")
    NS.GameIds.UseClient("forever")
    w = P.tab("autothank", "Filter")
    -- red under: a Where row drawn for a kind in NS.GameIds.HIDDEN_CONTENT
    assertEqual(labels(P, w), "World,Dungeon,Raid,Battleground,Raid buffs only", "WoW Forever's kinds")
    NS.GameIds.UseClient("retail")
    local box = P.find(P.tab("autothank", "Filter"), "CheckBox", "Dungeon")
    box:__fire("OnValueChanged", true)
    assertTrue(NS.db.profile.thank.content.dungeon == true, "a tick writes the kind")
end)

test("layout: [autothank] Filter's raid-buffs-only toggle is hidden on a client with no raid-buff ids (FRB)", function()
    local NS, _, P = open("Auto-thank")
    assertTrue(P.find(P.tab("autothank", "Filter"), "CheckBox", "Raid buffs only") ~= nil)
    assertEqual(strip(NS, "autothank"), "General,Filter")
    NS.GameIds.UseClient("forever")
    assertTrue(next(NS.GameIds.THANK_RAID_BUFFS) ~= nil, "WoW Forever's ids are derived, so it keeps the toggle")
    assertTrue(P.find(P.tab("autothank", "Filter"), "CheckBox", "Raid buffs only") ~= nil)
    NS.GameIds.THANK_RAID_BUFFS = {}
    local w = P.redraw("autothank")
    -- red under: the toggle drawn over an empty allowlist, which would toast nothing
    assertNil(P.find(w, "CheckBox", "Raid buffs only"))
    assertTrue(P.find(w, "Dropdown", "Mute") ~= nil, "Mute stays, so the Filter tab still draws a row")
    assertEqual(strip(NS, "autothank"), "General,Filter")
    assertTrue(NS.SchemaRuntime.FindRow("thank.raidBuffsOnly").skipRender == true)
    NS.GameIds.UseClient("retail")
    assertFalse(NS.SchemaRuntime.FindRow("thank.raidBuffsOnly").skipRender == true)
end)

test("layout: [autothank] Filter runs Where, then Casters and buffs with Mute and Raid buffs only (settings rework P5)", function()
    local NS, _, P = open("Auto-thank")
    local order, seen = {}, {}
    for _, r in ipairs(rowsOf(NS, "autothank", "Filter")) do
        if not seen[r.subgroup] then seen[r.subgroup] = true order[#order + 1] = r.subgroup end
    end
    -- red under: Mute on General, or a Buffs heading that mislabels who cast the buff
    assertEqual(table.concat(order, ","), "Where,Casters and buffs")
    assertEqual(row(NS, "thank.mute").group, "Filter")
    assertEqual(row(NS, "thank.mute").subgroup, "Casters and buffs")
    local w = P.tab("autothank", "Filter")
    local where, casters = at(P, w, "Heading", "Where"), at(P, w, "Heading", "Casters and buffs")
    local mute, raid = at(P, w, "Dropdown", "Mute"), at(P, w, "CheckBox", "Raid buffs only")
    assertTrue(where and casters and mute and raid, "every control drawn")
    assertTrue(where < at(P, w, "CheckBox", "World") and at(P, w, "CheckBox", "Housing") < casters)
    assertTrue(casters < mute and mute < raid)
    assertEqual(#P.all(w, "Heading", "Where"), 1, "Where drawn once")
    assertEqual(#P.all(w, "Heading", "Casters and buffs"), 1, "Casters and buffs drawn once")
end)

test("layout: [pads] Layout: a Shape and size heading over the six shape rows, then Position (settings rework P3)", function()
    local NS, _, P = open("Pad", { "pad", "p1" })
    for _, leaf in ipairs({ "orientation", "columns", "growth", "style", "scale", "spacing" }) do
        assertEqual(row(NS, "pad.layout." .. leaf).subgroup, "Shape and size", leaf)
    end
    local w = P.tab("pads", "Layout")
    local shape, orient, pos = at(P, w, "Heading", "Shape and size"), at(P, w, "Dropdown", "Orientation"), at(P, w, "Heading", "Position")
    -- red under: the six shape rows leading the tab unheaded (options-ui-§7)
    assertTrue(shape and orient and pos and shape < orient and orient < pos)
    assertTrue(at(P, w, "Slider", "Button spacing (px)") < pos)
end)

-- ── kept tab bodies (LibKa0s#160, OptionsTabbed 5; owner ruling R17) ─────────────────────────
-- The schema-only pages keep the body of a tab the player leaves: a click back (a view switch, the
-- library's SelectTab or tab button) re-shows the same widgets with their values re-read, and a
-- profile change re-shows the tab on screen. The editor pages keep one body a tab a member since
-- FU-QC-LISTS (Editors.lua, KEPT TABS; the cases at the end of this file).

local function settled(P)
    P.flush()   -- a first visit's rest is stepped (OptionsTabbed 5); a body still stepping is never kept
end

-- The live (never released) widget of `wtype` labeled `label`, wherever it was made.
local function live(m, P, wtype, label)
    local all = {}
    for _, w in ipairs(m.LibStub("AceGUI-3.0").__created) do
        if not w.__released then all[#all + 1] = w end
    end
    return P.find(all, wtype, label)
end

test("layout: [autothank] kept tabs: a click back onto General re-shows its body, built nothing (LibKa0s#160)", function()
    local NS, m, P = open("Auto-thank")
    local H = NS.addon.Settings.Helpers
    settled(P)
    assertEqual(P.ctx("autothank").activeTab, "General", "the page opens on General")
    local enable = live(m, P, "CheckBox", "Enable auto-thank")
    assertTrue(enable ~= nil, "General draws Enable auto-thank")
    P.during(function() H.SelectTab("autothank", "Filter") end)
    settled(P)
    NS.db.profile.thank.enabled = not NS.db.profile.thank.enabled
    local want = NS.db.profile.thank.enabled
    local back = P.during(function() H.SelectTab("autothank", "General") end)
    -- red under: no `keep` on the page's render, which builds General anew on every click back
    assertNil(P.find(back, "CheckBox", "Enable auto-thank"), "no new Enable auto-thank box")
    assertFalse(enable.__released == true, "the kept box was never released")
    assertEqual(enable.value, want, "its refresher re-read the value")
end)

test("layout: [autothank] kept tabs: a profile change re-shows the tab on screen with the new profile's values (LibKa0s#160)", function()
    local NS, m, P = open("Auto-thank")
    settled(P)
    assertEqual(P.ctx("autothank").activeTab, "General", "the page opens on General")
    local enable = live(m, P, "CheckBox", "Enable auto-thank")
    assertTrue(enable ~= nil, "General draws Enable auto-thank")
    local db = NS.addon.db
    local start = db:GetCurrentProfile()
    db:SetProfile("QC kept-body probe")
    db.profile.thank.enabled = not db.profile.thank.enabled
    local want = db.profile.thank.enabled
    db:SetProfile(start)
    settled(P)
    local made = P.during(function()
        db:SetProfile("QC kept-body probe")
        settled(P)
    end)
    -- red under: Editors.RequestRefresh refreshing the page outside a view switch, which lets the
    -- kept body go and builds the tab on screen anew
    assertNil(P.find(made, "CheckBox", "Enable auto-thank"), "no new Enable auto-thank box")
    assertFalse(enable.__released == true, "the box on screen was kept")
    assertEqual(enable.value, want, "it reads the profile switched to")
    db:SetProfile(start)
end)

test("layout: [general] kept tabs: a click back onto the first tab re-shows its body, built nothing (LibKa0s#160)", function()
    local NS, _, P = open("General")
    local H = NS.addon.Settings.Helpers
    local ctx = P.ctx("general")
    settled(P)
    local first = ctx.activeTab
    assertTrue(first ~= nil, "a tab is active")
    P.during(function() H.SelectTab("general", "Appearance") end)
    settled(P)
    assertEqual(ctx.activeTab, "Appearance")
    local back = P.during(function() H.SelectTab("general", first) end)
    -- red under: no `keep` on the General page's render
    assertTrue(#back < 3, "the first tab was re-shown, not built: made " .. #back)
end)

-- ── the editor pages' kept bodies (FU-QC-LISTS; LibKa0s OptionsTabbed 6, the owner's C6) ─────────
-- The Groups, Pad and Dial pages keep one body a tab a member: a tab click and the band's picker are
-- view switches that re-show a body already drawn, its pooled list carried with it (O.KeepOwn) and
-- its later rows recorded into it (O.KeepDefer); a library write, a profile change and a skin switch
-- build anew.

local function calloutGroup(NS, name, n)
    local gid = NS.Library.CreateGroup({ name = name })
    for i = 1, n do
        NS.Library.CreateCalloutIn(gid, { name = name .. " C" .. i, text = "Line " .. i, channel = "party" })
    end
    return gid
end

-- Whether `made` (the widgets a click made) holds any of a tab body's: the band above the strip is
-- drawn on every render, a body is Labels, rows and the rest.
local function bodyMade(P, made)
    local n = 0
    for _, w in ipairs(made) do
        if w.type == "Label" or w.type == "InteractiveLabel" or w.type == "Heading" or w.type == "Icon" then n = n + 1 end
    end
    return n + #P.all(made, "Button", "Add callout") + #P.all(made, "Dropdown", "Add group")
end

-- Pick `gid` on the Groups page as the band's picker does (a view refresh), and let it land.
local function pickGroup(NS, P, gid)
    local Ed = NS.addon.Settings.Editors
    Ed.Select("group", gid)
    Ed.RequestRefresh(true)
    settled(P)
end

test("layout: [FU-QC-LISTS] a click back onto Callouts re-shows its body and its pooled list: nothing made, its rows bound and dragging", function()
    local NS, _, P = open("Groups")
    local H = NS.addon.Settings.Helpers
    local gid = calloutGroup(NS, "Kept", 3)
    pickGroup(NS, P, gid)
    P.during(function() H.SelectTab("groups", "callouts") end)
    settled(P)
    local ctx = P.ctx("groups")
    local rl = ctx.qcPool
    assertTrue(rl ~= nil, "the Callouts list is a pooled list")
    local label = rl:RowFor(1).qcParts.label
    H.SelectTab("groups", "General")
    settled(P)
    local back = P.during(function() H.SelectTab("groups", "callouts") end)
    -- red under: no `keep` on the Groups page (the tab is built anew on every click back)
    assertEqual(bodyMade(P, back), 0, "the body was re-shown, not built")
    assertTrue(ctx.qcPool == rl, "the same list, carried by the body (O.KeepOwn)")
    assertFalse(label.__released == true, "its rows kept their widgets")
    assertEqual(rl:Stats().count, 3, "bound again on the re-show")
    assertTrue(rl:RowFor(1).handle:IsShown(), "the handle is still there")
    rl.opts.onMove(1, 3)
    local order = NS.db.profile.groups[gid].callouts
    assertEqual(NS.Library.Callout(order[3]).name, "Kept C1", "a drag on the re-shown list moves the callout")
end)

test("layout: [FU-QC-LISTS] the picker keeps one body a group; a library write lets them go and builds anew", function()
    local NS, _, P = open("Groups")
    local H = NS.addon.Settings.Helpers
    local a, b = calloutGroup(NS, "Alpha", 2), calloutGroup(NS, "Beta", 2)
    pickGroup(NS, P, a)
    H.SelectTab("groups", "callouts")
    settled(P)
    local ctx = P.ctx("groups")
    local alpha = ctx.qcPool
    local hold = alpha:RowFor(1).qcParts.hold
    pickGroup(NS, P, b)
    assertTrue(ctx.qcPool ~= alpha, "Beta's body has its own list")
    local back = P.during(function() pickGroup(NS, P, a) end)
    -- red under: Ed.RequestRefresh(true) refreshing outside a view switch (Alpha's body let go)
    assertNil(P.find(back, "Label", "Alpha C1"), "Alpha's body was re-shown, its rows not drawn again")
    assertTrue(ctx.qcPool == alpha, "with its own list")
    NS.Library.CreateCalloutIn(a, { name = "Alpha C3", text = "Line 3", channel = "party" })
    local rebuilt = P.during(function() settled(P) end)
    -- red under: a structural refresh run as a view switch (the stale body re-shown)
    assertTrue(hold.__released == true, "the kept body's rows went back to AceGUI")
    local texts = {}
    for _, w in ipairs(rebuilt) do if w.type == "Label" and w.text then texts[#texts + 1] = w.text end end
    assertTrue(table.concat(texts, "|"):find("Alpha C3", 1, true) ~= nil, "the list drawn anew, with the new callout")
end)

test("layout: [FU-QC-LISTS] a body drawn under another skin is built anew, not re-shown", function()
    local NS, m, P = open("Groups")
    local H = NS.addon.Settings.Helpers
    local Skin = m.LibStub("LibKa0s-Skin-1.0")
    Skin:SetIgnore("QuickComms", false, false)
    pickGroup(NS, P, calloutGroup(NS, "Skinned", 2))
    H.SelectTab("groups", "callouts")
    settled(P)
    H.SelectTab("groups", "General")
    settled(P)
    Skin:SetChoice("QuickComms", "ka0s", "obsidian")
    settled(P)
    local back = P.during(function() H.SelectTab("groups", "callouts") end)
    settled(P)
    -- red under: no Ed.SkinStamp probe (the rows' gold baked in the old skin re-shown)
    assertTrue(P.find(back, "Button", "Add callout") ~= nil, "the tab was built anew")
end)

test("layout: [FU-QC-LISTS] What it sends keeps every row of its stepped fill, and its lines stay live after a re-show", function()
    local NS, _, P = open("Groups")
    local H = NS.addon.Settings.Helpers
    local Ed = NS.addon.Settings.Editors
    local gid = calloutGroup(NS, "Long", 30)
    pickGroup(NS, P, gid)
    P.stepFill()
    H.SelectTab("groups", "preview")
    local ctx = P.ctx("groups")
    assertTrue(Ed.Filling(ctx), "a screen first, the rest stepped")
    for _ = 1, 10 do P.flush() end
    assertFalse(Ed.Filling(ctx))
    local record = ctx.qcTable
    assertEqual(record.boxes, 30, "every row drawn and boxed")
    local last = record.cells[30].label
    H.SelectTab("groups", "General")
    settled(P)
    local back = P.during(function() H.SelectTab("groups", "preview") end)
    -- red under: Ed.Fill's later rows drawn outside O.KeepDefer's part (the body re-shown short, or
    -- never kept)
    assertEqual(bodyMade(P, back), 0, "re-shown whole")
    assertFalse(last.__released == true, "the last row is the body's")
    local onScroll = false
    for _, kid in ipairs(H.EnsureScroll(ctx).children) do
        for _, c in ipairs(kid.children or {}) do if c == last then onScroll = true end end
    end
    assertTrue(onScroll, "the last row is back on the scroll with the body")
    NS.db.profile.callouts[NS.db.profile.groups[gid].callouts[30]].text = "Changed"
    Ed.RefreshLive()
    -- red under: RefreshLive walking ctx.qcLive (a re-shown body's lines are on the page's refreshers)
    assertTrue(last.text:find("Changed", 1, true) ~= nil, "the re-shown row's text is live: " .. tostring(last.text))
end)

test("layout: [FU-QC-LISTS] the Pad and Dial pages' Groups tabs are kept a member", function()
    for _, page in ipairs({ { "Pad", "pads", "pad", "p1" }, { "Dial", "dials", "dial", "d2" } }) do
        local NS, _, P = open(page[1], { page[3], page[4] })
        local H = NS.addon.Settings.Helpers
        H.SelectTab(page[2], "Groups")
        settled(P)
        local rl = P.ctx(page[2]).qcPool
        assertTrue(rl ~= nil, page[1] .. ": a pooled list")
        H.SelectTab(page[2], "General")
        settled(P)
        local back = P.during(function() H.SelectTab(page[2], "Groups") end)
        -- red under: no `keep` on the page's registration
        assertEqual(bodyMade(P, back), 0, page[1] .. ": re-shown")
        assertTrue(P.ctx(page[2]).qcPool == rl, page[1] .. ": the same list")
    end
end)

test("layout: [FU-QC-LISTS] the Pad page's General is built anew when the master lock moved under it", function()
    local NS, _, P = open("Pad", { "pad", "p1" })
    local H = NS.addon.Settings.Helpers
    H.SelectTab("pads", "General")
    settled(P)
    local locked = NS.Setting("locked") ~= false
    H.SelectTab("pads", "Groups")
    settled(P)
    NS.db.profile.locked = not locked
    local back = P.during(function() H.SelectTab("pads", "General") end)
    -- red under: no KeepProbe on the lock (the button's baked words re-shown)
    assertTrue(P.find(back, "Button", locked and "Lock all pads" or "Unlock all pads") ~= nil,
        "the lock button says what it does now")
end)
