local _, NS = ...
-- settings/SchemaRows.lua — the hand-written schema rows (design spec §13.1).
--
-- One row per setting: stored path, type, label, tooltip, the page and the tab it draws on (`group`
-- is the tab, options-ui-§13), widget hints and the check the write seam runs before storing. Every
-- `default` references defaults/Profile.lua (savedvariables-§2), never a literal here. The composed
-- Master controls rows are settings/Panel.lua's and are spliced in at index 1, so the General
-- page's `Master controls` tab stays first and Behavior follows it.

local L = NS.L
local B = NS.C.PROFILE.behavior
-- Resolved when a row's onChange runs, not captured at load: settings/Schema.lua publishes it, and
-- a nil captured here would make these rows stop rebuilding the pads without a word.
local function rebuild(...) return NS.addon.Settings.RebuildSurfaces(...) end

local BEHAVIOR  = L["Behavior"]
-- Behavior's two subjects, each under its own heading (item 020, QUI-L01; options-ui-§7): what a
-- send does, then what the pads and dials show, Role last (an input to which groups show). The rows
-- are in that order; /qc list follows it.
local SENDING   = L["Sending"]
local SURFACES  = L["Pads and dials"]
local FALLBACKS = { "none", "self", "say" }

local function oneOf(list)
    local set = {}
    for _, v in ipairs(list) do set[v] = true end
    return function(v) return set[v] == true end
end

-- The write seam does not read `min`/`max`; they are widget hints. The spam guard's range is held by
-- `validate` (a number) and `normalize` (clamps into 0.6-2.0), so an out-of-range write stores the
-- nearest bound.
local function isNumber(v) return type(v) == "number" and v == v end
local function clampGuard(v) return math.max(0.6, math.min(2.0, v)) end
-- The callout cooldown (QC-3): whole seconds, 0 (off) to Cooldown.MAX, clamped as the guard is.
local function clampCooldown(v) return math.floor(math.max(0, math.min(NS.Cooldown.MAX, v)) + 0.5) end

-- The send sound's list (settings review 2026-12-30, D-3): the game's whisper sound, stored "", then
-- every LibSharedMedia sound, read as the list is drawn, since a media pack may register after this
-- file. For the same reason the row takes any string, as the skin's Font row does.
local function soundValues()
    local out, keys = { { value = "", text = L["Whisper"] } }, {}
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    for key in pairs(LSM and LSM:HashTable("sound") or {}) do keys[#keys + 1] = key end
    table.sort(keys, function(a, b) return a:upper() < b:upper() end)
    for _, key in ipairs(keys) do out[#out + 1] = { value = key, text = key } end
    return out
end
local function isString(v) return type(v) == "string" end
local function soundsOff() return NS.SchemaRuntime.Get("behavior.sounds") ~= true end

-- On a load where the Options composers are hollow (LibKa0s absent) this file and settings/Panel.lua
-- add no rows; the Behavior rows are drawn by that library. The schema then holds only the member
-- rows (settings/SchemaMembers.lua), which Library's writers need on every load.
if not NS.addon.Settings.Helpers.MASTER_GROUP then return end

local Settings = NS.addon.Settings
NS.SchemaRuntime.AddRows(Settings.StampWords({
    { path = "behavior.soloFallback", type = "string", default = B.soloFallback, page = "general",
      group = BEHAVIOR, subgroup = SENDING, label = L["When you are solo"],
      desc = L["What a Smart group or Smart lead callout does when you are not in a group."],
      values = { { value = "none", text = L["Do nothing"] }, { value = "self", text = L["Print to me"] },
                 { value = "say", text = L["Send to Say"] } },
      validate = oneOf(FALLBACKS), onChange = rebuild },
    { path = "behavior.spamGuard", type = "number", default = B.spamGuard, page = "general",
      group = BEHAVIOR, subgroup = SENDING, label = L["Spam guard (seconds)"],
      desc = L["Shortest time between any two callouts. Bosses silently drop messages sent faster than about a second apart."],
      min = 0.6, max = 2.0, step = 0.1,
      validate = isNumber, normalize = clampGuard },
    -- QC-3: the same callout sends again only after this long; baked into the buttons, so a write rebuilds.
    { path = "behavior.calloutCooldown", type = "number", default = B.calloutCooldown, page = "general",
      group = BEHAVIOR, subgroup = SENDING, label = L["Callout cooldown (seconds)"],
      desc = L["After a callout is sent, the same callout cannot be sent again for this long, and its buttons show a sweep. 0 turns it off. A callout can set its own in its editor."],
      min = 0, max = 60, step = 1,
      validate = isNumber, normalize = clampCooldown, onChange = rebuild },
    { path = "behavior.sounds", type = "bool", default = B.sounds, page = "general",
      group = BEHAVIOR, subgroup = SENDING, label = L["Play a sound on send"],
      desc = L["Play a sound when a callout is sent."] },
    { path = "behavior.sound", type = "string", default = B.sound, page = "general",
      group = BEHAVIOR, subgroup = SENDING, label = L["Sound"], dialogControl = "Ka0sMedia_Sound",
      values = soundValues, validate = isString, needs = L["Play a sound on send"], disabledIf = soundsOff,
      desc = L["The sound played when a callout is sent."] },
    { path = "behavior.soundChannel", type = "string", default = B.soundChannel, page = "general",
      group = BEHAVIOR, subgroup = SENDING, label = L["Sound channel"],
      values = { { value = "Master", text = L["Master"] }, { value = "SFX", text = L["Sound effects"] },
                 { value = "Music", text = L["Music"] }, { value = "Ambience", text = L["Ambience"] },
                 { value = "Dialog", text = L["Dialog"] } },
      validate = oneOf({ "Master", "SFX", "Music", "Ambience", "Dialog" }),
      needs = L["Play a sound on send"], disabledIf = soundsOff,
      desc = L["The game's volume slider the sound follows."] },
    { path = "behavior.dropNotes", type = "bool", default = B.dropNotes, page = "general",
      group = BEHAVIOR, subgroup = SENDING, label = L["Note dropped callouts in chat"],
      desc = L["Print a one-line note when a callout seems to have been dropped by the game."] },
    { path = "behavior.autoPromote", type = "bool", default = B.autoPromote, page = "general",
      group = BEHAVIOR, subgroup = SURFACES, label = L["Put instance-specific groups first"],
      desc = L["Groups for a specific dungeon or battleground move above general ones on each pad and dial."],
      onChange = rebuild },
    { path = "behavior.lockdownChip", type = "bool", default = B.lockdownChip, page = "general",
      group = BEHAVIOR, subgroup = SURFACES, label = L["Show the LOCKDOWN tag"],
      desc = L["Show LOCKDOWN on a pad or dial when lockdown is blocking one of its callouts."],
      onChange = rebuild },
    { path = "behavior.whyTooltips", type = "bool", default = B.whyTooltips, page = "general",
      group = BEHAVIOR, subgroup = SURFACES, label = L["Explain why groups show (tooltips)"],
      desc = L["Show which conditions matched in the pad and dial tooltips."] },
    { path = "behavior.calloutTooltips", type = "bool", default = B.calloutTooltips, page = "general",
      group = BEHAVIOR, subgroup = SURFACES, label = L["Show callout tooltips"],
      desc = L["Show what a pad button or a dial slice sends while the mouse is over it. While it is off, an icon only button never shows its callout's name or why it is locked."],
      onChange = function() NS.PadRender.ReadCalloutTips() end },
    -- Drawn by the Groups page's band, under its picker (settings/Groups.lua), never by a tab: on
    -- that page so its Defaults reaches it (options-ui-§13, what the page draws).
    { path = "behavior.previewOnEdit", type = "bool", default = B.previewOnEdit, page = "groups",
      group = L["General"], skipRender = true, label = L["Preview while editing"],
      desc = L["While this page is open, every pad and dial shows only the group you are editing, with the groups inside it, whatever its When says. Nothing on them sends. It ends when you leave this page or combat starts."],
      -- A write of either value is a new choice: an Escape dismissal (QF-02) is forgotten.
      onChange = function()
          NS.Preview.ClearEditPreviewDismissal()
          NS.addon.Settings.Groups.SyncEditPreview()
      end },
}))

-- ── General ▸ Behavior ▸ Pads and dials: Role (QFE-F4, design §4.4) ──
-- Its own Your role heading until settings rework 2026-12-09 (P6: a one-row subsection, options-ui-§7).
-- The role the When editor's Role row matches, per character: Automatic (LibKa0s Role.Resolve: the
-- group's assignment, then on WoW Forever the talent tree with the most points, then the spec) or the
-- player's own pick. Stored in db.char.role, not the profile (settings/Schema.lua CHAR binds its get
-- and set). The Automatic entry, and the tooltip, name what Automatic found and where.
local ROLE_CHOICES = { "auto", "TANK", "HEALER", "DAMAGER" }
local function automaticPhrase()
    return NS.Situation.DescribeRole(NS.Compat.AutomaticRole())
end
local roleRow = {
    path = NS.addon.Settings.ROLE_PATH, type = "string", default = "auto", page = "general",
    group = BEHAVIOR, subgroup = SURFACES, label = L["Role"],
    desc = L["Per character: each character keeps its own. The role the Role condition matches. Automatic reads it from the game."],
    -- The Automatic entry names what it found, so the default is named without it.
    defaultText = L["Automatic"],
    values = function()
        return { { value = "auto", text = L["Automatic (%s)"]:format(automaticPhrase()) },
            { value = "TANK", text = L["Tank"] }, { value = "HEALER", text = L["Healer"] },
            { value = "DAMAGER", text = L["Damage"] } }
    end,
    validate = oneOf(ROLE_CHOICES),
}
-- The tooltip is read when the row is drawn, so it names what Automatic answers then; the library's
-- default sentence follows it (options-ui-§32), so `defaultAfter` answers the same words.
setmetatable(roleRow, { __index = function(row, key)
    if key ~= "tooltip" and key ~= "defaultAfter" then return nil end
    return row.desc .. " " .. L["Automatic now: %s."]:format(automaticPhrase())
end })
NS.addon.Settings.StampClosureRows({ roleRow })
NS.SchemaRuntime.AddRows({ roleRow })

-- Preview as… (spec §13.3) is not here: it is General › Master controls' extra (settings/Panel.lua).

-- ── General ▸ Window: the fade (LibKa0s#98, FF-2; options-ui, *The Window tab*, standard v2.133.0) ──
-- The library's rows (O.FadeRows, OptionsAppearance minor 9): Fade windows and displays, then
-- the Fade-in and Fade-out durations, 0 to 1 s in 0.05 s steps, 0 for none; the sliders are disabled
-- while the fade is off (the library reads this addon's config, registered in OnInitialize). On the
-- profile's `window` table, profile-scoped and additive (defaults/Profile.lua, no schema step). Added
-- after Behavior's rows and before the Skin rows, so the tab sits after Behavior and before Skin and
-- Keybindings. No onChange of ours: the fader reads the table at every show and hide. The fourth row, Tool
-- window scale (`window.toolScale`, 0.5 to 2, LibKa0s#167), sizes the library's own windows and carries
-- the library's onChange, which resizes the open ones. The words are this
-- addon's locale (the "(s)" in the two labels is the standard's ratified exception, options-ui-§21),
-- but for the scale row's tooltip: that is the library's, composed from TOOL_SCALE (LibKa0s#179), which names
-- the library windows this addon opens and no others, so one added here one day joins the list. masterScale
-- because Master controls hold a Master scale row.
local TOOL_SCALE = {
    windows = { "debugConsole", "copy", "performance", "icon", "skinPicker" },
    masterScale = true,
}
local WINDOW_DEFAULTS = NS.C.PROFILE.window
local fadeRows = NS.addon.Settings.Helpers.FadeRows({ base = "window", page = "general", group = L["Window"], toolScale = TOOL_SCALE,
    strings = { TAB = L["Window"], FADE = L["Fade windows and displays"],
        FADE_TIP = L["Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once."],
        FADE_IN = L["Fade-in duration (s)"],
        FADE_IN_TIP = L["How long a window or display takes to fade in, in seconds. 0 shows it at once."],
        FADE_OUT = L["Fade-out duration (s)"],
        FADE_OUT_TIP = L["How long a window or display takes to fade out, in seconds. 0 hides it at once."],
        TOOL_SCALE = L["Tool window scale"] } })
for _, row in ipairs(fadeRows) do
    -- The default from defaults/Profile.lua (savedvariables-§2), the same figures as the library's.
    row.default = WINDOW_DEFAULTS[row.key]
    if row.type == "number" then
        row.validate = isNumber
        row.normalize = function(v) return math.max(row.min, math.min(row.max, v)) end
    end
end
NS.SchemaRuntime.AddRows(fadeRows)

-- ── General ▸ Skin (skinning-§2, §3) ──
-- The skin this addon wears, per profile (core/SkinSetup.lua). The tab is the library's
-- O.AppearanceTab (key "Appearance", labeled "Skin"; settings/Panel.lua), which draws every row
-- below as its own controls, so each carries `skipRender`; they stay schema rows so the defaults
-- resolve, both resets reach them, and `/qc get|set skin.skin` validates against `values`. The
-- group is the tab's key, never translated: the host tab keyed by it takes its place in the strip,
-- after Behavior and before Keybindings.
--
-- Each onChange applies ONLY its own half (core/SkinSetup.lua says why): the tab and another addon's
-- "Copy to every Ka0s addon" call Skin:SetChoice before they write, so the write is a no-op, and a
-- bare `/qc set` still repaints. Nothing here asks the surfaces to rebuild.
local APPEARANCE = "Appearance"
local SKIN = NS.C.PROFILE.skin
local function skinRow(leaf, row)
    row.path, row.default = "skin." .. leaf, SKIN[leaf]
    row.page, row.group, row.skipRender = "general", APPEARANCE, true
    return row
end
NS.SchemaRuntime.AddRows({
    skinRow("source", { type = "string", values = NS.SKIN_SOURCE_OPTIONS, label = L["Skin source"],
        desc = L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."],
        onChange = function(v) NS.ApplySkinChoice(v, nil) end }),
    skinRow("skin", { type = "string", values = NS.SKIN_OPTIONS, label = L["Skin"],
        desc = L["The Ka0s skin this addon wears. Changes every window and panel right away."],
        onChange = function(v) NS.ApplySkinChoice(nil, v) end }),
    -- The Scope's two exceptions, drawn by the same tab as check boxes.
    skinRow("ignorePanel", { type = "bool", label = L["Ignore settings panel"],
        desc = L["Keep this addon's settings panel in the game's own look. Its windows still wear the skin."],
        onChange = function(v) NS.ApplySkinIgnore(v, nil) end }),
    skinRow("ignoreFonts", { type = "bool", label = L["Ignore fonts"],
        desc = L["Keep every font in this addon as the game draws it. The skin still colors the text."],
        onChange = function(v) NS.ApplySkinIgnore(nil, v) end }),
    -- The Font and texture section's two overrides, LibSharedMedia keys, "" for the skin's own.
    -- Free text, not a choice with `values`: a media pack may register its keys after this file
    -- loads, and `/qc set` takes any key.
    skinRow("font", { type = "string", label = L["Font"],
        desc = L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."],
        onChange = function(v) NS.ApplySkinOverride(v, nil) end }),
    skinRow("texture", { type = "string", label = L["Texture"],
        desc = L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."],
        onChange = function(v) NS.ApplySkinOverride(nil, v) end }),
    -- The Font outline (LibKa0s-Skin-1.0 minor 9, D-06), drawn by the same tab's "Font outline"
    -- dropdown: where the skin outlines this addon's text. `/qc set` validates against the modes.
    skinRow("outline", { type = "string", values = NS.SKIN_OUTLINE_OPTIONS, label = L["Font outline"],
        desc = L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."],
        onChange = function(v) NS.ApplySkinOutline(v) end }),
    -- The first-run skin picker's memory: set when the picker closes, so it shows once per
    -- profile. Drawn by nothing; a reset puts it back to false.
    skinRow("pickerSeen", { type = "bool", label = L["Skin picker seen"],
        desc = L["Whether the first-run skin picker was closed on this profile."] }),
})
