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

| Id | Row | What | Fix |
|---|---|---|---|
| SR-1 | Sparkle speed (`pad.icon.autocastFrequency`, `dial.icon.autocastFrequency`, `defaults/Icons.lua:48`) | The default is 0.125, but the slider moves in steps of 0.05. After a move, dragging lands on 0.1 or 0.15 and never on the default again; the page's Defaults still restores it. The tooltip rounds it to 0.12 (options-ui-§32, the step) | A step of 0.025, which lands on 0.125 and on every value stored today |

Every other number's default lies on its slider's steps. No settings page has a save box, a Save button on a text row or a tooltip that names one (options-ui-§36).

## Upstream items

- UP-3 of the last bundle, the composed rows that go gray without saying why, was approved. The main session reports it on LibKa0s. Unchanged in v1.152.0.

## Side findings

- The page Defaults tooltips on Pad, Dial and Auto-thank are not in the glossary's "Restore every ... setting on this profile to its default" form. Unchanged since the last bundle.

## Taste notes

- *Lines* and *Sparkles* are counts, *Mute* could be *Mute toasts from*, and *M+* is short for a new player. Unchanged.

## For another part

None. No row was found that does nothing or that raises an error.

## Carried forward

- What `docs/settings/2026-12-30/02_FINDINGS.md` carried forward still stands: the page names, *Unlock all pads*, *Button style*, *Tooltip* last on Text and *Ring map* were ruled earlier, and GitHub issues #5, #7, #9 and #12 stay in the tracker.
