local _, ns = ...

local OptionsWindow = {}
ns.OptionsWindow = OptionsWindow

local WINDOW_NAME = "AenorUIOptions"
local WINDOW_WIDTH, WINDOW_HEIGHT = 700, 640
local TITLE_BAR_HEIGHT = 22
local ICON_SIZE = 32
local ICON_CROP = { 0.07, 0.93, 0.07, 0.93 }
local SIDE_INSET = 18
local HEADER_HEIGHT = 56
local TAB_HEIGHT = 24
local TAB_SPACING = 4
local TAB_TEXT_ROOM = 28
local CONTENT_TOP = TITLE_BAR_HEIGHT + HEADER_HEIGHT + TAB_HEIGHT + 10

local window
local tabs, contents = {}, {}

local function AddHeader()
    local icon = window:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetPoint("TOPLEFT", SIDE_INSET, -TITLE_BAR_HEIGHT - 12)
    icon:SetTexture(ns.ICON)
    icon:SetTexCoord(unpack(ICON_CROP))
    local title = window:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("LEFT", icon, "RIGHT", 10, 0)
    title:SetText(ns.TITLE)
    local version = window:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    version:SetPoint("LEFT", title, "RIGHT", 8, 0)
    version:SetText("v" .. ns.Version())
end

local function Select(pageKey)
    for key, content in pairs(contents) do content:SetShown(key == pageKey) end
    for _, tab in ipairs(tabs) do
        if tab.pageKey == pageKey then tab:LockHighlight() else tab:UnlockHighlight() end
    end
end

local function AddTab(page, x)
    local tab = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    tab:SetText(page.title)
    tab:SetSize(tab:GetFontString():GetStringWidth() + TAB_TEXT_ROOM, TAB_HEIGHT)
    tab:SetPoint("TOPLEFT", x, -TITLE_BAR_HEIGHT - HEADER_HEIGHT)
    tab.pageKey = page.key
    tab:SetScript("OnClick", function()
        Select(page.key)
        PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    end)
    tabs[#tabs + 1] = tab
    return tab
end

local function AddContent(page)
    local content = CreateFrame("Frame", nil, window)
    content:SetPoint("TOPLEFT", 0, -CONTENT_TOP)
    content:SetPoint("BOTTOMRIGHT")
    content:Hide()
    contents[page.key] = content
    ns.Call(ns.PageView.Draw, content, page)
end

local function CreateWindow(pages)
    window = CreateFrame("Frame", WINDOW_NAME, UIParent, "BasicFrameTemplateWithInset")
    window:SetSize(WINDOW_WIDTH, WINDOW_HEIGHT)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    tinsert(UISpecialFrames, WINDOW_NAME)
    AddHeader()
    local x = SIDE_INSET
    for _, page in ipairs(pages) do
        x = x + AddTab(page, x):GetWidth() + TAB_SPACING
        AddContent(page)
    end
end

--- Shows the pages in a window of our own, with pageKey's page picked.
function OptionsWindow.Show(pages, pageKey)
    if not window then CreateWindow(pages) end
    Select(pageKey)
    window:Show()
end

function OptionsWindow.Hide()
    if window then window:Hide() end
end

function OptionsWindow.IsShown()
    return window ~= nil and window:IsShown()
end
