-- adeMinimapPlus / Modules/Collector/Masque.lua — 收纳图标可选 Masque 皮肤（单功能）
-- 按 HidingBar 实证接入：LibStub("Masque", true) 软探测 + MSQ:Group + AddButton。
-- 依据：_temp/_Minimap/HidingBar/HidingBar.lua:23,167,423-428,1170；
--       Masque/Core/Group.lua:78 AddButton、:246 RemoveButton。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local M = {}
F.Masque = M

local group
--- 回调里也用统一识别（Decorations.FindIconRegion），与 Skin/Unskin 指向同一纹理。
local function IconRegion(btn)
    return F.FindIconRegion and F.FindIconRegion(btn) or nil
end

local origTC = {}          -- [icon] = 插件原始 8 元 texCoord（图集半切靠它保住）
local function EnsureGroup()
    if group then return group end
    -- 与 HidingBar.lua:23 同款：LibStub("Masque", true) 软探测，未装时返回 nil。
    local ok, lib = pcall(LibStub, "Masque", true)
    if not ok or not lib then return nil end
    -- b027：显示名走本地化（HidingBar.lua:167 同款 L[...]）；第 3 参 StaticID
    -- 才是稳定标识（Masque/Core/Groups.lua:40-55 GetID 用 Addon_StaticID），
    -- 改显示名不影响已有皮肤配置。
    local L = ns.L or {}
    group = lib:Group("adeMinimapPlus", L.MASQUE_GROUP_COLLECTOR, "CollectorButtons")
    -- b026：Masque 换肤/配置变更时会重新覆写 texCoord（Masque/Core/Regions/Icon.lua:154），
    -- 照 HidingBar 的 MSQ_CoordUpdate（HidingBar.lua:186-198）在回调后恢复原值。
    -- 回调签名 func(self, Option, Value)（Masque/Core/Group.lua:342-352）。
    group:RegisterCallback(function(self)
        for btn in pairs(self.Buttons or {}) do
            local icon = IconRegion(btn)
            if icon and origTC[icon] then icon:SetTexCoord(unpack(origTC[icon])) end
        end
    end)
    return group
end

--- Masque 是否已安装（设置项禁用判定用）。
function M.Available()
    return EnsureGroup() ~= nil
end

--- 用 Masque 重绘一个收纳按钮；未安装或关闭时静默跳过。
function M.Skin(btn)
    if not btn then return end
    local s = ns.db and ns.db.settings
    if not s or s.collectorMasque ~= true then return end
    local g = EnsureGroup()
    if not g then return end
    local icon = IconRegion(btn)
    if not icon then return end
    local data = { Icon = icon }
    local hl = btn.GetHighlightTexture and btn:GetHighlightTexture()
    if hl and hl.IsObjectType and hl:IsObjectType("Texture") then data.Highlight = hl end
    -- b026：保存插件原始 texCoord（AAD/Narcissus 是图集半切 0~0.5）。
    -- Decorations.StripButtonDecorations 已在 :51 存过同一值，这里以 icon 为键再存一份，
    -- 供 Masque 回调随时恢复；未存过则现取（16/12 元均可，SetTexCoord 接受两种）。
    local saved = F.collectorSavedRegions and F.collectorSavedRegions[btn]
    local tc = (saved and saved.iconTC) or { icon:GetTexCoord() }
    origTC[icon] = tc
    g:AddButton(btn, data, "Legacy", true)
    -- AddButton 内部 SkinButton 会 SetTexCoord（Masque/Core/Regions/Icon.lua:154），
    -- 立即恢复原值；换肤由上面的 RegisterCallback 再恢复。
    icon:SetTexCoord(unpack(tc))
end

--- 还原一个按钮：从 Masque 组移除，回到原生纹理。
function M.Unskin(btn)
    if not btn or not group then return end
    if group.Buttons and group.Buttons[btn] then group:RemoveButton(btn) end
    local icon = IconRegion(btn)
    if icon then
        if origTC[icon] then icon:SetTexCoord(unpack(origTC[icon])) end
        origTC[icon] = nil
    end
end

return M
