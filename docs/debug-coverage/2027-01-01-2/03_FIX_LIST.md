# Ka0s Quick Comms: debug coverage, fix list (2027-01-01, second check)

Nothing to fix.

## Small leftovers, not asked

- **The `[Send]` line for a click on a preview leaves the last detail to chat** (`modules/SendEngine.lua:712`, `pressTrouble`; flow
  F6, debug-logging-§8). It reads `previewed, nothing sent` both for a callout that would send nothing and for one still in its
  preview cooldown. The first is told apart by its missing target. The second is not told apart at all. Chat gives the reason each
  time, and a preview never sends, so it is no release blocker and no player would notice. The line is as the owner approved it in
  DC-3 on 2026-12-31 ("A previewed press says so").

## For LibKa0s

No new finding. `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` and `DEBUG:unsafe:LibKa0s/Stepper.lua:log` still reach this
addon, with 48 and 127 texts built with logging off in steps 1 to 4 of the measuring run (60 and 131 with step 5). Other addons' bundles already ask about them, so they are
not asked again.

## Side findings

The five byte ceilings that `KA0S_KIT_CLIENT=forever lua tests/perf.lua` is over are now the open question
`PERF:tests/perf.lua:forever-raids`, asked by the settings step. They were not measured again here: no code they run changed.
