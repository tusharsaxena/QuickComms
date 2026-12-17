local _, NS = ...
-- modules/Bake.lua — a callout + a snapshot -> its macro: one line of at most 255 bytes per set
-- action (spec §8.3; combined actions §3). PURE. B.Bake bakes the Line action (prefix included), a
-- game emote (QFE-E2) is the client's own command (BakeEmote), a ping or a marker is the
-- client's own command on the target, and a world marker (R8-QC1) the client's /wm or /cwm. B.BakeActions bakes every set action and joins the lines.
-- Anti-pattern #20: callout TEXT is chat text, never a command. The sanitizer flattens control
-- characters (so the Line's data never makes a second macro line), refuses a leading "/", and escapes "|"
-- before tokens expand, and Tokens does the same to every baked value ({me}, {spec}, ...), so only
-- game-made spell links carry escape sequences. The one exception is the Macro action (QC-8, owner
-- ruling 2026-12-13): text the player typed as macro lines, baked last and raw (no token, no escape),
-- in what the other actions leave of the 255 bytes. It is the player's own macro, run by the
-- client on the player's click (docs/ARCHITECTURE.md, Documented deviations: anti-pattern #20), and
-- a shared or imported callout never carries it (Library.ForImport).

NS.Bake = NS.Bake or {}
local B = NS.Bake

B.MAX_BYTES = 255
-- The whole macro's cap, measured as BakeActions' info.total (D13, conservative: the wiki's
-- SecureActionButtonTemplate page says 255 in total; ACTION-4 re-checks it in game).
B.MAX_MACRO = 255

local function squeeze(s)
    s = s:gsub("%s+", " ")
    s = s:gsub("^ ", "")
    s = s:gsub(" $", "")
    return s
end

--- The §8.3 sanitizer short of the escape: one line (every control character flattened to a
--- space), runs of whitespace collapsed, trimmed, and a leading "/" refused. The "|" escape is
--- left to the bake, so a stored "|" is never escaped twice.
--- @return string|nil clean, string|nil reason ("empty" | "startsWithSlash")
function B.CleanText(text)
    if type(text) ~= "string" then return nil, "empty" end
    local s = squeeze((text:gsub("%c", " ")))
    if s == "" then return nil, "empty" end
    if s:sub(1, 1) == "/" then return nil, "startsWithSlash" end
    return s
end

--- Clean user text: one line, no leading slash, pipes escaped.
--- @return string|nil clean, string|nil reason ("empty" | "startsWithSlash")
function B.Sanitize(text)
    local s, why = B.CleanText(text)
    if not s then return nil, why end
    return (s:gsub("|", "||"))
end

--- Bytes the line will take: its text's own bytes plus a nominal 12 for each live token and, with
--- a prefix, the prefix and its space too. The 255-byte cap covers the WHOLE macro line, because
--- macrotext runs through the edit-box path, whose cap counts the line as typed (spec §8.3).
--- @param text string
--- @param live number|nil live tokens in the text
--- @param prefix string|nil the channel's slash prefix ("/p")
--- @return number
function B.Length(text, live, prefix)
    local head = prefix and (#prefix + 1) or 0
    return head + #text + (live or 0) * NS.Tokens.LIVE_NOMINAL
end

-- The fewest bytes a channel's prefix takes ("/s", "/p", "/i", "/1"): a smart channel resolves to
-- one of them, so a draft on it is measured with the shortest.
local SHORTEST_PREFIX = "/s"

--- Bytes a draft's Line takes as the bake measures it (CA-M2-R3): sanitized (pipes doubled), its
--- tokens expanded with no context (a baked token counts nothing here, a live one its nominal 12),
--- and its channel's prefix, the shortest for a smart channel. Pure; 0 for no text.
--- @param text string|nil
--- @param channel string|nil the callout's channel kind
--- @return number
function B.DraftLength(text, channel)
    local clean = B.Sanitize(text)
    if not clean then return 0 end
    local out, _, _, live = NS.Tokens.Expand(clean)
    return B.Length(squeeze(out), live, NS.Channels.Prefix(channel) or SHORTEST_PREFIX)
end

--- Bake a game-emote callout (QFE-E2): its line is the client's own command for its token
--- ("/point"), from Emotes' map and never from user text, so no typed "/" ever reaches the line. Its
--- text is ignored. A token this client lacks bakes nothing: "noEmote" with none set, else
--- "unknownEmote" (info.emote names it).
--- @return string|nil line, string|nil reason, table info
function B.BakeEmote(callout, s, info)
    info = info or {}
    info.unknown, info.missing, info.emote = {}, {}, callout.emote
    local token = NS.Emotes.Normalize(callout.emote)
    if not token then return nil, "noEmote", info end
    local cmd = NS.Emotes.Command(token)
    if not cmd then return nil, "unknownEmote", info end
    info.concrete, info.text, info.command = "gameEmote", cmd, cmd
    info.length = #cmd
    if info.length > B.MAX_BYTES then return nil, "tooLong", info end
    info.lock = NS.Channels.LockState("gameEmote", s)
    return cmd, nil, info
end

--- Bake one callout.
--- @param callout table { text, channel, ... }
--- @param s table snapshot
--- @param opts table|nil { soloFallback, ctx, mock } (`mock`: Tokens.Expand's, a preview's echo only)
--- @return string|nil line, string|nil reason, table info
function B.Bake(callout, s, opts)
    opts = type(opts) == "table" and opts or {}
    local info = {}
    if type(callout) ~= "table" then return nil, "badCallout", info end
    if NS.Channels.IsGameEmote(callout.channel) then return B.BakeEmote(callout, s, info) end
    local clean, why = B.Sanitize(callout.text)
    if not clean then return nil, why, info end
    local concrete, reason, selfPrint = NS.Channels.Resolve(callout.channel, s, opts.soloFallback)
    info.selfPrint = selfPrint
    if not concrete then return nil, reason, info end
    local text, unknown, missing, live = NS.Tokens.Expand(clean, opts.ctx, opts.mock)
    text = squeeze(text)
    info.concrete, info.unknown, info.missing, info.text = concrete, unknown, missing, text
    if text == "" then return nil, "empty", info end
    if text:sub(1, 1) == "/" then return nil, "startsWithSlash", info end
    local prefix = NS.Channels.Prefix(concrete)
    info.length = B.Length(text, live, prefix)
    if info.length > B.MAX_BYTES then return nil, "tooLong", info end
    info.lock = NS.Channels.LockState(concrete, s)
    return prefix .. " " .. text, nil, info
end

-- ── The Macro action (QC-8): the player's own macro lines, raw ───────────────────────────────

--- The Macro action's text as it bakes (QC-8): "\r\n" and "\r" read as "\n", every other control
--- character flattened to a space, each line trimmed, blank lines dropped. Nothing else changes: no
--- token expands, no "|" is escaped, and a line may start with "/" (it is a macro). Nil for no lines.
--- @return string|nil
function B.CleanMacro(text)
    if type(text) ~= "string" then return nil end
    local lines = {}
    for raw in (text:gsub("\r\n?", "\n") .. "\n"):gmatch("([^\n]*)\n") do
        local s = raw:gsub("%c", " "):gsub("^%s+", ""):gsub("%s+$", "")
        if s ~= "" then lines[#lines + 1] = s end
    end
    if #lines == 0 then return nil end
    return table.concat(lines, "\n")
end

--- Whether callout fields `f` carry a Macro action: macro text with at least one line.
function B.HasMacro(f)
    return type(f) == "table" and B.CleanMacro(f.macro) ~= nil
end

--- Whether `v` is a macro as stored: none (nil, false or text with no line), or text whose cleaned
--- lines fit the whole macro's MAX_MACRO bytes on their own.
--- @return boolean ok, string|nil reason ("badMacro" | "macroTooLong")
function B.ValidMacro(v)
    if v == nil or v == false then return true end
    if type(v) ~= "string" then return false, "badMacro" end
    local clean = B.CleanMacro(v)
    if clean and #clean > B.MAX_MACRO then return false, "macroTooLong" end
    return true
end

-- ── The six actions (combined actions §3): line, emote, ping, marker, world marker (R8-QC1), macro, in that
-- fixed order (D1) ──

-- The ping's numeric keyword: the same in every locale (D12, pingNameToTypeTable).
local PING_NUM = { attack = "1", warning = "2", onmyway = "3", assist = "4" }

-- The Line's entry is B.Bake's own info table, which already holds concrete, lock, length, unknown,
-- missing, selfPrint and text: a pad rebuild bakes every slot, so no second table copies it.
local function lineEntry(callout, s, opts)
    local line, reason, info = B.Bake(callout, s, opts)
    info.kind, info.line, info.reason = "line", line, reason
    info.chatType = info.concrete and NS.Channels.ChatType(info.concrete) or nil
    return info
end

local function emoteEntry(callout, s)
    local line, reason, info = B.BakeEmote(callout, s)
    return { kind = "emote", line = line, reason = reason, concrete = "gameEmote",
        chatType = NS.Channels.ChatType("gameEmote"), lock = info.lock, length = info.length,
        unknown = info.unknown, missing = info.missing, value = callout.emote }
end

-- A ping or a marker: the client's command, "[@target,exists]" (so no target parses to nothing),
-- then the argument. No chat type and no lock (D25). An absent command drops only this action.
local function targetEntry(kind, cmd, arg, missingReason, value)
    if not cmd then return { kind = kind, reason = missingReason, value = value } end
    if not arg then return { kind = kind, reason = kind == "ping" and "badPing" or "badMarker", value = value } end
    local line = cmd .. " [@target,exists] " .. arg
    return { kind = kind, line = line, length = #line, value = value }
end

-- A marker's argument: "!N" for 1 (star) to 8 (skull), so a press never toggles a mark off, and
-- "0" for Clear mark (QC-23), which takes the target's mark off.
local function markerArg(n)
    if n == 0 then return "0" end
    if type(n) == "number" and n >= 1 and n <= 8 and n % 1 == 0 then return "!" .. n end
    return nil
end

-- A world marker (R8-QC1): "/wm N" for 1 to 8, bare (no @target: the player clicks the ground where it
-- goes), and "/cwm all" for 0, which clears every world marker. Both commands are the client's own,
-- localized; one this client lacks, or a world-marker system that is off, drops only this action.
local function worldMarkerEntry(n)
    local C = NS.Compat
    local cmd
    if n == 0 then cmd = C.ClearWorldMarkerCommand() else cmd = C.WorldMarkerCommand() end
    if not cmd then return { kind = "worldMarker", reason = "noWorldMarker", value = n } end
    if n ~= 0 and not (type(n) == "number" and n >= 1 and n <= 8 and n % 1 == 0) then
        return { kind = "worldMarker", reason = "badWorldMarker", value = n }
    end
    local line = n == 0 and cmd or cmd .. " " .. n
    return { kind = "worldMarker", line = line, length = #line, value = n }
end

--- Whether callout fields `f` carry a Line (the one rule Bake and Library share): a channel other
--- than the no-line gameEmote (D10), and text that is not empty after B.CleanText (whitespace or
--- control characters alone are no Line; a leading "/" still is: its bake refuses it and says why).
function B.HasLine(f)
    if type(f) ~= "table" or NS.Channels.IsGameEmote(f.channel) or type(f.text) ~= "string" then return false end
    -- B.CleanText refuses a text only as "empty" (nothing but whitespace and control characters) or
    -- "startsWithSlash" (still a Line), so this is its answer without building the cleaned string.
    return f.text:find("[^%s%c]") ~= nil
end

-- The Macro action (QC-8): its cleaned lines, as they are; set only when there are some.
local function macroEntry(callout)
    local text = B.CleanMacro(callout.macro)
    return { kind = "macro", line = text, length = #text, value = text }
end

-- Hold the Line to what the macro has left (D13): the emote, ping, marker and world marker (R8-QC1)
-- bake first, and the Line gets min(MAX_BYTES, MAX_MACRO - their lengths - the one newline each puts between it and them). A
-- Line over it alone fails "tooLong"; the others still bake. The Macro action (QC-8) is not counted:
-- it takes what the rest leave (holdMacro).
local function holdLine(list)
    local line = list[1]
    if not (line and line.kind == "line" and line.line) then return end
    local others = 0
    for i = 2, #list do
        if list[i].line and list[i].kind ~= "macro" then others = others + list[i].length + 1 end
    end
    line.budget = math.min(B.MAX_BYTES, B.MAX_MACRO - others)
    if line.length > line.budget then line.line, line.reason = nil, "tooLong" end
end

-- Hold the Macro action (QC-8) to what every other baked action leaves of MAX_MACRO: their lengths and
-- the one newline each puts before it. Over that it fails "macroTooLong" (its `budget` says how much
-- it had); the others still bake.
local function holdMacro(list)
    local macro = list[#list]
    if not (macro and macro.kind == "macro" and macro.line) then return end
    local others = 0
    for i = 1, #list - 1 do
        if list[i].line then others = others + list[i].length + 1 end
    end
    macro.budget = B.MAX_MACRO - others
    if macro.length > macro.budget then macro.line, macro.reason = nil, "macroTooLong" end
end

-- Every set action of `callout`, in the macro's order (Line, Emote, Ping, Marker, World marker,
-- Macro), appended to `list`, each an entry whether or not it baked.
local function collectActions(list, callout, s, opts)
    if B.HasLine(callout) then list[#list + 1] = lineEntry(callout, s, opts) end
    if callout.emote then list[#list + 1] = emoteEntry(callout, s) end
    if callout.ping then
        list[#list + 1] = targetEntry("ping", NS.Compat.PingCommand(), PING_NUM[callout.ping], "noPing", callout.ping)
    end
    if callout.marker then
        list[#list + 1] = targetEntry("marker", NS.Compat.MarkerCommand(), markerArg(callout.marker), "noMarker",
            callout.marker)
    end
    if callout.worldMarker then list[#list + 1] = worldMarkerEntry(callout.worldMarker) end
    if B.HasMacro(callout) then list[#list + 1] = macroEntry(callout) end
end

--- Bake every set action of one callout (combined actions §3).
--- info.actions lists every set action, baked or not, as { kind, line, reason, concrete, chatType,
--- lock, length, unknown, missing, selfPrint } (the Line's and the Macro's also carry `budget`, their share
--- of MAX_MACRO; the Macro's `value` is its cleaned text, QC-8); info.baked only those that baked (line ~= nil), in the same order; info.total the
--- macro's budgeted length (each baked length plus one per "\n", at most MAX_MACRO). `reason` is set
--- only when nothing baked (D14): the Line's if there was one, else the first action's, else
--- "noAction". Solo with the "self" fallback the Line bakes no line (its reason is "solo") and the
--- other actions still arm.
--- @param callout table
--- @param s table snapshot
--- @param opts table|nil as B.Bake's
--- @return string|nil macro, string|nil reason, table info
function B.BakeActions(callout, s, opts)
    local info = { actions = {}, baked = {}, total = 0 }
    if type(callout) ~= "table" then return nil, "badCallout", info end
    local list = info.actions
    collectActions(list, callout, s, opts)
    holdLine(list)
    holdMacro(list)
    local baked = info.baked
    for _, a in ipairs(list) do
        if a.line then
            baked[#baked + 1] = a
            info.total = info.total + a.length + (#baked > 1 and 1 or 0)
        end
    end
    if #baked == 0 then return nil, list[1] and list[1].reason or "noAction", info end
    if #baked == 1 then return baked[1].line, nil, info end
    local lines = {}
    for i, a in ipairs(baked) do lines[i] = a.line end
    return table.concat(lines, "\n"), nil, info
end
