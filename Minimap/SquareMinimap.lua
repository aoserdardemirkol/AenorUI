local _, ns = ...

local SQUARE_MASK = "Interface\\ChatFrame\\ChatFrameBackground"
local ROUND_MASK = "ui-hud-minimap-frame-generic-mask"
local RIM_OUTSET = 6
local SETTLE_DELAY = 0.5
local ROUND_ART_NAMES = {
    "MinimapBorder", "MinimapCompassTexture", "MinimapNorthTag", "MinimapCompassTextureUnderlay",
}

--- Measured on Forever's day and night skies: how far from the round sky's middle toward each corner, as a fraction
--- of its width, its sky is plain, inside its soft edge and clear of the moon, the stars and the sun's rays.
local PLAIN_SKY_TOWARD_CORNERS = 0.31
local DIAL_SIZE_IN_FOREVER_ART = 42
--- How big Blizzard's XML draws each picture of the group finder's eye, centred on the eye's frame and bigger than it.
local EYE_PICTURE_SIZE_IN_BLIZZARD_XML = 44
local EYE_GAP_TO_LINE = 2
--- Blizzard puts the eye one level beneath its button whenever the button shows.
local EYE_LEVELS_BENEATH_BUTTON = 1
local COMPARTMENT_GAP_TO_CALENDAR = 2

local module
local rim
local dialRim
local eyeRim
local eyeScaleBeforeOurs
local squareShown = false
local shapeBeforeOurs
local blizzardDialRing
local toldAboutRotation = false
local compartmentParent
local blizzardPoints = setmetatable({}, { __mode = "k" })

local function ShapeWithoutOurs()
    return shapeBeforeOurs and shapeBeforeOurs() or "ROUND"
end

--- Answers GetMinimapShape, which addons ask to place their buttons on the minimap's edge.
local function OurShape()
    if squareShown then return "SQUARE" end
    return ShapeWithoutOurs()
end

--- Puts our answer in front of the one addons get now. Not while that one is another addon's square, which would then
--- seem to stay on after it is turned off.
local function InstallShape()
    if GetMinimapShape == OurShape then return end
    shapeBeforeOurs = GetMinimapShape
    GetMinimapShape = OurShape
end

--- True when another addon, such as OneForAll with its Square minimap option, already made the minimap square.
local function SquaredByAnotherAddOn()
    if GetMinimapShape == OurShape then return ShapeWithoutOurs() == "SQUARE" end
    return type(GetMinimapShape) == "function" and GetMinimapShape() == "SQUARE"
end

--- The round border, compass and north tag. Blizzard shows them again whenever it sets the minimap up, so they are
--- made see-through rather than hidden.
local function RoundArt()
    local art = {}
    for _, name in ipairs(ROUND_ART_NAMES) do
        local texture = _G[name]
        if type(texture) == "table" and texture.SetAlpha then art[#art + 1] = texture end
    end
    return art
end

--- A frame of our own a little bigger than the map, beside it rather than inside it, so it stays out of Blizzard's
--- minimap.
local function NewRimCover()
    local cover = CreateFrame("Frame", nil, Minimap:GetParent())
    cover:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -RIM_OUTSET, RIM_OUTSET)
    cover:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMRIGHT", RIM_OUTSET, -RIM_OUTSET)
    cover:EnableMouse(false)
    return cover
end

--- The action bars' border around the map, the way the chat windows are framed.
local function Rim()
    if rim then return rim end
    local cover = NewRimCover()
    rim = ns.ChatRim.NewFramedBox(cover)
    rim.cover = cover
    rim.box:SetAllPoints(cover)
    return rim
end

--- Draws the rim just beneath the map, which covers the border's see-through middle.
local function DrawRim(shown)
    local framed = shown and Rim() or rim
    if not framed then return end
    if shown then
        framed.cover:SetFrameStrata(Minimap:GetFrameStrata())
        framed.cover:SetFrameLevel(math.max(0, Minimap:GetFrameLevel() - 1))
    end
    framed:SetShown(shown)
end

--- Forever's day and night moon, which Blizzard places on the round ring.
local function Dial()
    return MinimapCluster and MinimapCluster.DielFrame
end

--- The group finder's eye, while Edit Mode keeps it in its default place on the round ring; nil once it is moved.
local function QueueEyeOnRing()
    local eye = _G.QueueStatusButton
    if eye and type(eye.IsInDefaultPosition) == "function" and eye:IsInDefaultPosition() then return eye end
end

local function IsOnCorner(frame, corner)
    if frame:GetNumPoints() ~= 1 then return false end
    local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
    return point == "CENTER" and relativeTo == Minimap and relativePoint == corner
        and ns.Readable(x) == 0 and ns.Readable(y) == 0
end

local function PointsOf(frame)
    local points = {}
    for index = 1, frame:GetNumPoints() do points[index] = { frame:GetPoint(index) } end
    return points
end

--- An Edit Mode system's own SetPoint and ClearAllPoints also write to Edit Mode, which an addon would taint; Blizzard
--- keeps the plain ones as SetPointBase and ClearAllPointsBase.
local function ReplacePoints(frame, points)
    local clearAllPoints = frame.ClearAllPointsBase or frame.ClearAllPoints
    local setPoint = frame.SetPointBase or frame.SetPoint
    clearAllPoints(frame)
    for _, point in ipairs(points) do setPoint(frame, unpack(point)) end
end

--- Centres frame on one of the square's corners, keeping where Blizzard last put it to bring it back.
local function MoveToCorner(frame, corner)
    if IsOnCorner(frame, corner) then return end
    blizzardPoints[frame] = PointsOf(frame)
    ReplacePoints(frame, { { "CENTER", Minimap, corner } })
end

local function PutBack(frame, corner)
    local points = blizzardPoints[frame]
    blizzardPoints[frame] = nil
    if not (points and IsOnCorner(frame, corner)) then return end
    ReplacePoints(frame, points)
end

local function PlaceOnCorner(frame, corner, onSquare)
    if not frame then return end
    if onSquare then MoveToCorner(frame, corner) else PutBack(frame, corner) end
end

--- Blizzard's round bronze ring around the moon: the dial's one texture besides its moon or sun picture. Found before
--- the dial gets textures of our own.
local function BlizzardDialRing(dial)
    if blizzardDialRing then return blizzardDialRing end
    for _, region in ipairs({ dial:GetRegions() }) do
        if region ~= dial.Background and region:GetObjectType() == "Texture" then
            blizzardDialRing = region
            return region
        end
    end
end

--- The action bars' border around the moon, square like the map's, drawn on the dial.
local function DialRim(dial)
    if dialRim then return dialRim end
    dialRim = ns.ChatRim.NewFramedBox(dial)
    dialRim.box:SetAllPoints(dial)
    return dialRim
end

--- Swaps the moon's round ring for the square border, its corners in the colour of the sky near them so the round
--- sky seems to fill the square, or brings the ring back.
local function FrameDial(dial, framed)
    local blizzardRing = BlizzardDialRing(dial)
    if blizzardRing then blizzardRing:SetAlpha(framed and 0 or 1) end
    local rimOfDial = framed and DialRim(dial) or dialRim
    if not rimOfDial then return end
    rimOfDial:SetShown(framed)
    local roundSky = dial.Background
    local skyAtlas = framed and roundSky and roundSky:GetAtlas() or nil
    rimOfDial:SetCornerSky(skyAtlas, PLAIN_SKY_TOWARD_CORNERS)
end

--- A frame of our own on the eye's button, so it shows and hides with it, set beneath the eye so the eye stays on top.
local function NewEyeCover(button, eye)
    local cover = CreateFrame("Frame", nil, button)
    cover:SetPoint("CENTER", eye)
    cover:EnableMouse(false)
    return cover
end

--- The action bars' border around the eye, square like the map's.
local function EyeRim(button, eye)
    if eyeRim then return eyeRim end
    local cover = NewEyeCover(button, eye)
    eyeRim = ns.ChatRim.NewFramedBox(cover)
    eyeRim.cover = cover
    eyeRim.box:SetAllPoints(cover)
    return eyeRim
end

--- How big the moon's box is on screen, in frame's units.
local function DialBoxSize(frame)
    local dial = Dial()
    local width = dial and ns.Readable(dial:GetWidth())
    if not width then return DIAL_SIZE_IN_FOREVER_ART end
    return width * dial:GetEffectiveScale() / frame:GetEffectiveScale()
end

--- Makes the box as big as the moon's and shrinks the eye, its round rim too, to sit a small gap inside the box's line.
--- The box shares the eye's parent, so the eye's scale is just how much of its picture fits inside.
local function PlaceEyeRim(framed, button, eye)
    local cover = framed.cover
    local size = DialBoxSize(cover)
    cover:SetSize(size, size)
    cover:SetFrameLevel(math.max(0, button:GetFrameLevel() - EYE_LEVELS_BENEATH_BUTTON - 1))
    if eyeScaleBeforeOurs == nil then eyeScaleBeforeOurs = eye:GetScale() end
    local inside = size - ns.ChatRim.SHARED_LINE_OVERLAP - 2 * EYE_GAP_TO_LINE
    eye:SetScale(inside / EYE_PICTURE_SIZE_IN_BLIZZARD_XML)
end

--- Puts the group finder's whole eye in the square border, or takes the border away and gives the eye back its size.
local function FrameQueueEye(framed)
    local button = _G.QueueStatusButton
    local eye = button and button.Eye
    if not eye then return end
    local rimOfEye = framed and EyeRim(button, eye) or eyeRim
    if not rimOfEye then return end
    if framed then
        PlaceEyeRim(rimOfEye, button, eye)
    elseif eyeScaleBeforeOurs then
        eye:SetScale(eyeScaleBeforeOurs)
        eyeScaleBeforeOurs = nil
    end
    rimOfEye.cover:SetShown(framed)
    rimOfEye:SetShown(framed)
end

--- The moon on the square's top right corner and the group finder's eye on its bottom left corner, both in the
--- square's border, or both back on the round ring as Blizzard made them.
local function DrawRingButtons(onSquare)
    local dial = Dial()
    PlaceOnCorner(dial, "TOPRIGHT", onSquare)
    if dial then FrameDial(dial, onSquare) end
    PlaceOnCorner(QueueEyeOnRing() or (not onSquare and _G.QueueStatusButton), "BOTTOMLEFT", onSquare)
    FrameQueueEye(onSquare)
end

local function IsBesideCalendar(compartment, calendar)
    if compartment:GetNumPoints() ~= 1 then return false end
    local point, relativeTo, relativePoint, x, y = compartment:GetPoint(1)
    return point == "LEFT" and relativeTo == calendar and relativePoint == "RIGHT"
        and ns.Readable(x) == COMPARTMENT_GAP_TO_CALENDAR and ns.Readable(y) == 0
end

--- Beside the calendar the addon button is also the calendar's child: as MinimapCluster's own it would widen the
--- cluster, which moves the map.
local function DrawCompartment(onSquare)
    local compartment = _G.AddonCompartmentFrame
    local calendar = _G.GameTimeFrame
    if not (compartment and calendar) then return end
    local besideCalendar = IsBesideCalendar(compartment, calendar)
    if onSquare then
        if besideCalendar then return end
        blizzardPoints[compartment] = PointsOf(compartment)
        if compartment:GetParent() ~= calendar then
            compartmentParent = compartment:GetParent()
            compartment:SetParent(calendar)
        end
        ReplacePoints(compartment, { { "LEFT", calendar, "RIGHT", COMPARTMENT_GAP_TO_CALENDAR, 0 } })
        return
    end
    if compartmentParent then
        compartment:SetParent(compartmentParent)
        compartmentParent = nil
    end
    local points = blizzardPoints[compartment]
    blizzardPoints[compartment] = nil
    if points and besideCalendar then ReplacePoints(compartment, points) end
end

--- LibDBIcon, which most addons place their minimap buttons with, asks for the shape only when it places one.
local function PlaceAddOnButtonsAgain()
    local libraries = _G.LibStub
    local buttons = type(libraries) == "table" and libraries("LibDBIcon-1.0", true)
    if not (buttons and buttons.objects and buttons.Refresh) then return end
    for name in pairs(buttons.objects) do pcall(buttons.Refresh, buttons, name) end
end

local function IsRotating()
    return C_CVar.GetCVarBool("rotateMinimap") == true
end

--- Says once why the minimap stays round: a turning map leaves the square's corners empty.
local function ExplainRoundWhileRotating()
    if toldAboutRotation then return end
    toldAboutRotation = true
    ns.Print("Square Minimap stays round while Rotate Minimap is on: a turning map can't fill a square's corners.")
end

local function WantsSquare()
    if not module.settings:Get("square") or SquaredByAnotherAddOn() then return false end
    if IsRotating() then
        ExplainRoundWhileRotating()
        return false
    end
    return true
end

local function Apply()
    local wasShown = squareShown
    squareShown = WantsSquare()
    local shapeChanged = squareShown ~= wasShown or (squareShown and GetMinimapShape ~= OurShape)
    if squareShown then
        InstallShape()
        Minimap:SetMaskTexture(SQUARE_MASK)
    elseif wasShown then
        Minimap:SetMaskTexture(ROUND_MASK)
    end
    if squareShown or wasShown then
        for _, texture in ipairs(RoundArt()) do texture:SetAlpha(squareShown and 0 or 1) end
        DrawRingButtons(squareShown)
        DrawCompartment(squareShown)
    end
    DrawRim(squareShown)
    if shapeChanged then PlaceAddOnButtonsAgain() end
end

local function Refresh()
    module:Refresh()
end

local function RefreshNowAndSoon()
    Refresh()
    module:RefreshSoon(SETTLE_DELAY)
end

--- On the next frame: Forever puts the moon back on the round ring only after it says the minimap's scale changed.
local function RefreshNextFrame()
    module:RefreshSoon()
end

--- OneForAll sets the minimap up again before it takes its own square's shape back, so once more on the next frame.
local function RefreshNowAndNextFrame()
    Refresh()
    RefreshNextFrame()
end

local function FollowCluster(method, handler)
    if type(MinimapCluster) == "table" and type(MinimapCluster[method]) == "function" then
        hooksecurefunc(MinimapCluster, method, ns.Safe(handler))
    end
end

--- Blizzard puts the round mask back whenever it sets the minimap up again, which it also does when Rotate Minimap is
--- switched, puts the group finder's eye back on the ring whenever it places it, moves the addon button whenever
--- Header Underneath is applied, and swaps the moon's sky between day and night, so the square follows right after.
local function OnEnable()
    FollowCluster("UpdateMinimapConfig", RefreshNowAndNextFrame)
    FollowCluster("SetHeaderUnderneath", Refresh)
    local dial = Dial()
    if dial and dial.Background then
        hooksecurefunc(dial.Background, "SetAtlas", ns.Safe(Refresh))
    end
    local eye = _G.QueueStatusButton
    if eye and type(eye.UpdateDefaultAnchor) == "function" then
        hooksecurefunc(eye, "UpdateDefaultAnchor", ns.Safe(Refresh))
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == MinimapCluster then return "minimap" end
end

module = ns.Modules.Register({
    key = "minimap",
    title = "Minimap",
    order = 40,
    summary = "a square minimap framed with the action bars' border.",
    defaults = { square = true },
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "square", kind = "checkbox", label = "Square Minimap" },
        },
    },
    events = { PLAYER_ENTERING_WORLD = RefreshNowAndSoon },
    callbacks = { ["Minimap.OnScaleUpdated"] = RefreshNextFrame },
    OnEnable = OnEnable,
    Apply = Apply,
})
