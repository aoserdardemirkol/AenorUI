<p align="center"><img src=".github/logo.png" width="128" alt="Aenor UI logo"></p>

# Aenor UI

A small polish addon for **WoW Forever**. Every part is set up in Edit Mode, next to Blizzard's own settings for that frame.

| Part | What it does | Where to set it up |
|---|---|---|
| Action Bars | Gives your other action bars the main bar's art. | Edit Mode → Action Bars → **Hide Bar Art** |
| Unit Frames | Puts a silver or gold elite dragon around your player portrait, picked by your level. | Edit Mode → Player Frame → **Elite Border** |
| Chat | Frames your chat windows, tabs and input box with the action bars' border. | Edit Mode → Chat Frame → **Display Border** |
| Minimap | Makes the minimap square in the same border, with the moon and the group finder's eye on its corners and the addon button beside the calendar. | Edit Mode → Minimap → **Square Minimap** |
| Tooltip | Frames your tooltips with the same border as the chat windows. | Edit Mode → HUD Tooltip → **Display Border** |
| Cast Bar, Swing Timer and Duration Bars | Frames your cast bar, swing timers and duration bars, such as breath, with the same border as the chat windows. | Edit Mode → Cast Bar, Swing Timer or Duration Bars → **Display Border** |
| Target and Focus Cast Bars | Frames the cast bars of your target and focus in the same border. | Edit Mode → Target Frame or Focus Frame → **Cast Bar Border** |
| Objectives | Frames the headers of your objectives in the same border, and can hide the list until you point at it. | Edit Mode → Objective Tracker → **Display Border**, **Show List on Hover** |
| Buffs and Debuffs | Puts the action buttons' border around your buffs and debuffs. | Edit Mode → Buff Frame or Debuff Frame → **Display Border** |
| Micro Menu and Bags | Can hide the micro menu and the bags until you point at them. | Edit Mode → Micro Menu or Bags → **Show on Hover** |

Changes show at once and are kept when you click **Save** in Edit Mode.

## Installing

1. Download the zip from the latest [release](../../releases/latest).
2. Extract it into `World of Warcraft\_forever_\Interface\AddOns\`, so you end up with `AddOns\AenorUI`.
3. Restart the game, and make sure **Aenor UI** is ticked in the AddOns list at the character screen.

## Options page

The addon's General page says what each part does. With OneForAll installed, it's inside OneForAll's window as *Aenor: General*; without it, it opens from the AddOns button by the minimap.

## If something goes wrong

The game hides most addon errors, so Aenor UI prints its own in chat, in red. A screenshot of that line helps most.

## License

[MIT](LICENSE). Built on Blizzard's UI source, as published in [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source).
