# Contributing to Aenor UI

Notes for changing the code. For what the addon does and how to install it, see the [README](README.md).

## Files

| File | What's in it |
|---|---|
| `AenorUI.toc` | addon info and load order |
| `CHANGELOG.md` | what each version brings, in words for players |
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
| `Core\HoverFade.lua` | fades something out until the mouse points at it |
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
| `Minimap\SquareMinimap.lua` | the Minimap feature: the square mask, the hidden round art, the border around the map and the moon, the moon and the group finder's eye on the corners, the addon compartment beside the calendar, and the shape other addons ask for |
| **Tooltips** | |
| `Tooltips\TooltipBorder.lua` | the Tooltip feature: the chat windows' border and fill in place of the tooltips' own |
| **Cast bars** | |
| `CastBars\CastBarLook.lua` | a cast bar's border, classic fill, and the places of its name and icon |
| `CastBars\BarBorders.lua` | the Cast Bar, Swing Timer and Duration Bars feature: the chat windows' border and fill in place of the bars' own |
| `CastBars\TargetCastBars.lua` | the Target and Focus Cast Bars feature |
| **Objectives** | |
| `Objectives\Objectives.lua` | the Objectives feature: the chat windows' border around the headers, and the list that shows only on hover |
| **Buffs** | |
| `Buffs\BuffBorders.lua` | the Buffs and Debuffs feature: a small action button's frame and rounded corners on each icon |
| **Micro menu** | |
| `MicroMenu\MenuFade.lua` | the Micro Menu and Bags feature: each shows only on hover |
| **Options** | |
| `Options\PageView.lua` | draws a page's heading and text rows in a scrolling area |
| `Options\OneForAllBridge.lua` | the pages inside OneForAll, through its plugin API |
| `Options\OptionsWindow.lua` | a window of its own for the pages, without OneForAll |
| `Options\Options.lua` | the list of pages, and opening them from the addon compartment |
| `Options\GeneralPage.lua` | the General page |
| **Media** | |
| `Media\Logo.tga` | the logo: the AddOns list icon, the options window and the OneForAll card (128×128, uncompressed 32-bit TGA) |
| `.github\logo.png` | the logo at the top of the README; left out of the release zip |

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
| `summary` | its line on the General page |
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

## Checking the code

On GitHub, [luacheck](https://github.com/lunarmodules/luacheck) checks every push (`.github/workflows/lint.yml`) with the settings in `.luacheckrc`. Any warning fails the check: an unknown or misspelled global, an unused variable, a name hiding another, or a line over 120 characters.

- When the code starts reading another of the game's globals, add its name to `read_globals` in `.luacheckrc`. A global read as a field of `_G`, such as `_G.EditModeManagerFrame`, needs no entry.
- With luacheck installed, `luacheck .` in this folder runs the same check.

## Releasing

1. Set `## Version` in `AenorUI.toc`, check that `## Interface` lists every game version it is for (`16002` is 1.60.2; CurseForge shows these), and add the version to `CHANGELOG.md`: what is new, what changed, what is fixed, in words for players.
2. Commit on a branch, open a pull request, and merge it into `main` once the lint check passes. `main` takes no direct pushes.
3. Once it is on `main`, open **Actions → Release** on GitHub and press **Run workflow**. `.github/workflows/release.yml` then tags the version, builds the zip, makes the GitHub release and uploads to CurseForge, with that part of the changelog. Pushing the tag yourself, `v` and the version, does the same. If a run fails, use its **Re-run jobs**. A published tag never moves: a mistake gets the next version.
4. Update the CurseForge Overview by hand when a feature is added.

The upload needs `X-Curse-Project-ID` in `AenorUI.toc` and a CurseForge API token in the repository secret `CF_API_TOKEN`; without either, nothing is published.

A release zip holds the `AenorUI` folder: every file of the commit except the dot-files and this one. `.pkgmeta` leaves this one out.
