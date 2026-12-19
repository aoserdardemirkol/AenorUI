local ADDON_NAME, ns = ...

ns.TITLE = "Aenor UI"
ns.CHAT_PREFIX = "|cff33ff99Aenor UI|r"
ns.ICON = "Interface\\AddOns\\" .. ADDON_NAME .. "\\Media\\Logo"

local reportedErrors = {}

function ns.Print(message)
    print(ns.CHAT_PREFIX .. ": " .. message)
end

--- Prints message to chat once, as an error to send to the author.
function ns.ReportError(message)
    if reportedErrors[message] then return end
    reportedErrors[message] = true
    print(ns.CHAT_PREFIX .. " |cffff5555error (please send this to the author):|r " .. message)
end

local function WithStack(message)
    return tostring(message) .. "\n" .. debugstack(2, 4, 0)
end

--- Calls fn and prints an error it raises to chat once, instead of passing it on: Forever hides Lua errors, so a
--- failing feature would otherwise stop without a word.
function ns.Call(fn, ...)
    local ok, message = xpcall(fn, WithStack, ...)
    if not ok then ns.ReportError(message) end
end

--- fn wrapped in ns.Call, for hooks and callbacks.
function ns.Safe(fn)
    return function(...) ns.Call(fn, ...) end
end

--- The value, or nil when the game hands it out as a secret value, which an addon can't compare or count with.
function ns.Readable(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end

--- The first of paths, names such as "EditModeManagerFrame.UpdateLayoutInfo", that this version of the game lacks; nil
--- when it has them all.
function ns.FirstMissing(paths)
    for _, path in ipairs(paths) do
        local value = _G
        for name in path:gmatch("[^.]+") do
            if type(value) ~= "table" then return path end
            value = value[name]
        end
        if value == nil then return path end
    end
end

function ns.Version()
    return C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or ""
end
