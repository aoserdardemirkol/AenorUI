local _, ns = ...

local OneForAllBridge = {}
ns.OneForAllBridge = OneForAllBridge

local SUPPORTED_API_VERSION = 1
local PANEL_KEY_PREFIX = "aenorui_"
local PANEL_LABEL_PREFIX = "Aenor: "
local ROW_FIELDS = { heading = { "text" }, text = { "text" } }

local registeredPanelKeys = {}

local function Api()
    local api = _G.OneForAll_API
    if api and type(api.version) == "number" and api.version >= SUPPORTED_API_VERSION and api.RegisterPanel then
        return api
    end
end

local function PanelKey(pageKey)
    return PANEL_KEY_PREFIX .. pageKey
end

function OneForAllBridge.IsReady()
    return Api() ~= nil and next(registeredPanelKeys) ~= nil
end

--- Our rows as OneForAll's settings rows (OneForAll\API.md), without the fields only our own window reads.
local function ToOneForAllRows(rows)
    local converted = {}
    for _, row in ipairs(rows) do
        local fields = ROW_FIELDS[row.type]
        if fields then
            local copy = { type = row.type }
            for _, field in ipairs(fields) do copy[field] = row[field] end
            converted[#converted + 1] = copy
        end
    end
    return converted
end

local function RegisterPage(api, page)
    local key = PanelKey(page.key)
    local ok, accepted, reason = pcall(api.RegisterPanel, {
        addon = ns.TITLE,
        key = key,
        label = PANEL_LABEL_PREFIX .. page.title,
        desc = page.description,
        icon = page.icon or ns.ICON,
        settings = ToOneForAllRows(page.BuildRows()),
    })
    if ok and accepted then
        registeredPanelKeys[key] = true
    else
        ns.Print(("could not add the %s page to OneForAll: %s"):format(page.title, tostring(ok and reason or accepted)))
    end
end

function OneForAllBridge.RegisterPages(pages)
    local api = Api()
    if not api then return end
    for _, page in ipairs(pages) do ns.Call(RegisterPage, api, page) end
end

function OneForAllBridge.Open(pageKey)
    local api = Api()
    if not (api and api.OpenPanel and pageKey) then return false end
    return api.OpenPanel(PanelKey(pageKey)) == true
end

function OneForAllBridge.IsWindowShown()
    local api = Api()
    return api and api.IsWindowShown and api.IsWindowShown() or false
end

function OneForAllBridge.ToggleWindow()
    local api = Api()
    if api and api.ToggleWindow then api.ToggleWindow() end
end
