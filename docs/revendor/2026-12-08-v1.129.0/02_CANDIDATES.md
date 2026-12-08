# 02 — Candidates (LibKa0s v1.124.1 -> v1.129.0)

Item RV-QuickComms of the 2026-12-08 collection sweep. Sources, in the command's order: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits), the tag's `CHANGELOG.md` blocks v1.125.0 to v1.129.0 (each section's *What a consumer owes*), and the moved majors' `docs/api/<Major>/` documents. The sweep's spec (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6) pre-decides the mandated ones; `03_DECISIONS.md` records each with that source.

## A. Reached the addon on the re-vendor alone (delivered, not offered)

- **Secret-safe number readers** (LKA-25): Toast `positive`, Core `MakeResizable`'s `readSize`, WidgetsDragHandle `dhNumber` take the fallback for a secret number where they raised. This addon reaches all three (the thank toast, the resize grip, the pad and dial drag strips). CHANGELOG.md:187-195.
- **IconBrowser peel** (ISS-LK128): `IB.Resolve`, `IB.Lease`, `IB.FALLBACK_ICON` move to `IconBrowserLease.lua` unchanged; the harness loads `LibKa0s.xml`, so no hand list moved. CHANGELOG.md:47-53.
- **LKA-7 receivers**: fourteen majors name their unread receiver `_`; colon calls land as before. CHANGELOG.md:19-24.
- **Kit revision 72**: a cheaper `M.__fire` and the `hooksecurefunc`/`HookScript` recorder (`M.__hooks`, `M.__fireHooks`), used by QCS-15's case below. CHANGELOG.md:65-70.

## B. Host change required (candidates)

| # | Surface | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | IconBrowser minor 4: the pool-safe swatch picker (no host `trackPicker`) (LIB-QCS-15) | CHANGELOG.md:113-119 | `settings/IconBrowser.lua`, `settings/Editors.lua` | replaces host code | Adopt (mandated: QCS-15) |
| B2 | Options `O.SkinNoticeArm(spec, store, opts)` (LIB-PCS-25) | CHANGELOG.md:107-111 | `core/SkinSetup.lua` | replaces host code | Adopt (mandated: `NOTICE_RETRY` present) |
| B3 | Options `O.TextRow(ctx, text, { gapBelow = true })` (ISS-LK127) | CHANGELOG.md:86-92; `inputs/issue-LK-127.md` Tier A | `settings/Dials.lua`, `settings/Pads.lua`, `settings/Groups.lua`, `settings/Groups_When.lua` | additive (8 px gaps), one hand spacer deleted | Adopt (mandated: the #127 sites) |
| B4 | Options `O.Section(ctx, label, { gapAbove = true })` (ISS-LK127) | CHANGELOG.md:86-92 | `settings/CalloutPopup.lua` | replaces a hand-set `ctx.lastGroup` | Adopt: retires host writes to library state, same pixels |
| B5 | Core `PixelStop` / Footer `pixelStopAt` (ISS-LK132) | CHANGELOG.md:72-77 | none | additive | Decline: no frame under a non-owned parent |
| B6 | WidgetsDragPlace `place.width` (ISS-LK131) | CHANGELOG.md:79-84 | `modules/Pad.lua` | additive | Decline: plain geometry, no workaround |
| B7 | Slash descriptor `isPerfHeld` (LIB-ABT-6, LIB-PCS-10) | CHANGELOG.md:121-125 | `settings/Slash.lua` | behavior change | Decline: per-feature refusal shared with keys and launcher |
| B8 | Sim `panel.onShown`, `panel.close = false` (LIB-ABT-13, LIB-RNG-3) | CHANGELOG.md:127-138 | none | n/a | Decline: no Sim instance |
| B9 | DebugLog `unchangedSuffix` (LIB-CM-17) | CHANGELOG.md:140-144 | none | n/a | Decline: nothing counted by hand |
| B10 | Skin `Escape(token, text, owner)` (LIB-TC-35) | CHANGELOG.md:152-156 | `core/SkinSetup.lua` | replaces host code | Decline: panel-scoped, different shape |
| B11 | A row's `tooltip` as `fun(): string?` (ISS-LK133) | CHANGELOG.md:94-99 | none | additive | Decline: no state-reading tooltip |
| B12 | `lib.CreateMediaPicker` (LIB-LKST-17) | CHANGELOG.md:101-105 | none | n/a | Decline: no host picker |
| B13 | IconBrowser `req.fileIdOnly`, `onPickerOpen`/`onPickerClose` (LIB-ORB-17) | CHANGELOG.md:113-119 | none | additive | Decline: every stored icon may be a glyph; no owner tracking needed after B1 |
| B14 | WidgetsHeader minor 4 rest tint (v1.126.0) | CHANGELOG.md:292-294 | none | additive | Decline: no hand tint |
| B15 | Kit revision 71 `Kit.run{ afterSuite = fn }` | CHANGELOG.md:236-238 | none | test-only | Decline: no per-suite state |

## C. Whole-module adoption

| # | Major | Recorded reason | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new, ISS-LK122) | none recorded | Decline: no table view to export |
| C2 | `LibKa0s-Recipes-1.0` (new, v1.127.0) | none recorded | Decline: no profession data |

The majors already in the payload before this range that the addon does not look up (TooltipBlock, ForeverDB, Verdict, Feed, Callout, Charts, WaypointArrow) carry their earlier bundles' standing; this range moves no premise for them.
