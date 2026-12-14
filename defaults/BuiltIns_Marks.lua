local _, NS = ...
-- defaults/BuiltIns_Marks.lua — the Raid marks set (QC-23, QuickComms#23): one callout per raid
-- target marker, Star to Skull, then Clear mark, each a marker action on your target and nothing else
-- (no chat line: channel gameEmote with no emote, Bake.HasLine). The text is optional: a player who
-- adds a line in the editor sends it and marks on one press. Each face is the marker's own art,
-- untinted (BI.Callout's `texture`); Clear mark is a glyph.
--
-- The owner's rulings for #23 and #24: a top-level set, always available (an empty When, so no group
-- or content gate; 2026-12-13), on a fresh profile's pad and dial, a new pad or dial and Restore's
-- surfaces as any set (QC-23b, 2026-12-14), but given to a stored profile in its library only by the
-- schema step (`placed = false`, BI.Placed): that player adds it where it is wanted. A
-- leader-or-assist gate would hide it from four of a party's five players, who may all mark; in a
-- raid the press-time note says when you need assist (SendEngine.PressNotes). The /tm command and its
-- secure path are the same on Retail and WoW Forever. Loaded after the In Group set, so it sits after
-- every other seeded set and a content set stays the first active group (D9). A shipped id is stable once shipped.

local BI, L = NS.BuiltIns, NS.L
local C = BI.COLOR
local ID = "bi.marks"

-- Marker n's own art (LibKa0s IconBrowserSources Src.MarkerPath's path, which the icon browser offers).
local function markerArt(n) return "Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. n end

-- Rows of { short, name, marker }: 1 (star) to 8 (skull), as /tm numbers them, then 0, which clears.
local ROWS = {
    { "star", L["Star"], 1 }, { "circle", L["Circle"], 2 }, { "diamond", L["Diamond"], 3 },
    { "triangle", L["Triangle"], 4 }, { "moon", L["Moon"], 5 }, { "square", L["Square"], 6 },
    { "cross", L["Cross"], 7 }, { "skull", L["Skull"], 8 },
}

local callouts = {}
for n, r in ipairs(ROWS) do
    callouts[n] = BI.Callout(ID, r[1], r[2], "", "gameEmote", nil, nil, { marker = r[3], texture = markerArt(r[3]) })
end
callouts[#callouts + 1] = BI.Callout(ID, "clear", L["Clear mark"], "", "gameEmote", "ph:eraser", C.white, { marker = 0 })

BI.Group(ID, {
    name = L["Raid marks"], glyph = "ph:crosshair", color = C.gold,
    when = {}, placed = false,
    callouts = callouts,
})

-- The bake audit's snapshot: a party, where anyone may mark.
BI.SNAPSHOTS[ID] = { content = "openWorld", group = "party", instanceGroup = false, lockdown = {} }
