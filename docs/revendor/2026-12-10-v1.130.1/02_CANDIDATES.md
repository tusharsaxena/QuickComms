# 02 — Candidates (LibKa0s v1.130.0 -> v1.130.1)

Sources, in the command's order: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (3 commits), the tag's `CHANGELOG.md` block v1.130.1 (*The runner reads perf rows wider than five columns*, and its *What a consumer owes*), and the `Since` markers of every major whose minor moved. No major's minor moved (`01_DELTA.md` 3c), so there is no payload API document to diff; the one document that moved is `docs/api/testkit/version-74-docs.md`.

## A. Reached this addon on the re-vendor alone (delivered, not offered)

| Item | Evidence | Effect here |
|---|---|---|
| Kit revision 74: the runner's perf suite counts and tables scenario rows wider than five columns | `version-74-docs.md`, *What changed*, the predicate table; CHANGELOG v1.130.1, first bullet | None measurable. `tests/perf.lua:275` prints five columns, and "A five-column table renders byte for byte as it did through revision 73", so the next automated-tests record's scenario count (7) and Perf table read as before. |

## B. Host change required

None. Revision 74 adds no public member, no kit suite and no file (`version-74-docs.md`: "no public member moves"), and the payload under `libs/LibKa0s/` is unchanged.

## C. Whole-module adoption

None new. The tag adds no major. The majors in the payload this addon does not look up (Callout, WaypointArrow and the rest) were declined at earlier re-vendors (`docs/revendor/2026-12-09-v1.130.0/03_DECISIONS.md`), and nothing in this range changes their premise.

## Blockers

None (`01_DELTA.md` 3g).
