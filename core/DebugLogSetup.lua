local addonName, NS = ...
-- core/DebugLogSetup.lua — NS.DebugLog from a descriptor; publishes the bare NS.Debug seam and
-- NS.DebugEnabled, the flag a hot path tests before it builds a line.
--
-- The console window, the copy window, the formatters, the buffer, the gates and the diagnostics
-- report's frame are LibKa0s-DebugLog-1.0's (debug-logging). This file supplies the frame-name
-- prefix, the title, the monospace font (core/Constants.lua, which loads first), the addon FOLDER
-- name, where the session-only flag lives (core/State.lua), what the [Init] line says and where the
-- report's sections come from — plus the degradation stub.

local lib = LibStub and LibStub("LibKa0s-DebugLog-1.0", true)

--- Run `fn(...)` bracketed by the console's open timer (DebugLogTiming 1, LibKa0s#149; audit step 4
--- of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS): one [TIMING] line in `/qc debug` per
--- call, checked against the owner's budget for `kind` ("open" 50 ms, "transition" 16 ms), and
--- counted for the diagnostics report's timing section. NS.DebugLog is read at call time, so the
--- degraded stub below (whose timer measures nothing) serves it too. Answers what `fn` answers; a
--- raise in `fn` writes no line and propagates.
function NS.TimeOpen(label, kind, fn, ...)
    local D = NS.DebugLog
    local t = D and D.OpenTimer and D:OpenTimer(label, kind)
    if not t then return fn(...) end
    local out = { n = 0 }
    local function keep(...)
        out.n = select("#", ...)
        for i = 1, out.n do out[i] = (select(i, ...)) end
    end
    keep(fn(...))
    t:Done()
    return unpack(out, 1, out.n)
end

if not lib then
    -- Degrade, never error. The stub answers every member the addon calls; SetEnabled still flips
    -- the addon's own flag and still acknowledges. What is lost is the window, said once.
    local missing = NS.L["%s, so the debug console window is unavailable."]:format(NS.LIBKA0S_MISSING)
    local said = false
    local function sayOnce()
        if said then return end
        said = true
        if NS.Print then NS.Print(missing) end
    end

    NS.DebugLog = {
        buffer          = {},
        Add             = function() end,
        Debug           = function() end,
        DebugOnce       = function() end,
        DebugChanged    = function() end,
        DebugForget     = function() end,
        DebugAtEnable   = function() end,
        Clear           = function() end,
        Show            = function() sayOnce() end,
        Hide            = function() end,
        Toggle          = function() sayOnce() end,
        IsShown         = function() return false end,
        IsEnabled       = function() return (NS.State and NS.State.debug) and true or false end,
        RefreshHeader   = function() end,
        ShowCopy        = function() sayOnce() end,
        UpdateScrollBar = function() end,
        UpdateStatus    = function() end,
        BufferSize      = function() return 0 end,
        LastLine        = function() return nil end,
        FindLine        = function() return nil end,
        CopyText        = function() return "" end,
        MakeCloseButton = function() return nil end,
        Text            = function(_, key) return key end,
        BuildDiagnostics = function()
            return { lines = {}, dropped = 0, capped = false, capsHit = false }
        end,
        SetEnabled      = function(_, on)
            on = not not on
            if NS.State then NS.State.debug = on end
            if NS.Print then
                NS.Print(on and NS.L["debug logging |cff40ff40ON|r"] or NS.L["debug logging |cffff4040OFF|r"])
            end
            if on then sayOnce() end
        end,
        ConsoleCheckbox = function()
            return {
                label   = NS.L["Debug console"],
                tooltip = missing,
                get     = function() return false end,
                set     = function() sayOnce() end,
            }
        end,
        RunDiagnostics  = function()
            if NS.Print and NS.L then
                NS.Print(NS.L["%s is unavailable: the LibKa0s library did not load."]
                    :format(NS.SLASH .. " diagnostics"))
            end
            return 0
        end,
        -- LibKa0s v1.105.0 (DebugLog minor 23, DebugLogDiagnostics minor 11): the report seam.
        -- With no console, a report streams to chat with no pointer line; Serialize renders a
        -- value as one line and never walks a table.
        Report          = function(_, _, _, fn)
            local n = 0
            if type(fn) == "function" then
                fn(function(line) n = n + 1; NS.Print(NS.SafeToString(line)) end)
            end
            return n
        end,
        Serialize       = function(_, v)
            return { NS.SafeToString(type(v) == "table" and "<table>" or v) }, false
        end,
        -- LibKa0s v1.137.0 (DebugLog minor 26, DebugLogTiming minor 1): no stepped report to
        -- cancel, and an open timer that measures nothing, so an open bracket runs unchanged.
        CancelReport    = function() return 0 end,
        OpenTimer       = function()
            return { Mark = function() end, Done = function() return nil end }
        end,
        TimingNote      = function() end,
        Timings         = function() return {} end,
        TimingSection   = function() end,
        WatchLongFrames = function() end,
        -- Host routing, not a copy of the library's formatters (debug-logging-§7, §14): the verbs
        -- still reach their stub members; anything else answers false and the console toggles.
        DebugVerb       = function(self, rest)
            local word = (tostring(rest or "")):match("^%s*(%S*)"):lower()
            if word == "diagnostics" then self:RunDiagnostics(); return true end
            if word == "on" or word == "off" then self:SetEnabled(word == "on"); return true end
            return false
        end,
    }
    NS.Debug         = NS.DebugLog.Debug
    NS.DebugOnce     = NS.DebugLog.DebugOnce
    NS.DebugChanged  = NS.DebugLog.DebugChanged
    NS.DebugAtEnable = NS.DebugLog.DebugAtEnable
    NS.DebugEnabled  = function() return NS.DebugLog:IsEnabled() end
    NS.DebugError    = function() end
    return
end

NS.DebugLog = lib:New({
    name      = addonName,          -- seeds the frame globals
    addonName = addonName,          -- the folder the shared marks' texture paths are built from
    title     = NS.BRAND_SHORT,
    font      = NS.Constants.FONT_MONO,
    slash     = NS.SLASH,

    -- The flag stays the ADDON's, session-only and never in SavedVariables (debug-logging-§5).
    isEnabled  = function() return (NS.State and NS.State.debug) and true or false end,
    setEnabled = function(on) if NS.State then NS.State.debug = on end end,

    -- Call-time forwarders, never captured references.
    print        = function(line) NS.Print(line) end,
    safeToString = function(v) return NS.SafeToString(v) end,

    initSummary = function()
        local addon = NS.addon
        if addon and addon.InitSummary then return addon:InitSummary() end
    end,

    onVisibilityChanged = function()
        local H = NS.addon and NS.addon.Settings and NS.addon.Settings.Helpers
        if H and H.RefreshAll then H.RefreshAll() end
    end,

    -- The diagnostics dump (debug-logging-§14). Read at RUN time: modules/Diagnostics.lua loads
    -- later. diagnosticsEnablesLogging is left out, so a run turns logging on for the session.
    brandName   = NS.BRAND,
    diagnostics = function() return NS.Diagnostics and NS.Diagnostics.Sections() or {} end,

    L = {
        DIAG_WRITTEN = NS.L["Diagnostic report written to the debug console: %d lines. Use Copy to share it."],
    },
})

-- The gated sink and the console's gates, published bare (DebugLog minor 18).
NS.Debug         = NS.DebugLog.Debug
NS.DebugOnce     = NS.DebugLog.DebugOnce
NS.DebugChanged  = NS.DebugLog.DebugChanged
NS.DebugAtEnable = NS.DebugLog.DebugAtEnable
-- Whether logging is on, for a hot path that would build a line's arguments only to have NS.Debug
-- drop them: test it first, so a press with logging off joins and reads nothing (review F-004).
NS.DebugEnabled  = function() return NS.DebugLog:IsEnabled() end

--- An error a pcall caught, one line per distinct error: "<what> failed: <err>". Nothing is built with
--- logging off (DC-5, DC-11).
function NS.DebugError(tag, what, err)
    if not NS.DebugEnabled() then return end
    local text = NS.SafeToString(err)
    local key = "error." .. tag .. "." .. what .. "." .. text
    NS.DebugOnce(key, tag, "%s failed: %s", what, text)
end

-- The long-frame watch (DebugLogTiming 1): while logging is on, a frame past LONG_FRAME_MS (100)
-- writes one line naming the last timed work. The library sets its OnUpdate only while the flag is
-- on, so this costs nothing per frame with logging off.
NS.DebugLog:WatchLongFrames(true)
