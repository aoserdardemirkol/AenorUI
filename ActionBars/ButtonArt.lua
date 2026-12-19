local _, ns = ...

local ButtonArt = {}
ns.ButtonArt = ButtonArt

local SMALL_BUTTON_WIDTH = 40
local ICON_FRAME_WIDTH, ICON_FRAME_HEIGHT = 46, 45
local SMALL_ICON_FRAME_HEIGHT = 30
local PLAIN_FRAME_SIZE, SMALL_PLAIN_FRAME_SIZE = 51, 35

local wantsMainBarArt = setmetatable({}, { __mode = "k" })
local hasMainBarArt = setmetatable({}, { __mode = "k" })
local hookedButtons = setmetatable({}, { __mode = "k" })

local function SetFrameAtlases(button, normalAtlas, pushedAtlas, width, height)
    button:SetNormalAtlas(normalAtlas)
    button:SetPushedAtlas(pushedAtlas)
    local normalTexture = button.NormalTexture or button:GetNormalTexture()
    local pushedTexture = button.PushedTexture or button:GetPushedTexture()
    for _, texture in ipairs({ normalTexture, pushedTexture }) do
        texture:SetDrawLayer("OVERLAY")
        texture:SetSize(width, height)
    end
end

local function ApplyMainBarArt(button)
    local small = button:GetWidth() < SMALL_BUTTON_WIDTH
    local height = small and SMALL_ICON_FRAME_HEIGHT or ICON_FRAME_HEIGHT
    local width = ICON_FRAME_WIDTH * height / ICON_FRAME_HEIGHT
    hasMainBarArt[button] = true
    button.SlotArt:Show()
    button.SlotBackground:Hide()
    SetFrameAtlases(button, "UI-HUD-ActionBar-IconFrame", "UI-HUD-ActionBar-IconFrame-Down", width, height)
end

local function RestorePlainArt(button)
    local size = button:GetWidth() < SMALL_BUTTON_WIDTH and SMALL_PLAIN_FRAME_SIZE or PLAIN_FRAME_SIZE
    hasMainBarArt[button] = nil
    button.SlotArt:Hide()
    button.SlotBackground:Show()
    SetFrameAtlases(button, "UI-HUD-ActionBar-IconFrame-AddRow", "UI-HUD-ActionBar-IconFrame-AddRow-Down", size, size)
end

local function Refresh(button)
    if wantsMainBarArt[button] then
        ApplyMainBarArt(button)
    elseif hasMainBarArt[button] then
        RestorePlainArt(button)
    end
end

--- Blizzard redraws a button's art in UpdateButtonArt, so the main-bar look is put back after each redraw.
local function KeepAfterBlizzardRedraws(button)
    if hookedButtons[button] or not button.UpdateButtonArt then return end
    hookedButtons[button] = true
    hooksecurefunc(button, "UpdateButtonArt", ns.Safe(function(self)
        if wantsMainBarArt[self] then ApplyMainBarArt(self) end
    end))
end

function ButtonArt.SetMainBarArt(button, wanted)
    if not (button.SlotArt and button.SlotBackground) then return end
    KeepAfterBlizzardRedraws(button)
    wantsMainBarArt[button] = wanted and true or nil
    Refresh(button)
end
