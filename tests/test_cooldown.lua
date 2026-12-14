-- tests/test_cooldown.lua — the callout cooldown (QC-3, QuickComms#3; owner ruling 2026-12-13: profile
-- default off, per-callout override, enforced in the WrapScript pre-snippet where the restricted
-- environment keeps time, else out of combat with an advisory sweep in combat): modules/Cooldown.lua,
-- SendEngine's wrap, PreClick hold and press, the pad and dial sweeps, the rows and the popup.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local D = dofile("tests/dial_helpers.lua")

local function combat(m, on)
    if on then
        m.__setCombat(false)
        m.__fire("PLAYER_REGEN_DISABLED")
        m.__setCombat(true)
    else
        m.__setCombat(false)
        m.__fire("PLAYER_REGEN_ENABLED")
    end
end

local META = { calloutId = "c1", surfaceId = "p1", name = "Pull", chatTypes = { "PARTY" },
    actions = { { kind = "line", chatType = "PARTY" } }, cooldown = 5 }

local function armed(NS, m, meta)
    local b = NS.SendEngine.NewButton(m.UIParent)
    NS.SendEngine.Arm(b, "/p Pulling", meta or META)
    return b
end

-- Record what the button's sweep was last set to (the mock's Cooldown frame is a stub).
local function watchSweep(b)
    local s = b.qcSweep
    assertTrue(s ~= nil, "the button has a sweep")
    rawset(s, "SetCooldown", function(self, start, duration) self.__cd = { start, duration } return self end)
    return s
end

-- ── the data ────────────────────────────────────────────────────────────────────────────────

test("cooldown: Valid takes none, the default and whole seconds 0 to 60; For reads own, else the profile's", function()
    local NS = T.enableAddon()
    local CD = NS.Cooldown
    assertTrue(CD.Valid(nil)) assertTrue(CD.Valid(false)) assertTrue(CD.Valid(0)) assertTrue(CD.Valid(60))
    assertFalse(CD.Valid(61)) assertFalse(CD.Valid(-1)) assertFalse(CD.Valid(2.5)) assertFalse(CD.Valid("5"))
    assertEqual(CD.For({}), 0, "the profile's default is off")
    NS.SchemaRuntime.Set("behavior.calloutCooldown", 4)
    assertEqual(CD.For({}), 4)
    assertEqual(CD.For({ cooldown = false }), 4)
    -- red under: For reading the profile's default first
    assertEqual(CD.For({ cooldown = 0 }), 0, "a callout's own none beats the default")
    assertEqual(CD.For({ cooldown = 10 }), 10)
end)

test("cooldown: the profile row clamps into 0-60 whole seconds, and the callout row takes -1 as the default", function()
    local NS = T.enableAddon()
    local S = NS.SchemaRuntime
    S.Set("behavior.calloutCooldown", 99)
    assertEqual(NS.Setting("behavior.calloutCooldown"), 60)
    S.Set("behavior.calloutCooldown", 2.4)
    assertEqual(NS.Setting("behavior.calloutCooldown"), 2)
    local id = NS.Library.CreateCallout({ name = "Pull", text = "Pull", channel = "party" })
    assertTrue((S.Set("callout.cooldown", 10, id)))
    assertEqual(NS.db.profile.callouts[id].cooldown, 10)
    assertTrue((S.Set("callout.cooldown", -1, id)))
    assertTrue(not NS.db.profile.callouts[id].cooldown, "the profile's default")
    local ok = S.Set("callout.cooldown", 99, id)
    assertFalse(ok, "past 60 is refused")
end)

test("cooldown: a created callout keeps its cooldown, a copy too; a bad one is refused", function()
    local NS = T.enableAddon()
    local Lib = NS.Library
    local id = Lib.CreateCallout({ name = "Pull", text = "Pull", channel = "party", cooldown = 0 })
    assertEqual(NS.db.profile.callouts[id].cooldown, 0, "0 is kept, not dropped as none")
    local _, why = Lib.CreateCallout({ name = "Bad", text = "x", channel = "party", cooldown = 600 })
    assertEqual(why, "badCooldown")
    assertTrue(Lib.TEMPLATES.callout.cooldown == false)
end)

-- ── the send engine ─────────────────────────────────────────────────────────────────────────

test("cooldown: Arm writes qc-cd, qc-cdkey and qc-cddown; no cooldown and Disarm write none", function()
    local NS, m = T.enableAddon()
    local b = armed(NS, m)
    assertEqual(b:GetAttribute("qc-cd"), 5)
    assertEqual(b:GetAttribute("qc-cdkey"), "c1")
    assertEqual(b:GetAttribute("qc-cddown"), NS.Compat.UseKeyDown())
    NS.SendEngine.Arm(b, "/p Pulling", { calloutId = "c1", actions = META.actions })
    assertNil(b:GetAttribute("qc-cd"))
    assertNil(b:GetAttribute("qc-cdkey"))
    NS.SendEngine.Arm(b, "/p Pulling", META)
    NS.SendEngine.Disarm(b)
    -- red under: Disarm leaving qc-cd (its click would stamp a cooldown with nothing sent)
    assertNil(b:GetAttribute("qc-cd"))
end)

test("cooldown: every send button is wrapped by the cooldown header, before its hooks", function()
    local NS, m = T.enableAddon()
    local b = NS.SendEngine.NewButton(m.UIParent)
    assertTrue(b ~= nil, "the mock's WrapScript raises on a wrap after a hook")
    local h = NS.SendEngine.CooldownHeader()
    assertEqual(h:GetName(), "QuickCommsCooldown")
    assertTrue(NS.SendEngine.SecureClock(), "the mock's restricted environment has GetTime")
end)

test("cooldown: out of combat a second press inside the cooldown sends nothing, then one after it sends", function()
    local NS, m = T.enableAddon()
    local b = armed(NS, m)
    local pressed = 0
    b.qcOnPress = function() pressed = pressed + 1 end
    m.__now = 100
    m.__click(b)
    assertEqual(#m.sentMacros, 1)
    m.__now = 103
    m.__click(b)
    -- red under: no PreClick hold and no snippet (the macro runs again)
    assertEqual(#m.sentMacros, 1, "refused")
    assertEqual(pressed, 1, "no dim, no guard stamp")
    assertEqual(NS.SendEngine.GuardState().last, 100)
    assertEqual(b:GetAttribute("type"), "macro", "PostClick put the type back")
    m.__now = 105.1
    m.__click(b)
    assertEqual(#m.sentMacros, 2)
    assertEqual(#m.blocked, 0)
end)

test("cooldown: a client with no restricted clock still refuses out of combat (the PreClick hold)", function()
    local NS, m = T.enableAddon()
    m.restrictedClock = false
    local b = armed(NS, m)
    assertFalse(NS.SendEngine.SecureClock())
    m.__now = 100
    m.__click(b)
    m.__now = 101
    m.__click(b)
    assertEqual(#m.sentMacros, 1)
    assertEqual(b:GetAttribute("type"), "macro")
end)

test("cooldown: in combat the restricted snippet refuses a cooling press, with nothing blocked", function()
    local NS, m = T.enableAddon()
    local b = armed(NS, m)
    combat(m, true)
    m.__now = 100
    m.__click(b)
    m.__now = 102
    m.__click(b)
    -- red under: an empty CD.SNIPPET (only the out-of-combat hold)
    assertEqual(#m.sentMacros, 1)
    assertEqual(NS.SendEngine.EchoState().pending, 1, "the refused press awaits no echo")
    m.__now = 105.5
    m.__click(b)
    assertEqual(#m.sentMacros, 2)
    assertEqual(#m.blocked, 0)
    combat(m, false)
end)

test("cooldown: in combat with no restricted clock the press sends and restarts the sweep (advisory)", function()
    local NS, m = T.enableAddon()
    m.restrictedClock = false
    local b = armed(NS, m)
    local s = watchSweep(b)
    combat(m, true)
    m.__now = 100
    m.__click(b)
    m.__now = 102
    m.__click(b)
    assertEqual(#m.sentMacros, 2, "the macro ran: the cooldown cannot refuse it")
    assertEqual(s.__cd[1], 102, "the sweep restarted at the second send")
    assertEqual(s.__cd[2], 5)
    assertEqual(#m.blocked, 0)
    combat(m, false)
end)

test("cooldown: a length changed while cooling holds both halves to the new length (QC-REV)", function()
    local NS, m = T.enableAddon()
    local b = armed(NS, m)
    local pressed = 0
    b.qcOnPress = function() pressed = pressed + 1 end
    local s = watchSweep(b)
    m.__now = 100
    m.__click(b)
    assertEqual(#m.sentMacros, 1)
    -- the callout's cooldown goes from 5 to 10 seconds mid-sweep (a rebuild re-arms the button)
    local longer = {}
    for k, v in pairs(META) do longer[k] = v end
    longer.cooldown = 10
    NS.SendEngine.Arm(b, "/p Pulling", longer)
    assertEqual(s.__cd[2], 10, "the sweep shows the new length")
    m.__now = 106
    m.__click(b)
    -- red under: the insecure half reading the stamp's old 5 s (a press counted that never sent)
    assertEqual(#m.sentMacros, 1, "refused: 6 s into a 10 s cooldown")
    assertEqual(pressed, 1, "no press counted for the refused click")
    combat(m, true)
    m.__click(b)
    assertEqual(#m.sentMacros, 1, "the restricted half refuses too")
    assertEqual(pressed, 1)
    m.__now = 110.5
    m.__click(b)
    assertEqual(#m.sentMacros, 2)
    assertEqual(pressed, 2)
    assertEqual(#m.blocked, 0)
    combat(m, false)
end)

test("cooldown: two buttons of one callout share it, and both show the sweep", function()
    local NS, m = T.enableAddon()
    local a, b = armed(NS, m), armed(NS, m)
    local other = armed(NS, m, { calloutId = "c9", surfaceId = "p1", name = "Other", chatTypes = { "PARTY" },
        actions = META.actions, cooldown = 5 })
    local sa, sb, so = watchSweep(a), watchSweep(b), watchSweep(other)
    m.__now = 100
    m.__click(a)
    assertEqual(sa.__cd[1], 100)
    assertEqual(sb.__cd[1], 100, "the other button of the same callout")
    assertNil(so.__cd, "another callout's button")
    m.__now = 101
    m.__click(b)
    assertEqual(#m.sentMacros, 1, "the same callout from another button is refused")
    m.__click(other)
    assertEqual(#m.sentMacros, 2, "another callout is not")
end)

test("cooldown: a callout with none (0) keeps no sweep and never refuses", function()
    local NS, m = T.enableAddon()
    local b = armed(NS, m, { calloutId = "c2", surfaceId = "p1", name = "Hi", chatTypes = { "PARTY" },
        actions = META.actions, cooldown = 0 })
    assertNil(b.qcSweep)
    m.__now = 100
    m.__click(b)
    m.__now = 100.1
    m.__click(b)
    assertEqual(#m.sentMacros, 2)
end)

-- ── the pad and the dial ────────────────────────────────────────────────────────────────────

local function pad()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return { inGroup = false } end
    NS.Situation.RefreshNow("test")
    local Lib = NS.Library
    local own = Lib.CreateCallout({ name = "Own", text = "own", channel = "say", cooldown = 10 })
    local none = Lib.CreateCallout({ name = "None", text = "none", channel = "say", cooldown = 0 })
    local plain = Lib.CreateCallout({ name = "Plain", text = "plain", channel = "say" })
    Lib.AddGroupToSurface("pad", "p1", Lib.CreateGroup({ name = "Mine", callouts = { own, none, plain } }), 1)
    return NS, m, own, none, plain
end

local function button(NS, cid) return NS.Pad.ButtonsFor("p1", cid)[1] end

test("cooldown: a pad bakes each callout's cooldown, and the profile's default reaches the rest", function()
    local NS, _, own, none, plain = pad()
    assertEqual(button(NS, own):GetAttribute("qc-cd"), 10)
    assertNil(button(NS, none):GetAttribute("qc-cd"))
    assertNil(button(NS, plain):GetAttribute("qc-cd"), "the default is off")
    NS.SchemaRuntime.Set("behavior.calloutCooldown", 3)
    -- red under: the row without onChange = rebuild
    assertEqual(button(NS, plain):GetAttribute("qc-cd"), 3)
    assertEqual(button(NS, own):GetAttribute("qc-cd"), 10, "its own wins")
    assertNil(button(NS, none):GetAttribute("qc-cd"), "its none wins")
end)

test("cooldown: a pad press is refused inside the cooldown and a rebuild keeps the sweep running", function()
    local NS, m, own = pad()
    local b = button(NS, own)
    m.__now = 50
    m.__click(b)
    m.__now = 52
    m.__click(b)
    assertEqual(#m.sentMacros, 1)
    NS.SchemaRuntime.Set("behavior.calloutCooldown", 1)   -- a rebuild
    local again = button(NS, own)
    local s = again.qcSweep
    rawset(s, "SetCooldown", function(self, start, duration) self.__cd = { start, duration } return self end)
    NS.Cooldown.Attach(again, again.qcMeta)
    assertEqual(s.__cd[1], 50)
    assertEqual(s.__cd[2], 10)
end)

test("cooldown: a dial wedge has a round sweep, and its callout's cooldown refuses a second send", function()
    local NS, m = D.live()
    local cid = T.seeded(NS, "bi.mplus.pull")
    NS.db.profile.callouts[cid].cooldown = 8
    assertTrue(NS.Dial.Apply(1, "d2", D.planOf(NS)))
    local w = NS.Dial.WedgesFor("d2", cid)[1]
    assertEqual(w:GetAttribute("qc-cd"), 8)
    assertEqual(w.qcRoundSweep, NS.DialLayout.WEDGE)
    assertTrue(w.qcSweep ~= nil)
    local inst = NS.Dial.Instance("d2")
    m.__now = 10
    m.__click(inst.header, "Toggle")
    m.__click(w)
    assertEqual(#m.sentMacros, 1)
    m.__now = 12
    m.__click(inst.header, "Toggle")
    m.__click(w)
    assertEqual(#m.sentMacros, 1, "refused")
    combat(m, true)
    m.__now = 14
    if not NS.Dial.IsOpen("d2") then m.__click(inst.header, "Toggle") end
    m.__click(w)
    -- red under: the cooldown wrap outside the dial's (the dial's pre never sees the click)
    assertEqual(#m.sentMacros, 1, "refused in combat by the snippet")
    assertEqual(#m.blocked, 0)
    combat(m, false)
end)

-- ── the popup ───────────────────────────────────────────────────────────────────────────────

local function popup()
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local P = dofile("tests/page_helpers.lua")(NS, m)
    m.SettingsPanel:Show()
    return NS, m, P, NS.addon.Settings.CalloutPopup
end

test("cooldown: the popup's Cooldown shows Profile default, and Save writes a pick and the default back", function()
    local NS, _, P, Pop = popup()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local cid = NS.Library.CreateCalloutIn(gid, { name = "Pull", text = "Pull", channel = "party" })
    local w = P.during(function() Pop.Open(gid, cid) end)
    local dd = P.find(w, "Dropdown", NS.L["Cooldown"])
    assertTrue(dd ~= nil, "a Cooldown dropdown")
    assertEqual(dd.value, -1, "Profile default")
    dd:__fire("OnValueChanged", 15)
    assertTrue(Pop.Save())
    assertEqual(NS.db.profile.callouts[cid].cooldown, 15)
    w = P.during(function() Pop.Open(gid, cid) end)
    assertEqual(P.find(w, "Dropdown", NS.L["Cooldown"]).value, 15)
    P.find(w, "Dropdown", NS.L["Cooldown"]):__fire("OnValueChanged", -1)
    assertTrue(Pop.Save())
    assertTrue(not NS.db.profile.callouts[cid].cooldown, "back to the profile's default")
end)

test("cooldown: Add saves the cooldown picked, None as 0", function()
    local NS, _, P, Pop = popup()
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    local w = P.during(function() Pop.Open(gid) end)
    P.find(w, "EditBox", "Name"):__fire("OnEnterPressed", "Pull")
    P.find(w, "MultiLineEditBox", "Text"):__fire("OnTextChanged", "Pulling")
    P.find(w, "Dropdown", NS.L["Cooldown"]):__fire("OnValueChanged", 0)
    assertTrue(Pop.Save())
    local found
    for _, c in pairs(NS.db.profile.callouts) do
        if c.name == "Pull" then found = c end
    end
    assertTrue(found ~= nil)
    assertEqual(found.cooldown, 0)
end)
