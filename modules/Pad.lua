local _, NS = ...
-- modules/Pad.lua — the Comms Pad's frames (spec §10.1, §10.3, §10.4).
--
-- The root is a plain BackdropTemplate frame wearing the Ka0s skin (NS.ApplySkin), dressed at every
-- rebuild by the pad's Main window tab (Pad_Render.WindowLook: border and background), its Header
-- tab (Pad_Render.HeaderLook: the header row's height, font, background and edge), its Section titles
-- tab (Pad_Render.SectionLook: each title row's height and font, and the band behind it) and its Buttons tab (Pad_Render.ButtonLook: each button's body, edge, label font and glow);
-- it becomes protected in combat because its buttons are secure. Every button
-- IS a send button (spec §9.1),
-- built by SendEngine, dressed by Pad_Render, pooled per pad with NS.Pool and never destroyed. The
-- header row (situation chip, lockdown chip, stale hint, the marks) is a plain child;
-- the LibKa0s drag strip sits above the root, reads `<pad name>  PREVIEW` / `TEST MODE`, and shows
-- while unlocked or while it carries that marker: a locked display MAY keep its handle shown only to
-- carry the mode's marker word, with the drag refused (preview-mode, *Where the strip sits*, the
-- tagged-handle bullet, v2.129.0), so the pad docks no TestStrip; its canDrag refuses while
-- locked or in combat. canDrag guards only the start: when combat begins mid-drag, the
-- RESTRICTION_CHANGED edge ends the drag itself (endDrags), so the strip's OnDragStop never stops
-- the protected root in combat.
--
-- PROTECTED WORK IS OUT OF COMBAT ONLY. Apply, Release and ResetPositions' anchoring run through
-- Surfaces and SendEngine.RunOrQueue; Apply also declines on its own in combat. Visibility is the
-- SendEngine state driver (spec §10.3), never an insecure Show/Hide on the root. What may change in
-- combat is insecure: alpha (the fade), the padlocks, the lockdown chip, the stale hint, the
-- cooldown veil and the flashes. Tab switching and collapse are refused in combat with one line
-- (spec §10.2, the C8 fallback); the wheel is heard over the header, the root and every button. The
-- position is `pads[id].point = { point, relativePoint, x, y }`
-- (a member row since phase 3, spec §5.1), shaped as DropWatcher modules/Window.lua `savePoint` /
-- `applyPoint`. It is the `pad.point` member row (settings/SchemaMembers.lua): the drag and Reset
-- position write it through Library.SetSurfacePoint, which hands it to the seam (architecture-§5);
-- the active tab is session state in NS.State. The collapsed state is the `pad.collapsed` member
-- row, stored in the profile like Lock (MIN-QC, ruling D1 B; standalone-windows *The minimize mark*):
-- the pad keeps its own fold (PadLayout's box by the growth edge, the protected root re-laid out of
-- combat) behind the library's stock minimize mark, and the fold writes neither the point nor the layout. Every rebuild re-anchors the root from the active profile (spec §10.4: the
-- point lives in the profile), so a profile switch, copy or reset moves an existing pad; a frame
-- being dragged, or whose drag stop is held for combat end, keeps the cursor's place.
-- A held stop the stand-down dropped is filed again by the stand-up, and a new drag clears it.
-- The root is pinned by its growth edge (PadLayout.EdgePoint, B2): its top for down growth, its
-- bottom for up growth, where the header row and the drag strip then sit too; a drop is saved as that
-- edge's point, so a resize or a reload grows the pad away from the strip and never drifts it.
-- The Icons tab (B9) is read once per rebuild (IconStyle.Config) and painted on every button; its icon
-- size feeds the buttons' geometry. A button the rebuild leaves unused, and every button of a released pad,
-- loses its glow (Glow.ReleaseFree) and is disarmed (disarmFree); one the rebuild takes back keeps its
-- armed line until arm() gives it another (F-006); a send result starts an After sending glow (Glow.Sent).
-- A press on a placeholder, or on a previewed button that would send, plays the same sent flash and
-- glow on that button alone, with the send sound (qcPreviewSent, TS-4, TS-1, TS-2): insecure, with
-- nothing on the bus and no guard stamp.

NS.Pad = NS.Pad or {}
local Pad = NS.Pad
local PL = NS.PadLayout
local R = NS.PadRender
local State = NS.State
local L = NS.L
local Perf = NS.Perf
local LAYERS = NS.Constants.LAYERS

local TAG = "Pad"
local FLASH_SECONDS = 0.4
local DEFAULT_POINT = { "CENTER", "CENTER", 0, -150 }
Pad.DEFAULT_POINT = DEFAULT_POINT   -- read, never written, by settings/Slash.lua and settings/Pads.lua

local pads = {}   -- [padId] = instance; frames are reused across rebuilds and profiles

local function profilePad(id)
    local db = NS.db
    return db and db.profile.pads[id]
end

local function inCombat() return NS.Compat.InCombat() end

-- What the drag strip calls a pad: its name, or the generic one.
local function padName(id)
    local pad = profilePad(id)
    return pad and pad.name or L["Comms Pad"]
end
local function isLocked() return NS.Setting("locked") ~= false end

local function session(key)
    State[key] = State[key] or {}
    return State[key]
end

local function growsUp(id)
    local pad = profilePad(id)
    return PL.GrowsUp(pad and type(pad.layout) == "table" and pad.layout.growth)
end

-- The stored point, read as the growth edge's (a drop was saved as one; a default or typed point
-- keeps its offsets on that edge).
local function applyPoint(inst)
    local pad = profilePad(inst.id)
    local pt = (pad and type(pad.point) == "table") and pad.point or DEFAULT_POINT
    local point, y = PL.EdgePoint(pt[1], pt[4], nil, growsUp(inst.id))
    inst.root:ClearAllPoints()
    inst.root:SetPoint(point, UIParent, pt[2] or "CENTER", tonumber(pt[3]) or 0, y)
end

-- Place the drag strip on the pad's growth edge, at its width, flipped to the other side when it would
-- leave the screen (the DragHandle place spec, LibKa0s#120, PS-QC). The spec has no onDrop, so the
-- library re-places only on the strip's show and hide and on the root's size change; every move path
-- the pad drives (a drag stop, a reset, the layout pass) calls this. Nothing without the library.
local function placeHandle(inst)
    local h = inst.handle
    if h and type(h.Place) == "function" then h:Place() end
end

-- The point is the `pad.point` member row: Library.SetSurfacePoint writes it through the seam; the pad only asks.
-- Whatever point the client left after the drag is turned into the growth edge's, at the height the
-- pad is drawn at.
local function savePoint(inst)
    local point, _, relativePoint, x, y = inst.root:GetPoint(1)
    if not point then return end
    point, y = PL.EdgePoint(point, y, inst.height or 0, growsUp(inst.id))
    if NS.Library.SetSurfacePoint("pad", inst.id, { point, relativePoint, x, y }) then
        NS.Debug(TAG, "%s moved to %s %s,%s", inst.id, point, x, y)
    else
        -- Refused: put the pad back on its saved place now, so it never sits where nothing was saved.
        NS.Debug(TAG, "%s move to %s %s,%s refused", inst.id, point, x, y)
        applyPoint(inst)
    end
    placeHandle(inst)
end

-- ── buttons ───────────────────────────────────────────────────────────────────────────────────

local function forEachButton(fn)
    for _, inst in pairs(pads) do
        for _, btn in ipairs(inst.buttons.active) do fn(btn) end
    end
end

--- The spam guard is global (D12): one press dims every button on every pad, and every wedge on every
--- dial (modules/Dial.lua, which a wedge's press reaches through here too), for the window.
function Pad.Cooldown(window)
    if NS.Dial and NS.Dial.Cooldown then NS.Dial.Cooldown(window) end
    forEachButton(function(btn) R.SetCooling(btn, true) end)
    if State.padCoolTimer then NS.addon:CancelTimer(State.padCoolTimer) end
    State.padCoolTimer = NS.addon:ScheduleTimer(function()
        State.padCoolTimer = nil
        forEachButton(function(btn) R.SetCooling(btn, false) end)
    end, tonumber(window) or 1)
end

-- A press on a placeholder or previewed button (SendEngine's echo branch, TS-4): the sent flash and
-- the After sending glow on this button alone, as a send result would paint them, with the send sound
-- when Play a sound on send is on (TS-1). Insecure; the flash timer is the stand-down's to cancel, with
-- the others.
local function previewSent(btn)
    R.Flash(btn, "sent")
    NS.Glow.Sent(btn)
    local timers = session("padFlashTimers")
    local handle
    handle = NS.addon:ScheduleTimer(function()
        timers[handle] = nil
        R.Unflash(btn)
    end, FLASH_SECONDS)
    timers[handle] = true
    NS.PlaySendSound()
end

local function newButton(inst)
    local btn = NS.SendEngine.NewButton(inst.root, function(_, _, window) Pad.Cooldown(window) end)
    btn.qcPreviewSent = previewSent
    btn.qcTipGroup = inst.tipGroup
    R.Dress(btn, function() Pad.SetHover(inst.id, true) end, function() Pad.SetHover(inst.id, false) end)
    -- An insecure hook, as Dress hooks OnEnter: it never touches the secure click path.
    btn:EnableMouseWheel(true)
    btn:HookScript("OnMouseWheel", function(_, delta) Pad.Wheel(inst.id, delta) end)
    return btn
end

-- A section title: its text on a band of its own (a plain BackdropTemplate child of the root, mouse
-- off), which the Section titles tab's background and border dress (R.ApplySectionBand). The text is
-- the band's, so the band never draws over it. The pool holds the text; the band goes with it.
local function newTitle(inst)
    local band = CreateFrame("Frame", nil, inst.root, "BackdropTemplate")
    band:EnableMouse(false)
    local fs = band:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs.qcBand = band
    return fs
end

local function releaseTitle(fs)
    fs.qcBand:Hide()
end

-- A section title's hit frame (groups polish R4): a plain, non-secure Button over the title row,
-- made and placed out of combat with the layout. A right-click opens the Groups page on its group
-- (QC:EditGroup, which prints the settings refusal in combat); a left-click does nothing, as the
-- title did. It keeps the pad's hover (the fade) and hands the wheel on, as a button does.
local function newTitleHit(inst)
    local hit = CreateFrame("Button", nil, inst.root)
    hit.qcTipGroup = inst.tipGroup
    hit:RegisterForClicks("RightButtonUp")
    hit:EnableMouseWheel(true)
    hit:SetScript("OnClick", function(self, button)
        if button == "RightButton" and self.qcGroupId then NS.addon:EditGroup(self.qcGroupId) end
    end)
    hit:SetScript("OnEnter", function(self)
        Pad.SetHover(inst.id, true)
        local g = self.qcGroupId and NS.Library.Group(self.qcGroupId)
        R.ShowLines(self, g and g.name or "", { L["Right-click to edit this group."] })
    end)
    hit:SetScript("OnLeave", function(self)
        NS.Tip.HideFor(self)
        Pad.SetHover(inst.id, false)
    end)
    hit:SetScript("OnMouseWheel", function(_, delta) Pad.Wheel(inst.id, delta) end)
    return hit
end

local function releaseTitleHit(hit)
    hit.qcGroupId = nil
end

-- A released button is parked armed (F-006): the rebuild takes most of them straight back, and one
-- given its old line again keeps it with no secure write (SendEngine.Arm). Hidden by the pool, it
-- takes no click while parked; disarmFree disarms whatever the rebuild did not take back.
local function releaseButton(btn)
    btn.qcSlot = nil
end

-- Every parked button disarmed (a disarmed one writes nothing): after a rebuild placed its buttons,
-- and after a release. Out of combat, as both are.
local function disarmFree(pool)
    for _, btn in ipairs(pool.free) do NS.SendEngine.Disarm(btn) end
end

-- The echo a disarmed button prints: always a list (Preview.SlotEcho's), a test placeholder's string
-- or a bare line wrapped as one entry.
local function echoList(slot)
    local e = slot.echo or slot.line
    if type(e) == "string" then return { e } end
    return e
end

-- Armed when the slot baked; otherwise disarmed, keeping only what a click may still do (a solo
-- self-print). A refused or placeholder button carries no chat type, so its click reports nothing.
-- lockText names an action's live lock (the press reads it from the current snapshot, CA-M2-R1),
-- so a padlocked action in a press is explained by its lock, never tracked as a send.
-- A previewed button (spec §13.3) keeps its line for the tooltip and is disarmed, and carries neither
-- the solo self-line nor the lock text: a previewed button sends and reports nothing. It carries an
-- `echo` instead (QC-07: Surfaces.MarkPreview's NS.Preview.SlotEcho, its line with missing tokens
-- mocked, or why it sends nothing), which the click hook prints locally ("[QC] /p Pulling next
-- pack"), so a preview shows what a live press would have sent; a test placeholder's echo names it
-- as one. The echo names no lock: locks read your real group, not the previewed situation, so a
-- previewed raid or M+ button would nearly always carry one. Baked out of combat, so a press in
-- combat only prints a string and writes no attribute. An armed live slot whose text uses
-- {coordinates} carries `rebake` (Surfaces.Slot), which SendEngine's PreClick hook calls out of combat
-- to re-arm the line with where you are at the press (QF-03), and so does one whose callout has
-- several wordings, to re-arm it with a fresh pick (QC-1); no other button carries one.
-- A slot arms when at least one of its actions baked (combined actions §3): a ping-only or a
-- marker-only callout has no chat type and still arms. The meta carries the baked actions, their
-- chat types and locks, and the skipped ones.
local function lockText(lock)
    return lock and (R.LOCK_TEXT[lock] or tostring(lock))
end

-- Whether the slot would arm live: a line, and at least one action baked into it.
local function bakedLive(slot)
    return slot.line and slot.actions and #slot.actions > 0
end

-- The press meta for `slot`, before the arm adds the live slot's rebake and cooldown.
local function slotMeta(slot, preview)
    local live = not preview
    return { calloutId = slot.calloutId, surfaceId = slot.surfaceId, name = slot.name,
        chatTypes = slot.chatTypes, actions = slot.actions, locks = slot.locks,
        skipped = slot.skipped, reason = slot.reason, selfText = live and slot.selfText or nil,
        echo = (preview or slot.reason == "testMode") and echoList(slot) or nil,
        echoFresh = preview and slot.echoFresh or nil,
        lockText = live and lockText or nil }
end

-- TS-2: a previewed slot plays its callout's cooldown as a preview sweep at its click, a test
-- placeholder the profile's Callout cooldown (none at 0, as live); SendEngine's echo branch. Only
-- a previewed slot that would arm live (an action baked) sweeps: one that would send nothing never
-- starts a cooldown live, so its preview plays none either (TS-REV).
local function previewCooldown(slot, preview)
    if preview then
        if bakedLive(slot) then return slot.cooldown end
        return nil
    end
    if slot.reason == "testMode" then return NS.Cooldown.For(nil) end
    return nil
end

local function arm(btn, slot)
    local preview = slot.preview == true
    local meta = slotMeta(slot, preview)
    meta.previewCooldown = previewCooldown(slot, preview)
    if bakedLive(slot) and not preview then
        meta.rebake = slot.rebake
        -- QC-3: an armed live slot carries its callout's cooldown; Arm writes it for the secure half.
        meta.cooldown = slot.cooldown
        NS.SendEngine.Arm(btn, slot.line, meta)
    else
        NS.SendEngine.Disarm(btn, meta)
    end
end

-- The dial's callout wedges are armed exactly as a button is (modules/Dial.lua).
Pad.ArmSlot = arm

-- A title row's width: its block's in a packed row (Pad_Layout), else the pad's inside its padding.
-- The band and the hit frame both span it.
local function titleWidth(item, box)
    return math.max(1, item.w > 0 and item.w or (box.width - 2 * item.x))
end

-- Every button and section title of the layout: each button in the pad's Buttons tab (`clook`, R.ButtonLook)
-- and its icon in the Icons tab (`icfg`); each title in the Section titles tab's look (`slook`,
-- R.SectionLook): its band across the row, its text on the band's left edge, clear of its border.
local function place(inst, box, style, clook, slook, icfg)
    for _, item in ipairs(box.items) do
        if item.kind == "button" then
            local btn = NS.Pool.Acquire(inst.buttons, function() return newButton(inst) end)
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", inst.root, "TOPLEFT", item.x, -item.y)
            btn:SetSize(item.w, item.h)
            R.Paint(btn, item.slot, style, item.w, icfg)
            R.ApplyButtonLook(btn, clook, item.w, item.h)
            arm(btn, item.slot)
            local list = inst.byCallout[item.slot.calloutId] or {}
            list[#list + 1] = btn
            inst.byCallout[item.slot.calloutId] = list
        else
            local fs = NS.Pool.Acquire(inst.titles, function() return newTitle(inst) end)
            local band, inset = fs.qcBand, slook.inset
            band:ClearAllPoints()
            band:SetPoint("TOPLEFT", inst.root, "TOPLEFT", item.x, -item.y)
            band:SetSize(titleWidth(item, box), item.h)
            R.ApplySectionBand(band, slook)
            band:Show()
            fs:ClearAllPoints()
            fs:SetPoint("LEFT", band, "LEFT", inset, 0)
            -- A title in a packed row (Pad_Layout) stops at its block's width, cut short on one line;
            -- any other sizes to its text (0), as a pooled one may have carried a width.
            fs:SetWordWrap(false)
            fs:SetJustifyH("LEFT")
            fs:SetWidth(item.w > 0 and math.max(1, item.w - 2 * inset) or 0)
            fs:SetText(R.SectionTitle(item))
            R.ApplyFont(fs, slook.font)
            -- Only a group the profile has: test mode's placeholders ("test.N") name none.
            if item.groupId and NS.Library.Group(item.groupId) then
                local hit = NS.Pool.Acquire(inst.titleHits, function() return newTitleHit(inst) end)
                hit.qcGroupId = item.groupId
                hit:ClearAllPoints()
                hit:SetPoint("TOPLEFT", inst.root, "TOPLEFT", item.x, -item.y)
                hit:SetSize(titleWidth(item, box), item.h)
            end
        end
    end
end

--- A pad's settings mark, on its drag strip and its header row: this pad's own page, the pad picked
--- (settings/Pads.lua PD.Edit), else the addon's settings where that page is not there.
function Pad.OpenSettings(id)
    local QC = NS.addon
    if QC and QC.EditPad then return QC:EditPad(id) end
    if QC and QC.OpenSettings then QC:OpenSettings() end
    return false
end

-- ── the frame ───────────────────────────────────────────────────────────────────────────────

local function build(id)
    local pad = profilePad(id) or {}
    local root = CreateFrame("Frame", "QuickCommsPad" .. id, UIParent, "BackdropTemplate")
    root:SetClampedToScreen(true)
    root:SetMovable(true)
    root:SetFrameStrata(LAYERS.STRATA.HUD)
    -- Before any child: high in its strata (#14), and they ride it.
    root:SetFrameLevel(UIParent:GetFrameLevel() + LAYERS.LEVEL.HUD)
    root:EnableMouseWheel(true)
    root:SetScript("OnMouseWheel", function(_, delta) Pad.Wheel(id, delta) end)
    -- Core's edge from its own table: a pad has no title band, and the owner's Shell draws one.
    NS.ApplySkin(root, NS.SKIN)
    local inst = { id = id, debugKey = "pad." .. id, root = root, buttons = NS.Pool.New(), titles = NS.Pool.New(), titleHits = NS.Pool.New(),
        byCallout = {}, hover = 0, live = false }
    -- A plain BackdropTemplate child: the Header tab dresses it at every Apply. Under it, on its rect,
    -- the header's band (R5-QC1): a plain frame the library's S.TitleBar paints (R.ApplyHeaderLook).
    -- Its own frame, never the header's backdrop, which the Header tab's stored look owns: two
    -- painters on one backdrop would clobber each other. The band one level over the root and the
    -- header over the band, so neither ties with the root's own backdrop.
    local header = CreateFrame("Frame", nil, root, "BackdropTemplate")
    local band = CreateFrame("Frame", nil, root)
    band:SetFrameLevel(root:GetFrameLevel() + LAYERS.LEVEL.PAD_BAND)
    band:SetPoint("TOPLEFT", header, "TOPLEFT", 0, 0)
    band:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
    band:Hide()
    header:SetFrameLevel(root:GetFrameLevel() + LAYERS.LEVEL.PAD_HEADER)
    header.qcHeadBand = band
    header:SetHeight(PL.HEADER_H)
    header:EnableMouse(true)
    header:EnableMouseWheel(true)
    header:SetScript("OnMouseWheel", function(_, delta) Pad.Wheel(id, delta) end)
    header:SetScript("OnEnter", function()
        Pad.SetHover(id, true)
        Pad.ShowWhy(id, header)
    end)
    header:SetScript("OnLeave", function()
        NS.Tip.HideFor(header)
        Pad.SetHover(id, false)
    end)
    -- The header row's marks, collapse · lock · settings · close (AF-HDR-QC; standalone-windows, *Which
    -- marks a window owes*, v2.115.0: the pads are this addon's primary display). Lock is the one lock
    -- seam `/qc lock`, the Lock frame row and the launcher's Locked entry call; settings opens this
    -- pad's page; the X hides this pad and keeps its settings, as the drag strip's X does.
    R.DressHeader(header, function() Pad.ToggleCollapsed(id) end, {
        locked = isLocked(),
        onLock = function() NS.SlashVerbs.ToggleLock() end,
        onSettings = function() Pad.OpenSettings(id) end,
        onClose = function() NS.SlashVerbs.ClosePad(id) end,
    })
    inst.header, inst.headBand = header, band
    -- The label is set again on every Apply (stripLabel), so a rename and a preview reach it.
    -- ignoreParentAlpha (DragHandle minor 5, QUI-Z11): the strip is the root's child and the root takes
    -- the pad's alpha (Pad.ApplyAlpha), so without it the strip would fade with the pad while it is
    -- still clickable (frame-layering-§2).
    inst.handle = NS.MakeDragHandle(root, {
        ignoreParentAlpha = true,
        label = pad.name or L["Comms Pad"],
        moveFrame = root,
        -- The place spec (WidgetsDragPlace, LibKa0s#120, PS-QC): the library sits the strip on the
        -- edge the pad grows away from, DRAG_HANDLE.GAP out, at the pad's width (never under its own label
        -- and marks), and flips it to the other side near the screen's edge. No onDrop and no snap:
        -- savePoint keeps saving the growth edge's point (migrations and restores read it).
        place = { extent = root, grow = function() return growsUp(id) and "UP" or "DOWN" end },
        canDrag = function() return not isLocked() and not inCombat() end,
        -- A new drag supersedes any stop still held for an earlier one (endDrags).
        onDragStart = function()
            inst.dragHeld = nil
            inst.dragging = true
        end,
        onDragStop = function()
            inst.dragging = nil
            savePoint(inst)
        end,
        -- NO onRightClick (SRC-QC-02; standalone-windows, *A right-click opens what the gear opens*,
        -- standard v2.118.0): DragHandle minor 17 answers a right-click on the strip and every mark
        -- with `settings` below, this pad's page. Through SRC-QC-01 it opened the root page.
        -- The strip's marks, [?][settings][close] (DragHandle minor 15; standalone-windows, *The drag
        -- strip's marks*, v2.115.0; AF-STRIP-QC). Settings opens this pad's own page (Pad.OpenSettings);
        -- the X hides this pad on this character and keeps its settings (SlashVerbs.ClosePad), the
        -- header row's X's twin. Each mark carries its own words, so none falls back to the strip's.
        settings = function() Pad.OpenSettings(id) end,
        settingsTooltip = { title = L["Open settings"] },
        onClose = function() NS.SlashVerbs.ClosePad(id) end,
        closeTooltip = { title = L["Hide this pad"], body = { L["Its settings are kept. Bring it back with /qc show, Show window on the minimap menu, or Show this pad on its settings page."] } },
        tooltip = { title = function() return padName(id) end, body = { function()
            return isLocked() and L["Right-click for settings."] or L["Drag to move. Right-click for settings."]
        end } },
    })
    -- The pad's window group (AD-92-QC, standalone-windows *Tooltip placement*): the whole display and
    -- its drag strip while it shows, so a body tooltip opens outside both, never beside one button.
    -- Each button and section title carries it (`qcTipGroup`) for PadRender's placement.
    inst.tipGroup = { main = root, panels = { inst.handle } }
    -- The fade (LibKa0s#98, FF-2; C4): the root is protected (it carries the secure buttons), so it
    -- fades IN only, to its resting alpha read live (Pad.RestAlpha: Master alpha times the pad's own
    -- fade), and hides at once; in combat the fader does nothing. The driver still owns visibility.
    NS.Fader(root, { secure = true, alpha = function() return Pad.RestAlpha(id) end })
    pads[id] = inst
    applyPoint(inst)
    NS.Debug(TAG, "built %s", id)
    return inst
end

-- The header row on the growth edge: on top for down growth, at the bottom for up growth. The row
-- stands `edge` in from the window's edge on three sides (R5-QC1, Loot History's band: R.WindowLook's
-- edge). Out of combat, from Apply. The drag strip is the library's to place (placeHandle).
local function anchorEdge(inst, up, edge)
    local root, header, e = inst.root, inst.header, edge or 0
    header:ClearAllPoints()
    if up then
        header:SetPoint("BOTTOMLEFT", root, "BOTTOMLEFT", e, e)
        header:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", -e, e)
    else
        header:SetPoint("TOPLEFT", root, "TOPLEFT", e, -e)
        header:SetPoint("TOPRIGHT", root, "TOPRIGHT", -e, -e)
    end
end

local function headerState(inst, plan)
    local snap = plan.snapshot or {}
    -- A preview names the situation as its menu does (the dungeon, the raid's difficulty, the
    -- battleground), not as a live snapshot would read. A live one reads "Quick Comms: <situation>"
    -- (dial polish, spec item 11); a section title is matched against the situation alone (B1).
    local said = plan.preview and L["Preview: %s"]:format(NS.Preview.Label(plan.preview))
        or plan.test and L["Test mode"] or nil
    local situation = said or R.SituationText(snap, NS.Compat.DungeonName(snap.challengeMapID))
    return {
        situation = said or L["Quick Comms: %s"]:format(situation),
        -- what the header says without its prefix: PL.Compute hides a section title equal to it (B1)
        said = situation,
        -- The strip's marker (R.StripLabel): a preview's, else test mode's (a preview is a test plan).
        mark = plan.preview and L["PREVIEW"] or plan.test and L["TEST MODE"] or nil,
        lockdown = plan.lockdownChip == true and NS.Setting("behavior.lockdownChip") ~= false,
        stale = State.surfaceStale ~= nil and State.surfaceStale[inst.id] == true,
        test = plan.test == true,
        collapsed = Pad.IsCollapsed(inst.id),
    }
end

-- A settings table, or an empty one in its place.
local function asTable(t)
    return type(t) == "table" and t or {}
end

-- The root's scale: the master scale times the pad's own, never under the floor.
local function rootScale(layout)
    return math.max(NS.Library.MIN_SURFACE_SCALE, (tonumber(NS.Setting("scale")) or 1) * (tonumber(layout.scale) or 1))
end

-- Every button, title and title hit parked for the rebuild to take again.
local function releaseAll(inst)
    NS.Pool.ReleaseAll(inst.buttons, releaseButton)
    NS.Pool.ReleaseAll(inst.titles, releaseTitle)
    NS.Pool.ReleaseAll(inst.titleHits, releaseTitleHit)
end

-- The root sized to the layout's box, the header row on its growth edge.
local function sizeRoot(inst, layout, box)
    inst.root:SetScale(rootScale(layout))
    inst.root:SetSize(box.width, box.height)
    inst.width, inst.height = box.width, box.height
    anchorEdge(inst, box.up, box.edge)
    inst.header:SetHeight(box.headerH)
    R.FitCollapse(inst.header, box.headerH)
end

-- After the buttons: the strip's label and marker, the lock, the visibility driver and the alpha. The
-- driver hides the pad under `/qc toggle`'s hide and when this character closed it with its X. A pad
-- the driver is about to show from hidden fades in (LibKa0s#98, FF-2): the fader shows it at alpha 0
-- before the driver is registered, which then keeps it shown; a pad that stays hidden is never shown.
-- Say `text`, whether the pad shows and why not, when it changed (DC-4), and keep it for the report.
local function traceShown(inst, text)
    inst.visibility = text
    NS.DebugChanged(inst.debugKey, TAG, "%s %s", inst.id, text)
end

--- Pad `id`'s last visibility words and whether it is on screen now; nil for a pad not built.
function Pad.Visibility(id)
    local inst = pads[id]
    if not inst then return nil end
    return inst.visibility, inst.root:IsShown() and true or false
end

local function finishApply(inst, id, plan, look, hstate)
    inst.mark = hstate.mark
    if inst.handle then inst.handle:SetLabel(R.StripLabel(padName(id), hstate.mark)) end
    Pad.ApplyLock()
    local master, hidden, closed = NS.Setting("visibility"), not NS.SlashVerbs.PadsShown(), NS.SlashVerbs.PadClosed(id)
    local driver = PL.VisibilityDriver(master, look.visibility, plan.hasActive, plan.test == true, hidden or closed)
    traceShown(inst, PL.VisibilityText(driver, hidden, closed, master, look.visibility))
    if not inst.root:IsShown() and NS.SendEngine.DriverShows(driver) then NS.FadeShow(inst.root) end
    NS.SendEngine.SetVisibility(inst.root, driver)
    Pad.ApplyAlpha(id)
end

--- Rebuild one pad from its plan. Out of combat only: Surfaces runs it through RunOrQueue.
--- @return boolean applied
function Pad.Apply(id, plan)
    if inCombat() then return false end
    local pad = profilePad(id)
    if not (pad and plan) then return false end
    local t0 = Perf.on and debugprofilestop()
    local inst = pads[id] or build(id)
    if not (inst.dragging or inst.dragHeld) then applyPoint(inst) end
    inst.plan, inst.live = plan, true
    releaseAll(inst)
    inst.byCallout = {}
    local layout, look = asTable(pad.layout), asTable(pad.look)
    local icfg = NS.IconStyle.Config(pad.icon, "pad")
    local sections = PL.VisibleSections(plan.sections, pad.groupsAs, session("padTab")[id])
    local hstate = headerState(inst, plan)
    -- The looks the last rebuild built are reused while their settings hold (Pad_Render's signatures).
    inst.hlook = R.HeaderLook(pad.header, inst.hlook)
    local hlook = inst.hlook
    inst.slook = R.SectionLook(pad.section, inst.slook)
    local slook = inst.slook
    local button = asTable(pad.button)
    -- The buttons' look first: the cells grow with the size the label draws at (Skin.HudFontSize,
    -- LibKa0s v1.82.0), not the size the Buttons tab stores.
    inst.clook = R.ButtonLook(button, inst.clook)
    -- The header wears its font and text before the layout, so the pad is as wide as the row needs
    -- (R.HeaderMinWidth), no wider.
    R.ApplyHeaderLook(inst.header, hlook)
    R.PaintHeader(inst.header, hstate)
    -- The window's look before the layout: its edge is how far in the header stands (R5-QC1).
    inst.wlook = R.WindowLook(look, inst.wlook)
    local edge = inst.wlook.edge
    local box = PL.Compute(sections, layout, { collapsed = hstate.collapsed, headerH = hlook.height, button = button,
        fontSize = inst.clook.font.size, titleSize = slook.font.size, titleH = slook.height, situation = hstate.said, iconSize = icfg.size,
        minWidth = R.HeaderMinWidth(inst.header) + 2 * edge, edge = edge })
    sizeRoot(inst, layout, box)
    R.ApplyWindowLook(inst.root, inst.wlook)
    place(inst, box, layout.style, inst.clook, slook, icfg)
    disarmFree(inst.buttons)
    NS.Glow.ReleaseFree(inst.buttons)
    finishApply(inst, id, plan, look, hstate)
    if t0 then Perf.Note("padLayout", debugprofilestop() - t0) end
    return true
end

--- Make pad `id`'s frames ahead of its draw (modules/Surfaces.lua's stepped rebuild, QC-PL-1): the pad
--- itself, then parked buttons, titles and title hits up to what `plan` draws, at most `cap` frames
--- (Pad.WARM_CAP). A pad made here stays hidden until its first Apply shows it. Out of combat only.
--- @return number frames made (0: the next Apply makes none)
Pad.WARM_CAP = 16
function Pad.Warm(id, plan, cap)
    if inCombat() or not (profilePad(id) and plan) then return 0 end
    cap = cap or Pad.WARM_CAP
    local made = 0
    local inst = pads[id]
    if not inst then
        inst = build(id)
        inst.root:Hide()
        return 1
    end
    local buttons, titles, hits = 0, 0, 0
    for _, sec in ipairs(plan.sections or {}) do
        buttons, titles = buttons + #sec.slots, titles + 1
        if sec.groupId and NS.Library.Group(sec.groupId) then hits = hits + 1 end
    end
    for _, want in ipairs({ { inst.buttons, buttons, newButton }, { inst.titles, titles, newTitle },
        { inst.titleHits, hits, newTitleHit } }) do
        local pool, need, make = want[1], want[2], want[3]
        while #pool.free + #pool.active < need and made < cap do
            local o = make(inst)
            o:Hide()
            if o.qcBand then o.qcBand:Hide() end
            pool.free[#pool.free + 1] = o
            made = made + 1
        end
    end
    return made
end

--- Take a pad off screen: its buttons disarmed and parked, its driver cleared. Out of combat only.
function Pad.Release(id)
    local inst = pads[id]
    if not inst or inCombat() then return false end
    if inst.dragHeld then
        -- A drag caught after lockdown began, whose queued stop a stand-down dropped.
        inst.dragHeld = nil
        inst.root:StopMovingOrSizing()
    end
    NS.Pool.ReleaseAll(inst.buttons, releaseButton)
    disarmFree(inst.buttons)
    NS.Glow.ReleaseFree(inst.buttons)
    NS.Pool.ReleaseAll(inst.titles, releaseTitle)
    NS.Pool.ReleaseAll(inst.titleHits, releaseTitleHit)
    inst.byCallout, inst.plan, inst.live, inst.mark = {}, nil, false, nil
    if inst.handle then inst.handle:Hide() end
    NS.SendEngine.ClearVisibility(inst.root)
    return true
end

function Pad.HideAll()
    for id in pairs(pads) do Pad.Release(id) end
end

--- Make the pads match a set of plans: release every pad no plan names, then apply each plan.
function Pad.Sync(plans)
    for id in pairs(pads) do
        if not plans[id] and Pad.Release(id) then traceShown(pads[id], "hidden: turned off or deleted") end
    end
    for id, plan in pairs(plans) do Pad.Apply(id, plan) end
end

-- ── insecure updates, allowed in combat ─────────────────────────────────────────────────────

function Pad.SetStale(id, on)
    local inst = pads[id]
    if inst then inst.header.qcStale:SetShown(on and true or false) end
end

function Pad.RefreshLocks(id, showLockdownChip)
    local inst = pads[id]
    if not inst then return end
    for _, btn in ipairs(inst.buttons.active) do R.RefreshLock(btn) end
    inst.header.qcLockdown:SetShown(showLockdownChip and true or false)
end

--- The drag strip: shown on a live pad while unlocked, and on a locked one while it draws a preview
--- or test mode, because the strip carries the PREVIEW / TEST MODE marker (canDrag still refuses a
--- locked drag; preview-mode *Where the strip sits*, a locked display's tagged handle, v2.129.0).
--- The strip is not protected. It spans the pad (bg buttons, 2026-10-20): the place spec
--- floors its width at the root's, which Apply sizes before it calls this, so a resize carries the
--- strip with it; a label longer than the pad still widens it, as the widget's floor allows. The strip
--- is a child of the root, so the root's scale is already in both widths. Placed here on every Apply,
--- which is the layout pass and, through Surfaces, a profile change.
function Pad.ApplyLock()
    local locked = isLocked()
    for _, inst in pairs(pads) do
        -- The header row's lock mark follows the lock: its art and what a click does (AF-HDR-QC).
        R.PaintLock(inst.header, locked)
        if inst.handle then
            if not inst.live or (locked and not inst.mark) then
                inst.handle:Hide()
            else
                inst.handle:Show()
                placeHandle(inst)
            end
        end
    end
end

--- A pad's resting alpha now: Master alpha times the pad's own fade (out of combat, or until the
--- mouse is over it). The fader's fade-in ends at it (build's NS.Fader spec).
function Pad.RestAlpha(id)
    local inst, pad = pads[id], profilePad(id)
    if not (inst and pad) then return 1 end
    return PL.Alpha(NS.Setting("alpha"), pad.look, NS.Restrictions.InCombat(), inst.hover > 0)
end

--- Paint a pad's resting alpha. While its fade-in runs the fader owns the alpha, and reads
--- Pad.RestAlpha at every step, so a hover or a combat edge then moves where the fade ends instead of
--- snapping it.
function Pad.ApplyAlpha(id)
    local inst, pad = pads[id], profilePad(id)
    if not (inst and pad) then return end
    if NS.FadeIsFading(inst.root) then return end
    inst.root:SetAlpha(Pad.RestAlpha(id))
end

function Pad.SetHover(id, on)
    local inst = pads[id]
    if not inst then return end
    inst.hover = math.max(0, inst.hover + (on and 1 or -1))
    Pad.ApplyAlpha(id)
end

--- "Why is this showing?" (spec §13.3) over the pad's header, unless behavior.whyTooltips is off.
--- Insecure: a tooltip, shown in combat too.
function Pad.ShowWhy(id, owner)
    if NS.Setting("behavior.whyTooltips") == false then return false end
    R.ShowLines(owner, L["Why is this showing?"], NS.Surfaces.WhyLines(id), true)   -- the header: chrome
    return true
end

-- ── tabs, collapse, position ────────────────────────────────────────────────────────────────

--- The mouse wheel over the header switches tabs; refused in combat with a one-line tooltip.
function Pad.Wheel(id, delta)
    local inst, pad = pads[id], profilePad(id)
    if not (inst and inst.plan and pad and pad.groupsAs == "tabs") then return false end
    if inCombat() then
        NS.Tip.ShowLines(inst.header, L["Tabs switch after combat."], nil, "chrome")   -- the header row is chrome: above it
        return false
    end
    local tabs = session("padTab")
    tabs[id] = PL.NextTab(tabs[id], #inst.plan.sections, delta)
    return Pad.Apply(id, inst.plan)
end

--- Whether this pad is folded to its header row: the `pad.collapsed` member row. `== true`, never
--- `~= false`: a pad stored before the row existed has no key, and reads expanded.
function Pad.IsCollapsed(id)
    local pad = profilePad(id)
    return pad ~= nil and pad.collapsed == true
end

--- Fold or expand a pad (its header's stock minimize mark, a left click on the header row): the
--- `pad.collapsed` row through the seam, whose onChange re-lays this pad (Pad.Refold). The buttons
--- are secure, so the protected root is refused in combat with one line and nothing is written.
function Pad.ToggleCollapsed(id)
    local inst = pads[id]
    if not (inst and inst.plan) then return false end
    if inCombat() then
        NS.Print(L["The pad can be minimized or expanded after combat."])
        NS.Debug(TAG, "%s fold refused: in combat", id)
        return false
    end
    local fold = not Pad.IsCollapsed(id)
    return NS.TimeOpen(fold and "Pad fold" or "Pad unfold", "transition", function()
        return (NS.SchemaRuntime.Set("pad.collapsed", fold, id)) == true
    end)
end

--- The `pad.collapsed` row's reaction: re-lay this pad alone from its last plan, held to the end of
--- combat when a `/qc set` lands in it (the root is protected). A pad not built yet takes the stored
--- state on its first Apply.
function Pad.Refold(id)
    if not (pads[id] and pads[id].plan) then return false end
    return NS.SendEngine.RunOrQueue("padFold:" .. tostring(id), function()
        local inst = pads[id]
        if inst and inst.plan then Pad.Apply(id, inst.plan) end
    end)
end

--- The pads' half of Master controls' Reset position (spec §10.4): every pad back to its default
--- anchor. `quiet`: Surfaces.ResetPositions prints one line for pads and dials together.
function Pad.ResetPositions(quiet)
    local p = NS.db and NS.db.profile
    if not p then return end
    for id in pairs(p.pads) do NS.Library.SetSurfacePoint("pad", id, nil) end
    NS.SendEngine.RunOrQueue("positions", function()
        for _, inst in pairs(pads) do
            applyPoint(inst)
            placeHandle(inst)
        end
    end)
    if not quiet then NS.Print(L["Pad positions reset."]) end
end

-- ── reads ───────────────────────────────────────────────────────────────────────────────────

function Pad.Instance(id)
    return pads[id]
end

function Pad.ButtonsFor(id, calloutId)
    local inst = pads[id]
    return inst and inst.byCallout[calloutId] or {}
end

function Pad.Ids()
    local out = {}
    for id in pairs(pads) do out[#out + 1] = id end
    table.sort(out)
    return out
end

-- ── the edge: send results ──────────────────────────────────────────────────────────────────

local function onSendResult(_, calloutId, surfaceId, what)
    local inst = pads[surfaceId]
    local list = inst and inst.byCallout[calloutId]
    if not list then return end
    for _, btn in ipairs(list) do
        R.Flash(btn, what)
        NS.Glow.Sent(btn)
    end
    local timers = session("padFlashTimers")
    local handle
    handle = NS.addon:ScheduleTimer(function()
        timers[handle] = nil
        for _, btn in ipairs(list) do R.Unflash(btn) end
    end, FLASH_SECONDS)
    timers[handle] = true
    if what == "sent" then NS.PlaySendSound() end
end

-- The combat edge while a pad is being dragged. The strip forgets the drag first, so its
-- OnDragStop does nothing; the stop and the save run now when lockdown has not begun yet (the
-- PLAYER_REGEN_DISABLED edge comes before it), else once combat ends. A profile switch meanwhile
-- keeps this entry: the root is still stopped, and the drop point is saved only into the profile
-- it was dragged in (another profile's pad goes to that profile's own point). A stand-down drops
-- the entry, and Release stops the root instead.
local function endDrags()
    local dragging = {}
    for _, inst in pairs(pads) do
        if inst.dragging then
            inst.dragging = nil
            inst.dragHeld = true
            if inst.handle then inst.handle.__dragging = nil end
            dragging[#dragging + 1] = inst
        end
    end
    if #dragging == 0 then return end
    local profile = NS.db and NS.db:GetCurrentProfile()
    NS.SendEngine.RunOrQueue("padDrag", function()
        for _, inst in ipairs(dragging) do
            if inst.dragHeld then
                inst.dragHeld = nil
                inst.root:StopMovingOrSizing()
                if NS.db and NS.db:GetCurrentProfile() == profile then savePoint(inst) else
                    applyPoint(inst)
                    placeHandle(inst)
                end
            end
        end
    end)
end

local function onRestrictionChanged()
    if NS.Restrictions.InCombat() then endDrags() end
end

local receiver
local function listen()
    receiver = receiver or NS.Bus:NewTarget()
    if receiver then
        receiver:RegisterMessage(NS.MSG.SEND_RESULT, onSendResult)
        receiver:RegisterMessage(NS.MSG.RESTRICTION_CHANGED, onRestrictionChanged)
    end
end
listen()

-- The insecure half of the stand-down; the secure half (hide, disarm) is Surfaces' Teardown.
NS.STAND_DOWN[#NS.STAND_DOWN + 1] = function()
    for handle in pairs(State.padFlashTimers or {}) do NS.addon:CancelTimer(handle) end
    if State.padCoolTimer then NS.addon:CancelTimer(State.padCoolTimer) end
    State.padFlashTimers, State.padCoolTimer = nil, nil
    for _, inst in pairs(pads) do inst.hover = 0 end
    if receiver and not NS.Bus.tracked then
        receiver:UnregisterMessage(NS.MSG.SEND_RESULT)
        receiver:UnregisterMessage(NS.MSG.RESTRICTION_CHANGED)
    end
end
-- A held drag whose stop the stand-down dropped (it drops the whole combat-end queue) and whose
-- teardown the stand-up then canceled inside the same combat would keep `dragHeld` for good, and
-- Apply would never re-anchor the pad again. The stand-up files the stop again: it runs now out of
-- combat, else at combat end, and the frame goes back to its saved point, because the player
-- disabled the addon mid-drag and the drop was never saved.
local function refileHeldDrags()
    local held = {}
    for _, inst in pairs(pads) do
        if inst.dragHeld then held[#held + 1] = inst end
    end
    if #held == 0 then return end
    NS.SendEngine.RunOrQueue("padDrag", function()
        for _, inst in ipairs(held) do
            if inst.dragHeld then
                inst.dragHeld = nil
                inst.root:StopMovingOrSizing()
                applyPoint(inst)
                placeHandle(inst)
            end
        end
    end)
end

NS.STAND_UP[#NS.STAND_UP + 1] = function()
    if not NS.Bus.tracked then listen() end
    refileHeldDrags()
end
