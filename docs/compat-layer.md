# Compat layer — Ka0s Quick Comms

`core/Compat.lua` is the only file that names a version-variant, deprecated or optional client API
(compat). Feature modules call `NS.Compat.X`; none reads those client globals itself. It loads in
`# Core` right after `core/CoreSetup.lua`, needs `LibStub` (optional) at
load, and is read inside functions only. There is one family file; no `core/Compat<Topic>.lua`
exists.

**Sixty-eight shims**, counted the way documentation-§3 counts them
(`cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` answers `68`, recounted
2026-12-16), one row each below, apart from two rows that each carry a pair (`PlayerRole` with
`AutomaticRole`, `RoleOverride` with `SetRoleOverride`). The two
secret guards, `IsSecret` and `IsSafeKey`, are `LibKa0s-Compat-1.0`'s members, wired by assignment
with a library-absent body and not counted; their contract is LibKa0s
`docs/api/Compat/version-1-docs.md`.

## The rules every shim keeps

- Client globals are read **bare, at call time**, never captured at load.
- A value that may be secret meets nothing but `IsSecret` (or `type()`) before it is compared,
  matched or concatenated. Every reader returns a plain value or nil (or a documented absent
  value), never a secret.
- A restriction answer that is secret reads as **active** or **locked**: the client is restricting
  something, so the addon never assumes it is free.
- A missing API never raises; each shim answers its absent value, listed below.

## The shims

| Shim | Wraps | Secret handling | Absent answer | Callers |
|---|---|---|---|---|
| `PlainNumber(v)` | none (pure) | a secret or non-number is `nil` | `nil` | the shims below, `AutoThank`, `AutoThank_Toast`, `SendEngine`, `SlashVerbs` |
| `PlainString(v)` | none (pure) | a secret or non-string is `nil` | `nil` | the shims below, `AutoThank_Toast` |
| `InstanceInfo()` | `IsInInstance`, `GetInstanceInfo` | each field plain or `nil` | `false, nil, nil, nil` | `Situation` |
| `ActiveKeystone()` | `C_ChallengeMode.IsChallengeModeActive`, `GetActiveKeystoneInfo`, `GetActiveChallengeMapID` | plain number or `nil`; a secret flag is `false` | `false, nil, nil` | `Situation` |
| `GroupShape()` | `IsInGroup`, `IsInRaid`, `LE_PARTY_CATEGORY_INSTANCE` | a secret flag is `false` | `false, false, false` | `Situation` |
| `Leadership()` | `UnitIsGroupLeader`, `UnitIsGroupAssistant` | a secret flag is `false` | `false, false` | `Situation` |
| `PlayerIdentity()` | `UnitClass`, LibKa0s Role (`Spec`, `Resolve`), `CharacterKey()` below | classFile, specID, role, character, then the role's source and detail; each plain or `nil` | `nil` per field | `Situation` |
| `RegionalNames()` | LibKa0s Compat `RegionalNames` (`RegionalUniqueNamesEnabled`) | none | `false` (Name-Realm forms) | `CharacterKey`, `SenderIsPlayer`, the When editor's Character row, `SchemaMembers` |
| `CharacterKey()` | with regional names LibKa0s Compat `CharacterKey` ("First Surname"); otherwise `UnitFullName`, `GetNormalizedRealmName` ("Name-Realm", the form saved Whens hold) | plain or `nil` | `nil` | `PlayerIdentity` |
| `RoleStore()` | none: `NS.db.char.role` (the override and the last answer), made on first use | none | `nil` (before the database exists) | `PlayerRole`, `AutomaticRole`, `RoleOverride`, `SetRoleOverride` |
| `PlayerRole()` / `AutomaticRole()` | LibKa0s Role `Resolve` over `db.char.role` (`RoleStore()`); `AutomaticRole` sets the pick aside on a copy | role, source, detail | the pick, `UnitGroupRolesAssigned`, then the spec's role | `PlayerIdentity`, the Role row |
| `RoleOverride()` / `SetRoleOverride(role)` | LibKa0s Role `SetOverride` | an unknown role is refused (`false`) | `store.override` written directly | the Role row (`settings/Schema.lua` `CHAR`), `Diagnostics` |
| `SpecsForClass(classFile)` | LibKa0s Role `SpecsForClass` (`GetNumSpecializationsForClassID` / `GetSpecializationInfoForClassID`) | ids plain and positive | `{}` (the editor falls back to `GameIds.SPECS`) | the When editor's Specialization row |
| `ProbeInstance()` | `IsInInstance`, `GetInstanceInfo` (every return, by name) | each field plain or `nil` | `{}`, or only the fields whose API exists | `/qc probe` (`settings/SlashVerbs.lua` `V.ProbeRecord`) |
| `ProbeMapNames(max)` | `GetRealZoneText` over map ids 0..`max`, each call under `pcall` | a secret, empty or failed name is left out | `{}` | `/qc probe ids` (`V.ProbeIdsRecord`, to `V.PROBE_MAP_MAX`) |
| `ProbeDungeonFinder()` | `GetLFDChoiceOrder`, `GetNumRandomDungeons`, `GetLFGRandomDungeonInfo`, `GetLFGDungeonInfo` (its 22nd return the map id), each under `pcall` | each field plain or `nil`; a secret id or list is skipped | `{}` (WoW Forever loads no file that calls these, so the list may be empty there) | `/qc probe ids` (`V.ProbeIdsRecord`) |
| `ProbeBattlegrounds()` | `GetNumBattlegroundTypes`, `C_PvP.GetBattlegroundInfo` (at most 100), each under `pcall` | each field plain or `nil`; a secret entry is skipped | `{}` (may be empty on WoW Forever, which loads no PvP UI that walks them) | `/qc probe ids` (`V.ProbeIdsRecord`) |
| `ProbeGroupFinder()` | `C_LFGList.GetAvailableCategories`, `GetAvailableActivities`, `GetActivityInfoTable` (as WoW Forever's Blizzard_GroupFinder_VanillaStyle walks them; at most 2000), each under `pcall` | each field plain or `nil`; a secret id or entry is skipped | `{}` (no `C_LFGList`) | `/qc probe ids` (`V.ProbeIdsRecord`) |
| `ActiveSpec()` | LibKa0s Role `Spec` (else `C_SpecializationInfo.GetSpecialization` / `GetSpecializationInfo`, then the globals) | id and name plain or `nil` | `nil, nil` | `/qc probe` (`V.ProbeRecord`) |
| `TalentGroups()` | LibKa0s Role `Groups` | `{ index, id, name, spent }` rows, plain copies | `{}` (no library or no trees; Retail answers none) | `/qc probe` (`V.ProbeRecord`) |
| `EmoteTokens()` | `EMOTEn_TOKEN` globals, 1 to `MAXEMOTEINDEX` (else 1000) | a secret or empty token is left out | `{}` | `/qc probe` (`V.ProbeRecord`) |
| `EmoteCommands()` | `EMOTEn_TOKEN`, `EMOTEn_CMDj`; `ChatTypeInfo`, `SlashCmdList`, `hash_ChatTypeInfoList` and `IsSecureCmd` (under `pcall`) to pass over a command the chat parser runs as something else first | a secret command is passed over; a token keeps its first index's first free "/word" (the client's localized command), a token with none is left out | `{}, {}` | `Emotes` (the emote picker's commands and order) |
| `EmoteLists()` | `TextEmoteSpeechList`, `EmoteList` (byte-identical on Retail and WoW Forever) | copies with secret and empty entries left out | `{}, {}` per missing list | `Emotes` (the picker's speech and animated menus) |
| `InHousing()` | `C_Housing.IsInsideHouseOrPlot` | a secret answer is `false` | `false` | `Situation` |
| `InCombat()` | `InCombatLockdown` | none (a plain boolean) | `false` | `Situation`, `Restrictions`, `SendEngine`, `Preview`, `Pad`, `Dial`, `Dial_Secure`, `Surfaces`, `AutoThank`, `AutoThank_Toast`, `SkinSetup`, `Editors`, `Groups`, `Pads`, `SlashVerbs`, `IconBrowser` (Choose is refused in combat) |
| `InChatMessagingLockdown()` | `C_ChatInfo.InChatMessagingLockdown` | a secret answer reads as **locked** | `false` | `Restrictions`, `SendEngine` |
| `RestrictionTypes()` | `Enum.AddOnRestrictionType` | none | `{}` | `Restrictions` |
| `IsRestrictionStateActive(state)` | `Enum.AddOnRestrictionState` (anything but `Inactive` is active, so `Activating` counts; a boolean answers itself) | a secret state is **active** | `false` for nil | `Restrictions` |
| `IsRestrictionActive(rtype)` | `C_RestrictedActions.IsAddOnRestrictionActive`, else `GetAddOnRestrictionState` | a secret answer is **active** | `false` | `Restrictions` |
| `UseKeyDown()` | the `ActionButtonUseKeyDown` cvar (`C_CVar.GetCVarBool`, else `GetCVarBool`) | a secret answer is `true` | `true` | `SendEngine` (the acting click edge) |
| `SenderIsPlayer(sender, guid)` | `UnitGUID`, `UnitFullName` / `UnitName`, `GetNormalizedRealmName`; with regional names LibKa0s Compat `UnitCharacterName` | a secret GUID or name is unreadable; neither readable answers `nil` (unknown, never a drop). Without the GUID the full name decides: a cross-realm namesake is `false`, and a sender with a realm when the player's realm cannot be read is `nil`; with regional names the sender must equal the player's "First Surname" | `nil` | `SendEngine` (the echo tracker) |
| `PlayerName()` | LibKa0s Compat `UnitCharacterName` (else `UnitName`) | plain or `nil`; "First Surname" with regional names | `nil` | `Surfaces` (bakes `{me}`; a preview draws LibKa0s Sim `SampleYou` instead, `Preview.SampleMe`) |
| `UnitDisplayName(unit)` | `UnitExists`, LibKa0s Compat `UnitCharacterName` (else `UnitName`) | the name without the realm ("First Surname" with regional names), plain or `nil`; an empty name is `nil`; reads only, so a click in combat may call it | `nil` (no such unit, or either API absent) | `Preview` (the click preview's `%t` and `%f`, QC-07) |
| `SpecName()` | LibKa0s Role `Spec` (else `C_SpecializationInfo.GetSpecializationInfo`, then `GetSpecializationInfo`) | plain or `nil` | `nil` | `Surfaces` (bakes `{spec}`), `Preview` |
| `DungeonName(mapID)` | `C_ChallengeMode.GetMapUIInfo` | plain or `nil` | `nil` | `Surfaces` (bakes `{dungeon}`), `Pad` (the situation chip) |
| `SpellLink(id)` | `C_Spell.GetSpellLink` | plain or `nil` | `nil` | `Surfaces` (bakes `{spell:ID}`) |
| `GeneralJoined()` | `C_ChatInfo.GetGeneralChannelLocalID` (true only when it answers a plain 1: the zone General channel is `/1`; never the channel's localized name) | a secret id is not General | `false` (no API or no `C_ChatInfo`; General not joined (nil) or not at `/1`) | `Situation` (the snapshot's `general`, which `Channels.Resolve` reads for the `general` kind) (QF-04) |
| `ClientKey()` | LibKa0s Compat `ClientKey` (from `WOW_PROJECT_ID`, never an interface number) | none | `"retail"` (no library, or neither project constant) | `defaults/GameIds_Clients.lua` (`G.UseClient`, once at load), `/qc probe` and `/qc probe ids` (each record's `client`), `Preview` and `AutoThank_Toast` (the sample people) |
| `IsForever()` | `ClientKey()` | none | `false` | none: a convenience shim beside `ClientKey()`, with no caller in the addon |
| `FrameStrata(frame, fallback)` | `frame:GetFrameStrata()` | a secret strata (WoW Forever), a non-string or a frame with no reader is `fallback` | `fallback` | `AnimGhost` (the ghost takes the dial's strata, else `HUD_POPUP`), `ModalWindow` (`LiftConfirm` keeps the strata a confirm came in, else Blizzard's `DIALOG`) (QFE-F1) |
| `PlayerMapPosition()` | `C_Map.GetBestMapForUnit("player")`, `C_Map.GetPlayerMapPosition(mapID, "player")`, its `GetXY` | every value plain; a secret map id, position or coordinate is `nil`; 0, 0 is `nil` | `nil` (no `C_Map`, no map, a restricted map such as an instance) | `Coordinates` |
| `Coordinates()` | `PlayerMapPosition` | `"45.2, 61.8"` (x, y in percent, one decimal) or `nil`; reads only, so a click in combat may call it | `nil` | `Surfaces` (bakes `{coordinates}`, and its press-time re-bake), `Preview` (the echo, filled at the click) (QF-03) |
| `InstanceName(id)` | `GetRealZoneText` | plain or `nil`; an empty name is `nil` | `nil` | `Preview`, `GroupsWhen` |
| `SpecInfoByID(id)` | `GetSpecializationInfoByID` | name and icon plain or `nil` | `nil` | `GroupsWhen` |
| `ClassName(classFile)` | `LOCALIZED_CLASS_NAMES_MALE` | an unsafe key or a secret name is `nil` | `nil` | `GroupsWhen` |
| `BindingKey(command)` | `GetBindingKey` | an unsafe command, or a secret or empty key, is `nil` | `nil` | `modules/Dial.lua` (`KeyOf`: a dial's key, set in Options → Keybindings or on General → Keybindings), `modules/Diagnostics.lua` |
| `ScreenSize()` | `UIParent:GetWidth`, `GetHeight` | either one secret, unknown or not positive is `nil` | `nil` | `Library` (an offset off the screen is refused) |
| `ChatColor(chatType)` | `ChatTypeInfo` | an unsafe key, or a secret or missing color component, is `nil` | `nil` | `Pad_Render` (a button's channel in its tooltip; a callout row's channel) |
| `HasTemplate(name)` | `C_XMLUtil.GetTemplateInfo` | `type()` only: a table answer is `true`, anything else (or a raise) `false` | `nil` (unknown: the caller tries `CreateFrame` under `pcall`) | `settings/ModalWindow.lua` (whether to build the callout popup's window from `SettingsFrameTemplate`; the icon browser's window is LibKa0s-IconBrowser-1.0's since v1.86.0, which asks the client itself) |
| `VertexScaleAnimation(fs)` | `Enum.FontStringScaleAnimationMode.Vertex`, `FontString:SetScaleAnimationMode` (12.0), `CreateAnimationGroup`, a Scale animation's setters | none: it reads no game state and passes a plain Enum constant | `nil` when any piece is missing: the string fades in place | `AnimGhost` |
| `StretchAnimation(frame)` | `CreateAnimationGroup`, a Scale animation's setters (about the frame's center; the only way to scale one axis alone, #13) | none: it reads no game state | `nil` when any piece is missing: the ghost's art scales both axes instead | `AnimGhost` |
| `PingCommand()` | `C_Ping` (present), `SLASH_PING1` | a secret or non-string command is `nil` | `nil` (no `C_Ping`, or no command): the Ping action alone is dropped (`noPing`) | `Bake` (`B.BakeActions`: the localized `/ping`, "/aviso" on a Spanish client) |
| `MarkerCommand()` | `SLASH_TARGET_MARKER1` | a secret or non-string command is `nil` | `nil`: the Raid marker action alone is dropped (`noMarker`) | `Bake` (`B.BakeActions`: the localized `/tm`) |
| `WorldMarkerCommand()` | `IsRaidMarkerSystemEnabled` (when present), `SLASH_WORLD_MARKER1` | a secret system answer leaves it to the command; a secret or non-string command is `nil` | `nil` (no command, or the system plainly off): the World marker action alone is dropped (`noWorldMarker`, R8-QC1) | `Bake` (`B.BakeActions`: the localized `/wm`) |
| `ClearWorldMarkerCommand()` | as `WorldMarkerCommand`, with `SLASH_CLEAR_WORLD_MARKER1` and `ALL` (which `/cwm` compares lowercased) | as above, for either string | `nil`: Clear all is dropped (`noWorldMarker`) | `Bake` (`/cwm All`, localized) |
| `PingState()` | `C_Ping.IsPingSystemEnabled`, the `enablePings` cvar (`C_CVar.GetCVarBool`, else `GetCVarBool`), `C_Ping.GetCooldownInfo` against `GetTime()*1000` (Blizzard_PingUI's clock base) | a secret flag is `nil` (unknown); a secret or unreadable cooldown is no known cooldown | `nil` (no `C_Ping`) | `SendEngine` (`SE.PressNotes`: "pings are turned off", "your ping is on cooldown") |
| `TargetExists()` | `UnitExists("target")` | a secret answer is `nil` | `nil` | `SendEngine` (`SE.PressNotes`: "no target to ping", "no target to mark") |
| `CanMark(unit)` | `CanBeRaidTarget` | a secret answer is `nil` | `nil` | `SendEngine` (`SE.PressNotes`: "that target cannot be marked") |
| `InRaid()` | `IsInRaid` | a secret answer is `false` | `false` | `MarkerRights` |
| `MarkerRights()` | `InRaid()`, then `UnitIsGroupLeader`, `UnitIsGroupAssistant` and `IsEveryoneAssistant` each read plain or nil | a secret leader, assist or everyone-assistant answer, with none of the three plainly true, is `nil` (unknown: no note); a secret raid answer reads as no raid | `"ok"`: a party or solo, where every member may mark, or any of the three plainly true; `"noRights"` only in a raid where all three read plainly false | `SendEngine` (`SE.PressNotes`: "you need leader or assist to mark in a raid", and to place world markers in one, R8-QC1) |
| `WhisperCommand()` | `SLASH_WHISPER1` | a secret or non-string command is `nil` | `nil`: auto-thank's whisper is not built (`noWhisper`), and "both" keeps the emote alone | `AutoThank` (`AT.Macro`) |
| `WhisperName(name, realm)` | LibKa0s Compat `RegionalNames` | `"First-Surname"` with regional names (the tell parser takes the hyphen form for a stranger); else `"Name-Realm"` with the realm's spaces and hyphens stripped, or the name alone for an empty realm; `nil` when the name or a needed realm is unreadable | `nil` | `AuraCaster` |
| `AuraCaster(auraInstanceID, aura)` | `C_UnitAuras.GetAuraCasterGUID`, else the aura's `sourceUnit` through `UnitGUID`; `C_PartyInfo.IsGUIDInGroup`; `GetPlayerInfoByGUID`; `C_FriendList.IsFriend(guid)`, `IsGuildMember(guid)` | `{ guid, name, whisperName, known }` only for another player (a `Player-` GUID, not the player's own) plainly outside the group; a secret or nil read anywhere is `nil`; a secret group answer reads as in the group; a secret friend or guild answer reads as not known. A `nil` for another player, or an unreadable one, adds why (`inGroup`, `name`, `caster`) and the GUID when it read | `nil` | `AutoThank` (`OnAura`, `Diff`) |
| `PlayerLabel(guid)` | `GetPlayerInfoByGUID` | the whisper name of the player behind a plain GUID, for a debug line | the GUID | `AutoThank` (logging on only) |
| `AuraByInstance(auraInstanceID)` | `C_UnitAuras.GetAuraDataByAuraInstanceID("player", id)` | a secret or non-table aura is `nil` | `nil` | `AutoThank` (`Diff`) |
| `HelpfulAuraIds()` | `C_UnitAuras.GetUnitAuraInstanceIDs("player", "HELPFUL")` | a plain list, or `nil` when the list or any element is secret (a partial snapshot would toast a known aura later) | `nil` | `AutoThank` (`Snapshot`, `Diff`) |

The restriction shims are copied from DropWatcher's `core/Compat.lua`. LibKa0s#49 deferred them;
see `ARCHITECTURE.md` -> `## Documented deviations`. `tests/test_compat.lua` drives the plain
readers (secrets dropped, a secret `instanceID` read as `nil`) and the restriction readers.
