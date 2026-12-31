#!/usr/bin/env lua
-- tests/run.lua
--
-- Headless test runner for Ka0s Quick Comms, on the shared LibKa0s test kit (testing-§1). The
-- registry, assertions, runner, `--list` renderer, sandboxed loader and TOC reader come from
-- tests/_kit/ and are never edited here. What stays is this addon's: the instance factory
-- (tests/loader.lua), the mock extender (tests/wow_mock.lua), the three lifecycle factories below,
-- the surface-parity source map, the kit suites' consumer facts and the ordered suite list.
--
-- Run from the repo root:
--   lua tests/run.lua          -- run all suites (non-zero exit on failure)
--   lua tests/run.lua --list   -- print docs/test-cases.md's body; run nothing

local Kit  = dofile("tests/_kit/framework.lua")
local mock = dofile("tests/wow_mock.lua")

local root      = "."
local loadAddon = dofile("tests/loader.lua")(root, mock)

-- THE THREE FACTORIES. Each returns (NS, env, mock) -- env and mock are the same table -- and each
-- takes the same `opts` table (tests/loader.lua: skip, mock, and the mock fields). Fresh per call.

-- THE DEFAULT SKIN EVERY CASE BOOTS ON. Since LibKa0s v1.94.0 (Skin minor 18) the default skin is the
-- client's: WoW Forever under the kit's forever profile, Ka0s Default under retail (core/SkinSetup.lua's
-- NS.DEFAULT_SKIN). Most suites pin Ka0s Default's pixels, so the factories choose Ka0s Default by name
-- on both profiles: the Skin major's per-client table answers "ka0s" for every client before the
-- addon's first file reads it. A case that pins the client's own default passes `opts.clientSkin = true`
-- and boots on what the profile's client really answers (tests/test_skinsetup.lua, tests/test_schema.lua).
local function pinKa0sDefault(m)
    local skinLib = m.LibStub and m.LibStub("LibKa0s-Skin-1.0", true)
    if skinLib and type(skinLib.CLIENT_DEFAULTS) == "table" then
        local pinned = {}
        for client in pairs(skinLib.CLIENT_DEFAULTS) do pinned[client] = skinLib.DEFAULT end
        skinLib.CLIENT_DEFAULTS = pinned
    end
end

-- Every file loaded; nothing run.
local function newAddon(opts)
    if not (opts and opts.clientSkin) then
        local given = opts or {}
        opts = setmetatable({ afterLibs = function(m)
            pinKa0sDefault(m)
            if type(given.afterLibs) == "function" then given.afterLibs(m) end
        end }, { __index = given })
    end
    local NS, env, m = loadAddon(opts)
    -- THE GAME DATA EVERY CASE BOOTS ON (QFE-F3): Retail's lists and seeds, on both kit profiles, as
    -- with the skin above: most suites pin Retail's built-in sets (the Dungeon set, the arena, every
    -- battleground). A case that pins the client's own (WoW Forever's lists, hidden kinds and seeds)
    -- passes `opts.clientData = true` (tests/test_client_data.lua).
    if not (opts and opts.clientData) and NS.GameIds and NS.GameIds.UseClient then NS.GameIds.UseClient("retail") end
    -- THE SURFACES' REBUILD IN THE CALLER'S FRAME. Since the perf run (Ka0sAddonsCommonTasks
    -- docs/2026-12-19-PERF_LOADS_WINDOWS, QC-PL-1) Surfaces.Request files a stepped rebuild that a
    -- LibKa0s-Stepper-1.0 stepper takes one surface a frame. The suites written before it pin what a
    -- rebuild draws, not when, so each case's rebuild is flushed as it is filed. A case that pins the
    -- stepping itself passes `opts.stepped = true` and drives the frames (tests/test_surface_steps.lua).
    if not (opts and opts.stepped) and NS.Surfaces and NS.Surfaces.Schedule then
        local schedule = NS.Surfaces.Schedule
        NS.Surfaces.Schedule = function(...)
            local ok = schedule(...)
            NS.Surfaces.Flush()
            return ok
        end
    end
    return NS, env, m
end

-- The kit's AceDB fake (tests/_kit/mock_record.lua, vendored) models `profile` and `global` but not
-- AceDB's `char` section, which this addon uses for the Comms Pads' hidden state (defaults/Profile.lua
-- CHAR_DEFAULTS). Until the kit models it, this wraps the fake's New once per load: `db.char` is
-- the SavedVariables root's `char["<name> - <realm>"]`, filled from the `char` defaults as AceDB-3.0
-- does, so a test can keep the root and boot again, as a /reload would.
local CHAR_KEY = "Tester - Realm"
local function withCharSection(m)
    local AceDB = m.LibStub("AceDB-3.0", true)
    if not AceDB or AceDB.qcCharShim then return end
    local new = AceDB.New
    AceDB.New = function(self, tbl, defaults, ...)
        local db = new(self, tbl, defaults, ...)
        db.sv.char = db.sv.char or {}
        local char = db.sv.char[CHAR_KEY] or {}
        db.sv.char[CHAR_KEY] = char
        for k, v in pairs(defaults and defaults.char or {}) do
            if char[k] == nil then char[k] = v end
        end
        db.char = char
        return db
    end
    AceDB.qcCharShim = true
end

-- ... plus OnInitialize (ADDON_LOADED): the db exists, migrations have run. `opts.sv`, when given, is
-- the SavedVariables root the client hands back (a /reload or the next login of a saved one).
local function bootAddon(opts)
    local NS, env, m = newAddon(opts)
    if opts and opts.sv then _G.QuickCommsDB = opts.sv end
    withCharSection(m)
    NS.addon:OnInitialize()
    return NS, env, m
end

-- ... plus OnEnable (PLAYER_LOGIN): events registered, settings category and launcher registered,
-- and the latch taken from the stored `enabled` path.
--
-- AND THE SKIN LIBRARY'S LOGIN RETRY SETTLED. Since LibKa0s v1.78.0 the first RegisterOwner
-- (core/SkinSetup.lua) makes LibKa0s-Skin-1.0's EllesmereUI retry frame, registered for ADDON_LOADED
-- and PLAYER_LOGIN; the client fires PLAYER_LOGIN once, at this point, and the frame unregisters
-- both. Delivering it here puts the frame where every real session has it, so the stand-down
-- suites do not count the library's two events as this addon's (LootHistory's tests do the same).
local function settleSkinLogin(m)
    local skinLib = m.LibStub("LibKa0s-Skin-1.0", true)
    local retry = skinLib and skinLib.__euiEventFrame
    if retry and retry.__fire then retry:__fire("OnEvent", "PLAYER_LOGIN") end
    -- THE SAME FOR THE LIBRARY'S IDLE FRAMES (LibKa0s v1.137.0). LibKa0s-Stepper-1.0's idle queue
    -- (`__idleFrame`, made on the first WhenIdle job) and LibKa0s-ForeverDB-1.0's load scheduler
    -- (`__loadFrame`, made at file load) hear PLAYER_ENTERING_WORLD until it first fires, then let
    -- go of it. Every real session has fired it long before a player can switch the addon off.
    for major, field in pairs({ ["LibKa0s-Stepper-1.0"] = "__idleFrame",
                                ["LibKa0s-ForeverDB-1.0"] = "__loadFrame" }) do
        local lib = m.LibStub(major, true)
        local frame = lib and lib[field]
        if frame and frame.__fire then frame:__fire("OnEvent", "PLAYER_ENTERING_WORLD") end
    end
end

local function enableAddon(opts)
    local NS, env, m = bootAddon(opts)
    settleSkinLogin(m)
    NS.addon:OnEnable()
    return NS, env, m
end

-- Where Kit.assertSurfaceParity's by-name form finds the LIVE half. Instances, not library tables,
-- because each stub mirrors what `lib:New(descriptor)` returned. One extra load, used for nothing
-- else and handed to no case.
local surfaceNS, surfaceMock = loadAddon()
Kit.setSurfaceSource{
    ["LibKa0s-DebugLog-1.0"]  = surfaceNS.DebugLog,
    ["LibKa0s-Slash-1.0"]     = surfaceNS.SlashCommands,
    ["LibKa0s-Options-1.0"]   = surfaceNS.addon.Settings.Helpers,
    ["LibKa0s-Launcher-1.0"]  = surfaceNS.Launcher,
    ["LibKa0s-Lifecycle-1.0"] = surfaceNS.Lifecycle,
    ["LibKa0s-Schema-1.0"]    = surfaceMock.LibStub("LibKa0s-Schema-1.0", true),
    ["LibKa0s-Pool-1.0"]      = surfaceMock.LibStub("LibKa0s-Pool-1.0", true),
    ["LibKa0s-Glow-1.0"]      = surfaceMock.LibStub("LibKa0s-Glow-1.0", true),
    -- An instance: the stub mirrors what Toast:New(d) answers, not the library table.
    ["LibKa0s-Toast-1.0"]     = surfaceMock.LibStub("LibKa0s-Toast-1.0", true):New{ build = function() end },
}

-- The table every suite reaches as `local T = _G.QUICKCOMMS_TEST`. Kit.expose merges `test` and the
-- kit assertions in beside these keys.
_G.QUICKCOMMS_TEST = Kit.expose{
    newAddon    = newAddon,
    bootAddon   = bootAddon,
    enableAddon = enableAddon,
    settleSkinLogin = settleSkinLogin,   -- the client's one PLAYER_LOGIN, to the skin's retry frame
    loadAddon   = loadAddon,
    root        = root,
    LibStub     = surfaceMock.LibStub,
    KIT_VERSION = Kit.VERSION,
    -- The kit's secret-value simulator (tests/_kit/secrets.lua), which Kit.expose leaves out.
    secret      = Kit.secret,
    isSecret    = Kit.isSecret,
    -- Every stored pad and dial off the skin but for its face: a case that pins a stored color, size
    -- or look says so here, since a new surface follows the skin (LibKa0s v1.85.0, cause D7).
    ownLooks    = function(NS)
        local p = NS.db.profile
        for kind, keys in pairs(NS.Library.FULL_SKIN_KEYS) do
            for _, surface in pairs(p[kind]) do
                for _, key in ipairs(keys) do
                    local block, leaf = key:match("^(%w+)%.(%w+)$")
                    if leaf:match("FromSkin$") and leaf ~= "fontFromSkin" and surface[block] then surface[block][leaf] = false end
                end
            end
        end
    end,
    -- The id a profile's seeded group, else callout, has (the lowest when several do), by the shipped
    -- id it came from: `T.seeded(NS, "bi.mplus.pull")`. Seeded ids are fresh per profile, so a case
    -- names them so. Read from the profile: only Library reads `origin` in shipped code.
    seeded      = function(NS, origin)
        local p = NS.db.profile
        for _, set in ipairs({ p.groups, p.callouts }) do
            local found
            for id, m in pairs(set) do
                if type(m) == "table" and m.origin == origin and (not found or tostring(id) < tostring(found)) then found = id end
            end
            if found then return found end
        end
        return nil
    end,
    -- How many of BuiltIns.order's sets go on a fresh profile's pad and dial: every one, the library
    -- sets (BuiltIns.Placed) too since QC-23b, but no library-only set (BuiltIns.LibraryOnly, round 8).
    placedSets  = function(NS)
        local n = 0
        for _, top in ipairs(NS.BuiltIns.order) do
            if not NS.BuiltIns.LibraryOnly(top) then n = n + 1 end
        end
        return n
    end,
    -- Turn off the Raid marks and Pings sets (QC-23b): always available and on a fresh profile's pad and
    -- dial, so a test that counts one situation's buttons or rings leaves them out.
    alwaysOff   = function(NS)
        for _, origin in ipairs({ "bi.marks", "bi.wmarks", "bi.pings" }) do
            NS.SchemaRuntime.Set("group.enabled", false, _G.QUICKCOMMS_TEST.seeded(NS, origin))
        end
    end,
}

-- The diagnostics-dump contract's consumer facts (debug-logging-§14): the kit's cases run through
-- THIS addon's dispatcher, on a fresh, fully enabled instance per case, and "disabled" goes through
-- the same write seam the Master controls checkbox and `/qc disable` use.
local diagNS
Kit.diagnostics = {
    brand       = "Ka0s Quick Comms",
    dispatch    = function(line) diagNS.addon:OnSlashCommand(line) end,
    console     = function() return diagNS.DebugLog end,
    setDebug    = function(on) diagNS.State.debug = on and true or false end,
    setDisabled = function(off) diagNS.SchemaRuntime.Set("enabled", not off) end,
    reset       = function() diagNS = enableAddon() end,
}

-- The typed-value gate's consumer facts (skinning-§1). The icon browser's two rows moved into the
-- library with it (LibKa0s v1.86.0); kit revision 58 (LibKa0s v1.108.0) reads keyed, multi-assigned
-- and returned triples too, and these are the hits it found that draw no skin look or that a ruling
-- leaves alone (the skin-defaults audit, LibKa0s#97, 2026-11-20).
local UNREACHABLE = "unreachable default"
local CHAT_HUE = "WoW's chat colors, a channel's own hue, used when ChatTypeInfo cannot be read (skinning-§9 Meaning colors)"
Kit.skinValues = {
    rows = {
        { file = "core/Constants.lua", substring = "PARTY = {", cause = "MC", why = CHAT_HUE },
        { file = "core/Constants.lua", substring = "RAID_WARNING = {", cause = "MC", why = CHAT_HUE },
        { file = "core/Constants.lua", substring = "CHANNEL1 = {", cause = "MC", why = CHAT_HUE },
        { file = "core/CoreSetup.lua", substring = "return 1, 1, 1, 1 end", category = UNREACHABLE,
          why = "the library-absent stub's answer for a swatch that is no table; every color row has a default" },
        { file = "core/IconBrowserSetup.lua", substring = "Tint = function() return 1, 1, 1 end", category = UNREACHABLE,
          why = "the library-absent stub's tint, never asked: its IsGlyph answers nil, so Lib.IconTint returns first" },
        { file = "modules/Anim_Ghost.lua", substring = "return 0, 1, 0, 0", category = "not a color",
          why = "a ghost's turn, scale and offset with no place: motion, not a color" },
        { file = "modules/Anim_Pose.lua", substring = "knots = {", category = "not a color",
          why = "an animation's easing knots, fractions of its run" },
        { file = "modules/Dial_Slices.lua", substring = "local BLACK = { 0, 0, 0 }", cause = "L10",
          why = "the gloss and orb shines' dark rim on a slice, the dial's shape art (owner U-26, 2026-11-20)" },
        { file = "modules/Library.lua", substring = "Lib.IsGlyph(icon) then return 1, 1, 1", category = "white base for tinting",
          why = "an icon that is no glyph draws its own art, untinted" },
        { file = "modules/Library.lua", substring = "borderColor = { r = 0, g = 0, b = 0, a = 1 }", cause = "D7",
          why = "a new pad's stored Window border swatch, read only while its Use the skin's color is off (default on, R-2)" },
        { file = "modules/Library.lua", substring = "background = { r = 0.06, g = 0.06, b = 0.08, a = 0.92 }", cause = "D7",
          why = "a new pad's stored Window background swatch, read only while its Use the skin's color is off (default on, R-2)" },
        { file = "modules/Shine.lua", substring = "Sh.TINT = {", category = UNREACHABLE,
          why = "the shine tint's fallback; every pad and dial stores its tint (defaults/PadStyle.lua)" },
        { file = "modules/Shine.lua", substring = "Sh.BLOOM_A = {", category = UNREACHABLE,
          why = "Fluid glass's bloom fallback; every pad and dial stores its blooms (defaults/PadStyle.lua)" },
        { file = "modules/Shine.lua", substring = "Sh.BLOOM_B = {", category = UNREACHABLE,
          why = "Fluid glass's bloom fallback; every pad and dial stores its blooms (defaults/PadStyle.lua)" },
        { file = "settings/SchemaMembers.lua", substring = "Core.RGBA(v, 1, 1, 1, 1)", category = UNREACHABLE,
          why = "the channel fallback for a color the row's validate already checked" },
    },
}

-- The skin-switch test's consumer facts (skinning-§1): every surface this addon paints.
Kit.skinSwitch = dofile("tests/skin_surfaces.lua")(enableAddon)

-- The layout-§1 census lives in the hub; the repository has no generated data to carve out.
Kit.layoutCap = { hub = "docs/ARCHITECTURE.md" }

-- The missing-globals gate (kit revision 53) reads this addon's tracked source; tools/ runs on a
-- developer's machine and never ships.
Kit.clientGlobals = { skip = { "tools/" } }

-- Order is stable. Kit.assertSuiteInventory (called by Kit.run) fails the run in both directions:
-- a name here with no file, and a test_*.lua on disk (tests/ or tests/_kit/) with no name here.
-- `jobs = "auto"` fans the suites out across worker processes (testing-§14). Measured 2026-10-25 on
-- 1175 cases: serial 89.7 s wall, 32.0 s CPU (35%); 71 s of it is one case, test_vendor_sync's byte
-- check of the 5892-file payload, a single `git cat-file --batch` waiting on ../LibKa0s over the
-- WSL2 /mnt mount. Sharded: 72.9 s, the same totals, exit code and transcript. `--jobs 1` runs serial.
Kit.run{
    jobs   = "auto",
    dir    = "tests/",
    suites = {
        "test_harness",
        "test_locale",
        "test_mock_secure",
        "test_bus",
        "test_surface_parity",
        "test_setup",
        "test_database",
        "test_profile",
        "test_schema",
        "test_slash",
        "test_disabled",
        "test_diagnostics",
        "test_compat",
        "test_identity",
        "test_probe",
        "test_restrictions", "test_situation",
        "test_tokens",
        "test_channels",
        "test_emotes",
        "test_bake",
        "test_variants",
        "test_resolver",
        "test_builtins",
        "test_gameids",
        "test_client_data",
        "test_library",
        "test_members",
        "test_editors",
        "test_callout_popup",
        "test_callout_popup_tokens",
        "test_icon_browser",
        "test_window_icons",
        "test_groups_when",
        "test_page_groups",
        "test_page_groups_nesting",
        "test_page_groups_kept",
        "test_page_pads",
        "test_save_boxes",
        "test_page_dials",
        "test_flush_notes",
        "test_check",
        "test_reports",
        "test_send_guard",
        "test_sendengine",
        "test_cooldown",
        "test_macro",
        "test_world_markers",
        "test_round8_sets",
        "test_autothank",
        "test_autothank_testmode",
        "test_settings_review",
        "test_sample_names",
        "test_dial_secure",
        "test_preview",
        "test_edit_preview",
        "test_preview_window",
        "test_menu_selected",
        "test_coordinates",
        "test_master",
        "test_pad_layout",
        "test_dial_layout",
        "test_surfaces",
        "test_surface_steps",
        "test_pad_render",
        "test_pad_looks",
        "test_pad_header",
        "test_pad",
        "test_pad_fold",
        "test_pad_close",
        "test_fade",
        "test_pad_place",
        "test_dial",
        "test_dial_catcher",
        "test_dial_look",
        "test_tooltips",
        "test_anim",
        "test_anim_styles",
        "test_anim_surfaces",
        "test_anim_ghost",
        "test_keybinds",
        "test_dial_shine",
        "test_icon_style",
        "test_glow",
        "test_shine",
        "test_layers",
        "test_layout",
        "test_skinsetup",
        "test_launcher_skin_entry",
        "test_skin_windows",
        "test_title_bars",
        "test_skin_hud",
        "test_skin_flip",
        "test_skin_picker",
        "test_skin_outline",
        "test_skin_verb",
        "test_skin_fonts",
        "test_icons_default",
        "test_skin_tools",
        "test_glyphs",
        "test_vendor_sync",
        { name = "test_eol",                  dir = "tests/_kit/" },   -- line-endings-§7
        { name = "test_prose",                dir = "tests/_kit/" },   -- localization-§5
        { name = "test_layout_cap",           dir = "tests/_kit/" },   -- layout-§1
        { name = "test_diagnostics_contract", dir = "tests/_kit/" },   -- debug-logging-§14
        { name = "test_lizard_sighted",       dir = "tests/_kit/" },   -- automated-tests-§3
        { name = "test_skin_values",          dir = "tests/_kit/" },   -- skinning-§1
        { name = "test_skin_switch",          dir = "tests/_kit/" },   -- skinning-§1
        { name = "test_client_globals", dir = "tests/_kit/" },   -- clients-§6
        { name = "test_foreverdb_loads",      dir = "tests/_kit/" },   -- performance-§14
        { name = "test_toc_paths",            dir = "tests/_kit/" },   -- toc-file-§5
    },
}
