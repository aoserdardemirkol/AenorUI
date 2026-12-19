local _, ns = ...

local EliteLevelRule = ns.EliteLevelRule

local SETTLE_DELAY = 0.5
local PLAYER_BORDER_LAYER, PLAYER_BORDER_SUBLEVEL = "OVERLAY", 6

local ROUND_SHAPE = {
    onPlayer = { width = 100, height = 100, x = 0, y = 0 },
    onTarget = { x = 0, y = 1 },
}
local WINGED_SHAPE = {
    onPlayer = { width = 110, height = 91, x = -13, y = -5 },
    onTarget = { x = 11, y = -4 },
}

local BORDER_STYLES = {
    { key = "silver", label = "|cffaaaaaaSilver|r",
      atlas = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Silver", shape = ROUND_SHAPE },
    { key = "gold", label = "|cffccaa33Gold|r",
      atlas = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold", shape = ROUND_SHAPE },
    { key = "gold-winged", label = "|cffffdd66Gold, winged|r",
      atlas = "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged", shape = WINGED_SHAPE },
}
local STYLE_BY_KEY = {}
for _, style in ipairs(BORDER_STYLES) do STYLE_BY_KEY[style.key] = style end

local MODE_AUTO = "auto"
local MODE_CHOICES = { { MODE_AUTO, "Auto (by level)" } }
for _, style in ipairs(BORDER_STYLES) do MODE_CHOICES[#MODE_CHOICES + 1] = { style.key, style.label } end

local DEFAULTS = {
    mode = MODE_AUTO,
    hideBorders = false,
}

local module
local levelFromLevelUp

local function IsKnownMode(mode)
    return mode == MODE_AUTO or STYLE_BY_KEY[mode] ~= nil
end

--- A saved mode this version doesn't offer, such as a style since removed, goes back to Auto.
local function ResetUnknownMode(settings)
    if not IsKnownMode(settings.mode) then settings.mode = MODE_AUTO end
end

local function PlayerLevel()
    return math.max(levelFromLevelUp or 0, ns.Readable(UnitLevel("player")) or 1)
end

--- The border to show on the player frame, and on the target and focus frames while they show you; nil for none.
local function CurrentStyle()
    local settings = module.settings
    if settings:Get("hideBorders") then return nil end
    local mode = settings:Get("mode")
    if mode == MODE_AUTO then return STYLE_BY_KEY[EliteLevelRule.StyleForLevel(PlayerLevel())] end
    return STYLE_BY_KEY[mode]
end

local playerBorder

local function PlayerBorder()
    if playerBorder then return playerBorder end
    local container = PlayerFrame and PlayerFrame.PlayerFrameContainer
    if not container then return nil end
    playerBorder = container:CreateTexture(nil, PLAYER_BORDER_LAYER, nil, PLAYER_BORDER_SUBLEVEL)
    playerBorder:Hide()
    return playerBorder
end

local function IsInVehicle()
    return UnitHasVehiclePlayerFrameUI and ns.Readable(UnitHasVehiclePlayerFrameUI("player"))
end

--- Forever leaves the player's level number right-aligned, so single digits sit off-centre in their circle.
local function CentreLevelText()
    local levelText = _G.PlayerLevelText
    if not (levelText and levelText.SetJustifyH) then return end
    levelText:SetJustifyH("CENTER")
    local text = levelText:GetText()
    levelText:SetText("")
    levelText:SetText(text)
end

local function DrawPlayerBorder(style)
    local border = PlayerBorder()
    if not border then return end
    if not style or IsInVehicle() or not ns.Textures.SetAtlasMirrored(border, style.atlas) then
        border:Hide()
        return
    end
    local placement = style.shape.onPlayer
    border:SetSize(placement.width, placement.height)
    border:ClearAllPoints()
    border:SetPoint("TOPLEFT", PlayerFrame.PlayerFrameContainer, "TOPLEFT", placement.x, placement.y)
    border:Show()
    CentreLevelText()
end

local targetBorders = setmetatable({}, { __mode = "k" })

--- Our own texture on the target or focus frame, on the layer Blizzard's elite dragon uses, so Blizzard's
--- stays untouched.
local function TargetBorder(frame)
    if targetBorders[frame] then return targetBorders[frame] end
    local container = frame.TargetFrameContainer
    local blizzardDragon = container and container.BossPortraitFrameTexture
    if not blizzardDragon then return nil end
    local layer, sublevel = blizzardDragon:GetDrawLayer()
    local border = container:CreateTexture(nil, layer, nil, sublevel)
    border:Hide()
    targetBorders[frame] = border
    return border
end

local function ShowsPlayer(frame)
    local unit = frame.unit
    return unit ~= nil and ns.Readable(UnitIsUnit(unit, "player"))
end

local function DrawTargetBorder(frame)
    local border = TargetBorder(frame)
    if not border then return end
    local style = ShowsPlayer(frame) and CurrentStyle()
    if not style then
        border:Hide()
        return
    end
    border:SetAtlas(style.atlas, true)
    border:ClearAllPoints()
    border:SetPoint("TOPRIGHT", frame.TargetFrameContainer, "TOPRIGHT", style.shape.onTarget.x, style.shape.onTarget.y)
    border:Show()
end

local function TargetFrames()
    return { _G.TargetFrame, _G.FocusFrame }
end

local function Apply()
    DrawPlayerBorder(CurrentStyle())
    for _, frame in ipairs(TargetFrames()) do DrawTargetBorder(frame) end
end

local function Refresh()
    module:Refresh()
end

local function RefreshNowAndSoon()
    Refresh()
    module:RefreshSoon(SETTLE_DELAY)
end

local function OnLevelUp(level)
    level = ns.Readable(level)
    if type(level) == "number" then levelFromLevelUp = level end
    RefreshNowAndSoon()
end

local function OnEnable()
    if type(PlayerFrame_Update) == "function" then hooksecurefunc("PlayerFrame_Update", Refresh) end
    for _, frame in ipairs(TargetFrames()) do
        if type(frame.CheckClassification) == "function" then
            hooksecurefunc(frame, "CheckClassification", ns.Safe(DrawTargetBorder))
        end
    end
end

local function SubjectOf(systemFrame)
    if systemFrame == PlayerFrame then return "player" end
end

module = ns.Modules.Register({
    key = "elite",
    title = "Unit Frames",
    order = 20,
    summary = "a silver or gold dragon border on your player frame, picked by your level.",
    settingsPlace = "Edit Mode > Player Frame > Elite Border, and Hide Elite Borders.",
    defaults = DEFAULTS,
    UpgradeSettings = ResetUnknownMode,
    editMode = {
        SubjectOf = SubjectOf,
        rows = {
            { key = "mode", kind = "dropdown", label = "Elite Border", options = MODE_CHOICES },
            { key = "hideBorders", kind = "checkbox", label = "Hide Elite Borders" },
        },
    },
    events = {
        PLAYER_ENTERING_WORLD = RefreshNowAndSoon,
        PLAYER_LEVEL_UP = OnLevelUp,
    },
    playerEvents = {
        UNIT_ENTERED_VEHICLE = RefreshNowAndSoon,
        UNIT_EXITED_VEHICLE = RefreshNowAndSoon,
    },
    OnEnable = OnEnable,
    Apply = Apply,
})
