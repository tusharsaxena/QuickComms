local _, NS = ...
-- modules/Dial_Render.lua — what the Comms Dial shows (spec §11.1, §11.4). INSECURE visuals only:
-- textures and font strings on the dial's frames, their text, color and visibility, which the client
-- allows in combat; it never touches an attribute or a protected frame's geometry or visibility (the
-- header's snippets show and hide the rings; modules/Dial.lua sizes and places the frames, out of
-- combat). As modules/Pad_Render.lua dresses a pad's secure buttons, this dresses the dial's secure
-- frames: the hub (a backdrop disc and a circle mark in the Hub heading's style, R.PaintHubLook) and
-- the pointer on the header; a title (the Text tab's Group labels font), its slices (modules/Dial_Slices.lua)
-- and, on a paged ring, two page arrows on each ring; and on each wedge an icon (a glyph in its color,
-- no backdrop of its own since the dial rework, 2026-10-21), its label, a padlock, a dim veil when it
-- sends nothing, the guard's cooling veil and a result flash. The slice the cursor points into lights
-- whole (the Wheel tab's Highlight color) and is hovered, anywhere on the disc outside the hub's circle
-- (R.PointerUpdate); inside it the hub is hovered (its circle brightens and its "Why is this showing?"
-- tooltip shows, R.HoverHub), from the same update: the header takes no mouse (round hub, 2026-10-21).
-- The hub carries the stale hint and the lockdown chip; the marker of test mode and of each preview flavor is the library's TestStrip on the drawn dial's top edge (TS-1, dressStrip; G-17), and the hub's TEST MODE / PREVIEW label stands in only without the library. The pointer is a plain (unprotected) child of the header that turns toward the
-- cursor, the Wheel tab's Pointer heading's glyph, size, color and offset: its OnUpdate is set when the header shows and
-- cleared when it hides, so a closed or stood-down dial runs nothing per frame (perf bucket
-- dialRender). Every tooltip the dial shows is a body element's (AD-92-QC, standalone-windows *Tooltip
-- placement*): beside the whole drawn dial, right then left (the Text tab's Tooltip side: Beside, prefer
-- left tries the left first), its top level with the hovered wedge, arrow or hub, TIP_GAP and the Tooltip
-- offset clear of the drawn dial: its labels, ring titles and page rows (R.PlaceTips, R.ShowTip). The Icons tab (B9) styles each wedge's icon through modules/IconStyle.lua and
-- modules/Glow.lua (the glow, whose On hover trigger the tracker drives: R.HoverWedge). A wedge takes
-- no mouse (dial polish, 2026-10-21): the slice the cursor points into is hovered (its wedge's
-- tooltip and glow) from the per-frame update, and clicked through the ring's secure catcher.
--
-- THE SKIN (QC-03). The chrome no setting names reads the pad's token set (Pad_Render.Chrome): the
-- padlock, the veils and the send flashes on a wedge (painted once per look change, `qcChromeGen`),
-- the hub's stale, lockdown and test labels (the skin's HUD face and colors, Pad_Render.TagFont), an
-- arrow at an end, and the tooltip lines. The labels' and the title's faces follow the skin through
-- Pad_Render.LabelFont. Since LibKa0s v1.85.0 (cause D7) every color of the slices, the hub and the
-- paging row follows the skin through its own companion (NS.SkinFollow), and the hub's rim its
-- thickness with it. Nothing here reads a token per frame: R.PointerUpdate reads none, and a
-- rebuild resolves the chrome into the look (R.Look's `chrome`).

NS.DialRender = NS.DialRender or {}
local R = NS.DialRender
local DL = NS.DialLayout
local IS = NS.IconStyle
local Glow = NS.Glow
local Slices = NS.DialSlices
local L = NS.L
local Perf = NS.Perf
local LV = NS.Constants.LAYERS.LEVEL

-- The hollow rings (crisp dial art, 2026-10-21): media/textures/dial/dial-ring-<k>.tga, written by
-- tools/gen-dial-textures.py, ring k's line RING_STEPS[k] of its diameter, a geometric ladder from
-- 1.25% to 50% (about 1.4x per step). Every filled circle is Slices.DISC.
local RING = Slices.MEDIA .. "dial-ring-%d"
R.RING_STEPS = {}
for k = 1, 12 do R.RING_STEPS[k] = 0.0125 * (40 ^ ((k - 1) / 11)) end
-- The page arrows' chevrons and the pointer are catalog glyphs too (Phosphor Fill, `ph:`), with these
-- Blizzard fallbacks.
local ARROW_ICONS = { prev = { "ph:caret-left", "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up" },
    next = { "ph:caret-right", "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up" } }
local POINTER_GLYPH = "ph:caret-up"
-- The padlock is the shared catalog's `lock` mark (library-stack-§8), resolved at draw time; this
-- Blizzard texture is drawn only when the catalog answers nil (the library absent). The hub's red
-- close mark is retired (dial polish, 2026-10-21): the hub draws its Hub heading's style instead.
local LOCK_ICON = "Interface\\PetBattles\\PetBattle-LockIcon"
-- A send flash's wash alpha: the pad button's (modules/Pad_Render.lua).
local FLASH_ALPHA = 0.45
local POINTER_ICON = "Interface\\Minimap\\MinimapArrow"

-- One catalog mark on `tex` (the catalog art is white: the caller tints it), or the Blizzard fallback
-- untinted. Answers whether the catalog drew it.
local function mark(tex, name, fallback)
    local path = NS.Icon(name)
    tex:SetTexture(path or fallback)
    return path ~= nil
end

--- The ring texture for a ring `diameter` across with a `width` px line: the step whose line over
--- diameter is nearest width / diameter in log space, or the solid disc when the line is half the
--- diameter or more (nothing would be left hollow). Pure.
function R.RingTexture(diameter, width)
    diameter, width = tonumber(diameter) or 0, tonumber(width) or 0
    if diameter <= 0 or width >= diameter / 2 then return Slices.DISC end
    local frac = math.log(math.max(width, 0.001) / diameter)
    local best, gap = 1, math.huge
    for k, step in ipairs(R.RING_STEPS) do
        local d = math.abs(frac - math.log(step))
        if d < gap then best, gap = k, d end
    end
    return RING:format(best)
end

-- A round texture: the disc, untinted until its painter tints it (the Hub heading's look, a
-- wedge's chrome, the Paging tab's plate).
local function circle(frame, layer, size, sub)
    local t = frame:CreateTexture(nil, layer, nil, sub)
    t:SetTexture(Slices.DISC)
    t:SetSize(size, size)
    t:SetPoint("CENTER", frame, "CENTER", 0, 0)
    return t
end

-- The ring on screen, among the ones the last rebuild loaded (header.qcRingFrames), or nil.
local function shownRing(header)
    for _, ring in ipairs(header.qcRingFrames or {}) do
        if ring:IsShown() then return ring end
    end
    return nil
end

-- Light the slice under (angle, dist) on `ring` and, when that changed, move the hover to its wedge.
local function track(ring, angle, dist)
    local changed, was, now = Slices.Track(ring, angle, dist)
    if changed then R.HoverWedge(ring, was, now) end
end

-- The pointer's arrow toward the cursor (mx, my, in screen pixels) from the hub's center (cx, cy, in
-- the header's units): hidden inside the dead zone, or while the Wheel tab turns it off.
local function aim(pointer, header, cx, cy, scale, mx, my)
    local a, ox, oy = DL.Pointer(cx * scale, cy * scale, mx, my, header.qcReach)
    local arrow = pointer.qcArrow
    if a and header.qcPointerOn ~= false then
        arrow:ClearAllPoints()
        arrow:SetPoint("CENTER", header, "CENTER", ox, oy)
        arrow:SetRotation(-a)
        arrow:Show()
    else
        arrow:Hide()
    end
end

-- The hover under the cursor: off the hub's circle, the hub left first; the slice it points into
-- tracked on the ring on screen; on the circle, the hub entered last, so its tooltip is the one shown.
local function hover(header, cx, cy, scale, mx, my)
    local dx, dy = (mx or 0) / scale - cx, (my or 0) / scale - cy
    local dist = math.sqrt(dx * dx + dy * dy)
    local onHub = DL.InHub(dist, header.qcHubSize or DL.HUB)
    if not onHub then R.HoverHub(header, false) end
    local ring = shownRing(header)
    if ring then track(ring, math.atan2(dx, dy), dist) end
    if onHub then R.HoverHub(header, true) end
end

--- While the dial is open, every frame: the pointer toward the cursor (hidden inside the dead zone,
--- or when the Wheel tab turns it off); the slice the cursor points into lit and hovered (its
--- wedge's tooltip and hover glow), anywhere on the disc outside the hub's circle (Slices.Track); and
--- inside that circle the hub hovered (R.HoverHub). A hover leaves before the next one enters, so the
--- tooltip is the one just entered.
function R.PointerUpdate(pointer)
    local t0 = Perf.on and debugprofilestop()
    local header = pointer.qcHeader
    local cx, cy = header:GetCenter()
    cx, cy = cx or 0, cy or 0
    local scale = header:GetEffectiveScale()
    local mx, my = GetCursorPosition()
    aim(pointer, header, cx, cy, scale, mx, my)
    if scale and scale > 0 then hover(header, cx, cy, scale, mx, my) end
    if t0 then Perf.Note("dialRender", debugprofilestop() - t0) end
end

-- The hub's circle mark at rest and hovered: its color's alpha times these (the hub is clickable, so
-- the circle brightens under the cursor).
local HUB_REST, HUB_LIT = 0.8, 1.0
-- The hub's small labels' size: the GameFont*Small objects' they replaced (cause L8).
local HUB_LABEL = 10

-- The circle mark (the filled circle and the hollow ring) in the hub's circle color, lit or at
-- rest. Insecure textures only, so combat-safe.
local function tintCircle(header, lit)
    local c = header.qcHubCircle
    if not c then return end
    local a = c.a * (lit and HUB_LIT or HUB_REST)
    header.qcHubDot:SetVertexColor(c.r, c.g, c.b, a)
    header.qcHubRing:SetVertexColor(c.r, c.g, c.b, a)
end

--- The hub hovered (`on`) or left: its circle brightens and `header.qcHubEnter(header)` (the "Why is
--- this showing?" tooltip, from R.DressHub's `onEnter`) runs, or the circle dims and the tooltip hides.
--- The header takes no mouse (round hub, 2026-10-21), so R.PointerUpdate calls this, not an OnEnter.
--- Insecure: textures and the tooltip, combat-safe.
function R.HoverHub(header, on)
    on = on and true or false
    if (header.qcHubHovered == true) == on then return end
    header.qcHubHovered = on or nil
    tintCircle(header, on)
    if on then
        if header.qcHubEnter then header.qcHubEnter(header) end
    else
        NS.Tip.HideFor(header)   -- the hub's tooltip is owned by its header (Dial.ShowWhy)
    end
end

-- The test-mode strip (TS-1, preview-mode *Where the strip sits*): the library's amber TestStrip
-- docked as a HUD display's (`dock = "hud"`) on the top edge of `qcBox`, a plain, mouse-off frame
-- R.PlaceTips sizes to the drawn dial (the disc across, from the ring title to the page row), so it
-- sits outside the dial, flips under it near the screen's top and takes no click (a HUD strip has no
-- right-click menu, so no onEnd: test mode ends at its switch, a preview flavor at its own End
-- preview or Off). Born with TEST MODE; R.PaintHub sets a preview flavor's line (G-17). Nil without
-- the library, when the hub keeps its TEST MODE or PREVIEW label (R.PaintHub's caller decides).
local function dressStrip(header)
    local box = CreateFrame("Frame", nil, header)
    box:SetPoint("CENTER", header, "CENTER", 0, 0)
    box:EnableMouse(false)
    header.qcBox = box
    header.qcStrip = NS.MakeTestStrip(header, { text = L["TEST MODE"], dock = "hud", target = box })
end

--- Build the hub's regions and the pointer, once per header. `onEnter(header)` runs on hover
--- (R.HoverHub, from the per-frame update inside the hub's circle). The hub
--- (its backdrop disc `qcHub`, the backdrop's rim `qcHubRim` and the hollow ring `qcHubRing`, each
--- one ring texture (R.RingTexture), and the filled circle `qcHubDot`), its labels and the pointer
--- sit on a plain, mouse-off frame above the rings (`qcPointer`, raised by R.RaiseFront), so the
--- slices never draw over them. The header takes no mouse: the ring's catcher takes the hub's clicks.
function R.DressHub(header, onEnter)
    if header.qcDressed then return header end
    header.qcDressed = true
    local front = CreateFrame("Frame", nil, header)
    front:SetAllPoints(header)
    front:EnableMouse(false)
    front.qcHeader = header
    header.qcPointer = front
    header.qcHub = circle(front, "BORDER", DL.HUB)
    header.qcHubRim = circle(front, "ARTWORK", DL.HUB)
    header.qcHubRim:Hide()
    header.qcHubRing = circle(front, "ARTWORK", 22)
    header.qcHubRing:Hide()
    header.qcHubDot = circle(front, "ARTWORK", 22)
    header.qcStale = front:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    header.qcStale:SetPoint("TOP", header, "BOTTOM", 0, -2)
    header.qcStale:SetText(L["updates after combat"])
    header.qcStale:Hide()
    header.qcLockdown = front:CreateFontString(nil, "OVERLAY", "GameFontRedSmall")
    header.qcLockdown:SetPoint("BOTTOM", header, "TOP", 0, 2)
    header.qcLockdown:SetText(L["LOCKDOWN"])
    header.qcLockdown:Hide()
    header.qcTest = front:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
    header.qcTest:SetPoint("BOTTOM", header.qcLockdown, "TOP", 0, 2)
    header.qcTest:Hide()
    dressStrip(header)
    front.qcArrow = front:CreateTexture(nil, "OVERLAY")
    front.qcArrow:SetTexture(NS.Icon(POINTER_GLYPH) or POINTER_ICON)
    front.qcArrow:Hide()
    header:HookScript("OnShow", function() front:SetScript("OnUpdate", R.PointerUpdate) end)
    header:HookScript("OnHide", function()
        front:SetScript("OnUpdate", nil)
        front.qcArrow:Hide()
        R.HoverHub(header, false)
        -- the snippet hid the rings first, so clear every one the rebuild loaded
        for _, ring in ipairs(header.qcRingFrames or {}) do track(ring, 0, 0) end
    end)
    header.qcHubEnter = onEnter
    header.qcHeader = header
    return header
end

--- Raise the hub's front frame over every ring and wedge (a rebuild may have made new ones), and
--- hand it the rings the pointer tracks: DIAL_FRONT over the header (core/Constants.lua LAYERS), above
--- every wedge's overlay frame (header + 6). Insecure: a plain frame's level.
function R.RaiseFront(header, rings)
    header.qcRingFrames = rings
    header.qcPointer:SetFrameLevel((header:GetFrameLevel() or 0) + LV.DIAL_FRONT)
end

-- A block's color through its class-color and skin companions (NS.SkinFollow), as { r, g, b, a }.
local function color(t, key, token, useClass, fallback)
    local r, g, b, a = NS.SkinFollow(t, key, token, useClass, fallback)
    return { r = r, g = g, b = b, a = a }
end

local HUB_STYLES = { solid = true, ring = true, target = true, rimmed = true }

-- The hub's look from its Hub heading (`dial.hub`, defaults/PadStyle.lua's DialHub): the style, the
-- backdrop's size (the hub's geometry), the circle's size and line width, the backdrop's border
-- size (the skin's bar.borderSize while the rim's color follows it: a thickness has no companion of
-- its own), and the backdrop, border and circle colors resolved through their companions.
local function hubLook(hub)
    hub = type(hub) == "table" and hub or {}
    local H = NS.PadDefaults.DialHub()
    local function n(k, lo) return math.max(lo, tonumber(hub[k]) or H[k]) end
    local rim = NS.Skin.Resolve("bar.borderSize", n("borderSize", 0), hub.borderColorFromSkin == true)
    return { style = HUB_STYLES[hub.style] and hub.style or H.style, size = n("size", 1),
        circleSize = n("circleSize", 1), lineWidth = n("lineWidth", 1), borderSize = tonumber(rim) or n("borderSize", 0),
        background = color(hub, "background", "qc.hubBg", hub.useClassColorBackground, H.background),
        border = color(hub, "borderColor", "text.accent", hub.useClassColorBorder, H.borderColor),
        circle = color(hub, "circleColor", "text.accent", hub.useClassColorCircle, H.circleColor) }
end

-- A settings table, or an empty one in its place.
local function asTable(t)
    return type(t) == "table" and t or {}
end

-- The Text tab's Group labels (`dial.title`, else the shipped defaults) as { show, font, line }, its
-- line 0 while off.
local function titleLook(title)
    local tl = type(title) == "table" and title or NS.PadDefaults.DialTitle()
    local tfont, tshow = NS.PadRender.LabelFont(tl, NS.PadRender.TitleColor(), NS.Skin.HudLabelColor), tl.show ~= false
    return { show = tshow, font = tfont, line = tshow and tfont.size + 2 or 0 }
end

-- The Paging tab (`dial.page`): the indicators' sizes and gaps, and each color through its class color
-- companion, the background and border included.
local function pagingLook(page)
    local P = NS.PadDefaults.DialPage()
    local function n(k) return math.max(0, tonumber(page[k]) or P[k]) end
    return { offset = n("offset"), arrowSize = math.max(8, n("arrowSize")), arrowGap = n("arrowGap"),
        dotSize = math.max(2, n("dotSize")), pillWidth = math.max(2, n("pillWidth")), dotGap = n("dotGap"),
        arrow = color(page, "arrowColor", "icon.arrow", page.useClassColorArrow, P.arrowColor),
        plate = color(page, "plateColor", "qc.sliceBg", page.useClassColorPlate, P.plateColor),
        current = color(page, "currentColor", "text.accent", page.useClassColorCurrent, P.currentColor),
        dot = color(page, "dotColor", "qc.pageDot", page.useClassColorDot, P.dotColor),
        dotBackShow = page.dotBackShow ~= false, dotBackPadding = n("dotBackPadding"),
        dotBack = color(page, "dotBackColor", "qc.sliceBg", page.useClassColorDotBack, P.dotBackColor),
        dotBorder = n("dotBorder"),
        dotBorderColor = color(page, "dotBorderColor", "qc.pageDotEdge", page.useClassColorDotBorder, P.dotBorderColor) }
end

--- A dial's look for one rebuild: its radius (clamped); its Text tab's Slice labels (`dial.label`) as a font
--- (Pad_Render.LabelFont), whether labels show, their line height (0 when they do not) and where
--- the tooltip goes; its Wheel tab (`dial.slice`: the fill, the Slice spacing in pixels, the highlight, the
--- Shine heading as `shine`, NS.Shine.Resolve, and the Pointer heading) and Paging tab
--- (`dial.page`, from `dial`: the indicators' background and border included) with each color
--- resolved through its class color companion; the hub (`dial.hub`, hubLook); the Text tab's Group labels
--- (`dial.title`, from `dial`) as `title = { show, font, line }`, its line 0 while off; and the Icon
--- offset (`dial.iconOffset`).
function R.Look(radius, label, slice, dial)
    label, slice, dial = asTable(label), asTable(slice), asTable(dial)
    local D = NS.PadDefaults.DialSlice()
    local font = NS.PadRender.LabelFont(label)
    local show = label.show ~= false
    return { radius = DL.ClampRadius(radius), font = font, show = show, line = show and font.size + 2 or 0,
        tipSide = label.tooltipSide == "left" and "left" or "right", tipOffset = tonumber(label.tooltipOffset) or 0,
        labelReach = math.max(0, tonumber(label.offset) or 0),
        fill = color(slice, "background", "qc.sliceBg", slice.useClassColorBackground, D.background),
        gap = math.max(0, tonumber(slice.gap) or D.gap),
        highlight = color(slice, "highlight", "qc.hover", slice.useClassColorHighlight, D.highlight),
        pointerShow = slice.pointerShow ~= false, pointerSize = tonumber(slice.pointerSize) or D.pointerSize,
        pointerOffset = math.max(0, tonumber(slice.pointerOffset) or 0),
        pointer = color(slice, "pointerColor", "icon.arrow", slice.useClassColorPointer, D.pointerColor),
        shine = NS.Shine.Resolve(slice, "qc.sliceShine", "qc.sliceShineTint", "qc.sliceShineStrength"),   -- the Wheel tab's Shine (Dial_Slices paints it)
        iconReach = math.max(0, tonumber(dial.iconOffset) or 0), hub = hubLook(dial.hub),
        title = titleLook(dial.title), paging = pagingLook(asTable(dial.page)), chrome = NS.PadRender.Chrome() }
end

--- The pointer in the dial's look: its size, color and reach (the Pointer offset from the hub's
--- center; 0 is just outside the hub); off, it is hidden (the per-frame update still lights slices).
function R.PaintPointer(header, look)
    local arrow = header.qcPointer.qcArrow
    arrow:SetSize(look.pointerSize, look.pointerSize)
    arrow:SetVertexColor(look.pointer.r, look.pointer.g, look.pointer.b, look.pointer.a)
    header.qcReach = look.pointerOffset > 0 and look.pointerOffset
        or DL.PointerReach(look.pointerSize, look.hub.size)
    header.qcPointerOn = look.pointerShow
    if not look.pointerShow then arrow:Hide() end
end

-- A ring texture `t`, `diameter` across with a `width` px line (R.RingTexture), in `c`; `on` false
-- (or no line) hides it.
local function paintRing(t, on, diameter, width, c)
    on = on and width > 0
    if on then
        t:SetTexture(R.RingTexture(diameter, width))
        t:SetSize(diameter, diameter)
        t:SetVertexColor(c.r, c.g, c.b, c.a)
    end
    t:SetShown(on)
end

--- The hub in the dial's look (R.Look's `hub`): the backdrop disc its size across in its color,
--- with a rim of its border size (any style; Rimmed disc at least 2), and the circle mark by style:
--- `solid` a filled circle of the circle size; `ring` a hollow ring of the circle size, line width
--- thick; `target` that ring and a dot of a quarter of it (at least 4); `rimmed` the filled circle.
--- The circle rests dimmer and brightens while the hub is hovered.
function R.PaintHubLook(header, look)
    local hub = (look or R.Look()).hub
    local b = hub.background
    header.qcHub:SetSize(hub.size, hub.size)
    header.qcHub:SetVertexColor(b.r, b.g, b.b, b.a)
    local style, cs = hub.style, hub.circleSize
    local rim = style == "rimmed" and math.max(hub.borderSize, 2) or hub.borderSize
    paintRing(header.qcHubRim, rim > 0, hub.size, rim, hub.border)
    local ringed = style == "ring" or style == "target"
    paintRing(header.qcHubRing, ringed, cs, hub.lineWidth, hub.circle)
    local dot = style == "target" and math.max(4, cs / 4) or cs
    header.qcHubDot:SetSize(dot, dot)
    header.qcHubDot:SetShown(style ~= "ring")
    header.qcHubCircle = hub.circle
    header.qcHubSize = hub.size
    tintCircle(header, header.qcHubHovered == true)
    -- The hub's labels: the skin's HUD face, the skin's colors (stale, lockdown, the preview mark).
    local full = look or R.Look()
    local ch, Tag, base = full.chrome, NS.PadRender.TagFont, full.font
    NS.PadRender.ApplyFont(header.qcStale, Tag(base, ch.stale, HUB_LABEL))
    NS.PadRender.ApplyFont(header.qcLockdown, Tag(base, ch.lockdown, HUB_LABEL))
    NS.PadRender.ApplyFont(header.qcTest, Tag(base, ch.preview, HUB_LABEL))
end

-- The header's center as plain numbers, or nil (an unplaced header).
local function centerOf(header)
    local x, y = header:GetCenter()
    if type(x) == "number" and type(y) == "number" then return x, y end
    return nil
end

-- The drawn dial as one frame-like box for LibKa0s-Tooltip-1.0's group: the header's center plus its
-- `qcExtent` (header units: `half` either side, `up` and `down`), at the header's effective scale.
-- No frame is made or moved, so nothing here touches the secure header's geometry (combat-safe).
local function newSpan(header)
    local span = {}
    function span.GetLeft() local x = centerOf(header) return x and x - span.qcExtent.half end
    function span.GetRight() local x = centerOf(header) return x and x + span.qcExtent.half end
    function span.GetTop() local _, y = centerOf(header) return y and y + span.qcExtent.up end
    function span.GetBottom() local _, y = centerOf(header) return y and y - span.qcExtent.down end
    function span.GetEffectiveScale() return header:GetEffectiveScale() end
    function span.IsShown() return true end
    return span
end

--- Where the dial's tooltips go: beside the whole drawn dial, so the group's half-width is the widest
--- of the disc, its labels at either side (`widths.label`, the widest label the rebuild drew), half the
--- widest ring title (`widths.title`) and half the widest page row, arrows included (`widths.row`), each
--- 0 with none; widened by the Text tab's Tooltip offset (a player's nudge outward, default 0, kept as
--- Multi Meters keeps its offset: owner ruling of wave C, 2026-11-17; the library adds TIP_GAP), from the
--- ring title above to the page row below. Kept on the header (`qcTipSpan`, `qcTipPrefer`) for R.ShowTip.
function R.PlaceTips(header, look, widths)
    widths = widths or {}
    local g = DL.Geometry(look.radius, look.line, look.labelReach, look.title.line)
    local label = look.show and g.reach + (tonumber(widths.label) or 0) or 0
    local title = look.title.show and (tonumber(widths.title) or 0) / 2 or 0
    local e = { half = math.max(g.disc / 2, label, title, tonumber(widths.row) or 0) + look.tipOffset,
        up = g.top, down = -DL.Nav(1, 1, g, look.paging).bottom }
    header.qcTipSpan = header.qcTipSpan or newSpan(header)
    header.qcTipSpan.qcExtent = e
    header.qcTipPrefer = look.tipSide == "left" and "left" or nil
    -- The test strip's box (TS-1): the disc across, from the ring title's top to the page row's
    -- bottom. A plain frame, so moving it is combat-safe; the docked strip re-places on its resize.
    local box = header.qcBox
    if box then
        box:ClearAllPoints()
        box:SetPoint("CENTER", header, "CENTER", 0, (e.up - e.down) / 2)
        box:SetSize(g.disc, e.up + e.down)
    end
end

--- A dial tooltip for `owner` (a wedge, an arrow or the hub: body elements), beside the drawn dial R.PlaceTips
--- keeps on its header, top level with `owner`; beside the owner's own display when there is none yet.
--- `lines` from index `from` (default 1) under `title` (NS.Tip.ShowLines).
function R.ShowTip(owner, title, lines, from)
    local header = owner.qcHeader
    local span = header and header.qcTipSpan
    if not span then return NS.Tip.ShowLines(owner, title, lines, nil, owner.qcTipGroup, nil, from) end
    return NS.Tip.ShowLines(owner, title, lines, nil, span, { prefer = header.qcTipPrefer }, from)
end

--- The hub's labels: the lockdown chip, the stale hint, and TEST MODE or PREVIEW; and the test strip
--- (`state.strip`, TS-1), which takes their place while it shows (one marker per mode), its line
--- `state.stripText` (TEST MODE, or a preview flavor's `PREVIEW: <name>`, preview-mode v2.129.0).
function R.PaintHub(header, state)
    header.qcLockdown:SetShown(state.lockdown == true)
    header.qcStale:SetShown(state.stale == true)
    if header.qcStrip then
        if state.stripText then header.qcStrip.text:SetText(state.stripText) end
        header.qcStrip:SetShown(state.strip == true)
    end
    header.qcTest:SetShown(state.testText ~= nil)
    header.qcTest:SetText(state.testText or "")
end

--- Build a ring container's title (drawn in the Text tab's Group labels font by R.PaintRing) and slices,
--- once per container.
function R.DressRing(ring)
    if ring.qcDressed then return ring end
    ring.qcDressed = true
    ring.qcTitle = ring:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    Slices.Dress(ring)
    -- A ring the snippets hide (a page turn, a group wedge, the hub going up) drops its hover: the
    -- tracker reads only the ring on screen. Insecure and attribute-free, so combat-safe.
    ring:HookScript("OnHide", function(self) track(self, 0, 0) end)
    return ring
end

--- Build a page arrow, once per button: a round plate in the slices' fill with a chevron on it, and
--- its tooltip. `side` is "prev" or "next".
function R.DressArrow(btn, side)
    if btn.qcDressed then return btn end
    btn.qcDressed = true
    btn.qcSide = side
    btn.qcPlate = circle(btn, "BACKGROUND", DL.ARROW)
    btn.qcIcon = btn:CreateTexture(nil, "ARTWORK")
    btn.qcIcon:SetPoint("CENTER", btn, "CENTER", side == "prev" and -1 or 1, 0)
    btn.qcIcon:SetTexture(NS.Icon(ARROW_ICONS[side][1]) or ARROW_ICONS[side][2])
    btn:HookScript("OnEnter", function(self)
        if not self.qcLive then return end
        local h = self.qcLook and self.qcLook.highlight
        if h then self.qcPlate:SetVertexColor(h.r, h.g, h.b, math.max(h.a, 0.5)) end
        R.ShowTip(self, side == "prev" and L["Previous page"] or L["Next page"],
            { L["The Left and Right arrow keys and the mouse wheel turn pages too."] })
    end)
    btn:HookScript("OnLeave", function(self)
        R.PaintArrow(self, self.qcLive, self.qcLook)
        NS.Tip.HideFor(self)
    end)
    return btn
end

--- A page arrow live (its chevron in the Paging tab's arrow color: a page lies that way) or dimmed
--- (at an end: qc.arrowDim, the look's chrome), on a plate in the tab's plate color, at the tab's arrow size.
function R.PaintArrow(btn, live, look)
    btn.qcLive = live and true or false
    btn.qcLook = look
    look = look or R.Look()
    local pg = look.paging
    btn.qcPlate:SetSize(pg.arrowSize, pg.arrowSize)
    btn.qcIcon:SetSize(math.floor(pg.arrowSize * 0.58 + 0.5), math.floor(pg.arrowSize * 0.58 + 0.5))
    local f = pg.plate
    btn.qcPlate:SetVertexColor(f.r, f.g, f.b, f.a)
    local c, dim = pg.arrow, look.chrome.arrowDim
    if live then btn.qcIcon:SetVertexColor(c.r, c.g, c.b, c.a) else btn.qcIcon:SetVertexColor(dim[1], dim[2], dim[3], dim[4]) end
end

--- A ring's title: its name, and its page when it has several ("Arathi Basin (1 of 2)").
function R.RingTitle(spec)
    if (spec.pages or 1) > 1 then return L["%s (%d of %d)"]:format(spec.title or "", spec.page, spec.pages) end
    return spec.title or ""
end

--- Show one ring's slices (modules/Dial_Slices.lua: the fills and the page row) and its title over
--- the N wedge's label, in the dial's look (R.Look): the Text tab's Group labels font, or no title while
--- Show group labels is off.
function R.PaintRing(ring, spec, look)
    look = look or R.Look()
    Slices.Paint(ring, spec, look)
    local title = ring.qcTitle
    title:ClearAllPoints()
    title:SetPoint("BOTTOM", ring, "CENTER", 0,
        DL.Geometry(look.radius, look.line, look.labelReach, look.title.line).title)
    NS.PadRender.ApplyFont(title, look.title.font)
    title:SetText(R.RingTitle(spec))
    title:SetShown(look.title.show)
end

--- A wedge's tooltip lines: a callout's as its pad button's (name, its line or why it sends nothing,
--- any lock), a ring's name and what a click does.
function R.WedgeLines(item)
    if item.slot then return NS.PadRender.TooltipLines(item.slot) end
    return { item.title or "?", L["Click to open."] }
end

--- A wedge's tooltip, unless Show callout tooltips is off (modules/Pad_Render.lua R.CalloutTips).
function R.ShowTooltip(btn)
    local item = btn.qcItem
    if not item or not NS.PadRender.CalloutTips() then return end
    local lines = R.WedgeLines(item)
    return R.ShowTip(btn, lines[1], lines, 2)
end

-- A wedge's chrome in the applied skin (Pad_Render.Chrome): the padlock's tint (the catalog art only),
-- the dim and cooling veils. Once per look change (the `qcChromeGen` stamp). Insecure, combat-safe.
local function paintChrome(btn)
    local ch = NS.PadRender.Chrome()
    if btn.qcChromeGen == ch.gen then return end
    btn.qcChromeGen = ch.gen
    if btn.qcLockTinted then btn.qcLock:SetVertexColor(ch.lock[1], ch.lock[2], ch.lock[3], ch.lock[4]) end
    btn.qcDim:SetVertexColor(ch.veil[1], ch.veil[2], ch.veil[3], ch.veil[4])
    btn.qcCool:SetVertexColor(ch.veilCool[1], ch.veilCool[2], ch.veilCool[3], ch.veilCool[4])
end

--- Build a wedge's regions, once per button. The ladder (core/Constants.lua LAYERS), as a pad
--- button's (QUI-Z04): the icon on the wedge, the icon frame at WEDGE_ICON (IconStyle.IconFrame) with
--- its glow one over it, and the mouse-off overlay frame at WEDGE_OVER holding the label, the padlock
--- (OVERLAY 0) and the veils (OVERLAY 1-3).
function R.DressWedge(btn)
    if btn.qcDressed then return btn end
    btn.qcDressed = true
    btn.qcIconLevel = LV.WEDGE_ICON
    btn.qcIcon = btn:CreateTexture(nil, "ARTWORK")
    btn.qcIcon:SetSize(DL.WEDGE - 12, DL.WEDGE - 12)
    btn.qcIcon:SetPoint("CENTER", btn, "CENTER", 0, 0)
    local over = NS.PadRender.Overlay(btn, LV.WEDGE_OVER)
    btn.qcLabel = over:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    btn.qcLock = over:CreateTexture(nil, "OVERLAY")
    btn.qcLock:SetSize(14, 14)
    btn.qcLock:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
    btn.qcLockTinted = mark(btn.qcLock, "lock", LOCK_ICON)
    btn.qcDim = circle(over, "OVERLAY", DL.WEDGE, 1)
    btn.qcDim:Hide()
    btn.qcCool = circle(over, "OVERLAY", DL.WEDGE, 2)
    btn.qcCool:Hide()
    btn.qcFlash = circle(over, "OVERLAY", DL.WEDGE, 3)
    btn.qcFlash:Hide()
    paintChrome(btn)
    return btn
end

--- A wedge hovered: its tooltip and its On hover glow. The wedges take no mouse (dial polish,
--- 2026-10-21), so the tracker calls this, not an OnEnter.
function R.EnterWedge(btn)
    R.ShowTooltip(btn)
    Glow.SetHover(btn, true)
end

--- A wedge no longer hovered: the tooltip hidden, its hover glow off.
function R.LeaveWedge(btn)
    NS.Tip.HideFor(btn)
    Glow.SetHover(btn, false)
end

--- The hover moved on `ring` from place `was` to place `now` (either nil: the hub's circle, past the rim, an
--- empty place): the wedge left first, then the one entered.
function R.HoverWedge(ring, was, now)
    local wedges = ring.qcPlaceWedge or {}
    if was and wedges[was] then R.LeaveWedge(wedges[was]) end
    if now and wedges[now] then R.EnterWedge(wedges[now]) end
end

-- The Icons tab's defaults, for a paint that names no config (IconStyle.Config of none).
local DEFAULT_LOOK

--- Show one ring item on a wedge: its icon, its label outside the disc (its `geo.anchor` point at
--- `geo.lx, geo.ly`, so it reads away from the dial) in the Text tab's Slice labels font, or none while labels
--- are off, a padlock when its callout is locked, and the dim veil when it sends nothing here
--- (PadRender.Veiled: never on a preview or a test placeholder). `icfg` is the dial's Icons tab
--- (IconStyle.Config; none is the defaults), `look` its R.Look.
function R.PaintWedge(btn, item, geo, icfg, look)
    btn.qcItem = item
    paintChrome(btn)
    local slot = item.slot
    DEFAULT_LOOK = DEFAULT_LOOK or IS.Config(nil, "dial")
    icfg = icfg or DEFAULT_LOOK
    -- A group (a wedge that opens a ring) or callout with no icon draws its default (NS.DefaultIcon,
    -- D-21), white.
    local icon = item.icon or NS.DefaultIcon(item.kind == "ring" and "ring" or "callout")
    btn.qcIcon:SetTexture(icon)
    btn.qcIcon:SetSize(icfg.size, icfg.size)
    IS.PaintIcon(btn.qcIcon, icfg, icon, item.iconColor)
    IS.PaintRing(btn, icfg)
    IS.IconFrame(btn)
    Glow.Bind(btn, icfg.glow, slot and slot.calloutId or item.title)
    look = look or R.Look()
    btn.qcLabel:ClearAllPoints()
    btn.qcLabel:SetPoint(geo.anchor or "CENTER", btn, "CENTER", geo.lx, geo.ly)
    NS.PadRender.ApplyFont(btn.qcLabel, look.font)
    btn.qcLabel:SetText(item.title or "?")
    btn.qcLabel:SetShown(look.show)
    btn.qcLock:SetShown(slot ~= nil and slot.lock ~= nil)
    btn.qcDim:SetShown(NS.PadRender.Veiled(slot))
end

function R.RefreshLock(btn)
    local slot = btn.qcItem and btn.qcItem.slot
    btn.qcLock:SetShown(slot ~= nil and slot.lock ~= nil)
end

--- A send result on a wedge (spec §9.3): the pad's colors (Pad_Render.Chrome's `flash`), qc.dropped
--- for a drop, at the pad's wash alpha.
function R.Flash(btn, what)
    local flash = NS.PadRender.Chrome().flash
    local c = flash[what] or flash.sent
    btn.qcFlash:SetVertexColor(c[1], c[2], c[3], FLASH_ALPHA)
    btn.qcFlash:Show()
end

function R.Unflash(btn)
    btn.qcFlash:Hide()
end

--- The guard's dim (spec §9.2).
function R.SetCooling(btn, on)
    btn.qcCool:SetShown(on and true or false)
end
