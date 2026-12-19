local _, ns = ...

local Modules = {}
ns.Modules = Modules

local Module = {}
Module.__index = Module

local MISSING_EVENT_ERROR = "the %s can't react to %s, because this version of the game has no such event."

local registered = {}

local function ByOrder(a, b)
    return a.order < b.order
end

--- Registers a feature from its manifest and returns it as a module:
---   key, title, order; summary and settingsPlace, its lines on the General page;
---   defaults and UpgradeSettings(settings): its saved settings, read through module.settings (see Store);
---   editMode = { SubjectOf(systemFrame), rows }: its rows in Edit Mode's settings (see EditModeSettings);
---   events, playerEvents and callbacks = { NAME = handler }: the game events, the unit events for the player, and
---   Blizzard's EventRegistry callbacks it follows while on;
---   OnEnable(): runs once at login when the feature is on; Apply(): draws it from its settings.
function Modules.Register(module)
    setmetatable(module, Module)
    module.order = module.order or #registered + 1
    if module.defaults then
        module.settings = ns.Store.DefineSection(module.key, module.defaults, module.UpgradeSettings)
    end
    registered[#registered + 1] = module
    table.sort(registered, ByOrder)
    return module
end

function Modules.All()
    return registered
end

function Module:IsEnabled()
    return self.enabled == true
end

--- Draws the feature again from its settings, unless it is off.
function Module:Refresh()
    if self.enabled and self.Apply then ns.Call(self.Apply) end
end

--- Draws the feature again on the next frame, or delay seconds from now. Requests that come due in the same frame share
--- one redraw.
function Module:RefreshSoon(delay)
    if delay and delay > 0 then
        C_Timer.After(delay, function() self:RefreshSoon() end)
        return
    end
    if self.refreshQueued then return end
    self.refreshQueued = true
    C_Timer.After(0, function()
        self.refreshQueued = false
        self:Refresh()
    end)
end

local function Listen(module, register, event, handler)
    if not register(event, handler) then ns.ReportError(MISSING_EVENT_ERROR:format(module.title:lower(), event)) end
end

local function Enable(module)
    module.enabled = true
    for event, handler in pairs(module.events or {}) do Listen(module, ns.Events.On, event, handler) end
    for event, handler in pairs(module.playerEvents or {}) do Listen(module, ns.Events.OnPlayer, event, handler) end
    for name, handler in pairs(module.callbacks or {}) do ns.Events.OnCallback(name, handler) end
    if module.OnEnable then ns.Call(module.OnEnable) end
end

--- Turns on and draws every feature.
function Modules.EnableAll()
    for _, module in ipairs(registered) do Enable(module) end
    for _, module in ipairs(registered) do module:Refresh() end
end
