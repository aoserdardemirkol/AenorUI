local _, ns = ...

local ChatWindows, ChatRim = ns.ChatWindows, ns.ChatRim

local WindowFrames = {}
ns.WindowFrames = WindowFrames

local GAP_BETWEEN_FRAMES = 4
local MESSAGES_LEFT_REACH = ChatRim.SHARED_LINE_OVERLAP - GAP_BETWEEN_FRAMES / 2
local BUTTON_COLUMN_RIGHT_SHORTFALL = GAP_BETWEEN_FRAMES / 2
local BUTTON_COLUMN_OUTER_REACH = 32
local LINE_ON_EDGE_OUTSET = ChatRim.LINE_FROM_RIGHT_OR_BOTTOM
local BUTTON_COLUMN_LEFT_SHORTFALL = GAP_BETWEEN_FRAMES + LINE_ON_EDGE_OUTSET - ChatRim.SHARED_LINE_OVERLAP

local framesByChatFrame = setmetatable({}, { __mode = "k" })

--- Across the whole window, with the scroll bar inside it, from just left of the window's background to its right
--- edge, where its line is drawn as Blizzard draws the window's. At the bottom the frame ends on the background's
--- edge instead, which lifts its line clear of the input box's frame. Its line and the side buttons' frame's line
--- would meet if the two overlapped by the shared line overlap; each gives up half of the gap between them.
local function PlaceMessages(box, background)
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", background, "TOPLEFT", -MESSAGES_LEFT_REACH, 0)
    box:SetPoint("BOTTOMRIGHT", background, "BOTTOMRIGHT", LINE_ON_EDGE_OUTSET, 0)
end

--- Beside the messages frame, a small gap apart from it, and just as tall. Blizzard puts the buttons right of a window
--- on the right half of the screen.
local function PlaceButtonColumn(box, background, buttonFrame, onRight)
    box:ClearAllPoints()
    box:SetPoint("TOP", background, "TOP")
    box:SetPoint("BOTTOM", background, "BOTTOM")
    if onRight then
        box:SetPoint("LEFT", background, "RIGHT", BUTTON_COLUMN_LEFT_SHORTFALL, 0)
        box:SetPoint("RIGHT", buttonFrame, "RIGHT", BUTTON_COLUMN_OUTER_REACH, 0)
    else
        box:SetPoint("LEFT", buttonFrame, "LEFT", -BUTTON_COLUMN_OUTER_REACH, 0)
        box:SetPoint("RIGHT", background, "LEFT", -BUTTON_COLUMN_RIGHT_SHORTFALL, 0)
    end
end

--- A frame of our own just beneath the input box, so its text stays on top. It is the input box's child, so it shows,
--- hides and fades with it, and it is not one of the input box's own textures, which are hidden.
local function NewInputCover(editBox)
    local cover = CreateFrame("Frame", nil, editBox)
    cover:SetAllPoints(editBox)
    cover:EnableMouse(false)
    return cover
end

--- Around the input box, the size Blizzard draws it, but starting a small gap below the messages frame.
local function PlaceInput(input, editBox)
    input.cover:SetFrameLevel(math.max(0, editBox:GetFrameLevel() - 1))
    input.box:ClearAllPoints()
    input.box:SetPoint("TOPLEFT", editBox, "TOPLEFT", 0, -GAP_BETWEEN_FRAMES)
    input.box:SetPoint("BOTTOMRIGHT", editBox, "BOTTOMRIGHT")
end

--- Two frames side by side, as tall as each other: the side buttons, and the messages with the scroll
--- bar. A third goes around the input box.
local function PlaceAndShow(frames, chatFrame)
    local background = ChatWindows.BackgroundOf(chatFrame)
    local buttonFrame = ChatWindows.ButtonFrameOf(chatFrame)
    PlaceMessages(frames.messages.box, background)
    frames.buttonSide = chatFrame.buttonSide
    if buttonFrame then
        PlaceButtonColumn(frames.buttonColumn.box, background, buttonFrame, frames.buttonSide == "right")
    end
    frames.messages:SetShown(true)
    frames.buttonColumn:SetShown(buttonFrame ~= nil)
    if frames.input then
        PlaceInput(frames.input, ChatWindows.EditBoxOf(chatFrame))
        frames.input:SetShown(true)
    end
end

local function NewInputFrame(editBox)
    if not editBox then return nil end
    local cover = NewInputCover(editBox)
    local input = ChatRim.NewFramedBox(cover)
    input.cover = cover
    return input
end

--- The two beside each other are drawn on the window, beneath its text, the side buttons and the scroll bar.
local function FramesOf(chatFrame)
    local frames = framesByChatFrame[chatFrame]
    if frames then return frames end
    frames = {
        messages = ChatRim.NewFramedBox(chatFrame),
        buttonColumn = ChatRim.NewFramedBox(chatFrame),
        input = NewInputFrame(ChatWindows.EditBoxOf(chatFrame)),
    }
    framesByChatFrame[chatFrame] = frames
    return frames
end

local function HideFrames(frames)
    frames.messages:SetShown(false)
    frames.buttonColumn:SetShown(false)
    if frames.input then frames.input:SetShown(false) end
end

function WindowFrames.FollowButtonSide(chatFrame)
    local frames = framesByChatFrame[chatFrame]
    if frames and frames.messages.shown and frames.buttonSide ~= chatFrame.buttonSide then
        PlaceAndShow(frames, chatFrame)
    end
end

--- Frames the window's side buttons, messages with the scroll bar, and input box, or takes the frames away.
function WindowFrames.SetShown(chatFrame, shown)
    if not shown then
        local frames = framesByChatFrame[chatFrame]
        if frames then HideFrames(frames) end
        return
    end
    local frames = FramesOf(chatFrame)
    PlaceAndShow(frames, chatFrame)
end
