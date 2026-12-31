local _, NS = ...
-- settings/SchemaIcons.lua — the Icons tab's member rows (B9): how a Comms Pad's buttons and a Comms
-- Dial's wedges draw their icons, one set of rows per kind under `pad.icon.*` and `dial.icon.*`
-- (flat leaves, so Library's fillShape backfills them; defaults/Icons.lua holds the values). Drawn
-- by the Icons tab of each editor (settings/Pads.lua, settings/Dials.lua), each block under its own
-- heading, which the options library draws from the rows' subgroup:
--
--     Size and crop   Icon size, Zoom (a dial's: Size, offset and crop, with Icon offset beside Icon
--                     size, item 020 QUI-L27)
--     Color           Desaturate, Icon opacity, then Icon color and its Use class color companion
--     Border          the composed block (O.BorderGroup with its Show border toggle, options-ui-§16)
--     Icon glow       Show glow, Glow when, Glow style, then Glow color and its Use class color companion,
--                     then Glow X offset, Glow Y offset (always drawn, right after Glow color; owner
--                     request 2026-10-20, they closed the tab until then). Headed Glow, with the
--                     offsets under their own Offset heading, until item 020 (QUI-L13, L14)
--     the selected style's knobs, under that style's heading (DropWatcher's knob table): Pixel border,
--                     Auto cast sparkles, Button (rotating rays) or Proc (flipbook)
--
-- Every color pair is O.ColorPair (options-ui-§17; THE PLAYER'S CLASS: a button is about no unit) and
-- is never dimmed (anti-pattern #74: the swatch's alpha is read under either mode). Border style and
-- thickness are dimmed while Show border is off or Use the skin's border is on (that companion is
-- dimmed with Show border off, and defaults on, QC-03); Glow when, Glow style and the offsets while the glow
-- is off, and an offset also while the glow is in a style it does not apply to (Button).
--
-- A style's knobs show only while Glow style picks that style, each row carrying `shownWhen`, so the
-- library drops them, heading included, and re-renders the page when the style changes (options-ui-§22,
-- LibKa0s#67). They are grayed while the glow is off, as §22's "Hidden is not disabled" asks: the group
-- the selector picks stays on the page with the feature off. The rows stay in the schema (Defaults,
-- /qc set and list still reach every knob). The offsets are rows of a shown group, so they gray instead.
--
-- settings/SchemaMembers.lua calls Settings.IconRows with its checks and splices the rows into its
-- own list (a pad's after its Look rows; a dial's after its Labels rows, so the Icons tab follows
-- Labels, with the Icon offset row it hands in spliced after Icon size), where its loop gives each
-- row the member rows' reaction, Library.Touch: the surfaces
-- rebuild through LIBRARY_CHANGED, at combat end when they must. On a degraded load the composers are
-- hollow and the composed rows are absent; modules/IconStyle.lua then reads the stored values or the
-- defaults.

local L = NS.L
local D = NS.IconDefaults

local ICONS = L["Icons"]
local COLOR = L["Color"]
local BORDER = L["Border"]
local GLOW = L["Icon glow"]

local WHEN = { { "always", L["Always"] }, { "hover", L["On hover"] }, { "send", L["After sending"] } }
local STYLES = { { "pixel", L["Pixel border"] }, { "autocast", L["Auto cast sparkles"] },
    { "button", L["Button (rotating rays)"] }, { "proc", L["Proc (flipbook)"] } }
-- The Buttons tab's Glow style takes the same four (settings/SchemaMembers.lua).
NS.addon.Settings.GLOW_STYLES = STYLES

-- Each knob's heading, label and tooltip, keyed by its defaults/Icons.lua entry.
local KNOB_TEXT = {
    pixelLines = { L["Pixel border"], L["Lines"], L["How many lines run around the icon."] },
    pixelFrequency = { L["Pixel border"], L["Line speed"],
        L["How fast the lines run around the icon. Higher is faster."] },
    pixelLength = { L["Pixel border"], L["Line length (px, 0 = automatic)"],
        L["How long each line is, in pixels. 0 sizes the lines from the icon."] },
    pixelThickness = { L["Pixel border"], L["Line thickness (px)"], L["How thick each line is, in pixels."] },
    pixelBorder = { L["Pixel border"], L["Dark border"], L["Draw a dark border inside the lines."] },
    autocastParticles = { L["Auto cast sparkles"], L["Sparkles"],
        L["How many sparkles circle the icon in each ring."] },
    autocastFrequency = { L["Auto cast sparkles"], L["Sparkle speed"],
        L["How fast the sparkles circle the icon. Higher is faster."] },
    autocastScale = { L["Auto cast sparkles"], L["Sparkle size"], L["How big the sparkles are."] },
    buttonFrequency = { L["Button (rotating rays)"], L["Ray speed"],
        L["How fast the rays turn. Higher is faster."] },
    procDuration = { L["Proc (flipbook)"], L["Loop duration (seconds)"],
        L["How long one loop of the flipbook lasts."] },
    procStartAnim = { L["Proc (flipbook)"], L["Start animation"],
        L["Play the burst that opens the proc glow when it starts."] },
    xOffset = { GLOW, L["Glow X offset (px)"],
        L["How far the glow reaches past the icon's sides, in pixels."] },
    yOffset = { GLOW, L["Glow Y offset (px)"],
        L["How far the glow reaches past the icon's top and bottom, in pixels."] },
}

-- What each kind's rows say about where the icon is.
local WHERE = {
    pad = { page = "pads", sizeHeading = L["Size and crop"], size = L["How big each button's icon is, in pixels. A bigger icon makes the buttons taller."],
        when = L["Always, while the mouse is over the icon, or for a moment after its callout is sent."] },
    dial = { page = "dials", sizeHeading = L["Size, offset and crop"],
        size = L["How big each slice's icon is, in pixels. 0 sizes it to the ring radius: 48 at the default 120, bigger on a bigger wheel. The slices keep their size."],
        when = L["Always, while the mouse is over the icon, or for a moment after its callout is sent. The dial closes on a send, so that moment runs from the next time you open it, within a few seconds."] },
}

local function get(path) return NS.SchemaRuntime.Get(path) end

-- The two knobs that sit in Icon glow itself, always drawn (the others are a style's own group).
local OFFSETS = { xOffset = true, yOffset = true }

--- One kind's Icons rows, in tab order.
--- @param kind string "pad" | "dial"
--- @param C table settings/SchemaMembers.lua's checks
--- @param afterSize table|nil a row drawn beside Icon size, under the same heading (the dial's Icon offset)
--- @return table rows
function NS.addon.Settings.IconRows(kind, C, afterSize)
    local O = NS.addon.Settings.Helpers
    local P = kind .. ".icon."
    local T = D.For(kind)
    local where = WHERE[kind]
    local rows = {}
    local function at(subgroup, row)
        row.instance, row.page, row.group, row.subgroup = kind, where.page, ICONS, subgroup
        rows[#rows + 1] = row
        return row
    end
    local function glowOff() return get(P .. "glowEnabled") ~= true end
    local function borderOff() return get(P .. "borderShow") ~= true end
    -- Border style and thickness are not read while the border follows the skin's icon border either
    -- (QC-03: the composer's `fromSkin = "icon"` companion, which governs both; LibKa0s LK-04).
    local function borderFollows() return borderOff() or get(P .. "borderStyleFromSkin") == true end
    local range = D.SIZE[kind]
    local WHEN_VALUES, STYLE_VALUES = C.choices(WHEN), C.choices(STYLES)

    -- A dial's Icon size takes 0, automatic (owner, 2026-10-21; the Icon offset's 0 = automatic form):
    -- the slider starts at 0 and a value under the minimum, not 0, is the minimum.
    local sizeRow = { path = P .. "size", type = "number", default = T.size, min = range.min, max = range.max, step = 1,
        label = L["Icon size (px)"], desc = where.size, validate = C.NUMBER, normalize = C.clamp(range.min, range.max, true) }
    if range.auto then
        local within = C.clamp(range.min, range.max, true)
        sizeRow.min, sizeRow.label, sizeRow.zeroText = D.AUTO_SIZE, L["Icon size (px, 0 = automatic)"], L["Automatic"]
        sizeRow.normalize = function(v)
            if v < 0.5 then return D.AUTO_SIZE end
            return within(v)
        end
    end
    local SIZE_CROP = where.sizeHeading
    at(SIZE_CROP, sizeRow)
    if afterSize then at(SIZE_CROP, afterSize) end
    at(SIZE_CROP, { path = P .. "zoom", type = "number", default = T.zoom, min = 0, max = D.ZOOM_MAX, step = 0.01,
        label = L["Zoom"], validate = C.NUMBER, normalize = C.clamp(0, D.ZOOM_MAX),
        desc = L["Crop the icon's edges: 0.25 crops a quarter off each side. A game icon is always cropped at least 0.08 a side, so its baked-in dark edge never shows; at 0 a glyph or a raid marker shows whole."] })
    at(COLOR, { path = P .. "desaturate", type = "bool", default = T.desaturate, label = L["Desaturate"],
        desc = L["Draw the icons in gray."], validate = C.BOOL })
    at(COLOR, { path = P .. "alpha", type = "number", default = T.alpha, min = 0.1, max = 1, step = 0.05,
        label = L["Icon opacity"], desc = L["Opacity of the icons."], isPercent = true, validate = C.NUMBER, normalize = C.clamp(0.1, 1) })

    local spec = function(subgroup, extra)
        local s = { prefix = P, page = where.page, group = ICONS, subgroup = subgroup, defaults = T }
        for k, v in pairs(extra or {}) do s[k] = v end
        return s
    end
    -- Cause D7: the color's own "Use the skin's color" row (settings/SchemaMembers.lua's followRow).
    local function follow(key, governs, needs)
        return { path = P .. key .. "FromSkin", type = "bool", default = true, label = L["Use the skin's color"],
            desc = L["Draw the %s from the skin. The %s row keeps its value, and is not read while this is on."]:format(
                governs:lower(), governs), needs = needs }
    end
    local composed = {
        { COLOR, O.ColorPair(spec(COLOR, { key = "tint", label = L["Icon color"],
            extra = { follow("tint", L["Icon color"]) } })) },
        { BORDER, O.BorderGroup(spec(BORDER, { show = true, fromSkin = "icon",
            extra = { follow("borderColor", L["Border color"]) } })) },
    }
    local checks = {
        tint = { validate = C.color, normalize = C.fourChannels },
        useClassColorTint = { validate = C.BOOL },
        borderShow = { validate = C.BOOL, tooltip = L["Draw a border around each icon."] },
        borderStyle = { validate = C.name, disabledIf = borderFollows },
        borderSize = { validate = C.NUMBER, normalize = C.clamp(1, 16, true), min = 1, disabledIf = borderFollows },
        borderStyleFromSkin = { validate = C.BOOL, disabledIf = borderOff },
        borderColor = { validate = C.color, normalize = C.fourChannels },
        useClassColorBorder = { validate = C.BOOL },
        glowColor = { validate = C.color, normalize = C.fourChannels },
        useClassColorGlow = { validate = C.BOOL },
        tintFromSkin = { validate = C.BOOL },
        borderColorFromSkin = { validate = C.BOOL },
        glowColorFromSkin = { validate = C.BOOL },
    }
    local function stamp(list, subgroup)
        for _, row in ipairs(list) do
            local c = checks[row.path:sub(#P + 1)] or {}
            -- A rule a row came with stays (the Options document, a host's `spec.extra` stamper).
            for k, v in pairs(c) do
                if k ~= "validate" or row.validate == nil then row[k] = v end
            end
            -- The library's default sentence goes after these words (LibKa0s#168).
            if c.tooltip and row.defaultAfter ~= nil then row.defaultAfter = c.tooltip end
            at(subgroup, row)
        end
    end
    for _, pair in ipairs(composed) do stamp(pair[2], pair[1]) end

    at(GLOW, { path = P .. "glowEnabled", type = "bool", default = T.glowEnabled, label = L["Show glow"],
        desc = L["Draw a glow around each icon."], validate = C.BOOL, startsLine = true })
    at(GLOW, { path = P .. "glowWhen", type = "string", default = T.glowWhen, values = WHEN_VALUES, label = L["Glow when"],
        desc = where.when, validate = C.oneOf(WHEN_VALUES), disabledIf = glowOff, needs = L["Show glow"] })
    at(GLOW, { path = P .. "glowType", type = "string", default = T.glowType, values = STYLE_VALUES, label = L["Glow style"],
        desc = L["How the glow looks."], validate = C.oneOf(STYLE_VALUES), disabledIf = glowOff,
        needs = L["Show glow"] })
    stamp(O.ColorPair(spec(GLOW, { key = "glowColor", companionKey = "useClassColorGlow", label = L["Glow color"],
        needs = L["Show glow"], extra = { follow("glowColor", L["Glow color"], L["Show glow"]) } })), GLOW)

    local function knobRow(knob)
        local text = KNOB_TEXT[knob.key]
        local styles = knob.styles
        local row = { path = P .. knob.key, default = knob.default, label = text[2], desc = text[3] }
        if OFFSETS[knob.key] then
            row.disabledIf = function() return glowOff() or not styles[get(P .. "glowType")] end
            row.needs = L["Show glow, and Glow style set to Pixel border, Auto cast sparkles or Proc (flipbook)"]
        else
            local picked = {}
            for style in pairs(styles) do picked[#picked + 1] = style end
            row.shownWhen, row.disabledIf = { path = P .. "glowType", equals = picked }, glowOff
            row.needs = L["Show glow"]
        end
        if knob.kind == "bool" then
            row.type, row.validate = "bool", C.BOOL
        else
            row.type, row.min, row.max, row.step = "number", knob.min, knob.max, knob.step
            row.validate, row.normalize = C.NUMBER, C.clamp(knob.min, knob.max, knob.step >= 1)
            if knob.key == "pixelLength" then row.zeroText = L["Automatic"] end
        end
        at(text[1], row)
    end
    -- The offsets first, right after Glow; then each style's knobs in the knob table's order.
    for _, knob in ipairs(D.GLOW_KNOBS) do
        if OFFSETS[knob.key] then knobRow(knob) end
    end
    for _, knob in ipairs(D.GLOW_KNOBS) do
        if not OFFSETS[knob.key] then knobRow(knob) end
    end
    return rows
end
