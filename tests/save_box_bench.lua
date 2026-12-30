-- tests/save_box_bench.lua — AceGUI EditBoxes that behave as the client's do, for the save box cases
-- (tests/test_save_boxes.lua). Not a suite, and not part of the vendored kit; shaped after
-- PanelMaster's tests/save_box_bench.lua. The kit's fake has no real edit frame, so on it a text row
-- and O.SaveBox fall back to a plain box with no state.
--
--   local B = dofile("tests/save_box_bench.lua")(m)   -- every EditBox made in `m` from here on behaves
--   B.type(widget, "text")      -- the player clicks into the box and types
--   B.press(widget, "Enter")    -- or "Escape"
--   B.click(widget)             -- the Save button inside the box
--   B.leave(widget)             -- the keys go elsewhere
--   B.wait()                    -- the two green seconds pass
--   B.edge(widget), B.word(widget)   -- is the state edge drawn; the button's word
--
-- Modeled, because the save box leans on it: SetText fires OnTextChanged, HookScript chains, focus
-- moves only on a change, hooksecurefunc runs its hook, and a container releases its children. `m` is
-- one case's own environment (tests/run.lua's factories), so nothing is put back.

local GREEN = 2   -- the just-saved seconds: the timers B.wait fires

return function(m)
    local B, queue = {}, {}

    local function fire(eb, name, ...)
        local script = eb.__sb.scripts[name]
        if script then script(eb, ...) end
    end

    local function editFrame()
        local eb = m.CreateFrame("EditBox")
        local sb = { scripts = {}, text = "", focus = false }
        eb.__sb = sb
        eb.__qcOurs = true   -- tests/wow_mock.lua records the regions of a frame marked so: the button's word
        rawset(eb, "SetScript", function(_, name, fn) sb.scripts[name] = fn end)
        rawset(eb, "GetScript", function(_, name) return sb.scripts[name] end)
        rawset(eb, "HookScript", function(_, name, fn)
            local had = sb.scripts[name]
            sb.scripts[name] = function(...)
                if had then had(...) end
                return fn(...)
            end
        end)
        rawset(eb, "SetText", function(self, text)
            sb.text = tostring(text)
            fire(self, "OnTextChanged", false)
        end)
        rawset(eb, "GetText", function() return sb.text end)
        rawset(eb, "SetTextInsets", function(_, ...) sb.insets = { ... } end)
        rawset(eb, "HasFocus", function() return sb.focus end)
        rawset(eb, "SetFocus", function(self)
            if sb.focus then return end
            sb.focus = true
            fire(self, "OnEditFocusGained")
        end)
        rawset(eb, "ClearFocus", function(self)
            if not sb.focus then return end
            sb.focus = false
            fire(self, "OnEditFocusLost")
        end)
        return eb
    end

    -- AceGUIWidget-EditBox.lua's own methods and scripts, the ones the save box meets.
    local function editBox(w)
        local eb, base = editFrame(), w.SetDisabled
        w.editbox = eb
        w.SetText = function(_, text) eb:SetText(text or "") end
        w.GetText = function() return eb:GetText() end
        w.SetFocus = function() eb:SetFocus() end
        w.ClearFocus = function() eb:ClearFocus() end
        w.DisableButton = function(self, off) self.disablebutton = off end
        w.SetDisabled = function(self, off)
            if base then base(self, off) end
            self.disabled = off
            if off then eb:ClearFocus() end
        end
        eb:SetScript("OnEnterPressed", function() w:__fire("OnEnterPressed", eb:GetText()) end)
        eb:SetScript("OnEscapePressed", function() eb:ClearFocus() end)
    end

    local gui = m.LibStub("AceGUI-3.0", true)
    local create, hook, after = gui.Create, m.hooksecurefunc, m.C_Timer and m.C_Timer.After
    gui.Create = function(self, wtype, ...)
        local w = create(self, wtype, ...)
        if wtype == "EditBox" then editBox(w) end
        w.ReleaseChildren = function(group)
            local kids = group.children or {}
            group.children = {}
            for _, kid in ipairs(kids) do gui:Release(kid) end
            return group
        end
        return w
    end
    m.hooksecurefunc = function(target, name, fn)
        if type(target) ~= "table" then return hook(target, name, fn) end
        local had = target[name]
        target[name] = function(...)
            local a, b, c = had(...)
            fn(...)
            return a, b, c
        end
    end
    m.C_Timer = setmetatable({ After = function(delay, fn)
        if delay == GREEN then
            queue[#queue + 1] = fn
        elseif after then
            return after(delay, fn)
        end
    end }, { __index = m.C_Timer })

    function B.type(w, text)
        w.editbox:SetFocus()
        w.editbox.__sb.text = text
        fire(w.editbox, "OnTextChanged", true)
    end
    function B.press(w, key) fire(w.editbox, "On" .. key .. "Pressed") end
    function B.leave(w) w.editbox:ClearFocus() end
    function B.wait()
        local due = queue
        queue = {}
        for _, fn in ipairs(due) do fn() end
    end

    local function face(w) return rawget(w.editbox, "__lkSaveBox").face end
    function B.click(w)
        local b = face(w).save
        b:GetScript("OnClick")(b)
    end
    function B.edge(w) return face(w).edge:IsShown() end
    function B.word(w) return face(w).label:GetText() end

    return B
end
