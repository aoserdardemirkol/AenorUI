local _, ns = ...

local SETTING_SPACING = 2
local TITLE_GAP, BUTTONS_GAP = 12, 12
local DIALOG_PADDING = 40
local ROW_TEMPLATES = { checkbox = "EditModeSettingCheckboxTemplate", dropdown = "EditModeSettingDropdownTemplate" }
local REQUIRED_PARTS = {
    "EditModeSystemSettingsDialog.UpdateDialog", "EditModeSystemSettingsDialog.Layout",
    "EditModeSystemSettingsDialog.Title", "EditModeSystemSettingsDialog.Settings",
    "EditModeSystemSettingsDialog.Buttons.RevertChangesButton", "EditModeManagerFrame.HasActiveChanges",
    "EditModeManagerFrame.SetHasActiveChanges", "EditModeManagerFrame.RevertSystemChanges",
    "EditModeManagerFrame.SaveChangesButton", "EditModeManagerFrame.RevertAllChangesButton",
}
local MISSING_PART_ERROR = "the settings can't be changed in Edit Mode, because this version of the game has no %s."
local DROPPED_CHOICES_MESSAGE = "your unsaved changes in Edit Mode are gone. Press Save before you leave Edit Mode or "
    .. "pick another layout to keep them."

local modules = {}
local frameByRow = {}
local unsavedChoices = {}
local shownRows, shownRowsSystem = {}, nil
local dialog, manager
local rowHost

local function SubKeyOf(row, subject)
    if row.perSubject then return subject end
end

local function ValueOf(module, subject, row)
    return module.settings:Get(row.key, SubKeyOf(row, subject))
end

local function SavedValueOf(module, subject, row)
    return module.settings:GetSaved(row.key, SubKeyOf(row, subject))
end

local function SetDraft(module, subject, row, value)
    module.settings:SetDraft(value, row.key, SubKeyOf(row, subject))
end

local function FindChoice(module, subject, row)
    for index, choice in ipairs(unsavedChoices) do
        if choice.module == module and choice.subject == subject and choice.row == row then return index end
    end
end

--- True when the system, or any system when none is given, has a choice not saved yet.
local function HasUnsavedChoices(systemFrame)
    for _, choice in ipairs(unsavedChoices) do
        if systemFrame == nil or choice.systemFrame == systemFrame then return true end
    end
    return false
end

--- Blizzard enables Save and Revert only for its own changes. Switching the buttons on directly, instead of setting
--- Blizzard's change flags, keeps Edit Mode free of addon taint; Blizzard never reads the button state back.
local function RefreshSaveButtons()
    local hasChanges = manager:HasActiveChanges() or HasUnsavedChoices()
    manager.SaveChangesButton:SetEnabled(hasChanges)
    manager.RevertAllChangesButton:SetEnabled(hasChanges)
end

local function RefreshRevertButton()
    local systemFrame = dialog.attachedToSystem
    if not systemFrame then return end
    dialog.Buttons.RevertChangesButton:SetEnabled(systemFrame:HasActiveChanges() or HasUnsavedChoices(systemFrame))
end

local UpdateDialog

local function Choose(module, subject, row, value)
    local index = FindChoice(module, subject, row)
    if index then table.remove(unsavedChoices, index) end
    if value == SavedValueOf(module, subject, row) then
        SetDraft(module, subject, row, nil)
    else
        SetDraft(module, subject, row, value)
        unsavedChoices[#unsavedChoices + 1] = {
            module = module, subject = subject, row = row, systemFrame = dialog.attachedToSystem,
        }
    end
    module:Refresh()
    UpdateDialog()
    RefreshSaveButtons()
end

--- Holds the rows over the dialog instead of inside it: Blizzard's dialog reads fields of its children as it lays
--- itself out, and reading an addon's would taint the system settings Blizzard applies right after.
local function RowHost()
    if not rowHost then rowHost = CreateFrame("Frame", nil, UIParent) end
    rowHost:SetFrameStrata(dialog:GetFrameStrata())
    rowHost:SetFrameLevel(dialog:GetFrameLevel())
    rowHost:SetScale(dialog:GetScale())
    return rowHost
end

local function CreateCheckboxRow(row)
    local frame = CreateFrame("Frame", nil, RowHost(), ROW_TEMPLATES.checkbox)
    frame.Label:SetText(row.label)
    frame.OnCheckButtonClick = ns.Safe(function(self)
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        Choose(self.module, self.subject, row, not ValueOf(self.module, self.subject, row))
    end)
    return frame
end

local function CreateDropdownRow(row)
    local frame = CreateFrame("Frame", nil, RowHost(), ROW_TEMPLATES.dropdown)
    frame.Label:SetText(row.label)
    local function IsSelected(value)
        return frame.module ~= nil and ValueOf(frame.module, frame.subject, row) == value
    end
    local SetSelected = ns.Safe(function(value) Choose(frame.module, frame.subject, row, value) end)
    frame.Dropdown:SetupMenu(function(_, rootDescription)
        for _, option in ipairs(row.options) do
            rootDescription:CreateRadio(option[2], IsSelected, SetSelected, option[1])
        end
    end)
    return frame
end

local ROW_BUILDERS = { checkbox = CreateCheckboxRow, dropdown = CreateDropdownRow }

local function FrameFor(row)
    local frame = frameByRow[row]
    if not frame then
        frame = ROW_BUILDERS[row.kind](row)
        frame:Layout()
        frameByRow[row] = frame
    end
    return frame
end

local function ShowValue(frame, row)
    if row.kind == "checkbox" then
        frame.Button:SetChecked(ValueOf(frame.module, frame.subject, row) == true)
    else
        frame.Dropdown:GenerateMenu()
    end
end

--- The rows to show for the selected system, in module order; the others are hidden.
local function CollectShownRows(systemFrame)
    local shown = {}
    for _, module in ipairs(modules) do
        local subject = systemFrame and module.editMode.SubjectOf(systemFrame)
        for _, row in ipairs(module.editMode.rows) do
            if subject then
                local frame = FrameFor(row)
                frame.module, frame.subject = module, subject
                ShowValue(frame, row)
                shown[#shown + 1] = frame
            elseif frameByRow[row] then
                frameByRow[row]:Hide()
            end
        end
    end
    return shown
end

local function HasBlizzardSettings()
    for _, child in ipairs({ dialog.Settings:GetChildren() }) do
        if child:IsShown() then return true end
    end
    return false
end

local function WidthOf(region)
    return ns.Readable(region:GetWidth()) or 0
end

local function HeightOf(region)
    return ns.Readable(region:GetHeight()) or 0
end

local function WidestOf(rows)
    local widest = WidthOf(dialog.Buttons)
    for _, frame in ipairs(rows) do widest = math.max(widest, WidthOf(frame)) end
    return widest
end

--- Makes the dialog big enough for the rows, by its size alone: laying it out from an addon would taint it.
local function FitDialog()
    if #shownRows == 0 or shownRowsSystem ~= dialog.attachedToSystem then return end
    local width = math.max(WidestOf(shownRows), WidthOf(dialog.Settings), WidthOf(dialog.Title))
    local height = HeightOf(dialog.Title) + TITLE_GAP + HeightOf(dialog.Settings) + BUTTONS_GAP
        + HeightOf(dialog.Buttons)
    for _, frame in ipairs(shownRows) do height = height + SETTING_SPACING + HeightOf(frame) end
    dialog:SetSize(width + DIALOG_PADDING, height + DIALOG_PADDING)
end

--- Blizzard never resizes its settings area for a system without settings, so it keeps the last system's height.
UpdateDialog = function()
    local shown = CollectShownRows(dialog.attachedToSystem)
    shownRows, shownRowsSystem = shown, dialog.attachedToSystem
    if #shown > 0 then
        RowHost()
        if not HasBlizzardSettings() then dialog.Settings:SetSize(WidestOf(shown), 1) end
    end
    local above = dialog.Settings
    for _, frame in ipairs(shown) do
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -SETTING_SPACING)
        frame:Show()
        above = frame
    end
    if #shown > 0 then
        dialog.Buttons:ClearAllPoints()
        dialog.Buttons:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -BUTTONS_GAP)
    end
    RefreshRevertButton()
    FitDialog()
end

--- Drops the unsaved choices of the system, or of every system when none is given, and draws the saved ones again.
local function Discard(systemFrame)
    if not HasUnsavedChoices(systemFrame) then return end
    local changedModules = {}
    for index = #unsavedChoices, 1, -1 do
        local choice = unsavedChoices[index]
        if systemFrame == nil or choice.systemFrame == systemFrame then
            table.remove(unsavedChoices, index)
            SetDraft(choice.module, choice.subject, choice.row, nil)
            changedModules[choice.module] = true
        end
    end
    for module in pairs(changedModules) do module:Refresh() end
    if dialog:IsShown() then UpdateDialog() end
    RefreshSaveButtons()
end

local function TellOfDroppedChoices()
    if HasUnsavedChoices() then ns.Print(DROPPED_CHOICES_MESSAGE) end
end

--- Writes the unsaved choices into the settings of the layout layoutKey, else of the layout in use.
local function SaveChoices(layoutKey)
    for _, choice in ipairs(unsavedChoices) do
        local settings, key, subKey = choice.module.settings, choice.row.key, SubKeyOf(choice.row, choice.subject)
        settings:Save(settings:Get(key, subKey), key, subKey, layoutKey)
    end
end

--- Treats the unsaved choices as Blizzard treats its own changes: a save keeps them in the layout in use unless that is
--- a preset; a new layout takes them over when it copies the layout in use, and the layout in use drops them
--- either way.
local function SaveWithLayouts(createdKey, copiesLayoutInUse)
    if createdKey then
        if copiesLayoutInUse then SaveChoices(createdKey) else TellOfDroppedChoices() end
        Discard()
    elseif not ns.EditModeLayouts.IsPresetActive() then
        SaveChoices()
        unsavedChoices = {}
    end
end

local function DropChoices()
    for _, choice in ipairs(unsavedChoices) do SetDraft(choice.module, choice.subject, choice.row, nil) end
    unsavedChoices = {}
end

local function OnLayoutSwitched()
    TellOfDroppedChoices()
    DropChoices()
    if dialog:IsShown() then UpdateDialog() end
    RefreshSaveButtons()
end

local function OnEditModeExit()
    TellOfDroppedChoices()
    Discard()
end

local function HideRows()
    shownRows, shownRowsSystem = {}, nil
    for _, frame in pairs(frameByRow) do frame:Hide() end
end

--- The dialog's Revert Changes button keeps the RevertChanges it had when the dialog loaded, so a hook on the dialog
--- never runs. The manager's RevertSystemChanges, which that calls, is looked up on each click.
local function DiscardRevertedSystem(_, systemFrame)
    Discard(systemFrame)
end

--- The first part of the game the rows need and this version lacks. Choices are saved as Blizzard saves its layouts, so
--- the rows need what following the layouts needs too.
local function MissingPart()
    return ns.EditModeLayouts.MissingPart() or ns.FirstMissing(REQUIRED_PARTS)
end

local function CollectModules()
    for _, module in ipairs(ns.Modules.All()) do
        if module.editMode and module:IsEnabled() then modules[#modules + 1] = module end
    end
end

local function Install()
    local missing = MissingPart()
    if missing then
        ns.ReportError(MISSING_PART_ERROR:format(missing))
        return
    end
    dialog, manager = _G.EditModeSystemSettingsDialog, _G.EditModeManagerFrame
    CollectModules()
    hooksecurefunc(dialog, "UpdateDialog", ns.Safe(UpdateDialog))
    hooksecurefunc(dialog, "Layout", ns.Safe(FitDialog))
    hooksecurefunc(manager, "RevertSystemChanges", ns.Safe(DiscardRevertedSystem))
    dialog:HookScript("OnHide", ns.Safe(HideRows))
    hooksecurefunc(manager, "SetHasActiveChanges", ns.Safe(RefreshSaveButtons))
    manager.RevertAllChangesButton:HookScript("OnClick", ns.Safe(function() Discard() end))
    ns.EditModeLayouts.OnSave(SaveWithLayouts)
    ns.Events.OnCallback("EditMode.Exit", OnEditModeExit)
    ns.EditModeLayouts.OnSwitch(OnLayoutSwitched)
end

ns.Lifecycle.OnLogin(Install)
