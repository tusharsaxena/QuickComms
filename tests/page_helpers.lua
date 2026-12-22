-- tests/page_helpers.lua — drives an editor page the way a player does, on a fresh environment.
--
-- Not a suite (tests/run.lua does not list it) and not part of the vendored kit; shaped after
-- AuraMaster's tests/page_helpers.lua. The kit's AceGUI fake records every widget it hands out
-- (`__created`) and exposes `__fire`, and the kit's panels expose `__fire` for the deferred OnShow
-- render, so a page can be drawn and clicked headlessly. `redraw` runs a page's whole render as a
-- tab click or a repaint does; `tab` is a tab click (the library sets `activeTab` and calls the
-- page's `rerender`).
return function(NS, m)
    local P = {}
    local ace = m.LibStub("AceGUI-3.0")
    local Settings = NS.addon.Settings
    local H = Settings.Helpers

    -- AceGUI's Keybinding widget shows the key it was given: the kit's fake records nothing for it,
    -- so a Keybinding made here gets SetKey/GetKey, recording the shown key as `shownKey`. Its
    -- MultiLineEditBox sizes itself by lines: one made here gets SetNumLines, recording `numLines`.
    if not ace.__qcKeyWrapped then
        ace.__qcKeyWrapped = true
        local create = ace.Create
        ace.Create = function(fake, wtype, ...)
            local w = create(fake, wtype, ...)
            if wtype == "Keybinding" and not w.SetKey then
                function w:SetKey(k) self.shownKey = k; return self end
                function w:GetKey() return self.shownKey end
            end
            if wtype == "MultiLineEditBox" and not w.SetNumLines then
                function w:SetNumLines(n) self.numLines = n; return self end
            end
            return w
        end
    end

    --- A key pressed in a Keybinding box, in the real widget's order: it shows the key first
    --- (SetKey), then fires OnKeyChanged.
    function P.pressKey(kb, k)
        kb:SetKey(k)
        return kb:__fire("OnKeyChanged", k)
    end

    local function since(mark)
        local out = {}
        for i = mark + 1, #ace.__created do
            local w = ace.__created[i]
            if not w.__released then out[#out + 1] = w end
        end
        return out
    end

    function P.ctx(pageKey) return H.__panelFor(pageKey) end

    -- THE LISTS IN ONE FRAME. Since QC-PL-3 (Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS)
    -- an editor page's long list draws a screen of rows and steps the rest (Editors.Fill). The cases
    -- written before it pin what a list draws, not when, so the helpers draw every row at once; a case
    -- that pins the stepping calls P.stepFill() (and tests/perf.lua measures the stepped first screen).
    -- A pooled list reads FILL_FIRST once, when it is made (FU-QC-LISTS), so P.stepFill() comes first.
    local Ed = Settings.Editors
    local stepFirst = Ed and Ed.FILL_FIRST
    if Ed then Ed.FILL_FIRST = math.huge end
    function P.stepFill() if Ed then Ed.FILL_FIRST = stepFirst end end

    --- Show a page by its sidebar title, as the client does when the player opens it: the panel is
    --- shown (so the library's refreshes run in place rather than only marking the page owed) and its
    --- OnShow fires. Answers the widgets the render drew.
    function P.show(title)
        local mark = #ace.__created
        local panel = m.__subcategories[title]
        panel:Show()
        panel:__fire("OnShow")
        return since(mark)
    end

    --- Run a page's whole render now; answers the widgets it drew.
    function P.redraw(pageKey)
        local mark = #ace.__created
        Settings.Editors.redraw[pageKey](P.ctx(pageKey))
        return since(mark)
    end

    --- A tab click: the active tab moves and the page's rerender draws it.
    function P.tab(pageKey, key)
        P.ctx(pageKey).activeTab = key
        return P.redraw(pageKey)
    end

    --- The widgets `fn` creates while it runs.
    function P.during(fn)
        local mark = #ace.__created
        fn()
        return since(mark)
    end

    --- Run the deferred repaint (Editors.RequestRefresh) and every other queued timer.
    function P.flush() m.__fireTimers() end

    function P.find(widgets, wtype, label)
        for _, w in ipairs(widgets) do
            if (wtype == nil or w.type == wtype) and (w.labelText == label or w.text == label) then return w end
        end
        return nil
    end

    function P.all(widgets, wtype, label)
        local out = {}
        for _, w in ipairs(widgets) do
            if w.type == wtype and (label == nil or w.labelText == label or w.text == label) then out[#out + 1] = w end
        end
        return out
    end

    --- A reorder row's glyph button: the `n`th (default 1) Icon Ed.ReorderRows tagged `kind`
    --- ("edit" or "remove"), in draw order, so one per row.
    function P.glyph(widgets, kind, n)
        local seen = 0
        for _, w in ipairs(widgets) do
            if w.type == "Icon" and w.userdata and w.userdata.qcGlyph == kind then
                seen = seen + 1
                if seen == (n or 1) then return w end
            end
        end
        return nil
    end

    --- The icon chooser row's parts, found by its Choose icon… button: { row, preview, choose, clear,
    --- swatch }, the widgets in the row's draw order (the clear right after Choose icon…), or nil.
    function P.chooser(widgets)
        local choose
        for _, w in ipairs(widgets) do
            if w.type == "Button" and w.text == "Choose icon…" then choose = w end
        end
        if not choose then return nil end
        for _, g in ipairs(widgets) do
            for i, c in ipairs(g.children or {}) do
                if c == choose then
                    local out = { row = g, choose = choose, clear = g.children[i + 1] }
                    for _, k in ipairs(g.children) do
                        if k.type == "Icon" and not out.preview then out.preview = k end
                        if k.type == "ColorPicker" then out.swatch = k end
                    end
                    return out
                end
            end
        end
        return nil
    end

    --- What GameTooltip shows after `widget`'s OnEnter, its lines joined by newlines.
    function P.tipOf(widget)
        widget:__fire("OnEnter")
        local said = {}
        for _, line in ipairs(m.GameTooltip.__lines or {}) do said[#said + 1] = line[1] end
        return table.concat(said, "\n")
    end

    --- A drawer's header button (LibKa0s O.Drawer) by its label, or nil: the button the library
    --- hangs on the header SimpleGroup's frame, which records its dress (`__ka0sDrawer*`) and takes
    --- the click (`:__fire("OnClick")`).
    function P.drawer(widgets, label)
        for _, w in ipairs(widgets) do
            local head = w.type == "SimpleGroup" and w.frame and w.frame.__ka0sDrawerHead
            if head and not w.__released and head.__ka0sDrawerLabel == label then return head end
        end
        return nil
    end

    --- Every drawer header's label, in draw order.
    function P.drawers(widgets)
        local out = {}
        for _, w in ipairs(widgets) do
            local head = w.type == "SimpleGroup" and w.frame and w.frame.__ka0sDrawerHead
            if head and not w.__released then out[#out + 1] = head.__ka0sDrawerLabel end
        end
        return out
    end

    --- The texts of the Label and InteractiveLabel widgets, in draw order.
    function P.texts(widgets)
        local out = {}
        for _, w in ipairs(widgets) do
            if (w.type == "Label" or w.type == "InteractiveLabel") and w.text then out[#out + 1] = w.text end
        end
        return out
    end

    function P.hasText(widgets, needle)
        for _, t in ipairs(P.texts(widgets)) do
            if t:find(needle, 1, true) then return true end
        end
        return false
    end

    -- The live AceGUI widget of `wtype` whose frame the library's chrome ledger lists.
    local function inBand(ctx, wtype)
        local band = {}
        for _, f in ipairs(ctx and ctx.__chromeKids or {}) do band[f] = true end
        for i = #ace.__created, 1, -1 do
            local w = ace.__created[i]
            if w.type == wtype and w.frame and band[w.frame] and not w.__released then return w end
        end
        return nil
    end

    --- The page banner's picker (O.PageBanner's Dropdown) and its create action (its Button); on a
    --- page that draws its band through O.PageHeader (the Groups page), the ones it keeps on
    --- `ctx.qcBand`.
    function P.banner(ctx)
        local band = ctx and ctx.qcBand
        if band and band.picker and not band.picker.__released then return band.picker end
        return inBand(ctx, "Dropdown")
    end
    function P.bannerAction(ctx)
        local band = ctx and ctx.qcBand
        if band and band.action and not band.action.__released then return band.action end
        return inBand(ctx, "Button")
    end

    --- Accept the last popup shown, as the player's Yes does.
    function P.accept()
        local shown = m.popupsShown[#m.popupsShown]
        m.StaticPopupDialogs[shown[1]].OnAccept(nil, shown[4])
    end

    --- Record every list an editor page draws from here on, latest last: one view per
    --- Editors.ReorderRows call (a pooled reorder list) and per Editors.TableRows call (a boxed table).
    --- A list's view: `rows`, the rows its build has drawn (live while the list is this call's; what it
    --- had drawn when its body gave it back, after); `specs[i]`, the drag spec of row i
    --- (Editors.RowSpec); `opts.onMove`, the host's move; `rl`, the list. A table's view: `table = true`
    --- and `rows`, its boxed rows.
    function P.reorderSpy()
        local views = {}
        local rows, tables = Ed.ReorderRows, Ed.TableRows
        Ed.ReorderRows = function(ctx, pageKey, entries, onMove)
            local rl = rows(ctx, pageKey, entries, onMove)
            if not rl then return rl end
            if not rl.__spyRelease then
                local release = rl.Release
                rl.__spyGen, rl.__spyFrozen = 0, {}
                rl.__spyRelease = true
                rl.Release = function(self, ...)
                    self.__spyFrozen[self.__spyGen] = self:Stats().laid
                    self.__spyGen = self.__spyGen + 1
                    return release(self, ...)
                end
            end
            local gen, list = rl.__spyGen, rl.qcEntries
            local view = { rl = rl, opts = { onMove = onMove } }
            view.specs = setmetatable({}, { __index = function(_, i)
                local e = list and list[i]
                return e and Ed.RowSpec(e, onMove ~= nil) or nil
            end })
            views[#views + 1] = setmetatable(view, { __index = function(_, k)
                if k ~= "rows" then return nil end
                if rl.__spyGen ~= gen then return rl.__spyFrozen[gen] end
                return rl:Stats().laid
            end })
            return rl
        end
        Ed.TableRows = function(...)
            local record = tables(...)
            if record then
                views[#views + 1] = setmetatable({ table = true }, { __index = function(_, k)
                    if k == "rows" then return record.boxes end
                end })
            end
            return record
        end
        return views
    end

    return P
end
