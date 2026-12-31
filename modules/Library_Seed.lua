local _, NS = ...
-- modules/Library_Seed.lua — the registry writer's seeding, split off modules/Library.lua at the
-- layout-§1 cap (QC-47): the shipped sets (NS.BuiltIns) copied into a profile as ordinary groups and
-- callouts, Restore built-in groups, and migration step 3, which turned the old built-in overlay into
-- seeded groups. Same NS.Library, same one writer (architecture-§5): Library.lua's header says what a
-- seeded member is. Its Prepare and CreateSurface call Seeding's LiftNextId, SeedNew and SeededTops
-- at run time.

local Lib = NS.Library
local Seeding = Lib.Seeding
local announce, indexOf, copyTable, takeId = Seeding.announce, Seeding.indexOf, Seeding.copyTable, Seeding.takeId
local isChild = Lib.IsChild

local TAG = "Library"

local function P() return NS.db.profile end

-- The id of the member of `set` (a profile's callouts or groups) seeded from shipped id `origin`,
-- the lowest when several are; nil when none is.
local function byOrigin(set, origin)
    local found
    for id, m in pairs(set) do
        if type(m) == "table" and m.origin == origin and (not found or tostring(id) < tostring(found)) then found = id end
    end
    return found
end

-- ── seeding (2026-10-18-builtins-as-groups-design.md, goal 1) ──────────────────────────────
--
-- Raw writes to a profile `p`: the live one (Prepare, Restore) or a stored one migration step 3
-- converts (SeedFromOverlay). Shipped data is trusted, so nothing here is checked, and nothing here
-- announces: its callers do.

-- nextId above the largest numeric suffix of any user id, so a stale counter never reuses one.
function Seeding.LiftNextId(p)
    local high = 0
    for _, key in ipairs({ "callouts", "groups", "pads", "dials" }) do
        for id in pairs(p[key]) do
            local n = type(id) == "string" and tonumber(id:match("^[cgpd](%d+)$"))
            if n and n > high then high = n end
        end
    end
    if type(p.nextId) ~= "number" or p.nextId <= high then p.nextId = high + 1 end
end

-- A user callout copied from shipped callout `cid`, which it keeps as its origin.
local function seedCallout(p, cid)
    local c = NS.BuiltIns.callouts[cid]
    local id = takeId(p, "c")
    p.callouts[id] = { name = c.name, text = c.text, channel = c.channel, icon = c.icon, iconColor = c.iconColor,
        emote = c.emote, ping = c.ping, marker = c.marker, worldMarker = c.worldMarker, macro = c.macro,
        variants = NS.Variants.Copy(c.variants), origin = cid }
    return id
end

-- A user group copied from shipped group `gid` (a set, or a node inside `parent`, its set's group),
-- with copies of its callouts but the ones `hidden` names; `gid` is marked seeded (seededSets). Its
-- callouts take their ids before it, and a set's nodes after it, so Children keeps the shipped order.
local function seedGroup(p, gid, parent, hidden)
    local def = NS.BuiltIns.groups[gid]
    local callouts = {}
    for _, cid in ipairs(def.callouts or {}) do
        if not (hidden and hidden[cid]) then callouts[#callouts + 1] = seedCallout(p, cid) end
    end
    local id = takeId(p, "g")
    p.groups[id] = { name = def.name, icon = def.icon, iconColor = def.iconColor, callouts = callouts,
        when = copyTable(NS.BuiltIns.WhenOf(gid)) or {},
        enabled = true, parent = parent,
        inheritWhen = true, origin = gid }
    p.seededSets[gid] = true
    return id
end

-- A shipped set and each of its nodes, as a top-level group with its nodes inside it.
local function seedSet(p, top, hidden)
    local id = seedGroup(p, top, nil, hidden)
    for _, child in ipairs(NS.BuiltIns.groups[top].children or {}) do seedGroup(p, child, id, hidden) end
    return id
end

-- `ids`, in order, at the end of every pad's and dial's list that does not hold them; `notify`
-- announces each surface that changed. Answers the lists changed.
local function placeEverywhere(p, ids, notify)
    local n = 0
    for _, kind in ipairs({ "pad", "dial" }) do
        for sid, s in pairs(kind == "pad" and p.pads or p.dials) do
            local changed = false
            for _, gid in ipairs(type(s.groups) == "table" and ids or {}) do
                if not indexOf(s.groups, gid) then
                    s.groups[#s.groups + 1] = gid
                    changed = true
                end
            end
            if changed then
                n = n + 1
                if notify then announce(kind, sid) end
            end
        end
    end
    return n
end

-- The seeded sets a new pad or dial holds: each set this client ships (BuiltIns.Seeded, QFE-F3) whose
-- group is a top-level group, in shipped order, library sets too (QC-23b), not a library-only one (R8).
function Seeding.SeededTops(p)
    local out = {}
    for _, top in ipairs(NS.BuiltIns.Seeded()) do
        local id = not NS.BuiltIns.LibraryOnly(top) and byOrigin(p.groups, top)
        if id and not isChild(id) then out[#out + 1] = id end
    end
    return out
end

-- Each node shipped after its set was given (not in seededSets) goes inside the set's group while that
-- is a top-level group of `p`; otherwise (the set deleted, or nested) it is only marked given. A node
-- the player deleted is marked, so it never comes back. Answers how many were seeded.
local function seedNewNodes(p)
    local n = 0
    for _, top in ipairs(NS.BuiltIns.order) do
        if p.seededSets[top] then
            local set = byOrigin(p.groups, top)
            local s = set and p.groups[set]
            local topLevel = s and not (type(s.parent) == "string" and p.groups[s.parent] ~= nil)
            -- a node given already (kept, moved or deleted by the player) is passed over
            for _, child in ipairs(NS.BuiltIns.groups[top].children or {}) do
                if not p.seededSets[child] and topLevel then
                    seedGroup(p, child, set)
                    n = n + 1
                elseif not p.seededSets[child] then
                    p.seededSets[child] = true
                end
            end
        end
    end
    return n
end

--- Schema step 7 (bg subgroups) for one stored profile: seedNewNodes on a raw profile already given
--- its sets (seededSets), its id counter lifted first; a profile never prepared is left to Prepare.
--- @return number the nodes seeded
function Lib.SeedNewNodes(profile)
    if type(profile) ~= "table" or type(profile.seededSets) ~= "table" then return 0 end
    for _, key in ipairs({ "callouts", "groups", "pads", "dials" }) do
        if type(profile[key]) ~= "table" then return 0 end
    end
    Seeding.LiftNextId(profile)
    return seedNewNodes(profile)
end

--- A schema step's seeding (QFE-E3) for one stored profile already given its sets (seededSets): each
--- set this client ships that it was never given is seeded, as Prepare's SeedNew would, its id counter
--- lifted first. Placing it on the surfaces is the caller's. A profile never prepared is left to
--- Prepare, and a set the player deleted after it was given stays deleted.
--- @return table[] { origin = shipped id, id = the new group's id }, in shipped order
function Lib.SeedNewSets(profile)
    -- `seeded`: Prepare has run on it (a fresh profile's seededSets is the defaults' empty table)
    if type(profile) ~= "table" or profile.seeded ~= true or type(profile.seededSets) ~= "table" then return {} end
    for _, key in ipairs({ "callouts", "groups", "pads", "dials" }) do
        if type(profile[key]) ~= "table" then return {} end
    end
    Seeding.LiftNextId(profile)
    local out = {}
    for _, top in ipairs(NS.BuiltIns.Seeded()) do
        if not profile.seededSets[top] then out[#out + 1] = { origin = top, id = seedSet(profile, top) } end
    end
    return out
end

-- Prepare's seeding: each shipped set the profile was never given (seededSets) is seeded and put at
-- the end of every pad and dial, and each node shipped after its set was given goes inside it
-- (seedNewNodes); a library set (BuiltIns.Placed, QC-23) goes on them only on a fresh profile (this
-- Prepare made its pad and dial, QC-23b), else in the library alone. A seeded member the
-- player deleted is not seeded again: that is Restore's. Only the
-- sets this client ships (BuiltIns.Seeded): WoW Forever seeds no Arena set and only its battlegrounds
-- (QFE-F3), and its Dungeon set matches dungeons alone (BuiltIns.WhenOf, QFE-C7). `appended` counts the surfaces a set was put on.
function Seeding.SeedNew(p, result)
    local placed = {}
    for _, top in ipairs(NS.BuiltIns.Seeded()) do
        if not p.seededSets[top] then
            local id = seedSet(p, top)
            local onSurfaces = result.seeded or NS.BuiltIns.Placed(top)   -- never a library-only set (R8)
            if onSurfaces and not NS.BuiltIns.LibraryOnly(top) then placed[#placed + 1] = id end
        end
    end
    seedNewNodes(p)
    result.appended = result.appended + placeEverywhere(p, placed, false)
end

-- The stock callouts of shipped group `origin` that seeded group `gid` lacks (none of its callouts
-- keeps their origin), each put back at its end. Answers how many.
local function restoreCallouts(p, gid, origin)
    local g = p.groups[gid]
    local have, n = {}, 0
    for _, cid in ipairs(g.callouts) do
        local c = p.callouts[cid]
        if c and c.origin then have[c.origin] = true end
    end
    for _, cid in ipairs(NS.BuiltIns.groups[origin].callouts or {}) do
        if not have[cid] then
            g.callouts[#g.callouts + 1] = seedCallout(p, cid)
            n = n + 1
        end
    end
    if n > 0 then announce("group", gid) end
    return n
end

--- Restore built-in groups (the Groups page): every shipped set, node and callout the profile no
--- longer has (no member keeps its origin) comes back as a fresh ordinary member: a set as a
--- top-level group at the end of every pad and dial (a library set too, QC-23b), a node inside its set's group while that is a
--- top-level group, a callout at the end of its seeded group. What the player still has is never
--- changed, moved or overwritten, so a second run adds nothing. One act (Batch). Only the sets this
--- client ships come back (BuiltIns.Seeded, QFE-F3); one it does not ship that the profile holds keeps
--- its callouts restored.
--- @return table { groups = n, callouts = n }: what came back
function Lib.RestoreBuiltins()
    local p = P()
    return Lib.Batch(function()
        local n, placed = { groups = 0, callouts = 0 }, {}
        local function seed(gid, parent)
            local id = seedGroup(p, gid, parent)
            n.groups, n.callouts = n.groups + 1, n.callouts + #p.groups[id].callouts
            announce("group", id)
            return id
        end
        for _, top in ipairs(NS.BuiltIns.order) do
            local set = byOrigin(p.groups, top)
            -- a set this client does not ship and the profile lacks stays gone, nodes and all (QFE-F3)
            if set or NS.BuiltIns.Ships(top) then
                if set then
                    n.callouts = n.callouts + restoreCallouts(p, set, top)
                else
                    set = seed(top)
                    if not NS.BuiltIns.LibraryOnly(top) then placed[#placed + 1] = set end
                end
                for _, child in ipairs(NS.BuiltIns.groups[top].children or {}) do
                    local node = byOrigin(p.groups, child)
                    if node then
                        n.callouts = n.callouts + restoreCallouts(p, node, child)
                    elseif Lib.ValidParent(set) then
                        seed(child, set)
                    end
                end
            end
        end
        placeEverywhere(p, placed, true)
        if n.callouts > 0 then announce("callout", nil) end
        NS.Debug(TAG, "restore built-ins: %s groups, %s callouts", n.groups, n.callouts)
        return n
    end)
end

-- ── migration step 3 (core/Database.lua calls it) ───────────────────────────────────────────

-- A converted surface list: each `bi.` set reference as the group `map` seeded for it, any other
-- `bi.` id (a node, a set seeded for no one, a stale id) left out, no id twice.
local function convertRefs(list, map)
    local out = {}
    for _, gid in ipairs(list) do
        local id = gid
        if type(gid) == "string" and gid:sub(1, 3) == "bi." then id = map[gid] end
        if id ~= nil and not indexOf(out, id) then out[#out + 1] = id end
    end
    return out
end

-- Whether step 3 has a profile to convert: one that has its surfaces (`seeded`) and was not yet
-- given its sets (seededSets).
local function overlayToSeed(profile)
    return profile.seeded == true and not (type(profile.seededSets) == "table" and next(profile.seededSets) ~= nil)
end

-- A customized set counts as given, with every node it ships: its copy stands in for it.
local function markGiven(profile, top)
    profile.seededSets[top] = true
    for _, child in ipairs(NS.BuiltIns.groups[top].children or {}) do profile.seededSets[child] = true end
end

-- Set `top` seeded in its overlay `o`'s terms: its hidden callouts left out, off if it was off.
-- @return string the seeded group's id
local function seedOverlaySet(profile, top, o)
    local id = seedSet(profile, top, type(o.hidden) == "table" and o.hidden or nil)
    if o.enabled == false then profile.groups[id].enabled = false end
    return id
end

-- One surface converted: its list's references through `map` (convertRefs), then each set shipped
-- after the surface last loaded (not in its seenBuiltins) at its end, as Prepare would have put it
-- there before the overlay went; its seenBuiltins goes.
local function convertSurface(s, map)
    local seen = type(s.seenBuiltins) == "table" and s.seenBuiltins or nil
    if type(s.groups) == "table" then
        s.groups = convertRefs(s.groups, map)
        for _, top in ipairs(seen and NS.BuiltIns.order or {}) do
            if not seen[top] and map[top] and NS.BuiltIns.Placed(top) and not indexOf(s.groups, map[top]) then
                s.groups[#s.groups + 1] = map[top]
            end
        end
    end
    s.seenBuiltins = nil
end

--- Schema step 3 for one stored profile (2026-10-18-builtins-as-groups-design.md, goal 1): the
--- built-in overlay becomes seeded groups. A profile that has its surfaces (`seeded`) is given every
--- shipped set as seeded groups (seedSet), each in the set's place on every pad and dial that listed
--- it: a set that was off is a group that is off, and its hidden callouts are left out. A customized
--- set is not seeded: its copy, a user group already, keeps its place, and Restore brings the set
--- back. A set a surface's seenBuiltins lacks (shipped after it last loaded) goes at that surface's
--- end. Any other `bi.` reference is dropped (convertRefs), and the overlay (`builtins`) and every
--- surface's seenBuiltins go. A profile never prepared is left to Prepare, which seeds it, and one
--- already given its sets (seededSets) is left as it is. A raw SavedVariables profile: a missing or
--- malformed registry key is made empty. Idempotent.
--- @return number the sets seeded
function Lib.SeedFromOverlay(profile)
    if type(profile) ~= "table" then return 0 end
    local overlays = type(profile.builtins) == "table" and profile.builtins or {}
    profile.builtins = nil
    if not overlayToSeed(profile) then return 0 end
    for _, key in ipairs({ "callouts", "groups", "pads", "dials" }) do
        if type(profile[key]) ~= "table" then profile[key] = {} end
    end
    profile.seededSets = {}
    Seeding.LiftNextId(profile)
    local map, n = {}, 0
    for _, top in ipairs(NS.BuiltIns.order) do
        local o = type(overlays[top]) == "table" and overlays[top] or {}
        if type(o.customizedAs) == "string" and type(profile.groups[o.customizedAs]) == "table" then
            markGiven(profile, top)
        else
            map[top] = seedOverlaySet(profile, top, o)
            n = n + 1
        end
    end
    for _, key in ipairs({ "pads", "dials" }) do
        for _, s in pairs(profile[key]) do
            if type(s) == "table" then convertSurface(s, map) end
        end
    end
    return n
end
