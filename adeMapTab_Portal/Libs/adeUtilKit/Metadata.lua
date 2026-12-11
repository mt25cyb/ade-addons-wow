-- adeUtilKit / Metadata.lua — 从 TOC 元数据拼装标题栏文本（atlas/texture）。
-- 碎片化单拷：从 v6 adeMapTab_Portal Settings.lua:231-240 抽出为纯函数，不建控件。
-- 返回 iconText, metaTitle；宿主自行 CreateFontString 并 SetText(iconText .. metaTitle)。
local ns = _G.adeMapTab_Portal or {}
ns.Metadata = ns.Metadata or {}

function ns.Metadata.Title(addonName)
    local metaTitle = C_AddOns.GetAddOnMetadata(addonName, "Title")
    local metaAtlas = C_AddOns.GetAddOnMetadata(addonName, "IconAtlas")
    local metaTexture = C_AddOns.GetAddOnMetadata(addonName, "IconTexture")
    local iconText = ""
    if metaAtlas and metaAtlas ~= "" then
        iconText = ("|A:%s:16:16|a "):format(metaAtlas)
    elseif metaTexture and metaTexture ~= "" then
        iconText = ("|T%s:16:16|t "):format(metaTexture)
    end
    return iconText, metaTitle
end

--- 从 TOC 读取插件描述（## Notes，按客户端语言自动取 Notes-zhCN/Notes-zhTW）。
function ns.Metadata.Notes(addonName)
    return C_AddOns.GetAddOnMetadata(addonName, "Notes")
end
