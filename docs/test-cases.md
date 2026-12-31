# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_harness.lua (11)

- harness: the addon's file list is the TOC's, Namespace first and Profiles last
- harness: every LibKa0s file comes from LibKa0s.xml, in its order
- harness: every adopted LibKa0s module is the live library, not its stub
- toc: the fixed field order, the Retail and WoW Forever Interface line, the X-Standard field and the CurseForge id
- toc: the icon is the 128x128 logo, and the file exists
- toc: OptionalDeps names only vendored libraries and the optional suites, and no hard Dependencies
- toc: the landing-page logo exists beside the launcher icon (layout-§4)
- repo: no stored copy of the context pack (documentation-§3, anti-pattern #49)
- repo: the root doc set is README, the CLAUDE stub, DEPENDENCIES and LICENSE
- repo: every authored file opens with the bootstrap and a comment naming its path
- repo: the .pkgmeta has no externals and ignores the dev-only entries

### test_locale.lua (12)

- locale: the scan reads literal L reads, field reads and definitions, and skips comments and strings
- locale: the enUS files come from the TOC, enUS.lua first and the topic files contiguous after it
- locale: only enUS.lua creates NS.L; each topic file opens on NS.L and only assigns
- locale: each topic file's TOC line is preceded by a LOAD-BEARING comment
- locale: every literal L read resolves in the loaded NS.L, raw
- locale: no key is dead (defined in an enUS file and read by no addon file)
- locale: every dynamic L read is accounted for in the allowlist
- locale: no key is defined twice, in one enUS file or across two
- locale: the TOC loads locales/enUS_Settings.lua
- locale: every enUS_Settings.lua key is read only under settings/
- locale: every enUS.lua key has a reader outside settings/
- locale: [CA-M4-4] every enUS_AutoThank.lua key is read only from modules/AutoThank*

### test_mock_secure.lua (34)

- mock: a secure button keeps its attributes and answers its name
- mock: SetAttribute in combat is refused and recorded, never applied
- mock: a secure child protects its ancestors in combat, and only them
- mock: a click acts once, on the edge the cvar names, and hooks hear both edges
- mock: the useOnKeyDown attribute wins over the cvar
- mock: a button with no macrotext sends nothing
- mock: a visibility state driver follows combat
- mock: registering a state driver in combat is refused
- mock: frames under a QuickComms-named root get regions and points of their own
- mock: a [nocombat] visibility driver shows out of combat and hides in it
- mock: a state-driver condition the mock does not model raises, never skips
- mock: a region answers IsVisible as it answers IsShown
- mock: moving, levels, movable and clamping are refused in combat on a protected frame
- mock: [phase 4] a header's _onclick runs as a snippet, and its globals persist between snippets
- mock: [phase 4] in combat a snippet may show a protected frame; insecure code may not
- mock: [phase 4] the restricted-only handle calls raise outside a snippet
- mock: [phase 4] a wrap's pre snippet can suppress a click, and its message runs the post snippet
- mock: [phase 4] a wrap after an OnClick hook raises (the client's wrap discards the hook)
- mock: [phase 4] a snippet's key binding routes a key press to a named button until it is cleared
- mock: [phase 4] override bindings are refused in combat; a press clicks the bound frame by name
- mock: [phase 4] a header's Show and Hide fire OnShow and OnHide on a change; Execute is refused in combat
- mock: [phase 4] the cursor and a frame's center are numbers a suite can set
- mock: [final 19] a header's OnShow hook runs insecure: a protected call it makes in combat is blocked
- mock: [final 2] two owners binding one key: the newest wins, and clearing it hands the key back
- mock secure: GetMousePosition reads the cursor inside a frame, nil outside
- mock secure: type click forwards to clickbutton-<button>
- mock secure: a held modifier reads <mod>- and * attributes, never the plain button form
- mock secure: a header with its mouse off still runs its _onclick from a binding and from Click
- mock: C_Ping answers enabled with no cooldown by default, and each answer is settable
- mock: CanBeRaidTarget answers true by default, and is settable
- mock: IsInRaid, leadership, assist and everyone-assistant answer false by default, and are settable
- mock: UnitExists("target") is settable and hands a secret back as is
- mock: the ping and marker slash globals are set, and removable per case
- mock: sentLines splits a sent macro on newlines, the newest by default

### test_bus.lua (2)

- bus: every spec §17 message is declared with its exact name
- bus: no two constants share a name

### test_surface_parity.lua (21)

- parity: the degraded load really is library-absent, and the live one is not
- parity: the Core seam's namespace surface survives the library's absence
- parity: the DebugLog stub carries the whole live surface
- parity: the Slash stub carries the whole live surface
- parity: the Slash stub's one library string is the library's, byte for byte
- parity: the Options helpers stub carries the whole live surface
- parity: the Schema host stub's instance carries the whole live instance surface
- parity: the Schema host stub carries the library's own members
- parity: the Launcher stub carries the whole live surface
- parity: the Lifecycle stand-in carries every member of the live latch
- parity: the Bus stand-in carries every member of the live bus
- parity: the Pool stub carries the LibKa0s-Pool-1.0 surface this addon calls
- parity: the Perf stub carries every Perf member the addon reaches
- parity: the Env seam publishes the same NS members on both paths
- parity: the Media seam publishes the same NS members on both paths
- parity: the Glow seam's stub carries the LibKa0s-Glow-1.0 surface
- parity: the Toast seam's stub carries every member of a live LibKa0s-Toast-1.0 toast
- parity: the Toast seam publishes the same NS members on both paths
- toast: the seam owns the toast and answers the library's instance, or the stub when it is absent
- glow: modules/Glow.lua names no LibCustomGlow-1.0 member; the driver is the one mapping
- glow: with LibKa0s absent the seam answers false and the button still records its style

### test_setup.lua (29)

- core: NS.Print is NS.Util.print after AceConsole's embed (architecture-§2)
- core: the printer tags every line with the cyan [QC] prefix
- core: the degraded printer says the library is missing once, then tags every line
- core: the close-button wrapper passes the addon folder as the third argument
- core: no file but the wrapper calls a close-button factory directly
- widgets: only core/WidgetsSetup.lua leases LibKa0s-Widgets-1.0 (library-stack-§7)
- widgets: the seams degrade to nil and a no-op when the library is absent
- icon crop: the Core seams are the library's live and degrade to 0.08 without it (skinning-§11)
- media: FONT_MONO is the shipped face live, and a real client font degraded
- env: the version falls back to the in-code constant when the TOC cannot be read
- bus: every catalog name is Ka0s_QuickComms_<Event>, and the copy is strict
- bus: a tracked target's registrations come down with the stand-down and back with the stand-up
- bus: a profile switch sends PROFILE_CHANGED once
- perf: every declared bucket has a bracket, and every bracket a declared bucket
- perf: [audit QC-12] every bucket key is lowerCamelCase, named for the path it times (naming-cheatsheet)
- perf: the live harness is built, and the stub answers the perf verb
- perf: the `perf` hold stands the addon down, and the verbs keep answering
- perf: the descriptor's SavedVariables global is declared in the TOC
- launcher: one object, labeled with the brand, the logo as its icon, registered on enable
- launcher: the right-click menu is Enabled, Locked, Test mode and Show window
- launcher: Show window calls the handler `/qc toggle` calls and reflects the saved flag
- launcher: Enabled calls the same handler `/qc disable` calls
- launcher: degraded, Register says once that there is no minimap button
- options: the category registers eagerly, with the General page under it
- options: the General page's first group is exactly `Master controls`
- options: the degraded load completes, and the panel says once that it is unavailable
- perf: [phase 5] a refresh notes situationRefresh, and each plan resolverResolve inside bakeSurface
- perf: [review] a refresh whose signature moves notes situationRefresh before the rebuild it publishes
- perf: [phase 5] the Comms Dial page's Preview notes neither bakeSurface nor resolverResolve

### test_database.lua (36)

- database: the defaults stamp schemaVersion 0, and the runner moves it to the code's target
- database: the target is the last step's `to`, and the steps climb in order
- database: the runner is idempotent, and a stored stamp at the target runs no step
- database: a step that raises leaves the stamp where it was
- database: a perProfile step runs once for every stored profile
- database: [phase 4] step 2 moves the generic battleground set below the per-battleground sets
- database: step 3 turns the built-in overlay into seeded groups, each in its set's place
- database: [review] step 3 puts a set the pad has not seen at the pad's end
- database: [review] step 3 lifts a stale id counter before it seeds
- database: step 3 runs once, and the profile loads without duplicates
- database: step 3 leaves a profile never prepared to Prepare, which seeds it once
- database: [review] step 3 repairs a raw profile's registry and passes over a junk surface
- database: the profile defaults carry the Master controls value, and no debug flag
- database: [B2] step 4 rewrites a pad's retired Upward growth as Right and up, once
- database: [B7] step 5 renames the dungeon set, widens its When and gives seeded callouts their glyphs, once
- database: [review] step 5 reads a When as the shipped M+ one only when M+ is its one setting
- database: [polish] step 6 colors untouched seeded icons and adds the node sets' own callouts, once
- database: [bg subgroups] step 7 seeds the new objective nodes by origin, once; step 8 drops the retired dial fields
- database: [polish] migrate: step 9 drops the retired slice border
- database: [bg subgroups] a fresh profile seeds every objective node once, and step 7 leaves it as it is
- database: [QFE-E3] step 19 adds the Emotes set to a stored profile once, after Solo, touching nothing else
- database: [QC-23] step 23 seeds Raid marks into a stored profile's library once, on no pad or dial
- database: [QC-23] a replay from 18 places Emotes after Solo and Raid marks on no surface
- database: [CA-M1-4] step 6's raw copy keeps a shipped callout's ping and marker
- database: [CA-M3-3] step 20 gives an unedited shipped callout its emote, once, and writes nothing else
- database: [CA-M3-3] step 20 leaves an edited callout alone: text, channel, emote, ping or marker
- database: [CA-M3-3] step 20: renamed or recolored still gains (F4a); no origin gains nothing
- database: [CA-M3-3] step 20 is safe on nil, empty, unseeded and damaged profiles
- database: [CA-M3-4] step 20 inserts each Heal me row once, after its predecessor, from the frozen row
- database: [CA-M3-4] step 20 part 2: appended without a predecessor; a renamed or reordered set still gains
- database: [CA-M3-4] step 20 part 2: a deleted or duplicated set gains nothing; a held row is not added twice
- database: [CA-M3-4] step 20 part 2: a stale counter whose fresh id the list holds already adds it once
- database: [CA-M3-4] step 20 part 2 skips a damaged group and a dangling or damaged list entry
- database: [CA-M3-5] the runner from 19 runs step 20 on every stored profile once
- database: [QCS-4] NS.MoveProbeStore moves global.probes into global.probe, keeps a client already there, and is idempotent
- database: [QCS-4] the runner from 21 runs step 22 once, moving the stored probes

### test_profile.lua (13)

- profile: behavior defaults match spec §5.1
- profile: collections exist; default nextId is 1, past every seeded id after boot
- profile: every behavior row resolves through the seam
- profile: the spam guard clamps to 0.6-2.0 and fallback refuses unknown values
- profile: schema version target is 15 (a dial still on the old animation defaults moved)
- profile: a switch, a copy and a reset each drop the boxes' unsaved text, before anything else
- prepare: a callout held by two groups is split into a copy
- prepare: a split copy of a seeded callout keeps no origin
- prepare: a callout held by no group is dropped
- prepare: is idempotent after a split
- profile: step 18 moves a stored Ka0s Friz Quadrata TT to Ka0s Ubuntu in every profile, Blizzard's Friz kept
- profile: [CA-M4-3] the thank defaults: on in the open world alone (R-B), an emote, no mute
- profile: [CA-M4-3] the auto-thank constants (spec §9)

### test_schema.lua (32)

- schema: every row validates against the defaults
- schema: a stored row whose path has no default is counted, not passed vacuously
- schema: the Minimap button row's backing key resolves against the global defaults
- schema: the Master controls rows are the framed canonical set, in the canonical order
- schema: Preview as sits in Master controls on the General page, after Test mode, on a line of its own
- schema: NS.Setting reads through the seam, and answers the default before the db exists
- schema: a page's rows are the rows whose page is its key
- schema: an unknown path is refused and stores nothing
- schema: the Minimap button row inverts onto LibDBIcon's own hide, with no shown key
- schema: neither reset touches the minimap button (launcher-§3)
- schema: [LG-07] the panel's Reset all is refused in combat, on the press and at Yes
- schema: [LG-07] /qc resetall's popup is not the panel's, and keeps the verb's own rule
- schema: Reset all asks first, through the confirmation popup
- schema: [audit QC-04] the global reset takes every created member back to a fresh profile, and only this one
- schema: [audit QC-01] the reset confirmation is options-ui-§12's sentence, verbatim
- schema: degraded, `enabled` is written through and still reacts
- schema: degraded, a row-less path not in the list is still refused
- schema: [fix wave] the Behavior rows that rebuild the pads resolve Settings.RebuildSurfaces when they run
- schema: [audit QC-13] the panel's color codec is written out for the stored { r, g, b, a } shape
- schema: a callout write that names no id is refused, even with callouts present
- schema: [phase 3] a fresh profile has no row off its default; the member rows are not counted
- schema: [layout guard] every stored path, default, range and choice set is as item 020 found it
- schema: [CA-M1-5] callout.ping is a string row, none by default, with none and the four types
- schema: [CA-M1-5] callout.marker is a number row, none by default, with none, Clear mark and 1 to 8 drawn as their icons
- schema: [CA-M1-5] the seam sets and clears a ping and a marker, and neither row is reset-exempt
- schema: [CA-M1-5] callout.emote is reworded: an emote is one of a callout's actions
- schema: [CA-M4-13] every thank.* row's default is NS.C.PROFILE.thank's, on the Auto-thank page
- schema: [CA-M4-13] /qc set thank.send line works, and a send kind it does not know is refused
- schema: [CA-M4-13] the toast's position is reset-exempt: a page's Defaults keeps it, a named reset clears it
- schema: [CA-M4-13] every thank.* write re-runs AT.Rewire, the only wire
- schema: [CA-M4-13] switching auto-thank off through the seam takes the frame's UNIT_AURA down
- schema: [QCS-5] each dimmed color row's disabledIf is its own feature's switch, and no other color row is dimmed

### test_slash.lua (22)

- slash: NS.COMMANDS is positional triples, every reserved verb present
- slash: `diagnostics` has no alias of any kind (debug-logging-§14)
- slash: both chat commands are registered through AceConsole, and both dispatch
- slash: the bare command opens the settings panel
- slash: enable and disable write `enabled` through the seam and move the latch
- slash: `perf` is the addon's verb and prints the harness's lines
- slash: `reset` with no path explains itself rather than resetting everything
- slash: `debug on` turns logging on without opening the console
- slash: degraded, enable and disable still work and the CLI names the missing library
- slash: [audit QC-17] degraded, a help row is `/qc verb  desc`, plain, with no em dash or color
- slash: [audit QC-05] degraded, `debug on`/`off` flip the flag and ack, and `debug diagnostics` routes
- slash: [phase 3] `why` prints each built pad and why its groups show
- slash: [phase 4] `why` covers the dials too
- slash: [final 16] `why` with nothing built speaks of pads and dials
- slash: a callout's rows take its id after the path; with none the write is refused and names the form
- slash: [final 9] test and preview's help, and the Preview as row, speak of the dials too
- slash: [toggle] the flag is off on a fresh addon and the pads show
- slash: [toggle] `toggle` hides every pad, a second `toggle` shows them again
- slash: [toggle] test mode shows the pads even while they are hidden
- slash: [toggle] in combat the flag flips and the driver waits for combat to end
- slash: [toggle] the hidden state is this character's: a /reload or the next login restores it
- slash: [characterization] PreviewLines' every branch: refused starts, a repeat, list's header, off with nothing on

### test_disabled.lua (28)

- disabled 1: enabled, the addon registers exactly the events it declares
- disabled 2: through /qc disable, nothing is registered, heard or scheduled
- disabled 2: through the write seam, nothing is registered, heard or scheduled
- disabled 3: no SavedVariables write from a game event while disabled
- disabled 4: every reserved verb keeps answering while disabled
- disabled 5: a feature verb answers with the one refusal line and does nothing
- disabled 6: the stand-up re-registers from current state and replays the receivers
- disabled 7: a disabled profile loads stood down, with nothing registered
- disabled 8: the launcher's Enabled entry stays live while disabled
- disabled: [final 1] every feature event is declared once (AceEvent keeps one handler per event)
- disabled [§7 step 1]: enabled, the registration set holds events and messages, and the surfaces are drawn
- disabled [§7 steps 2-4]: through the seam, nothing stays registered, events or messages, and nothing is armed
- disabled [§7 step 5]: every surface frame that was drawn is hidden
- disabled [§7 step 6]: every event and message in R_on, fired anyway, runs nothing live; every event's handler, reached directly, writes, prints, shows and arms nothing
- disabled [§7 step 7]: every NS.COMMANDS entry and the bare /qc: reserved verbs answer, feature verbs refuse once and write nothing
- disabled [§7 step 8]: the launcher's left-click opens the panel and its menu grays every entry but Enabled
- disabled [§7 step 8]: the Toggle Comms Pads key, pressed while disabled, prints the one refusal line and writes and shows nothing
- disabled [§7 step 9]: re-enabled, R_on comes back; a setting changed while disabled is what the stand-up builds
- disabled [§7 step 10]: the library latch: perf, then disabled; perf released first leaves it down
- disabled [§7 step 10]: the library latch: disabled, then perf; enabled first leaves it down
- disabled [§7 step 10]: the stand-in latch: perf, then disabled; perf released first leaves it down
- disabled [§7 step 10]: the stand-in latch: disabled, then perf; enabled first leaves it down
- disabled [by hold]: under the perf hold alone, /qc toggle refuses with the capture line and leaves padsHidden alone
- disabled [by hold]: under the perf hold alone, the Toggle Comms Pads key press refuses as /qc toggle does
- disabled [by hold]: under the perf hold alone, test mode and Preview as refuse with the capture line
- disabled [by hold]: with both holds the disabled line wins
- disabled: [CA-M4-5] auto-thank's unit-filter frame holds UNIT_AURA for the player, and the stand-down takes it down
- disabled: [QCS-3] the skin notice's combat retry dies with the stand-down and writes nothing

### test_diagnostics.lua (18)

- diagnostics: the sections are the addon's, in report order
- diagnostics: the report names the schema, the profile, the holds and the launcher
- diagnostics: it runs while stood down and says so, without acting
- diagnostics: `enabled` is always listed, and a hidden minimap button is listed
- diagnostics: the situation and library sections report the snapshot and the registry
- diagnostics: [final 1] the restriction section names the active reasons and canSendChat
- diagnostics: the surfaces and send sections name the pads, the armed buttons and the guard
- diagnostics: [phase 3] the surfaces section names the preview
- diagnostics: [final 21] the settings section lists no member row
- diagnostics: [phase 4] the dials and bindings sections name each dial, its key and each entry's WoW binding
- diagnostics: [dial rework] the report names the pads' hidden state, each dial's look, the ring shown and every ring
- diagnostics: [debug] the log follows a dial open, a ring shown, a press and a close, once each
- diagnostics: [shine] the pad's button line and the dial's slices line print the look and strength
- diagnostics: [CA-M2-5] a combined macro shows each newline as \n, on one Send row
- diagnostics: [QC-PL-1] the surfaces section names the stepped rebuild: filed or idle, and the last run's counts
- diagnostics: [PL-R review] the callout popup, the Preview window and the skin picker opens are timed
- diagnostics: [PL-R review] test mode, a pad fold and the editor pages' draws are timed
- diagnostics: [PL-R review] the report carries the timing section, and the long-frame watch runs with logging

### test_compat.lua (33)

- compat: plain readers pass plain values and drop secrets
- compat: InstanceInfo with a secret instanceID reads nil, never raises
- compat: InstanceInfo during a loading screen (all nil) reads safely
- compat: [final] an empty-string realm falls back to the normalized realm name
- compat: UseKeyDown reads the cvar, and defaults on when it cannot
- compat: SenderIsPlayer answers by GUID, then by name, and nil when it cannot read either
- compat: [fix wave] SenderIsPlayer: a cross-realm namesake is not the player; an unreadable realm is unknown
- compat: HasTemplate answers where C_XMLUtil can, and nil where it cannot
- compat: ChatColor reads the client's chat colors and declines what it cannot read
- compat: [phase 3] InstanceName reads the client's name; a secret, empty or missing one is nil
- compat: [phase 3] SpecInfoByID and ClassName read display names; secret or missing ones are nil
- compat: [final 8] BindingKey reads a command's key; a secret or a missing API is nil
- compat: [QFE-F1] FrameStrata answers a plain strata, else the fallback (a secret on WoW Forever)
- compat: [QF-03] Coordinates reads the map position as x, y in percent, one decimal, or nil
- compat: [QF-04] GeneralJoined is true only when the client names channel 1 as General
- compat: [CA-M1-2] PingCommand and MarkerCommand read the localized commands, nil when absent or secret
- compat: [CA-M1-2] PingState answers off, cooldown or ok, and nil when it cannot read
- compat: [CA-M1-2] TargetExists and CanMark are plain booleans, nil on a secret or a missing API
- compat: [CA-M1-2] InRaid and EveryoneAssistant are plain, a secret reads false
- compat: [CA-M1-2] MarkerRights: a raid needs leader, assist or everyone-assistant; a party may mark
- compat: [CA-M1-R3] MarkerRights: a secret leader, assist or everyone-assistant answer is unknown, never noRights
- mock: [CA-M4-1] the player's auras answer by instance id, their casters by GUID, and the helpful id list
- mock: [CA-M4-1] auraUpdate builds a UNIT_AURA payload, and secretAuraUpdate wraps it
- mock: [CA-M4-1] GUIDs, player info, group, friend and guild answers are settable
- mock: [CA-M4-1] every frame answers its alpha and whether the cursor is over it
- compat: [CA-M4-2] AuraCaster reads the caster's GUID first, then the aura's sourceUnit, and drops when neither reads
- compat: [QCS-14] AuraCaster with logging off builds no debug argument
- compat: [CA-M4-2] AuraCaster rejects an NPC, a pet, the player and a group member (a secret answer reads as in group)
- compat: [CA-M4-2] AuraCaster drops an unreadable name, and marks a friend or a guildmate known
- compat: [CA-M4-2] AuraByInstance answers the player's plain aura, nil when secret or gone
- compat: [CA-M4-2] HelpfulAuraIds lists the player's helpful aura ids, nil when any is secret
- compat: [CA-M4-2] WhisperName is Name-Realm with the realm normalized, the name alone on the same realm
- compat: [CA-M4-2] WhisperName with regional names is First-Surname, whatever the realm

### test_identity.lua (12)

- identity: [AD-87-QC] the fixtures' player is LibKa0s Sim's first sample character on each client
- identity: without regional names the character is Name-Realm and the names carry no realm
- identity: with regional names the character, {me} and a unit are First Surname, never a realm
- identity: with regional names a chat sender is the player by the long form alone
- identity: the When editor takes and shows the long form where names are regional
- identity: the role is LibKa0s Role's answer over db.char.role; an override wins and is saved
- identity: the snapshot carries the role's source and detail; the signature does not
- identity: without LibKa0s Role the role still reads: the pick, the group's, then the spec's
- identity: a talent-group swap re-reads the role (Forever's dual spec keeps the one spec)
- identity: the General page's Role row writes this character's pick and refreshes the situation
- identity: /qc why opens with the role and where it came from; the diagnostics print both
- identity: the spec row lists the client's specs through LibKa0s Role, else the shipped seed

### test_probe.lua (18)

- probe: records the place, the situation, the role, the spec, the talent groups and the emotes
- probe: probes append in order, keep the newest PROBE_KEEP, and clear empties every client
- probe: refused in combat with one line, recording nothing; an unknown word names the forms
- probe: never a new SavedVariables global, and the TOC lists none for it
- probe: missing client APIs are stored as nil
- probe: [QFE-REV] secret client answers are stored as nil, never as the value; plain ones are kept
- probe ids: sweeps map names 0..4000, the dungeon finder and the battlegrounds into one ids record
- probe ids: [FID-4] records the group finder's activities, each once, with the fields the check reads
- probe ids: [FID-4] the group finder line names shipped ids it does not list, and reads none when all match
- probe ids: [FID-4] an empty, missing, throwing, wrong-shape or secret group finder reads as no activities
- probe ids: [FID-4] the group finder walk stops at GROUP_FINDER_MAX activities
- probe ids: the summary names each shipped id the client does not name, and a set none of whose ids it names
- probe ids: a dungeon finder entry whose lfgMapID is a shipped id is carried, whatever its name
- probe ids: missing or failing client APIs leave empty lists, and the record is still stored
- probe ids: secret client answers are left out or stored as nil, never as the value
- probe ids: refused in combat and while disabled with one line, reading and recording nothing
- probe ids: ids and place records share one list and the PROBE_KEEP cap; clear removes both
- probe ids: the usage line and the help row name the three forms

### test_restrictions.lua (20)

- restrictions: nothing restricted, everything allowed and nothing announced
- restrictions: an encounter stops chat and is the reason; its lift is announced
- restrictions: a lift the client does not confirm yet keeps the restriction
- restrictions: the event's boolean payload is read too
- restrictions: each type gives its reason; Map blocks nothing
- restrictions: the reason is the highest in priority
- restrictions: a type the client adds later is reported by name and blocks nothing
- restrictions: the chat lockdown stops chat, a secret answer too
- restrictions: the combat edges set InCombat, ahead of the client's flag
- restrictions: before any edge, the client's combat flag decides
- restrictions: combat under an encounter announces the change of what is allowed
- restrictions: a secret payload never raises; a secret state reads as active
- restrictions: a client without the restriction APIs restricts nothing but combat
- restrictions: ENCOUNTER_END re-reads a lockdown the client cleared after the last event
- restrictions: CHALLENGE_MODE_COMPLETED re-reads, through Situation's row
- restrictions: a lockdown that clears just after the key completes is announced by the late re-read
- restrictions: a lockdown that clears just after the encounter ends is announced by the late re-read
- restrictions: the late re-read is canceled by the stand-down
- restrictions: stood down, nothing is heard; the stand-up announces what is in effect
- restrictions: [final 1] a lockdown lifting under a higher one is announced

### test_situation.lua (20)

- situation: classifier truth table (content, group)
- situation: non-table input classifies as open world solo
- situation: difficulty names by id
- situation: key level and map only inside M+
- situation: signature ignores combat and lockdown
- situation: RefreshNow sends SITUATION_CHANGED only when the signature moves
- situation: Refresh coalesces a burst into one read
- situation: ReadInputs survives a loading screen
- situation: stand-down cancels a pending coalesced refresh
- situation: snapshot.lockdown mirrors Restrictions.ActiveSet
- situation: [final 1] a restriction or combat edge after the refresh reaches Current()
- situation: [final 1] Current() before the first refresh reads the combat edge
- situation: [final 1] stood down, the receiver is down; stood up, it hears again
- situation: [final 1] on the degraded bus the module takes its own receiver down and up
- situation: [final 1b] both combat edges reach Current() even under the Combat restriction type
- situation: [arena] an arena snapshot carries its instanceID, which the arena row matches
- situation: [QF-04] the snapshot reads General from channel 1 and a join or leave moves the signature
- situation: [F-007] a channel 1 that is not the zone's General leaves general off
- situation: [QF-04] CHANNEL_UI_UPDATE and CHAT_MSG_CHANNEL_NOTICE are situation events
- situation: [QF-04] a channel notice after the automatic join refreshes the snapshot to General

### test_tokens.lua (11)

- tokens: target and focus become engine tokens and count as live
- tokens: raid markers by number and name, any case
- tokens: group tokens map to {gN}
- tokens: [review] markers and group tokens count as live; a baked value is flattened, an empty one missing
- tokens: baked values come from ctx; absent ones are missing
- tokens: spell links bake through ctx.spellLink; unknown ids are missing
- tokens: unknown chips stay as typed and are reported
- tokens: typed %t and %f count as live, chips are not double counted
- tokens: non-string text expands to empty
- tokens: a mock fills a baked value missing here, and only when given (the preview echo, QC-07)
- tokens: [QF-03] {coordinates} and {coords} bake from ctx.coordinates; missing is dropped and listed, or mocked

### test_channels.lua (18)

- channels: smartGroup prefers instance, then raid, then party
- channels: smartGroup solo follows the fallback
- channels: smartLead is RW for raid leader/assist and in a home party
- channels: fixed kinds pass through; unknown kinds refuse
- channels: the whisper kinds are not kinds (owner, issue #7)
- channels: prefixes and chat types
- channels: the lock matrix
- channels: [phase 5] the lock matrix has no row for an unknown channel, and reads a missing snapshot as solo
- channels: [QF-04] general resolves to General when channel 1 is joined, else to Say
- channels: [QF-04] general's prefix, chat type, color type and locks are Say's
- channels: [QF-04] a general callout bakes /1 with channel 1 joined and /s without
- channels: [QF-04] the channel row offers General with its label; the seam accepts it
- channels: [QF-04] a Groups row names General in channel 1's color
- channels: [QFE-E1] emote is a fixed kind: /e, chat type EMOTE, the client's EMOTE color
- channels: [QFE-E1] emote locks as Say does
- channels: [QFE-E1] an emote callout bakes /e and its text
- channels: [QFE-E1] the channel row offers Emote; the seam accepts it
- channels: [QFE-E1] a Groups row names Emote in the emote color; a tooltip names its channel

### test_emotes.lua (21)

- emotes: [QFE-E2] the map is EMOTEn_TOKEN to its first free EMOTEn_CMDj over the client's indices, first index wins
- emotes: [QFE-REV] a command the chat parser runs before an emote is skipped for the token's next one
- emotes: [QFE-E2] the picker lists speech emotes first, marked as voice, then the animated, then the rest
- emotes: [QFE-E2] Find takes a command or a token; Search matches either, in the picker's order
- emotes: [QFE-E2] the map is built once, on the first read
- emotes: [QFE-E2] a game emote bakes the client's command, never the text
- emotes: [QFE-E2] an unknown or missing token bakes nothing and says why
- emotes: [QFE-E2] a game emote locks as Say does
- emotes: [QFE-E2] the library stores the token, copies keep it, and the seam writes it
- emotes: [QFE-E2] the channel row offers None (no chat line, D10); a Groups row previews the command
- emotes: [QFE-E2] a pad button arms the command, and its echo is the player's CHAT_MSG_TEXT_EMOTE
- emotes: [QFE-E2] a previewed game emote prints would emote /point and sends nothing
- emotes: [CA-M2-4] an emote beside a Line: its echo is the TEXT_EMOTE, the Line's the PARTY
- emotes: [CA-M2-4] #16: Kick on me in Party with /point, ping Attack and Skull, out of combat
- emotes: [CA-M2-4] #16: Kick on me in Party with /point, ping Attack and Skull, in combat
- emotes: [QFE-E2] channel None hides the Text box beside the emote picker; a pick names the callout
- emotes: [QFE-E2] Save with None and no other action stays open: noAction (CA-M2-7)
- emotes: [QFE-E2] a user name is kept, and leaving None keeps the emote beside the Line (CA-M2-7)
- emotes: [QFE-E2] the popup's preview names the emote, and an unknown token's reason
- emotes: the browse tree holds every emote once, at most 10 rows a level and 15 emotes a leaf
- emotes: a short list is one level of letters; a run that fits a leaf holds its emotes

### test_bake.lua (27)

- bake: a plain callout bakes to prefix + text
- bake: [review 1] a leading slash is refused, even after whitespace
- bake: [review 1] newlines and control characters in data flatten: the Line is one line
- bake: pipes are escaped, spell links are not
- bake: [final minor 5] the 255-byte boundary counts the whole line: prefix, space, text, live tokens
- bake: empty or whitespace-only text is refused
- bake: solo smart callouts follow the fallback
- bake: the lock rides along without blocking the bake
- bake: unknown channel and non-table callout refuse
- bake: baked token values are sanitized; spell links are not
- bake: a typed %t counts as live
- bake: [phase 5] CleanText is the sanitizer short of the escape; Sanitize is CleanText, then the escape
- bake: [CA-M1-7] BakeActions bakes a Line-only callout to today's Bake line
- bake: [CA-M1-7] a Line that does not bake keeps today's reason, and the macro is nil
- bake: [CA-M1-R1] HasLine is the Library's rule: whitespace or control-only text is no Line
- bake: [CA-M5-2] HasLine answers as B.CleanText does on every kind of text, without cleaning it
- bake: [CA-M1-7] the emote line is the client's command, on the TEXT_EMOTE chat type and the gameEmote lock
- bake: [CA-M1-7] a ping bakes /ping [@target,exists] with its numeric keyword, no chat type and no lock
- bake: [CA-M1-7] a marker bakes /tm [@target,exists] !N, which never toggles a mark off
- bake: [QC-23] Clear mark (marker 0) bakes /tm [@target,exists] 0, which takes the target's mark off
- bake: [CA-M1-7] a localized client's commands bake; an absent one gives noPing or noMarker and drops only that action
- bake: [CA-M1-7] no action is noAction; a non-table is badCallout; Bake's contract is unchanged
- bake: [CA-M2-2] the macro joins line, emote, ping, marker in that order, and no data byte follows a newline
- bake: [CA-M2-2] info.total counts each line's budgeted length, a live token at its nominal, and one per newline
- bake: [CA-M2-2] the Line's budget is the macro's 255 less the other actions and their newlines
- bake: [CA-M2-2] nothing bakes: the Line's reason when it had one, else the first action's
- bake: [CA-M2-2] solo with the self fallback: the Line gives no macro line and the other actions arm

### test_variants.lua (16)

- variants: List is the text then each variant; no Line, no wordings
- variants: Pick is uniform and never repeats the last pick
- variants: Split and Join round-trip one wording per line; blank lines drop
- variants: Valid takes nil or a plain list of short non-empty strings
- variants: a callout is created, copied and checked with its variants
- variants: Set writes and announces, checked as stored
- variants: a pad button arms one wording and re-picks at each press, never twice in a row
- variants: in combat the wording armed at the pull holds and nothing is written
- variants: a preview echoes the wording the slot picked
- variants: [TS-3] each previewed click echoes a fresh wording, never the last one, and leaves the live pick alone
- variants: the preview lines keep the first wording's row, then list every wording
- variants: /qc check lists every wording
- variants: the popup's Text box holds every wording and Save writes text and variants
- variants: Add saves every wording; a wording over the cap is named by its line
- variants: the What it sends line follows the box as it is typed
- variants: a seeded callout given variants is no longer unedited (step 20 leaves it alone)

### test_resolver.lua (13)

- resolver: an empty When always matches
- resolver: each row matches and fails on its own
- resolver: rows AND, values OR, empty rows ignored
- resolver: keyLevel never matches outside M+
- resolver: ActiveGroups unions enabled matches
- resolver: SurfaceOrder keeps the surface's order; autoPromote floats narrower groups
- resolver: Explain names the matched rows
- resolver: [final] a non-number keyLevel bound is unset, never raises
- resolver: [inherit] a child that inherits is judged by its parent's When, not its own
- resolver: [inherit] WhenOf names the When that judges a group, and whose it is
- resolver: [inherit] SurfaceOrder's narrowness reads the When that judges the group
- resolver: [all] All battlegrounds and All dungeons and raids match the whole kind, the listed ids aside
- resolver: [arena] the arena row matches only in an arena: its listed ids, or all of them

### test_builtins.lua (51)

- builtins: the expected top-level sets exist in order
- builtins: ids are unique, referenced and well formed
- builtins: only top-level groups are in the order, and every top-level group is
- builtins: node sets nest one level
- builtins: bake audit, every callout bakes under its set's snapshot
- builtins: battlegrounds use smart group; arena uses party; raid lead uses smart lead
- builtins: [phase 5] the node sets, Deepwind Gorge's five nodes included; no node carries a wind
- builtins: [B7] every callout ships a catalog glyph, with a color only where it is a glyph
- builtins: [B7] the generic dungeon set is Dungeon, active in a dungeon and in M+
- builtins: [polish] Solo is a solo open-world set: sightings on General (/1), asks on Say
- builtins: [QF-05] Solo's place lines carry {coordinates}
- builtins: [QF-05] the owner's edits are the shipped look, with no schema step
- builtins: [polish] every battleground node set has map-wide callouts of its own
- builtins: [polish] every callout icon has a color, and no group is white only
- builtins: [polish] every group has a colored catalog glyph for its icon
- builtins: [bg subgroups] Alterac Valley has every general, captain, bunker, tower and graveyard, north to south
- builtins: [bg subgroups] Isle of Conquest gains Our base and Enemy base beside its five nodes
- builtins: [bg subgroups] the flag maps, Wintergrasp, Ashran, Deephaul Ravine and Seething Shore have objective children
- builtins: [bg subgroups] no callout names a faction
- builtins: [bg buttons] every base-capture node has Attack, Defend, INC and Clear, as Wintergrasp's workshops do
- builtins: [bg buttons] Silvershard Mines has its three tracks and the switches, each with four
- builtins: [bg buttons] Temple of Kotmogu has its four orbs and the center
- builtins: no shipped callout types a raw %t or %f: each uses the {target} / {focus} chip
- builtins: [bg buttons] In Group is a party, raid and instance group set of short smart-group lines
- builtins: a faction-themed battleground's locations take the faction's color, neutral ones gold
- builtins: a neutral battleground's locations take a color for what they are, never white
- builtins: [QFE-E3] Emotes is an open-world set of game emotes, voice then social, no text
- builtins: [QFE-E3] every seeded emote token exists on both clients; the voice ones are speech emotes
- builtins: [QFE-E3] each seeded emote bakes to the client's own command
- builtins: [QFE-E3] a fresh profile seeds Emotes after Solo; Restore built-in groups brings it back
- builtins: [CA-M1-6] BI.Callout takes extra action fields, and BI.Callouts rows take them as r[6]
- builtins: [CA-M1-6] the Emotes set's data is as it shipped
- builtins: [CA-M1-6] every shipped callout passes the callout check and holds an action
- builtins: [CA-M1-6] no seeded callout keeps the catalog glyph name
- builtins: [CA-M3-1] thirteen shipped callouts carry an emote beside their line, exactly the list
- builtins: [CA-M3-1] Arena and every battleground set carry no emote (F4b: pvpMatch padlocks one)
- builtins: [CA-M3-1] #20: Hello in a party sends its line, then its wave, on one press
- builtins: [owner 2026-11-14] Dungeon and Raid are the owner's own sets, in their order
- builtins: [CA-M3-2] set sizes: Solo 7, In Group 12, Dungeon 12, Raid 11; none over a dial's slices
- builtins: [CA-M3-2] a fresh profile seeds Raid's Heal me in place; no Auto dial gains a page
- builtins: [QC-23] Raid marks is Star to Skull then Clear mark, marker-only, always available, a library set
- builtins: [QC-23] each Raid marks callout bakes one /tm on the target: !N for a marker, 0 to clear
- builtins: [QC-23b] a fresh profile's pad and dial hold Raid marks, World markers, then Pings, last, after In Group
- builtins: [QC-23b] a new pad or dial holds Raid marks and Pings, as it holds every seeded set
- builtins: [QC-23b] Restore puts a deleted Raid marks or Pings set back on every pad and dial
- builtins: [QC-23b] an already-prepared profile that gains the sets gets them in the library only
- builtins: [QC-23] Raid marks with a line added sends the line and marks on one press
- builtins: [QC-24] Pings is Attack, Warning, On my way, Assist, ping-only, always available, a library set
- builtins: [QC-24] each Pings callout bakes one /ping on the target, keyword 1 to 4
- builtins: [QC-24] Pings with a line added sends the line and pings on one press
- builtins: [QC-24] a Pings callout in a party pings the target on a press, with no chat line

### test_gameids.lua (6)

- game ids: every battleground set matches only battleground maps, and no map is two sets'
- game ids: the shipped dungeons are Mythic+ dungeons and the shipped raids are raids
- game ids: [instances] INSTANCES are dungeons and raids, cover the season's, and reach past it
- game ids: [arena] ARENAS are arena maps, one per arena
- game ids: [QFE-F3] every WoW Forever id has its FOREVER_MAPS row, of its kind
- game ids: [CA-M4-3] THANK_RAID_BUFFS on each client: the single-target raid buffs a stranger can cast

### test_client_data.lua (11)

- client data: [QFE-F3] the lists are the client's, picked once by ClientKey
- client data: [QFE-F3] UseClient replaces the whole pick, BATTLEGROUND_SETS included
- client data: [QFE-F3] the When editor's content kinds and drawers are the client's
- client data: [QFE-F3] Preview as... offers the client's dungeons, raids and battlegrounds
- client data: [QFE-F3] a fresh profile seeds the client's sets: no Arena set on Forever
- client data: [QFE-C7] the Dungeon set seeds on both clients, dungeon only on Forever
- client data: [QFE-F3] a set held from Retail still loads, matches and keeps its callouts on Forever
- client data: [QFE-F3] the battleground row suggests the seeded sets' maps
- client data: [QFE-F3] the token help leaves {dungeon} and {key} out on Forever
- client data: [SF-QC-01] CLASSES is the client's, and both lists are pinned
- client data: [SF-QC-01] the class picker offers the client's classes; a Retail When still loads

### test_library.lua (83)

- library: Prepare seeds every shipped set as a group, on one pad and one dial, once
- library: a seeded group is an ordinary group: its fields, When, callouts and origin
- library: a seeded battleground set holds its nodes as groups inside it, A-Z by name
- library: callouts validate on create
- library: whisper channels are refused (owner, issue #7)
- library: [review 4] deleting a group clears every surface
- library: adding a seeded callout copies it (P2); the copy keeps no origin
- library: [review 5] a newly shipped set is seeded once, at the end of every surface; a deleted one stays deleted
- library: a node shipped after its set was seeded goes inside the set's group
- library: [review] a set whose stored parent dangles still takes a node shipped after it
- library: [review] ValidParent takes a parent whose own stored parent dangles
- library: Prepare repairs dangling ids
- library: AllGroups is every user group, a seeded node among them
- library: every mutation announces LIBRARY_CHANGED
- library: no shipped id is a member any more
- library: Prepare survives malformed groups and surfaces
- library: Prepare repairs the order lists
- library: MoveInGroup with a nil target returns false
- library: [final 2] a callout whose copy fails validation is refused cleanly, with no hole
- library: [final 2] the name cap counts characters, not bytes
- library: [final minor 2] Prepare lifts a stale nextId above every existing id
- library: [final minor 3] Prepare repairs corrupt top-level registry keys
- library: SetSurfacePoint stores a copy of a plain anchor, announces it, and nil clears it
- library: SetSurfacePoint refuses an unknown surface or a malformed anchor, and stores nothing
- library: [phase 3] a copy's name stays within the 32-character cap, counted in characters
- library: duplicating a group copies its callouts
- library: [phase 3] CreateGroup keeps only existing user callouts, and validates the When
- library: CreateGroup takes a callout no group holds, and copies one a group holds
- library: [phase 3] OfferGroup puts a user group first on every pad and dial, once
- library: [phase 3] MoveGroupOnSurface reorders a surface's groups and announces it
- library: [phase 3] Member answers the live member of each kind
- library: [phase 3] Touch announces the member it is handed, and the field
- library: [phase 3] MemberIds lists each kind in its picker's order
- library: [phase 3] ValidWhen accepts every shipped When and refuses bad shapes
- library: [final] a surface's offsets are bounded at its smallest scale, not at 1
- library: [phase 3] the point and icon validators
- library: [phase 3] every member template holds a value at every field
- library: [phase 3] Batch holds the announces and sends one per kind it touched
- library: [final 1] Restore, AddToGroup and OfferGroup each send one LIBRARY_CHANGED
- library: [final 1] one Restore click rebuilds the pads once
- library: [final 2] ValidWhen refuses a value its row can never match, and names the row and value
- library: [phase 4] the generic battleground set moves below the per-battleground sets, once
- library: [phase 5] Prepare gives a pad saved before the Look groups every field it lacks
- library: adding a user callout to a group adds a copy
- library: removing a callout from its group deletes it
- library: deleting a group deletes its callouts
- library: CreateCalloutIn makes and places a callout in one act
- library: [icons] IsGlyph names a catalog icon by its path; ValidIconColor takes none or rrggbb
- library: [icons] a new member keeps a glyph's color, drops it on any other icon, refuses a bad one
- library: [icons] a copy keeps the color: AddToGroup, DuplicateGroup and a held callout's copy
- library: [icons] Prepare drops a malformed stored color and keeps a good one
- library: [icons] IconTint draws a glyph's color as r, g, b; no color, a bad one or no glyph is white
- library: [nesting] a group takes a top-level group as its parent and leaves every surface
- library: [nesting] one level only: self, a child, a parent with children, a stranger and a shipped id are refused
- library: [nesting] none clears the parent: false, empty text and 'none' all do
- library: [nesting] a group's children are A-Z by name; MemberIds lists them under it
- library: [nesting] deleting a parent makes its children top-level groups in its place on every surface
- library: [nesting] Duplicate keeps a child inside its parent; a parent's copy holds no children
- library: [nesting] Prepare drops a bad parent (gone, itself, a chain, a cycle) and takes a child off every surface
- library: [restore] a deleted set comes back once, as fresh groups at the end of every surface
- library: [restore] a deleted node comes back inside its set; a deleted callout at the end of its group
- library: [restore] a set deleted with its nodes kept brings back only what is missing
- library: [restore] a set nested in another group keeps its place; its nodes stay out
- library: [restore] a new pad holds the seeded sets still top-level, in shipped order
- library: [inherit] a new or seeded group inherits its parent's When; Duplicate and an untick keep false
- library: [all] ValidWhen takes all on the instance and battleground rows, and on no other
- library: [arena] ValidWhen takes arena ids and all on the arena row
- library: [CA-M1-3] ValidPing takes the four types and none
- library: [CA-M1-3] ValidMarker takes a whole 1 to 8, 0 (Clear mark, QC-23) and none
- library: [CA-M1-3] a bad ping or marker is refused on create
- library: [CA-M1-3] HasAction counts a line, an emote, a ping and a marker
- library: [CA-M1-3] CreateCallout refuses a callout with no action
- library: [CA-M2-1] a callout may hold two, three or four actions
- library: [CA-M1-3] a legacy callout with no action stays editable through the seam
- library: [CA-M1-3] a seam write that takes away a callout's last action is refused
- library: [CA-M2-1] a seam write that adds a second, third or fourth action is accepted
- library: [CA-M2-1] /qc set makes a ping-only callout from a Game emote one
- library: [CA-M1-3] a legacy game emote callout still validates and edits
- library: [CA-M1-3] WriteActions judges a several-field edit as a whole
- library: [CA-M1-4] the callout template carries ping and marker, as none
- library: [CA-M1-4] CreateCallout keeps a ping and a marker
- library: [CA-M1-4] a copied callout keeps its ping and its marker
- library: [CA-M1-4] a seeded callout keeps its shipped ping and marker

### test_members.lua (28)

- members: a callout field is written through the seam by instance id, and announced once
- members: with no id the seam writes the selected member, else the first the page lists, else refuses
- members: [review 5] a bad name or channel is refused with its reason and stores nothing
- members: an icon typed as digits is stored as a texture id; empty text clears it
- members: a seeded group's fields read and write as any group's; the shipped set never changes
- members: a group's When is one structured row: a valid When stores, a bad one is refused
- members: member rows are not AceDB defaults, and each resolves against its template
- members: Library's own writers (the pad point, an icon) go through the seam, one announce each
- members: the structured rows are typed and printed on the CLI through the descriptor's parse and format
- members: [review 1] a callout edited from the CLI in combat waits for combat end, with the stale hint
- members: [fix 1] pad.point refuses an unknown anchor name or a non-finite offset; nothing is stored
- members: [final 2, 11] the CLI maps When values onto their tokens, and refuses one a row never matches
- members: [final 7] what `get group.when` prints types back in
- members: [final 4] an off-screen pad.point is refused; `/qc reset` brings back a pad's place and clears an icon
- members: [phase 4] a dial's fields are member rows, and its position goes through SetSurfacePoint
- members: [keys] a dial has no key row: its key is WoW's binding, set in Options -> Keybindings, never on the CLI
- members: [phase 4] the CLI types and prints a dial's position
- members: [phase 4] an off-screen dial.point is refused; `/qc reset` brings the dial back
- members: [phase 5] a When's key level prints as it types back in: one level, open below, open above
- members: [phase 5] a pad's Look rows are composed member rows: checked, clamped, announced
- members: [icons] a glyph's color is written through the seam by id, typed text read as rrggbb
- members: [icons] a malformed color, a color on no glyph and a shipped id's color are refused
- members: [icons] an icon that is no glyph clears the color in the same act; a glyph keeps it
- members: [icons] Library.SetIcon writes the icon and its color as one act
- members: [icons] `/qc reset` clears a color; a group page's Defaults keeps it with the icon
- members: [inherit] group.inheritWhen is a member row: a bool stores and announces, anything else is refused
- members: [inherit] the Enabled tooltip names whose When a sub-group is shown by
- members: [arena] the CLI sets the arena row by id, name or all, and prints it back

### test_editors.lua (34)

- editors: [review 2] Select keeps the selection, and nothing else; Heal keeps a member that exists
- editors: every membership change asks for one structural repaint, on the next frame
- editors: [phase 3] a scalar member write repaints nothing; a name does
- editors: [phase 3] a situation change repaints only when the set of active groups changes
- editors: [phase 3] with no page body built, no change schedules a repaint
- editors: a profile switch clears every selection
- editors: the stand-down cancels a pending repaint
- editors: ConfirmDelete asks first, and only the accepted popup runs the act, once
- editors: [LG-07] a delete is refused in combat, on the press and again at Yes
- editors: [QC-06] the delete confirm lifts its dialog over the dial and the modals, then hands it back
- editors: [QFE-F1] a confirm whose dialog strata reads secret is handed back in Blizzard's DIALOG
- editors: Scalar keeps the rows the flow engine draws
- editors: a row's remove is a glyph, not a button
- editors: a row with edit shows the edit glyph and fires it
- editors: a row centers its widgets and puts the glyphs at its right edge
- editors: [layout] under AceGUI's column rule only the label's column is weighted
- editors: Snapshot is the preview's while Preview as is on
- editors: [icons] a row's glyph is drawn in its color; a row with none is white
- editors: [preview table] TableRows draws a header, then a boxed row per entry: its name in one cell, its text in the other
- editors: [FU-QC-LISTS] a table row's box is given back when the row goes back to AceGUI
- editors: [preview table] a table row gives its text the width the name leaves, and grows with the text
- editors: [CA-M2-9] PreviewLines' first line sums up every action on one line
- editors: [CA-M2-9] PreviewLines lists each action with its bytes, the macro total and the target note
- editors: [QC-23] PreviewLines words Clear mark as clearing the mark, never as {rt0}
- editors: [CA-M2-9] one action keeps today's rows: no summary, no macro total
- editors: [CA-M2-9] a skipped action says why; a locked Line gets its own lock row
- editors: [CA-M2-R2] the summary draws a stored pipe literal, never as a UI escape
- editors: [CA-M2-R2] a Line skipped for the macro's budget is measured against that budget
- editors: [#161] no settings file reads a reorder list's internal .dragging alias
- editors: [#161] NS.MakeReorderPool answers a pooled list with the documented IsDragging(), false at rest
- editors: [FU-QC-LISTS] a row is the AceGUI row it was, held by the pooled list's row, and binds again with no widget made
- editors: [FU-QC-LISTS] a list drawn outside a kept body goes back at the page's next draw, its rows' widgets to AceGUI
- editors: [FU-QC-LISTS] a view refresh runs a member-kept page as a switch; any structural ask in the frame wins
- editors: [FU-QC-LISTS] RefreshLive reaches a live line among the page's refreshers, and no library refresher

### test_callout_popup.lua (52)

- popup: Add opens blank with Smart group
- popup: edit opens filled in
- popup: typing changes the draft only, and the preview follows
- popup: Save on Add creates the callout at the end of the group, one LIBRARY_CHANGED
- popup: Cancel on Add creates nothing and consumes no id
- popup: Save on edit writes only the changed fields through the seam
- popup: Cancel on edit writes nothing
- popup: Save with an empty name stays open and writes nothing
- popup: Save takes the text typed into a box without Enter
- popup: a pick or a seam write keeps the text typed without Enter
- popup: the callout deleted under an open popup closes it; a late Save writes nothing
- popup: closing the settings window cancels
- popup: Escape and a profile change cancel
- popup: the preview is headed What it sends, a gap above Save then Cancel
- popup: [icons] Choose icon… opens the browser; its Choose writes the draft's icon, not the callout
- popup: [icons] a glyph chosen with a color: the draft carries both; the swatch writes the draft's color
- popup: [icons] the clear glyph takes the draft's icon and color off; Save stores no icon
- popup: a section's gap sits above What it sends, asked of O.Section with gapAbove
- popup: [icons] the swatch writes the draft on a drag tick (OnValueChanged) with no confirm, as OK leaves it
- popup: the window is Blizzard's settings-window template, and its own close X cancels
- popup: the template's background sits over the catcher's dim and under the border
- popup: a settings-window template without its close X falls back to the dialog look
- popup: a client whose C_XMLUtil says it lacks the template is not asked for it
- popup: a client whose C_XMLUtil knows the template gets it
- popup: without the template it keeps the dialog look and the shared close mark
- popup: no scrollbar; the window's height follows the laid-out body
- settings: there is no Callouts page
- popup: [icons] the draft carries the icon's color; Save writes icon and color in one act
- popup: [icons] an icon chosen that is no glyph drops the draft's color, and Save clears it
- popup: [icons] Add saves a glyph with its color; a malformed color stays open and names the field
- popup: Name and Channel share a line, Text spans both, the icon has no box and sits under an Icon label
- popup: [icons] the chooser's Icon label sits 2 in, on a gap; its controls keep the addon's words
- popup: every field's label and control share a left edge; Preview's rule and the buttons the columns' edges
- popup: [icons] an icon that is no texture stays open and names the icon chooser
- popup: [CA-M1-11] the draft carries emote, ping and marker, after the emote and before the icon
- popup: [CA-M1-11] a callout set to a ping by /qc set opens with it, and Save keeps it
- popup: [CA-M1-11] a marker-only callout saves with its marker; an emote keeps its emote
- popup: [CA-M1-R2] a ping-only chat callout (empty text on party) saves a rename and keeps its ping
- popup: [CA-M2-7] a Line or an emote picked for a ping callout sits beside the ping
- popup: [CA-M2-7] the member rows the popup binds: name, channel, text, ping, marker
- popup: [CA-M2-7] four slots: Name | Channel, Text, the emote, Ping | Marker, then the icon
- popup: [CA-M2-7] picking a ping and a marker writes the draft; Save keeps them beside the Line
- popup: [CA-M2-7] channel None hides Text, keeps the emote and the slots, and Save writes no text
- popup: [CA-M2-7] the emote menu's None clears the draft's emote, and Save takes it off
- popup: [CA-M2-7] Add opens with no emote, ping or marker
- popup: [CA-M2-7] D10: the Channel list and the Groups rows call gameEmote None (no chat line)
- popup: [CA-M2-7] the window is measured again when the channel swaps the Text line in or out
- popup: [CA-M2-8] the Line is counted in bytes: 255 two-byte letters' worth is refused, 255 bytes saves
- popup: [CA-M2-R3] a live token counts what the game may fill in, as the bake does
- popup: [CA-M2-8] no action at all is refused by the check, naming the rule, and nothing is created
- popup: [CA-M2-8] a bad emote, ping or marker names its own field
- popup: [CA-M2-8] a ping-only callout with an empty Line on a chat channel still saves

### test_callout_popup_tokens.lua (6)

- popup: there is no token dropdown; an info glyph sits right of the Text label
- popup: the info glyph's tooltip lists the tokens, {group1} to {group8} only for a raid channel
- popup: leaving the info glyph leaves alone a tooltip another frame has taken since
- callout helpers: TokenHelp folds {group1}-{group8} into one line and names {spell:ID}
- callout helpers: [phase 3] the token picker offers {group1}-{group8} only when the channel can resolve to Raid
- callout helpers: PreviewLines says what a callout sends here, or why it sends nothing

### test_icon_browser.lua (15)

- icon browser: Settings.IconBrowser is one LibKa0s browser, built with the host's spec
- icon browser: the window is the popup's chrome, stacked above the popup and its catcher
- icon browser: the popup and the browser stack above the preview dial by band (QC-06, #14)
- icon browser: a click selects, a double-click chooses; Choose hands the opener the icon
- icon browser: the swatch's picker closes with the browser, and no host hook rides the pooled frame
- icon browser: a chooser's swatch released with the picker up hides it and lets the swatch go
- icon browser: the Wowhead address shows in the addon's copy window, over the browser
- icon browser: Choose is refused in combat; the chat line is the addon's print
- icon browser: Escape over the popup closes the browser only; the popup's Escape comes back after
- icon browser: the one browser is the library's lease, built on the first ask
- icon browser: the popup closing, the settings window hiding, a profile change and a deletion close it
- icon browser: a popup that closes leaves a browser opened by another owner alone
- icon browser: a stand-down closes it; the settings still edit while disabled, so it opens again
- icon browser: a stand-down before the first open leaves the browser openable
- icon browser: Library's glyph helpers answer as the library's, with the addon's reason code

### test_window_icons.lua (5)

- window icons: a game icon in the browser's grid is cropped and edged; a glyph and a marker are not
- window icons: the browser's footer preview of a game icon is cropped and edged
- window icons: under the Scope's Ignore settings panel (the default) a game icon is cropped, not edged
- window icons: an AceGUI image of a game icon is cropped through SetImage and edged on a frame of the addon's own
- window icons: the callout popup's icon chooser frames a game icon

### test_groups_when.lua (22)

- when: Toggle adds and removes one value, drops an emptied row, and never mutates its input
- when: [review 5] the key-level range refuses lowest above highest; clearing both drops the row
- when: [review 5] a typed key level is refused when the range would be upside down, and nothing is stored
- when: the specialization row offers the player's class, or the classes the class row picked
- when: ActiveLine names the row that does not match
- when: [phase 3] a group turned off never reads Active now, as the picker's dot does not
- when: CharacterId takes Name-Realm as typed and gives a bare name the player's realm
- when: [phase 3] the open rows are session state that a profile switch clears
- when: Write stores a group's When through the seam, a seeded one's too, and refuses a shipped id
- when: the battleground names come from the shipped sets, by instanceID
- when: [final 6] a typed character takes the client's case; the Resolver matches one in any case
- when: [final 2, 11] ResolveValue maps a typed value onto the token or id its row stores, or refuses it
- when: [characterization] ResolveValue's every branch: the character, the reason each refusal gives
- when: [drawers] Summary reads Any while a row is unset, else its values in the row's order
- when: [drawers] Summary gives the key level and the id rows a short phrase
- when: [drawers] SelectAll ticks every value the row offers, and never mutates its input
- when: [inherit] ActiveText judges an inheriting group by its parent's When
- when: [all] SetAll turns the whole kind on and off and keeps the listed ids; Summary names it
- when: [instances] a typed name finds any journal dungeon or raid, not the season's only
- when: [arena] the arena row: names, Summary, All arenas, the CLI value, and its tooltip
- when: [arena] Add the arena you are in reads the live snapshot, and refuses outside an arena
- when: [CA-M4-14] ContentValues is public, and the content row offers exactly its values

### test_page_groups.lua (57)

- groups page: [LG-06] the band is PageHeader's own Flow group, the three widgets in it
- groups page: [exit] a new group with a callout and a When shows first on the pad in that situation
- groups page: the picker lists every group by name, a seeded set among them, active ones dotted
- groups page: [band] the picker, New group and Preview while editing are one SimpleGroup's, after a group switch too
- groups page: General draws the group's rows, no Preview as; Duplicate and Delete act
- groups page: Callouts drags to reorder, removes, and copies a seeded callout in (P2)
- groups page: Add callout opens the popup for this group
- groups page: Reuse lists every callout as <group>: <callout>, a seeded one too
- groups page: Reuse on a seeded group leaves out its own callouts; another group offers them
- groups page: Reuse draws the group part in muted gold and the callout name in white
- groups page: Reuse sorts the whole list by group, then callout, ignoring case
- groups page: [characterization] Reuse's fallbacks: a nameless group or callout by its id, a callout no group holds
- groups page: Reuse numbers same-named copies so each entry is unambiguous
- groups page: [review] Reuse names a node's callout with its battleground, so two sets' Farm nodes read apart
- groups page: the Reuse row stretches the dropdown and puts Add at the right edge, as tall as it
- groups page: Add callout spans the row to EDGE_INSET short of the right edge, as Reuse's Add
- groups page: Reuse + Add puts an independent copy at the end
- groups page: picking in Reuse alone adds nothing
- groups page: the edit glyph opens the popup filled in
- groups page: [review 3] the remove glyph asks, then deletes the callout
- groups page: deleting a group deletes its callouts
- groups page: a seeded set's General is any group's: Name, Enable this group, the icon, Parent group, Duplicate, Delete group
- groups page: a seeded set's Callouts tab is the callout table: Add callout, Reuse, a row per callout
- groups page: a seeded set's When tab edits it as any group's; Preview bakes each callout
- groups page: [review 5] the When tab refuses an upside-down key-level range
- groups page: [final 16] New group rebuilds the pads once, however many pads there are
- groups page: [final 3, 25] a user group's Defaults: Enabled on, Open the dial off, the rest kept, one rebuild
- groups page: [review] a child's Defaults keeps it inside its parent; a named reset takes it out
- groups page: [inherit] a child's Defaults ticks Inherit when conditions again and keeps its own When
- groups page: [restore] Restore built-in groups brings back a deleted set and says so; again, nothing is missing
- groups page: [restore] with every group deleted, General still offers Restore built-in groups
- groups page: [final 12] Duplicate says the copy is on no pad yet
- groups page: [nesting] a child's Duplicate tooltip says the copy sits in the same parent
- groups page: [drawers] the When tab draws one drawer per condition, closed, each with its summary
- groups page: [drawers] a header opens and closes its drawer; the open set is per group and survives a repaint
- groups page: [drawers] Select all ticks every value; Clear (Any) unsets the condition and keeps the drawer open
- groups page: [drawers] an id or key-level drawer has Clear (Any) alone, and Clear unsets it
- groups page: [final 20] the Instances row adds a typed id, removes one, and refuses a fraction or a negative
- groups page: [final 18] Add the instance you are in reads the instance at the click, not at the draw
- groups page: [icons] General shows the icon, Choose icon… and the swatch; the browser's Choose writes the group's icon
- groups page: [icons] General's clear glyph takes the group's icon and color off; idle with no icon
- groups page: [IC-QC] the General tab's chooser is the library's row on the shared browser lease
- groups page: [IC-QC] the chooser refuses in combat: no browser, no clear, no color
- groups page: [IC-QC] the clear is idle while the group's icon is its default
- groups page: [icons] General has no Icon box: the icon is chosen under an Icon label alone
- groups page: [icons] a glyph's swatch writes the group's color; a game icon chosen clears it in the same act
- groups page: [icons] the browser closes as Cancel when the settings window hides or the group is deleted
- groups page: [icons] a callout row in the Callouts tab draws its glyph in the callout's color
- groups page: [icons] a tinted callout row puts its image back to white when released (AceGUI's shared pool)
- groups page: [rows] a callout row reads gold name, the channel in its chat color, then the text
- groups page: [rows] a callout row cuts its text at 40 characters, escapes |, and shows the fallback icon
- groups page: [rows] a callout row's text cut counts UTF-8 characters, not bytes
- groups page: [icons] the swatch writes on a drag tick (OnValueChanged) with no confirm, as OK leaves it
- groups page: [CA-M2-9] a callout row names its other actions: + /point + ping Attack + Mark {rtN}
- groups page: a callout row colors each action and draws its marker as the raid target icon
- groups page: [CA-M2-9] the edit glyph's tooltip says it edits the callout's actions
- groups page: [CA-M2-9] What it sends reads each callout's one-line summary

### test_page_groups_nesting.lua (19)

- groups page: [nesting] General's Parent group offers the top-level groups but itself; a pick nests the group
- groups page: [nesting] a group that holds groups cannot take a parent: the dropdown is idle and says why
- groups page: [nesting] the picker lists each child indented under its parent
- groups page: [nesting] deleting a parent asks, saying its groups become top-level groups in its place
- groups page: [nesting] a pad's and a dial's Add group leave out a child
- groups page: [preview table] Preview is the active-now line, then a table: each callout's name beside what it sends
- groups page: [preview table] a group holding groups shows a titled table for its own callouts, then one per child
- groups page: [review] a parent with no callouts of its own and one child titles the child's table
- groups page: [preview table] a situation change rewrites a row's text in place and lays the table out again
- groups page: [preview table] a group with no callouts says so, with no table
- groups page: [inherit] a seeded battleground's nodes carry no green dot in the open world
- groups page: [inherit] When's Inherit when conditions sits at the top of the tab, grayed out with no parent
- groups page: [inherit] an inheriting group's When tab shows its parent's conditions, read-only
- groups page: [all] the battleground drawer's All battlegrounds dims and locks the list, which it keeps
- groups page: [all] a gap separates the Every condition line from the first drawer
- groups page: [arena] the arena drawer's All arenas dims and locks the list, which it keeps
- groups page: [R4] EditGroup opens the Groups page on that group and keeps the tab it was on
- groups page: [R4] EditGroup in combat prints the settings refusal and changes nothing
- groups page: [R4] EditGroup of a group that is gone opens nothing

### test_page_groups_kept.lua (8)

- groups page: [QC-PL-3] Reuse's list is built once per group and kept until the library or the profile changes
- groups page: [QC-PL-3] What it sends draws a screen of rows, then the rest a frame at a time under the loading state
- groups page: [QC-PL-3] the Callouts rows fill the same way, each joining the drag list as it is drawn; a redraw stops a fill
- groups page: [PL-R review] a kept Reuse list follows a skin switch
- groups page: [PL-R review] a list that fits its first screen leaves no fill under way
- groups page: [PL-R review] hiding the page stops a fill under way, and the next show draws it whole
- groups page: [FU-QC-REV] a stand-down with the page on screen leaves its list's first build to finish
- groups page: [FU-QC-REV] with no pooled list in the library, the Callouts rows are plain rows, a screen first

### test_page_pads.lua (28)

- pads page: New pad makes a second pad holding every built-in, selects it, and the pad is built
- pads page: the Layout rows write the selected pad
- pads page: Grid columns is grayed out unless the orientation is Grid
- pads page: X and Y move the pad through its pad.point row; Reset puts it back
- pads page: General's visibility reaches the pad's state driver
- pads page: Groups lists the pad's groups; remove one, add it back at the end, drag to reorder
- pads page: the remove glyph takes a group off the pad without asking and keeps the group
- pads page: Delete pad asks, then the pad is gone, its frame released, and the page heals
- pads page: General's Unlock all pads toggles the one lock
- pads page: [final 3, 15] Defaults puts the pad's rows back as one act: one rebuild
- pads page: [final 4] Defaults keeps the pad's position
- pads page: [final 26] New pad takes the lowest free number, so a delete never leads to two names alike
- pads page: [window tabs] the strip reads General first, then Layout, Window, Header, Section titles, Buttons, Icons
- pads page: [window tabs] Header carries Size, Font, Background and Border under their headings
- pads page: [window tabs] Section titles carries Size, Font, Background and Border, and writes the section table
- pads page: [window tabs] Window carries Background and Border, and no font and no Visibility
- pads page: General carries Visibility, Fade and Faded opacity under a Visibility heading, before its buttons
- pads page: [button] Buttons carries Size, Font, Background, Border and Button glow, and Button width left Layout for it
- page pads: [shine] the Buttons tab has a Shine heading
- pads page: [B9] Icons carries its headings once each, a companion beside each swatch, and writes the pad
- pads page: [B9] the offsets are grayed out while the glow is off or in Button; its color never is
- pads page: [glow knobs] only the selected style's knobs show, grayed while the glow is off
- pads page: [glow knobs] the offsets come right after Glow color, under Icon glow, in the schema and on the tab
- pads page: [glow knobs] a Glow style write drops the old style's knobs and brings its own (LibKa0s#67)
- pads page: [shine] the blooms show only under Fluid glass, through the library (LibKa0s#67)
- pads page: [B9] Defaults puts the Icons rows back too, and its tooltip names them
- page pads: [polish] the page is titled Pad
- page pads: [polish] no user-facing string sends the player to a Comms Pad or Comms Dial page

### test_save_boxes.lua (34)

- save box: Lowest key level: typing, leaving and a page redraw store nothing and keep the text
- save box: Lowest key level: Enter stores the level, and so does the Save button
- save box: Lowest key level: Escape puts the stored level back and lets go of the keys
- save box: Lowest key level: a refused level is said in chat and stays in the box, not saved
- save box: Lowest key level: emptied and saved, that end has no limit
- save box: Lowest key level: unsaved text stays with its group and its end of the range
- save box: Lowest key level: a level written elsewhere shows, or waits under unsaved text
- save box: Highest key level: typing, leaving and a page redraw store nothing and keep the text
- save box: Highest key level: Enter stores the level, and so does the Save button
- save box: Highest key level: Escape puts the stored level back and lets go of the keys
- save box: Highest key level: a refused level is said in chat and stays in the box, not saved
- save box: Highest key level: emptied and saved, that end has no limit
- save box: Highest key level: unsaved text stays with its group and its end of the range
- save box: Highest key level: a level written elsewhere shows, or waits under unsaved text
- save box: a group that inherits its When shows its parent's stored levels, never unsaved text
- save box: Groups Name: unsaved text survives a redraw, and stays with its group
- save box: Groups Name: a refused value stays in the box, not saved
- save box: Pad Name: unsaved text survives a redraw, and stays with its pad
- save box: Pad Name: a refused value stays in the box, not saved
- save box: Dial Name: unsaved text survives a redraw, and stays with its dial
- save box: Dial Name: a refused value stays in the box, not saved
- save box: Pad X offset (px): unsaved text survives a redraw, and stays with its pad
- save box: Pad X offset (px): a refused value stays in the box, not saved
- save box: Dial Y offset (px): unsaved text survives a redraw, and stays with its dial
- save box: Dial Y offset (px): a refused value stays in the box, not saved
- save box: Whisper text keeps unsaved text through a redraw, and a profile switch drops it
- save box: a page's Defaults drops the unsaved text of a row it puts back, and keeps a Name's
- save box: a profile switch drops a group's unsaved key level
- save box: the callout editor's Name is a plain box, stored by the editor's own Save
- save box: every EditBox a settings file makes itself is a save box
- save box: Reset this pad's position drops that pad's unsaved offsets and no other's
- save box: General's Reset position drops every pad's unsaved offsets
- save box: Reset this dial's position drops that dial's unsaved offsets and no other's
- save box: General's Reset position drops every dial's unsaved offsets

### test_page_dials.lua (28)

- dials page: New dial makes a second dial holding every built-in, selects it, and builds QuickCommsDial2
- dials page: New dial takes the lowest free number, so a delete never leads to two names alike
- dials page: General has no Preview as (it is in Master controls); Enabled off takes the dial down
- dials page: Layout and animation writes slices per ring and where it opens; X and Y move the dial; Reset puts it back
- dials page: a refused X or Y says why and moves nothing
- dials page: Defaults puts the dial's rows back as one act, and keeps its key and position
- dials page: [dial rework] no Binding tab: the key is set in Options -> Keybindings alone
- dials page: Groups switches Categories and Flat, and reorders the dial's groups
- dials page: the remove glyph takes a group off the dial without asking and keeps the group
- dials page: Ring map lists the rings wedge by wedge, marking the one the dial opens on
- dials page: [final 20] at 12 slices per ring the Ring map names each wedge by its clock position
- dials page: Delete dial asks, then the dial is gone, its header released, and the page heals
- dials page: [final 11] the page's own plan builds are not timed as a surface's bake
- dials page: [B9] Icons follows Text, carries its headings once each, and writes the dial
- dials page: [glow knobs] a Glow style write drops the old style's knobs and brings its own (LibKa0s#67)
- dials page: [labels] Text shows or hides the wedges' names and styles them; off grays the font
- dials page: [slices] Wheel writes the fill and highlight and the pointer, Layout and animation the gap, each color with its class color
- page dials: [polish] Wheel tab has no Border heading; Slice gap is on Layout and animation
- page dials: [polish] Hub heading rows on the Wheel tab
- dials page: [slices] every slice texture the dial names ships under media/textures
- dials page: [paging] Paging sizes, spaces and colors the arrows and page indicators; the dial follows
- page dials: [paging] the indicator's background and border rows, their headings, ranges and defaults
- dials page: [wheel] Icon offset moves the icons in or out; 0 is the ring radius
- page dials: [polish] the Wheel tab holds the slices' paint, then the Hub and Pointer headings (settings rework P1)
- page dials: [polish] tabs read Layout and animation, Wheel, Paging, Text, Icons (settings rework)
- page dials: [polish] Icon offset is on the Icons tab, not Layout and animation
- page dials: [polish] the page is titled Dial
- page dials: [shine] the Wheel tab has a Shine heading

### test_flush_notes.lua (7)

- flush notes: the Dial page's General tab (the key line over Delete dial)
- flush notes: the Dial page's Groups tab (Drag to reorder over the list)
- flush notes: the Pad page's General tab, with the pad closed (the closed line over Show this pad)
- flush notes: the Pad page's Groups tab (Drag to reorder over the list)
- flush notes: the Groups page's General tab (the Restore line over its button)
- flush notes: the Groups page's Preview tab (the active line over the table)
- flush notes: the Groups page's When tab (the active line over Inherit; the hint over the drawers)

### test_check.lua (9)

- check: a seeded callout prints its line and channel
- check: a refused callout prints the reason
- check: an unknown id says so
- check: never calls SendChatMessage
- check: [final minor 4] unknown and send-time tokens are listed
- check: [final minor 4] solo with soloFallback=self says it would print locally
- check: [CA-M1-12] a ping-only or marker-only callout prints its line and bytes
- check: [CA-M2-10] a combined callout prints each action with its bytes, then the macro total
- check: [CA-M2-10] a skipped action says why; a locked Line names its lock

### test_reports.lua (7)

- reports: [AD-79-QC] /qc why is a report in the console, with one pointer in chat
- reports: [AD-79-QC] /qc check <id> is a report; a gone id is refused in chat
- reports: [AD-79-QC] a one-line check verdict is a short answer and stays in chat
- reports: [AD-79-QC] /qc probe and /qc probe ids are reports; clear and the combat refusal stay in chat
- reports: [AD-79-QC] /qc preview list is a report; preview off and a bad name stay in chat
- reports: [AD-79-QC] a report with logging on lands once and leaves logging on
- reports: [AD-79-QC] without LibKa0s a report prints its lines in chat, with no pointer

### test_send_guard.lua (13)

- guard: Decide is ok outside the window and guarded inside it
- guard: Remaining counts down to zero
- guard: the acting edge follows the key-down setting
- guard: every echo event maps to one chat type
- echo: our own echo consumes the oldest pending press of its type
- echo: another player's readable message is ignored
- echo: an unreadable sender is unknown, counts as the echo, and is never a drop
- echo: a message of another type or after the window matches nothing
- echo: Expire drops only presses older than the window, oldest first
- queue: a key replaces its earlier entry and keeps its place
- echo: [QF-04] only channel 1 is the General echo; an unreadable index is left to the sender rule
- echo: [CA-M2-4] a press's entries settle once, when every one has echoed
- echo: [CA-M2-4] Expire reports one drop per press: the first of its entries to expire

### test_sendengine.lua (51)

- sendengine: a send button is a named secure button registered for both edges
- sendengine: Arm sends exactly the line; Disarm clears both attributes and sends nothing
- sendengine: in combat, building, arming and disarming are declined, so nothing is blocked
- sendengine: RunOrQueue runs now out of combat
- sendengine: in combat the queue keeps the last write per key and drains once at combat end
- sendengine: [CA-M5-2] Queued says whether a key waits, until it drains or drops
- sendengine: Drop empties the queue and nothing runs at combat end
- sendengine: a failing queued entry is reported and the others still run
- sendengine: Teardown in combat holds one PLAYER_REGEN_ENABLED and releases it when it fires
- sendengine: [audit QC-06] the held stand-down registers through NS.SafeRegisterEvent, into NS.rejectedEvents
- sendengine: [audit QC-06] a refused hold raises nothing and keeps the teardown held
- sendengine: CancelTeardown releases the held registration without running it
- sendengine: the visibility driver is set out of combat and declined in it
- sendengine: [firewall] no other shipped file makes a secure call (spec §9)
- sendengine: [fix wave] the firewall's patterns catch every Secure* template and SetAttribute spelling
- sendengine: [D12] nothing calls SendChatMessage: the secure button is the one send path
- send: one press is one send and one pending echo, though the hook hears both edges
- send: [review 3] a double press in a boss: guarded, then dropped, with one note, never canceled
- send: the drop note follows behavior.dropNotes
- send: presses further apart than the guard are never guarded
- send: an unreadable sender counts as our echo and is never a drop
- send: another player's message on the channel is not our echo
- send: [QF-04] the player's own line on channel 1 is the General echo; on channel 2 it is not
- send: [QF-04] an unreadable channel index falls to the sender rule
- send: a disarmed button reports nothing and tracks nothing
- send: [QFE-E1] the player's CHAT_MSG_EMOTE is an emote press's echo; another player's is not
- send: a solo self-fallback prints locally and sends nothing
- send: onPress hears the verdict and the window
- send: every echo event is a declared feature event
- send: the stand-down cancels the echo timers and forgets the presses
- sendengine: [phase 4] a dial header is a named click handler for the down edge, hidden; none in combat
- sendengine: [phase 4] a wedge is wrapped before it is hooked, acts on the up edge, and only a left click is a press
- sendengine: [phase 4] attributes, frame refs and snippets are written out of combat only, never blocked
- sendengine: [keys] no override binding is written: a dial's key is WoW's own binding (modules/Dial.lua)
- send: [CA-M1-9] a ping-only press decides once, stamps once, dims once, and reports sent at once (D16)
- send: [CA-M1-9] in combat an armed ping-only button runs its macro, nothing blocked
- send: [CA-M1-9] an armed button with no action ticks nothing
- send: [CA-M1-9] the echo prints before the self line; the self line returns only with no action left
- send: [CA-M1-9] no file names C_Ping.SendMacroPing: a ping runs from the secure macro only
- send: [CA-M1-9] the tooltip's reasons name a callout with no action and a missing ping or marker command
- send: [CA-M1-10] no target: a ping and a mark each say so once, named, in and out of combat
- send: [CA-M1-10] a target that cannot be marked, and a raid member without rights, are named
- send: [CA-M1-10] pings off and a running cooldown print; the press's own ping never reads as cooldown
- send: [CA-M1-10] a secret target prints nothing, and PreClick writes no attribute
- send: [CA-M2-4] a Line and an emote await two echoes and report one sent
- send: [CA-M2-4] the emote's echo missing gives one dropped, and the note names the emote
- send: [CA-M2-4] a locked Line beside an emote prints its note and awaits only the emote
- send: [CA-M2-4] every action a locked chat action: print each, then no tick and no echo
- send: [CA-M2-4] a locked Line beside a ping ticks and reports sent at once
- send: [QCS-14] a press with logging off never joins its chat types for the debug line
- send: [QCS-14] a Thank click with logging off reads no attribute for the debug trail

### test_cooldown.lua (20)

- cooldown: Valid takes none, the default and whole seconds 0 to 60; For reads own, else the profile's
- cooldown: the profile row clamps into 0-60 whole seconds, and the callout row takes -1 as the default
- cooldown: a created callout keeps its cooldown, a copy too; a bad one is refused
- cooldown: Arm writes qc-cd, qc-cdkey and qc-cddown; no cooldown and Disarm write none
- cooldown: every send button is wrapped by the cooldown header, before its hooks
- cooldown: out of combat a second press inside the cooldown sends nothing, then one after it sends
- cooldown: a client with no restricted clock still refuses out of combat (the PreClick hold)
- cooldown: in combat the restricted snippet refuses a cooling press, with nothing blocked
- cooldown: in combat with no restricted clock the press sends and restarts the sweep (advisory)
- cooldown: a length changed while cooling holds both halves to the new length (QC-REV)
- cooldown: two buttons of one callout share it, and both show the sweep
- cooldown: a callout with none (0) keeps no sweep and never refuses
- cooldown: a pad bakes each callout's cooldown, and the profile's default reaches the rest
- cooldown: a pad press is refused inside the cooldown and a rebuild keeps the sweep running
- cooldown: a dial wedge has a round sweep, and its callout's cooldown refuses a second send
- cooldown: [TS-2] a previewed click sweeps every previewed button of that callout for its own cooldown, holds a second click with one line, and stamps no live cooldown
- cooldown: [TS-2] a test placeholder sweeps for the profile's Callout cooldown, and none at 0
- cooldown: [TS-REV] a previewed callout that would send nothing plays no preview sweep, as live it starts none
- cooldown: the popup's Cooldown shows Profile default, and Save writes a pick and the default back
- cooldown: Add saves the cooldown picked, None as 0

### test_macro.lua (16)

- macro: CleanMacro keeps the lines as typed, a leading / too, and drops blank lines and stray spaces
- macro: ValidMacro takes none and text whose lines fit 255 bytes on their own
- macro: a macro-only callout bakes its lines raw: no token filled in, no pipe escaped, no chat type
- macro: the Macro bakes last, after line, emote, ping and marker
- macro: the Macro gets what the other actions leave of 255; over it, only the Macro drops
- macro: a macro alone over 255 bytes bakes nothing and says why
- macro: a created callout keeps its macro cleaned, a macro-only callout passes the action rule
- macro: ForImport strips the macro, so a shared or imported callout never brings one
- macro: /qc set callout.macro stores the cleaned lines; clearing the last action is refused
- macro: the popup's Macro box sits after Ping and Raid marker; typing writes the draft, Save stores it
- macro: Add saves a macro-only callout; a macro past 255 bytes is refused by name
- macro: What it sends lists the macro's lines, its bytes, and a macro the others crowd out
- macro: a pad button arms the macro and its tooltip lists the lines
- macro: a previewed press prints that it would run the macro, one print per line
- macro: /qc check lists the macro's lines and bytes
- macro: a callout row's summary names the macro

### test_world_markers.lua (15)

- world markers: Compat reads /wm and /cwm with the localized ALL, nil when absent, secret or switched off
- world markers: 1 to 8 bake a bare /wm N (no @target: the player clicks the ground), 0 bakes /cwm All
- world markers: Clear all bakes the client's localized ALL
- world markers: the gate drops only this action, with noWorldMarker; a bad number is badWorldMarker
- world markers: the order is line, emote, ping, marker, world marker, macro
- world markers: the world marker counts against the Line's share of the 255-byte macro
- world markers: Library checks the number, counts it as an action, creates, copies and seeds it
- world markers: /qc set callout.worldMarker stores it, -1 clears it, and the last action is kept
- world markers: the popup draws World marker with none, Clear all and 1 to 8 as icons; Save stores the pick
- world markers: the tooltip, What it sends, the preview echo, /qc check and the Groups row name it
- world markers: [TS-2] a fresh profile's previewed World markers buttons echo their marker or Clear all, and the not-on-this-client line where the client has none
- world markers: in a raid without leader or assist a press says so; in a party it says nothing
- world markers: the set is the Raid marks' order with /wm's numbers, then Clear all, a library set
- world markers: a fresh profile's pad holds World markers between Raid marks and Pings
- world markers: schema step 24 gives a stored profile the set in its library only, once

### test_round8_sets.lua (15)

- round 8: [R8-QC2] Leader tools: seven leader chores as shipped macros, a library set in any group
- round 8: [R8-QC2] Loot and status: roll, tiebreak, AFK, DND and the stopwatch, always available
- round 8: [R8-QC2] Focus and assist: dungeons, keys, raids and arenas on Retail; dungeons and raids on WoW Forever
- round 8: [R8-QC2] every macro callout is valid, bakes its line then its macro, within 255 bytes
- round 8: [R8-QC2] seeding carries the macro; an import still strips it
- round 8: the four round 8 sets are library-only: in a fresh library, on no seeded pad or dial
- round 8: [R8-QC2] step 25 gives a stored profile the macro sets in its library only
- round 8: [R8-QC2] step 25 gives Pull in 10 its /countdown only where the copy is as shipped
- round 8: [R8-QC3] In Group and Solo callouts ship their further wordings, the first unchanged
- round 8: [R8-QC3] Social: eight friendly lines on Smart group, each with wordings and its emote
- round 8: [R8-QC3] every wording of every R8-QC3 callout bakes within 255 bytes
- round 8: [R8-QC3] seeding carries the wordings, a copy of its own
- round 8: [R8-QC3] step 26 adds Social to a stored library and wordings only to copies left as shipped
- round 8: [TS-3] a fresh profile's previewed Thanks and Hello echo their shipped wordings, a fresh one on each click, never twice running
- round 8: [TS-4] every shipped macro callout previews its line with the tokens mocked, then would run your macro: and its lines, and runs nothing

### test_autothank.lua (70)

- autothank: [CA-M4-4] Accept takes a stranger's helpful buff (isFromPlayerOrPlayerPet is any player's)
- autothank: [CA-M4-4] Accept rejects a harmful aura, an NPC's, no caster, and anything not plainly true
- autothank: [CA-M4-4] Accept needs a duration of at least 60 s: 59 and 0 (no expiry) are refused
- autothank: [CA-M4-4] Accept keeps a cooldown per caster and spell
- autothank: [CA-M4-4] Accept with raid-buffs-only takes only THANK_RAID_BUFFS
- autothank: [CA-M4-4] Accept's two mutes: strangers and known (friends and guild)
- autothank: [CA-M4-4] Fill fills {name} and {buff}, flattens control bytes and doubles pipes
- autothank: [CA-M4-4] Fill cuts at the budget on a UTF-8 boundary and never inside a doubled pipe
- autothank: [CA-M4-4] Fill refuses a text that starts with / and an empty text
- autothank: [CA-M4-4] Macro per mode: the THANK emote on the caster, a whisper, or both on two lines
- autothank: [CA-THX-2] the emote names the caster's bare name; the whisper keeps Name-Realm
- autothank: [CA-M4-4] Macro holds the whole macro to 255 bytes, the whisper's text cut to fit
- autothank: [CA-M4-4] Macro refuses a / text and an empty one; both keeps the emote
- autothank: [CA-M4-4] Macro reads the client's own /w through Compat: none refuses the whisper
- autothank: [QCS-2] Macro: default send, empty emote name, noEmote, both without /w, exact caps
- autothank: [CA-M4-5] the frame hears UNIT_AURA for the player alone, on in the open world
- autothank: [CA-M4-5] off, in a dungeon by default, or stood down, the frame hears nothing
- autothank: [CA-M4-5] a profile switch re-reads the thank settings
- autothank: [CA-M4-5] the stand-down unregisters the frame, and the stand-up re-uses it
- autothank: [CA-M4-5] the frame's UNIT_AURA reaches AT.OnAura with its payload
- autothank: [CA-M4-6] an added plain aura that passes Accept becomes a candidate, and is known
- autothank: [CA-M4-6] a full update re-snapshots the known set silently
- autothank: [CA-M4-6] removed ids leave the known set
- autothank: [CA-M4-6] a secret or non-table payload sets dirty and indexes nothing
- autothank: [CA-M4-6] in combat, or on the combat edge, it only marks dirty
- autothank: [PF-QC-01] each UNIT_AURA notes thankAura once, in combat and out, only while capture is on
- autothank: [CA-M4-6] stood down, or the content kind off, gives nothing
- autothank: [CA-M4-6] registering the frame snapshots the player's helpful auras silently
- autothank: [CA-M4-7] a buff in the edge window is not diffed at the edge, and is thanked after the fight
- autothank: [CA-M4-7] a secret payload in combat gives the new aura once at the end of combat
- autothank: [CA-M5-2] auras in combat file the after-combat diff once, with no function made per event
- autothank: [CA-M4-7] a /reload in combat with no RESTRICTION_CHANGED still diffs at PLAYER_REGEN_ENABLED
- autothank: [CA-M4-7] a still restricted read stays dirty and toasts nothing
- autothank: [CA-M4-7] the diff takes at most COMBAT_QUEUE candidates, newest first
- autothank: [CA-M4-7] expired or unreadable auras drop quietly
- autothank: [CA-M4-7] the diff waits while in combat or on the edge, and does nothing when clean
- autothank: [CA-M4-R2] buffs held before a /reload in combat are not thanked after the fight
- autothank: [CA-M4-R2] a known set kept across the fight still thanks the buff gained in it
- autothank: [CA-M4-9] five strangers give 3 toasts on screen and 2 queued, shown GAP apart
- autothank: [CA-M4-9] a toast names the caster and the buff, and starts the caster's cooldown
- autothank: [CA-M4-9] maxQueue drops the oldest waiting toast
- autothank: [CA-M4-9] no Show in lockdown: the host holds the payload and the pump waits
- autothank: [CA-M4-9] the stand-down clears the toast, the host's list and its pump
- autothank: [CA-M4-10] the combat edge holds the toast with no keepShown, while lockdown still reads false
- autothank: [CA-M4-10] nothing releases the toast at the start of combat
- autothank: [CA-M4-10] the end of combat releases the toast before the diff's own shows
- autothank: [CA-M4-10] a /reload in combat with no RESTRICTION_CHANGED is released by the combat-end hook
- autothank: [CA-M4-10] what the host held through combat is pumped after the release
- autothank: [CA-M4-10] Hold(true) and Pause() are never called through a fight
- autothank: [CA-M4-11] alpha is 1 until the last FADE seconds, then falls to 0
- autothank: [CA-M4-11] hover holds alpha at 1 and pushes the due time by what it held
- autothank: [CA-M4-11] leaving with under a second left gives one second
- autothank: [CA-M4-11] OnUpdate is hooked once per frame, and a new draw starts at full alpha
- autothank: [CA-M4-11] the fade does nothing in combat
- autothank: [CA-M4-11] the library hides the toast at DURATION
- autothank: [CA-M4-R1] a drag holds every toast's fade as the library holds its countdown
- autothank: [CA-M4-R1] the stand-down forgets a drag in progress
- autothank: [CA-M5-2] the toast's dragged spot is written through the schema seam, which refuses a bad point
- autothank: [CA-M5-2] a drag the combat edge cuts short holds no later toast's fade
- autothank: [CA-M4-12] the Thank click runs the macro of each mode
- autothank: [CA-THX-2] the debug log traces the caster, the armed macro and the click
- autothank: [CA-M4-12] a right-click never runs the macro
- autothank: [CA-M4-12] a Thank click stamps no guard, so the next pad press is not guarded
- autothank: [CA-M4-12] its result carries the toast key on the thank surface and touches no pad or dial
- autothank: [CA-M4-12] the whisper under chat lockdown prints its note and awaits no echo
- autothank: [CA-M4-12] both records two pending entries and gives one result
- autothank: [CA-M4-12] an empty thank-you text leaves the whisper unarmed, and the toast says why
- autothank: [CA-M4-12] Attach is called once per pool frame across reuses
- autothank: [CA-M4-12] a click removes its toast through SE.RunOrQueue
- autothank: [CA-M4-12] #19: a stranger's UNIT_AURA gives exactly one toast, naming the caster and the buff

### test_autothank_testmode.lua (11)

- autothank test mode: /qc test shows one sample toast, its Thank button a placeholder
- autothank test mode: [G-16] a real toast offered while test mode is on carries no tag
- autothank test mode: a frame that carried a real toast hides and disarms its secure button for the sample
- autothank test mode: test mode ended after lockdown began takes the sample down unblocked
- autothank test mode: the sample shows whether Auto-thank is on or off
- autothank test mode: ending test mode takes the sample down
- autothank test mode: Preview as shows no sample, and switching to it takes one down
- autothank test mode: the sample never fades away while test mode is on
- autothank test mode: real offers, the pump and the cooldowns are untouched
- autothank test mode: a reused pool frame is armed again for a real offer after the sample
- autothank test mode: test mode refused in combat shows no sample

### test_settings_review.lua (23)

- settings review: [D-1] an untouched profile's toast lasts 10 seconds at scale 1, silent
- settings review: [D-1] duration, scale and sound reach the toast, and a write keeps the range
- settings review: [D-1] a scale written in combat waits for the end of it
- settings review: [D-1] the test mode sample takes the scale and the sound
- settings review: [TS-2] the test mode sample on screen follows a new scale, Reset toast position and a profile switch
- settings review: [D-1] General: the switch, then Thank button and Toast, whose last line puts the toast back
- settings review: [D-1] the toast rows are grayed while auto-thank is off
- settings review: [D-2] by default a 59 second buff shows no toast, a 60 second one does, and the same one waits 600 seconds
- settings review: [D-2] both bounds move with their rows, on a write, a named reset and a profile switch
- settings review: [D-3] a send plays the whisper sound on Master by default, from the pad and from the dial
- settings review: [D-3] the picked sound and channel reach the call, and a pick nothing registers is the whisper
- settings review: [D-4] on by default, a pad button and a dial slice show their tooltip; off, neither does and the header's still shows
- settings review: [TS-3] Show callout tooltips rules the placeholders' and the previewed buttons' tooltips too
- settings review: [D-4] the cached switch follows a profile switch, and a login that finds it off
- settings review: [D-7] General's rows say what they do, whose they are and their default
- settings review: [D-16] with auto-thank off, every row under the switch is gray and says so
- settings review: [D-16] Whisper text is gray while only the emote is sent
- settings review: [D-16] each place box names its place
- settings review: [D-8..D-15] every member row says its default
- settings review: [D-9] Faded opacity is a percent, and gray while Fade is Never
- settings review: [D-10..D-15] a pixel row names its unit, and no label runs past 40 characters
- settings review: [D-10..D-15] a row a switch grays says what it needs
- settings review: [D-8] a control the page draws by hand says its default too

### test_sample_names.lua (9)

- sample names: the test-mode toast's caster is the library crowd's first person, seeded
- sample names: the sample toast's line names the crowd person
- sample names: with no LibKa0s-Sim-1.0 the toast falls back to the plain label
- sample names: no Sample*/Mock* name literal lives in the shipped code
- sample names: the guard is falsifiable, a planted name is flagged and an identifier is not
- sample names: [LibKa0s#138] Preview as draws {me} as the sample you, in the tooltip and the echo
- sample names: [LibKa0s#138] the edit preview draws {me} as the sample you too
- sample names: [LibKa0s#138] a live button still sends your own name
- sample names: [LibKa0s#138] with no LibKa0s-Sim-1.0 a preview's {me} is its mock

### test_dial_secure.lua (20)

- dial secure: the header is QuickCommsDial<n>, hidden until the toggle opens it; open, the dial owns Escape and 1-8
- dial secure: [exit] a group wedge opens its ring (the two-stroke); a callout wedge sends once and closes
- dial secure: [review 2] right click, Escape and the hub close without sending; the hub goes up a ring first
- dial secure: [review 5] the wheel turns pages; the number keys pick the shown ring's wedges
- dial secure: [exit] in combat the dial opens, switches rings and sends, with nothing blocked
- dial secure: open at the cursor anchors the hub to it; a dial with no ring opens nothing
- dial secure: [review 6] Open from the insecure side takes no key; the key still closes it; out of combat only
- dial secure: [final 1] a middle or side click on a callout wedge sends nothing and closes; on the hub it closes
- dial secure: [final 12] the down edge alone does nothing: no send, no ring switch, the dial stays open
- dial secure: [final 13] a page turn releases the number keys the new page has no wedge for
- dial secure: [final 2] opening one dial closes another that is open; closing it leaves no key bound
- dial secure: [firewall] no snippet writes an attribute; the ring on screen lives in the header's environment
- dial secure: [polish] catcher and SliceAt agree
- dial secure: [polish] an outside click closes a key-opened dial, in combat
- dial secure: [polish] display open shows no screen catcher
- dial secure: [polish] closing hides the screen catcher
- dial secure: [QF-01] a preview dial stays open on a callout pick; nothing is sent
- dial secure: [QF-01] in a preview the ring wedge, the hub, a right and a middle click still act
- dial secure: [QF-01] a live dial (no preview, or false) closes on a pick, in and out of combat
- dial secure: [QF-01] a reload from preview to live clears the flag

### test_preview.lua (45)

- preview: test mode turns on and off, announcing each edge once
- preview: a start in combat is refused with one line
- preview: the start of combat ends test mode, with one line
- preview: test mode still ends when lockdown has already begun at the combat edge
- preview: the stand-down ends test mode silently, and stood down a start is refused
- preview: [phase 3] Preview as Arena builds the pad from the arena snapshot, every button disarmed
- preview: [review 3] a previewed button sends nothing and reports nothing
- preview: [review 3] a previewed solo button never prints its self line, even with the self fallback
- preview: [review 3] combat ends it with one line, and the live buttons come back armed
- preview: [phase 3] refused in combat and while disabled, with one line each
- preview: [review 3] the stand-down ends it silently; closing the settings window leaves it on
- preview: [phase 3] test mode and Preview as are one switch at a time
- preview: Current previews where you are, disarmed, and follows a situation change
- preview: the settings row's choices are Off, then every preset in order
- preview: the menu: Current, each season dungeon as M+, each season raid at Mythic, Arena, each battleground, Solo
- preview: the menu's labels: dungeons and raids A-Z by name, Raid · Mythic · <raid>, BG - <name>, Solo
- preview: [phase 3] the Preview as row and `/qc preview` drive the same switch
- preview: [final 13] `/qc preview` reads the situation's name without regard to case
- preview: [final 10] a dungeon preview fills {dungeon}, and the header names the preview as its menu does
- preview: [echo] a previewed button prints [QC] /<slash> <resolved text>, and still sends nothing
- preview: [QFE-E1] a previewed emote button prints [QC] /e <resolved text>
- preview: [echo] the slash follows the channel the previewed situation resolves
- preview: [echo review 3] a padlocked previewed button echoes its line, naming no lock
- preview: [echo] a live button prints nothing extra
- preview: [echo] the edit preview echoes too, and a press in combat prints without writing
- preview: [echo] a previewed dial wedge prints the line too
- preview: [click] a token with no value right now prints its mock
- preview: [click] tokens with a value right now print it: the target, the marker, the key
- preview: [click] a group token reads as its mock outside a raid
- preview: [click] a callout that would send nothing says why, in the Groups page's words
- preview: [click] a previewed dial wedge prints the mocked line too
- preview: [click] a test-mode placeholder prints its label and that it is a placeholder
- preview: [click] no preview or test click reaches a send API, the guard or the echo tracker
- preview: [click] a live armed button is unchanged: it sends its line and prints nothing
- preview: [QF-01] a slice pick on a previewed, test or edit-preview dial echoes and leaves the dial open
- preview: [QF-01] after /qc preview off a pick on the live dial sends and closes it
- preview: [CA-M1-12] a previewed ping-only callout prints would ping Attack on your target
- preview: [CA-M1-12] a previewed marker-only callout prints the marker as its icon
- preview: [QC-23] a previewed Clear mark callout prints that it would clear the mark
- preview: [CA-M1-12] a skipped action shows its reason, and every entry is its own print
- preview: [CA-M2-6] a previewed combined callout prints each action, baked or skipped, in order
- preview: [CA-M2-6] a Line beside a marker: with no target the Line's %t prints its mock, the marker its icon
- preview: [TS-4] a click on a test placeholder plays the sent flash and the after-sending glow, and sends nothing
- preview: [TS-4] a previewed button flashes on a click too, and a live button's flash still waits for its result
- preview: [TS-4] a situation no group on the pad is for previews an empty pad, marked, with no button left behind

### test_edit_preview.lua (18)

- edit preview: every pad shows only the edited group, whatever its When says, and sends nothing
- edit preview: a battleground set shows its own callouts and every node, outside the battleground
- edit preview: every dial shows only the edited group
- edit preview: it ends back to the live pads, and Preview as and test mode come back after it
- edit preview: combat ends it with one line and the live buttons come back armed; a start in combat is refused
- edit preview: with Preview as on too, combat says so once
- edit preview: closing the settings window and the stand-down end it
- edit preview: a group deleted while previewed leaves the live pads
- edit preview: the why lines say the group is being edited
- edit preview: Preview while editing is a saved Behavior setting, on by default, drawn only in the Groups band
- edit preview: showing the Groups page previews the selected group; a pick follows; hiding the page ends it
- edit preview: [QC-PL-2] the page's show starts it a frame later, never in the show's own frame
- edit preview: the band's Preview while editing box sits under the picker and turns it off and on
- edit preview: the Groups page drawn in combat does not start it
- edit preview: it comes back when combat ends with the Groups page still on screen
- preview: [QC-05] the edit preview and Preview as draw every button and wedge exactly as live
- edit preview: [QF-02] 'Previewing: <group> (editing)' prints on a user start only
- edit preview: [QF-02] a dial wedge clicked through its ring's catcher with the Groups page shown echoes

### test_preview_window.lua (25)

- preview window: hidden until a preview starts; SetPreviewAs shows it with the dropdown on that situation
- preview window: the settings row starts it too and the dropdown follows the slash
- preview window: the dropdown lists every preset, Current first, and no Off
- preview window: picking in the dropdown switches the preview
- preview window: End preview, the close mark and Escape each end the preview and hide it
- preview window: a hidden parent does not end the preview
- preview window: combat ends it with the one line and hides the window
- preview window: test mode, the stand-down and `/qc preview off` hide it
- preview window: bare `/qc preview` opens it on Current; again keeps the situation
- preview window: bare `/qc preview` in combat refuses with one line and shows nothing
- preview window: `/qc preview list` changes nothing and shows no window
- preview window: a refused start never shows it
- preview window: closing the settings window keeps the preview and the window
- preview window: Escape list, strata, movable, and a position kept in the profile
- preview window: the dropdown's menu closes with the window
- preview window: degraded install previews without a window
- preview window: [QF-07] over the edit preview it is locked: dimmed, its controls off, a tooltip says why
- preview window: [QF-07] the dropdown follows the edited group's situation, and the pads bake under it
- preview window: [QF-07] the dropdown follows a When edited while the group is open
- preview window: [QF-07] EditPresetKey maps each kind of When
- preview window: the edit preview bakes a raid group at Mythic, else its own first difficulty
- preview window: [QF-02] End preview and the close mark end both and turn Preview while editing off
- preview window: [QF-02] Escape ends the edit preview for the session, the setting kept, until a new start
- preview window: [QF-02] the settings window closing hides it; a hidden UIParent ends nothing
- preview window: [QF-02] `/qc preview off` ends the edit preview too; with nothing on it writes nothing

### test_menu_selected.lua (2)

- menu selected: the Preview as dropdown's current situation stands off the other rows
- menu selected: the emote menu's ticked row paints selected, not a tick beside plain text

### test_coordinates.lua (11)

- coordinates: a live button bakes your position, and only a button that uses it re-bakes
- coordinates: a press after you moved re-arms through PreClick and sends where you are now
- coordinates: in combat a press writes nothing and sends the line it holds
- coordinates: the combat edge re-arms each re-baking button once, so a press in combat sends the pull's place
- coordinates: where the map does not show you, the token is dropped as any missing one
- coordinates: a Current preview's echo fills the position at the click
- coordinates: an edit preview's echo fills the position at the click
- coordinates: a previewed place that is not where you are prints <coordinates>
- coordinates: [CA-M2-3] a re-bake that pushes the Line over budget refreshes the press meta
- coordinates: [CA-M2-3] a re-bake where nothing bakes keeps the old macro and meta
- coordinates: [CA-M2-R1] a lockdown that comes on after a re-bake reaches the press

### test_master.lua (6)

- master: the frame defaults are spec §5.1's: always shown, scale and alpha 1; a new profile starts unlocked
- master: /qc unlock and /qc lock write the Lock frame row's path and confirm on one line
- master: the launcher's Locked and Test mode entries call the same handlers
- master: /qc test toggles test mode, and in combat says why it will not
- master: the Test mode row reads and writes the one switch, and Reset all ends it
- master: [LG-03] the composed Test mode row carries its own default, and a reset while off is silent

### test_pad_layout.lua (21)

- layout: horizontal puts a section's buttons on one row under the header
- layout: a titled section draws its label row first
- layout: [section header] opts.titleH above 0 fixes the title rows' height; 0 keeps it automatic
- layout: grid wraps at its column count; vertical is one column
- layout: the style sets the cell
- layout: [B3] narrow buttons never make the pad narrower than its header needs
- layout: [icon only] opts.minWidth is the pad's floor; without it the floor is MIN_PAD_W
- layout: [B1] a section title equal to the header's situation is not drawn; a tab's title is
- layout: [review] a larger Look font grows the button and title rows; the default size changes nothing
- layout: leftward growth mirrors the row; collapsed is the header alone
- layout: [B2] upward growth puts the header at the bottom and stacks the sections up from it
- layout: [B2] the pad's anchor is its growth edge; a drop is converted to that edge exactly
- layout: groups-as picks the sections: sections, merged, one tab at a time
- layout: the wheel steps tabs and wraps both ways
- layout: the visibility expression combines the master and the pad
- layout: the fade follows combat and the mouse, under the master alpha
- layout: [bg subgroups] a grid pad sets a parent's small child sections side by side
- layout: [bg subgroups] only one parent's children pack, only in a grid, only while they fit
- layout: [bg subgroups] packed rows mirror for left growth and stay bottom-aligned growing up
- layout: [window] the header row's height moves every row and is the collapsed pad's height
- layout: [button] a Button height above 0 is the labeled button's height; 0 is automatic; icon-only stays square

### test_dial_layout.lua (31)

- dial layout: every ring carries its key, the path of group and node ids down to it
- dial layout: four wedges sit on N, E, S and W, clockwise from the top
- dial layout: slices are Auto, 4, 6, 8 or 12; a page is 12 at most, 8 on a ring that holds rings
- dial layout: [auto] one wedge per item, evenly spaced clockwise from N
- dial layout: [review 5] more items than wedges go on plain pages, the rest on the last
- dial layout: [nav] a paged ring's pill, dots and arrows sit in one row under the disc and its labels
- dial layout: [hit] the Icon offset moves the wedges in; a bigger pointer sits further out
- dial layout: [exit] Categories with several groups opens on the ring of groups; a group wedge opens its ring
- dial layout: several groups open on the group ring; one group opens straight on it
- dial layout: [review 5] Flat puts every callout on the first ring, highest group first, paged
- dial layout: nothing to show is no ring at all; an empty group is left out
- dial layout: the pointer follows the cursor outside the dead zone
- dial layout: [final 6] a label is anchored by its side, wholly outside the disc; the ring title clears the N label
- dial layout: [final 20] past eight wedges each gets its own direction, as a clock position
- dial layout: a node set's ring has one slice per item under Auto: no empty slices
- dial layout: a node set's own callouts take one wedge, first, titled as the set
- dial layout: a fixed slice count pages a node set's ring like any ring
- dial layout: [bg subgroups] a set with many children pages its ring, its own wedge first
- dial layout: [icons] a ring entry carries its group's icon color, a send entry its callout's
- dial layout: [polish] fixed 4 places 1-4 items N; N,S; N,E,S; N,E,S,W
- dial layout: [polish] auto keeps its shapes from N
- dial layout: [polish] fixed 8 with 2 items fills N then clockwise
- dial layout: [polish] slice shift
- dial layout: [polish] auto cap
- dial layout: [polish] auto cap at 128 px pages the ring
- dial layout: [polish] SliceAt
- dial layout: [polish] Rings gives every unpinned item its place
- dial layout: [art] DL.ARC is gone; every dial texture the dial modules name ships
- dial layout: [autofit] automatic Icon offset keeps the icon's place in the slice at any radius
- dial layout: [autofit] automatic icon size scales with the ring and clamps
- dial layout: [autofit] auto cap reads the automatic reach and icon size

### test_surfaces.lua (39)

- surfaces: in a key the default pad's plan is the M+ set, baked to /p
- surfaces: [review 5] a refused callout is a slot with its reason and no line
- surfaces: a node battleground gives one section per node, baked to /i
- surfaces: a Say callout locked by an encounter lights the plan's lockdown chip
- surfaces: solo with the self fallback, a smart callout carries the text to print
- surfaces: the bake context fills {me} from the client
- surfaces: a disabled seeded set leaves the plan
- surfaces: the test plan is placeholder buttons that carry no line
- surfaces: test mode's placeholders wear the built-in callouts' names and icons
- surfaces: [TS-5] test mode's placeholders wear only the sets this client seeds
- surfaces: [TS-1] Test group 4 wears the Raid marks then the Pings faces, pad and dial
- surfaces: [TS-1] Test group 4's fourteenth face is the World markers' Clear all broom, and no marker art is worn twice
- surfaces: test mode's dial holds the four test groups
- surfaces: test mode writes nothing to the profile
- surfaces: the first situation read builds the default pad, armed and shown
- surfaces: ACTIVE_GROUPS_CHANGED is sent once per real change of a pad's active groups
- surfaces: [review 1] a situation change in combat queues: nothing blocked, stale shows, combat end rebuilds
- surfaces: [review 1] a profile switch in combat queues the new profile's pads
- surfaces: [fix wave] enabled in combat (a /reload mid-pull): combat end builds the pad, the queue empties
- surfaces: a setting written in combat waits for combat end, with the stale hint
- surfaces: an encounter lockdown in combat padlocks a Say button and lights the lockdown chip, nothing blocked
- surfaces: test mode draws placeholders that send nothing; combat start brings the live buttons back
- surfaces: if lockdown has already begun at the combat edge, test mode's end is queued, not blocked
- surfaces: disabled out of combat, every pad hides and every button disarms; enabled, they return
- surfaces: [review 2] disabled mid-combat: nothing blocked, one held registration, finished at combat end
- surfaces: [fix wave] disabled then enabled inside one combat: the pad is shown and armed after it
- surfaces: [phase 3] WhyLines names each shown group in order, then the locks
- surfaces: [phase 3] WhyLines in a key explains the seeded set's matched row; a preview says so
- surfaces: [icons] a slot carries its callout's icon color, a dial's group entry its group's
- surfaces: [nesting] a parent draws its own section, then one per child whose When matches
- surfaces: [nesting] a dial draws a parent's own callouts and a ring per child whose When matches
- surfaces: [nesting] a parent that draws nothing leaves its surface with nothing active
- surfaces: [inherit] a child that inherits shows wherever its parent's When matches, whatever its own says
- surfaces: [CA-M1-8] a slot carries its baked actions, chat types and locks; the skipped ones apart
- surfaces: [CA-M1-8] a ping-only and a marker-only callout arm; one whose only action was skipped does not
- surfaces: [CA-M1-8] RefreshLocks relocks each action and lights the chip when any is lockdown
- surfaces: [CA-M1-R4] the chip lights when a later action is lockdown and the first lock is not
- surfaces: [CA-M2-11] no addon file reads or writes slot.chatType or meta.chatType
- surfaces: [CA-M2-11] an armed button's meta carries chatTypes and no single chatType

### test_surface_steps.lua (12)

- surface steps: the first build draws nothing in its own frame, then its frames a few a step, then a pad, then the dials
- surface steps: a warm step makes at most Pad.WARM_CAP frames, and a warm pad draws making none
- surface steps: a burst of library writes in one frame is one run, and a write no surface shows draws nothing
- surface steps: a write to a callout the pad shows redraws the pad once, and keeps the dial when it does not show it
- surface steps: a forced reason (test mode) redraws every surface, moved or not
- surface steps: the combat-end drain draws nothing in the PLAYER_REGEN_ENABLED frame; the steps clear the hints
- surface steps: combat under a filed run holds the rest for combat's end, with the stale hint
- surface steps: the stand-down cancels a filed run
- surface steps: a request under a run files every surface again, drawn from the newest state
- surface steps: Flush takes every step left in the caller's frame; S.Print is the same for two builds
- surface steps: a pad disabled under a run already pruned is released when the run takes the request in
- surface steps: [TS-1] a mode ended at the combat edge draws the live surfaces before lockdown

### test_pad_render.lua (28)

- render: Dress builds a button's regions once, each its own object
- render: [audit QC-07] the button's padlock is the catalog's lock mark, tinted gold; the Blizzard art is the nil fallback
- render: an armed button shows its name, no channel letter, no lock, no dim; its tooltip names the channel
- render: [review 5] a refused button is dimmed and its tooltip says why
- render: a locked button shows the padlock and names the lock; RefreshLock follows the slot
- render: the style decides icon and label
- render: a test-mode button and a solo self-print button are not dimmed, and say what they do
- render: flashes take the result's color; the cooldown dims and clears
- render: the situation chip names the content, the dungeon and the key
- render: the header shows the lockdown chip and the stale hint on demand; no test label
- render: the drag-strip seam builds a hidden strip, and answers nil without the library
- render: [R3] the strip label is the pad's name, then PREVIEW or TEST MODE in green
- pad render: [phase 3] a previewed slot's tooltip shows its line and says it sends nothing
- render: [phase 5] a pad's Look is a font and a skin; the defaults are the skin a pad always wore
- render: [review] the skin's 1px inner line is kept only on the default flat 1px edge
- render: [review] a button's label runs to the button's right edge, on one line
- render: [phase 5] Use class color takes the player's class color and keeps the swatch's alpha
- render: [window] the section titles wear the Section header tab's font, gold by default
- render: [section header] SectionLook: no band by default, then the band's skin and the text's inset
- render: [icons] a glyph button is drawn in its color; the button repainted with another icon is white again
- render: [B3] a button's label is one line, and hidden when the button leaves it no room
- pad render: [shine] a look on the Buttons tab paints every button
- pad render: [shine] a rebuild that moved neither the look nor a button's size paints no shine
- pad render: [shine] the pad's look leaves the dial alone
- render: [QF-04] a General slot's tooltip names General in channel 1's color
- render: [CA-M1-12] a ping-only button's tooltip shows its line and no channel; a skipped one its reason
- render: [CA-M2-10] a combined button's tooltip lists each action, the channel under the Line only
- render: [CA-M2-10] a skipped action shows its reason in its place; a lock row per lock

### test_pad_looks.lua (21)

- pad looks: WoW Default's bands and window edge are no client art's white tint
- pad looks: WoW Default's bands never take the dialog art's size
- pad looks: WoW Default's window wears the dialog border art the Skin Tester shows, no other skin does (SF-QC-3)
- pad looks: WoW Default's buttons are the skin's red, no bar texture dimming it
- pad looks: a dial's page dots take no white ring under WoW Default
- pad looks: the Skin tab's texture override still reaches a button under WoW Default
- pad looks: WoW Default's real border style paints no white band
- pad looks: glass's bands and buttons draw a 1 px edge
- pad looks: midnight's bands and buttons draw a 1 px edge
- pad looks: contrast's bands and buttons draw a 1 px edge
- pad looks: obsidian's bands and buttons draw a 1 px edge
- pad looks: azeroth's bands and buttons draw a 1 px edge
- pad looks: a section band draws no edge while it follows, as the header draws none
- pad looks: Ka0s Default's bands stay undrawn
- pad looks: a following band never draws a skin's own border; a border the player sets draws as set
- pad looks: Ka0s Default's buttons are the fuller body, edge, texture and gloss
- pad looks: every skin's shine is a third lighter, a button's and a slice's alike
- pad looks: what reaches a button and a slice is the lighter strength
- pad looks: a player's stored Strength stands with the companion off
- pad looks: a stored Strength with no strength token is as stored
- pad looks: with the library absent a button stays flat and its stored Strength draws

### test_pad_header.lua (11)

- pad header: the header is the library's title band in every skin, borderless, the header itself clear
- pad header: the band and the header sit over the root, never level with its backdrop
- pad header: the header sits flush inside the window edge, down growth and up, in every skin
- pad header: the rows start under the band, and a collapsed pad is the band and its edges
- pad header: the text stays left, the marks right, each on the band's middle
- pad header: the collapse mark never stands taller than the row, down to Header height 14
- pad header: a skin switch in combat keeps the minimize mark's folded face
- pad header: a section band draws no band in any skin, so the header is the only band
- pad header: a section band the player dresses still draws what was stored
- pad header: the band stands down when the header's background stops following the skin, and comes back
- pad header: under a skin with no border of its own, a border set while following still draws

### test_pad.lua (47)

- pad: the default pad shows the M+ callouts, each button armed with its baked line
- pad: [review 5] a refused button is dimmed and disarmed: a click sends and reports nothing
- pad: [review 4] a hidden or locked pad still rebuilds; the driver hides; the strip stays hidden
- pad: a rebuild with fewer buttons parks the rest, disarmed, for the next
- pad: [registry] no file but Library writes a surface's point
- pad: the drag saves the point; locked or in combat it does not move; Reset position clears it
- pad: [fix 1] combat starting mid-drag ends the drag on the edge; the stop is never blocked
- pad: [fix 1] a drag caught after lockdown began is stopped and saved when combat ends
- pad: tabs show one section; the wheel steps them out of combat and is refused in it
- pad: collapse hides the buttons out of combat and is refused, with one line, in it
- pad: a send result flashes its buttons; a press dims every button for the guard window
- pad: the fade follows the mouse and combat through SetAlpha alone
- pad: Sync releases a pad no plan names: hidden, its buttons disarmed
- pad: [fix wave] a profile switch, a switch back and a profile reset each move the pad to that profile's point
- pad: [fix wave] a rebuild during a drag leaves the dragged frame where the cursor has it
- pad: [fix wave] a held drag survives a profile switch in combat: stopped at combat end, nothing blocked
- pad: [fix wave] a held drag on a stand-down in combat is stopped by the held teardown
- pad: [fix wave] a locked button's press is not tracked: no guard, no drop, one lock note
- pad: [fix wave] tabs switch on a wheel over a button or the pad, not only the header
- pad: [fix wave] in combat Reset position, Apply and Release do no protected work; combat end anchors
- pad: [review 5] too long, and solo with no fallback: dimmed, disarmed, the reason shown, a click does nothing
- pad: [phase 3] a held drag whose stand-down is canceled in the same combat is stopped at combat end
- pad: [phase 3] a new drag clears a stale held stop, so the next rebuild re-anchors
- pad: [phase 3] the header's tooltip says why each group shows, unless the player turned it off
- pad: [phase 5] the pad wears its Section header and Main window tabs: the titles' font, the edge and body
- pad: [window] the header wears its own block: gold outlined 16-point text over nothing by default, then what it is given
- pad: [window] the header's text starts at the section titles' left edge, in every growth
- pad: [icon only] the pad is as wide as its buttons when the header is narrower, else as the header needs
- pad: [icon only] a PvP match's lockdown chip, shown out of combat, widens the header row by itself
- pad: [button] a button wears the Buttons tab: the owner's default body, edge, label and size, then what it is given
- pad: [button] the button glow is off by default, then wraps the whole button in its style, and goes with the button
- pad: [review 5] a font or border this machine does not have draws the default, with no error
- pad: [B1] a group named as the header's situation draws no title row of its own
- pad: [B2] down growth pins the pad's top edge; the header is on top and the strip above
- pad: [B2] up growth pins the bottom edge, puts the header at the bottom and the strip below
- pad: [R3] the strip reads the pad's name and PREVIEW / TEST MODE, spans the pad, and shows while locked
- pad: [bg buttons] the strip matches the pad's width through a resize, and below an up-growing pad
- pad: [section header] each title sits on a band its row wide, dressed by the Section header tab
- pad: [R4] each drawn title takes a right-click to edit its group; a left-click does nothing
- pad: [R4] the title's tooltip says Right-click to edit this group
- pad: [R4] in tabs mode the tab's title edits the group the tab shows; the wheel moves it
- pad: [R4] merged pads, collapsed pads and test mode's placeholder groups have no title to click
- pad: [bg subgroups] Alterac Valley draws its nineteen objectives two to a row, each title its block wide
- pad: [polish] header reads Quick Comms: World
- pad: [polish] header reads Quick Comms: M+ · Windrunner Spire +14
- pad: [F-006] a rebuild that moved no line rewrites no button's type or macrotext
- pad: [F-006] after a rebuild, every button outside the active set carries no type and is not armed

### test_pad_fold.lua (10)

- pad fold: a fold hides every button and leaves the header; an expand gives the same box back
- pad fold: a fold writes no saved point and no layout, and the anchor stays on the growth edge
- pad fold: combat refuses a fold and an expand with one line and touches no protected frame
- pad fold: a left click on the header row folds and expands; another button does not
- pad fold: the header's minimize mark is the library's stock mark, and a click folds and expands
- pad fold: the folded state is the pad.collapsed profile row, and a stored fold comes back folded
- pad fold: a fold writes the collapsed key alone, never the pad's size, point or look
- pad fold: the mark's face turns only when the state changes, not on every rebuild
- pad fold: /qc set pad.collapsed in combat is stored and laid out when combat ends
- pad fold: [TS-4] a folded pad keeps the TEST MODE handle label in test mode and PREVIEW under Preview as, shows no placeholder, and test mode writes no pad.collapsed

### test_pad_close.lua (21)

- pad close: a pad's drag strip carries all three marks, [?][settings][close]
- pad close: each strip mark says its own words, never the strip's description
- pad close: the strip's X hides that pad, keeps its settings and says how to bring it back
- pad close: the strip's settings mark opens this pad's own page, the pad picked
- pad close: a right-click anywhere on the strip opens what its gear opens, this pad's page
- pad close: the Pad page's Edit picks the pad and opens the page
- pad close: /qc show brings a closed pad back as it was
- pad close: /qc show also ends /qc toggle's hide
- pad close: Show window reads off when every pad is closed, and one click brings them back
- pad close: Show window hides first while one pad of two still shows, then shows both
- pad close: the Pad page's Show this pad brings back that one pad
- pad close: test mode still shows a closed pad, and it hides again when test mode ends
- pad close: the diagnostics name the pads closed on this character
- pad close: the header row's X hides that pad and keeps its settings, as the strip's does
- pad close: the header row's settings mark opens this pad's own page
- pad close: the header row's lock calls the one lock seam and follows the lock's state
- pad close: the lock mark draws the lock or unlock art for its state, and GetArt says which
- pad close: a pad closed in one profile leaves the same id in another profile shown
- pad close: a profile reset forgets the pads closed in that profile
- pad close: deleting a closed pad drops it from the closed set
- pad close: in test mode the X says the pad hides when test mode ends, and a second click says so too

### test_fade.lua (15)

- fade: General > Window carries the library's three fade rows on the profile, on at 0.2 s
- fade: the profile's window table is this addon's fade config, read at every fade
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: a new Tool window scale reaches the open debug console at once
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a composed row's tooltip says its default once
- fade: the Preview as window fades in from 0 to its resting alpha
- fade: ending the preview fades the window out; it reads hidden at once and hides at the end
- fade: a preview started during the fade-out reverses it; the window is never hidden
- fade: 0 s and the setting off show and hide the Preview as window at once
- fade: a pad shown again fades in to its resting alpha; hiding it is immediate
- fade: a pad's fade-in ends at Master alpha, and an alpha change mid-fade does not snap it
- fade: a pad that stays hidden is never shown for a frame, and nothing fades in combat
- fade: [TS-5] test mode and Preview as fade in a pad its visibility hid; ending them hides it at once; the strip's mode label stays opaque
- fade: the callout popup fades in on Open and closes at once

### test_pad_place.lua (4)

- pad place: the strip is built on the place spec, its extent the pad's root, its side the growth's
- pad place: every move path places the strip: the layout pass, a drag stop, a reset, a profile change
- pad place: a down-growing pad at the top of the screen flips its strip below; a drag away flips it back
- pad place: a position reset re-places the strip off a flipped side

### test_dial.lua (43)

- dial: Apply builds QuickCommsDial<n> with a ring per page, each callout wedge armed with its baked line
- dial: a refused callout is a dimmed, disarmed wedge; a ring wedge is disarmed
- dial: [audit QC-07] a wedge's padlock is a catalog mark, with the Blizzard art as the nil fallback (the hub's close retired)
- dial: the hub shows the lockdown chip and the stale hint, test mode its strip; the pointer runs only while open
- dial: a press dims every wedge and button for the guard window; a drop stays red long enough to reopen and see
- dial: Release closes, disarms and forgets a dial; HideAll also releases the keys
- dial: Sync applies each planned dial at its place in the order, and opens dial 1 in test mode
- dial: the first situation read builds the default dial, closed; its key is WoW's own binding
- dial: [keys] a key set in Options -> Keybindings is the dial's key; a dial past the fourth has none
- dial: [exit] in Arathi Basin the dial opens on the groups; the set, Lumber Mill, then INC sends
- dial: [exit] on a raid boss the dial opens and a click on a wedge sends, with nothing blocked
- dial: [exit] the Categories two-stroke: a group wedge opens its ring, a callout wedge sends
- dial: [QC-23b] a fresh dial's ring of groups ends with Raid marks, World markers and Pings; a mark wedge marks the target
- dial: test mode opens dial 1 with placeholder wedges that send nothing, and takes no key
- dial: [TS-1] test mode docks the library's TestStrip on dial 1's top edge, outside it, and the hub drops TEST MODE
- dial: [G-17] Preview as wears the amber strip naming the situation, and the hub drops PREVIEW
- dial: [G-17] the edit preview's strip names the edited group, and test mode's line comes back after it
- dial: [TS-1] the strip's box spans the disc and follows a radius change
- dial: combat start ends test mode and the live dial comes back closed
- dial: [review 6] test mode ended by a combat whose lockdown began first: no key held, closed at combat end
- dial: Preview as opens dial 1 on the previewed situation, and its wedges send nothing
- dial: [review 3] a wedge change in combat waits for combat end, behind the hub's stale hint; the key works
- dial: [review 1] the key opens nothing where no group is active, and is the game's again while disabled
- dial: [review 3] disabled in combat with the dial open: nothing blocked; combat end hides it and frees the key
- dial: [keys] a profile switch keeps the key: it is WoW's binding, never the profile's
- dial: Reset position puts every pad and dial back, through their point rows, on one line
- dial: the hub's tooltip says why each group shows, unless the player turned it off
- dial: Bindings.xml is Toggle Comms Pads, then Open Comms Dial 1 to 4, all in the Ka0s Quick Comms category
- dial: [keys] Toggle Comms Pads runs exactly /qc toggle's handler, from a key bound in WoW's menu
- dial: the key bindings menu's click opens the dial, even while it is hidden
- dial: [final 2] two dials: opening the second closes the first, and the number keys go with it
- dial: [final 5] test mode opens dial 1 once: a rebuild keeps it open, and after the player closes it, closed
- dial: Arathi Basin's ring has six slices: its own wedge at N, then the nodes A-Z
- dial: a four-slice dial pages Arathi Basin's ring; on six every node shows, and the number keys pick from N
- dial: [icons] a wedge draws its glyph in its color; repainted untinted, it is white again
- dial: [rework] a paged ring turns with its arrows and the Left and Right keys; its dots mark the page
- dial: [rework] wedges have no backdrop; the slices, the wedges and their hit squares follow the ring radius
- dial: [slices] each place is a tinted slice; the slice the cursor points into lights, anywhere but the hub
- dial slices: [polish] no border lines are drawn
- dial slices: [polish] a gap shifts each fill outward along its bisector
- dial slices: [perf] a reopen on the slice last lit leaves the highlight where it is; a rebuild moves it
- dial: [F-006] an unchanged rebuild rewrites no wedge's line; a wedge left out carries no type
- dial slices: [polish] gap 0 draws as before

### test_dial_catcher.lua (13)

- dial: [polish] a click near the hub sends the lit slice, in combat
- dial: [polish] a click with a modifier held still sends the slice, in combat
- dial: [polish] just outside the hub's circle, on a diagonal, the slice lights and clicks, in combat
- dial: [polish] a click inside the hub's circle runs the hub, any modifier held, in combat
- dial: a right click on a slice goes up a ring, and does nothing on the first ring, in combat
- dial: a key open shows the ring and page the dial was last closed on, through a rebuild
- dial: [polish] the hub's hover shows from the tracker inside its circle and clears outside
- dial: [polish] the dial's key still opens and closes it with the header's mouse off, in combat
- dial: [polish] a click on an empty place does nothing; in the hub it sends nothing
- dial: [polish] hovering anywhere in a slice shows its tooltip
- dial: [polish] wedges take no mouse; keys still click by name
- dial: [polish] a built dial closes on a click outside it, in combat
- dial: [polish] a ring hidden under the hover clears its slice, tooltip and hover glow

### test_dial_look.lua (16)

- dial: [paging] the indicators sit on a rounded background sized to the row; off hides it
- dial: [paging] every dot and the pill has a border, its size plus twice the Dot border; 0 draws none
- dial: [front] the hub, its circle and the pointer draw over the slices
- dial: [tooltip] a wedge's tooltip sits outside the dial: beside it, the span the disc, labels and offset
- dial: [pointer] the pointer is a catalog glyph, sized, colored and placed by the Slices tab, and can be off
- dial: [labels] the Label offset moves every label out from the center; the title and the page row follow
- dial: [polish] default hub is a solid gold circle of 24 on a 32 backdrop with a 1 px rim, no red X
- dial: [polish] hub style solid draws the backdrop rim when its border size is set
- dial: [polish] hub style ring is a hollow ring of the circle size and line width
- dial: [polish] hub style target is a ring with a center dot
- dial: [polish] hub style rimmed is a filled circle on a backdrop with its own rim
- dial: [polish] hub size moves the inner edge everywhere
- dial: [polish] group labels take their font and hide when off
- dial: [art] RingTexture picks the nearest step
- dial: [art] the hub draws textures, not segments
- dial: [art] the pill is three pieces with round ends

### test_tooltips.lua (27)

- tooltips: only core/TooltipSetup.lua leases LibKa0s-Tooltip-1.0 (library-stack-§7)
- tooltips: no own tooltip is owned on the cursor or at a corner; every SetOwner is ANCHOR_NONE
- tooltips: with the geometry unreadable, the seam attaches above the element
- tooltips: with LibKa0s absent the seam owns at ANCHOR_NONE and attaches above, with no error
- tooltips: [pad] a button's tooltip opens beside the whole pad (PlaceBeside, the pad's group)
- tooltips: [pad] the drag strip is in the pad's group while it shows
- tooltips: [pad] a section title's tooltip opens beside the pad (a body element)
- tooltips: [pad] the header row's Why is this showing? is chrome: attached above the header
- tooltips: [pad] the wheel's combat refusal is attached above the header
- tooltips: [dial] a wedge's tooltip opens right of the whole dial, top level with the wedge, 2 px off
- tooltips: [dial] the hub's and a page arrow's tooltips open beside the dial too
- tooltips: [dial] Beside, prefer left tries the left first; Tooltip offset widens the span
- tooltips: [dial] a ring title or a page row wider than the labels widens the span
- tooltips: [preview window] the dropdown's and End preview's tooltips open beside the window
- tooltips: [preview window] locked, a title mark's tooltip is attached above it (chrome)
- tooltips: [callout popup] the token glyph's tooltip opens beside the popup, not beside its catcher
- tooltips: [migration 21] a dial's retired Above or Below side becomes Beside; the old default offset 0
- tooltips: [migration 21] the runner moves a stored schemaVersion 20 profile's Above to Beside
- tooltips: [lines] a pad button's, a section title's, the header's Why and the wheel's refusal
- tooltips: [lines] a dial page arrow's and the dial hub's
- tooltips: [lines] the Preview as window's: a title, its body, then the typed command unwrapped
- tooltips: [leave] leaving each element hides the tooltip it owns
- tooltips: [placeor] the seam's two placers are the library's one PlaceOr chain
- tooltips: [showlines] every titled tooltip is the library's ShowLines in the owner's skin
- tooltips: [showlines] the dial's span and side, and the Preview as window's typed line
- tooltips: [showlines] with LibKa0s absent the seam still draws the title and the lines, attached above
- tooltips: [leave] leaving an element leaves alone a tooltip another frame has taken since

### test_anim.lua (46)

- anim: a new dial carries the shipped defaults, on for everyone, and a pad has no animation
- anim: step 12 fills every stored dial, keeps a key already there, and leaves pads alone
- anim: the runner takes an old profile's dials to the defaults and writes no pad's
- anim: step 14 takes a stored pad table from every profile that ran step 12, and nothing else
- anim: each knob writes its own key and nothing else, on the surface it names
- anim: a style or duration out of range is refused or clamped
- anim: the hidden poses match the owner's rulings
- anim: an ease lands exactly, decelerating into an open and accelerating out of a close
- anim: the Fan is whole at rest, gone when hidden, and sweeps in order
- anim: an open plays, holds the real frame and lands with it back
- anim: a close mid-open reverses from where it stands, with no jump
- anim: a reopen mid-close reverses from where it stands and lands at rest
- anim: rapid toggling ends on the last call, nothing left held
- anim: None on one phase snaps that phase and leaves the other playing
- anim: a capture with nothing to draw snaps, and never holds the frame
- anim: the stand-down leaves no track and no OnUpdate running
- anim: the emphasis is heard only on a close, and an open clears it
- anim: a reopen during a send starts the sent slice from where it stands, at rest
- anim: settling a place a pose does not have is nothing to do
- anim: a missing key reads its own phase's default
- anim: every leg hands the text its scale, a reversal from where it stands
- anim: the emphasis tells the text once, over the close's time left
- anim: a Snap leaves no emphasis behind
- anim: a step draws with how far along it is, so the pulse moves
- anim: step 12 walks past a damaged surface and a damaged list
- anim: step 12 reads a stored false as kept
- anim: step 12 runs for every stored profile, not the active one
- anim: two dials never share their anim table
- anim: the rows are the owner's: Open and Close on the dial's Layout and animation tab, knobs only while they apply
- anim: a close never holds a frame that is already down, and a snap off no track releases nothing
- anim: step 12 takes a value that is no profile quietly
- anim pose: every style is hidden at 0 and whole at 1, and rests as A.Rest
- anim pose: Rotate and scale is the mockup's
- anim pose: Back overshoots and Bounce rebounds, both landing exactly, as the mockup's
- anim pose: a per-place style fills one entry per place, zero-based as the mockup, and fades the hub on its own
- anim pose: a style hears its config, for a direction
- anim pose: A.Pose and A.Lerp write into a buffer, with no table per tick
- anim pose: a buffer left by a per-place style answers no places for a whole-dial one
- anim pose: A.Lerp walks every key and every place, a missing side at rest
- anim pose: A.Unease undoes A.Ease in e, and a knot is found each way
- anim pose: a track plays a style's curve on the same e as the mockup, up an open and down a close
- anim pose: a reversal between two styles starts from the pose, every place of it, and lands on the new one
- anim pose: a reversal's time is the e left to travel, floored
- anim pose: knots break a fresh curve into linear legs, each from its own pose, and turn once
- anim pose: a reversal is one plain leg, whatever the knots
- anim pose: Rotate and scale is offered for both phases, knobs included

### test_anim_styles.lua (140)

- anim style: the dropdown offers None and every style, the same list for the open and the close
- anim style: the labels are the owner's
- anim style: every moving style's Duration shows, on both phases, and None hides it
- anim style: the defaults are the owner's, on a slider still 0.1 to 2 in 0.1 steps
- anim style: every value of the mockup's motion, up to the extras
- anim style: Scale and fade is the Scale pose with a full-length fade
- anim style: Shatter wraps its seeds on a ring wider than the mockup's eight
- anim style: an overshoot's text overshoots: Pop and Stagger pop declare their knots
- anim style: Slide's Direction reads as motion: Up rises into place and leaves upward
- anim style: a Slide with no direction, or a damaged one, rises as the mockup does
- anim style: Direction is a row per phase, shown only on Slide, each writing its own key
- anim style: step 15 moves a phase only as a pair, its style and duration both on the old default
- anim style: step 16 moves the spiral pair to the new default, and every other Scale and fade to Scale in and fade
- anim style: 15 then 16 lands a pre-15 profile on the new defaults, with nothing naming a retired style
- anim style: the runner moves every stored profile once, and the stamp holds a later pick
- anim style: Prepare fills a stored dial's Direction, so a settings read never finds it missing
- anim style: a profile from before step 12 lands on the new defaults, not the old
- anim style fade: rests whole at 1 and shows nothing at 0
- anim style fade: an open and a close each land with nothing stuck
- anim style fade: a reversal starts from the pose, both ways, and lands
- anim style fade: a send fires at once and its slice stays bright where it rests
- anim style fade: combat is the same, with nothing refused, and a stand-down lands it
- anim style fade: leaves nothing on the ghost for the next style, and never touches it
- anim style fade: text keeps the Vertex route, with no width
- anim style fan: rests whole at 1 and shows nothing at 0
- anim style fan: an open and a close each land with nothing stuck
- anim style fan: a reversal starts from the pose, both ways, and lands
- anim style fan: a send fires at once and its slice stays bright where it rests
- anim style fan: combat is the same, with nothing refused, and a stand-down lands it
- anim style fan: leaves nothing on the ghost for the next style, and never touches it
- anim style fan: text keeps the Vertex route, with no width
- anim style scale: rests whole at 1 and shows nothing at 0
- anim style scale: an open and a close each land with nothing stuck
- anim style scale: a reversal starts from the pose, both ways, and lands
- anim style scale: a send fires at once and its slice stays bright where it rests
- anim style scale: combat is the same, with nothing refused, and a stand-down lands it
- anim style scale: leaves nothing on the ghost for the next style, and never touches it
- anim style scale: text keeps the Vertex route, with no width
- anim style scaleAndFade: rests whole at 1 and shows nothing at 0
- anim style scaleAndFade: an open and a close each land with nothing stuck
- anim style scaleAndFade: a reversal starts from the pose, both ways, and lands
- anim style scaleAndFade: a send fires at once and its slice stays bright where it rests
- anim style scaleAndFade: combat is the same, with nothing refused, and a stand-down lands it
- anim style scaleAndFade: leaves nothing on the ghost for the next style, and never touches it
- anim style scaleAndFade: text keeps the Vertex route, with no width
- anim style rotateScale: rests whole at 1 and shows nothing at 0
- anim style rotateScale: an open and a close each land with nothing stuck
- anim style rotateScale: a reversal starts from the pose, both ways, and lands
- anim style rotateScale: a send fires at once and its slice stays bright where it rests
- anim style rotateScale: combat is the same, with nothing refused, and a stand-down lands it
- anim style rotateScale: leaves nothing on the ghost for the next style, and never touches it
- anim style rotateScale: text keeps the Vertex route, with no width
- anim style spiralOut: rests whole at 1 and shows nothing at 0
- anim style spiralOut: an open and a close each land with nothing stuck
- anim style spiralOut: a reversal starts from the pose, both ways, and lands
- anim style spiralOut: a send fires at once and its slice stays bright where it rests
- anim style spiralOut: combat is the same, with nothing refused, and a stand-down lands it
- anim style spiralOut: leaves nothing on the ghost for the next style, and never touches it
- anim style spiralOut: text keeps the Vertex route, with no width
- anim style spiralIn: rests whole at 1 and shows nothing at 0
- anim style spiralIn: an open and a close each land with nothing stuck
- anim style spiralIn: a reversal starts from the pose, both ways, and lands
- anim style spiralIn: a send fires at once and its slice stays bright where it rests
- anim style spiralIn: combat is the same, with nothing refused, and a stand-down lands it
- anim style spiralIn: leaves nothing on the ghost for the next style, and never touches it
- anim style spiralIn: text keeps the Vertex route, with no width
- anim style orbit: rests whole at 1 and shows nothing at 0
- anim style orbit: an open and a close each land with nothing stuck
- anim style orbit: a reversal starts from the pose, both ways, and lands
- anim style orbit: a send fires at once and its slice stays bright where it rests
- anim style orbit: combat is the same, with nothing refused, and a stand-down lands it
- anim style orbit: leaves nothing on the ghost for the next style, and never touches it
- anim style orbit: text keeps the Vertex route, with no width
- anim style burst: rests whole at 1 and shows nothing at 0
- anim style burst: an open and a close each land with nothing stuck
- anim style burst: a reversal starts from the pose, both ways, and lands
- anim style burst: a send fires at once and its slice stays bright where it rests
- anim style burst: combat is the same, with nothing refused, and a stand-down lands it
- anim style burst: leaves nothing on the ghost for the next style, and never touches it
- anim style burst: text keeps the Vertex route, with no width
- anim style stagger: rests whole at 1 and shows nothing at 0
- anim style stagger: an open and a close each land with nothing stuck
- anim style stagger: a reversal starts from the pose, both ways, and lands
- anim style stagger: a send fires at once and its slice stays bright where it rests
- anim style stagger: combat is the same, with nothing refused, and a stand-down lands it
- anim style stagger: leaves nothing on the ghost for the next style, and never touches it
- anim style stagger: text keeps the Vertex route, with no width
- anim style pop: rests whole at 1 and shows nothing at 0
- anim style pop: an open and a close each land with nothing stuck
- anim style pop: a reversal starts from the pose, both ways, and lands
- anim style pop: a send fires at once and its slice stays bright where it rests
- anim style pop: combat is the same, with nothing refused, and a stand-down lands it
- anim style pop: leaves nothing on the ghost for the next style, and never touches it
- anim style pop: text keeps the Vertex route, with no width
- anim style slide: rests whole at 1 and shows nothing at 0
- anim style slide: an open and a close each land with nothing stuck
- anim style slide: a reversal starts from the pose, both ways, and lands
- anim style slide: a send fires at once and its slice stays bright where it rests
- anim style slide: combat is the same, with nothing refused, and a stand-down lands it
- anim style slide: leaves nothing on the ghost for the next style, and never touches it
- anim style slide: text keeps the Vertex route, with no width
- anim style drop: rests whole at 1 and shows nothing at 0
- anim style drop: an open and a close each land with nothing stuck
- anim style drop: a reversal starts from the pose, both ways, and lands
- anim style drop: a send fires at once and its slice stays bright where it rests
- anim style drop: combat is the same, with nothing refused, and a stand-down lands it
- anim style drop: leaves nothing on the ghost for the next style, and never touches it
- anim style drop: text keeps the Vertex route, with no width
- anim style squash: rests whole at 1 and shows nothing at 0
- anim style squash: an open and a close each land with nothing stuck
- anim style squash: a reversal starts from the pose, both ways, and lands
- anim style squash: a send fires at once and its slice stays bright where it rests
- anim style squash: combat is the same, with nothing refused, and a stand-down lands it
- anim style squash: leaves nothing on the ghost for the next style, and never touches it
- anim style squash: text keeps the Vertex route, with no width
- anim style flip: rests whole at 1 and shows nothing at 0
- anim style flip: an open and a close each land with nothing stuck
- anim style flip: a reversal starts from the pose, both ways, and lands
- anim style flip: a send fires at once and its slice stays bright where it rests
- anim style flip: combat is the same, with nothing refused, and a stand-down lands it
- anim style flip: leaves nothing on the ghost for the next style, and never touches it
- anim style flip: text keeps the Vertex route, with no width
- anim style shatter: rests whole at 1 and shows nothing at 0
- anim style shatter: an open and a close each land with nothing stuck
- anim style shatter: a reversal starts from the pose, both ways, and lands
- anim style shatter: a send fires at once and its slice stays bright where it rests
- anim style shatter: combat is the same, with nothing refused, and a stand-down lands it
- anim style shatter: leaves nothing on the ghost for the next style, and never touches it
- anim style shatter: text keeps the Vertex route, with no width
- anim style flash: rests whole at 1 and shows nothing at 0
- anim style flash: an open and a close each land with nothing stuck
- anim style flash: a reversal starts from the pose, both ways, and lands
- anim style flash: a send fires at once and its slice stays bright where it rests
- anim style flash: combat is the same, with nothing refused, and a stand-down lands it
- anim style flash: leaves nothing on the ghost for the next style, and never touches it
- anim style flash: text keeps the Vertex route, with no width
- anim style: Flash blooms through the ring and goes out with the landing
- anim style: the shipped defaults open and close by Rotate and scale, on the dial
- anim style: a Slide's direction reaches the real track, phase by phase
- anim style: step 17 merges the scales, keeps durations and everything else, and is idempotent

### test_anim_surfaces.lua (42)

- anim dial: a key open plays over a live dial, and it lands with the real alpha back
- anim dial: a close plays out after the header is already down
- anim dial: the ghost mirrors the ring and takes the fills as places
- anim dial: in combat it plays the same and nothing protected is touched
- anim dial: a tap-and-release send fires at once, mid-open, and its slice is emphasized
- anim dial: a cancel has no emphasis
- anim dial: a page or ring change during an open snaps, with the real alpha back
- anim dial: the way back from a hidden UIParent is no open
- anim dial: a rebuild drops a held quiet show
- anim dial: None on the open leaves the close, and None on the close leaves the open
- anim dial: a rebuild closes silently, and a shut dial's rebuild plays nothing
- anim dial: the preview dial animates its first open, not a rebuild's reopen
- anim dial: the stand-down leaves the dial's track off and its alpha whole
- anim dial: nothing here writes a protected call on the header
- anim dial: an open scales the text by its own animation, and the landing stops it
- anim dial: a reversal restarts the text from the art's scale, with the art
- anim dial: a send's slice swells its own text, and the rest keep collapsing
- anim dial: the stand-down leaves no text scaling running
- anim dial: a Fan moves no text at all
- anim dial: the ghost's text never carries a width
- anim compat: the Vertex shim answers nothing when any piece is missing
- anim compat: the stretch shim answers nothing when any piece is missing
- anim dial: Rotate and scale turns the real ring's fills on the ghost and leaves its icons upright
- anim dial: Rotate and scale reverses, sends and stands down as every style does, in combat too
- anim dial: a lit slice's highlight goes with its place on the ghost
- anim pad: a pad has no track, and its driver shows and hides it at once
- anim pad: its alpha paths answer as before: master opacity, fade, hover, and combat
- anim pad: a release and a rebuild touch no animation state
- anim pad: nothing in a pad's code names the animations
- anim ghost: no rect yet snaps instead of guessing
- anim surfaces: a dial reads its own instance's settings, and the kind's defaults when it has none
- anim surfaces: a rebuild's close starts no close at all
- anim surfaces: a rebuild snaps a track that was playing
- anim surfaces: a dial with no ring on screen plays no close
- anim surfaces: an open interrupted by a hide does not arm the next ring's show
- anim surfaces: a silent reopen's ring leaves a track alone, and a stood-down ring plays nothing
- anim surfaces: a stood-down dial plays no close
- anim surfaces: a test mode reopen is silent only for its own show
- anim surfaces: the close names the sent place whichever way round the click ran
- anim surfaces: a stale stamp emphasizes nothing, and a guarded press none
- anim surfaces: a track rests at the dial's alpha, the master opacity included
- anim surfaces: the dial's ghost mirrors the hub and pointer, and each slice's fill by its place

### test_anim_ghost.lua (49)

- anim ghost: the stage takes the source's strata and level, and sub-frames keep their stacking
- anim ghost: [QFE-F1] a secret source strata never reaches the stage; it takes the dial's
- anim ghost: a level is held to the room above the stage, and never under it
- anim ghost: one sub-frame per level and place, so a place stays addressable and a level whole
- anim ghost: a child takes its place from itself, then its parent, and a root's tag counts
- anim ghost: only what shows is copied
- anim ghost: a color texture the client cannot read back is left out
- anim ghost: a file texture keeps its art, tint, crop, turn, blend, layer, alpha and desaturation
- anim ghost: a mask is copied once per source mask, turned, and taken off before the next capture
- anim ghost: a font string keeps its text, face, color, shadow and alpha
- anim ghost: a child scaled apart from the root keeps its drawn size and place
- anim ghost: no rect on any part is no capture, and nothing to draw is none
- anim ghost: a capture clears the last one's copies, and a reused sub-frame starts whole
- anim ghost: a pose scales the stage and lays the rest alpha over every sub-frame
- anim ghost: a place fades in its turn around the ring
- anim ghost: the sent place alone stays bright, pulses and fades after its hold
- anim ghost: a ghost takes no mouse, and nothing it makes does
- anim ghost: text is on a layer no pose scales, so the client never rasterizes a new size
- anim ghost: a string's copy can never truncate, whatever its source's rect says
- anim ghost: a string scales about its own center, on the client's Vertex mode
- anim ghost: a leg plays the string's scale, and a leg at 1 plays nothing
- anim ghost: a pose places each string about the dial's center, as the art moves
- anim ghost: text fades with the pose and the Fan, as the art does
- anim ghost: the sent place's text pulses with its art, out then back, and other text does not
- anim ghost: nothing is left playing when the ghost comes down, or at the next capture
- anim ghost: the animations are pooled with their strings
- anim ghost: text stacks over its own level's art and under the next one's
- anim ghost: with no Enum the text fades in place, the art still scaling
- anim ghost: with no mode setter the text fades in place
- anim ghost: a copy hangs off its sub-frame, so moving the frame moves the slice
- anim ghost: a place moves out along its own bisector by a SetPoint on its sub-frame
- anim ghost: a place's offset is in its own scale, so its scale never moves it further
- anim ghost: an orbit carries every copy about the center, turns the art and leaves icons upright
- anim ghost: a whole-dial rotation turns the places, never the hub or the title
- anim ghost: a spin turns the slice about its own offset point, on top of its orbit
- anim ghost: a pose that did not turn or move writes nothing to a copy
- anim ghost: a capture puts a moved, turned slice back
- anim ghost: a whole-dial offset moves the stage and the text, in radii, unscaled by the pose
- anim ghost: the sent place stays put whatever the pose is doing
- anim ghost: no scale reaches the client at 0, which raises
- anim ghost: a place fades on its own and the hub on its own
- anim ghost: a text leg carries each place's own scale
- anim ghost: one-axis scale is each art frame's Scale animation and each string's, one leg at a time
- anim ghost: a place and one axis together keep the art on its text
- anim ghost: a hide stops the one-axis legs, and a recapture stops one still running
- anim ghost: a recapture forgets the stage's offset, so the same offset lands again
- anim ghost: a knot's leg is linear, and the sent place leaves the legs
- anim ghost: where a frame takes no Scale animation, one-axis scale falls back to the smaller, uniform
- anim ghost: a flash is one additive texture, made on first use, over everything

### test_keybinds.lua (6)

- keybinds: NS.BINDINGS is Toggle Comms Pads, then Open Comms Dial 1 to 4, each with a tooltip
- keybinds: the General page's strip ends in Keybindings, after every group tab
- keybinds: the tab's rows are NS.BINDINGS in order, each labeled with its BINDING_NAME_ global
- keybinds: a key bound through the tab is WoW's binding, saved to the set in force, and the key toggles the pads
- keybinds: a key set in Options -> Keybindings shows on the tab after UPDATE_BINDINGS
- keybinds: in combat the tab refuses: no capture starts, no key is bound and nothing is saved

### test_dial_shine.lua (8)

- dial: [shine] each look builds its recipe on every slice
- dial: [shine] the overlay follows the slice
- dial: [shine] the orb's bead sits on the slice's inscribed circle, with no dots
- dial: [shine] fluid's blooms span the slice's outer part
- dial: [shine] sprites sit in the slice's frame
- dial: [shine] frost's streak and Bevel are each slice's own edge set
- dial: [shine] fewer slices hide the rest
- dial: [shine] the dial's look leaves the pad alone

### test_icon_style.lua (14)

- icon style: the defaults draw the owner's look on a button and on a wedge
- icon style: zoom crops through SetTexCoord, desaturate and alpha reach the texture
- icon style: the tint multiplies a glyph's own color; white keeps it
- icon style: a pad's icon size feeds the button's geometry
- icon style: a button's border is off by default; on, it is a backdrop over the icon in its color
- icon style: a wedge's border is a round ring behind its icon, icon plus twice the thickness
- icon style: a wedge's ring never grows past the wedge, so it cannot reach the next wedge or its label
- icon style: a pad saved before the Icons tab reads like a new one (fillShape backfills `icon`)
- icon style: [polish] dial icon size reaches 128, pad stays 40
- icon style: [autofit] a dial's icon size 0 is automatic: it scales with the ring radius
- icon style: a game icon on the HUD is cropped past Blizzard's native edge, 0.08 a side at least (R4-ZOOM, R11)
- icon style: a glyph and a raid marker keep Zoom's crop, the whole mark at 0 (R4-ZOOM)
- icon style: every HUD icon site paints through IS.PaintIcon, so the floor reaches it (R4-ZOOM)
- icon style: the crop and the floor are the library's, never a hand-written number (skinning-§11)

### test_glow.lua (11)

- glow: off by default, so a button starts nothing
- glow: each style starts with the knob table's arguments, on the icon, under the addon's key
- glow: a repaint that changes nothing calls the library not at all; a setting restarts it
- glow: On hover starts on enter and stops on leave
- glow: After sending glows from the send result for SEND_SECONDS, then stops
- glow: a button a rebuild leaves unused stops its glow, and so does every button of a released pad
- glow: in combat a hover glow starts and stops with no protected call; an Icons write waits for combat end
- glow: a wedge glows on its icon too, and on hover
- glow: on a dial, After sending glows again from the next open within DROP_SECONDS
- glow: on a dial, an open later than DROP_SECONDS after the send shows no send glow
- glow: the stand-down puts out a running send glow even when the frames' release is held

### test_shine.lua (8)

- shine: the catalog lists None and the seven looks
- shine: every catalog path exists
- shine: [folders] each look's art sits in its own folder; the rim edges six looks share in shared/
- shine: Resolve
- shine: Apply covers the whole button in three pieces
- shine: a square button is the art whole
- shine: blooms only for fluid
- shine: the button's own size when none is given

### test_layers.lua (14)

- layers: NS.Constants.LAYERS names every strata and level once (frame-layering-§5)
- layers: [#14] the bands of the shared FULLSCREEN strata, bottom to top, each clear of the last
- layers: no strata string and no bare level at any call site (anti-pattern #99)
- layers: a pad's root is the HUD tier; its band and buttons sit one over it, its header two
- layers: [#14] a pad's root sits at the HUD band over UIParent, set before its children
- layers: [QUI-Z11] the pad's drag strip ignores the pad's alpha
- layers: [QUI-Z02/Z03] a pad button's ladder: edge, its glow, icon border, its glow, overlay
- layers: the dial's header, front, catchers and screen catcher keep their tiers
- layers: [#14] QuickComms stacks whole: pad < catcher < dial < preview < modals < browser < confirms
- layers: [QUI-Z04] a wedge's ladder: icon border, its glow, then the overlay over both
- layers: [QUI-Z10] the preview window is the window tier, never toplevel, never raised
- layers: the modal bands sit over UIParent, each part at its named offset
- layers: [audit QC-21] a modal window is clamped, never toplevel, never raised
- layers: [QUI-Z06] the icon link window is lifted to POPUP

### test_layout.lua (42)

- layout: [general] Behavior reads Sending, then Pads and dials with Role last (QUI-L01, L02; settings rework P6)
- layout: [general] the header Defaults carries the library's Reset all settings tooltip (QUI-L-new2)
- layout: [groups] the band is one row: picker, New group and Preview while editing (QUI-L34)
- layout: [groups] General: Name | Enable this group, the icon, Parent group, Duplicate | Delete group, then Restore (QUI-L04, L05, L-new3)
- layout: [groups] When opens with Inherit when conditions, above the hint, grayed with no parent (QUI-L03)
- layout: [groups] an inheriting group's When says untick Inherit above (QUI-L03)
- layout: [groups] the listing tab is What it sends, and Defaults names what it keeps (QUI-L06, L08)
- layout: [pads] the strip runs outside in: Window, Header, Section titles, Buttons, Icons (QUI-L09, L10)
- layout: [pads] General: Enable this pad, Faded opacity, Unlock all pads (QUI-L-new1, L-new3, L15)
- layout: [pads] Groups draws Add group above the hint and the list (QUI-L07)
- layout: [pads] Layout names Pad scale and Button spacing (QUI-L36)
- layout: [pads] Buttons runs Size, Font, Background, Border, Button glow, Shine (QUI-L12, L13)
- layout: [pads] Icons folds the glow offsets under Icon glow (QUI-L13, L14)
- layout: [pads] the Defaults tooltip names every tab it resets, in strip order (QUI-L18; settings rework D-8)
- layout: the Defaults tooltips are real locale rows, not the key falling through (#13)
- layout: [dials] the strip: eight tabs, Layout and animation, Wheel, Text, and Ring map (settings rework P1, P2, P4)
- layout: [dials] General: Enable this dial, then the key line (QUI-L29, L-new3)
- layout: [dials] Groups draws Add group above the hint (QUI-L07)
- layout: [dials] Layout and animation: Shape and size, Position with Open at, then Open and Close (QUI-L21, L35; settings rework P2, P3)
- layout: [dials] Wheel: one Slices heading, then Shine, then the hub (QUI-L23; settings rework P1)
- layout: [dials] Wheel's hub: Hub, Hub border, Hub circle, Pointer, each size beside its color (QUI-L24)
- layout: [dials] Paging: Page row, Arrows, Page indicator, Indicator border, Indicator background (QUI-L25, L26)
- layout: [dials] Text: Slice labels, Group labels, then Tooltip (QUI-L19; settings rework P4)
- layout: [dials] Icons: Size, offset and crop holds Icon size | Icon offset, then Zoom (QUI-L27)
- layout: [position] the pad's block is typed boxes under one heading, with their tooltip and Reset
- layout: [position] the dial's block holds Open at, then the boxes, with their tooltip and Reset
- layout: [position] the box follows the stored point on a refresh
- layout: [position] both blocks come from the library's composer
- layout: [autothank] the page's tabs are General and Filter, with a Defaults that keeps the position (settings rework P5)
- layout: [autothank] Filter's Where draws one check box per content kind this client offers
- layout: [autothank] Filter's raid-buffs-only toggle is hidden on a client with no raid-buff ids (FRB)
- layout: [autothank] Filter runs Where, then Casters and buffs with Mute and Raid buffs only (settings rework P5)
- layout: [pads] Layout: a Shape and size heading over the six shape rows, then Position (settings rework P3)
- layout: [autothank] kept tabs: a click back onto General re-shows its body, built nothing (LibKa0s#160)
- layout: [autothank] kept tabs: a profile change re-shows the tab on screen with the new profile's values (LibKa0s#160)
- layout: [general] kept tabs: a click back onto the first tab re-shows its body, built nothing (LibKa0s#160)
- layout: [FU-QC-LISTS] a click back onto Callouts re-shows its body and its pooled list: nothing made, its rows bound and dragging
- layout: [FU-QC-LISTS] the picker keeps one body a group; a library write lets them go and builds anew
- layout: [FU-QC-LISTS] a body drawn under another skin is built anew, not re-shown
- layout: [FU-QC-LISTS] What it sends keeps every row of its stepped fill, and its lines stay live after a re-show
- layout: [FU-QC-LISTS] the Pad and Dial pages' Groups tabs are kept a member
- layout: [FU-QC-LISTS] the Pad page's General is built anew when the master lock moved under it

### test_skinsetup.lua (26)

- skin seam: the owner is the folder name, and NS.Skin is its facade
- skin seam: the owner is registered at file load, before the profile store exists
- skin seam: the read answers the client's default skin before the profile store exists
- skin seam: NS.DEFAULT_SKIN is the client's default skin, Ka0s Default without the library
- skin seam: EllesmereUI hears of this addon once, from the library alone
- skin seam: every owner token is in the qc namespace and answers today's pixels on Ka0s Default
- skin seam: under another skin an owner token takes its follow token's value
- skin seam: an owner token reaches a markup escape byte for byte
- skin seam: Core's window edge is handed the owner
- skin seam: the drag strip, the Preview dropdown and the reorder list are handed the owner
- skin seam: the eight skin keys default to the client's default skin, the picker unseen
- skin seam: every skin key is a skip-render schema row on the Skin tab
- skin seam: the skin row's values are every registered skin, in the library's order
- skin seam: /qc set refuses a skin that is not registered and applies one that is
- skin seam: /qc set reaches an exception, and only its own half
- skin seam: the Skin tab is the library's, after Behavior and before Keybindings
- skin seam: one tab pick is one effective SetChoice, one repaint and no reload
- skin seam: the tab's Ignore fonts reaches the library and the profile, one repaint
- skin seam: another addon's copy to every Ka0s addon repaints this one once
- skin seam: login applies the stored skin, exceptions and overrides
- skin seam: a profile switch applies the new profile's skin, pages built or not
- skin seam: Reset all settings puts the skin back on Ka0s Default and applies it
- skin seam: the diagnostics report names the skin and the EllesmereUI gate
- skin seam: the degraded facade answers every name the live facade carries
- skin seam: each host-copy skin token is the live library's Ka0s Default value
- skin seam: [FU-QC-LISTS] SkinApplied names the applied look, and moves with the skin and Ignore settings panel

### test_launcher_skin_entry.lua (1)

- launcher descriptor passes openSkinPicker, which runs the skin verb

### test_skin_windows.lua (27)

- skin windows: no color literal is left in the window files
- skin windows: the literal gate is falsifiable: a planted literal of each shape is reported
- skin windows: the Preview window is the owner's Shell, its title in the top bar
- skin windows: [U-28] End preview is the owner's push button, its body and label in btn.*
- skin windows: [SD-SK-QC.1] the thank toast's line and note are in text.body and text.disabled
- skin windows: [SD-SK-QC.2] the toast's Thank button is the owner's push button, label in btn.*
- skin windows: [SD-LK-97.16] a pad's window wears the skin's bands while its background follows
- skin windows: the Preview window's tooltips write their lines in the tooltip tokens
- skin windows: the modal window's template chrome is painted under every skin, no stock look
- skin windows: the modal window's Bg is faded under the skin's window fill, Ka0s Default included
- skin windows: the modal catcher's dim is qc.modalDim, today's pixel, and follows a switch
- skin windows: a client without the template gets the owner's Shell, not the dialog edge
- skin windows: the popup's refused-field line is sem.badAlt, today's |cffff4040, panel-scoped (D-03)
- skin windows: the popup's token tooltip writes its lines in the tooltip tokens
- skin windows: the popup's token tooltip follows the panel Scope (D-03)
- skin windows: the browser's selected cell is ib.selStrong, today's gold at 0.7, and follows
- skin windows: the browser's scroller is the skin's ScrollBar over its own track
- skin windows: the browser's hint box is the drawer box's tokens, and follows a switch
- skin windows: the browser's search glyphs are the search box's: its gray on an ignored panel, icon.tint once skinned
- skin windows: the browser's texts take their roles, each today's color under Ka0s Default
- skin windows: the browser's texts take the skin's body face (R-2), Ignore fonts gives it back, a switch recolors
- skin windows: the browser's empty footer line is ib.note, today's |cffaaaaaa
- skin windows: the browser's cell tooltip writes its lines in the tooltip tokens
- skin windows: no window shows a line under its title, in Ka0s Default and after a switch (R4-SEP)
- skin windows: the Preview window's title and close sit on the band's middle, content under it, every skin (R5-WIN)
- skin windows: the modal window's title and close X sit on the band's middle, the page under it, every skin (R5-WIN)
- skin windows: the modal fallback wears the band too, its title and close mark on it (R5-WIN)

### test_title_bars.lua (15)

- title bars: the Preview window's close shows its tooltip
- title bars: the Preview window's close rests in icon.tint and hovers in close.hot
- title bars: the modal window's template close shows its tooltip
- title bars: the modal window's template close rests in icon.tint and hovers in close.hot
- title bars: the modal window's fallback close shows its tooltip and wears the close colors
- title bars: a pad header's minimize mark shows its tooltip, Minimize window or Expand window
- title bars: a pad header's minimize mark rests in icon.tint and hovers in text.link
- header strip: the Preview window's marks are HeaderButtons', settings then close
- header strip: the Preview window's settings mark opens settings and ends nothing
- header strip: the Preview window's settings mark shows its tooltip and wears the title-bar colors
- header strip: the modal window's close is the strip's, a companion with no settings mark
- header strip: the modal fallback's close is the strip's, a companion with no settings mark
- header strip: a pad header's marks are the strip's, lock · minimize · settings · close
- title bars: a pad header's lock, settings and close show their tooltips
- header strip: a pad's drag strip carries the settings mark, which opens settings

### test_skin_hud.lua (21)

- skin hud: every HUD font and border block follows the skin by default, through a schema row
- skin hud: a following picker is grayed out and shows the skin's value; off, it is the player's
- skin hud: a pad's labels, titles and header take hud.font while they follow, the pick when not
- skin hud: with Ignore fonts on, a following pad face draws its stored pick, live both ways
- skin hud: with Ignore fonts on, the font override does not reach a following HUD face
- skin hud: with Ignore fonts on, a following dial label draws its stored pick
- skin hud: a following face takes the Skin tab's font override, as every face of the owner does
- skin hud: a pad's border blocks take bar.borderStyle while they follow, the pick when not
- skin hud: a real bar.borderStyle in a skin wins over the player's pick while it follows
- skin hud: an icon's border takes the skin's icon border while it follows, the pick when not
- skin hud: a dial's slice labels and ring title take hud.font while they follow
- skin hud: a pad's chrome is today's pixels under Ka0s Default, each from a token
- skin hud: a dial's chrome is today's pixels under Ka0s Default, each from a token
- skin hud: a skin switch repaints the chrome and the faces, and leaves a color whose companion is off
- skin hud: a pad window's 1px inner rule is win.inner, none where the skin has none
- skin hud: every shipped skin but Ka0s Default draws no inner rule, and a flat window edge is 1px
- skin hud: a pad's window is repainted when its look or the skin moved, and at no other rebuild
- skin hud: the dial's per-frame update reads no token
- skin hud: step 10 turns every stored pad's and dial's companions on, keeping every pick
- skin hud: without the library step 10 writes the companions itself
- skin hud: the reset runs once: a companion the player turns off afterwards stays off

### test_skin_flip.lua (61)

- skin flip: the step puts every listed companion on, keeps every pick and color, and leaves the rest
- skin flip: no value but a flag holds the sentinel, and a second run writes nothing
- skin flip: the runner moves every stored profile once, and each profile event only a new one
- skin flip: a companion turned off stays off through every Defaults path that is not its own
- skin flip: a profile reset runs the step against defaults that show nothing
- skin flip: with the library absent the step writes by hand, the record too, and makes no table
- skin flip: every listed key has a shipped default that says follow
- skin flip: a font row's default is the Ka0s pick, for a player who turns the companion off
- skin flip: Ka0s Default draws the stored defaults, but for the button the owner ruled fuller
- skin flip: a skin switch reaches every drawing setter on a pad
- skin flip: a skin switch reaches the dial's slices, hub, pointer, page row and shine
- skin flip: with the library absent a stored color and shine draw with their companions on
- skin flip: the state veils take each skin's cover.dim, each at its own alpha
- skin flip: a companion off draws the stored value under every skin
- skin flip: a class color comes before the companion, whatever it says
- skin flip: a glyph's own color and a game icon keep theirs; the skin's tint reaches a plain glyph
- skin flip: the icon's border and glow take the skin's colors, off the stored ones
- skin flip: the shine is the skin's look, and its texture a skinned body; off keeps the player's
- skin flip: a textured body draws the file in the look's color, and flat again clears the tint
- skin flip: Ka0s Default keeps the shadow the blocks ship with, every other skin draws its own
- skin flip: a skin switch redraws the shadow on a string that had already drawn
- skin flip: Ignore fonts leaves the stored shadow standing
- skin flip: the ghost wears a skinned string's font object, so its shadow comes along
- skin fix: a tooltip's title takes gtip.title, on a button, a wedge and a titled tip
- skin fix: the hub's small labels wear the skin's HUD face and their tokens
- skin fix: End preview's label takes the skin's body face, through the owner's Button (U-28)
- skin fix: the active dot is the client's while the panel is stock, the Ka0s mark with the Scope cleared
- skin fix: the remove mark is marked for the panel, its stock art kept as the way back
- skin fix: the panel's tooltip lines take gtip.line, its stock gold under Ignore settings panel
- skin fix: a released remove mark is forgotten, so a skin change never reaches the widget's next user
- skin fix: a remove mark redrawn under a stock panel keeps its art until it is released
- skin fix: a row's Edit glyph takes the tint with the Scope cleared, and gives it back on release
- skin fix: the popup's token glyph gives its mark back when the box is released
- skin fix: with the library absent the marks forget nothing and tint nothing
- skin fix: a pad's Shine rows gray by the look that draws, not the stored one
- skin fix: a dial's Shine rows gray by the look that draws, not the stored one
- skin fix: the hub's border size grays only while it follows a real style
- skin fix: a class-colored shine tint stays the class's under another skin
- skin flip: every *FromSkin key a template ships is on the step's list
- skin flip: the hub's rim draws the skin's color and thickness
- skin flip: a paged ring draws the skin's arrow, plate, dots and their back and border
- skin flip: the hub's small labels take the slice label's face, not another block's
- skin flip: a button's edge takes the bar's thickness, not the window's
- skin flip: toggling fontColorFromSkin on a live pad rebuilds the button's look
- skin flip: toggling fontShadowFromSkin on a live pad rebuilds the button's look
- skin flip: toggling backgroundFromSkin on a live pad rebuilds the button's look
- skin flip: toggling borderColorFromSkin on a live pad rebuilds the button's look
- skin flip: toggling textureFromSkin on a live pad rebuilds the button's look
- skin flip: toggling glowColorFromSkin on a live pad rebuilds the button's look
- skin flip: toggling shineFromSkin on a live pad rebuilds the button's look
- skin fix: the token glyph is white under a stock panel and the skin's tint with the Scope cleared
- skin fix: the popup's token tooltip draws its first line in gtip.line, panel-scoped
- skin fix: a When checkbox's tooltip draws its line in gtip.line, panel-scoped
- skin fix: the Preview window's tooltip titles take gtip.title, locked and at rest
- skin fix: the browser's cell tooltip title takes gtip.title under the HUD's rule
- skin fix: a cell's hover art is the client's while the panel is stock, tinted with the Scope cleared
- skin fix: the pad's combat refusal tooltip takes gtip.title
- skin fix: the pads page's active dot is the Ka0s mark with the Scope cleared
- skin fix: the dials page's active dot is the Ka0s mark with the Scope cleared
- skin fix: the active dot's mark is drawn in sem.good
- skin fix: the degraded facade answers Ka0s Default for gtip.line and icon.arrow

### test_skin_picker.lua (32)

- skin picker: the spec names this owner, its seams, General's Skin tab and the eye
- skin picker: the preview hook goes through test mode's own seam and reads the launcher's state
- skin picker: the picker's enter and restore are quiet where test mode refuses; the eye's is not
- skin picker: an unseen profile shows it; a seen one does not
- skin picker: it shows two seconds after OnEnable, on the login timer
- skin picker: the stand-down cancels the login timer
- skin picker: in combat a start waits for PLAYER_REGEN_ENABLED, once
- skin picker: a held start is dropped by HideSkinPicker
- skin picker: never while the addon is switched off
- skin picker: a new profile and a reset profile show it again
- skin picker: a profile switched off shows no picker on its adoption
- skin picker: a show raises the window over a pad in its own strata
- skin picker: a queued show answers as the library did and raises nothing
- skin notice: refused in combat, one retry asks again after it and raises the window it shows
- skin notice: still in combat at the retry, it arms the next one
- skin notice: the retry is the library's O.SkinNoticeArm, made once
- skin picker: opened with the pads hidden it enters test mode, and stays in front
- skin picker: the eye toggles test mode off and on, and its paint follows
- skin picker: every close puts test mode back off when the picker turned it on
- skin picker: a mode on at open that the eye turned off is on again after the close
- skin picker: pads already shown are left alone; the eye still previews and the close undoes it
- skin picker: test mode turned on by /qc test while the picker is up stays on at the close
- skin picker: in combat the picker's enter is refused quietly and nothing is undone
- skin picker: the player's close marks it seen; this addon's own hide does not
- skin picker: the stand-down takes the picker down, unseen
- skin picker: a pick previews, unsaved; Apply saves it and marks the picker seen
- skin picker: the close control puts the old skin back, saves nothing, and marks it seen
- skin picker: a new profile's picker just closed leaves the client's default skin (PF-RV-QC)
- skin picker: a profile switch with a pick pending wears the new profile's skin
- skin picker: the gear saves the pick and opens General on its Skin tab
- skin picker: the window shows no line under its title, before and after a switch (R4-SEP)
- skin picker: without LibKa0s nothing shows and nothing raises

### test_skin_outline.lua (10)

- outline: a fresh profile stores HUD text only, the library's default
- outline: the schema row offers the library's three modes, in its order
- outline: the write seam stores media.outline, and leaves it alone when it is nil
- outline: another addon's copy reaches the store through WriteChoice
- outline: the row's write applies the mode live
- outline: All text picked under the HUD default persists; nothing migrates it
- outline: /qc set refuses a mode the library does not know
- outline: the stored mode is applied at load
- outline: a profile switch applies the incoming profile's mode, and back
- outline: without the skin engine the apply is a quiet no-op

### test_skin_verb.lua (7)

- skin verb: the row sits right after config, with the library's help words
- skin verb: /qc skin shows the picker on a profile that has closed it
- skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's first-run spec
- skin verb: the window it shows is raised over a pad (#14)
- skin verb: in combat every call prints the library's gray line and shows nothing
- skin verb: refused while the addon is disabled, and no picker shows
- skin verb: without LibKa0s the verb prints the library-absent line

### test_skin_fonts.lua (12)

- skin fonts: every font block carries the minimum set, its flags led by From skin
- skin fonts: a fresh pad and dial store From skin, and /qc set takes it and every picked flag
- skin fonts: From skin follows the Font outline; a picked flag wins under every mode
- skin fonts: a dial's slice labels and ring title follow the Font outline too
- skin fonts: under Ignore fonts From skin is OUTLINE, the flags these blocks always had
- skin fonts: without the library a block's From skin draws OUTLINE
- skin fonts: step 11 moves a stored OUTLINE to From skin and keeps every other flag
- skin fonts: step 11 runs once per profile: OUTLINE picked afterwards stays OUTLINE
- skin fonts: a block on the skin's face draws at the skin's HUD scale; the stored size stays
- skin fonts: under Ignore fonts a following block draws its stored size
- skin fonts: a dial's slice labels scale with the skin's HUD size
- skin fonts: a pad's buttons grow with the size they draw at, not the size they store

### test_icons_default.lua (8)

- default icons: test mode's dial rings 1 to 4 wear the numbered glyphs, each tinted
- default icons: test mode's pad sections carry the same glyphs
- default icons: the four glyphs ship in the vendored payload
- default icons: a group's default is the folder, a callout's the speech bubble
- default icons: without the library the question mark is the one default
- default icons: a pad button for a callout with no icon draws the speech bubble
- default icons: a dial's group wedge with no icon draws the folder, a callout's the bubble
- default icons: the editors' preview shows what the member draws

### test_skin_tools.lua (14)

- skin tools: the pages' AceGUI handle is the owner proxy, which paints for this owner
- skin tools: under the default Scope (Ignore settings panel) a page widget stays stock
- skin tools: NS.SkinPaintAceTree paints every widget under a container
- skin tools: NS.SkinOnRelease runs the host's release work AND the skin's restore
- skin tools: the host's release work goes through NS.SkinOnRelease, never a callback
- skin tools: the Profiles page paints AceConfigDialog's tree after each Open
- skin tools: without LibKa0s the release work takes the AceGUI callback, and nothing paints
- skin tools: the pages' colored lines keep today's bytes under Ka0s Default
- skin tools: the pages' colored lines move with a skin switch
- skin tools: under the default Scope the pages' colored lines stay Ka0s Default's in any skin
- skin tools: every settings-page host paint reads the panel-scoped color, never the window one
- skin tools: the debug console and its copy window are painted for this owner
- skin tools: the perf panel is painted for this owner
- titles: the debug console and the perf panel read the bare name, never the Ka0s brand

### test_glyphs.lua (1)

- glyphs: display strings use only characters every shipped skin face draws

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (37)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: a pad's window changes
- skin switch: a pad's header changes
- skin switch: a pad button's body changes
- skin switch: a pad button's edge changes
- skin switch: a pad button's label changes
- skin switch: a pad button's refused veil changes
- skin switch: a pad button's refused veil changes with the Scope ignored
- skin switch: a pad button's cooling veil changes
- skin switch: a pad button's cooling veil changes with the Scope ignored
- skin switch: a pad button's hover wash changes
- skin switch: a pad button's hover wash changes with the Scope ignored
- skin switch: a pad button's padlock changes
- skin switch: a pad button's padlock changes with the Scope ignored
- skin switch: a dial's slices changes
- skin switch: a dial's hub changes
- skin switch: a dial's pointer changes
- skin switch: an icon's border changes
- skin switch: an icon's glow changes
- skin switch: a pad button's shine changes
- skin switch: a section title's text changes
- skin switch: a dial's page dot changes
- skin switch: the icon browser's selected cell changes
- skin switch: the icon browser's selected cell changes with the Scope ignored
- skin switch: a cell's hover art changes
- skin switch: the thank toast's frame changes
- skin switch: the thank toast's frame changes with the Scope ignored
- skin switch: the thank toast's line changes
- skin switch: the thank toast's line changes with the Scope ignored
- skin switch: the thank toast's note changes
- skin switch: the thank toast's note changes with the Scope ignored
- skin switch: the thank toast's Thank button changes
- skin switch: the thank toast's Thank button changes with the Scope ignored
- skin switch: the Preview window's End preview changes
- skin switch: the Preview window's End preview changes with the Scope ignored
- skin switch: a settings row's remove mark changes

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

## Totals

| Suite | Cases |
|-------|------:|
| test_harness.lua | 11 |
| test_locale.lua | 12 |
| test_mock_secure.lua | 34 |
| test_bus.lua | 2 |
| test_surface_parity.lua | 21 |
| test_setup.lua | 29 |
| test_database.lua | 36 |
| test_profile.lua | 13 |
| test_schema.lua | 32 |
| test_slash.lua | 22 |
| test_disabled.lua | 28 |
| test_diagnostics.lua | 18 |
| test_compat.lua | 33 |
| test_identity.lua | 12 |
| test_probe.lua | 18 |
| test_restrictions.lua | 20 |
| test_situation.lua | 20 |
| test_tokens.lua | 11 |
| test_channels.lua | 18 |
| test_emotes.lua | 21 |
| test_bake.lua | 27 |
| test_variants.lua | 16 |
| test_resolver.lua | 13 |
| test_builtins.lua | 51 |
| test_gameids.lua | 6 |
| test_client_data.lua | 11 |
| test_library.lua | 83 |
| test_members.lua | 28 |
| test_editors.lua | 34 |
| test_callout_popup.lua | 52 |
| test_callout_popup_tokens.lua | 6 |
| test_icon_browser.lua | 15 |
| test_window_icons.lua | 5 |
| test_groups_when.lua | 22 |
| test_page_groups.lua | 57 |
| test_page_groups_nesting.lua | 19 |
| test_page_groups_kept.lua | 8 |
| test_page_pads.lua | 28 |
| test_save_boxes.lua | 34 |
| test_page_dials.lua | 28 |
| test_flush_notes.lua | 7 |
| test_check.lua | 9 |
| test_reports.lua | 7 |
| test_send_guard.lua | 13 |
| test_sendengine.lua | 51 |
| test_cooldown.lua | 20 |
| test_macro.lua | 16 |
| test_world_markers.lua | 15 |
| test_round8_sets.lua | 15 |
| test_autothank.lua | 70 |
| test_autothank_testmode.lua | 11 |
| test_settings_review.lua | 23 |
| test_sample_names.lua | 9 |
| test_dial_secure.lua | 20 |
| test_preview.lua | 45 |
| test_edit_preview.lua | 18 |
| test_preview_window.lua | 25 |
| test_menu_selected.lua | 2 |
| test_coordinates.lua | 11 |
| test_master.lua | 6 |
| test_pad_layout.lua | 21 |
| test_dial_layout.lua | 31 |
| test_surfaces.lua | 39 |
| test_surface_steps.lua | 12 |
| test_pad_render.lua | 28 |
| test_pad_looks.lua | 21 |
| test_pad_header.lua | 11 |
| test_pad.lua | 47 |
| test_pad_fold.lua | 10 |
| test_pad_close.lua | 21 |
| test_fade.lua | 15 |
| test_pad_place.lua | 4 |
| test_dial.lua | 43 |
| test_dial_catcher.lua | 13 |
| test_dial_look.lua | 16 |
| test_tooltips.lua | 27 |
| test_anim.lua | 46 |
| test_anim_styles.lua | 140 |
| test_anim_surfaces.lua | 42 |
| test_anim_ghost.lua | 49 |
| test_keybinds.lua | 6 |
| test_dial_shine.lua | 8 |
| test_icon_style.lua | 14 |
| test_glow.lua | 11 |
| test_shine.lua | 8 |
| test_layers.lua | 14 |
| test_layout.lua | 42 |
| test_skinsetup.lua | 26 |
| test_launcher_skin_entry.lua | 1 |
| test_skin_windows.lua | 27 |
| test_title_bars.lua | 15 |
| test_skin_hud.lua | 21 |
| test_skin_flip.lua | 61 |
| test_skin_picker.lua | 32 |
| test_skin_outline.lua | 10 |
| test_skin_verb.lua | 7 |
| test_skin_fonts.lua | 12 |
| test_icons_default.lua | 8 |
| test_skin_tools.lua | 14 |
| test_glyphs.lua | 1 |
| test_vendor_sync.lua | 3 |
| test_eol.lua | 2 |
| test_prose.lua | 16 |
| test_layout_cap.lua | 13 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 37 |
| test_client_globals.lua | 3 |
| test_foreverdb_loads.lua | 3 |
| test_toc_paths.lua | 2 |
| Skipped | 1 |
| **Total** | **2420** |
