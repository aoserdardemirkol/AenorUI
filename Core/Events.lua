local _, ns = ...

local Events = {}
ns.Events = Events

local Dispatcher = {}
Dispatcher.__index = Dispatcher

local function NewDispatcher(register)
    local dispatcher = setmetatable({ frame = CreateFrame("Frame"), handlersByEvent = {}, register = register },
        Dispatcher)
    dispatcher.frame:SetScript("OnEvent", function(_, event, ...)
        for _, handler in ipairs(dispatcher.handlersByEvent[event]) do ns.Call(handler, ...) end
    end)
    return dispatcher
end

function Dispatcher:Add(event, handler)
    local handlers = self.handlersByEvent[event]
    if not handlers then
        if not pcall(self.register, self.frame, event) then return false end
        handlers = {}
        self.handlersByEvent[event] = handlers
    end
    handlers[#handlers + 1] = handler
    return true
end

local gameEvents = NewDispatcher(function(frame, event) frame:RegisterEvent(event) end)
local playerEvents = NewDispatcher(function(frame, event) frame:RegisterUnitEvent(event, "player") end)

--- Calls handler with the event's arguments each time the game event fires. False when this client has no such event.
function Events.On(event, handler)
    return gameEvents:Add(event, handler)
end

--- Like On, for a unit event, and only when it fires for the player.
function Events.OnPlayer(event, handler)
    return playerEvents:Add(event, handler)
end

--- Calls handler with the callback's arguments each time Blizzard's EventRegistry triggers it.
function Events.OnCallback(name, handler)
    EventRegistry:RegisterCallback(name, function(_, ...) ns.Call(handler, ...) end, handler)
end
