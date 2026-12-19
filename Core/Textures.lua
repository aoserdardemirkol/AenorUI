local _, ns = ...

local Textures = {}
ns.Textures = Textures

local function AtlasInfo(atlas)
    return C_Texture and C_Texture.GetAtlasInfo and atlas and C_Texture.GetAtlasInfo(atlas)
end

local function AtlasFile(info)
    return info and (info.file or info.filename)
end

function Textures.AtlasExists(atlas)
    return AtlasInfo(atlas) ~= nil
end

--- Draws an atlas flipped left to right. SetAtlas resets texture coordinates, so the file and coordinates are
--- set directly.
function Textures.SetAtlasMirrored(texture, atlas)
    local info = AtlasInfo(atlas)
    local file = AtlasFile(info)
    if not file then return false end
    texture:SetTexture(file)
    texture:SetTexCoord(info.rightTexCoord, info.leftTexCoord, info.topTexCoord, info.bottomTexCoord)
    return true
end

--- Draws part of an atlas: from fromLeft to toRight across it and fromTop to toBottom down it, each a fraction of
--- the atlas's own width or height. The file and coordinates are set directly, so drawing it again never crops the
--- part already drawn.
function Textures.SetAtlasPart(texture, atlas, fromLeft, toRight, fromTop, toBottom)
    local info = AtlasInfo(atlas)
    local file = AtlasFile(info)
    if not file then return false end
    local left, right, top, bottom = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    texture:SetTexture(file)
    texture:SetTexCoord(left + fromLeft * (right - left), left + toRight * (right - left),
        top + fromTop * (bottom - top), top + toBottom * (bottom - top))
    return true
end

--- Draws an atlas turned 90 degrees clockwise: what was its top edge ends up on the right.
function Textures.SetAtlasRotated(texture, atlas)
    local info = AtlasInfo(atlas)
    local file = AtlasFile(info)
    if not file then
        texture:SetAtlas(atlas, false)
        return
    end
    local left, right, top, bottom = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    texture:SetTexture(file)
    texture:SetTexCoord(left, bottom, right, bottom, left, top, right, top)
end

local function ReadSlicing(texture, look)
    if not texture.GetTextureSliceMargins then return end
    local ok, left, top, right, bottom = pcall(texture.GetTextureSliceMargins, texture)
    if not (ok and left and (left > 0 or top > 0 or right > 0 or bottom > 0)) then return end
    look.sliceMargins = { left, top, right, bottom }
    if texture.GetTextureSliceMode then
        local modeOk, mode = pcall(texture.GetTextureSliceMode, texture)
        if modeOk then look.sliceMode = mode end
    end
end

--- Captures what a texture shows (atlas or file, coordinates, nine-slice margins) so it can be drawn again elsewhere.
function Textures.ReadLook(texture)
    if not texture then return end
    local look = {}
    local atlas = texture.GetAtlas and texture:GetAtlas()
    if atlas and atlas ~= "" then
        look.atlas = atlas
    else
        look.file = texture:GetTexture()
        if not look.file then return end
        look.texCoords = { texture:GetTexCoord() }
    end
    ReadSlicing(texture, look)
    return look
end

function Textures.ApplyLook(texture, look)
    if look.atlas then
        texture:SetAtlas(look.atlas, false)
    else
        texture:SetTexture(look.file)
        if look.texCoords then texture:SetTexCoord(unpack(look.texCoords)) end
    end
    if look.sliceMargins and texture.SetTextureSliceMargins then
        pcall(texture.SetTextureSliceMargins, texture, unpack(look.sliceMargins))
        if look.sliceMode ~= nil and texture.SetTextureSliceMode then
            pcall(texture.SetTextureSliceMode, texture, look.sliceMode)
        end
    end
end
