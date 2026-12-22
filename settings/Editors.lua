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
-- THE REORDER LISTS are LibKa0s-Widgets' ReorderList (options-ui-§18): one controller per page,
-- canceled at the top of every render (RegisterPage's redraw, which a tab click also runs through
-- `rerender`) before ClearScroll gives the row frames back to AceGUI. Without the library there is
-- no handle and the list does not drag: the accepted degradation, with no host-drawn arrows. They
-- stay on ReorderList, not the pooled ReorderPool (LibKa0s#161): the rows are AceGUI widgets drawn by
-- the stepped fill, and the table's rows vary in height; the reasons are at NS.MakeReorderList
-- (core/WidgetsSetup.lua) and in docs/ARCHITECTURE.md.
--
-- KEPT TABS (LibKa0s#160, OptionsTabbed 5; owner ruling R17). A page registered with `keep` (its
-- RegisterPage hooks, and `keep = true` on its RenderTabbedSchema) keeps the body of a tab the player
-- leaves, and the structural refresh below runs it as a view switch, so a profile change re-shows
-- the tab on screen with its values re-read. Only Auto-thank is kept: its tabs are schema rows, each
-- with a refresher. The Groups, Pad and Dial pages are not: a render cancels the page's reorder
-- controller and starts its live lines (Ed.Live) afresh, the band's picker changes what every tab
-- draws, and the stepped fill (Ed.Fill) is the host's own, so a re-shown body would drag nothing and
-- keep stale lines. The reasons are recorded in docs/revendor/2026-12-22-v1.138.0/06_REVIEW_ADDENDUM.md.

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
Ed.pages, Ed.built, Ed.reorders, Ed.redraw, Ed.categories = {}, {}, {}, {}, {}
Ed.keep = {}   -- [pageKey] = true for a page whose tab bodies are kept (KEPT TABS above)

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

local pending, lastActive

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

--- One structural refresh of every built editor page, on the next frame, however many changes ask.
--- Nothing is scheduled while no page body has been built (a player who never opens the settings).
function Ed.RequestRefresh()
    if pending or next(Ed.built) == nil then return end
    pending = QC:ScheduleTimer(function()
        pending = nil
        lastActive = activeKey()
        local h = H()
        if not (h and h.RefreshPanel) then return end
        for pageKey, ctx in pairs(Ed.built) do
            if Ed.keep[pageKey] and h.ViewSwitch then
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
function Ed.Live(ctx, fn)
    ctx.qcLive = ctx.qcLive or {}
    ctx.qcLive[#ctx.qcLive + 1] = fn
    if ctx.refreshers then ctx.refreshers[#ctx.refreshers + 1] = fn end
end

function Ed.RefreshLive()
    for _, ctx in pairs(Ed.built) do
        for _, fn in ipairs(ctx.qcLive or {}) do pcall(fn) end
    end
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
    pending, lastActive = nil, nil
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

--- A member's Position block for its Layout tab: the X and Y rows, and the hook that draws Reset
--- under them, from the options library's composer (LibKa0s#59). The stored point is one table row, so
--- the rows bind to it rather than name a path. They stay typed boxes, not the composer's sliders: a
--- point takes any place on the screen, and the seam's refusal, printed by `spec.setOffset`, is put
--- back by the refresh every row write runs.
--- @param spec table page; group (optional, the tab: L["Layout"] by default, the Dial's L["Layout and
---   animation"]); point() the point as an array; setOffset(axis, text); tooltip; resetText;
---   resetTooltip; onReset
--- @return table rows, function|nil hook key the hook by L["Position"] in RenderRows' afterSubgroup
function Ed.PositionRows(spec)
    local rows, hook = H().PositionBlock({
        page = spec.page, group = spec.group or L["Layout"], subgroup = L["Position"],
        labels = { x = L["X offset"], y = L["Y offset"] },
        tooltips = { x = spec.tooltip, y = spec.tooltip },
        bind = {
            get = function(axis) return tostring(spec.point()[OFFSET_INDEX[axis]]) end,
            set = function(axis, text) return spec.setOffset(axis, text) end,
        },
        resetText = spec.resetText, resetTooltip = spec.resetTooltip, onReset = spec.onReset,
    })
    for _, row in ipairs(rows) do row.type, row.dialogControl = "string", "EditBox" end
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

function Ed.CancelReorder(pageKey)
    local r = Ed.reorders[pageKey]
    Ed.reorders[pageKey] = nil
    if r then r:Cancel() end
end

local function newReorder(pageKey, onMove)
    -- NS.MakeReorderList hands the owner in: the ghost and drop line wear this addon's skin (skinning-§1).
    local r = NS.MakeReorderList{
        stride        = Ed.ROW_H,
        handleIcon    = NS.Icon("segment"),
        handleTooltip = L["Drag to reorder"],
        onMove        = onMove,
    }
    if not r then return nil end
    Ed.reorders[pageKey] = r
    return r
end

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
-- A long list on an editor page (the Groups page's Callouts rows, its What it sends table) draws its
-- first Ed.FILL_FIRST pieces (a row, a heading) in the frame that asked, about a screen, and the rest
-- Ed.FILL_STEP a frame after, with a LibKa0s LoadingState under the last row drawn meanwhile. A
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
--- stepped. Answers how many were drawn in this frame.
function Ed.Fill(ctx, scroll, pieces, done)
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
    local function step()
        if ctx.qcFill ~= token then return end
        run(Ed.FILL_STEP)
        if scroll.DoLayout then scroll:DoLayout() end
        if i < #pieces then
            loadingFor(ctx, scroll)
            QC:ScheduleTimer(step, 0)
            return
        end
        ctx.qcFill = nil
        if ls then ls:Hide() end
        if done then done() end
    end
    QC:ScheduleTimer(step, 0)
    return drawn
end

--- Whether a page's fill is still under way (tests, diagnostics).
function Ed.Filling(ctx)
    return ctx ~= nil and ctx.qcFill ~= nil
end

--- The page's hide stops a fill still under way (performance-§13: deferred work ends on hide) and
--- marks the page owed a draw, so its next show draws the list whole rather than a part of it. A
--- stand-down needs nothing of its own: a page on screen is the player's, and finishes; a hidden one
--- was cut here. PL-R-QuickComms review.
function Ed.CutFill(ctx)
    if not (ctx and ctx.qcFill) then return false end
    ctx.qcFill = nil
    if ctx.qcLoading then ctx.qcLoading:Hide() end
    local h = H()
    if h and h.RefreshPanel then h.RefreshPanel(ctx, true) end
    return true
end

--- One uniform row per entry ({ id, label, icon = texture|nil, iconColor = "rrggbb"|nil, edit = fn|nil, editTooltip = string|nil,
--- remove = fn|nil, removeTooltip = string|nil, ghost = string|nil (the drag copy's text; default label) }): the library's handle in the gutter at the left, the
--- entry's icon (when set, a glyph in its color) and its label, then the edit and remove glyphs at the
--- right edge, every widget centered in the row (a Table layout: Ed.RowColumns, Ed.RowAlignV). With
--- `onMove(from, to)` the rows drag; the list's one write and one repaint are the host's (Library,
--- then LIBRARY_CHANGED).
function Ed.ReorderRows(ctx, pageKey, entries, onMove)
    local h = H()
    local scroll = h.EnsureScroll(ctx)
    if not (h.AceGUI and scroll) then return end
    local built, items = {}, {}
    for i, e in ipairs(entries) do
        items[i] = { wide = true, make = function(_, into)
            local AceGUI = h.AceGUI
            local glyphs = (e.edit and 1 or 0) + (e.remove and 1 or 0)
            -- A fresh table per row: the layout turns its number columns into tables, and AceGUI
            -- clears userdata when the row goes back to the pool (Create resets the layout).
            into:SetLayout("Table")
            into.userdata.table = { columns = Ed.RowColumns(glyphs), alignV = Ed.RowAlignV }
            into:SetAutoAdjustHeight(false)
            into:SetHeight(Ed.ROW_H)
            local gutter = AceGUI:Create("Label")
            gutter:SetText("")
            gutter:SetWidth(Ed.HANDLE_W)
            into:AddChild(gutter)
            -- AceGUI's Label draws its image left of its text.
            local label = AceGUI:Create("Label")
            label:SetText(e.label)
            if e.icon then
                Ed.FramedImage(label, e.icon)
                label:SetImageSize(ROW_ICON, ROW_ICON)
            end
            label:SetWidth(LABEL_W)
            textToCellEdge(label)
            Ed.Tint(label.image, e.icon, e.iconColor)
            -- AceGUI's Label never resets its image's color on acquire, and its pool is shared with
            -- every addon: put the tint back to white when the row is released (options-ui-§19),
            -- chained before the skin's own restore (NS.SkinOnRelease, core/SkinSetup.lua).
            NS.SkinOnRelease(label, function(w)
                if w.image then w.image:SetVertexColor(1, 1, 1, 1) end
            end)
            into:AddChild(label)
            if e.edit then addGlyph(h, into, "edit", e.edit, e.editTooltip) end
            if e.remove then addGlyph(h, into, "remove", e.remove, e.removeTooltip) end
            built[#built + 1] = { group = into, entry = e }
            return true
        end }
    end
    -- A row a piece, a screen of them now and the rest stepped (Ed.Fill); each row joins the drag list
    -- as it is drawn, so a drag in the rows already shown works while the rest fill in.
    local r = onMove and newReorder(pageKey, onMove) or nil
    if r then r:Finish(scroll.content or scroll.frame) end
    local pieces = {}
    for i, item in ipairs(items) do
        pieces[i] = function()
            local before = #built
            h.RenderGrid(ctx, { item }, scroll, { gap = false })
            local b = built[before + 1]
            if r and b then r:AddRow(b.group.frame, { ghostText = b.entry.ghost or b.entry.label }) end
        end
    end
    Ed.Fill(ctx, scroll, pieces)
end

-- ── the table (2026-10-18-builtins-as-groups-design.md, goal 3) ────────────────────────────────
--
-- A read-only two-column table: the Groups page's Preview, one row per callout, its name (with its
-- icon) in one cell and what it sends here in the other. Each row is the reorder list's row box
-- (LibKa0s-Widgets' ROW_BOX, through a ReorderList whose rows have no handle), so it has the
-- Callouts table's fill, border and left and right edges.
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
--- text. One box list for the whole call, kept as the page's (Ed.reorders), so the redraw that
--- clears the page gives every box back.
function Ed.TableRows(ctx, pageKey, blocks, header)
    local h = H()
    local scroll = h.EnsureScroll(ctx)
    if not (h.AceGUI and scroll) then return end
    local cells = {}
    local r = newReorder(pageKey, nil)
    if r then r:Finish(scroll.content or scroll.frame) end
    -- `boxed`: a data row wears the reorder list's row box; the column header does not.
    local function grid(make, boxed)
        h.RenderGrid(ctx, { { wide = true, make = function(_, into)
            make(into)
            if r and boxed then r:AddRow(into.frame, { draggable = false }) end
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
    if #pieces == 0 then return end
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
    Ed.Fill(ctx, scroll, pieces)
end

-- ── pages ───────────────────────────────────────────────────────────────────────────────────

--- The strip and the active tab, through the library's tabbed renderer with the page's host tabs. A
--- tab click runs the page's whole redraw (`rerender`), so the reorder cancel and the band come first.
function Ed.Tabs(ctx, pageKey, tabs)
    return H().RenderTabbedSchema(ctx, pageKey, nil, nil, { tabs = tabs, rerender = Ed.redraw[pageKey] })
end

--- Register one editor page (options-ui-§3, §5): its canvas, a body built on first show, its place in
--- the sidebar and its Defaults button (`defaults = { tooltip, onClick(ctx) }`; options-ui-§13: its
--- blast radius is the selected member). `render(ctx)` draws the band, the strip and the active tab.
--- `hooks` (optional) = { onShow, onHide }: run after the panel's own OnShow and OnHide (insecure
--- hooks on the page's own canvas), each time the page is shown or hidden. `hooks.keep`: the page's
--- tab bodies are kept (KEPT TABS above), so its structural refresh runs as a view switch.
function Ed.RegisterPage(pageKey, title, frameSuffix, render, defaults, hooks)
    Ed.keep[pageKey] = (hooks and hooks.keep) and true or nil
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
        Ed.CancelReorder(pageKey)
        ctx.qcFill = nil   -- a fill under way belongs to the body this clears (Ed.Fill)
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
