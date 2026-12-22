local addonName, NS = ...
-- core/CoreSetup.lua — NS.Print from LibKa0s-Core-1.0; every tagged chat line leaves through here.
--
-- A descriptor and a degradation stub, nothing else (library-stack-§7). Early in # Core: every
-- later file captures the printer at load. The prefix is handed over as a FUNCTION the library
-- re-reads on every call, so a later change to NS.PREFIX is never frozen out.

-- The one cause clause every degraded seam appends its own "so <what> is unavailable" to, already
-- localized (locales/enUS.lua loads first). Each seam wraps it in its own whole-sentence key.
NS.LIBKA0S_MISSING = NS.L["The LibKa0s library is missing from this installation of %s (expected in libs/LibKa0s)"]
    :format(NS.BRAND)

NS.Util = NS.Util or {}

-- The HOST owns the rejected-event list (events-frames-taint-§1); the [Init] summary and the
-- diagnostics report surface it.
NS.rejectedEvents = NS.rejectedEvents or {}

local lib = LibStub and LibStub("LibKa0s-Core-1.0", true)

if not lib then
    -- Degrade, never error. The printer works (a short pre-library fallback) and says "not
    -- installed" ONCE, on the first line printed.
    local function probeConcat(v) return table.concat({ v }) end
    function NS.IsConcatSafe(v) return (pcall(probeConcat, v)) end
    function NS.SafeToString(v)
        if v == nil then return "nil" end
        if type(v) == "boolean" then return tostring(v) end
        if NS.IsConcatSafe(v) then return tostring(v) end
        return "<secret>"
    end

    local announced = false
    function NS.Util.print(...)
        if not announced then
            announced = true
            print(NS.PREFIX, NS.L["%s; running on reduced built-in fallbacks."]:format(NS.LIBKA0S_MISSING))
        end
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = NS.SafeToString((select(i, ...))) end
        print(NS.PREFIX, table.concat(parts, " "))
    end
    NS.Print = NS.Util.print

    -- The chrome degrades to NOTHING rather than to a hand-copied backdrop (standalone-windows):
    -- Core.SKIN's values are the contract, and a host copy is the copy that goes stale.
    NS.SKIN            = {}
    NS.ApplySkin       = function() end
    NS.MakeCloseButton = function() return nil end
    NS.MakeResizable   = function() return nil end
    -- The stored swatch, keyed or positional, and never the class color: there is no resolver.
    NS.ResolveColor    = function(c)
        if type(c) ~= "table" then return 1, 1, 1, 1 end
        return c.r or c[1] or 1, c.g or c[2] or 1, c.b or c[3] or 1, c.a or c[4] or 1
    end

    -- The SafeRegister* family as ONE-RUNG pcall bodies (events-frames-taint-§1).
    local function reject(rejected, event)
        if type(rejected) ~= "table" then return end
        for i = 1, #rejected do if rejected[i] == event then return end end
        rejected[#rejected + 1] = event
    end
    NS.SafeRegisterEvent = function(target, event, handler, rejected)
        local ok = pcall(target.RegisterEvent, target, event, handler)
        if not ok then reject(rejected, event) end
        return ok
    end
    NS.SafeRegisterUnitEvent = function(frame, event, rejected, unit1, unit2)
        local ok = pcall(frame.RegisterUnitEvent, frame, event, unit1, unit2)
        if not ok then reject(rejected, event) end
        return ok
    end
    NS.SafeRegisterEvents = function(target, events, handler, rejected)
        local n = 0
        for _, event in ipairs(events) do
            if NS.SafeRegisterEvent(target, event, handler, rejected) then n = n + 1 end
        end
        return n
    end
    -- The icon crop (skinning-§11) as ONE-RUNG copies of LibKa0s CoreIcon's: 0.08 a side, game icon
    -- art a file id or an Interface\Icons\ path. The library's own calls replace them below.
    NS.ICON_CROP = 0.08
    NS.IsIconArt = function(v)
        if type(v) == "number" then return true end
        return type(v) == "string" and v:lower():find("^interface[\\/]icons[\\/]") ~= nil
    end
    NS.IconFloor = function(z) return math.max(tonumber(z) or 0, NS.ICON_CROP) end
    NS.CropIcon = function(tex, z)
        z = tonumber(z) or NS.ICON_CROP
        tex:SetTexCoord(z, 1 - z, z, 1 - z)
        return true
    end
    NS.SetIcon = function(tex, icon, z)
        tex:SetTexture(icon)
        if NS.IsIconArt(icon) then return NS.CropIcon(tex, z) end
        tex:SetTexCoord(0, 1, 0, 1)
        return false
    end
    return
end

NS.IsConcatSafe, NS.SafeToString = lib.IsConcatSafe, lib.SafeToString

NS.SafeRegisterEvent     = lib.SafeRegisterEvent
NS.SafeRegisterUnitEvent = lib.SafeRegisterUnitEvent
NS.SafeRegisterEvents    = lib.SafeRegisterEvents

-- The icon crop, LibKa0s CoreIcon's (skinning-§11, the owner's R10/R11 of Ka0sAddonsCommonTasks
-- docs/2026-12-21-IS_REDESIGN_LK140): game icon art is drawn cropped ICON_CROP (0.08) a side through
-- these calls, never a hand-written number; a player's Zoom is floored at it for that art.
NS.ICON_CROP = lib.ICON_CROP
NS.IsIconArt = lib.IsIconArt
NS.CropIcon  = lib.CropIcon
NS.SetIcon   = lib.SetIcon
NS.IconFloor = lib.IconFloor

-- The shared Ka0s window edge and the corner grip, published flat so a module reaches them by name
-- rather than through a private lookalike (standalone-windows).
NS.SKIN          = lib.SKIN
NS.MakeResizable = lib.MakeResizable

-- WRAPPED, TO SAY WHO IS ASKING (skinning-§1): every library factory that takes an owner is given
-- one. With no `skin` table the window edge is the owner's skin (core/SkinSetup.lua registers it),
-- through its facade's Shell, which also draws the skin's top bar; a frame that has no title band
-- hands NS.SKIN, or a table of its own, and is drawn exactly as before.
NS.ApplySkin = function(frame, skin)
    return lib.ApplySkin(frame, skin, addonName)
end

-- The one class-color resolver (options-ui-§17): a stored swatch through its "Use class color"
-- companion, the swatch's alpha kept, an unresolvable class falling through to the swatch.
NS.ResolveColor  = lib.ResolveColor

-- WRAPPED, TO SAY WHO IS ASKING (standalone-windows, a MUST). Every close control the addon draws
-- is built through here, because a two-argument call to the factory silently draws the fallback
-- glyph. The one close control it does not draw is the callout popup's on Blizzard's settings-window
-- template, which brings its own X (an accepted deviation, docs/ARCHITECTURE.md); the popup's
-- fallback window, for a client without the template, draws its mark through here.
--   grep -rn 'MakeCloseButton(' --include='*.lua' | grep -v '/libs/'
-- returns this definition and calls to NS.MakeCloseButton, and nothing else.
NS.MakeCloseButton = function(parent, onClick)
    return lib.MakeCloseButton(parent, onClick, addonName)
end

-- `sink` is the Lua global print so the headless harness captures every chat line.
local printer = lib:New({
    prefix = function() return NS.PREFIX end,
    sink   = function(line) print(line) end,
})

-- NS.Print and NS.Util.print MUST be the SAME function object: AceAddon:NewAddon(NS, ...,
-- "AceConsole-3.0") stamps AceConsole's :Print over NS.Print, and core/QuickComms.lua reclaims it
-- by repointing NS.Print at NS.Util.print (architecture-§2, anti-pattern #36).
NS.Print = printer.Print
NS.Util.print = NS.Print
