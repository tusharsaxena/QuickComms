local _, NS = ...
-- settings/SchemaMembers.lua — the member rows (architecture-§5): every field a player sets on a
-- callout, a group, a Comms Pad or a Comms Dial is a schema row whose path starts with the member's
-- kind. settings/Schema.lua resolves the member from the instance argument, or from the one its
-- editor page has selected (NS.State.editing), so the panel, the CLI, the pad's drag and Library's
-- own writers all write through NS.SchemaRuntime.Set.
-- modules/Library.lua keeps what is not a field: membership (create, delete, duplicate, restore),
-- the order of every list, the references a group and a surface hold, the ids and the seeding. Each
-- row's onChange hands the write to Library.Touch, which sends LIBRARY_CHANGED, so the pads rebuild
-- (in combat, at combat end, with the stale hint), naming the field so the editor pages repaint
-- only when what they draw changes shape. Paths resolve against Library.TEMPLATES at the boot
-- check; member rows are no AceDB default. Two row types are structured (a pad's or a dial's
-- point, a group's When): their pages draw their own
-- controls, and settings/Slash.lua's parse and format hooks type and print them on the command
-- line. Added on every load, the degraded one included: Library's writers need them
-- (tests/test_setup.lua pins that a degraded load's schema holds these rows and nothing else).

local L   = NS.L
local Lib = NS.Library
local T   = Lib.TEMPLATES

local GENERAL = L["General"]
-- The Layout tabs' first heading on both editor pages (settings rework 2026-12-09, P3), and the
-- Dial's Layout and animation tab (P2: the Animation tab's Open and Close joined Layout).
local SHAPE = L["Shape and size"]
local DIAL_LAYOUT = L["Layout and animation"]

-- A Library validator's reason code, as the line the seam hands back as its `why`.
local WHY = {
    badName   = L["A name is 1 to 32 characters."],
    badText   = L["Callout text must be text."],
    badChannel = L["That is not a channel Quick Comms sends on."],
    badEmote  = L["An emote is the game's emote token, such as POINT, or empty for none."],
    badPing   = L["A ping is attack, warning, onmyway or assist, or none."],
    badMarker = L["A marker is a number from 1 (star) to 8 (skull), 0 to clear the mark, or -1 for none."],
    badWorldMarker = L["A world marker is a number from 1 to 8 (as /wm numbers them), 0 to clear them all, or -1 for none."],
    badMacro  = L["A macro is text: one or more macro lines."],
    macroTooLong = L["Too long: the whole macro holds 255 bytes."],
    badCooldown = L["A cooldown is a whole number of seconds from 0 to 60, or -1 for the profile's default."],
    badIcon   = L["An icon is a texture id or a texture path."],
    badIconColor = L["An icon color is six hex digits (rrggbb), or empty for none."],
    notGlyph  = L["Only a LibKa0s glyph takes a color: choose one as the icon first."],
    badPoint  = L["A position is two anchor points and two numbers."],
    offScreen = L["That position is too far off the screen."],
    badWhen   = L["That condition is not one Quick Comms knows."],
    badRange  = L["The lowest key level is above the highest."],
    badParent = L["A parent group is one of your groups, or none."],
    selfParent = L["A group cannot be inside itself."],
    parentIsChild = L["That group is inside another group: groups go one level deep."],
    hasChildren = L["This group holds groups of its own, so it cannot go inside another: groups go one level deep."],
    badChoice = L["That is not one of the choices."],
    badColor  = L["A color is red, green and blue, and optionally alpha, each from 0 to 1."],
    noAction  = Lib.ACTION_WHY.noAction,
}

local function check(fn)
    return function(v, id)
        local ok, code = fn(v, id)
        if ok then return true end
        return false, WHY[code] or tostring(code)
    end
end

local function oneOf(list)
    local set = {}
    for _, item in ipairs(list) do set[item.value] = true end
    return check(function(v) return set[v] == true, "badChoice" end)
end

local function isNumber(v) return type(v) == "number" and v == v end
local function clamp(lo, hi, whole)
    return function(v)
        v = math.max(lo, math.min(hi, v))
        if whole then v = math.floor(v + 0.5) end
        return v
    end
end
local NUMBER = check(function(v) return isNumber(v), "badChoice" end)
-- The number rows of settings/AutoThank.lua hold their range the same way.
NS.addon.Settings.NumberCheck, NS.addon.Settings.Clamp = NUMBER, clamp

-- An icon typed into a text box: digits are a texture id, nothing is "no icon" (false, a value the
-- seam stores; nil would be a refusal), anything else a texture path.
local function iconValue(v)
    if type(v) ~= "string" then return v end
    local trimmed = v:match("^%s*(.-)%s*$")
    if trimmed == "" then return false end
    return tonumber(trimmed:match("^(%d+)$")) or trimmed
end

local function isText(v) return type(v) == "string", "badText" end

-- A row that is part of a callout's actions (spec §2): its own check, then Library.KeepsAction, so a
-- write never takes away a callout's last action (nor, in M1, adds a second). `value` reads the
-- typed value as the row's normalize would.
local function keepsAction(field, fn, value)
    return function(v, id)
        local ok, code = fn(v, id)
        if not ok then return false, code end
        if value then v = value(v) end
        return Lib.KeepsAction(id, field, v)
    end
end

-- A game emote typed on the command line (QFE-E2): a token in any case ("point" is POINT), a command
-- ("/point", read through the client's map), or nothing for none (false, a value the seam stores).
local function emoteValue(v)
    if type(v) ~= "string" then return v end
    local trimmed = v:match("^%s*(.-)%s*$")
    if trimmed == "" or trimmed:lower() == "none" then return false end
    return NS.Emotes.Find(trimmed) or NS.Emotes.Normalize(trimmed) or trimmed
end

-- A ping typed on the command line or picked (spec §5): its type as given, or nothing or "none" (any
-- case) for none (false, a value the seam stores).
local function pingValue(v)
    if type(v) ~= "string" then return v end
    local trimmed = v:match("^%s*(.-)%s*$")
    if trimmed == "" or trimmed:lower() == "none" then return false end
    return trimmed
end

-- A Macro action typed on the command line or in the popup's box (QC-8): its lines as Bake cleans them,
-- or nothing (no line) for none (false, a value the seam stores).
local function macroValue(v)
    if type(v) ~= "string" then return v end
    return NS.Bake.CleanMacro(v) or false
end

-- A raid target marker (spec §6): 1 (star) to 8 (skull), 0 to clear the mark (QC-23, /tm's own 0),
-- and -1, the none choice, for none (false), as callout.cooldown's Profile default is.
local function markerValue(v)
    if v == -1 then return false end
    return v
end

-- callout.ping's choices: none, then /ping's four types (Library.PING_TYPES).
local PING_LABEL = { attack = L["Attack"], warning = L["Warning"], onmyway = L["On my way"], assist = L["Assist"] }
local PINGS = { { value = "none", text = L["None"] } }
for _, v in ipairs(Lib.PING_TYPES) do PINGS[#PINGS + 1] = { value = v, text = PING_LABEL[v] } end

-- callout.marker's choices: none (-1), Clear mark (0), then 1 to 8, each drawn as its raid target icon.
local MARKERS = { { value = -1, text = L["None"] }, { value = 0, text = L["Clear mark"] } }
for n = 1, 8 do
    MARKERS[#MARKERS + 1] = { value = n, text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_" .. n .. ":0|t" }
end

-- callout.worldMarker's choices (R8-QC1): none (-1, read as false, as markerValue reads it), Clear all
-- (0), then /wm's 1 to 8, each drawn as its marker's art (core/Constants.lua WORLD_MARKERS).
local WORLD_MARKERS = { { value = -1, text = L["None"] }, { value = 0, text = L["Clear all"] } }
for n = 1, 8 do
    WORLD_MARKERS[#WORLD_MARKERS + 1] = { value = n, text = "|T" .. NS.Constants.WorldMarkerArt(n) .. ":0|t" }
end

-- A callout's cooldown (QC-3): -1, the Profile default choice, is false (the profile's default, a
-- value the seam stores); 0 is none; 1 to 60 seconds.
local function cooldownValue(v)
    if v == -1 then return false end
    return v
end

-- callout.cooldown's choices: the profile's default, none, then the common lengths in seconds.
local COOLDOWNS = { { value = -1, text = L["Profile default"] }, { value = 0, text = L["None"] } }
for _, n in ipairs({ 1, 2, 3, 5, 10, 15, 20, 30, 45, 60 }) do
    COOLDOWNS[#COOLDOWNS + 1] = { value = n, text = L["%d s"]:format(n) }
end

-- A parent group typed on the command line: empty text and "none" (any case) are no parent (false,
-- a value the seam stores), anything else the group id as typed, for Library.ValidParent to judge.
-- The seam checks the value as given, so the check reads it through this too.
local function parentValue(v)
    if type(v) ~= "string" then return v end
    local trimmed = v:match("^%s*(.-)%s*$")
    if trimmed == "" or trimmed:lower() == "none" then return false end
    return trimmed
end

-- callout.iconColor, group.iconColor: none, or six hex digits (Library.IconColorValue reads typed
-- text) on a member whose icon is a LibKa0s glyph. With no member addressed the value passes, so the
-- seam's missing-member refusal is the reason the player reads.
local function iconColorCheck(kind)
    return function(v, id)
        local c = Lib.IconColorValue(v)
        local ok, code = Lib.ValidIconColor(c)
        if not ok then return false, code end
        local m = Lib.Member(kind, id)
        if c and m and not Lib.IsGlyph(m.icon) then return false, "notGlyph" end
        return true
    end
end

-- What a When row takes, for the refusal of a value it can never match (localization-§4).
local function whenTakes(row)
    if NS.Resolver.ID_ROWS[row] then return L["an instance id (a whole number)"] end
    if row == "spec" then return L["a specialization id (a whole number)"] end
    if row == "characters" then
        return NS.Compat.RegionalNames() and L["a first name and surname"] or L["Name-Realm"]
    end
    local list = row == "class" and NS.GameIds.ALL_CLASSES or NS.Resolver.TOKENS[row] or {}
    return table.concat(list, ", ")
end

-- group.when: Library.ValidWhen, with a value the row can never match named, and what it takes.
local function validWhen(v)
    local ok, code, row, value = Lib.ValidWhen(v)
    if ok then return true end
    if code == "badValue" then
        return false, L["%s does not take %s. It takes: %s."]:format(NS.Resolver.LABEL[row] or tostring(row),
            tostring(value), whenTakes(row))
    end
    return false, code
end

local CHANNEL_LABEL = {
    smartGroup = L["Smart group (instance, raid or party)"],
    smartLead = L["Smart lead (raid warning when you can)"],
    party = L["Party"], raid = L["Raid"], instance = L["Instance"], raidWarning = L["Raid warning"],
    say = L["Say"], yell = L["Yell"], general = L["General (/1; Say when not joined)"],
    -- gameEmote is the no-Line kind (D10, combined actions §2): kept in the data, called None.
    emote = L["Emote"], gameEmote = L["None (no chat line)"],
}
local CHANNELS = {}
for i, kind in ipairs(NS.Channels.KINDS) do CHANNELS[i] = { value = kind, text = CHANNEL_LABEL[kind] or kind } end

local function choices(pairsList)
    local out = {}
    for i, p in ipairs(pairsList) do out[i] = { value = p[1], text = p[2] } end
    return out
end

local GROUPS_AS = choices({ { "sections", L["Sections"] }, { "merged", L["One list"] }, { "tabs", L["Tabs (the mouse wheel switches)"] } })
local ORIENTATION = choices({ { "horizontal", L["Horizontal"] }, { "vertical", L["Vertical"] }, { "grid", L["Grid"] } })
-- `up` (Upward) is retired: migration step 4 reads it as rightUp (B2).
local GROWTH = choices({ { "right", L["Right and down"] }, { "left", L["Left and down"] },
    { "rightUp", L["Right and up"] }, { "leftUp", L["Left and up"] } })
local STYLE = choices({ { "iconLabel", L["Icon and label"] }, { "icon", L["Icon only"] }, { "label", L["Label only"] } })
local VISIBILITY = choices({ { "always", L["Always"] }, { "inCombat", L["Only in combat"] },
    { "outOfCombat", L["Only out of combat"] }, { "whenActive", L["When a group is active"] }, { "never", L["Never"] } })
local FADE = choices({ { "none", L["Never"] }, { "outOfCombat", L["Out of combat"] }, { "mouseover", L["Until the mouse is over it"] } })
local MODE = choices({ { "categories", L["Categories"] }, { "flat", L["Flat"] } })
local OPEN_AT = choices({ { "center", L["At its place"] }, { "cursor", L["At the cursor"] } })
local SLICES = { { value = NS.DialLayout.AUTO, text = L["Auto"] } }
for _, n in ipairs({ 4, 6, 8, 12 }) do SLICES[#SLICES + 1] = { value = n, text = tostring(n) } end

local ROWS = {
    -- A callout's rows (spec §13.1, as amended 2026-10-17): addressed by id alone, drawn by the callout
    -- popup against its draft; `page` is only their /qc list heading. Name and text have no default: a
    -- reset never blanks them.
    { path = "callout.name", instance = "callout", type = "string", dialogControl = "EditBox",
      maxLetters = Lib.NAME_MAX, page = "callouts", group = GENERAL, label = L["Name"],
      desc = L["What the button and the lists call this callout."],
      validate = check(Lib.ValidName) },
    { path = "callout.text", instance = "callout", type = "string", dialogControl = "EditBox",
      maxLetters = 255, page = "callouts", group = GENERAL, label = L["Text"],
      desc = L["What is sent. Tokens in braces are filled in: {target}, {focus}, {skull}, {me}, {spec}, {key}, {dungeon}, {coordinates}, {spell:ID}; in a raid, {group1} to {group8}. Press Enter to apply."],
      validate = check(keepsAction("text", isText)) },
    { path = "callout.channel", instance = "callout", type = "string", default = T.callout.channel,
      values = CHANNELS, page = "callouts", group = GENERAL, label = L["Channel"],
      desc = L["Where it is sent. Smart group picks instance, raid or party chat for the group you are in when the pad is built."],
      validate = check(keepsAction("channel", function(v) return NS.Channels.IsKind(v), "badChannel" end)) },
    -- A game emote's token (QFE-E2): one of a callout's four actions (#16), performed after its Line.
    -- Its default is false, none. The popup draws it as the emote picker, never a row.
    { path = "callout.emote", instance = "callout", type = "string", default = false,
      page = "callouts", group = GENERAL, label = L["Game emote"], defaultText = L["None"],
      desc = L["The game emote this callout performs, by its token (POINT) or command (/point), after its chat line if it has one. It acts on your target, as the game's own emote does."],
      -- The seam checks the value as given, so the check reads it through emoteValue too.
      normalize = emoteValue,
      validate = check(keepsAction("emote", function(v) v = emoteValue(v) return v ~= nil and Lib.ValidEmote(v), "badEmote" end,
          emoteValue)) },
    -- A ping on the target (#17, spec §5), one of a callout's actions. Its default is false, none; the
    -- none choice is "none", read as false. Not reset-exempt, as callout.emote is not (D11).
    { path = "callout.ping", instance = "callout", type = "string", default = false, values = PINGS,
      page = "callouts", group = GENERAL, label = L["Ping"], defaultText = L["None"],
      desc = L["The ping this callout places on your target: Attack, Warning, On my way or Assist. None places no ping."],
      normalize = pingValue,
      validate = check(keepsAction("ping", function(v) return Lib.ValidPing(pingValue(v)), "badPing" end, pingValue)) },
    -- A raid target marker on the target (#18, spec §6), one of a callout's actions: 1 (star) to 8
    -- (skull), or 0, Clear mark (QC-23). Its default is false, none; the none choice is -1, read as
    -- false. Not reset-exempt (D11).
    { path = "callout.marker", instance = "callout", type = "number", default = false, values = MARKERS,
      page = "callouts", group = GENERAL, label = L["Raid marker"], defaultText = L["None"],
      desc = L["The raid target marker this callout puts on your target, from star to skull. Clear mark takes your target's mark off. None marks nothing."],
      normalize = markerValue,
      validate = check(keepsAction("marker", function(v) return Lib.ValidMarker(markerValue(v)), "badMarker" end,
          markerValue)) },
    -- A world marker (R8-QC1), one of a callout's actions: /wm's 1 to 8, placed where the player clicks
    -- the ground, or 0, Clear all (/cwm all). Its default is false, none; the none choice is -1, read as
    -- false, as callout.marker's is. Not reset-exempt (D11).
    { path = "callout.worldMarker", instance = "callout", type = "number", default = false, values = WORLD_MARKERS,
      page = "callouts", group = GENERAL, label = L["World marker"], defaultText = L["None"],
      desc = L["The world marker this callout places: press, then click the ground where it goes. Clear all takes every world marker off. None places none. In a raid it needs leader or assist."],
      normalize = markerValue,
      validate = check(keepsAction("worldMarker", function(v) return Lib.ValidWorldMarker(markerValue(v)), "badWorldMarker" end,
          markerValue)) },
    -- The Macro action (QC-8, QuickComms#8, owner ruling 2026-12-13): the player's own macro lines, baked
    -- last and raw (no tokens) into what the other actions leave of the 255 bytes. Its default is false,
    -- none. The popup draws it as a multi-line box; on the command line it is one line.
    { path = "callout.macro", instance = "callout", type = "string", default = false,
      page = "callouts", group = GENERAL, label = L["Macro"],
      desc = L["Macro lines this callout runs after its other actions, as a macro of yours would: /cast, /use, /target and the rest. Nothing in braces is filled in. With the other actions the whole macro holds 255 bytes. A shared or imported callout never brings its macro."],
      normalize = macroValue,
      validate = check(keepsAction("macro", function(v) return NS.Bake.ValidMacro(macroValue(v)) end, macroValue)) },
    -- The callout's cooldown (QC-3, QuickComms#3): no action, so no keepsAction. Its default is false,
    -- the profile's behavior.calloutCooldown; the Profile default choice is -1, read as false.
    { path = "callout.cooldown", instance = "callout", type = "number", default = false, values = COOLDOWNS,
      page = "callouts", group = GENERAL, label = L["Cooldown"], defaultText = L["Profile default"],
      desc = L["After this callout is sent, it cannot be sent again for this long, and its buttons show a sweep. Profile default uses Callout cooldown (seconds) (the General page > Behavior)."],
      normalize = cooldownValue,
      validate = check(function(v) return NS.Cooldown.Valid(cooldownValue(v)), "badCooldown" end) },
    -- Icon's default is false, "no icon", so `/qc reset callout.icon` clears it; the page's Defaults
    -- keeps it (settings/Schema.lua resetExempt), as its tooltip says.
    { path = "callout.icon", instance = "callout", type = "string", dialogControl = "EditBox", default = false,
      page = "callouts", group = GENERAL, label = L["Icon"],
      desc = L["A texture id (a number) or a texture path (a LibKa0s icon by its path). Leave it empty for the default icon. Press Enter to apply."],
      normalize = iconValue, validate = check(function(v) return v == false or type(v) == "string", "badIcon" end) },
    -- A glyph's color. Its default is false, none (white), so `/qc reset callout.iconColor <id>` clears
    -- it; the page's Defaults keeps it with the icon (settings/Schema.lua resetExempt). Only a glyph
    -- takes one, and an icon write that is no glyph clears it (the onChange loop below). The icon
    -- browser's swatch draws it, never a text box.
    { path = "callout.iconColor", instance = "callout", type = "string", default = false,
      page = "callouts", group = GENERAL, label = L["Icon color"],
      desc = L["The color a LibKa0s glyph icon is drawn in: six hex digits (rrggbb). Leave it empty for white."],
      normalize = Lib.IconColorValue, validate = check(iconColorCheck("callout")) },

    -- Groups page (spec §13.1, §13.2).
    { path = "group.name", instance = "group", type = "string", dialogControl = "EditBox",
      maxLetters = Lib.NAME_MAX, page = "groups", group = GENERAL, label = L["Name"],
      desc = L["What the pad's section and the lists call this group. Press Enter or click Save to store it."],
      validate = check(Lib.ValidName) },
    { path = "group.icon", instance = "group", type = "string", dialogControl = "EditBox", default = false,
      page = "groups", group = GENERAL, label = L["Icon"],
      desc = L["A texture id (a number) or a texture path (a LibKa0s icon by its path). Leave it empty for the default icon. Press Enter to apply."],
      normalize = iconValue, validate = check(function(v) return v == false or type(v) == "string", "badIcon" end) },
    -- As callout.iconColor. The General tab leaves it out of its rows (settings/Groups.lua).
    { path = "group.iconColor", instance = "group", type = "string", default = false,
      page = "groups", group = GENERAL, label = L["Icon color"],
      desc = L["The color a LibKa0s glyph icon is drawn in: six hex digits (rrggbb). Leave it empty for white."],
      normalize = Lib.IconColorValue, validate = check(iconColorCheck("group")) },
    { path = "group.enabled", instance = "group", type = "bool", default = T.group.enabled,
      page = "groups", group = GENERAL, label = L["Enable this group"],
      desc = L["Show this group wherever its When matches (its parent's, while Inherit when conditions is ticked). Off keeps the group and its place on every pad."] },
    -- Nesting (2026-10-18-builtins-as-groups-design.md, goal 2): the top-level group this one sits
    -- inside, or none (false). The General tab draws it as its own dropdown of the groups it may take
    -- (settings/Groups.lua); /qc takes a group id or none. Taking a parent takes the group off every
    -- surface (Library.SettleParent, below). A page's Defaults keeps it (settings/Schema.lua resetExempt).
    { path = "group.parent", instance = "group", type = "string", dialogControl = "EditBox", default = false,
      page = "groups", group = GENERAL, label = L["Parent group"], defaultText = L["None"],
      desc = L["The group this one sits inside. It shows wherever that group does, in a section (or a ring) of its own, while its conditions match (its parent's, while Inherit when conditions is ticked). None makes it a group of its own."],
      normalize = parentValue, validate = check(function(v, id) return Lib.ValidParent(parentValue(v), id) end) },
    -- Inherit when conditions (2026-10-18-when-drawers-design.md §3): a child judged by its parent's
    -- When instead of its own (Resolver.WhenOf), which is kept. On by default; an absent field reads as
    -- on. The When tab draws it as its own checkbox at its top (settings/Groups_When.lua, item 020
    -- QUI-L03: on General beside Parent group until then). Listed before group.when, so the When tab
    -- still follows General.
    { path = "group.inheritWhen", instance = "group", type = "bool", default = T.group.inheritWhen,
      page = "groups", group = L["When"], label = L["Inherit when conditions"], needs = L["Parent group (Groups > General)"],
      validate = check(function(v) return type(v) == "boolean", "badChoice" end),
      desc = L["Use the parent group's When instead of this group's own. This group's own conditions are kept for when you untick it. Only a group inside another group inherits."] },
    { path = "group.when", instance = "group", type = "when",
      page = "groups", group = L["When"], label = L["When"],
      desc = L["The conditions under which this group is active. Every condition you set must match; a condition left as Any does not limit the group; within a condition, any value may."],
      validate = check(validWhen) },

    -- Pad page (spec §10.2, §10.3, §13.1).
    { path = "pad.name", instance = "pad", type = "string", dialogControl = "EditBox", maxLetters = Lib.NAME_MAX,
      page = "pads", group = GENERAL, label = L["Name"],
      desc = L["What the drag strip and the lists call this pad. Press Enter or click Save to store it."],
      validate = check(Lib.ValidName) },
    { path = "pad.enabled", instance = "pad", type = "bool", default = T.pad.enabled,
      page = "pads", group = GENERAL, label = L["Enable this pad"],
      desc = L["Draw this pad. A disabled pad keeps its groups and its settings."] },
    -- Visibility, Fade and Faded opacity (`pad.look.*`, the paths kept) under General's Visibility heading
    -- (owner request, 2026-10-20; on the Window tab before): General's first row stays Name, so the
    -- options library still draws General first.
    { path = "pad.look.visibility", instance = "pad", type = "string", default = T.pad.look.visibility,
      values = VISIBILITY, page = "pads", group = GENERAL, subgroup = L["Visibility"], label = L["Visibility"],
      desc = L["When this pad shows. General visibility applies on top. When a group is active is decided at the last change out of combat."],
      validate = oneOf(VISIBILITY) },
    { path = "pad.look.fade", instance = "pad", type = "string", default = T.pad.look.fade,
      values = FADE, page = "pads", group = GENERAL, subgroup = L["Visibility"], label = L["Fade"],
      desc = L["Fade the pad out of combat, or until the mouse is over it."],
      validate = oneOf(FADE) },
    { path = "pad.look.fadeAlpha", instance = "pad", type = "number", default = T.pad.look.fadeAlpha,
      min = 0, max = 1, step = 0.05, page = "pads", group = GENERAL, subgroup = L["Visibility"], label = L["Faded opacity"],
      desc = L["Opacity of the pad while it is faded."], isPercent = true, needs = L["Fade"],
      disabledIf = function() return NS.SchemaRuntime.Get("pad.look.fade") == "none" end, validate = NUMBER, normalize = clamp(0, 1) },
    { path = "pad.groupsAs", instance = "pad", type = "string", default = T.pad.groupsAs, values = GROUPS_AS,
      page = "pads", group = L["Groups"], label = L["Show groups as"],
      desc = L["Sections under small headings, one merged list, or one group at a time (the mouse wheel over the pad switches; not in combat)."],
      validate = oneOf(GROUPS_AS) },
    -- Pad > Layout's shape rows under their own Shape and size heading, above Position (settings
    -- rework 2026-12-09, P3: unheaded until then, options-ui-§7).
    { path = "pad.layout.orientation", instance = "pad", type = "string", default = T.pad.layout.orientation,
      values = ORIENTATION, page = "pads", group = L["Layout"], subgroup = SHAPE, label = L["Orientation"],
      desc = L["One row, one column, or a grid."], validate = oneOf(ORIENTATION) },
    { path = "pad.layout.columns", instance = "pad", type = "number", default = T.pad.layout.columns,
      min = 1, max = 12, step = 1, page = "pads", group = L["Layout"], subgroup = SHAPE, label = L["Grid columns"],
      desc = L["Buttons per row when the orientation is Grid."], needs = L["Orientation set to Grid"],
      disabledIf = function() return NS.SchemaRuntime.Get("pad.layout.orientation") ~= "grid" end,
      validate = NUMBER, normalize = clamp(1, 12, true) },
    { path = "pad.layout.growth", instance = "pad", type = "string", default = T.pad.layout.growth,
      values = GROWTH, page = "pads", group = L["Layout"], subgroup = SHAPE, label = L["Growth direction"],
      desc = L["Which way new buttons are added."], validate = oneOf(GROWTH) },
    { path = "pad.layout.style", instance = "pad", type = "string", default = T.pad.layout.style,
      values = STYLE, page = "pads", group = L["Layout"], subgroup = SHAPE, label = L["Button style"],
      desc = L["Icon only puts the callout's name in its tooltip."], validate = oneOf(STYLE) },
    { path = "pad.layout.scale", instance = "pad", type = "number", default = T.pad.layout.scale,
      min = 0.5, max = 2, step = 0.05, page = "pads", group = L["Layout"], subgroup = SHAPE, label = L["Pad scale"],
      desc = L["Scales this pad."],
      tail = L["Multiplied by Master scale on the General page > Master controls."],
      validate = NUMBER, normalize = clamp(0.5, 2) },
    { path = "pad.layout.spacing", instance = "pad", type = "number", default = T.pad.layout.spacing,
      min = 0, max = 20, step = 1, page = "pads", group = L["Layout"], subgroup = SHAPE, label = L["Button spacing (px)"],
      desc = L["Gap between the buttons, in pixels."], validate = NUMBER, normalize = clamp(0, 20, true) },
    -- Position's default is false, the default place, so `/qc reset pad.point` brings a pad back; the
    -- page's Defaults keeps the position (settings/Schema.lua resetExempt), as its tooltip says.
    { path = "pad.point", instance = "pad", type = "point", default = false,
      page = "pads", group = L["Layout"], label = L["Position"],
      desc = L["Where the pad sits. Drag it while unlocked, or type an offset."],
      validate = check(Lib.ValidPoint) },
    -- Minimized (MIN-QC, ruling D1 B; standalone-windows, *The minimize mark*, v2.132.0): the pad
    -- folded to its header row, stored in the profile like Lock. The header's stock minimize mark
    -- writes it (modules/Pad.lua Pad.ToggleCollapsed), so the page draws no control (`skipRender`); it
    -- stays a row so `/qc get|set|reset pad.collapsed` reach it. A page's Defaults keeps it
    -- (settings/Schema.lua resetExempt), as it keeps the position. Its onChange re-lays this pad
    -- alone (Pad.Refold, below), never every surface.
    { path = "pad.collapsed", instance = "pad", type = "bool", default = T.pad.collapsed,
      page = "pads", group = L["Layout"], skipRender = true, label = L["Minimized"],
      desc = L["Folded to its header row. The minimize mark on the pad's header folds and expands it; its position and layout are kept."],
      validate = check(function(v) return type(v) == "boolean", "badChoice" end) },

    -- Dial page (spec §11, §13.1). Relaxed is the only interaction in v1.0.0, so there is no
    -- interaction, delay or tap-action row (Quick mode brings them with the C7 upgrade), and no depth
    -- row (owner ruling R5: depth is §11.3's limit, warned about on the Groups tab).
    { path = "dial.name", instance = "dial", type = "string", dialogControl = "EditBox", maxLetters = Lib.NAME_MAX,
      page = "dials", group = GENERAL, label = L["Name"],
      desc = L["What the lists and the dial's first ring call this dial. Press Enter or click Save to store it."],
      validate = check(Lib.ValidName) },
    { path = "dial.enabled", instance = "dial", type = "bool", default = T.dial.enabled,
      page = "dials", group = GENERAL, label = L["Enable this dial"],
      desc = L["Build this dial. A disabled dial keeps its groups and settings, and its key opens nothing."] },
    { path = "dial.mode", instance = "dial", type = "string", default = T.dial.mode, values = MODE,
      page = "dials", group = L["Groups"], label = L["Show groups as"],
      desc = L["Categories: the first ring holds your groups and a click opens one. Flat: the first ring holds callouts, highest group first, with More for the rest."],
      validate = oneOf(MODE) },
    -- The Layout and animation tab (the Wheel tab until item 020, QUI-L22; Layout until settings rework
    -- 2026-12-09, P2, when the Animation tab's Open and Close joined it): Shape and size, then Position.
    { path = "dial.slices", instance = "dial", type = "number", default = T.dial.slices, values = SLICES,
      page = "dials", group = DIAL_LAYOUT, subgroup = SHAPE, label = L["Slices per ring"],
      desc = L["How many slices a ring has. Auto spreads a ring's slices evenly around it, up to 12. A ring with more turns pages with the arrows under the dial. A ring that opens other rings has at most 8."],
      validate = oneOf(SLICES) },
    { path = "dial.radius", instance = "dial", type = "number", default = T.dial.radius,
      min = NS.DialLayout.RADIUS_MIN, max = NS.DialLayout.RADIUS_MAX, step = 2,
      page = "dials", group = DIAL_LAYOUT, subgroup = SHAPE, label = L["Ring radius (px)"],
      desc = L["How big the dial is, in pixels. The disc grows with it, and automatic icon offset and size follow it."],
      validate = NUMBER, normalize = clamp(NS.DialLayout.RADIUS_MIN, NS.DialLayout.RADIUS_MAX, true) },
    -- The gap between slices (`dial.slice.*`, its path kept): on Layout, alone after Slices per ring |
    -- Ring radius, since it feeds the Auto count beside it (item 020, QUI-L21; on Slices under its own
    -- Gap heading until then).
    { path = "dial.slice.gap", instance = "dial", type = "number", default = T.dial.slice.gap,
      min = 0, max = 20, step = 1, page = "dials", group = DIAL_LAYOUT, subgroup = SHAPE, label = L["Slice spacing (px)"], startsLine = true,
      desc = L["Gap between the slices, in pixels. 0 draws them touching."],
      validate = NUMBER, normalize = clamp(0, 20, true) },
    -- The Position block's first row, above X and Y (settings/Dials.lua renderLayout).
    { path = "dial.openAt", instance = "dial", type = "string", default = T.dial.openAt, values = OPEN_AT,
      page = "dials", group = DIAL_LAYOUT, subgroup = L["Position"], label = L["Open at"],
      desc = L["Where the dial opens: at its place (set below), or wherever the cursor is."],
      validate = oneOf(OPEN_AT) },
    -- Position's default is false (the default place), so `/qc reset dial.point` reaches it; the page's
    -- Defaults keeps it (settings/Schema.lua resetExempt), as its tooltip says. As the pad.point row.
    -- A dial has no key row: its key is WoW's own binding (Options -> Keybindings, modules/Dial.lua).
    { path = "dial.point", instance = "dial", type = "point", default = false,
      page = "dials", group = DIAL_LAYOUT, label = L["Position"],
      desc = L["Where the dial opens at its place. Type an offset from the middle of the screen."],
      validate = check(Lib.ValidPoint) },
}

-- ── a pad's window tabs (spec §10.3, §19 row 5; options-ui-§16, §17) ───────────────────────────

-- The font blocks, the border blocks and the background swatches with their class-color companions,
-- each COMPOSED by the options library (a hand-written copy is anti-pattern #73) and then stamped as
-- pad member rows: the instance, a check per leaf, and the defaults Library ships (Library.TEMPLATES).
-- The class color is the player's (`classColorSource = "player"`, the composer's default): a pad's
-- text is about no unit. A background is not a bar, so it takes a swatch and its companion only. On
-- a degraded load the composers are hollow and these rows are absent.
--
-- The full skin (LibKa0s v1.85.0, cause D7): a color and Font shadow have no composer row, so each takes
-- a bool row of its own in `spec.extra` (blockSpec's `follow`, followRow): default on, and the swatch
-- beside it stays live and keeps its value (options-ui-§17: no disabledIf on a composed pair).
--
-- The Window tab (the Look tab before) became three tabs on 2026-10-20 (owner request), each under
-- its own headings, in strip order outside in since item 020 (QUI-L09): Window (`pad.look.*`, the
-- stored key kept: Background; Border; no font, the owner's call), Header (`pad.header.*`: Size, its
-- Header height; Font; Background; Border) and Section titles (`pad.section.*`: Size, its height, 0
-- automatic; Font, the section titles'; and the Background and Border of the band behind each
-- title). Header and Section titles were Pad header and Section header until item 020 (QUI-L10). It
-- was Main window, with Visibility, Fade and Faded opacity, until those moved to General (owner
-- request, 2026-10-20). Every background swatch reads Background color (QUI-L12).
--
-- The Buttons tab (`pad.button.*`, 2026-10-20; `pad.chip.*` until the rename) styles the buttons
-- themselves, its blocks in the styled tabs' order (item 020, QUI-L12): Size (Button width, moved from
-- Layout, and Button height, 0 automatic), Font (the buttons' labels only), Background (the button's
-- own; headed Color until then), Border, Button glow (off by default: a LibCustomGlow effect around
-- the whole button, in one of the Icons tab's four styles, at that tab's knob defaults) and Shine.

local function unit01(c) return type(c) == "number" and c >= 0 and c <= 1 end

-- A color as the color picker stores it, keyed ({ r, g, b, a }) or positional, alpha optional.
local function isColor(v)
    if type(v) ~= "table" then return false, "badColor" end
    local a = v.a or v[4] or 1
    return unit01(v.r or v[1]) and unit01(v.g or v[2]) and unit01(v.b or v[3]) and unit01(a), "badColor"
end

local function isName(v) return type(v) == "string" and v ~= "", "badChoice" end

local BOOL = check(function(v) return type(v) == "boolean", "badChoice" end)

-- A checked color rebuilt as { r, g, b, a } (LibKa0s Core's RGBA reads both shapes, alpha 1 when it
-- is absent), so a stored color holds its four channels and nothing else: a written color's extra
-- keys never reach SavedVariables.
local Core = LibStub and LibStub("LibKa0s-Core-1.0", true)
local function fourChannels(v)
    local r, g, b, a
    if Core and Core.RGBA then
        r, g, b, a = Core.RGBA(v, 1, 1, 1, 1)
    else
        r, g, b, a = v.r or v[1], v.g or v[2], v.b or v[3], v.a or v[4] or 1
    end
    return { r = r, g = g, b = b, a = a }
end

-- The checks every composed leaf takes, by its leaf name, whichever block it is in.
local function composedChecks(O)
    local flags = O.FONT_FLAGS or {}
    local color = { validate = check(isColor), normalize = fourChannels }
    return {
        font = { validate = check(isName) },
        fontSize = { validate = NUMBER, normalize = clamp(6, 32, true) },
        fontColor = color,
        useClassColorFont = { validate = BOOL },
        -- A picked flag, or From skin ("@skin", LibKa0s v1.82.0's flagsFromSkin; D-07).
        fontFlags = { validate = check(function(v)
            return type(v) == "string" and (flags[v] ~= nil or v == NS.Skin.FROM_SKIN), "badChoice"
        end) },
        fontShadow = { validate = BOOL },
        borderStyle = { validate = check(isName) },
        borderSize = { validate = NUMBER, normalize = clamp(0, 16, true) },
        borderColor = color,
        useClassColorBorder = { validate = BOOL },
        background = color,
        useClassColorBackground = { validate = BOOL },
        -- The composers' "Use the skin's font / border" companions (QC-03, skinning-§6).
        fontFromSkin = { validate = BOOL },
        borderStyleFromSkin = { validate = BOOL },
    }
end

-- One composed block's rows stamped as pad member rows: `prefix` names the pad's table
-- ("pad.look.", "pad.header.", "pad.section.", "pad.button."), `defaults` that table's shipped values.
local function stampBlock(out, list, prefix, checks, instance)
    for _, row in ipairs(list) do
        local leaf = row.path:sub(#prefix + 1)
        local c = checks[leaf] or (leaf:match("FromSkin$") and { validate = BOOL }) or {}
        -- A rule a row came with stays: assigning over it would let the Schema seam write anything.
        row.instance, row.validate, row.normalize = instance or "pad", row.validate or c.validate, c.normalize
        out[#out + 1] = row
    end
end

-- One "Use the skin's ..." row in a block's `spec.extra`: `key` the value it governs, `what` the row's
-- label, `governs` the row it names (a block's own, so its heading says whose), `desc` its own words when
-- one row's name is not the whole of it.
local function followRow(prefix, key, what, governs, desc)
    return { path = prefix .. key .. "FromSkin", type = "bool", default = true, label = what,
        desc = desc or L["Draw the %s from the skin. The %s row keeps its value, and is not read while this is on."]:format(
            governs:lower(), governs) }
end

-- Every Font and Border block follows the skin through its companion (QC-03, the composers'
-- `fromSkin`; DECISIONS X3, X4): the companions default true in defaults/PadStyle.lua, so the spec's
-- `defaults` carry that. `follow` (cause D7) adds a color's own row: a swatch's label when it is true.
-- `flagsFromSkin` (OptionsCompose minor 14, LibKa0s v1.82.0, D-07) leads every Font block's flags with
-- From skin, its default; `fromSkin` with it is the minimum font setting. Only FontGroup reads it.
local function blockSpec(prefix, group, subgroup, defaults, extra)
    local spec = { prefix = prefix, page = prefix:match("^dial") and "dials" or "pads", group = group,
        subgroup = subgroup, defaults = defaults, fromSkin = true, flagsFromSkin = true }
    for k, v in pairs(extra or {}) do spec[k] = v end
    if spec.follow then
        spec.extra = { followRow(prefix, spec.key, L["Use the skin's color"], spec.label, spec.followDesc) }
    end
    -- The composer ends its own rows' words with what they wait for; the extras are this file's.
    for _, row in ipairs(spec.needs and spec.extra or {}) do row.needs = spec.needs end
    return spec
end

-- A Font block's spec: its color and its shadow each on the skin.
local function fontSpec(prefix, group, subgroup, defaults, needs)
    return blockSpec(prefix, group, subgroup, defaults, { needs = needs, extra = {
        followRow(prefix, "fontColor", L["Use the skin's color"], L["Font color"]),
        followRow(prefix, "fontShadow", L["Use the skin's shadow"], L["Font shadow"]) } })
end

-- A Border block's spec: the bar family, so the companion governs the thickness too, and its color.
local function borderSpec(prefix, group, subgroup, defaults)
    return blockSpec(prefix, group, subgroup, defaults, { fromSkin = "bar", extra = {
        followRow(prefix, "borderColor", L["Use the skin's color"], L["Border color"]) } })
end

-- The three tabs, in strip order: the options library orders a page's tabs by each group's first
-- row, so these rows come after Layout's and before the Buttons tab's, Window's first.
local PAD_HEADER, SECTION_HEADER, WINDOW = L["Header"], L["Section titles"], L["Window"]
local LOOK, HEAD, SECT = "pad.look.", "pad.header.", "pad.section."
local HEADER_H, SECTION_H = NS.PadDefaults.HEADER_H, NS.PadDefaults.SECTION_H

-- One styled tab's Font (when `font`), Background and Border blocks, each under its own heading.
local function styleBlocks(out, O, checks, prefix, group, defaults, font)
    if font then stampBlock(out, O.FontGroup(fontSpec(prefix, group, L["Font"], defaults)), prefix, checks) end
    stampBlock(out, O.ColorPair(blockSpec(prefix, group, L["Background"], defaults,
        { key = "background", label = L["Background color"], follow = true })), prefix, checks)
    stampBlock(out, O.BorderGroup(borderSpec(prefix, group, L["Border"], defaults)), prefix, checks)
end

local function windowRows()
    local O = NS.addon.Settings.Helpers
    local checks = composedChecks(O)
    local SIZE = L["Size"]
    -- Window: its Background and Border; no font (Visibility, Fade and Faded opacity are on General).
    local out = {}
    styleBlocks(out, O, checks, LOOK, WINDOW, T.pad.look, false)
    out[#out + 1] = { path = HEAD .. "height", instance = "pad", type = "number", default = T.pad.header.height,
        min = HEADER_H.min, max = HEADER_H.max, step = 1, page = "pads", group = PAD_HEADER, subgroup = SIZE,
        label = L["Header height (px)"], startsLine = true,
        desc = L["How tall the pad's header row is, in pixels: the row with the situation (World, M+, Raid) and the collapse button."],
        validate = NUMBER, normalize = clamp(HEADER_H.min, HEADER_H.max, true) }
    styleBlocks(out, O, checks, HEAD, PAD_HEADER, T.pad.header, true)
    out[#out + 1] = { path = SECT .. "height", instance = "pad", type = "number", default = T.pad.section.height,
        min = SECTION_H.min, max = SECTION_H.max, step = 1, page = "pads", group = SECTION_HEADER, subgroup = SIZE,
        label = L["Section title height (px, 0 = automatic)"], zeroText = L["Automatic"], startsLine = true,
        desc = L["How tall each section title's row is, in pixels. 0 grows it to hold its font."],
        validate = NUMBER, normalize = clamp(SECTION_H.min, SECTION_H.max, true) }
    styleBlocks(out, O, checks, SECT, SECTION_HEADER, T.pad.section, true)
    return out
end

for _, row in ipairs(windowRows()) do ROWS[#ROWS + 1] = row end

local BUTTON, BUTTONP = L["Buttons"], "pad.button."
local BUTTON_H = NS.PadDefaults.BUTTON_H

-- The shine overlay's looks (modules/Shine.lua NS.Shine.LOOKS, in its order) by name.
local SHINE_LABEL = { none = L["None"], gloss = L["Gloss cap"], glossfade = L["Gloss fade"], orb = L["Glass orb"],
    frost = L["Frosted glass"], fluid = L["Fluid glass"], bevel = L["Bevel"], rim = L["Rim light"] }
local SHINE_LOOK = {}
for i, look in ipairs(NS.Shine.LOOKS) do SHINE_LOOK[i] = { value = look, text = SHINE_LABEL[look] or look } end

--- A Shine heading's rows (shine overlay, 2026-10-21): the look, its Strength (0 to 100 percent, step
--- 5), the tint and Fluid glass's two bloom colors, each a composed swatch with its class-color
--- companion. `spec` names the block: `prefix` ("pad.button."), `instance`, `page`, `tab`, the shipped
--- `defaults` table and the owner tokens `lookToken`, `tintToken` and `strengthToken` the block follows.
--- Strength and the tint gray out while the look that DRAWS is None (as the pointer rows do while Show
--- pointer is off): the skin's while Use the skin's shine is on, whatever the stored look says. Strength
--- grays out while that box is on too: the skin's token draws then, and the row keeps its value. The blooms are Fluid glass's own, so they show only under it
--- (options-ui-§22, LibKa0s#67).
local function shineRows(O, checks, spec)
    local prefix, def, SHINE = spec.prefix, spec.defaults, L["Shine"]
    for _, k in ipairs({ "shineTint", "shineBloomA", "shineBloomB" }) do checks[k] = checks.background end
    for _, k in ipairs({ "useClassColorShineTint", "useClassColorShineBloomA", "useClassColorShineBloomB" }) do
        checks[k] = { validate = BOOL }
    end
    local function lookNow() return NS.SchemaRuntime.Get(prefix .. "shineLook") or def.shineLook end
    local function off()
        local follows = NS.SchemaRuntime.Get(prefix .. "shineFromSkin")
        return NS.Shine.Resolve({ shineFromSkin = follows, shineLook = lookNow() }, spec.lookToken,
            spec.tintToken).look == "none"
    end
    local function skinStrength()
        return (NS.Skin.IsEnabled() and NS.SchemaRuntime.Get(prefix .. "shineFromSkin") == true) or off()
    end
    local LOOKS_ON = L["Shine look set to anything but None"]
    local onlyFluid = { path = prefix .. "shineLook", equals = "fluid" }
    local function base(r)
        r.instance, r.page, r.group, r.subgroup = spec.instance, spec.page, spec.tab, SHINE
        return r
    end
    local out = {
        base({ path = prefix .. "shineLook", type = "string", default = def.shineLook, values = SHINE_LOOK,
            label = L["Shine look"], startsLine = true,
            desc = L["A glossy overlay: Gloss cap, Gloss fade, Glass orb, Frosted glass, Fluid glass, Bevel or Rim light. None draws none."],
            validate = oneOf(SHINE_LOOK) }),
        base({ path = prefix .. "shineStrength", type = "number", default = def.shineStrength, min = 0, max = 100,
            step = 5, label = L["Shine strength (%)"], disabledIf = skinStrength,
            defaultText = def.shineStrength .. "%", needs = LOOKS_ON,
            desc = L["How strong the shine is."],
            validate = NUMBER,
            normalize = clamp(0, 100, true) }),
    }
    local pairs3 = { { "shineTint", L["Shine color"], "useClassColorShineTint" },
        { "shineBloomA", L["Bloom color A"], "useClassColorShineBloomA", onlyFluid },
        { "shineBloomB", L["Bloom color B"], "useClassColorShineBloomB", onlyFluid } }
    for _, p in ipairs(pairs3) do
        local rows = {}
        stampBlock(rows, O.ColorPair(blockSpec(prefix, spec.tab, SHINE, def,
            -- colorFromSkin = false (LibKa0s v1.108.0, OptionsCompose minor 20): Use the skin's shine
            -- already draws the skin's tint and blooms, and these swatches are read only while it is
            -- off, so a second companion per swatch would govern nothing (the skin-defaults audit's OK
            -- row "Shine Fluid-glass bloom colors", LibKa0s#97, 2026-11-20).
            { key = p[1], label = p[2], companionKey = p[3], colorFromSkin = false,
                needs = p[1] == "shineTint" and LOOKS_ON or nil, extra = p[1] == "shineTint" and {
                followRow(prefix, "shine", L["Use the skin's shine"], nil,
                    L["Draw the shine from the skin. Shine look, Shine strength (%), Shine color, Bloom color A and Bloom color B keep their values, and are not read while this is on."]) } or nil })),
            prefix, checks, spec.instance)
        for _, r in ipairs(rows) do
            if p[4] then
                r.shownWhen = p[4]
            elseif r.path ~= prefix .. "shineFromSkin" then
                r.disabledIf = off
            else
                r.needs = nil   -- the skin's own look may draw while the stored one is None
            end
            out[#out + 1] = r
        end
    end
    return out
end

local function buttonRows()
    local O = NS.addon.Settings.Helpers
    local checks = composedChecks(O)
    checks.glowColor = checks.background
    checks.useClassColorGlow = { validate = BOOL }
    local cdef = T.pad.button
    local SIZE, BACKGROUND, GLOW = L["Size"], L["Background"], L["Button glow"]
    local function glowOff() return NS.SchemaRuntime.Get(BUTTONP .. "glowEnabled") ~= true end
    local styles = choices(NS.addon.Settings.GLOW_STYLES)
    local function row(subgroup, r)
        r.instance, r.page, r.group, r.subgroup = "pad", "pads", BUTTON, subgroup
        return r
    end
    local out = {
        row(SIZE, { path = BUTTONP .. "width", type = "number", default = cdef.width, min = 1, max = 300, step = 1,
            label = L["Button width (px)"], startsLine = true, desc = L["How wide a labeled button is. An icon-only button stays square around its icon."],
            validate = NUMBER, normalize = clamp(1, 300, true) }),
        row(SIZE, { path = BUTTONP .. "height", type = "number", default = cdef.height, min = BUTTON_H.min,
            max = BUTTON_H.max, step = 1, label = L["Button height (px, 0 = automatic)"], zeroText = L["Automatic"],
            desc = L["How tall a labeled button is, in pixels. 0 grows it to hold its font and its icon. An icon-only button stays square around its icon."],
            validate = NUMBER, normalize = clamp(BUTTON_H.min, BUTTON_H.max, true) }),
    }
    stampBlock(out, O.FontGroup(fontSpec(BUTTONP, BUTTON, L["Font"], cdef)), BUTTONP, checks)
    stampBlock(out, O.ColorPair(blockSpec(BUTTONP, BUTTON, BACKGROUND, cdef, { key = "background",
        label = L["Background color"], extra = { followRow(BUTTONP, "background", L["Use the skin's color"], L["Background color"]),
            { path = BUTTONP .. "textureFromSkin", type = "bool", default = true, label = L["Use the skin's texture"],
                desc = L["Draw the button's body on the skin's bar texture. Off draws it flat."] } } })), BUTTONP, checks)
    stampBlock(out, O.BorderGroup(borderSpec(BUTTONP, BUTTON, L["Border"], cdef)), BUTTONP, checks)
    out[#out + 1] = row(GLOW, { path = BUTTONP .. "glowEnabled", type = "bool", default = cdef.glowEnabled,
        label = L["Show glow"], desc = L["Draw a glow around each button."], validate = BOOL, startsLine = true })
    out[#out + 1] = row(GLOW, { path = BUTTONP .. "glowType", type = "string", default = cdef.glowType, values = styles,
        label = L["Glow style"], desc = L["How the glow looks. Drawn at the default knobs on Pad > Icons."],
        validate = oneOf(styles), disabledIf = glowOff, needs = L["Show glow"] })
    stampBlock(out, O.ColorPair(blockSpec(BUTTONP, BUTTON, GLOW, cdef, { key = "glowColor",
        companionKey = "useClassColorGlow", label = L["Glow color"], follow = true, needs = L["Show glow"] })), BUTTONP, checks)
    for _, r in ipairs(shineRows(O, checks, { prefix = BUTTONP, instance = "pad", page = "pads", tab = BUTTON,
        defaults = cdef, lookToken = "qc.btnShine", tintToken = "qc.btnShineTint",
        strengthToken = "qc.btnShineStrength" })) do
        out[#out + 1] = r
    end
    return out
end

for _, row in ipairs(buttonRows()) do ROWS[#ROWS + 1] = row end

-- The Dial page's Wheel tab (settings rework 2026-12-09, P1: the Slices and Hub tabs merged, the
-- paths kept), the wheel's paint under six headings: Slices, each slice's fill and the hovered
-- slice's (headed Colors until then; one heading since item 020, QUI-L23; the Slice spacing moved to
-- Layout, QUI-L21), then Shine (shineRows, shine overlay 2026-10-21), then the hub (hubRows: Hub, Hub
-- border, Hub circle) and the pointer (`dial.slice.pointer*`), which were the Hub tab from dial polish
-- (2026-10-21) until the merge. Each color a composed swatch with its class-color companion, stamped
-- as dial member rows. The options library orders a page's tabs by each group's first row, so these
-- rows come after Layout and animation's first row and before Paging's.
local WHEEL_TAB, SLICEP = L["Wheel"], "dial.slice."

-- The Wheel tab's Hub, Hub border and Hub circle headings (dial polish, 2026-10-21; `dial.hub.*`,
-- defaults/PadStyle.lua's DialHub), each sub-part's size beside its color (item 020, QUI-L24: one
-- interleaved Hub heading until then): Hub holds the style, the backdrop's size (the hub's geometry)
-- and its color; Hub border its thickness and color; Hub circle the circle's size, the ring styles'
-- line width and the circle's color. Each color a composed swatch with its class-color companion
-- (opacity is the swatch's alpha, as every color row's).
local HUBP = "dial.hub."
local HUB_STYLE = choices({ { "solid", L["Solid circle"] }, { "ring", L["Hollow ring"] }, { "target", L["Target"] },
    { "rimmed", L["Rimmed disc"] } })
local function hubRows(O, checks)
    local hdef, HUB, RIM, CIRCLE = T.dial.hub, L["Hub"], L["Hub border"], L["Hub circle"]
    -- Line width is a column of the Hub circle group, which every style shows, so it grays rather than
    -- hides (options-ui-§22, as the glow offsets do): only Hollow ring and Target draw a ring.
    local function noRing()
        local style = NS.SchemaRuntime.Get(HUBP .. "style") or hdef.style
        return style ~= "ring" and style ~= "target"
    end
    local function size(subgroup, key, label, lo, hi, desc, extra)
        local r = { path = HUBP .. key, instance = "dial", type = "number", default = hdef[key], min = lo, max = hi,
            step = 1, page = "dials", group = WHEEL_TAB, subgroup = subgroup, label = label, desc = desc,
            validate = NUMBER, normalize = clamp(lo, hi, true) }
        for k, v in pairs(extra or {}) do r[k] = v end
        return r
    end
    local out = { { path = HUBP .. "style", instance = "dial", type = "string", default = hdef.style, values = HUB_STYLE,
        page = "dials", group = WHEEL_TAB, subgroup = HUB, label = L["Hub style"], startsLine = true,
        desc = L["What the middle of the dial draws: a filled circle, a hollow ring, a ring with a dot, or a filled circle on a rimmed disc."],
        validate = oneOf(HUB_STYLE) },
      size(HUB, "size", L["Hub size (px)"], 24, 80,
        L["How wide the middle of the dial is, in pixels. The slices and the pointer start at its edge."]) }
    local function pair(subgroup, key, label, companion, followDesc)
        stampBlock(out, O.ColorPair(blockSpec(HUBP, WHEEL_TAB, subgroup, hdef,
            { key = key, label = label, companionKey = companion, follow = true, followDesc = followDesc })), HUBP, checks, "dial")
    end
    pair(HUB, "background", L["Backdrop color"], "useClassColorBackground")
    out[#out + 1] = size(RIM, "borderSize", L["Hub border thickness (px)"], 0, 6,
        L["How thick the rim around the hub is, in pixels. 0 draws none; Rimmed disc always draws one."],
        -- The composed border rows' rule: a skin's None leaves the stored thickness drawing, so the row
        -- grays only while it follows a real style.
        { startsLine = true, disabledIf = function()
            local real = NS.Skin.Token("bar.borderStyle")
            return NS.SchemaRuntime.Get(HUBP .. "borderColorFromSkin") == true and real ~= nil and real ~= "None"
        end })
    pair(RIM, "borderColor", L["Hub border color"], "useClassColorBorder",
        L["Draw the hub border from the skin. The Hub border color row keeps its value, and is not read while this is on. Hub border thickness (px) is not read either while the skin has a border style of its own."])
    out[#out + 1] = size(CIRCLE, "circleSize", L["Circle size (px)"], 4, 60, L["How wide the circle on the hub is, in pixels."],
        { startsLine = true })
    out[#out + 1] = size(CIRCLE, "lineWidth", L["Line thickness (px)"], 1, 6, L["How thick the hollow ring is, in pixels."],
        { disabledIf = noRing, needs = L["Hub style set to Hollow ring or Target"] })
    pair(CIRCLE, "circleColor", L["Circle color"], "useClassColorCircle")
    return out
end

local function sliceRows()
    local O = NS.addon.Settings.Helpers
    local checks = composedChecks(O)
    checks.highlight, checks.pointerColor = checks.background, checks.background
    checks.useClassColorHighlight, checks.useClassColorPointer = { validate = BOOL }, { validate = BOOL }
    local sdef = T.dial.slice
    local POINTER = L["Pointer"]
    local function pointerOff() return NS.SchemaRuntime.Get(SLICEP .. "pointerShow") == false end
    local function row(subgroup, r)
        r.instance, r.page, r.group, r.subgroup = "dial", "dials", WHEEL_TAB, subgroup
        return r
    end
    local function pair(subgroup, key, label, companion, needs)
        local out = {}
        stampBlock(out, O.ColorPair(blockSpec(SLICEP, WHEEL_TAB, subgroup, sdef,
            { key = key, label = label, companionKey = companion, follow = true, needs = needs })), SLICEP, checks, "dial")
        return out
    end
    local SLICE_FILL = L["Slices"]
    local out = pair(SLICE_FILL, "background", L["Slice color"])
    for _, r in ipairs(pair(SLICE_FILL, "highlight", L["Highlight color"])) do out[#out + 1] = r end
    for _, r in ipairs(shineRows(O, checks, { prefix = SLICEP, instance = "dial", page = "dials", tab = WHEEL_TAB,
        defaults = sdef, lookToken = "qc.sliceShine", tintToken = "qc.sliceShineTint",
        strengthToken = "qc.sliceShineStrength" })) do
        out[#out + 1] = r
    end
    checks.circleColor, checks.useClassColorCircle = checks.background, { validate = BOOL }
    for _, r in ipairs(hubRows(O, checks)) do out[#out + 1] = r end
    out[#out + 1] = row(POINTER, { path = SLICEP .. "pointerShow", type = "bool", default = sdef.pointerShow,
        label = L["Show pointer"], startsLine = true,
        desc = L["Draw the pointer in the middle of the dial that turns toward the cursor."], validate = BOOL })
    out[#out + 1] = row(POINTER, { path = SLICEP .. "pointerSize", type = "number", default = sdef.pointerSize,
        min = 10, max = 48, step = 1, label = L["Pointer size (px)"], disabledIf = pointerOff,
        needs = L["Show pointer"],
        desc = L["How big the pointer is, in pixels."], validate = NUMBER, normalize = clamp(10, 48, true) })
    out[#out + 1] = row(POINTER, { path = SLICEP .. "pointerOffset", type = "number", default = sdef.pointerOffset,
        min = 0, max = 150, step = 1, label = L["Pointer offset (px, 0 = automatic)"], zeroText = L["Automatic"],
        disabledIf = pointerOff, needs = L["Show pointer"], startsLine = true,
        desc = L["How far the pointer sits from the middle of the dial, in pixels. 0 puts it just outside the middle button."],
        validate = NUMBER, normalize = clamp(0, 150, true) })
    for _, r in ipairs(pair(POINTER, "pointerColor", L["Pointer color"], "useClassColorPointer", L["Show pointer"])) do
        r.disabledIf = pointerOff
        out[#out + 1] = r
    end
    return out
end

for _, row in ipairs(sliceRows()) do ROWS[#ROWS + 1] = row end

-- The Dial page's Paging tab (2026-10-21): a paged ring's row under the dial. Page row (where it sits;
-- headed Position until item 020, QUI-L25), the arrows (size, spacing, chevron and plate colors) and
-- the page indicators under three headings (QUI-L26; one Page indicator heading until then): Page
-- indicator (sizes, spacing, the current and other pages' colors), Indicator border and Indicator
-- background (dial polish, 2026-10-21), each color a composed swatch with its class-color companion;
-- after the Wheel rows, so the tab follows Wheel.
local PAGING, PAGEP = L["Paging"], "dial.page."
local function pagingRows()
    local O = NS.addon.Settings.Helpers
    local checks = composedChecks(O)
    for _, k in ipairs({ "arrowColor", "plateColor", "currentColor", "dotColor", "dotBackColor", "dotBorderColor" }) do
        checks[k] = checks.background
    end
    for _, k in ipairs({ "useClassColorArrow", "useClassColorPlate", "useClassColorCurrent", "useClassColorDot",
        "useClassColorDotBack", "useClassColorDotBorder" }) do
        checks[k] = { validate = BOOL }
    end
    local pdef = T.dial.page
    local ARROWS, INDICATOR = L["Arrows"], L["Page indicator"]
    local BORDER, BACK = L["Indicator border"], L["Indicator background"]
    local function size(subgroup, key, label, lo, hi, desc, first)
        return { path = PAGEP .. key, instance = "dial", type = "number", default = pdef[key], min = lo, max = hi,
            step = 1, page = "dials", group = PAGING, subgroup = subgroup, label = label, startsLine = first,
            desc = desc, validate = NUMBER, normalize = clamp(lo, hi, true) }
    end
    local function pair(subgroup, key, label, companion, needs)
        local out = {}
        stampBlock(out, O.ColorPair(blockSpec(PAGEP, PAGING, subgroup, pdef,
            { key = key, label = label, companionKey = companion, follow = true, needs = needs })), PAGEP, checks, "dial")
        return out
    end
    local out = {
        size(L["Page row"], "offset", L["Distance below labels (px)"], 0, 80,
            L["How far under the dial's labels the arrows and page indicators sit, in pixels."], true),
        size(ARROWS, "arrowSize", L["Arrow size (px)"], 12, 48, L["How big each page arrow is, in pixels."], true),
        size(ARROWS, "arrowGap", L["Arrow spacing (px)"], 0, 60,
            L["How far the arrows stand from the page indicators, in pixels."]),
    }
    for _, r in ipairs(pair(ARROWS, "arrowColor", L["Arrow color"], "useClassColorArrow")) do out[#out + 1] = r end
    for _, r in ipairs(pair(ARROWS, "plateColor", L["Arrow background color"], "useClassColorPlate")) do out[#out + 1] = r end
    out[#out + 1] = size(INDICATOR, "dotSize", L["Dot size (px)"], 2, 20,
        L["How big each other page's dot is, and how tall the current page's pill, in pixels."], true)
    out[#out + 1] = size(INDICATOR, "pillWidth", L["Current page width (px)"], 2, 60,
        L["How wide the current page's pill is, in pixels. Set it to the dot size for a plain dot."])
    out[#out + 1] = size(INDICATOR, "dotGap", L["Dot spacing (px)"], 0, 30, L["The gap between page indicators, in pixels."], true)
    for _, r in ipairs(pair(INDICATOR, "currentColor", L["Current page color"], "useClassColorCurrent")) do out[#out + 1] = r end
    for _, r in ipairs(pair(INDICATOR, "dotColor", L["Other pages color"], "useClassColorDot")) do out[#out + 1] = r end
    local function backOff() return NS.SchemaRuntime.Get(PAGEP .. "dotBackShow") == false end
    local function borderOff() return NS.SchemaRuntime.Get(PAGEP .. "dotBorder") == 0 end
    local border = size(BORDER, "dotBorder", L["Dot border thickness (px, 0 = none)"], 0, 4,
        L["How wide the outline around each page indicator is, in pixels. 0 draws none."], true)
    border.zeroText = L["None"]
    out[#out + 1] = border
    for _, r in ipairs(pair(BORDER, "dotBorderColor", L["Dot border color"], "useClassColorDotBorder",
        L["Dot border thickness above 0"])) do
        r.disabledIf = borderOff
        out[#out + 1] = r
    end
    -- The padding beside the toggle it depends on, not after the color.
    out[#out + 1] = { path = PAGEP .. "dotBackShow", instance = "dial", type = "bool", default = pdef.dotBackShow,
        page = "dials", group = PAGING, subgroup = BACK, label = L["Show indicator background"], startsLine = true,
        desc = L["Draw a rounded background behind the page indicators, so they read on a busy scene."],
        validate = BOOL }
    local padding = size(BACK, "dotBackPadding", L["Background padding (px)"], 0, 20,
        L["How far the background reaches past the page indicators, in pixels."])
    padding.disabledIf, padding.needs = backOff, L["Show indicator background"]
    out[#out + 1] = padding
    for _, r in ipairs(pair(BACK, "dotBackColor", L["Indicator background color"], "useClassColorDotBack",
        L["Show indicator background"])) do
        r.disabledIf = backOff
        out[#out + 1] = r
    end
    return out
end

for _, row in ipairs(pagingRows()) do ROWS[#ROWS + 1] = row end

-- The Dial page's Text tab (dial rework, 2026-10-21; Slice labels and Group labels were two tabs
-- from dial polish until item 020, QUI-L19, merged them back, the paths kept; named Labels until
-- settings rework 2026-12-09, P4), under three headings:
-- Slice labels (`dial.label.*`: Show slice labels, Label offset, then the composed Font block, as the
-- Buttons tab's, stamped as dial member rows), Group labels (titleRows) and Tooltip (tooltipRows,
-- where the dial's tooltips go), in that order; before the dial's Icons rows, so the tab sits between
-- Paging and Icons.
local LABELS, LABELP = L["Text"], "dial.label."
local SLICE_LABELS = L["Slice labels"]
-- The tooltip's side (AD-92-QC, standalone-windows *Tooltip placement*: a wedge is a body element, so its
-- tooltip opens beside the whole dial, right when it fits, else left). Above and Below are retired
-- (migration step 21); Left asks for the left first.
local TIP_SIDE = choices({ { "right", L["Beside the dial"] }, { "left", L["Beside, prefer left"] } })
local function labelRows()
    local O = NS.addon.Settings.Helpers
    local ldef = T.dial.label
    local function hidden() return NS.SchemaRuntime.Get(LABELP .. "show") == false end
    local out = { { path = LABELP .. "show", instance = "dial", type = "bool", default = ldef.show,
        page = "dials", group = LABELS, subgroup = SLICE_LABELS, label = L["Show slice labels"], startsLine = true,
        desc = L["Write each slice's name outside the dial. Off shows the icons alone; the tooltip still names them."],
        validate = BOOL },
      { path = LABELP .. "offset", instance = "dial", type = "number", default = ldef.offset,
        min = 0, max = 300, step = 1, page = "dials", group = LABELS, subgroup = SLICE_LABELS,
        label = L["Label offset (px, 0 = automatic)"],
        zeroText = L["Automatic"], disabledIf = hidden, needs = L["Show slice labels"],
        desc = L["How far each label sits from the middle of the dial, in pixels. 0 puts it just outside the dial."],
        validate = NUMBER, normalize = clamp(0, 300, true) } }
    local font = {}
    stampBlock(font, O.FontGroup(fontSpec(LABELP, LABELS, SLICE_LABELS, ldef, L["Show slice labels"])), LABELP, composedChecks(O), "dial")
    for _, row in ipairs(font) do
        row.disabledIf = hidden
        out[#out + 1] = row
    end
    return out
end

-- Where the dial's tooltips go (`dial.label.tooltip*`, the paths kept): the Text tab's last heading,
-- after Group labels (item 020, QUI-L19).
local function tooltipRows()
    local ldef, TIP = T.dial.label, L["Tooltip"]
    return { { path = LABELP .. "tooltipSide", instance = "dial", type = "string", default = ldef.tooltipSide,
        values = TIP_SIDE, page = "dials", group = LABELS, subgroup = TIP, label = L["Tooltip side"], startsLine = true,
        desc = L["A slice's tooltip opens beside the dial, its top level with the slice: on the right when there is room, else on the left. Prefer left tries the left first."],
        validate = oneOf(TIP_SIDE) },
      { path = LABELP .. "tooltipOffset", instance = "dial", type = "number", default = ldef.tooltipOffset,
        min = 0, max = 80, step = 1, page = "dials", group = LABELS, subgroup = TIP, label = L["Tooltip offset (px)"],
        desc = L["Extra room between the tooltip and the dial's labels, in pixels, beyond the standard 2."],
        validate = NUMBER, normalize = clamp(0, 80, true) } }
end

for _, row in ipairs(labelRows()) do ROWS[#ROWS + 1] = row end

-- The Text tab's Group labels heading (dial polish, 2026-10-21; its own tab until item 020): the
-- ring's title above the dial. Show group labels, then the composed Font block under `dial.title.*`,
-- grayed out while off, as the slice labels' block; after the Slice labels rows.
local TITLES, TITLEP = L["Group labels"], "dial.title."
local function titleRows()
    local O = NS.addon.Settings.Helpers
    local tdef = T.dial.title
    local function hidden() return NS.SchemaRuntime.Get(TITLEP .. "show") == false end
    local out = { { path = TITLEP .. "show", instance = "dial", type = "bool", default = tdef.show,
        page = "dials", group = LABELS, subgroup = TITLES, label = L["Show group labels"], startsLine = true,
        desc = L["Write the ring's name above the dial."], validate = BOOL } }
    local font = {}
    stampBlock(font, O.FontGroup(fontSpec(TITLEP, LABELS, TITLES, tdef, L["Show group labels"])), TITLEP, composedChecks(O), "dial")
    for _, row in ipairs(font) do
        row.disabledIf = hidden
        out[#out + 1] = row
    end
    return out
end

for _, row in ipairs(titleRows()) do ROWS[#ROWS + 1] = row end
for _, row in ipairs(tooltipRows()) do ROWS[#ROWS + 1] = row end

-- The Icons tab's rows (B9, settings/SchemaIcons.lua), with these checks: a pad's after its window and
-- Button rows, a dial's after its Text rows, so each editor's Icons tab sits there. A dial's Icons
-- tab holds Icon offset (dial polish, 2026-10-21: it was a Wheel row; its path is kept) beside Icon
-- size, under Size, offset and crop (item 020, QUI-L27: the tab's first row, under Size and crop,
-- until then). Settings.IconRows splices it there, not with the Layout rows, because the options
-- library orders a page's tabs by each group's first row.
local ICON_OFFSET = { path = "dial.iconOffset", instance = "dial", type = "number", default = T.dial.iconOffset,
    min = 0, max = 250, step = 1, zeroText = L["Automatic"],
    page = "dials", group = L["Icons"], label = L["Icon offset (px, 0 = automatic)"],
    desc = L["How far each icon sits from the middle of the dial, in pixels. 0 keeps each icon in the same place in its slice at any ring radius: on the ring radius at 100, a little inside it on a bigger wheel. The disc keeps its size."],
    validate = NUMBER, normalize = clamp(0, 250, true) }
do
    local C = { check = check, choices = choices, oneOf = oneOf, clamp = clamp, NUMBER = NUMBER, BOOL = BOOL,
        color = check(isColor), name = check(isName), fourChannels = fourChannels }
    local IconRows = NS.addon.Settings.IconRows
    for _, row in ipairs(IconRows("pad", C)) do ROWS[#ROWS + 1] = row end
    for _, row in ipairs(IconRows("dial", C, ICON_OFFSET)) do ROWS[#ROWS + 1] = row end
end

-- The Open and Close headings (#13): a dial's open and close, each with its own style and duration,
-- and every style offered for both. The owner's rulings: animations are the dial's alone, no master
-- switch, None switches one off, and its Duration hides while it is None (a shownWhen naming the other
-- styles). A Direction shows only on Slide. On the Layout and animation tab after Position (settings
-- rework 2026-12-09, P2: their own Animation tab until then), so the tab's order is the group's first
-- row's, dial.slices, and settings/Dials.lua renderLayout splices X and Y in before these. Plain rows:
-- the degraded load adds them too.
local ANIM_STYLES = { { value = "none", text = L["None"] }, { value = "fade", text = L["Fade"] },
    { value = "fan", text = L["Fan"] },
    { value = "scale", text = L["Scale"] }, { value = "scaleAndFade", text = L["Scale and fade"] },
    { value = "rotateScale", text = L["Rotate and scale"] }, { value = "spiralOut", text = L["Inward spiral"] },
    { value = "spiralIn", text = L["Outward spiral"] }, { value = "orbit", text = L["Orbit"] },
    { value = "burst", text = L["Burst"] }, { value = "stagger", text = L["Stagger pop"] },
    { value = "pop", text = L["Pop"] }, { value = "slide", text = L["Slide"] }, { value = "drop", text = L["Drop"] },
    { value = "squash", text = L["Squash"] }, { value = "flip", text = L["Flip"] },
    { value = "shatter", text = L["Shatter"] }, { value = "flash", text = L["Flash"] } }
local ANIM_MOVING = {}
for i = 2, #ANIM_STYLES do ANIM_MOVING[#ANIM_MOVING + 1] = ANIM_STYLES[i].value end
local ANIM_DIRECTIONS = { { value = "up", text = L["Up"] }, { value = "down", text = L["Down"] },
    { value = "left", text = L["Left"] }, { value = "right", text = L["Right"] } }
local function animRows(subgroup, key, styleDesc, durationDesc, directionDesc)
    local P, def = "dial.anim.", T.dial.anim
    local function base(r)
        r.instance, r.page, r.group, r.subgroup = "dial", "dials", DIAL_LAYOUT, subgroup
        return r
    end
    ROWS[#ROWS + 1] = base({ path = P .. key .. "Style", type = "string", default = def[key .. "Style"],
        values = ANIM_STYLES, label = L["Style"], startsLine = true, desc = styleDesc, validate = oneOf(ANIM_STYLES) })
    ROWS[#ROWS + 1] = base({ path = P .. key .. "Duration", type = "number", default = def[key .. "Duration"],
        min = 0.1, max = 2, step = 0.1, label = L["Duration (seconds)"], desc = durationDesc, validate = NUMBER,
        normalize = clamp(0.1, 2), shownWhen = { path = P .. key .. "Style", equals = ANIM_MOVING } })
    ROWS[#ROWS + 1] = base({ path = P .. key .. "Direction", type = "string", default = def[key .. "Direction"],
        values = ANIM_DIRECTIONS, label = L["Direction"], desc = directionDesc, validate = oneOf(ANIM_DIRECTIONS),
        shownWhen = { path = P .. key .. "Style", equals = { "slide" } } })
end
animRows(L["Open"], "open", L["How this appears when it opens. None shows it at once."],
    L["How long the open takes. A send never waits for it."],
    L["Which way the dial moves as it slides into place."])
animRows(L["Close"], "close", L["How this leaves when it closes. None hides it at once."],
    L["How long the close takes. A send never waits for it."],
    L["Which way the dial moves as it slides away."])

-- Every member row's reaction: Library.Touch announces the write (LIBRARY_CHANGED, the pads' rebuild),
-- naming the row's path as the field. A color stays only on a glyph: an icon write that leaves a
-- colored member without one clears its color through the seam in the same act (Library.Batch, one
-- LIBRARY_CHANGED).
-- A group that takes a parent leaves every surface in the same act (Library.SettleParent).
local ICON_ROWS = { ["callout.icon"] = true, ["group.icon"] = true }
-- A text row's unsaved text belongs to the member its page shows (options-ui-§36): the library cannot
-- tell that from the path, since the member is the seam's root. A callout has no page of its own.
for _, row in ipairs(ROWS) do
    local kind, path = row.instance, row.path
    if row.dialogControl == "EditBox" and kind ~= "callout" then
        row.draftKey = function() return Lib.Member(kind, NS.addon.Settings.EditingId(kind)) end
    end
    row.onChange = function(_, id) Lib.Touch(kind, id, path) end
    if path == "pad.collapsed" then
        row.onChange = function(_, id) return NS.Pad.Refold(id) end
    end
    if path == "group.parent" then
        row.onChange = function(_, id)
            Lib.Batch(function()
                Lib.SettleParent(id)
                Lib.Touch(kind, id, path)
            end)
        end
    end
    if ICON_ROWS[path] then
        row.onChange = function(value, id)
            local m = Lib.Member(kind, id)
            if not (m and m.iconColor and not Lib.IsGlyph(value)) then return Lib.Touch(kind, id, path) end
            Lib.Batch(function()
                NS.SchemaRuntime.Set(kind .. ".iconColor", false, id)
                Lib.Touch(kind, id, path)
            end)
        end
    end
end

-- Each hand-written row says its default and what it waits for (options-ui-§32); a composed one already does.
NS.SchemaRuntime.AddRows(NS.addon.Settings.StampWords(ROWS))
