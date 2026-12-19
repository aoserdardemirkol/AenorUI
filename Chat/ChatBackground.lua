local _, ns = ...

local ChatWindows = ns.ChatWindows

local ChatBackground = {}
ns.ChatBackground = ChatBackground

local BLIZZARD_BACKGROUND_SUFFIXES = {
    "Background", "TopLeftTexture", "BottomLeftTexture", "TopRightTexture", "BottomRightTexture", "LeftTexture",
    "RightTexture", "BottomTexture", "TopTexture", "ButtonFrameBackground", "ButtonFrameTopLeftTexture",
    "ButtonFrameBottomLeftTexture", "ButtonFrameTopRightTexture", "ButtonFrameBottomRightTexture",
    "ButtonFrameLeftTexture", "ButtonFrameRightTexture", "ButtonFrameBottomTexture", "ButtonFrameTopTexture",
}

local wasShownBeforeHiding = setmetatable({}, { __mode = "k" })
local keptHiddenTextures = setmetatable({}, { __mode = "k" })

local function AddTexture(textures, region)
    if region and region.GetObjectType and region:GetObjectType() == "Texture" then
        textures[#textures + 1] = region
    end
end

local function AddTexturesOf(textures, frame, except)
    for _, region in ipairs({ frame:GetRegions() }) do
        if region ~= except then AddTexture(textures, region) end
    end
end

local function TabGlowOf(tab)
    return tab.glow or _G[tab:GetName() .. "Glow"]
end

--- The window's background and Blizzard's faint rim around it, the side buttons' background, the scroll bar's track,
--- the input box's art, the dark band behind the combat log's filter buttons, and the tab's art, but not the tab's
--- glow, its flash for a new message.
local function BackgroundTexturesOf(chatFrame)
    local textures = {}
    local tab = ChatWindows.TabOf(chatFrame)
    if tab then AddTexturesOf(textures, tab, TabGlowOf(tab)) end
    for _, suffixes in ipairs({ BLIZZARD_BACKGROUND_SUFFIXES, CHAT_FRAME_TEXTURES or {} }) do
        for _, suffix in ipairs(suffixes) do AddTexture(textures, _G[chatFrame:GetName() .. suffix]) end
    end
    local buttonFrame = ChatWindows.ButtonFrameOf(chatFrame)
    if buttonFrame then AddTexturesOf(textures, buttonFrame) end
    local track = chatFrame.ScrollBar and chatFrame.ScrollBar.Track
    if track then AddTexturesOf(textures, track) end
    local editBox = ChatWindows.EditBoxOf(chatFrame)
    if editBox then AddTexturesOf(textures, editBox) end
    local filterBar = chatFrame.CombatLogQuickButtonFrame
    if filterBar then AddTexturesOf(textures, filterBar) end
    return textures
end

--- Blizzard shows these again on its own, so each is hidden again right after, for as long as it is meant to be hidden.
local function KeepHidden(texture)
    if keptHiddenTextures[texture] then return end
    keptHiddenTextures[texture] = true
    hooksecurefunc(texture, "Show", ns.Safe(function(self)
        if wasShownBeforeHiding[self] ~= nil then self:Hide() end
    end))
    hooksecurefunc(texture, "SetShown", ns.Safe(function(self, shown)
        if shown and wasShownBeforeHiding[self] ~= nil then self:Hide() end
    end))
end

--- Hides Blizzard's background of the window, or shows again what was showing before it was hidden.
function ChatBackground.SetHidden(chatFrame, hidden)
    for _, texture in ipairs(BackgroundTexturesOf(chatFrame)) do
        if hidden and wasShownBeforeHiding[texture] == nil then
            wasShownBeforeHiding[texture] = texture:IsShown()
            KeepHidden(texture)
            texture:Hide()
        elseif not hidden and wasShownBeforeHiding[texture] ~= nil then
            local wasShown = wasShownBeforeHiding[texture]
            wasShownBeforeHiding[texture] = nil
            texture:SetShown(wasShown)
        end
    end
end
