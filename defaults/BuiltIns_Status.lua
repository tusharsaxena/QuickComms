local _, NS = ...
-- defaults/BuiltIns_Status.lua — the Loot and status set (R8-QC2, owner feedback round 8): a roll, a
-- tiebreak roll that says so first, and the player's own status toggles, each a Macro action (QC-8)
-- the addon ships. A button with no chat line is channel None with empty text. Always available (an
-- empty When) and library-only (`libraryOnly = true`): seeding never puts it on a pad or dial; it
-- waits in the library (a stored profile's too, schema step 25). A shipped id is stable once shipped.

local BI, L = NS.BuiltIns, NS.L
local C = BI.COLOR
local ID = "bi.status"

-- Rows of { short, name, text (nil: no chat line), macro, glyph, color }.
local ROWS = {
    { "roll",      L["Roll"],          nil,                 "/roll",       "gi:rolling-dices",           C.gold },
    { "tiebreak",  L["Tiebreak roll"], L["Tiebreak roll"],  "/roll 1000",  "ph:dice-six",                C.orange },
    { "afk",       L["AFK"],           nil,                 "/afk",        "gi:sleepy",                  C.blue },
    { "dnd",       L["DND"],           nil,                 "/dnd",        "ph:prohibit",                C.red },
    { "stopwatch", L["Stopwatch"],     nil,                 "/stopwatch",  "ph:clock-counter-clockwise", C.cyan },
}

local callouts = {}
for n, r in ipairs(ROWS) do
    callouts[n] = BI.Callout(ID, r[1], r[2], r[3] or "", r[3] and "smartGroup" or "gameEmote", r[5], r[6],
        { macro = r[4] })
end

BI.Group(ID, {
    name = L["Loot and status"], glyph = "ph:dice-five", color = C.gold,
    when = {}, placed = false, libraryOnly = true,
    callouts = callouts,
})

BI.SNAPSHOTS[ID] = { content = "openWorld", group = "party", instanceGroup = false, lockdown = {} }
