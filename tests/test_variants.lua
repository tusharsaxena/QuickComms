-- tests/test_variants.lua — a callout's wordings (QC-1, QuickComms#1; owner ruling 2026-12-13:
-- callout.variants beside text, text is wording 1, edited as one multi-line box): modules/Variants.lua,
-- the pick at bake time and the press-time re-pick out of combat, the Library's check, the popup's
-- box, the preview and /qc check listing every wording.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local function V() return T.newAddon().Variants end

-- ── pure helpers ──────────────────────────────────────────────────────────────────────────────

test("variants: List is the text then each variant; no Line, no wordings", function()
    local Vs = V()
    local list = Vs.List({ text = "gg", channel = "party", variants = { "Thanks all", "ty!" } })
    assertEqual(table.concat(list, "|"), "gg|Thanks all|ty!")
    assertEqual(#Vs.List({ text = "gg", channel = "party" }), 1, "a callout with no variants is one wording")
    -- red under: listing a no-Line callout's leftover variants
    assertEqual(#Vs.List({ text = "", channel = "gameEmote", variants = { "x" } }), 0)
    assertEqual(#Vs.List({ text = "  ", channel = "party", variants = { "x" } }), 0)
end)

test("variants: Pick is uniform and never repeats the last pick", function()
    local Vs = V()
    assertEqual(Vs.Pick(1, 1), 1)
    -- with prev = 2 of 3, rand(2) answers 1 or 2, mapped to 1 and 3
    assertEqual(Vs.Pick(3, 2, function() return 1 end), 1)
    assertEqual(Vs.Pick(3, 2, function() return 2 end), 3)
    -- red under: picking over all n when a previous pick exists (a repeat is possible)
    local asked
    Vs.Pick(4, 1, function(n) asked = n return 1 end)
    assertEqual(asked, 3, "the other three, uniformly")
    for _ = 1, 200 do
        local prev = math.random(5)
        assertTrue(Vs.Pick(5, prev) ~= prev)
    end
    -- no previous pick: all n
    Vs.Pick(4, nil, function(n) asked = n return 1 end)
    assertEqual(asked, 4)
end)

test("variants: Split and Join round-trip one wording per line; blank lines drop", function()
    local Vs = V()
    local text, variants = Vs.Split("gg\n\n  \nThanks all\r\nty!\n")
    assertEqual(text, "gg")
    assertEqual(table.concat(variants, "|"), "Thanks all|ty!")
    assertEqual(Vs.Join({ text = text, variants = variants }), "gg\nThanks all\nty!")
    -- one line is the text as typed, no variants (a single-line edit is what it was)
    text, variants = Vs.Split("  Kick {target} ")
    assertEqual(text, "  Kick {target} ")
    assertNil(variants)
    text, variants = Vs.Split("only\n")
    assertEqual(text, "only")
    assertNil(variants)
    assertEqual(Vs.Join({ text = "" }), "")
end)

test("variants: Valid takes nil or a plain list of short non-empty strings", function()
    local Vs = V()
    assertTrue(Vs.Valid(nil))
    assertTrue(Vs.Valid({}))
    assertTrue(Vs.Valid({ "a", "b" }))
    assertFalse(Vs.Valid("a"))
    assertFalse(Vs.Valid({ "a", "" }))
    assertFalse(Vs.Valid({ a = "x" }))
    assertFalse(Vs.Valid({ string.rep("x", 256) }), "each held to 255 bytes")
    local many = {}
    for i = 1, Vs.MAX do many[i] = "w" .. i end
    assertFalse(Vs.Valid(many), "at most MAX wordings with the text")
    many[Vs.MAX] = nil
    assertTrue(Vs.Valid(many))
end)

-- ── the Library ───────────────────────────────────────────────────────────────────────────────

test("variants: a callout is created, copied and checked with its variants", function()
    local NS = T.enableAddon()
    local Lib = NS.Library
    local id = Lib.CreateCallout({ name = "GG", text = "gg", channel = "party", variants = { "Thanks all", "ty!" } })
    local c = Lib.Callout(id)
    assertEqual(table.concat(c.variants, "|"), "Thanks all|ty!")
    -- red under: storing the caller's own table
    local mine = { "a" }
    local id2 = Lib.CreateCallout({ name = "A", text = "x", channel = "party", variants = mine })
    assertTrue(Lib.Callout(id2).variants ~= mine)
    -- an empty list is stored as none (migration-free: absent is one wording)
    local id3 = Lib.CreateCallout({ name = "B", text = "x", channel = "party", variants = {} })
    assertNil(Lib.Callout(id3).variants)
    local bad, why = Lib.CreateCallout({ name = "C", text = "x", channel = "party", variants = { "" } })
    assertNil(bad)
    assertEqual(why, "badVariants")
    assertTrue(Lib.ValidCallout({ name = "D", text = "x", channel = "party", variants = { "y" } }))
    -- a copy into another group keeps the wordings
    local g1 = Lib.CreateGroup({ name = "One", callouts = { id } })
    local g2 = Lib.CreateGroup({ name = "Two", callouts = { id } })
    local copy = NS.db.profile.groups[g2].callouts[1]
    assertTrue(copy ~= id)
    assertEqual(table.concat(Lib.Callout(copy).variants, "|"), "Thanks all|ty!")
    assertTrue(g1 ~= nil)
end)

test("variants: Set writes and announces, checked as stored", function()
    local NS = T.enableAddon()
    local id = NS.Library.CreateCallout({ name = "GG", text = "gg", channel = "party" })
    local seen = {}
    local send = NS.addon.SendMessage
    NS.addon.SendMessage = function(self, name, kind, cid, field)
        if name == NS.MSG.LIBRARY_CHANGED then seen[#seen + 1] = field end
        return send(self, name, kind, cid, field)
    end
    assertTrue(NS.Variants.Set(id, { "ty" }))
    assertEqual(NS.Library.Callout(id).variants[1], "ty")
    assertEqual(seen[#seen], "variants")
    assertFalse(NS.Variants.Set(id, { 5 }))
    assertEqual(NS.Library.Callout(id).variants[1], "ty", "a refused write keeps what was there")
    assertTrue(NS.Variants.Set(id, nil))
    assertNil(NS.Library.Callout(id).variants)
    assertFalse(NS.Variants.Set("c999", { "x" }))
end)

-- ── the pad: a pick at bake time, a fresh pick at each press out of combat ─────────────────────

local function live()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return { inGroup = false } end
    NS.Situation.RefreshNow("test")
    local Lib = NS.Library
    local gg = Lib.CreateCallout({ name = "GG", text = "gg", channel = "say", variants = { "Thanks all", "ty!" } })
    local hello = Lib.CreateCallout({ name = "Hi", text = "Hello", channel = "say" })
    local gid = Lib.CreateGroup({ name = "Words", callouts = { gg, hello } })
    Lib.AddGroupToSurface("pad", "p1", gid, 1)
    return NS, m, gg, hello
end

local function button(NS, cid) return NS.Pad.ButtonsFor("p1", cid)[1] end
local WORDS = { ["/s gg"] = true, ["/s Thanks all"] = true, ["/s ty!"] = true }

test("variants: a pad button arms one wording and re-picks at each press, never twice in a row", function()
    local NS, m, gg, hello = live()
    local b = button(NS, gg)
    assertTrue(WORDS[b:GetAttribute("macrotext")], "armed with one of the wordings")
    assertEqual(type(b.qcMeta.rebake), "function")
    -- red under: every armed button carrying a rebake
    assertTrue(button(NS, hello).qcMeta.rebake == nil, "one wording: no re-pick")
    local seen, prev = {}, nil
    for _ = 1, 30 do
        m.__click(b)
        local sent = m.sentMacros[#m.sentMacros].text
        assertTrue(WORDS[sent], sent)
        -- red under: no PreClick re-pick (the plan's wording is sent every time), or a repeat
        assertTrue(sent ~= prev, "never the same wording twice in a row")
        seen[sent], prev = true, sent
    end
    local n = 0
    for _ in pairs(seen) do n = n + 1 end
    assertEqual(n, 3, "every wording is sent")
    assertEqual(#m.blocked, 0)
end)

test("variants: in combat the wording armed at the pull holds and nothing is written", function()
    local NS, m, gg = live()
    local b = button(NS, gg)
    m.__fire("PLAYER_REGEN_DISABLED")
    m.__setCombat(true)
    local held = b:GetAttribute("macrotext")
    for _ = 1, 5 do
        m.__click(b)
        assertEqual(m.sentMacros[#m.sentMacros].text, held)
    end
    assertEqual(#m.blocked, 0)
    m.__setCombat(false)
    m.__fire("PLAYER_REGEN_ENABLED")
end)

test("variants: a preview echoes the wording the slot picked", function()
    local NS, m, gg = live()
    assertTrue(NS.Preview.SetPreviewAs("current"))
    local b = button(NS, gg)
    assertTrue(b:GetAttribute("macrotext") == nil, "disarmed")
    -- red under: MarkPreview echoing the stored text whatever was picked
    assertTrue(WORDS[b.qcMeta.echo[1]], tostring(b.qcMeta.echo[1]))
    assertTrue(m ~= nil)
end)

test("variants: [TS-3] each previewed click echoes a fresh wording, never the last one, and leaves the live pick alone", function()
    local NS, m, gg = live()
    assertTrue(NS.Preview.SetPreviewAs("world"))
    local b = button(NS, gg)
    assertTrue(b:GetAttribute("macrotext") == nil, "disarmed")
    local livePick = NS.Variants.LastPick(gg)
    assertTrue(livePick ~= nil, "the plan's bake made a live pick")
    -- Deterministic: rand(n) answers n, so Pick alternates between the two wordings it may take, and
    -- an odd number of clicks never ends on the live pick (a click steering the live memory shows).
    local rand = math.random
    rawset(math, "random", function(n) return n or 1 end)
    local echoes = {}
    for i = 1, 11 do
        m.prints = {}
        m.__click(b)
        echoes[i] = m.prints[#m.prints]
    end
    rawset(math, "random", rand)
    local seen = {}
    for i, e in ipairs(echoes) do
        local word = tostring(e):gsub("^" .. NS.PREFIX:gsub("%p", "%%%0") .. " ", "")
        assertTrue(WORDS[word], tostring(e))
        -- red under: the echo fixed at MarkPreview (every click prints the one baked wording)
        if i > 1 then assertTrue(e ~= echoes[i - 1], "never the same wording twice in a row: " .. tostring(e)) end
        seen[word] = true
    end
    local n = 0
    for _ in pairs(seen) do n = n + 1 end
    assertTrue(n >= 2, "the clicks show more than one wording")
    -- red under: the preview re-pick reading and writing the live pick memory
    assertEqual(NS.Variants.LastPick(gg), livePick, "a preview never changes which wording a live press avoids")
    assertEqual(#m.sentMacros, 0, "nothing sent")
    assertEqual(#m.blocked, 0)
end)

-- ── what it sends and /qc check: every wording ───────────────────────────────────────────────

test("variants: the preview lines keep the first wording's row, then list every wording", function()
    local NS = T.enableAddon()
    NS.Situation.ReadInputs = function() return { inGroup = true } end
    NS.Situation.RefreshNow("test")
    local lines = NS.addon.Settings.Callouts.PreviewLines({ text = "gg", channel = "party",
        variants = { "Thanks all", "/nope" } })
    assertEqual(lines[1], "Sends: /p gg", "the Groups page's row reads wording 1")
    local all = table.concat(lines, "\n")
    -- red under: a preview that lists only the text
    assertTrue(all:find("3 wordings, one picked at random on each send:", 1, true) ~= nil, all)
    assertTrue(all:find("1. /p gg (5 of 255 bytes)", 1, true) ~= nil, all)
    assertTrue(all:find("2. /p Thanks all", 1, true) ~= nil, all)
    assertTrue(all:find("3. Sends nothing here: Callout text cannot start with /.", 1, true) ~= nil, all)
    -- one wording: nothing added
    local one = table.concat(NS.addon.Settings.Callouts.PreviewLines({ text = "gg", channel = "party" }), "\n")
    assertTrue(one:find("wordings", 1, true) == nil)
end)

test("variants: /qc check lists every wording", function()
    local NS = T.enableAddon()
    NS.Situation.Current = function()
        return { content = "mythicPlus", group = "party", instanceGroup = false, lockdown = {} }
    end
    local id = NS.Library.CreateCallout({ name = "GG", text = "gg", channel = "party", variants = { "ty!" } })
    local lines = NS.SlashVerbs.CheckLines(id)
    assertEqual(lines[1], id .. " -> /p gg")
    local all = table.concat(lines, "\n")
    assertTrue(all:find("2 wordings, one picked at random on each send:", 1, true) ~= nil, all)
    assertTrue(all:find("wording 2: /p ty!, 6 of 255 bytes", 1, true) ~= nil, all)
end)

-- ── the popup: one multi-line box, one wording per line ──────────────────────────────────────

local function popup()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    m.SettingsPanel:Show()
    return NS, m, P, NS.addon.Settings.CalloutPopup
end

test("variants: the popup's Text box holds every wording and Save writes text and variants", function()
    local NS, _, P, Pop = popup()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local cid = NS.Library.CreateCalloutIn(gid, { name = "GG", text = "gg", channel = "party",
        variants = { "Thanks all" } })
    local w = P.during(function() Pop.Open(gid, cid) end)
    local box = P.find(w, "MultiLineEditBox", "Text")
    -- red under: drawing Text as a one-line EditBox
    assertTrue(box ~= nil, "a multi-line box")
    assertEqual(box:GetText(), "gg\nThanks all")
    box:SetText("gg\nThanks all\n\nty!")
    assertTrue(Pop.Save())
    local c = NS.db.profile.callouts[cid]
    assertEqual(c.text, "gg")
    assertEqual(table.concat(c.variants, "|"), "Thanks all|ty!")
    -- one line left: the variants go
    w = P.during(function() Pop.Open(gid, cid) end)
    P.find(w, "MultiLineEditBox", "Text"):__fire("OnTextChanged", "gg")
    assertTrue(Pop.Save())
    assertNil(NS.db.profile.callouts[cid].variants)
    assertEqual(NS.db.profile.callouts[cid].text, "gg")
end)

test("variants: Add saves every wording; a wording over the cap is named by its line", function()
    local NS, _, P, Pop = popup()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local w = P.during(function() Pop.Open(gid) end)
    P.find(w, "EditBox", "Name"):__fire("OnEnterPressed", "GG")
    local box = P.find(w, "MultiLineEditBox", "Text")
    box:__fire("OnTextChanged", "gg\n" .. string.rep("x", 260))
    local ok, why = Pop.Save()
    assertFalse(ok)
    assertEqual(why, "text")
    -- red under: checking the text alone (a long variant saved, then refused at every bake)
    local said = false
    for _, label in ipairs(P.all(w, "Label")) do
        if label.text and label.text:find("Text, line 2: Too long", 1, true) then said = true end
    end
    assertTrue(said, "the line that failed is named")
    box:__fire("OnTextChanged", "gg\nty!")
    assertTrue(Pop.Save())
    local list = NS.db.profile.groups[gid].callouts
    local c = NS.db.profile.callouts[list[#list]]
    assertEqual(c.text, "gg")
    assertEqual(c.variants[1], "ty!")
end)

test("variants: the What it sends line follows the box as it is typed", function()
    local NS, _, P, Pop = popup()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local w = P.during(function() Pop.Open(gid) end)
    P.find(w, "MultiLineEditBox", "Text"):__fire("OnTextChanged", "gg\nty!")
    assertEqual(Pop.Draft().text, "gg")
    assertEqual(Pop.Draft().variants[1], "ty!")
    local found = false
    for _, label in ipairs(P.all(w, "Label")) do
        if label.text and label.text:find("2 wordings", 1, true) then found = true end
    end
    -- red under: committing the box only on Enter (Enter starts a new line in a multi-line box)
    assertTrue(found, "the preview lists both wordings")
    assertTrue(NS ~= nil)
end)

-- ── migrations: a callout with wordings is edited ────────────────────────────────────────────

test("variants: a seeded callout given variants is no longer unedited (step 20 leaves it alone)", function()
    local NS = T.newAddon()
    local p = { seeded = true, nextId = 10,
        groups = { g1 = { name = "In Group", origin = "bi.group", callouts = { "c1" }, when = {} } },
        callouts = { c1 = { name = "Hello", text = "Hello!", channel = "smartGroup", origin = "bi.group.hello",
            variants = { "Hi all!" } } } }
    NS.Library.MigrateComboCallouts(p)
    -- red under: an unedited() that ignores variants (an emote added over the player's wordings)
    assertNil(p.callouts.c1.emote)
    assertEqual(p.callouts.c1.variants[1], "Hi all!")
end)
