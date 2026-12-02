local addonName, NS = ...
-- settings/IconBrowser.lua — the icon browser (icon browser spec), the library's: an adapter over
-- LibKa0s-IconBrowser-1.0 (LibKa0s v1.86.0, promoted out of this file). The one browser is the
-- library's lease (`IB.Lease`, IconBrowser minor 3, LibKa0s v1.123.0, RV124A-QC; core/IconBrowserSetup.lua's
-- seam): built on the first ask, never at load, and closed when the settings window hides. It keeps
-- Settings.IconBrowser's surface, so its openers (settings/Editors.lua's chooser,
-- settings/CalloutPopup.lua) did not change; B.Lease hands the lease to whatever shares it.
--
-- The browser (the window, the tabs Markers / Game icons / Glyphs, the toolbar, the virtualized
-- grid, search, the glyph sets and color, the Wowhead hint, the footer, Choose and Cancel, Escape and
-- the opener's `lift`) is the library's: its document is LibKa0s docs/api/IconBrowser/
-- version-1.1.1-docs.md. What is this addon's is the spec handed to it:
--
--     title    NS.BRAND, the window's title
--     layers   the modals' strata and the band over the callout popup's (core/Constants.lua LAYERS:
--              STRATA.MODAL, LEVEL.MODAL_OVER), and POPUP for the link window over it (QC-06, #14;
--              settings/ModalWindow.lua STACKING)
--     helpers  the addon's Options instance (settings/OptionsSetup.lua)
--     print    NS.Print: the combat refusal's gray chat line
--     inCombat NS.Compat.InCombat
--     schedule the addon's AceTimer: an Escape's lift is put back on the next frame
--     copyWindow  NS.MakeCopyWindow, under the window names and title it had here
--     trackPicker / releasePicker  settings/Editors.lua's, so the color picker the swatch opened
--              closes with the browser as a chooser's does
--
-- And what closes it, as Cancel: its opener closing (the popup's close calls Cancel("popup")), the
-- settings window hiding (the lease's own hook), a profile change (the bus message, which this addon
-- sends after the profile's migrations and skin: the lease's ProfileChanged, not its `db`), the
-- opener's member ceasing to exist (LIBRARY_CHANGED, the request's `valid`: the lease's Revalidate)
-- and a stand-down (Cancel only: the lease's StandDown would also refuse an Open until the stand-up,
-- and the browser opened while disabled before the promotion, since a group's or a callout's Choose
-- icon... edits then as every settings page does). The library registers no bus message.
--
-- THE SKIN. The browser draws through this addon's skin owner; its four owner tokens (ib.selStrong,
-- ib.note, ib.markGray, ib.modalDim) are laid onto the owner by the library on the first build, with
-- the values this file's qc.* tokens had.

local QC = NS.addon
local Settings = QC.Settings
local L = NS.L
local LAYERS = NS.Constants.LAYERS

Settings.IconBrowser = Settings.IconBrowser or {}
local B = Settings.IconBrowser

local lease

-- The words this addon shows differently from the library's English (spec.L, read with rawget).
local WORDS = { LINK_TITLE = L["Quick Comms: Wowhead icons"] }

-- The Wowhead copy window, under the names it had before the promotion.
local function copyWindow(d)
    d.name, d.scrollName = addonName .. "IconLinkWindow", addonName .. "IconLinkScroll"
    return NS.MakeCopyWindow(d)
end

--- The one lease over the library's browser, made on the first ask (it builds nothing itself), or nil
--- without the major's Lease.
--- @return table|nil
function B.Lease()
    if lease then return lease end
    local IB = NS.IconBrowserLib
    if type(IB.Lease) ~= "function" then return nil end
    lease = IB.Lease({
        owner = addonName, name = addonName .. "IconBrowser", title = NS.BRAND, L = WORDS,
        -- read at the first build: the Options instance may come after this file
        helpers = function() return Settings.Helpers end,
        layers = { strata = LAYERS.STRATA.MODAL, over = LAYERS.LEVEL.MODAL_OVER, popup = LAYERS.STRATA.POPUP },
        print = function(line) NS.Print(line) end,
        inCombat = function() return NS.Compat.InCombat() end,
        schedule = function(sec, fn) return QC:ScheduleTimer(fn, sec) end,
        copyWindow = copyWindow,
        trackPicker = function(swatch) Settings.Editors.TrackPicker(swatch) end,
        releasePicker = function(swatch) Settings.Editors.ReleasePicker(swatch) end,
    })
    return lease
end

--- The library's browser, built on the first ask, or nil without the major or the Options instance.
--- @return table|nil
function B.Browser()
    local l = B.Lease()
    return l and l:Browser() or nil
end

-- ── the surface, as it was: each call reaches the browser ───────────────────────────────────

-- A method of the browser under Settings.IconBrowser's dot-called name, answering `...` without one.
local function pass(method, ...)
    local fallback = { ... }
    B[method] = function(...)
        local b = B.Browser()
        if not b then return unpack(fallback) end
        return b[method](b, ...)
    end
end

pass("Open", false)
pass("Choose", false, "notOpen")
pass("Cancel")
pass("IsOpen", false)
pass("Select")
pass("SetTab")
pass("SetFilter")
pass("SetGlyphSet")
pass("SetSearch")
pass("SetColor")
pass("ScrollTo")
pass("State")
pass("Widgets")
pass("LinkWindow")

-- The browser's fields, read through: its cells and grid size, and once built its frames.
local FIELDS = { cells = true, COLS = true, ROWS = true, GRID_TOP = true, frame = true, catcher = true,
    chrome = true, ctx = true, tabs = true }
setmetatable(B, { __index = function(_, k)
    if not FIELDS[k] then return nil end
    local b = B.Browser()
    return b and b[k] or nil
end })

-- ── what closes it ──────────────────────────────────────────────────────────────────────────

local function cancel() if lease then lease:Cancel() end end

local HANDLERS = {
    { NS.MSG.LIBRARY_CHANGED, function() if lease then lease:Revalidate() end end },
    { NS.MSG.PROFILE_CHANGED, function() if lease then lease:ProfileChanged() end end },
}

-- Its own target (core/Bus.lua): one target holds several different messages.
local receiver
local function listen()
    receiver = receiver or NS.Bus:NewTarget()
    if not receiver then return end
    for _, h in ipairs(HANDLERS) do receiver:RegisterMessage(h[1], h[2]) end
end
listen()

NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    cancel()
    if receiver and not NS.Bus.tracked then
        for _, h in ipairs(HANDLERS) do receiver:UnregisterMessage(h[1]) end
    end
end
NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
end
