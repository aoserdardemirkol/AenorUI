local _, ns = ...

local Store = {}
ns.Store = Store

local SAVED_AT_KEY = "_savedAt"
local UNASSIGNED_LAYOUT = "unassigned"

local data
local sections = {}

local function LayoutValues(layoutKey)
    return data and data.layouts[layoutKey or data.activeLayout]
end

--- Dates the settings: of the two saved copies, the one changed last wins. Only the player's own changes count; the
--- switch to the layout Edit Mode uses happens at every login, and dating it would let an untouched copy win.
local function MarkChanged()
    data[SAVED_AT_KEY] = time()
end

local Section = {}
Section.__index = Section

local function ValueAt(values, key, subKey)
    if not values then return nil end
    local value = values[key]
    if subKey == nil then return value end
    if type(value) ~= "table" then return nil end
    return value[subKey]
end

local function StoreValueAt(values, value, key, subKey)
    if subKey == nil then
        values[key] = value
        return
    end
    if type(values[key]) ~= "table" then values[key] = {} end
    values[key][subKey] = value
end

--- The value to draw now: one previewed in Edit Mode and not saved yet wins over the saved one. subKey reads an
--- entry of a setting that is a table, such as one bar's.
function Section:Get(key, subKey)
    local draft = ValueAt(self.drafts, key, subKey)
    if draft ~= nil then return draft end
    return self:GetSaved(key, subKey)
end

--- The value saved for the Edit Mode layout in use.
function Section:GetSaved(key, subKey)
    local values = LayoutValues()
    return ValueAt(values and values[self.key], key, subKey)
end

--- Previews value without saving it; nil goes back to the saved value.
function Section:SetDraft(value, key, subKey)
    StoreValueAt(self.drafts, value, key, subKey)
end

--- Saves value for the Edit Mode layout layoutKey, else for the layout in use, and ends its preview.
function Section:Save(value, key, subKey, layoutKey)
    self:SetDraft(nil, key, subKey)
    StoreValueAt(LayoutValues(layoutKey)[self.key], value, key, subKey)
    MarkChanged()
end

--- Declares a settings section and returns it. Each Edit Mode layout keeps its own copy of the section. On load,
--- upgrade(settings) first converts what an older version saved; then settings defaults lacks, or holds in another
--- type, are dropped, and missing ones are filled in from defaults.
function Store.DefineSection(key, defaults, upgrade)
    local section = setmetatable({ key = key, defaults = defaults, upgrade = upgrade, drafts = {} }, Section)
    sections[key] = section
    return section
end

local function CopyDefaults(defaults, target)
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then target[key] = {} end
            CopyDefaults(value, target[key])
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

local function DropUnknownOrMistyped(settings, defaults)
    for key, value in pairs(settings) do
        if type(value) ~= type(defaults[key]) then settings[key] = nil end
    end
end

local function NormalizeSections(values)
    for key, section in pairs(sections) do
        if type(values[key]) ~= "table" then values[key] = {} end
        local settings = values[key]
        if section.upgrade then ns.Call(section.upgrade, settings) end
        DropUnknownOrMistyped(settings, section.defaults)
        CopyDefaults(section.defaults, settings)
    end
end

local function NormalizeLayouts(root)
    if type(root.layouts) ~= "table" then root.layouts = {} end
    for layoutKey, values in pairs(root.layouts) do
        if type(values) ~= "table" then root.layouts[layoutKey] = nil end
    end
    if type(root.activeLayout) ~= "string" or not root.layouts[root.activeLayout] then
        root.activeLayout = UNASSIGNED_LAYOUT
        root.layouts[UNASSIGNED_LAYOUT] = root.layouts[UNASSIGNED_LAYOUT] or {}
    end
    for _, values in pairs(root.layouts) do NormalizeSections(values) end
end

local function Normalize(root)
    NormalizeLayouts(root)
    return root
end

--- The key of the Edit Mode layout whose settings are in use.
function Store.LayoutInUse()
    return data.activeLayout
end

local function CopyLayout(layoutKey, copyFromKey)
    data.layouts[layoutKey] = CopyTable(data.layouts[copyFromKey] or LayoutValues())
end

--- Gives a new Edit Mode layout settings of its own: a copy of copyFromKey's, else of the layout in use's. They replace
--- any that a deleted layout of the same name left behind.
function Store.CreateLayout(layoutKey, copyFromKey)
    CopyLayout(layoutKey, copyFromKey)
    MarkChanged()
end

--- Makes the settings of the Edit Mode layout layoutKey the ones in use; a layout with none of its own yet starts as a
--- copy of the layout in use. False when layoutKey was in use already.
function Store.UseLayout(layoutKey)
    if layoutKey == data.activeLayout then return false end
    local layouts = data.layouts
    if not layouts[layoutKey] then CopyLayout(layoutKey) end
    if data.activeLayout == UNASSIGNED_LAYOUT then layouts[UNASSIGNED_LAYOUT] = nil end
    data.activeLayout = layoutKey
    return true
end

function Store.RenameLayout(oldKey, newKey)
    local layouts = data.layouts
    if oldKey == newKey or not layouts[oldKey] then return end
    layouts[newKey] = layouts[oldKey]
    layouts[oldKey] = nil
    if data.activeLayout == oldKey then data.activeLayout = newKey end
    MarkChanged()
end

--- Drops a deleted layout's settings. False while the layout is still in use.
function Store.ForgetLayout(layoutKey)
    if layoutKey == data.activeLayout then return false end
    data.layouts[layoutKey] = nil
    MarkChanged()
    return true
end

local function SavedAt(saved)
    return tonumber(saved[SAVED_AT_KEY]) or 0
end

--- Forever sometimes fails to load account-wide saved variables, so a per-character copy is kept too; the one changed
--- last wins.
local function NewestSaved(exclude)
    local newest
    local function Consider(saved)
        if type(saved) == "table" and saved ~= exclude and next(saved) ~= nil
            and (not newest or SavedAt(saved) > SavedAt(newest)) then
            newest = saved
        end
    end
    Consider(AenorUIDB)
    Consider(AenorUIDBC)
    return newest
end

local function Publish()
    AenorUIDB, AenorUIDBC = data, data
end

function Store.Load()
    data = Normalize(NewestSaved(nil) or {})
    Publish()
end

--- Takes over saved variables the game delivered after ADDON_LOADED, unless the ones in use were changed later.
function Store.AdoptLateSaved()
    local late = NewestSaved(data)
    if late and SavedAt(late) >= SavedAt(data) then
        for key, value in pairs(late) do data[key] = value end
        Normalize(data)
    end
    Publish()
end
