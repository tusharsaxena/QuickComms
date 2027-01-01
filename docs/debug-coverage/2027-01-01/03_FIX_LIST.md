# Ka0s Quick Comms: debug coverage, fix list (2027-01-01)

Nothing to fix.

## For LibKa0s

No new finding. `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` and `DEBUG:unsafe:LibKa0s/Stepper.lua:log` still reach this
addon, with 48 and 127 texts built with logging off in the measuring run. Other addons' bundles already ask about them and about
`DEBUG:unsafe:LibKa0s/Schema.lua:ResetCounted`, so they are not asked again.

## Side findings

`KA0S_KIT_CLIENT=forever lua tests/perf.lua` is over its byte ceiling on five scenarios. All five were over before this step's work
(measured at `b56ef528`), and none of them moved. No time budget is near its limit, and Retail is over on none.

| Scenario | Bytes | Ceiling |
|---|---|---|
| previewWindowFirstOpen | 420050 | 417700 |
| previewStart | 342906 | 334600 |
| generalPageFirstOpen | 639637 | 637600 |
| groupsEditPreviewStart | 110772 | 107600 |
| reportPreviewList | 116610, with 52 API calls and 51 lines | 114100, 51 and 50 |

They belong to the step that owns the test battery.
