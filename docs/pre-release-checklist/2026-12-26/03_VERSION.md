# Quick Comms: version proposal, 2026-12-26

- Base: 2.1.0 (QuickComms.toc `## Version:` at 2.1.0-release)
- Proposed: **2.2.0**, by the owner's ruling. The owner confirmed it, and the bump (3fa012b) wrote it.

## The owner's ruling

The owner ruled on 2026-12-26, after the day's releases were pushed and synced: "for all of the addons, make them a
minor version increase - so they should all be on 2.2.0 now". Every roster addon ships as 2.2.0, Quick Comms with
them. The release made earlier today as 2.1.1 (cee4e73) was never tagged; 3fa012b re-versioned it to 2.2.0 with no
code change of its own, and the same Version History row now heads 2.2.0 (README.md:267).

## What releasing-§3 alone reads (for the record)

The helper proposed minor (2.2.0), set by one commit:

| Commit | Helper's level | Reason | Read from the diff |
|---|---|---|---|
| 7220fba | minor | "reads as something new a player can use" | **lowered to none/patch**: README.md only, the Usage section restructured into sub-sections. It adds no feature, setting or verb. |

The rest are patch or none. The commits that set patch include 1ad3663 (TS3-1 + TS3-2: a mode ended at the combat
edge draws the live surfaces before lockdown, a fix), 912006cf, edd3db10 and ba04f066 (perf: stepped rebuild, Groups
page drawing), 6cb894ba (skin picker after combat), 309c34de (window titles wording), da057911 (icon crop 0.08),
3c82a478 (pooled editor lists), the review fixes (0b6ab937, ed060100, c960f8c5) and the LibKa0s re-vendors v1.137.0
to v1.142.0. c957da8 (README names `/qc config` and `/qc profile`) and a09913b (Documentation map) are docs only;
1ec5b6f (complexity refactor, no behavior change) is patch; cee4e73 and 3fa012b are the version itself, 5645831 and
5606a16 wording and a comment.

Checked against the diffs: `git diff 2.1.0-release..HEAD -- defaults/` changes comments only, so no default key is
added or removed and `proposal.flags` is empty; no slash verb was added or removed in settings/Slash.lua; Quick Comms
registers no CalloutSettings rows, so LibKa0s v1.142.0's new Callout rows give a player no new setting.

By releasing-§3 alone the level is **patch** (2.1.1): nothing in the range is new for a player to use, and nothing
breaks. The owner's ruling sets 2.2.0 instead, a minor step: the proposal is the owner's to confirm (releasing-§4
step 3), and the owner named 2.2.0.
