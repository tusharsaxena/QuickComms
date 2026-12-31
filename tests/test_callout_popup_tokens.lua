-- tests/test_callout_popup_tokens.lua — settings/CalloutPopup.lua and settings/Callouts.lua, split off
-- tests/test_callout_popup.lua at the layout-§1 cap (QC-47): the popup's token glyph and its tooltip,
-- and what settings/Callouts.lua keeps for the popup (the token list and its help, the preview
-- lines). Driven headlessly through tests/page_helpers.lua, as its parent suite is.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

local function open(inputs)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return inputs or {} end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    m.SettingsPanel:Show()   -- the popup is opened from a page, so the settings window is up
    return NS, m, P, NS.addon.Settings.CalloutPopup
end

-- A user group holding one callout, "Kick".
local function withKick(NS)
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local cid = NS.Library.CreateCalloutIn(gid, { name = "Kick", text = "Kick", channel = "party" })
    return gid, cid
end

-- The token tooltip's lines as shown: hover the glyph, read the mock GameTooltip's record.
local function hoverGlyph(m, glyph)
    glyph:__fire("OnEnter")
    local out = {}
    for i, line in ipairs(m.GameTooltip.__lines) do out[i] = line end
    return out
end

local function tooltipHas(lines, left)
    for _, line in ipairs(lines) do
        if line[1] == left then return line end
    end
    return nil
end

test("popup: there is no token dropdown; an info glyph sits right of the Text label", function()
    local NS, _, P, Pop = open()
    local gid, cid = withKick(NS)
    local w = P.during(function() Pop.Open(gid, cid) end)
    -- red under: keep the Insert a token dropdown
    assertNil(P.find(w, "Dropdown", "Insert a token"))
    local text = P.find(w, "MultiLineEditBox", "Text")
    local glyph = Pop.tokenGlyph
    assertTrue(glyph ~= nil, "the glyph is drawn")
    assertTrue(glyph.__parent == text.frame, "on the Text box's own frame")
    assertTrue(text.frame.qcTokenGlyph == glyph, "kept on that frame for reuse")
    assertTrue(glyph:IsShown())
    assertEqual(glyph.icon.__texture, NS.Icon("info"), "the catalog's info mark")
    -- vertically centered on the label, GLYPH_GAP past its last letter ("Text": 4 letters at 6)
    local point, rel, relPoint, x, y = glyph:GetPoint(1)
    assertEqual(point, "LEFT")
    assertTrue(rel == text.label, "anchored to the label")
    assertEqual(relPoint, "LEFT")
    assertEqual(x, 4 * 6 + 4)
    assertEqual(y, 0)
    -- red under: size it to the font plus 4 (the old 14 to 16)
    assertEqual(glyph.__w, 10, "as tall as the label's 10-point letters, within 10 to 12")
    assertEqual(glyph.__h, 10)
    -- a render again re-anchors the same glyph, once
    w = P.during(function() Pop.Open(gid, cid) end)
    local again = P.find(w, "MultiLineEditBox", "Text")
    assertTrue(Pop.tokenGlyph.__parent == again.frame)
    assertEqual(#Pop.tokenGlyph.__points, 1, "one anchor, set afresh")
    -- released with its box: hidden, so a frame reused by another EditBox does not show it
    local shown = Pop.tokenGlyph
    again:Release()
    -- red under: drop the box's release step (onRelease) in settings/CalloutPopup.lua
    assertFalse(shown:IsShown())
end)

test("popup: the info glyph's tooltip lists the tokens, {group1} to {group8} only for a raid channel", function()
    local NS, m, P, Pop = open()
    local gid, cid = withKick(NS)   -- Kick is a party callout
    local w = P.during(function() Pop.Open(gid, cid) end)
    local lines = hoverGlyph(m, Pop.tokenGlyph)
    assertTrue(m.GameTooltip.__owner == Pop.tokenGlyph)
    assertEqual(lines[1][1], "Tokens")
    for _, token in ipairs({ "{target}", "{focus}", "{skull}", "{star}", "{me}", "{spec}", "{role}", "{key}",
        "{dungeon}", "{coordinates}", "{spell:ID}" }) do
        local line = tooltipHas(lines, token)
        assertTrue(line ~= nil and type(line[2]) == "string" and line[2] ~= "", token .. " is explained")
    end
    assertEqual(tooltipHas(lines, "{skull}")[2], "The Skull raid marker.")
    -- red under: drop the RAID_CAPABLE branch from C.TokensFor
    assertNil(tooltipHas(lines, "{group1} … {group8}"), "a party channel cannot resolve to Raid")
    -- the channel picked since the render is the one the tooltip reads
    P.find(w, "Dropdown", "Channel"):__fire("OnValueChanged", "raid")
    lines = hoverGlyph(m, Pop.tokenGlyph)
    assertTrue(tooltipHas(lines, "{group1} … {group8}") ~= nil, "the eight raid groups on one line")
    assertNil(tooltipHas(lines, "{group1}"), "never one line per group")
    assertNil(tooltipHas(lines, "{group8}"))
    Pop.tokenGlyph:__fire("OnLeave")
    assertFalse(m.GameTooltip:IsShown())
    assertEqual(NS.db.profile.callouts[cid].channel, "party", "hovering writes nothing")
end)

-- RV124A-QC (Tooltip minor 2's HideFor): the glyph's leave, and the box's release, hide only the
-- tooltip the glyph still owns.
test("popup: leaving the info glyph leaves alone a tooltip another frame has taken since", function()
    local NS, m, P, Pop = open()
    local gid, cid = withKick(NS)
    P.during(function() Pop.Open(gid, cid) end)
    hoverGlyph(m, Pop.tokenGlyph)
    local other = m.CreateFrame("Frame", nil, m.UIParent)
    m.GameTooltip:SetOwner(other, "ANCHOR_NONE")
    m.GameTooltip:Show()
    Pop.tokenGlyph:__fire("OnLeave")
    -- red under: hideTooltip's unconditional GameTooltip:Hide()
    assertTrue(m.GameTooltip:IsShown(), "another frame's tooltip stays up")
    hoverGlyph(m, Pop.tokenGlyph)
    Pop.tokenGlyph:__fire("OnLeave")
    assertFalse(m.GameTooltip:IsShown(), "its own is hidden")
end)

test("callout helpers: TokenHelp folds {group1}-{group8} into one line and names {spell:ID}", function()
    local NS = open()
    local C = NS.addon.Settings.Callouts
    local party, raid = C.TokenHelp("party"), C.TokenHelp("smartGroup")
    assertEqual(#party, #C.TOKENS + 1, "each offered token, then {spell:ID}")
    assertEqual(party[#party][1], "{spell:ID}")
    assertEqual(#raid, #C.TOKENS + 2, "the eight groups are one line")
    assertEqual(raid[#C.TOKENS + 1][1], "{group1} … {group8}")
    for _, line in ipairs(raid) do assertTrue(line[2] ~= "", line[1] .. " has its help") end
end)

test("callout helpers: [phase 3] the token picker offers {group1}-{group8} only when the channel can resolve to Raid", function()
    local NS = open()
    local C = NS.addon.Settings.Callouts
    local function has(channel, token)
        for _, t in ipairs(C.TokensFor(channel)) do
            if t == token then return true end
        end
        return false
    end
    -- red under: drop the RAID_CAPABLE branch from C.TokensFor (spec §8.1)
    assertFalse(has("party", "{group1}"))
    assertFalse(has("say", "{group8}"))
    assertTrue(has("raid", "{group1}"))
    assertTrue(has("raidWarning", "{group8}"))
    assertTrue(has("smartGroup", "{group4}"))
    assertTrue(has("smartLead", "{group4}"))
    assertTrue(has("party", "{skull}"), "the markers are offered everywhere")
end)

test("callout helpers: PreviewLines says what a callout sends here, or why it sends nothing", function()
    local NS = open(MPLUS)
    local C = NS.addon.Settings.Callouts
    local function lines(text, channel) return table.concat(C.PreviewLines({ text = text, channel = channel }), "\n") end
    assertTrue(lines("Pulling {rt8}", "party"):find("Sends: /p Pulling {rt8}", 1, true) ~= nil)
    assertTrue(lines("Pulling {rt8}", "party"):find("of 255 bytes", 1, true) ~= nil)
    -- [review 5] text that starts with / says at once that it sends nothing
    assertTrue(lines("/run x", "party"):find("Sends nothing here: Callout text cannot start with /.", 1, true) ~= nil)
    -- under a previewed raid, a raid callout is fine; in the open world it is padlocked
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    assertTrue(lines("Stack", "raid"):find("Locked: you are not in a raid.", 1, true) ~= nil)
    NS.Preview.SetPreviewAs("raid:2912")
    assertFalse(lines("Stack", "raid"):find("Locked: you are not in a raid.", 1, true) ~= nil)
    assertTrue(lines("Stack", "raid"):find("Previewing: Raid", 1, true) ~= nil)
end)
