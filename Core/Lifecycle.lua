local ADDON_NAME, ns = ...

local Lifecycle = {}
ns.Lifecycle = Lifecycle

local loadCallbacks, loginCallbacks = {}, {}

--- Runs callback once the saved settings are loaded.
function Lifecycle.OnLoad(callback)
    loadCallbacks[#loadCallbacks + 1] = callback
end

--- Runs callback at login, after every feature is turned on and drawn.
function Lifecycle.OnLogin(callback)
    loginCallbacks[#loginCallbacks + 1] = callback
end

local function RunAll(callbacks)
    for _, callback in ipairs(callbacks) do ns.Call(callback) end
end

ns.Events.On("ADDON_LOADED", function(addOnName)
    if addOnName ~= ADDON_NAME then return end
    ns.Store.Load()
    RunAll(loadCallbacks)
end)

ns.Events.On("PLAYER_LOGIN", function()
    ns.Store.AdoptLateSaved()
    ns.Modules.EnableAll()
    RunAll(loginCallbacks)
end)
