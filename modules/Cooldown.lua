local _, NS = ...
-- modules/Cooldown.lua — the callout cooldown (QC-3, QuickComms#3; owner ruling 2026-12-13): after a
-- callout is sent, the same callout cannot be sent again for N seconds, and every button and wedge
-- that holds it shows a radial sweep, as an action button does.
--
-- THE DATA: a profile-wide default, `behavior.calloutCooldown` (0, off, by default), and an optional
-- per-callout override, `callout.cooldown` (absent or false: the profile's default; 0: none, even when
-- the default is on; 1 to CD.MAX: that many seconds). CD.For reads the effective value; Surfaces.Slot
-- bakes it into the slot, and Pad's arm carries it in the press meta, so a change rebuilds the pads
-- (the profile row's onChange, and LIBRARY_CHANGED for the callout's own field).
--
-- THE KEY is the callout id: the same callout on a pad and on a dial shares one cooldown. A fixed
-- lockout, no burst allowance (the issue's 3-per-6-s pattern is not built; see the item's decision).
--
-- THE ENFORCEMENT has two halves, kept in step by one rule (CD.Remaining over the same stamp):
--   - The secure half, CD.SNIPPET: a pre-snippet modules/SendEngine.lua wraps around every send
--     button's click (one shared SecureHandler header). It reads the button's `qc-cd` (seconds) and
--     `qc-cdkey` (the callout id), written out of combat by SendEngine.Arm, and returns false, so the
--     macro does not run, while the callout is cooling down. It stamps the press only on the edge the
--     button acts on (`qc-cddown`). It keeps time with the restricted environment's GetTime; a client
--     whose restricted environment has none lets every click through, and SendEngine's probe
--     (SE.SecureClock) tells the insecure half so.
--   - The insecure half: SendEngine's PreClick hook blocks a cooling press out of combat on every
--     client (it clears the button's type for that one click, PostClick puts it back), and its click
--     hook skips a cooling press (no echo, no guard stamp, no flash). In combat on a client with no
--     restricted clock the macro runs anyway: the press counts as a send and restarts the sweep (the
--     advisory sweep, docs/known-limitations.md).
--
-- THE SWEEP: one plain Cooldown frame (CooldownFrameTemplate) per send button, made out of combat when
-- the button is armed with a cooldown, never protected, so SetCooldown is safe in combat. On a pad
-- button it covers the button; on a dial wedge (btn.qcRoundSweep, the wedge's size) it is round, on
-- the dial's own disc texture, centered on the wedge. It draws only; it takes no mouse.
--
-- THE PREVIEW SWEEP (TS-2, 2026-12-14 test/sim re-look): a previewed button or a test placeholder is
-- disarmed, so it has no cooldown of its own; its click (SendEngine's echo branch) plays the sweep it
-- would show live, from State.previewCooldowns, a session-only table kept apart from the live stamps:
-- no secure attribute is written, the snippet never sees it, and a live press is never held by it.
-- Preview.lua clears it at every start and end of test mode and the previews, and at the stand-down.

NS.Cooldown = NS.Cooldown or {}
local CD = NS.Cooldown
local State = NS.State

--- The longest cooldown, in seconds.
CD.MAX = 60

-- The restricted pre-snippet (see THE ENFORCEMENT). `QC_SENT` is the header environment's own table,
-- callout id -> the time of its last send; the header's globals persist from one snippet to the next.
CD.SNIPPET = [[
local cd = self:GetAttribute("qc-cd")
if type(cd) ~= "number" or cd <= 0 or not GetTime then return end
local key = self:GetAttribute("qc-cdkey")
if not key then return end
local now = GetTime()
QC_SENT = QC_SENT or newtable()
local last = QC_SENT[key]
if last and now - last < cd then return false end
if (down and true or false) == (self:GetAttribute("qc-cddown") and true or false) then QC_SENT[key] = now end
]]

--- Whether `v` is a callout's cooldown field as stored: nil or false (the profile's default), or a
--- whole number of seconds from 0 (none) to CD.MAX.
--- @return boolean
function CD.Valid(v)
    if v == nil or v == false then return true end
    return type(v) == "number" and v >= 0 and v <= CD.MAX and v == math.floor(v)
end

--- The cooldown that applies to callout `c`, in seconds (0 for none): its own, else the profile's.
--- @return number
function CD.For(c)
    local own = type(c) == "table" and c.cooldown
    if type(own) == "number" then return math.max(0, own) end
    local default = tonumber(NS.Setting and NS.Setting("behavior.calloutCooldown")) or 0
    return math.max(0, default)
end

local function stamps()
    State.calloutCooldowns = State.calloutCooldowns or {}
    return State.calloutCooldowns
end

--- The seconds left on callout `key`'s cooldown at `now` (0 when it is not cooling down), and the
--- running cooldown's start and duration. `seconds` (optional) is the length that applies now, as
--- the button's qc-cd holds it: the restricted snippet measures the last send against that, not
--- against the length stamped at the send, so a length changed mid-sweep reads the same on both
--- halves (QC-REV).
--- @return number left, number|nil start, number|nil duration
function CD.Remaining(key, now, seconds)
    local s = State.calloutCooldowns and State.calloutCooldowns[key]
    if not s then return 0 end
    local duration = type(seconds) == "number" and seconds > 0 and seconds or s.duration
    local left = s.start + duration - now
    if left <= 0 then return 0 end
    return left, s.start, duration
end

--- Record a send of callout `key` at `now`, cooling down for `seconds`. Answers whether it stamped.
--- @return boolean
function CD.Stamp(key, now, seconds)
    if key == nil or type(seconds) ~= "number" or seconds <= 0 then return false end
    stamps()[key] = { start = now, duration = seconds }
    return true
end

-- ── the sweep ───────────────────────────────────────────────────────────────────────────────

local function newSweep(btn)
    local ok, s = pcall(CreateFrame, "Cooldown", nil, btn, "CooldownFrameTemplate")
    if not ok or not s then return nil end
    if btn.qcRoundSweep then
        s:SetSize(btn.qcRoundSweep, btn.qcRoundSweep)
        s:SetPoint("CENTER", btn, "CENTER", 0, 0)
        if s.SetSwipeTexture and NS.DialSlices then s:SetSwipeTexture(NS.DialSlices.DISC) end
        if s.SetUseCircularEdge then s:SetUseCircularEdge(true) end
    else
        s:SetAllPoints(btn)
    end
    if s.SetDrawEdge then s:SetDrawEdge(false) end
    s:EnableMouse(false)
    s.qcSweep = true
    return s
end

-- Show the running cooldown of `key` on `btn`'s sweep, or clear it: its length the button's own
-- (meta.cooldown, the one its qc-cd holds).
local function paint(btn, key, now)
    local s = btn.qcSweep
    if not s then return end
    local left, start, duration = CD.Remaining(key, now, btn.qcMeta and tonumber(btn.qcMeta.cooldown))
    if left > 0 then
        s:SetCooldown(start, duration)
        s:Show()
    else
        if s.Clear then s:Clear() end
        s:Hide()
    end
end

--- A button armed with `meta` (SendEngine.Arm, out of combat): its sweep made when its callout has a
--- cooldown, and set to what is left of it (a rebuild or a pooled button keeps the sweep running).
function CD.Attach(btn, meta)
    local seconds = meta and tonumber(meta.cooldown) or 0
    if seconds > 0 and not btn.qcSweep then btn.qcSweep = newSweep(btn) end
    if seconds <= 0 then return CD.Detach(btn) end
    paint(btn, meta.calloutId, GetTime())
end

--- A disarmed button: its sweep cleared.
function CD.Detach(btn)
    local s = btn.qcSweep
    if not s then return end
    if s.Clear then s:Clear() end
    s:Hide()
end

-- ── the preview sweep (TS-2) ────────────────────────────────────────────────────────────────

--- The seconds left on callout (or placeholder) `key`'s preview cooldown at `now` (0 when none), and
--- its start and duration.
--- @return number left, number|nil start, number|nil duration
function CD.PreviewRemaining(key, now)
    local s = State.previewCooldowns and State.previewCooldowns[key]
    if not s then return 0 end
    local left = s.start + s.duration - now
    if left <= 0 then return 0 end
    return left, s.start, s.duration
end

-- Show `key`'s running preview cooldown on `btn`, making its sweep out of combat when it has none
-- (a disarmed button is never given one at its arm). Answers whether it painted.
local function paintPreview(btn, key, now)
    local left, start, duration = CD.PreviewRemaining(key, now)
    if left <= 0 then return false end
    if not btn.qcSweep and not (InCombatLockdown and InCombatLockdown()) then btn.qcSweep = newSweep(btn) end
    local s = btn.qcSweep
    if not s then return false end
    s:SetCooldown(start, duration)
    s:Show()
    return true
end

--- A previewed click of `key` at `now`: stamp its preview cooldown for `seconds` and sweep every
--- previewed button that holds it (`buttons`, SendEngine.PreviewButtons). Nothing for 0 seconds.
--- @return number painted
function CD.PreviewStarted(key, now, seconds, buttons)
    if key == nil or type(seconds) ~= "number" or seconds <= 0 then return 0 end
    State.previewCooldowns = State.previewCooldowns or {}
    State.previewCooldowns[key] = { start = now, duration = seconds }
    local n = 0
    for _, b in ipairs(buttons or {}) do
        if b.qcMeta and b.qcMeta.calloutId == key and paintPreview(b, key, now) then n = n + 1 end
    end
    return n
end

--- A button disarmed with `meta` (a rebuild while a preview runs): its preview sweep, when one runs.
function CD.AttachPreview(btn, meta)
    if not (meta and meta.previewCooldown and meta.calloutId) then return false end
    return paintPreview(btn, meta.calloutId, GetTime())
end

--- Forget every preview cooldown (a start or an end of test mode or a preview, the stand-down). The
--- buttons' sweeps go with the rebuild that follows (Attach and Detach).
function CD.ClearPreview()
    State.previewCooldowns = nil
end

--- Callout `key` was sent at `now`: every armed button that holds it (pads and dials alike) shows the
--- sweep. `buttons` is SendEngine's armed list.
--- @return number painted
function CD.Started(key, now, buttons)
    local n = 0
    for _, b in ipairs(buttons or {}) do
        if b.qcMeta and b.qcMeta.calloutId == key and b.qcSweep then
            paint(b, key, now)
            n = n + 1
        end
    end
    return n
end
