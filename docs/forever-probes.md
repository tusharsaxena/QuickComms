# Forever probes — Ka0s Quick Comms

The in-game facts the WoW Forever port leaves open, one entry per unanswered probe (forever-quirks-§1,
documentation-§3 Tier 2). Each says what to run, what to read and **what the code assumes today**, so a
different answer is a finding and not a surprise. These are the owner's to run on the WoW Forever client;
record the answer on its `Result:` line with the date and the client build. An agent never fills a result.
A result that contradicts the default becomes a finding in `docs/forever-quirks.md`'s own section.

## WM-F1. World markers on WoW Forever (R8-QC1, 2026-12-15)

**Why.** The World marker action and the World markers set (owner feedback round 8) bake the client's own
`/wm <n>` and `/cwm <ALL>`. Forever's globals list (the kit's `tests/_kit/client_globals_forever.lua`) has no
`IsRaidMarkerSystemEnabled`, and whether Forever registers `/wm` and `/cwm` at all is unmeasured.

**Run.** On Forever: `/run print(IsRaidMarkerSystemEnabled and IsRaidMarkerSystemEnabled())`, then
`/run print(SLASH_WORLD_MARKER1, SLASH_CLEAR_WORLD_MARKER1, ALL)`. Then in a party, and in a raid with
assist, press the World markers set's Yellow star and click the ground, then press Clear all. The same
steps are smoke WM-F1 in [smoke-tests.md](smoke-tests.md#world-markers).

**Read.** The four printed values; whether the ground-targeting circle appears; whether the marker lands
and Clear all takes it off; any error.

**Safe default (what ships).** `Compat.WorldMarkerCommand` and `ClearWorldMarkerCommand`
(`core/Compat.lua`) answer nil when the command is missing or `IsRaidMarkerSystemEnabled` exists and answers
false; the action alone is dropped (`noWorldMarker`), each World markers button bakes nothing, and its
tooltip reads `No world marker: World markers are not on this client.` The set still ships on Forever.

Result:

## MS-F1. The macro sets' commands on WoW Forever (R8-QC2, 2026-12-15)

**Why.** The Leader tools, Loot and status and Focus and assist sets ship macros: `/readycheck`,
`/countdown <n>`, `/run InitiateRolePoll()`, `/run C_PartyInfo.ConvertToRaid()`,
`/run SetEveryoneIsAssistant(true)`, `/roll`, `/afk`, `/dnd`, `/stopwatch`, `/focus`, `/clearfocus`,
`/target`, `/assist` and `/tm`. Forever's globals list removes none of the three functions, but whether
`/countdown` and `/stopwatch` are registered there, and whether the functions act, is unmeasured.

**Run.** On Forever: `/run print(SLASH_COUNTDOWN1, SLASH_STOPWATCH1, InitiateRolePoll, SetEveryoneIsAssistant, C_PartyInfo and C_PartyInfo.ConvertToRaid)`.
Then in a party you lead, press each button of Leader tools and Stopwatch. The same steps are smoke MS-F1 in
[smoke-tests.md](smoke-tests.md#macro-sets).

**Read.** The printed values; for each button, whether it works, errors or does nothing.

**Safe default (what ships).** Every button ships on Forever, as on Retail: a missing slash command is
the game's own "Type /help" note, never a Lua error, and a missing function is an error only on the
player's click. A finding gates that button per client (`NS.GameIds`).

Result:
