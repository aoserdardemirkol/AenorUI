local _, ns = ...

local ChatRim = {}
ns.ChatRim = ChatRim

local FALLBACK_ATLAS = "UI-HUD-ActionBar-Frame"
local TILED_SLICE_MODE = 1
local TEXELS_PER_UNIT = 2
local CORNER_SIZE = 10
local LINE_FROM_LEFT_OR_TOP, LINE_FROM_RIGHT_OR_BOTTOM = 3.5, 4.5
local FILL_INSET, FILL_CORNER_STEP = 4, 2.5
local SHOWN_COLOR = { r = 0x13, g = 0x11, b = 0x0F }
local MIDDLE_LETS_THROUGH = 0x67 / 0xFF
local LAYER, FILL_SUBLEVEL, BORDER_SUBLEVEL, CORNER_SKY_SUBLEVEL = "BACKGROUND", -8, -7, -6
--- Just inside the line, so a colour over the border's dark middle leaves the whole line showing.
local CORNER_SKY_INSET = LINE_FROM_RIGHT_OR_BOTTOM + 0.5

ChatRim.SHARED_LINE_OVERLAP = LINE_FROM_LEFT_OR_TOP + LINE_FROM_RIGHT_OR_BOTTOM
--- How far in from a box's right and bottom edges its line is drawn.
ChatRim.LINE_FROM_RIGHT_OR_BOTTOM = LINE_FROM_RIGHT_OR_BOTTOM

--- The main action bar's border sliced as Blizzard slices it, but with corners only as big as the bevel, line and
--- shadow, so every box at least two corners across has whole corners of one size.
local function MainBarBorderLook()
    local look = ns.Textures.ReadLook(ns.MainBarStyle.BorderArt()) or { atlas = FALLBACK_ATLAS }
    local cornerTexels = CORNER_SIZE * TEXELS_PER_UNIT
    look.sliceMargins = { cornerTexels, cornerTexels, cornerTexels, cornerTexels }
    look.sliceMode = look.sliceMode or TILED_SLICE_MODE
    return look
end

--- The colour that shows SHOWN_COLOR through the see-through dark middle of the border drawn over it.
local function FillColor()
    local function Channel(value) return math.min(1, value / 255 / MIDDLE_LETS_THROUGH) end
    return Channel(SHOWN_COLOR.r), Channel(SHOWN_COLOR.g), Channel(SHOWN_COLOR.b)
end

local FramedBox = {}
FramedBox.__index = FramedBox

local function NewFillPart(host, box, sideInset, topInset)
    local part = host:CreateTexture(nil, LAYER, nil, FILL_SUBLEVEL)
    part:SetColorTexture(FillColor())
    part:SetPoint("TOPLEFT", box, "TOPLEFT", sideInset, -topInset)
    part:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -sideInset, topInset)
    return part
end

--- The inside of a box from inset in, as overlapping rectangles that step in at the bevelled corners instead of
--- reaching past them: each is { inset from the left and right, inset from the top and bottom }.
local function InsideParts(inset)
    local nearest, middle, furthest = inset, inset + FILL_CORNER_STEP, inset + 2 * FILL_CORNER_STEP
    return { { nearest, furthest }, { middle, middle }, { furthest, nearest } }
end

--- Everything inside the border's line.
local function NewFill(host, box)
    local fill = {}
    for _, insets in ipairs(InsideParts(FILL_INSET)) do
        fill[#fill + 1] = NewFillPart(host, box, insets[1], insets[2])
    end
    return fill
end

--- A box drawn with the main action bar's border, the way Blizzard draws it around the bar, and filled with one
--- colour. Both are drawn on host beneath everything it draws, since the border's see-through dark middle would dim
--- whatever it covered; anchor box to place them.
function ChatRim.NewFramedBox(host)
    local box = host:CreateTexture(nil, LAYER, nil, BORDER_SUBLEVEL)
    return setmetatable({ host = host, box = box, fill = NewFill(host, box) }, FramedBox)
end

local QUARTER_SIGNS = {
    TOPLEFT = { 1, -1 }, TOPRIGHT = { -1, -1 }, BOTTOMLEFT = { 1, 1 }, BOTTOMRIGHT = { -1, 1 },
}
local OPPOSITE_CORNERS = {
    TOPLEFT = "BOTTOMRIGHT", TOPRIGHT = "BOTTOMLEFT", BOTTOMLEFT = "TOPRIGHT", BOTTOMRIGHT = "TOPLEFT",
}
local SPOT_ACROSS = 0.01

local function CornerSkyShown(framedBox)
    return framedBox.shown == true and framedBox.cornerSkyAtlas ~= nil
end

--- The inside of the line in quarters, one per corner, each in the overlapping parts that step in at the bevel.
local function CornerSkyParts(framedBox)
    if framedBox.cornerSky then return framedBox.cornerSky end
    framedBox.cornerSky = {}
    for _, insets in ipairs(InsideParts(CORNER_SKY_INSET)) do
        for corner, signs in pairs(QUARTER_SIGNS) do
            local part = framedBox.host:CreateTexture(nil, LAYER, nil, CORNER_SKY_SUBLEVEL)
            part:SetPoint(corner, framedBox.box, corner, signs[1] * insets[1], signs[2] * insets[2])
            part:SetPoint(OPPOSITE_CORNERS[corner], framedBox.box, "CENTER")
            framedBox.cornerSky[#framedBox.cornerSky + 1] = { texture = part, signs = signs }
        end
    end
    return framedBox.cornerSky
end

--- Fills each quarter of the inside of the line, in front of the border's dark middle, with the colour of an atlas
--- at one spot: spotOut of its width and height from its middle toward that quarter's corner. A round picture drawn
--- over the box then seems to go on into the corners. A nil atlas brings the plain fill back.
function FramedBox:SetCornerSky(atlas, spotOut)
    self.cornerSkyAtlas = atlas
    if atlas then
        for _, part in ipairs(CornerSkyParts(self)) do
            local spotX, spotY = 0.5 + part.signs[1] * -spotOut, 0.5 + part.signs[2] * spotOut
            local drawn = ns.Textures.SetAtlasPart(part.texture, atlas, spotX, spotX + SPOT_ACROSS, spotY,
                spotY + SPOT_ACROSS)
            if not drawn then self.cornerSkyAtlas = nil end
        end
    end
    for _, part in ipairs(self.cornerSky or {}) do part.texture:SetShown(CornerSkyShown(self)) end
end

function FramedBox:SetShown(shown)
    if shown then
        ns.Textures.ApplyLook(self.box, MainBarBorderLook())
        ns.MainBarStyle.ApplyTint(self.box)
    end
    self.shown = shown
    self.box:SetShown(shown)
    for _, part in ipairs(self.fill) do part:SetShown(shown) end
    for _, part in ipairs(self.cornerSky or {}) do part.texture:SetShown(CornerSkyShown(self)) end
end
