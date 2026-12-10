# 02 — Candidates (LibKa0s v1.130.1 -> v1.131.0)

Sources, in the command's order: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (7 commits), the tag's `CHANGELOG.md` block v1.131.0 (its three sections, PF-LK-01, PF-LK-02 and PF-LK-04, each with its *What a consumer owes*), and the `Since` markers of the moved majors' documents: `docs/api/Perf/version-18.1.1.14-docs.md`, `docs/api/TooltipBlock/version-3-docs.md` and `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`.

## A. Reached this addon on the re-vendor alone (delivered, not offered)

| Item | Evidence | Effect here |
|---|---|---|
| Perf 18: `P.FormatReport` prints `(no bucket fired)` under an empty bucket table's header (PF-LK-01) | CHANGELOG v1.131.0, *An empty bucket table says so*; `docs/api/Perf/version-18.1.1.14-docs.md` | A `/qc perf` capture in which no bucket fired now says so instead of ending at the header. No suite here pins an empty report's line count. |
| OptionsSkinPicker 13 / OptionsSkinPickerQueue 3: a player close settles a store whose `get` answers no skin on `Skin:DefaultSkin()` (PF-LK-04) | CHANGELOG v1.131.0, *A skin picker closed with no choice leaves the client's default skin*; the Options document, lines 24-31 | None in behavior. `NS.SkinChoice` never answers no skin (the profile default is `NS.DEFAULT_SKIN`, `defaults/Profile.lua:70`), so a first-run close already left the client default worn and stored. The library's own document: "A host whose `get` already answers `DefaultSkin()` for an empty store sees no change." Pinned by a new case in `tests/test_skin_picker.lua` (see `04_EXECUTION_PLAN.md`). |

TooltipBlock 3 (PF-LK-02) does not reach this addon: `LibKa0s-TooltipBlock-1.0` is not looked up here (`01_DELTA.md` 3e).

## B. Host change required

One surface is new: TooltipBlock's optional `NewBlock` field `perfParent`. It belongs to a major this addon does not consume, so it is not a candidate here (see C).

## C. Whole-module adoption

- **TooltipBlock** (not consumed). This addon draws no item or spell tooltip block; its tooltips are the launcher's and the panel's, through `LibKa0s-Tooltip-1.0`. The run's brief adopts nothing beyond the three library items, so it is recorded as declined in `03_DECISIONS.md`.
- The other payload majors this addon does not look up (Callout, WaypointArrow and the rest) were declined at earlier re-vendors (`docs/revendor/2026-12-09-v1.130.0/03_DECISIONS.md`); nothing in this range changes their premise.

## Blockers

None (`01_DELTA.md` 3g).
