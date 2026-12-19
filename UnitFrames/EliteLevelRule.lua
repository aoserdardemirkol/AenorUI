local _, ns = ...

local EliteLevelRule = {}
ns.EliteLevelRule = EliteLevelRule

EliteLevelRule.SILVER_FROM_LEVEL = 25
EliteLevelRule.GOLD_FROM_LEVEL = 40
EliteLevelRule.MAX_LEVEL = 60

--- The border style key for a level, or nil for no border.
function EliteLevelRule.StyleForLevel(level)
    if level >= EliteLevelRule.MAX_LEVEL then return "gold-winged" end
    if level >= EliteLevelRule.GOLD_FROM_LEVEL then return "gold" end
    if level >= EliteLevelRule.SILVER_FROM_LEVEL then return "silver" end
end
