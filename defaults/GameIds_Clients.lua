local _, NS = ...
-- defaults/GameIds_Clients.lua — the per-client game data (clients-§5; QFE-F3), picked once at load by
-- Compat.ClientKey(). DATA ONLY: ids and tokens, never a name (localization-§4). defaults/GameIds.lua
-- and defaults/GameIds_Instances.lua hold Retail's lists. This file keeps them as BY_CLIENT.retail,
-- holds WoW Forever's beside them, and puts the client's own under the names every reader uses
-- (G.DUNGEONS, G.RAIDS, G.INSTANCES, G.ARENAS, G.CLASSES), so no reader asks which client it is.
--   DUNGEONS, RAIDS     Preview as...'s lists: Retail's season, Forever's own dungeons and raids.
--   INSTANCES, ARENAS   the When editor's suggestions.
--   CLASSES             the class row's tokens the When editor offers, in the client's class order.
--                       G.ALL_CLASSES (Retail's thirteen, every token either client has) stays what a
--                       stored When may name, so a profile copied from Retail still loads and matches
--                       on Forever: hiding is UI only, as for HIDDEN_CONTENT (owner ruling 2026-11-25,
--                       SF-QC-01).
--   HIDDEN_CONTENT      the content kinds the When editor and Preview as... do not offer. The classify
--                       step is the same on both clients, and a stored When that names one still loads
--                       and matches: hiding is UI and seeds only (owner ruling R1, Claude's call C3).
--   HIDDEN_ROWS         the When rows the editor does not draw (the key level, the difficulty, whose
--                       Forever ids are unknown until probed, and the arena list).
--   HIDDEN_TOKENS       the callout tokens the text's help does not offer ({dungeon} and {key} are
--                       Mythic+ only).
--   SKIP_BUILTINS       the shipped top-level sets this client does not seed or restore.
--   BUILTIN_WHEN        the When a shipped group is seeded and restored with on this client, by shipped
--                       id, in place of the one it declares (BuiltIns.WhenOf). Seeds only: a copy
--                       already stored keeps the When it has.
--   BATTLEGROUND_SETS   the battleground sets seeded, by key (bi.bg.<key>); nil seeds every one.
--   THANK_RAID_BUFFS    auto-thank's raid-buffs-only allowlist (spec §9, D3), a set of spell ids: the
--                       single-target raid buffs a stranger can cast on the player (a party- or raid-wide
--                       one reaches only the caster's own group, which auto-thank never thanks). Every id
--                       is UNVERIFIED until the THANK-7 smoke check.
-- WoW Forever's ids are derived from Forever's own GroupFinderActivity and Map tables (build
-- 1.60.1.71619), joined on map id (the forever-ids design, D3-R and D5, QuickComms#21): each is a Map
-- row of its kind (its FOREVER_MAPS row in tests/test_gameids.lua), the dungeons are exactly the party
-- maps the group finder lists and the raids exactly its raid maps. tools/derive-gameids.py --forever
-- re-derives and checks them (docs/common-tasks.md). The in-game check is `/qc probe ids`. Darkspear
-- Islands, a battleground the group finder lists, gets no built-in set (the battleground kind still
-- matches it). Forever has no arena map, so no arena list (D4). Forever's classes are exactly its own
-- ChrClasses rows (build 1.60.1.70938, bundle docs/seed-research/2026-11-15-forever/): Retail's list
-- without DEATHKNIGHT, MONK, DEMONHUNTER and EVOKER (owner ruling 2026-11-25, "split per client").
-- RE-VALIDATED against Forever's build 1.60.1.71619 on 2026-12-31 by tools/seeds/seeds.py
-- (docs/validate-seeds.md; bundle docs/seed-research/2026-12-31-forever/): two raids added, 2981 and
-- 3052, which the group finder now lists (owner ruling 2026-12-31).

NS.GameIds = NS.GameIds or {}
local G = NS.GameIds

local FOREVER_DUNGEONS = {
    389,  -- Ragefire Chasm
    36,   -- Deadmines
    43,   -- Wailing Caverns
    33,   -- Shadowfang Keep
    48,   -- Blackfathom Deeps
    34,   -- Stormwind Stockade
    90,   -- Gnomeregan
    47,   -- Razorfen Kraul
    189,  -- Scarlet Monastery (D1)
    129,  -- Razorfen Downs
    70,   -- Uldaman
    209,  -- Zul'Farrak
    349,  -- Maraudon
    109,  -- Sunken Temple
    230,  -- Blackrock Depths
    229,  -- Blackrock Spire (the group finder's Lower and Upper Blackrock Spire)
    429,  -- Dire Maul (the group finder's East, West and North)
    289,  -- Scholomance (D1)
    329,  -- Stratholme
    -- Forever's own dungeons, which its group finder lists (D2), by map id
    2959, -- City of Dalaran
    2970, -- The Drowned City
    2974, -- Blackmaw Hold
    2994, -- Alcaz Prison
    2998, -- Excavation Site: Wetlands
    2999, -- Ruins of Lordaeron
    3001, -- The Shaper's Terrace
    3039, -- Krol'dok Stronghold
    3065, -- The Hall of Thanes
    -- the other party maps the group finder lists (D3-R), in its order
    2784, -- Demon Fall Canyon
    2875, -- Karazhan Crypts
}

-- A new list of raids for Forever (owner ruling R1), by Forever's map ids.
local FOREVER_RAIDS = {
    409,  -- Molten Core
    249,  -- Onyxia's Lair
    469,  -- Blackwing Lair
    309,  -- Zul'Gurub (D1)
    509,  -- Ruins of Ahn'Qiraj
    531,  -- Ahn'Qiraj Temple
    533,  -- Naxxramas
    -- the other raid maps the group finder lists (D3-R), in its order
    2791, -- Storm Cliffs
    2789, -- The Tainted Scar
    2804, -- The Crystal Vale
    2832, -- Nightmare Grove
    2856, -- Scarlet Enclave
    -- new on Forever's build 1.60.1.71619
    2981, -- Hyjal Summit
    3052, -- The Barrow Deeps
}

-- WoW Forever's classes, by classFile token, in the client's class order (ChrClasses ids 1-5, 7-9, 11).
local FOREVER_CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK",
    "DRUID" }

-- WoW Forever's raid buffs (FRB): every player rank of Arcane Intellect, Power Word: Fortitude and Mark
-- of the Wild, derived from Forever's SpellName and SkillLineAbility tables (build 1.60.1.70862, wago.tools
-- product wowf, fetched through tools/client_tables.py), matched by spell name and kept to the ranks a
-- class skill line teaches. Arcane Brilliance, Prayer of Fortitude (Forever's 21562) and Gift of the
-- Wild are group buffs, so they are left out.
local FOREVER_RAID_BUFFS = {
    1459, 1460, 1461, 10156, 10157,       -- Arcane Intellect
    1243, 1244, 1245, 2791, 10937, 10938, -- Power Word: Fortitude
    1126, 5232, 6756, 5234, 8907, 9884, 9885, -- Mark of the Wild
}

local function concat(a, b)
    local out = {}
    for _, id in ipairs(a) do out[#out + 1] = id end
    for _, id in ipairs(b) do out[#out + 1] = id end
    return out
end

local function set(list)
    local out = {}
    for _, v in ipairs(list) do out[v] = true end
    return out
end

-- Every class token either client has (Retail's list is the superset): what a stored When's class row
-- may name (modules/Library.lua, settings/SchemaMembers.lua), on either client.
G.ALL_CLASSES = G.CLASSES

G.BY_CLIENT = {
    retail = {
        DUNGEONS = G.DUNGEONS, RAIDS = G.RAIDS, INSTANCES = G.INSTANCES, ARENAS = G.ARENAS,
        CLASSES = G.ALL_CLASSES,
        HIDDEN_CONTENT = {}, HIDDEN_ROWS = {}, HIDDEN_TOKENS = {}, SKIP_BUILTINS = {}, BUILTIN_WHEN = {},
        BATTLEGROUND_SETS = nil,
        -- Arcane Intellect, Power Word: Fortitude and Mark of the Wild
        THANK_RAID_BUFFS = set({ 1459, 21562, 1126 }),
    },
    forever = {
        DUNGEONS = FOREVER_DUNGEONS, RAIDS = FOREVER_RAIDS,
        INSTANCES = concat(FOREVER_DUNGEONS, FOREVER_RAIDS),
        ARENAS = {},
        CLASSES = FOREVER_CLASSES,
        HIDDEN_CONTENT = set({ "mythicPlus", "delve", "scenario", "arena", "housing" }),
        HIDDEN_ROWS = set({ "difficulty", "keyLevel", "arena" }),
        HIDDEN_TOKENS = set({ "{dungeon}", "{key}" }),
        -- the Arena set (Claude's call C3)
        SKIP_BUILTINS = set({ "bi.arena" }),
        -- the Dungeon set (bi.mplus) matches the content kind dungeon alone: Forever has no Mythic+ and
        -- no key level (the lead's call C7)
        BUILTIN_WHEN = { ["bi.mplus"] = { content = { dungeon = true } },
            -- the Focus and assist set (R8-QC2) without the key and arena kinds Forever does not have
            ["bi.focus"] = { content = { dungeon = true, raid = true } } },
        -- Warsong Gulch, Arathi Basin and Alterac Valley, with the ids and callouts Retail's sets carry
        BATTLEGROUND_SETS = set({ "wsg", "ab", "av" }),
        THANK_RAID_BUFFS = set(FOREVER_RAID_BUFFS),
    },
}

-- Every name a client's table sets, so a pick replaces the other client's whole (Retail's
-- BATTLEGROUND_SETS is nil).
local KEYS = { "DUNGEONS", "RAIDS", "INSTANCES", "ARENAS", "CLASSES", "HIDDEN_CONTENT", "HIDDEN_ROWS", "HIDDEN_TOKENS",
    "SKIP_BUILTINS", "BUILTIN_WHEN", "BATTLEGROUND_SETS", "THANK_RAID_BUFFS" }

--- Put client `key`'s data ("retail" | "forever"; anything else is Retail) under the names every
--- reader uses. Called once below. The headless harness calls it once more after a load, with
--- "retail", so the suites that pin Retail's seeds run alike under both kit profiles; a case that
--- pins the client's own data opts out (tests/run.lua, `clientData`).
function G.UseClient(key)
    G.CLIENT = G.BY_CLIENT[key] and key or "retail"
    local pick = G.BY_CLIENT[G.CLIENT]
    for _, name in ipairs(KEYS) do G[name] = pick[name] end
end

G.UseClient(NS.Compat.ClientKey())
