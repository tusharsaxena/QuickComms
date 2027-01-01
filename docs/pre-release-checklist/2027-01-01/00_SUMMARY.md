# Quick Comms: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0
- HEAD: 32ac6516 on feat/2026-12-30-pre-release
- Last tag: 2.2.0-release (2026-12-26), 84 commits since

Verdict: blocked by B4 (commit gate not run at HEAD), B13 and B18

Proposed version: 2.3.0 (minor, set by 099fd641 and four settings commits); the owner confirms it.

Next: releasing-§4 step 1: run `/dev-copilot:wow-pre-release` again. Its steps repeat the debug check (B18), correct one line count (B13) and run the commit gate (B4).

Blockers: 11 passed / 2 blocking, 1 of them waived (B11) / 2 owed / 1 n/a / 2 not evaluated.
Warnings raised: 4 (W1, W2, W3, W6); W4, W5 and W7 passed.
