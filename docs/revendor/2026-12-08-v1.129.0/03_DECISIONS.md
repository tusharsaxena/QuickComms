# 03 — Decisions (LibKa0s v1.124.1 -> v1.129.0)

Decided by the sweep, not by interview: the mandated adoptions come from Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6 and `plan-data/items.tsv` (QCS-15, RV-QuickComms); the rest follow the run lead's standing rule (adopt a clear win that retires host code or a deviation, carries no regression and is testable headlessly). By the owner's ruling a decline is **not** a GitHub issue: each is a row in `plan-data/declines/QuickComms.md`, collated into the run's `DECLINES.md`.

| # | Decision | Source | Record |
|---|---|---|---|
| B1 | adopt | items.tsv QCS-15 (LIB-QCS-15), mandated | commit `7d61135` |
| B2 | adopt | 01_SPEC.md §6 (SkinNoticeArm where `NOTICE_RETRY` exists), mandated | commit `d2f346b` |
| B3 | adopt | 01_SPEC.md §6 (the #127 sites), mandated | commit `fa0e8f6` |
| B4 | adopt | lead's rule: retires the hand-set `ctx.lastGroup`, same pixels | commit `7ccc07d` |
| B5 | decline | lead's rule | DECLINES row (CorePixel / Footer `pixelStopAt`) |
| B6 | decline | lead's rule; the M3 hand-off (other place hosts owe nothing) | DECLINES row (`place.width`) |
| B7 | decline | lead's rule | DECLINES row (`isPerfHeld`) |
| B8 | decline | not applicable | DECLINES row (Sim `onShown` / `close`) |
| B9 | decline | not applicable | DECLINES row (`unchangedSuffix`) |
| B10 | decline | lead's rule | DECLINES row (`Skin.Escape`) |
| B11 | decline | lead's rule | DECLINES row (function tooltip) |
| B12 | decline | not applicable | DECLINES row (`CreateMediaPicker`) |
| B13 | decline | lead's rule | DECLINES row (`fileIdOnly`, `onPickerOpen`/`onPickerClose`) |
| B14 | decline | lead's rule | DECLINES row (header rest tint) |
| B15 | decline | lead's rule | DECLINES row (kit `afterSuite`) |
| C1 | decline | lead's rule | DECLINES row (Export) |
| C2 | decline | lead's rule | DECLINES row (Recipes) |
