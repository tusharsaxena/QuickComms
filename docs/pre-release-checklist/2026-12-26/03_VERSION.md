# Quick Comms: version proposal, 2026-12-26

- Base: 2.1.0 (QuickComms.toc `## Version:` at 2.1.0-release)
- Proposed: **2.1.1, patch**. The owner confirms it.

## Level read from the commits (releasing-§3)

The helper proposed minor, set by one commit:

| Commit | Helper's level | Reason | Read from the diff |
|---|---|---|---|
| 7220fba | minor | "reads as something new a player can use" | **lowered to none/patch**: README.md only, the Usage section restructured into sub-sections. It adds no feature, setting or verb. |

The rest are patch or none. The commits that set patch include 1ad3663 (TS3-1 + TS3-2: a mode ended at the combat
edge draws the live surfaces before lockdown, a fix), 912006cf, edd3db10 and ba04f066 (perf: stepped rebuild, Groups
page drawing), 6cb894ba (skin picker after combat), 309c34de (window titles wording), da057911 (icon crop 0.08),
3c82a478 (pooled editor lists), the review fixes (0b6ab937, ed060100, c960f8c5) and the LibKa0s re-vendors v1.137.0
to v1.142.0. c957da8 (README names `/qc config` and `/qc profile`) and a09913b (Documentation map) are docs only; 1ec5b6f
(complexity refactor, no behaviour change) is patch.

Checked against the diffs:
- `git diff 2.1.0-release..HEAD -- defaults/` changes comments only: no default key added or removed. `proposal.flags` is empty.
- No slash verb was added or removed in settings/Slash.lua. The only locale change is a tooltip's wording (0.07 to 0.08).
- Quick Comms registers no CalloutSettings rows, so LibKa0s v1.142.0's new Callout rows give a player no new setting.

Nothing in the range is new for a player to use, and nothing breaks, so the level is patch.
