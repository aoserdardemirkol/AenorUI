local _, ns = ...

local CastBarLook = {}
ns.CastBarLook = CastBarLook

local CLASSIC_FILL = "Interface\\TargetingFrame\\UI-StatusBar"
local DIMMED = 0.7

CastBarLook.OUTSET = 6
--- Above the glow that trails the spark, which would wash the spell's name out.
CastBarLook.TEXT_LAYER = { "OVERLAY", 7 }
CastBarLook.TEXT_FONT = "GameFontHighlight"

local framedBoxes = setmetatable({}, { __mode = "k" })
local hasClassicFill = setmetatable({}, { __mode = "k" })
local blizzardLooks = setmetatable({}, { __mode = "k" })
local movedRegions = setmetatable({}, { __mode = "k" })

--- Draws the chat windows' border around bar, outset past its edges. The border is anchored only once: later on the
--- game may keep the place of a target's cast bar secret.
function CastBarLook.DrawBox(bar, shown, outset)
    local framed = framedBoxes[bar]
    if not framed then
        framed = ns.ChatRim.NewFramedBox(bar)
        framed.box:SetPoint("TOPLEFT", bar, "TOPLEFT", -outset, outset)
        framed.box:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", outset, -outset)
        framedBoxes[bar] = framed
    end
    framed:SetShown(shown)
end

local function LookOf(region)
    local points = {}
    for index = 1, region:GetNumPoints() do points[index] = { region:GetPoint(index) } end
    return {
        points = points, layer = { region:GetDrawLayer() },
        font = region.GetFontObject and region:GetFontObject(),
    }
end

local function SetLook(region, look)
    region:ClearAllPoints()
    for _, point in ipairs(look.points) do region:SetPoint(unpack(point)) end
    if look.font then region:SetFontObject(look.font) end
    if look.layer then region:SetDrawLayer(unpack(look.layer)) end
end

--- Gives a region of a bar the look { points, font, layer }, or its own again when look is nil. Its own is read the
--- first time, so call this at login even without a look: the game may keep the region's place secret later.
function CastBarLook.Place(region, look)
    if not region then return end
    blizzardLooks[region] = blizzardLooks[region] or LookOf(region)
    if look and not movedRegions[region] then
        SetLook(region, look)
        movedRegions[region] = true
    elseif not look and movedRegions[region] then
        SetLook(region, blizzardLooks[region])
        movedRegions[region] = nil
    end
end

--- Call after Blizzard has given the region a look of its own.
function CastBarLook.Forget(region)
    if not region then return end
    blizzardLooks[region], movedRegions[region] = nil, nil
end

function CastBarLook.SetClassicFill(bar, red, green, blue)
    bar:SetStatusBarTexture(CLASSIC_FILL)
    bar:SetStatusBarColor(red, green, blue)
end

local function IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

local function ClassicFillColor(barType)
    if IsSecret(barType) then return nil end
    local info = _G.CastingBarTypeInfo and _G.CastingBarTypeInfo[barType or "standard"]
    return info and info.classicFillColor
end

--- Blizzard's own classic fill, dark enough for the spell's name on top of it. The game can keep the kind of cast
--- secret from addons; the usual fill is then dimmed instead.
local function DrawClassicFill(castBar)
    local color = ClassicFillColor(castBar.barType)
    if not color then
        castBar:SetStatusBarColor(DIMMED, DIMMED, DIMMED)
    elseif castBar.barType ~= "empowered" then
        CastBarLook.SetClassicFill(castBar, color:GetRGB())
    end
end

local function RestoreFill(castBar)
    if IsSecret(castBar.barType) or not castBar.UpdateBarFillTexture then
        castBar:SetStatusBarColor(1, 1, 1)
    else
        castBar:UpdateBarFillTexture(false)
    end
end

--- Keeps the classic fill on when Blizzard draws its own with each cast.
function CastBarLook.FollowFill(castBar)
    if not castBar.UpdateBarFillTexture then return end
    hooksecurefunc(castBar, "UpdateBarFillTexture", ns.Safe(function(self)
        if hasClassicFill[self] then DrawClassicFill(self) end
    end))
end

--- Draws a cast bar's border and classic fill in place of Blizzard's art, or brings that back.
function CastBarLook.Draw(castBar, shown)
    local blizzardAlpha = shown and 0 or 1
    if castBar.Border then castBar.Border:SetAlpha(blizzardAlpha) end
    if castBar.TextBorder then castBar.TextBorder:SetAlpha(blizzardAlpha) end
    CastBarLook.DrawBox(castBar, shown, CastBarLook.OUTSET)
    local hadClassicFill = hasClassicFill[castBar]
    hasClassicFill[castBar] = shown
    if shown then
        DrawClassicFill(castBar)
    elseif hadClassicFill then
        RestoreFill(castBar)
    end
end
