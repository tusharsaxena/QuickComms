-- tests/test_fade.lua — the window fade (LibKa0s#98; Ka0sAddonsCommonTasks
-- docs/2026-12-15-FADE_AND_FOLDED_MARKER, item FF-2, calls C1-C5 and C8).
--
-- General > Window carries the library's rows (Fade windows and displays, Fade-in and Fade-out
-- duration, and Tool window scale, LibKa0s#167) on the profile's `window` table, and this addon registers that table as its fade config,
-- so the library's own windows (debug console, perf panel, sim step panel, icon browser) follow it
-- too. Routed through the fader:
--   the Preview as window (modules/PreviewWindow.lua)  fades in and out; PW.IsShown is LOGICAL
--   each Comms Pad (modules/Pad.lua)                   fades IN only (a protected root, C4), to its own
--                                                      resting alpha (Master alpha x the pad's fade)
--   the callout popup (settings/CalloutPopup.lua)      fades in only; it closes at once (a modal, as the
--                                                      library's icon browser and skin picker)
-- Test mode and Preview as show a hidden pad through the same fade-in (TS-5, the 2026-12-16 test/sim re-look).
-- The kit runs every fade instantly (LIBKA0S_FADE_MODE); each case that watches the ramp sets the
-- library's live mode, steps it with W.FadeStep and restores the mode at the end.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }

local function near(a, b, msg)
    assertTrue(type(a) == "number" and math.abs(a - b) < 1e-6, (msg or "alpha") .. ": " .. tostring(a) .. " ~= " .. tostring(b))
end

local function live(inputs)
    local NS, m = T.enableAddon()
    NS.Situation.ReadInputs = function() return inputs or MPLUS end
    NS.Situation.RefreshNow("test")
    return NS, m, m.LibStub("LibKa0s-Widgets-1.0")
end

--- Run `fn` with the library's fades live (stepped by the case), then back to the kit's instant mode.
local function stepped(W, fn)
    W.FadeMode("live")
    local ok, err = pcall(fn)
    W.FadeFinish()
    W.FadeMode(nil)
    if not ok then error(err, 0) end
end

local function win(NS) return NS.PreviewWindow.__frame() end
local function root(NS) return NS.Pad.Instance("p1").root end

-- ── the Window tab ──────────────────────────────────────────────────────────────────────────

test("fade: General > Window carries the library's three fade rows on the profile, on at 0.2 s", function()
    local NS = live()
    local L = NS.L
    -- red under: no FadeRows in settings/SchemaRows.lua (no rows on the Window tab)
    for _, key in ipairs({ "fade", "fadeIn", "fadeOut" }) do
        local row = NS.SchemaRuntime.FindRow("window." .. key)
        assertTrue(row ~= nil, "row window." .. key)
        assertEqual(row.page, "general")
        assertEqual(row.group, L["Window"])
    end
    assertEqual(NS.SchemaRuntime.FindRow("window.fade").label, L["Fade windows and displays"])
    assertEqual(NS.SchemaRuntime.FindRow("window.fadeIn").label, L["Fade-in duration (s)"])
    assertEqual(NS.SchemaRuntime.FindRow("window.fadeOut").label, L["Fade-out duration (s)"])
    local row = NS.SchemaRuntime.FindRow("window.fadeIn")
    assertEqual(row.min, 0)
    assertEqual(row.max, 1)
    assertEqual(row.step, 0.05)
    -- Profile-scoped and additive (defaults/Profile.lua), so no schema step.
    assertEqual(NS.db.profile.window.fade, true)
    assertEqual(NS.db.profile.window.fadeIn, 0.2)
    assertEqual(NS.db.profile.window.fadeOut, 0.2)
end)

test("fade: the profile's window table is this addon's fade config, read at every fade", function()
    local NS, _, W = live()
    -- red under: no NS.RegisterFade in OnInitialize (FadeConfig answers the library defaults)
    NS.SchemaRuntime.Set("window.fadeIn", 0.5)
    NS.SchemaRuntime.Set("window.fadeOut", 0)
    local on, fin, fout = W.FadeConfig("QuickComms")
    assertTrue(on)
    near(fin, 0.5, "fade-in")
    near(fout, 0, "fade-out")
    NS.SchemaRuntime.Set("window.fade", false)
    on = W.FadeConfig("QuickComms")
    assertFalse(on, "off follows the row")
end)

-- ── Tool window scale and the composed tooltips (LibKa0s v1.148.0, RV-QC) ─────────────────────

test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale = true` (three rows), or no `window.toolScale` default
    local NS, _, W = live()
    local L, rows = NS.L, {}
    for _, r in ipairs(NS.SchemaRuntime.AllRows()) do
        if r.page == "general" and r.group == L["Window"] then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4)
    local row = rows[4]
    assertEqual(row.path, "window.toolScale")
    assertEqual(row.type, "number")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1)
    assertEqual(row.min, 0.5)
    assertEqual(row.max, 2)
    near(row.step, 0.05, "step")
    assertEqual(row.disabledIf, nil, "the fade switch does not dim it")
    assertEqual(NS.db.profile.window.toolScale, 1, "the profile default")
    assertEqual(W.ToolScale("QuickComms"), 1)
    NS.SchemaRuntime.Set("window.toolScale", 1.5)
    near(W.ToolScale("QuickComms"), 1.5, "the library reads the profile")
    NS.SchemaRuntime.Set("window.toolScale", 5)
    near(NS.db.profile.window.toolScale, 2, "a write past the range is held to it")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange put over the library's (the console keeps its size until reopened)
    local NS = live()
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    NS.SchemaRuntime.Set("window.toolScale", 1.5)
    NS.SchemaRuntime.Set("window.toolScale", 1)
    NS.DebugLog:Hide()
    assertEqual(#got, 2, "resized on each write, while open")
    near(got[1], 1.5, "first")
    near(got[2], 1, "second")
end)

-- LibKa0s#179 (v1.149.0): the tooltip is composed from the windows settings/SchemaRows.lua names. This addon
-- opens five of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: a TOOL_SCALE_TIP of ours (it wins over the composed text), `toolScale = true` (no window
    -- named), a window this addon cannot open named, one it opens left out, or masterScale left out
    local NS = live()
    local tip = NS.SchemaRuntime.FindRow("window.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, performance = true, icon = true,
                              ["skin picker"] = true, export = false, simulator = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(NS.SchemaRuntime.FindRow("scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, performance, icon and skin picker windows. " ..
        "Separate from Master scale.")
end)

-- LibKa0s#168: the library adds "Default: <value>." to a composed row's tooltip at the hover.
test("window tab: a composed row's tooltip says its default once", function()
    -- red under: a row rebuilt without the library's stamp, or words that already say the default
    local NS, m = live()
    local H = NS.addon.Settings.Helpers
    local ctx, tip = H.__panelFor("general"), m.GameTooltip
    for path, want in pairs({ scale = "Default: 1.", ["window.fadeIn"] = "Default: 0.2 seconds.",
                              ["window.toolScale"] = "Default: 1.",
                              -- reworded after the composer (settings/SchemaIcons.lua)
                              ["pad.icon.borderShow"] = "Default: off.", ["dial.icon.borderShow"] = "Default: off." }) do
        local widget, body = H.RenderField(ctx, NS.SchemaRuntime.FindRow(path), H.EnsureScroll(ctx)), ""
        tip.AddLine = function(_, text) body = body .. tostring(text) end
        widget:__fire("OnEnter")
        tip.AddLine = nil
        local _, n = body:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. body)
        assertTrue(body:find(want, 1, true) ~= nil, path .. ": " .. body)
    end
end)

-- ── the Preview as window ───────────────────────────────────────────────────────────────────

test("fade: the Preview as window fades in from 0 to its resting alpha", function()
    local NS, _, W = live()
    stepped(W, function()
        assertTrue(NS.Preview.SetPreviewAs("arena"))
        local f = win(NS)
        -- red under: PW.Sync's plain f:Show()
        assertTrue(f:IsShown())
        assertEqual(W.FadeIsFading(f), "in")
        near(f:GetAlpha(), 0, "starts at 0")
        W.FadeStep(0.1)
        near(f:GetAlpha(), 0.5, "half way at 0.1 s of 0.2 s")
        W.FadeStep(0.2)
        assertEqual(W.FadeIsFading(f), nil)
        near(f:GetAlpha(), 1, "resting")
        assertTrue(NS.PreviewWindow.IsShown())
    end)
end)

test("fade: ending the preview fades the window out; it reads hidden at once and hides at the end", function()
    local NS, _, W = live()
    NS.Preview.SetPreviewAs("arena")
    local f = win(NS)
    stepped(W, function()
        NS.Preview.SetPreviewAs(NS.Preview.OFF)
        -- red under: PW.Sync's plain frame:Hide() (hidden at once, no fade)
        assertEqual(W.FadeIsFading(f), "out")
        assertTrue(f:IsShown(), "still on screen while it fades")
        -- red under: PW.IsShown reading frame:IsShown()
        assertFalse(NS.PreviewWindow.IsShown(), "logically hidden from the start of the fade-out")
        W.FadeStep(0.25)
        assertFalse(f:IsShown(), "the real Hide at the end")
        near(f:GetAlpha(), 1, "the resting alpha put back on the hidden frame")
    end)
end)

test("fade: a preview started during the fade-out reverses it; the window is never hidden", function()
    local NS, _, W = live()
    NS.Preview.SetPreviewAs("arena")
    local f = win(NS)
    stepped(W, function()
        NS.Preview.SetPreviewAs(NS.Preview.OFF)
        W.FadeStep(0.1)
        local mid = f:GetAlpha()
        assertTrue(mid > 0 and mid < 1, "part way out")
        NS.Preview.SetPreviewAs("world")
        -- red under: PW.Sync's plain f:Show() (the fade-out still ends in a real Hide)
        assertEqual(W.FadeIsFading(f), "in")
        assertTrue(NS.PreviewWindow.IsShown())
        W.FadeStep(0.3)
        assertTrue(f:IsShown(), "never hidden")
        near(f:GetAlpha(), 1)
    end)
end)

test("fade: 0 s and the setting off show and hide the Preview as window at once", function()
    local NS, _, W = live()
    stepped(W, function()
        NS.SchemaRuntime.Set("window.fadeIn", 0)
        NS.Preview.SetPreviewAs("arena")
        local f = win(NS)
        -- red under: an unregistered config (the library's 0.2 s would fade it)
        assertEqual(W.FadeIsFading(f), nil, "0 s: no fade-in")
        near(f:GetAlpha(), 1)
        NS.SchemaRuntime.Set("window.fade", false)
        NS.Preview.SetPreviewAs(NS.Preview.OFF)
        assertFalse(f:IsShown(), "off: hidden at once")
        assertEqual(W.FadeIsFading(f), nil)
    end)
end)

-- ── the Comms Pads (protected: fade in only) ────────────────────────────────────────────────

test("fade: a pad shown again fades in to its resting alpha; hiding it is immediate", function()
    local NS, _, W = live()
    local r = root(NS)
    assertTrue(r:IsShown(), "shown on a fresh addon")
    stepped(W, function()
        NS.SlashVerbs.TogglePads()
        -- A protected root: no fade-out (C4), the driver hides it at once.
        assertFalse(r:IsShown(), "hidden at once")
        assertEqual(W.FadeIsFading(r), nil)
        NS.SlashVerbs.TogglePads()
        -- red under: finishApply's driver alone (the pad pops in at full alpha)
        assertTrue(r:IsShown())
        assertEqual(W.FadeIsFading(r), "in")
        near(r:GetAlpha(), 0, "starts at 0")
        W.FadeStep(0.3)
        assertEqual(W.FadeIsFading(r), nil)
        near(r:GetAlpha(), 1, "resting")
    end)
end)

test("fade: a pad's fade-in ends at Master alpha, and an alpha change mid-fade does not snap it", function()
    local NS, _, W = live()
    NS.SchemaRuntime.Set("alpha", 0.5)
    local r = root(NS)
    near(r:GetAlpha(), 0.5, "the master alpha at rest")
    stepped(W, function()
        NS.SlashVerbs.TogglePads()
        NS.SlashVerbs.TogglePads()
        assertEqual(W.FadeIsFading(r), "in")
        W.FadeStep(0.1)
        near(r:GetAlpha(), 0.25, "half way to 0.5")
        -- A hover repaints the pad's alpha: while the fade runs, the fader owns it.
        -- red under: Pad.ApplyAlpha's SetAlpha during the fade (a jump to 0.5)
        NS.Pad.SetHover("p1", true)
        near(r:GetAlpha(), 0.25, "no snap mid-fade")
        NS.Pad.SetHover("p1", false)
        W.FadeStep(0.3)
        -- red under: a fader with no `alpha` spec (it would end at 1)
        near(r:GetAlpha(), 0.5, "ends at the master alpha")
    end)
end)

test("fade: a pad that stays hidden is never shown for a frame, and nothing fades in combat", function()
    local NS, m, W = live()
    local r = root(NS)
    stepped(W, function()
        NS.SlashVerbs.ClosePad("p1")
        assertFalse(r:IsShown())
        local shows = 0
        local show = r.Show
        r.Show = function(self, ...)
            shows = shows + 1
            return show(self, ...)
        end
        NS.Surfaces.ApplyAll("test")
        -- red under: a FadeShow ahead of every driver, whatever it says
        assertEqual(shows, 0, "a hidden pad's re-apply never shows it")
        NS.SlashVerbs.ShowPad("p1")
        assertTrue(r:IsShown())
        m.__setCombat(false)
        m.__fire("PLAYER_REGEN_DISABLED")
        m.__setCombat(true)
        -- The library ends a secure frame's fade when combat starts (C4).
        assertEqual(W.FadeIsFading(r), nil)
        near(r:GetAlpha(), 1)
    end)
end)

-- The 2026-12-16 test/sim re-look (docs/test-sim/2026-12-16, TS-5; preview-mode, *A display fades in and out*):
-- test mode and Preview as show a pad its visibility hid (PL.VisibilityDriver answers "show" for a test plan)
-- through finishApply's FadeShow, and the strip that carries the mode's word is drawn at full alpha over the
-- fading root. It pins behavior that already met the rule, so its falsifiability is shown by planted breaks
-- (04_PLAN.md).
test("fade: [TS-5] test mode and Preview as fade in a pad its visibility hid; ending them hides it at once; the strip's mode label stays opaque", function()
    -- The kit's layer survey (tests/_kit/mock_layers.lua) records the strip's ignoreParentAlpha.
    local NS, m = T.enableAddon({ mock = function(mk) dofile("tests/_kit/mock_layers.lua")(mk) end })
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    local W, L = m.LibStub("LibKa0s-Widgets-1.0"), NS.L
    NS.db.profile.pads.p1.look.visibility = "inCombat"
    NS.Surfaces.ApplyAll("test")
    local inst = NS.Pad.Instance("p1")
    local r = inst.root
    assertFalse(r:IsShown(), "In combat only, out of combat: hidden")
    local modes = {
        { L["TEST MODE"], function(on) return NS.Preview.SetTestMode(on) end },
        { L["PREVIEW"], function(on) return NS.Preview.SetPreviewAs(on and "world" or NS.Preview.OFF) end },
    }
    for _, mode in ipairs(modes) do
        local word, set = mode[1], mode[2]
        stepped(W, function()
            assertTrue(set(true), word .. " starts")
            -- red under: a mode route that registers the driver without finishApply's FadeShow (the pad
            -- pops in at full alpha)
            assertTrue(r:IsShown(), word .. ": shown")
            assertEqual(W.FadeIsFading(r), "in", word .. ": fades in")
            near(r:GetAlpha(), 0, word .. ": from 0")
            local label = inst.handle.label:GetText()
            assertTrue(label:find(word, 1, true) ~= nil, word .. ": the strip reads " .. tostring(label))
            assertTrue(inst.handle:IsShown(), word .. ": the strip shows")
            -- red under: a strip without ignoreParentAlpha (it would fade with the root)
            assertTrue(m.__layers(inst.handle).ignoreParentAlpha, word .. ": the strip is drawn at full alpha")
            W.FadeStep(0.3)
            assertEqual(W.FadeIsFading(r), nil, word .. ": at rest")
            near(r:GetAlpha(), 1, word .. ": resting")
            assertTrue(set(false), word .. " ends")
            -- A protected root: no fade-out (C4), the driver hides it at once.
            assertFalse(r:IsShown(), word .. ": hidden at once when it ends")
            assertEqual(W.FadeIsFading(r), nil, word .. ": no fade-out")
        end)
    end
    assertEqual(#m.blocked, 0)
end)

-- ── the callout popup (fade in only) ────────────────────────────────────────────────────────

test("fade: the callout popup fades in on Open and closes at once", function()
    local NS, m, W = live()
    local P = dofile("tests/page_helpers.lua")(NS, m)
    m.SettingsPanel:Show()
    local Pop = NS.addon.Settings.CalloutPopup
    local gid = NS.Library.CreateGroup({ name = "Mine" })
    stepped(W, function()
        P.during(function() assertTrue(Pop.Open(gid)) end)
        -- red under: Pop.Open's plain catcher Show
        assertEqual(W.FadeIsFading(Pop.catcher), "in")
        near(Pop.catcher:GetAlpha(), 0, "starts at 0")
        W.FadeStep(0.3)
        near(Pop.catcher:GetAlpha(), 1)
        Pop.Cancel()
        assertFalse(Pop.catcher:IsShown(), "closed at once")
        assertEqual(W.FadeIsFading(Pop.catcher), nil)
    end)
end)
