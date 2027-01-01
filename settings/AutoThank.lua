local _, NS = ...
-- settings/AutoThank.lua — auto-thank's settings (#19, spec §9 Settings page, §10): the thank.* rows.
--
-- One row per setting under the profile's `thank` block, each default read from NS.C.PROFILE.thank
-- (savedvariables-§2), never a literal here. The rows draw on the Auto-thank page (pageKey
-- "autothank"): General (on or off, then Thank button: what it sends and the text, then Toast: how long,
-- how big, its sound and a button that puts it back; settings review 2026-12-30, D-1) and Filter, every input of
-- "why did this buff toast, or not?" (settings rework 2026-12-09, P5: Where and Filter were two tabs
-- and Mute sat on General until then): Where (one check box per content kind), then Casters and buffs
-- (who is muted, raid buffs only, the shortest buff and how often; D-2). The toast's dragged
-- spot is a row so a named `/qc reset thank.position` reaches it; it is drawn by nothing and a
-- page's Defaults keeps it (settings/Schema.lua resetExempt).
--
-- Every row's onChange re-runs NS.AutoThank.Rewire: there is no setting-change message on the bus,
-- so this is the one wire from a write to the unit-filter frame (modules/AutoThank.lua). It is
-- resolved when a write runs, never captured at load.

local L = NS.L
local D = NS.C.PROFILE.thank

local PAGE    = "autothank"
local GENERAL = L["General"]
local FILTER  = L["Filter"]
local WHERE   = L["Where"]
local CASTERS = L["Casters and buffs"]
local BUTTON  = L["Thank button"]
local TOAST   = L["Toast"]

local Settings = NS.addon.Settings
local NUMBER, clamp = Settings.NumberCheck, Settings.Clamp

local function rewire()
    if NS.AutoThank and NS.AutoThank.Rewire then NS.AutoThank.Rewire() end
end
-- A toast on screen takes a new scale at once (modules/AutoThank_Toast.lua).
local function rescale()
    rewire()
    if NS.AutoThankToast then NS.AutoThankToast.Refresh() end
end
-- Nothing below the switch is read while auto-thank is off.
local ENABLE = L["Enable auto-thank"]
local function off() return NS.SchemaRuntime.Get("thank.enabled") == false end
-- The emote alone reads no text.
local function noWhisper() return off() or NS.SchemaRuntime.Get("thank.send") == "emote" end

local function oneOf(list)
    local set = {}
    for _, e in ipairs(list) do set[e.value] = true end
    return function(v) return set[v] == true end
end

local SEND = { { value = "emote", text = L["Emote"] }, { value = "line", text = L["Whisper"] },
    { value = "both", text = L["Both"] } }
local MUTE = { { value = "none", text = L["No one"] }, { value = "strangers", text = L["Strangers"] },
    { value = "known", text = L["Friends and guild"] } }

local function isString(v) return type(v) == "string" end
local function isPoint(v) return NS.Library.ValidPoint(v) end

local ROWS = {
    { path = "thank.enabled", type = "bool", default = D.enabled, label = ENABLE,
      desc = L["When another player buffs you, show a toast with a Thank button."] },
    { path = "thank.send", type = "string", default = D.send, values = SEND, validate = oneOf(SEND),
      subgroup = BUTTON, label = L["Thank button sends"], needs = ENABLE, disabledIf = off,
      desc = L["What the Thank button does: the game's /thank emote at the caster, a whisper of your text, or both."] },
    { path = "thank.text", type = "string", default = D.text, dialogControl = "EditBox",
      maxLetters = NS.Bake.MAX_BYTES, validate = isString, subgroup = BUTTON, label = L["Whisper text"],
      needs = L["Enable auto-thank, and Thank button sends set to Whisper or Both"], disabledIf = noWhisper,
      desc = L["The whisper the Thank button sends. {name} is the caster, {buff} the buff."] },
    { path = "thank.duration", type = "number", default = D.duration, min = 3, max = 60, step = 1,
      subgroup = TOAST, label = L["Toast duration (seconds)"], validate = NUMBER, normalize = clamp(3, 60, true),
      needs = ENABLE, disabledIf = off,
      desc = L["How long the thank toast lasts. The last 2 seconds fade."] },
    { path = "thank.scale", type = "number", default = D.scale, min = 0.5, max = 2, step = 0.05,
      subgroup = TOAST, label = L["Toast scale"], validate = NUMBER, normalize = clamp(0.5, 2),
      needs = ENABLE, disabledIf = off, onChange = rescale,
      desc = L["Scales the thank toast."] },
    { path = "thank.sound", type = "bool", default = D.sound, subgroup = TOAST, label = L["Play a sound"],
      needs = ENABLE, disabledIf = off,
      desc = L["Play a sound when the thank toast shows."] },
    { path = "thank.position", type = "point", default = D.position, skipRender = true, validate = isPoint,
      subgroup = TOAST, label = L["Toast position"],
      desc = L["Where the thank toast sits. Drag the toast to move it."] },
}

-- Filter > Where: one check box per content kind, in NS.Resolver.TOKENS.content's order, labeled as
-- the pad's situation chip. Every kind has a row on every client, so the stored set and `/qc set` are one shape;
-- the page draws only the kinds Settings.GroupsWhen.ContentValues offers on this client (the When
-- editor's own list), read when the page draws (`skipRender` below), never at load.
local HERE = {
    openWorld = L["Show thank toasts in the open world."], dungeon = L["Show thank toasts in a dungeon."],
    mythicPlus = L["Show thank toasts in a Mythic+ dungeon."], raid = L["Show thank toasts in a raid."],
    delve = L["Show thank toasts in a delve."], scenario = L["Show thank toasts in a scenario."],
    battleground = L["Show thank toasts in a battleground."], arena = L["Show thank toasts in an arena."],
    housing = L["Show thank toasts in player housing."],
}
for _, kind in ipairs(NS.Resolver.TOKENS.content) do
    ROWS[#ROWS + 1] = { path = "thank.content." .. kind, type = "bool", default = D.content[kind],
        group = FILTER, subgroup = WHERE, label = NS.PadRender.CONTENT[kind] or kind,
        desc = HERE[kind], needs = ENABLE, disabledIf = off, qcKind = kind }
end

-- Filter > Casters and buffs: who cast the buff, then which buffs. After the content kinds, so the
-- heading follows Where's run.
ROWS[#ROWS + 1] = { path = "thank.mute", type = "string", default = D.mute, values = MUTE, validate = oneOf(MUTE),
    group = FILTER, subgroup = CASTERS, label = L["Mute"], needs = ENABLE, disabledIf = off,
    desc = L["Whose buffs show no toast: no one's, strangers', or your friends' and guildmates'."] }
ROWS[#ROWS + 1] = { path = "thank.raidBuffsOnly", type = "bool", default = D.raidBuffsOnly, group = FILTER,
    subgroup = CASTERS, label = L["Raid buffs only"], needs = ENABLE, disabledIf = off,
    desc = L["Auto-thank guesses at a buff: one that another player cast on you, no shorter than Minimum buff duration (seconds). With this on, only the raid buffs a stranger can give you show a toast."] }
ROWS[#ROWS + 1] = { path = "thank.minDuration", type = "number", default = D.minDuration, min = 10, max = 1800, step = 10,
    group = FILTER, subgroup = CASTERS, label = L["Minimum buff duration (seconds)"],
    validate = NUMBER, normalize = clamp(10, 1800, true), needs = ENABLE, disabledIf = off,
    desc = L["Buffs shorter than this never show a toast. A low value lets healing spells through."] }
ROWS[#ROWS + 1] = { path = "thank.interval", type = "number", default = D.interval, min = 0, max = 3600, step = 30,
    group = FILTER, subgroup = CASTERS, label = L["Thanks interval (seconds)"],
    validate = NUMBER, normalize = clamp(0, 3600, true), needs = ENABLE, disabledIf = off,
    desc = L["How often the same player and buff can show a toast."] }

-- What a row's `skipRender` answers when the page draws: a content kind this client does not offer, and
-- the raid-buffs-only toggle on a client whose NS.GameIds.THANK_RAID_BUFFS is empty (FRB: it would
-- toast nothing there; WoW Forever's ids are derived, so today both clients draw it).
local function offered(kind)
    for _, v in ipairs(NS.addon.Settings.GroupsWhen.ContentValues()) do
        if v.value == kind then return true end
    end
    return false
end
local function hiddenNow(row)
    if row.qcKind then return not offered(row.qcKind) end
    if row.path == "thank.raidBuffsOnly" then return next(NS.GameIds.THANK_RAID_BUFFS or {}) == nil end
    return nil
end

-- On a load where the Options composers are hollow (LibKa0s absent) no page draws these rows, so,
-- as settings/SchemaRows.lua, none is added; modules/AutoThank.lua reads the profile's `thank` itself.
if not NS.addon.Settings.Helpers.MASTER_GROUP then return end

for _, row in ipairs(ROWS) do
    row.page = PAGE
    row.group = row.group or GENERAL
    row.onChange = row.onChange or rewire
    if row.qcKind or row.path == "thank.raidBuffsOnly" then
        setmetatable(row, { __index = function(r, key)
            if key == "skipRender" then return hiddenNow(r) end
            return nil
        end })
    end
end
Settings.StampWords(ROWS)
NS.SchemaRuntime.AddRows(ROWS)

-- ── the page (D21: its own sidebar page, after Comms Dial and before Profiles) ──────────────────
-- Through the editor pages' registration (settings/Editors.lua Ed.RegisterPage, the canvas and the
-- Defaults button of Panel.lua's buildGeneralPage), whose RegisterOptionsPage the degraded load
-- stubs (settings/OptionsSetup.lua). The tabs are the rows' groups; a tab whose every row is hidden
-- would draw no tab (untabbedSkipRender), which no tab is now that Mute always draws on Filter.
-- Defaults resets every row the page draws but the toast's position (settings/Schema.lua
-- resetExempt).
local Ed = Settings.Editors
local function H() return Settings.Helpers end

-- General > Toast's last line: the toast's place is no widget, so the one way back is a button.
local function resetButton(ctx)
    H().InlineButtonPair(ctx, { text = L["Reset toast position"],
        tooltip = L["Move the thank toast back to where it started."],
        onClick = function() NS.AutoThankToast.ResetPosition() end }, nil)
end

local function render(ctx)
    -- LibKa0s#160 (owner ruling R17): every tab is schema rows with their own refreshers, so a tab left
    -- is kept and re-shown on the click back or a profile change (Editors.lua, KEPT TABS).
    H().RenderTabbedSchema(ctx, PAGE, nil, nil, { rerender = Ed.redraw[PAGE], untabbedSkipRender = true, keep = true,
        afterSubgroup = { [TOAST] = resetButton } })
end

Ed.RegisterPage(PAGE, L["Auto-thank"], "AutoThankPanel", render, {
    tooltip = L["Put auto-thank's settings back to their defaults. The toast's position is kept."],
    onClick = function(ctx) H().RestoreDefaults(PAGE, ctx) end,
}, { keep = true })
