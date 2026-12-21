local _, ns = ...

local CAST_BAR_OUTSET = 6
local CLASSIC_FILL = "Interface\\TargetingFrame\\UI-StatusBar"
local DIMMED = 0.7
local SPELL_NAME_FONT = "GameFontHighlight"
local SPELL_NAME_SUBLEVEL = 7
local SWING_TIMER_NAMES = { "SwingTimerMainHandFrame", "SwingTimerOffHandFrame", "SwingTimerRangedFrame" }

local module
local framedBoxes = setmetatable({}, { __mode = "k" })
local blizzardSpellName
local hasClassicFill = false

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

local function FitCastBarBox(castBar)
    local box = FramedBoxOf(castBar).box
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", castBar, "TOPLEFT", -CAST_BAR_OUTSET, CAST_BAR_OUTSET)
    box:SetPoint("BOTTOMRIGHT", castBar, "BOTTOMRIGHT", CAST_BAR_OUTSET, -CAST_BAR_OUTSET)
end

local function LookOf(name)
    local points = {}
    for index = 1, name:GetNumPoints() do points[index] = { name:GetPoint(index) } end
    return { points = points, font = name:GetFontObject(), layer = { name:GetDrawLayer() } }
end

local function SetLook(name, look)
    name:ClearAllPoints()
    for _, point in ipairs(look.points) do name:SetPoint(unpack(point)) end
    if look.font then name:SetFontObject(look.font) end
    name:SetDrawLayer(unpack(look.layer))
end

--- Blizzard writes the spell's name in a strip below the bar, except while the bar is locked to the player frame. In
--- the bar it goes above the glow that trails the spark, which would wash it out.
local function PlaceSpellName(castBar, inBar)
    local name = castBar.Text
    if not name then return end
    local isOurs = name:GetNumPoints() == 1 and name:GetPoint(1) == "CENTER"
    if inBar and not isOurs and castBar.look ~= "UNITFRAME" then
        blizzardSpellName = LookOf(name)
        SetLook(name, {
            points = { { "CENTER", castBar, "CENTER" } }, font = SPELL_NAME_FONT,
            layer = { "OVERLAY", SPELL_NAME_SUBLEVEL },
        })
    elseif not inBar and isOurs and blizzardSpellName then
        SetLook(name, blizzardSpellName)
        blizzardSpellName = nil
    end
end

local function ClassicFillColor(barType)
    if issecretvalue and issecretvalue(barType) then return nil end
    local info = _G.CastingBarTypeInfo and _G.CastingBarTypeInfo[barType or "standard"]
    return info and info.classicFillColor
end

--- Blizzard's own classic fill, dark enough for the spell's name on top of it. The game can keep the kind of cast
--- secret from addons; the usual fill is then dimmed instead.
local function DrawClassicFill(castBar)
    local color = ClassicFillColor(castBar.barType)
    if not color then
        castBar:SetStatusBarColor(DIMMED, DIMMED, DIMMED)
    elseif castBar.barType ~= "empowered" then
        castBar:SetStatusBarTexture(CLASSIC_FILL)
        castBar:SetStatusBarColor(color:GetRGB())
    end
end

local function DrawFill(castBar, classic)
    local hadClassicFill = hasClassicFill
    hasClassicFill = classic
    if classic then
        DrawClassicFill(castBar)
    elseif hadClassicFill and castBar.UpdateBarFillTexture then
        castBar:UpdateBarFillTexture(false)
    end
end

local function DrawCastBar(castBar, shown)
    local blizzardAlpha = shown and 0 or 1
    if castBar.Border then castBar.Border:SetAlpha(blizzardAlpha) end
    if castBar.TextBorder then castBar.TextBorder:SetAlpha(blizzardAlpha) end
    if shown then FitCastBarBox(castBar) end
    PlaceSpellName(castBar, shown)
    DrawFill(castBar, shown)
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
    if castBar and castBar.UpdateBarFillTexture then
        hooksecurefunc(castBar, "UpdateBarFillTexture", ns.Safe(function(self)
            if hasClassicFill then DrawClassicFill(self) end
        end))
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
