local _, ns = ...

local Geometry, MainBarStyle, ButtonArt, Bars = ns.Geometry, ns.MainBarStyle, ns.ButtonArt, ns.Bars

local BarArt = {}
ns.BarArt = BarArt

local NEIGHBOUR_OVERLAP_TOLERANCE = 2
local NEIGHBOUR_MAX_GAP_RATIO = 0.5
local DIVIDER_ICON_PADDING = 2
local ICON_PADDING_TOLERANCE = 0.5
local MISSING_HOLDER_ERROR = "the action bars' border and dividers stay off, because this version of the game has no "
    .. "container around its action buttons."

local artFrames = {}

--- The art goes in the frame that holds the bar's first button, which moves, shows, hides and scales with the bar.
--- Directly inside the bar it would count toward the bar's size unless it set ignoreInLayout, and Blizzard's bar layout
--- reading a field the addon set taints the bar.
local function CreateArtFrame(bar)
    local firstButton = Bars.Button(bar, 1)
    local holder = firstButton and firstButton.container
    if not holder then
        ns.ReportError(MISSING_HOLDER_ERROR)
        return nil
    end
    local frame = CreateFrame("Frame", "AenorUI_" .. bar.key, holder)
    frame:EnableMouse(false)
    frame.border = frame:CreateTexture(nil, "BACKGROUND", nil, 2)
    frame.dividers = {}
    frame.dividersInUse = 0
    artFrames[bar.key] = frame
    return frame
end

local function CreateDivider(parent)
    local divider = CreateFrame("Frame", nil, parent)
    divider:EnableMouse(false)
    divider.TopEdge = divider:CreateTexture(nil, "BORDER")
    divider.BottomEdge = divider:CreateTexture(nil, "BORDER")
    divider.Center = divider:CreateTexture(nil, "BORDER")
    return divider
end

local function AcquireDivider(artFrame)
    artFrame.dividersInUse = artFrame.dividersInUse + 1
    local divider = artFrame.dividers[artFrame.dividersInUse]
    if not divider then
        divider = CreateDivider(artFrame)
        artFrame.dividers[artFrame.dividersInUse] = divider
    end
    return divider
end

local function ReleaseDividers(artFrame)
    for _, divider in ipairs(artFrame.dividers) do divider:Hide() end
    artFrame.dividersInUse = 0
end

local function ResetDividerPieces(divider)
    divider:ClearAllPoints()
    divider.TopEdge:ClearAllPoints()
    divider.BottomEdge:ClearAllPoints()
    divider.Center:ClearAllPoints()
    divider.Center:SetHorizTile(false)
    divider.Center:SetVertTile(false)
end

local function LayOutVerticalLine(divider, rightButton, look)
    local top, bottom, center = divider.TopEdge, divider.BottomEdge, divider.Center
    divider:SetPoint("TOP", rightButton, "TOP")
    divider:SetPoint("BOTTOM", rightButton, "BOTTOM")
    divider:SetPoint("RIGHT", rightButton, "LEFT", look.gapOffset, 0)
    divider:SetWidth(look.thickness)
    top:SetAtlas(look.topAtlas, false)
    top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT")
    top:SetHeight(look.topCapLength)
    bottom:SetAtlas(look.bottomAtlas, false)
    bottom:SetPoint("BOTTOMLEFT"); bottom:SetPoint("BOTTOMRIGHT")
    bottom:SetHeight(look.bottomCapLength)
    center:SetAtlas(look.centerAtlas, false)
    center:SetVertTile(true)
    center:SetPoint("TOPLEFT", top, "BOTTOMLEFT")
    center:SetPoint("BOTTOMRIGHT", bottom, "TOPRIGHT")
end

local function LayOutHorizontalLine(divider, lowerButton, look)
    local top, bottom, center = divider.TopEdge, divider.BottomEdge, divider.Center
    divider:SetPoint("LEFT", lowerButton, "LEFT")
    divider:SetPoint("RIGHT", lowerButton, "RIGHT")
    divider:SetPoint("BOTTOM", lowerButton, "TOP", 0, -look.gapOffset)
    divider:SetHeight(look.thickness)
    ns.Textures.SetAtlasRotated(top, look.topAtlas)
    top:SetPoint("TOPRIGHT"); top:SetPoint("BOTTOMRIGHT")
    top:SetWidth(look.topCapLength)
    ns.Textures.SetAtlasRotated(bottom, look.bottomAtlas)
    bottom:SetPoint("TOPLEFT"); bottom:SetPoint("BOTTOMLEFT")
    bottom:SetWidth(look.bottomCapLength)
    ns.Textures.SetAtlasRotated(center, look.centerAtlas)
    center:SetPoint("TOPLEFT", bottom, "TOPRIGHT")
    center:SetPoint("BOTTOMRIGHT", top, "BOTTOMLEFT")
end

local function ShowDivider(divider, nextButton, isBetweenColumns, frameLevel)
    local look = MainBarStyle.Divider()
    ResetDividerPieces(divider)
    divider:SetFrameLevel(frameLevel)
    if isBetweenColumns then
        LayOutVerticalLine(divider, nextButton, look)
    else
        LayOutHorizontalLine(divider, nextButton, look)
    end
    for _, piece in ipairs({ divider.TopEdge, divider.BottomEdge, divider.Center }) do
        MainBarStyle.ApplyTint(piece)
        piece:Show()
    end
    divider:Show()
end

local function CollectButtons(bar, barFrame)
    local buttons = {}
    local limit = bar.buttonCount
    local countsHiddenSlots = not bar.onlyShownButtons and barFrame.numButtonsShowable
    if countsHiddenSlots then limit = math.min(limit, barFrame.numButtonsShowable) end
    for index = 1, limit do
        local button = Bars.Button(bar, index)
        if button and button:GetLeft() and (button:IsShown() or countsHiddenSlots) then
            buttons[#buttons + 1] = button
        end
    end
    return buttons
end

local function MeasureButtons(buttons)
    local slots, bounds, lowestLevel = {}, Geometry.NewBounds(), nil
    for _, button in ipairs(buttons) do
        local left, bottom, right, top = Geometry.ScreenRect(button)
        if left then
            slots[#slots + 1] = { left = left, bottom = bottom, right = right, top = top, button = button,
                scale = Geometry.EffectiveScale(button) }
            Geometry.Include(bounds, left, bottom, right, top)
            local level = button:GetFrameLevel()
            lowestLevel = lowestLevel and math.min(lowestLevel, level) or level
        end
    end
    return slots, bounds, lowestLevel
end

local function IsRightNeighbour(slot, other)
    local width, height = slot.right - slot.left, slot.top - slot.bottom
    local gap = other.left - slot.right
    local rowOffset = math.abs((other.bottom + other.top) - (slot.bottom + slot.top))
    return gap > -NEIGHBOUR_OVERLAP_TOLERANCE and gap < width * NEIGHBOUR_MAX_GAP_RATIO
        and rowOffset < height * NEIGHBOUR_MAX_GAP_RATIO
end

local function IsLowerNeighbour(slot, other)
    local width, height = slot.right - slot.left, slot.top - slot.bottom
    local gap = slot.bottom - other.top
    local columnOffset = math.abs((other.left + other.right) - (slot.left + slot.right))
    return gap > -NEIGHBOUR_OVERLAP_TOLERANCE and gap < height * NEIGHBOUR_MAX_GAP_RATIO
        and columnOffset < width * NEIGHBOUR_MAX_GAP_RATIO
end

local function NearestNeighbours(slots, slot)
    local right, below
    for _, other in ipairs(slots) do
        if other ~= slot then
            if IsRightNeighbour(slot, other) and (not right or other.left < right.left) then right = other end
            if IsLowerNeighbour(slot, other) and (not below or other.top > below.top) then below = other end
        end
    end
    return right, below
end

local function IsIconPadding(screenGap, scale)
    return math.abs(screenGap / scale - DIVIDER_ICON_PADDING) <= ICON_PADDING_TOLERANCE
end

--- Blizzard's rule for the main bar: dividers only while Edit Mode's Icon Padding is at its minimum (buttonPadding,
--- minButtonPadding on every action bar). A bar without those fields falls back to measuring the gap.
local function DividerFits(barFrame, screenGap, slot)
    local padding, minimum = barFrame.buttonPadding, barFrame.minButtonPadding
    if type(padding) == "number" and type(minimum) == "number" then return padding <= minimum end
    return IsIconPadding(screenGap, slot.scale) or IsIconPadding(screenGap, barFrame:GetEffectiveScale())
end

--- Blizzard's rule for the main bar: no dividers once the bar has more than one row (numRows; a vertical bar's rows
--- are its columns). A bar without that field counts as several rows when buttons sit both beside and below each other.
local function HasSeveralRows(barFrame, slots)
    if type(barFrame.numRows) == "number" then return barFrame.numRows > 1 end
    local hasRightNeighbour, hasLowerNeighbour = false, false
    for _, slot in ipairs(slots) do
        local right, below = NearestNeighbours(slots, slot)
        hasRightNeighbour = hasRightNeighbour or right ~= nil
        hasLowerNeighbour = hasLowerNeighbour or below ~= nil
    end
    return hasRightNeighbour and hasLowerNeighbour
end

--- Blizzard's rule for the main bar: a divider only between two shown buttons, so an empty slot hidden by Edit Mode's
--- Always Show Buttons gets none on either side.
local function SeparatesShownButtons(slot, neighbour)
    return neighbour ~= nil and slot.button:IsShown() and neighbour.button:IsShown()
end

local function DrawDividers(artFrame, barFrame, slots, frameLevel)
    for _, slot in ipairs(slots) do
        local right, below = NearestNeighbours(slots, slot)
        if SeparatesShownButtons(slot, right) and DividerFits(barFrame, right.left - slot.right, slot) then
            ShowDivider(AcquireDivider(artFrame), right.button, true, frameLevel)
        end
        if SeparatesShownButtons(slot, below) and DividerFits(barFrame, slot.bottom - below.top, slot) then
            ShowDivider(AcquireDivider(artFrame), below.button, false, frameLevel)
        end
    end
end

local function DrawBorder(artFrame)
    local look = MainBarStyle.Current().borderLook
    local border = artFrame.border
    if not look then
        border:Hide()
        return
    end
    ns.Textures.ApplyLook(border, look)
    border:ClearAllPoints()
    border:SetAllPoints(artFrame)
    MainBarStyle.ApplyTint(border)
    border:Show()
end

--- Sizes the art frame around the buttons plus the main bar's border insets, in the scale the main bar's art uses.
local function FitAroundButtons(artFrame, barFrame, bounds, buttonScale)
    local style = MainBarStyle.Current()
    local barScale = barFrame:GetEffectiveScale()
    local artScale = buttonScale * style.artToButtonScale
    local insets = style.borderInsets
    artFrame:SetScale(artScale / artFrame:GetParent():GetEffectiveScale())
    local x = (bounds.left - barFrame:GetLeft() * barScale) / artScale - insets.left
    local y = (bounds.top - barFrame:GetBottom() * barScale) / artScale + insets.top
    local width = (bounds.right - bounds.left) / artScale + insets.left + insets.right
    local height = (bounds.top - bounds.bottom) / artScale + insets.top + insets.bottom
    artFrame:ClearAllPoints()
    artFrame:SetPoint("TOPLEFT", barFrame, "BOTTOMLEFT", x, y)
    artFrame:SetSize(width, height)
end

local function HideArt(bar)
    local artFrame = artFrames[bar.key]
    if artFrame then artFrame:Hide() end
end

local function SetButtonArt(bar, wanted)
    for index = 1, bar.buttonCount do
        local button = Bars.Button(bar, index)
        if button then ButtonArt.SetMainBarArt(button, wanted) end
    end
end

--- Gives the bar the main bar's button art, border and dividers, or takes them away.
function BarArt.Draw(bar, showsArt)
    local barFrame = Bars.Frame(bar)
    if not barFrame then return end
    SetButtonArt(bar, showsArt)
    if not showsArt then
        HideArt(bar)
        return
    end
    local artFrame = artFrames[bar.key] or CreateArtFrame(bar)
    if not artFrame then return end
    local buttons = CollectButtons(bar, barFrame)
    if #buttons == 0 or not barFrame:GetLeft() then
        artFrame:Hide()
        return
    end
    local slots, bounds, lowestButtonLevel = MeasureButtons(buttons)
    if #slots == 0 then
        artFrame:Hide()
        return
    end

    local artLevel = math.max(barFrame:GetFrameLevel(), lowestButtonLevel - 2)
    artFrame:SetFrameLevel(artLevel)
    FitAroundButtons(artFrame, barFrame, bounds, Geometry.EffectiveScale(buttons[1]))

    DrawBorder(artFrame)
    ReleaseDividers(artFrame)
    if not HasSeveralRows(barFrame, slots) then
        DrawDividers(artFrame, barFrame, slots, math.max(artLevel, lowestButtonLevel - 1))
    end
    artFrame:Show()
end
