local _, ns = ...

local CastBarLook = ns.CastBarLook

local SWING_TIMER_NAMES = { "SwingTimerMainHandFrame", "SwingTimerOffHandFrame", "SwingTimerRangedFrame" }
local STANDARD_FILL = "ui-castingbar-filling-standard"
local BREATH_COLOR, DURATION_COLOR = { 0, 0.5, 1 }, { 1, 0.7, 0 }

local module
local durationBarsFramed = false

local function PlaceInBar(text, bar)
    CastBarLook.Place(text, {
        points = { { "CENTER", bar, "CENTER" } }, font = CastBarLook.TEXT_FONT, layer = CastBarLook.TEXT_LAYER,
    })
end

--- Blizzard writes the spell's name in a strip below the bar, except while the bar is locked to the player frame.
local function DrawCastBar(castBar, shown)
    CastBarLook.Draw(castBar, shown)
    if shown and castBar.look ~= "UNITFRAME" then
        PlaceInBar(castBar.Text, castBar)
    else
        CastBarLook.Place(castBar.Text, nil)
    end
end

--- Hidden rather than see-through, because Blizzard sets the alpha of both whenever the target's range changes.
local function DrawSwingTimer(swingTimer, shown)
    if swingTimer.Border then swingTimer.Border:SetShown(not shown) end
    if swingTimer.Background then swingTimer.Background:SetShown(not shown) end
    CastBarLook.DrawBox(swingTimer, shown, 0)
end

--- The bars for breath, fatigue and feigning death.
local function DurationBars()
    local container = _G.MirrorTimerContainer
    return container and container.mirrorTimers or {}
end

local function DrawDurationFill(durationBar)
    local bar, timer = durationBar.StatusBar, durationBar.timer
    if durationBarsFramed then
        CastBarLook.SetClassicFill(bar, unpack(timer == "BREATH" and BREATH_COLOR or DURATION_COLOR))
    else
        local fills = _G.MirrorTimerAtlas or {}
        bar:SetStatusBarTexture(timer and fills[timer] or STANDARD_FILL)
        bar:SetStatusBarColor(1, 1, 1)
    end
end

local function DrawDurationBar(durationBar, shown)
    local blizzardAlpha = shown and 0 or 1
    durationBar.Border:SetAlpha(blizzardAlpha)
    durationBar.TextBorder:SetAlpha(blizzardAlpha)
    CastBarLook.DrawBox(durationBar.StatusBar, shown, CastBarLook.OUTSET)
    if shown then
        PlaceInBar(durationBar.Text, durationBar.StatusBar)
    else
        CastBarLook.Place(durationBar.Text, nil)
    end
    DrawDurationFill(durationBar)
end

local function Apply()
    local castBar = _G.PlayerCastingBarFrame
    if castBar then DrawCastBar(castBar, module.settings:Get("border", "cast")) end
    for _, name in ipairs(SWING_TIMER_NAMES) do
        local swingTimer = _G[name]
        if swingTimer then DrawSwingTimer(swingTimer, module.settings:Get("border", "swing")) end
    end
    durationBarsFramed = module.settings:Get("border", "duration")
    for _, durationBar in ipairs(DurationBars()) do DrawDurationBar(durationBar, durationBarsFramed) end
end

local function OnEnable()
    local castBar = _G.PlayerCastingBarFrame
    if castBar and castBar.SetLook then
        hooksecurefunc(castBar, "SetLook", function()
            CastBarLook.Forget(castBar.Text)
            module:Refresh()
        end)
    end
    if castBar then CastBarLook.FollowFill(castBar) end
    for _, durationBar in ipairs(DurationBars()) do
        hooksecurefunc(durationBar, "Setup", ns.Safe(function(self)
            if durationBarsFramed then DrawDurationFill(self) end
        end))
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == nil then return nil end
    if systemFrame == _G.PlayerCastingBarFrame then return "cast" end
    if systemFrame == _G.MirrorTimerContainer then return "duration" end
    for _, name in ipairs(SWING_TIMER_NAMES) do
        if systemFrame == _G[name] then return "swing" end
    end
end

module = ns.Modules.Register({
    key = "castbars",
    title = "Cast Bar, Swing Timer and Duration Bars",
    order = 50,
    summary = "the chat windows' border around each of them.",
    defaults = { border = { cast = true, swing = true, duration = true } },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "border", kind = "checkbox", label = "Display Border", perSubject = true },
        },
    },
    OnEnable = OnEnable,
    Apply = Apply,
})
