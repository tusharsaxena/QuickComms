local _, NS = ...
-- defaults/BuiltIns_Pings.lua — the Pings set (QC-24, QuickComms#24): one callout per /ping type,
-- Attack, Warning, On my way and Assist, each a ping on your target and nothing else (no chat line:
-- channel gameEmote with no emote, Bake.HasLine). The text is optional: a player who adds a line in
-- the editor sends it and pings on one press. /ping takes only these four keywords (1 to 4), the same
-- on Retail and WoW Forever (Bake's PING_NUM; Compat.PingCommand is nil on a client without pings,
-- and the press then says why), so no other ping type is offered.
--
-- The owner's rulings for #23 and #24: a top-level set, always available (an empty When, so no group
-- or content gate; 2026-12-13), placed as Raid marks is (QC-23b, 2026-12-14): on a fresh profile's pad
-- and dial, a new pad or dial and Restore's surfaces, but a stored profile's library only by the schema
-- step (`placed = false`, BuiltIns.Placed).
-- Blizzard's ping art is atlas-only and a callout's icon is a texture path, so each face is a catalog
-- glyph tinted by the ping's meaning. Loaded after Raid marks, so it is the last seeded set on a
-- surface. A shipped id is stable once shipped.

local BI, L = NS.BuiltIns, NS.L
local C = BI.COLOR
local ID = "bi.pings"

-- Rows of { short, name, text, glyph, color, extra }: the four /ping types, in /ping's own order.
local callouts = BI.Callouts(ID, "gameEmote", {
    { "attack",  L["Attack"],    "", "ph:sword",             C.red,    { ping = "attack" } },
    { "warning", L["Warning"],   "", "ph:warning",           C.orange, { ping = "warning" } },
    { "onmyway", L["On my way"], "", "ph:person-simple-run", C.cyan,   { ping = "onmyway" } },
    { "assist",  L["Assist"],    "", "ph:hand-heart",        C.green,  { ping = "assist" } },
})

BI.Group(ID, {
    name = L["Pings"], glyph = "ph:map-pin", color = C.sky,
    when = {}, placed = false,
    callouts = callouts,
})

-- The bake audit's snapshot: a party, where a ping is seen.
BI.SNAPSHOTS[ID] = { content = "openWorld", group = "party", instanceGroup = false, lockdown = {} }
