local _, NS = ...
-- defaults/BuiltIns_Lead.lua — the Leader tools set (R8-QC2, owner feedback round 8): the group
-- leader's chores as Macro actions (QC-8) the addon ships (owner ruling 2026-12-15: a shipped macro may
-- use /run; docs/ARCHITECTURE.md, Documented deviations, anti-pattern #20). A button with something to
-- say sends it on Smart lead (raid warning for the leader or an assistant, raid chat otherwise) before
-- its macro; one with no chat line is channel None with empty text, as the Raid marks set's are. A
-- library-only set (`libraryOnly = true`, BuiltIns.LibraryOnly): seeding never puts it on a pad or
-- dial, a fresh profile's included; it waits in the library (a stored profile's too, schema step 25).
-- /countdown, InitiateRolePoll, SetEveryoneIsAssistant and C_PartyInfo.ConvertToRaid are in WoW
-- Forever's globals list (the kit's client_globals_forever.lua removes none of them) but unverified in
-- game there: probes in docs/forever-probes.md. A shipped id is stable once shipped.

local BI, L = NS.BuiltIns, NS.L
local C = BI.COLOR
local ID = "bi.lead"

-- Rows of { short, name, text (nil: no chat line), macro, glyph, color }.
local ROWS = {
    { "ready",  L["Ready check"],     nil,                        "/readycheck",                      "gi:check-mark",      C.green },
    { "pull10", L["Pull in 10"],      L["Pulling in 10"],         "/countdown 10",                    "gi:stopwatch-lorc",  C.yellow },
    { "pull5",  L["Pull in 5"],       L["Pulling in 5"],          "/countdown 5",                     "ph:timer",           C.orange },
    { "cancel", L["Cancel pull"],     L["Pull canceled, hold!"], "/countdown 0",                     "ph:stop-circle",     C.red },
    { "roles",  L["Role check"],      nil,                        "/run InitiateRolePoll()",          "ph:user-check",      C.cyan },
    { "raid",   L["Convert to raid"], nil,                        "/run C_PartyInfo.ConvertToRaid()", "ph:users-four",      C.purple },
    { "assist", L["Everyone assist"], L["Everyone has assist"],   "/run SetEveryoneIsAssistant(true)", "ph:users-three",    C.sky },
}

local callouts = {}
for n, r in ipairs(ROWS) do
    callouts[n] = BI.Callout(ID, r[1], r[2], r[3] or "", r[3] and "smartLead" or "gameEmote", r[5], r[6],
        { macro = r[4] })
end

BI.Group(ID, {
    name = L["Leader tools"], glyph = "ph:crown", color = C.gold,
    when = { group = { party = true, raid = true, instance = true } }, placed = false, libraryOnly = true,
    callouts = callouts,
})

-- The bake audit's snapshot: a party the player leads.
BI.SNAPSHOTS[ID] = { content = "openWorld", group = "party", instanceGroup = false, leader = true, lockdown = {} }
