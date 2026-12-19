-- Settings for luacheck, which .github/workflows/lint.yml runs on every push; any warning fails that run.

-- The game runs Lua 5.1.
std = "lua51"

-- The globals the addon defines: its saved variables, the addon compartment's click handler, which the game finds
-- by the name AenorUI.toc gives it, and GetMinimapShape, which other addons ask to place their minimap buttons.
globals = {
    "AenorUIDB",
    "AenorUIDBC",
    "AenorUI_OnAddonCompartmentClick",
    "GetMinimapShape",
}

-- The game's globals the addon reads. Code that starts reading another one adds it here; one read as a field of _G,
-- such as _G.EditModeManagerFrame, needs no entry.
read_globals = {
    "C_AddOns",
    "C_CVar",
    "C_Texture",
    "C_Timer",
    "CHAT_FRAME_TEXTURES",
    "CHAT_FRAMES",
    "ChatFrame1",
    "CopyTable",
    "CreateFrame",
    "debugstack",
    "Enum",
    "EventRegistry",
    "FCF_FadeInChatFrame",
    "GetRealmName",
    "hooksecurefunc",
    "HUD_EDIT_MODE_SETTING_ACTION_BAR_HIDE_BAR_ART",
    "issecretvalue",
    "Minimap",
    "MinimapCluster",
    "PlayerFrame",
    "PlayerFrame_Update",
    "PlaySound",
    "SOUNDKIT",
    "time",
    "tinsert",
    "UIParent",
    "UISpecialFrames",
    "UnitHasVehiclePlayerFrameUI",
    "UnitIsUnit",
    "UnitLevel",
    "UnitName",
}
