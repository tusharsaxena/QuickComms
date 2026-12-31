# Ka0s Quick Comms: debug coverage, plan (2026-12-31)

Status: awaiting rulings

13 rows wait for the owner; DC-1 to DC-6 block a release. They are saved for the pre-release check in
`docs/pre-release-checklist/attempt.json`, under the same ids.

## The ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Situation.lua:refresh` | | | | |
| DC-2 | `DEBUG:missing:modules/AutoThank.lua:consider` | | | | |
| DC-3 | `DEBUG:missing:modules/SendEngine.lua:press` | | | | |
| DC-4 | `DEBUG:missing:modules/Pad.lua:finishApply` | | | | |
| DC-5 | `DEBUG:missing:modules/SendEngine.lua:Drain` | | | | |
| DC-6 | `DEBUG:missing:core/QuickComms.lua:OnProfileDeleted` | | | | |
| DC-7 | `DEBUG:missing:modules/Library.lua:announce` | | | | |
| DC-8 | `DEBUG:missing:modules/Preview.lua:SetTestMode` | | | | |
| DC-9 | `DEBUG:missing:diagnostics:send` | | | | |
| DC-10 | `DEBUG:missing:diagnostics:thank` | | | | |
| DC-11 | `DEBUG:missing:settings/CalloutPopup.lua:refresh` | | | | |
| DC-12 | `DEBUG:noise:modules/Surfaces.lua:finish` | | | | |
| DC-13 | `DEBUG:missing:docs/debug.md:not-traced` | | | | |
