local addonName, NS = ...
-- core/TooltipSetup.lua — the one lease of LibKa0s-Tooltip-1.0 (LibKa0s#92, AD-92-QC; WowAddonStandards
-- standalone-windows, *Tooltip placement*): where every tooltip this addon places itself opens. Each
-- one belongs to a BODY element or a CHROME element, and the caller says which by the placer it calls.
--
-- BODY (NS.Tip.Beside): a pad button, a pad's section title, a dial wedge, the dial's hub and page
-- arrows, the Preview as window's dropdown and End preview button, the callout popup's token glyph.
-- The library's PlaceBeside opens the tooltip beside the WINDOW GROUP (a HUD display's group is the
-- whole display), outside its outer edge: its TOPLEFT a TIP_GAP right of the group's right edge, else
-- its TOPRIGHT a TIP_GAP left of its left edge, its top level with the hovered element's top, clamped
-- on screen. With room on neither side it attaches above the element (the library's fallback).
--
-- CHROME (NS.Tip.Attached): the pad's header row (its "Why is this showing?" and the combat refusal
-- of a tab switch) and the Preview as window's title marks under the edit preview's lock. The
-- library's PlaceAttached centers the tooltip on the control, TIP_GAP above it, below only when the
-- screen has no room above.
--
-- NEVER THE CURSOR. The tooltip is owned at ANCHOR_NONE (NS.Tip.Own), filled and shown, then placed,
-- so its real size is measured. Both placers are the library's one PlaceOr chain (Tooltip minor 2,
-- LibKa0s v1.123.0, RV124A-QC): a body element's PlaceBeside, else PlaceAttached; a chrome element's
-- PlaceAttached; and when neither can read the geometry (an unplaced frame, a secret), attached
-- centered above the element (BOTTOM on its TOP, TIP_GAP up), remembered as one call so Replace re-runs
-- the whole chain. With the library absent the seam attaches it there itself: never at the pointer,
-- never at a corner. The major is read at call time, never cached, so a suite's spy and a newer copy
-- are the ones met.
--
-- A TITLED TOOLTIP OF PLAIN LINES (NS.Tip.ShowLines: a pad button, a section title, the header's Why,
-- the wheel's refusal, every dial tooltip, the Preview as window's) is the library's ShowLines in this
-- addon's skin: the title in gtip.title, wrapped; a body line in gtip.value, wrapped, unless the caller
-- names its own token and wrap. A LEAVE hides only the tooltip its element still owns (NS.Tip.HideFor,
-- the library's HideFor), so a tooltip another frame has taken since stays up.

NS.Tip = NS.Tip or {}
local Tip = NS.Tip

-- The gap the standard fixes (standalone-windows, *Terms*), when the library is absent.
local GAP = 2

-- A body line's color token, unless the caller names one (the addon's tooltips draw their lines in
-- gtip.value; the library's own default, gtip.body, is a gray this addon never used).
local BODY = "gtip.value"

local function lib()
    local T = LibStub and LibStub("LibKa0s-Tooltip-1.0", true)
    if type(T) == "table" and type(T.PlaceOr) == "function" then return T end
    return nil
end

--- The gap between a tooltip and what it is placed against: the library's TIP_GAP, else 2.
function Tip.Gap()
    local T = lib()
    return (T and tonumber(T.TIP_GAP)) or GAP
end

--- Own `tip` for a placement: SetOwner(element, "ANCHOR_NONE"), through the library when it is there.
--- @return table tip
function Tip.Own(tip, element)
    local T = lib()
    if T and type(T.Own) == "function" then return T.Own(tip, element) end
    tip:SetOwner(element, "ANCHOR_NONE")
    return tip
end

-- With the library absent: centered above the element, the gap up.
local function attach(tip, element)
    tip:ClearAllPoints()
    tip:SetPoint("BOTTOM", element, "TOP", 0, GAP)
    return "attached"
end

--- A chrome element's tooltip, on a shown `tip`: centered above `element`, below without room above.
--- @return string side "above" | "below" (the library's), or "attached" (the fallback)
function Tip.Attached(tip, element, opts)
    local T = lib()
    if T then return T.PlaceOr(tip, element, "chrome", nil, opts) end
    return attach(tip, element)
end

--- A body element's tooltip, on a shown `tip`: beside `group` (a frame, `{ main = frame, panels = {...} }`,
--- a frame-like span, or nil for the library's GroupOf), top level with `element`. `opts.prefer` "left" tries the
--- left first.
--- @return string side "right" | "left" | "above" | "below" (the library's), or "attached" (the fallback)
function Tip.Beside(tip, element, group, opts)
    local T = lib()
    if T then return T.PlaceOr(tip, element, nil, group, opts) end
    return attach(tip, element)
end

-- `lines` from index `from` as the library's line tables: a string in BODY, wrapped; a table
-- `{ text, token = ..., wrap = ... }` keeps its own token (BODY when none) and wrap.
local function bodyLines(lines, from)
    local out = {}
    for i = from or 1, type(lines) == "table" and #lines or 0 do
        local line = lines[i]
        if type(line) == "table" then
            out[#out + 1] = { line[1], token = line.token or BODY, wrap = line.wrap }
        elseif line ~= nil then
            out[#out + 1] = { line, token = BODY }
        end
    end
    return out
end

-- With the library absent: the same lines on GameTooltip, through the addon's own skin colors.
local function drawLines(owner, title, list, kind, group, place)
    local tip = GameTooltip
    if not tip then return nil end
    Tip.Own(tip, owner)
    if title ~= nil and title ~= "" then
        local r, g, b = NS.SkinColor("gtip.title")
        tip:SetText(title, r, g, b, 1, true)
    end
    for _, line in ipairs(list) do
        local r, g, b = NS.SkinColor(line.token)
        tip:AddLine(line[1], r, g, b, line.wrap ~= false)
    end
    tip:Show()
    if kind == "chrome" then return Tip.Attached(tip, owner, place) end
    return Tip.Beside(tip, owner, group, place)
end

--- A titled tooltip of plain lines for `owner`, shown and placed: `title` in gtip.title, then `lines`
--- from index `from` (default 1), each a string (gtip.value, wrapped) or `{ text, token, wrap }`.
--- `kind` "chrome" attaches it above `owner`; nil places it beside `group` (nil: the library's
--- GroupOf), `place` the placer's opts (`prefer`).
--- @return string|nil side what the placer answered, or nil with nothing shown
function Tip.ShowLines(owner, title, lines, kind, group, place, from)
    local list = bodyLines(lines, from)
    local T = lib()
    if T and type(T.ShowLines) == "function" then
        return T.ShowLines(owner, title, list, kind, { skin = addonName, group = group, place = place })
    end
    return drawLines(owner, title, list, kind, group, place)
end

--- Hide GameTooltip on `owner`'s leave, only while `owner` still owns it (the frame it handed Tip.Own).
--- @return boolean hidden
function Tip.HideFor(owner)
    local tip = GameTooltip
    if not tip then return false end
    local T = lib()
    if T and type(T.HideFor) == "function" then return T.HideFor(tip, owner) end
    if type(tip.GetOwner) == "function" and tip:GetOwner() ~= owner then return false end
    tip:Hide()
    return true
end
