# 02 — Candidates (LibKa0s v1.132.0 -> v1.133.0)

Sources: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` (4 commits), the tag's `CHANGELOG.md` block v1.133.0 (LK-139) and `docs/api/DebugLog/version-24.17.2.6-docs.md`.

## A. Reached this addon on the re-vendor alone (delivered, not offered)

| Item | Evidence | Effect here |
|---|---|---|
| DebugLogWindow 6: the debug console's stock minimize mark and fold (LK-139, LibKa0s#139, ruling D9) | CHANGELOG v1.133.0, *The debug console folds to its title bar* | `/qc debug`'s console carries the mark inward of settings and folds to its title bar for the session. Nothing to adopt; no suite here pins the title-bar order, offsets, minimum width or the minor. |

## B. Host change required

None from this tag. The rollout's per-addon adoption (WidgetsHeader 5 `spec.minimize` / `W.Fold`, already in the payload since v1.132.0) is the run's item MIN-QC, decided by the owner's ruling D1 (B) and done in its own commits.

## C. Whole-module adoption

None.

## Blockers

None (`01_DELTA.md` 3g).
