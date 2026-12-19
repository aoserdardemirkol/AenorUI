local _, ns = ...

local ChatWindows = {}
ns.ChatWindows = ChatWindows

function ChatWindows.All()
    local windows = {}
    for _, name in ipairs(CHAT_FRAMES or {}) do
        local chatFrame = _G[name]
        if chatFrame then windows[#windows + 1] = chatFrame end
    end
    return windows
end

function ChatWindows.TabOf(chatFrame)
    return _G[chatFrame:GetName() .. "Tab"]
end

function ChatWindows.ButtonFrameOf(chatFrame)
    return chatFrame.buttonFrame or _G[chatFrame:GetName() .. "ButtonFrame"]
end

--- The window's background, which Blizzard sizes to the messages and the scroll bar beside them.
function ChatWindows.BackgroundOf(chatFrame)
    return _G[chatFrame:GetName() .. "Background"] or chatFrame
end

--- The box you type into, under the window.
function ChatWindows.EditBoxOf(chatFrame)
    return chatFrame.editBox or _G[chatFrame:GetName() .. "EditBox"]
end
