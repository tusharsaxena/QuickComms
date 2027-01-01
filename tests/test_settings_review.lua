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

-- The 2026-12-31 test/sim re-look (docs/test-sim/2026-12-31): the sample is what a player places and
-- sizes the toast by, so the rows reach it while it is up, not only as it shows.
test("settings review: [TS-2] the test mode sample on screen follows a new scale, Reset toast position and a profile switch", function()
    local NS, _, TH = toasting()
    local Set, db = NS.SchemaRuntime.Set, NS.addon.db
    local start = db:GetCurrentProfile()
    NS.Preview.SetTestMode(true)
    local f = TH.toast:FrameFor(TH.PREVIEW_KEY)
    local function at() return (select(5, f:GetPoint(1))) end
    -- red under: a scale row whose onChange leaves a toast on screen as it was
    Set("thank.scale", 1.5)
    assertEqual(f:GetScale(), 1.5, "a new scale at once")
    Set("thank.scale", 1)
    local home = at()
    TH.SavePosition({ "TOP", "TOP", 40, -300 })
    TH.Refresh()
    assertEqual(at(), -300, "the stored spot")
    -- red under: a reset that stores the default and leaves the sample where it was
    TH.ResetPosition()
    assertEqual(at(), home, "the default spot at once")
    Set("thank.scale", 2)
    -- red under: no PROFILE_CHANGED receiver in modules/AutoThank_Toast.lua
    db:SetProfile("Other")
    assertEqual(f:GetScale(), 1, "the other profile's scale")
    db:SetProfile(start)
    assertEqual(f:GetScale(), 2, "and back")
    assertTrue(TH.toast:FrameFor(TH.PREVIEW_KEY) == f, "still the sample, still up")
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
        return AT.Verdict(m.addAura{ casterGUID = who.guid, duration = s }, who, th, now or 1000) == nil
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
        return AT.Verdict(m.addAura{ casterGUID = who.guid, duration = s }, who, NS.db.profile.thank, now or 1000) == nil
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

-- ── D-3: the send sound ─────────────────────────────────────────────────────────────────────────

-- An enabled addon in a keystone dungeon, its default pad and dial drawn, and `sent(surface)`: the
-- shipped Pull callout, on both, reports a send there. `opts` goes to the loader.
local function sending(opts)
    local NS, _, m = T.enableAddon(opts)
    NS.Situation.ReadInputs = function()
        return { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true, keyLevel = 12,
            inGroup = true }
    end
    NS.Situation.RefreshNow("test")
    m.__fireTimers()
    return NS, m, function(surface)
        NS.addon:SendMessage(NS.MSG.SEND_RESULT, T.seeded(NS, "bi.mplus.pull"), surface, "sent")
    end
end

-- A LibSharedMedia that knows one sound, there before core/MediaSetup.lua reads it.
local function withBell(mm)
    local lsm = mm.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
    if not lsm then return end
    lsm.HashTable = function(_, kind) return kind == "sound" and { ["QC Bell"] = "Interface\\Bell.ogg" } or {} end
    lsm.Fetch = function(_, kind, key) return kind == "sound" and key == "QC Bell" and "Interface\\Bell.ogg" or nil end
    lsm.Register = function() return true end
end

test("settings review: [D-3] a send plays the whisper sound on Master by default, from the pad and from the dial", function()
    local NS, m, sent = sending()
    local got = sounds(m)
    sent("p1")
    assertEqual(#got, 0, "off by default")
    NS.SchemaRuntime.Set("behavior.sounds", true)
    sent("p1")
    sent("d2")
    -- red under: a surface with a call of its own
    assertEqual(table.concat(got, ","), "kit:3081:Master,kit:3081:Master")
    assertEqual(tip(NS, m, "behavior.sound"),
        "The sound played when a callout is sent. Default: Whisper. Needs Play a sound on send.")
    assertEqual(tip(NS, m, "behavior.soundChannel"),
        "The game's volume slider the sound follows. Default: Master. Needs Play a sound on send.")
end)

test("settings review: [D-3] the picked sound and channel reach the call, and a pick nothing registers is the whisper", function()
    local NS, m = sending({ mock = withBell })
    local S = NS.SchemaRuntime
    S.Set("behavior.sounds", true)
    assertTrue((S.Set("behavior.sound", "QC Bell")))
    assertTrue((S.Set("behavior.soundChannel", "Music")))
    assertFalse((S.Set("behavior.soundChannel", "Loud")), "no such channel")
    local got = sounds(m)
    NS.PlaySendSound()
    S.Set("behavior.sound", "A pack this machine lacks")
    NS.PlaySendSound()
    assertEqual(table.concat(got, ","), "file:Interface\\Bell.ogg:Music,kit:3081:Music")
    local r = row(NS, "behavior.sound")
    local list = r.values()
    assertEqual(list[1].text .. "," .. list[2].text, "Whisper,QC Bell", "the game's own leads the list")
    assertEqual(r.disabledIf(), false)
    S.Set("behavior.sounds", false)
    assertEqual(r.disabledIf(), true, "grayed while the sound is off")
end)

-- ── D-4: callout tooltips ───────────────────────────────────────────────────────────────────────

-- What shows when the pointer enters the pad's Pull button, the dial's Pull slice and the pad's
-- header row, as "button,slice,header" of yes and no.
local function tipsShown(NS, m)
    local pull = T.seeded(NS, "bi.mplus.pull")
    local function shows(enter)
        m.GameTooltip:Hide()
        enter()
        return m.GameTooltip:IsShown() and "yes" or "no"
    end
    return table.concat({
        shows(function() NS.Pad.ButtonsFor("p1", pull)[1]:__fire("OnEnter") end),
        shows(function() NS.DialRender.ShowTooltip(NS.Dial.WedgesFor("d2", pull)[1]) end),
        shows(function() NS.Pad.ShowWhy("p1", NS.Pad.Instance("p1").header) end),
    }, ",")
end

test("settings review: [D-4] on by default, a pad button and a dial slice show their tooltip; off, neither does and the header's still shows", function()
    local NS, m = sending()
    assertEqual(tipsShown(NS, m), "yes,yes,yes")
    assertEqual(tip(NS, m, "behavior.calloutTooltips"),
        "Show what a pad button or a dial slice sends while the mouse is over it. While it is off, an icon "
        .. "only button never shows its callout's name or why it is locked. Default: on.")
    assertTrue((NS.SchemaRuntime.Set("behavior.calloutTooltips", false)))
    -- red under: either surface's tooltip shown without asking the row
    assertEqual(tipsShown(NS, m), "no,no,yes")
end)

test("settings review: [TS-3] Show callout tooltips rules the placeholders' and the previewed buttons' tooltips too", function()
    local NS, m = sending()
    -- "button,slice" of yes and no, for callout `id` on the pad and the dial.
    local function shown(id)
        local function shows(enter)
            m.GameTooltip:Hide()
            enter()
            return m.GameTooltip:IsShown() and "yes" or "no"
        end
        return shows(function() NS.Pad.ButtonsFor("p1", id)[1]:__fire("OnEnter") end) .. ","
            .. shows(function() NS.DialRender.ShowTooltip(NS.Dial.WedgesFor("d2", id)[1]) end)
    end
    local thanks = T.seeded(NS, "bi.world.thanks")
    for _, mode in ipairs({
        { "test mode", function(on) NS.Preview.SetTestMode(on) end, "test.1.1" },
        { "Preview as", function(on) NS.Preview.SetPreviewAs(on and "world" or "off") end, thanks },
    }) do
        mode[2](true)
        NS.SchemaRuntime.Set("behavior.calloutTooltips", true)
        assertEqual(shown(mode[3]), "yes,yes", mode[1] .. ", on")
        NS.SchemaRuntime.Set("behavior.calloutTooltips", false)
        -- red under: a placeholder's or a previewed button's tooltip shown without asking the row
        assertEqual(shown(mode[3]), "no,no", mode[1] .. ", off")
        mode[2](false)
    end
end)

test("settings review: [D-4] the cached switch follows a profile switch, and a login that finds it off", function()
    local NS = sending()
    NS.SchemaRuntime.Set("behavior.calloutTooltips", false)
    local start = NS.addon.db:GetCurrentProfile()
    NS.addon.db:SetProfile("Other")
    -- red under: a cache only the row's own write refreshes
    assertTrue(NS.PadRender.CalloutTips(), "the other profile has it on")
    NS.addon.db:SetProfile(start)
    assertFalse(NS.PadRender.CalloutTips())
    NS.db.profile.behavior.calloutTooltips = true
    NS.PadRender.ReadCalloutTips()
    NS.db.profile.behavior.calloutTooltips = false
    NS.addon:OnInitialize()
    assertFalse(NS.PadRender.CalloutTips(), "read at login")
end)

-- ── D-7, D-16: the words and the grayed rows of General and Auto-thank ──────────────────────────

test("settings review: [D-7] General's rows say what they do, whose they are and their default", function()
    local NS, _, m = T.enableAddon()
    assertEqual(tip(NS, m, "behavior.sounds"), "Play a sound when a callout is sent. Default: off.")
    local role = tip(NS, m, NS.addon.Settings.ROLE_PATH)
    assertTrue(role:find("^Per character: each character keeps its own%. ") ~= nil, role)
    -- red under: a stamp that leaves the live sentence out of the prefix (no default is said then)
    assertTrue(role:find("Automatic now: .+%. Default: Automatic%.$") ~= nil, role)
    assertTrue(tip(NS, m, "state.previewAs"):find(" Default: .+%.$") ~= nil, tip(NS, m, "state.previewAs"))
end)

test("settings review: [D-16] with auto-thank off, every row under the switch is gray and says so", function()
    local NS, _, m = T.enableAddon()
    local seen = 0
    for _, r in ipairs(NS.SchemaRuntime.AllRows()) do
        local path = r.path or ""
        if path:find("^thank%.") and path ~= "thank.enabled" and path ~= "thank.position" then
            seen = seen + 1
            NS.SchemaRuntime.Set("thank.enabled", false)
            assertTrue(r.disabledIf ~= nil and r.disabledIf() == true, path)
            assertTrue(tip(NS, m, path):find(" Needs Enable auto%-thank") ~= nil, path)
            NS.SchemaRuntime.Set("thank.enabled", true)
            if path ~= "thank.text" then assertFalse(r.disabledIf(), path .. " is live again") end
        end
    end
    assertEqual(seen, 18)
end)

test("settings review: [D-16] Whisper text is gray while only the emote is sent", function()
    local NS, _, m = T.enableAddon()
    local r = row(NS, "thank.text")
    for send, gray in pairs({ emote = true, line = false, both = false }) do
        NS.SchemaRuntime.Set("thank.send", send)
        assertEqual(r.disabledIf(), gray, send)
    end
    assertTrue(tip(NS, m, "thank.text"):find(
        "Needs Enable auto-thank, and Thank button sends set to Whisper or Both.", 1, true) ~= nil)
end)

test("settings review: [D-16] each place box names its place", function()
    local NS, _, m = T.enableAddon()
    local said = {}
    for _, kind in ipairs(NS.Resolver.TOKENS.content) do
        local words = tip(NS, m, "thank.content." .. kind)
        assertTrue(words:find("^Show thank toasts in ") ~= nil, words)
        assertNil(said[words:match("^[^.]+")], words)
        said[words:match("^[^.]+")] = true
    end
end)

-- ── D-8 to D-15: the member rows' words, on the Groups, Pad and Dial pages and in the callout editor ──

-- The member rows a page or the editor draws, by path.
local function memberRows(NS)
    local out = {}
    for _, r in ipairs(NS.SchemaRuntime.AllRows()) do
        local path = r.path or ""
        if path:find("^callout%.") or path:find("^group%.") or path:find("^pad%.") or path:find("^dial%.") then
            if r.type ~= "point" and r.type ~= "when" then out[#out + 1] = r end
        end
    end
    return out
end

-- Free text, an icon, a color: nothing a default sentence can name.
local NO_DEFAULT = { ["callout.name"] = true, ["callout.text"] = true, ["callout.macro"] = true,
    ["callout.icon"] = true, ["callout.iconColor"] = true, ["group.name"] = true, ["group.icon"] = true,
    ["group.iconColor"] = true, ["pad.name"] = true, ["dial.name"] = true }

test("settings review: [D-8..D-15] every member row says its default", function()
    local NS, _, m = T.enableAddon()
    local bare = {}
    for _, r in ipairs(memberRows(NS)) do
        local says = tip(NS, m, r.path):find("Default: ", 1, true) ~= nil
        if says == (NO_DEFAULT[r.path] == true) and r.type ~= "color" then bare[#bare + 1] = r.path end
    end
    -- red under: a hand-written row left out of Settings.StampWords
    assertEqual(table.concat(bare, ","), "")
    assertEqual(tip(NS, m, "callout.cooldown"), "After this callout is sent, it cannot be sent again for this long, "
        .. "and its buttons show a sweep. Profile default uses Callout cooldown (seconds) (the General page > Behavior). "
        .. "Default: Profile default.")
    assertEqual(tip(NS, m, "callout.marker"):match("Default: .+$"), "Default: None.")
    assertEqual(tip(NS, m, "group.parent"):match("Default: .+$"), "Default: None.")
    assertEqual(tip(NS, m, "pad.layout.scale"),
        "Scales this pad. Default: 1. Multiplied by Master scale on the General page > Master controls.")
    assertEqual(tip(NS, m, "pad.layout.spacing"):match("Default: .+$"),
        ("Default: %d px."):format(NS.Library.TEMPLATES.pad.layout.spacing))
    assertEqual(tip(NS, m, "pad.button.shineStrength"):match("Default: [^.]+%."),
        ("Default: %d%%."):format(NS.Library.TEMPLATES.pad.button.shineStrength))
end)

test("settings review: [D-9] Faded opacity is a percent, and gray while Fade is Never", function()
    local NS, _, m = T.enableAddon()
    local r = row(NS, "pad.look.fadeAlpha")
    NS.State.editing.pad = "p1"
    assertTrue(r.isPercent)
    local want = "Opacity of the pad while it is faded. Default: %d%%. Needs Fade."
    assertEqual(tip(NS, m, "pad.look.fadeAlpha"), want:format(r.default * 100 + 0.5))
    NS.SchemaRuntime.Set("pad.look.fade", "none", "p1")
    assertTrue(r.disabledIf())
    NS.SchemaRuntime.Set("pad.look.fade", "outOfCombat", "p1")
    assertFalse(r.disabledIf())
end)

test("settings review: [D-10..D-15] a pixel row names its unit, and no label runs past 40 characters", function()
    local NS, _, m = T.enableAddon()
    local bad = {}
    for _, r in ipairs(memberRows(NS)) do
        local words = tip(NS, m, r.path)
        if r.type == "number" and words:find("in pixels", 1, true) and not r.label:find("(px", 1, true) then
            bad[#bad + 1] = r.path
        end
        if #r.label > 40 then bad[#bad + 1] = r.path .. " is long" end
        if r.label:find("[Tt]int") or r.label:find("[Gg]ap$") then bad[#bad + 1] = r.path .. " word" end
    end
    assertEqual(table.concat(bad, ","), "")
end)

-- A row that a switch grays says which, unless its own companion does ("Use the skin's ...").
local COMPANION_SAYS = { borderStyle = true, borderSize = true, borderStyleFromSkin = true, font = true, fontFlags = true,
    fontShadow = true }

test("settings review: [D-10..D-15] a row a switch grays says what it needs", function()
    local NS, _, m = T.enableAddon()
    local bad = {}
    for _, r in ipairs(memberRows(NS)) do
        local gray = rawget(r, "disabledIf") ~= nil and not COMPANION_SAYS[r.path:match("[^.]+$")]
        if gray and not tip(NS, m, r.path):find(" Needs ", 1, true) then bad[#bad + 1] = r.path end
    end
    assertEqual(table.concat(bad, ","), "")
    for path, needs in pairs({
        ["dial.hub.lineWidth"] = "Needs Hub style set to Hollow ring or Target.",
        ["dial.slice.pointerSize"] = "Needs Show pointer.", ["dial.slice.useClassColorPointer"] = "Needs Show pointer.",
        ["dial.page.dotBorderColor"] = "Needs Dot border thickness above 0.",
        ["dial.page.dotBackPadding"] = "Needs Show indicator background.",
        ["dial.label.fontSize"] = "Needs Show slice labels.", ["dial.title.fontSize"] = "Needs Show group labels.",
        ["pad.icon.glowType"] = "Needs Show glow.", ["pad.icon.pixelLines"] = "Needs Show glow.",
        ["pad.layout.columns"] = "Needs Orientation set to Grid.",
        ["pad.button.shineTint"] = "Needs Shine look set to anything but None.",
    }) do
        local words = tip(NS, m, path)
        assertEqual(words:sub(-#needs), needs, path)
    end
    -- red under: the shine's own companion told to wait for the look it replaces
    assertNil(tip(NS, m, "pad.button.shineFromSkin"):find("Needs", 1, true))
end)

test("settings review: [SR-1] a multiplier is a scale: Sparkle scale on both Icons tabs", function()
    local NS, _, m = T.enableAddon()
    for _, path in ipairs({ "pad.icon.autocastScale", "dial.icon.autocastScale" }) do
        -- red under: the label that called it a size, the glossary's word for pixels
        assertEqual(row(NS, path).label, "Sparkle scale", path)
        assertEqual(tip(NS, m, path), "Scales the sparkles. Default: 1. Needs Show glow.", path)
    end
end)

test("settings review: [D-8] a control the page draws by hand says its default too", function()
    local NS = T.enableAddon()
    local said = NS.addon.Settings.RowTip(row(NS, "group.inheritWhen"))
    assertTrue(said:find("inherits. Default: on. Needs Parent group (Groups > General).", 1, true) ~= nil, said)
end)
