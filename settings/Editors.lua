local addonName, NS = ...
-- settings/Editors.lua — what the editor pages share (design spec §13.1): Groups, Pad and
-- Dial each register here, keep their selection here and repaint through here.
--
-- THE SELECTION is session state (NS.State.editing[kind], never saved): the member each page edits.
-- The band's picker sets it (options-ui-§14: the banner is the ONLY picker), and the member rows
-- resolve against it when the panel or the CLI writes with no instance argument (settings/Schema.lua).
-- Heal keeps it on a member that exists; a profile switch clears it (the ids were the old profile's).
--
-- THE REPAINT (options-ui-§11: re-render only when what invalidates the layout changed, never on every
-- write). A member changes from a widget's own callback, a popup, a slash verb, the pad's drag or a
-- profile switch. A structural refresh of every built page, ONE, on the next frame and coalesced (so
-- no page is torn down under the widget whose callback is running; a hidden page is only marked
-- owed), follows: a LIBRARY_CHANGED with no field (membership, order, Restore) or naming a field in
-- STRUCTURAL (a name is a picker label; a group's Enabled and When move the active-now dot and the
-- When tab's rows; an Icons tab's Glow and Glow style pick which knob rows it draws); a SITUATION_CHANGED that changes the set of active
-- groups; TEST_MODE_CHANGED (Preview as…); PROFILE_CHANGED. Any other member-row write is a scalar:
-- the seam's announce refreshes the widgets in place (Helpers.RefreshAll), and the lines a page draws
-- itself (Ed.Live) with them. A SITUATION_CHANGED that leaves the active groups alone re-runs only
-- those lines, never the library's own refreshers, so a box the player is typing in keeps its text.
-- Until a page body has been built nothing is scheduled at all.
--
-- THE REORDER LISTS are LibKa0s-Widgets' pooled ReorderPool (options-ui-§18; LibKa0s#161, the
-- owner's C6 of Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS: "pool the same rows"). Each row
-- is still the AceGUI row it was (a Table-layout SimpleGroup holding the handle's gutter, the icon
-- Label and the edit and remove glyphs), held by the list's own row frame: made once (WidgetsReorder-
-- Pool 2's host widgets), bound again on every Refresh, and given back to AceGUI when the body that
-- drew the list goes (Ed.ReorderRows). A long list's first build is stepped by the library (a screen
-- of rows now, Ed.FILL_STEP a frame after, the LoadingState meanwhile). The What it sends table never
-- drags: its rows wear the library's row box on their own (W.RowBox), and its stepped fill is the
-- host's (Ed.Fill). Without the library there is no handle and the list does not drag: the accepted
-- degradation, with no host-drawn arrows.
--
-- KEPT TABS (LibKa0s#160, OptionsTabbed 6; owner rulings R17 and C6). A page registered with `keep`
-- (its RegisterPage hooks, and `keep` on its RenderTabbedSchema) keeps the body of a tab the player
-- leaves. Auto-thank's (`keep = true`) runs every structural refresh below as a view switch, so a
-- profile change re-shows the tab on screen with its values re-read. The Groups, Pad and Dial pages
-- (`keep = "member"`) keep one body a tab a member (Ed.Tabs' keepKey): a tab click and the band's
-- picker (Ed.RequestRefresh(true)) are view switches, and every other refresh (a library write, a
-- profile change, Preview as…) is structural, so no body outlives a change to what it drew. A list
-- body carries its pooled list (O.KeepOwn), its later rows (O.KeepDefer), its live lines (Ed.Live,
-- found again on a re-show) and a probe of the skin its baked markup was drawn in (Ed.SkinStamp).

local QC = NS.addon
local Settings = QC.Settings
local L = NS.L
local State = NS.State

Settings.Editors = Settings.Editors or {}
local Ed = Settings.Editors

Ed.ROW_H = 30       -- one reorderable row; the drop arithmetic's stride
Ed.HANDLE_W = 30    -- the library's handle gutter (LibKa0s-Widgets ROW_BOX.HANDLE_W)
-- After a name, never before it: the name leads, so a list reads by name and a nested child's indent
-- stays in front of it.
-- The client's green dot while the settings panel is stock; with the Scope cleared the Ka0s mark in
-- sem.good. A string cannot repaint, so a list writes it again whenever it draws.
local ACTIVE_STOCK = " |TInterface\\COMMON\\Indicator-Green:12|t"
function Ed.ActiveDot()
    local mark = not NS.SkinPanelIgnored() and NS.Icon("confirm")
    if not mark then return ACTIVE_STOCK end
    return " " .. NS.Skin.MarkText(mark, 12, "sem.good")
end
Ed.pages, Ed.built, Ed.redraw, Ed.categories = {}, {}, {}, {}
-- [pageKey] = true (every refresh a view switch) or "member" (only a view refresh is one) for a page
-- whose tab bodies are kept (KEPT TABS above)
Ed.keep = {}

local function H() return Settings.Helpers end

-- ── the selection ───────────────────────────────────────────────────────────────────────────

function Ed.Selected(kind)
    return State.editing[kind]
end

--- Select the member a page edits.
function Ed.Select(kind, id)
    State.editing[kind] = id
end

--- Keep a page's selection on a member that exists: the current one, else the first of `ids`.
--- @return string|nil the selection
function Ed.Heal(kind, ids)
    local current = State.editing[kind]
    for _, id in ipairs(ids) do
        if id == current then return current end
    end
    Ed.Select(kind, ids[1])
    return ids[1]
end

--- The snapshot an editor shows its lines against: the previewed one while "Preview as…" is on.
function Ed.Snapshot()
    return NS.Preview.PreviewSnapshot() or NS.Situation.Current()
end

--- O.PageBanner's list and order, from ordered { id, label } entries.
function Ed.PickerList(entries)
    local list, order = {}, {}
    for i, e in ipairs(entries) do
        list[e.id] = e.label
        order[i] = e.id
    end
    return list, order
end

-- ── the repaint ─────────────────────────────────────────────────────────────────────────────

local pending, pendingStructural, lastActive

--- The member-row paths whose write changes what a page draws, not only a value in place.
Ed.STRUCTURAL = { ["callout.name"] = true, ["group.name"] = true, ["group.enabled"] = true,
    ["group.when"] = true, ["group.parent"] = true, ["group.inheritWhen"] = true, ["pad.name"] = true,
    ["dial.name"] = true }

-- The ids of the groups active under the editors' snapshot, as one comparable string.
local function activeKey()
    if not (NS.db and NS.db.profile) then return "" end
    local ids = {}
    for id in pairs(NS.Resolver.ActiveGroups(NS.Library.AllGroups(), Ed.Snapshot())) do ids[#ids + 1] = id end
    table.sort(ids)
    return table.concat(ids, ",")
end

--- One refresh of every built editor page, on the next frame, however many changes ask. Nothing is
--- scheduled while no page body has been built (a player who never opens the settings). `view`
--- (the band's picker, a jump to a member) asks for a VIEW refresh: a page whose bodies are kept per
--- member re-renders under a view switch, so the member it leaves keeps its tab body and one it comes
--- back to is re-shown. Any other ask is STRUCTURAL and wins the frame: such a page re-renders
--- outside a switch and lets every kept body go. A page kept with `keep = true` (Auto-thank) runs
--- both as a switch.
function Ed.RequestRefresh(view)
    if next(Ed.built) == nil then return end
    if not view then pendingStructural = true end
    if pending then return end
    pending = QC:ScheduleTimer(function()
        local structural = pendingStructural
        pending, pendingStructural = nil, nil
        lastActive = activeKey()
        local h = H()
        if not (h and h.RefreshPanel) then return end
        for pageKey, ctx in pairs(Ed.built) do
            local keep = Ed.keep[pageKey]
            if keep and h.ViewSwitch and (keep == true or not structural) then
                h.ViewSwitch(ctx, function() h.RefreshPanel(ctx, true) end)
            else
                h.RefreshPanel(ctx, true)
            end
        end
    end, 0)
end

function Ed.Pending()
    return pending ~= nil
end

--- A line the page draws itself (the baked line, the active-now line, the token list): `fn` puts it
--- back to current state in place. It runs with the library's refreshers on every scalar write, and
--- on its own on a situation change that leaves the active groups alone (Ed.RefreshLive).
---
--- A live line is one of the page's refreshers, tagged (Ed.liveFns), so it rides with a kept tab
--- body: the library takes the body's refreshers off the page when a switch keeps it and puts them
--- back when it is re-shown, and RefreshLive finds them there. A page with no refreshers (the
--- degraded panel) keeps its lines on `ctx.qcLive`, which every draw starts afresh.
Ed.liveFns = setmetatable({}, { __mode = "k" })

function Ed.Live(ctx, fn)
    Ed.liveFns[fn] = true
    if ctx.refreshers then
        ctx.refreshers[#ctx.refreshers + 1] = fn
    else
        ctx.qcLive = ctx.qcLive or {}
        ctx.qcLive[#ctx.qcLive + 1] = fn
    end
end

--- Run `ctx`'s live lines, and nothing else of its refreshers.
function Ed.RunLive(ctx)
    for _, fn in ipairs(ctx.refreshers or {}) do
        if Ed.liveFns[fn] then pcall(fn) end
    end
    for _, fn in ipairs(ctx.qcLive or {}) do pcall(fn) end
end

function Ed.RefreshLive()
    for _, ctx in pairs(Ed.built) do Ed.RunLive(ctx) end
end

local function onLibraryChanged(_, _, _, field)
    if field ~= nil and not Ed.STRUCTURAL[field] then return end
    Ed.RequestRefresh()
end

local function onSituationChanged()
    if next(Ed.built) == nil then return end
    local key = activeKey()
    if key ~= lastActive then
        lastActive = key
        return Ed.RequestRefresh()
    end
    Ed.RefreshLive()
end

local function onProfileChanged()
    for kind in pairs(State.editing) do State.editing[kind] = nil end
    for gid in pairs(State.whenOpen or {}) do State.whenOpen[gid] = nil end
    Ed.RequestRefresh()
end

local HANDLERS = {
    { NS.MSG.LIBRARY_CHANGED, onLibraryChanged },
    { NS.MSG.SITUATION_CHANGED, onSituationChanged },
    { NS.MSG.TEST_MODE_CHANGED, function() Ed.RequestRefresh() end },
    { NS.MSG.PROFILE_CHANGED, onProfileChanged },
}

-- Its own target (core/Bus.lua): one target holds several different messages.
local receiver
local function listen()
    receiver = receiver or NS.Bus:NewTarget()
    if not receiver then return end
    for _, h in ipairs(HANDLERS) do receiver:RegisterMessage(h[1], h[2]) end
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    if pending then QC:CancelTimer(pending) end
    pending, pendingStructural, lastActive = nil, nil, nil
    -- Every drag ended and no hidden list's build left stepping; the list on screen finishes (Ed.CancelLists).
    if Ed.CancelLists then Ed.CancelLists() end
    if receiver and not NS.Bus.tracked then
        for _, h in ipairs(HANDLERS) do receiver:UnregisterMessage(h[1]) end
    end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
end

-- ── rows ────────────────────────────────────────────────────────────────────────────────────

function Ed.Row(path)
    return NS.SchemaRuntime.FindRow(path)
end

-- The structured member rows (settings/SchemaMembers.lua): a table each, drawn by the page's own controls.
local STRUCTURED = { point = true, when = true }

--- The rows the flow engine draws: a structured row has its own control on its page.
function Ed.Scalar(rows)
    local out = {}
    for _, row in ipairs(rows or {}) do
        if not STRUCTURED[row.type] then out[#out + 1] = row end
    end
    return out
end

local OFFSET_INDEX = { x = 3, y = 4 }
local OFFSET_LABEL = { x = L["X offset (px)"], y = L["Y offset (px)"] }
-- Each page's X and Y rows as last drawn: a row with no path is known to its box on screen by itself.
local drawnOffsets = {}

--- Forget the unsaved X and Y text of `page`'s members, as the library's own Defaults do for the rows
--- they reset: a position reset shows the place it put the member in.
--- @param page string "pads" or "dials"
--- @param member table|nil the one that was reset; nil for every one of the page's
function Ed.DropOffsets(page, member)
    local rows = {}
    for _, m in pairs(member and { member } or NS.db.profile[page]) do
        for _, label in pairs(OFFSET_LABEL) do
            rows[#rows + 1] = { dialogControl = "EditBox", label = label, draftKey = m }
        end
    end
    for _, row in ipairs(drawnOffsets[page] or {}) do
        if not member or row.draftKey == member then rows[#rows + 1] = row end
    end
    H().DropSaveDrafts(rows)
end

--- A member's Position block for its Layout tab: the X and Y rows, and the hook that draws Reset
--- under them, from the options library's composer (LibKa0s#59). The stored point is one table row, so
--- the rows bind to it rather than name a path. They stay typed boxes, not the composer's sliders: a
--- point takes any place on the screen, and an offset `spec.setOffset` refuses, saying why, stays in
--- its box, not saved. The rows have no path, so `spec.member` says whose unsaved text it is.
--- @param spec table page; member, the pad's or dial's own table; group (optional, the tab: L["Layout"] by default, the Dial's L["Layout and
---   animation"]); point() the point as an array; default the point Reset restores, whose offsets the
---   library says as each box's default (LibKa0s#168); setOffset(axis, text); tooltip; resetText;
---   resetTooltip; onReset
--- @return table rows, function|nil hook key the hook by L["Position"] in RenderRows' afterSubgroup
function Ed.PositionRows(spec)
    local rows, hook = H().PositionBlock({
        page = spec.page, group = spec.group or L["Layout"], subgroup = L["Position"],
        labels = OFFSET_LABEL,
        tooltips = { x = spec.tooltip, y = spec.tooltip },
        defaults = { x = spec.default[OFFSET_INDEX.x], y = spec.default[OFFSET_INDEX.y] },
        bind = {
            get = function(axis) return tostring(spec.point()[OFFSET_INDEX[axis]]) end,
            set = function(axis, text) return spec.setOffset(axis, text) end,
        },
        resetText = spec.resetText, resetTooltip = spec.resetTooltip, onReset = spec.onReset,
    })
    for _, row in ipairs(rows) do
        row.type, row.dialogControl, row.draftKey = "string", "EditBox", spec.member
    end
    drawnOffsets[spec.page] = rows
    return rows, hook
end

--- A dropdown that acts on the choice at once ("Add a group"), as a RenderGrid item, over the list
--- `entries`.
function Ed.ActionDropdown(label, tooltip, entries, onPick)
    return { make = function(_, parent, rel)
        local h = H()
        local dd = h.AceGUI:Create("Dropdown")
        dd:SetLabel(label)
        local list, order = Ed.PickerList(entries)
        dd:SetList(list, order)
        dd:SetRelativeWidth(rel or 0.5)
        dd:SetCallback("OnValueChanged", function(_, _, key) onPick(key) end)
        h.AttachTooltip(dd, label, tooltip)
        parent:AddChild(dd)
        return dd
    end }
end

-- ── the icon (icon browser spec, "Goals") ───────────────────────────────────────────────────

-- Where an editor's icon is chosen (the callout popup, a user group's General tab): the library's icon
-- chooser row (O.IconChooser, LibKa0s v1.123.0 OptionsIconChooser minor 1, promoted out of this file;
-- IC-QC of Ka0sAddonsCommonTasks docs/2026-12-01-REVENDOR_LIBKA0S_V1_124). An "Icon" label over one
-- row: the icon as it is drawn (a glyph in its color; for none, the default the member draws,
-- Ed.NoIcon), Choose icon…, which opens the icon browser (settings/IconBrowser.lua, the shared lease
-- B.Lease) over whatever opened it, a clear mark that takes the icon off (the member then draws its
-- default: a group the folder, a callout the speech bubble, NS.DefaultIcon; idle while there is none
-- to take, or the default is what is stored), and the glyph's color swatch, live only while the icon
-- is a glyph. The library refuses every write and the open in combat, cleans up the color picker its
-- swatch opened, and paints the clear in the skin's `close` mark. What stays this addon's: the words
-- (QC's, through spec.L), the default, the lease, and the window icon's edge on the preview (R5-ICON,
-- Ed.FrameEdge). There is no Icon text box: the icon is stored as a texture path or id (the member's
-- icon row, which /qc still reaches), and picked only here. Every control writes through `spec`,
-- never the profile itself.
--- What a member of `kind` ("group" or "callout") with no icon draws, so the preview shows it
--- (QC-02 of Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, D-21).
function Ed.NoIcon(kind) return NS.DefaultIcon(kind) end

--- An empty AceGUI Label `width` wide: the horizontal gap in a Flow row.
function Ed.Gap(width)
    local gap = H().AceGUI:Create("Label")
    gap:SetText("")
    gap:SetWidth(width)
    return gap
end

-- The chooser's words, this addon's rather than the library's (spec.L, read with rawget).
local function chooserWords()
    return {
        LABEL = L["Icon"], PREVIEW_TIP = L["Click to choose another icon."],
        CHOOSE = L["Choose icon…"], CHOOSE_TIP = L["Pick from the raid markers, the game's icons and the LibKa0s glyphs."],
        CLEAR = L["Clear icon"], CLEAR_TIP = L["Remove the icon, so none is drawn."],
        COLOR = L["Icon color"], COLOR_TIP = L["The color a LibKa0s glyph is drawn in. Only a glyph takes a color; white is none."],
    }
end

-- THE COLOR PICKER OUTLIVES ITS SWATCH. Blizzard's ColorPickerFrame is not modal, and AceGUI's
-- ColorPicker binds it to the widget that opened it. Both swatches that open it here are the
-- library's: the icon browser's (IconBrowser minor 4 notes the picker its swatch opened without a
-- hook on the pooled frame, and hides it when the browser closes or the swatch is released; QCS-15)
-- and the chooser row's (O.IconChooser, which does the same for itself). The addon tracks neither.

--- The chooser: the library's row (O.IconChooser) in this addon's words, on the shared browser lease.
--- `spec` = { kind ("group" or "callout": the default its preview shows for no icon, Ed.NoIcon);
--- get() -> icon, color; choose(icon, color) (the browser's Choose, and the clear's choose(nil, nil));
--- setColor(color|nil) (the swatch); owner, lift, valid (handed to the browser) }. Drawn into `parent`
--- (a RenderGrid make's container) when given, else as a wide row of the page.
--- @return table|nil handle  the library's ({ row, label, preview, choose, clear, swatch, ... }), or nil
---   on an Options copy without O.IconChooser (the degraded Helpers stub answers nil too)
function Ed.IconChooser(ctx, spec, parent)
    local h = H()
    if type(h.IconChooser) ~= "function" then return nil end
    local kind = spec.kind
    local handle = h.IconChooser(ctx, {
        get = spec.get, choose = spec.choose, setColor = spec.setColor,
        default = function() return Ed.NoIcon(kind) end,
        owner = spec.owner, lift = spec.lift, valid = spec.valid,
        lease = Settings.IconBrowser.Lease(), L = chooserWords(),
    }, parent)
    if not handle then return nil end
    local function paint()
        if not handle.live then return end
        handle.Paint()
        Ed.FrameEdge(handle.preview, handle.texture)
    end
    Ed.FrameEdge(handle.preview, handle.texture)
    -- The library repaints on the page's refreshers; the lines a page draws itself (Ed.Live) are what
    -- a situation change re-runs, so the row and its edge are put back there too.
    Ed.Live(ctx, paint)
    return handle
end

-- ── the reorder lists (options-ui-§18) ──────────────────────────────────────────────────────

-- The row's glyph buttons (Consumable Master's precedent: the catalog's mark first, Blizzard's where
-- the catalog has none): a 16px clickable icon with a tooltip, tagged in `userdata.qcGlyph` so a test
-- finds it. `atlas` dresses the Icon's own texture after it is made; `texture` is a plain path. The
-- Icon keeps its own height (the image plus AceGUI's 5px above and below), so its art is centered in
-- its frame and the row's vertical alignment centers it in the row.
local GLYPH, GLYPH_W, GLYPH_PAD, ROW_ICON = 16, 24, 3, 18
-- The label's width as made: wide enough that AceGUI's Label keeps its image left of the text (it
-- stacks them under 200px of text room). Its cell's anchors decide what it shows.
local LABEL_W = 400
local REMOVE_ATLAS = "transmog-icon-remove"
local GLYPHS = {
    edit   = { texture = function() return NS.Icon("edit") end, title = function() return L["Edit"] end },
    remove = { atlas = true, title = function() return L["Remove"] end },
}

--- The remove mark on an AceGUI Icon: the client's atlas, or with the Scope cleared the Ka0s close
--- mark in the skin's tint, live both ways (S.Mark's `panel`). S.Mark gives its record and tint back
--- when AceGUI takes the widget back, so the next user of the pooled Icon is not repainted.
function Ed.RemoveMark(widget)
    widget.image:SetAtlas(REMOVE_ATLAS)
    NS.Skin.Mark(widget.image, { panel = true, widget = widget, art = NS.Icon("close"),
        stock = function(t) t:SetAtlas(REMOVE_ATLAS) end })
end

local function addGlyph(h, into, kind, onClick, tooltip)
    local spec = GLYPHS[kind]
    local g = h.AceGUI:Create("Icon")
    g:SetImageSize(GLYPH, GLYPH)
    if spec.atlas then
        Ed.RemoveMark(g)
    else
        g:SetImage(spec.texture())
        NS.Skin.Mark(g.image, { panel = true, widget = g })   -- white catalog art, in the skin's tint
    end
    g:SetWidth(GLYPH_W)
    g.userdata.qcGlyph = kind
    g:SetCallback("OnClick", function() onClick() end)
    h.AttachTooltip(g, spec.title(), tooltip)
    into:AddChild(g)
    return g
end

--- A reorder row's vertical alignment (AceGUI's Table layout, alignV): each widget's offset from the
--- row's top that centers it in the ROW_H box, whatever its own height (the handle, which the library
--- centers on the row, is the line they meet).
function Ed.RowAlignV(childH)
    return (Ed.ROW_H - childH) / 2
end

--- A reorder row's columns (AceGUI's Table layout): the handle's gutter, the label taking what is
--- left, one GLYPH_W cell per glyph and GLYPH_PAD at the right, so the glyphs sit at the box's right
--- edge on every list (the last one's art GLYPH_PAD + (GLYPH_W - GLYPH) / 2 = 7px in from it). Every
--- fixed column is an explicit { width = n }: the Table layout reads a bare number from 1 to under 10
--- as a weight, so a bare GLYPH_PAD (3) would take 3/4 of the free width and push the glyphs inward.
function Ed.RowColumns(glyphs)
    local cols = { { width = Ed.HANDLE_W }, { weight = 1, alignH = "fill" } }
    for _ = 1, glyphs do cols[#cols + 1] = { width = GLYPH_W } end
    cols[#cols + 1] = { width = GLYPH_PAD }
    return cols
end

-- The label's text to its cell's right edge: the Table layout anchors the label's frame but never
-- calls SetWidth, so the text would keep the width it was made with and run under the glyphs. Pool-
-- safe: AceGUI's Label clears and re-anchors its text on every acquire, SetText and width change.
local function textToCellEdge(label)
    local fs = label.label
    if not (fs and fs.SetPoint) then return end
    if label.imageshown then
        fs:SetPoint("RIGHT", label.frame, "RIGHT")
    else
        fs:SetPoint("TOPRIGHT", label.frame, "TOPRIGHT")
    end
end

--- Draw `texture` (an AceGUI widget's image) in icon `icon`'s glyph color, or white: AceGUI pools its
--- widgets and a pooled texture keeps the last tint it was given, so an untinted icon is set white.
function Ed.Tint(texture, icon, color)
    if texture then texture:SetVertexColor(NS.Library.IconTint(icon, color)) end
end

--- `widget` (an AceGUI Label or Icon) drawing `icon`, framed as a window's game icon (R5-ICON,
--- the icon browser's rule, LibKa0s IconBrowserWindow.lua's W.Icon): game icon art cropped through SetImage's own texcoords, which AceGUI
--- resets on the next SetImage, so the pooled widget needs no undo, and edged on a frame of this
--- addon's own laid over the image, never on AceGUI's pooled image, handed back on release
--- (NS.SkinOnRelease). A glyph or a raid marker is drawn whole, with no edge.
function Ed.FramedImage(widget, icon)
    local IS = NS.IconStyle
    if IS.NativeEdge(icon) then widget:SetImage(icon, unpack(IS.WINDOW_CROP)) else widget:SetImage(icon) end
    Ed.FrameEdge(widget, icon)
end

--- The edge half of Ed.FramedImage, on `widget` already drawing `icon` (the icon chooser's preview,
--- which the library draws and crops): edged when the art has a native edge, bare otherwise, and the
--- edge handed back on release.
function Ed.FrameEdge(widget, icon)
    local IS = NS.IconStyle
    IS.WindowEdge(widget, widget.frame, widget.image, IS.NativeEdge(icon))
    if widget.qcIconEdge and not widget.qcIconRelease then
        widget.qcIconRelease = true
        NS.SkinOnRelease(widget, function(w)
            w.qcIconRelease = nil
            IS.WindowEdge(w, nil, nil, false)
        end)
    end
end

-- ── the stepped fill (QC-PL-3, Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS) ───────────
--
-- A long list on an editor page draws its first Ed.FILL_FIRST pieces (a row, a heading) in the frame
-- that asked, about a screen, and the rest Ed.FILL_STEP a frame after, with a LibKa0s LoadingState
-- under the last row drawn meanwhile. The What it sends table's fill is the host's (Ed.Fill); a
-- reorder list's is the library's own stepped first build, on the same figures (Ed.ReorderRows). A
-- redraw of the page (Ed.RegisterPage's redraw, a tab click, a structural refresh) stops a fill
-- still under way: its pieces belong to a body that is gone. `done()` runs after the last piece.
Ed.FILL_FIRST, Ed.FILL_STEP = 14, 14

local function loadingFor(ctx, scroll)
    local content = scroll.content or scroll.frame
    if not ctx.qcLoading and content then ctx.qcLoading = NS.MakeLoadingState(content, { anchor = "TOP" }) end
    local ls = ctx.qcLoading
    if ls and ls.label and ls.label.ClearAllPoints then
        -- Just under the rows drawn so far: the content ends at the last one laid out.
        ls.label:ClearAllPoints()
        ls.label:SetPoint("TOP", content, "BOTTOM", 0, -4)
    end
    return ls
end

--- Draw `pieces` (functions, each adding its widgets to the page's scroll) a screen first, the rest
--- stepped. Answers how many were drawn in this frame. `part` (O.KeepDefer's) records each later
--- step into the kept body being drawn; it answers false once that body is gone, which stops the fill.
function Ed.Fill(ctx, scroll, pieces, done, part)
    local token = {}
    ctx.qcFill = token
    local i = 0
    local function run(n)
        local stop = math.min(#pieces, i + n)
        while i < stop do
            i = i + 1
            pieces[i]()
        end
    end
    run(Ed.FILL_FIRST)
    local drawn = i
    if i >= #pieces then
        ctx.qcFill = nil   -- drawn whole: nothing under way (PL-R-QuickComms review)
        if done then done() end
        return drawn
    end
    local ls = loadingFor(ctx, scroll)
    if ls then ls:Show() end
    local function stop()
        ctx.qcFill = nil
        if ls then ls:Hide() end
    end
    local function step()
        if ctx.qcFill ~= token then return end
        local ran = true
        if part then ran = part(function() run(Ed.FILL_STEP) end) else run(Ed.FILL_STEP) end
        if ran == false then return stop() end
        if scroll.DoLayout then scroll:DoLayout() end
        if i < #pieces then
            loadingFor(ctx, scroll)
            QC:ScheduleTimer(step, 0)
            return
        end
        stop()
        if done then done() end
    end
    QC:ScheduleTimer(step, 0)
    return drawn
end

--- Whether a page's fill is still under way (tests, diagnostics): the table's, or the first build of
--- the reorder list on screen.
function Ed.Filling(ctx)
    if ctx == nil then return false end
    local rl = ctx.qcPool
    return ctx.qcFill ~= nil or (rl ~= nil and rl.qcFilling == true)
end

--- The page's hide stops a fill still under way (performance-§13: deferred work ends on hide) and
--- marks the page owed a draw, so its next show draws the list rather than a part of it. A
--- stand-down needs nothing of its own: a page on screen is the player's, and finishes; a hidden one
--- was cut here. PL-R-QuickComms review.
function Ed.CutFill(ctx)
    if not (ctx and Ed.Filling(ctx)) then return false end
    ctx.qcFill = nil
    local rl = ctx.qcPool
    if rl then
        rl:Cancel()
        rl.qcFilling = nil
    end
    if ctx.qcLoading then ctx.qcLoading:Hide() end
    local h = H()
    if h and h.RefreshPanel then h.RefreshPanel(ctx, true) end
    return true
end

-- ── one row's AceGUI widgets ────────────────────────────────────────────────────────────────

local GLYPH_ORDER = { "edit", "remove" }

-- The glyphs a list's rows carry: every kind any entry has, in GLYPH_ORDER.
local function glyphKinds(entries)
    local has = {}
    for _, e in ipairs(entries) do
        for _, kind in ipairs(GLYPH_ORDER) do
            if e[kind] then has[kind] = true end
        end
    end
    local out = {}
    for _, kind in ipairs(GLYPH_ORDER) do
        if has[kind] then out[#out + 1] = kind end
    end
    return out
end

--- Build one row's widgets into `into` (a SimpleGroup): the Table layout (Ed.RowColumns,
--- Ed.RowAlignV) at ROW_H, the handle's gutter, the label (its image left of its text, the tint put
--- back to white on release) and a glyph a kind, each glyph's click and tooltip asked of `entry()`
--- when it fires. Answers the label and the glyphs by kind.
local function buildRow(h, into, kinds, entry)
    local AceGUI = h.AceGUI
    -- A fresh table per row: the layout turns its number columns into tables, and AceGUI
    -- clears userdata when the row goes back to the pool (Create resets the layout).
    into:SetLayout("Table")
    into.userdata.table = { columns = Ed.RowColumns(#kinds), alignV = Ed.RowAlignV }
    into:SetAutoAdjustHeight(false)
    into:SetHeight(Ed.ROW_H)
    local gutter = AceGUI:Create("Label")
    gutter:SetText("")
    gutter:SetWidth(Ed.HANDLE_W)
    into:AddChild(gutter)
    -- AceGUI's Label draws its image left of its text.
    local label = AceGUI:Create("Label")
    label:SetText("")
    label:SetWidth(LABEL_W)
    -- AceGUI's Label never resets its image's color on acquire, and its pool is shared with
    -- every addon: put the tint back to white when the row is released (options-ui-§19),
    -- chained before the skin's own restore (NS.SkinOnRelease, core/SkinSetup.lua).
    NS.SkinOnRelease(label, function(w)
        if w.image then w.image:SetVertexColor(1, 1, 1, 1) end
    end)
    into:AddChild(label)
    local glyphs = {}
    for _, kind in ipairs(kinds) do
        glyphs[kind] = addGlyph(h, into, kind, function()
            local e = entry()
            if e and e[kind] then e[kind]() end
        end, function()
            local e = entry()
            return e and e[kind .. "Tooltip"] or nil
        end)
    end
    return label, glyphs
end

--- Dress a row's widgets for `e`: its label and icon (when set, a glyph in its color; a row that had
--- one and has none now drops it), and the glyphs it carries shown, the others hidden.
local function bindRow(parts, e)
    local label = parts.label
    label:SetText(e.label)
    if e.icon then
        Ed.FramedImage(label, e.icon)
        label:SetImageSize(ROW_ICON, ROW_ICON)
        parts.iconed = true
    elseif parts.iconed then
        label:SetImage(nil)
        Ed.FrameEdge(label, nil)
        parts.iconed = nil
    end
    textToCellEdge(label)
    Ed.Tint(label.image, e.icon, e.iconColor)
    parts.entry = e
end

-- The glyphs the bound entry has none of, hidden (after a layout, which shows every child).
local function hideAbsent(parts)
    local e = parts.entry
    for kind, g in pairs(parts.glyphs or {}) do
        local f = g.frame
        if f and e and not e[kind] and f.Hide then f:Hide() end
    end
end

--- A row's drag spec (WidgetsReorder's AddRow fields): the ghost carries the entry's plain name.
function Ed.RowSpec(e, draggable)
    return { ghostText = e.ghost or e.label, draggable = draggable ~= false }
end

-- ── the pooled lists (LibKa0s WidgetsReorderPool 2; the owner's C6) ─────────────────────────
--
-- ONE LIST A BODY. A tab body that draws a list takes a pooled list for it (Ed.free: lists another
-- body gave back, by page and glyph set, else a new one), places it on a fresh AceGUI holder and
-- binds it to the body's entries. The body carries it (O.KeepOwn): a view switch that keeps the body
-- stops its build and drag (onDetach); a re-show reads the entries again and binds them (onReshow);
-- the body's release gives the rows' AceGUI widgets back and parks the list on the library's attic
-- (rl:Release, rl:Park) for the next body (onRelease), before the holder goes back to AceGUI. A list
-- drawn outside a recorded body (KeepOwn answers false) is given back at the top of the page's next
-- draw (Ed.ParkLoose). So no list's frames are ever made twice, and every body's rows are its own.

Ed.free = {}
local lists = setmetatable({}, { __mode = "k" })   -- every list made, for the stand-down

-- A pooled row's widgets laid out at the row's width (Table layout: the label's column is weighted, so
-- the layout needs the width), when it has one; `force` lays out again at the same width (a bind).
local function fitHold(row, width, force)
    local parts = row.qcParts
    if not parts then return end
    width = width or (row.GetWidth and row:GetWidth())
    if type(width) ~= "number" or width <= 0 then return end
    if width ~= parts.width then
        parts.width = width
        parts.hold:SetWidth(width)
    elseif not force then
        return
    end
    parts.hold:DoLayout()
    hideAbsent(parts)
end

local function entryAt(rl, index)
    return rl.qcEntries and index and rl.qcEntries[index] or nil
end

--- The pool's `create`: one Table-layout SimpleGroup (the row the list drew before the pool) parented
--- to the row by frame only, never to the page's scroll, filled once.
local function createRow(kinds)
    return function(row, rl)
        local h = H()
        local hold = h.AceGUI:Create("SimpleGroup")
        local f = hold.frame
        -- AceGUI's own order (nil first): the group takes the row's strata and level.
        f:SetParent(nil)
        f:SetParent(row)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
        f:Show()
        local label, glyphs = buildRow(h, hold, kinds, function() return entryAt(rl, row.index) end)
        row.qcParts = { hold = hold, label = label, glyphs = glyphs }
        -- The pooled SimpleGroup goes back with its constructor's layout, not this row's Table.
        NS.SkinOnRelease(hold, function(w) w:SetLayout("List") end)
        NS.SkinPaintAceTree(hold)
        if row.SetScript then row:SetScript("OnSizeChanged", function(self, width) fitHold(self, width) end) end
    end
end

local function poolBind(row, index, rl)
    local e = entryAt(rl, index)
    local parts = row.qcParts
    if not (e and parts) then return nil end
    bindRow(parts, e)
    fitHold(row, nil, true)
    return Ed.RowSpec(e, rl.qcOnMove ~= nil)
end

local function poolRelease(row)
    local parts = row.qcParts
    row.qcParts = nil
    if row.SetScript then row:SetScript("OnSizeChanged", nil) end
    if parts and parts.hold and not parts.hold.__released then H().AceGUI:Release(parts.hold) end
end

-- After each step of a list's first build: its holder as tall as the rows built, the page laid out
-- again, the loading state under the last row, and gone once every row is built.
local function onListStep(rl, laid, count)
    local holder, ctx = rl.qcHolder, rl.qcCtx
    if holder then holder:SetHeight(rl:Height()) end
    local scroll = ctx and ctx.scroll
    if scroll and scroll.DoLayout then scroll:DoLayout() end
    if laid >= count then
        rl.qcFilling = nil
        if ctx and ctx.qcLoading and ctx.qcPool == rl then ctx.qcLoading:Hide() end
    elseif ctx and scroll and ctx.qcPool == rl then
        loadingFor(ctx, scroll)
    end
end

-- `fields` (the qc* fields a placed list carries) land on the list at its first count read, inside
-- the constructor's own Refresh, so its first build binds the entries and is stepped: a list whose
-- first Refresh counted none would end its stepped build there.
local function newList(parent, kinds, fields)
    local box = {}
    local rl = NS.MakeReorderPool(parent, {
        stride        = Ed.ROW_H,
        rowHeight     = Ed.ROW_H,
        handleIcon    = NS.Icon("segment"),
        handleTooltip = L["Drag to reorder"],
        count         = function(l)
            if fields then
                for k, v in pairs(fields) do l[k] = v end
                fields = nil
            end
            return l.qcEntries and #l.qcEntries or 0
        end,
        create        = createRow(kinds),
        bind          = poolBind,
        release       = poolRelease,
        restyle       = function(row) if row.qcParts then NS.SkinPaintAceTree(row.qcParts.hold) end end,
        -- Data indexes; the host's one write and one repaint (Library, then LIBRARY_CHANGED).
        onMove        = function(from, to)
            local l = box.rl
            if l and l.qcOnMove then l.qcOnMove(from, to) end
        end,
        -- The stepped first build, on the host fill's figures: a screen now, FILL_STEP rows a frame.
        firstRows     = Ed.FILL_FIRST,
        stepRows      = Ed.FILL_STEP,
        step          = { name = "QuickComms list", combat = "run" },
        onStep        = onListStep,
    })
    box.rl = rl
    if rl then lists[rl] = true end
    return rl
end

--- Give list `rl` back: its rows' widgets to AceGUI, the list parked on the attic, free for the next
--- body that draws key `key`'s list.
local function giveBack(key, rl)
    if not rl or rl.qcGiven then return end
    rl.qcGiven = true
    local ctx = rl.qcCtx
    if ctx and ctx.qcPool == rl then ctx.qcPool = nil end
    rl:Release()
    rl:Park()
    rl.qcEntries, rl.qcRead, rl.qcOnMove, rl.qcHolder, rl.qcCtx, rl.qcFilling = nil, nil, nil, nil, nil, nil
    Ed.free[key] = Ed.free[key] or {}
    local free = Ed.free[key]
    free[#free + 1] = rl
end

-- A list for key `key` on `parent`, carrying `fields` and bound to its entries: one given back by
-- another body, or a new one.
local function takeList(key, kinds, parent, fields)
    local free = Ed.free[key]
    local rl = free and table.remove(free)
    if not rl then return newList(parent, kinds, fields) end
    rl.qcGiven = nil
    for k, v in pairs(fields) do rl[k] = v end
    rl:Attach(parent)
    rl:Refresh()
    return rl
end

--- Give back every list drawn outside a recorded body on `ctx`. Run at the top of the page's draw,
--- before ClearScroll hands the holders back to AceGUI.
function Ed.ParkLoose(ctx)
    local loose = ctx and ctx.qcLoose
    if not loose then return end
    ctx.qcLoose = nil
    for _, item in ipairs(loose) do giveBack(item[1], item[2]) end
end

-- Size list `rl`'s holder to the rows bound, and note whether its first build still steps.
local function afterBind(rl)
    local holder = rl.qcHolder
    if holder then holder:SetHeight(rl:Height()) end
    local st = rl:Stats()
    rl.qcFilling = (st.laid or st.count) < st.count or nil
end

--- Stop every list's drag and first build (the stand-down). The list on a page on screen (its page's
--- own, still filling: a hide cuts the fill, a detach drops the page's hold) takes its build up again
--- at once: a page on screen is the player's, and finishes, as the What it sends table's does (FU-QC-REV).
function Ed.CancelLists()
    for rl in pairs(lists) do
        rl:Cancel()
        local ctx = rl.qcCtx
        if rl.qcFilling and ctx and ctx.qcPool == rl then
            rl:Refresh()
            afterBind(rl)
        end
    end
end

-- Bind list `rl` to the entries `read()` answers now (a kept body re-shown).
local function bindList(rl)
    rl.qcEntries = rl.qcRead()
    rl:Refresh()
    afterBind(rl)
end

-- Degraded (no pooled list in the library): the rows as plain AceGUI rows, no handle, no drag,
-- drawn a screen first and the rest stepped (Ed.Fill), as before the pool.
local function plainRows(ctx, h, scroll, entries)
    local kinds = glyphKinds(entries)
    local pieces = {}
    for i, e in ipairs(entries) do
        pieces[i] = function()
            h.RenderGrid(ctx, { { wide = true, make = function(_, into)
                local label, glyphs = buildRow(h, into, kinds, function() return e end)
                local parts = { label = label, glyphs = glyphs }
                bindRow(parts, e)
                hideAbsent(parts)
                return true
            end } }, scroll, { gap = false })
        end
    end
    local part, done = h.KeepDefer(ctx)
    Ed.Fill(ctx, scroll, pieces, done, part)
end

--- One uniform row per entry ({ id, label, icon = texture|nil, iconColor = "rrggbb"|nil, edit = fn|nil, editTooltip = string|nil,
--- remove = fn|nil, removeTooltip = string|nil, ghost = string|nil (the drag copy's text; default label) }): the library's handle in the gutter at the left, the
--- entry's icon (when set, a glyph in its color) and its label, then the edit and remove glyphs at the
--- right edge, every widget centered in the row (a Table layout: Ed.RowColumns, Ed.RowAlignV). With
--- `onMove(from, to)` the rows drag; the list's one write and one repaint are the host's (Library,
--- then LIBRARY_CHANGED). `entries` is the list, or a function answering it, read again when a kept
--- body is re-shown. On the library's pooled list (THE POOLED LISTS above); answers it, or nil.
function Ed.ReorderRows(ctx, pageKey, entries, onMove)
    local h = H()
    local scroll = h.EnsureScroll(ctx)
    if not (h.AceGUI and scroll) then return nil end
    local read = type(entries) == "function" and entries or function() return entries end
    local now = read()
    if not NS.HasReorderPool() then
        plainRows(ctx, h, scroll, now)
        return nil
    end
    local kinds = glyphKinds(now)
    local key = pageKey .. "|" .. table.concat(kinds, ",")
    local holder = h.AceGUI:Create("SimpleGroup")
    holder:SetLayout(nil)
    holder:SetFullWidth(true)
    NS.SkinOnRelease(holder, function(w) w:SetLayout("List") end)
    scroll:AddChild(holder)
    local rl = takeList(key, kinds, holder.content or holder.frame,
        { qcRead = read, qcEntries = now, qcOnMove = onMove, qcHolder = holder, qcCtx = ctx })
    if not rl then return nil end
    ctx.qcPool = rl
    afterBind(rl)
    if rl.qcFilling then
        local ls = loadingFor(ctx, scroll)
        if ls then ls:Show() end
    end
    local owned = h.KeepOwn(ctx, {
        onDetach = function(c)
            rl:Cancel()
            if c.qcPool == rl then c.qcPool = nil end
            if c.qcLoading then c.qcLoading:Hide() end
        end,
        onReshow = function(c)
            c.qcPool = rl
            bindList(rl)
            if scroll.DoLayout then scroll:DoLayout() end
            if rl.qcFilling then
                local ls = loadingFor(c, scroll)
                if ls then ls:Show() end
            end
        end,
        onRelease = function() giveBack(key, rl) end,
    })
    if not owned then
        ctx.qcLoose = ctx.qcLoose or {}
        ctx.qcLoose[#ctx.qcLoose + 1] = { key, rl }
    end
    return rl
end

-- ── the table (2026-10-18-builtins-as-groups-design.md, goal 3) ────────────────────────────────
--
-- A read-only two-column table: the Groups page's Preview, one row per callout, its name (with its
-- icon) in one cell and what it sends here in the other. Each row wears the reorder list's row box
-- on its own (LibKa0s-Widgets' W.RowBox, WidgetsReorder 9: the free list a reorder list's boxes come
-- from), so it has the Callouts table's fill, border and left and right edges, and nothing drags.
--
-- THE ROW'S LAYOUT is its own (Ed.TABLE_LAYOUT, Ed.LayoutTableRow), not AceGUI's Table: the text
-- wraps, and a Label's height follows its width only when SetWidth is called (OnWidthSet). The
-- Table layout anchors a fill cell's edges and measures its height in the same pass, so a wrapped
-- text would be measured at the width it was made with and spill out of its box. This layout sets
-- both widths first, then sizes the row to the taller cell (at least ROW_H, the Callouts table's
-- row) and centers each cell in it; a resize lays the rows out again with the new width.
Ed.TABLE_LAYOUT = addonName .. "TableRow"
-- The name cell is wide enough that AceGUI's Label keeps its icon left of its text (it stacks them
-- under 200px of text room); TABLE_PAD in from each side of the box, TABLE_GAP between the cells,
-- TABLE_VPAD above and below a text taller than one row.
Ed.TABLE_NAME_W, Ed.TABLE_PAD, Ed.TABLE_GAP, Ed.TABLE_VPAD = 220, 8, 12, 6
-- The header's gold (the client's NORMAL_FONT_COLOR, the field labels' and the tabs'): the skin's
-- text.heading, read at call time.
local HEADER_COLOR = "text.heading"

local function cellHeight(child)
    local f = child.frame
    return f.height or (f.GetHeight and f:GetHeight()) or 0
end

--- The table row's layout (AceGUI's layout contract: content, children): the name cell
--- TABLE_NAME_W wide, the text cell the width that leaves, the row the taller cell's height plus
--- TABLE_VPAD above and below, never under ROW_H, each cell centered in it.
function Ed.LayoutTableRow(content, children)
    local name, text = children[1], children[2]
    if not (name and text) then return end
    local width = content.width or (content.GetWidth and content:GetWidth()) or 0
    local textX = Ed.TABLE_PAD + Ed.TABLE_NAME_W + Ed.TABLE_GAP
    name:SetWidth(Ed.TABLE_NAME_W)
    text:SetWidth(math.max(width - textX - Ed.TABLE_PAD, 0))
    local tall = math.max(cellHeight(name), cellHeight(text))
    local rowH = math.max(Ed.ROW_H, tall + 2 * Ed.TABLE_VPAD)
    for _, cell in ipairs({ { name, Ed.TABLE_PAD }, { text, textX } }) do
        local f = cell[1].frame
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", content, "TOPLEFT", cell[2], -(rowH - cellHeight(cell[1])) / 2)
        f:Show()
    end
    if content.obj and content.obj.LayoutFinished then content.obj:LayoutFinished(nil, rowH) end
end

do
    local AceGUI = LibStub and LibStub("AceGUI-3.0", true)
    if AceGUI and AceGUI.RegisterLayout then AceGUI:RegisterLayout(Ed.TABLE_LAYOUT, Ed.LayoutTableRow) end
end

-- One table row's two labels into `into`, laid out by Ed.TABLE_LAYOUT.
local function tableRow(h, into, name, text)
    into:SetLayout(Ed.TABLE_LAYOUT)
    -- The row is a pooled SimpleGroup (RenderGrid's), and AceGUI's Release keeps a container's
    -- layout: give the pool back the constructor's "List", not this two-cell layout. The release
    -- runs after PauseLayout, so this lays nothing out; NS.SkinOnRelease (core/SkinSetup.lua)
    -- chains it before the skin's own restore, and the chain unhooks itself on release.
    NS.SkinOnRelease(into, function(w) w:SetLayout("List") end)
    local a, b = h.AceGUI:Create("Label"), h.AceGUI:Create("Label")
    a:SetText(name)
    b:SetText(text)
    into:AddChild(a)
    into:AddChild(b)
    return a, b
end

--- The table: per block ({ title = string|nil, rows = { { label, icon = texture|nil,
--- iconColor = "rrggbb"|nil, text = fn() -> string } } }) its title as a section heading when it
--- has one, then `header` ({ name, text }, the column headings in gold), then one boxed row per
--- entry. A block with no rows draws nothing. The texts are live (Ed.Live): a situation change or a
--- write sets each one that changed and lays the page out again, so a row grows or shrinks with its
--- text. Each data row wears the library's row box (NS.RowBox), given back when the row goes back
--- to AceGUI, so a kept body keeps its boxes and a released one gives them back. The rows after the
--- first screen are drawn into the body through O.KeepDefer's part, so a kept body holds every row.
--- Answers the table's record ({ cells, boxes }), also `ctx.qcTable`.
function Ed.TableRows(ctx, _, blocks, header)
    local h = H()
    local scroll = h.EnsureScroll(ctx)
    if not (h.AceGUI and scroll) then return nil end
    local cells = {}
    local record = { cells = cells, boxes = 0 }
    ctx.qcTable = record
    -- `boxed`: a data row wears the row box; the column header does not.
    local function grid(make, boxed)
        h.RenderGrid(ctx, { { wide = true, make = function(_, into)
            make(into)
            local box = boxed and NS.RowBox(into.frame)
            if box then
                record.boxes = record.boxes + 1
                NS.SkinOnRelease(into, function() NS.ReleaseRowBox(box) end)
            end
            return true
        end } }, scroll, { gap = false })
    end
    -- A heading, a column header or a row a piece, a screen of them now and the rest stepped (Ed.Fill).
    local pieces = {}
    for _, block in ipairs(blocks) do
        if #block.rows > 0 then
            if block.title then pieces[#pieces + 1] = function() h.Section(ctx, block.title) end end
            pieces[#pieces + 1] = function()
                grid(function(into)
                    local a, b = tableRow(h, into, header.name, header.text)
                    a:SetColor(NS.SkinColor(HEADER_COLOR, true))
                    b:SetColor(NS.SkinColor(HEADER_COLOR, true))
                end)
            end
            for _, e in ipairs(block.rows) do
                pieces[#pieces + 1] = function()
                    grid(function(into)
                        local shown = e.text()
                        local name, text = tableRow(h, into, e.label, shown)
                        if e.icon then
                            Ed.FramedImage(name, e.icon)
                            name:SetImageSize(ROW_ICON, ROW_ICON)
                        end
                        Ed.Tint(name.image, e.icon, e.iconColor)
                        -- As a reorder row's label: AceGUI's pool keeps the tint (options-ui-§19).
                        NS.SkinOnRelease(name, function(w)
                            if w.image then w.image:SetVertexColor(1, 1, 1, 1) end
                        end)
                        cells[#cells + 1] = { label = text, text = e.text, shown = shown }
                    end, true)
                end
            end
        end
    end
    if #pieces == 0 then return record end
    -- The texts drawn so far are live; a row drawn later reads its text as it is drawn.
    Ed.Live(ctx, function()
        local moved = false
        for _, c in ipairs(cells) do
            local now = c.text()
            if now ~= c.shown then
                c.shown = now
                c.label:SetText(now)
                moved = true
            end
        end
        if moved then scroll:DoLayout() end
    end)
    local part, done = h.KeepDefer(ctx)
    Ed.Fill(ctx, scroll, pieces, done, part)
    return record
end

-- ── pages ───────────────────────────────────────────────────────────────────────────────────

--- What a tab body's baked markup was drawn in: the look the library applied (NS.SkinApplied: the
--- source, the skin, Ignore settings panel). The editor pages bake their colors into strings (a
--- name's gold, the hint gray, the marks, the active dot, the table's header), and a string cannot
--- repaint, so every kept editor tab probes it (O.KeepProbe): a body drawn under another look is
--- built anew rather than re-shown. Read from the library, never resolved, so a probe costs no
--- allocation beyond the string.
function Ed.SkinStamp()
    return NS.SkinApplied()
end

--- The strip and the active tab, through the library's tabbed renderer with the page's host tabs. A
--- tab click runs the page's whole redraw (`rerender`), so the band comes first. On a kept page
--- (Ed.keep) every tab body is kept, one a member of `kind` (keepKey: the page's selection), and
--- each tab's draw takes the skin probe (Ed.SkinStamp).
function Ed.Tabs(ctx, pageKey, tabs, kind)
    local h = H()
    local kept = Ed.keep[pageKey] ~= nil
    if kept then
        for _, tab in ipairs(tabs) do
            local draw = tab.render
            if draw then
                tab.render = function(c, ...)
                    h.KeepProbe(c, Ed.SkinStamp)
                    return draw(c, ...)
                end
            end
        end
    end
    return h.RenderTabbedSchema(ctx, pageKey, nil, nil, { tabs = tabs, rerender = Ed.redraw[pageKey],
        keep = kept or nil, keepKey = (kept and kind) and function() return tostring(Ed.Selected(kind)) end or nil })
end

--- Register one editor page (options-ui-§3, §5): its canvas, a body built on first show, its place in
--- the sidebar and its Defaults button (`defaults = { tooltip, onClick(ctx) }`; options-ui-§13: its
--- blast radius is the selected member). `render(ctx)` draws the band, the strip and the active tab.
--- `hooks` (optional) = { onShow, onHide }: run after the panel's own OnShow and OnHide (insecure
--- hooks on the page's own canvas), each time the page is shown or hidden. `hooks.keep`: the page's
--- tab bodies are kept (KEPT TABS above): true runs every structural refresh as a view switch,
--- "member" only a view refresh (Ed.RequestRefresh(true)).
function Ed.RegisterPage(pageKey, title, frameSuffix, render, defaults, hooks)
    local keep = hooks and hooks.keep
    Ed.keep[pageKey] = (keep == "member" and "member") or (keep and true) or nil
    local label = title .. " page"
    local draw
    -- Each draw is timed (NS.TimeOpen): the first against the open budget, every later one (a tab
    -- click, a structural refresh, a group switch) against the transition budget.
    local function redraw(ctx)
        local kind = ctx.qcDrawn and "transition" or "open"
        ctx.qcDrawn = true
        return NS.TimeOpen(label, kind, draw, ctx)
    end
    function draw(ctx)
        -- A list no body carries goes back before ClearScroll hands its holder to AceGUI; a body's
        -- list is the library's to keep or let go (O.KeepOwn, Ed.ReorderRows).
        Ed.ParkLoose(ctx)
        ctx.qcFill, ctx.qcPool, ctx.qcTable = nil, nil, nil   -- a fill under way belongs to the body this clears
        if ctx.qcLoading then ctx.qcLoading:Hide() end
        H().ClearScroll(ctx)
        ctx.qcLive = {}
        Ed.built[pageKey] = ctx
        render(ctx)
    end
    Ed.redraw[pageKey] = redraw
    H().RegisterOptionsPage(pageKey, title, function(parentCategory)
        local h = H()
        local ctx = h.CreatePanel(addonName .. frameSuffix, title, {
            pageKey = pageKey, defaultsButton = true, defaultsTooltip = defaults.tooltip })
        ctx.panel.defaultsOnClick = function() defaults.onClick(ctx) end
        h.SetRenderer(ctx, redraw)
        Ed.pages[pageKey] = ctx
        local panel = ctx.panel
        if panel and panel.HookScript then panel:HookScript("OnHide", function() Ed.CutFill(ctx) end) end
        if hooks and panel and panel.HookScript then
            if hooks.onShow then panel:HookScript("OnShow", hooks.onShow) end
            if hooks.onHide then panel:HookScript("OnHide", hooks.onHide) end
        end
        local category = _G.Settings.RegisterCanvasLayoutSubcategory(parentCategory, ctx.panel, title)
        Ed.categories[pageKey] = category
        return category
    end)
end

--- Open the settings window on one editor page (groups polish R4: a pad title's right-click). The
--- library's OpenOptionsPanel opens the main category only, so this is the host's own OpenToCategory
--- wrapper (LibKa0s O.SelectTab's note), with the same combat gate: in combat it goes through
--- QC:OpenSettings, whose OpenOptionsPanel prints the settings refusal and opens nothing. A page
--- whose category has no id (none registered yet) opens the main category instead.
--- @return boolean opened
function Ed.OpenPage(pageKey)
    if NS.Compat.InCombat() then
        QC:OpenSettings()
        return false
    end
    if Settings.Register then Settings.Register() end
    local category = Ed.categories[pageKey]
    local id = category and category.GetID and category:GetID()
    if not (id and _G.Settings and _G.Settings.OpenToCategory) then
        QC:OpenSettings()
        return true
    end
    _G.Settings.OpenToCategory(id)
    return true
end

-- ── acts ────────────────────────────────────────────────────────────────────────────────────

local DELETE_POPUP = "QUICKCOMMS_DELETE_MEMBER"

--- Ask before deleting `name`; `onAccept` runs only when the player accepts. Every caller is a
--- settings page, so the act is refused in combat twice (options-ui-§2, LibKa0s Options minor 41):
--- on the press, before the popup opens, and again at Yes, since a popup opened before the pull
--- sits at DIALOG above the page's combat cover and can be accepted in it. Both ask the library's
--- O.RefuseInCombat, which prints its one gray notice per combat; nothing is printed here.
--- `text` (optional, with one %s for the name) says more than the plain question, as a group's
--- delete does about its callouts; each ask sets the text afresh.
function Ed.ConfirmDelete(name, onAccept, text)
    if H().RefuseInCombat("delete", name) then return end
    StaticPopupDialogs[DELETE_POPUP] = StaticPopupDialogs[DELETE_POPUP] or {
        button1      = YES or "Yes",
        button2      = NO or "No",
        timeout      = 0,
        whileDead    = true,
        hideOnEscape = true,
        preferredIndex = 3,
        -- The popup's data: { name, act }.
        OnAccept     = function(_, data)
            if type(data) ~= "table" or type(data.act) ~= "function" then return end
            if H().RefuseInCombat("delete", data.name) then return end
            data.act()
        end,
    }
    -- Over the preview dial and the modals while shown (settings/ModalWindow.lua CONFIRMS, QC-06).
    Settings.ModalWindow.LiftConfirm(StaticPopupDialogs[DELETE_POPUP])
    StaticPopupDialogs[DELETE_POPUP].text = text or L["Delete '%s'? This cannot be undone."]
    StaticPopup_Show(DELETE_POPUP, name, nil, { name = name, act = onAccept })
end
