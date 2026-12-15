local _, NS = ...
-- defaults/BuiltIns.lua — the shipped callout sets (spec §12): the seed table and the helpers the
-- data files use. Seed data, not registry members (architecture-§5): Library gives each profile
-- these sets once as ordinary user groups and callouts (2026-10-18-builtins-as-groups-design.md),
-- each keeping its shipped id as its `origin`, so a shipped id is stable once shipped.

NS.BuiltIns = NS.BuiltIns or { groups = {}, callouts = {}, order = {}, SNAPSHOTS = {} }
local BI = NS.BuiltIns

-- The tints a shipped glyph takes, one per meaning (B7, groups polish): red for attack, a kill or
-- danger, green for life, all-clear and safety, blue for water, mana and defense, gold for a reward,
-- lust or a win, orange for an alarm or something incoming, purple for crowd control and magic, cyan
-- for moving and positioning, white for the neutral; yellow and sky are the owner's own picks (2026-10-23), amber too (2026-11-14). Every shipped glyph takes one, and no set is
-- white only (tests/test_builtins.lua). A battleground location themed by a faction takes its color
-- (owner, 2026-10-25): alliance, horde, and neutral for one that is neither in a faction-themed
-- battleground; brown (wood, earth, a horse) and stone are for what a location is made of. An action
-- under a location keeps its action's tint: Attack and Contest crimson, Defend and Hold cyan, so
-- neither reads as a faction.
BI.COLOR = { red = "ff4040", green = "40d040", blue = "4da6ff", gold = "ffd100", orange = "ff9933",
    purple = "b07cff", cyan = "40d8e0", white = "ffffff", crimson = "c41e3a", yellow = "fff468",
    sky = "3fc7eb", alliance = "2aa2ff", horde = "ff4040", neutral = "ffd100", brown = "b5793f",
    stone = "a0a0a0", amber = "ff7c0a" }

--- Declare a callout. `short` is appended to the group id: "bi.mplus" + "lust" -> "bi.mplus.lust".
--- `glyph` names its icon in the LibKa0s catalog (B7; library-stack-§8: a shipped mark, never one
--- drawn here) and `color` tints it ("rrggbb", where the color carries meaning). The catalog name is
--- kept as `glyph` for the integrity tests; seeding copies `icon` (its texture path) and `iconColor`.
--- Without the library the icon is nil, and so is the color, which only a glyph takes. `extra`
--- (optional) carries the callout's other actions (spec §2): `emote`, `ping`, `marker`,
--- `worldMarker` (R8-QC1) and `macro` (R8-QC2: macro lines the addon ships, owner ruling 2026-12-15),
--- each copied in as given (none is nil), and `variants` (R8-QC3: the further wordings beside `text`,
--- which stays wording 1; Variants.Valid's shape). `extra.texture` (QC-23) is a game texture path for the face in
--- place of a glyph (a raid target marker's own art), drawn untinted: no glyph and no color.
--- @return string id
function BI.Callout(groupId, short, name, text, channel, glyph, color, extra)
    local id = groupId .. "." .. short
    local icon = glyph and NS.Icon(glyph) or nil
    local c = { name = name, text = text, channel = channel, icon = icon, glyph = glyph,
        iconColor = icon and color or nil }
    if extra then
        c.emote, c.ping, c.marker, c.worldMarker = extra.emote, extra.ping, extra.marker, extra.worldMarker
        c.macro, c.variants = extra.macro, extra.variants
        if extra.texture then c.icon, c.glyph, c.iconColor = extra.texture, nil, nil end
    end
    BI.callouts[id] = c
    return id
end

--- Declare a group. Top-level groups (no parent) join BI.order in declaration order. `def.glyph`
--- names its icon in the catalog and `def.color` tints it, as a callout's do (BI.Callout): seeding
--- copies `icon` and `iconColor`, and `glyph` stays for the integrity tests. `def.placed = false`
--- makes a library set (QC-23, QuickComms#23 and #24): a fresh profile's pad and dial, a new pad or
--- dial and Restore place it as any set (QC-23b, owner ruling 2026-12-14), but a profile already
--- prepared gains it in the library only, by its schema step or by Prepare (BI.Placed).
function BI.Group(id, def)
    def.callouts = def.callouts or {}
    def.icon = def.glyph and NS.Icon(def.glyph) or nil
    def.iconColor = def.icon and def.color or nil
    def.color = nil
    BI.groups[id] = def
    if def.parent == nil then BI.order[#BI.order + 1] = id end
    return def
end

--- Whether this client seeds (and restores) shipped top-level set `id` (QFE-F3): not one of
--- NS.GameIds.SKIP_BUILTINS, and a battleground set only when NS.GameIds.BATTLEGROUND_SETS lists its
--- key (nil lists every one). Read at call time, since defaults/GameIds_Clients.lua loads after
--- these files. BI.order itself stays every set, so a profile copied from the other client keeps
--- each one it holds.
function BI.Ships(id)
    local G = NS.GameIds or {}
    if G.SKIP_BUILTINS and G.SKIP_BUILTINS[id] then return false end
    local bg = type(id) == "string" and id:match("^bi%.bg%.([^%.]+)$")
    if bg and G.BATTLEGROUND_SETS and not G.BATTLEGROUND_SETS[bg] then return false end
    return true
end

--- The When shipped group `id` is seeded and restored with on this client (QFE-C7): its entry in
--- NS.GameIds.BUILTIN_WHEN (WoW Forever's Dungeon set matches dungeons alone), else the one it
--- declares. Read at call time, as BI.Ships is. The caller copies it; the declaration never changes.
--- @return table|nil
function BI.WhenOf(id)
    local G = NS.GameIds or {}
    local override = G.BUILTIN_WHEN and G.BUILTIN_WHEN[id]
    if override then return override end
    local def = BI.groups[id]
    return def and def.when
end

--- Whether shipped top-level set `id`, seeded into a profile already prepared (a schema step, or
--- Prepare on a profile that has its surfaces), goes on its existing pads and dials: every set but a
--- library set (`placed = false`, BI.Group), which leaves the player's surfaces as they are.
function BI.Placed(id)
    local def = BI.groups[id]
    return not (def and def.placed == false)
end

--- Whether shipped top-level set `id` lives in the library alone (`libraryOnly = true`, BI.Group;
--- owner feedback round 8's sets, R8-QC2/QC3): seeding never puts it on a pad or dial, not on a fresh
--- profile's, a new pad's or dial's, nor Restore's; the player adds it to a surface. Implies `placed = false`.
function BI.LibraryOnly(id)
    local def = BI.groups[id]
    return def ~= nil and def.libraryOnly == true
end

--- The top-level sets this client seeds, in BI.order's order (BI.Ships).
--- @return string[]
function BI.Seeded()
    local out = {}
    for _, id in ipairs(BI.order) do
        if BI.Ships(id) then out[#out + 1] = id end
    end
    return out
end

--- Callouts from a list of { short, name, text, glyph[, color[, extra]] } rows, all on `channel`.
function BI.Callouts(groupId, channel, rows)
    local ids = {}
    for n, r in ipairs(rows) do ids[n] = BI.Callout(groupId, r[1], r[2], r[3], channel, r[4], r[5], r[6]) end
    return ids
end
