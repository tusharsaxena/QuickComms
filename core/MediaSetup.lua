local addonName, NS = ...
-- core/MediaSetup.lua — NS.Icon / NS.MediaFont from LibKa0s-Media-1.0, the one RegisterLSM call, and
-- NS.MediaFetch, a LibSharedMedia entry by its name; and NS.PlaySendSound, the sound of a sent callout.
--
-- The icon catalog, the monospace face and the bar textures ship inside the vendored payload
-- (library-stack-§8). Every call passes the addon's own FOLDER name: the library is vendored and
-- cannot know which folder it was copied into, and a wrong texture path draws nothing and raises
-- nothing. Loads before core/Constants.lua, which resolves FONT_MONO from NS.MediaFont at load.

local Media = LibStub and LibStub("LibKa0s-Media-1.0", true)

--- The texture path for one shipped icon, or nil (library absent, or no such name). Nil is a real
--- answer: the caller draws something else.
--- @param name string  an entry of the library's icon catalog, e.g. "close"
--- @return string|nil
function NS.Icon(name)
    if not Media then return nil end
    return Media.Icon(addonName, name)
end

--- The path of one shipped face, or nil when the library is absent.
--- @param name string  a key of the library's font list, e.g. "JetBrains Mono"
--- @return string|nil
function NS.MediaFont(name)
    if not Media then return nil end
    return Media.Font(addonName, name)
end

-- The icon a member with none of its own draws (QC-02 of Ka0sAddonsCommonTasks
-- docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, D-21): a group's folder, a callout's speech bubble, both
-- catalog glyphs drawn white; Blizzard's question mark only without the library.
local DEFAULT_GLYPH = { group = "ph:folder-simple", ring = "ph:folder-simple" }
local DEFAULT_CALLOUT = "ph:chat-circle-dots"
local NO_LIBRARY_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

--- The texture a member with no icon draws: `kind` "group" or "ring" (a dial wedge that opens a
--- ring) is the folder, anything else ("callout", a pad button, a send wedge) the speech bubble.
--- Never nil: the question mark when the catalog cannot answer.
--- @param kind string|nil
--- @return string
function NS.DefaultIcon(kind)
    return NS.Icon(DEFAULT_GLYPH[kind] or DEFAULT_CALLOUT) or NO_LIBRARY_ICON
end

-- At FILE LOAD, not PLAYER_LOGIN: LibSharedMedia is vendored under libs/ and has already run.
if Media then Media.RegisterLSM(addonName) end

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)

--- The path of a LibSharedMedia entry by its name (a pad's Look font or border style), or nil: no
--- LibSharedMedia, no such name on this machine (a media addon removed, a shared pad naming one this
--- player lacks). Nil is a real answer: the caller draws its default.
--- @param kind string "font" | "border" | "statusbar" | "background"
--- @param name string|nil
--- @return string|nil
function NS.MediaFetch(kind, name)
    if not (LSM and type(name) == "string" and name ~= "") then return nil end
    local ok, path = pcall(LSM.Fetch, LSM, kind, name, true)
    if ok and type(path) == "string" and path ~= "" then return path end
    return nil
end

--- Play the sound of a sent callout, for a pad and a dial alike (General > Behavior > Sending; settings
--- review 2026-12-30, D-3): nothing while Play a sound on send is off; the LibSharedMedia sound the
--- player picked, or the game's whisper sound when none is picked or nothing registers the pick on this
--- machine; on the picked channel. Read as a send lands, or on a click in test mode or a preview (TS-1),
--- never on a hot path.
function NS.PlaySendSound()
    if not NS.Setting("behavior.sounds") then return end
    local key, channel = NS.Setting("behavior.sound"), NS.Setting("behavior.soundChannel")
    local file = LSM and type(key) == "string" and key ~= "" and LSM:Fetch("sound", key, true) or nil
    if file and PlaySoundFile then return PlaySoundFile(file, channel) end
    PlaySound(SOUNDKIT and SOUNDKIT.TELL_MESSAGE or 3081, channel)
end
