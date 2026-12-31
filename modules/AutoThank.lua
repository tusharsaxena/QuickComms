local _, NS = ...
-- modules/AutoThank.lua — auto-thank (#19, spec §9): a stranger who buffs the player gets a toast
-- with a Thank button. This file holds the PURE decisions (AT.Accept, AT.Fill, AT.Macro) and the
-- per-caster cooldown map; the client is read only through NS.Compat. The Thank button's macro is
-- the client's /thank on the caster, a whisper, or both on two lines, held to B.MAX_MACRO in total.
-- Anti-pattern #20: the thank-you text is chat text, never a command, so a text that starts with
-- "/" is refused and control bytes flatten, as a callout's Line does (modules/Bake.lua).

NS.AutoThank = NS.AutoThank or {}
local AT = NS.AutoThank
local State = NS.State
local TAG = "Thank"
local Perf = NS.Perf -- a load-time upvalue: core/PerfSetup.lua loads first (QuickComms.toc)
local L = NS.L

--- Why a whisper was not built (AT.Macro's reason), as the toast says it.
AT.REASON = {
    empty           = L["Nothing to whisper: the thank-you text is empty."],
    startsWithSlash = L["The thank-you text cannot start with /."],
}

local function plain(v)
    if NS.Compat.IsSecret(v) then return nil end
    return v
end

local function cooldownKey(caster, spellId) return caster.guid .. ":" .. spellId end

-- The last time each caster and spell was thanked, [guid .. ":" .. spellId] = GetTime(). Session-only.
State.thankCooldown = State.thankCooldown or {}

--- Record that `caster`'s `spellId` was thanked at `now`, starting its cooldown.
function AT.Stamp(caster, spellId, now)
    State.thankCooldown[cooldownKey(caster, spellId)] = now
end

-- The two bounds of a thank (Auto-thank > Filter > Casters and buffs), out of the profile and into
-- upvalues: AT.Accept runs on every UNIT_AURA (options-ui-§29). AT.Rewire reads them again on a
-- thank.* write, a profile switch and the stand-up.
local minDuration, interval = NS.C.PROFILE.thank.minDuration, NS.C.PROFILE.thank.interval

-- The mute that catches `caster`: "strangers", "known", or nil.
local function muted(caster, mute)
    if mute == "strangers" and caster.known == false then return mute end
    if mute == "known" and caster.known == true then return mute end
    return nil
end

-- What makes `aura` itself no buff to thank, whoever cast it: a reason of AT.Verdict's, or nil.
local function auraFault(aura)
    if type(aura) ~= "table" or NS.Compat.IsSecret(aura) then return "aura" end
    local helpful = plain(aura.isHelpful)
    if helpful ~= true then return helpful == false and "harmful" or "aura" end
    if plain(aura.isFromPlayerOrPlayerPet) ~= true then return "notPlayer" end
    local duration = NS.Compat.PlainNumber(aura.duration)
    if not duration then return "duration" end
    if duration < minDuration then return "short", duration end
    if not NS.Compat.PlainNumber(aura.spellId) then return "spell" end
    return nil
end

--- Why the player's aura `aura`, cast by `caster` (Compat.AuraCaster's answer, nil when it is no
--- other player outside the group), is not one to thank under `settings` (the profile's `thank`) at
--- `now` (D3): a key of REFUSED below ("harmful" aside, which nothing says), and the seconds "short"
--- and "recent" name; nil when it is one. Every field must read plain: a secret reads as a refusal.
--- isFromPlayerOrPlayerPet is true for ANY player's aura (the old castByPlayer); the caster read
--- already rejects self and pets.
--- @return string|nil why, number|nil seconds
function AT.Verdict(aura, caster, settings, now)
    if type(caster) ~= "table" then return "caster" end
    local why, seconds = auraFault(aura)
    if why then return why, seconds end
    settings = settings or {}
    local spellId = aura.spellId
    if settings.raidBuffsOnly and not (NS.GameIds.THANK_RAID_BUFFS or {})[spellId] then return "notRaidBuff" end
    why = muted(caster, settings.mute)
    if why then return why end
    local last = State.thankCooldown[cooldownKey(caster, spellId)]
    if last and now - last < interval then return "recent", math.floor(now - last) end
    return nil
end

--- True when `aura` is one to thank (AT.Verdict finds nothing against it).
--- @return boolean
function AT.Accept(aura, caster, settings, now)
    return AT.Verdict(aura, caster, settings, now) == nil
end

-- The bytes `ch` takes once escaped: a pipe is doubled.
local function cost(ch) return ch == "|" and 2 or #ch end

--- The thank-you text: `text` with {name} and {buff} filled, flattened to one clean line (control
--- bytes become spaces), pipes doubled, and cut to `budget` bytes at a character boundary (never
--- inside a UTF-8 character or a doubled pipe). Nil and a reason ("empty" | "startsWithSlash") when
--- nothing can be sent.
--- @return string|nil text, string|nil reason
function AT.Fill(text, name, buff, budget)
    if type(text) ~= "string" then return nil, "empty" end
    local filled = text:gsub("{name}", function() return name or "" end)
    filled = filled:gsub("{buff}", function() return buff or "" end)
    local clean, why = NS.Bake.CleanText(filled)
    if not clean then return nil, why end
    local out, used = {}, 0
    for ch in clean:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        local n = cost(ch)
        if used + n > budget then break end
        out[#out + 1] = ch == "|" and "||" or ch
        used = used + n
    end
    local s = table.concat(out):gsub(" $", "")
    if s == "" then return nil, "empty" end
    return s
end

-- The emote line for `caster`: nil and "noEmote" when the client has no THANK emote. Names the
-- caster by `emoteName` when it is a non-empty string, else by `whisperName` (AT.Macro).
local function emoteLine(caster)
    local cmd = NS.Emotes.Command("THANK")
    if not cmd then return nil, "noEmote" end
    local name = caster.emoteName
    local who = type(name) == "string" and name ~= "" and name or caster.whisperName
    return cmd .. " " .. who
end

-- The whisper line for `caster`, held to B.MAX_BYTES and to what B.MAX_MACRO leaves after `emote`
-- and its newline. Nil and the reason when it cannot be built (AT.Macro).
local function whisperLine(caster, buff, text, emote)
    local B = NS.Bake
    local whisper = NS.Compat.WhisperCommand()
    if not whisper then return nil, "noWhisper" end
    local head = whisper .. " " .. caster.whisperName .. " "
    local cap = math.min(B.MAX_BYTES, B.MAX_MACRO - (emote and #emote + 1 or 0))
    local filled, why = AT.Fill(text, caster.name, buff, cap - #head)
    if not filled then return nil, why end
    return head .. filled
end

--- The Thank button's macro for `caster` (Compat.AuraCaster's answer) and the buff named `buff`,
--- under `settings` (the profile's `thank`): "emote" is the client's /thank on the caster, named by
--- `caster.emoteName` (the bare name: the emote did not resolve the whisper form "Name-Realm", while
--- "/thank <Name>" typed by hand did; owner's smoke, 2026-11-11), "line"
--- a whisper of the filled text, "both" the emote, a newline, then the whisper. The whole macro is
--- held to B.MAX_MACRO and the whisper line to B.MAX_BYTES. A whisper that cannot be built (an
--- empty filled text, or one that starts with "/") refuses "line" and leaves "both" the emote alone,
--- with the reason either way (AT.REASON says it). The third answer is whether a whisper line is in.
--- @return string|nil macro, string|nil reason, boolean whisper
function AT.Macro(caster, buff, settings)
    if type(caster) ~= "table" or type(caster.whisperName) ~= "string" then return nil, "noCaster", false end
    local send = settings.send or "emote"
    local emote
    if send == "emote" or send == "both" then
        local why
        emote, why = emoteLine(caster)
        if not emote then return nil, why, false end
        if send == "emote" then return emote, nil, false end
    end
    local line, why = whisperLine(caster, buff, settings.text, emote)
    if not line then return emote, why, false end
    if emote then return emote .. "\n" .. line, nil, true end
    return line, nil, true
end

-- ── the unit-filter frame (spec §9 The event; events-frames-taint-§1's carve-out) ───────────────
-- A private frame whose one job is UNIT_AURA filtered to "player" by the client, so no unit compare
-- (the payload may be secret) is ever made. Made once at load and re-used across a disable and an
-- enable; registered only while auto-thank is on for the current content kind, so the default (the
-- open world alone, R-B) costs nothing in an instance. AceAddon's UnregisterAllEvents never reaches
-- it, so the stand-down below takes it down itself.

local function thankSettings()
    local db = NS.db
    return db and db.profile and db.profile.thank
end

-- Why auto-thank should not hear the player's auras now: "stoodDown", "off", or "content" with the
-- content kind that is not switched on; nil when it should.
local function deaf()
    if NS.IsStoodDown() then return "stoodDown" end
    local t = thankSettings()
    if not (t and t.enabled) then return "off" end
    local content = NS.Situation.Current().content
    if type(t.content) == "table" and t.content[content] == true then return nil end
    return "content", content
end

local function wanted() return deaf() == nil end

-- ── detection (spec §9 Detection, D3) ───────────────────────────────────────────────────────────
-- State.thankKnown is the plain set of the player's helpful auraInstanceIDs, so a buff is offered
-- once, when it is new. State.thankDirty says a change went unread (in combat, or a secret payload):
-- the after-combat diff (CA-M4-7) catches it up. State.thankNeedsBaseline says the last snapshot was
-- restricted (a login, /reload or registration in combat), so the set is no baseline at all: the next
-- diff re-snapshots quietly instead of taking every buff the player holds as new.
-- State.thankHeld is why a read outside combat is still owed (a fight's is SendEngine's queue line);
-- State.thankRefused counts the buffs turned down, by AT.Verdict's or AuraCaster's reason. Both are for
-- the debug log and the diagnostics report (DC-2, DC-10). Session-only.

State.thankKnown = State.thankKnown or {}
State.thankRefused = State.thankRefused or {}

-- The verdict lines (debug-logging-§8): who, the spell, then the reason and its seconds.
local REFUSED = {
    aura        = "%s, spell %s: no toast (the buff could not be read)",
    notPlayer   = "%s, spell %s: no toast (not marked as a player's buff)",
    duration    = "%s, spell %s: no toast (its duration could not be read)",
    short       = "%s, spell %s: no toast (%s s, under the minimum)",
    spell       = "%s, spell %s: no toast (its spell could not be read)",
    notRaidBuff = "%s, spell %s: no toast (not a raid buff)",
    strangers   = "%s, spell %s: no toast (strangers are muted)",
    known       = "%s, spell %s: no toast (friends and guildmates are muted)",
    recent      = "%s, spell %s: no toast (thanked %s s ago)",
    inGroup     = "%s, spell %s: no toast (in your group)",
    name        = "%s, spell %s: no toast (their name could not be read)",
}

-- One line per new buff from another player. A group member's is written once per member and spell: a
-- healer's buffs renew all day. A caster the game hides is said once, for it may be anyone.
local function trace(aura, who, guid, why, seconds)
    if not NS.DebugEnabled() then return end
    if not guid then
        NS.DebugOnce("thank.caster", TAG, "a new buff's caster could not be read: no toast")
        return
    end
    who = who or NS.Compat.PlayerLabel(guid)
    local spellId = NS.Compat.PlainNumber(aura.spellId)
    if why == "inGroup" then
        local key = "thank." .. guid .. ":" .. tostring(spellId)
        NS.DebugChanged(key, TAG, REFUSED.inGroup, who, spellId)
    else
        NS.Debug(TAG, why and REFUSED[why] or "%s, spell %s: toast offered", who, spellId, seconds)
    end
end

-- A read is owed: the set is dirty, and the first cause since it was last clean is said.
local function hold(why)
    State.thankDirty = true
    if State.thankHeld then return end
    State.thankHeld = why
    NS.Debug(TAG, "buffs held: %s", why)
end

--- Where a candidate goes: { aura, caster, key = guid .. ":" .. spellId }. The toast host
--- (modules/AutoThank_Toast.lua, CA-M4-9) replaces this.
function AT.Offer(candidate) -- luacheck: ignore 212
end

--- Re-read the known set from the player's helpful auras, quietly. A restricted read (nil) leaves
--- the set as it is, marks it dirty and asks the next diff for a baseline.
function AT.Snapshot()
    local ids = NS.Compat.HelpfulAuraIds()
    if not ids then
        hold("your buffs could not be read")
        State.thankNeedsBaseline = true
        return false
    end
    local known = {}
    for _, id in ipairs(ids) do known[id] = true end
    State.thankKnown, State.thankNeedsBaseline = known, nil
    return true
end

-- Offer `aura` (a plain table, its id already plain) when it is one to thank.
local function consider(aura, id, settings)
    if plain(aura.isHelpful) == false then return end
    local caster, why, guid = NS.Compat.AuraCaster(id, aura)
    if not (caster or why) then return end   -- yours, a pet's or a creature's
    local seconds
    if caster then why, seconds = AT.Verdict(aura, caster, settings, GetTime()) end
    trace(aura, caster and caster.whisperName, caster and caster.guid or guid, why, seconds)
    if why then
        State.thankRefused[why] = (State.thankRefused[why] or 0) + 1
        return
    end
    AT.Offer({ aura = aura, caster = caster, key = caster.guid .. ":" .. aura.spellId })
end

local function removeIds(ids)
    if type(ids) ~= "table" or NS.Compat.IsSecret(ids) then return end
    for _, id in ipairs(ids) do
        id = NS.Compat.PlainNumber(id)
        if id then State.thankKnown[id] = nil end
    end
end

local function addAuras(list, settings)
    if list == nil then return end
    if type(list) ~= "table" or NS.Compat.IsSecret(list) then return hold("the new buffs could not be read") end
    for _, aura in ipairs(list) do
        local id = type(aura) == "table" and not NS.Compat.IsSecret(aura) and NS.Compat.PlainNumber(aura.auraInstanceID)
        if not id then
            hold("a new buff could not be read")
        elseif not State.thankKnown[id] then
            State.thankKnown[id] = true
            consider(aura, id, settings)
        end
    end
end

-- In combat, or on the PLAYER_REGEN_DISABLED edge before lockdown reads true.
local function fighting()
    return NS.Compat.InCombat() or State.combatEdge == true
end

-- ── the after-combat diff (spec §9 Combat, F4c) ─────────────────────────────────────────────────
-- A change in combat is read as dirty, never by id (the payload is secret while auras are
-- restricted). After the fight the player's helpful auras are diffed against the known set. Nothing
-- is filed at the edge: lockdown still reads false there, so SE.RunOrQueue would run at once and the
-- edge's own RESTRICTION_CHANGED drains SE's queue; AT.Diff itself waits while fighting() holds.

local function byNewest(a, b) return a > b end

-- What was held is read: the hold ends, with its line.
local function caughtUp(fmt, ...)
    State.thankHeld = nil
    NS.Debug(TAG, fmt, ...)
end

--- Catch a dirty known set up: every helpful aura the player holds that the set lacks, the newest
--- C.THANK.COMBAT_QUEUE first, is offered when it passes AT.Accept; an expired aura or an unreadable
--- caster drops quietly. Does nothing when the set is clean, while fighting, when auto-thank is off
--- here, or while the read is still restricted (the set stays dirty). With no baseline (a restricted
--- snapshot, State.thankNeedsBaseline) it only re-snapshots, so a login or /reload never bursts.
--- @return boolean diffed
function AT.Diff()
    if not State.thankDirty or fighting() or not wanted() then return false end
    if State.thankNeedsBaseline then
        if not AT.Snapshot() then return false end
        State.thankDirty = false
        caughtUp("held buffs read: all taken as known")
        return true
    end
    local current = NS.Compat.HelpfulAuraIds()
    if not current then
        hold("your buffs could not be read")
        return false
    end
    local fresh = {}
    for _, id in ipairs(current) do
        if not State.thankKnown[id] then fresh[#fresh + 1] = id end
    end
    table.sort(fresh, byNewest)
    local known = {}
    for _, id in ipairs(current) do known[id] = true end
    State.thankKnown, State.thankDirty = known, false
    local settings = thankSettings()
    local n = math.min(#fresh, NS.Constants.THANK.COMBAT_QUEUE)
    if State.thankHeld or n < #fresh then caughtUp("held buffs read: %s new, %s looked at", #fresh, n) end
    for i = 1, n do
        local aura = NS.Compat.AuraByInstance(fresh[i])
        if aura then consider(aura, fresh[i], settings) end
    end
    return true
end

--- The toast host's release at the end of combat, before the diff's own shows. The toast host
--- (modules/AutoThank_Toast.lua, CA-M4-10) replaces this.
function AT.ReleaseToast()
end

--- The end of combat, from R.OnCombatEdge(false) after State.combatEdge is cleared, and from the
--- "thank.diff" entry SE drains: the toast is released before the diff's own shows, and neither
--- waits on RESTRICTION_CHANGED, which a login or /reload in combat may never send. Both refuse
--- while fighting, so an entry drained at the combat edge does nothing.
function AT.OnCombatEnd()
    AT.ReleaseToast()
    AT.Diff()
end

-- SE's combat-end entry for the diff: one function for the session, filed once per fight.
local DIFF_KEY = "thank.diff"
local function diffAfterCombat() AT.OnCombatEnd() end

--- The UNIT_AURA handler: `unit` is "player" (the frame's filter, never compared), `info` the
--- client's updateInfo, which is secret while auras are restricted. In combat, or on the combat edge
--- before lockdown reads true, it only marks the set dirty and files the diff on SE's combat-end
--- queue, once a fight: the player's auras change often in combat, so a later change makes nothing
--- and files nothing. Nothing is indexed before the secret test.
local function onAura(info)
    if not wanted() then return end
    if fighting() then
        State.thankDirty = true
        if not NS.SendEngine.Queued(DIFF_KEY) then NS.SendEngine.Queue(DIFF_KEY, diffAfterCombat) end
        return
    end
    if NS.Compat.IsSecret(info) or type(info) ~= "table" or NS.Compat.IsSecret(info.isFullUpdate) then
        return hold("the update could not be read")
    end
    if info.isFullUpdate == true then
        AT.Snapshot()
        return
    end
    removeIds(info.removedAuraInstanceIDs)
    addAuras(info.addedAuras, thankSettings())
end

-- Bracketed whole as thankAura (performance-§2's gated form), every return path of onAura inside it:
-- the in-combat dirty-mark is the one combat-time event path a capture would otherwise not see.
function AT.OnAura(unit, info) -- luacheck: ignore 212
    local t0 = Perf.on and debugprofilestop()
    onAura(info)
    if t0 then Perf.Note("thankAura", debugprofilestop() - t0) end
end

AT.frame = AT.frame or CreateFrame("Frame")
AT.frame:SetScript("OnEvent", function(_, _, unit, info) AT.OnAura(unit, info) end)

local DEAF = { stoodDown = "the addon is off", off = "auto-thank is off", refused = "the client refused UNIT_AURA" }

-- Why nothing is heard now, the refused registration included: deaf()'s answers, "refused", or nil.
local function notListening()
    local why, content = deaf()
    if why then return why, content end
    return not AT.frame.qcAuraOn and "refused" or nil
end

local function traceListening()
    if not NS.DebugEnabled() then return end
    local why, content = notListening()
    if why == "content" then
        NS.DebugChanged("thank.listening", TAG, "listening: no (%s is not switched on)", content)
    elseif why then
        NS.DebugChanged("thank.listening", TAG, "listening: no (%s)", DEAF[why])
    else
        NS.DebugChanged("thank.listening", TAG, "listening: yes")
    end
end

--- Auto-thank's state, for the diagnostics report (DC-10): whether it listens and why not, the bounds in
--- force, the buffs known, what is held, and the buffs turned down by reason. Reads only.
function AT.State()
    local why, content = notListening()
    local off = why == "content" and content .. " is not switched on" or why and DEAF[why]
    local known, refused = 0, {}
    for _ in pairs(State.thankKnown) do known = known + 1 end
    for reason, n in pairs(State.thankRefused) do refused[#refused + 1] = reason .. " " .. n end
    table.sort(refused)
    return { listening = off and "no (" .. off .. ")" or "yes", minimum = minDuration, interval = interval, known = known,
        held = State.thankHeld or State.thankDirty and "until combat ends" or "no", refused = refused }
end

--- Register the frame's UNIT_AURA when auto-thank is on, the addon is up and the current content kind
--- is switched on; otherwise unregister it. Runs on SITUATION_CHANGED, PROFILE_CHANGED, a thank.*
--- setting change (the rows' onChange) and the stand-up.
function AT.Rewire()
    local t, D = thankSettings() or {}, NS.C.PROFILE.thank
    minDuration, interval = t.minDuration or D.minDuration, t.interval or D.interval
    local frame = AT.frame
    if wanted() then
        if not frame.qcAuraOn then
            frame.qcAuraOn = NS.SafeRegisterUnitEvent(frame, "UNIT_AURA", NS.rejectedEvents, "player") or nil
            if frame.qcAuraOn then AT.Snapshot() end
        end
    else
        frame:UnregisterAllEvents()
        frame.qcAuraOn = nil
    end
    traceListening()
end

-- Its own target (core/Bus.lua); on the tracked bus the stand-down and stand-up take it down and
-- replay it, on the degraded bus this module does both itself. RESTRICTION_CHANGED is the toast
-- host's (modules/AutoThank_Toast.lua): it releases the toast before it runs the diff.
local HANDLERS = {
    { NS.MSG.SITUATION_CHANGED, function() AT.Rewire() end },
    { NS.MSG.PROFILE_CHANGED, function() AT.Rewire() end },
}
local receiver
local function listen()
    receiver = receiver or NS.Bus:NewTarget()
    if not receiver then return end
    for _, h in ipairs(HANDLERS) do receiver:RegisterMessage(h[1], h[2]) end
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    AT.frame:UnregisterAllEvents()
    AT.frame.qcAuraOn = nil
    if receiver and not NS.Bus.tracked then
        for _, h in ipairs(HANDLERS) do receiver:UnregisterMessage(h[1]) end
    end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
    AT.Rewire()
end
