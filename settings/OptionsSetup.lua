local addonName, NS = ...
-- settings/OptionsSetup.lua — the panel descriptor; Settings.Helpers IS the LibKa0s-Options instance.
--
-- The canvas shell, widget makers, flow engine, tab strip, header, Defaults button and scrollbar
-- patch are the library's (options-ui-§1). This file says where values live (the schema seam) and
-- what the landing page shows. The library-absent branch is LOAD-COMPLETING: every member a
-- settings file touches at load answers, the composers are hollow ({}), and opening the panel says
-- once that it is unavailable.
local QC = NS.addon
local Settings  = QC.Settings
local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)

-- The color codec, written out (options-ui-§1): every color row stores { r, g, b, a } (a pad's Look
-- colors), which is also the library's default shape. A missing component reads as 1.
Settings.ColorCodec = {
    decode = function(c)
        if type(c) ~= "table" then c = {} end
        return c.r or 1, c.g or 1, c.b or 1, c.a or 1
    end,
    encode = function(r, g, b, a) return { r = r, g = g, b = b, a = a or 1 } end,
}

if not lib then
    local missing = NS.L["%s, so the settings panel is unavailable."]:format(NS.LIBKA0S_MISSING)
    local function announcer()
        local said = false
        return function()
            if said then return end
            said = true
            if NS.Print then NS.Print(missing) end
        end
    end
    local sayAtLoad, sayOnConfig = announcer(), announcer()
    local H = Settings.Helpers
    H.CreatePanel          = function() return { refreshers = {} } end
    H.EnsureDefaultsButton = function() end
    H.EnsureScroll         = function() return nil end
    H.ClearScroll          = function() end
    H.AddSpacer            = function() end
    H.Section              = function() end
    H.TextRow              = function() end
    H.LabelFont            = function() end
    H.AttachTooltip        = function() end
    H.InlineButtonPair     = function() end
    H.RenderField          = function() end
    H.SessionCheckbox      = function() end
    H.RenderRows           = function() end
    H.RenderSchema         = function() end
    H.RenderGrid           = function() end
    H.RenderTabbedSchema   = function() end
    H.TabStrip             = function() end
    H.PageBanner           = function() end
    H.PageHeader           = function() end
    H.SubTabStrip          = function() end
    H.SetChromeHeight      = function() end
    H.__bannerBand         = function() end
    H.__tabBand            = function() end
    H.__tabPlacement       = function() end
    H.__layoutTabs         = function() end
    H.__scrollTopInset     = function() end
    H.__releaseSubTabs     = function() end
    H.__tabArtHeight       = function() return 0 end
    H.__resetTabArtHeight  = function() end
    H.ColorPair            = function() return {} end
    H.FontGroup            = function() return {} end
    H.BorderGroup          = function() return {} end
    H.BarGroup             = function() return {} end
    H.PositionBlock        = function() return {}, nil end
    H.MasterControls       = function() return {}, function() end end
    H.ChoiceGrid           = function() end
    H.IdInput              = function() end
    H.IdList               = function() end
    H.ResolveId            = function() return nil end
    H.UnnamedCandidates    = function() return nil end
    H.ID_NAME_HINT         = {}
    H.SelectTab            = function() end
    H.NavRail              = function() end
    H.Drawer               = function() end
    -- LibKa0s v1.100.0 (OptionsNav minor 7): side tabs. The stub draws no page, so it draws nothing.
    H.SideTabs             = function() end
    H.SetRenderer          = function() end
    H.RegisterOptionsPage  = function() end
    H.RefreshAllPanels     = function() end
    H.RefreshPanel         = function() end
    H.RefreshScalars       = function() end
    -- LibKa0s v1.137.0 (Options minor 42, OptionsTabbed minor 4): kept tabs. The stub keeps no
    -- tab, so a view switch just runs and there is nothing to forget.
    H.ViewSwitch           = function(_, fn) if type(fn) == "function" then fn() end end
    H.ForgetTabs           = function() end
    H.RestoreAllDefaults   = H.RestoreAllDefaults or function() end
    H.LSMValues            = function() return function() return {} end end
    H.PatchAlwaysShowScrollbar = function() end
    H.__pages              = function() return {} end
    H.__panels             = function() return {} end
    H.__panelFor           = function() return nil end
    -- LibKa0s v1.77.0: the Keybindings tab (OptionsKeybinds minor 2) and the strata tooltip
    -- (OptionsCompose minor 8). No panel renders, so KeybindingsTab gives no tab entry, KeybindRows
    -- answers nil (the live one's degraded answer) and the two strings are empty.
    H.KeybindingsTab       = function() return nil end
    H.KeybindRows          = function() return nil end
    H.KEYBINDS_UNCHANGED   = ""
    H.StrataTooltip        = function() return "" end
    -- LibKa0s v1.77.0 (re-closed, OptionsCompose minor 11): the Reset-all tooltip builder. No
    -- panel renders, so its text is empty.
    H.ResetAllTooltip      = function() return "" end
    -- The Skin tab (LibKa0s v1.78.0, OptionsAppearance minor 1; skinning-§3), labeled "Skin" since
    -- OptionsAppearance minor 3 (v1.79.0), its key still "Appearance". Every Options stub owes both
    -- members, adopted or not. No panel renders on this path, so the entry is inert and
    -- AppearanceRows answers nil, as the live one does when it cannot draw.
    H.AppearanceTab        = function() return { key = "Appearance", label = "Skin", render = function() end } end
    H.AppearanceRows       = function() return nil end
    -- The first-run skin picker (LibKa0s v1.79.0, OptionsSkinPicker minor 1). Without the library
    -- there is no skin to pick: SkinPicker draws nothing and answers nil (never the live one's
    -- second value, "queued": there is no queue), and HideSkinPicker is a no-op.
    H.SkinPicker           = function() return nil end
    H.HideSkinPicker       = function() end
    -- The reserved `skin` verb's act (LibKa0s v1.82.0, OptionsSkinPicker minor 3, ruling D-16):
    -- without the library there is no picker, so it answers nil, "absent" and core/SkinSetup.lua's
    -- NS.RunSkinVerb prints the library-absent line.
    H.SkinVerb             = function() return nil, "absent" end
    H.SkinNotice = function() return nil, "unavailable" end
    -- The icon chooser row (LibKa0s v1.123.0, OptionsIconChooser minor 1, attached by Options 39).
    -- No page renders on this path, so the row draws nothing and answers nil, the shared lease is
    -- absent, and nothing is ever stood down.
    H.IconChooser            = function() return nil end
    H.IconChooserLease       = function() return nil end
    H.IconChooserStandDown   = function() end
    H.IconChooserStandUp     = function() end
    H.IconChooserIsStoodDown = function() return false end
    -- The combat refusal a host's own confirmation asks (LibKa0s v1.130.0, Options minor 41,
    -- options-ui-§2). Without the library there is no panel and no combat cover to refuse past, so
    -- nothing is refused: false, silent, as the live one answers out of combat.
    H.RefuseInCombat         = function() return false end
    -- The Window tab's fade rows (LibKa0s v1.134.0, OptionsAppearance minor 9, LibKa0s#98). Without
    -- the library there is no fader to configure, so the tab declares no rows.
    H.FadeRows               = function() return {} end
    -- The kept-body probe (LibKa0s v1.138.0, OptionsTabbed minor 5, LibKa0s#160). Without the
    -- library no body is kept, so there is nothing to probe: a no-op.
    H.KeepProbe              = function() end
    -- The kept body's own objects and later fill (LibKa0s v1.139.0, OptionsTabbed minor 6). Without
    -- the library no body is recorded: KeepOwn records nothing and answers false, and KeepDefer's
    -- part just runs the fill, as the live ones answer outside a recorded draw.
    H.KeepOwn                = function() return false end
    H.KeepDefer              = function()
        return function(fn) if type(fn) == "function" then fn() end return true end, function() end, false
    end
    -- The save box (LibKa0s v1.151.0, OptionsSaveBox minor 1). No box is drawn on this path: none is
    -- made, none has a state, and there is no unsaved text to drop.
    H.SaveBox                = function() return nil end
    H.SaveBoxState           = function() return nil end
    H.DropSaveDrafts         = function() end
    H.CreateOptionsPanel   = function() sayAtLoad() end
    H.OpenOptionsPanel     = function() sayOnConfig() end
    return
end
local host = Settings.Helpers
local O = lib:New({
    parentTitle = NS.BRAND,
    mainPanelName = addonName .. "MainPanel",
    addonName = addonName,
    print = function(line) NS.Print(line) end,
    debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,
    get          = NS.SchemaRuntime.Get,
    -- A refused write says why, as the CLI does. The library reads the answer: a refused text stays in its
    -- box, not saved (options-ui-§36), and any other widget's refresh puts it back to the stored value.
    set          = function(path, value, id)
        local ok, err, why = NS.SchemaRuntime.Set(path, value, id)
        if not ok then NS.Print(tostring(why or err)) end
        return ok, err, why
    end,
    applyDefault = NS.SchemaRuntime.ApplyDefault,
    -- A page's rows are those whose `page` is its key; `group` is the tab within it (options-ui-§13).
    rowsForPage = function(pageKey) return Settings.RowsForPage(pageKey) end,
    allRows     = function() return Settings.Schema end,
    validate = function() host.ValidateSchema() end,
    buildMain = function(ctx) Settings.Helpers.BuildMainContent(ctx) end,
    bulkBegin = NS.SchemaRuntime.BulkBegin,
    bulkEnd   = NS.SchemaRuntime.BulkEnd,
    getLSM        = function() return LibStub("LibSharedMedia-3.0", true) end,
    scheduleTimer = function(fn, delay) return QC:ScheduleTimer(fn, delay) end,
    resetProfile = function() QC.db:ResetProfile() end,
    profilesPage = true,
    colorDecode  = Settings.ColorCodec.decode,
    colorEncode  = Settings.ColorCodec.encode,
    skipRestoreAll = Settings.VetoedFromResetAll,
})
for k, v in pairs(host) do
    O[k] = v
end
Settings.Helpers = O
function O.RefreshAll() O.RefreshScalars() end
