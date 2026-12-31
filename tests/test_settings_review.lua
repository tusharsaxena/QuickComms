-- tests/test_settings_review.lua — the settings review of 2026-12-30 (docs/settings/2026-12-30/): the
-- rows it added, by decision (D-1, D-2, ...), and the words it settled. Each new row is held to the
-- same three things: untouched it does what the addon did before it, it keeps its range on a write,
-- and its value reaches the thing it names.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertNil, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertNil, T.assertTrue, T.assertFalse

local function row(NS, path) return NS.SchemaRuntime.FindRow(path) end

-- What a row's tooltip reads on hover: the library's own sentence placed in it.
local function tip(NS, m, path)
    local r = row(NS, path)
    return m.LibStub("LibKa0s-Options-1.0").__withDefault(r, r.tooltip or r.desc)
end

-- Every PlaySound and PlaySoundFile call, as "kind:id:channel".
local function sounds(m)
    local got = {}
    m.PlaySound = function(id, channel) got[#got + 1] = ("kit:%s:%s"):format(tostring(id), tostring(channel)) end
    m.PlaySoundFile = function(file, channel) got[#got + 1] = ("file:%s:%s"):format(tostring(file), tostring(channel)) end
    return got
end

-- ── D-1: the thank toast's duration, scale, sound and way back ──────────────────────────────────

-- An enabled addon in the open world, and `offer(n)`, which has stranger `n` buff the player.
local function toasting()
    local NS, _, m = T.enableAddon()
    -- The kit's frames keep no scale, and its SOUNDKIT names the whisper alone.
    local create = m.CreateFrame
    m.CreateFrame = function(...)
        local f = create(...)
        f.SetScale = function(self, s) self.scaled = s end
        f.GetScale = function(self) return self.scaled or 1 end
        return f
    end
    m.SOUNDKIT.UI_EPICLOOT_TOAST = 31578
    m.issecretvalue = T.isSecret
    m.EMOTE98_TOKEN, m.EMOTE98_CMD1 = "THANK", "/thank"
    NS.Emotes.Reset()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    m.__now = 1000
    local TH = NS.AutoThankToast
    local function offer(n)
        local guid = ("Player-2-%08X"):format(0x200 + n)
        m.players[guid] = { name = "Caster" .. n, realm = "Mock Realm" }
        NS.AutoThank.OnAura("player", m.auraUpdate{ addedAuras = { m.addAura{ casterGUID = guid, spellId = 1459 } } })
        return TH.toast:FrameFor(guid .. ":1459")
    end
    return NS, m, TH, offer
end

local function hideDelay(m)
    local out = {}
    for _, t in ipairs(m.__timers) do out[t.delay] = true end
    return out
end

test("settings review: [D-1] an untouched profile's toast lasts 10 seconds at scale 1, silent", function()
    local NS, m, _, offer = toasting()
    local got = sounds(m)
    local f = offer(1)
    assertEqual(f.qcDue, 1010, "the fade's clock")
    assertTrue(hideDelay(m)[10], "the library's countdown")
    assertEqual(f:GetScale(), 1)
    assertEqual(#got, 0, "no sound")
    assertEqual(tip(NS, m, "thank.duration"),
        "How long the thank toast lasts. The last 2 seconds fade. Default: 10 seconds. Needs Enable auto-thank.")
    assertEqual(tip(NS, m, "thank.scale"), "Scales the thank toast. Default: 1. Needs Enable auto-thank.")
    assertEqual(tip(NS, m, "thank.sound"),
        "Play a sound when the thank toast shows. Default: off. Needs Enable auto-thank.")
end)

test("settings review: [D-1] duration, scale and sound reach the toast, and a write keeps the range", function()
    local NS, m, TH, offer = toasting()
    local Set, th = NS.SchemaRuntime.Set, NS.db.profile.thank
    assertTrue((Set("thank.duration", 2)))
    assertEqual(th.duration, 3, "2 is held to 3")
    Set("thank.duration", 90)
    assertEqual(th.duration, 60)
    Set("thank.duration", 5)
    Set("thank.sound", true)
    local got = sounds(m)
    local f = offer(1)
    -- red under: a descriptor or a fade that still reads the constant
    assertEqual(f.qcDue, 1005, "the fade's clock follows the row")
    assertTrue(hideDelay(m)[5], "and so does the library's countdown")
    assertEqual(#got, 1, "the alert plays once")
    -- red under: a scale row whose onChange leaves a toast on screen as it was
    Set("thank.scale", 2)
    assertEqual(f:GetScale(), 2, "a toast on screen takes the new scale at once")
    Set("thank.scale", 9)
    assertEqual(th.scale, 2)
    assertTrue(TH.toast:Stats().visible == 1)
end)

test("settings review: [D-1] a scale written in combat waits for the end of it", function()
    local NS, m, _, offer = toasting()
    local f = offer(1)
    m.inCombat = true
    NS.SchemaRuntime.Set("thank.scale", 1.5)
    -- red under: the frame, which holds a secure button, scaled in lockdown
    assertEqual(f:GetScale(), 1)
    m.inCombat = false
    NS.SendEngine.Drain("test")
    assertEqual(f:GetScale(), 1.5)
end)

test("settings review: [D-1] the test mode sample takes the scale and the sound", function()
    local NS, m, TH = toasting()
    NS.SchemaRuntime.Set("thank.scale", 1.5)
    NS.SchemaRuntime.Set("thank.sound", true)
    local got = sounds(m)
    NS.Preview.SetTestMode(true)
    local f = TH.toast:FrameFor(TH.PREVIEW_KEY)
    assertEqual(f:GetScale(), 1.5)
    assertEqual(#got, 1)
end)

local function autothankPage()
    local NS, _, m = T.enableAddon()
    local P = dofile("tests/page_helpers.lua")(NS, m)
    P.show("Auto-thank")
    return NS, m, P
end

test("settings review: [D-1] General: the switch, then Thank button and Toast, whose last line puts the toast back", function()
    local NS, _, P = autothankPage()
    local w = P.tab("autothank", "General")
    assertNil(row(NS, "thank.enabled").subgroup, "the switch leads the tab unheaded")
    assertEqual(row(NS, "thank.send").subgroup, "Thank button")
    assertEqual(row(NS, "thank.duration").subgroup, "Toast")
    assertTrue(P.find(w, "Heading", "Thank button") ~= nil and P.find(w, "Heading", "Toast") ~= nil)
    NS.db.profile.thank.position = { "TOP", "TOP", 10, -200 }
    -- red under: no afterSubgroup hook on the page's render
    P.find(w, "Button", "Reset toast position"):__fire("OnClick")
    assertTrue(NS.db.profile.thank.position == false, "back to where it started")
end)

test("settings review: [D-1] the toast rows are grayed while auto-thank is off", function()
    local NS, _, P = autothankPage()
    local function gray(path)
        local d = row(NS, path).disabledIf
        return d ~= nil and d() == true
    end
    for _, path in ipairs({ "thank.duration", "thank.scale", "thank.sound" }) do
        assertFalse(gray(path), path)
    end
    NS.SchemaRuntime.Set("thank.enabled", false)
    local w = P.redraw("autothank")
    for _, path in ipairs({ "thank.duration", "thank.scale", "thank.sound" }) do assertTrue(gray(path), path) end
    assertTrue(P.find(w, "Slider", "Toast scale").disabled == true)
end)

-- ── D-2: when a buff is worth a thank ───────────────────────────────────────────────────────────

test("settings review: [D-2] by default a 59 second buff shows no toast, a 60 second one does, and the same one waits 600 seconds", function()
    local NS, m = toasting()
    local AT, th = NS.AutoThank, NS.db.profile.thank
    local who = { guid = "Player-2-00000300", known = false }
    local function lasts(s, now)
        return AT.Accept(m.addAura{ casterGUID = who.guid, duration = s }, who, th, now or 1000)
    end
    assertFalse(lasts(59))
    assertTrue(lasts(60))
    AT.Stamp(who, 1459, 1000)
    assertFalse(lasts(60, 1599.9), "inside the interval")
    assertTrue(lasts(60, 1600))
    assertEqual(tip(NS, m, "thank.minDuration"), "Buffs shorter than this never show a toast. "
        .. "A low value lets healing spells through. Default: 60 seconds. Needs Enable auto-thank.")
    assertEqual(tip(NS, m, "thank.interval"),
        "How often the same player and buff can show a toast. Default: 600 seconds. Needs Enable auto-thank.")
end)

test("settings review: [D-2] both bounds move with their rows, on a write, a named reset and a profile switch", function()
    local NS, m = toasting()
    local AT, S = NS.AutoThank, NS.SchemaRuntime
    local who = { guid = "Player-2-00000300", known = false }
    local function lasts(s, now)
        return AT.Accept(m.addAura{ casterGUID = who.guid, duration = s }, who, NS.db.profile.thank, now or 1000)
    end
    AT.Stamp(who, 1459, 1000)
    S.Set("thank.minDuration", 30)
    S.Set("thank.interval", 0)
    -- red under: a bound cached at load, with nothing to refresh it
    assertTrue(lasts(30), "30 seconds is enough now, and at once again")
    NS.addon:OnSlashCommand("reset thank.minDuration")
    assertFalse(lasts(30), "a named reset reaches the cache")
    S.Set("thank.minDuration", 30)
    local start = NS.addon.db:GetCurrentProfile()
    NS.addon.db:SetProfile("Other")
    assertFalse(lasts(30, 5000), "the other profile's 60")
    NS.addon.db:SetProfile(start)
    assertTrue(lasts(30), "and back")
    S.Set("thank.minDuration", 1)
    assertEqual(NS.db.profile.thank.minDuration, 10)
    S.Set("thank.interval", 99999)
    assertEqual(NS.db.profile.thank.interval, 3600)
end)
