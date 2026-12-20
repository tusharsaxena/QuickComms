-- tests/test_skin_windows.lua — the windows Quick Comms draws, painted through its skin facade (QC-02;
-- skinning-§1, §2, anti-pattern #107): the Preview window, the modal window the callout popup and the
-- icon browser are built in (settings/ModalWindow.lua), and the two windows' own chrome.
--
-- What this addon owes and nothing the library pins itself: each window is handed to the owner's
-- primitives with the options DECISIONS rules (the Preview window a Shell with its title in the top
-- bar, D9; the modal window's template chrome skinned under every skin, Ka0s Default included since
-- LibKa0s v1.81.0 retired the stock look, X10 / R-2; the icon browser's scroller a skin ScrollBar,
-- D3), every color the host
-- draws itself reads a token (the library's, or this addon's own qc.* where Ka0s Default's pixel has
-- no exact library token, X1), each answers today's pixels under Ka0s Default and moves with a skin
-- switch, and no color literal is left in these files.
--
-- Colors are read through the kit's paint recorder (tests/_kit/mock_paint.lua), installed on each
-- case's mock before any window is built (every window is built on its first show). Every case builds
-- its own instance, so nothing leaks between cases.

local T = _G.QUICKCOMMS_TEST
local test, assertEqual, assertTrue, assertFalse, fail = T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.fail

local OWNER = "QuickComms"
local OTHER = "obsidian"

-- ── the literal gate, over the window files, the HUD's (QC-03) and the settings pages' (QC-04) ──

local FILES = {
    "modules/PreviewWindow.lua",
    "settings/ModalWindow.lua",
    "settings/CalloutPopup.lua",
    "settings/IconBrowser.lua",
    -- QC-03: the HUD (tests/test_skin_hud.lua holds what each draws)
    "modules/Pad.lua",
    "modules/Pad_Render.lua",
    "modules/Pad_Layout.lua",
    "modules/Dial.lua",
    "modules/Dial_Render.lua",
    "modules/Dial_Slices.lua",
    "modules/IconStyle.lua",
    "modules/Glow.lua",
    -- #19's toast seam: the library paints the toast in this addon's skin (d.owner); the toast host
    -- paints its own strings and its Thank button (SD-SK-QC.1, SD-SK-QC.2)
    "core/ToastSetup.lua",
    "modules/AutoThank_Toast.lua",
    -- QC-04: the settings pages QuickComms draws rows on itself (tests/test_skin_tools.lua holds
    -- their AceGUI widgets; the schema files are data and carry no color)
    "settings/Panel.lua",
    "settings/Pads.lua",
    "settings/Dials.lua",
    "settings/Callouts.lua",
    "settings/Groups.lua",
    "settings/Groups_When.lua",
    "settings/Editors.lua",
    "settings/Profiles.lua",
}

-- call name -> the argument positions that hold color components (LootHistory's gate, LH-05).
local COLOR_ARGS = {
    SetTextColor = { 1, 2, 3 }, SetColorTexture = { 1, 2, 3 }, SetVertexColor = { 1, 2, 3 },
    SetBackdropColor = { 1, 2, 3 }, SetBackdropBorderColor = { 1, 2, 3 },
    AddLine = { 2, 3, 4 }, AddDoubleLine = { 3, 4, 5, 6, 7, 8 }, SetText = { 2, 3, 4 },
}

-- What is not chrome: each entry names one file, a plain substring the line carries, and why. An
-- entry that matches nothing fails the gate, so the list cannot outlive what it excuses.
local ALLOW = {
    { file = "modules/Pad_Render.lua", find = "L[\"Channel: %s\"]",
      why = "the channel's name in WoW's chat-type color: a game-meaning color (rung 4)" },
    { file = "modules/Pad_Render.lua", find = "t:SetVertexColor(1, 1, 1, 1)",
      why = "a button's flat body clearing a texture's tint: white draws the color texture as painted" },
    { file = "modules/Pad_Render.lua", find = "NO_INNER =",
      why = "a cleared inner line: no color is drawn, under any skin" },
    { file = "modules/Dial_Slices.lua", find = "BLACK =",
      why = "the shine overlay's shading: the player's shine art, never skinned (DECISIONS QuickComms D6)" },
    { file = "settings/Groups.lua", find = "|cff%s%s|r",
      why = "a callout's channel, and its emote, in WoW's chat-type color: a game-meaning color (rung 4)" },
    { file = "settings/Editors.lua", find = "if w.image then w.image:SetVertexColor(1, 1, 1, 1) end",
      why = "a pooled Label's image put back to AceGUI's stock white on release: no color is drawn" },
}

local function code(line) return (line:gsub("%-%-.*$", "")) end

--- Split a call's argument list at its top-level commas (parens, braces and quotes nest).
local function splitArgs(s)
    local args, depth, buf, quote = {}, 0, {}, nil
    local i = 1
    while i <= #s do
        local c = s:sub(i, i)
        if quote then
            buf[#buf + 1] = c
            if c == "\\" then buf[#buf + 1] = s:sub(i + 1, i + 1); i = i + 1
            elseif c == quote then quote = nil end
        elseif c == '"' or c == "'" then quote = c; buf[#buf + 1] = c
        elseif c == "(" or c == "{" or c == "[" then depth = depth + 1; buf[#buf + 1] = c
        elseif c == ")" or c == "}" or c == "]" then depth = depth - 1; buf[#buf + 1] = c
        elseif c == "," and depth == 0 then args[#args + 1] = table.concat(buf); buf = {}
        else buf[#buf + 1] = c end
        i = i + 1
    end
    args[#args + 1] = table.concat(buf)
    return args
end

local function isNumber(arg) return arg:match("^%s*%-?%d*%.?%d+%s*$") ~= nil end

-- A color table literal: three or four numbers in braces, the shape every typed look value had here
-- (`local GOLD = { 1, 0.82, 0 }`).
local COLOR_TABLE = "{%s*%-?%d*%.?%d+%s*,%s*%-?%d*%.?%d+%s*,%s*%-?%d*%.?%d+%s*[,}]"

--- Every offending line of one source text: { line = n, text = what was found }.
local function scan(src)
    local lines, hits = {}, {}
    for ln in (src .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = code(ln) end
    local stripped = table.concat(lines, "\n")
    for name, positions in pairs(COLOR_ARGS) do
        local init = 1
        while true do
            local s, e, args = stripped:find("[:%.]" .. name .. "%s*(%b())", init)
            if not s then break end
            init = e + 1
            local list = splitArgs(args:sub(2, -2))
            for _, p in ipairs(positions) do
                if list[p] and isNumber(list[p]) then
                    local n = select(2, stripped:sub(1, s):gsub("\n", "")) + 1
                    hits[#hits + 1] = { line = n, text = lines[n] }
                    break
                end
            end
        end
    end
    for n, ln in ipairs(lines) do
        if ln:find("|c[fF][fF]") or ln:find(COLOR_TABLE) then hits[#hits + 1] = { line = n, text = ln } end
    end
    return hits
end

local function readAll(path)
    local f = io.open((T.root or ".") .. "/" .. path, "rb")
    if not f then fail("skin literal gate: cannot read " .. path) end
    local s = f:read("*a")
    f:close()
    return s
end

test("skin windows: no color literal is left in the window files", function()
    -- red under: any typed look value in these files (`fs:SetTextColor(0.9, 0.9, 0.92)`, `|cffff4040`,
    -- `local GOLD = { 1, 0.82, 0 }`): it would draw Ka0s Default's pixel under every skin.
    local bad, used = {}, {}
    for _, path in ipairs(FILES) do
        for _, h in ipairs(scan(readAll(path))) do
            local ok = false
            for i, a in ipairs(ALLOW) do
                if a.file == path and h.text:find(a.find, 1, true) then used[i], ok = true, true end
            end
            if not ok then bad[#bad + 1] = ("%s:%d: %s"):format(path, h.line, (h.text:gsub("^%s+", ""))) end
        end
    end
    assertEqual(#bad, 0, "hard-coded colors the skin cannot reach (read a token through NS.Skin / "
        .. "NS.SkinColor / NS.SkinEscape, or add an allow-list entry with its reason):\n  "
        .. table.concat(bad, "\n  "))
    for i, a in ipairs(ALLOW) do
        assertTrue(used[i], ("stale allow-list entry: %s %q matches nothing"):format(a.file, a.find))
    end
end)

test("skin windows: the literal gate is falsifiable: a planted literal of each shape is reported", function()
    local planted = table.concat({
        "local x = 1",
        "fs:SetTextColor(0.85, 0.85, 0.85)",
        "tex:SetColorTexture(r, g,",
        "  0.5, 1)",
        'tt:AddLine("n records", 0.7, 0.7, 0.7)',
        'tt:AddDoubleLine("a", "b", r, g, b, 1, 1, 1)',
        'local s = "|cff808080(none)|r"',
        "local GOLD = { 1, 0.82, 0 }",
        "fs:SetTextColor(NS.SkinColor(\"text.body\"))   -- 0.9, 0.9, 0.9 in a comment",
        "tex:SetColorTexture(r, g, b, 0.95)",
        "-- |cffffffff in a comment",
        "local INSET = { left = 8, top = 24 }",
    }, "\n")
    local lines = {}
    for _, h in ipairs(scan(planted)) do lines[#lines + 1] = h.line end
    table.sort(lines)
    assertEqual(table.concat(lines, ","), "2,3,5,6,7,8",
        "the literal lines and only those (a token call, an alpha literal and a comment pass)")
end)

-- ── helpers ──────────────────────────────────────────────────────────────────────────────────────

local function near(a, b) return math.abs((a or 1) - (b or 1)) < 1e-6 end

local function assertColor(got, want, what)
    assertTrue(type(got) == "table", what .. ": nothing painted")
    assertTrue(type(want) == "table", what .. ": no token value to compare")
    for i = 1, 4 do
        assertTrue(near(got[i], want[i]),
            ("%s[%d]: got %s, want %s"):format(what, i, tostring(got[i]), tostring(want[i])))
    end
end

-- The mask calls the dial's round art makes (modules/Dial_Slices.lua), which the paint recorder's
-- regions do not model: answered as no-ops on every texture made from here on, so the dial a
-- preview shows can be built under the recorder. Nothing here asserts a mask.
local MASK_CALLS = { "AddMaskTexture", "RemoveMaskTexture", "SetMask" }

local function maskable(m)
    local create = m.CreateFrame
    m.CreateFrame = function(...)
        local f = create(...)
        local make = rawget(f, "CreateTexture")
        if make then
            rawset(f, "CreateTexture", function(self, ...)
                local t = make(self, ...)
                for _, name in ipairs(MASK_CALLS) do rawset(t, name, function() end) end
                return t
            end)
        end
        return f
    end
end

--- An enabled instance with the paint recorder on, the settings window up and nothing previewed.
local function boot(mock)
    local NS, m = T.enableAddon(mock and { mock = mock } or nil)
    dofile("tests/_kit/mock_paint.lua")(m)
    -- This suite reads paint. The animations' ghost reads rects the recorder's regions do not model,
    -- and tests/test_anim_surfaces.lua covers it, so the preview dial here opens at once.
    NS.Anim.Open, NS.Anim.Close = function() return false end, function() return false end
    maskable(m)
    NS.Situation.ReadInputs = function() return {} end
    NS.Situation.RefreshNow("test")
    m.SettingsPanel:Show()
    return NS, m, m.LibStub("LibKa0s-Skin-1.0")
end

--- The value `name` answers for this owner now: a library token or one of its own.
local function now(NS, name)
    local r, g, b, a = NS.Skin.Color(name)
    return { r, g, b, a or 1 }
end

--- Record every call to the facade's `names`, then call through: { [name] = { { target, opts } } }.
local function spy(NS, names)
    local seen = {}
    for _, name in ipairs(names) do
        local real = NS.Skin[name]
        seen[name] = {}
        NS.Skin[name] = function(target, opts, ...)
            table.insert(seen[name], { target = target, opts = opts })
            return real(target, opts, ...)
        end
    end
    return seen
end

local function callOn(list, target)
    for _, c in ipairs(list or {}) do
        if c.target == target then return c end
    end
    return nil
end

--- GameTooltip's lines with the colors each was given: { text, r, g, b } (the mock keeps the text).
local function tipColors(m)
    local tip, lines = m.GameTooltip, {}
    local setText, addLine, addDouble = tip.SetText, tip.AddLine, tip.AddDoubleLine
    tip.SetText = function(t, text, r, g, b, ...)
        lines = { { text, r, g, b } }
        return setText(t, text, r, g, b, ...)
    end
    tip.AddLine = function(t, text, r, g, b, ...)
        lines[#lines + 1] = { text, r, g, b }
        return addLine(t, text, r, g, b, ...)
    end
    tip.AddDoubleLine = function(t, left, right, lr, lg, lb, rr, rg, rb, ...)
        lines[#lines + 1] = { left, lr, lg, lb, right = { right, rr, rg, rb } }
        return addDouble(t, left, right, lr, lg, lb, rr, rg, rb, ...)
    end
    return function() return lines end
end

local function rgbOf(line) return { line[2], line[3], line[4], 1 } end

-- ── the Preview window (D9, D8) ──────────────────────────────────────────────────────────────────

local function previewWindow(NS)
    assertTrue(NS.Preview.SetPreviewAs("arena"))
    return NS.PreviewWindow.__frame()
end

test("skin windows: the Preview window is the owner's Shell, its title in the top bar", function()
    local NS = boot()
    local seen = spy(NS, { "Shell" })
    local f = previewWindow(NS)
    -- red under: NS.ApplySkin(f, NS.SKIN) (Core's own table: the window ignores the skin's top bar)
    local shell = callOn(seen.Shell, f)
    assertTrue(shell ~= nil, "the window is painted by the owner's Shell")
    assertFalse(type(shell.opts) == "table" and shell.opts.noTopBar, "the window carries the top bar")
    -- Where the title and the close mark sit in that bar (on the band's middle, in every skin) is the
    -- R5-WIN case below; round 4 pinned them at CENTER of TOP -title.height/2, half a px high.
end)

test("skin windows: [U-28] End preview is the owner's push button, its body and label in btn.*", function()
    local NS, m, Skin = boot()
    local seen = spy(NS, { "Shell", "Button" })
    local f = previewWindow(NS)
    -- red under: makeButton's Shell box with no top bar, the step panels' look (owner U-28, 2026-11-20)
    assertTrue(callOn(seen.Button, f.endButton) ~= nil, "End preview is painted by the owner's Button")
    assertTrue(callOn(seen.Shell, f.endButton) == nil, "and is no Shell box")
    local label = f.endButton.__label
    -- red under: the label in sem.stepReady at rest
    assertColor(m.__paint(label).textColor, now(NS, "btn.text"), "rest")
    f.endButton:__fire("OnEnter")
    assertColor(m.__paint(label).textColor, now(NS, "btn.hover"), "hovered")
    f.endButton:__fire("OnLeave")
    assertColor(m.__paint(label).textColor, now(NS, "btn.text"), "back at rest")
    -- Locked over the edit preview: off, so the label is text.disabled (sem.unknown until U-28).
    local editGroup = NS.Preview.EditGroup
    NS.Preview.EditGroup = function() return "g1" end
    NS.PreviewWindow.Sync()
    assertFalse(f.endButton:IsEnabled(), "locked: End preview is off")
    assertColor(m.__paint(label).textColor, now(NS, "text.disabled"), "locked")
    NS.Preview.EditGroup = editGroup
    NS.PreviewWindow.Sync()
    assertColor(m.__paint(label).textColor, now(NS, "btn.text"), "live again")
    -- The library repaints its recorded Button on a skin switch.
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    assertColor(m.__paint(label).textColor, Skin:ResolveSkin(OTHER)["btn.text"], "rest under " .. OTHER)
end)

-- ── the thank toast (SD-SK-QC.1, SD-SK-QC.2) and a pad's window bands (SD-LK-97.16) ─────────────

-- One toast up through the library's own Show, as the pump hands it a payload (no caster: the
-- Thank button is built and disarmed, its note says why).
local function toastFrame(NS)
    local TH = NS.AutoThankToast
    TH.toast:Show({ key = "k1", name = "Caster1", buff = "Arcane Intellect" }, { key = "k1" })
    return TH.toast:FrameFor("k1")
end

test("skin windows: [SD-SK-QC.1] the thank toast's line and note are in text.body and text.disabled", function()
    local NS, m, Skin = boot()
    local f = toastFrame(NS)
    assertTrue(f ~= nil and f.qcText ~= nil, "the toast is up")
    -- red under: GameFontHighlight's and GameFontDisableSmall's own colors, never painted
    assertColor(m.__paint(f.qcText).textColor, now(NS, "text.body"), "the line")
    assertColor(m.__paint(f.qcNote).textColor, now(NS, "text.disabled"), "the note")
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    local other = Skin:ResolveSkin(OTHER)
    assertColor(m.__paint(f.qcText).textColor, other["text.body"], "the line under " .. OTHER)
    assertColor(m.__paint(f.qcNote).textColor, other["text.disabled"], "the note under " .. OTHER)
end)

test("skin windows: [SD-SK-QC.2] the toast's Thank button is the owner's push button, label in btn.*", function()
    local NS, m, Skin = boot()
    local seen = spy(NS, { "Button" })
    local f = toastFrame(NS)
    local b = f and f.qcThank
    assertTrue(b ~= nil, "the Thank button is built")
    -- red under: a bare SecureActionButtonTemplate, no body or edge, its label the client's gold
    assertTrue(callOn(seen.Button, b) ~= nil, "painted by the owner's Button")
    assertColor(m.__paint(b.qcLabel).textColor, now(NS, "btn.text"), "the label at rest")
    b:__fire("OnEnter")
    assertColor(m.__paint(b.qcLabel).textColor, now(NS, "btn.hover"), "hovered")
    b:__fire("OnLeave")
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    assertColor(m.__paint(b.qcLabel).textColor, Skin:ResolveSkin(OTHER)["btn.text"], "the label under " .. OTHER)
end)

test("skin windows: [SD-LK-97.16] a pad's window wears the skin's bands while its background follows", function()
    local NS, m = boot()
    local R = NS.PadRender
    local seen = spy(NS, { "Shell" })
    local follows = R.WindowLook({ backgroundFromSkin = true, useClassColorBackground = false })
    assertTrue(follows.skin.skinBands == true, "red under: a host table with no skinBands")
    assertFalse(R.WindowLook({ backgroundFromSkin = true, useClassColorBackground = true }).skin.skinBands,
        "a class-colored background draws no bands")
    assertFalse(R.WindowLook({ backgroundFromSkin = false }).skin.skinBands, "a stored background draws none")
    local root = m.CreateFrame("Frame", nil, nil, "BackdropTemplate")
    R.ApplyWindowLook(root, follows)
    local shell = callOn(seen.Shell, root)
    assertTrue(shell ~= nil and type(shell.opts) == "table" and shell.opts.keepEdge == true,
        "the owner's Shell keeps the pad's edge and draws the bands")
end)

test("skin windows: the Preview window's tooltips write their lines in the tooltip tokens", function()
    local NS, m = boot()
    local f = previewWindow(NS)
    local lines = tipColors(m)
    f.endButton:__fire("OnEnter")
    local got = lines()
    -- red under: AddLine(body, 1, 1, 1) and AddLine(typed, GRAY) typed
    assertColor(rgbOf(got[2]), now(NS, "gtip.value"), "the body line")
    assertColor(rgbOf(got[3]), now(NS, "sem.unknown"), "the typed command")
    assertColor(rgbOf(got[3]), { 0.6, 0.6, 0.6, 1 }, "the typed command is today's gray")
end)

-- ── the modal window (X10, D2, LK-05) ────────────────────────────────────────────────────────────

local function openPopup(NS)
    local Pop = NS.addon.Settings.CalloutPopup
    assertTrue(Pop.Open(NS.Library.CreateGroup({ name = "Mine" })))
    return Pop
end

test("skin windows: the modal window's template chrome is painted under every skin, no stock look", function()
    local NS = boot()
    local seen = spy(NS, { "Shell", "FadeNineSlice", "TitleBar", "CloseButton" })
    local Pop = openPopup(NS)
    local f = Pop.frame
    -- The stock look under Ka0s Default is retired (LibKa0s v1.81.0, R-2; DECISIONS D-06): the
    -- popup and the browser are windows, so Ka0s Default draws its own window there.
    -- red under: any call still carrying the retired `stockDefault` key
    local shell = callOn(seen.Shell, f)
    assertTrue(shell ~= nil and shell.opts.stockDefault == nil, "the window's Shell")
    assertTrue(type(shell.opts.stock) == "table", "the Bg art is still handed over to fade")
    local fade = callOn(seen.FadeNineSlice, f)
    assertTrue(fade ~= nil and (fade.opts == nil or fade.opts.stockDefault == nil), "the NineSlice")
    local bar = callOn(seen.TitleBar, f.NineSlice)
    assertTrue(bar and bar.opts.stockDefault == nil and bar.opts.noBg == true, "the title")
    assertEqual(bar.opts.text, f.NineSlice.Text, "the title is the template's own text")
    local close = callOn(seen.CloseButton, f.ClosePanelButton)
    assertTrue(close ~= nil and (close.opts == nil or close.opts.stockDefault == nil), "the close X")
end)

test("skin windows: the modal window's Bg is faded under the skin's window fill, Ka0s Default included", function()
    local NS, m, Skin = boot()
    -- The template's Bg is a frame whose art is its texture regions (FlatPanelBackgroundTemplate):
    -- the mock's has none, so one is given it, as the client's has.
    local create, art = m.CreateFrame, nil
    m.CreateFrame = function(kind, name, parent, template, ...)
        local f = create(kind, name, parent, template, ...)
        if template == "SettingsFrameTemplate" then art = f.Bg:CreateTexture(nil, "BACKGROUND") end
        return f
    end
    openPopup(NS)
    assertTrue(art ~= nil, "the template was built")
    -- The stock look under Ka0s Default is retired (LibKa0s v1.81.0, R-2; DECISIONS D-06): Ka0s
    -- Default is the Ka0s window like every other skin's.
    -- red under: hand the Bg frame to Shell's `stock` (it takes textures: the art is left)
    assertEqual(m.__paint(art).alpha, 0, "Ka0s Default fades it under its own window fill")
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    assertEqual(m.__paint(art).alpha, 0, OTHER .. " fades it under its own window fill")
    Skin:SetChoice(OWNER, "ka0s", "ka0s")
    assertEqual(m.__paint(art).alpha, 0, "a live switch back keeps it faded")
end)

test("skin windows: the modal catcher's dim is qc.modalDim, today's pixel, and follows a switch", function()
    local NS, m, Skin = boot()
    local Pop = openPopup(NS)
    local dim = Pop.catcher:GetRegions()
    -- red under: DIM = { 0, 0, 0, 0.45 } typed
    assertColor(m.__paint(dim).color, { 0, 0, 0, 0.45 }, "the dim on Ka0s Default")
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    assertColor(m.__paint(dim).color, Skin:ResolveSkin(OTHER)["cover.dim"], "the dim follows cover.dim")
end)

test("skin windows: a client without the template gets the owner's Shell, not the dialog edge", function()
    local NS, m = boot()
    m.missingTemplates.SettingsFrameTemplate = true
    local seen = spy(NS, { "Shell" })
    local Pop = openPopup(NS)
    assertFalse(Pop.chrome.template)
    local shell = callOn(seen.Shell, Pop.chrome.bg)
    -- red under: keep the UI-DialogBox-Border backdrop typed over a 0.05 fill (D2). Its band (no
    -- noTopBar since R5-WIN) is the fallback case below.
    assertTrue(shell ~= nil, "the fallback's fill and edge are the skin's")
    local backdrop = m.__paint(Pop.chrome.bg).backdrop
    assertFalse(backdrop ~= nil and tostring(backdrop.edgeFile):find("DialogBox", 1, true) ~= nil,
        "no Blizzard dialog edge")
end)

-- ── the callout popup (W12, W13) ─────────────────────────────────────────────────────────────────

--- A probe skin that moves `token` off Ka0s Default's color (no shipped skin moves sem.badAlt or
--- gtip.value today), so a panel-scoped read is told apart from a live one.
local function skinWhere(Skin, token)
    Skin:RegisterSkin({ key = "qcprobe", label = "QC probe", tokens = { [token] = { 0.2, 0.4, 0.6, 1 } } })
    return "qcprobe"
end

test("skin windows: the popup's refused-field line is sem.badAlt, today's |cffff4040, panel-scoped (D-03)", function()
    local NS, m, Skin = boot()
    local P = dofile("tests/page_helpers.lua")(NS, m)
    local Pop = NS.addon.Settings.CalloutPopup
    local w = P.during(function() Pop.Open(NS.Library.CreateGroup({ name = "Mine" })) end)
    assertFalse((Pop.Save()))
    local function errorLine()
        for _, label in ipairs(P.all(w, "Label")) do
            if label.text and label.text:find("Name:", 1, true) then return label.text end
        end
    end
    assertEqual(errorLine():sub(1, 10), "|cffff4040", "Ka0s Default's pixel")
    local moved = skinWhere(Skin, "sem.badAlt")
    Skin:SetChoice(OWNER, "ka0s", moved)
    assertFalse((Pop.Save()))
    -- red under: NS.SkinEscape(ERROR_TOKEN) with no panel flag (the skin's red inside a stock page body)
    assertEqual(errorLine():sub(1, 10), "|cffff4040", "Ka0s Default's red while the panel is ignored, under " .. moved)
    Skin:SetIgnore(OWNER, false, nil)
    assertFalse((Pop.Save()))
    assertEqual(errorLine():sub(1, 10), NS.SkinEscape("sem.badAlt"), "the escape is the token's under " .. moved)
    assertFalse(errorLine():sub(1, 10) == "|cffff4040", "and it moved")
end)

test("skin windows: the popup's token tooltip writes its lines in the tooltip tokens", function()
    local NS, m = boot()
    local Pop = openPopup(NS)
    local lines = tipColors(m)
    Pop.tokenGlyph:__fire("OnEnter")
    local got = lines()
    assertColor(rgbOf(got[1]), now(NS, "gtip.value"), "the title")
    local double
    for _, l in ipairs(got) do if l.right then double = l; break end end
    assertTrue(double ~= nil, "a token line")
    -- red under: AddDoubleLine(..., 1, 0.82, 0, 1, 1, 1) typed
    assertColor(rgbOf(double), now(NS, "gtip.title"), "the token")
    assertColor(rgbOf(double.right), now(NS, "gtip.value"), "what it fills in")
end)

test("skin windows: the popup's token tooltip follows the panel Scope (D-03)", function()
    local NS, m, Skin = boot()
    local Pop = openPopup(NS)
    local ka0s = Skin:ResolveSkin(Skin.DEFAULT)
    local moved = skinWhere(Skin, "gtip.value")
    Skin:SetChoice(OWNER, "ka0s", moved)
    local lines = tipColors(m)
    Pop.tokenGlyph:__fire("OnEnter")
    -- red under: NS.SkinColor("gtip.value") with no panel flag (the skin's colors over a stock page)
    assertColor(rgbOf(lines()[1]), ka0s["gtip.value"], "Ka0s Default's title while the panel is ignored")
    Skin:SetIgnore(OWNER, false, nil)
    lines = tipColors(m)
    Pop.tokenGlyph:__fire("OnEnter")
    assertColor(rgbOf(lines()[1]), Skin:ResolveSkin(moved)["gtip.value"], "the skin's title once the panel is skinned")
end)

-- ── the icon browser (W14-W21, D3) ───────────────────────────────────────────────────────────────

local SKULL = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"

local function openBrowser(NS, icon, m)
    local B = NS.addon.Settings.IconBrowser
    if m then
        -- The Ace fakes build their frames for themselves, unrecorded: the search box's input frame,
        -- which the magnifier is drawn on, is handed to the recorder as it is made.
        local AceGUI = NS.addon.Settings.Helpers.AceGUI
        local create = AceGUI.Create
        AceGUI.Create = function(self, kind, ...)
            local w = create(self, kind, ...)
            if kind == "EditBox" then m.__paintFrame(w.editbox or w.frame) end
            return w
        end
    end
    assertTrue(B.Open({ icon = icon, owner = "test", onChoose = function() end }))
    return B, B.Widgets()
end

test("skin windows: the browser's selected cell is ib.selStrong, today's gold at 0.7, and follows", function()
    local NS, m, Skin = boot()
    local B = openBrowser(NS, SKULL)
    local sel = B.cells[1].selected
    -- red under: GOLD = { 1, 0.82, 0, 0.7 } typed
    assertColor(m.__paint(sel).color, { 1, 0.82, 0, 0.7 }, "Ka0s Default's selection wash")
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    assertColor(m.__paint(sel).color, Skin:ResolveSkin(OTHER)["list.sel"], "it follows list.sel")
end)

test("skin windows: the browser's scroller is the skin's ScrollBar over its own track", function()
    local NS = boot()
    local seen = spy(NS, { "ScrollBar" })
    local _, parts = openBrowser(NS)
    -- red under: keep the client's knob over a typed 0.35 black track (D3)
    local call = callOn(seen.ScrollBar, parts.slider)
    assertTrue(call ~= nil and call.opts.track == parts.track, "S.ScrollBar(slider, { track = track })")
end)

test("skin windows: the browser's hint box is the drawer box's tokens, and follows a switch", function()
    local NS, m, Skin = boot()
    local _, parts = openBrowser(NS)
    -- red under: HINT_FILL / HINT_EDGE typed
    assertColor(m.__paint(parts.hintFill).color, now(NS, "drawer.boxBg"), "the fill")
    assertColor(m.__paint(parts.hintFill).color, { 0.08, 0.07, 0.05, 0.9 }, "the fill is today's")
    for _, e in ipairs(parts.hintEdges) do
        assertColor(m.__paint(e).color, { 0.24, 0.2, 0.13, 1 }, "an edge is today's")
    end
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    local base = Skin:ResolveSkin(OTHER)
    assertColor(m.__paint(parts.hintFill).color, base["drawer.boxBg"], "the fill under " .. OTHER)
    assertColor(m.__paint(parts.hintEdges[1]).color, base["drawer.boxBorder"], "an edge under " .. OTHER)
end)

test("skin windows: the browser's search glyphs are the search box's: its gray on an ignored panel, icon.tint once skinned", function()
    -- LibKa0s v1.137.0 (IconBrowser minor 6): the browser's search box is the library's
    -- lib.SearchBox, panel-scoped, so its magnifier is the box's own gray while this addon's panel
    -- is ignored (the default) and the skin's `icon.tint` once it is skinned (to minor 5 a
    -- hand-drawn magnifier in log.tag and a clear mark in ib.markGray).
    local NS, m, Skin = boot()
    local _, parts = openBrowser(NS, nil, m)
    local gray = { 0.7, 0.7, 0.72, 1 }
    assertColor(m.__paint(parts.magnifier).vertex, gray, "the magnifier on the ignored panel")
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    assertColor(m.__paint(parts.magnifier).vertex, gray, "the magnifier stays gray under " .. OTHER)
    Skin:SetIgnore(OWNER, false, nil)
    local base = Skin:ResolveSkin(OTHER)
    assertColor(m.__paint(parts.magnifier).vertex, base["icon.tint"], "the magnifier under " .. OTHER)
    assertColor(m.__paint(parts.clearGlyph).vertex, base["icon.tint"], "the clear mark under " .. OTHER)
end)

test("skin windows: the browser's texts take their roles, each today's color under Ka0s Default", function()
    local NS, m = boot()
    local _, parts = openBrowser(NS)
    -- red under: the font objects' own colors left (a skin switch would leave them stock)
    assertColor(m.__paint(parts.count).textColor, now(NS, "text.disabled"), "the count")
    assertColor(m.__paint(parts.count).textColor, { 0.5, 0.5, 0.5, 1 }, "the count is today's gray")
    assertColor(m.__paint(parts.name).textColor, { 1, 0.82, 0, 1 }, "the name is today's gold")
    assertColor(m.__paint(parts.status).textColor, { 1, 1, 1, 1 }, "the status is today's white")
    assertColor(m.__paint(parts.hintText).textColor, { 1, 1, 1, 1 }, "the hint is today's white")
end)

test("skin windows: the browser's texts take the skin's body face (R-2), Ignore fonts gives it back, a switch recolors", function()
    -- A LibSharedMedia that answers every face, so S.Text WOULD set one.
    local NS, m, Skin = boot(function(mm)
        local lsm = mm.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
        function lsm.Register() end
        function lsm.IsValid() return true end
        function lsm.HashTable() return {} end
        function lsm.Fetch(_, kind, name) return kind == "font" and ("Fonts\\" .. tostring(name)) or nil end
        lsm.MediaType = {}
    end)
    -- Ignore fonts first: the mock's template font strings carry no font object to save, so the
    -- give-back is pinned as "never faced", then the face arriving live when the exception is lifted.
    Skin:SetIgnore(OWNER, nil, true)
    local _, parts = openBrowser(NS)
    local want = { count = "GameFontDisableSmall", name = "GameFontNormal", status = "GameFontHighlight",
        hintText = "GameFontHighlightSmall" }
    for key, obj in pairs(want) do
        local p = m.__paint(parts[key])
        assertTrue(p.font == nil and p.fontObject == nil and p.template == obj,
            key .. " keeps " .. obj .. " under Ignore fonts")
    end
    -- red under: a color-only paint (SetTextColor), which leaves the font object's face (retired X10)
    local function faced(where)
        for key in pairs(want) do
            local p = m.__paint(parts[key])
            assertTrue(p.font ~= nil or p.fontObject ~= nil, key .. " takes the skin's face " .. where)
        end
    end
    Skin:SetIgnore(OWNER, nil, false)
    faced("under Ka0s Default")
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    faced("under " .. OTHER)
    local base = Skin:ResolveSkin(OTHER)
    assertColor(m.__paint(parts.count).textColor, base["text.disabled"], "the count under " .. OTHER)
    assertColor(m.__paint(parts.status).textColor, base["text.highlight"], "the status under " .. OTHER)
    assertColor(m.__paint(parts.hintText).textColor, base["text.highlight"], "the hint under " .. OTHER)
end)

test("skin windows: the browser's empty footer line is ib.note, today's |cffaaaaaa", function()
    local NS, m, Skin = boot()
    local _, parts = openBrowser(NS)
    local text = m.__paint(parts.name).text
    -- red under: GRAY = "|cffaaaaaa" typed
    assertEqual(text:sub(1, 10), "|cffaaaaaa")
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    assertEqual(m.__paint(parts.name).text:sub(1, 10), NS.SkinEscape("ib.note"),
        "a skin switch redraws the footer in the token's escape")
end)

test("skin windows: the browser's cell tooltip writes its lines in the tooltip tokens", function()
    local NS, m = boot()
    local B = openBrowser(NS)
    -- The Markers tab is open: a marker has no credit line, so the last line is the click hint.
    local lines = tipColors(m)
    local cell
    for _, c in ipairs(B.cells) do if c:IsShown() then cell = c; break end end
    cell:__fire("OnEnter")
    local got = lines()
    -- red under: AddLine(..., 1, 1, 1, true) typed
    assertColor(rgbOf(got[#got]), now(NS, "gtip.value"), "what a click does")
end)

-- ── no line under any window title (R4-SEP) ──────────────────────────────────────────────────────

-- The owner's "no separator line below header" (Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND4,
-- R4_SIGNOFF.md, the Skin Tester's showroom the reference): no window this addon shows draws a line
-- under its title band. The Preview window and the modal windows never made one; the debug console,
-- its copy window, the perf panel and the browser's link window are the library's, which stopped
-- drawing it in the LibKa0s v1.85.0 round 4 re-cut. A divider that is present must at least be hidden.
-- The settings page header's rule inside the modal windows is a page header's, not the window's, and
-- stays (R4_SIGNOFF.md); this case does not read it.
local function noRule(f, what)
    assertTrue(f ~= nil, what .. " was built")
    local divider = rawget(f, "divider")
    assertTrue(divider == nil or not divider:IsShown(), what .. " shows no line under its title")
end

test("skin windows: no window shows a line under its title, in Ka0s Default and after a switch (R4-SEP)", function()
    local NS, _, Skin = boot()
    local function windows()
        local list = { { previewWindow(NS), "the Preview window" } }
        local Pop = openPopup(NS)
        list[#list + 1] = { Pop.frame, "the callout popup" }
        local B = openBrowser(NS)
        list[#list + 1] = { B.frame, "the icon browser" }
        local link = B.LinkWindow()
        list[#list + 1] = { link and link:GetFrame(), "the browser's link window" }
        NS.DebugLog:Show()
        list[#list + 1] = { NS.DebugLog._frameForTest, "the debug console" }
        NS.DebugLog:ShowCopy()
        list[#list + 1] = { NS.DebugLog._copyFrameForTest, "the console's copy window" }
        NS.Perf.ShowPanel()
        list[#list + 1] = { NS.Perf.__panel and NS.Perf.__panel(), "the perf panel" }
        return list
    end
    local list = windows()
    -- red under: the R4-RV payload, whose console made a divider and whose ApplySkin showed it
    for _, w in ipairs(list) do noRule(w[1], w[2]) end
    -- a live switch repaints every window (the facade records each primitive): still no line
    Skin:SetChoice(OWNER, "ka0s", OTHER)
    for _, w in ipairs(list) do noRule(w[1], w[2] .. " under " .. OTHER) end
    NS.Perf.HidePanel()
end)

-- ── every header on its band, every page under it (R5-WIN) ───────────────────────────────────────

-- The owner's round 5 items 2 and 5 (Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND5, the lead's
-- calls 2, 3 and 6): each window this addon builds looks like Loot History's. The band sits flush
-- inside the edge at Shell's own inset (S.Band: `win.borderSize` in from a flat edge, else 1) and
-- `title.height`; every header child is anchored LEFT, CENTER or RIGHT to that band at y 0 (S.Header),
-- so it sits on the band's middle in every skin; and the content starts under the band, never over
-- it. The debug console, its copy window, the perf panel and the browser's link window are the
-- library's, which pins them itself (LibKa0s tests/test_header_band.lua).
local CENTERED = { LEFT = true, CENTER = true, RIGHT = true }

local function skinKeys(Skin)
    local out = {}
    for _, def in ipairs(Skin:Skins()) do out[#out + 1] = def.key end
    return out
end

--- Where Shell lays the band under `key`: its inset and its height.
local function bandAt(Skin, key)
    local t = Skin:ResolveSkin(key)
    local inset = (t["win.borderStyle"] or "flat") == "flat" and t["win.borderSize"] or 1
    return inset, t["title.height"] or 30
end

local function assertOnBand(region, band, what)
    local points = rawget(region, "__points") or {}
    assertTrue(#points >= 1 and #points <= 2, what .. ": anchored")
    for _, p in ipairs(points) do
        assertTrue(CENTERED[p[1]], ("%s: a %s point, never TOP*"):format(what, tostring(p[1])))
        assertEqual(p[3], p[1], what .. ": to the band's own " .. tostring(p[1]))
        assertTrue(p[2] == band, what .. ": anchored to the band")
        assertEqual(p[5], 0, what .. ": y 0, the band's middle")
    end
end

local function assertBand(band, f, inset, h, what)
    assertTrue(band ~= nil, what .. ": a band")
    local p = band.__points[1]
    assertTrue(p ~= nil and p[2] == f, what .. ": the band is the window's")
    assertEqual(p[4] .. "," .. p[5], inset .. "," .. -inset, what .. ": flush inside the edge")
    assertEqual(band.__h, h, what .. ": title.height")
end

--- `region`'s first anchor (TOPLEFT to `f`'s TOPLEFT) as "x,y".
local function topLeft(region, f, what)
    for _, p in ipairs(rawget(region, "__points") or {}) do
        if p[1] == "TOPLEFT" then
            assertTrue(p[2] == f and p[3] == "TOPLEFT", what .. ": on the window's top left")
            return p[4] .. "," .. p[5]
        end
    end
    fail(what .. ": no TOPLEFT anchor")
end

test("skin windows: the Preview window's title and close sit on the band's middle, content under it, every skin (R5-WIN)", function()
    local NS, _, Skin = boot()
    local f = previewWindow(NS)
    for _, key in ipairs(skinKeys(Skin)) do
        Skin:SetChoice(OWNER, "ka0s", key)
        local inset, h = bandAt(Skin, key)
        local band = NS.Skin.Band(f)
        assertBand(band, f, inset, h, key)
        -- red under: the title at CENTER of TOP -title.height/2 and the close at TOPRIGHT -6 (round 4):
        -- 0.5 px over the band's middle at a 1 px inset, a px more under a 2 px edge
        assertOnBand(f.title, band, key .. ": the title")
        assertOnBand(f.closeButton, band, key .. ": the close mark")
        -- red under: the dropdown at TOP -(24 + 8), one px under a 30 px band at inset 1, on it at 2
        assertEqual(topLeft(f.dropdown, f, key), "8," .. -(inset + h + 6), key .. ": the row 6 px under the band")
        assertEqual(f.__h, inset + h + 6 + 22 + 8, key .. ": the window holds the band, the row and its pad")
    end
end)

test("skin windows: the modal window's title and close X sit on the band's middle, the page under it, every skin (R5-WIN)", function()
    local NS, _, Skin = boot()
    local Pop = openPopup(NS)
    local B = openBrowser(NS)
    for _, key in ipairs(skinKeys(Skin)) do
        Skin:SetChoice(OWNER, "ka0s", key)
        local inset, h = bandAt(Skin, key)
        for _, w in ipairs({ { Pop.frame, "the callout popup" }, { B.frame, "the icon browser" } }) do
            local f, what = w[1], key .. ": " .. w[2]
            local band = NS.Skin.Band(f)
            assertBand(band, f, inset, h, what)
            -- red under: the template's own anchors (NineSlice.Text TOP -5, ClosePanelButton TOPRIGHT)
            assertOnBand(f.NineSlice.Text, band, what .. ": the title")
            assertOnBand(f.ClosePanelButton, band, what .. ": the close X")
        end
        -- red under: MW.INSET_TEMPLATE.top 24, which laid the page's top 6 or 7 px over a 30 px band
        assertEqual(topLeft(B.ctx.panel, B.frame, key), "8," .. -(inset + h), key .. ": the page starts under the band")
    end
end)

test("skin windows: the modal fallback wears the band too, its title and close mark on it (R5-WIN)", function()
    local NS, m, Skin = boot()
    m.missingTemplates.SettingsFrameTemplate = true
    local seen = spy(NS, { "Shell" })
    local Pop = openPopup(NS)
    local bg = Pop.chrome.bg
    -- red under: Shell(bg, { noTopBar = true }) (round 4: the page drew its own header, no band)
    local shell = callOn(seen.Shell, bg)
    assertTrue(shell ~= nil and not (type(shell.opts) == "table" and shell.opts.noTopBar), "the fallback has the band")
    for _, key in ipairs(skinKeys(Skin)) do
        Skin:SetChoice(OWNER, "ka0s", key)
        local inset, h = bandAt(Skin, key)
        local band = NS.Skin.Band(bg)
        assertBand(band, bg, inset, h, key)
        assertTrue(Pop.chrome.title ~= nil, key .. ": the fallback has a window title")
        assertEqual(Pop.chrome.title:GetText(), "Quick Comms", key .. ": the addon's bare name, as the template's (WT-QC)")
        assertOnBand(Pop.chrome.title, band, key .. ": the title")
        assertOnBand(Pop.chrome.close, band, key .. ": the close mark")
    end
end)
