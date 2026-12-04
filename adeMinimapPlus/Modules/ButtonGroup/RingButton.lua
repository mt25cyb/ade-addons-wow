-- adeMinimapPlus / Modules/ButtonGroup/RingButton.lua — 原生圆环按钮工厂（单功能）
-- 一比一复刻 EUI 10.0.7 _ClassicRingButton（Layout.lua:618-667）。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local M = {}
ns.ButtonGroup = ns.ButtonGroup or {}
local BR = ns.ButtonGroup

--- 创建带原生圆环外观的小地图按钮。
---@param key string 稳定键（存档/标识）
---@param upAtlas string 常态 atlas
---@param overAtlas string|nil 悬停 atlas
---@param downAtlas string|nil 按下 atlas
---@param onClick fun|nil 点击回调
---@return Button
function BR.CreateRingButton(key, upAtlas, overAtlas, downAtlas, onClick)
    -- EUI _ClassicRingButton:620 固定 31×31（interactableBtnSize 只用于命中区，不用于环按钮外观）。
    local btn = CreateFrame("Button", nil, Minimap)
    btn:SetSize(31, 31)
    btn:SetFrameLevel(Minimap:GetFrameLevel() + 20)
    btn:EnableMouse(true)
    btn._indicatorKey = key

    -- 原生圆环 + 圆盘 + 高亮（照 EUI _ClassicRingButton:620-643）
    local ring = btn:CreateTexture(nil, "OVERLAY")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetSize(53, 53)
    ring:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    local disc = btn:CreateTexture(nil, "BACKGROUND")
    disc:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    disc:SetSize(20, 20)
    disc:SetPoint("CENTER", btn, "TOPLEFT", 16.6, -16.2)
    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    hl:SetBlendMode("ADD")
    hl:SetAllPoints(btn)
    -- 圆形遮罩：暴雪原生 130937（EUI 用自备 circle_mask.tga）
    local mask = btn:CreateMaskTexture()
    mask:SetTexture(130937, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetSize(16, 16)
    mask:SetPoint("CENTER", btn, "TOPLEFT", 16.6, -16.2)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(16, 16)
    icon:SetPoint("CENTER", btn, "TOPLEFT", 16.6, -16.2)
    if upAtlas then icon:SetAtlas(upAtlas) end
    icon:AddMaskTexture(mask)
    btn._icon = icon
    btn._upAtlas = upAtlas
    btn._overAtlas = overAtlas
    btn._downAtlas = downAtlas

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
