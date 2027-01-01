# Settings review: findings

Rules are cited as `file-§N` of the Ka0s WoW Addon Standard v2.153.1. A repeated label is told apart by its path.

## Coverage now

| | Before (2026-12-30) | Now |
|---|---|---|
| Schema rows, each client | 326 | 334 |
| Gaps worth a setting | 9, in four groups | 0 |
| Elements and knobs kept fixed with a reason | 0 | 19 |
| Elements and knobs neither covered nor registered | 28 | 1, the four dials with a key, which GitHub issue #9 covers |

## Missing (SC)

None. The commits since the last inventory drew nothing new that a player cannot change.

## Misplaced (SL)

None new. The one-row sections (*Size* on Pad > Header and Section titles, *Page row* on Dial > Paging, *Button (rotating rays)* on both Icons tabs) stay as they are: the owner answered *leave* on 2026-12-31 (`SETTINGS:move:Pad/Header`), and the evidence has not changed. Nothing is over the ceilings of options-ui-§34.

## Words (SR)

| Id | Row | What | Fix |
|---|---|---|---|
| SR-1 | Sparkle size (`pad.icon.autocastScale`, `dial.icon.autocastScale`) | It is a multiplier, and the glossary keeps *Size* for pixels (options-ui-§33, #147) | *Sparkle scale*, "Scales the sparkles." |

Every other drawn row was read against options-ui-§21, §32 and §33. Each says its default, or is free text, an icon or a color. Each pixel or time value names its unit. Each row a switch grays says what it needs, or its *Use the skin's ...* companion does, apart from the composed ones in UP-3.

## Upstream items

| Id | What | Where |
|---|---|---|
| UP-3 | Composed rows that a switch grays do not say so. *Fade-in duration (s)* and *Fade-out duration (s)* lack "Needs Fade windows and displays." In a border block with *Show border*, the style, the thickness and *Use the skin's border* lack "Needs Show border.", and `spec.needs` cannot add it, because it would mark *Show border* too | `libs/LibKa0s/OptionsWindowTab.lua:193`, `libs/LibKa0s/OptionsCompose.lua:879` |

UP-1 and UP-2 of the last bundle were approved, and the main session reports them on LibKa0s.

## Side findings

- The page Defaults tooltips on Pad, Dial and Auto-thank are not in the glossary's "Restore every ... setting on this profile to its default" form. Unchanged since the last bundle.

## Taste notes

- *Lines* and *Sparkles* are counts, *Mute* could be *Mute toasts from*, and *M+* is short for a new player. Unchanged.

## For another part

None. No row was found that does nothing or that raises an error.

## Carried forward

- What `docs/settings/2026-12-30/02_FINDINGS.md` carried forward still stands: the page names, *Unlock all pads*, *Button style*, *Tooltip* last on Text and *Ring map* were ruled earlier, and GitHub issues #5, #7, #9 and #12 stay in the tracker.
