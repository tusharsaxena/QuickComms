-- .luacheckrc — lint config for Ka0s Quick Comms (lint).
-- `luacheck .` must report 0 warnings / 0 errors before every commit.

std = "lua51"
max_line_length = false
codes = true

-- libs/ is vendored (LibKa0s is linted in its own repo); tests/_kit/ is a byte copy of the
-- library's testkit/. Under docs/ only the frozen bundle stores are excluded. Everything else under
-- tests/ is ours and is linted. docs/brainstorm/ holds the go/no-go harness, a throwaway addon kept
-- as history and never loaded by this one.
exclude_files = { "libs/", "docs/audits/", "docs/reviews/", "docs/revendor/", "docs/brainstorm/", "_dev/",
  "tests/_kit/" }

-- No top-level `ignore`: a blanket suppression reaches every file (lint).

-- The SavedVariables write targets and the Blizzard tables the addon writes to.
globals = {
  "QuickCommsDB",       -- AceDB
  "QuickCommsPerfDB",   -- the diagnostics capture ring (performance-§5)
  "StaticPopupDialogs",
  -- settings/ModalWindow.lua: Escape closes the callout popup and the icon browser (special frames,
  -- by name); settings/IconBrowser.lua lifts the popup's out while the browser is open.
  "UISpecialFrames",
  -- settings/SlashVerbs.lua: the category every Bindings.xml line names, which the client reads by
  -- this name and shows as the section title in Options -> Keybindings (launcher-§6). The entry
  -- labels hold a space and a colon, so they are rawset beside a comment instead of declared here.
  "BINDING_HEADER_QUICKCOMMS",
}

read_globals = {
  "_G", "LibStub", "C_AddOns",
  "STANDARD_TEXT_FONT",
  "InCombatLockdown", "debugprofilestop",
  "Settings", "StaticPopup_Show", "YES", "NO",
  -- core/Compat.lua: the client readers, all guarded for absence at call time.
  "issecretvalue", "C_ChallengeMode", "C_Map", "C_Spell", "C_Housing", "C_SpecializationInfo", "GetInstanceInfo",
  "GetNormalizedRealmName", "GetSpecialization", "GetSpecializationInfo", "IsInGroup", "IsInInstance",
  "IsInRaid", "LE_PARTY_CATEGORY_INSTANCE", "UnitClass", "UnitFullName", "UnitGroupRolesAssigned",
  "UnitIsGroupAssistant", "UnitIsGroupLeader",
  -- modules/Restrictions.lua via core/Compat.lua: the 12.0 restriction APIs.
  "C_ChatInfo", "C_RestrictedActions", "Enum",
  -- modules/SendEngine.lua: the secure frame API (the firewall test keeps it in that one file).
  "CreateFrame", "UIParent", "RegisterStateDriver", "UnregisterStateDriver", "GetTime",
  -- modules/SendEngine.lua SE.DriverShows: the macro-option parser, guarded for absence.
  "SecureCmdOptionParse",
  "C_CVar", "GetCVarBool", "UnitGUID", "UnitName", "UnitExists",
  -- modules/Pad_Render.lua and core/Compat.lua: the button tooltip and the chat colors.
  "GameTooltip", "ChatTypeInfo",
  -- settings/Editors.lua: the color picker a swatch of ours opened goes with the swatch.
  "ColorPickerFrame",
  -- modules/Pad.lua: the sent-button sound.
  "PlaySound", "PlaySoundFile", "SOUNDKIT",
  -- modules/Dial_Render.lua: the pointer follows the cursor.
  "GetCursorPosition",
  -- core/Compat.lua: the editors' display names (shown, never matched).
  "GetRealZoneText", "GetSpecializationInfoByID", "LOCALIZED_CLASS_NAMES_MALE",
  -- settings/SlashVerbs.lua: the probe's timestamp (QFE-F5).
  "GetServerTime",
  -- core/Compat.lua: a dial's key is WoW's own binding of its Open Comms Dial entry, read only
  -- (Compat.BindingKey). The General page's Keybindings tab is the library's, which does its own writes.
  "GetBindingKey",
}

-- The harness global, declared for tests/ only so no shipped file can reach for it. The
-- SavedVariables names are cleared by tests/loader.lua before each instance.
files["tests/"] = {
  globals = {
    "_G.QUICKCOMMS_TEST",
    "_G.QuickCommsDB",
    "_G.QuickCommsPerfDB",
  },
}

-- Compat.HasTemplate: whether the client has an XML template (the callout popup's window). Scoped
-- here so no feature file reads it directly (compat). The macro icon lists left with Compat.MacroIcons
-- for LibKa0s-IconBrowser-1.0 (v1.86.0), which reads them itself.
files["core/Compat.lua"] = {
  read_globals = { "C_XMLUtil",
    -- the ids probe's readers (QuickComms#21, /qc probe ids), each guarded for absence at call time
    "GetLFDChoiceOrder", "GetLFGDungeonInfo", "GetNumRandomDungeons", "GetLFGRandomDungeonInfo",
    "GetNumBattlegroundTypes", "C_PvP", "C_LFGList",
    -- pings and raid target markers (CA-M1-2): the localized commands, the ping state and marking
    -- rights, each guarded for absence at call time
    "C_Ping", "CanBeRaidTarget", "IsEveryoneAssistant", "SLASH_PING1", "SLASH_TARGET_MARKER1",
    -- world markers (R8-QC1): /wm and /cwm, /cwm's localized "all", and whether the system is on
    "SLASH_WORLD_MARKER1", "SLASH_CLEAR_WORLD_MARKER1", "ALL", "IsRaidMarkerSystemEnabled",
    -- auto-thank (CA-M4-2): an aura's caster, the player's helpful auras, the caster's name and
    -- whether a friend or guildmate cast it, each guarded for absence at call time
    "C_UnitAuras", "C_PartyInfo", "C_FriendList", "GetPlayerInfoByGUID", "IsGuildMember",
    -- the auto-thank whisper's localized /w command (CA-M4-4)
    "SLASH_WHISPER1" },
}

-- QC:SlashEnabled and QC:OnSlashCommand are methods on the addon object by calling convention;
-- neither body reads the receiver.
files["settings/Slash.lua"] = {
  ignore = { "212/self" },
}
