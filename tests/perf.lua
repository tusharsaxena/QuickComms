#!/usr/bin/env lua
-- tests/perf.lua — the offline performance scenarios (performance-§9).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- OUTSIDE THE GREEN GATE: `lua tests/run.lua` never runs it, and no commit depends on it. It asserts
-- only deterministic quantities, bytes allocated per iteration and bracket notes, each measured loop
-- isolated by a full collect on either side with the collector stopped inside it. Timings are
-- printed for orientation only: compare scenarios within a run, never across runs or machines.
-- The frame-budget section at the bottom (performance-§13) is the one exception: through the kit's
-- tests/_kit/perf_budget.lua it also holds the largest iteration's wall clock to the owner's
-- budgets times the kit's machine factor (KA0S_PERF_FACTOR widens it on a slow machine).
--
-- THE SCENARIOS (spec §16, performance-§9):
--   bracketCaptureOff     the bracket shape itself, around no work, capture off: notes and allocates
--                         nothing.
--   dialPointerCaptureOff the hottest bracketed path, the open dial's pointer OnUpdate (dialRender,
--   dialPointerNoHarness  every frame while a dial is open), with capture off, and again on an
--                         instance loaded WITHOUT the LibKa0s-Perf files (core/PerfSetup.lua's
--                         stub): the zero-overhead pin is that capture off allocates no more than no
--                         instrumentation at all.
--   padRebuild12          one 12-button pad rebuilt from its plan, capture on: bakeSurface,
--                         resolverResolve and padLayout, three notes.
--   dialOpenClose         dial d2 pinned to two six-callout groups, so it opens onto a ring of
--                         groups; opened, one pointer frame drawn, closed: one note.
--   dialOpenCloseRing     the same with d2 pinned to one twelve-callout group, so it opens straight
--                         onto a callout ring: one note. Both shapes are pinned by hand, because the
--                         default dial's shape is the client's seed data (Retail opens onto groups,
--                         WoW Forever onto callouts), and the suite runs under both kit profiles.
--   situationRefresh      one situation read whose signature did not move: one note.
--
-- CEILINGS (measured 2026-10-13, Lua 5.1.5, against the headless mock, whose catch-all methods
-- allocate a closure per call, so the figures are the mock's as much as the addon's; compare them
-- run to run, never with the client). The two captureOff scenarios and bracketCaptureOff are pinned
-- by rule, not by figure; the rest sit at the measured figure rounded up to the next KiB. Raise a
-- ceiling only by re-measuring and saying why; a rise is the finding.
--
-- Raised 2026-10-14: padRebuild12 68960.4 -> 69960.4 bytes/iter (69632 -> 70656) at e0bb552, where the
-- button and title rows started growing with the Look's font size (the final review's fix): the
-- geometry now reads the size per rebuild. Re-measured; the cost is that fix's, by design.
--
-- Re-measured 2026-10-25 (review F-001, run item RA-01), no ceiling moved: padRebuild12 had risen to
-- 87026.8 (the shipped Gloss fade shine repainted on every button at every rebuild) and dialOpenClose
-- to 2317.1 (the dial polish's per-frame tracking re-placing the slice highlight on every light, plus
-- the wedge tooltip it now shows). Both repaints are guarded now: 66290.8 and 1997.1.
--
-- Re-measured 2026-10-31 (findings remediation, FX-QC-PERF), no ceiling moved: padRebuild12 had crept to
-- 66539.8, under its ceiling, as the skinning runs added tokens to a skin built at every rebuild
-- (5df98bd the window's win.inner, +128 B; the LibKa0s v1.81.0 re-vendor, +176 B). The pad's root now
-- keeps its look while the look's signature holds, as the header and buttons do: 65516.8.
--
-- Raised 2026-11-01: dialOpenClose 2048 -> 46080 bytes/iter at the open and close animations (#13),
-- measured 45077.2 before the full skin's flip and 43109.2 after it. Each open and close now captures
-- the ring onto the ghost (modules/Anim_Ghost.lua): twice per iteration, a table per frame walked and
-- a pooled region's calls, most of it the mock's closure per catch-all call. The scenario was 1997.1
-- with no ghost, so the rest is the capture's, by design, and only while a surface opens or closes.
--
-- Raised 2026-11-01: dialOpenClose 46080 -> 53248 bytes/iter when the shipped defaults became the two
-- spirals (#13, the owner's ruling), measured 50502.3 against 42437.6 with the same tree on Fade. A
-- turning place re-anchors each copy, and the mock's SetPoint and ClearAllPoints each make a table the
-- client does not. modules/Anim_Pose.lua and the tracks' buffers still make none per tick.
--
-- Raised 2026-11-11: padRebuild12 70656 -> 87040 bytes/iter at the combined actions (#16-#18, review
-- F-001). Bisected over the branch: 68145.5 at 45c3b01, 92349.6 at 737931b (CA-M1-8), where each slot
-- began to bake through B.BakeActions and carry its per-action lists (actions, skipped, chatTypes,
-- locks), and the press meta with them. The cuts that change nothing (the Line's entry is B.Bake's own
-- info, B.HasLine cleans no string, one baked action makes no join table, S.SlotLockdown makes no empty
-- table) took it to 86205.6. The rest is the per-action design (spec §3), one set of lists per slot.
--
-- Re-pinned 2026-12-08 (QCS-1, QCS-12): dialOpenClose used to open the default d2, whose shape is
-- the client's seed data, so under KA0S_KIT_CLIENT=forever it opened onto a callout ring and measured
-- 193289.7 against the ring-of-groups ceiling. Both dial shapes are now pinned by hand, and the perf
-- suite runs under both profiles. Before the re-measure, modules/Anim_Ghost.lua's resetSub stopped
-- making an empty table per captured texture (QCS-12): the Retail default 47333.7 -> 45925.7, the
-- Forever default 193289.7 -> 186761.7. Pinned, both profiles measure dialOpenClose 45924.9, under its
-- ceiling, and dialOpenCloseRing 186762.1, its ceiling the next KiB up (187392). The ring costs more
-- because each open and close captures twelve slices onto the ghost where the groups ring has two.
--
-- Re-measured 2026-12-08 (QCS-13, review F-003), no ceiling moved: padRebuild12 is 86688.1 on Retail,
-- 352 bytes (0.4%) under 87040, and 80088.9 on WoW Forever. The ceiling is still the per-action
-- design's cost; nothing has added a per-slot list since. A run over it is a rise to bisect and cut.
--
-- Re-measured 2026-12-17 (REL-FIX, the 2.1.0 gate), no ceiling moved: padRebuild12 had risen to
-- 90312.1. Bisected from 2.0.0-release (86688.1): +1920 at 695fecb (QC-1, Variants.Choose and
-- Variants.Any each built a wording list per slot) and +1704 over ae30cd1, 931e4a9, dc6de78, a3f336b
-- and b15cdfc (each new built-in set is one more group Resolver.ActiveGroups judges per rebuild, and
-- R.Matches made a matched-rows list even for a group that fails). Variants now counts without a
-- list, and R.Matches lists the rows only once a When has matched: 82312.1 on Retail, 79064.9 on
-- WoW Forever.

local BYTE_CEILING = {
    bracketCaptureOff = 0,
    dialPointerCaptureOff = 1024, dialPointerNoHarness = 1024,
    padRebuild12 = 87040, dialOpenClose = 53248, dialOpenCloseRing = 187392, situationRefresh = 2048,
}
local NOTES_PER_ITER = {
    bracketCaptureOff = 0, dialPointerCaptureOff = 0, dialPointerNoHarness = 0,
    padRebuild12 = 3, dialOpenClose = 1, dialOpenCloseRing = 1, situationRefresh = 1,
}

local N = 1000
local USAGE = "usage: lua tests/perf.lua [--out <path>] [--label <text>]\n"

local opts = { out = nil, label = "offline" }
do
    local i = 1
    while arg and arg[i] do
        local a = arg[i]
        if a == "--out" and arg[i + 1] then opts.out = arg[i + 1]; i = i + 2
        elseif a == "--label" and arg[i + 1] then opts.label = arg[i + 1]; i = i + 2
        else
            io.stderr:write("unknown argument: " .. tostring(a) .. "\n")
            io.stderr:write(USAGE)
            os.exit(2)
        end
    end
end

-- ── environment ─────────────────────────────────────────────────────────────────────────────

local mockf = dofile("tests/wow_mock.lua")
local loadAddon = dofile("tests/loader.lua")(".", mockf)
local NS, mock = loadAddon()
NS.addon:OnInitialize()
NS.addon:OnEnable()

local failures = {}
local function check(ok, msg) if not ok then failures[#failures + 1] = msg end end

check(NS.Perf.BuildRecord ~= nil, "NS.Perf is the degradation stub: every scenario would measure a stub")

-- Count the bracket's notes without allocating: a counter, not a list.
local notes = 0
local realNote = NS.Perf.Note
NS.Perf.Note = function(key, ms, parent)
    notes = notes + 1
    return realNote(key, ms, parent)
end

local results = {}

--- Run `fn` n times after a warm-up, the collector stopped inside the loop.
local function measure(name, n, fn)
    for _ = 1, 50 do fn() end
    notes = 0
    collectgarbage("collect"); collectgarbage("collect")
    collectgarbage("stop")
    local before = collectgarbage("count")
    local t0 = os.clock()
    for _ = 1, n do fn() end
    local t1 = os.clock()
    local after = collectgarbage("count")
    collectgarbage("restart")
    local r = {
        name = name, iterations = n, totalMs = (t1 - t0) * 1000, msPerIter = (t1 - t0) * 1000 / n,
        notesPerIter = notes / n, bytesPerIter = math.max(0, (after - before) * 1024 / n),
    }
    results[#results + 1] = r
    return r
end

-- ── scenarios ───────────────────────────────────────────────────────────────────────────────

-- Zero overhead (performance-§2/§9): the bracket in exactly the shape every hot path will use, a
-- load-time upvalue, one field read and one boolean test, around no work at all.
local Perf = NS.Perf
local clock = mock.debugprofilestop
local function bracketed()
    local t0 = Perf.on and clock()
    if t0 then Perf.Note("scaffold.probe", clock() - t0) end
end

Perf.on = false
measure("bracketCaptureOff", N, bracketed)

-- In a Mythic+ key, so the default pad and dial have something to show.
local MPLUS = { inInstance = true, instanceType = "party", difficultyID = 8, keystoneActive = true,
    keyLevel = 12, inGroup = true }
-- `filed` leaves the rebuild the read files to its steps (the budget section steps it itself); else it
-- is taken at once (Surfaces.Flush), as the scenarios below want the surfaces drawn.
local function live(instance, filed)
    instance.Situation.ReadInputs = function() return MPLUS end
    instance.Situation.RefreshNow("perf")
    if not filed then instance.Surfaces.Flush() end
end

-- The zero-overhead pair (performance-§9): the dial's pointer OnUpdate, the hottest bracketed path,
-- with capture off, and on an instance with no Perf library at all.
local function pointerFrame(instance, m)
    local header = instance.Dial.Instance("d2").header
    instance.DialSecure.Open(header)
    m.cursor.x, m.cursor.y = 50, 60
    local pointer = header.qcPointer
    return function() instance.DialRender.PointerUpdate(pointer) end
end

live(NS)
local pointer = pointerFrame(NS, mock)
measure("dialPointerCaptureOff", N, pointer)

local NO_PERF = {}
for _, rel in ipairs(loadAddon.libFiles) do
    if rel:find("/Perf", 1, true) then NO_PERF[#NO_PERF + 1] = rel end
end
local bare, bareMock = loadAddon({ skip = NO_PERF })
bare.addon:OnInitialize()
bare.addon:OnEnable()
check(bare.Perf.BuildRecord == nil, "the bare instance still has the Perf library: the pair compares nothing")
live(bare)
measure("dialPointerNoHarness", N, pointerFrame(bare, bareMock))
NS.DialSecure.Close(NS.Dial.Instance("d2").header)

-- A 12-button pad: twelve callouts in one group of the player's own, the pad's only group.
local Lib = NS.Library
local twelve = {}
for i = 1, 12 do
    twelve[i] = Lib.CreateCallout({ name = "Callout " .. i, text = "Callout " .. i .. " {rt8}", channel = "party" })
end
local group = Lib.CreateGroup({ name = "Twelve", callouts = twelve })
local p1 = NS.db.profile.pads.p1
while #p1.groups > 0 do Lib.RemoveGroupFromSurface("pad", "p1", p1.groups[1]) end
Lib.AddGroupToSurface("pad", "p1", group)

Perf.on = true
measure("padRebuild12", 200, function()
    local snap = NS.Situation.Current()
    NS.Pad.Apply("p1", NS.Surfaces.BuildPlan("p1", p1, snap, NS.Surfaces.Deps(snap)))
end)
-- Dial d2 pinned to `groups`, rebuilt; then whether the ring it opens on holds a group's ring entry.
local d2 = NS.db.profile.dials.d2
local function pinDial(groups)
    while #d2.groups > 0 do Lib.RemoveGroupFromSurface("dial", "d2", d2.groups[1]) end
    for _, gid in ipairs(groups) do Lib.AddGroupToSurface("dial", "d2", gid) end
    NS.Surfaces.ApplyAll("perf")
    local plan = NS.Surfaces.DialPlans().d2
    local open = plan and plan.rings[plan.openRing]
    if not open then return nil end
    for _, item in ipairs(open.items) do
        if item.kind == "ring" then return true end
    end
    return false
end
local function openClose(header)
    return function()
        NS.DialSecure.Open(header)
        NS.DialRender.PointerUpdate(header.qcPointer)
        NS.DialSecure.Close(header)
    end
end

local six = {}
for g = 1, 2 do
    local list = {}
    for i = 1, 6 do list[i] = twelve[(g - 1) * 6 + i] end
    six[g] = Lib.CreateGroup({ name = "Six " .. g, callouts = list })
end
check(pinDial(six) == true, "dialOpenClose: d2 does not open onto a ring of groups")
measure("dialOpenClose", 200, openClose(NS.Dial.Instance("d2").header))
check(pinDial({ group }) == false, "dialOpenCloseRing: d2 does not open onto a callout ring")
measure("dialOpenCloseRing", 200, openClose(NS.Dial.Instance("d2").header))
measure("situationRefresh", 500, function() NS.Situation.RefreshNow("perf") end)
Perf.on = false
NS.Perf.Note = realNote

-- The zero-overhead claim itself: capture off costs no more than no instrumentation.
local function bytesOf(name)
    for _, r in ipairs(results) do if r.name == name then return r.bytesPerIter end end
    return math.huge
end
check(bytesOf("dialPointerCaptureOff") <= bytesOf("dialPointerNoHarness"),
    ("the pointer allocated %.1f bytes/iter with capture off and %.1f with no harness"):format(
        bytesOf("dialPointerCaptureOff"), bytesOf("dialPointerNoHarness")))

for _, r in ipairs(results) do
    local ceiling = BYTE_CEILING[r.name]
    check(ceiling ~= nil and r.bytesPerIter <= ceiling,
        ("%s allocated %.1f bytes/iter, over its %s-byte ceiling"):format(r.name, r.bytesPerIter, tostring(ceiling)))
    local want = NOTES_PER_ITER[r.name]
    check(want ~= nil and math.abs(r.notesPerIter - want) < 1e-9,
        ("%s noted %.2f times/iter, pinned at %s"):format(r.name, r.notesPerIter, tostring(want)))
end

-- ── frame budgets (performance-§13, LibKa0s#149) ────────────────────────────────────────────
--
-- Every check below goes through the kit's tests/_kit/perf_budget.lua and prints one `budget:` line.
-- Wall clock (`ms`, the largest iteration) is held to the owner's budgets times the kit's machine
-- factor: a first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The deterministic
-- figures are held strictly to BUDGET_CEIL: bytes allocated (gross, the collector stopped), client
-- API calls, AceGUI widgets acquired, frames created, and per report the lines it wrote. The AceGUI
-- is the kit's MOCK, so the ms is the Lua logic alone; the widget and frame counts carry the
-- in-client cost, and a count that grows is the regression this section exists to catch.
--
-- ON ITS OWN INSTANCE. The scenarios above leave their instance with a hand-pinned pad and dial, so
-- the budget checks load a fresh one, with CreateFrame wrapped before any file loads (the wrapper
-- allocates nothing per call) and an INVENTED emote table (EMOTEn_TOKEN / EMOTEn_CMD1, 400 entries
-- named QCPERFn, no client data) so the callout popup's emote menu has a list the size of Retail's.
-- It stands in a Mythic+ key, so the default pad and dial show the Dungeon set.
--
-- WHAT IS COVERED. The library windows the addon configures, opened through its own seams: the
-- debug console, the perf panel, the skin picker (`/qc skin`) and the icon browser (through
-- Settings.IconBrowser), first open and re-open each. The addon's own windows: the callout popup
-- (first open and re-open), its emote menu, the Preview-as window (its first open is `/qc preview`'s)
-- and the auto-thank toast. The HUD transitions: the pad's fold, unfold and tab wheel, and the dial's
-- open and close. The settings pages it builds: the landing page; General, Pad, Dial and Auto-thank
-- (first draw, re-show, each tab); the Groups page's General and When tabs. The report verbs: `/qc
-- diagnostics`, `list`, `why`, `check <id>`, `probe`, `probe ids`, `profile list` and `preview list`.
-- The mode start `/qc preview <name>`, and `/qc test`'s own frame each way (testModeStart, testModeStop).
--
-- THE SURFACES' STEPPED REBUILD (QC-PL-1, step 3 of the run): the first build after login
-- (firstBuildRequest, the situation read's own frame, and firstBuild, its steps), a battleground
-- entered and left, a library write no surface shows and one the pad shows, test mode on and off, the
-- frame a request is made in, and the preview's run (previewStartRun). Each run is a B:stepped check
-- through Surfaces.Step, judged per step against the 16 ms frame budget (a step that draws one
-- surface is one secure act; docs/performance.md), with its steps, draws and warm steps pinned.
-- `previewWindowFirstOpen` and `previewStart` fell when the rebuild left their frame (from 882 and
-- 781 API calls to 45 and 18): the rebuild is previewStartRun's now.
--
-- THE GROUPS PAGE (QC-PL-2, QC-PL-3): its first show (groupsFirstShow), the frame after it where
-- its edit preview starts (groupsEditPreviewStart) and the one after that (groupsEditPreviewRedraw);
-- the Callouts tab on a 20-callout group and What it sends on the seeded set with the most rows, each
-- tab's frame a screen of rows and each later frame the next (groupsCalloutsFillFrame,
-- groupsSendsFillFrame). The editor lists step here as in the client (P.stepFill), so the Pad and
-- Dial pages' Groups tabs draw a screen too: 106 widgets fell to 66.
--
-- NOT YET HERE: the Profiles page (AceDBOptions is not mocked, so it self-skips offline).
--
-- THE CEILINGS: measured 2026-12-20 on both kit profiles, the larger of the two, plus about 2%,
-- rounded up (a byte ceiling never below 200, so a 0-byte re-show is not a hair trigger). A count
-- that has to grow moves its row in the same commit, and the commit says why. The PL-R-QuickComms
-- review moved them once: every open and transition the addon times in game (NS.TimeOpen, the library's
-- open timer) reads its clock and heap, 2 to 3 API calls more, and the fold's closure 2 KB; the
-- diagnostics report gained its timing section, and its first run makes the long-frame watch's frame.
-- The LibKa0s v1.138.0 re-vendor (IR-RV-QuickComms) moved one: the kept-body probes and stepped first
-- visit (LibKa0s#160, OptionsTabbed 5, OptionsScroll 15) allocate 8 KB more on Auto-thank's General
-- transition on the default profile, 116169 bytes, so its ceiling is 118500. No count moved.
-- The IR-R-QuickComms review fixes moved three: Auto-thank and General keep their tab bodies (LibKa0s#160,
-- owner ruling R17), so the bodies those pages keep hold their widgets out of AceGUI's pool while the
-- Auto-thank tabs build afresh here (the scenarios click outside a view switch). On the default
-- profile: autothankPageFirstOpen 249600 -> 256300 (251249), autothankPageTabGeneral 118500 -> 120500
-- (118081), autothankPageTabFilter 353500 -> 375800 (368392). No count moved.
-- FU-QC-LISTS (the owner's C6) moved the editor lists' rows. The Callouts list and the Pad and Dial
-- Groups lists are the library's pooled ReorderPool: the first build of a list makes its pool's
-- frames (each row's frame, handle and glyph hits), so the Callouts tab's first frame makes 44 frames
-- and 62 API calls (was 6 and 11) and its next frame 18 and 36 (was 13 and 19). A list a body lets go
-- waits on Ed.free for the next body, so a later build makes none (groupsCalloutsReshow, a click back
-- through the library's SelectTab, re-shows the kept body: 4 widgets, the band above the strip, and no
-- frame). What it sends boxes each row with W.RowBox (WidgetsReorder 9), a frame a box the first time:
-- 8 and 6 frames, 53 and 37 API calls (was 0, 37 and 26). The Groups, Pad and Dial pages keep their
-- tab bodies, so a body a page keeps holds its widgets out of AceGUI's pool (as Auto-thank's did):
-- padPageTabLayout 390600 -> 481000 bytes (471541, default profile), dialPageTabPaging 875200 ->
-- 901500 (883811, Forever), testModeStart 14400 -> 17700 (17311, Forever: Ed.RefreshLive walks the
-- kept bodies' refreshers for their live lines).
-- The LibKa0s v1.140.0 re-vendor (LN-RV-QuickComms) moved one: Stepper 2's New makes the announcer's
-- end and drop closures and two more run fields, so the surfaces' stepper allocates 344 bytes more on
-- firstBuildRequest, 7392 on both profiles (was 7048), and its ceiling is 7600. No count moved.
-- The words of the settings review (D-8 to D-15) give every member row its default sentence and what it
-- waits for: a longer tooltip and an `isPercent` or a `disabledIf` more a row, no widget. dialPageTabIcons
-- reads 913842 bytes (was under 913600). padPageTabHeader reads 729778 on Retail and 848562 on Forever,
-- where the kit's frame registry now doubles inside it; the ceiling covers the larger.
-- The settings review of 2026-12-30 (the owner's answers of 2026-12-31) moved the Auto-thank page: D-1 puts
-- two headings, three rows and the Reset toast position button on its General tab, so its first draw makes
-- 25 widgets (was 10) and allocates 419076 bytes, and a click onto the tab 23 widgets and 286292 bytes.
-- D-2 puts two rows on its Filter tab: 33 widgets (was 30) and 410286 bytes. The eight rows of D-1 to D-4
-- are eight more lines of `/qc list`: 341 lines and API calls (was 333), 231699 bytes.
-- Hyjal Summit and The Barrow Deeps joined WoW Forever's raid list on 2026-12-31 (b56ef528), and the
-- Preview as list holds a row for each, so five ceilings moved on 2027-01-01, each to the Forever figure
-- plus about 2%: previewWindowFirstOpen 417700 -> 428500 bytes (420050), previewStart 334600 -> 349800
-- (342906), generalPageFirstOpen 637600 -> 652500 (639637), groupsEditPreviewStart 107600 -> 113000
-- (110772), and reportPreviewList 114100 -> 119000 bytes (116610), 51 -> 53 API calls (52) and 50 -> 52
-- lines (51), a line a raid. The same tree without the two ids is over on no check (412992, 329608,
-- 635651, 107074 and 112136 bytes), and Retail, which has neither raid, did not move.
local BUDGET_CEIL = {
    debugConsoleFirstOpen         = { bytes = 337400, api = 75, widgets = 0, frames = 17 },
    -- RV-QC (LibKa0s v1.148.0, 2026-12-28): showing the console applies the Tool window scale, 144 bytes
    -- (96 -> 240 here, and in reportCheck, 6824 -> 6968).
    debugConsoleReopen            = { bytes = 250, api = 0, widgets = 0, frames = 0 },
    perfPanelFirstOpen            = { bytes = 316800, api = 73, widgets = 0, frames = 14 },
    perfPanelReopen               = { bytes = 7600, api = 0, widgets = 0, frames = 0 },
    skinPickerFirstOpen           = { bytes = 122400, api = 24, widgets = 6, frames = 0 },
    skinPickerReopen              = { bytes = 119800, api = 24, widgets = 6, frames = 0 },
    iconBrowserFirstOpen          = { bytes = 2190300, api = 335, widgets = 7, frames = 109 },
    iconBrowserReopen             = { bytes = 20500, api = 0, widgets = 0, frames = 0 },
    calloutPopupFirstOpen         = { bytes = 835400, api = 37, widgets = 54, frames = 13 },
    calloutPopupReopen            = { bytes = 678100, api = 8, widgets = 53, frames = 2 },
    emoteMenuOpen                 = { bytes = 424700, api = 6, widgets = 0, frames = 5, rows = 452 },
    toastFirstShow                = { bytes = 208800, api = 38, widgets = 0, frames = 8 },
    previewWindowFirstOpen        = { bytes = 428500, api = 47, draws = 0, frames = 10, warms = 0, widgets = 0 },
    previewStart                  = { bytes = 349800, api = 20, draws = 0, frames = 0, warms = 0, widgets = 0 },
    firstBuildRequest             = { bytes = 7600, api = 12, draws = 0, frames = 0, warms = 0, widgets = 0 },
    firstBuild                    = { bytes = 15644800, api = 1511, steps = 12, draws = 2, frames = 452, warms = 10, widgets = 0 },
    battlegroundEnter             = { bytes = 13376100, api = 1380, steps = 8, draws = 2, frames = 345, warms = 6, widgets = 0 },
    libraryWriteUnshown           = { bytes = 1193100, api = 32, steps = 2, draws = 0, frames = 0, warms = 0, widgets = 0 },
    libraryWriteShown             = { bytes = 2070500, api = 854, steps = 2, draws = 2, frames = 0, warms = 0, widgets = 0 },
    battlegroundLeave             = { bytes = 1381800, api = 714, steps = 2, draws = 2, frames = 0, warms = 0, widgets = 0 },
    testModeOn                    = { bytes = 2109900, api = 802, steps = 3, draws = 2, frames = 34, warms = 1, widgets = 0 },
    testModeOff                   = { bytes = 1387000, api = 728, steps = 2, draws = 2, frames = 0, warms = 0, widgets = 0 },
    testModeStart                 = { bytes = 17700, api = 13, draws = 0, frames = 0, warms = 0, widgets = 0 },
    testModeStop                  = { bytes = 15200, api = 8, draws = 0, frames = 0, warms = 0, widgets = 0 },
    surfacesRequest               = { bytes = 1700, api = 3, draws = 0, frames = 0, warms = 0, widgets = 0 },
    previewStartRun               = { bytes = 5878500, api = 921, steps = 4, draws = 2, frames = 129, warms = 2, widgets = 0 },
    padFold                       = { bytes = 14000, api = 119, widgets = 0, frames = 0 },
    padUnfold                     = { bytes = 141100, api = 129, widgets = 0, frames = 0 },
    padWheel                      = { bytes = 44900, api = 118, widgets = 0, frames = 0 },
    dialOpenClose                 = { bytes = 96000, api = 17, widgets = 0, frames = 0 },
    aboutPageFirstOpen            = { bytes = 308800, api = 5, widgets = 30, frames = 0 },
    generalPageFirstOpen          = { bytes = 652500, api = 13, widgets = 26, frames = 7 },
    generalPageReshow             = { bytes = 200, api = 2, widgets = 0, frames = 0 },
    padPageFirstOpen              = { bytes = 679800, api = 14, widgets = 23, frames = 10 },
    padPageReshow                 = { bytes = 200, api = 2, widgets = 0, frames = 0 },
    padPageTabGeneral             = { bytes = 381000, api = 3, frames = 0, widgets = 21 },
    padPageTabGroups              = { bytes = 1396000, api = 4, widgets = 68, frames = 0 },
    padPageTabLayout              = { bytes = 481000, api = 3, widgets = 28, frames = 0 },
    padPageTabWindow              = { bytes = 523500, api = 13, frames = 0, widgets = 28 },
    padPageTabHeader              = { bytes = 865600, api = 17, widgets = 57, frames = 0 },
    padPageTabSectiontitles       = { bytes = 872200, api = 17, widgets = 57, frames = 0 },
    -- RV-QC: every composed row carries the default sentence's stamp (998931 -> 1011443 here,
    -- 722969 -> 767289 on dialPageTabText; API calls and widgets unchanged).
    padPageTabButtons             = { bytes = 1031700, api = 25, widgets = 87, frames = 0 },
    padPageTabIcons               = { bytes = 1207700, api = 7, widgets = 78, frames = 0 },
    dialPageFirstOpen             = { bytes = 563600, api = 14, widgets = 14, frames = 10 },
    dialPageReshow                = { bytes = 200, api = 2, widgets = 0, frames = 0 },
    dialPageTabGeneral            = { bytes = 514700, api = 3, widgets = 12, frames = 0 },
    dialPageTabGroups             = { bytes = 1492400, api = 4, widgets = 68, frames = 0 },
    dialPageTabLayoutandanimation = { bytes = 875000, api = 3, frames = 0, widgets = 40 },
    dialPageTabWheel              = { bytes = 1350300, api = 15, widgets = 93, frames = 0 },
    dialPageTabPaging             = { bytes = 901500, api = 3, widgets = 82, frames = 0 },
    dialPageTabText               = { bytes = 782700, api = 11, widgets = 62, frames = 0 },
    dialPageTabIcons              = { bytes = 932200, api = 7, widgets = 81, frames = 0 },
    dialPageTabRingmap            = { bytes = 267500, api = 16, widgets = 4, frames = 0 },
    autothankPageFirstOpen        = { bytes = 427500, api = 8, widgets = 25, frames = 4 },
    autothankPageReshow           = { bytes = 200, api = 2, widgets = 0, frames = 0 },
    autothankPageTabGeneral       = { bytes = 292100, api = 3, widgets = 23, frames = 0 },
    autothankPageTabFilter        = { bytes = 418500, api = 3, widgets = 33, frames = 0 },
    groupsTabGeneral              = { bytes = 467100, api = 3, widgets = 31, frames = 0 },
    groupsTabWhen                 = { bytes = 964200, api = 15, widgets = 48, frames = 13 },
    reportDiagnostics             = { bytes = 286400, api = 208, widgets = 0, frames = 1, lines = 168 },
    reportList                    = { bytes = 236000, api = 348, widgets = 0, frames = 0, lines = 348 },
    reportWhy                     = { bytes = 10800, api = 16, widgets = 0, frames = 0, lines = 15 },
    reportCheck                   = { bytes = 7110, api = 5, widgets = 0, frames = 0, lines = 4 },
    reportProbe                   = { bytes = 69200, api = 12, widgets = 0, frames = 0, lines = 6 },
    reportProbeIds                = { bytes = 16800, api = 10, widgets = 0, frames = 0, lines = 7 },
    reportProfileList             = { bytes = 3300, api = 6, widgets = 0, frames = 0, lines = 5 },
    reportPreviewList             = { bytes = 119000, api = 53, widgets = 0, frames = 0, lines = 52 },
    groupsFirstShow               = { bytes = 700800, api = 12, draws = 0, frames = 7, warms = 0, widgets = 33 },
    groupsEditPreviewStart        = { bytes = 113000, api = 23, draws = 0, frames = 0, warms = 0, widgets = 0 },
    groupsEditPreviewRedraw       = { bytes = 1348400, api = 162, draws = 0, frames = 17, warms = 1, widgets = 31 },
    groupsCalloutsTab20           = { bytes = 2821800, api = 64, filling = 2, frames = 45, widgets = 86 },
    groupsCalloutsFillFrame       = { bytes = 901100, api = 37, filling = 0, frames = 19, widgets = 31 },
    groupsSendsTabBG              = { bytes = 1355300, api = 55, filling = 2, frames = 9, widgets = 46 },
    groupsSendsFillFrame          = { bytes = 949500, api = 38, filling = 0, frames = 7, widgets = 39 },
    groupsCalloutsReshow          = { bytes = 201800, api = 6, frames = 0, widgets = 5 },
}

local PB = dofile("tests/_kit/perf_budget.lua")
local budgetOver
do
    local framesMade = 0
    local bNS, bm = loadAddon({ mock = function(mk)
        local real = mk.CreateFrame
        mk.CreateFrame = function(...) framesMade = framesMade + 1; return real(...) end
        for i = 1, 400 do
            mk["EMOTE" .. i .. "_TOKEN"] = "QCPERF" .. i
            mk["EMOTE" .. i .. "_CMD1"] = "/qcperf" .. i
        end
    end })
    bNS.addon:OnInitialize()
    bNS.addon:OnEnable()

    local P = dofile("tests/page_helpers.lua")(bNS, bm)
    if P.stepFill then P.stepFill() end   -- the editor lists as the client draws them (QC-PL-3)
    local Settings = bNS.addon.Settings
    local ace = bm.LibStub("AceGUI-3.0")

    -- Report lines: every line a D:Report body writes, counted on the way; chat lines are `print`'s.
    local reportLines = 0
    do
        local D = bNS.DebugLog
        local real = D.Report
        D.Report = function(self, cat, title, fn, ...)
            return real(self, cat, title, function(out, ...)
                return fn(function(line, ...) reportLines = reportLines + 1; return out(line, ...) end, ...)
            end, ...)
        end
    end
    local function slash(input) bNS.addon:OnSlashCommand(input) end

    local api = PB.countCalls(bm)
    local B = PB.new{ counters = {
        api     = api.count,
        widgets = function() return #ace.__created end,
        frames  = function() return framesMade end,
    } }
    local function spec(name, t)
        t = t or {}
        t.ceilings = BUDGET_CEIL[name]
        return t
    end

    -- ── the surfaces' stepped rebuild (QC-PL-1) ──
    -- `draws` counts every Pad.Apply and Dial.Apply; `warms` every Pad.Warm and Dial.Warm that made a
    -- frame. Each run is filed as the client files it, then stepped through Surfaces.Step, the
    -- stepper's own step, one call a "frame".
    local draws, warms = 0, 0
    do
        local pa, da, pw, dw = bNS.Pad.Apply, bNS.Dial.Apply, bNS.Pad.Warm, bNS.Dial.Warm
        bNS.Pad.Apply = function(...) draws = draws + 1 return pa(...) end
        bNS.Dial.Apply = function(...) draws = draws + 1 return da(...) end
        bNS.Pad.Warm = function(...) local n = pw(...) if n > 0 then warms = warms + 1 end return n end
        bNS.Dial.Warm = function(...) local n = dw(...) if n > 0 then warms = warms + 1 end return n end
    end
    local Sf = bNS.Surfaces
    local runCounters = { draws = function() return draws end, warms = function() return warms end }
    -- A step that draws a surface is one secure act (a pad's layout, or every ring of the dials at
    -- once, DS.Load), so a run is judged per step against the frame budget, 16 ms, not the 5 ms step
    -- budget: the warm and keep steps are far under it, and their counts are pinned. Recorded in
    -- docs/performance.md (QC-PL-1's deviation).
    local function stepped(name, start)
        B:stepped(name, function() return Sf.Step() end, spec(name, { start = start, counters = runCounters,
            budget = 16 }))
    end
    local function settleRun() while Sf.Pending() do Sf.Step() end bm.__fireTimers() end
    -- The first build after the loading screen: filed by the first situation read (the situation's
    -- coalesce, 0.1 s after PLAYER_ENTERING_WORLD), then a step a frame. The read's own frame:
    B:frame("firstBuildRequest", function() live(bNS, true) end, spec("firstBuildRequest",
        { counters = runCounters }))
    stepped("firstBuild")
    settleRun()

    -- ── the library windows this addon configures ──
    local D = bNS.DebugLog
    B:open("debugConsoleFirstOpen", function() D:Show() end, spec("debugConsoleFirstOpen"))
    D:Hide()
    B:frame("debugConsoleReopen", function() D:Show() end,
        spec("debugConsoleReopen", { iters = 10, setup = function() D:Hide() end }))
    D:Hide()

    local bPerf = bNS.Perf
    B:open("perfPanelFirstOpen", function() bPerf.ShowPanel() end, spec("perfPanelFirstOpen"))
    bPerf.HidePanel()
    B:frame("perfPanelReopen", function() bPerf.ShowPanel() end,
        spec("perfPanelReopen", { iters = 10, setup = function() bPerf.HidePanel() end }))
    bPerf.HidePanel()

    B:open("skinPickerFirstOpen", function() bNS.RunSkinVerb() end, spec("skinPickerFirstOpen"))
    bNS.HideSkinPicker()
    B:frame("skinPickerReopen", function() bNS.RunSkinVerb() end,
        spec("skinPickerReopen", { iters = 10, setup = function() bNS.HideSkinPicker() end }))
    bNS.HideSkinPicker()

    bm.SettingsPanel:Show()   -- the browser and the popup open from a page, so the settings window is up
    local IB = Settings.IconBrowser
    local function browse() IB.Open({ icon = 134400, owner = "perf", onChoose = function() end }) end
    B:open("iconBrowserFirstOpen", browse, spec("iconBrowserFirstOpen"))
    IB.Cancel()
    B:frame("iconBrowserReopen", browse, spec("iconBrowserReopen", { iters = 10, setup = function() IB.Cancel() end }))
    IB.Cancel()

    -- ── the addon's own windows ──
    local Pop = Settings.CalloutPopup
    local gid = bNS.Library.CreateGroup({ name = "Perf" })
    local cid = bNS.Library.CreateCalloutIn(gid, { name = "Kick", text = "Kick {rt8}", channel = "party" })
    B:open("calloutPopupFirstOpen", function() Pop.Open(gid, cid) end, spec("calloutPopupFirstOpen"))
    Pop.Cancel()
    B:frame("calloutPopupReopen", function() Pop.Open(gid, cid) end,
        spec("calloutPopupReopen", { iters = 10, setup = function() Pop.Cancel() end }))
    -- The emote menu over the invented 400 emotes, from the open popup's emote button, closed before
    -- each open (a second open closes it). `rows` is every row the cascade holds, its leaves included.
    local anchor = bm.CreateFrame("Button")
    framesMade = framesMade - 1
    local menuRows = 0
    local realRows = Pop.EmoteMenuRows
    local function countRows(rows)
        for _, r in ipairs(rows) do
            menuRows = menuRows + 1
            if r.submenu then countRows(r.submenu) end
        end
    end
    Pop.EmoteMenuRows = function()
        local rows = realRows()
        countRows(rows)
        return rows
    end
    B:frame("emoteMenuOpen", function() Pop.OpenEmoteMenu(anchor) end, spec("emoteMenuOpen", {
        iters = 10, setup = function() bNS.CloseMenu() end, counters = { rows = function() return menuRows end } }))
    bNS.CloseMenu()
    Pop.EmoteMenuRows = realRows
    Pop.Cancel()
    bm.SettingsPanel:Hide()

    local TH = bNS.AutoThankToast
    B:open("toastFirstShow", function() TH.toast:Show(TH.SamplePayload(), { key = "perf" }) end, spec("toastFirstShow"))
    if TH.toast.Hide then TH.toast:Hide() end

    -- ── the mode start: `/qc preview <name>` opens the Preview-as window and rebuilds onto it ──
    local Pv = bNS.Preview
    local preset = Pv.Presets()[2].key
    -- The window's first open and the slash's frame: each files the surfaces' rebuild onto the preset,
    -- which previewStartRun then steps (QC-PL-1: it is no longer drawn in the frame that asked).
    local function previewOff() Pv.SetPreviewAs(Pv.OFF); settleRun() end
    B:open("previewWindowFirstOpen", function() Pv.SetPreviewAs(preset) end, spec("previewWindowFirstOpen",
        { counters = runCounters }))
    previewOff()
    B:transition("previewStart", function() slash("preview " .. preset) end,
        spec("previewStart", { iters = 10, setup = previewOff, counters = runCounters }))
    stepped("previewStartRun", function() previewOff(); slash("preview " .. preset) end)
    previewOff()

    -- ── the HUD transitions ──
    local Pad = bNS.Pad
    local function unfolded() if Pad.IsCollapsed and Pad.IsCollapsed("p1") then Pad.ToggleCollapsed("p1") end end
    local function folded() if not (Pad.IsCollapsed and Pad.IsCollapsed("p1")) then Pad.ToggleCollapsed("p1") end end
    B:transition("padFold", function() Pad.ToggleCollapsed("p1") end, spec("padFold", { iters = 10, setup = unfolded }))
    B:transition("padUnfold", function() Pad.ToggleCollapsed("p1") end, spec("padUnfold", { iters = 10, setup = folded }))
    unfolded()
    -- The tab wheel: the pad shows its groups as tabs for this one check, one notch each way.
    local bp1 = bNS.db.profile.pads.p1
    local groupsAs = bp1.groupsAs
    bp1.groupsAs = "tabs"
    bNS.Surfaces.ApplyAll("perf")
    local notch, wheeled = 1, true
    B:transition("padWheel", function()
        notch = -notch
        wheeled = Pad.Wheel("p1", notch) and wheeled
    end, spec("padWheel", { iters = 10 }))
    check(wheeled, "padWheel: the pad did not switch tabs (not shown as tabs, or no plan)")
    bp1.groupsAs = groupsAs
    bNS.Surfaces.ApplyAll("perf")
    local header = bNS.Dial.Instance("d2").header
    B:frame("dialOpenClose", function()
        bNS.DialSecure.Open(header)
        bNS.DialRender.PointerUpdate(header.qcPointer)
        bNS.DialSecure.Close(header)
    end, spec("dialOpenClose", { iters = 10 }))

    -- ── the settings pages ──
    local function show(panel) panel:Show(); panel:__fire("OnShow") end
    local function hide(panel) panel:Hide(); panel:__fire("OnHide") end
    -- A tab whose key is not its label: the Dial page's Ring map is keyed "preview".
    local TAB_NAMES = { preview = "Ring map" }
    local function tabs(prefix, pageKey, labels)
        for i, label in ipairs(labels) do
            local from = labels[i == 1 and 2 or 1]
            local name = prefix .. (TAB_NAMES[label] or label):gsub("%W", "")
            B:transition(name, function() P.tab(pageKey, label) end,
                spec(name, { iters = 10, setup = function() P.tab(pageKey, from) end }))
        end
        P.tab(pageKey, labels[1])
    end

    local mainPanel = bm.__mainPanel
    B:open("aboutPageFirstOpen", function() show(mainPanel) end, spec("aboutPageFirstOpen"))
    hide(mainPanel)

    local PAGES = {
        { "general", "General", "generalPage", nil },
        { "pads", "Pad", "padPage", { "General", "Groups", "Layout", "Window", "Header", "Section titles", "Buttons", "Icons" } },
        { "dials", "Dial", "dialPage", { "General", "Groups", "Layout and animation", "Wheel", "Paging", "Text", "Icons", "preview" } },
        { "autothank", "Auto-thank", "autothankPage", { "General", "Filter" } },
    }
    for _, pg in ipairs(PAGES) do
        local pageKey, title, prefix, labels = pg[1], pg[2], pg[3], pg[4]
        local panel = bm.__subcategories[title]
        B:open(prefix .. "FirstOpen", function() show(panel) end, spec(prefix .. "FirstOpen"))
        hide(panel)
        B:repaint(prefix .. "Reshow", function() show(panel) end,
            spec(prefix .. "Reshow", { iters = 10, setup = function() hide(panel) end }))
        if labels then tabs(prefix .. "Tab", pageKey, labels) end
        hide(panel)
    end

    -- The Groups page: its first show, then the frame after it, where its edit preview starts
    -- (QC-PL-2: the Preview window opens and the surfaces' rebuild is filed there, never in the
    -- show's frame); then its two light tabs.
    local groups = bm.__subcategories["Groups"]
    B:open("groupsFirstShow", function() show(groups) end, spec("groupsFirstShow", { counters = runCounters }))
    B:frame("groupsEditPreviewStart", function() bm.__fireTimers() end,
        spec("groupsEditPreviewStart", { counters = runCounters }))
    -- The frame after: the page's redraw for the preview (Editors' RequestRefresh) and the rebuild's
    -- first step, both due in it.
    B:frame("groupsEditPreviewRedraw", function() bm.__fireTimers() end,
        spec("groupsEditPreviewRedraw", { counters = runCounters }))
    settleRun()
    -- The kit's own registry of frames doubles as it fills, 640 KB in one step, and the widgets the
    -- Auto-thank page gained (settings review D-1) moved that step into groupsTabWhen (689059 bytes to
    -- 1508257, no widget, frame or API call more). It is grown here instead, outside every measured frame.
    bm.__spareFrames = {}
    for i = 1, 3000 do bm.__spareFrames[i] = bm.CreateFrame("Frame") end
    tabs("groupsTab", "groups", { "General", "When" })
    -- QC-PL-3: the long lists. The Callouts tab on a 20-callout group, and What it sends on the seeded
    -- set with the most rows; each tab's frame draws a screen of rows (Editors.Fill), and each later
    -- frame (groupsFillFrame) the next screen. `filling` counts the fills still under way.
    local Ed = Settings.Editors
    local filling = { filling = function() return (Ed.Filling and Ed.Filling(P.ctx("groups"))) and 1 or 0 end }
    local twenty = bNS.Library.CreateGroup({ name = "Perf twenty" })
    for i = 1, 20 do
        bNS.Library.CreateCalloutIn(twenty, { name = "Perf " .. i, text = "Perf line " .. i .. " {rt" .. (i % 8 + 1) .. "}",
            channel = "party" })
    end
    local mostRows, most = -1, nil
    for _, e in ipairs(Settings.Groups.Entries()) do
        local n = 0
        for _, b in ipairs(Settings.Groups.PreviewBlocks(e.id)) do n = n + #b.rows end
        if n > mostRows then mostRows, most = n, e.id end
    end
    local function onTab(target) return function()
        Ed.Select("group", target)
        P.tab("groups", "General")
        bm.__fireTimers()
    end end
    B:transition("groupsCalloutsTab20", function() P.tab("groups", "callouts") end,
        spec("groupsCalloutsTab20", { iters = 5, setup = onTab(twenty), counters = filling }))
    B:frame("groupsCalloutsFillFrame", function() bm.__fireTimers() end, spec("groupsCalloutsFillFrame",
        { counters = filling }))
    B:transition("groupsSendsTabBG", function() P.tab("groups", "preview") end,
        spec("groupsSendsTabBG", { iters = 5, setup = onTab(most), counters = filling }))
    B:frame("groupsSendsFillFrame", function() bm.__fireTimers() end, spec("groupsSendsFillFrame",
        { counters = filling }))
    for _ = 1, 10 do bm.__fireTimers() end
    -- FU-QC-LISTS: a click back onto a kept Callouts body (a view switch, the library's SelectTab):
    -- the body and its pooled list re-shown and bound again, nothing built but the band above the strip.
    local OH = Settings.Helpers
    Ed.Select("group", twenty)
    P.tab("groups", "General")
    bm.__fireTimers()
    OH.SelectTab("groups", "callouts")
    for _ = 1, 10 do bm.__fireTimers() end
    B:transition("groupsCalloutsReshow", function() OH.SelectTab("groups", "callouts") end,
        spec("groupsCalloutsReshow", { iters = 5, setup = function() OH.SelectTab("groups", "General") end }))
    P.tab("groups", "General")
    hide(groups)
    bm.__fireTimers()

    -- ── the report verbs ──
    -- Each into an emptied console, so every iteration is the same report. `lines` is what it wrote.
    local function console() D:Hide(); D:Clear() end
    -- A report's lines: the console's and chat's (a one-line answer such as `profile list` stays in chat).
    local reportsLines = { lines = function() return reportLines + #bm.prints end }
    local diagLines = 0
    B:frame("reportDiagnostics", function()
        diagLines = diagLines + (D:RunDiagnostics() or 0)
    end, spec("reportDiagnostics", { iters = 10, setup = console,
        counters = { lines = function() return diagLines end } }))
    B:frame("reportList", function() slash("list") end, spec("reportList", { iters = 10,
        counters = { lines = function() return #bm.prints end } }))
    local lust = cid
    for id, c in pairs(bNS.db.profile.callouts) do
        if type(c) == "table" and c.origin == "bi.mplus.lust" then lust = id end
    end
    local REPORTS = { { "reportWhy", "why" }, { "reportCheck", "check " .. lust }, { "reportProbe", "probe" },
        { "reportProbeIds", "probe ids" }, { "reportProfileList", "profile list" }, { "reportPreviewList", "preview list" } }
    for _, r in ipairs(REPORTS) do
        B:frame(r[1], function() slash(r[2]) end, spec(r[1], { iters = 10, setup = console, counters = reportsLines }))
    end
    slash("probe clear")
    console()

    -- ── the surfaces' stepped rebuild, continued (last: these grow the pools and the library) ──
    -- A battleground (Arathi Basin: a 65-slot pad) entered, and left again.
    local AB = { inInstance = true, instanceType = "pvp", instanceID = 2107, inGroup = true, inRaid = true,
        inInstanceGroup = true }
    stepped("battlegroundEnter", function()
        bNS.Situation.ReadInputs = function() return AB end
        bNS.Situation.RefreshNow("perf")
    end)
    -- A library write in the battleground: a callout no surface shows, then one the pad shows.
    local looseId = bNS.Library.CreateCallout({ name = "Loose", text = "hi", channel = "party" })
    settleRun()
    stepped("libraryWriteUnshown", function() bNS.SchemaRuntime.Set("callout.text", "hey", looseId) end)
    local shownId
    for _, slot in ipairs((Sf.Plans().p1 or { sections = {} }).sections[1].slots) do shownId = shownId or slot.calloutId end
    stepped("libraryWriteShown", function() bNS.SchemaRuntime.Set("callout.name", "Perf node", shownId) end)
    stepped("battlegroundLeave", function() live(bNS, true) end)
    -- Test mode on and off: a forced reason, every surface drawn.
    stepped("testModeOn", function() bNS.Preview.SetTestMode(true) end)
    stepped("testModeOff", function() bNS.Preview.SetTestMode(false) end)
    -- `/qc test`'s own frame, each way (the run above is its stepped rebuild): TEST_MODE_CHANGED's
    -- receivers, the Preview window's sync and the settings pages' refresh, with the request filed.
    local function testMode(on) return function() bNS.Preview.SetTestMode(on); settleRun() end end
    B:transition("testModeStart", function() slash("test") end, spec("testModeStart",
        { iters = 10, setup = testMode(false), counters = runCounters }))
    B:transition("testModeStop", function() slash("test") end, spec("testModeStop",
        { iters = 10, setup = testMode(true), counters = runCounters }))
    testMode(false)()
    -- The frame a request is made in draws nothing.
    B:frame("surfacesRequest", function() Sf.Request("settings") end, spec("surfacesRequest",
        { iters = 10, counters = runCounters, setup = settleRun }))
    settleRun()

    api.restore()
    budgetOver = B:finish(true)
end

-- ── report ──────────────────────────────────────────────────────────────────────────────────

print(("Ka0s Quick Comms \226\128\148 offline perf  (v%s, label '%s')"):format(tostring(NS.version), opts.label))
print()
-- Five columns, exactly: tests/_kit/run-automated-tests.sh counts scenarios structurally as the
-- five-field rows under this header.
print(("%-24s %8s %11s %10s %11s"):format("scenario", "iters", "ms/iter", "notes/iter", "bytes/iter"))
for _, r in ipairs(results) do
    print(("%-24s %8d %11.5f %10.2f %11.1f"):format(
        r.name, r.iterations, r.msPerIter, r.notesPerIter, r.bytesPerIter))
end
print()
print("timings are for orientation only \226\128\148 compare scenarios within a run, never across machines")
if #failures > 0 then
    print()
    print(("%d assertion%s FAILED:"):format(#failures, #failures == 1 and "" or "s"))
    for _, f in ipairs(failures) do print("  - " .. f) end
end

-- ── the record ──────────────────────────────────────────────────────────────────────────────

local function writeRecord(path)
    local buckets = {}
    for _, r in ipairs(results) do
        buckets[r.name] = { calls = r.iterations, totalMs = r.totalMs, maxMs = r.msPerIter,
                            notesPerIter = r.notesPerIter, bytesPerIter = r.bytesPerIter }
    end
    local fh, err = io.open(path, "w")
    if not fh then
        io.stderr:write("cannot write " .. path .. ": " .. tostring(err) .. "\n")
        os.exit(2)
    end
    fh:write(NS.Perf.EncodeJSON({
        schema = 1, addon = "QuickComms", source = "offline",
        version = tostring(NS.version), interface = 0, timestamp = os.time(),
        label = opts.label, buckets = buckets, failures = failures,
    }), "\n")
    fh:close()
    print("wrote " .. path)
end

if opts.out then writeRecord(opts.out) end

os.exit((#failures == 0 and budgetOver == 0) and 0 or 1)
