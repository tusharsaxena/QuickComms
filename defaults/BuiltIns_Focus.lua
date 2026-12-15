local _, NS = ...
-- defaults/BuiltIns_Focus.lua — the Focus and assist set (R8-QC2, owner feedback round 8): setting,
-- clearing, targeting and assisting the focus, and marking it, each a Macro action (QC-8) the addon
-- ships; Focus target and Mark focus skull say so to the group first ({target}, {skull} and {focus}
-- are QuickComms' tokens). Its When is dungeons (keys included, as the Dungeon set's), raids and
-- arenas; WoW Forever, which has neither keys nor arenas, seeds it with dungeons and raids alone
-- (NS.GameIds.BUILTIN_WHEN). Library-only (`libraryOnly = true`): seeding never puts it on a pad or
-- dial; it waits in the library (a stored profile's too, schema step 25). A shipped id is stable once
-- shipped.

local BI, L = NS.BuiltIns, NS.L
local C = BI.COLOR
local ID = "bi.focus"

-- Rows of { short, name, text (nil: no chat line), macro, glyph, color }.
local ROWS = {
    { "focus",  L["Focus target"],     L["Focusing {target}"],    "/focus",                  "ph:crosshair",     C.purple },
    { "clear",  L["Clear focus"],      nil,                       "/clearfocus",             "ph:x-circle",      C.white },
    { "target", L["Target focus"],     nil,                       "/target [@focus,exists]", "ph:target",        C.cyan },
    { "assist", L["Assist focus"],     nil,                       "/assist [@focus,exists]", "gi:on-target",     C.red },
    { "skull",  L["Mark focus skull"], L["Kill {skull} {focus}"], "/tm [@focus,exists] !8",  "gi:crossed-swords", C.red },
}

local callouts = {}
for n, r in ipairs(ROWS) do
    callouts[n] = BI.Callout(ID, r[1], r[2], r[3] or "", r[3] and "smartGroup" or "gameEmote", r[5], r[6],
        { macro = r[4] })
end

BI.Group(ID, {
    name = L["Focus and assist"], glyph = "ph:user-focus", color = C.purple,
    when = { content = { dungeon = true, mythicPlus = true, raid = true, arena = true } }, placed = false, libraryOnly = true,
    callouts = callouts,
})

BI.SNAPSHOTS[ID] = { content = "dungeon", group = "party", instanceGroup = false, lockdown = {} }
