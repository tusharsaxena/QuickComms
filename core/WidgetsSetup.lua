local addonName, NS = ...
-- core/WidgetsSetup.lua — every LibKa0s-Widgets-1.0 widget the addon draws: NS.MakeDragHandle (the
-- Comms Pad's drag strip), NS.HeaderButtons and NS.HEADER (every own window's title-bar marks,
-- LibKa0s#86), NS.MakeCopyWindow (the icon browser's Wowhead link window), NS.MakeDropdown (the
-- Preview as window's situation list), NS.MakeTestStrip (the Comms Dial's test-mode strip, TS-1),
-- NS.OpenContextMenu and NS.CloseMenu (the callout popup's
-- emote menu, the library's one shared menu), NS.MakeReorderPool (an editor page's
-- drag-to-reorder rows) and NS.RowBox (the What it sends table's row boxes). NS.HasWidget says whether the library offers one.
--
-- THE FADE (LibKa0s#98, WidgetsFade minor 1; Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER,
-- FF-2): NS.RegisterFade points the library at this addon's config (the profile's `window` table, the
-- General > Window rows), so the library's own windows follow it too; NS.FadeShow / NS.FadeHide show and
-- hide an own window through the fader, NS.FadeShown reads the LOGICAL state (false from the start of a
-- fade-out), NS.Fader attaches one with a spec (a pad's resting alpha and its protected root) and
-- NS.FadeIsFading says whether one runs. DEGRADED: the plain Show and Hide, IsShown, and no fader.
--
-- A seam, nothing else (library-stack-§7), shaped like DropWatcher core/WidgetsSetup.lua: one file
-- leases the major, and the help mark's art arrives resolved from the addon's media seam
-- (core/MediaSetup.lua), because a vendored library cannot know its folder. The strip is born
-- hidden; modules/Pad.lua shows it while the pads are unlocked (KickCD modules/IconGrid_Handle.lua
-- `IconGrid:ApplyLock`). DEGRADED (the library absent): NS.MakeDragHandle answers nil and a pad
-- stays where its saved point puts it; NS.MakeCopyWindow, NS.MakeDropdown, NS.MakeTestStrip (the dial
-- keeps its hub label then), NS.OpenContextMenu and
-- NS.MakeReorderPool and NS.RowBox answer nil too and NS.CloseMenu does nothing (the settings panel, and with it the
-- icon browser and the callout popup, is unavailable then anyway; the Preview as window stays unbuilt).
-- Each widget is looked up on the major at call time, never cached, so a test's wrapper is the one met.

local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)

-- The header strip's figures (W.HEADER, WidgetsHeader 1): a mark's slot and art, the corner inset and
-- the gap between marks; the library's own values when it is absent.
NS.HEADER = (W and W.HEADER) or { SIZE = 18, ART = 12, PAD = 6, GAP = 6 }

--- A drag strip over `parent`, or nil when the library is absent.
--- @param spec table LibKa0s DragHandle spec: label, moveFrame, canDrag, onDragStop, settings, tooltip
--- @return table|nil
function NS.MakeDragHandle(parent, spec)
    if not (W and W.DragHandle) then return nil end
    spec.helpIcon = spec.helpIcon or (NS.Icon and NS.Icon("ph:question")) or nil
    -- The owner (skinning-§1): the strip wears this addon's skin and follows a switch.
    spec.owner = addonName
    return W.DragHandle(parent, spec)
end

--- A window's header marks (LibKa0s#86, standalone-windows "Title-bar controls"): W.HeaderButtons on
--- `bar` with this addon as the owner (its icon folder, skin owner and settings key, equal to the
--- launcher descriptor's `name`), right-aligned, left to right extras · settings · close. Answers the
--- strip (`hb.close`, `hb.settings`, `hb.extras`, `hb.right` for S.Header), or nil when the library
--- is absent.
--- @param bar table
--- @param spec table W.HeaderButtons spec, `owner` filled in here
--- @return table|nil
function NS.HeaderButtons(bar, spec)
    if not (W and W.HeaderButtons) then return nil end
    spec.owner = addonName
    return W.HeaderButtons(bar, spec)
end

--- A read-only copy window (the LibKa0s CopyWindow: text in, Ctrl+C out, Escape closes), or nil when
--- the library is absent. Its frame is built on the first Show. The addon's folder name goes in so
--- the window's close control finds the collection's art.
--- @param d table CopyWindow descriptor: name, scrollName, title, width, height
--- @return table|nil the window's handle: :Show(text), :Hide(), :GetText()
function NS.MakeCopyWindow(d)
    if not (W and W.CopyWindow) then return nil end
    d.addonName = addonName
    return W.CopyWindow(d)
end

--- Whether the library is loaded and offers the widget `name` ("Dropdown", "ContextMenu", ...).
--- @return boolean
function NS.HasWidget(name)
    return (W and W[name]) ~= nil
end

--- The library's Dropdown, `width` wide on `parent`, wearing this addon's skin, or nil when absent.
--- @param opts table|nil Dropdown opts: chevron, check, ...
--- @return table|nil
function NS.MakeDropdown(parent, width, opts)
    if not (W and W.Dropdown) then return nil end
    opts = opts or {}
    opts.owner = addonName
    return W.Dropdown(parent, width, opts)
end

--- The library's test-mode strip on `parent` (W.TestStrip, preview-mode *Where the strip sits*),
--- wearing this addon's skin, or nil when absent. Born hidden; the host shows and hides it.
--- @param opts table TestStrip opts: text, dock, target, gap, clear, ...
--- @return table|nil
function NS.MakeTestStrip(parent, opts)
    if not (W and W.TestStrip) then return nil end
    opts.owner = addonName
    return W.TestStrip(parent, opts)
end

--- Open the library's cascading menu of `rows` under `anchor` (a second call closes it), or nil.
--- @param opts table|nil ContextMenu opts: panel, ...
--- @return table|nil
function NS.OpenContextMenu(anchor, rows, opts)
    if not (W and W.ContextMenu) then return nil end
    opts = opts or {}
    opts.owner = addonName
    return W.ContextMenu(anchor, rows, opts)
end

-- ── the fade (LibKa0s#98) ───────────────────────────────────────────────────────────────────

--- Register this addon's fade config: `source` is a table, or fn() answering one, holding `fade`,
--- `fadeIn`, `fadeOut` and `toolScale`. Read at every show and hide, so a write or a profile switch needs nothing.
function NS.RegisterFade(source)
    if W and W.RegisterFade then W.RegisterFade(addonName, source) end
end

--- Show `frame` with a fade-in (or reverse its fade-out). The plain Show without the library.
function NS.FadeShow(frame)
    if W and W.FadeShow then return W.FadeShow(frame, addonName) end
    frame:Show()
    return true
end

--- Hide `frame` with a fade-out (the real Hide at its end). The plain Hide without the library.
function NS.FadeHide(frame)
    if W and W.FadeHide then return W.FadeHide(frame, addonName) end
    frame:Hide()
    return true
end

--- Whether `frame` is LOGICALLY shown: shown and not fading out. Its own IsShown without the library.
--- @return boolean
function NS.FadeShown(frame)
    if W and W.FadeShown then return W.FadeShown(frame) end
    return frame ~= nil and frame:IsShown() == true
end

--- Attach (or update) `frame`'s fader with `spec` (alpha, secure, host), this addon as its owner.
--- Nil without the library.
--- @return table|nil
function NS.Fader(frame, spec)
    if not (W and W.Fader) then return nil end
    spec = spec or {}
    spec.owner = addonName
    return W.Fader(frame, spec)
end

--- "in" or "out" while `frame` fades, else nil (always nil without the library).
function NS.FadeIsFading(frame)
    if W and W.FadeIsFading then return W.FadeIsFading(frame) end
    return nil
end

--- Close the library's one shared menu (a Dropdown's list or a ContextMenu), if it is open.
function NS.CloseMenu()
    if W and W.CloseMenu then W.CloseMenu() end
end

--- A LibKa0s-Widgets-1.0 LoadingState over `parent`, owned by this addon (its words follow the skin),
--- or nil without the library: the caller then shows nothing while it fills.
function NS.MakeLoadingState(parent, opts)
    if not (W and W.LoadingState and parent) then return nil end
    opts = opts or {}
    opts.owner = addonName
    return W.LoadingState(parent, opts)
end

--- Whether the library offers the pooled reorder list with host widgets and a stepped first build
--- (WidgetsReorderPool 2, LibKa0s v1.139.0): the settings/Editors.lua lists need both.
function NS.HasReorderPool()
    return W ~= nil and type(W.ReorderPool) == "function" and type(W.REORDER_POOL) == "table"
end

--- The library's pooled ReorderPool over `parent` (drag-to-reorder rows that the list owns, made once
--- and bound again), wearing this addon's skin, or nil when absent. Its only caller is
--- settings/Editors.lua's Ed.ReorderRows (the Groups page's Callouts, the Pad and Dial pages' Groups;
--- the owner's C6 of Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS, "pool the same rows"): each
--- pooled row holds the AceGUI row it drew before (WidgetsReorderPool 2's host widgets), and the
--- library steps its first build. A drag is asked through IsDragging(), never `.dragging`.
--- @param parent table the frame the list sits on (an AceGUI holder's content)
--- @param opts table ReorderPool opts
--- @return table|nil
function NS.MakeReorderPool(parent, opts)
    if not NS.HasReorderPool() then return nil end
    opts.owner = addonName
    return W.ReorderPool(parent, opts)
end

--- The library's row box on its own, behind `parent` (WidgetsReorder 9's W.RowBox), in this addon's
--- skin: the What it sends table's rows, which are boxed and never dragged. nil without the library.
--- @param parent table
--- @return table|nil box
function NS.RowBox(parent)
    if not (W and type(W.RowBox) == "function" and parent) then return nil end
    return W.RowBox(parent, { owner = addonName })
end

--- Give a box from NS.RowBox back (before its row goes back to AceGUI's pool). False for anything else.
--- @return boolean
function NS.ReleaseRowBox(box)
    if not (W and type(W.ReleaseRowBox) == "function" and box) then return false end
    return W.ReleaseRowBox(box)
end
