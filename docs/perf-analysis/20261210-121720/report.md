# Capture — 20261210-121720

What the client printed, copied out of the debug console after `/qc perf finish`. The report, the
run log and the dump line are unedited. The JSON record the summary was built from is beside it in
[`dump.json`](dump.json).

## The report

The report carries no `(buckets nest: …)` footer: the one bucket that fired declares no parent, so
there was no nesting to describe.

```
12:17:20 | [Perf] capture: 2026-12-10 12:15  (QuickComms, schema 2, v1.0.0)
12:17:20 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:17:20 | [Perf] where:     Desolace — Sargeron
12:17:20 | [Perf] group:     solo
12:17:20 | [Perf] active:       39.2s    5097 frames   130.1 fps    7.69 ms/frame
12:17:20 | [Perf] suspended:    33.6s    6643 frames   197.4 fps    5.06 ms/frame
12:17:20 | [Perf] delta:                                                   +2.62 ms/frame
12:17:20 | [Perf]
12:17:20 | [Perf] bucket            calls   total ms       ms/s    max ms
12:17:20 | [Perf] situationRefresh        4       1.09      0.028     0.406
```

## The run log

The capture's provenance (`performance-§7`): both arms combat-gated, arm B genuinely suspended, no
`/reload` between them. Kept with the client's own `HH:MM:SS | [Tag]` prefixes. Every line of the run
is a `[Perf]` line; debug logging was off until after the report.

```
12:15:19 | [Perf] run started — 2026-12-10 12:15
12:15:19 | [Perf] who:       Traxex-, level 48 Hunter Hunter
12:15:19 | [Perf] where:     Desolace — Sargeron
12:15:19 | [Perf] group:     solo
12:15:19 | [Perf] perf run STARTED — 2026-12-10 12:15
12:15:31 | [Perf] experiment A armed (addon active) — waiting for combat
12:15:38 | [Perf] Experiment A RECORDING — combat started
12:16:17 | [Perf] Experiment A ENDED — 39.2s, 5097 frames, 130.1 fps
12:16:35 | [Perf] addon SUSPENDED — inert
12:16:35 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
12:16:37 | [Perf] Experiment B RECORDING — combat started
12:17:11 | [Perf] Experiment B ENDED — 33.6s, 6643 frames, 197.4 fps
12:17:19 | [Perf] run finished — A 39.2s / 5097 frames, B 33.6s / 6643 frames
12:17:19 | [Perf] addon RESUMED — events and frames restored
12:17:19 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
12:17:20 | [Perf] {"addon":"QuickComms","buckets":{"situationRefresh":{"calls":4,"maxMs":0.4061,"totalMs":1.0861}},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"Sargeron","zone":"Desolace"},"fps":{"active":{"avgFps":130.0620,"frames":5097,"msPerFrame":7.6886,"seconds":39.1890},"deltaMsPerFrame":2.6238,"suspended":{"avgFps":197.4380,"frames":6643,"msPerFrame":5.0649,"seconds":33.6460}},"interface":16001,"label":"2026-12-10 12:15","schema":2,"source":"ingame","timestamp":1796885240,"version":"1.0.0"}
```
