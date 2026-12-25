# Candidates: LibKa0s v1.141.0 -> v1.142.0

- **Class A (delivered):** nothing a player sees. Toast 6 without `d.alpha` / `d.channel` draws and
  sounds exactly as Toast 5.
- **Class B (new surface, deferred):**
  - Toast 6 `d.alpha` + `SetAlpha` (an opacity row for the auto-thank toast) and `d.channel` (its alert
    sound channel, `CHANNELS` Master/SFX/Dialog): `docs/api/Toast/version-6-docs.md:20-52`. The one
    candidate this addon could adopt (`modules/AutoThank_Toast.lua` is the toast host).
  - Callout 9 (`alpha`, `tagScale`, `fade`), WaypointArrow 6 (`alpha`), Feed 6 (`layout.alpha`): not
    candidates; QuickComms does not consume those majors.
- **Class C:** none.

Deferred: the Toast opacity and sound-channel settings, to QuickComms' next settings coverage pass
(`/dev-copilot:wow-settings-coverage`). Not filed as a GitHub issue (the run's instruction).
