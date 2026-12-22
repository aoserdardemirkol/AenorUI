local _, ns = ...

--- How far Blizzard's border reaches past the micro menu and the bags.
local BORDER_OUTSET = 8
local FRAME_NAMES = { micro = "MicroMenuContainer", bags = "BagsBar" }

local module
local faders = {}

local function NewFader(frame)
    return ns.HoverFade.New(function()
        return ns.Readable(frame:IsMouseOver(BORDER_OUTSET, -BORDER_OUTSET, -BORDER_OUTSET, BORDER_OUTSET))
    end, function(alpha) frame:SetAlpha(alpha) end)
end

local function Apply()
    for subject, name in pairs(FRAME_NAMES) do
        local frame = _G[name]
        if frame then
            faders[subject] = faders[subject] or NewFader(frame)
            faders[subject]:SetOn(module.settings:Get("onHover", subject))
        end
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == nil then return nil end
    for subject, name in pairs(FRAME_NAMES) do
        if systemFrame == _G[name] then return subject end
    end
end

module = ns.Modules.Register({
    key = "menufade",
    title = "Micro Menu and Bags",
    order = 65,
    summary = "a micro menu and bags that can show only on hover.",
    defaults = { onHover = { micro = false, bags = false } },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "onHover", kind = "checkbox", label = "Show on Hover", perSubject = true },
        },
    },
    Apply = Apply,
})
