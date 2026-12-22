local _, ns = ...

local CastBarLook = ns.CastBarLook

local BAR_NAMES = { target = "TargetFrameSpellBar", focus = "FocusFrameSpellBar" }

local module

--- Blizzard centres the icon and its shield on the bar and the name's strip below it; here they sit beside the bar
--- alone, clear of the border.
local function LooksOf(castBar)
    return {
        Text = {
            points = { { "LEFT", castBar, "LEFT", 0, 0 }, { "RIGHT", castBar, "RIGHT", 0, 0 } },
            layer = CastBarLook.TEXT_LAYER,
        },
        Icon = { points = { { "RIGHT", castBar, "LEFT", -6, 0 } } },
        BorderShield = { points = { { "TOPLEFT", castBar, "TOPLEFT", -31, 9 } } },
    }
end

local function DrawCastBar(castBar, shown)
    CastBarLook.Draw(castBar, shown)
    for key, look in pairs(LooksOf(castBar)) do CastBarLook.Place(castBar[key], shown and look or nil) end
end

local function Apply()
    for subject, name in pairs(BAR_NAMES) do
        local castBar = _G[name]
        if castBar then DrawCastBar(castBar, module.settings:Get("border", subject)) end
    end
end

local function OnEnable()
    for _, name in pairs(BAR_NAMES) do
        if _G[name] then CastBarLook.FollowFill(_G[name]) end
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == nil then return nil end
    if systemFrame == _G.TargetFrame then return "target" end
    if systemFrame == _G.FocusFrame then return "focus" end
end

module = ns.Modules.Register({
    key = "targetcastbars",
    title = "Target and Focus Cast Bars",
    order = 52,
    summary = "the same border around the cast bars of your target and focus.",
    defaults = { border = { target = true, focus = true } },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "border", kind = "checkbox", label = "Cast Bar Border", perSubject = true },
        },
    },
    OnEnable = OnEnable,
    Apply = Apply,
})
