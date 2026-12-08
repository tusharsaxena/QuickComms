# 02 — Proposed changes (review of 2026-12-08)

Standard resolved: **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**, read from the sibling checkout
`../WowAddonStandards` at `969d90b`. That checkout is clean and equals `origin/master` per
`git ls-remote`. The cross-check below uses it as a guardrail on these changes only. It is not an audit.

Finding IDs refer to `01_FINDINGS.md`. No change here targets `libs/` or `tests/_kit/`.

## HLD

### Theme A: make the perf record describe both clients and both dial shapes (F-001, F-003)

**Rationale.** `tests/perf.lua` is the only bound on the open and close animations' cost. Today it
measures one shape (a ring of groups) on one profile (Retail). The Forever profile exposes the other
shape at about 4x the bytes. The fix is to measure that shape directly and to record a Forever run. It
is not to raise the ceiling until the Forever number fits.

- **A1.** Add a `dialOpenCloseRing` scenario that opens a dial straight onto one group's callout ring,
  built the way `padRebuild12` builds its twelve callouts: one group of the player's own as the dial's
  only group. Give it its own ceiling, measured and rounded up to the next KiB, as the file's rule says.
  The existing `dialOpenClose` keeps its meaning (a ring of groups).
- **A2.** Pin the situation each scenario uses so that both profiles measure the same plan. The
  `dialOpenClose` scenario reads the shipped seeds, and those differ per client (`clients-§5`). Either
  build `dialOpenClose`'s groups explicitly, as A1 does, or make the per-profile difference explicit
  with a per-profile ceiling table keyed by `NS.Compat.ClientKey()`. The first is preferred: one
  ceiling per shape, valid on both clients.
- **A3.** Document the Forever perf run in `docs/testing.md` (the `perf` row) and `docs/performance.md`,
  then re-measure and update the figures and headroom there (F-003).
- **A4 (optional, F-005).** Drop the empty-table allocation in `resetSub` and confirm the A1 figure
  moves down.

**Alternatives rejected.**
- *Raise `dialOpenClose` to about 190 KiB.* That hides the shape difference inside one number. A
  Retail regression of 3x would then pass unseen, against the file's own rule (`tests/perf.lua:28`: "a
  rise is the finding").
- *Gate commits on perf.* That is a documented anti-pattern. The commit gate is lint plus the harness
  (`testing-§4`), and perf is recorded and gates only at the tag (`automated-tests-§3`).

**Trade-off.** A new scenario adds a few seconds to the offline run and one more figure to keep
current.

### Theme B: clear the release gate (F-002)

Split `AT.Macro` along its two lines (the emote and the whisper) into two named helpers, so each
decision lives in one function and the composition stays in `AT.Macro`. Pin current behavior first with
characterization cases over every `send` mode and the cap boundaries. The existing
`tests/test_autothank.lua` cases cover most of these, so add only the missing edges.

**Rejected:** inlining the defaults into a table built inside `AT.Macro`. That is a per-call
allocation traded for branches (the overlay's complexity-refactor rule, anti-pattern #52's sibling).

### Theme C: stop building debug arguments the gate will discard (F-004)

Guard the three eager call sites with the console's own enabled check, which the library exposes
(`NS.DebugLog:IsEnabled()`, answered by the stub too, `core/DebugLogSetup.lua:36`). Do not add a
second debug flag.

## Upstream change-set

None. No defect was found under `libs/` or `tests/_kit/`. The class-3 differences against LootHistory
and TradeCraft (newer tags) close with QuickComms' next re-vendor
(`/dev-copilot:wow-revendor-libka0s`). That is a re-vendor question, not a finding.

## LLD

### C-01 — A callout-ring dial scenario, and explicit groups for the existing one (F-001)

- **Target:** `tests/perf.lua`, the scenarios block after `padRebuild12` (around `:186-202`).
- **Sketch:**

  ```lua
  -- A dial on one group of the player's own: it opens straight onto the callout ring.
  local d2 = NS.db.profile.dials.d2
  while #d2.groups > 0 do Lib.RemoveGroupFromSurface("dial", "d2", d2.groups[1]) end
  Lib.AddGroupToSurface("dial", "d2", group)          -- the twelve-callout group above
  NS.Surfaces.Request("perf")                          -- or the rebuild call the scenarios already use
  measure("dialOpenCloseRing", 200, function()
      NS.DialSecure.Open(header)
      NS.DialRender.PointerUpdate(header.qcPointer)
      NS.DialSecure.Close(header)
  end)
  ```

  Add `dialOpenCloseRing` to `BYTE_CEILING` and `NOTES_PER_ITER`. Set its ceiling from the first
  measured run, rounded up to the next KiB, with a dated comment in the header block like the existing
  ones. Do the same for `dialOpenClose` once its groups are explicit (A2). The ceiling must then hold
  under both `lua tests/perf.lua` and `KA0S_KIT_CLIENT=forever lua tests/perf.lua`.
- **Risk:** the rebuild call must be the one the other scenarios use. Use whatever `padRebuild12`'s
  setup leaves valid, and read `NS.Dial` for the dial's rebuild entry before choosing. The scenarios
  are not test cases (`testing-§7`), so neither `docs/test-cases.md` nor the README badge moves.
- **Expected direction:** `dialOpenClose` stays near 47 KB; `dialOpenCloseRing` lands near the
  Forever figure (about 190 KB in the mock) on both profiles.

### C-02 — Document and re-measure (F-001, F-003)

- **Targets:** `docs/testing.md:146` (the `perf` row: add `KA0S_KIT_CLIENT=forever lua tests/perf.lua`
  beside the Retail command, as the `tests` row does), and `docs/performance.md:63-64` plus the new
  scenario's row (today's figures, the date and the per-shape explanation).
- **Risk:** none at runtime. Write the numbers from a fresh run made in the same change, never copied
  from this bundle.

### C-03 — Split `AT.Macro` (F-002)

- **Target:** `modules/AutoThank.lua:95-116`.
- **Sketch:**

  ```lua
  -- The /thank line on the caster, or nil and why.
  local function emoteLine(caster)
      local cmd = NS.Emotes.Command("THANK")
      if not cmd then return nil, "noEmote" end
      local who = caster.emoteName
      if type(who) ~= "string" or who == "" then who = caster.whisperName end
      return cmd .. " " .. who
  end

  -- The whisper line under `cap` bytes, or nil and why.
  local function whisperLine(caster, buff, text, cap)
      local whisper = NS.Compat.WhisperCommand()
      if not whisper then return nil, "noWhisper" end
      local head = whisper .. " " .. caster.whisperName .. " "
      local body, why = AT.Fill(text, caster.name, buff, cap - #head)
      if not body then return nil, why end
      return head .. body
  end
  ```

  `AT.Macro` keeps its signature and three returns, and composes the two helpers.
- **Risk:** behavior must be identical. Add characterization cases first (`emote`, `line`, `both`;
  missing emote command; missing whisper command; empty and `/`-prefixed text; a text exactly at
  `B.MAX_BYTES` and at `B.MAX_MACRO` minus the emote). Each new case moves `docs/test-cases.md` and the
  README `[tests]` badge **in the same change** (`testing-§7`), regenerated with
  `lua tests/run.lua --list > docs/test-cases.md`.
- **Expected direction:** the next release's regeneration should show 0 functions above CCN 15. That
  is a note for the release, not a run here.

### C-04 — Guard the eager debug arguments (F-004)

- **Targets:** `modules/SendEngine.lua:584-585` (press), `:619-625` (`debugThank`, which can return
  early when logging is off), `core/Compat.lua:818-822`.
- **Sketch:** `if NS.DebugLog:IsEnabled() then NS.Debug(TAG_S, "press %s ...", ...) end`. In
  `debugThank`, add `or not NS.DebugLog:IsEnabled()` to the existing early return.
- **Risk:** `NS.DebugLog` is published in `core/DebugLogSetup.lua`, which loads before
  `modules/SendEngine.lua`. `core/Compat.lua` loads *before* `core/DebugLogSetup.lua`, but its guard
  runs at call time and already checks `if NS.Debug then`, so extend that check to
  `NS.DebugLog and NS.DebugLog:IsEnabled()`. If a test asserts on the press debug line with logging
  on, it still passes. Check for one that asserts with logging off and do not weaken it.

### C-05 — No empty table in `resetSub` (F-005)

- **Target:** `modules/Anim_Ghost.lua:97`.
- **Sketch:**

  ```lua
  local masks = t.qcMasks
  if masks then for _, mask in ipairs(masks) do t:RemoveMaskTexture(mask) end end
  ```

- **Risk:** none. **Measure:** the C-01 scenarios before and after, in one run.

## Standards conformance

| Change | Conformance |
|---|---|
| C-01 | Inside `performance-§9`: perf asserts only deterministic quantities and never timings. A ceiling is raised only by re-measuring, with the reason recorded. Scenarios stay out of the case count (`testing-§7`). Gating commits on it was rejected (`testing-§4`, `automated-tests-§3`). |
| C-02 | Doc-only. Keeps `docs/testing.md`'s per-profile rows consistent with `clients-§6`. |
| C-03 | No behavior change. New cases move `docs/test-cases.md` and the badge in the same change (`testing-§7`). Avoids a defaults table built inside the function (overlay complexity rule; anti-pattern #52 names the helper-naming half: the helpers are named for what they build). |
| C-04 | Uses the library's existing gate (`debug-logging`). No second flag and no local console. |
| C-05 | Local code. No library edit. |
