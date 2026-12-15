local _, NS = ...
-- defaults/BuiltIns_Social.lua — the Social set (R8-QC3, owner feedback round 8): the friendly lines a
-- group trades (welcome, well played, sorry, next time, thanks, one moment, congratulations, goodbye),
-- each with several wordings (QC-1: a send picks one at random, so a line pressed often does not read
-- like a bot) and, all but Next time, a game emote that fits. Smart group sends each to the group it is
-- in. A library-only set (`libraryOnly = true`): never placed on a pad or dial by seeding,
-- a fresh profile's included; it waits in the library (schema step 26). A shipped id is stable once shipped.

local BI, L = NS.BuiltIns, NS.L
local C = BI.COLOR
local ID = "bi.social"

-- Rows of { short, name, glyph, color, emote (nil: none), wordings (the first is the text) }.
local ROWS = {
    { "welcome", L["Welcome"], "ph:user-plus", C.green, "WELCOME",
        { L["Welcome!"], L["Welcome to the group!"], L["Hey, welcome aboard!"], L["Welcome, glad to have you!"] } },
    { "nice", L["Nice job"], "gi:trophy", C.gold, "APPLAUD",
        { L["Nice job!"], L["Well played!"], L["Great work, everyone!"], L["That was clean!"], L["Nicely done!"] } },
    { "sorry", L["Sorry"], "ph:smiley-sad", C.orange, "APOLOGIZE",
        { L["Sorry!"], L["My bad, sorry"], L["Oops, my fault"], L["Sorry about that"] } },
    { "next", L["Next time"], "ph:arrows-clockwise", C.cyan, nil,
        { L["We'll get it next time"], L["Close one, we've got this"], L["No worries, run it back"],
            L["Almost had it, again!"], L["Shake it off, next pull"] } },
    { "thanks", L["Thanks"], "ph:hand-heart", C.green, "THANK",
        { L["Thanks!"], L["Thank you!"], L["Much appreciated!"], L["ty!"], L["Thanks a lot!"] } },
    { "wait", L["One sec"], "ph:hourglass", C.cyan, "WAIT",
        { L["One sec please"], L["Hold on a moment"], L["Give me a sec"], L["Wait a moment please"] } },
    { "grats", L["Congrats"], "ph:confetti", C.gold, "CONGRATULATE",
        { L["Congrats!"], L["Grats!"], L["Grats, well deserved!"], L["Congratulations!"] } },
    { "bye", L["Bye"], "ph:sign-out", C.sky, "BYE",
        { L["Bye all!"], L["See you around!"], L["Take care, all!"], L["Cya!"] } },
}

local callouts = {}
for n, r in ipairs(ROWS) do
    local words, variants = r[6], {}
    for i = 2, #words do variants[i - 1] = words[i] end
    callouts[n] = BI.Callout(ID, r[1], r[2], words[1], "smartGroup", r[3], r[4],
        { emote = r[5], variants = variants })
end

BI.Group(ID, {
    name = L["Social"], glyph = "ph:chat-circle-dots", color = C.sky,
    when = { group = { party = true, raid = true, instance = true } }, placed = false, libraryOnly = true,
    callouts = callouts,
})

BI.SNAPSHOTS[ID] = { content = "openWorld", group = "party", instanceGroup = false, lockdown = {} }
