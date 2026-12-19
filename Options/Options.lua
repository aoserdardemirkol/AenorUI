local _, ns = ...

local OneForAllBridge, OptionsWindow = ns.OneForAllBridge, ns.OptionsWindow

local Options = {}
ns.Options = Options

local pages = {}

--- Adds a page: { key, title, description, icon (optional), BuildRows() returning OneForAll's heading and text rows }.
function Options.AddPage(page)
    pages[#pages + 1] = page
end

--- Opens a page, the first one when none is given: in OneForAll's window, or in a window of our own without OneForAll.
function Options.Open(pageKey)
    pageKey = pageKey or (pages[1] and pages[1].key)
    if OneForAllBridge.IsReady() and OneForAllBridge.Open(pageKey) then return end
    OptionsWindow.Show(pages, pageKey)
end

function Options.Toggle()
    if OneForAllBridge.IsReady() and OneForAllBridge.IsWindowShown() then
        OneForAllBridge.ToggleWindow()
    elseif OptionsWindow.IsShown() then
        OptionsWindow.Hide()
    else
        Options.Open()
    end
end

function AenorUI_OnAddonCompartmentClick()
    ns.Call(Options.Toggle)
end

local function WhereThePageIs()
    if OneForAllBridge.IsReady() then return "its page is in OneForAll" end
    return "its page opens from the addon compartment by the minimap"
end

ns.Lifecycle.OnLoad(function()
    OneForAllBridge.RegisterPages(pages)
    ns.Print(("loaded. Set it up in Edit Mode; %s."):format(WhereThePageIs()))
end)
