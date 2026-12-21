local _, ns = ...

local Geometry, Textures = ns.Geometry, ns.Textures

local MainBarStyle = {}
ns.MainBarStyle = MainBarStyle

local FALLBACK_BORDER_ATLAS = "ui-hud-actionbar-frame"

local FALLBACK_DIVIDER = {
    topAtlas = "UI-HUD-ActionBar-Frame-Divider-ThreeSlice-EdgeTop",
    bottomAtlas = "UI-HUD-ActionBar-Frame-Divider-ThreeSlice-EdgeBottom",
    centerAtlas = "!UI-HUD-ActionBar-Frame-Divider-ThreeSlice-Center",
    thickness = 12, topCapLength = 15, bottomCapLength = 15, gapOffset = 5,
}

local style = {
    borderLook = nil,
    borderInsets = { left = 6, right = 4, top = 6, bottom = 5 },
    artToButtonScale = 1,
    divider = nil,
    tint = { color = { 1, 1, 1, 1 }, desaturated = false },
}

function MainBarStyle.Current()
    return style
end

function MainBarStyle.Divider()
    return style.divider or FALLBACK_DIVIDER
end

function MainBarStyle.MainBar()
    return _G.MainActionBar
end

function MainBarStyle.BorderArt()
    local mainBar = MainBarStyle.MainBar()
    return mainBar and mainBar.BorderArt
end

function MainBarStyle.ReadTint()
    local borderArt = MainBarStyle.BorderArt()
    if not borderArt then return end
    style.tint.color = { borderArt:GetVertexColor() }
    style.tint.desaturated = borderArt.IsDesaturated and borderArt:IsDesaturated() or false
end

function MainBarStyle.ApplyTint(texture)
    texture:SetVertexColor(unpack(style.tint.color))
    if texture.SetDesaturated then texture:SetDesaturated(style.tint.desaturated) end
end

local function ReadBorder(borderArt)
    style.borderLook = Textures.ReadLook(borderArt) or style.borderLook
    if not style.borderLook and Textures.AtlasExists(FALLBACK_BORDER_ATLAS) then
        style.borderLook = { atlas = FALLBACK_BORDER_ATLAS }
    end
end

--- How far the main bar's border reaches past the bar, in the border art's own units. Read from its anchors, which
--- hold while the art or some of the bar's buttons are hidden.
local function ReadBorderInsets(borderArt)
    local firstButton = _G.ActionButton1
    if not (firstButton and borderArt) then return end
    local insets = {}
    for index = 1, borderArt:GetNumPoints() do
        local point, _, relativePoint, x, y = borderArt:GetPoint(index)
        if point == "TOPLEFT" and relativePoint == point then
            insets.left, insets.top = -x, y
        elseif point == "BOTTOMRIGHT" and relativePoint == point then
            insets.right, insets.bottom = x, -y
        end
    end
    if insets.left and insets.right then style.borderInsets = insets end
    style.artToButtonScale = Geometry.EffectiveScale(borderArt) / Geometry.EffectiveScale(firstButton)
end

local function IsDivider(child)
    local topAtlas = child.TopEdge and child.TopEdge.GetAtlas and child.TopEdge:GetAtlas()
    return topAtlas and topAtlas:find("Divider") and child.BottomEdge and child.Center
end

local function DividerGapOffset(divider)
    for index = 1, divider:GetNumPoints() do
        local point, _, relativePoint, x = divider:GetPoint(index)
        if point == "RIGHT" and relativePoint == "LEFT" then return x end
    end
    return FALLBACK_DIVIDER.gapOffset
end

local function ReadDivider(mainBar)
    for _, child in ipairs({ mainBar:GetChildren() }) do
        if IsDivider(child) then
            local thickness = child:GetWidth()
            if thickness and thickness > 0 then
                style.divider = {
                    topAtlas = child.TopEdge:GetAtlas(),
                    bottomAtlas = child.BottomEdge:GetAtlas(),
                    centerAtlas = child.Center:GetAtlas(),
                    thickness = thickness,
                    topCapLength = child.TopEdge:GetHeight(),
                    bottomCapLength = child.BottomEdge:GetHeight(),
                    gapOffset = DividerGapOffset(child),
                }
            end
            return
        end
    end
end

function MainBarStyle.Capture()
    local mainBar = MainBarStyle.MainBar()
    local borderArt = MainBarStyle.BorderArt()
    if borderArt then
        ReadBorder(borderArt)
        MainBarStyle.ReadTint()
    else
        ReadBorder(nil)
    end
    ReadBorderInsets(borderArt)
    if mainBar then ReadDivider(mainBar) end
end

--- Follows the main bar border's tint. Core doesn't know which features copy it, so every feature redraws.
local function FollowTint()
    local borderArt = MainBarStyle.BorderArt()
    if not borderArt then return end
    local onTint = ns.Safe(function()
        MainBarStyle.ReadTint()
        for _, module in ipairs(ns.Modules.All()) do module:RefreshSoon() end
    end)
    hooksecurefunc(borderArt, "SetVertexColor", onTint)
    if borderArt.SetDesaturated then hooksecurefunc(borderArt, "SetDesaturated", onTint) end
end

ns.Lifecycle.OnLogin(FollowTint)
