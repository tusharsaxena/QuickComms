local _, NS = ...
-- locales/enUS_Settings.lua — the strings only settings/ reads (localization-§6, the split at the cap).
--
-- A topic file of the canonical locale: locales/enUS.lua creates NS.L and its key-on-miss fallback;
-- this file only assigns into it, and loads directly after it (the TOC's LOAD-BEARING line). A key
-- any file outside settings/ reads lives in enUS.lua instead, since modules/, defaults/ and core/ load
-- first; tests/test_locale.lua enforces the placement both ways.

local L = NS.L

-- Chat lines and seams that degrade without the library (core/, settings/)
L["%s, so the settings CLI is unavailable."] = "%s, so the settings CLI is unavailable."
L["%s, so the settings panel is unavailable."] = "%s, so the settings panel is unavailable."

-- Slash command descriptions (settings/Slash.lua NS.COMMANDS)
L["Disable the addon"] = "Disable the addon"
L["Enable the addon"] = "Enable the addon"
L["List available commands"] = "List available commands"
L["List every setting and its current value"] = "List every setting and its current value"
L["Lock the Comms Pads in place"] = "Lock the Comms Pads in place"
L["List profiles, or switch to one: profile <name>"] =
    "List profiles, or switch to one: profile <name>"
L["Measure performance — `/qc perf` opens the step panel"] =
    "Measure performance — `/qc perf` opens the step panel"
L["Open the Ka0s Quick Comms settings panel"] = "Open the Ka0s Quick Comms settings panel"
L["Open/close the debug window — `/qc debug on|off` toggles logging"] =
    "Open/close the debug window — `/qc debug on|off` toggles logging"
L["Print a setting's current value — `/qc get <path>`"] =
    "Print a setting's current value — `/qc get <path>`"
L["Print the addon version"] = "Print the addon version"
L["Reset every setting to defaults"] = "Reset every setting to defaults"
L["Reset one setting to its default — `/qc reset <path>`"] =
    "Reset one setting to its default — `/qc reset <path>`"
L["Set a setting — `/qc set <path> <value>` (try /qc list)"] =
    "Set a setting — `/qc set <path> <value>` (try /qc list)"
L["Turn test mode on or off (placeholder buttons and wedges; it opens dial 1; combat ends it)"] =
    "Turn test mode on or off (placeholder buttons and wedges; it opens dial 1; combat ends it)"
L["Unlock the Comms Pads so they can be dragged"] = "Unlock the Comms Pads so they can be dragged"
L["Show or hide every Comms Pad (remembered per character)"] = "Show or hide every Comms Pad (remembered per character)"
L["Show every Comms Pad, the ones closed with their X too"] = "Show every Comms Pad, the ones closed with their X too"
-- a pad closed with its X, and /qc show (settings/SlashVerbs.lua, AF-STRIP-QC)
L["%s hidden. Bring it back with /qc show, Show window on the minimap menu, or Show this pad on its settings page."] =
    "%s hidden. Bring it back with /qc show, Show window on the minimap menu, or Show this pad on its settings page."
L["Every Comms Pad is already shown."] = "Every Comms Pad is already shown."
L["%s is closed. It hides when test mode ends."] = "%s is closed. It hides when test mode ends."
L["%s closed. It hides when test mode ends; bring it back with /qc show, Show window on the minimap menu, or Show this pad on its settings page."] =
    "%s closed. It hides when test mode ends; bring it back with /qc show, Show window on the minimap menu, or Show this pad on its settings page."
L["Comms Pads shown."] = "Comms Pads shown."
-- the Pad page's General tab, while the pad is closed with its X (AF-STRIP-QC)
L["You closed this pad with its X, so it is hidden on this character. Its settings are kept."] =
    "You closed this pad with its X, so it is hidden on this character. Its settings are kept."
L["Show this pad"] = "Show this pad"
L["Show this pad again on this character, as it was."] = "Show this pad again on this character, as it was."
L["Write the diagnostics report to the debug console"] =
    "Write the diagnostics report to the debug console"

-- Settings panel and chat acknowledgments
L["Profiles"] = "Profiles"
L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."] =
    "Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."
L["Settings panel is not available."] = "Settings panel is not available."
L["Slash Commands"] = "Slash Commands"
L["all settings reset to defaults"] = "all settings reset to defaults"
L["unknown command '%s'"] = "unknown command '%s'"
L["v%s slash commands"] = "v%s slash commands"
L["|cffFFFF00%s|r takes a setting path: |cffFFFF00%s|r (try |cffFFFF00%s|r). To reset everything: |cffFFFF00%s|r."] =
    "|cffFFFF00%s|r takes a setting path: |cffFFFF00%s|r (try |cffFFFF00%s|r). To reset everything: |cffFFFF00%s|r."

-- The skin (core/SkinSetup.lua; the General page's Skin tab, settings/SchemaRows.lua)
L["Skin source"] = "Skin source"
L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."] =
    "Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."
L["Skin"] = "Skin"
L["The Ka0s skin this addon wears. Changes every window and panel right away."] =
    "The Ka0s skin this addon wears. Changes every window and panel right away."
L["Ignore settings panel"] = "Ignore settings panel"
L["Keep this addon's settings panel in the game's own look. Its windows still wear the skin."] =
    "Keep this addon's settings panel in the game's own look. Its windows still wear the skin."
L["Ignore fonts"] = "Ignore fonts"
L["Keep every font in this addon as the game draws it. The skin still colors the text."] =
    "Keep every font in this addon as the game draws it. The skin still colors the text."
L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."] =
    "The font this addon's text uses, over the skin's own. Empty keeps the skin's."
L["Texture"] = "Texture"
L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."] =
    "The texture this addon's bars use, over the skin's own. Empty keeps the skin's."

-- The reserved `skin` verb's help: LibKa0s's SKIN_PICKER_STRINGS.VERB_HELP, one wording for every host.
L["Choose a skin: open the skin picker"] = "Choose a skin: open the skin picker"

-- The Font outline row (LibKa0s v1.82.0, D-06): the library's three modes, in the Skin tab's words.
L["Font outline"] = "Font outline"
L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."] =
    "Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."
L["Skin picker seen"] = "Skin picker seen"
L["Whether the first-run skin picker was closed on this profile."] =
    "Whether the first-run skin picker was closed on this profile."
L["Behavior"] = "Behavior"

-- General > Window: the fade (LibKa0s#98, settings/SchemaRows.lua; the library's WINDOW_STRINGS). The
-- tab's name is the key the Pads page's Window tab already has, below.
L["Fade windows and displays"] = "Fade windows and displays"
L["Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once."] =
    "Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once."
L["Fade-in duration (s)"] = "Fade-in duration (s)"
L["How long a window or display takes to fade in, in seconds. 0 shows it at once."] =
    "How long a window or display takes to fade in, in seconds. 0 shows it at once."
L["Fade-out duration (s)"] = "Fade-out duration (s)"
L["How long a window or display takes to fade out, in seconds. 0 hides it at once."] =
    "How long a window or display takes to fade out, in seconds. 0 hides it at once."
-- Its fourth row (LibKa0s#167): the scale of the library's own windows. Its tooltip is the
-- library's, composed from the windows settings/SchemaRows.lua names (LibKa0s#179).
L["Tool window scale"] = "Tool window scale"
L["When you are solo"] = "When you are solo"
L["What a Smart group or Smart lead callout does when you are not in a group."] = "What a Smart group or Smart lead callout does when you are not in a group."
L["Do nothing"] = "Do nothing"
L["Print to me"] = "Print to me"
L["Send to Say"] = "Send to Say"
L["Spam guard (seconds)"] = "Spam guard (seconds)"
L["Shortest time between any two callouts. Bosses silently drop messages sent faster than about a second apart."] = "Shortest time between any two callouts. Bosses silently drop messages sent faster than about a second apart."
L["Note dropped callouts in chat"] = "Note dropped callouts in chat"
L["Print a one-line note when a callout seems to have been dropped by the game."] = "Print a one-line note when a callout seems to have been dropped by the game."
L["Explain why groups show (tooltips)"] = "Explain why groups show (tooltips)"
L["Show which conditions matched in the pad and dial tooltips."] = "Show which conditions matched in the pad and dial tooltips."
L["Show callout tooltips"] = "Show callout tooltips"
L["Show what a pad button or a dial slice sends while the mouse is over it. While it is off, an icon only button never shows its callout's name or why it is locked."] =
    "Show what a pad button or a dial slice sends while the mouse is over it. While it is off, an icon only button never shows its callout's name or why it is locked."
L["Show the LOCKDOWN tag"] = "Show the LOCKDOWN tag"
L["Show LOCKDOWN on a pad or dial when lockdown is blocking one of its callouts."] = "Show LOCKDOWN on a pad or dial when lockdown is blocking one of its callouts."
L["Play a sound on send"] = "Play a sound on send"
L["Play a sound when a callout is sent."] = "Play a sound when a callout is sent."
L["Sound"] = "Sound"
L["The sound played when a callout is sent."] = "The sound played when a callout is sent."
L["Sound channel"] = "Sound channel"
L["The game's volume slider the sound follows."] = "The game's volume slider the sound follows."
L["Master"] = "Master"
L["Sound effects"] = "Sound effects"
L["Music"] = "Music"
L["Ambience"] = "Ambience"
L["Dialog"] = "Dialog"
L["Put instance-specific groups first"] = "Put instance-specific groups first"
L["Groups for a specific dungeon or battleground move above general ones on each pad and dial."] = "Groups for a specific dungeon or battleground move above general ones on each pad and dial."

-- Battleground sub-groups (defaults/BuiltIns_Battlegrounds.lua, 2026-10-20)
L["Show the line a callout would send here (never sends)"] = "Show the line a callout would send here (never sends)"
L["No callout with id %s."] = "No callout with id %s."
L["%s -> not sent here (%s)"] = "%s -> not sent here (%s)"
L["  channel: %s, %d of 255 bytes"] = "  channel: %s, %d of 255 bytes"
L["  action: %s, %d of 255 bytes"] = "  action: %s, %d of 255 bytes"
L["  locked: %s"] = "  locked: %s"
L["%s -> would print locally, not sent (solo fallback: self)"] = "%s -> would print locally, not sent (solo fallback: self)"
L["  baked at send time: %s"] = "  baked at send time: %s"
L["  unknown tokens: %s"] = "  unknown tokens: %s"
-- /qc check for a callout with several actions (settings/SlashVerbs.lua CheckLines, CA-M2-10).
L["%s -> %d actions"] = "%s -> %d actions"
L["  %s: %s, %d of 255 bytes"] = "  %s: %s, %d of 255 bytes"
L["  %s: not sent here (%s)"] = "  %s: not sent here (%s)"
L["  %s: not sent here (%s), %d of %d bytes"] = "  %s: not sent here (%s), %d of %d bytes"
L["  %s: would print locally, not sent (solo fallback: self)"] = "  %s: would print locally, not sent (solo fallback: self)"
L["  channel: %s"] = "  channel: %s"
L["  macro: %d of 255 bytes"] = "  macro: %d of 255 bytes"

-- Member rows (settings/SchemaMembers.lua, settings/Schema.lua)
L["Name the callout id: /qc set callout.<field> <id> <value>."] = "Name the callout id: /qc set callout.<field> <id> <value>."
L["No group to edit: make one on the Groups page."] = "No group to edit: make one on the Groups page."
L["No pad to edit: make one on the Pad page."] = "No pad to edit: make one on the Pad page."
L["A name is 1 to 32 characters."] = "A name is 1 to 32 characters."
L["Callout text must be text."] = "Callout text must be text."
L["That is not a channel Quick Comms sends on."] = "That is not a channel Quick Comms sends on."
L["An icon is a texture id or a texture path."] = "An icon is a texture id or a texture path."
L["An icon color is six hex digits (rrggbb), or empty for none."] = "An icon color is six hex digits (rrggbb), or empty for none."
L["Only a LibKa0s glyph takes a color: choose one as the icon first."] = "Only a LibKa0s glyph takes a color: choose one as the icon first."
L["A position is two anchor points and two numbers."] = "A position is two anchor points and two numbers."
L["That condition is not one Quick Comms knows."] = "That condition is not one Quick Comms knows."
L["The lowest key level is above the highest."] = "The lowest key level is above the highest."
L["A parent group is one of your groups, or none."] = "A parent group is one of your groups, or none."
L["A group cannot be inside itself."] = "A group cannot be inside itself."
L["That group is inside another group: groups go one level deep."] = "That group is inside another group: groups go one level deep."
L["This group holds groups of its own, so it cannot go inside another: groups go one level deep."] = "This group holds groups of its own, so it cannot go inside another: groups go one level deep."
L["That is not one of the choices."] = "That is not one of the choices."
L["Smart group (instance, raid or party)"] = "Smart group (instance, raid or party)"
L["Smart lead (raid warning when you can)"] = "Smart lead (raid warning when you can)"
L["Smart group"] = "Smart group"
L["Smart lead"] = "Smart lead"
L["General (/1; Say when not joined)"] = "General (/1; Say when not joined)"

-- Game emotes (QFE-E2, QuickComms#15).
L["An emote is the game's emote token, such as POINT, or empty for none."] = "An emote is the game's emote token, such as POINT, or empty for none."
L["The game emote this callout performs, by its token (POINT) or command (/point), after its chat line if it has one. It acts on your target, as the game's own emote does."] = "The game emote this callout performs, by its token (POINT) or command (/point), after its chat line if it has one. It acts on your target, as the game's own emote does."
L["(no emote)"] = "(no emote)"
L["%s (not on this client)"] = "%s (not on this client)"
L["Mark"] = "Mark"
L["Emote token: %s"] = "Emote token: %s"
L["Emotes: %s"] = "Emotes: %s"
L["A voice emote: it also plays its sound."] = "A voice emote: it also plays its sound."
L["Pick an emote from the list."] = "Pick an emote from the list."

-- The callout editor's four action slots (#16, CA-M2-7); None is the gameEmote kind (D10).
L["None (no chat line)"] = "None (no chat line)"
L["Emote (optional)"] = "Emote (optional)"

-- What a callout with several actions sends (settings/Callouts.lua PreviewLines, CA-M2-9).
L['"%s" in %s'] = '"%s" in %s'
L["ping %s"] = "ping %s"
L["mark %s"] = "mark %s"
L["clear the mark"] = "clear the mark"
L["Pings: %s"] = "Pings: %s"
L["Marks: %s"] = "Marks: %s"
L["Macro: %d of 255 bytes"] = "Macro: %d of 255 bytes"
L["Needs a target when pressed."] = "Needs a target when pressed."

-- Pings and raid target markers (#17, #18; CA-M1-5).
L["Ping"] = "Ping"
L["Raid marker"] = "Raid marker"
L["The ping this callout places on your target: Attack, Warning, On my way or Assist. None places no ping."] = "The ping this callout places on your target: Attack, Warning, On my way or Assist. None places no ping."
L["The raid target marker this callout puts on your target, from star to skull. Clear mark takes your target's mark off. None marks nothing."] =
    "The raid target marker this callout puts on your target, from star to skull. Clear mark takes your target's mark off. None marks nothing."
L["A ping is attack, warning, onmyway or assist, or none."] = "A ping is attack, warning, onmyway or assist, or none."
L["A marker is a number from 1 (star) to 8 (skull), 0 to clear the mark, or -1 for none."] =
    "A marker is a number from 1 (star) to 8 (skull), 0 to clear the mark, or -1 for none."
L["%s (voice)"] = "%s (voice)"
L["Pick one of the game's emotes, A to Z. Voice emotes play their sound."] = "Pick one of the game's emotes, A to Z. Voice emotes play their sound."
L["Sections"] = "Sections"
L["One list"] = "One list"
L["Tabs (the mouse wheel switches)"] = "Tabs (the mouse wheel switches)"
L["Horizontal"] = "Horizontal"
L["Vertical"] = "Vertical"
L["Grid"] = "Grid"
L["Right and down"] = "Right and down"
L["Left and down"] = "Left and down"
L["Right and up"] = "Right and up"
L["Left and up"] = "Left and up"
L["Icon and label"] = "Icon and label"
L["Icon only"] = "Icon only"
L["Label only"] = "Label only"
L["Always"] = "Always"
L["Only in combat"] = "Only in combat"
L["Only out of combat"] = "Only out of combat"
L["When a group is active"] = "When a group is active"
L["Never"] = "Never"
L["Out of combat"] = "Out of combat"
L["Until the mouse is over it"] = "Until the mouse is over it"
L["Name"] = "Name"
L["What the button and the lists call this callout."] = "What the button and the lists call this callout."
L["Text"] = "Text"
L["What is sent. Tokens in braces are filled in: {target}, {focus}, {skull}, {me}, {spec}, {key}, {dungeon}, {coordinates}, {spell:ID}; in a raid, {group1} to {group8}. Press Enter to apply."] = "What is sent. Tokens in braces are filled in: {target}, {focus}, {skull}, {me}, {spec}, {key}, {dungeon}, {coordinates}, {spell:ID}; in a raid, {group1} to {group8}. Press Enter to apply."
L["Channel"] = "Channel"
L["Where it is sent. Smart group picks instance, raid or party chat for the group you are in when the pad is built."] = "Where it is sent. Smart group picks instance, raid or party chat for the group you are in when the pad is built."
L["Icon"] = "Icon"
L["A texture id (a number) or a texture path (a LibKa0s icon by its path). Leave it empty for the default icon. Press Enter to apply."] = "A texture id (a number) or a texture path (a LibKa0s icon by its path). Leave it empty for the default icon. Press Enter to apply."
L["Icon color"] = "Icon color"
L["The color a LibKa0s glyph icon is drawn in: six hex digits (rrggbb). Leave it empty for white."] = "The color a LibKa0s glyph icon is drawn in: six hex digits (rrggbb). Leave it empty for white."
L["What the pad's section and the lists call this group. Press Enter or click Save to store it."] = "What the pad's section and the lists call this group. Press Enter or click Save to store it."
L["Enable this group"] = "Enable this group"
L["Show this group wherever its When matches (its parent's, while Inherit when conditions is ticked). Off keeps the group and its place on every pad."] = "Show this group wherever its When matches (its parent's, while Inherit when conditions is ticked). Off keeps the group and its place on every pad."
L["Parent group"] = "Parent group"
L["The group this one sits inside. It shows wherever that group does, in a section (or a ring) of its own, while its conditions match (its parent's, while Inherit when conditions is ticked). None makes it a group of its own."] = "The group this one sits inside. It shows wherever that group does, in a section (or a ring) of its own, while its conditions match (its parent's, while Inherit when conditions is ticked). None makes it a group of its own."
L["Inherit when conditions"] = "Inherit when conditions"
L["All dungeons and raids"] = "All dungeons and raids"
L["Match in any dungeon, Mythic+ key or raid. The instances listed below are kept, unused, until you untick this."] = "Match in any dungeon, Mythic+ key or raid. The instances listed below are kept, unused, until you untick this."
L["All battlegrounds"] = "All battlegrounds"
L["Match in any battleground. The battlegrounds listed below are kept, unused, until you untick this."] = "Match in any battleground. The battlegrounds listed below are kept, unused, until you untick this."
L["All arenas"] = "All arenas"
L["Match in any arena. The arenas listed below are kept, unused, until you untick this."] = "Match in any arena. The arenas listed below are kept, unused, until you untick this."
L["Use the parent group's When instead of this group's own. This group's own conditions are kept for when you untick it. Only a group inside another group inherits."] =
    "Use the parent group's When instead of this group's own. This group's own conditions are kept for when you untick it. Only a group inside another group inherits."
L["When"] = "When"
L["The conditions under which this group is active. Every condition you set must match; a condition left as Any does not limit the group; within a condition, any value may."] = "The conditions under which this group is active. Every condition you set must match; a condition left as Any does not limit the group; within a condition, any value may."
L["What the drag strip and the lists call this pad. Press Enter or click Save to store it."] = "What the drag strip and the lists call this pad. Press Enter or click Save to store it."
L["Draw this pad. A disabled pad keeps its groups and its settings."] = "Draw this pad. A disabled pad keeps its groups and its settings."
L["Groups"] = "Groups"
L["Show groups as"] = "Show groups as"
L["Sections under small headings, one merged list, or one group at a time (the mouse wheel over the pad switches; not in combat)."] = "Sections under small headings, one merged list, or one group at a time (the mouse wheel over the pad switches; not in combat)."
L["Layout"] = "Layout"
L["Layout and animation"] = "Layout and animation"
L["Shape and size"] = "Shape and size"
L["Orientation"] = "Orientation"
L["One row, one column, or a grid."] = "One row, one column, or a grid."
L["Grid columns"] = "Grid columns"
L["Buttons per row when the orientation is Grid."] = "Buttons per row when the orientation is Grid."
L["Parent group (Groups > General)"] = "Parent group (Groups > General)"
L["Orientation set to Grid"] = "Orientation set to Grid"
L["Multiplied by Master scale on the General page > Master controls."] = "Multiplied by Master scale on the General page > Master controls."
L["Draw the shine from the skin. Shine look, Shine strength (%), Shine color, Bloom color A and Bloom color B keep their values, and are not read while this is on."] =
    "Draw the shine from the skin. Shine look, Shine strength (%), Shine color, Bloom color A and Bloom color B keep their values, and are not read while this is on."
L["Shine look set to anything but None"] = "Shine look set to anything but None"
L["Show glow, and Glow style set to Pixel border, Auto cast sparkles or Proc (flipbook)"] =
    "Show glow, and Glow style set to Pixel border, Auto cast sparkles or Proc (flipbook)"
L["Hub style set to Hollow ring or Target"] = "Hub style set to Hollow ring or Target"
L["Draw the hub border from the skin. The Hub border color row keeps its value, and is not read while this is on. Hub border thickness (px) is not read either while the skin has a border style of its own."] =
    "Draw the hub border from the skin. The Hub border color row keeps its value, and is not read while this is on. Hub border thickness (px) is not read either while the skin has a border style of its own."
L["Dot border thickness above 0"] = "Dot border thickness above 0"
L["Indicator background color"] = "Indicator background color"
L["Growth direction"] = "Growth direction"
L["Which way new buttons are added."] = "Which way new buttons are added."
L["Button style"] = "Button style"
L["Icon only puts the callout's name in its tooltip."] = "Icon only puts the callout's name in its tooltip."
L["Pad scale"] = "Pad scale"
L["Scales this pad."] = "Scales this pad."
L["Button spacing (px)"] = "Button spacing (px)"
L["Gap between the buttons, in pixels."] = "Gap between the buttons, in pixels."
L["Position"] = "Position"
L["Where the pad sits. Drag it while unlocked, or type an offset."] = "Where the pad sits. Drag it while unlocked, or type an offset."
L["Minimized"] = "Minimized"
L["Folded to its header row. The minimize mark on the pad's header folds and expands it; its position and layout are kept."] =
    "Folded to its header row. The minimize mark on the pad's header folds and expands it; its position and layout are kept."
L["Header"] = "Header"
L["Section titles"] = "Section titles"
L["Window"] = "Window"
L["Header height (px)"] = "Header height (px)"
L["Section title height (px, 0 = automatic)"] = "Section title height (px, 0 = automatic)"
L["How tall each section title's row is, in pixels. 0 grows it to hold its font."] =
    "How tall each section title's row is, in pixels. 0 grows it to hold its font."
L["Buttons"] = "Buttons"
L["Size"] = "Size"
L["Button width (px)"] = "Button width (px)"
L["How wide a labeled button is. An icon-only button stays square around its icon."] =
    "How wide a labeled button is. An icon-only button stays square around its icon."
L["Button height (px, 0 = automatic)"] = "Button height (px, 0 = automatic)"
L["How tall a labeled button is, in pixels. 0 grows it to hold its font and its icon. An icon-only button stays square around its icon."] =
    "How tall a labeled button is, in pixels. 0 grows it to hold its font and its icon. An icon-only button stays square around its icon."
L["Draw a glow around each button."] = "Draw a glow around each button."
L["Shine"] = "Shine"
L["Shine look"] = "Shine look"
L["Gloss cap"] = "Gloss cap"
L["Gloss fade"] = "Gloss fade"
L["Glass orb"] = "Glass orb"
L["Frosted glass"] = "Frosted glass"
L["Fluid glass"] = "Fluid glass"
L["Bevel"] = "Bevel"
L["Rim light"] = "Rim light"
L["Shine strength (%)"] = "Shine strength (%)"
L["Shine color"] = "Shine color"
L["Bloom color A"] = "Bloom color A"
L["Bloom color B"] = "Bloom color B"
L["A glossy overlay: Gloss cap, Gloss fade, Glass orb, Frosted glass, Fluid glass, Bevel or Rim light. None draws none."] =
    "A glossy overlay: Gloss cap, Gloss fade, Glass orb, Frosted glass, Fluid glass, Bevel or Rim light. None draws none."
L["How strong the shine is."] = "How strong the shine is."
L["How tall the pad's header row is, in pixels: the row with the situation (World, M+, Raid) and the collapse button."] =
    "How tall the pad's header row is, in pixels: the row with the situation (World, M+, Raid) and the collapse button."
L["Visibility"] = "Visibility"
L["When this pad shows. General visibility applies on top. When a group is active is decided at the last change out of combat."] = "When this pad shows. General visibility applies on top. When a group is active is decided at the last change out of combat."
L["Fade"] = "Fade"
L["Fade the pad out of combat, or until the mouse is over it."] = "Fade the pad out of combat, or until the mouse is over it."
L["Faded opacity"] = "Faded opacity"
L["Opacity of the pad while it is faded."] = "Opacity of the pad while it is faded."
L["an instance id (a whole number)"] = "an instance id (a whole number)"
L["a specialization id (a whole number)"] = "a specialization id (a whole number)"
L["Name-Realm"] = "Name-Realm"
L["%s does not take %s. It takes: %s."] = "%s does not take %s. It takes: %s."
L["That position is too far off the screen."] = "That position is too far off the screen."

-- Member rows on the command line (settings/Slash.lua)
L["A position is `x y` or `POINT RELATIVEPOINT x y`."] = "A position is `x y` or `POINT RELATIVEPOINT x y`."
L["Name a condition: %s."] = "Name a condition: %s."
L["A key level is `min-max`; either end may be empty."] = "A key level is `min-max`; either end may be empty."
L["always"] = "always"
L["the default place"] = "the default place"
L["(nothing to edit)"] = "(nothing to edit)"

-- Preview as… (modules/Preview.lua, settings/Panel.lua, settings/SlashVerbs.lua)
L["Draw every pad, and open dial 1, as it would look in another situation. Nothing on them sends. A small window lets you switch it or end it; combat ends it."] = "Draw every pad, and open dial 1, as it would look in another situation. Nothing on them sends. A small window lets you switch it or end it; combat ends it."
L["Preview the pads and dials as another situation in a small window — `/qc preview` here, `/qc preview <name>`, `off`, or `list`"] = "Preview the pads and dials as another situation in a small window — `/qc preview` here, `/qc preview <name>`, `off`, or `list`"
L["Preview as (now: %s):"] = "Preview as (now: %s):"
L["  %s: %s"] = "  %s: %s"
L["No situation named %s. Type /qc preview list for the list."] = "No situation named %s. Type /qc preview list for the list."
L["Previewing: %s"] = "Previewing: %s"
L["Preview off."] = "Preview off."

-- Preview while editing (modules/Preview.lua, modules/Surfaces.lua, settings/Groups.lua)
L["Preview while editing"] = "Preview while editing"
L["While this page is open, every pad and dial shows only the group you are editing, with the groups inside it, whatever its When says. Nothing on them sends. It ends when you leave this page or combat starts."] = "While this page is open, every pad and dial shows only the group you are editing, with the groups inside it, whatever its When says. Nothing on them sends. It ends when you leave this page or combat starts."

-- Why is this showing? (modules/Surfaces.lua, modules/Pad.lua, settings/SlashVerbs.lua)
L["Say why each pad and dial shows the groups it shows"] = "Say why each pad and dial shows the groups it shows"
L["%s (%s):"] = "%s (%s):"
L["Nothing is showing: no pad or dial has been built yet."] = "Nothing is showing: no pad or dial has been built yet."

-- Editor pages (settings/Editors.lua)
L["Drag to reorder"] = "Drag to reorder"
L["Remove"] = "Remove"
L["Edit"] = "Edit"
L["Add"] = "Add"
L["Delete '%s'? This cannot be undone."] = "Delete '%s'? This cannot be undone."

-- Callout helpers and the callout popup (settings/Callouts.lua, settings/CalloutPopup.lua)
L["New callout"] = "New callout"
L["Sends: %s"] = "Sends: %s"
L["%d of 255 bytes"] = "%d of 255 bytes"
L["%d of %d bytes"] = "%d of %d bytes"
L["Too long to send with its other actions."] = "Too long to send with its other actions."
L["Sends nothing here: %s"] = "Sends nothing here: %s"
L["Unknown tokens, sent as typed: %s"] = "Unknown tokens, sent as typed: %s"
L["Empty here: %s"] = "Empty here: %s"
L["Tokens"] = "Tokens"
L["Type a token into the text. It is filled in when the callout is sent."] = "Type a token into the text. It is filled in when the callout is sent."
L["Your target's name, filled in by the game as it sends."] = "Your target's name, filled in by the game as it sends."
L["Your focus's name, filled in by the game as it sends."] = "Your focus's name, filled in by the game as it sends."
L["Your character's name."] = "Your character's name."
L["Your role: tank, healer or damage."] = "Your role: tank, healer or damage."
L["The keystone level. Empty outside Mythic+."] = "The keystone level. Empty outside Mythic+."
L["The keystone dungeon's name. Empty outside Mythic+."] = "The keystone dungeon's name. Empty outside Mythic+."
L["Your map position, as 45.2, 61.8. Empty where the map does not show you (dungeons, raids)."] = "Your map position, as 45.2, 61.8. Empty where the map does not show you (dungeons, raids)."
L["That raid group, filled in by the game. Raid only."] = "That raid group, filled in by the game. Raid only."
L["The %s raid marker."] = "The %s raid marker."
L["A link to the spell with that id."] = "A link to the spell with that id."
L["Edit callout"] = "Edit callout"
L["Save"] = "Save"
L["Cancel"] = "Cancel"
L["Save this callout to the group and close."] = "Save this callout to the group and close."
L["Close without saving. Nothing changes."] = "Close without saving. Nothing changes."
L["Too long: with its channel and tokens, a line is at most %d bytes."] = "Too long: with its channel and tokens, a line is at most %d bytes."
L["Duplicate group"] = "Duplicate group"
L["Delete group…"] = "Delete group…"
L["Callouts"] = "Callouts"

-- The When editor (settings/Groups_When.lua)
L["Mythic Keystone"] = "Mythic Keystone"
L["Story"] = "Story"
L["Follower"] = "Follower"
L["Instance group (LFG, LFR or a battleground)"] = "Instance group (LFG, LFR or a battleground)"
L["Leader"] = "Leader"
L["The kind of place you are in."] = "The kind of place you are in."
L["Specific dungeons or raids, by instance."] = "Specific dungeons or raids, by instance."
L["The instance's difficulty."] = "The instance's difficulty."
L["The Mythic+ key level, from the lowest to the highest. Leave a box empty for no limit."] = "The Mythic+ key level, from the lowest to the highest. Leave a box empty for no limit."
L["The kind of group you are in."] = "The kind of group you are in."
L["Whether you lead the group or assist."] = "Whether you lead the group or assist."
L["Your class."] = "Your class."
L["Your specialization."] = "Your specialization."
L["Your group role."] = "Your group role."
L["Specific characters, as Name-Realm."] = "Specific characters, as Name-Realm."
L["Specific battlegrounds."] = "Specific battlegrounds."
L["Specific arenas."] = "Specific arenas."
L["Specialization %d"] = "Specialization %d"
L["%s: %s"] = "%s: %s"
L["%s (%d)"] = "%s (%d)"
L["Active now."] = "Active now."
L["Not active now:"] = "Not active now:"
L["%s does not match."] = "%s does not match."
L["Off: this group is turned off."] = "Off: this group is turned off."
L["In the preview (%s): %s"] = "In the preview (%s): %s"
L["A key level is a whole number."] = "A key level is a whole number."
L["Lowest key level"] = "Lowest key level"
L["Highest key level"] = "Highest key level"
L["instance"] = "instance"
L["instances"] = "instances"
L["battleground"] = "battleground"
L["battlegrounds"] = "battlegrounds"
L["arena"] = "arena"
L["arenas"] = "arenas"
L["character"] = "character"
L["characters"] = "characters"
L["Add an instance"] = "Add an instance"
L["Type an instance id or a listed name, then press Enter or Add."] = "Type an instance id or a listed name, then press Enter or Add."
L["Add the instance you are in"] = "Add the instance you are in"
L["Add a battleground"] = "Add a battleground"
L["Type a battleground's id or name, then press Enter or Add."] = "Type a battleground's id or name, then press Enter or Add."
L["Add the battleground you are in"] = "Add the battleground you are in"
L["Add an arena"] = "Add an arena"
L["Type an arena's id or name, then press Enter or Add."] = "Type an arena's id or name, then press Enter or Add."
L["Add the arena you are in"] = "Add the arena you are in"
L["Add a character"] = "Add a character"
L["Type Name-Realm, or a name on your realm, then press Enter or Add."] = "Type Name-Realm, or a name on your realm, then press Enter or Add."
L["Add this character"] = "Add this character"
L["None yet."] = "None yet."
L["No groups yet. Click New group to make one."] = "No groups yet. Click New group to make one."
L["You are not in an instance."] = "You are not in an instance."
L["You are not in a battleground."] = "You are not in a battleground."
L["You are not in an arena."] = "You are not in an arena."
L["Your character is not known yet."] = "Your character is not known yet."
L["A character is Name-Realm, or a name on your realm."] = "A character is Name-Realm, or a name on your realm."
L["%s does not take %s. It takes an id, or a listed name."] = "%s does not take %s. It takes an id, or a listed name."
L["Every condition you set must match. A condition left as Any does not limit the group."] =
    "Every condition you set must match. A condition left as Any does not limit the group."
L["Any"] = "Any"
L["%d to %d"] = "%d to %d"
L["%d or higher"] = "%d or higher"
L["%d or lower"] = "%d or lower"
L["%d instances"] = "%d instances"
L["%d battlegrounds"] = "%d battlegrounds"
L["%d arenas"] = "%d arenas"
L["%d characters"] = "%d characters"
L["Select all"] = "Select all"
L["Tick every choice listed here."] = "Tick every choice listed here."
L["Clear (Any)"] = "Clear (Any)"
L["Untick every choice, so this condition does not limit the group."] = "Untick every choice, so this condition does not limit the group."
L["Uses %s's conditions. Untick Inherit when conditions above to set this group's own."] =
    "Uses %s's conditions. Untick Inherit when conditions above to set this group's own."

-- Groups page (settings/Groups.lua)
L["New group"] = "New group"
L["Delete this group and its callouts, and take it off every pad. Asks first."] = "Delete this group and its callouts, and take it off every pad. Asks first."
L["No callouts in this group yet. Add one above."] = "No callouts in this group yet. Add one above."
L["Delete '%s' and its callouts? This cannot be undone."] = "Delete '%s' and its callouts? This cannot be undone."
L["Delete '%s' and its callouts? The groups inside it become top-level groups, in its place on every pad and dial. This cannot be undone."] = "Delete '%s' and its callouts? The groups inside it become top-level groups, in its place on every pad and dial. This cannot be undone."
L["None"] = "None"
L["%s holds %s, so it cannot go inside another group: groups go one level deep."] = "%s holds %s, so it cannot go inside another group: groups go one level deep."
L["Add callout"] = "Add callout"
L["Make a new callout at the end of this group: its name, text, channel and icon, saved when you click Save."] = "Make a new callout at the end of this group: its name, text, channel and icon, saved when you click Save."
L["Reuse callout"] = "Reuse callout"
L["Add a copy of the picked callout to the end of this group. Editing the copy leaves the original as it is."] = "Add a copy of the picked callout to the end of this group. Editing the copy leaves the original as it is."
L["Edit its name, actions and icon."] = "Edit its name, actions and icon."
L["Delete this callout. Asks first."] = "Delete this callout. Asks first."
L["This group has no callouts yet."] = "This group has no callouts yet."
L["Which group this page edits. A green dot marks a group active now (or in the preview)."] = "Which group this page edits. A green dot marks a group active now (or in the preview)."
L["Make a new group, put it at the top of every pad, and edit it here."] = "Make a new group, put it at the top of every pad, and edit it here."
L["The callouts this group shows, in order."] = "The callouts this group shows, in order."
L["What it sends"] = "What it sends"
L["What each callout sends here, or in the preview."] = "What each callout sends here, or in the preview."
L["Callout"] = "Callout"
L["What it sends here"] = "What it sends here"
L["%s: the copy is on no pad yet. Add it under Pad > Groups."] = "%s: the copy is on no pad yet. Add it under Pad > Groups."
L["%s: the copy is inside %s, beside the original."] = "%s: the copy is inside %s, beside the original."
L["Restore built-in groups"] = "Restore built-in groups"
L["Bring back every built-in group, and every built-in callout, you deleted, as new ones: a group at the end of every pad and dial. Nothing you have is changed."] = "Bring back every built-in group, and every built-in callout, you deleted, as new ones: a group at the end of every pad and dial. Nothing you have is changed."
L["Every built-in group and callout is here already: nothing to restore."] = "Every built-in group and callout is here already: nothing to restore."
L["Restore built-in groups: %d groups and %d callouts came back. A set that came back is at the end of every pad and dial."] = "Restore built-in groups: %d groups and %d callouts came back. A set that came back is at the end of every pad and dial."
L["Pick a callout to copy into this group, from any of your other groups. Add puts the copy at the end."] = "Pick a callout to copy into this group, from any of your other groups. Add puts the copy at the end."
L["Turn the selected group back on, turn Inherit when conditions back on, and turn Preview while editing back on. Its name, icon, parent, callouts and own When are kept."] =
    "Turn the selected group back on, turn Inherit when conditions back on, and turn Preview while editing back on. Its name, icon, parent, callouts and own When are kept."
L["Make a copy of this group, with copies of its callouts and the same When. The copy is on no pad until you add it under Pad > Groups."] = "Make a copy of this group, with copies of its callouts and the same When. The copy is on no pad until you add it under Pad > Groups."
L["Make a copy of this group, with copies of its callouts and the same When. The copy sits in the same parent group, beside this one."] = "Make a copy of this group, with copies of its callouts and the same When. The copy sits in the same parent group, beside this one."

-- Comms Pad page (settings/Pads.lua)
L["Comms Pad %d"] = "Comms Pad %d"
L["A position is a number of pixels."] = "A position is a number of pixels."
L["No pads yet. Click New pad to make one."] = "No pads yet. Click New pad to make one."
L["Unlock all pads"] = "Unlock all pads"
L["Lock all pads"] = "Lock all pads"
L["Unlocked, every pad shows a strip to drag it by. The same switch as Lock frame on the General page > Master controls, and as /qc lock and /qc unlock."] =
    "Unlocked, every pad shows a strip to drag it by. The same switch as Lock frame on the General page > Master controls, and as /qc lock and /qc unlock."
L["Delete pad…"] = "Delete pad…"
L["Delete this pad. Its groups and callouts are kept. Asks first."] = "Delete this pad. Its groups and callouts are kept. Asks first."
L["This pad lists no group. Add one above."] = "This pad lists no group. Add one above."
L["Higher groups come first on the pad. Drag to reorder."] = "Higher groups come first on the pad. Drag to reorder."
L["Take this group off the pad. The group itself is kept."] = "Take this group off the pad. The group itself is kept."
L["Add group"] = "Add group"
L["Add a group to the end of this pad's list."] = "Add a group to the end of this pad's list."
L["Pixels from the pad's anchor. Press Enter or click Save to store it."] = "Pixels from the pad's anchor. Press Enter or click Save to store it."
L["X offset (px)"] = "X offset (px)"
L["Y offset (px)"] = "Y offset (px)"
L["Reset this pad's position"] = "Reset this pad's position"
L["Put this pad back in its default place."] = "Put this pad back in its default place."
L["Pad"] = "Pad"
L["Which Comms Pad this page edits."] = "Which Comms Pad this page edits."
L["New pad"] = "New pad"
L["Make a new Comms Pad holding the built-in groups, and edit it here."] = "Make a new Comms Pad holding the built-in groups, and edit it here."
L["Put the selected pad's visibility, groups-as, layout, window, header, section titles, buttons and icons back to their defaults, and turn it on. Its name, groups and position are kept."] =
    "Put the selected pad's visibility, groups-as, layout, window, header, section titles, buttons and icons back to their defaults, and turn it on. Its name, groups and position are kept."

-- The Comms Dial's member rows (settings/SchemaMembers.lua, settings/Schema.lua)
L["Categories"] = "Categories"
L["Flat"] = "Flat"
L["At its place"] = "At its place"
L["At the cursor"] = "At the cursor"
L["What the lists and the dial's first ring call this dial. Press Enter or click Save to store it."] = "What the lists and the dial's first ring call this dial. Press Enter or click Save to store it."
L["Categories: the first ring holds your groups and a click opens one. Flat: the first ring holds callouts, highest group first, with More for the rest."] = "Categories: the first ring holds your groups and a click opens one. Flat: the first ring holds callouts, highest group first, with More for the rest."
L["Slices per ring"] = "Slices per ring"
L["How many slices a ring has. Auto spreads a ring's slices evenly around it, up to 12. A ring with more turns pages with the arrows under the dial. A ring that opens other rings has at most 8."] =
    "How many slices a ring has. Auto spreads a ring's slices evenly around it, up to 12. A ring with more turns pages with the arrows under the dial. A ring that opens other rings has at most 8."
L["Auto"] = "Auto"
L["Ring radius (px)"] = "Ring radius (px)"
L["Put the selected dial's groups-as, layout and animation, wheel, paging, text with the tooltip placement, and icons back to their defaults, and turn it on. Its name, groups, position and key are kept."] =
    "Put the selected dial's groups-as, layout and animation, wheel, paging, text with the tooltip placement, and icons back to their defaults, and turn it on. Its name, groups, position and key are kept."
L["How big the dial is, in pixels. The disc grows with it, and automatic icon offset and size follow it."] =
    "How big the dial is, in pixels. The disc grows with it, and automatic icon offset and size follow it."
L["Open at"] = "Open at"
L["Where the dial opens: at its place (set below), or wherever the cursor is."] = "Where the dial opens: at its place (set below), or wherever the cursor is."
L["Where the dial opens at its place. Type an offset from the middle of the screen."] = "Where the dial opens at its place. Type an offset from the middle of the screen."
L["No dial to edit: make one on the Dial page."] = "No dial to edit: make one on the Dial page."

-- The key bindings menu and the General page's Keybindings tab (settings/SlashVerbs.lua NS.BINDINGS,
-- modules/Dial.lua, settings/Panel.lua, Bindings.xml)
L["Toggle Comms Pads"] = "Toggle Comms Pads"
L["Hides or shows every Comms Pad on this character, as /qc toggle does."] =
    "Hides or shows every Comms Pad on this character, as /qc toggle does."
L["Opens or closes the dial at place %d in the dial list."] = "Opens or closes the dial at place %d in the dial list."
L["A dial's key follows its place in the dial list: Open Comms Dial 1 opens the first dial, and a dial past the fourth has no key."] =
    "A dial's key follows its place in the dial list: Open Comms Dial 1 opens the first dial, and a dial past the fourth has no key."
L["Build this dial. A disabled dial keeps its groups and settings, and its key opens nothing."] =
    "Build this dial. A disabled dial keeps its groups and settings, and its key opens nothing."
L["Delete this dial. Its groups and callouts are kept. Asks first."] =
    "Delete this dial. Its groups and callouts are kept. Asks first."

-- Comms Dial page (settings/Dials.lua)
L["N"] = "N"
L["NE"] = "NE"
L["E"] = "E"
L["SE"] = "SE"
L["S"] = "S"
L["SW"] = "SW"
L["W"] = "W"
L["NW"] = "NW"
L["Comms Dial %d"] = "Comms Dial %d"
L["Nothing to show: no group on this dial is active here."] = "Nothing to show: no group on this dial is active here."
L["%s (opens here)"] = "%s (opens here)"
L["%s, opens a ring"] = "%s, opens a ring"
L["  %d %s: %s"] = "  %d %s: %s"
L["%s o'clock"] = "%s o'clock"
L["No dials yet. Click New dial to make one."] = "No dials yet. Click New dial to make one."
L["Delete dial…"] = "Delete dial…"
L["This dial lists no group. Add one above."] = "This dial lists no group. Add one above."
L["Higher groups come first on the dial. Drag to reorder."] = "Higher groups come first on the dial. Drag to reorder."
L["Take this group off the dial. The group itself is kept."] = "Take this group off the dial. The group itself is kept."
L["Add a group to the end of this dial's list."] = "Add a group to the end of this dial's list."
L["Pixels from the middle of the screen. Press Enter or click Save to store it."] = "Pixels from the middle of the screen. Press Enter or click Save to store it."
L["Reset this dial's position"] = "Reset this dial's position"
L["Put this dial back in the middle of the screen."] = "Put this dial back in the middle of the screen."
L["Dial"] = "Dial"
L["Which Comms Dial this page edits."] = "Which Comms Dial this page edits."
L["New dial"] = "New dial"
L["Make a new Comms Dial holding the built-in groups, and edit it here."] = "Make a new Comms Dial holding the built-in groups, and edit it here."
L["What each ring holds here, or in the preview."] = "What each ring holds here, or in the preview."

-- settings/SchemaMembers.lua: a pad's Look groups (phase 5)
L["A color is red, green and blue, and optionally alpha, each from 0 to 1."] = "A color is red, green and blue, and optionally alpha, each from 0 to 1."
L["Font"] = "Font"
L["Slice labels"] = "Slice labels"
L["Group labels"] = "Group labels"
L["Show group labels"] = "Show group labels"
L["Write the ring's name above the dial."] = "Write the ring's name above the dial."
L["Wheel"] = "Wheel"
L["Slices"] = "Slices"
L["Slice color"] = "Slice color"
L["Slice spacing (px)"] = "Slice spacing (px)"
L["Gap between the slices, in pixels. 0 draws them touching."] = "Gap between the slices, in pixels. 0 draws them touching."
L["Highlight color"] = "Highlight color"
L["Hub"] = "Hub"
L["Hub style"] = "Hub style"
L["Solid circle"] = "Solid circle"
L["Hollow ring"] = "Hollow ring"
L["Rimmed disc"] = "Rimmed disc"
L["What the middle of the dial draws: a filled circle, a hollow ring, a ring with a dot, or a filled circle on a rimmed disc."] = "What the middle of the dial draws: a filled circle, a hollow ring, a ring with a dot, or a filled circle on a rimmed disc."
L["Hub size (px)"] = "Hub size (px)"
L["How wide the middle of the dial is, in pixels. The slices and the pointer start at its edge."] = "How wide the middle of the dial is, in pixels. The slices and the pointer start at its edge."
L["Circle size (px)"] = "Circle size (px)"
L["How wide the circle on the hub is, in pixels."] = "How wide the circle on the hub is, in pixels."
L["How thick the hollow ring is, in pixels."] = "How thick the hollow ring is, in pixels."
L["Backdrop color"] = "Backdrop color"
L["Hub border thickness (px)"] = "Hub border thickness (px)"
L["How thick the rim around the hub is, in pixels. 0 draws none; Rimmed disc always draws one."] = "How thick the rim around the hub is, in pixels. 0 draws none; Rimmed disc always draws one."
L["Hub border color"] = "Hub border color"
L["Circle color"] = "Circle color"
L["Pointer"] = "Pointer"
L["Show pointer"] = "Show pointer"
L["Draw the pointer in the middle of the dial that turns toward the cursor."] = "Draw the pointer in the middle of the dial that turns toward the cursor."
L["Pointer size (px)"] = "Pointer size (px)"
L["Icon offset (px, 0 = automatic)"] = "Icon offset (px, 0 = automatic)"
L["How far each icon sits from the middle of the dial, in pixels. 0 keeps each icon in the same place in its slice at any ring radius: on the ring radius at 100, a little inside it on a bigger wheel. The disc keeps its size."] =
    "How far each icon sits from the middle of the dial, in pixels. 0 keeps each icon in the same place in its slice at any ring radius: on the ring radius at 100, a little inside it on a bigger wheel. The disc keeps its size."
L["Paging"] = "Paging"
L["Arrows"] = "Arrows"
L["Page indicator"] = "Page indicator"
L["How far under the dial's labels the arrows and page indicators sit, in pixels."] = "How far under the dial's labels the arrows and page indicators sit, in pixels."
L["Arrow size (px)"] = "Arrow size (px)"
L["How big each page arrow is, in pixels."] = "How big each page arrow is, in pixels."
L["Arrow spacing (px)"] = "Arrow spacing (px)"
L["How far the arrows stand from the page indicators, in pixels."] = "How far the arrows stand from the page indicators, in pixels."
L["Arrow color"] = "Arrow color"
L["Arrow background color"] = "Arrow background color"
L["Dot size (px)"] = "Dot size (px)"
L["How big each other page's dot is, and how tall the current page's pill, in pixels."] = "How big each other page's dot is, and how tall the current page's pill, in pixels."
L["Current page width (px)"] = "Current page width (px)"
L["How wide the current page's pill is, in pixels. Set it to the dot size for a plain dot."] = "How wide the current page's pill is, in pixels. Set it to the dot size for a plain dot."
L["Dot spacing (px)"] = "Dot spacing (px)"
L["The gap between page indicators, in pixels."] = "The gap between page indicators, in pixels."
L["Current page color"] = "Current page color"
L["Other pages color"] = "Other pages color"
L["Show indicator background"] = "Show indicator background"
L["Draw a rounded background behind the page indicators, so they read on a busy scene."] = "Draw a rounded background behind the page indicators, so they read on a busy scene."
L["Indicator background"] = "Indicator background"
L["Background padding (px)"] = "Background padding (px)"
L["How far the background reaches past the page indicators, in pixels."] = "How far the background reaches past the page indicators, in pixels."
L["Dot border thickness (px, 0 = none)"] = "Dot border thickness (px, 0 = none)"
L["How wide the outline around each page indicator is, in pixels. 0 draws none."] = "How wide the outline around each page indicator is, in pixels. 0 draws none."
L["Dot border color"] = "Dot border color"
L["Pointer offset (px, 0 = automatic)"] = "Pointer offset (px, 0 = automatic)"
L["How far the pointer sits from the middle of the dial, in pixels. 0 puts it just outside the middle button."] = "How far the pointer sits from the middle of the dial, in pixels. 0 puts it just outside the middle button."
L["Label offset (px, 0 = automatic)"] = "Label offset (px, 0 = automatic)"
L["How far each label sits from the middle of the dial, in pixels. 0 puts it just outside the dial."] = "How far each label sits from the middle of the dial, in pixels. 0 puts it just outside the dial."
L["How big the pointer is, in pixels."] = "How big the pointer is, in pixels."
L["Pointer color"] = "Pointer color"
L["Left"] = "Left"
L["Right"] = "Right"
L["Tooltip"] = "Tooltip"
L["Tooltip side"] = "Tooltip side"
L["Beside the dial"] = "Beside the dial"
L["Beside, prefer left"] = "Beside, prefer left"
L["A slice's tooltip opens beside the dial, its top level with the slice: on the right when there is room, else on the left. Prefer left tries the left first."] =
    "A slice's tooltip opens beside the dial, its top level with the slice: on the right when there is room, else on the left. Prefer left tries the left first."
L["Tooltip offset (px)"] = "Tooltip offset (px)"
L["Extra room between the tooltip and the dial's labels, in pixels, beyond the standard 2."] = "Extra room between the tooltip and the dial's labels, in pixels, beyond the standard 2."
L["Show slice labels"] = "Show slice labels"
L["Write each slice's name outside the dial. Off shows the icons alone; the tooltip still names them."] =
    "Write each slice's name outside the dial. Off shows the icons alone; the tooltip still names them."
L["Border"] = "Border"
L["Background"] = "Background"

-- settings/Editors.lua: an editor's icon chooser, under its Icon label (icon browser spec)
L["Choose icon…"] = "Choose icon…"
L["That is not a texture. Click Choose icon… and pick another."] = "That is not a texture. Click Choose icon… and pick another."
L["Click to choose another icon."] = "Click to choose another icon."
L["Clear icon"] = "Clear icon"
L["Remove the icon, so none is drawn."] = "Remove the icon, so none is drawn."
L["Pick from the raid markers, the game's icons and the LibKa0s glyphs."] = "Pick from the raid markers, the game's icons and the LibKa0s glyphs."
L["The color a LibKa0s glyph is drawn in. Only a glyph takes a color; white is none."] = "The color a LibKa0s glyph is drawn in. Only a glyph takes a color; white is none."

-- settings/IconBrowser.lua: the Wowhead copy window's title (spec.L LINK_TITLE; every other word the
-- icon browser shows is LibKa0s-IconBrowser-1.0's own, since LibKa0s v1.86.0)
L["Quick Comms: Wowhead icons"] = "Quick Comms: Wowhead icons"

-- settings/SchemaMembers.lua: a dial hub style's name
L["Target"] = "Target"

-- The Icons tab (B9: settings/SchemaIcons.lua, settings/Pads.lua, settings/Dials.lua)
L["Icons"] = "Icons"
L["Size and crop"] = "Size and crop"
L["Color"] = "Color"
L["Show glow"] = "Show glow"
L["On hover"] = "On hover"
L["After sending"] = "After sending"
L["Pixel border"] = "Pixel border"
L["Auto cast sparkles"] = "Auto cast sparkles"
L["Button (rotating rays)"] = "Button (rotating rays)"
L["Proc (flipbook)"] = "Proc (flipbook)"
L["Lines"] = "Lines"
L["How many lines run around the icon."] = "How many lines run around the icon."
L["Line speed"] = "Line speed"
L["How fast the lines run around the icon. Higher is faster."] = "How fast the lines run around the icon. Higher is faster."
L["Line length (px, 0 = automatic)"] = "Line length (px, 0 = automatic)"
L["How long each line is, in pixels. 0 sizes the lines from the icon."] = "How long each line is, in pixels. 0 sizes the lines from the icon."
L["Line thickness (px)"] = "Line thickness (px)"
L["How thick each line is, in pixels."] = "How thick each line is, in pixels."
L["Dark border"] = "Dark border"
L["Draw a dark border inside the lines."] = "Draw a dark border inside the lines."
L["Sparkles"] = "Sparkles"
L["How many sparkles circle the icon in each ring."] = "How many sparkles circle the icon in each ring."
L["Sparkle speed"] = "Sparkle speed"
L["How fast the sparkles circle the icon. Higher is faster."] = "How fast the sparkles circle the icon. Higher is faster."
L["Sparkle size"] = "Sparkle size"
L["How big the sparkles are."] = "How big the sparkles are."
L["Ray speed"] = "Ray speed"
L["How fast the rays turn. Higher is faster."] = "How fast the rays turn. Higher is faster."
L["Loop duration (seconds)"] = "Loop duration (seconds)"
L["How long one loop of the flipbook lasts."] = "How long one loop of the flipbook lasts."
L["Start animation"] = "Start animation"
L["Play the burst that opens the proc glow when it starts."] = "Play the burst that opens the proc glow when it starts."
L["Distance below labels (px)"] = "Distance below labels (px)"
L["Glow X offset (px)"] = "Glow X offset (px)"
L["How far the glow reaches past the icon's sides, in pixels."] = "How far the glow reaches past the icon's sides, in pixels."
L["Glow Y offset (px)"] = "Glow Y offset (px)"
L["How far the glow reaches past the icon's top and bottom, in pixels."] = "How far the glow reaches past the icon's top and bottom, in pixels."
L["How big each button's icon is, in pixels. A bigger icon makes the buttons taller."] =
    "How big each button's icon is, in pixels. A bigger icon makes the buttons taller."
L["How big each slice's icon is, in pixels. 0 sizes it to the ring radius: 48 at the default 120, bigger on a bigger wheel. The slices keep their size."] =
    "How big each slice's icon is, in pixels. 0 sizes it to the ring radius: 48 at the default 120, bigger on a bigger wheel. The slices keep their size."
L["Icon size (px)"] = "Icon size (px)"
L["Icon size (px, 0 = automatic)"] = "Icon size (px, 0 = automatic)"
L["Zoom"] = "Zoom"
L["Crop the icon's edges: 0.25 crops a quarter off each side. A game icon is always cropped at least 0.08 a side, so its baked-in dark edge never shows; at 0 a glyph or a raid marker shows whole."] =
    "Crop the icon's edges: 0.25 crops a quarter off each side. A game icon is always cropped at least 0.08 a side, so its baked-in dark edge never shows; at 0 a glyph or a raid marker shows whole."
L["Desaturate"] = "Desaturate"
L["Draw the icons in gray."] = "Draw the icons in gray."
L["Icon opacity"] = "Icon opacity"
L["Opacity of the icons."] = "Opacity of the icons."

-- The full skin's companions (settings/SchemaMembers.lua's followRow, LibKa0s v1.85.0, cause D7)
L["Use the skin's color"] = "Use the skin's color"
L["Use the skin's shadow"] = "Use the skin's shadow"
L["Use the skin's shine"] = "Use the skin's shine"
L["Use the skin's texture"] = "Use the skin's texture"
L["Font color"] = "Font color"
L["Font shadow"] = "Font shadow"
L["Border color"] = "Border color"
L["Draw the %s from the skin. The %s row keeps its value, and is not read while this is on."] =
    "Draw the %s from the skin. The %s row keeps its value, and is not read while this is on."
L["Draw the button's body on the skin's bar texture. Off draws it flat."] =
    "Draw the button's body on the skin's bar texture. Off draws it flat."
L["Draw a border around each icon."] = "Draw a border around each icon."
L["Draw a glow around each icon."] = "Draw a glow around each icon."
L["Glow when"] = "Glow when"
L["Always, while the mouse is over the icon, or for a moment after its callout is sent."] =
    "Always, while the mouse is over the icon, or for a moment after its callout is sent."
L["Always, while the mouse is over the icon, or for a moment after its callout is sent. The dial closes on a send, so that moment runs from the next time you open it, within a few seconds."] =
    "Always, while the mouse is over the icon, or for a moment after its callout is sent. The dial closes on a send, so that moment runs from the next time you open it, within a few seconds."
L["Glow style"] = "Glow style"
L["How the glow looks."] = "How the glow looks."
L["Glow color"] = "Glow color"
L["Automatic"] = "Automatic"

-- Settings layout (item 020): headings, labels and lines the move, regroup and relabel added
L["Background color"] = "Background color"
L["Button glow"] = "Button glow"
L["Enable this dial"] = "Enable this dial"
L["Enable this pad"] = "Enable this pad"
L["Hub border"] = "Hub border"
L["Hub circle"] = "Hub circle"
L["Icon glow"] = "Icon glow"
L["Indicator border"] = "Indicator border"
L["Pads and dials"] = "Pads and dials"
L["Page row"] = "Page row"
L["Ring map"] = "Ring map"
L["Sending"] = "Sending"
L["Size, offset and crop"] = "Size, offset and crop"
L["How the glow looks. Drawn at the default knobs on Pad > Icons."] =
    "How the glow looks. Drawn at the default knobs on Pad > Icons."
L["Adds back the built-in groups and callouts you deleted. Changes nothing you have."] =
    "Adds back the built-in groups and callouts you deleted. Changes nothing you have."
L["Set this dial's key on the General page > Keybindings. A dial's key follows its place in the dial order."] =
    "Set this dial's key on the General page > Keybindings. A dial's key follows its place in the dial order."
L["Fan"] = "Fan"
L["Scale"] = "Scale"
L["Scale and fade"] = "Scale and fade"
L["Rotate and scale"] = "Rotate and scale"
L["Outward spiral"] = "Outward spiral"
L["Inward spiral"] = "Inward spiral"
L["Orbit"] = "Orbit"
L["Burst"] = "Burst"
L["Stagger pop"] = "Stagger pop"
L["Pop"] = "Pop"
L["Slide"] = "Slide"
L["Drop"] = "Drop"
L["Squash"] = "Squash"
L["Flip"] = "Flip"
L["Shatter"] = "Shatter"
L["Flash"] = "Flash"
L["Up"] = "Up"
L["Down"] = "Down"
L["Direction"] = "Direction"
L["Which way the dial moves as it slides into place."] =
    "Which way the dial moves as it slides into place."
L["Which way the dial moves as it slides away."] =
    "Which way the dial moves as it slides away."
L["Open"] = "Open"
L["Close"] = "Close"
L["Style"] = "Style"
L["Duration (seconds)"] = "Duration (seconds)"
L["How this appears when it opens. None shows it at once."] =
    "How this appears when it opens. None shows it at once."
L["How long the open takes. A send never waits for it."] =
    "How long the open takes. A send never waits for it."
L["How this leaves when it closes. None hides it at once."] =
    "How this leaves when it closes. None hides it at once."
L["How long the close takes. A send never waits for it."] =
    "How long the close takes. A send never waits for it."

-- The role and the long character names (QFE-F4: modules/Situation.lua DescribeRole, settings/SchemaRows.lua
-- the Role row, settings/Groups_When.lua and settings/SchemaMembers.lua on WoW Forever)
L["Your role: %s."] = "Your role: %s."
L["Automatic (%s)"] = "Automatic (%s)"
L["Automatic now: %s."] = "Automatic now: %s."
L["Per character: each character keeps its own. The role the Role condition matches. Automatic reads it from the game."] =
    "Per character: each character keeps its own. The role the Role condition matches. Automatic reads it from the game."
L["Specific characters, by first name and surname."] = "Specific characters, by first name and surname."
L["Type a first name and surname, then press Enter or Add."] =
    "Type a first name and surname, then press Enter or Add."
L["A character is a first name and surname."] = "A character is a first name and surname."
L["a first name and surname"] = "a first name and surname"

-- The probe (QFE-F5: settings/SlashVerbs.lua ProbeLines, the `probe` row in settings/Slash.lua)
L["Record where you are, your role and the client's emotes, or with `ids` the client's map, dungeon finder and battleground names, in the saved settings — `/qc probe`, `/qc probe ids`, or `/qc probe clear`"] =
    "Record where you are, your role and the client's emotes, or with `ids` the client's map, dungeon finder and battleground names, in the saved settings — `/qc probe`, `/qc probe ids`, or `/qc probe clear`"
L["Probe %d saved for %s (QuickCommsDB.global.probe; /qc probe clear empties it)."] =
    "Probe %d saved for %s (QuickCommsDB.global.probe; /qc probe clear empties it)."
L["  place: %s, type %s, difficulty %s (%s), %s players, instance %s"] =
    "  place: %s, type %s, difficulty %s (%s), %s players, instance %s"
L["  content: %s; group: %s; role: %s"] = "  content: %s; group: %s; role: %s"
L["  spec: %s (%s); talent groups: %s; emotes: %d"] = "  spec: %s (%s); talent groups: %s; emotes: %d"
L["none"] = "none"
L["Probes cleared: %d removed."] = "Probes cleared: %d removed."
L["/qc probe records where you are; /qc probe ids records the client's map, dungeon finder and battleground names; /qc probe clear empties the records."] =
    "/qc probe records where you are; /qc probe ids records the client's map, dungeon finder and battleground names; /qc probe clear empties the records."
L["The probe is not available in combat."] = "The probe is not available in combat."
L["The probe is not available before the saved settings load."] =
    "The probe is not available before the saved settings load."

-- The ids probe (QuickComms#21: settings/SlashVerbs.lua ProbeIdsSummary)
L["Ids probe %d saved for %s (QuickCommsDB.global.probe; /qc probe clear empties it)."] =
    "Ids probe %d saved for %s (QuickCommsDB.global.probe; /qc probe clear empties it)."
L["  map names read: %d of ids 0 to %d; dungeon finder: %d entries; battlegrounds: %d"] =
    "  map names read: %d of ids 0 to %d; dungeon finder: %d entries; battlegrounds: %d"
L["  shipped ids the client does not name: %s"] = "  shipped ids the client does not name: %s"
L["  dungeon finder names no shipped id carries: %s"] = "  dungeon finder names no shipped id carries: %s"
L["not checked, the dungeon finder listed no entries"] = "not checked, the dungeon finder listed no entries"
L["dungeon %d"] = "dungeon %d"
L["raid %d"] = "raid %d"
L["battleground set %s (%s)"] = "battleground set %s (%s)"
L["  group finder: %d activities; shipped ids it does not list: %s; maps it lists that no shipped id carries: %s"] =
    "  group finder: %d activities; shipped ids it does not list: %s; maps it lists that no shipped id carries: %s"
L["  group finder: not checked, the group finder listed no activities"] =
    "  group finder: not checked, the group finder listed no activities"

-- The tail of a tooltip whose row waits for another (settings/Schema.lua Settings.Needs)
L["Needs %s."] = "Needs %s."

-- Auto-thank's rows (#19, settings/AutoThank.lua): General, then Filter's Where and Casters and buffs
L["Filter"] = "Filter"
L["Where"] = "Where"
L["Casters and buffs"] = "Casters and buffs"
L["Whisper"] = "Whisper"
L["Both"] = "Both"
L["No one"] = "No one"
L["Strangers"] = "Strangers"
L["Friends and guild"] = "Friends and guild"
L["Enable auto-thank"] = "Enable auto-thank"
L["When another player buffs you, show a toast with a Thank button."] =
    "When another player buffs you, show a toast with a Thank button."
L["Thank button sends"] = "Thank button sends"
L["What the Thank button does: the game's /thank emote at the caster, a whisper of your text, or both."] =
    "What the Thank button does: the game's /thank emote at the caster, a whisper of your text, or both."
L["Whisper text"] = "Whisper text"
L["The whisper the Thank button sends. {name} is the caster, {buff} the buff."] =
    "The whisper the Thank button sends. {name} is the caster, {buff} the buff."
L["Mute"] = "Mute"
L["Whose buffs show no toast: no one's, strangers', or your friends' and guildmates'."] =
    "Whose buffs show no toast: no one's, strangers', or your friends' and guildmates'."
L["Toast position"] = "Toast position"
L["Where the thank toast sits. Drag the toast to move it."] = "Where the thank toast sits. Drag the toast to move it."
L["Thank button"] = "Thank button"
L["Toast"] = "Toast"
L["Toast duration (seconds)"] = "Toast duration (seconds)"
L["How long the thank toast lasts. The last 2 seconds fade."] =
    "How long the thank toast lasts. The last 2 seconds fade."
L["Toast scale"] = "Toast scale"
L["Scales the thank toast."] = "Scales the thank toast."
L["Play a sound"] = "Play a sound"
L["Play a sound when the thank toast shows."] = "Play a sound when the thank toast shows."
L["Reset toast position"] = "Reset toast position"
L["Move the thank toast back to where it started."] = "Move the thank toast back to where it started."
L["Show thank toasts in the open world."] = "Show thank toasts in the open world."
L["Show thank toasts in a dungeon."] = "Show thank toasts in a dungeon."
L["Show thank toasts in a Mythic+ dungeon."] = "Show thank toasts in a Mythic+ dungeon."
L["Show thank toasts in a raid."] = "Show thank toasts in a raid."
L["Show thank toasts in a delve."] = "Show thank toasts in a delve."
L["Show thank toasts in a scenario."] = "Show thank toasts in a scenario."
L["Show thank toasts in a battleground."] = "Show thank toasts in a battleground."
L["Show thank toasts in an arena."] = "Show thank toasts in an arena."
L["Show thank toasts in player housing."] = "Show thank toasts in player housing."
L["Enable auto-thank, and Thank button sends set to Whisper or Both"] = "Enable auto-thank, and Thank button sends set to Whisper or Both"
L["Raid buffs only"] = "Raid buffs only"
L["Auto-thank guesses at a buff: one that another player cast on you, no shorter than Minimum buff duration (seconds). With this on, only the raid buffs a stranger can give you show a toast."] =
    "Auto-thank guesses at a buff: one that another player cast on you, no shorter than Minimum buff duration (seconds). With this on, only the raid buffs a stranger can give you show a toast."
L["Minimum buff duration (seconds)"] = "Minimum buff duration (seconds)"
L["Buffs shorter than this never show a toast. A low value lets healing spells through."] =
    "Buffs shorter than this never show a toast. A low value lets healing spells through."
L["Thanks interval (seconds)"] = "Thanks interval (seconds)"
L["How often the same player and buff can show a toast."] = "How often the same player and buff can show a toast."

-- The Auto-thank page (settings/AutoThank.lua)
L["Auto-thank"] = "Auto-thank"
L["Put auto-thank's settings back to their defaults. The toast's position is kept."] =
    "Put auto-thank's settings back to their defaults. The toast's position is kept."

-- A callout's wordings (QC-1, QuickComms#1): the popup's Text box, What it sends and /qc check
L["%d wordings, one picked at random on each send:"] =
    "%d wordings, one picked at random on each send:"
L["%d. %s (%d of 255 bytes)"] =
    "%d. %s (%d of 255 bytes)"
L["%d. Sends nothing here: %s"] =
    "%d. Sends nothing here: %s"
L["  %d wordings, one picked at random on each send:"] =
    "  %d wordings, one picked at random on each send:"
L["  wording %d: %s, %d of 255 bytes"] =
    "  wording %d: %s, %d of 255 bytes"
L["  wording %d: not sent here (%s)"] =
    "  wording %d: not sent here (%s)"
L["At most %d wordings, one per line."] =
    "At most %d wordings, one per line."
L["%s, line %d"] =
    "%s, line %d"
L["What is sent, one wording per line. With two or more, each send picks one at random, never the same one twice in a row. Each line is at most 255 bytes."] =
    "What is sent, one wording per line. With two or more, each send picks one at random, never the same one twice in a row. Each line is at most 255 bytes."

-- The callout cooldown (QC-3, QuickComms#3): General > Behavior > Sending, and the callout popup
L["Callout cooldown (seconds)"] = "Callout cooldown (seconds)"
L["After a callout is sent, the same callout cannot be sent again for this long, and its buttons show a sweep. 0 turns it off. A callout can set its own in its editor."] =
    "After a callout is sent, the same callout cannot be sent again for this long, and its buttons show a sweep. 0 turns it off. A callout can set its own in its editor."
L["Cooldown"] = "Cooldown"
L["After this callout is sent, it cannot be sent again for this long, and its buttons show a sweep. Profile default uses Callout cooldown (seconds) (the General page > Behavior)."] =
    "After this callout is sent, it cannot be sent again for this long, and its buttons show a sweep. Profile default uses Callout cooldown (seconds) (the General page > Behavior)."
L["Profile default"] = "Profile default"
L["%d s"] = "%d s"
L["A cooldown is a whole number of seconds from 0 to 60, or -1 for the profile's default."] =
    "A cooldown is a whole number of seconds from 0 to 60, or -1 for the profile's default."

-- QC-8: the Macro action (QuickComms#8).
L["Macro"] = "Macro"
L["Macro lines this callout runs after its other actions, as a macro of yours would: /cast, /use, /target and the rest. Nothing in braces is filled in. With the other actions the whole macro holds 255 bytes. A shared or imported callout never brings its macro."] =
    "Macro lines this callout runs after its other actions, as a macro of yours would: /cast, /use, /target and the rest. Nothing in braces is filled in. With the other actions the whole macro holds 255 bytes. A shared or imported callout never brings its macro."
L["A macro is text: one or more macro lines."] = "A macro is text: one or more macro lines."
L["a macro of %d lines"] = "a macro of %d lines"
L["Runs this macro:"] = "Runs this macro:"
L["macro"] = "macro"
L["  %s: %d lines, %d of 255 bytes"] = "  %s: %d lines, %d of 255 bytes"

-- R8-QC1: the World marker action (settings/SchemaMembers.lua callout.worldMarker, the popup, the Groups
-- rows and What it sends).
L["World marker"] = "World marker"
L["The world marker this callout places: press, then click the ground where it goes. Clear all takes every world marker off. None places none. In a raid it needs leader or assist."] =
    "The world marker this callout places: press, then click the ground where it goes. Clear all takes every world marker off. None places none. In a raid it needs leader or assist."
L["A world marker is a number from 1 to 8 (as /wm numbers them), 0 to clear them all, or -1 for none."] =
    "A world marker is a number from 1 to 8 (as /wm numbers them), 0 to clear them all, or -1 for none."
L["Clear world markers"] = "Clear world markers"
L["world marker %s"] = "world marker %s"
L["clear the world markers"] = "clear the world markers"
L["World marker: %s"] = "World marker: %s"
L["Click the ground to place the world marker when pressed."] = "Click the ground to place the world marker when pressed."
