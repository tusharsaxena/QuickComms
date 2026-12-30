local addonName, NS = ...
-- settings/CalloutPopup.lua — the callout popup (callouts-owned-by-groups spec, "The callout popup"):
-- one user group's callout, new or listed, edited as a draft and saved as one act.
--
--     window   Blizzard's settings window (title "Ka0s Quick Comms")             (its close X)
--     header   New callout / Edit callout, the gold rule under it
--     body     Name and Channel side by side, then Text across both columns (the member rows'
--              labels, read and written on the draft; Text is a multi-line box, one wording per
--              line, QC-1), with an info glyph beside the Text label
--              whose tooltip lists the tokens; then the emote picker across both columns, then
--              Ping and Raid marker side by side (combined actions §7, CA-M2-7: a callout's
--              four action slots); then World marker in the left column (R8-QC1); then Macro across both columns (QC-8: the fifth action, a
--              multi-line box of macro lines); then Cooldown in the left column (QC-3: the callout's own
--              cooldown, or Profile default); then the icon under its "Icon" label (the icon as
--              drawn, Choose icon…, which opens the icon browser over the popup, and a glyph's color
--              swatch: there is no Icon text box), What it sends (the baked line), then Save and Cancel, and under them the
--              line that names a field Save refused
--
-- THE ACTIONS (combined actions §7, CA-M2-7): a callout sends a Line, an emote, a ping and a marker
-- on one press, each optional. The Line is Channel and Text; Channel None (the gameEmote kind,
-- renamed by D10) is no Line, and the Text box is not drawn, so Save writes `text = ""` (a hidden
-- box keeps nothing). The emote picker (QFE-E2) is always drawn: a dropdown whose button opens the
-- library's cascading menu (W.ContextMenu) on None and the client's emotes A to Z (Emotes.Tree: letter
-- runs, then ranges, at most 10 rows a level and 15 emotes a leaf; owner, 2026-11-13), a voice emote
-- marked. A pick sets the draft's `emote`, None clears it; a name that is empty or still the last
-- pick's command takes the new command. Ping and Raid marker are the member rows' own
-- dropdowns, None first. The Macro box (QC-8, owner ruling 2026-12-13) holds the player's own macro
-- lines, raw: what is typed reaches the draft as it is typed, as the Text box's does, and Save stores
-- it cleaned (Bake.CleanMacro: blank lines and stray spaces dropped). It bakes last, into what the
-- other actions leave of the 255 bytes, and nothing in it is filled in.
--
-- THE WORDINGS (QC-1, owner ruling 2026-12-13; modules/Variants.lua): the Text box is one multi-line
-- box, one wording per line. Its first line is the draft's `text` and every further line one of its
-- `variants` (Variants.Split; Variants.Join fills the box), and each send picks one wording at
-- random. Enter starts a new line, so what is typed reaches the draft as it is typed and redraws
-- only What it sends, never the box under the caret. Each wording is checked as the text is, against
-- the 255-byte cap on its own. `variants` is no member row: Save writes it with Variants.Set (an
-- edit) or Library.CreateCalloutIn (Add), inside the same act.
--
-- THE DRAFT is a plain copy of the callout's fields (its emote, ping and marker among them) and its icon's glyph color (blank for Add:
-- an empty name and text, Smart group, no icon, no color), and every control writes it, never the
-- profile. An icon that is no glyph drops the draft's color, as the stored callout would. The
-- preview bakes the draft, and the token tooltip reads its channel when it shows, so both follow
-- each edit before anything is saved. Name is a plain EditBox made here (nameBox): the library's
-- maker draws a text row as a save box, which would read Saved on a draft nobody has saved, and this
-- editor's own Save is the save (options-ui-§36). It commits to the draft on Enter, and what a box shows that Enter did not commit is taken into the draft before any
-- other write and by Save, so a typed name is never lost to a pick or to a click on Save. Save checks
-- the draft with the member rows' own validators, then writes it as ONE act (Library.Batch): an edit writes each
-- field that differs from the copy taken when the popup opened, through the seam, by id; Add is
-- Library.CreateCalloutIn at the end of the group. A slash write to the same callout meanwhile is not
-- merged: Save writes only what the draft changed. Cancel, the close mark and Escape drop the draft,
-- and so do the settings window hiding, a profile change and the callout ceasing to exist, so a
-- Cancel never leaves a half-saved or empty callout behind.
--
-- THE LOOK is the settings window's. The window is settings/ModalWindow.lua's: Blizzard's own
-- SettingsFrameTemplate (its background, its border with the window title, its close X), and inside
-- it the library's panel factory draws a page's header (title and gold rule); the body is drawn with the same Helpers,
-- picker and button pair as a page, into a plain AceGUI container rather than a scroll frame: the
-- popup has no scrollbar, and the window's height follows the laid-out body (fit, after every
-- refresh and every error line). It is not a page (no sidebar entry, no banner, no Defaults). A
-- client without the template gets the old look: a plain frame, Blizzard's dialog edge and the
-- shared close mark. Pop.chrome keeps the window's chrome for the skin to paint. FULLY MODAL: a full-screen
-- click-catcher under it covers the settings window, so the page underneath cannot change while a
-- draft is open. Only one popup exists, built on its first Open.

local QC = NS.addon
local Settings = QC.Settings
local Ed = Settings.Editors
local C = Settings.Callouts
local L = NS.L

Settings.CalloutPopup = Settings.CalloutPopup or {}
local Pop = Settings.CalloutPopup

-- The member rows the popup draws, in order, and every field the draft carries (the icon and its
-- color are drawn by the icon chooser, not as rows: the callout.icon row stays, for /qc).
local FIELDS = { "name", "channel", "text", "ping", "marker", "worldMarker", "macro", "cooldown" }
Pop.FIELDS = FIELDS
local DRAFT = { "name", "text", "channel", "emote", "ping", "marker", "worldMarker", "macro", "cooldown", "icon",
    "iconColor" }
Pop.DRAFT = DRAFT
-- The draft fields whose none is nil in the draft and false in the profile (a cooldown's none is the
-- profile's default, QC-3; its 0 is a cooldown of none and stays 0).
local NONE_NIL = { icon = true, iconColor = true, emote = true, ping = true, marker = true, worldMarker = true,
    macro = true, cooldown = true }
local WIDTH, HEIGHT = 560, 640   -- HEIGHT until the first fit
-- The page's body starts this far under the panel's top: the library's header (HEADER_HEIGHT, 54)
-- plus its 8 (Options.lua, CreatePanel). The laid-out body sits CHROME_GAP under that, as a page's
-- scroll does, CONTENT_X in from both sides (the pages' left inset, CONTENT_LEFT; there is no
-- scrollbar gutter), with BODY_BOTTOM under it. HEADER_HEIGHT and CONTENT_LEFT are LibKa0s
-- INTERNAL layout keys, and the 8 is not a key at all, restated here because the library publishes
-- none of them (an upstream candidate: a published body offset, or a no-scroll body);
-- tests/test_callout_popup.lua reads BODY_TOP off the body anchor of the panel CreatePanel builds
-- and CONTENT_X from lib.LAYOUT, so a re-vendor that moves any of them turns it red.
local BODY_TOP, CONTENT_X, BODY_BOTTOM = 62, 12, 12
-- The refused-field line's color token: sem.badAlt, today's |cffff4040 on Ka0s Default, built into
-- the escape when the line is written (QC-02). The line is an AceGUI row of the popup's page, so it
-- reads the panel Scope as that page's controls do (D-03): Ka0s Default's red while the owner ignores
-- its settings panel (the default), the skin's otherwise; the window around it is the skin's (D-01).
local ERROR_TOKEN = "sem.badAlt"
-- The gap between the preview and the button pair, a section's worth (two row gaps).
local BUTTONS_GAP = 16
-- The token glyph: GLYPH_GAP right of the Text label's last letter, as tall as the label's letters
-- (its font's size, kept within GLYPH_MIN to GLYPH_MAX).
local GLYPH_GAP, GLYPH_MIN, GLYPH_MAX = 4, 10, 12
-- THE COLUMNS. Name and Channel, the icon's Choose icon… and its swatch, and Save and Cancel share
-- two columns, each the library's button-pair width (Helpers.BUTTON_PAIR_REL of the body, the width
-- InlineButtonPair gives Save and Cancel, options-ui-§8), and the gutter between them is the room
-- the pair leaves (column and gutter, below); Text and the What it sends rule span both. AceGUI draws an
-- EditBox's box and a Button's art EDGE in from the widget's left and right edges, so EDGE is where
-- every visible left edge sits: each field's label is moved EDGE in (AceGUI puts it at 0), the
-- Channel dropdown DROPDOWN_NUDGE left (its art starts that much further in than an EditBox's), the
-- icon EDGE in (alignChooser), the What it sends rule EDGE in from both sides (AceGUI's Heading draws it
-- 3 in), and the preview and error lines EDGE in (textLine).
local EDGE, DROPDOWN_NUDGE = 2, 2

-- The open popup's state: the group, the callout (nil for Add), the draft and its baseline.
local gid, cid, draft, baseline
local ctx, errorRow
-- The plain container the body is laid out in (ctx.scroll), and where the page sits in the window.
local body, inset
-- The popup's text boxes by field, and the text each last showed of the draft (see flush).
local boxes, shown = {}, {}
-- What each widget the popup moved puts back when AceGUI takes it back (see onRelease).
local releasing = setmetatable({}, { __mode = "k" })

local function H() return Settings.Helpers end

local function copyFields(c)
    local out = {}
    for _, f in ipairs(DRAFT) do
        out[f] = c[f]
        if NONE_NIL[f] and out[f] == false then out[f] = nil end
    end
    out.variants = NS.Variants.Copy(c.variants)
    return out
end

-- Whether two variants lists hold the same wordings (nil and empty alike).
local function sameVariants(a, b)
    a, b = NS.Variants.Copy(a) or {}, NS.Variants.Copy(b) or {}
    if #a ~= #b then return false end
    for i = 1, #a do
        if a[i] ~= b[i] then return false end
    end
    return true
end

-- Put every control and line the popup draws back to the draft (a draft write is no seam write, so
-- nothing else refreshes them).
local function refresh()
    for _, fn in ipairs(ctx and ctx.refreshers or {}) do pcall(fn) end
end

local function put(field, value, row)
    -- The Text box holds every wording, one per line (THE WORDINGS).
    if field == "text" then
        draft.text, draft.variants = NS.Variants.Split(value)
        return
    end
    -- The Macro box (QC-8): kept as typed (a trailing newline too), cleaned by the seam at Save; a box
    -- with no line in it is no macro.
    if field == "macro" then
        draft.macro = NS.Bake.HasMacro({ macro = value }) and value or nil
        return
    end
    if row and type(row.normalize) == "function" then value = row.normalize(value) end
    if NONE_NIL[field] and value == false then value = nil end
    draft[field] = value
    if field == "icon" and not NS.Library.IsGlyph(value) then draft.iconColor = nil end
end

-- Take into the draft what the player typed in a box and did not commit with Enter: a box whose
-- text is not what it last showed of the draft. Clicking Save is the commit gesture here, and any
-- other draft write, or a seam write (it refreshes the popup with every rendered panel), would
-- otherwise put each box back over the typed text.
local function flush()
    if not draft then return end
    for field, box in pairs(boxes) do
        local text = box:GetText() or ""
        if text ~= tostring(shown[field] or "") then
            put(field, text, Ed.Row("callout." .. field))
            shown[field] = text
        end
    end
end

local render
local function isGameEmote(d) return d ~= nil and NS.Channels.IsGameEmote(d.channel) end

local function setField(field, value, row)
    if not draft then return end
    flush()
    local was = isGameEmote(draft)
    put(field, value, row)
    -- Into or out of Game emote the body changes shape (the Text box or the emote picker): drawn again.
    if field == "channel" and was ~= isGameEmote(draft) then return render() end
    refresh()
end

--- The member rows, by field, bound to the draft: each a copy with no path and its own get and set
--- (LibKa0s draws a path-less row through them), so the popup shows the rows' own labels, help and
--- channel list and writes nothing until Save.
local function draftRows()
    local out = {}
    for _, field in ipairs(FIELDS) do
        local row = Ed.Row("callout." .. field)
        local copy = {}
        for k, v in pairs(row) do copy[k] = v end
        copy.path, copy.validate, copy.onChange = nil, nil, nil
        copy.get = function()
            -- Text shows every wording, one per line (THE WORDINGS).
            if field == "text" then
                shown.text = draft and NS.Variants.Join(draft) or ""
                return shown.text
            end
            shown[field] = draft and draft[field]
            -- A dropdown's none (nil in the draft) is its first choice: Ping's "none", Marker's -1,
            -- Cooldown's Profile default (-1).
            if shown[field] == nil and copy.values then return copy.values[1].value end
            return shown[field]
        end
        copy.set = function(value) setField(field, value, row) end
        out[field] = copy
    end
    return out
end

-- THE CHECK (combined actions §7, CA-M2-8): the draft's name, then each action, then the action rule,
-- then the channel and the icon, each its own small function. A failure answers the field, the label
-- the player reads it under (nil for the rule, which names itself) and why.

-- The Line, only when Channel is not None: text that is a string, and at most MAX_BYTES bytes as the
-- bake counts it (Bake.DraftLength: the channel's prefix and each live token's nominal bytes too, so
-- a saved Line can bake; the caps are bytes, the box's maxLetters counts letters). An empty Line is
-- no Line, which the action rule judges, so a ping-only callout on a chat channel still saves.
-- Each further wording (QC-1) is held to the same check, and named by its line in the box.
local function checkWording(row, value, channel)
    local ok, why = row.validate(value)
    if ok and NS.Bake.DraftLength(value, channel) > NS.Bake.MAX_BYTES then
        ok, why = false, L["Too long: with its channel and tokens, a line is at most %d bytes."]:format(NS.Bake.MAX_BYTES)
    end
    return ok, why
end

local function checkLine(d)
    if isGameEmote(d) then return nil end
    local text = Ed.Row("callout.text")
    local ok, why = checkWording(text, d.text, d.channel)
    if not ok then return "text", text.label, why end
    local variants = d.variants or {}
    if #variants + 1 > NS.Variants.MAX then
        return "text", text.label, L["At most %d wordings, one per line."]:format(NS.Variants.MAX)
    end
    for i, v in ipairs(variants) do
        ok, why = checkWording(text, v, d.channel)
        if not ok then return "text", L["%s, line %d"]:format(text.label, i + 1), why end
    end
    return nil
end

-- The emote, only when one is set: a token the picker could have picked.
local function checkEmote(d)
    if d.emote and not Ed.Row("callout.emote").validate(d.emote) then
        return "emote", L["Emote (optional)"], L["Pick an emote from the list."]
    end
    return nil
end

-- A ping or a marker, only when set, by its member row's own check.
local function checkChoice(field)
    return function(d)
        if d[field] == nil then return nil end
        local row = Ed.Row("callout." .. field)
        local ok, why = row.validate(d[field])
        if not ok then return field, row.label, why end
        return nil
    end
end
local checkPing, checkMarker, checkCooldown = checkChoice("ping"), checkChoice("marker"), checkChoice("cooldown")
local checkMacro, checkWorldMarker = checkChoice("macro"), checkChoice("worldMarker")

local function checkActions(d)
    if not NS.Library.HasAction(d) then return "noAction", nil, NS.Library.ACTION_WHY.noAction end
    return nil
end

local function checkName(d)
    local name = Ed.Row("callout.name")
    local ok, why = name.validate(d.name)
    if not ok then return "name", name.label, why end
    return nil
end

local function checkChannel(d)
    local channel = Ed.Row("callout.channel")
    local ok, why = channel.validate(d.channel)
    if not ok then return "channel", channel.label, why end
    return nil
end

-- The icon has no box to name: the error names the chooser under its "Icon" label.
local function checkIcon(d)
    if not NS.Library.ValidIcon(d.icon) then
        return "icon", L["Icon"], L["That is not a texture. Click Choose icon… and pick another."]
    end
    if not NS.Library.ValidIconColor(d.iconColor) then
        return "iconColor", Ed.Row("callout.iconColor").label, L["An icon color is six hex digits (rrggbb), or empty for none."]
    end
    return nil
end

local CHECKS = { checkName, checkLine, checkEmote, checkPing, checkMarker, checkWorldMarker, checkMacro, checkCooldown,
    checkActions,
    checkChannel, checkIcon }

-- Check the draft. Answers the field that failed, its label and why, or nil.
local function check(d)
    for _, fn in ipairs(CHECKS) do
        local field, label, why = fn(d)
        if field then return field, label, why end
    end
    return nil
end

-- Size the window to the body: lay it out (AceGUI's List layout sets the container's height to its
-- children's), then measure it. Run after every refresh and every error line, so a preview that
-- gains a line or an error that appears grows the window rather than spilling out of it.
local function fit()
    if not (body and Pop.frame) then return end
    if body.DoLayout then body:DoLayout() end
    local h = body.frame:GetHeight() or 0
    local gap = H().CHROME_GAP or 8
    Pop.frame:SetHeight(inset.top + BODY_TOP + gap + h + BODY_BOTTOM + inset.bottom)
end

local function showError(text)
    if errorRow then errorRow:SetText(text and ((NS.SkinEscape(ERROR_TOKEN, true) or "") .. text .. "|r") or "") end
    fit()
end

-- The token tooltip: every token the draft's channel offers, one line each (C.TokenHelp), read
-- when it shows, so a channel picked since the render is the one it lists. Its lines are the
-- tooltip tokens (QC-02): the title gtip.value, each token gtip.title and what it fills in
-- gtip.value (white and gold on Ka0s Default, as typed before); the frame stays Blizzard's. It is
-- the page's tooltip (its glyph sits on the Text label), so its colors are panel-scoped (D-03), as
-- the When drawer's tooltip title is. Where it opens (AD-92-QC, standalone-windows *Tooltip
-- placement*): the glyph is in the popup's content, a BODY element, so the tooltip opens beside the
-- popup window (Pop.frame, named: its outermost ancestor is the full-screen catcher), its top level
-- with the glyph, and covers none of the fields the player is filling in.
local function showTokenHelp(owner)
    if not GameTooltip then return end
    local vr, vg, vb = NS.SkinColor("gtip.value", true)
    local tr, tg, tb = NS.SkinColor("gtip.title", true)
    NS.Tip.Own(GameTooltip, owner)
    GameTooltip:SetText(L["Tokens"], vr, vg, vb)
    local lr, lg, lb = NS.SkinColor("gtip.line", true)
    GameTooltip:AddLine(L["Type a token into the text. It is filled in when the callout is sent."], lr, lg, lb,
        true)
    for _, line in ipairs(C.TokenHelp(draft and draft.channel)) do
        GameTooltip:AddDoubleLine(line[1], line[2], tr, tg, tb, vr, vg, vb)
    end
    GameTooltip:Show()
    NS.Tip.Beside(GameTooltip, owner, Pop.frame)
end

-- The glyph's leave, and the box's release: the glyph's own tooltip hidden, never another frame's.
local function hideTooltip(owner)
    NS.Tip.HideFor(owner)
end

-- The info glyph beside the Text box's label (the library's catalog "info" mark). As the library
-- keeps its landing logo (OptionsWidgets.lua, landingLogo): the glyph is kept ON the box's frame
-- and reused, so a frame that comes back for the Text box again cannot gain a second one, and it
-- is hidden when the box is released, so a frame AceGUI hands to any other EditBox does not show
-- it. The release step is chained fresh on every acquisition (onRelease, below), and the anchor is
-- set again each time, on the label as it is now.
local onRelease
local function tokenGlyph(box)
    local frame, label = box and box.frame, box and box.label
    if not (frame and label) then return nil end
    local glyph = frame.qcTokenGlyph
    if not glyph then
        glyph = CreateFrame("Button", nil, frame)
        glyph.icon = glyph:CreateTexture(nil, "ARTWORK")
        glyph.icon:SetAllPoints(glyph)
        glyph:EnableMouse(true)
        glyph:SetScript("OnEnter", showTokenHelp)
        glyph:SetScript("OnLeave", hideTooltip)
        frame.qcTokenGlyph = glyph
    end
    glyph.icon:SetTexture(NS.Icon("info"))
    -- The mark sits on the glyph's frame, not the box's, so S.Mark needs telling whose release gives it back.
    NS.Skin.Mark(glyph.icon, { panel = true, widget = box })
    local _, fontSize = label:GetFont()
    local size = math.max(GLYPH_MIN, math.min(GLYPH_MAX, tonumber(fontSize) or 0))
    glyph:SetSize(size, size)
    glyph:ClearAllPoints()
    glyph:SetPoint("LEFT", label, "LEFT", (tonumber(label:GetStringWidth()) or 0) + GLYPH_GAP, 0)
    glyph:Show()
    onRelease(box, function()
        hideTooltip(glyph)
        glyph:Hide()
    end)
    return glyph
end

-- Run `fn` when AceGUI takes widget `w` back: one release step per widget per acquisition, chained
-- on the first call through NS.SkinOnRelease (core/SkinSetup.lua: Skin:OnRelease, so the skin's own
-- restore of the widget still runs after it; the chain unhooks itself on release), running every
-- `fn` given since. A widget the popup moves a part of puts it back this way, so the frame AceGUI
-- hands to any other addon's widget next is as AceGUI made it.
function onRelease(w, fn)
    local list = releasing[w]
    if not list then
        list = {}
        releasing[w] = list
        NS.SkinOnRelease(w, function()
            releasing[w] = nil
            for _, f in ipairs(list) do pcall(f) end
        end)
    end
    list[#list + 1] = fn
end

-- Move font string or texture `region`'s `point` anchor `dx` right, and put it back on release.
local function nudge(w, region, point, dx)
    if not (region and region.GetNumPoints and region.SetPoint) then return end
    for i = 1, region:GetNumPoints() do
        local p, rel, relPoint, x, y = region:GetPoint(i)
        if p == point then
            region:SetPoint(p, rel, relPoint, (x or 0) + dx, y or 0)
            onRelease(w, function() region:SetPoint(p, rel, relPoint, x or 0, y or 0) end)
            return
        end
    end
end

-- A field's label EDGE in, over its box; the dropdown's art DROPDOWN_NUDGE left, onto the same edge.
-- AceGUI's SetLabel sets the dropdown's TOPLEFT afresh, but nothing resets the label's anchor.
local function alignField(w)
    if not w then return end
    nudge(w, w.label, "TOPLEFT", EDGE)
    if w.type == "Dropdown" then nudge(w, w.dropdown, "TOPLEFT", -DROPDOWN_NUDGE) end
end

-- The body's width, one column's, and the gutter between the two (see THE COLUMNS): the whole
-- pixels the button pair leaves, so the two columns and the gutter never sum past the body's width
-- (a Flow line that does wraps its last widget).
local function bodyWidth()
    return WIDTH - inset.left - inset.right - 2 * CONTENT_X
end
local function column()
    return bodyWidth() * H().BUTTON_PAIR_REL
end
local function gutter()
    return math.floor(bodyWidth() - 2 * column())
end

-- One full-width Flow line of the body.
local function line(h)
    local row = h.AceGUI:Create("SimpleGroup")
    row:SetLayout("Flow")
    row:SetFullWidth(true)
    return row
end

-- The two-column split of an AceGUI Flow line holding widgets `a` and `b`, each a column wide: the
-- gutter put between them.
local function split(lineWidget, b)
    lineWidget:AddChild(Ed.Gap(gutter()), b)
end

-- What it sends again, and the window fitted to it (a typed wording, a situation change).
local function refreshLive()
    if not (draft and ctx) then return end
    Ed.RunLive(ctx)   -- the lines Ed.Live drew, among the refreshers (settings/Editors.lua)
    fit()
end

-- The Text box's height, in lines (THE WORDINGS).
local TEXT_LINES = 4

-- The Macro box's height, in lines (QC-8).
local MACRO_LINES = 4

-- The Macro box (QC-8): AceGUI's MultiLineEditBox under the Macro row's label, its Accept button
-- hidden (Enter starts a new line), bound to the draft's `macro` as typed. As the Text box, what is
-- typed redraws only What it sends, and the refresher puts the draft back only when it differs.
local function macroBox(h, row, lineWidget)
    local box = h.AceGUI:Create("MultiLineEditBox")
    box:SetLabel(row.label)
    box:SetFullWidth(true)
    if box.SetNumLines then box:SetNumLines(MACRO_LINES) end
    if box.DisableButton then box:DisableButton(true) end
    box:SetText(draft and draft.macro or "")
    local function take(_, _, text)
        if not draft then return end
        text = text or box:GetText() or ""
        if box:GetText() ~= text then box:SetText(text) end
        put("macro", text)
        refreshLive()
    end
    box:SetCallback("OnTextChanged", take)
    box:SetCallback("OnEnterPressed", take)
    h.AttachTooltip(box, row.label, row.desc)
    lineWidget:AddChild(box)
    ctx.refreshers[#ctx.refreshers + 1] = function()
        local want = draft and draft.macro or ""
        local have = box:GetText() or ""
        if have ~= want and (NS.Bake.HasMacro({ macro = have }) or want ~= "") then box:SetText(want) end
    end
    return box
end

-- The Text box (THE WORDINGS): AceGUI's MultiLineEditBox under the Text row's label, its Accept
-- button hidden (Enter starts a new line), bound to the draft through `row` (draftRows). What is
-- typed reaches the draft as it is typed and redraws only What it sends; the box's refresher puts
-- the draft back only when it holds other wordings than the box (a pick or a seam write never
-- re-fills it under the caret).
local function textBox(h, row, lineWidget)
    local box = h.AceGUI:Create("MultiLineEditBox")
    box:SetLabel(row.label)
    box:SetFullWidth(true)
    if box.SetNumLines then box:SetNumLines(TEXT_LINES) end
    if box.DisableButton then box:DisableButton(true) end
    box:SetText(row.get() or "")
    local function take(_, _, text)
        if not draft then return end
        text = text or box:GetText() or ""
        if box:GetText() ~= text then box:SetText(text) end
        put("text", text)
        shown.text = text
        refreshLive()
    end
    box:SetCallback("OnTextChanged", take)
    -- A client whose box still shows Accept commits through it, as Enter commits a one-line box.
    box:SetCallback("OnEnterPressed", take)
    h.AttachTooltip(box, row.label, L["What is sent, one wording per line. With two or more, each send picks one at random, never the same one twice in a row. Each line is at most 255 bytes."])
    lineWidget:AddChild(box)
    ctx.refreshers[#ctx.refreshers + 1] = function()
        local want = row.get()
        local text, variants = NS.Variants.Split(box:GetText() or "")
        if NS.Variants.Join({ text = text, variants = variants }) ~= want then box:SetText(want) end
    end
    return box
end

-- The Name box: a one-line AceGUI EditBox bound to the draft through `row` (draftRows), a column wide.
-- Enter commits to the draft; the refresher puts the draft back, flush having taken the typed text in.
local function nameBox(h, row, lineWidget)
    local box = h.AceGUI:Create("EditBox")
    box:SetLabel(row.label)
    box:SetRelativeWidth(h.BUTTON_PAIR_REL)
    if row.maxLetters then box:SetMaxLetters(row.maxLetters) end
    box:SetText(row.get() or "")
    box:SetCallback("OnEnterPressed", function(_, _, text) row.set(text) end)
    h.AttachTooltip(box, row.label, row.desc)
    lineWidget:AddChild(box)
    ctx.refreshers[#ctx.refreshers + 1] = function() box:SetText(row.get() or "") end
    return box
end

-- Name and Channel side by side, then Text across both columns: the member rows drawn by the
-- library's own field maker (Name by nameBox; Text by textBox, one wording per line), into lines of
-- the popup's columns. Answers the widgets by field.
local function renderFields(h, rows)
    local out = {}
    local first = line(h)
    out.name = nameBox(h, rows.name, first)
    out.channel = h.RenderField(ctx, rows.channel, first, h.BUTTON_PAIR_REL)
    if out.name and out.channel then split(first, out.channel) end
    ctx.scroll:AddChild(first)
    h.AddSpacer(ctx.scroll, h.ROW_VSPACER)
    -- Channel None is no Line: no Text box.
    if not isGameEmote(draft) then
        local second = line(h)
        out.text = textBox(h, rows.text, second)
        ctx.scroll:AddChild(second)
        h.AddSpacer(ctx.scroll, h.ROW_VSPACER)
    end
    local third = line(h)
    out.emote = Pop.EmotePicker(h, third)
    ctx.scroll:AddChild(third)
    h.AddSpacer(ctx.scroll, h.ROW_VSPACER)
    local fourth = line(h)
    out.ping = h.RenderField(ctx, rows.ping, fourth, h.BUTTON_PAIR_REL)
    out.marker = h.RenderField(ctx, rows.marker, fourth, h.BUTTON_PAIR_REL)
    if out.ping and out.marker then split(fourth, out.marker) end
    ctx.scroll:AddChild(fourth)
    h.AddSpacer(ctx.scroll, h.ROW_VSPACER)
    -- The World marker action (R8-QC1), alone in the left column, under Raid marker's row.
    local worldLine = line(h)
    out.worldMarker = h.RenderField(ctx, rows.worldMarker, worldLine, h.BUTTON_PAIR_REL)
    ctx.scroll:AddChild(worldLine)
    h.AddSpacer(ctx.scroll, h.ROW_VSPACER)
    -- The Macro action (QC-8), across both columns.
    local macroLine = line(h)
    out.macro = macroBox(h, rows.macro, macroLine)
    ctx.scroll:AddChild(macroLine)
    h.AddSpacer(ctx.scroll, h.ROW_VSPACER)
    -- The callout's cooldown (QC-3), alone in the left column.
    local fifth = line(h)
    out.cooldown = h.RenderField(ctx, rows.cooldown, fifth, h.BUTTON_PAIR_REL)
    ctx.scroll:AddChild(fifth)
    h.AddSpacer(ctx.scroll, h.ROW_VSPACER)
    for _, field in ipairs(FIELDS) do alignField(out[field]) end
    alignField(out.emote)
    return out
end

-- The What it sends rule EDGE in from both sides, where the boxes' and the buttons' art ends.
local function alignHeading(heading)
    if not heading then return end
    nudge(heading, heading.left, "LEFT", EDGE - 3)
    nudge(heading, heading.right, "RIGHT", 3 - EDGE)
end

-- A line of text on the boxes' edge, EDGE in (a gap first: an AceGUI Label anchors its own text
-- to its left), left-justified as TextRow draws one. Answers the Label.
local function textLine(h, text)
    local row = line(h)
    row:AddChild(Ed.Gap(EDGE))
    local label = h.AceGUI:Create("Label")
    label:SetText(text)
    label:SetRelativeWidth((bodyWidth() - EDGE - 0.5) / bodyWidth())
    if label.label and label.label.SetJustifyH then label.label:SetJustifyH("LEFT") end
    row:AddChild(label)
    ctx.scroll:AddChild(row)
    return label
end

--- The emote picker's pick: the draft's emote, and its command as the name when the name is empty
--- or still the command of the emote picked before.
--- @return boolean picked (false for a token this client lacks, or no open draft)
function Pop.PickEmote(token)
    if not draft then return false end
    local cmd = NS.Emotes.Command(token)
    if not cmd then return false end
    flush()
    local before = draft.emote and NS.Emotes.Command(draft.emote)
    draft.emote = NS.Emotes.Normalize(token)
    if draft.name == nil or draft.name == "" or (before and draft.name == before) then draft.name = cmd end
    refresh()
    return true
end

--- Clear the draft's emote (the menu's None).
function Pop.ClearEmote()
    if not draft then return end
    flush()
    draft.emote = nil
    refresh()
end

-- What the emote dropdown shows: the draft's emote as its command, a stored token this client lacks
-- as that, or None.
local function emoteShown()
    if not (draft and draft.emote) then return L["None"] end
    local cmd = NS.Emotes.Command(draft.emote)
    if cmd then return NS.Emotes.IsVoice(draft.emote) and L["%s (voice)"]:format(cmd) or cmd end
    return L["%s (not on this client)"]:format(tostring(draft.emote))
end

-- One browse-tree node's menu rows (Emotes.Tree): a level of levels, or its emotes, each a radio row
-- ticked for the draft's emote, a voice emote marked, a pick setting the draft.
local function treeRows(nodes)
    local rows = {}
    for _, n in ipairs(nodes) do
        if n.emotes then
            local leaf = {}
            for i, e in ipairs(n.emotes) do
                leaf[i] = { label = e.voice and L["%s (voice)"]:format(e.command) or e.command, value = e.token,
                    radio = true, selected = draft ~= nil and draft.emote == e.token,
                    onClick = function() Pop.PickEmote(e.token) end }
            end
            rows[#rows + 1] = { label = n.label, submenu = leaf }
        else
            rows[#rows + 1] = { label = n.label, submenu = treeRows(n.children) }
        end
    end
    return rows
end

--- The emote dropdown's menu (owner, 2026-11-13): None, a rule, then the client's emotes A to Z as a
--- cascade (Emotes.Tree: letter runs, ranges where a run is long, at most 10 rows a level and 15
--- emotes a leaf).
--- @return table[] rows for W.ContextMenu
function Pop.EmoteMenuRows()
    local rows = { { label = L["None"], value = "none", radio = true, selected = draft ~= nil and draft.emote == nil,
        onClick = function() Pop.ClearEmote() end } }
    local tree = treeRows(NS.Emotes.Tree())
    if #tree > 0 then rows[#rows + 1] = { divider = true } end
    for _, r in ipairs(tree) do rows[#rows + 1] = r end
    return rows
end

--- Open the emote menu under `anchor` (a second call closes it, as a dropdown's second click does).
function Pop.OpenEmoteMenu(anchor)
    if not anchor then return nil end
    return NS.OpenContextMenu(anchor, Pop.EmoteMenuRows(), { panel = true })
end

-- The emote picker (THE ACTIONS): the stock Dropdown a member row draws, bound to the draft's emote,
-- whose one entry is what is picked; its button opens the library's cascading menu (Pop.EmoteMenuRows)
-- in place of the flat list. The button's own scripts come back on release, so the frame AceGUI hands
-- on is as it made it.
function Pop.EmotePicker(h, lineWidget)
    local row = {
        type = "string", label = L["Emote (optional)"], group = L["General"],
        desc = L["Pick one of the game's emotes, A to Z. Voice emotes play their sound."],
        values = function() return { { value = "shown", text = emoteShown() } } end,
        get = function() return "shown" end,
        set = function() end,
    }
    local w = h.RenderField(ctx, row, lineWidget)
    if w then
        local anchor = w.dropdown or w.frame
        for _, b in ipairs({ w.button, w.button_cover }) do
            if b and b.GetScript and b.SetScript then
                local before = b:GetScript("OnClick")
                b:SetScript("OnClick", function() Pop.OpenEmoteMenu(anchor) end)
                onRelease(w, function() b:SetScript("OnClick", before) end)
            end
        end
    end
    Pop.emoteBox = w
    return w
end

-- Save the left column and Cancel the right one (owner, 2026-10-22; Cancel first before):
-- InlineButtonPair already sizes each a column wide (BUTTON_PAIR_REL); the gutter goes between them,
-- so Cancel ends where Text and the rule do.
local function alignButtons(pair)
    local kids = pair and pair.children
    if not (kids and kids[1] and kids[2]) then return end
    split(pair, kids[2])
end

-- A widget's set width: AceGUI keeps it on the frame (WidgetBase.SetWidth), the test kit on the widget.
local function widthOf(w)
    if type(w.width) == "number" then return w.width end
    local f = w.frame
    return f and (f.width or (f.GetWidth and f:GetWidth())) or 0
end

-- THE ICON CHOOSER IN THE COLUMNS. The library's row (O.IconChooser, through Ed.IconChooser) lays
-- itself out in relative widths and has no columns option, so the popup puts it into its two columns
-- as it does the library's field rows and button pair: Choose icon… and the clear mark end where the
-- left column does, the gutter goes before the swatch (split), which is the right column, half a pixel
-- short (a Flow row that sums to exactly its width can wrap its last widget), and the Icon label sits
-- EDGE in on a gap, as textLine's lines do. No host row is kept (IC-QC).
local function alignChooser(c, into)
    local col = column()
    local lead = 0
    for _, kid in ipairs(c.row.children or {}) do
        if kid == c.choose then break end
        lead = lead + widthOf(kid)
    end
    -- SetFullWidth(false) drops the relative mode AceGUI's Flow layout would otherwise re-apply.
    c.choose:SetFullWidth(false)
    c.choose:SetWidth(col - lead - widthOf(c.clear))
    if c.swatch then
        c.swatch:SetFullWidth(false)
        c.swatch:SetWidth(col - 0.5)
        split(c.row, c.swatch)
    end
    c.label:SetRelativeWidth((bodyWidth() - EDGE - 0.5) / bodyWidth())
    into:AddChild(Ed.Gap(EDGE), c.label)
end

-- The draft's icon chooser: the browser's Choose and the clear write the draft, the swatch its color.
local function iconChooser(h)
    h.RenderGrid(ctx, { { wide = true, make = function(c, into)
        local chooser = Ed.IconChooser(c, {
            kind = "callout",   -- the preview of no icon: the callout default (Ed.NoIcon)
            get = function() return draft and draft.icon, draft and draft.iconColor end,
            choose = function(icon, color) Pop.SetIcon(icon, color) end,
            setColor = function(color) setField("iconColor", color) end,
            owner = "popup", lift = { addonName .. "CalloutPopup" },
        }, into)
        if chooser then alignChooser(chooser, into) end
    end } })
end

function render()
    local h = H()
    h.ClearScroll(ctx)
    ctx.qcLive = {}
    boxes, shown = {}, {}
    -- First, so every refresh (the popup's own and a seam write's) takes the typed text in before
    -- the boxes' refreshers put the draft back into them.
    ctx.refreshers[#ctx.refreshers + 1] = flush
    local drawn = renderFields(h, draftRows())
    boxes.name, boxes.text = drawn.name, drawn.text
    Pop.tokenGlyph = tokenGlyph(boxes.text)
    iconChooser(h)
    -- The Groups page's term for the same line (item 020, QUI-L08: headed Preview until then).
    -- The fields are drawn by hand, so no RenderRows has set ctx.lastGroup: gapAbove asks O.Section for
    -- its 10px top gap all the same (LibKa0s v1.129.0, #127).
    alignHeading(h.Section(ctx, L["What it sends"], { gapAbove = true }))
    -- One label, refreshed in place on every draft write and every situation change.
    local live = textLine(h, table.concat(C.PreviewLines(draft), "\n"))
    Ed.Live(ctx, function()
        if draft and live then live:SetText(table.concat(C.PreviewLines(draft), "\n")) end
    end)
    h.AddSpacer(ctx.scroll, BUTTONS_GAP)
    alignButtons(h.InlineButtonPair(ctx,
        { text = L["Save"], tooltip = L["Save this callout to the group and close."],
          onClick = function() Pop.Save() end },
        { text = L["Cancel"], tooltip = L["Close without saving. Nothing changes."],
          onClick = function() Pop.Cancel() end }))
    errorRow = textLine(h, "")
    -- Last, so it measures what every refresher before it has just redrawn.
    ctx.refreshers[#ctx.refreshers + 1] = fit
    fit()
end

--- The icon browser's Choose: the draft's icon and its glyph color, as one draft write (a color
--- stays only on a glyph).
function Pop.SetIcon(icon, color)
    if not draft then return end
    flush()
    put("icon", icon)
    if NS.Library.IsGlyph(draft.icon) then draft.iconColor = color or nil end
    refresh()
end

-- Hide the popup and drop the draft. The state is cleared first, so the frame's own OnHide (Escape)
-- finds nothing left to cancel. An icon browser opened from the popup closes with it, as Cancel.
local function close()
    gid, cid, draft, baseline = nil, nil, nil, nil
    if Settings.IconBrowser then Settings.IconBrowser.Cancel("popup") end
    errorRow = nil
    Pop.tokenGlyph, Pop.emoteBox = nil, nil
    -- The emote menu is the library's one shared menu, parented to UIParent: Escape and Cancel close it
    -- here, or it would float on with no popup under it (NS.CloseMenu).
    NS.CloseMenu()
    boxes, shown = {}, {}
    if ctx then
        H().ClearScroll(ctx)
        ctx.qcLive = {}
        ctx.panel:Hide()
    end
    if Pop.frame then Pop.frame:Hide() end
    if Pop.catcher then Pop.catcher:Hide() end
end

-- The body: a plain AceGUI container in the page's body, where a page has its scroll frame. The
-- library draws a page's rows into ctx.scroll and builds a scroll frame only when there is none
-- (EnsureScroll), so this one is laid out with no scroll frame and no scrollbar.
local function makeBody(h)
    local group = h.AceGUI and h.AceGUI:Create("SimpleGroup")
    if not group then return nil end
    group:SetLayout("List")
    group.frame:SetParent(ctx.body)
    group.frame:ClearAllPoints()
    group.frame:SetPoint("TOPLEFT", ctx.body, "TOPLEFT", CONTENT_X, -(h.CHROME_GAP or 8))
    group:SetWidth(WIDTH - inset.left - inset.right - 2 * CONTENT_X)
    group.frame:Show()
    ctx.scroll = group
    return group
end

-- The popup and its click-catcher (settings/ModalWindow.lua), built once, on the first Open, in
-- the modals' FULLSCREEN strata (MW.STRATA: above the settings window and the preview dial, QC-06)
-- at the base band of levels; the window is the catcher's child, so it draws above it, and its
-- dropdowns' pull-outs (FULLSCREEN_DIALOG) above both.
local function build()
    local h = H()
    local w = Settings.ModalWindow.Build({ name = addonName .. "CalloutPopup", pageName = addonName .. "CalloutPopupPage",
        title = L["Edit callout"], width = WIDTH, height = HEIGHT, strata = Settings.ModalWindow.STRATA,
        onClose = function() Pop.Cancel() end })
    ctx, inset = w.ctx, w.inset
    Pop.catcher = w.catcher
    body = makeBody(h)
    -- Hidden with a draft still open (Escape) is a Cancel.
    w.frame:HookScript("OnHide", function() if draft then Pop.Cancel() end end)
    local settingsWindow = _G.SettingsPanel
    if settingsWindow and settingsWindow.HookScript then
        settingsWindow:HookScript("OnHide", function() if draft then Pop.Cancel() end end)
    end
    Pop.frame, Pop.chrome = w.frame, w.chrome
end

--- Open the popup on user group `groupId`: on callout `calloutId`, filled in, or with no callout
--- for Add. Replaces any open popup.
--- @return boolean opened (false for a group or callout that is not the player's)
local function open(groupId, calloutId)
    if draft then Pop.Cancel() end
    local p = NS.db and NS.db.profile
    if not (p and p.groups[groupId]) then return false end
    if calloutId ~= nil and not p.callouts[calloutId] then return false end
    if not ctx then build() end
    gid, cid = groupId, calloutId
    if calloutId then
        baseline = copyFields(p.callouts[calloutId])
        draft = copyFields(baseline)
    else
        baseline = nil
        draft = { name = "", text = "", channel = "smartGroup", emote = nil, ping = nil, marker = nil,
            worldMarker = nil, cooldown = nil, icon = nil, iconColor = nil }
    end
    local title = calloutId and L["Edit callout"] or L["New callout"]
    ctx.panel.title:SetText(title)
    ctx.panel.titleText = title
    -- The catcher is the popup's outermost frame (the window is its child), so it carries the fade
    -- (LibKa0s#98, FF-2): in on Open, never out; close() hides it at once, as the library's icon
    -- browser and skin picker close (a modal's Cancel is never delayed).
    Pop.frame:Show()
    ctx.panel:Show()
    NS.FadeShow(Pop.catcher)
    render()
    return true
end

--- Pop.Open is `open` timed: one [TIMING] line in `/qc debug` against the 50 ms open budget.
function Pop.Open(groupId, calloutId)
    return NS.TimeOpen("Callout popup", "open", open, groupId, calloutId)
end

-- The value the seam row takes for a draft field: an icon as text (the row's normalize turns a
-- texture id back into a number), and an icon or its color false for none.
local function seamValue(field, value)
    if not NONE_NIL[field] then return value end
    if value == nil then return false end
    if field == "marker" or field == "worldMarker" or field == "cooldown" then return value end
    return tostring(value)
end

--- Save the draft. A field that fails keeps the popup open and names the field; otherwise one act
--- writes it and the popup closes. A callout gone since the popup opened writes nothing.
--- @return boolean ok, string|nil reason (the field that failed, "noCallout", "noGroup", "notOpen")
function Pop.Save()
    if not draft then return false, "notOpen" end
    local p = NS.db.profile
    if cid and not p.callouts[cid] then
        Pop.Cancel()
        return false, "noCallout"
    end
    flush()
    -- Channel None is no Line: the Text box is not drawn, and a hidden box keeps nothing. Every
    -- other action the draft carries is kept beside it (#16).
    if isGameEmote(draft) then draft.text, draft.variants = "", nil end
    local field, label, why = check(draft)
    if field then
        showError(label and L["%s: %s"]:format(label, tostring(why)) or tostring(why))
        return false, field
    end
    local ok, reason
    if cid then
        local S, id, d, base = NS.SchemaRuntime, cid, draft, baseline
        -- The edit as a whole keeps the action rule (spec §2), so a Line swapped for an Emote is not
        -- refused field by field on the way.
        local final = {}
        for k, v in pairs(p.callouts[id]) do final[k] = v end
        for _, f in ipairs(DRAFT) do final[f] = d[f] end
        final.variants = d.variants
        ok, reason = NS.Library.WriteActions(id, final, function() return NS.Library.Batch(function()
            -- DRAFT's order: the icon lands before its color, which the color row checks against.
            for _, f in ipairs(DRAFT) do
                if d[f] ~= base[f] then
                    local done, err, w = S.Set("callout." .. f, seamValue(f, d[f]), id)
                    if not done then return false, tostring(w or err) end
                end
            end
            -- The further wordings (THE WORDINGS): no member row, so Variants writes them.
            if not sameVariants(d.variants, base.variants) then return NS.Variants.Set(id, d.variants) end
            return true
        end) end)
    else
        ok, reason = NS.Library.CreateCalloutIn(gid, draft)
        ok = ok ~= nil
    end
    if not ok then
        showError(NS.Library.ACTION_WHY[reason] or tostring(reason or ""))
        return false, reason
    end
    close()
    return true
end

--- Drop the draft and close. Nothing is written.
function Pop.Cancel()
    close()
end

function Pop.IsOpen()
    return draft ~= nil
end

--- The open draft (for tests), or nil.
function Pop.Draft()
    return draft
end

-- ── what closes it ──────────────────────────────────────────────────────────────────────────

local function onLibraryChanged()
    if not draft then return end
    local p = NS.db.profile
    if not p.groups[gid] or (cid and not p.callouts[cid]) then Pop.Cancel() end
end

local HANDLERS = {
    { NS.MSG.LIBRARY_CHANGED, onLibraryChanged },
    { NS.MSG.PROFILE_CHANGED, function() if draft then Pop.Cancel() end end },
    { NS.MSG.SITUATION_CHANGED, refreshLive },
    { NS.MSG.TEST_MODE_CHANGED, refreshLive },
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
    if draft then Pop.Cancel() end
    if receiver and not NS.Bus.tracked then
        for _, h in ipairs(HANDLERS) do receiver:UnregisterMessage(h[1]) end
    end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
end
