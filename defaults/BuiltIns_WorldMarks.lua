local _, NS = ...
-- defaults/BuiltIns_WorldMarks.lua — the World markers set (R8-QC1, owner feedback round 8): one callout
-- per world marker, in the Raid marks set's order (star to skull), then Clear all, each a world marker
-- action and nothing else (no chat line: channel gameEmote with no emote, Bake.HasLine). A press arms
-- the client's /wm with the marker's number and the player clicks the ground where it goes; Clear all
-- is /cwm all. /wm numbers the markers in its own order (core/Constants.lua WORLD_MARKERS: 1 is the
-- blue square, 5 the yellow star), so each row names its number. Each face is the marker's own art,
-- untinted (BI.Callout's `texture`); Clear all is a glyph.
--
-- Shipped as the Raid marks set is (defaults/BuiltIns_Marks.lua): a top-level library set (`placed =
-- false`), always available (an empty When), on a fresh profile's pad and dial, a new pad or dial and
-- Restore's surfaces, and given to a stored profile in its library only by schema step 24. In a raid
-- placing one needs leader or assist (the press-time note says so). On WoW Forever the client may have
-- no world markers: Compat.WorldMarkerCommand answers nil there, and each button says why
-- (docs/forever-quirks.md). Loaded after the Raid marks set and before Pings. A shipped id is stable
-- once shipped.

local BI, L = NS.BuiltIns, NS.L
local C = BI.COLOR
local ID = "bi.wmarks"

-- Rows of { short, /wm number }, in the Raid marks set's order (star to skull); the name and the art
-- are the number's (core/Constants.lua WORLD_MARKERS).
local ROWS = {
    { "star", 5 }, { "circle", 6 }, { "diamond", 3 }, { "triangle", 2 },
    { "moon", 7 }, { "square", 1 }, { "cross", 4 }, { "skull", 8 },
}

local K = NS.Constants
local callouts = {}
for n, r in ipairs(ROWS) do
    callouts[n] = BI.Callout(ID, r[1], K.WORLD_MARKERS[r[2]].name, "", "gameEmote", nil, nil,
        { worldMarker = r[2], texture = K.WorldMarkerArt(r[2]) })
end
callouts[#callouts + 1] = BI.Callout(ID, "clear", L["Clear all"], "", "gameEmote", "ph:broom", C.white, { worldMarker = 0 })

BI.Group(ID, {
    name = L["World markers"], glyph = "ph:map-pin-area", color = C.gold,
    when = {}, placed = false,
    callouts = callouts,
})

-- The bake audit's snapshot: a party, where anyone may place a world marker.
BI.SNAPSHOTS[ID] = { content = "openWorld", group = "party", instanceGroup = false, lockdown = {} }
