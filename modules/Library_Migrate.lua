local _, NS = ...
-- modules/Library_Migrate.lua — the registry writer's schemaVersion steps (savedvariables-§1), kept
-- beside modules/Library.lua and modules/Library_Seed.lua, its seeding. core/Database.lua's runner calls each one
-- for every stored profile, with the raw profile table; each step is idempotent against a fresh
-- default profile and leaves a damaged value as it found it.

NS.Library = NS.Library or {}
local Lib = NS.Library
local L = NS.L

-- The growth values a step rewrites: `up` (Upward) split into Right and up / Left and up (B2), and
-- the old Upward always drew rightward.
local RETIRED_GROWTH = { up = "rightUp" }

--- Step 4: every pad whose layout still carries a retired growth takes its new value.
function Lib.MigrateGrowth(profile)
    local pads = type(profile) == "table" and profile.pads
    if type(pads) ~= "table" then return end
    for _, pad in pairs(pads) do
        local layout = type(pad) == "table" and pad.layout
        if type(layout) == "table" and RETIRED_GROWTH[layout.growth] then
            layout.growth = RETIRED_GROWTH[layout.growth]
        end
    end
end

-- The generic dungeon set's name and When as builds before step 5 seeded them; a copy still holding
-- them is unedited. The literal, not a locale key: the one locale is enUS, and the key is retired.
local OLD_DUNGEON_NAME = "M+ (generic)"

-- The icons seeded callouts shipped with before step 5, by origin; a copy still holding one, or no
-- icon at all (nil: never set), takes its glyph. False is a cleared icon, and stays cleared.
local OLD_CALLOUT_ICONS = {
    ["bi.mplus.lust"] = "Interface\\Icons\\Spell_Nature_Bloodlust",
    ["bi.raid.lust"]  = "Interface\\Icons\\Spell_Nature_Bloodlust",
    ["bi.mplus.res"]  = "Interface\\Icons\\Spell_Nature_Reincarnation",
}

-- Whether a stored When sets no row but content (an empty row is unset; a malformed one is set).
local function contentAlone(when)
    for key, row in pairs(when) do
        if key ~= "content" and not (type(row) == "table" and next(row) == nil) then return false end
    end
    return true
end

-- Whether a stored content row ticks M+ and nothing else.
local function mythicPlusAlone(content)
    for key, on in pairs(content) do
        if on and key ~= "mythicPlus" then return false end
    end
    return content.mythicPlus == true
end

-- Whether a stored When is the old shipped one: content M+ alone and no other row set.
local function oldDungeonWhen(when)
    return type(when) == "table" and type(when.content) == "table" and contentAlone(when)
        and mythicPlusAlone(when.content)
end

local function migrateDungeonSet(groups)
    for _, g in pairs(groups) do
        if type(g) == "table" and g.origin == "bi.mplus" then
            if g.name == OLD_DUNGEON_NAME then g.name = NS.BuiltIns.groups["bi.mplus"].name end
            if oldDungeonWhen(g.when) then g.when.content.dungeon = true end
        end
    end
end

local function migrateCalloutIcons(callouts)
    local shipped = NS.BuiltIns.callouts
    for _, c in pairs(callouts) do
        local def = type(c) == "table" and type(c.origin) == "string" and shipped[c.origin]
        if def and def.icon and (c.icon == nil or c.icon == OLD_CALLOUT_ICONS[c.origin]) then
            c.icon, c.iconColor = def.icon, def.iconColor
        end
    end
end

--- Step 5 (B7): every copy of the generic dungeon set the player has not renamed takes its new name,
--- and one whose When is still the shipped M+ only takes Dungeon too; every seeded callout whose
--- icon is unset or the one it shipped with takes its catalog glyph and color.
function Lib.MigrateBuiltins(profile)
    if type(profile) ~= "table" then return end
    if type(profile.groups) == "table" then migrateDungeonSet(profile.groups) end
    if type(profile.callouts) == "table" then migrateCalloutIcons(profile.callouts) end
end

-- The game icons the generic sets shipped with before step 6, by origin; every other seeded group
-- shipped with none (nil). A copy still holding its one takes its glyph and color.
local OLD_GROUP_ICONS = {
    ["bi.mplus"] = "Interface\\Icons\\INV_Relics_Hourglass",
    ["bi.raid"]  = "Interface\\Icons\\Achievement_Boss_Ragnaros",
    ["bi.arena"] = "Interface\\Icons\\Achievement_Arena_2v2_7",
    ["bi.bg"]    = "Interface\\Icons\\Achievement_BG_winWSG",
}

-- The node sets that shipped with no callouts of their own before step 6.
local NEW_OWN_CALLOUTS = { "bi.bg.ab", "bi.bg.eots", "bi.bg.bfg", "bi.bg.dwg", "bi.bg.ioc" }

-- A fresh callout id on a raw profile: above nextId and every numeric suffix already taken, as
-- Library's liftNextId keeps it, so a stale counter never reuses an id.
local function takeCalloutId(profile)
    local high = type(profile.nextId) == "number" and profile.nextId - 1 or 0
    for _, key in ipairs({ "callouts", "groups", "pads", "dials" }) do
        for id in pairs(type(profile[key]) == "table" and profile[key] or {}) do
            local n = type(id) == "string" and tonumber(id:match("^[cgpd](%d+)$"))
            if n and n > high then high = n end
        end
    end
    profile.nextId = high + 2
    return "c" .. (high + 1)
end

local function colorGroups(groups)
    local shipped = NS.BuiltIns.groups
    for _, g in pairs(groups) do
        local def = type(g) == "table" and type(g.origin) == "string" and shipped[g.origin]
        if def and def.icon and g.iconColor == nil and (g.icon == nil or g.icon == OLD_GROUP_ICONS[g.origin]) then
            g.icon, g.iconColor = def.icon, def.iconColor
        end
    end
end

-- A seeded callout still showing its shipped glyph with no color (as every uncolored one shipped)
-- takes the glyph's color. A picked color, a picked or cleared icon, is the player's.
local function colorCallouts(callouts)
    local shipped = NS.BuiltIns.callouts
    for _, c in pairs(callouts) do
        local def = type(c) == "table" and type(c.origin) == "string" and shipped[c.origin]
        if def and def.icon and c.iconColor == nil and c.icon == def.icon then c.iconColor = def.iconColor end
    end
end

-- Each copy of a node set (by origin) gets, at the end of its list, every shipped callout of its own
-- that none of its callouts keeps the origin of. A set the player deleted has no copy, so it stays
-- deleted; one held already is never added twice.
local function addOwnCallouts(profile)
    local wanted = {}
    for _, origin in ipairs(NEW_OWN_CALLOUTS) do wanted[origin] = NS.BuiltIns.groups[origin] end
    for _, g in pairs(profile.groups) do
        local def = type(g) == "table" and type(g.callouts) == "table" and wanted[g.origin]
        if def then
            local have = {}
            for _, cid in ipairs(g.callouts) do
                local c = profile.callouts[cid]
                if type(c) == "table" and c.origin then have[c.origin] = true end
            end
            for _, origin in ipairs(def.callouts) do
                if not have[origin] then
                    local c, id = NS.BuiltIns.callouts[origin], takeCalloutId(profile)
                    profile.callouts[id] = { name = c.name, text = c.text, channel = c.channel, icon = c.icon,
                        iconColor = c.iconColor, emote = c.emote, ping = c.ping, marker = c.marker,
                        worldMarker = c.worldMarker, macro = c.macro, variants = NS.Variants.Copy(c.variants),
                        origin = origin }
                    g.callouts[#g.callouts + 1] = id
                end
            end
        end
    end
end

--- Step 6 (groups polish): every seeded group whose icon is unset or the game icon it shipped with
--- takes its catalog glyph and color; every seeded callout still on its shipped glyph with no color
--- takes the glyph's color; and each node set's copy gains the map-wide callouts it lacks. The World
--- (solo) set is new, so Prepare seeds it (seededSets) like any newly shipped set.
function Lib.MigrateBuiltinsPolish(profile)
    if type(profile) ~= "table" then return end
    if type(profile.groups) == "table" then colorGroups(profile.groups) end
    if type(profile.callouts) == "table" then
        colorCallouts(profile.callouts)
        if type(profile.groups) == "table" then addOwnCallouts(profile) end
    end
end

--- Step 7 (bg subgroups): every newly shipped node goes inside its set's copy while that is a
--- top-level group (Library.SeedNewNodes, by origin through seededSets: a node or set the player
--- deleted stays deleted, and nothing already held is touched). A copy nested in another group takes
--- no nodes. Prepare seeds the same nodes into a profile never prepared.
function Lib.MigrateBattlegroundNodes(profile)
    if type(profile) ~= "table" or type(profile.groups) ~= "table" then return end
    Lib.SeedNewNodes(profile)
end

-- The group fields the dial rework (2026-10-21) retired: Open the dial on this group and Skip on the
-- dial in content. A dial now opens straight on its one active group, or on a ring of them.
local RETIRED_GROUP_FIELDS = { "openInto", "dialYield" }

--- Step 8 (dial rework): every stored group drops the retired dial fields.
function Lib.MigrateDialFields(profile)
    if type(profile) ~= "table" or type(profile.groups) ~= "table" then return end
    for _, g in pairs(profile.groups) do
        if type(g) == "table" then
            for _, k in ipairs(RETIRED_GROUP_FIELDS) do g[k] = nil end
        end
    end
end

-- The slice leaves the dial polish (2026-10-21) retired: the Slices tab's Border heading. A Slice gap
-- parts the slices now, and no lines are drawn between them.
local RETIRED_SLICE_FIELDS = { "borderSize", "borderColor", "useClassColorBorder" }

--- Step 9 (dial polish): every stored dial's slice table drops the retired border leaves.
function Lib.MigrateSliceBorder(profile)
    if type(profile) ~= "table" or type(profile.dials) ~= "table" then return end
    for _, d in pairs(profile.dials) do
        if type(d) == "table" and type(d.slice) == "table" then
            for _, k in ipairs(RETIRED_SLICE_FIELDS) do d.slice[k] = nil end
        end
    end
end

-- Step 21 (AD-92-QC): a dial's tooltip opens beside the dial (standalone-windows *Tooltip placement*).
-- The retired Above and Below sides (and any unknown side) become "right", Beside the dial; Left and
-- Right keep theirs. The old default offset, 8 pixels from the title or labels, becomes 0, so the
-- tooltip sits the standard 2 pixels off; any other offset is the player's and is kept. Idempotent.
local TIP_SIDES = { left = true, right = true }
function Lib.MigrateDialTipSide(profile)
    if type(profile) ~= "table" or type(profile.dials) ~= "table" then return end
    for _, d in pairs(profile.dials) do
        local l = type(d) == "table" and d.label
        if type(l) == "table" then
            if l.tooltipSide ~= nil and not TIP_SIDES[l.tooltipSide] then l.tooltipSide = "right" end
            if l.tooltipOffset == 8 then l.tooltipOffset = 0 end
        end
    end
end

-- The HUD style pickers that follow the skin through their "Use the skin's ..." companion (QC-03,
-- DECISIONS X4: only the faces and the border styles; colors, sizes and flags stay the player's), by
-- surface kind, as `<block>.<picker>`: each one's companion is `<block>.<picker>FromSkin`.
Lib.FROM_SKIN_KEYS = {
    pad = { "look.borderStyle", "header.font", "header.borderStyle", "section.font", "section.borderStyle",
        "button.font", "button.borderStyle", "icon.borderStyle" },
    dial = { "icon.borderStyle", "label.font", "title.font" },
}

-- One stored surface's companions turned on. A companion the surface stores goes through
-- LibKa0s-Skin-1.0's ResetToSkin, named by its picker, which sets the companion beside a picker that
-- has one. One it does not store yet (a surface saved before QC-03) is written true here: handed an
-- absent companion, a ResetToSkin before LibKa0s v1.81.0 (Skin minor 8) could not tell it is a bool
-- and wrote its "@skin" sentinel into the picker. Minor 8 fixes that only for a caller that names
-- the companion or passes `{ companions = true }`; this step shipped before it and is kept as it is
-- (Ka0sAddonsCommonTasks D-19: a profile that migrates late must get the same result, and a newer
-- library's fix is harmless beside it). Without the library every companion is written here; it
-- means nothing until the library loads, and then it must already say "follow". A block the surface
-- lacks is fillShape's (Prepare fills it from the template, whose companions are true).
local function followSkin(surface, keys, resetToSkin)
    local named = {}
    for _, key in ipairs(keys) do
        local block, picker = key:match("^(%w+)%.(%w+)$")
        local t = surface[block]
        if type(t) == "table" then
            local companion = picker .. "FromSkin"
            if resetToSkin and t[companion] ~= nil then
                named[#named + 1] = key
            else
                t[companion] = true
            end
        end
    end
    if #named > 0 then resetToSkin(surface, named) end
end

--- Step 10 (QC-03, the owner's ruling O2): the one-time reset onto the skin. Every stored pad's and
--- dial's font and border pickers follow the skin again, once, for every player: each block's
--- companion is turned on. The stored picks are kept (a companion turned off brings them back), and
--- no color, size or flag is touched. The runner's stamp is what makes it once: a player who turns a
--- companion off afterwards keeps that pick, because this step never runs again.
function Lib.MigrateFollowSkin(profile)
    if type(profile) ~= "table" then return end
    local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    local resetToSkin = Skin and type(Skin.ResetToSkin) == "function" and Skin.ResetToSkin or nil
    for kind, list in pairs({ pad = profile.pads, dial = profile.dials }) do
        for _, surface in pairs(type(list) == "table" and list or {}) do
            if type(surface) == "table" then followSkin(surface, Lib.FROM_SKIN_KEYS[kind], resetToSkin) end
        end
    end
end

-- The font blocks whose Font flags gained From skin (LibKa0s v1.82.0, Ka0sAddonsCommonTasks D-07),
-- by surface kind, and the flag every one of them shipped with until then.
Lib.FONT_FLAG_BLOCKS = { pad = { "header", "section", "button" }, dial = { "label", "title" } }
local OLD_FLAGS_DEFAULT = "OUTLINE"

--- Step 11 (QC-01 of Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, Addendum 01): a
--- stored Font flags equal to the old default moves to From skin ("@skin") once, so the block follows
--- the Skin tab's Font outline; any other flag is the player's pick and stays. The runner's stamp is
--- what makes it once: OUTLINE picked afterwards is kept. A damaged surface is left as it is.
function Lib.MigrateFontFlags(profile)
    if type(profile) ~= "table" then return end
    for kind, list in pairs({ pad = profile.pads, dial = profile.dials }) do
        for _, surface in pairs(type(list) == "table" and list or {}) do
            for _, block in ipairs(type(surface) == "table" and Lib.FONT_FLAG_BLOCKS[kind] or {}) do
                local t = surface[block]
                if type(t) == "table" and t.fontFlags == OLD_FLAGS_DEFAULT then t.fontFlags = "@skin" end
            end
        end
    end
end

-- 11 -> 12 (#13): every stored dial takes its Animation tab's defaults, so an existing dial animates
-- after the update (the owner's ruling). A key already there is kept: the step is idempotent.
function Lib.MigrateAnim(profile)
    if type(profile) ~= "table" then return end
    local defaults = NS.PadDefaults.DialAnim()
    for _, surface in pairs(type(profile.dials) == "table" and profile.dials or {}) do
        if type(surface) == "table" then
            if type(surface.anim) ~= "table" then surface.anim = {} end
            for k, v in pairs(defaults) do
                if surface.anim[k] == nil then surface.anim[k] = v end
            end
        end
    end
end

-- 13 -> 14 (#13, the owner's ruling that animations are the dial's alone): step 12 first filled pads
-- too, and a profile that ran it on the feature branch still holds that table. Nothing reads it.
function Lib.MigrateDropPadAnim(profile)
    if type(profile) ~= "table" then return end
    for _, surface in pairs(type(profile.pads) == "table" and profile.pads or {}) do
        if type(surface) == "table" then surface.anim = nil end
    end
end

-- What a dial's Animation tab stored as its default before the owner's ruling on the styles, by phase.
local OLD_ANIM_DEFAULTS = { open = { style = "scaleFade", duration = 0.15 }, close = { style = "scaleFade", duration = 0.1 } }

-- 14 -> 15 (#13): step 12 is unreleased, and a profile that ran it on the feature branch holds the old
-- default. A phase moves only as a pair: its style and its duration both still the old default. A lone
-- match sits beside a pick, so it is a pick too and stays. Scale and fade with 0.1 picked by hand cannot
-- be told from the close's default, and the stamp makes that once. The two direction keys need no step:
-- fillShape fills them when the profile loads, before anything reads them.
function Lib.MigrateAnimDefaults(profile)
    if type(profile) ~= "table" then return end
    local defaults = NS.PadDefaults.DialAnim()
    for _, surface in pairs(type(profile.dials) == "table" and profile.dials or {}) do
        local anim = type(surface) == "table" and surface.anim
        if type(anim) == "table" then
            for phase, old in pairs(OLD_ANIM_DEFAULTS) do
                local style, duration = phase .. "Style", phase .. "Duration"
                if anim[style] == old.style and anim[duration] == old.duration then
                    anim[style], anim[duration] = defaults[style], defaults[duration]
                end
            end
        end
    end
end

-- What a dial's Animation tab stored as its default before Rotate and scale, by phase, and the style
-- that replaces the retired Scale and fade.
local SPIRAL_ANIM_DEFAULTS = { open = { style = "spiralIn", duration = 0.5 }, close = { style = "spiralOut", duration = 0.3 } }
local RETIRED_ANIM_STYLE, ANIM_STYLE_HEIR = "scaleFade", "scaleInFade"

-- One phase of one dial. Step 15 ran first, so a Scale and fade still here is a pick, and keeps its
-- duration under the style it was redundant with.
local function moveAnimPhase(anim, phase, old, defaults)
    local style, duration = phase .. "Style", phase .. "Duration"
    if anim[style] == RETIRED_ANIM_STYLE then
        anim[style] = ANIM_STYLE_HEIR
    elseif anim[style] == old.style and anim[duration] == old.duration then
        anim[style], anim[duration] = defaults[style], defaults[duration]
    end
end

-- 15 -> 16 (#13, the owner's rulings): a phase still on its spiral default, style and duration as a
-- pair, takes the new default, and any stored Scale and fade becomes Scale in and fade, so nothing
-- stored names a style that no longer exists. Any other pick stays, the directions with it.
function Lib.MigrateRotateDefaults(profile)
    if type(profile) ~= "table" then return end
    local defaults = NS.PadDefaults.DialAnim()
    for _, surface in pairs(type(profile.dials) == "table" and profile.dials or {}) do
        local anim = type(surface) == "table" and surface.anim
        if type(anim) == "table" then
            for phase, old in pairs(SPIRAL_ANIM_DEFAULTS) do moveAnimPhase(anim, phase, old, defaults) end
        end
    end
end

-- 16 -> 17 (SF-QC-1): Scale in and Scale out are one Scale, their fading versions one Scale and fade.
-- Durations and every other pick stay. A dial that holds only the merged ids is left as it is.
local SCALE_MERGE = { scaleIn = "scale", scaleOut = "scale", scaleInFade = "scaleAndFade", scaleOutFade = "scaleAndFade" }

function Lib.MigrateMergeScales(profile)
    if type(profile) ~= "table" then return end
    for _, surface in pairs(type(profile.dials) == "table" and profile.dials or {}) do
        local anim = type(surface) == "table" and surface.anim
        if type(anim) == "table" then
            for _, key in ipairs({ "openStyle", "closeStyle" }) do anim[key] = SCALE_MERGE[anim[key]] or anim[key] end
        end
    end
end

-- The full skin (LibKa0s v1.85.0, Ka0sAddonsCommonTasks docs/2026-11-01-FULL_SKINNING, D2 to D7): every
-- companion a surface carries, by kind, as `<block>.<key>`, and each font block's Font flags, whose
-- reader is on S.FontFlags. No size, no stored color or pick, no class color or its toggle, and neither
-- skin.ignore* value: the step names the companion, and what it governs stays as it was.
local FONT_KEYS = { "fontFromSkin", "fontColorFromSkin", "fontShadowFromSkin", "fontFlags" }
local BOX_KEYS = { "backgroundFromSkin", "borderColorFromSkin", "borderStyleFromSkin" }
local ICON_KEYS = { "tintFromSkin", "borderColorFromSkin", "borderStyleFromSkin", "glowColorFromSkin" }

local function blockKeys(out, block, ...)
    for _, list in ipairs({ ... }) do
        for _, key in ipairs(list) do out[#out + 1] = block .. "." .. key end
    end
end

local function surfaceKeys()
    local pad, dial = {}, {}
    blockKeys(pad, "look", BOX_KEYS)
    blockKeys(pad, "header", FONT_KEYS, BOX_KEYS)
    blockKeys(pad, "section", FONT_KEYS, BOX_KEYS)
    blockKeys(pad, "button", FONT_KEYS, BOX_KEYS, { "textureFromSkin", "glowColorFromSkin", "shineFromSkin" })
    blockKeys(pad, "icon", ICON_KEYS)
    blockKeys(dial, "label", FONT_KEYS)
    blockKeys(dial, "title", FONT_KEYS)
    blockKeys(dial, "slice", { "backgroundFromSkin", "highlightFromSkin", "pointerColorFromSkin", "shineFromSkin" })
    blockKeys(dial, "hub", { "backgroundFromSkin", "borderColorFromSkin", "circleColorFromSkin" })
    blockKeys(dial, "page", { "arrowColorFromSkin", "plateColorFromSkin", "currentColorFromSkin", "dotColorFromSkin",
        "dotBackColorFromSkin", "dotBorderColorFromSkin" })
    blockKeys(dial, "icon", ICON_KEYS)
    return { pads = pad, dials = dial }
end
Lib.FULL_SKIN_KEYS = surfaceKeys()

--- Every listed key of `profile`, as dotted paths from the profile's root, one set per stored surface.
function Lib.FullSkinPaths(profile)
    local out = {}
    for kind, keys in pairs(Lib.FULL_SKIN_KEYS) do
        for id, surface in pairs(type(profile[kind]) == "table" and profile[kind] or {}) do
            if type(surface) == "table" then
                for _, key in ipairs(keys) do out[#out + 1] = kind .. "." .. tostring(id) .. "." .. key end
            end
        end
    end
    return out
end

-- The no-library arm: FollowOnce's write, by hand. A path through a missing table is skipped, and the
-- `skin` table is the one table this may create.
local function followByHand(profile, paths)
    if type(profile.skin) == "table" and profile.skin.fullSkinReset == true then return end
    for _, path in ipairs(paths) do
        local t, leaf = profile, nil
        for seg in path:gmatch("[^%.]+") do
            if leaf then t = type(t) == "table" and t[leaf] or nil end
            leaf = seg
        end
        if type(t) == "table" then t[leaf] = leaf:match("FromSkin$") and true or "@skin" end
    end
    if type(profile.skin) ~= "table" then profile.skin = {} end
    profile.skin.fullSkinReset = true
end

--- Step 13 (LibKa0s v1.85.0, cause D7, the owner's ruling that existing profiles follow the skin): every
--- stored pad and dial goes onto the skin, once per profile. The record is the profile's own
--- (`skin.fullSkinReset`, Skin.FollowOnce), so core/Database.lua also runs this on every profile event:
--- a companion turned off afterwards stays off, and a reset profile runs it against defaults that write
--- nothing a player can see. The stored colors and picks are kept for a companion turned off.
function Lib.MigrateFullSkin(profile)
    if type(profile) ~= "table" then return end
    local paths = Lib.FullSkinPaths(profile)
    local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    if Skin and type(Skin.FollowOnce) == "function" then
        Skin.FollowOnce(profile, paths)
    else
        followByHand(profile, paths)
    end
end

-- The set a newly shipped set goes after on a stored surface: the one shipped before it in
-- BuiltIns.order (the World set for Emotes).
local function shippedBefore(origin)
    local order = NS.BuiltIns.order
    for i, id in ipairs(order) do
        if id == origin then return order[i - 1] end
    end
end

-- `gid` on one surface's list, right after the group whose origin is `after` where the list holds
-- one, else at its end; a list that holds it already is left as it is.
local function placeAfter(profile, list, gid, after)
    for _, id in ipairs(list) do
        if id == gid then return end
    end
    for i, id in ipairs(list) do
        local g = profile.groups[id]
        if after and type(g) == "table" and g.origin == after then
            table.insert(list, i + 1, gid)
            return
        end
    end
    list[#list + 1] = gid
end

--- Step 19 (QFE-E3, QuickComms#15, design 5.3): the Emotes set comes to every stored profile once, as
--- an ordinary seeded group (Library.SeedNewSets, by seededSets: a profile given it already, or one
--- whose player deleted it, gains nothing), placed on every pad and dial right after the World set's
--- copy, or at the end where the surface does not list that. Nothing the player has is changed, and
--- a profile never prepared is left to Prepare, which seeds it in shipped order. A library set
--- (BuiltIns.Placed, QC-23) is seeded and put on no stored pad or dial (a fresh profile's: QC-23b).
function Lib.MigrateNewSets(profile)
    for _, new in ipairs(Lib.SeedNewSets(profile)) do
        local after = NS.BuiltIns.Placed(new.origin) and shippedBefore(new.origin)
        for _, kind in ipairs(after ~= false and { "pads", "dials" } or {}) do
            for _, s in pairs(profile[kind]) do
                if type(s) == "table" and type(s.groups) == "table" then placeAfter(profile, s.groups, new.id, after) end
            end
        end
    end
end
Lib.MigrateEmotesSet = Lib.MigrateNewSets

--- Step 23 (QC-23 + QC-24, QuickComms#23 and #24, the owner's ruling for both): the Raid marks and
--- Pings sets come to every stored profile once, in the library only (library sets: no pad or dial
--- gains them). Step 19's
--- seeding (Lib.MigrateNewSets): a profile given it already, or whose player deleted it, gains nothing.
--- Step 24 (R8-QC1) runs it again for the World markers set, a library set too.
Lib.MigrateLibrarySets = Lib.MigrateNewSets

-- Step 20's input, frozen here so a later change to BuiltIns cannot change what it recognizes
-- (combined actions §8): each listed shipped callout's pre-step origin, channel, text (the localized
-- string it was seeded as) and the emote it gains, in shipped order.
local COMBO_EMOTES = {
    { "bi.world.rare",   "general",    L["Rare spotted: {target} @ {coordinates}"], "POINT" },
    { "bi.world.elite",  "general",    L["Can anyone help with this elite? {target} @ {coordinates}"], "HELPME" },
    { "bi.world.thanks", "general",    L["Thanks for the help!"], "THANK" },
    { "bi.group.hello",  "smartGroup", L["Hello!"], "WAVE" },
    { "bi.group.ready",  "smartGroup", L["Ready"], "READY" },
    { "bi.group.glhf",   "smartGroup", L["GLHF!"], "CHEER" },
    { "bi.group.tyff",   "smartGroup", L["tyff"], "THANK" },
    { "bi.group.ggty",   "smartGroup", L["ggty"], "THANK" },
    { "bi.group.ggnt",   "smartGroup", L["ggnt"], "BYE" },
    { "bi.mplus.pull",   "smartGroup", L["Pulling next pack"], "CHARGE" },
    { "bi.mplus.mana",   "smartGroup", L["Wait, need mana"], "OOM" },
    { "bi.raid.wipe",    "smartLead",  L["Wipe it, run back"], "FLEE" },
}

-- A seeded profile step 20 may write: prepared, with its tables and counter well typed. An unprepared
-- one is left to Prepare, which seeds the full sets from the shipped data.
local function comboReady(profile)
    return type(profile) == "table" and profile.seeded == true and type(profile.groups) == "table"
        and type(profile.callouts) == "table" and type(profile.nextId) == "number"
end

-- Unedited: the shipped channel and (localized) text, and no emote, ping, marker, variants (QC-1) or macro (QC-8) set. Name, icon and
-- icon color are not compared, since they do not change what the callout sends (F4a). Text seeded
-- under another client language reads as edited, the safe side.
local function unedited(c, r)
    return c.channel == r[2] and c.text == r[3] and not c.emote and not c.ping and not c.marker
        and not c.variants and not c.macro
end

-- Part 1: every stored callout whose origin names a COMBO_EMOTES row, still unedited, gains that
-- row's emote. Nothing else is written; a copy carries no origin, and a deleted callout is not here.
local function addComboEmotes(callouts)
    local byOrigin = {}
    for _, r in ipairs(COMBO_EMOTES) do byOrigin[r[1]] = r end
    for _, c in pairs(callouts) do
        local r = type(c) == "table" and byOrigin[c.origin]
        if r and unedited(c, r) then c.emote = r[4] end
    end
end

-- Step 20's new rows, frozen like COMBO_EMOTES and in shipped order: each origin, the origin of the
-- callout it goes after, and seedCallout's fields as shipped. `glyph` names the catalog icon, resolved
-- on write; it is not itself a stored field.
local COMBO_NEW = {
    { origin = "bi.mplus.healme", after = "bi.mplus.kicks", name = L["Heal me"], text = L["Need heals!"],
        channel = "smartGroup", glyph = "gi:heart-plus", iconColor = "40d040", emote = "HEALME" },
    { origin = "bi.raid.healme", after = "bi.raid.stones", name = L["Heal me"], text = L["Need heals on me!"],
        channel = "raid", glyph = "gi:heart-plus", iconColor = "40d040", emote = "HEALME" },
}

-- A fresh stored callout from a frozen COMBO_NEW row, through seedCallout's field list (Library_Seed.lua),
-- never read from BuiltIns at run time (no shipped new row sets a ping or a marker). Returns its id.
local function writeComboCallout(profile, row)
    local id = takeCalloutId(profile)
    local icon = NS.Icon(row.glyph)
    profile.callouts[id] = { name = row.name, text = row.text, channel = row.channel, icon = icon,
        iconColor = icon and row.iconColor or nil, emote = row.emote,
        origin = row.origin }
    return id
end

-- placeAfter's callout-list twin: `cid` right after the callout whose origin is `afterOrigin` where
-- the list holds one, else at its end; a list that holds it already is left as it is. A dangling or
-- damaged entry is skipped.
local function placeCalloutAfter(profile, list, cid, afterOrigin)
    for _, id in ipairs(list) do
        if id == cid then return end
    end
    for i, id in ipairs(list) do
        local c = profile.callouts[id]
        if type(c) == "table" and c.origin == afterOrigin then
            table.insert(list, i + 1, cid)
            return
        end
    end
    list[#list + 1] = cid
end

-- The stored group seeded from shipped set `origin` with a well-typed list (the lowest id if stale
-- data ever held two); a copy carries no origin, so it is never picked.
local function comboGroup(groups, origin)
    local found
    for id, g in pairs(groups) do
        if type(g) == "table" and g.origin == origin and type(g.callouts) == "table"
            and (not found or tostring(id) < tostring(found)) then found = id end
    end
    return found and groups[found]
end

local function holdsOrigin(profile, list, origin)
    for _, id in ipairs(list) do
        local c = profile.callouts[id]
        if type(c) == "table" and c.origin == origin then return true end
    end
    return false
end

-- Part 2: each new row goes into its shipped set's stored group once, after its predecessor. A
-- deleted set has no such group, so it stays deleted; one holding the row already gains nothing.
local function addComboRows(profile)
    for _, row in ipairs(COMBO_NEW) do
        local g = comboGroup(profile.groups, row.origin:match("^(.*)%.[^.]+$"))
        if g and not holdsOrigin(profile, g.callouts, row.origin) then
            placeCalloutAfter(profile, g.callouts, writeComboCallout(profile, row), row.after)
        end
    end
end

--- Step 20 (combined actions §8, QuickComms#20): the shipped callouts that now perform an emote with
--- their line gain it where the player left them unedited, and the Dungeon and Raid sets gain their
--- Heal me callout. Idempotent: one that has an emote is no longer unedited, and a group that holds
--- a new row's origin gains it no second time.
function Lib.MigrateComboCallouts(profile)
    if not comboReady(profile) then return end
    addComboEmotes(profile.callouts)
    addComboRows(profile)
end

-- ── Owner feedback round 8 (R8-QC2, R8-QC3) ─────────────────────────────────────────────────────

-- Whether stored callout `c` is still as shipped: `channel`, the (localized) `text` and `emote` (nil for
-- none) as given, and no ping, marker, world marker, variants or macro set. Step 20's `unedited` with the
-- emote compared rather than absent; name, icon and icon color not compared (F4a).
local function asShipped(c, channel, text, emote)
    return type(c) == "table" and c.channel == channel and c.text == text and c.emote == emote
        and not c.ping and not c.marker and not c.worldMarker and not c.variants and not c.macro
end

-- Step 25's input, frozen as COMBO_EMOTES is: each shipped callout that gains a macro, its channel and
-- (localized) text as stored, and the macro.
local R8_MACROS = {
    { "bi.raid.pull10", "smartLead", L["Pull in 10"], "/countdown 10" },
}

--- Step 25 (R8-QC2): each stored copy of a R8_MACROS callout still as shipped gains its macro. A copy
--- the player edited, a copy with no origin and a deleted one gain nothing. Idempotent: one with a macro
--- is no longer as shipped.
function Lib.MigrateShippedMacros(profile)
    if not comboReady(profile) then return end
    local byOrigin = {}
    for _, r in ipairs(R8_MACROS) do byOrigin[r[1]] = r end
    for _, c in pairs(profile.callouts) do
        local r = type(c) == "table" and byOrigin[c.origin]
        if r and asShipped(c, r[2], r[3], nil) then c.macro = r[4] end
    end
end

-- Step 26's input, frozen: each shipped callout that gained wordings (R8-QC3), the channels a stored
-- copy as shipped may hold (Solo's asks moved from General to Say, owner 2026-11-14, with no step, so
-- an older copy is still on General), its (localized) text and emote as shipped, and its wordings.
local R8_VARIANTS = {
    { "bi.group.hello",  { "smartGroup" }, L["Hello!"], "WAVE",
        { L["Hi all!"], L["Hey everyone!"], L["Heya!"], L["Hi there, ready when you are."] } },
    { "bi.group.tyff",   { "smartGroup" }, L["tyff"], "THANK",
        { L["Thanks for the food!"], L["ty for the feast"], L["Food much appreciated, ty."] } },
    { "bi.group.ready",  { "smartGroup" }, L["Ready"], "READY", { L["Ready to go"], L["Good to go"], L["All set."] } },
    { "bi.group.glhf",   { "smartGroup" }, L["GLHF!"], "CHEER",
        { L["Good luck, have fun!"], L["Good luck all!"], L["Let's do this!"], L["Have fun everyone!"] } },
    { "bi.group.ggty",   { "smartGroup" }, L["ggty"], "THANK",
        { L["gg, thanks all!"], L["Thanks for the group, gg!"], L["gg wp, ty!"], L["Great run, thanks!"] } },
    { "bi.group.ggnt",   { "smartGroup" }, L["ggnt"], "BYE",
        { L["gg, have a good night!"], L["Thanks all, good night!"], L["gg, take care!"], L["Night all, gg!"] } },
    { "bi.group.brb",    { "smartGroup" }, L["brb"], nil, { L["brb, one sec"], L["Back in a minute"], L["brb, 2 min"] } },
    { "bi.group.summon", { "smartGroup" }, L["Summon please!"], nil,
        { L["Could I get a summon?"], L["Summon please, when you can."] } },
    { "bi.world.thanks", { "say", "general" }, L["Thanks for the help!"], "THANK",
        { L["Thanks, much appreciated!"], L["Thank you, kind stranger!"], L["ty for the help!"] } },
    { "bi.world.invite", { "say", "general" }, L["Invite please"], nil, { L["Inv please"], L["Could I get an invite?"] } },
}

--- Step 26 (R8-QC3): each stored copy of a R8_VARIANTS callout still as shipped gains its wordings, its
--- text kept as wording 1. A copy the player edited, a copy with no origin and a deleted one gain
--- nothing. Idempotent: one with variants is no longer as shipped.
function Lib.MigrateShippedVariants(profile)
    if not comboReady(profile) then return end
    local byOrigin = {}
    for _, r in ipairs(R8_VARIANTS) do byOrigin[r[1]] = r end
    for _, c in pairs(profile.callouts) do
        local r = type(c) == "table" and byOrigin[c.origin]
        if r then
            for _, channel in ipairs(r[2]) do
                if asShipped(c, channel, r[3], r[4]) then c.variants = NS.Variants.Copy(r[5]) break end
            end
        end
    end
end
