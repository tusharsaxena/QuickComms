# Settings review: findings

Rules are cited as `file-§N` of the Ka0s WoW Addon Standard v2.154.0. A repeated label is told apart by its path.

## Coverage now

| | Last bundle | Now |
|---|---|---|
| Schema rows, each client | 334 | 334 |
| Gaps worth a setting | 0 | 0 |
| Elements and knobs kept fixed by the 2026-12-31 ruling | 19 | 19 |
| Elements and knobs neither covered nor registered | 1 | 1, the four dials with a key, which GitHub issue #9 covers |

## Missing (SC)

None. The commits since the last inventory drew nothing new that a player cannot change.

## Misplaced (SL)

None new. The one-row sections stay: the owner answered *leave* on 2026-12-31 (`SETTINGS:move:Pad/Header`), and the evidence has not changed. Nothing is over the ceilings of options-ui-§34.

## Badly worded (SR)

None new. Every label, tooltip, range and default reads as in the last bundle. "Play a sound when a callout is sent." still holds: a preview click now plays it only when that callout would send.

## Upstream items

None new. The composed rows that go gray without saying why (UP-3) were approved on 2026-12-31 and are the main session's to report on LibKa0s.

## Side findings

- The page Defaults tooltips on Pad, Dial and Auto-thank are not in the glossary's "Restore every ... setting on this profile to its default" form. Unchanged since the last bundle.
- Two more raids in the *Preview as* list cost more than five offline budgets allow on Forever (`tests/perf.lua`), since `b56ef528`. No time budget is over and no setting is involved. Saved as the question `PERF:tests/perf.lua:forever-raids`.

| Scenario | Before the raids | Now | Ceiling |
|---|---|---|---|
| `previewWindowFirstOpen`, bytes | 412992 | 420050 | 417700 |
| `previewStart`, bytes | 329608 | 342906 | 334600 |
| `generalPageFirstOpen`, bytes | 635651 | 639637 | 637600 |
| `groupsEditPreviewStart`, bytes | 107074 | 110772 | 107600 |
| `reportPreviewList`, bytes | 112136 | 116610 | 114100 |
| `reportPreviewList`, API calls | 50 | 52 | 51 |
| `reportPreviewList`, lines | 49 | 51 | 50 |

## Taste notes

- *Lines* and *Sparkles* are counts, *Mute* could be *Mute toasts from*, and *M+* is short for a new player. Unchanged.

## For another part

None. No row was found that does nothing or that raises an error.

## Carried forward

- Sparkle speed's steps miss its default of 0.125 (`SETTINGS:words:Pad/Icons:sparkle-speed`, SR-1 of the last bundle). The owner answered *leave* on 2027-01-01: the difference cannot be seen, and Defaults restores it. `defaults/Icons.lua:48` has not changed, so it is not asked again.
- What `docs/settings/2026-12-30/02_FINDINGS.md` carried forward still stands: the page names, *Unlock all pads*, *Button style*, *Tooltip* last on Text and *Ring map* were ruled earlier, and GitHub issues #5, #7, #9 and #12 stay in the tracker.
