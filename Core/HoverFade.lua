local _, ns = ...

local HoverFade = {}
ns.HoverFade = HoverFade

local FADE_SECONDS = 0.2

local Fader = {}
Fader.__index = Fader

--- A fader that shows something while IsPointedAt() is true and fades it out otherwise; Draw(alpha) draws it that
--- see-through. It does nothing until it is turned on.
function HoverFade.New(IsPointedAt, Draw)
    return setmetatable({ IsPointedAt = IsPointedAt, Draw = Draw, alpha = 1 }, Fader)
end

local function IsInEditMode()
    local manager = _G.EditModeManagerFrame
    return manager ~= nil and manager:IsEditModeActive()
end

local function UsesGamepad()
    local input = _G.InputUtil
    return input ~= nil and input.IsGamepadUIEnabled ~= nil and input.IsGamepadUIEnabled()
end

local function SetAlpha(fader, alpha)
    fader.alpha = alpha
    fader.Draw(alpha)
end

local function Fade(fader, elapsed)
    local goal = (IsInEditMode() or UsesGamepad() or fader.IsPointedAt()) and 1 or 0
    if fader.alpha == goal then return end
    local step = elapsed / FADE_SECONDS
    SetAlpha(fader, goal > fader.alpha and math.min(goal, fader.alpha + step) or math.max(goal, fader.alpha - step))
end

function Fader:SetOn(on)
    if on and not self.watcher then
        self.watcher = CreateFrame("Frame")
        self.watcher:SetScript("OnUpdate", ns.Safe(function(_, elapsed) Fade(self, elapsed) end))
    end
    if not self.watcher then return end
    self.watcher:SetShown(on)
    SetAlpha(self, on and self.alpha or 1)
end

--- Draws it again as see-through as it is now, after Blizzard has changed that.
function Fader:Redraw()
    self.Draw(self.alpha)
end
