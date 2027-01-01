# Ka0s Quick Comms: debug coverage, fix list (2027-01-01, third check)

Nothing to fix.

The small leftover named in `docs/debug-coverage/2027-01-01-2/03_FIX_LIST.md` (the `[Send]` line for a click on a preview) stands as
written there. It is not asked.

## For LibKa0s

No new finding. `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` and `DEBUG:unsafe:LibKa0s/Stepper.lua:log` still reach this
addon, with 60 and 131 texts built with logging off in the measuring run, as before. Other addons' bundles already ask about them, so
they are not asked again.

## Side findings

None.
