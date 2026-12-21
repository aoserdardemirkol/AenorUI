local _, ns = ...

local CAST_BAR_OUTSET = 6
local CAST_BAR_TEXT_HEIGHT = 12
local SWING_TIMER_NAMES = { "SwingTimerMainHandFrame", "SwingTimerOffHandFrame", "SwingTimerRangedFrame" }

local module
local framedBoxes = setmetatable({}, { __mode = "k" })

local function FramedBoxOf(bar)
    local framed = framedBoxes[bar]
    if not framed then
        framed = ns.ChatRim.NewFramedBox(bar)
        framedBoxes[bar] = framed
    end
    return framed
end

local function SetBoxShown(bar, shown)
    if shown or framedBoxes[bar] then FramedBoxOf(bar):SetShown(shown) end
end

--- The spell's name sits in a strip below the bar, except while the bar is locked to the player frame.
local function FitCastBarBox(castBar)
    local textBorder = castBar.TextBorder
    local below = textBorder and textBorder:IsShown() and CAST_BAR_TEXT_HEIGHT or 0
    local box = FramedBoxOf(castBar).box
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", castBar, "TOPLEFT", -CAST_BAR_OUTSET, CAST_BAR_OUTSET)
    box:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", CAST_BAR_OUTSET, -CAST_BAR_OUTSET - below)
end

local function DrawCastBar(castBar, shown)
    local blizzardAlpha = shown and 0 or 1
    if castBar.Border then castBar.Border:SetAlpha(blizzardAlpha) end
    if castBar.TextBorder then castBar.TextBorder:SetAlpha(blizzardAlpha) end
    if shown then FitCastBarBox(castBar) end
    SetBoxShown(castBar, shown)
end

--- Hidden rather than see-through, because Blizzard sets the alpha of both whenever the target's range changes.
local function DrawSwingTimer(swingTimer, shown)
    if swingTimer.Border then swingTimer.Border:SetShown(not shown) end
    if swingTimer.Background then swingTimer.Background:SetShown(not shown) end
    if shown then FramedBoxOf(swingTimer).box:SetAllPoints(swingTimer) end
    SetBoxShown(swingTimer, shown)
end

local function Apply()
    local castBar = _G.PlayerCastingBarFrame
    if castBar then DrawCastBar(castBar, module.settings:Get("border", "cast")) end
    for _, name in ipairs(SWING_TIMER_NAMES) do
        local swingTimer = _G[name]
        if swingTimer then DrawSwingTimer(swingTimer, module.settings:Get("border", "swing")) end
    end
end

local function OnEnable()
    local castBar = _G.PlayerCastingBarFrame
    if castBar and castBar.SetLook then
        hooksecurefunc(castBar, "SetLook", function() module:Refresh() end)
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == _G.PlayerCastingBarFrame then return "cast" end
    for _, name in ipairs(SWING_TIMER_NAMES) do
        if systemFrame == _G[name] then return "swing" end
    end
end

module = ns.Modules.Register({
    key = "castbars",
    title = "Cast Bar and Swing Timer",
    order = 50,
    summary = "the chat windows' border around your cast bar and swing timers.",
    defaults = { border = { cast = true, swing = true } },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "border", kind = "checkbox", label = "Display Border", perSubject = true },
        },
    },
    OnEnable = OnEnable,
    Apply = Apply,
})
