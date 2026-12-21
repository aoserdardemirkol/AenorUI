local _, ns = ...

local FRAME_ATLAS, MASK_ATLAS = "UI-HUD-ActionBar-IconFrame", "UI-HUD-ActionBar-IconFrame-Mask"
--- The frame's line stops short of the art's right and bottom edges, so at 32 units the line fits a 30-unit icon.
local FRAME_WIDTH, FRAME_HEIGHT = 46 * 32 / 45, 32
local FRAME_LEFT = -0.5
local MASK_SIZE = 48

local module
local artByButton = setmetatable({}, { __mode = "k" })

--- The frame is drawn below the coloured debuff border, which keeps showing the debuff's type.
local function NewArt(button)
    local frame = button:CreateTexture(nil, "ARTWORK")
    frame:SetAtlas(FRAME_ATLAS, false)
    frame:SetSize(FRAME_WIDTH, FRAME_HEIGHT)
    frame:SetPoint("TOPLEFT", button.Icon, "TOPLEFT", FRAME_LEFT, 0)
    local mask = button:CreateMaskTexture()
    mask:SetAtlas(MASK_ATLAS, false)
    mask:SetSize(MASK_SIZE, MASK_SIZE)
    mask:SetPoint("CENTER", button.Icon, "CENTER")
    return { frame = frame, mask = mask, shown = false }
end

local function DrawButton(button, shown)
    local art = artByButton[button]
    if not art then
        if not shown then return end
        art = NewArt(button)
        artByButton[button] = art
    end
    art.frame:SetShown(shown)
    if art.shown == shown then return end
    art.shown = shown
    if shown then
        button.Icon:AddMaskTexture(art.mask)
    else
        button.Icon:RemoveMaskTexture(art.mask)
    end
end

--- Skips the places kept for private auras, whose icons the game draws itself.
local function DrawButtons(auraFrame, shown)
    for _, button in ipairs(auraFrame and auraFrame.auraFrames or {}) do
        if button.DebuffBorder then DrawButton(button, shown) end
    end
end

local function DrawConsolidatedBuffs(shown)
    local consolidated = _G.BuffFrame and _G.BuffFrame.ConsolidatedBuffs
    if not consolidated then return end
    DrawButton(consolidated, shown)
    DrawButtons(consolidated.Tooltip and consolidated.Tooltip.Auras, shown)
end

local function Apply()
    local framesBuffs = module.settings:Get("border", "buffs")
    DrawButtons(_G.BuffFrame, framesBuffs)
    DrawConsolidatedBuffs(framesBuffs)
    DrawButtons(_G.DebuffFrame, module.settings:Get("border", "debuffs"))
end

local function SubjectOf(systemFrame)
    if systemFrame == _G.BuffFrame then return "buffs" end
    if systemFrame == _G.DebuffFrame then return "debuffs" end
end

module = ns.Modules.Register({
    key = "buffs",
    title = "Buffs and Debuffs",
    order = 60,
    summary = "the action buttons' border around your buffs and debuffs.",
    defaults = { border = { buffs = true, debuffs = true } },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "border", kind = "checkbox", label = "Display Border", perSubject = true },
        },
    },
    Apply = Apply,
})
