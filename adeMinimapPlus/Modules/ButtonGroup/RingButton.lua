-- adeMinimapPlus / Modules/ButtonGroup/RingButton.lua — 原生圆环按钮工厂（单功能）
-- 一比一复刻 EUI 10.0.7 _ClassicRingButton（Layout.lua:618-667）。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local M = {}
ns.ButtonGroup = ns.ButtonGroup or {}
local BR = ns.ButtonGroup
local F = ns.Collector  -- b030：共享组按钮尺寸（State.lua）

--- 创建带原生圆环外观的小地图按钮。
---@param key string 稳定键（存档/标识）
---@param upAtlas string 常态 atlas
---@param overAtlas string|nil 悬停 atlas
---@param downAtlas string|nil 按下 atlas
---@param onClick fun|nil 点击回调
---@return Button
function BR.CreateRingButton(key, upAtlas, overAtlas, downAtlas, onClick)
    -- b030：组按钮大小走设置（interactableBtnSize），环/圆盘/图标按 size/31 等比缩放。
    local btn = CreateFrame("Button", nil, Minimap)
    btn:SetFrameLevel(Minimap:GetFrameLevel() + 20)
    btn:EnableMouse(true)
    btn._indicatorKey = key

    -- 原生圆环 + 圆盘 + 高亮（照 EUI _ClassicRingButton:620-643）
    local ring = btn:CreateTexture(nil, "OVERLAY")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    local disc = btn:CreateTexture(nil, "BACKGROUND")
    disc:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    disc:SetPoint("CENTER", btn, "TOPLEFT", 16.6, -16.2)
    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    hl:SetBlendMode("ADD")
    hl:SetAllPoints(btn)
    -- 圆形遮罩：暴雪原生 130937（EUI 用自备 circle_mask.tga）
    local mask = btn:CreateMaskTexture()
    mask:SetTexture(130937, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetPoint("CENTER", btn, "TOPLEFT", 16.6, -16.2)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("CENTER", btn, "TOPLEFT", 16.6, -16.2)
    if upAtlas then icon:SetAtlas(upAtlas) end
    icon:AddMaskTexture(mask)
    btn._icon = icon
    btn._upAtlas = upAtlas
    btn._overAtlas = overAtlas
    btn._downAtlas = downAtlas

    -- b030：等比缩放（圆环 53 / 圆盘 20 / 图标遮罩 16 / 中心偏移 16.6,-16.2 均为 31 基准）。
    function btn.ApplyRingSize()
        local size = F.GroupButtonSize()
        local k = size / F.RING_BASE_SIZE
        btn:SetSize(size, size)
        ring:SetSize(53 * k, 53 * k)
        disc:SetSize(20 * k, 20 * k)
        mask:SetSize(16 * k, 16 * k)
        icon:SetSize(16 * k, 16 * k)
        disc:SetPoint("CENTER", btn, "TOPLEFT", 16.6 * k, -16.2 * k)
        mask:SetPoint("CENTER", btn, "TOPLEFT", 16.6 * k, -16.2 * k)
        icon:SetPoint("CENTER", btn, "TOPLEFT", 16.6 * k, -16.2 * k)
    end
    btn.ApplyRingSize()
    btn:SetScript("OnEnter", function(self) if self._overAtlas then self._icon:SetAtlas(self._overAtlas) end end)
    btn:SetScript("OnLeave", function(self) if self._upAtlas then self._icon:SetAtlas(self._upAtlas) end end)
    btn:SetScript("OnMouseDown", function(self) if self._downAtlas then self._icon:SetAtlas(self._downAtlas) end end)
    btn:SetScript("OnMouseUp", function(self)
        local atlas = self:IsMouseOver() and self._overAtlas or self._upAtlas
        if atlas then self._icon:SetAtlas(atlas) end
    end)
    if onClick then
        btn:SetScript("OnClick", function(self) onClick(self) end)
    end
    return btn
end

return M
