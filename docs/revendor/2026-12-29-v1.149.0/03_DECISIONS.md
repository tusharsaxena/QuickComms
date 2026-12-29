# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| Verdict `debugEnabled` | Not used here: no verdict host |
| Charts `valueW` | Not used here: no charts |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:134` builds it, `settings/Slash.lua:426` toggles it (`/qc debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`), and the icon browser's link window (`settings/IconBrowser.lua:53`) |
| `export` | no | No lookup of `LibKa0s-Export-1.0` in `core`, `modules` or `settings` |
| `simulator` | no | `LibKa0s-Sim-1.0` is read for sample names alone (`modules/Preview.lua:480`, `modules/AutoThank_Toast.lua:350`); no session and no step panel |
| `performance` | yes | `core/PerfSetup.lua:49` builds it, `settings/Slash.lua:431` opens it (`/qc perf`) |
| `icon` | yes | `settings/IconBrowser.lua:66` leases it, `settings/Editors.lua:362` opens it (Choose icon...) |
| `skinPicker` | yes | `core/SkinSetup.lua:658` (`/qc skin`), and the first run |

`masterScale = true`: Master controls compose a row labelled "Master scale" (path `scale`), read from the running schema.
