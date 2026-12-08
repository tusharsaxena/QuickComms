# 04 — Execution plan (LibKa0s v1.124.1 -> v1.129.0)

One commit per adopted candidate, each behind a characterization test and the full gate (`ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` green; `python3 -m pytest -q tools/seeds`; no non-vendored file over 1500 lines).

| # | Files | Characterization first | The assertion that proves it | Commit |
|---|---|---|---|---|
| B1 | `settings/IconBrowser.lua`, `settings/Editors.lua`, `tests/test_icon_browser.lua`, `tests/test_skin_tools.lua` | the browser case's picker closing with the browser, and a picker the swatch did not open left alone (green before and after) | no `M.__hooks()` row targets the swatch's pooled frame, and `Ed.TrackPicker` is nil (red before) | `7d61135` |
| B2 | `core/SkinSetup.lua`, `tests/test_skin_picker.lua`, `tests/test_surface_parity.lua` | one retry for two asks in combat; the retry's window raised and the notice recorded; a retry still in combat arming the next; QCS-3's stand-down case (all green before and after) | `O.SkinNoticeArm` made exactly once over two asks (red before) | `d2f346b` |
| B3 | `settings/Dials.lua`, `settings/Pads.lua`, `settings/Groups.lua`, `settings/Groups_When.lua`, `tests/test_flush_notes.lua` (new), `tests/run.lua` | — | `#Kit.flushNotes(scroll, nil, O.__isSpacer) == 0` on seven tabs (all red before) | `fa0e8f6` |
| B4 | `settings/CalloutPopup.lua`, `tests/test_callout_popup.lua` | the 10 px `SECTION_TOP_SPACER` right above What it sends (green before and after) | no `ctx.lastGroup =` left in `settings/CalloutPopup.lua` (red before) | `7ccc07d` |

Player-visible changes get smoke rows, `Result:` left blank: EDIT-38 (B1), SKIN-37 (B2), LAYOUT-7 (B3). B4 draws the same pixels.
