local _, ns = ...

local ChatWindows, ChatRim = ns.ChatWindows, ns.ChatRim

local TabFrames = {}
ns.TabFrames = TabFrames

local TAB_ART_TOP_INSET = 10
local COVER_STRATA = "BACKGROUND"

local framesByTab = setmetatable({}, { __mode = "k" })
local followsDock = false
local updateQueued = false

local function DockScrollFrame()
    local dock = _G.GENERAL_CHAT_DOCK
    return dock and dock.scrollFrame
end

--- False for a tab the dock has scrolled out of sight. Blizzard keeps such a tab shown and its scroll frame cuts it
--- off, which it doesn't do to frames of ours.
local function IsInSight(tab)
    if not tab:IsVisible() then return false end
    local scrollFrame = DockScrollFrame()
    if not scrollFrame or tab:GetParent() ~= scrollFrame:GetScrollChild() then return true end
    local middle = ns.Readable((tab:GetCenter()))
    local left, right = ns.Readable(scrollFrame:GetLeft()), ns.Readable(scrollFrame:GetRight())
    if not (middle and left and right) then return true end
    return middle > left and middle < right
end

local function UpdateCovers()
    for tab, framed in pairs(framesByTab) do framed.cover:SetShown(IsInSight(tab)) end
end

local function UpdateCoversSoon()
    if updateQueued then return end
    updateQueued = true
    C_Timer.After(0, function()
        updateQueued = false
        ns.Call(UpdateCovers)
    end)
end

local function FollowDock()
    local scrollFrame = DockScrollFrame()
    if followsDock or not scrollFrame then return end
    followsDock = true
    scrollFrame:HookScript("OnHorizontalScroll", UpdateCoversSoon)
    scrollFrame:HookScript("OnSizeChanged", UpdateCoversSoon)
end

--- A frame of our own under the tab, held on UIParent in the lowest strata, beneath every tab's text: Blizzard dims a
--- tab that isn't picked, the dock fades with the window and cuts off the last tab's corners, and docked tabs are
--- drawn at the depth of the dock's scroll frame rather than their own.
local function NewCover(tab)
    local cover = CreateFrame("Frame", nil, UIParent)
    cover:SetFrameStrata(COVER_STRATA)
    cover:SetAllPoints(tab)
    cover:EnableMouse(false)
    cover:SetShown(IsInSight(tab))
    return cover
end

local function FramedTab(tab)
    local framed = framesByTab[tab]
    if framed then return framed end
    local cover = NewCover(tab)
    framed = ChatRim.NewFramedBox(cover)
    framed.cover = cover
    tab:HookScript("OnShow", ns.Safe(function() cover:SetShown(IsInSight(tab)) end))
    tab:HookScript("OnHide", ns.Safe(function() cover:Hide() end))
    framesByTab[tab] = framed
    return framed
end

--- Around the part of the tab Blizzard draws its art in, no bigger than the tab.
local function Place(framed, tab)
    framed.cover:SetShown(IsInSight(tab))
    local box = framed.box
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", tab, "TOPLEFT", 0, -TAB_ART_TOP_INSET)
    box:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT")
end

--- Frames chatFrame's tab, or takes the frame away.
function TabFrames.SetShown(chatFrame, shown)
    local tab = ChatWindows.TabOf(chatFrame)
    if not tab then return end
    local framed = shown and FramedTab(tab) or framesByTab[tab]
    if not framed then return end
    if shown then
        FollowDock()
        Place(framed, tab)
        UpdateCoversSoon()
    end
    framed:SetShown(shown)
end
