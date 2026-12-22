# Changelog

## 0.0.5

### New

- **Target and Focus Cast Bars**: frames the cast bars of your target and focus like your own, with the spell's name inside the bar. *Edit Mode → Target Frame or Focus Frame → Cast Bar Border*
- **Duration Bars**: frames the breath, fatigue and Feign Death bars in the same border. *Edit Mode → Duration Bars → Display Border*
- **Micro Menu and Bags**: each can stay hidden until you point at it. *Edit Mode → Micro Menu or Bags → Show on Hover*, off by default

### Changed

- **Game version**: Aenor UI is now marked as made for 1.60.2 as well as 1.60.1.

## 0.0.4

### Changed

- **Logo**: Aenor UI has a new logo, a dark A on a gold tile.
- **Cast Bar**: with *Display Border* ticked, the spell's name is inside the bar, the bar has Blizzard's classic fill, and the border goes around the bar alone.
- **Edit Mode**: leaving Edit Mode or switching layouts without saving now tells you in chat that your unsaved Aenor UI changes are gone.

### Fixed

- **Settings**: when the game fails to load your account settings, your character's copy is used instead of the defaults.
- **Edit Mode**: Aenor UI's settings and the group finder's eye no longer interfere with Blizzard's Edit Mode, which could have blocked actions in combat.
- **Action Bars**: the border fits when the main action bar has an empty first or last slot, or when its own art is hidden.
- **Minimap**: the map no longer moves sideways when you hide and show the interface.
- **Minimap**: the addon button stays beside the calendar when you change *Header Underneath*.
- **Minimap**: after OneForAll's square minimap is turned off, other addons' minimap buttons follow Aenor UI's square.
- **Chat**: with more tabs than fit, no empty boxes show beside or over the tabs.
- **Chat**: the side buttons are framed when the chat window is on the right side of the screen.
- **Chat**: whisper tabs keep their icon, and unticking *Display Border* highlights the right tab.
- **Objectives**: *Show List on Hover* also hides the list's background, and the list always shows with the gamepad interface.

## 0.0.3

### New

- **Cast Bar and Swing Timer**: frames your cast bar and swing timers with the same border as the chat windows. *Edit Mode → Cast Bar or Swing Timer → Display Border*
- **Objectives**: frames the headers of your objectives in the same border. *Edit Mode → Objective Tracker → Display Border*. The list can also stay hidden until you point at it. *Show List on Hover*, off by default
- **Buffs and Debuffs**: puts the action buttons' border around your buffs and debuffs. Debuffs keep their type colors. *Edit Mode → Buff Frame or Debuff Frame → Display Border*

### Changed

- **General page**: it no longer lists where each setting is. The README still does.

## 0.0.2

### New

- **Tooltip**: frames your tooltips with the same border as the chat windows. *Edit Mode → HUD Tooltip → Display Border*
- **Minimap**: with the square minimap on, the addon button sits beside the calendar button.

### Fixed

- **Action Bars**: with *Always Show Buttons* unticked, the border goes around only the buttons that show. A bar with no buttons showing has no border.
- **Unit Frames**: selecting the player frame in Edit Mode no longer causes a Lua error from the *Elite Border* menu.

## 0.0.1

A small polish addon for WoW Forever. Every part is set up in Edit Mode, next to Blizzard's own settings for that frame.

- **Action Bars**: gives every action bar the same art as the main action bar. *Edit Mode → Action Bars → Hide Bar Art*
- **Unit Frames**: puts a silver or gold elite dragon around your player portrait, picked by your level. *Edit Mode → Player Frame → Elite Border*
- **Chat**: frames your chat windows, tabs and input box with the outer rim of the action bars' border. *Edit Mode → Chat Frame → Display Border*
- **Minimap**: makes the minimap square in the same border, with the day and night moon and the group finder's eye on its corners. *Edit Mode → Minimap → Square Minimap*
