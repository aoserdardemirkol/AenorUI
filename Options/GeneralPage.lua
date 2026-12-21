local _, ns = ...

local ABOUT = "Aenor UI gives WoW Forever's interface a few finishing touches. Each part is set up where "
    .. "Blizzard sets up that frame, in Edit Mode: a change shows at once, and Save keeps it."
local ABOUT_LINES = 2
local TEXT_FONT = "GameFontHighlightSmall"

local function GoldTitled(title, text)
    return ("|cffffd100%s|r: %s"):format(title, text)
end

local function TextRow(text, lines)
    return { type = "text", text = text, lines = lines, font = TEXT_FONT }
end

--- One row per feature that has a summary, since OneForAll takes at most 600 characters in a row.
local function AddFeatureRows(rows)
    for _, module in ipairs(ns.Modules.All()) do
        if module.summary then rows[#rows + 1] = TextRow(GoldTitled(module.title, module.summary)) end
    end
end

local function BuildRows()
    local rows = {
        { type = "heading", text = "About" },
        TextRow(ABOUT, ABOUT_LINES),
        { type = "heading", text = "What's inside" },
    }
    AddFeatureRows(rows)
    return rows
end

ns.Options.AddPage({
    key = "general",
    title = "General",
    description = "What Aenor UI does and what each part changes.",
    BuildRows = BuildRows,
})
