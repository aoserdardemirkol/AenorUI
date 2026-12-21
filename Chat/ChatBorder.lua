local _, ns = ...

local ChatWindows, ChatBackground = ns.ChatWindows, ns.ChatBackground
local WindowFrames, TabFrames = ns.WindowFrames, ns.TabFrames

--- Not FCFDock_UpdateTabs: Blizzard's chat dock can keep calling it every frame. What this feature draws is
--- anchored to Blizzard's frames, so it follows the tabs when the dock moves them.
local BLIZZARD_LAYOUT_FUNCTIONS = {
    "FCF_OpenTemporaryWindow", "FCF_DockFrame", "FCF_UnDockFrame",
}

local module
local followedWindows = setmetatable({}, { __mode = "k" })

local function Refresh()
    module:Refresh()
end

--- Lays everything out again whenever a window shows, since one laid out while hidden has no size yet.
local function FollowWindow(chatFrame)
    if followedWindows[chatFrame] then return end
    followedWindows[chatFrame] = true
    chatFrame:HookScript("OnShow", Refresh)
end

local function Apply()
    local shown = module.settings:Get("border")
    local windows = ChatWindows.All()
    for _, chatFrame in ipairs(windows) do
        FollowWindow(chatFrame)
        WindowFrames.SetShown(chatFrame, shown)
        TabFrames.SetShown(chatFrame, shown)
        ChatBackground.SetHidden(chatFrame, shown)
    end
end

local function HideBackgroundAgain(chatFrame)
    if chatFrame then ChatBackground.SetHidden(chatFrame, module.settings:Get("border")) end
end

local function OnEnable()
    for _, name in ipairs(BLIZZARD_LAYOUT_FUNCTIONS) do
        if type(_G[name]) == "function" then hooksecurefunc(name, Refresh) end
    end
    if type(FCF_FadeInChatFrame) == "function" then
        hooksecurefunc("FCF_FadeInChatFrame", ns.Safe(HideBackgroundAgain))
    end
    if type(_G.FCF_SetButtonSide) == "function" then
        hooksecurefunc("FCF_SetButtonSide", ns.Safe(WindowFrames.FollowButtonSide))
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == ChatFrame1 then return "chat" end
end

module = ns.Modules.Register({
    key = "chat",
    title = "Chat",
    order = 30,
    summary = "the action bars' border around your chat windows.",
    defaults = { border = true },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "border", kind = "checkbox", label = "Display Border" },
        },
    },
    OnEnable = OnEnable,
    Apply = Apply,
})
