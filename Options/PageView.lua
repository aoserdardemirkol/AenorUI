local _, ns = ...

local PageView = {}
ns.PageView = PageView

local PAGE_INSET = 20
local TEXT_INSET = 12
local HEADING_SPACING = 18
local HEADING_HEIGHT = 26
local TEXT_LINE_HEIGHT = 14
local TEXT_PADDING = 8
local DESCRIPTION_LINES = 2
local INITIAL_CONTENT_WIDTH = 600
local SCROLL_BAR_ROOM = 26
local SCROLL_FRAME_TEMPLATES = { "ScrollFrameTemplate", "UIPanelScrollFrameTemplate" }

local function NewScrollFrame(parent)
    for _, template in ipairs(SCROLL_FRAME_TEMPLATES) do
        local ok, scroll = pcall(CreateFrame, "ScrollFrame", nil, parent, template)
        if ok and scroll then return scroll end
    end
    return CreateFrame("ScrollFrame", nil, parent)
end

local function NewHeading(parent, row)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetHeight(HEADING_SPACING + HEADING_HEIGHT)
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    title:SetPoint("TOPLEFT", 0, -HEADING_SPACING)
    title:SetText(row.text)
    return frame
end

local function NewText(parent, row)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetHeight(TEXT_LINE_HEIGHT * (row.lines or 1) + TEXT_PADDING)
    local text = frame:CreateFontString(nil, "OVERLAY", row.font or "GameFontDisableSmall")
    text:SetPoint("TOPLEFT", TEXT_INSET, -2)
    text:SetPoint("RIGHT", -TEXT_INSET, 0)
    text:SetJustifyH("LEFT")
    text:SetJustifyV("TOP")
    text:SetText(row.text)
    return frame
end

local ROW_BUILDERS = { heading = NewHeading, text = NewText }

local function NewContent(parent)
    local scroll = NewScrollFrame(parent)
    scroll:SetPoint("TOPLEFT", 0, -4)
    scroll:SetPoint("BOTTOMRIGHT", -SCROLL_BAR_ROOM, 4)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(INITIAL_CONTENT_WIDTH, 1)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function(_, width)
        if width and width > 0 then content:SetWidth(width) end
    end)
    return content
end

--- Draws a page into a scrolling area filling parent: its description, then its rows. Rows are OneForAll's heading and
--- text rows; a text row may also give lines, how many lines it takes, and font.
function PageView.Draw(parent, page)
    local content = NewContent(parent)
    local usedHeight = 0
    local function Append(frame)
        frame:SetPoint("TOPLEFT", content, "TOPLEFT", PAGE_INSET, -usedHeight)
        frame:SetPoint("RIGHT", content, "RIGHT", -PAGE_INSET, 0)
        usedHeight = usedHeight + frame:GetHeight()
        content:SetHeight(usedHeight + PAGE_INSET)
    end
    if page.description then
        Append(NewText(content, { text = page.description, lines = DESCRIPTION_LINES, font = "GameFontHighlight" }))
    end
    for _, row in ipairs(page.BuildRows()) do
        local build = ROW_BUILDERS[row.type]
        if build then Append(build(content, row)) end
    end
end
