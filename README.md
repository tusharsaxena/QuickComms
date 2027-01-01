# Quick Comms (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1765410)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-2406%2F2406_passing-green)](docs/automated-tests/RESULTS.md)

![Quick Comms: Group callouts one click or one key away](https://media.forgecdn.net/attachments/2505/600/quickcomms-showcase-webp.webp)

Quick Comms puts your group callouts one click or one keypress away. "Kick on me", "Lust now",
"INC Lumber Mill": they sit on a Comms Pad, or open from a ping-wheel style Comms Dial. It knows where
you are (a dungeon or Mythic+ key, a raid, an arena, a battleground or the open world) and shows the
callouts that fit. Mythic+ and arenas are Retail only; on WoW Forever it knows dungeons, raids,
battlegrounds and the open world. Every message goes out through a button you press, the one way
Midnight still lets an addon send chat in keys and on bosses.

It comes with callouts for all of those, including a group for every battleground objective, colored
Alliance blue or Horde red where a location belongs to one side. On WoW Forever you get the dungeon,
raid, open-world and emote groups, plus Warsong Gulch, Arathi Basin and Alterac Valley. Change any of
them, or write your own. One press can also perform an emote, ping your target and mark it, and when
a stranger buffs you, a small toast offers to thank them.

Supports Retail and WoW Forever.

## Screenshots

**_Your callouts, one click away_**

![Your callouts, one click away](https://media.forgecdn.net/attachments/2505/601/quickcomms-showcase-01-jpg.jpg)

**_Right callouts, right place_**

![Right callouts, right place](https://media.forgecdn.net/attachments/2505/602/quickcomms-showcase-02-jpg.jpg)

**_One key, every callout_**

![One key, every callout](https://media.forgecdn.net/attachments/2505/603/quickcomms-showcase-03-jpg.jpg)

**_Every group, yours to shape_**

![Every group, yours to shape](https://media.forgecdn.net/attachments/2505/604/quickcomms-showcase-04-jpg.jpg)

**_One press, four actions_**

![One press, four actions](https://media.forgecdn.net/attachments/2505/605/quickcomms-showcase-05-jpg.jpg)

**_You decide when it shows_**

![You decide when it shows](https://media.forgecdn.net/attachments/2505/606/quickcomms-showcase-06-jpg.jpg)

**_Got a buff? Say thanks_**

![Got a buff? Say thanks](https://media.forgecdn.net/attachments/2505/607/quickcomms-showcase-07-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/608/quickcomms-showcase-08-jpg.jpg)

## Usage

### The Comms Pad

Step into a dungeon, a key, a raid, an arena or a battleground and the Comms Pad shows the callouts for
it. Click one to send it. To move the pad, type `/qc unlock`, drag the strip on its edge, then
`/qc lock`. The pad's header carries a lock, a minimize button, a gear for its settings and an X; the
minimize button (or a left click on the header) folds the pad to its header, and it stays folded across a
`/reload` until you expand it. The drag strip has the
gear, the X and a `?`, and right-clicking the strip also opens the settings. The X hides that one pad;
`/qc show`, Show window on the minimap menu, or Show this pad on its settings page brings it back.
`/qc toggle`, or the Toggle Comms Pads key, hides every pad until you bring them back. A pad can also
hide itself. Visibility on the Pad page's General tab shows it only in combat, only out of combat or only
when a group is active, and Fade dims it out of combat or until the mouse is over it. `/qc disable` switches the whole addon off until `/qc enable`.

### The Comms Dial

The Comms Dial opens on a key you bind under Options → Keybindings → Ka0s Quick Comms, or on the
Keybindings tab of the addon's General page. With one group active it opens on that group's callouts;
with several it shows the groups first (Show groups as Flat, on the Dial page's Groups tab, puts the
callouts on the first ring instead). Click a slice, or press 1 to 8, to send it or open it. A right
click goes back a ring. When a ring holds more than fits, the arrows under the dial, the Left and Right
arrow keys or the mouse wheel turn the page. Escape, the key again or a click outside closes it, and
the next press opens where you left off. Its open and close animation is on the Dial page's Layout and
animation tab.

### Groups and callouts

Your own callouts live on the Groups page. Add callout opens an editor for the name, the text, the
channel, an emote, a ping, a raid marker, a world marker, a macro, a cooldown and an icon; the text can carry tokens such as `{target}` or
`{coordinates}` (the "i" beside it lists them all). A group's When tab says where it shows. Its Role
condition follows the role you play, read from the game (on WoW Forever, from the talent tree you spent
most in), or one you pick on General → Behavior → Role, saved per character. The built-in groups are
ordinary groups, so change or delete what you like; Restore built-in groups puts back what you deleted.
Right-click a group's title on a pad to edit it. The Pad and Dial pages set how each one looks, and
New pad or New dial makes another; the first four dials each have their own key. A pad shows its groups
as sections, one list or tabs that the mouse wheel switches. Hover a button or a slice to see what it
sends; *Show callout tooltips* under General → Behavior turns that off. All of this is saved in a profile:
`/qc profile` lists your profiles, and `/qc profile Name` switches to one.

### Test mode and Preview as

`/qc test`, or Test mode on General → Master controls, fills every pad with placeholder buttons, opens
dial 1 under an amber TEST MODE strip and shows a sample thank toast, so you can place everything before
a run. Combat ends it. To see how things look somewhere else, pick a situation in **Preview as** on the
same tab, or type `/qc preview`; a small window switches situations or ends the preview. In test mode
and preview a click sends nothing: the button flashes, your send sound plays if you turned it on, and chat shows the line it would have sent. A callout with a cooldown sweeps as it would live, and one with several wordings shows a fresh pick at each click. If a previewed callout would send nothing, chat tells you why, with no flash and no sound.
Editing a group on the Groups page previews just that group. To see why a group is showing, hover the
pad's header or the dial's middle, or type `/qc why`. That and the other read-outs (`/qc check` with a
callout's id, `/qc probe`, `/qc preview list`) write to the debug window, where **Copy** lets you share
them.

### Skins and fades

The whole addon wears a skin: Ka0s Default (WoW Forever on that client) or one of eight others. A
picker asks the first time you log in, and `/qc skin` or Open skin selector on the minimap menu brings
it back. Picking a skin previews it on the windows and pads, and Apply keeps it; its close button and
Escape put back the skin you had. The eye turns test mode on or off so the pads show placeholder
buttons while you choose, and test mode goes back the way it was when the picker closes. The gear keeps
your pick and opens General → Skin, which also holds Font outline and the font and texture pickers. The
skin sets the windows' colors and the pads' and dials' fonts and borders. Colors you give a pad or a
dial stay yours, and unticking *Use the skin's font* or *Use the skin's border* keeps your own.

The pads, the Preview as window, the callout editor and the debug window fade in when they open,
and the Preview as window and the debug window fade out when they close. General → Window sets how
long each fade takes, or turns them off; the dial keeps its own open and close animation. *Tool window
scale* on the same tab resizes the skin picker, the icon browser and the debug window.

Everything else is under **Settings → AddOns → Ka0s Quick Comms**, which `/qc` on its own (or `/qc config`) opens, and
`/qc help` (or `/quickcomms help`) lists the commands.

## How the callouts work

- Each callout is a short line of text that lives in a group. Reusing it in a second group makes a
  copy you can change on its own.
- A callout can hold several wordings, one per line of its Text box. Each press picks one at random
  and never sends the same one twice in a row, so a "gg" pressed after every key does not read like a
  bot. In combat the button keeps the wording it had at the pull until the fight ends.
- A callout can have a cooldown, so a mashed button cannot spam chat. After it is sent it cannot be
  sent again for that many seconds, and its buttons and dial slices show a sweep like an action
  button's. Set one for every callout under General → Behavior (*Callout cooldown*, off by default),
  or give a callout its own (or *None*) in its editor. Out of combat a press during the sweep sends
  nothing. In combat it is held too where the game allows it; otherwise the sweep is only a reminder.
- Each group has conditions for when it applies, such as "in a Mythic+ key" or "I'm the tank". Quick
  Comms checks them against where you are and shows the groups that match, in the order you set.
- The text is prepared out of combat and loaded onto secure buttons, so a press sends it to the right
  channel even during a boss: say, yell, party, instance, raid, raid warning, General, emote, Smart
  group (instance, raid or party, whichever you are in) or Smart lead (raid warning when you can).
  General falls back to say when you haven't joined it. Alone, a Smart group or Smart lead callout
  sends nothing unless you change *When you are solo* under General → Behavior: it can print the line to
  you or send it to say. An emote callout sends its text as a custom
  emote (`/e`), on Retail and WoW Forever alike.
- One press can do several things at once: send the line, perform one of the game's own emotes
  (`/point`, `/oom`, `/incoming`...) on your target, ping the target and mark it. "Kick on me" in party,
  `/point`, an Attack ping and a skull all go from one button. A callout can also skip the line
  (Channel None) and only emote, ping or mark. The whole press has to fit in 255 bytes; a line too
  long to fit beside the rest is left out, and the other actions still go.
- A callout can also run a macro of your own, after everything else: type its lines into the editor's
  Macro box (`/cast [@focus] Kick`, `/use 13`, `/target`...), exactly as you would in the game's macro
  window. Nothing in braces is filled in. The macro gets whatever room the callout's other actions
  leave of the 255 bytes; if it does not fit, it is left out and the rest still goes.
- You pick the emote from an A-to-Z dropdown in the callout editor; voice emotes play their sound.
  The built-in Emotes group, shown in the open world whatever your group, carries twenty: the voice
  calls first (`/incoming`, `/oom`, `/healme`...), then the social ones (`/wave`, `/thank`,
  `/dance`...).
- Thirteen built-in callouts perform a fitting emote with their line: Hello waves, Ready readies,
  GLHF cheers, the three thanks callouts `/thank`, ggnt says bye, Rare spotted points, Elite help asks
  for help, Pulling charges, Need mana says you are out of mana, and Wipe (Dungeon and Raid) flees.
  Raid's Heal me plays the `/healme` voice emote. A profile from before these emotes shipped gets them
  only on callouts you left as shipped. Arena and battleground
  callouts get none, since the game locks emotes in a PvP match.
- A new profile's Dungeon and Raid sets carry the boss calls (Soak, Spread, Stack), cooldown calls
  (Offensive, Defensive) and a Kick Target callout that names your target, pings it Warning and marks
  it with a skull, all on one press; Dungeon's Brez pings your target Assist.
- The ping is Attack, Warning, On my way or Assist, and the raid marker anything from star to skull,
  or Clear mark, which takes your target's mark off.
- The built-in **Raid marks** group holds Star through Skull and Clear mark: one press marks or clears
  your target, with no chat line. It is always available, and a new profile has it on its pad and dial,
  after the other groups, as does a pad or dial you add later. A profile you had before it shipped gets it
  in your groups only, so add it to the pads and dials where you want it. Give a callout text to say
  something as you mark ("Kill {skull} first").
- A callout can also place a **world marker** on the ground (the eight colored markers, or Clear all,
  which takes every world marker off). Press the button, then click the ground where it goes. In a raid
  it needs leader or assist. The built-in **World markers** group holds all eight, from the yellow star to
  the white skull, then Clear all, with no chat line. It comes after Raid marks on a new profile's pad and
  dial, and waits in your groups on an older profile until you add it. On WoW Forever, world markers are
  not yet checked in game: where the client has none, the button says so and does nothing.
- The built-in **Pings** group holds Attack, Warning, On my way and Assist: one press pings your target,
  with no chat line. Like Raid marks it is always available, sits last on a new profile's pad and dial,
  and waits in your groups on an older profile until you add it. A callout given text says it as it pings.
  Because these groups are always active, a new profile's dial opens on its ring of groups rather than
  straight on one group's callouts. Pings and raid marks go through the game's own `/ping` and `/tm` commands on the same secure button, and work in
  combat too, on Retail and WoW Forever. With no target nothing is pinged or marked and the press
  tells you why; in a raid, marking needs leader or assist.
- Three built-in groups run a game command on each button, some saying something to the group first:
  **Leader tools** (Ready check, Pull in 10, Pull in 5, Cancel pull, Role check, Convert to raid,
  Everyone assist; in any group), **Loot and status** (Roll, Tiebreak roll, AFK, DND, Stopwatch; always)
  and **Focus and assist** (Focus target, Clear focus, Target focus, Assist focus, Mark focus skull; in
  dungeons, raids and arenas). The Raid group's Pull in 10 also starts the game's pull timer. Each
  button's command is an ordinary macro you can edit. These groups wait in your groups list, on no pad
  or dial, until you add them to one.
- The built-in **Social** group (Welcome, Nice job, Sorry, Next time, Thanks, One sec, Congrats, Bye; in
  any group) says each line in one of several wordings, picked at random, most with a fitting emote. The
  In Group callouts Hello, tyff, Ready, GLHF, ggty, ggnt, brb and Summon, and Solo's Thanks and Invite me,
  have extra wordings too; on an older profile they arrive only where you never edited the callout. Like
  the three above, Social waits in your groups list until you add it to a pad or dial.
- After a press every button dims for about a second. On a boss the game quietly drops lines sent
  faster than that, so if one never arrives you get a note in chat. A callout can also play a sound as
  it goes out: turn on *Play a sound on send* under General → Behavior, then pick the sound and the
  volume slider it follows.
- Text that starts with a slash command is refused: a callout's text is only ever chat. Slash commands
  go in the Macro box.

### Auto-thank

When a stranger buffs you in the open world, a small toast names them and the buff, with a **Thank**
button. Click it to `/thank` them, whisper them a thank-you ("Thanks for the {buff}, {name}!" unless you
change it), or both; leave it and it fades away. Nothing is sent unless you click.

- It is on by default in the open world only. The **Auto-thank** settings page has two tabs. General
  turns it on or off, sets what Thank sends and holds the whisper text. Filter picks where it runs
  (dungeons, raids, battlegrounds and so on), whose buffs to mute (strangers, or your friends and
  guild) and **Raid buffs only**. General also has the toast's duration, scale and sound.
- A buff counts when another player outside your group casts it on you and it lasts a minute or more
  (**Minimum buff duration** changes that).
  **Raid buffs only** narrows that to Arcane Intellect, Power Word: Fortitude and Mark of the Wild.
- No toast shows in combat. Buffs you get during a fight are toasted after it, and a toast that is up
  when a fight starts comes back afterwards.
- At most three toasts show at once, and the same player's same buff is not toasted again for ten
  minutes (**Thanks interval**). Drag a toast to move them; right-click one to dismiss it. Test mode shows a sample toast
  that sends nothing.

## FAQ

| Question | Answer |
|---|---|
| Does it send anything on its own? | No. A callout is only ever sent when you press its button or its key. |
| Why secure buttons? | In Midnight an addon can't send chat by itself during a boss, a Mythic+ key or a PvP match. A button you press can, so that's the one way Quick Comms sends anything. |
| Does it work with EllesmereUI? | Yes. With EllesmereUI's third-party skinning on and Quick Comms on in its Third-Party Addons list, pick **EllesmereUI** as the skin source on General → Skin, and Quick Comms takes EllesmereUI's look. Switching back to a Ka0s skin asks for a reload. |
| Why do my pads look different after updating? | Their fonts and border styles now follow the skin, once, for everyone: Ka0s Default draws Prototype. Your colors and sizes are kept, and so are your old picks: untick *Use the skin's font* or *Use the skin's border* on the Pad and Dial pages' tabs to get them back. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| `/qc` says the addon is disabled | Type `/qc enable`, or tick **Enable Ka0s Quick Comms** on the General page. |
| The minimap button is gone | Tick **Minimap button** on the General page. |
| The pad won't move | Type `/qc unlock` and drag the strip on its top or bottom edge; it can't move in combat. |
| The dial's key does nothing | Check Open Comms Dial in WoW's Options → Keybindings → Ka0s Quick Comms, or on General → Keybindings in this addon's settings. The dial opens only where at least one of its groups is active. |
| A message didn't arrive and chat says it may have been dropped | The game drops messages sent too close together on a boss. Wait for the buttons to brighten before pressing again. |
| On WoW Forever, a dungeon, raid or battleground shows the wrong callouts | While you're inside it, type `/qc probe`, then follow [Reporting a bug](#reporting-a-bug) below. What the probe finds lands in the same debug window, so the copy carries it. |
| On WoW Forever, a dungeon or raid is missing from **Preview as** or has the wrong name | Type `/qc probe ids` anywhere out of combat, then follow [Reporting a bug](#reporting-a-bug) below. |
| Delete or Reset all settings does nothing during a fight | Both are refused in combat and change nothing. Try again once the fight ends. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/qc debug on` and reproduce the bug.
- Type `/qc diagnostics`.
- If the debug window isn't open, open it with `/qc debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs and ideas are tracked in the
[GitHub issues](https://github.com/tusharsaxena/QuickComms/issues). Please file them there rather
than in comments, so nothing gets lost.

## Version History

| Version | Date | Highlights |
|---|---|---|
| 2.3.0 | 2027-01-02 | - Added settings for the auto-thank toast: how long it stays, its scale and a sound, plus a button that moves it back to where it started<br>- Added a minimum buff duration for auto-thank, and a setting for how long it waits before the same player and buff can show a toast again<br>- You can now pick the sound a sent callout plays and the volume slider it follows, and hear it when you click in test mode or Preview as<br>- Added a switch that hides the callout tooltips, and Tool window scale, which resizes the debug, copy, performance, icon and skin picker windows<br>- On WoW Forever, added Hyjal Summit and The Barrow Deeps to the raids in Preview as and in a group's When settings |
| 2.2.0 | 2026-12-26 | - After a profile switch or a callout edit, pads and dials redraw one per frame instead of all at once, so the game no longer hitches<br>- Long lists on the Groups, Pad and Dial settings pages show their first screen right away and fill in the rest over the next few frames, and going back to a tab you already opened no longer rebuilds it<br>- Icons are trimmed the same way as in the other Ka0s addons, and window titles read "Quick Comms" |
| 2.1.0 | 2026-12-17 | - A callout can carry several wordings and sends one of them at random each time, and the shipped In Group and Solo callouts now come with a few each<br>- Added a cooldown per callout, so a mashed button cannot spam chat, with a sweep on the button while it runs<br>- Two new callout actions: place a world marker, and run your own macro lines<br>- New built-in groups: Raid marks, World markers and Pings on a new profile's pad and dial, and Leader tools, Loot and status, Focus and assist and Social in your groups; the Raid group's Pull in 10 also starts the game's pull timer<br>- The pads, the Preview as window and the callout editor fade in as they open, set under General > Window |
| 2.0.0 | 2026-12-13 | - Added WoW Forever support: the same download runs on Retail and Forever, with callouts for Forever's dungeons, raids, battlegrounds and open world<br>- A callout can send its line, perform an emote, ping your target and mark it in one press, and new profiles start with fuller Solo, In Group, Dungeon and Raid sets and a built-in Emotes group<br>- Added auto-thank: when a stranger buffs you in the open world, a toast offers to thank them, whisper them or both<br>- Added nine skins for the windows, pads and dials, picked on first login or with `/qc skin`, and open and close animations for the dial<br>- Each pad's header gained lock, settings and close buttons, and `/qc why`, `/qc check` and `/qc probe` moved to the debug window, where Copy shares what they found |
| 1.0.0 | 2026-10-26 | - First release: the Comms Pad and the Comms Dial, which send through secure buttons so they work in keys and on bosses<br>- Built-in callouts for Mythic+, raids, arenas, the open world and every battleground<br>- Your own callouts and groups, with conditions for when each group shows<br>- Preview as… and test mode, so you can check a setup before a run<br>- Styling, keybindings and a `/qc` command for pads and dials |

## Credits

The glyphs in the icon browser come from three icon sets, each shipped with its license beside its art:

- [Open Iconic](https://github.com/iconic/open-iconic), by Waybury, MIT license.
- [Phosphor](https://phosphoricons.com) (the Fill weight), by Phosphor Icons, MIT license.
- [Game-icons.net](https://game-icons.net), CC BY 3.0, by Andy Meneely, Aussiesim, Carl Olsen,
  Caro Asercion, Cathelineau, Catsu, DarkZaitzev, Delapouite, Faithtoken, Felbrigg, GeneralAce135,
  Guard13007, HeavenlyDog, Irongamer, John Colburn, John Redman, Kier Heyl, Lorc, Lord Berandas,
  Lucas, Pepijn Poolman, Pierre Leducq, PriorBlue, Quoting, Rihlsul, Sbed, SeregaCthtuf, Skoll,
  Sparker, SpencerDub, Starseeker, Viscious Speed, Willdabeast, Zajkonur and Zeromancer. The marks
  were rasterized to 64×64, their background square removed and recolored white so the game can tint
  them; `AUTHORS.txt` names each mark's author, and the icon browser's tooltip does too.

