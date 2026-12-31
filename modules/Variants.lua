local _, NS = ...
-- modules/Variants.lua — a callout's wordings (QC-1, QuickComms#1; owner ruling 2026-12-13): a
-- callout may hold several texts, and each send picks one at random, so a callout pressed after every
-- key ("Thanks all, gg!") does not read like a bot.
--
-- THE DATA: `callout.variants`, an optional list of strings beside `text`. `text` is wording 1 and
-- each variant is a further wording, so a callout with no variants is exactly what it was (no
-- migration), and everything that reads `text` alone still reads a wording that sends. Only a
-- callout with a Line (Bake.HasLine) has wordings: Channel None keeps no text and no variants.
--
-- THE PICK: uniformly at random over the wordings, never the last pick again when there are two or
-- more (V.Pick). The pick is made at bake time (Surfaces.Slot), because the secure path's macro is
-- baked before the press. A slot with two or more wordings carries `rebake`, so SendEngine's
-- PreClick hook re-picks and re-arms that one button before each press out of combat; in combat the
-- button keeps the wording armed at the pull (SendEngine.RefreshRebakes) until lockdown ends
-- (docs/known-limitations.md).
--
-- THE EDITOR: one multi-line box, one wording per line (settings/CalloutPopup.lua): V.Join fills it
-- and V.Split reads it back. Each wording is held to the Line's 255-byte limit on its own.
--
-- THE PREVIEW (TS-3, 2026-12-14 test/sim re-look): a previewed button sends nothing, so each of its
-- clicks echoes a fresh pick (V.PreviewChoose) from a memory of its own, `previewLast`: previewing
-- never changes which wording the next live press avoids.
--
-- Pure apart from `last` and `previewLast`, the session's last live and previewed pick per callout id.

NS.Variants = NS.Variants or {}
local V = NS.Variants

--- The most wordings one callout holds, its text included.
V.MAX = 10

-- The last pick per callout id, this session (never saved); a preview's own beside it (TS-3).
local last = {}
local previewLast = {}

local function isLine(s) return type(s) == "string" and s:find("[^%s%c]") ~= nil end

--- Whether `v` is a callout's variants field as stored: nil, or a plain list of at most MAX - 1
--- strings, each with something in it and at most Bake.MAX_BYTES bytes as typed (the bake's own
--- measure, with the channel and tokens, is the popup's check).
--- @return boolean ok, string|nil reason ("badVariants")
function V.Valid(v)
    if v == nil then return true end
    if type(v) ~= "table" then return false, "badVariants" end
    local n = 0
    for _ in pairs(v) do n = n + 1 end
    if n ~= #v or n > V.MAX - 1 then return false, "badVariants" end
    for _, s in ipairs(v) do
        if not isLine(s) or #s > NS.Bake.MAX_BYTES then return false, "badVariants" end
    end
    return true
end

--- A stored copy of variants `v`: nil for none (an empty list included).
function V.Copy(v)
    if type(v) ~= "table" or v[1] == nil then return nil end
    local out = {}
    for i, s in ipairs(v) do out[i] = s end
    return out
end

--- Every wording of callout `c`, in order: its text, then each variant. None for a callout with no
--- Line.
--- @return string[]
function V.List(c)
    if type(c) ~= "table" or not NS.Bake.HasLine(c) then return {} end
    local out = { c.text }
    if type(c.variants) == "table" then
        for _, s in ipairs(c.variants) do
            if isLine(s) then out[#out + 1] = s end
        end
    end
    return out
end

-- How many wordings callout `c` has (#V.List(c)), without building the list: Surfaces.Slot asks for
-- every slot at every rebuild, and nearly every callout has one wording (padRebuild12, tests/perf.lua).
local function count(c)
    if type(c) ~= "table" or not NS.Bake.HasLine(c) then return 0 end
    local n = 1
    if type(c.variants) == "table" then
        for _, s in ipairs(c.variants) do
            if isLine(s) then n = n + 1 end
        end
    end
    return n
end

--- Whether any wording of callout `c` passes `fn` (Tokens.UsesCoordinates, say). In V.List's order,
--- and builds no list.
function V.Any(c, fn)
    if count(c) == 0 then return false end
    if fn(c.text) then return true end
    if type(c.variants) == "table" then
        for _, s in ipairs(c.variants) do
            if isLine(s) and fn(s) then return true end
        end
    end
    return false
end

--- A pick in 1..n, uniform, and never `prev` when n is two or more (the other n - 1 stay uniform).
--- @param rand function|nil math.random's shape (a test passes its own)
--- @return number
function V.Pick(n, prev, rand)
    rand = rand or math.random
    if n < 2 then return 1 end
    if type(prev) ~= "number" or prev < 1 or prev > n then return rand(n) end
    local i = rand(n - 1)
    if i >= prev then i = i + 1 end
    return i
end

--- A copy of callout `c` with `text` as its text and no variants: what a bake reads.
function V.With(c, text)
    local out = {}
    for k, v in pairs(c) do out[k] = v end
    out.text, out.variants = text, nil
    return out
end

--- Callout `id`'s wording for one bake: `c` itself when it has fewer than two wordings, else a copy
--- holding a fresh pick (never the last one made for `id`), remembered under `id`.
--- @return table callout to bake, number|nil pick, number wordings
function V.Choose(id, c)
    local n = count(c)
    if n < 2 then return c, nil, n end
    local list = V.List(c)
    local i = V.Pick(#list, id ~= nil and last[id] or nil)
    if id ~= nil then last[id] = i end
    return V.With(c, list[i]), i, #list
end

--- Callout `id`'s wording for one previewed click (TS-3): as V.Choose, but remembered apart from the
--- live picks. `from` (optional) is the pick the preview's plan baked, avoided by its first click.
--- @return table callout to echo, number|nil pick
function V.PreviewChoose(id, c, from)
    local list = V.List(c)
    if #list < 2 then return c, nil end
    local prev = id ~= nil and previewLast[id] or from
    local i = V.Pick(#list, prev)
    if id ~= nil then previewLast[id] = i end
    return V.With(c, list[i]), i
end

--- The editor's box text for fields `c`: the text, then each variant, one per line.
function V.Join(c)
    local out = { type(c) == "table" and type(c.text) == "string" and c.text or "" }
    if type(c) == "table" and type(c.variants) == "table" then
        for _, s in ipairs(c.variants) do out[#out + 1] = s end
    end
    return table.concat(out, "\n")
end

--- The box's text back as fields: the first line with something in it is the text, every further
--- one a variant (nil when there is none), and blank lines are dropped. Text with no line break is
--- the text as typed.
--- @return string text, string[]|nil variants
function V.Split(s)
    s = type(s) == "string" and s or ""
    if not s:find("\n", 1, true) then return s, nil end
    local lines = {}
    for line in (s .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("\r", "")
        if isLine(line) then lines[#lines + 1] = line end
    end
    local text = table.remove(lines, 1) or ""
    return text, lines[1] and lines or nil
end

--- Write user callout `id`'s variants (nil or an empty list for none) and announce it. Checked as
--- stored (V.Valid).
--- @return boolean ok, string|nil reason ("noCallout" | "badVariants")
function V.Set(id, list)
    local c = NS.db and NS.db.profile.callouts[id]
    if type(c) ~= "table" then return false, "noCallout" end
    local ok, why = V.Valid(list)
    if not ok then return false, why end
    c.variants = V.Copy(list)
    NS.Debug("Library", "wrote %s more wording(s) of %s", c.variants and #c.variants or 0, id)
    NS.Library.Touch("callout", id, "variants")
    return true
end

--- The session's last live pick for callout `id` (1-based), or nil: what its next live pick avoids.
function V.LastPick(id)
    return last[id]
end

--- Forget the last picks (a test's fresh start).
function V.Reset()
    last, previewLast = {}, {}
end
