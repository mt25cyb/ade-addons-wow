-- adeUtilKit / Function/IconTexture.lua — 图标材质三态解析（单功能）
-- 支持 FilePath / FileID / Atlas 三类来源，等比缩放到目标尺寸。
-- 依据：TextureBase:SetAtlas/SetTexture（_2-1_Widget_API.md:255,283）、
--       C_Texture.GetAtlasInfo（_1-1_Main.md:8771）；
--       等比缩放照 Boussole_TrackerExt/Emphasis.lua:33-73 已验证实现。
--       SetAtlas(atlas, false)：true 会用 atlas 原始尺寸覆盖 SetSize 导致溢出。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local M = {}
ns.IconTexture = M

--- 应用材质到纹理。
--- icon 形态：{atlas="名"} | "Interface\\...路径" | fileID(数字或数字串) | {texture=...}/{fileID=...}
function M.Apply(texture, icon, targetSize)
    if not texture then return end
    local size = tonumber(targetSize) or 20
    if type(icon) == "table" then
        if icon.atlas and icon.atlas ~= "" then
            local atlas = icon.atlas
            texture:SetAtlas(atlas, false)
            local info
            if C_Texture and C_Texture.GetAtlasInfo then
                local ok, result = pcall(C_Texture.GetAtlasInfo, atlas)
                if ok then info = result end
            end
            local w, h = info and tonumber(info.width), info and tonumber(info.height)
            if not (w and h and w > 0 and h > 0) then
                texture:SetSize(size, size)
            elseif math.min(w, h) / math.max(w, h) >= 0.75 then
                local scale = size / math.max(w, h)
                texture:SetSize(w * scale, h * scale)
            else
                texture:SetSize(size, size)
            end
            return
        end
        icon = icon.texture or icon.fileID
    end
    if type(icon) == "number" then
        texture:SetTexture(icon)
    elseif type(icon) == "string" and icon ~= "" then
        local fileID = tonumber(icon)
        if fileID then texture:SetTexture(fileID) else texture:SetTexture(icon) end
    else
        return
    end
    texture:SetTexCoord(0, 1, 0, 1)
    texture:SetSize(size, size)
end

--- 解析材质来源：显式指定 spec.icon > TOC IconAtlas > TOC IconTexture（路径/FileID）。
--- 宿主只需传 addonName；需要覆盖时才传 spec.icon（atlas/path/fileID 三态）。
function M.Resolve(spec)
    if spec.icon ~= nil then return spec.icon end
    if spec.addonName then
        local metaAtlas = C_AddOns.GetAddOnMetadata(spec.addonName, "IconAtlas")
        if metaAtlas and metaAtlas ~= "" then return { atlas = metaAtlas } end
        local metaTexture = C_AddOns.GetAddOnMetadata(spec.addonName, "IconTexture")
        if metaTexture and metaTexture ~= "" then return metaTexture end
    end
    return nil
end

return M
