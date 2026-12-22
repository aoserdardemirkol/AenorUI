local _, ns = ...

local HEADER_SIDE_OUTSET = 6

local module
local framedBoxes = setmetatable({}, { __mode = "k" })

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

local function DrawList(alpha)
    for _, section in ipairs(Sections()) do section:SetAlpha(alpha) end
    local background, opacity = Tracker().NineSlice, BackgroundOpacity()
    if background and opacity then background:SetAlpha(opacity * alpha) end
end

--- NineSlice is Blizzard's background of the list, as tall as what the list holds; the tracker itself is taller.
local function IsListPointedAt()
    return ns.Readable(Tracker().NineSlice:IsMouseOver())
end

local listFader = ns.HoverFade.New(IsListPointedAt, DrawList)

local function Apply()
    local tracker = Tracker()
    if not tracker then return end
    local shown = module.settings:Get("border")
    DrawHeader(tracker.Header, shown)
    for _, section in ipairs(Sections()) do DrawHeader(section.Header, shown) end
    listFader:SetOn(module.settings:Get("onHover") and tracker.NineSlice ~= nil)
end

local function OnEnable()
    local tracker = Tracker()
    if tracker and type(tracker.SetBackgroundAlpha) == "function" then
        hooksecurefunc(tracker, "SetBackgroundAlpha", ns.Safe(function() listFader:Redraw() end))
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
