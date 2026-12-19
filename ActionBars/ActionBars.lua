local _, ns = ...

local Bars, BarArt, MainBarStyle = ns.Bars, ns.BarArt, ns.MainBarStyle

local SETTLE_DELAY = 0.1
local LOGIN_REDRAW_DELAYS = { 0.5, 2 }
local HIDE_BAR_ART_LABEL = HUD_EDIT_MODE_SETTING_ACTION_BAR_HIDE_BAR_ART or "Hide Bar Art"

local DEFAULTS = {
    hideBarArt = {
        MultiBarBottomLeft = false, MultiBarBottomRight = false, MultiBarRight = false, MultiBarLeft = false,
        MultiBar5 = false, MultiBar6 = false, MultiBar7 = false, StanceBar = true, PetActionBar = true,
    },
}

local module

local function ShowsArt(bar)
    return not module.settings:Get("hideBarArt", bar.key)
end

local function DrawAll()
    for _, bar in ipairs(Bars.ALL) do BarArt.Draw(bar, ShowsArt(bar)) end
end

local function Apply()
    MainBarStyle.Capture()
    DrawAll()
end

local function RefreshSoon()
    module:RefreshSoon(SETTLE_DELAY)
end

local layoutQueued = false
local function QueueLayout()
    if layoutQueued then return end
    layoutQueued = true
    C_Timer.After(0, function()
        layoutQueued = false
        ns.Call(DrawAll)
    end)
end

local hooked = setmetatable({}, { __mode = "k" })

local function HookOnce(object, install)
    if not object or hooked[object] then return end
    hooked[object] = true
    install(object)
end

local function FollowBarChanges(bar)
    HookOnce(Bars.Frame(bar), function(barFrame)
        barFrame:HookScript("OnSizeChanged", QueueLayout)
        barFrame:HookScript("OnShow", QueueLayout)
        if barFrame.UpdateGridLayout then hooksecurefunc(barFrame, "UpdateGridLayout", QueueLayout) end
    end)
    for index = 1, bar.buttonCount do
        HookOnce(Bars.Button(bar, index), function(button)
            button:HookScript("OnShow", QueueLayout)
            button:HookScript("OnHide", QueueLayout)
        end)
    end
end

local function FollowMainBarChanges()
    HookOnce(MainBarStyle.MainBar(), function(mainBar)
        mainBar:HookScript("OnSizeChanged", function() module:RefreshSoon() end)
    end)
end

local function OnEnteringWorld()
    for _, bar in ipairs(Bars.ALL) do FollowBarChanges(bar) end
    FollowMainBarChanges()
    for _, delay in ipairs(LOGIN_REDRAW_DELAYS) do module:RefreshSoon(delay) end
end

local function SubjectOf(systemFrame)
    local bar = Bars.Find(systemFrame:GetName() or "")
    return bar and bar.key
end

module = ns.Modules.Register({
    key = "actionBars",
    title = "Action Bars",
    order = 10,
    summary = "the main bar's art on your other action bars.",
    settingsPlace = "Edit Mode > Action Bars > Hide Bar Art.",
    defaults = DEFAULTS,
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "hideBarArt", perSubject = true, kind = "checkbox", label = HIDE_BAR_ART_LABEL },
        },
    },
    events = {
        PLAYER_ENTERING_WORLD = OnEnteringWorld,
        UI_SCALE_CHANGED = RefreshSoon,
        DISPLAY_SIZE_CHANGED = RefreshSoon,
        UPDATE_SHAPESHIFT_FORMS = QueueLayout,
        PET_BAR_UPDATE = QueueLayout,
        ACTIONBAR_SHOWGRID = QueueLayout,
        ACTIONBAR_HIDEGRID = QueueLayout,
    },
    Apply = Apply,
})
