local _, ns = ...

local Bars = {}
ns.Bars = Bars

Bars.ALL = {
    { key = "MultiBarBottomLeft",  buttonPrefix = "MultiBarBottomLeftButton",  buttonCount = 12 },
    { key = "MultiBarBottomRight", buttonPrefix = "MultiBarBottomRightButton", buttonCount = 12 },
    { key = "MultiBarRight",       buttonPrefix = "MultiBarRightButton",       buttonCount = 12 },
    { key = "MultiBarLeft",        buttonPrefix = "MultiBarLeftButton",        buttonCount = 12 },
    { key = "MultiBar5",           buttonPrefix = "MultiBar5Button",           buttonCount = 12 },
    { key = "MultiBar6",           buttonPrefix = "MultiBar6Button",           buttonCount = 12 },
    { key = "MultiBar7",           buttonPrefix = "MultiBar7Button",           buttonCount = 12 },
    { key = "StanceBar",           buttonPrefix = "StanceButton",              buttonCount = 10,
      onlyShownButtons = true },
    { key = "PetActionBar",        buttonPrefix = "PetActionButton",           buttonCount = 10,
      onlyShownButtons = true },
}

local barsByKey = {}
for _, bar in ipairs(Bars.ALL) do barsByKey[bar.key] = bar end

function Bars.Find(key)
    return barsByKey[key]
end

function Bars.Frame(bar)
    return _G[bar.key]
end

function Bars.Button(bar, index)
    return _G[bar.buttonPrefix .. index]
end
