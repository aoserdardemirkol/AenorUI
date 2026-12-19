# Aenor UI

A small all-in-one polish addon for **WoW Forever**. It does four things:

- **Action Bars**: gives every action bar the same art as the main action bar.
- **Unit Frames**: puts a silver or gold elite dragon around your player portrait.
- **Chat**: frames your chat windows with the outer rim of the action bars' border.
- **Minimap**: makes the minimap square, in the minimap's own border.

Each part is set up in Edit Mode, next to Blizzard's own settings for that frame.

---

## Installing

1. Put the `AenorUI` folder in `World of Warcraft\_forever_\Interface\AddOns\`.
2. Restart the game completely. New addon files only load on a fresh start, not on `/reload`.
3. Make sure **Aenor UI** is ticked in the AddOns list at the character screen.

When it loads, a line in chat says it's loaded and where its page is.

---

## Where the settings are

| Part | Where it's set up |
|---|---|
| Action Bars | Edit Mode → Action Bars → **Hide Bar Art** |
| Unit Frames | Edit Mode → Player Frame → **Elite Border**, and **Hide Elite Borders** |
| Chat | Edit Mode → Chat Frame → **Display Border** |
| Minimap | Edit Mode → Minimap → **Square Minimap** |

Like Blizzard's settings, everything the addon adds to Edit Mode shows at once but is kept only when you click **Save**; Revert Changes, Revert All Changes or leaving Edit Mode without saving undo it.

The addon also has one page, **General**, that says what the addon is, what each part does, and where each part is set up. It has no settings of its own.

- **With OneForAll installed:** the page is inside the OneForAll window, under its plugins tab (the jigsaw icon), as *Aenor: General*.
- **Without OneForAll:** the AddOns button by the minimap opens it in a small window of its own.

Aenor UI has no page in Esc → Options → AddOns, no minimap button and no chat commands.

---

## What each part does

### Action Bars

Your other bars (Action Bar 2–8, and optionally the Stance and Pet bars) get the main bar's look:

- **Button art:** the patterned slot background and the thick icon frame.
- **Bar Art:** the main bar's border around the whole bar and the dividers between its buttons. Vertical bars get dividers too. As on the main bar, dividers show only on one-row bars with Edit Mode's default Icon Padding of 2, and never beside an empty slot that Always Show Buttons hides.

When you select Action Bar 2–8 (or the Stance or Pet bar) in Edit Mode, its settings end with a **Hide Bar Art** checkbox, the same one Action Bar 1 has.

The addon only changes textures. It never touches action buttons themselves, so it's safe in combat and can't cause "action blocked" errors.

### Unit Frames: elite player frame

A dragon border around your player portrait, using the game's own elite and rare dragon art.

| Border | Looks like |
|---|---|
| Silver | a rare mob |
| Gold | an elite mob |
| Gold, winged | a boss |

**Auto** (the default) picks the border from your level:

- below level 25: no border
- level 25 to 39: silver
- level 40 to 59: gold
- at level 60 (Forever's max level): gold, winged

In Edit Mode, select the Player Frame, and its settings end with:

- **Elite Border:** Auto, or one of the three borders.
- **Hide Elite Borders:** hides every elite border the addon draws.

When the target or focus frame shows you, it gets the same border as your player frame. The border hides while you're in a vehicle.

### Chat: border around chat windows

Every chat window, including whisper windows that pop out, gets frames cut from the outer rim of the action bars' border, all at the same size: one around each tab, and two side by side below them, as tall as each other and a small gap apart: around the buttons on the left, and around the messages with the scroll bar on the right, and one around the box you type into, a small gap below them. The frames don't fade out with the tabs or the scroll bar, and every frame is drawn beneath what it surrounds: the chat text, the side buttons, the scroll bar, the tab names and what you type. The box on the left reaches past the buttons, off the edge of the screen when the window sits at it.

With the border on, the chat window's own background, the tabs' own art and the input box's own art are hidden, and a solid near-black background of the addon's own fills the frames, tabs and input box instead, beneath the text, the side buttons and the scroll bar, so every frame is one colour inside. A tab still flashes for a new message.

In Edit Mode, select the Chat Frame, and its settings end with a **Display Border** checkbox, which switches the frames, their background and the hidden Blizzard background together.

### Minimap: square minimap

The map fills its whole square instead of a circle, and the round border, compass and north tag are hidden. Around it goes the same border the chat windows have, drawn beneath the map. The day and night moon moves to the square's top right corner, and its round ring gives way to the same border, square like the map's, its corners in the colour of the day or night sky near them, so the sky carries on into the square. The group finder's eye moves to the bottom left corner, unless you've moved it yourself in Edit Mode, and sits whole, its round rim too, shrunk to fit inside the same square border as big as the moon's, filled with the chat windows' colour. Addons that ask for the minimap's shape are told it's square, so they can place their buttons on its edge.

In Edit Mode, select the Minimap, and its settings end with a **Square Minimap** checkbox. Turning it off brings the round minimap back. While the game's Rotate Minimap option is on, the minimap stays round, since a turning map can't fill a square's corners; a line in chat says so once.

---

## Settings

Settings are saved for your account, with a copy for each character. Forever sometimes fails to load account-wide settings when the game starts; the per-character copy covers that, and the copy you changed last always wins.

Like Blizzard's own Edit Mode settings, every setting belongs to the Edit Mode layout you're using: switch layouts and each one comes back as you saved it. A new or copied layout starts with the settings of the layout it was made from, an imported one with those of the layout you're using. Changes you haven't saved move to the new layout when it's a copy of the layout you're using (Save on a preset works this way), and are dropped otherwise, as Blizzard does with its own. Renaming a layout keeps its settings, and deleting one removes them.

Each part keeps its settings in its own section (`actionBars`, `elite`, `chat`, `minimap`). Settings that no longer exist are removed when the addon loads. A choice in Edit Mode that you didn't save is never written to your settings.

---

## With OneForAll

OneForAll is optional. When it's installed, the General page is inside its window. Its own **Square minimap** option does the same job as the Minimap part: when it has already made the minimap square, Aenor UI's stays out.

---

## If something goes wrong

The game hides most addon errors. Aenor UI prints its own errors in chat in red, once each. A screenshot of that line is the most useful thing to send.

If a game update removes a part of Edit Mode that Aenor UI relies on, it says so in red at login and names that part. Its settings then stay out of Edit Mode instead of half working there, and the features keep drawing with the settings you saved before.

---

## Files

| File | What's in it |
|---|---|
| `AenorUI.toc` | addon info and load order |
| **Core** | |
| `Core\Core.lua` | printing, error reporting (`ns.Call`, `ns.Safe`, `ns.ReportError`), `ns.FirstMissing` for parts of the game an update may remove, and `ns.Readable` for values the game may keep secret |
| `Core\Events.lua` | one event bus: game events, the player's unit events, and Blizzard's EventRegistry callbacks |
| `Core\SettingsStore.lua` | saved settings: one section per feature, with defaults, upgrades of older settings, and unsaved Edit Mode previews |
| `Core\Modules.lua` | the feature registry: turns each feature on at login and draws it, at once or on a later frame |
| `Core\Lifecycle.lua` | startup order |
| `Core\EditModeLayouts.lua` | follows Blizzard's Edit Mode layouts (the one in use, and new, renamed and deleted ones), and redraws every feature after Blizzard applies one |
| `Core\EditModeSettings.lua` | the rows features declare in Edit Mode's settings dialog, previewed at once and kept only on Save |
| `Core\Textures.lua` | reading and drawing textures and atlases (mirrored, rotated, or just a part of one) |
| `Core\Geometry.lua` | screen-space measuring |
| `Core\MainBarStyle.lua` | reads the main bar's border, dividers and colour, which the action bars and chat copy, and redraws every feature when that colour changes |
| **Action bars** | |
| `ActionBars\Bars.lua` | which bars there are, and their frames and buttons |
| `ActionBars\ButtonArt.lua` | the main bar's slot art on other buttons |
| `ActionBars\BarArt.lua` | draws the border around a bar and the dividers between its buttons |
| `ActionBars\ActionBars.lua` | the Action Bars feature |
| **Unit frames** | |
| `UnitFrames\EliteLevelRule.lua` | which border Auto picks for your level |
| `UnitFrames\EliteFrames.lua` | the Unit Frames feature: borders on the player, target and focus frames |
| **Chat** | |
| `Chat\ChatWindows.lua` | the chat windows and their parts: tab, side buttons, background and scroll bar |
| `Chat\ChatRim.lua` | a box drawn with the main action bar's border, sliced the way Blizzard slices it, and filled with one colour, or with a round picture's sky carried on into its corners |
| `Chat\ChatBackground.lua` | hides Blizzard's background of a chat window and its input box, and brings it back |
| `Chat\WindowFrames.lua` | the frames below the tabs: side buttons, messages with the scroll bar, and input box |
| `Chat\TabFrames.lua` | the frame around each tab, the size of the tab |
| `Chat\ChatBorder.lua` | the Chat feature |
| **Minimap** | |
| `Minimap\SquareMinimap.lua` | the Minimap feature: the square mask, the hidden round art, the border around the map and the moon, the moon and the group finder's eye on the corners, and the shape other addons ask for |
| **Options** | |
| `Options\PageView.lua` | draws a page's heading and text rows in a scrolling area |
| `Options\OneForAllBridge.lua` | the pages inside OneForAll, through its plugin API |
| `Options\OptionsWindow.lua` | a window of its own for the pages, without OneForAll |
| `Options\Options.lua` | the list of pages, and opening them from the addon compartment |
| `Options\GeneralPage.lua` | the General page |

---

## Adding a feature

A feature is a folder of its own, listed in the `.toc` after the core, whose main file ends with one `ns.Modules.Register` call. The core and the options never name a feature, so nothing else changes: the General page lists it, Edit Mode shows its rows, and it is turned on, followed and drawn at login.

```lua
local _, ns = ...

local module
local mark

local function Apply()
    mark = mark or PlayerFrame:CreateTexture(nil, "OVERLAY")
    mark:SetShown(module.settings:Get("shown"))
end

local function SubjectOf(systemFrame)
    if systemFrame == PlayerFrame then return "player" end
end

module = ns.Modules.Register({
    key = "example",
    title = "Example",
    order = 50,
    summary = "what it adds to the interface.",
    settingsPlace = "Edit Mode > Player Frame > Show Example.",
    defaults = { shown = true },
    editMode = {
        SubjectOf = SubjectOf,
        rows = { { key = "shown", kind = "checkbox", label = "Show Example" } },
    },
    events = { PLAYER_ENTERING_WORLD = function() module:Refresh() end },
    Apply = Apply,
})
```

| Field | What it is |
|---|---|
| `key` | the name of its section in the saved settings |
| `title`, `order` | its name, and its place on the General page and in Edit Mode |
| `summary`, `settingsPlace` | its lines on the General page |
| `defaults` | every setting it has, with its default value |
| `UpgradeSettings(settings)` | optional: converts what an older version saved, before unknown settings are dropped |
| `editMode` | optional: `SubjectOf(systemFrame)` says what the rows are about while that Edit Mode system is selected (nil to stay out), and `rows` are checkboxes or dropdowns (`options = { { value, text } }`); `perSubject = true` keeps one value per subject, like each bar's Hide Bar Art |
| `events`, `playerEvents`, `callbacks` | optional `{ NAME = handler }`: game events, unit events for the player only, and Blizzard's EventRegistry callbacks |
| `OnEnable()` | optional: runs once at login when the feature is on, for hooks |
| `Apply()` | draws the feature from its settings |

The rules every feature follows:

- Read settings only through `module.settings:Get(key)`, so an Edit Mode preview shows at once and is never saved by accident.
- Redraw with `module:Refresh()`: it does nothing while the feature is off, and an error prints once in chat instead of stopping the addon.
- To redraw once Blizzard's frames have settled, use `module:RefreshSoon(delay)`, or `module:RefreshSoon()` for the next frame; requests that come due in the same frame share one redraw. Every feature already redraws this way after Blizzard applies an Edit Mode layout, so it needs no layout events of its own.
- Wrap hooks in `ns.Safe`, and pass unit and frame values the game may keep secret through `ns.Readable` before comparing them.
- Never store anything on Blizzard's frames: use weak tables, and textures and frames of the addon's own. Don't set a field Blizzard's code reads either, even on a frame of the addon's own: once Blizzard's code reads a value the addon wrote, it runs as the addon's, and the game can block it in combat. A frame placed directly inside one of Blizzard's layout frames, such as an action bar, counts toward its size unless it sets `ignoreInLayout`, which that layout reads, so put it one level deeper.

---

## Checking the code

On GitHub, [luacheck](https://github.com/lunarmodules/luacheck) checks every push (`.github/workflows/lint.yml`) with the settings in `.luacheckrc`. Any warning fails the check: an unknown or misspelled global, an unused variable, a name hiding another, or a line over 120 characters.

- When the code starts reading another of the game's globals, add its name to `read_globals` in `.luacheckrc`. A global read as a field of `_G`, such as `_G.EditModeManagerFrame`, needs no entry.
- With luacheck installed, `luacheck .` in this folder runs the same check.

---

## Credits

How Blizzard draws and places the frames this addon builds on comes from Blizzard's own UI source, as published in [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source).

---

## License

Aenor UI is released under the [MIT License](LICENSE).

Author: **Aenor**
