local _, ns = ...

local Geometry = {}
ns.Geometry = Geometry

function Geometry.EffectiveScale(region)
    if region.GetEffectiveScale then
        local ok, scale = pcall(region.GetEffectiveScale, region)
        if ok and scale then return scale end
    end
    local parent = region.GetParent and region:GetParent()
    return parent and parent:GetEffectiveScale() or UIParent:GetEffectiveScale()
end

--- Returns left, bottom, right, top in physical screen pixels, so regions with different scales can be compared.
function Geometry.ScreenRect(region)
    local left, bottom, width, height = region:GetRect()
    if not left or not width or width <= 0 or height <= 0 then return end
    local scale = Geometry.EffectiveScale(region)
    return left * scale, bottom * scale, (left + width) * scale, (bottom + height) * scale
end

function Geometry.NewBounds()
    return { left = math.huge, bottom = math.huge, right = -math.huge, top = -math.huge }
end

function Geometry.Include(bounds, left, bottom, right, top)
    bounds.left, bounds.bottom = math.min(bounds.left, left), math.min(bounds.bottom, bottom)
    bounds.right, bounds.top = math.max(bounds.right, right), math.max(bounds.top, top)
end

function Geometry.IsEmpty(bounds)
    return bounds.left == math.huge
end
