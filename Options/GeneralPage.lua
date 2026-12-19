local _, ns = ...

local ABOUT = "Aenor UI gives WoW Forever's interface a few finishing touches. Each part is set up where "
    .. "Blizzard sets up that frame, in Edit Mode: a change shows at once, and Save keeps it."
local ABOUT_LINES = 2
local TEXT_FONT = "GameFontHighlightSmall"

local function GoldTitled(title, text)
    return ("|cffffd100%s|r: %s"):format(title, text)
end

--- One line per feature that has the field, under the feature's title, and how many lines that is.
local function FeatureLines(field)
    local lines = {}
    for _, module in ipairs(ns.Modules.All()) do
        if module[field] then lines[#lines + 1] = GoldTitled(module.title, module[field]) end
    end
    return table.concat(lines, "\n"), #lines
end

local function TextRow(text, lines)
    return { type = "text", text = text, lines = lines, font = TEXT_FONT }
end

local function BuildRows()
    return {
        { type = "heading", text = "About" },
        TextRow(ABOUT, ABOUT_LINES),
        { type = "heading", text = "What's inside" },
        TextRow(FeatureLines("summary")),
        { type = "heading", text = "Where the settings are" },
        TextRow(FeatureLines("settingsPlace")),
    }
end

ns.Options.AddPage({
    key = "general",
    title = "General",
    description = "What Aenor UI does, and where each part is set up.",
    BuildRows = BuildRows,
})
