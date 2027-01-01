# Debug — Ka0s Quick Comms

The console is LibKa0s-DebugLog's, built from the descriptor in `core/DebugLogSetup.lua`. The
logging flag is `NS.State.debug`: session-only, default off, never saved, independent of the window.

`NS.Debug` drops a line with logging off, but its arguments are built before it is called. So a call
passes plain values, never text it made: no `tostring`, `format`, join or `..` in the call (the sink
stringifies each value safely). A line that needs a joined list or a longer read tests
`NS.DebugEnabled()` first and builds nothing with logging off (review F-004, DC-1): a press's line and
the Thank click's trail (`modules/SendEngine.lua`), the thank verdict (`modules/AutoThank.lua`), the
armed Thank macro, what each pad and dial shows, and a dial's ring. `tests/test_debug_trace.lua` holds
both: it reads every call, and plays a session with logging off.

## Commands

| Command | What it does |
|---|---|
| `/qc debug` | open or close the console window; logging is untouched |
| `/qc debug on` / `off` | turn logging on or off for this session |
| `/qc diagnostics` | write the diagnostics report to the console |
| `/qc debug diagnostics` | the same report; `diagnostics` is tested first |

No other name runs the report: there is no `diag`, `dump` or other alias.

## Reports: chat or console (AD-79-QC, LibKa0s#79)

The owner's ruling of 2026-11-08. A **report**, a multi-line read-out the player asks for to inspect or
share, is written to this console through LibKa0s's `D:Report` (`settings/SlashVerbs.lua` `V.Answer`):

| Verb | Tag | Header |
|---|---|---|
| `/qc why` | `Why` | `/qc why` |
| `/qc check <id>` | `Check` | `/qc check <id>` |
| `/qc probe`, `/qc probe ids` | `Probe` | `/qc probe`, `/qc probe ids` |
| `/qc preview list` | `Preview` | `/qc preview list` |

A report is written through the console's ungated append, so it lands whether or not logging is on, and
it never turns logging on. A hidden console is shown, and chat gets exactly one line,
`<verb>: N lines written to the debug console. Use Copy to share it.`, N counting the header. **Copy**
is plain text. One line is not a report: an acknowledgment, a short answer, a refusal or a usage line
is said in chat and writes nothing (`probe clear`, a gone id, the combat refusal, a one-line `check`
verdict, `preview off`). `help` and the reserved `list` stay in chat. Without LibKa0s the stub in
`core/DebugLogSetup.lua` prints a report's lines in chat with no pointer. The diagnostics report below
is the library's own and is unchanged.

## The diagnostics report (debug-logging-§14)

Both forms run the same report, also reachable from the console's orange **Diagnostics** link. It
runs while the addon is disabled, **turns debug logging on for the session** before it writes when
it is off, **appends** after whatever the console already holds and never clears it, and stays under
the library's cap (a `truncated` line says when it was reached). The library writes the markers, the
identity header (client build, locale, the debug flag, both combat reads, the running LibKa0s minors,
the `[Init]` line) and wraps each section in its own `pcall`.

The addon's sections (`modules/Diagnostics.lua`), in order:

| Section | What it reports |
|---|---|
| `identity` | schema stored and in code, the profile, `enabled`, whether stood down, the latch's holds |
| `settings` | every setting that differs from its default, and `enabled` always; member rows are left out (the `library` section counts the members) |
| `registration` | the declared feature events, whether they are registered, the events the client refused |
| `integrations` | the launcher's registration and button; the skin (`skin: source= skin= ellesmereui: ok= painted= refused= failing=`): the applied source and skin, and the EllesmereUI gate as LibKa0s-Skin-1.0's `GetEUIStatus` reads it: whether the EllesmereUI source may be chosen, whether EllesmereUI paints this addon, the latched reason it does not, and the first of its four conditions that fails (`eui`, `master`, `own`, `facade`), else `none` |
| `situation` | the snapshot: content, instance, difficulty, key level, group, leadership, class, spec, role, combat, where the role came from (`roleSource`, `roleDetail`) and this character's Role pick (`override=`, `auto` for Automatic), and the active lockdown reasons |
| `restrictions` | the restriction state: every reason in effect (Map included), the reason the lockdown chip names, `canSendChat`, and the combat flag as Restrictions reads it (the `PLAYER_REGEN` edge first) |
| `library` | the counts (callouts, groups, pads, dials), `nextId`, `seeded`, and the ids of the active groups under the current situation |
| `surfaces` | the pads built, whether test mode is on, the previewed situation (`previewAs`, or `off`), whether the Preview as window is up (`previewWindow=shown` or `hidden`), the group the Groups page is previewing (`editPreview`, or `off`), the stepped rebuild (`rebuild run=`: `filed` while a run is waiting or `idle`, then the last run's steps, its largest step in ms, the steps over budget and the runs so far, QC-PL-1), whether this character's pads are hidden (`padsHidden=`), the pads closed with their X (`closed with their X (this character)`, AF-STRIP-QC), per pad its ordered active groups, its stale hint, its lockdown chip, whether it shows and why not (`visibility=hidden: closed with its X shown=false`), and per pad its button line (`button shine=`: the Buttons tab's Shine look and strength) (the pads; the dials have their own section) |
| `dials` | each built dial: its id, header (`QuickCommsDial<n>`), key, ring count, the ring it opens on, whether it is open, its ordered active groups, its stale hint and its lockdown chip; the ring on screen (`shown=`, or `closed`); its look (`look`: mode, slices, radius, icon offset, open at; `slices`: slice gap, pointer show, size and offset, slice labels show, size and offset, tooltip side and offset, shine look and strength; `paging`: offset, arrow size and gap, dot size, pill width, dot gap, whether the indicator background shows, its padding, dot border; `hub`: style, size, circle size, line width, border size, and whether group labels show); and one line per ring of its plan (title, page of pages, wedge count, start, item count, and the rings its hub, previous and next lead to) |
| `bindings` | each Open Comms Dial entry and Toggle Comms Pads: the key WoW binds to it (or `none`) and the command (`G -> CLICK QuickCommsDial1:Toggle`) |
| `send` | the send buttons and how many are armed, each armed one with its pad or dial, callout and escaped line; per pad and dial the callouts that cannot be sent, counted by reason (`p1 cannot send: solo 6, tooLong 2`); the combat-end queue's pending keys; the guard (window, last press, time remaining); the callout cooldown (`Cooldown`: the *Callout cooldown* default, whether the restricted snippet keeps time, `restrictedClock=`, and each callout still cooling down with its seconds left, QC-3); the echo tracker's counts (pending, sent, dropped, unknown sender, ignored) |
| `thank` | auto-thank: whether it listens here and why not, the shortest buff and the interval in force, the buffs known, whether a read is held and why, the toasts waiting; and the buffs turned down since login, counted by reason (`short 2, inGroup 14`) |
| `timing` | the library's open-timer counts (`NS.TimeOpen`, LibKa0s-DebugLog's timing section): each timed window open and transition, with its first, last and largest ms |

The report reads state only: it calls no client API that changes anything, takes no hold, starts no
timer and registers no event. It reads no chat and no other addon's data.

## Tags

`Set` (one line per setting written at the seam, one per bulk reset), `Profile`, `Init` (the session
summary, held until logging is turned on), `Migrate`, and the phase 1 feature tags: `Situation`
(each snapshot change, with the cause), `RES` (each restriction change), `Library` (each act on the
registry: a callout, group, pad or dial created, copied, moved or deleted, a group put on or taken off a
surface, a callout's other wordings, Restore and the `Prepare` summary; a stored field is `[Set]`'s alone), and phase 2's: `Send` (a button, arm or disarm refused in combat),
`Guard` (a press inside the guard window), `Send` also logs each press: the callout, the pad or dial and where it goes (`press c561 on p1 -> PARTY`), then what keeps it from landing (`locked (lockdown)`, `no target`, `previewed, nothing sent`) or `nothing to send (solo)`, `Echo` (a press confirmed `sent` or reported `dropped`),
`Queue` (an entry queued or replaced, the drain and how many failed, each failure's
error, a drop, the held stand-down) and `Pad` (a pad
built or moved, a rebuild run or held for combat, test mode on or off, and after each rebuild what
every pad shows, when that changed; whether a pad shows and why not, on change; test mode, a preview or a
fold refused in combat), and phase 4's: `Dial` (a dial header built, an attribute or header write refused in
combat; since 2026-10-21 also a dial applied at its place (ring count, the ring it opens on, slices,
radius) or released, each open and close, each ring the snippets show (an open, a group wedge, a page
turn), and after each rebuild what every dial shows, when that changed), `Pads` (`/qc toggle` and the Toggle Comms Pads
key hiding or showing the pads, 2026-10-21: no chat line any more) and `Bind` (the diagnostics report's
bindings section; the Dial page no longer sets a key, since the dial rework of 2026-10-21), and auto-thank's `Thank` (#19: a toast's Thank button armed,
its press, a toast move refused; since DC-2 one line per new buff from another player, `<name>, spell <id>:
toast offered` or `no toast (<why>)`, a group member's once per member and spell; `listening: yes` or
`no (<why>)` on change; and `buffs held: <why>` when a read outside combat fails, then `held buffs
read:` when it is caught up). Your own buffs, a pet's or creature's and debuffs write nothing. The addon also writes `Cfg`, one line per distinct error a settings control or the callout editor raised.
The libraries add their own: `Cmd`, `Cfg`, `Launcher`,
`Lifecycle`, `Perf`. The design's `Resolver` and `Bake` tags (spec §16) are not used: the resolve
and the bake run inside a rebuild, which `Pad` logs.

## Not traced on purpose

The owner's yes of 2026-12-31 (DC-13, `docs/debug-coverage/2026-12-31/`). These write no debug line, and a
check does not ask for one again:

- **Chat lines while no press waits for its echo** (`NS.addon.OnSendEcho`). A line per chat message would bury the
  rest; the report's `Echo` line counts them.
- **An aura change with no new buff** (`AT.OnAura`). It comes many times a second, and nothing is decided.
- **The callout editor closing, or refusing Save.** The editor shows the reason beside the box, and
  opening it writes a `[TIMING]` line.
- **The first-run skin picker and the update notice.** Both are on screen, and the picked skin writes
  `[Set]`.
- **`/qc probe clear`.** It answers in chat.
