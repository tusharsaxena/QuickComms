local _, NS = ...
-- defaults/BuiltIns_Group.lua — the In Group set (bg buttons, 2026-10-20): the short lines a player
-- types in any party, raid or instance group, greetings and thanks, asks and good games, in the short
-- forms a group reads at a glance. Smart group sends each to the group it is in. Declared after the
-- battleground sets (the TOC loads this file last of the data), so in a battleground the map's own set
-- is still the first active group and the dial opens on its nodes (D9). A shipped id is stable once
-- shipped.

local BI, L = NS.BuiltIns, NS.L
local C = BI.COLOR
local ID = "bi.group"

-- R8-QC3 (owner feedback round 8): further wordings beside eight callouts' text, which stays wording 1;
-- a stored copy left as shipped gains them (schema step 26). Read by the rows below.
local VARIANTS = {
    hello = { L["Hi all!"], L["Hey everyone!"], L["Heya!"], L["Hi there, ready when you are."] },
    tyff = { L["Thanks for the food!"], L["ty for the feast"], L["Food much appreciated, ty."] },
    ready = { L["Ready to go"], L["Good to go"], L["All set."] },
    glhf = { L["Good luck, have fun!"], L["Good luck all!"], L["Let's do this!"], L["Have fun everyone!"] },
    ggty = { L["gg, thanks all!"], L["Thanks for the group, gg!"], L["gg wp, ty!"], L["Great run, thanks!"] },
    ggnt = { L["gg, have a good night!"], L["Thanks all, good night!"], L["gg, take care!"], L["Night all, gg!"] },
    brb = { L["brb, one sec"], L["Back in a minute"], L["brb, 2 min"] },
    summon = { L["Could I get a summon?"], L["Summon please, when you can."] },
}

BI.Group(ID, {
    name = L["In Group"], glyph = "ph:users-three", color = C.cyan,
    when = { group = { party = true, raid = true, instance = true } },
    callouts = BI.Callouts(ID, "smartGroup", {
        { "hello",  L["Hello"],        L["Hello!"],              "ph:hand-waving",   C.sky, { emote = "WAVE", variants = VARIANTS.hello } },
        { "stone",  L["At Stone"],     L["At stone, WM off."],   "gi:tombstone-sbed", C.amber },
        { "summon", L["Summon"],       L["Summon please!"],      "gi:magic-portal",  C.amber, { variants = VARIANTS.summon } },
        { "buffs",  L["Buffs please"], L["Buffs please!"],       "gi:muscle-up",     C.purple },
        { "food",   L["Food please"],  L["Food please!"],        "ph:bowl-food",     C.purple },
        { "hs",     L["Healthstone"],  L["Healthstone please!"], "gi:health-potion", C.purple },
        { "tyff",   L["tyff"],         L["tyff"],                "gi:hot-meal",      C.purple, { emote = "THANK", variants = VARIANTS.tyff } },
        { "brb",    L["brb"],          L["brb"],                 "gi:coffee-cup",    C.crimson, { variants = VARIANTS.brb } },
        { "ready",  L["Ready"],        L["Ready"],               "gi:check-mark",    C.green, { emote = "READY", variants = VARIANTS.ready } },
        { "glhf",   L["GLHF"],         L["GLHF!"],               "ph:clover",        C.green, { emote = "CHEER", variants = VARIANTS.glhf } },
        { "ggty",   L["ggty"],         L["ggty"],                "gi:shaking-hands", C.gold, { emote = "THANK", variants = VARIANTS.ggty } },
        { "ggnt",   L["ggnt"],         L["ggnt"],                "gi:thumb-up",      C.gold, { emote = "BYE", variants = VARIANTS.ggnt } },
    }),
})

BI.SNAPSHOTS[ID] = { content = "openWorld", group = "party", instanceGroup = false, lockdown = {} }
