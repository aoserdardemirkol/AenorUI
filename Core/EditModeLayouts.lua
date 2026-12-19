local _, ns = ...

local EditModeLayouts = {}
ns.EditModeLayouts = EditModeLayouts

local LAYOUT_SETTLE_DELAY = 0.1
local REQUIRED_PARTS = {
    "EditModeManagerFrame.UpdateLayoutInfo", "EditModeManagerFrame.PrepareSystemsForSave", "Enum.EditModeLayoutType",
}
local MISSING_PART_ERROR = "the settings can't follow Edit Mode layouts, because this version of the game has no %s."

local manager
local knownKeys
local deletedKeys = {}
local switchCallbacks = {}
local saveCallbacks = {}

--- Calls callback each time another layout's settings come into use, before the features are drawn again.
function EditModeLayouts.OnSwitch(callback)
    switchCallbacks[#switchCallbacks + 1] = callback
end

--- Calls callback(createdKey, copiesLayoutInUse) each time Blizzard saves its layouts, before anything acts on the
--- save. createdKey names the layout the save creates, if any; copiesLayoutInUse is true when that one copies the
--- layout in use.
function EditModeLayouts.OnSave(callback)
    saveCallbacks[#saveCallbacks + 1] = callback
end

--- The first part of the game that following Edit Mode layouts needs and this version lacks; nil when it has them all.
function EditModeLayouts.MissingPart()
    return ns.FirstMissing(REQUIRED_PARTS)
end

local function CharacterName()
    return UnitName("player") .. "-" .. GetRealmName()
end

local function KeyOf(layout, index)
    local layoutTypes = Enum.EditModeLayoutType
    if layout.layoutType == layoutTypes.Preset then return "preset:" .. tostring(layout.layoutName or index) end
    if layout.layoutType == layoutTypes.Character then
        return "character:" .. CharacterName() .. ":" .. tostring(layout.layoutName)
    end
    return "account:" .. tostring(layout.layoutName)
end

local function Layouts()
    return manager.layoutInfo and manager.layoutInfo.layouts or {}
end

local function ActiveLayout()
    local info = manager.layoutInfo
    local index = info and info.activeLayout
    local layout = index and info.layouts and info.layouts[index]
    if layout then return layout, index end
end

local function CurrentKeys()
    local keys = {}
    for index, layout in ipairs(Layouts()) do keys[KeyOf(layout, index)] = true end
    return keys
end

--- True while a preset is in use. Blizzard never saves into a preset: Save asks for a new layout instead.
function EditModeLayouts.IsPresetActive()
    local layout = manager and ActiveLayout()
    return layout ~= nil and layout.layoutType == Enum.EditModeLayoutType.Preset
end

local function ForgetDeletedLayouts()
    for layoutKey in pairs(deletedKeys) do
        if ns.Store.ForgetLayout(layoutKey) then deletedKeys[layoutKey] = nil end
    end
end

--- Features draw on frames Blizzard may still be moving for a moment after it applies a layout, so each draws once more
--- when they have settled, whether or not the layout changed.
local function RedrawOnceSettled()
    for _, module in ipairs(ns.Modules.All()) do module:RefreshSoon(LAYOUT_SETTLE_DELAY) end
end

local function FollowActiveLayout()
    knownKeys = CurrentKeys()
    local layout, index = ActiveLayout()
    if not layout then return end
    local switched = ns.Store.UseLayout(KeyOf(layout, index))
    ForgetDeletedLayouts()
    RedrawOnceSettled()
    if not switched then return end
    for _, callback in ipairs(switchCallbacks) do ns.Call(callback) end
    for _, module in ipairs(ns.Modules.All()) do module:Refresh() end
end

local function KeysOnlyIn(keys, other)
    local only = {}
    for key in pairs(keys) do
        if not other[key] then only[#only + 1] = key end
    end
    return only
end

--- Blizzard saves its layouts right after it creates, renames or deletes one, so the list against the one seen last
--- tells which it was. A deleted layout's settings go once it is no longer in use. Returns the key of a created layout.
local function TrackListChange()
    local previous = knownKeys
    knownKeys = CurrentKeys()
    if not previous then return end
    local removed, added = KeysOnlyIn(previous, knownKeys), KeysOnlyIn(knownKeys, previous)
    if #removed == 1 and #added == 1 then
        ns.Store.RenameLayout(removed[1], added[1])
    elseif #removed == 1 and #added == 0 then
        deletedKeys[removed[1]] = true
        ForgetDeletedLayouts()
    elseif #removed == 0 and #added == 1 then
        return added[1]
    end
end

--- Blizzard's New Layout dialog stays shown until the layout it asked for is made; an imported layout copies none.
local function CopiedLayoutKey()
    local layoutDialog = _G.EditModeLayoutDialog
    local layout = layoutDialog and layoutDialog:IsShown() and layoutDialog:GetLayoutInfo()
    if layout then return KeyOf(layout) end
end

local function OnLayoutsSave()
    local createdKey = TrackListChange()
    local copiesLayoutInUse = false
    if createdKey then
        local sourceKey = CopiedLayoutKey()
        copiesLayoutInUse = sourceKey == ns.Store.LayoutInUse()
        ns.Store.CreateLayout(createdKey, sourceKey)
    end
    for _, callback in ipairs(saveCallbacks) do ns.Call(callback, createdKey, copiesLayoutInUse) end
end

--- Every layout Blizzard applies passes through UpdateLayoutInfo, including a switch on a specialization change, which
--- Blizzard handles without EDIT_MODE_LAYOUTS_UPDATED. Saves are caught as they start: the listeners of
--- EditMode.SavedLayouts run in no fixed order, and Blizzard's may switch layouts or leave Edit Mode before
--- the addon's.
local function Install()
    local missing = EditModeLayouts.MissingPart()
    if missing then
        ns.ReportError(MISSING_PART_ERROR:format(missing))
        return
    end
    manager = _G.EditModeManagerFrame
    hooksecurefunc(manager, "UpdateLayoutInfo", ns.Safe(FollowActiveLayout))
    hooksecurefunc(manager, "PrepareSystemsForSave", ns.Safe(OnLayoutsSave))
    FollowActiveLayout()
end

ns.Lifecycle.OnLogin(Install)
