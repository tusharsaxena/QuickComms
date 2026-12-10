# Quick Comms (Retail and Forever)

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5_and_Forever_1.60.1-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1765410)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-2180%2F2180_passing-green)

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

**_Comms Pad_**

![Comms pad](https://media.forgecdn.net/attachments/2107/1/quickcomms-screenshot-01-png.png)

**_Comms Dial_**

![Comms dial](https://media.forgecdn.net/attachments/2107/2/quickcomms-screenshot-02-png.png)

**_Group editor_**

![Group editor](https://media.forgecdn.net/attachments/2107/3/quickcomms-screenshot-03-png.png)

**_Group situations_**

![Group situations](https://media.forgecdn.net/attachments/2107/4/quickcomms-screenshot-04-png.png)

**_Callout editor_**

![Callout editor](https://media.forgecdn.net/attachments/2107/5/quickcomms-screenshot-05-png.png)

## Usage

Step into a dungeon, a key, a raid, an arena or a battleground and the Comms Pad shows the callouts for it.
Click one to send it. To move the pad, type `/qc unlock`, drag the strip on its edge, then `/qc lock`.
The pad's header row carries a lock, a gear for its settings and an X; the drag strip has the gear
and the X too, plus a `?`, and a right-click on the strip also opens the pad's settings. The X hides
that one pad and keeps its settings, and `/qc show`, Show window on the minimap menu, or Show this pad
on the pad's settings page brings it back. `/qc toggle`, or the Toggle Comms Pads key, hides every
pad until you bring them back.

The Comms Dial opens on a key you bind under Options → Keybindings → Ka0s Quick Comms, or on the
Keybindings tab of this addon's General page. With one group active it opens straight on that
group's callouts; with several it shows the groups first. Click a slice, or press 1 to 8, to send it
or open it. A right click goes back a ring, and when a ring holds more than fits, the arrows under the
dial, the Left and Right arrow keys or the mouse wheel turn the page. Escape, the key again or a click
outside closes it, and the next press opens it where you left off. How it animates as it opens and
closes is yours to pick, on the Dial page's Layout and animation tab.

Your own callouts live on the Groups page. Add callout opens a small editor for the name, the text,
the channel, an emote, a ping, a raid marker and an icon, and the text can carry tokens such as
`{target}` or `{coordinates}` (the "i" beside it lists them all). A group's When tab says where it
shows. Its Role condition follows the role you play, read from the game (on WoW Forever, from the
talent tree you spent most in); pick your own on General → Behavior → Role, saved per character. The
built-in groups are ordinary groups too, so change or delete whatever you like; Restore built-in
groups puts back anything you deleted. How the pad and the dial look is up to you, on the Pad and
Dial pages.

The whole addon wears a skin: Ka0s Default, or one of eight others. A small picker asks once, the
first time you log in, and `/qc skin` or Open skin selector on the minimap menu brings it back. Pick
a skin from its list to preview it on the windows and pads, and Apply keeps it. The eye turns test
mode on or off so the pads show their placeholder buttons while you choose, and however the picker
closes, test mode goes back the way it was. Its close button and Escape also put back the skin you
had. The gear keeps your pick and opens General → Skin, where the same choice sits beside Font
outline and the font and texture pickers. The skin sets the windows' colors and the pads' and dials'
fonts and border styles, but the colors you give a pad or a dial stay yours, and unticking *Use the
skin's font* or *Use the skin's border* on one of their tabs keeps your own.

`/qc test`, or Test mode on General → Master controls, fills every pad with four numbered groups of
placeholder buttons, opens dial 1 under an amber TEST MODE strip and shows a sample thank toast
marked TEST, so you can place everything before your next run. Combat ends it. To check how things
look somewhere else, pick a situation in **Preview as** on the same tab, or type `/qc preview`. A
small window lets you switch situations or end the preview, and the dial's strip names the situation.
While you preview, and in test mode, a click sends nothing: the button flashes and glows as a send
would, and chat shows you the line it would have sent. Editing a group on the Groups page previews
just that group. To see why a group is showing, hover the pad's header or the dial's middle, or type
`/qc why`. That and the other read-outs (`/qc check` with a callout's id, `/qc probe`,
`/qc preview list`) open the debug window and write there, with one line in chat to say so; **Copy**
in that window lets you share what they found.

Everything else is under **Settings → AddOns → Ka0s Quick Comms**, and `/qc help` (or
`/quickcomms help`) lists the commands.

## How the callouts work

- Each callout is a short line of text that lives in a group. Reusing it in a second group makes a
  copy you can change on its own.
- Each group has conditions for when it applies, such as "in a Mythic+ key" or "I'm the tank". Quick
  Comms checks them against where you are and shows the groups that match, in the order you set.
- The text is prepared out of combat and loaded onto secure buttons, so a press sends it to the right
  channel (say, yell, party, instance, raid, raid warning, General or emote) even during a boss.
  General falls back to say when you haven't joined it. An emote callout sends its text as a custom
  emote (`/e`), on Retail and WoW Forever alike.
- One press can do up to four things at once: send the line, perform one of the game's own emotes
  (`/point`, `/oom`, `/incoming`...) on your target, ping the target and mark it. "Kick on me" in party,
  `/point`, an Attack ping and a skull all go from one button. A callout can also skip the line
  (Channel None) and only emote, ping or mark. The whole press has to fit in 255 bytes; a line too
  long to fit beside the rest is left out, and the other actions still go.
- You pick the emote from a dropdown in the callout editor, where the game's emotes are sorted by
  letter, and voice emotes play their sound.
  The built-in Emotes group, shown in the open world whatever your group, carries twenty of them: the
  voice calls first (`/incoming`, `/oom`, `/healme`...), then the social ones (`/wave`, `/thank`,
  `/dance`...).
- Thirteen of the built-in callouts perform a fitting emote with their line: Hello waves, Ready readies,
  GLHF cheers, the three thanks callouts `/thank`, ggnt says bye, Rare spotted points at the rare,
  Elite help asks for help, Pulling charges, Need mana says you are out of mana, and Wipe, in Dungeon
  and in Raid, flees. Raid's
  Heal me ("Need heals on me!") plays the `/healme` voice emote. An existing profile gets the emote
  only on the callouts you left as shipped, and Dungeon and Raid gain a Heal me callout once; arena and
  battleground callouts gain none, since the game locks emotes in a PvP match.
- A new profile's Dungeon and Raid sets carry the boss calls (Soak, Spread, Stack), cooldown calls
  (Offensive, Defensive) and a Kick Target callout that names your target, pings it Warning and marks
  it with a skull, all on one press; Dungeon's Brez pings your target Assist.
- The ping is Attack, Warning, On my way or Assist, and the raid marker anything from star to skull.
  Both go through the game's own `/ping` and `/tm` commands on the same secure button, and work in
  combat too, on Retail and WoW Forever. With no target nothing is pinged or marked and the press
  tells you why; in a raid, marking needs leader or assist.
- After a press every button dims for about a second. On a boss the game quietly drops lines sent
  faster than that, so if one never arrives you get a note in chat.
- Text that starts with a slash command is refused. A callout's text is only ever chat; its ping and
  marker are the game's own `/ping` and `/tm`.

## Auto-thank

When a stranger buffs you in the open world, a small toast names them and the buff, with a **Thank**
button. Click it to `/thank` them, whisper them a thank-you ("Thanks for the {buff}, {name}!" unless you
change it), or both; leave it and it fades away. Nothing is sent unless you click.

- It is on by default in the open world only. The **Auto-thank** settings page has two tabs. General
  turns it on or off, sets what Thank sends and holds the whisper text. Filter picks where it runs
  (dungeons, raids, battlegrounds and so on), whose buffs to mute (strangers, or your friends and
  guild) and **Raid buffs only**.
- A buff counts when another player outside your group casts it on you and it lasts a minute or more.
  **Raid buffs only** narrows that to Arcane Intellect, Power Word: Fortitude and Mark of the Wild.
- No toast shows in combat. Buffs you get during a fight are toasted after it, and a toast that is up
  when a fight starts comes back afterwards.
- At most three toasts show at once, and the same player's same buff is not toasted again for ten
  minutes. Drag a toast to move them; right-click one to dismiss it. Test mode shows a sample toast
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
| Unreleased | Unreleased | - Runs on WoW Forever as well as Retail, from the same download. There it knows dungeons, raids, battlegrounds and the open world, and ships the dungeon, raid, open-world and emote groups plus Warsong Gulch, Arathi Basin and Alterac Valley<br>- One press can do up to four things: send the line, perform one of the game's emotes, ping your target and mark it. Set them in the callout editor; Channel None skips the line<br>- Emotes: an emote channel for your own `/e` lines, a dropdown of the game's emotes, and a built-in Emotes group of twenty for the open world. Thirteen built-in callouts now perform a fitting emote, and Dungeon and Raid gain a Heal me callout<br>- A new profile starts with fuller Solo, In Group, Dungeon and Raid sets, with boss calls, cooldown calls and a Kick Target callout that pings and skull-marks your target<br>- Auto-thank: when a stranger buffs you in the open world, a toast offers a **Thank** button that `/thank`s them, whispers them or both. Set it up on the new Auto-thank page<br>- A group's Role condition follows the role you play; pick your own on General → Behavior → Role, saved per character<br>- Skins: nine looks for the windows, pads and dials. A picker asks the first time you log in, and `/qc skin`, Open skin selector on the minimap menu or the new General → Skin tab change it any time. Untick *Use the skin's font* or *Use the skin's border* to keep your own, and the tab can follow EllesmereUI's look<br>- The dial animates as it opens and closes, in the style and time you pick on the Dial page's Layout and animation tab<br>- Each pad's header row carries a lock, a settings gear and an X, and its drag strip a `?`, the gear and the X. The X hides that pad until `/qc show`, Show window on the minimap menu or Show this pad brings it back, and a right-click on the strip opens the pad's settings<br>- The Dial page has fewer tabs: Slices and Hub are one Wheel tab, Layout is now Layout and animation, and Labels is now Text<br>- Test mode opens dial 1 under an amber TEST MODE strip and shows a sample thank toast, and under **Preview as** the dial's strip names the situation. A click in either flashes and glows the button as a send would<br>- `/qc why`, `/qc check`, `/qc probe` and `/qc preview list` write to the debug window, where **Copy** lets you share what they found. On WoW Forever, `/qc probe` and `/qc probe ids` gather what a bug report needs when a place shows the wrong callouts<br>- The pads and the dial now draw over other addons' windows<br>- Deleting a pad, a dial, a group or a callout, and Reset all settings, are refused during a fight, so nothing changes by accident |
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

