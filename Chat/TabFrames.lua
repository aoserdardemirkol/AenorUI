local _, ns = ...

local ChatWindows, ChatRim = ns.ChatWindows, ns.ChatRim

local TabFrames = {}
ns.TabFrames = TabFrames

local TAB_ART_TOP_INSET = 10
local COVER_STRATA = "BACKGROUND"

local framesByTab = setmetatable({}, { __mode = "k" })

--- A frame of our own under the tab, held on UIParent in the lowest strata, beneath every tab's text: Blizzard dims a
--- tab that isn't picked, the dock fades with the window and cuts off the last tab's corners, and docked tabs are
--- drawn at the depth of the dock's scroll frame rather than their own.
local function NewCover(tab)
    local cover = CreateFrame("Frame", nil, UIParent)
    cover:SetFrameStrata(COVER_STRATA)
    cover:SetAllPoints(tab)
    cover:EnableMouse(false)
    cover:SetShown(tab:IsVisible())
    return cover
end

local function FramedTab(tab)
    local framed = framesByTab[tab]
    if framed then return framed end
    local cover = NewCover(tab)
    framed = ChatRim.NewFramedBox(cover)
    framed.cover = cover
    tab:HookScript("OnShow", ns.Safe(function() cover:Show() end))
    tab:HookScript("OnHide", ns.Safe(function() cover:Hide() end))
    framesByTab[tab] = framed
    return framed
end

--- Around the part of the tab Blizzard draws its art in, no bigger than the tab.
local function Place(framed, tab)
    framed.cover:SetShown(tab:IsVisible())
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
    if shown then Place(framed, tab) end
    framed:SetShown(shown)
end
