local _, ns = ...

local HEADER_SIDE_OUTSET = 6
local FADE_SECONDS = 0.2

local module
local framedBoxes = setmetatable({}, { __mode = "k" })
local watcher
local listAlpha = 1

local function Tracker()
    return _G.ObjectiveTrackerFrame
end

--- The list's sections, such as Quests; Blizzard adds them once the player is in the world.
local function Sections()
    local tracker = Tracker()
    return tracker and tracker.modules or {}
end

local function FramedBoxOf(header)
    local framed = framedBoxes[header]
    if framed then return framed end
    framed = ns.ChatRim.NewFramedBox(header)
    framed.box:SetPoint("TOPLEFT", header, "TOPLEFT", -HEADER_SIDE_OUTSET, 0)
    framed.box:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", HEADER_SIDE_OUTSET, 0)
    framedBoxes[header] = framed
    return framed
end

--- Hidden rather than see-through, because Blizzard fades a section's header art in when the section appears.
local function DrawHeader(header, shown)
    if not (header and header.Background) then return end
    header.Background:SetShown(not shown)
    if shown or framedBoxes[header] then FramedBoxOf(header):SetShown(shown) end
end

local function BackgroundOpacity()
    local manager = _G.ObjectiveTrackerManager
    local opacity = manager and manager.backgroundAlpha
    return type(opacity) == "number" and opacity or nil
end

local function DrawListAlpha()
    for _, section in ipairs(Sections()) do section:SetAlpha(listAlpha) end
    local background, opacity = Tracker().NineSlice, BackgroundOpacity()
    if background and opacity then background:SetAlpha(opacity * listAlpha) end
end

local function SetListAlpha(alpha)
    listAlpha = alpha
    DrawListAlpha()
end

local function IsInEditMode()
    local manager = _G.EditModeManagerFrame
    return manager ~= nil and manager:IsEditModeActive()
end

local function UsesGamepad()
    local input = _G.InputUtil
    return input ~= nil and input.IsGamepadUIEnabled ~= nil and input.IsGamepadUIEnabled()
end

--- NineSlice is Blizzard's background of the list, as tall as what the list holds; the tracker itself is taller.
local function WantsList()
    return IsInEditMode() or UsesGamepad() or Tracker().NineSlice:IsMouseOver()
end

local function FadeList(_, elapsed)
    local goal = WantsList() and 1 or 0
    if listAlpha == goal then return end
    local step = elapsed / FADE_SECONDS
    SetListAlpha(goal > listAlpha and math.min(goal, listAlpha + step) or math.max(goal, listAlpha - step))
end

local function FollowMouse(wanted)
    if wanted and not watcher then
        watcher = CreateFrame("Frame")
        watcher:SetScript("OnUpdate", ns.Safe(FadeList))
    end
    if watcher then watcher:SetShown(wanted) end
    SetListAlpha(wanted and listAlpha or 1)
end

local function Apply()
    local tracker = Tracker()
    if not tracker then return end
    local shown = module.settings:Get("border")
    DrawHeader(tracker.Header, shown)
    for _, section in ipairs(Sections()) do DrawHeader(section.Header, shown) end
    FollowMouse(module.settings:Get("onHover") and tracker.NineSlice ~= nil)
end

local function OnEnable()
    local tracker = Tracker()
    if tracker and type(tracker.SetBackgroundAlpha) == "function" then
        hooksecurefunc(tracker, "SetBackgroundAlpha", ns.Safe(DrawListAlpha))
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == Tracker() then return "objectives" end
end

module = ns.Modules.Register({
    key = "objectives",
    title = "Objectives",
    order = 55,
    summary = "a border around your objectives' headers, and a list that can show only on hover.",
    defaults = { border = true, onHover = false },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "border", kind = "checkbox", label = "Display Border" },
            { key = "onHover", kind = "checkbox", label = "Show List on Hover" },
        },
    },
    events = { PLAYER_ENTERING_WORLD = function() module:RefreshSoon() end },
    OnEnable = OnEnable,
    Apply = Apply,
})
