# Settings review: proposal

## Target panel

Pages, tabs, sections and their order stay as they are. No row is added, moved or renamed.

## Decisions

### D-1. Sparkle speed can go back to its default (SR-1)

`SETTINGS:words:Pad/Icons:sparkle-speed`. Recommendation: **leave**. No player can tell 0.125 from 0.1 or 0.15 by eye, and Defaults restores it.

A yes sets the slider's step to 0.025 on both Icons tabs. The default, the range and every stored value stay, so there is no migration. The tooltip would still read 0.12, because the library rounds to two decimals.

## Standards check

| Rule | Result |
|---|---|
| options-ui-§21, §22, §33 | Met by every row this addon writes |
| options-ui-§32 | Met, apart from SR-1 |
| options-ui-§27 | Every element is a setting, a token, a library row or a register row, apart from the dials with a key (GitHub issue #9) |
| options-ui-§34, §35 | 6 sections and 11 rows at most, and the longest label is 40 characters |
| options-ui-§36 | Met: every text row is AceGUI's own box |

No change deviates from the standard.
