# Settings review: proposal

## Target panel

Pages, tabs, sections and their order stay as they are. No row is added or moved.

## Decisions

### D-1. Sparkle size becomes Sparkle scale (SR-1)

`SETTINGS:words:Pad/Icons:sparkle-scale`. Recommendation: **yes**.

The label becomes *Sparkle scale* and the tooltip "Scales the sparkles. Default: 1. Needs Show glow." on both Icons tabs. The path, the default and the range stay, so there is no migration. The cost is a locale key and two test lines.

### D-2. Library words (UP-3)

`SETTINGS:words:LibKa0s/dependent tails`. Recommendation: **yes**, report it on LibKa0s. No file in this repo changes.

## Standards check

| Rule | Result after the change |
|---|---|
| options-ui-§21, §22, §32, §33 | Met by every row this addon writes. UP-1 to UP-3 are the library's |
| options-ui-§27 | Every element is a setting, a token, a library row or a register row |
| options-ui-§34, §35 | 6 sections and 11 rows at most, and the longest label is 40 characters |

No change deviates from the standard.
