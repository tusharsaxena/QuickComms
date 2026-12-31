local _, NS = ...
-- modules/Preview.lua — test mode (spec §10.4, preview-mode, options-ui-§15) and the one sender of
-- TEST_MODE_CHANGED (spec §17). It holds both flavors of test mode: placeholders, and "Preview as…"
-- (spec §13.3), which builds the pads from a synthetic snapshot, or from the live one for Current (a
-- live preview of where you are). They are one switch at a time. A third, the edit preview (one
-- group, while the Groups page edits it), sits over either. Preview as ends on "off", a switch to
-- test mode, combat or the stand-down; closing the settings window ends only the edit preview.
-- Session-only (NS.State.testMode, never saved): refused while stood down or in combat
-- with one line, ended when combat starts (while secure writes are still allowed, so the pads swap
-- back to live buttons at once), and ended by the stand-down. The checkbox, the `test` verb and the
-- launcher entry all call SetTestMode. Copied from DropWatcher core/DropWatcher.lua `NS.SetTestMode`,
-- `testModeRefusal` and `DW.OnCombatStart`; the combat edge arrives as RESTRICTION_CHANGED here,
-- because modules/Restrictions.lua owns PLAYER_REGEN_DISABLED.

NS.Preview = NS.Preview or {}
local P = NS.Preview
local State = NS.State
local L = NS.L

local function fighting()
    return NS.Restrictions.InCombat() or NS.Compat.InCombat()
end

-- The Test mode checkbox follows every start and stop (options-ui-§15).
local function refreshPanel()
    local S = NS.addon.Settings
    local H = S and S.Helpers
    if H and H.RefreshAll then H.RefreshAll() end
end

-- Every flavor announces through TEST_MODE_CHANGED: `on` is true while any is on.
local function announce()
    -- TS-2: the preview sweeps' stamps last one flavor's run; every start and end forgets them.
    NS.Cooldown.ClearPreview()
    NS.addon:SendMessage(NS.MSG.TEST_MODE_CHANGED,
        State.testMode == true or State.previewAs ~= nil or State.editPreview ~= nil)
    -- The selector window shows while Preview as or the edit preview is on (late-bound: it loads after
    -- this file).
    if NS.PreviewWindow then NS.PreviewWindow.Sync() end
    refreshPanel()
end

function P.IsTestMode()
    return State.testMode == true
end

--- Turn test mode on or off. A start is refused, with one line, while stood down (by hold:
--- NS.StoodDownRefusal) or in combat.
--- @return boolean changed
function P.SetTestMode(on)
    on = on and true or false
    if on == P.IsTestMode() then return false end
    if on then
        local refusal = NS.StoodDownRefusal()
        if refusal then
            NS.Print(refusal)
            return false
        end
        if fighting() then
            NS.Print(L["Test mode is not available in combat."])
            NS.Debug("Pad", "test mode refused: in combat")
            return false
        end
    end
    State.testMode = on
    if on then State.previewAs = nil end
    NS.Debug("Pad", "test mode %s", on and "on" or "off")
    NS.TimeOpen(on and "Test mode on" or "Test mode off", "transition", announce)
    return true
end

function P.ToggleTestMode()
    return P.SetTestMode(not P.IsTestMode())
end

-- ── Preview as… (spec §13.3) ────────────────────────────────────────────────────────────────
--
-- Test mode's second flavor: the pads are built from a synthetic snapshot instead of placeholders,
-- so they show the groups that situation resolves to (modules/Surfaces.lua marks the plan, and every
-- previewed button is disarmed). Only where you are changes: the class, specialization, role and
-- character are the live ones. Current is a preset too: a live preview of where you are, whose
-- snapshot is the live one, so it follows a zone change (SITUATION_CHANGED -> Surfaces.Request). It
-- ends on P.OFF ("off"), test mode, combat or the stand-down, never when the settings window closes.
-- Session-only (NS.State.previewAs).

P.CURRENT = "current"
P.OFF = "off"
local DOT = " \194\183 "

local RAID = { { "lfr", 17, L["LFR"] }, { "normal", 14, L["Normal"] }, { "heroic", 15, L["Heroic"] },
    { "mythic", 16, L["Mythic"] } }

-- The menu previews every current-season dungeon as M+ and every current-season raid at Mythic
-- (owner, 2026-10-25; until then one dungeon and one raid at each difficulty), each list A-Z by the
-- client's name (defaults/GameIds.lua DUNGEONS, RAIDS). The edit preview alone bakes a raid at the
-- group's own difficulty (P.EditSnapshot), so a Heroic-only group still shows.
local RAID_DIFFICULTY = RAID[4]

local function instanceLabel(id)
    return NS.Compat.InstanceName(id) or L["Instance %d"]:format(id)
end

-- { id, name, label } per id, A-Z by label (case-insensitive), then by id.
local function season(list)
    local out = {}
    for _, id in ipairs(list) do
        out[#out + 1] = { id = id, name = NS.Compat.InstanceName(id), label = instanceLabel(id) }
    end
    table.sort(out, function(a, b)
        local x, y = a.label:lower(), b.label:lower()
        if x ~= y then return x < y end
        return a.id < b.id
    end)
    return out
end

local function base(fields)
    local live = NS.Situation.Current()
    local s = { classFile = live.classFile, specID = live.specID, role = live.role, character = live.character,
        general = live.general, leader = true, assist = false, inCombat = false, lockdown = {} }
    for k, v in pairs(fields) do s[k] = v end
    return s
end

local function raidSnapshot(id, r)
    return base({ content = "raid", instanceID = id, difficultyID = r[2], difficulty = r[1],
        group = "raid", instanceGroup = r[1] == "lfr" })
end

-- A dungeon entry carries its display name (`previewDungeon`): a preview has no challengeMapID, so
-- {dungeon} bakes from it (Surfaces.BakeContext). Shown, never matched.
local function mplus(instanceID, name)
    return base({ content = "mythicPlus", instanceID = instanceID, difficultyID = 8, difficulty = "keystone",
        keyLevel = 10, group = "party", instanceGroup = false, lockdown = { challengeMode = true },
        previewDungeon = name })
end

-- A content kind this client does not offer (NS.GameIds.HIDDEN_CONTENT, QFE-F3): WoW Forever has no
-- Mythic+ and no arena, so its menu previews each dungeon as a plain dungeon, each raid at no named
-- difficulty, and no arena.
local function hidden(kind)
    local h = NS.GameIds.HIDDEN_CONTENT
    return h ~= nil and h[kind] == true
end

-- The menu key's prefix for a dungeon: "mplus:" where Mythic+ is offered, else "dungeon:".
local function dungeonPrefix()
    return hidden("mythicPlus") and "dungeon:" or "mplus:"
end

-- A dungeon entry where Mythic+ is not offered: the dungeon at Normal, in a party.
local function dungeon(instanceID)
    return base({ content = "dungeon", instanceID = instanceID, difficultyID = 1, difficulty = "normal",
        group = "party", instanceGroup = false })
end

-- One entry per battleground set this client ships (BuiltIns.Seeded): its key ("bi.bg.ab" ->
-- "bg:ab"), its name, its lowest instanceID.
local function battlegrounds()
    local out = {}
    for _, gid in ipairs(NS.BuiltIns.Seeded()) do
        local def = NS.BuiltIns.groups[gid]
        local ids = def.when and def.when.battleground
        local short = gid:match("^bi%.bg%.(.+)$")
        if short and type(ids) == "table" then
            local first
            for id in pairs(ids) do
                if not first or id < first then first = id end
            end
            out[#out + 1] = { key = "bg:" .. short, label = def.name, instanceID = first }
        end
    end
    return out
end

--- The "Preview as…" menu, in order (spec §13.3): { key, label, snapshot }; Current has none (it
--- previews the live snapshot, P.PreviewSnapshot).
function P.Presets()
    local out = { { key = P.CURRENT, label = L["Current"] } }
    local spec = NS.Compat.SpecName()
    -- Each current-season dungeon as M+, labeled as spec §13.3 lists it; where Mythic+ is not offered
    -- (WoW Forever), each dungeon as a dungeon.
    local plain = hidden("mythicPlus")
    for _, d in ipairs(season(NS.GameIds.DUNGEONS)) do
        local label = (plain and L["Dungeon"] or L["M+"]) .. DOT .. d.label .. (spec and DOT .. spec or "")
        out[#out + 1] = { key = dungeonPrefix() .. d.id, label = label, instanceID = d.id,
            snapshot = plain and dungeon(d.id) or mplus(d.id, d.name) }
    end
    -- Each current-season raid at Mythic; on WoW Forever, whose raid difficulties are unknown until
    -- probed (the When editor has no Difficulty row there), at Normal and with no difficulty named.
    local r = plain and RAID[2] or RAID_DIFFICULTY
    for _, d in ipairs(season(NS.GameIds.RAIDS)) do
        local label = plain and (L["Raid"] .. DOT .. d.label) or (L["Raid"] .. DOT .. r[3] .. DOT .. d.label)
        out[#out + 1] = { key = "raid:" .. d.id, label = label, snapshot = raidSnapshot(d.id, r), instanceID = d.id }
    end
    if not hidden("arena") then
        out[#out + 1] = { key = "arena", label = L["Arena"], snapshot = base({ content = "arena", group = "party",
            instanceGroup = false, lockdown = { pvpMatch = true } }) }
    end
    for _, bg in ipairs(battlegrounds()) do
        out[#out + 1] = { key = bg.key, label = L["BG - %s"]:format(bg.label), snapshot = base({ content = "battleground",
            instanceID = bg.instanceID, group = "raid", instanceGroup = true, lockdown = { pvpMatch = true } }) }
    end
    out[#out + 1] = { key = "world", label = L["Solo"], snapshot = base({ content = "openWorld",
        group = "solo", leader = false }) }
    return out
end

function P.FindPreset(key)
    for _, e in ipairs(P.Presets()) do
        if e.key == key then return e end
    end
    return nil
end

function P.Label(key)
    if key == nil or key == P.OFF then return L["Off"] end
    if key == P.EDIT then
        local g = State.editPreview and NS.Library.Group(State.editPreview)
        return g and g.name or tostring(State.editPreview)
    end
    local e = P.FindPreset(key)
    return e and e.label or tostring(key)
end

--- The settings row's `values` list: Off, then every preset (Current included).
function P.Choices()
    local out = { { value = P.OFF, text = L["Off"] } }
    for _, e in ipairs(P.Presets()) do out[#out + 1] = { value = e.key, text = e.label } end
    return out
end

function P.PreviewAs()
    return State.previewAs
end

--- The previewed snapshot, or nil when "Preview as…" is off. Current answers the live snapshot.
function P.PreviewSnapshot()
    local key = State.previewAs
    if not key then return nil end
    if key == P.CURRENT then return NS.Situation.Current() end
    local e = P.FindPreset(key)
    return e and e.snapshot or nil
end

--- Preview the pads as `key`, or turn the preview off (nil, "" or "off"). A start is refused, with
--- one line, while stood down (by hold: NS.StoodDownRefusal) or in combat; an unknown key, silently.
--- @return boolean changed
function P.SetPreviewAs(key)
    local want
    if key ~= nil and key ~= "" and key ~= P.OFF then
        if not P.FindPreset(key) then return false end
        want = key
    end
    if want == State.previewAs then return false end
    if want then
        local refusal = NS.StoodDownRefusal()
        if refusal then
            NS.Print(refusal)
            return false
        end
        if fighting() then
            NS.Print(L["Preview is not available in combat."])
            NS.Debug("Pad", "preview %s refused: in combat", want)
            return false
        end
        State.testMode = nil
    end
    State.previewAs = want
    NS.Debug("Pad", "preview %s", want or "off")
    announce()
    return true
end

-- ── Editing a group (2026-10-19 groups polish, C4) ──────────────────────────────────────────
--
-- While the Groups page edits a group with Preview while editing on (settings/Groups.lua
-- SyncEditPreview), every pad and dial shows only that group and the groups inside it, whatever its
-- When says, drawn and disarmed as a Preview as plan is (modules/Surfaces.lua, plan.editGroup).
-- It wins over Preview as and test mode while it is on, and leaves both as they were: they come
-- back when it ends. Session-only (NS.State.editPreview). A start in combat or stood down is
-- refused without a line, because the page asks again on every draw; combat, the stand-down,
-- the page hiding and the settings window closing end it.
--
-- The selector window (modules/PreviewWindow.lua) shows over it too (QF-02, owner 2026-10-23), and
-- a user-started edge prints "Previewing: <group> (editing)": the page shown, the setting ticked
-- on. A group switch (no edge), a re-render and the restart after combat (`quiet`) print nothing.
-- Ending it from the window has two strengths. End preview, the close mark and `/qc preview off`
-- (P.EndPreview) turn Preview while editing off, since the page restarts the preview on its next
-- render while the setting is on. Escape (P.DismissEditPreview) leaves the saved switch alone,
-- because it also closes the settings window: it marks the group dismissed for the session
-- (NS.State.editPreviewDismissed), and the page's Sync previews nothing while that group stays
-- selected. A group switch, the page shown again, a write of the setting or End preview clears it.

P.EDIT = "edit"

function P.EditGroup()
    return State.editPreview
end

local function known(key)
    return P.FindPreset(key) and key or P.CURRENT
end

-- A When id row that holds anything (an empty one is unset, as the Resolver reads it).
local function listed(row)
    return type(row) == "table" and next(row) ~= nil
end

-- The first menu entry under `prefix` ("mplus:", "raid:") whose instance the When's Instance row
-- lists, else the first under it (A-Z); Current when the season lists none.
local function seasonKey(prefix, ids)
    local first
    for _, e in ipairs(P.Presets()) do
        if e.key:sub(1, #prefix) == prefix then
            if type(ids) == "table" and ids[e.instanceID] == true then return e.key end
            first = first or e.key
        end
    end
    return first or P.CURRENT
end

-- The raid difficulty the edit preview bakes a raid group under: Mythic, else the first the group's
-- Difficulty row ticks in RAID's order, else Normal (a Story-only group).
local function editDifficulty(when)
    local ticked = type(when.difficulty) == "table" and next(when.difficulty) ~= nil and when.difficulty
    if not ticked or ticked[RAID_DIFFICULTY[1]] then return RAID_DIFFICULTY end
    for _, r in ipairs(RAID) do
        if ticked[r[1]] then return r end
    end
    return RAID[2]
end

-- The preset a battleground When names: the first set whose map it lists, else the first set.
local function battlegroundKey(ids)
    local list = battlegrounds()
    for _, bg in ipairs(list) do
        if type(ids) == "table" and ids[bg.instanceID] == true then return bg.key end
    end
    return list[1] and list[1].key or P.CURRENT
end

-- The kinds of When EditPresetKey reads, in its order, the first the When names winning: each by
-- its Content ticks, or by an id row that holds anything (`row`), and the preset it bakes under.
local EDIT_KINDS = {
    { content = { "battleground" }, row = "battleground",
        key = function(when) return battlegroundKey(when.battleground) end },
    { content = { "mythicPlus", "dungeon" }, key = function(when) return seasonKey(dungeonPrefix(), when.instances) end },
    { content = { "raid" }, key = function(when) return seasonKey("raid:", when.instances) end },
    { content = { "arena" }, row = "arena", key = function() return known("arena") end },
    { content = { "openWorld" }, key = function() return known("world") end },
}

-- Whether a When names `kind`.
local function names(kind, when, content)
    if kind.row and listed(when[kind.row]) then return true end
    for _, c in ipairs(kind.content) do
        if content[c] then return true end
    end
    return false
end

--- The "Preview as…" preset the edit preview bakes under and the window shows (owner 2026-10-23):
--- the one the group's When names (a child's, its parent's when it inherits, Resolver.WhenOf), in
--- the menu's own terms: a battleground set's map (a battleground id row alone too), the season
--- dungeon or raid its Instance row lists (else the first, A-Z), Arena (an arena id row alone too), Solo; Current
--- for a When with no content (In Group, a group of yours).
--- @param gid string|nil the group, else the one being edited
--- @return string key
function P.EditPresetKey(gid)
    gid = gid or State.editPreview
    local when = gid and NS.Resolver.WhenOf(NS.Library.AllGroups(), gid)
    if type(when) ~= "table" then return P.CURRENT end
    local content = type(when.content) == "table" and when.content or {}
    for _, kind in ipairs(EDIT_KINDS) do
        if names(kind, when, content) then return kind.key(when) end
    end
    return P.CURRENT
end

--- The snapshot the edit preview's pads and dials bake under (Surfaces.ApplyAll): its preset's, over
--- any Preview as, which comes back when it ends. The Groups page keeps judging where you are
--- (Editors.Snapshot): its active dots and rows are not the preview's.
function P.EditSnapshot()
    local key = P.EditPresetKey()
    if key == P.CURRENT then return NS.Situation.Current() end
    local e = P.FindPreset(key)
    if not e then return NS.Situation.Current() end
    if e.snapshot.content == "raid" then
        local gid = State.editPreview
        local when = gid and NS.Resolver.WhenOf(NS.Library.AllGroups(), gid)
        local r = type(when) == "table" and editDifficulty(when) or RAID_DIFFICULTY
        if r ~= RAID_DIFFICULTY then return raidSnapshot(e.instanceID, r) end
    end
    return e.snapshot
end

--- Preview only group `gid` on every pad and dial, or end that (nil). The off -> on edge prints the
--- start line unless `quiet`.
--- @return boolean changed
function P.SetEditPreview(gid, quiet)
    if gid == State.editPreview then return false end
    if gid ~= nil and (NS.IsStoodDown() or fighting()) then return false end
    local started = gid ~= nil and State.editPreview == nil
    State.editPreview = gid
    NS.Debug("Pad", "edit preview %s", gid or "off")
    announce()
    if started and not quiet then NS.Print(L["Previewing: %s (editing)"]:format(P.Label(P.EDIT))) end
    return true
end

--- The group Escape dismissed for this session, or nil (settings/Groups.lua SyncEditPreview).
function P.EditPreviewDismissed()
    return State.editPreviewDismissed
end

function P.ClearEditPreviewDismissal()
    State.editPreviewDismissed = nil
end

--- Escape on the selector window: end the edit preview and Preview as for this session, the saved
--- Preview while editing left on (see the section's header).
--- @return boolean changed
function P.DismissEditPreview()
    if State.editPreview == nil then return false end
    State.editPreviewDismissed = State.editPreview
    P.SetEditPreview(nil)
    P.SetPreviewAs(P.OFF)
    return true
end

--- End every preview the selector window shows (End preview, its close mark, `/qc preview off`):
--- the edit preview with its setting turned off, then Preview as. Test mode is not touched.
--- @return boolean changed
function P.EndPreview()
    State.editPreviewDismissed = nil
    local changed = false
    if State.editPreview ~= nil then
        -- Its onChange runs the Groups page's Sync, which ends the edit preview; the call after it is
        -- then a no-op, and ends it where the page is not loaded.
        NS.SchemaRuntime.Set("behavior.previewOnEdit", false)
        P.SetEditPreview(nil)
        changed = true
    end
    return P.SetPreviewAs(P.OFF) or changed
end

-- ── the click preview (QC-07, owner request 2026-10-23) ───────────────────────────────────────
--
-- A click on a previewed button or wedge (every flavor: Preview as, Current included, and the edit
-- preview) or on a test-mode placeholder prints, to your own chat frame only, what a live press would
-- have sent: "[QC] /p Hello world!". The slash is the baked line's (Channels.Prefix, the Resolver's
-- choice under the previewed situation); the text is the callout re-baked with MOCK standing in for
-- every baked value missing here, then, at the click, FillEcho fills what the game fills at send time.
-- The click arrives through SendEngine's insecure OnClick hook, the one every send button already
-- carries: it runs after the secure handler, cannot cancel or taint it, and on a disarmed button
-- (no type) the secure half does nothing. No overlay: one would steal the mouse from the dial's
-- secure catcher and need an insecure Show/Hide. The echo is baked out of combat with the plan, so
-- a press only reads unit names and prints a string; it sends nothing, stamps no guard and awaits
-- no echo. Live (armed) buttons carry no echo and are untouched.

local RT_ICON = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%s:0|t"

--- The stand-ins for a token with no value right now (one table): engine tokens at the click, baked
--- values at the bake.
P.MOCK = {
    target = L["<target>"], focus = L["<focus>"], group = L["<group %s>"], spell = L["<spell %s>"],
    me = L["<me>"], spec = L["<spec>"], role = L["<role>"], key = L["<key>"], dungeon = L["<dungeon>"],
    coordinates = L["<coordinates>"],
}

-- The sample "you" (LibKa0s#138, RV-QC): every preview flavor draws {me} as LibKa0s-Sim-1.0's
-- SampleYou, never the player's own name, so a capture of a previewed tooltip or a click's echo shows
-- no real character. Only the drawn text moves: a live (armed) button still bakes the real name, and
-- no "is this me" check reads this. It reads as {me} bakes (Compat.PlayerName): the bare name on
-- Retail, "First Surname" where names are regional. Only the name is drawn, so the row's class and
-- spec are not asked for. Without the library's Sim major (a degraded install) {me} is its mock.

--- The name {me} draws in a preview: the library's sample "you" on this client, else MOCK.me.
--- @return string
function P.SampleMe()
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    if not (Sim and Sim.SampleYou) then return P.MOCK.me end
    local client = NS.Compat.ClientKey()
    local ok, row = pcall(Sim.SampleYou, client)
    if not (ok and type(row) == "table") then return P.MOCK.me end
    return (client == "forever" and row.fullName or row.name) or P.MOCK.me
end

--- Surfaces.BakeContext(snap) for a preview: a copy, its {me} the sample "you" (P.SampleMe).
--- @return table
function P.PreviewContext(snap)
    local ctx = {}
    for k, v in pairs(NS.Surfaces.BakeContext(snap)) do ctx[k] = v end
    ctx.me = P.SampleMe()
    return ctx
end

-- {coordinates} in an echo of where you are (QF-03): kept as this literal through the bake, then
-- filled at the click by FillEcho, so the echo prints where you are when you click, not where the plan
-- was built. The bake's text cleaning leaves braces alone.
local COORDS = "{coordinates}"

local function mockBaked(name)
    local id = name:match("^spell:(%d+)$")
    if id then return P.MOCK.spell:format(id) end
    return P.MOCK[name]
end

-- The Line re-baked with MOCK for the values missing here. Never the plan-time position: the live
-- snapshot (Current, the edit preview of a group with no content, known by identity as
-- Surfaces.BakeContext knows it) keeps the literal for the click; a synthetic preset, which is not
-- where you are, its mock.
local function lineEcho(callout, snap, baked)
    local ctx = P.PreviewContext(snap)
    ctx.coordinates = nil
    local here = snap ~= nil and snap == NS.Situation.Current()
    local function mock(name)
        if name == "coordinates" then return here and COORDS or P.MOCK.coordinates end
        return mockBaked(name)
    end
    local line = NS.Bake.Bake(callout, snap, { soloFallback = NS.Setting("behavior.soloFallback"),
        ctx = ctx, mock = mock })
    return line or baked
end

local function nothingSent(reason)
    local why = NS.PadRender.REASON_TEXT[reason] or L["Not available here."]
    return L["(nothing sent: %s)"]:format(why)
end

-- A ping's name, as the echo says it.
P.PING_NAME = { attack = L["Attack"], warning = L["Warning"], onmyway = L["On my way"], assist = L["Assist"] }

-- What one action would do: the Line re-baked, a game emote (QFE-E2) its command, a ping its name, a
-- marker its {rtN} (FillEcho draws the icon) or that it clears the mark (QC-23), a world marker its name
-- and icon or that it clears them all (R8-QC1), a macro (QC-8) that it
-- would run, or a skipped action's reason. The macro's own lines follow it as entries of their own (SlotEcho).
local function actionEcho(a, callout, snap)
    if not a.line then return nothingSent(a.reason) end
    if a.kind == "macro" then return L["would run your macro:"] end
    if a.kind == "line" then return lineEcho(callout, snap, a.line) end
    if a.kind == "emote" then return L["would emote %s"]:format(a.line) end
    if a.kind == "ping" then return L["would ping %s on your target"]:format(P.PING_NAME[a.value] or tostring(a.value)) end
    if a.kind == "worldMarker" then
        if a.value == 0 then return L["would clear every world marker"] end
        local m = NS.Constants.WORLD_MARKERS[a.value]
        return L["would place the %s world marker %s where you click"]:format(m and m.name or tostring(a.value),
            m and ("{rt" .. m.art .. "}") or "")
    end
    if a.value == 0 then return L["would clear the mark on your target"] end
    return L["would mark your target %s"]:format("{rt" .. tostring(a.value) .. "}")
end

local KIND_ORDER = { line = 1, emote = 2, ping = 3, marker = 4, worldMarker = 5, macro = 6 }

--- What a click on previewed `slot` prints (out of combat, with the plan), as a list with one entry
--- per action, baked or skipped, in the fixed order line, emote, ping, marker, world marker, macro (combined actions §4
--- step 9): the Line re-baked with MOCK for the values missing here, "would emote /point", "would
--- ping Attack on your target", "would mark your target {rt8}", or "(nothing sent: <reason>)" in the
--- words the Groups page and the Callouts preview use (PadRender.REASON_TEXT). The press prints each
--- entry with its own NS.Print, so no entry holds a newline.
--- @param callout table|nil the slot's callout (Library.Callout)
--- @param snap table the previewed snapshot the plan baked against
--- @return string[]
function P.SlotEcho(slot, callout, snap)
    local list = {}
    for _, a in ipairs(slot.actions or {}) do list[#list + 1] = a end
    for _, a in ipairs(slot.skipped or {}) do list[#list + 1] = a end
    table.sort(list, function(x, y) return (KIND_ORDER[x.kind] or 9) < (KIND_ORDER[y.kind] or 9) end)
    local out = {}
    for _, a in ipairs(list) do
        out[#out + 1] = actionEcho(a, callout, snap)
        -- A baked macro (QC-8): each of its lines, indented and drawn literally (no token is filled in).
        if a.kind == "macro" and a.line then
            for _, l in ipairs(NS.PadRender.MacroLines(a.line)) do out[#out + 1] = "  " .. l end
        end
    end
    if not out[1] then out[1] = nothingSent(slot.reason) end
    return out
end

--- What a click on a test-mode placeholder prints: its label, and that it is a placeholder.
function P.TestEcho(name)
    return L["%s (test-mode placeholder: nothing sent)"]:format(tostring(name))
end

local function unitOr(unit, mock)
    return NS.Compat.UnitDisplayName(unit) or mock
end

--- At the click (combat-safe: reads only): fill what the game would fill as it sends. %t and %f are
--- your target's and focus's names, or their mock; a raid marker is its icon, as chat draws it; a
--- raid-group token, which the game expands only in a raid, is its mock. {coordinates} (kept by
--- SlotEcho for an echo of where you are) is your position now, or its mock where there is none.
function P.FillEcho(text)
    if type(text) ~= "string" then return "" end
    if text:find(COORDS, 1, true) then
        local here = (NS.Compat.Coordinates() or P.MOCK.coordinates):gsub("%%", "%%%%")
        text = text:gsub("{coordinates}", here)
    end
    text = text:gsub("%%([tf])", function(c)
        if c == "t" then return unitOr("target", P.MOCK.target) end
        return unitOr("focus", P.MOCK.focus)
    end)
    text = text:gsub("{rt([1-8])}", function(n) return RT_ICON:format(n) end)
    text = text:gsub("{g([1-8])}", function(n) return P.MOCK.group:format(n) end)
    return text
end

local watched = setmetatable({}, { __mode = "k" })

--- End the edit preview when the settings window closes. settings/Panel.lua hands it the client's
--- SettingsPanel once; the hook is insecure and runs only when that window hides. Preview as outlives
--- the settings window: the preview window carries its end control.
function P.WatchPanel(frame)
    if type(frame) ~= "table" or type(frame.HookScript) ~= "function" or watched[frame] then return false end
    watched[frame] = true
    frame:HookScript("OnHide", function()
        if State.editPreview then P.SetEditPreview(nil) end
    end)
    return true
end

local function onRestrictionChanged()
    if not NS.Restrictions.InCombat() then return end
    if P.IsTestMode() then
        P.SetTestMode(false)
        NS.Print(L["Test mode ended: you entered combat."])
    end
    -- One line for both previews: the edit preview and Preview as end together.
    local previewing = State.previewAs ~= nil or State.editPreview ~= nil
    if State.editPreview then P.SetEditPreview(nil) end
    if State.previewAs then P.SetPreviewAs(nil) end
    if previewing then NS.Print(L["Preview ended: you entered combat."]) end
end

-- Its own target (core/Bus.lua); the degraded bus is handled here, as in modules/Situation.lua.
local receiver
local function listen()
    receiver = receiver or NS.Bus:NewTarget()
    if receiver then receiver:RegisterMessage(NS.MSG.RESTRICTION_CHANGED, onRestrictionChanged) end
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    State.testMode, State.previewAs, State.editPreview, State.editPreviewDismissed = nil, nil, nil, nil
    NS.Cooldown.ClearPreview()
    -- The stand-down announces nothing, so the selector window is told here.
    if NS.PreviewWindow then NS.PreviewWindow.Sync() end
    if receiver and not NS.Bus.tracked then receiver:UnregisterMessage(NS.MSG.RESTRICTION_CHANGED) end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
end
