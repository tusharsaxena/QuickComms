local _, NS = ...
-- modules/Surfaces.lua — the surfaces' plans and their rebuild (spec §4.3, §7, §10).
--
-- THE PLAN (this half): for one pad and one snapshot, the active groups in the pad's own order
-- (Resolver, D6), one section per group (a parent, a seeded battleground's set among them, gives
-- its own callouts' section when it has any, then one section per child whose When matches; the
-- parent's When gates the whole), and one slot per callout: baked to its single macro line, or refused
-- with the reason its button's tooltip shows (Bake, §8.3; §18 "a baked line fails validation"). A
-- locked slot keeps its line and carries the lock (§8.4). Library, Resolver and Bake are reached
-- through `deps`, so a test can hand in any snapshot. Test mode's plan is placeholder slots that
-- carry no line, drawn through the same render path (preview-mode): four groups of 4, 8, 12 and 16
-- (owner, 2026-10-21), each slot wearing a shipped callout's name and icon, read from the seed table
-- (NS.BuiltIns), never from or into the profile. A "Preview as…" plan is a real
-- plan for the previewed snapshot, marked so every button is disarmed (spec §13.3). An edit preview's
-- plan (`deps.only`, the group the Groups page edits) skips the Resolver: that group alone, with
-- every group inside it, whatever their When, marked and disarmed the same way.
--
-- A Comms Dial's plan (spec §11) is the same resolve and bake in rings: its active groups in its
-- order, a group's children as nodes (each gated by its own When, as on a pad), each slot baked, then
-- modules/Dial_Layout.lua's Rings.
--
-- THE EDGE (below): one entry point, Request, for everything that changes what a pad or a dial
-- draws: the situation, the library, the profile, test mode, a settings write and the stand-up. Out
-- of combat it files a stepped rebuild (QC-PL-1, below): from the next frame, one surface a step, pads
-- first, each from the snapshot as it is then (the dials' step also re-binds their keys); a surface
-- whose plan did not move is kept on a library write or a situation change. In combat it files one
-- keyed entry ("surfaces") in SendEngine's combat-end queue, shows each pad's and dial hub's stale
-- hint and sends SURFACE_REBUILT (id, true); the drain files the stepped rebuild, whose steps clear
-- each hint as they draw (spec §9.1, §18). ApplyAll is the same rebuild in one frame, for a caller
-- that needs it now. A profile switch first drops the old profile's rebuild and positions entries; a
-- held drag's stop stays queued. RESTRICTION_CHANGED only re-reads the locks, the lockdown chip and
-- the fade, which are insecure and change in combat too.
-- The stand-down hands the secure half (hide every pad, release every dial, disarm every send
-- button, unbind every key) to SendEngine.Teardown, which holds it to combat end if need be.

NS.Surfaces = NS.Surfaces or {}
local S = NS.Surfaces
local L = NS.L
local Perf = NS.Perf

local ROLE = { TANK = L["Tank"], HEALER = L["Healer"], DAMAGER = L["Damage"] }

S.TEST_COUNTS = { 4, 8, 12, 16 }   -- test mode's groups, by how many callouts each holds

-- Test mode's groups' glyphs (QC-02 of Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK,
-- D-21): a numbered circle each, "Test group N" wearing N, tinted with a BuiltIns.COLOR key, so the
-- dial's first ring reads as four placeholders where it drew four question marks (image-52).
S.TEST_GLYPHS = {
    { "ph:number-circle-one", "cyan" }, { "ph:number-circle-two", "gold" },
    { "ph:number-circle-three", "purple" }, { "ph:number-circle-four", "green" },
}

--- Test group s's icon and its tint, read at call time: nil, nil without the library (the member's
--- default icon is drawn then, NS.DefaultIcon).
local function testGlyph(s)
    local g = S.TEST_GLYPHS[s]
    local icon = g and NS.Icon(g[1]) or nil
    local colors = NS.BuiltIns and NS.BuiltIns.COLOR or {}
    return icon, icon and colors[g[2]] or nil
end

-- A group's children: `opts.children` (Library.Children) when given, else the group's own
-- `children` list (a test's hand-made group).
local function childrenOf(groupId, g, opts)
    if opts and opts.children then return opts.children(groupId) end
    return type(g.children) == "table" and g.children or {}
end

-- Whether a child shows: always without `opts.active`; else a child the Resolver judged (one of
-- `opts.groups`, a user group) only while it is active, its own When and Enabled. A child the
-- Resolver was not handed (a test's hand-made group) always shows.
local function childShown(child, opts)
    if not (opts and opts.active) then return true end
    if not (opts.groups and opts.groups[child]) then return true end
    return opts.active[child] ~= nil
end

--- A group's sections: itself; or, for a group with children, its own callouts' section when it has
--- any, then one per child that shows (childShown), each naming its parent (`parentId`: a grid pad
--- sets a parent's small child sections side by side, Pad_Layout).
--- @param groupOf function Library.Group
--- @param opts table|nil { children = Library.Children, active = Resolver.ActiveGroups' answer,
--- groups = the Resolver's input }
function S.Sections(groupId, groupOf, opts)
    local g = groupOf(groupId)
    if not g then return {} end
    local own = { groupId = groupId, title = g.name, callouts = g.callouts or {} }
    local kids = childrenOf(groupId, g, opts)
    if #kids == 0 then return { own } end
    local out = {}
    if #own.callouts > 0 then out[1] = own end
    for _, child in ipairs(kids) do
        local c = childShown(child, opts) and groupOf(child)
        if c then out[#out + 1] = { groupId = child, title = c.name, callouts = c.callouts or {}, parentId = groupId } end
    end
    return out
end

-- A slot's lists from its baked actions (combined actions §3): each chat action's chat type, each
-- lock in action order (slot.lock the first), and slot.concrete the first concrete, for readers
-- not yet moved to the lists. Run at the bake and by RefreshLocks.
local function slotLocks(slot)
    local locks = {}
    for _, a in ipairs(slot.actions) do
        if a.lock then locks[#locks + 1] = a.lock end
    end
    slot.locks, slot.lock = locks, locks[1]
end

--- Write BakeActions' `info` into `t`, a slot or a button's press meta (combined actions §3):
--- t.actions the baked actions, t.skipped the rest, t.chatTypes each baked chat action's chat type
--- (the single chatType is retired, CA-M2-11), t.locks each lock (t.lock the first) and t.concrete
--- the first concrete.
--- The slot's bake and SendEngine's press-time re-bake share it, so the echo never waits for an
--- action the macro no longer holds.
function S.ApplyActions(t, info)
    t.actions, t.skipped, t.chatTypes, t.concrete = info.baked, {}, {}, nil
    for _, a in ipairs(info.actions) do
        if not a.line then t.skipped[#t.skipped + 1] = a end
    end
    for _, a in ipairs(info.baked) do
        if a.chatType then t.chatTypes[#t.chatTypes + 1] = a.chatType end
        t.concrete = t.concrete or a.concrete
    end
    slotLocks(t)
    return t
end

--- True when any of the slot's baked actions is under the encounter lockdown (the lockdown chip).
function S.SlotLockdown(slot)
    local locks = slot.locks
    if type(locks) == "table" then
        for _, lock in ipairs(locks) do
            if lock == "lockdown" then return true end
        end
    end
    return slot.lock == "lockdown"
end

--- One button's slot: the baked macro (every set action that baked, one line each), or the reason
--- there is none. slot.actions holds only the baked actions, slot.skipped the rest (combined
--- actions §3), so the arm gate and the press never wait on an action that is not in the macro.
--- A callout with several wordings (QC-1, modules/Variants.lua) bakes one picked at random:
--- slot.wording is that wording and slot.wordings how many there are. slot.cooldown is the callout's
--- cooldown in seconds (QC-3, modules/Cooldown.lua), 0 for none.
function S.Slot(calloutId, callout, snap, opts)
    local slot = { calloutId = calloutId }
    if type(callout) ~= "table" then
        slot.reason = "noCallout"
        return slot
    end
    slot.name, slot.icon, slot.iconColor = callout.name, callout.icon, callout.iconColor
    -- QC-3: the cooldown that applies (its own, else the profile's), for the press meta and the sweep.
    slot.cooldown = NS.Cooldown.For(callout)
    local baked, pick, wordings = NS.Variants.Choose(calloutId, callout)
    if pick then slot.wording, slot.wordings = baked.text, wordings end
    local macro, reason, info = NS.Bake.BakeActions(baked, snap, opts)
    slot.line, slot.reason = macro, reason
    S.ApplyActions(slot, info)
    local first = info.actions[1]
    if first and first.kind == "line" and first.reason == "solo" and first.selfPrint then
        slot.selfText = NS.Bake.Sanitize(baked.text)
    end
    -- {coordinates} moves while the plan does not (QF-03): the slot's macro, re-baked with the position
    -- as it is now, for SendEngine's press-time re-bake, which takes BakeActions' macro, reason, info
    -- and refreshes the press meta from info (S.ApplyActions). Pad's arm hands it on only for an
    -- armed live slot. Nil when nothing bakes: the button keeps what it holds. A callout with several
    -- wordings re-bakes the same way (QC-1): each re-bake picks again, never the wording just armed,
    -- so out of combat every press sends a fresh pick, and only this one button is re-armed.
    local coords = NS.Variants.Any(callout, NS.Tokens.UsesCoordinates)
    if macro and (coords or pick) then
        opts = type(opts) == "table" and opts or {}
        local base = type(opts.ctx) == "table" and opts.ctx or {}
        slot.rebake = function()
            local ctx = {}
            for k, v in pairs(base) do ctx[k] = v end
            if coords then ctx.coordinates = NS.Compat.Coordinates() end
            local now = pick and NS.Variants.Choose(calloutId, callout) or callout
            return NS.Bake.BakeActions(now, snap, { soloFallback = opts.soloFallback, ctx = ctx })
        end
    end
    return slot
end

--- The baked token values (spec §8.1), read out of combat. A previewed dungeon has no challenge map
--- id; its {dungeon} is the name the preview carries. {coordinates} is your position, for the live
--- snapshot only, known by identity (QF-03): Preview as Current answers that same table
--- (Preview.PreviewSnapshot), and so does the edit preview of a group with no content
--- (Preview.EditSnapshot); a synthetic preset's snapshot is not where you are, so it has none.
function S.BakeContext(snap)
    local liveSnap = snap ~= nil and snap == NS.Situation.Current()
    snap = type(snap) == "table" and snap or {}
    local C = NS.Compat
    return {
        me = C.PlayerName(),
        spec = C.SpecName(),
        role = ROLE[snap.role],
        key = type(snap.keyLevel) == "number" and tostring(snap.keyLevel) or nil,
        dungeon = C.DungeonName(snap.challengeMapID) or snap.previewDungeon,
        coordinates = liveSnap and C.Coordinates() or nil,
        spellLink = C.SpellLink,
    }
end

--- Everything BuildPlan reads, from the live addon.
function S.Deps(snap)
    return {
        groups = NS.Library.AllGroups(),
        group = NS.Library.Group,
        children = NS.Library.Children,
        callout = NS.Library.Callout,
        soloFallback = NS.Setting("behavior.soloFallback"),
        autoPromote = NS.Setting("behavior.autoPromote"),
        ctx = S.BakeContext(snap),
    }
end

-- A surface's active groups and its order of them (spec §7), bracketed as resolverResolve inside
-- bakeSurface (spec §16), and gated as bakeSurface is: an editor's look at a plan
-- (deps.unmeasured, settings/Dials.lua) notes neither, because a child noted under a parent that was
-- never noted would skew performance-§3's within-parent figures.
local function resolve(list, snap, deps)
    -- An edit preview: the one group, judged by nobody (no active set, so every child shows).
    if deps.only then return nil, { deps.only } end
    local t0 = Perf.on and not deps.unmeasured and debugprofilestop()
    local active = NS.Resolver.ActiveGroups(deps.groups, snap)
    local order = NS.Resolver.SurfaceOrder(list, active, deps.groups, deps.autoPromote)
    if t0 then Perf.Note("resolverResolve", debugprofilestop() - t0, "bakeSurface") end
    return active, order
end

--- One pad's plan.
--- @param pad table profile.pads[surfaceId]
--- @param snap table the situation snapshot
--- @param deps table from S.Deps (or a test)
--- @return table plan
function S.BuildPlan(surfaceId, pad, snap, deps)
    local t0 = Perf.on and debugprofilestop()
    local active, order = resolve(pad and pad.groups, snap, deps)
    local opts = { soloFallback = deps.soloFallback, ctx = deps.ctx }
    local plan = { surfaceId = surfaceId, snapshot = snap, order = order, sections = {},
        lockdownChip = false, hasActive = false, active = active }
    local nest = { children = deps.children, active = active, groups = deps.groups }
    for _, gid in ipairs(order) do
        for _, sec in ipairs(S.Sections(gid, deps.group, nest)) do
            local slots = {}
            for _, cid in ipairs(sec.callouts) do
                local slot = S.Slot(cid, deps.callout(cid), snap, opts)
                slot.surfaceId = surfaceId
                if S.SlotLockdown(slot) then plan.lockdownChip = true end
                slots[#slots + 1] = slot
            end
            plan.sections[#plan.sections + 1] = { groupId = sec.groupId, title = sec.title, slots = slots,
                parentId = sec.parentId }
        end
    end
    -- What is drawn, not what is active: a parent with no callouts of its own whose children all
    -- fail their When is in the order and yields no section, and a "whenActive" pad hides for it.
    plan.hasActive = #plan.sections > 0
    if t0 then Perf.Note("bakeSurface", debugprofilestop() - t0) end
    return plan
end

-- The shipped callouts in the seed table's order (each top-level set's own, then its children's,
-- depth first), each name once: what test mode's placeholders wear. Only the sets this client seeds
-- (BI.Seeded, TS-5): WoW Forever ships no Arena set, so its placeholders wear none of its callouts.
-- Read only; built once.
local samples
local function testSamples()
    if samples then return samples end
    samples = {}
    local BI, seen = NS.BuiltIns or {}, {}
    local function walk(id)
        local g = BI.groups and BI.groups[id]
        if type(g) ~= "table" then return end
        for _, cid in ipairs(g.callouts or {}) do
            local c = BI.callouts[cid]
            if c and c.name and not seen[c.name] then
                seen[c.name] = true
                samples[#samples + 1] = c
            end
        end
        for _, child in ipairs(g.children or {}) do walk(child) end
    end
    for _, id in ipairs(BI.Seeded and BI.Seeded() or BI.order or {}) do walk(id) end
    return samples
end

-- Test group 4's faces (TS-1, 2026-12-14 test/sim re-look): the Raid marks set (the eight markers'
-- own art, untinted, then Clear mark's eraser) and the Pings set's four glyphs, which the seed walk
-- never reaches inside 40 placeholders. Taken by id, not through the walk's name dedupe (Pings'
-- Attack shares its name with the battleground callouts'), and only where this client seeds them.
-- The World markers set (R8-QC1) wears the Raid marks' eight arts, so a face already worn is not worn
-- again: it adds only its Clear all broom, after the Pings faces, and group 4's 16 placeholders still
-- hold every face.
S.TEST_FACES_GROUP = 4
local FACE_SETS = { "bi.marks", "bi.pings", "bi.wmarks" }
local faces
local function testFaces()
    if faces then return faces end
    faces = {}
    local BI, worn = NS.BuiltIns or {}, {}
    for _, id in ipairs(FACE_SETS) do
        local g = BI.groups and BI.groups[id]
        if type(g) == "table" and (not BI.Ships or BI.Ships(id)) then
            for _, cid in ipairs(g.callouts or {}) do
                local c = BI.callouts[cid]
                local face = c and c.icon or cid
                if not worn[face] then
                    worn[face] = true
                    faces[#faces + 1] = c
                end
            end
        end
    end
    return faces
end

-- The callouts test group s wears: group 4 the faces first, then the seed walk on from where group 3
-- ended; every other group the next of the seed walk.
local function testWears(s)
    local pool, first = testSamples(), 0
    for k = 1, s - 1 do first = first + S.TEST_COUNTS[k] end
    local out = {}
    if s == S.TEST_FACES_GROUP then
        for _, c in ipairs(testFaces()) do out[#out + 1] = c end
    end
    local j = first
    while #out < S.TEST_COUNTS[s] and pool[j + 1] do
        j = j + 1
        out[#out + 1] = pool[j]
    end
    return out
end

-- Test mode's placeholder slots for group s: they carry no line and send nothing. Each wears the
-- next shipped callout's name and icon (group 1 the first four, group 2 the next eight, and so on;
-- group 4 the Raid marks and Pings faces first, testWears); past the seed table's end, "Callout N"
-- with no icon. No channel (`concrete`, TS-2): a placeholder has no line, so no tooltip row or lock
-- reads one.
local function testSlots(surfaceId, s)
    local wears = testWears(s)
    local slots = {}
    for i = 1, S.TEST_COUNTS[s] do
        local c = wears[i]
        slots[i] = { calloutId = ("test.%d.%d"):format(s, i), surfaceId = surfaceId,
            name = c and c.name or L["Callout %d"]:format(i), icon = c and c.icon, iconColor = c and c.iconColor,
            reason = "testMode" }
        slots[i].echo = NS.Preview.TestEcho(slots[i].name)
    end
    return slots
end

--- Test mode's plan: placeholder buttons that send nothing (spec §10.4), in four groups.
function S.TestPlan(surfaceId)
    local sections = {}
    for s = 1, #S.TEST_COUNTS do
        local icon, color = testGlyph(s)
        sections[s] = { groupId = "test." .. s, title = L["Test group %d"]:format(s), icon = icon, iconColor = color,
            slots = testSlots(surfaceId, s) }
    end
    return { surfaceId = surfaceId, snapshot = {}, order = {}, sections = sections, lockdownChip = false,
        hasActive = true, test = true }
end

-- What Auto's icon fit reads off a dial (Dial_Layout.AutoCap, dial polish): its radius, Icon offset,
-- icon size (0 or unset: automatic, Dial_Layout.ResolveIconSize), Slice spacing and Hub size.
local function dialFit(dial)
    local icon, slice = type(dial.icon) == "table" and dial.icon or {}, type(dial.slice) == "table" and dial.slice or {}
    local hub = type(dial.hub) == "table" and tonumber(dial.hub.size) or nil
    local gap = slice.gap or 0
    return { radius = dial.radius, iconOffset = dial.iconOffset, gap = gap, hub = hub,
        iconSize = NS.DialLayout.ResolveIconSize(icon.size, dial.radius, hub, dial.slices, gap) }
end

--- Test mode's dial plan: placeholder groups and wedges that send nothing, laid out as the dial's own
--- (spec §11.4: test mode shows dial 1 open).
function S.TestDialPlan(surfaceId, dial)
    dial = type(dial) == "table" and dial or {}
    local groups = {}
    for s = 1, #S.TEST_COUNTS do
        local icon, color = testGlyph(s)
        groups[s] = { id = "test." .. s, title = L["Test group %d"]:format(s), icon = icon, iconColor = color,
            slots = testSlots(surfaceId, s) }
    end
    local rings, open = NS.DialLayout.Rings(groups, { mode = dial.mode, slices = dial.slices, title = dial.name,
        fit = dialFit(dial) })
    return { kind = "dial", surfaceId = surfaceId, snapshot = {}, order = {}, rings = rings, openRing = open,
        radius = NS.DialLayout.ClampRadius(dial.radius), lockdownChip = false, hasActive = true, test = true }
end

--- A "Preview as…" plan (spec §13.3): drawn like test mode (always shown, the header says so) but from
--- the groups the previewed snapshot resolves to. Every slot keeps its line for the tooltip and is
--- disarmed by the pad, so a previewed button sends nothing; its click prints its `echo` (QC-07,
--- NS.Preview.SlotEcho: the line with missing tokens mocked, or why it sends nothing). A slot that
--- picked one of several wordings (QC-1) echoes that wording, the one it baked, and carries `echoFresh`
--- (TS-3): each click echoes a fresh pick, never the last, as a live press re-picks
--- (Variants.PreviewChoose, a memory apart from the live picks).
function S.MarkPreview(plan, key)
    plan.test, plan.preview = true, key
    local V = NS.Variants
    S.EachSlot(plan, function(slot)
        slot.preview = true
        local stored = NS.Library.Callout(slot.calloutId)
        local callout = stored
        if callout and slot.wording then callout = V.With(callout, slot.wording) end
        slot.echo = NS.Preview.SlotEcho(slot, callout, plan.snapshot)
        if stored and (slot.wordings or 0) >= 2 then
            local from
            for i, s in ipairs(V.List(stored)) do
                if s == slot.wording then from = i break end
            end
            slot.echoFresh = function()
                return NS.Preview.SlotEcho(slot, (V.PreviewChoose(slot.calloutId, stored, from)), plan.snapshot)
            end
        end
    end)
    return plan
end

--- Every slot of a pad's plan (its sections) or a dial's (its rings' callout items).
function S.EachSlot(plan, fn)
    for _, sec in ipairs(plan.sections or {}) do
        for _, slot in ipairs(sec.slots) do fn(slot) end
    end
    for _, ring in ipairs(plan.rings or {}) do
        for _, item in ipairs(ring.items) do
            if item.slot then fn(item.slot) end
        end
    end
end

--- One dial's plan (spec §11): its active groups in its order (D6), a group's children as nodes
--- (each one that shows, childShown) after its own callouts, each slot baked, then the rings
--- (Dial_Layout.Rings, Categories or Flat, a lone group opened into, pages).
--- @param dial table profile.dials[surfaceId]
--- @return table plan
function S.BuildDialPlan(surfaceId, dial, snap, deps)
    -- deps.unmeasured: an editor's look at a plan (settings/Dials.lua), not a surface's bake.
    local t0 = Perf.on and not deps.unmeasured and debugprofilestop()
    dial = type(dial) == "table" and dial or {}
    local active, order = resolve(dial.groups, snap, deps)
    local opts = { soloFallback = deps.soloFallback, ctx = deps.ctx }
    local plan = { kind = "dial", surfaceId = surfaceId, snapshot = snap, order = order, active = active,
        radius = NS.DialLayout.ClampRadius(dial.radius), lockdownChip = false, hasActive = false }
    local function slotsOf(ids)
        local out = {}
        for _, cid in ipairs(ids or {}) do
            local slot = S.Slot(cid, deps.callout(cid), snap, opts)
            slot.surfaceId = surfaceId
            if S.SlotLockdown(slot) then plan.lockdownChip = true end
            out[#out + 1] = slot
        end
        return out
    end
    local nest = { children = deps.children, active = active, groups = deps.groups }
    local groups = {}
    for _, gid in ipairs(order) do
        local g = deps.group(gid)
        local entry = { id = gid, title = g.name, icon = g.icon, iconColor = g.iconColor }
        local kids = childrenOf(gid, g, nest)
        if #kids > 0 then
            entry.children = {}
            for _, child in ipairs(kids) do
                local c = childShown(child, nest) and deps.group(child)
                if c then
                    entry.children[#entry.children + 1] = { id = child, title = c.name, icon = c.icon,
                        iconColor = c.iconColor, slots = slotsOf(c.callouts) }
                end
            end
            if #(g.callouts or {}) > 0 then entry.slots = slotsOf(g.callouts) end
        else
            entry.slots = slotsOf(g.callouts)
        end
        groups[#groups + 1] = entry
    end
    plan.rings, plan.openRing = NS.DialLayout.Rings(groups, { mode = dial.mode, slices = dial.slices, title = dial.name,
        fit = dialFit(dial) })
    -- As a pad's: what is drawn (a ring), not what is active.
    plan.hasActive = #plan.rings > 0
    if t0 then Perf.Note("bakeSurface", debugprofilestop() - t0) end
    return plan
end

-- The answer for a surface with no plan yet.
local function unbuiltLines(id)
    local p = NS.db and NS.db.profile
    if p and p.dials[id] then return { L["This dial has not been built yet."] } end
    return { L["This pad has not been built yet."] }
end

-- A group's name as the why lines show it.
local function whyName(gid)
    local g = NS.Library.Group(gid)
    return g and g.name or gid
end

-- Every distinct lock on the plan's slots, sorted, as its tooltip line, appended to `out`.
local function lockLines(plan, out)
    local locks, seen = {}, {}
    S.EachSlot(plan, function(slot)
        if slot.lock and not seen[slot.lock] then
            seen[slot.lock] = true
            locks[#locks + 1] = slot.lock
        end
    end)
    table.sort(locks)
    for _, lock in ipairs(locks) do out[#out + 1] = NS.PadRender.LOCK_TEXT[lock] or tostring(lock) end
end

--- "Why is this showing?" for one pad or dial (spec §13.3): the groups it shows, in priority order,
--- each with the When rows that matched (Resolver.Explain), then every lock in effect on its slots.
--- Read from the last plan, so in combat it explains what is on screen.
--- @return string[]
function S.WhyLines(id)
    local plan = S.Plans()[id] or S.DialPlans()[id]
    if not plan then return unbuiltLines(id) end
    if plan.test and not plan.preview then
        if plan.kind == "dial" then return { L["Test mode: placeholder wedges that send nothing."] } end
        return { L["Test mode: placeholder buttons that send nothing."] }
    end
    if plan.editGroup then
        local out = { L["Editing: %s"]:format(whyName(plan.editGroup)),
            L["Shown alone while you edit it in the settings. Nothing on it sends."] }
        lockLines(plan, out)
        return out
    end
    local out = {}
    if plan.preview then out[1] = L["Preview as: %s"]:format(NS.Preview.Label(plan.preview)) end
    if #plan.order == 0 then out[#out + 1] = L["No group matches this situation."] end
    for _, gid in ipairs(plan.order) do
        out[#out + 1] = NS.Resolver.Explain(whyName(gid), plan.active and plan.active[gid])
    end
    lockLines(plan, out)
    return out
end

-- ── the edge: one rebuild request, queued in combat (spec §9.1, §18) ────────────────────────

local State = NS.State
local TAG = "Pad"

-- The enabled pads, or dials, in their order.
local function enabledIds(kind)
    local p = NS.db and NS.db.profile
    local out = {}
    if not p then return out end
    local set = kind == "pad" and p.pads or p.dials
    for _, id in ipairs(kind == "pad" and p.padOrder or p.dialOrder) do
        local s = set[id]
        if type(s) == "table" and s.enabled ~= false then out[#out + 1] = id end
    end
    return out
end

local function staleSet()
    State.surfaceStale = State.surfaceStale or {}
    return State.surfaceStale
end

function S.Plans()
    return State.surfacePlans or {}
end

function S.DialPlans()
    return State.dialPlans or {}
end

-- What this rebuild bakes under: the snapshot, its deps, and which of the edit preview, Preview as and
-- test mode holds. The edit preview sits over Preview as and test mode, and bakes under its group's own
-- situation (Preview.EditSnapshot, the preset the selector window shows). `n` counts the plans settled.
local function rebuildContext()
    local preview = NS.Preview.PreviewSnapshot()
    local edit = NS.Preview.EditGroup()
    if edit and not NS.Library.Group(edit) then edit = nil end
    local snap = (edit and NS.Preview.EditSnapshot()) or preview or NS.Situation.Current()
    local deps = S.Deps(snap)
    -- A preview's plan is drawn, never sent: its {me} is the sample "you" (Preview.PreviewContext,
    -- LibKa0s#138). Plain test mode bakes nothing, and a live plan keeps the real name.
    if edit or preview then deps.ctx = NS.Preview.PreviewContext(snap) end
    deps.only = edit
    return { preview = preview, edit = edit, snap = snap, deps = deps, n = 0,
        test = not edit and preview == nil and NS.Preview.IsTestMode() }
end

-- One built plan, marked as the edit preview's or Preview as's when one holds, counted, and announced
-- (ACTIVE_GROUPS_CHANGED) when its group order moved.
local function settle(ctx, id, plan)
    if ctx.edit then
        S.MarkPreview(plan, NS.Preview.EDIT)
        plan.editGroup = ctx.edit
    elseif ctx.preview then
        S.MarkPreview(plan, NS.Preview.PreviewAs())
    end
    ctx.n = ctx.n + 1
    local sig = table.concat(plan.order, ",")
    if sig ~= State.surfaceOrder[id] then
        State.surfaceOrder[id] = sig
        NS.addon:SendMessage(NS.MSG.ACTIVE_GROUPS_CHANGED, id)
    end
    return plan
end

-- Every enabled pad's and dial's plan, test mode's placeholders while it holds.
local function buildPlans(ctx, p)
    local plans, dialPlans = {}, {}
    for _, id in ipairs(enabledIds("pad")) do
        plans[id] = settle(ctx, id, ctx.test and S.TestPlan(id) or S.BuildPlan(id, p.pads[id], ctx.snap, ctx.deps))
    end
    for _, id in ipairs(enabledIds("dial")) do
        dialPlans[id] = settle(ctx, id, ctx.test and S.TestDialPlan(id, p.dials[id])
            or S.BuildDialPlan(id, p.dials[id], ctx.snap, ctx.deps))
    end
    return plans, dialPlans
end

-- What each enabled surface of `kind` shows, to the debug log under `tag` when it changed (DC-12). Joins
-- nothing with logging off.
local function logShows(kind, tag, plans)
    if not NS.DebugEnabled() then return end
    for _, id in ipairs(enabledIds(kind)) do
        local plan = plans[id]
        if plan then
            local shows = #plan.order > 0 and table.concat(plan.order, ",") or "nothing"
            local key = "shows." .. id
            NS.DebugChanged(key, tag, "%s shows %s", id, shows)
        end
    end
end

-- ── what a surface was last drawn from ───────────────────────────────────────────────────────
--
-- A surface's print is its plan (the snapshot it baked under included) and its own settings, written
-- out in one string. The stepped rebuild (below) keeps a pad or the dials whose print did not move,
-- so a library write to a group no surface shows rebuilds nothing. Keys are written in `pairs` order
-- and a table met twice as "@": two builds of the same plan, made by the same code in the same order,
-- write the same string, and two plans that differ never do (each string carries its length). A print
-- that differs where the drawing would not only costs a redraw. A function, a frame or a thread is
-- written as its type alone, so the keep is never taken on a print that could hide a change: the
-- reasons whose inputs reach past the plan and the surface's own settings (a Master controls write,
-- a pad's or a dial's settings, a bulk library act, a skin, the profile, test mode) force the whole
-- rebuild (S.SELECTIVE).

-- A slot of a callout with several wordings (QC-1) bakes a wording picked at random, and its press
-- picks again (S.Slot's rebake), so the wording it armed is not what it draws from: its print is the
-- callout as stored in place of the baked wording's fields.
local VARIED = { wording = true, line = true, actions = true, skipped = true, selfText = true }

local function writeOut(v, out, seen)
    local t = type(v)
    if t == "table" then
        if seen[v] then
            out[#out + 1] = "@"
            return
        end
        seen[v] = true
        local varied = v.wordings ~= nil and v.calloutId ~= nil
        if varied then
            out[#out + 1] = "~"
            writeOut(NS.Library.Callout(v.calloutId), out, seen)
        end
        out[#out + 1] = "{"
        for k, x in pairs(v) do
            if not (varied and VARIED[k]) then
                out[#out + 1] = type(k) == "string" and k or tostring(k)
                out[#out + 1] = "="
                writeOut(x, out, seen)
                out[#out + 1] = ";"
            end
        end
        out[#out + 1] = "}"
    elseif t == "string" then
        out[#out + 1] = "'"
        out[#out + 1] = v
        out[#out + 1] = "'"
        out[#out + 1] = #v
    elseif t == "number" or t == "boolean" or t == "nil" then
        out[#out + 1] = tostring(v)
    else
        out[#out + 1] = t
    end
end

--- One surface's print: its plan, its settings and anything else that places it (a dial's place).
--- @return string
function S.Print(plan, settings, extra)
    local out, seen = {}, {}
    writeOut(plan, out, seen)
    out[#out + 1] = "|"
    writeOut(settings, out, seen)
    out[#out + 1] = "|"
    writeOut(extra, out, seen)
    return table.concat(out)
end

local function prints()
    State.surfacePrints = State.surfacePrints or {}
    return State.surfacePrints
end

-- A dial's place in the dial order (Dial.Sync's index), part of its print.
local function dialPlace(p, id)
    for index, d in ipairs(p.dialOrder or {}) do
        if d == id then return index end
    end
    return 0
end

--- Rebuild every enabled pad and dial from the current snapshot, and re-bind the dials' keys, all in
--- this frame. Out of combat (RunOrQueue's caller). A stepped rebuild still waiting is superseded:
--- this one leaves nothing for it to do. Every print is written, so the next stepped rebuild keeps
--- what did not move.
--- @return number surfaces rebuilt
function S.ApplyAll(reason)
    if NS.IsStoodDown() or not State.situation then return 0 end
    S.CancelRun()
    local ctx = rebuildContext()
    local p = NS.db.profile
    State.surfaceOrder = State.surfaceOrder or {}
    local plans, dialPlans = buildPlans(ctx, p)
    State.surfacePlans, State.dialPlans = plans, dialPlans
    local stale = staleSet()
    for id in pairs(stale) do stale[id] = nil end
    local fp = prints()
    for id in pairs(fp) do fp[id] = nil end
    NS.Pad.Sync(plans)
    NS.Dial.Sync(dialPlans, p.dialOrder)
    for id, plan in pairs(plans) do fp["pad:" .. id] = S.Print(plan, p.pads[id]) end
    for id, plan in pairs(dialPlans) do fp["dial:" .. id] = S.Print(plan, p.dials[id], dialPlace(p, id)) end
    for _, id in ipairs(enabledIds("pad")) do NS.addon:SendMessage(NS.MSG.SURFACE_REBUILT, id, false) end
    for _, id in ipairs(enabledIds("dial")) do NS.addon:SendMessage(NS.MSG.SURFACE_REBUILT, id, false) end
    NS.Debug(TAG, "rebuilt %s surface(s) (%s)", ctx.n, reason)
    logShows("pad", TAG, plans)
    logShows("dial", "Dial", dialPlans)
    return ctx.n
end

-- ── the stepped rebuild (Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS, QC-PL-1) ──────
--
-- Request no longer rebuilds in the caller's frame. It files the work and a LibKa0s-Stepper-1.0
-- stepper takes it one surface a frame, starting the frame after: each pad, in the pad order, then
-- the dials (one step, Dial.Sync's place order and its test-mode open being one act). A step builds
-- its surface's plan from the snapshot as it is then and draws it, unless its print (above) is the
-- one it was last drawn from and the reasons it serves all leave the inputs to the plan and the
-- surface's own settings (SELECTIVE): then the surface is kept as it is and the step goes on to the
-- next. So:
--   * the first build after a loading screen (0.1 s after PLAYER_ENTERING_WORLD, the situation's
--     coalesce) is spread over a frame per surface, pads first, and never runs in that frame;
--   * the combat-end queue's entry only files the run, so the drain rebuilds nothing in the
--     PLAYER_REGEN_ENABLED frame, and the steps start on a later one;
--   * a burst of library writes in one frame is one run (a run already filed takes the request in);
--     a request while a run is under way files every surface again, so each is drawn from the
--     newest state, and those already drawn and unmoved are kept.
-- Combat that starts under a run ends it: what it had not drawn shows its stale hint and goes back
-- to the combat-end queue. The stand-down cancels it. Without the library's stepper (a stripped
-- load), the run is taken in the caller's frame, as before.

local Stepper = LibStub and LibStub("LibKa0s-Stepper-1.0", true)

-- The reasons whose inputs are the plan and the surface's own settings alone, so an unmoved print
-- may keep a surface. Every other reason redraws them all.
S.SELECTIVE = { library = true, situation = true }

local run       -- { queue = { key... }, queued = { key = true }, force, reasons = { ... }, n, kept }
local stepper

local DIALS = "dials"

-- Every enabled pad, in the pad order, then the dials: what a run has left, filed again.
local function fileAll(r)
    r.queue, r.queued = {}, {}
    for _, id in ipairs(enabledIds("pad")) do
        r.queue[#r.queue + 1] = id
        r.queued[id] = true
    end
    r.queue[#r.queue + 1] = DIALS
    r.queued[DIALS] = true
end

-- A pad no longer enabled is taken off screen, its plan and print forgotten.
local function prunePads()
    local want = {}
    for _, id in ipairs(enabledIds("pad")) do want[id] = true end
    local plans, fp = State.surfacePlans or {}, prints()
    for _, id in ipairs(NS.Pad.Ids()) do
        if not want[id] then
            NS.Pad.Release(id)
            plans[id], fp["pad:" .. id] = nil, nil
        end
    end
    for id in pairs(plans) do
        if not want[id] then plans[id], fp["pad:" .. id] = nil, nil end
    end
end

local function rebuilt(id)
    NS.addon:SendMessage(NS.MSG.SURFACE_REBUILT, id, false)
end

-- One pad: drawn, or kept when its print held. Answers whether it was drawn.
local function stepPad(r, p, id)
    local pad = p.pads[id]
    if type(pad) ~= "table" or pad.enabled == false then return false end
    local ctx = rebuildContext()
    local plan = settle(ctx, id, ctx.test and S.TestPlan(id) or S.BuildPlan(id, pad, ctx.snap, ctx.deps))
    local fp, key = prints(), "pad:" .. id
    local print_ = S.Print(plan, pad)
    State.surfacePlans = State.surfacePlans or {}
    local plans, stale = State.surfacePlans, staleSet()
    if not r.force and fp[key] == print_ and plans[id] and not stale[id] then
        r.kept = r.kept + 1
        return false
    end
    -- A pad's first draw makes its frames: those are made a step of their own first, a few at a time
    -- (Pad.Warm), so no one frame pays for them all.
    if NS.Pad.Warm(id, plan) > 0 then
        table.insert(r.queue, 1, id)
        r.queued[id] = true
        r.warmed = r.warmed + 1
        return true
    end
    stale[id] = nil
    plans[id] = plan
    NS.Pad.Apply(id, plan)
    NS.Pad.SetStale(id, false)
    fp[key] = print_
    r.n = r.n + 1
    rebuilt(id)
    return true
end

--- Forget the prints of the dials `old` had and `plans` no longer does. @return boolean any forgotten
local function dropGoneDials(old, plans, fp)
    local gone = false
    for id in pairs(old) do
        if not plans[id] then
            fp["dial:" .. id] = nil
            gone = true
        end
    end
    return gone
end

--- A dial's first draw makes its frames: a step of their own first, a few at a time (Dial.Warm).
--- When one still has frames to make, the drawn dials' prints are forgotten and the dials step is
--- queued again at the front. @return boolean true when the step was put back for warming
local function warmDials(r, p, drawn, plans, fp)
    for _, id in ipairs(drawn) do
        if NS.Dial.Warm(dialPlace(p, id), id, plans[id]) > 0 then
            for _, back in ipairs(drawn) do fp["dial:" .. back] = nil end
            table.insert(r.queue, 1, DIALS)
            r.queued[DIALS] = true
            r.warmed = r.warmed + 1
            return true
        end
    end
    return false
end

-- The dials, in one step: each kept whose print held, the rest drawn. Answers whether any was drawn
-- or released.
local function stepDials(r, p)
    local ctx = rebuildContext()
    local old, fp, stale = State.dialPlans or {}, prints(), staleSet()
    local plans, keep, drawn, moved = {}, {}, {}, false
    for _, id in ipairs(enabledIds("dial")) do
        local plan = settle(ctx, id, ctx.test and S.TestDialPlan(id, p.dials[id])
            or S.BuildDialPlan(id, p.dials[id], ctx.snap, ctx.deps))
        local key = "dial:" .. id
        local print_ = S.Print(plan, p.dials[id], dialPlace(p, id))
        if not r.force and fp[key] == print_ and old[id] and not stale[id] then
            plans[id], keep[id] = old[id], true
            r.kept = r.kept + 1
        else
            plans[id], fp[key], stale[id] = plan, print_, nil
            drawn[#drawn + 1] = id
            moved = true
        end
    end
    if dropGoneDials(old, plans, fp) then moved = true end
    if not moved then
        State.dialPlans = plans
        return false
    end
    if warmDials(r, p, drawn, plans, fp) then return true end
    State.dialPlans = plans
    NS.Dial.Sync(plans, p.dialOrder, keep)
    for _, id in ipairs(drawn) do
        NS.Dial.SetStale(id, false)
        r.n = r.n + 1
        rebuilt(id)
    end
    return true
end

-- Combat came while a run was filed: what it had not drawn shows its stale hint and waits for the
-- end of combat, as a request made in combat does.
local function holdForCombat(r)
    local reasons = table.concat(r.reasons, ",")
    run = nil
    S.Request(reasons)
end

local function finish(r)
    run = nil
    if not NS.DebugEnabled() then return end
    local reasons = table.concat(r.reasons, ",")
    if r.n > 0 then
        NS.Debug(TAG, "rebuilt %s surface(s), kept %s, %s warm step(s) (%s)", r.n, r.kept, r.warmed, reasons)
    else
        -- nothing was drawn: said once until the count or the cause changes
        NS.DebugChanged("rebuild.idle", TAG, "rebuilt no surface, kept %s (%s)", r.kept, reasons)
    end
    logShows("pad", TAG, S.Plans())
    logShows("dial", "Dial", S.DialPlans())
end

-- One step: the next surface in the queue planned, then kept, warmed or drawn. Answers true when the
-- run is done.
local function step()
    local r = run
    if not r then return true end
    if NS.IsStoodDown() or not State.situation then
        run = nil
        return true
    end
    if NS.Compat.InCombat() then
        holdForCombat(r)
        return true
    end
    local p = NS.db.profile
    State.surfaceOrder = State.surfaceOrder or {}
    if not r.pruned then
        r.pruned = true
        prunePads()
    end
    local key = table.remove(r.queue, 1)
    if key then
        r.queued[key] = nil
        if key == DIALS then stepDials(r, p) else stepPad(r, p, key) end
    end
    if #r.queue > 0 then return false end
    finish(r)
    return true
end
S.Step = step

local function getStepper()
    if stepper or not (Stepper and Stepper.New) then return stepper end
    stepper = Stepper:New({ name = "QuickComms surfaces", step = step, combat = "run",
        debug = function(tag, line) NS.Debug(tag, "%s", line) end })
    return stepper
end

--- File a stepped rebuild for `reason` (out of combat): every enabled surface, the first step on a
--- later frame. A run already filed takes the request in. Answers true.
function S.Schedule(reason)
    local r = run
    if not r then
        r = { force = false, reasons = {}, n = 0, kept = 0, warmed = 0 }
        run = r
    end
    r.reasons[#r.reasons + 1] = tostring(reason)
    r.force = r.force or not S.SELECTIVE[reason]
    -- The run's next step prunes again: a pad disabled, deleted or left by a profile switch since
    -- the run's first step is in no queue, so only the prune releases it (PL-R-QuickComms review).
    r.pruned = false
    fileAll(r)
    local st = getStepper()
    if not (st and st:Start()) then
        -- No stepper (a stripped load) or no timer: the run in this frame.
        while not step() do end
    end
    return true
end

--- Take every step a filed run has left, in this frame (a caller that needs the surfaces drawn now).
--- @return boolean ran (false: nothing was filed)
function S.Flush()
    if not run then return false end
    if stepper then stepper:Cancel() end
    while not step() do end
    return true
end

--- Whether a stepped rebuild is filed or under way.
function S.Pending()
    return run ~= nil
end

--- Forget a filed run (the stand-down; a rebuild of everything in one frame supersedes it).
function S.CancelRun()
    run = nil
    if stepper then stepper:Cancel() end
end

--- The stepper's counts for diagnostics: steps, ms, largest, over, runs (Stepper's Stats), or nil.
function S.RunStats()
    return stepper and stepper:Stats() or nil
end

--- Ask for a rebuild: a stepped one from the next frame, or at the end of combat with the stale hint
--- showing meanwhile. On the edge into combat (Restrictions says combat while InCombatLockdown() does
--- not yet) the rebuild is built in this frame: the next frame is in lockdown, where a filed run would
--- be held to combat's end, and a mode the edge ended would keep its disarmed plan for the fight
--- (docs/test-sim/2026-12-26 TS-1; SendEngine's own edge rule for its rebakes is the same shape).
--- Nothing is built before the first situation read, or while stood down.
--- @return boolean filed (false: held for combat, or nothing to build)
function S.Request(reason)
    if NS.IsStoodDown() or not State.situation then return false end
    local build = S.Schedule
    -- State.combatEdge is R.InCombat()'s own edge flag, read first so a frame out of combat asks the
    -- client nothing (R.InCombat() falls through to InCombatLockdown() while the flag is nil).
    if State.combatEdge == true and not NS.Compat.InCombat() then build = S.ApplyAll end
    if NS.SendEngine.RunOrQueue("surfaces", function() build(reason) end) then return true end
    local stale = staleSet()
    local function mark(ids, setStale)
        for _, id in ipairs(ids) do
            if not stale[id] then
                stale[id] = true
                setStale(id, true)
                NS.addon:SendMessage(NS.MSG.SURFACE_REBUILT, id, true)
            end
        end
    end
    mark(NS.Pad.Ids(), NS.Pad.SetStale)
    mark(NS.Dial.Ids(), NS.Dial.SetStale)
    NS.Debug(TAG, "rebuild held for combat (%s)", reason)
    return false
end

--- Re-read every slot's lock (spec §8.4), the lockdown chip and the pads' fade. Insecure: runs in combat.
function S.RefreshLocks()
    local plans, dialPlans = State.surfacePlans, State.dialPlans
    if not (plans or dialPlans) then return end
    NS.Situation.Restamp()
    local snap = NS.Situation.Current()
    local showChip = NS.Setting("behavior.lockdownChip") ~= false
    local function relock(plan)
        if plan.test then return false end
        plan.lockdownChip = false
        S.EachSlot(plan, function(slot)
            if slot.actions then
                for _, a in ipairs(slot.actions) do
                    if a.concrete then a.lock = NS.Channels.LockState(a.concrete, snap) end
                end
                slotLocks(slot)
            elseif slot.concrete then
                slot.lock = NS.Channels.LockState(slot.concrete, snap)
            end
            if S.SlotLockdown(slot) then plan.lockdownChip = true end
        end)
        return true
    end
    for id, plan in pairs(plans or {}) do
        if relock(plan) then NS.Pad.RefreshLocks(id, plan.lockdownChip and showChip) end
        NS.Pad.ApplyAlpha(id)
    end
    for id, plan in pairs(dialPlans or {}) do
        if relock(plan) then NS.Dial.RefreshLocks(id, plan.lockdownChip and showChip) end
    end
end

--- Master controls' Reset position (spec §10.4): every pad and every dial back to its default place.
function S.ResetPositions()
    NS.Pad.ResetPositions(true)
    NS.Dial.ResetPositions()
    NS.Print(L["Pad and dial positions reset."])
end

-- The combat-end drain filed a run: each surface's hint clears as its step draws it. With no run
-- (nothing was held), every hint clears now.
local function onDrained()
    local stale = State.surfaceStale
    if not stale or run then return end
    for id in pairs(stale) do
        stale[id] = nil
        NS.Pad.SetStale(id, false)
        NS.Dial.SetStale(id, false)
    end
end

local function onProfileChanged()
    NS.SendEngine.Drop("profile", { "surfaces", "positions", "dialPositions" })
    State.surfaceOrder, State.surfacePrints = nil, nil
    S.Request("profile")
end

local HANDLERS = {
    { NS.MSG.SITUATION_CHANGED, function() S.Request("situation") end },
    -- A callout or group write may keep the surfaces whose plan did not move; a pad's or a dial's own
    -- settings, and a bulk act (no kind: a page's Defaults among them), redraw them all.
    { NS.MSG.LIBRARY_CHANGED, function(_, kind)
        S.Request((kind == "callout" or kind == "group") and "library" or "librarySurface")
    end },
    { NS.MSG.TEST_MODE_CHANGED, function() S.Request("testMode") end },
    { NS.MSG.PROFILE_CHANGED, onProfileChanged },
    { NS.MSG.RESTRICTION_CHANGED, function() S.RefreshLocks() end },
    { NS.MSG.COMBAT_QUEUE_DRAINED, onDrained },
}

-- Its own target (core/Bus.lua); one target holds several different messages.
local receiver
local function listen()
    receiver = receiver or NS.Bus:NewTarget()
    if not receiver then return end
    for _, h in ipairs(HANDLERS) do receiver:RegisterMessage(h[1], h[2]) end
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    S.CancelRun()
    State.surfacePlans, State.dialPlans, State.surfaceOrder, State.surfaceStale = nil, nil, nil, nil
    State.surfacePrints = nil
    NS.SendEngine.Teardown(function()
        NS.Pad.HideAll()
        NS.Dial.HideAll()
    end)
    if receiver and not NS.Bus.tracked then
        for _, h in ipairs(HANDLERS) do receiver:UnregisterMessage(h[1]) end
    end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
    S.Request("standUp")
end
