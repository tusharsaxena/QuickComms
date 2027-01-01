local _, NS = ...
-- defaults/Profile.lua — every default VALUE the addon hardcodes (savedvariables-§2).
--
-- Two scopes, each one AceDB defaults table (settings/Schema.lua's Settings.BuildDefaults assembles
-- them with the schema rows' own defaults):
--   profile  the Master controls values (options-ui-§15);
--   global   the schema stamp and LibDBIcon's table.
--
-- The Master controls rows are composed by LibKa0s-Options-1.0, so their values live here too: with
-- the library absent the schema has no `enabled` row, and a schema-only defaults tree would hand
-- AceDB a profile whose `enabled` reads nil. The design's data model (spec §5.1) lives here too:
-- the Behavior values and the registry, whose only writer is modules/Library.lua.

local L = NS.L

NS.C = {
    PROFILE = {
        enabled    = true,       -- master switch (the `disabled` hold reads it)
        visibility = "always",   -- Master controls: General visibility (options-ui-§15)
        scale      = 1.0,        -- Master scale, multiplied into every pad's own scale
        alpha      = 1.0,        -- Master alpha, the ceiling of every pad's fade
        locked     = false,      -- Lock frame: a new profile starts unlocked (owner, 2026-10-22; spec §5.1 locked)

        behavior = {
            soloFallback = "none",   -- "none" | "self" | "say": smart channels when solo (spec §8.2)
            spamGuard    = 1.0,      -- seconds between any two sends, 0.6-2.0 (spec §9.2, D12)
            calloutCooldown = 0,     -- QC-3: seconds before the same callout sends again, 0 (off) to 60; a callout may set its own
            dropNotes    = true,     -- the [QC] chat note when a drop is inferred (spec §9.3)
            whyTooltips  = true,
            calloutTooltips = true,
            lockdownChip = true,     -- shown only when lockdown affects a visible callout (spec §8.4)
            sounds       = false,
            sound = "",               -- which one: "" is the game's whisper sound, else a LibSharedMedia sound key
            soundChannel = "Master",  -- the volume slider it follows: Master, SFX, Music, Ambience or Dialog
            autoPromote  = false,    -- narrower When floats up within a surface's order (spec §7)
            previewOnEdit = true,    -- the Groups page previews the group it edits on every surface
        },
        -- The registry (spec §5.1). Library (modules/Library.lua) is the ONLY writer of these keys.
        nextId    = 1,
        callouts  = {},   -- empty here: Library.Prepare seeds the shipped sets into callouts and groups
        groups    = {},
        seededSets = {},  -- the shipped set and node ids this profile was given as groups: { [id] = true }
        pads      = {},
        dials     = {},
        padOrder  = {},
        dialOrder = {},
        seeded    = false, -- set by Library.Prepare once the default pad and dial exist

        -- Auto-thank (#19, spec §9): a toast names a stranger who buffed you, with a Thank button. On by
        -- default in the open world alone (owner ruling R-B); AceDB merges the block into every existing
        -- profile, so no step is owed. `position` is the toast's dragged spot (false: the library's),
        -- reset-exempt.
        thank = {
            enabled = true,
            content = { openWorld = true, dungeon = false, mythicPlus = false, raid = false, delve = false,
                scenario = false, battleground = false, arena = false, housing = false },
            send = "emote",            -- "emote" | "line" | "both"
            text = L["Thanks for the {buff}, {name}!"],
            mute = "none",             -- "none" | "strangers" | "known" (friends and guild)
            raidBuffsOnly = false,     -- D3's allowlist: only NS.GameIds.THANK_RAID_BUFFS toast
            position = false,
            -- When a buff is worth a thank (D-2 of the same review): the shortest one, in seconds, and
            -- the seconds before the same caster and spell toasts again.
            minDuration = 60, interval = 600,
            -- The toast itself (settings review 2026-12-30, D-1): seconds on screen, its scale, and
            -- whether it plays the library's alert when it shows.
            duration = 10, scale = 1, sound = false,
        },

        -- The fade (LibKa0s#98; General > Window, FF-2): every own window and display fades in on show
        -- and out on hide, these many seconds, 0 for none (the library's FADE_DEFAULTS). New keys with
        -- defaults, so AceDB merges them into every existing profile and no step is owed. `toolScale` (Tool window
        -- scale, LibKa0s#167) is the scale of the library's own windows, on the same terms.
        window = { fade = true, fadeIn = 0.2, fadeOut = 0.2, toolScale = 1 },

        -- The Preview as selector window's place (modules/PreviewWindow.lua), written on drag stop.
        previewWindow = { point = "TOP", relPoint = "TOP", x = 0, y = -140 },

        -- The skin this addon wears (core/SkinSetup.lua; General > Skin, skinning-§2): NS.DEFAULT_SKIN,
        -- the client's default skin (WoW Forever on the Forever client, Ka0s Default on Retail),
        -- the settings panel left the client's (the owner's call of 2026-10-27, as LootHistory), the
        -- fonts skinned, the skin's own font and texture, and the first-run picker not yet seen on
        -- any profile, old or new (owner ruling O3, 2026-10-29). New keys with defaults, so AceDB
        -- merges them into every existing profile and no migration is owed.
        skin = {
            source = "ka0s", skin = NS.DEFAULT_SKIN or "ka0s", ignorePanel = true, ignoreFonts = false,
            font = "", texture = "", pickerSeen = false,
            -- The Font outline (LibKa0s v1.82.0, Skin minor 9, D-06): "all" text, "hud" text
            -- only (the default since v1.83.0, D-10), or "off". AceDB merges a new key into every profile.
            outline = "hud",
            -- The record of the one step onto the full skin (LibKa0s Skin.FollowOnce,
            -- modules/Library_Migrate.lua). No schema row, so no Defaults path walks it.
            fullSkinReset = false,
        },
    },

    -- schemaVersion is 0, never the current version (savedvariables-§1).
    GLOBAL_DEFAULTS = { schemaVersion = 0, minimap = { hide = false } },

    -- Genuinely per-character (savedvariables-§1's `char`, 2026-10-21): whether `/qc toggle`, the
    -- launcher's Show window or the Toggle Comms Pads key last hid this character's Comms Pads. It
    -- survives a /reload and a logout, and follows no profile (settings/SlashVerbs.lua V.TogglePads).
    -- And LibKa0s Role's store (QFE-F4): `override`, the General page's Role pick (nil is Automatic),
    -- and `last`, the last role read, which the library writes (core/Compat.lua Compat.RoleStore).
    -- `padsClosed` has no default: the pads closed with their X (AF-STRIP-QC, AF-HDR-QC), a set of pad
    -- ids per profile key (`{ [profileKey] = { [id] = true } }`, as pad ids repeat across profiles),
    -- absent until one is closed and dropped when the last comes back (settings/SlashVerbs.lua
    -- V.ClosePad). Additive, so no schema step.
    CHAR_DEFAULTS = { padsHidden = false, role = {} },
}
