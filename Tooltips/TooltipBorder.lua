local _, ns = ...

local TOOLTIP_NAMES = { "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2" }

local module
local framedBoxes = setmetatable({}, { __mode = "k" })

local function FramedBoxOf(tooltip)
    local framed = framedBoxes[tooltip]
    if framed then return framed end
    framed = ns.ChatRim.NewFramedBox(tooltip)
    framed.box:SetAllPoints(tooltip)
    framedBoxes[tooltip] = framed
    return framed
end

--- See-through rather than hidden, because Blizzard lays the NineSlice out again for every tooltip.
local function Draw(tooltip, shown)
    if tooltip.NineSlice then tooltip.NineSlice:SetAlpha(shown and 0 or 1) end
    local framed = shown and FramedBoxOf(tooltip) or framedBoxes[tooltip]
    if framed then framed:SetShown(shown) end
end

local function Apply()
    local shown = module.settings:Get("border")
    for _, name in ipairs(TOOLTIP_NAMES) do
        local tooltip = _G[name]
        if tooltip then Draw(tooltip, shown) end
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == _G.GameTooltipDefaultContainer then return "tooltip" end
end

module = ns.Modules.Register({
    key = "tooltip",
    title = "Tooltip",
    order = 45,
    summary = "the chat windows' border around your tooltips.",
    settingsPlace = "Edit Mode > HUD Tooltip > Display Border.",
    defaults = { border = true },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "border", kind = "checkbox", label = "Display Border" },
        },
    },
    Apply = Apply,
})
