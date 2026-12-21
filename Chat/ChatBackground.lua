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

local shownByBlizzard = setmetatable({}, { __mode = "k" })
local keptHiddenTextures = setmetatable({}, { __mode = "k" })
local isHiding = false

local function AddTexture(textures, region)
    if region and region.GetObjectType and region:GetObjectType() == "Texture" then
        textures[#textures + 1] = region
    end
end

local function AddTexturesOf(textures, frame, kept)
    for _, region in ipairs({ frame:GetRegions() }) do
        if not (kept and kept[region]) then AddTexture(textures, region) end
    end
end

--- The tab's glow, its flash for a new message, and the icon on a whisper's tab.
local function KeptTexturesOf(tab)
    local kept = {}
    local glow = tab.glow or _G[tab:GetName() .. "Glow"]
    if glow then kept[glow] = true end
    if tab.conversationIcon then kept[tab.conversationIcon] = true end
    return kept
end

--- The window's background and Blizzard's faint rim around it, the side buttons' background, the scroll bar's track,
--- the input box's art, the dark band behind the combat log's filter buttons, and the tab's art, but not what
--- KeptTexturesOf leaves.
local function BackgroundTexturesOf(chatFrame)
    local textures = {}
    local tab = ChatWindows.TabOf(chatFrame)
    if tab then AddTexturesOf(textures, tab, KeptTexturesOf(tab)) end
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

local function Hide(texture)
    isHiding = true
    texture:Hide()
    isHiding = false
end

local function FollowBlizzard(texture, shown)
    if isHiding or shownByBlizzard[texture] == nil then return end
    shownByBlizzard[texture] = shown
    if shown then Hide(texture) end
end

--- Blizzard shows these again on its own, so each is hidden again right after, for as long as it is meant to be hidden.
local function KeepHidden(texture)
    if keptHiddenTextures[texture] then return end
    keptHiddenTextures[texture] = true
    hooksecurefunc(texture, "Show", ns.Safe(function(self) FollowBlizzard(self, true) end))
    hooksecurefunc(texture, "Hide", ns.Safe(function(self) FollowBlizzard(self, false) end))
    hooksecurefunc(texture, "SetShown", ns.Safe(function(self, shown)
        FollowBlizzard(self, shown and true or false)
    end))
end

--- Hides Blizzard's background of the window, or shows again what Blizzard would be showing by now.
function ChatBackground.SetHidden(chatFrame, hidden)
    for _, texture in ipairs(BackgroundTexturesOf(chatFrame)) do
        if hidden and shownByBlizzard[texture] == nil then
            shownByBlizzard[texture] = texture:IsShown()
            KeepHidden(texture)
            Hide(texture)
        elseif not hidden and shownByBlizzard[texture] ~= nil then
            local shown = shownByBlizzard[texture]
            shownByBlizzard[texture] = nil
            texture:SetShown(shown)
        end
    end
end
