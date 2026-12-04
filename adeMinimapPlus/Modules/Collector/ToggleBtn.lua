-- adeMinimapPlus / Modules/Flyout/ToggleBtn.lua — 三条杠收纳触发按钮
-- 与按钮行其他按钮外观统一：原生圆环（MiniMap-TrackingBorder + UI-Minimap-Background）+ 三条杠图标。
-- 点击/事件照 EUI Flyout.lua:620-701；外观照 EUI _ClassicRingButton（Layout.lua:618-667）。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local GetFFD = F.GetFFD

function F.CreateCollectorToggle()
    if F.collectorToggle then return F.collectorToggle end
    local btn = CreateFrame("Button", nil, Minimap)
    btn:SetSize(31, 31)
    btn:SetFrameLevel(Minimap:GetFrameLevel() + 10)
    btn:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMLEFT", 0, 0)
    btn:EnableMouse(true)
    btn._indicatorKey = "_collectorToggle"

    -- 原生圆环外观（与 RingButton.lua 一比一）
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
    local mask = btn:CreateMaskTexture()
    mask:SetTexture(130937, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetSize(16, 16)
    mask:SetPoint("CENTER", btn, "TOPLEFT", 16.6, -16.2)
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(16, 16)
    icon:SetPoint("CENTER", btn, "TOPLEFT", 16.6, -16.2)
    icon:SetAtlas("Map-Filter-Button")   -- 三条杠图标
    icon:AddMaskTexture(mask)

    btn:SetScript("OnClick", function(self)
        if GetFFD(self).freeMoveJustDragged then return end
        F.ToggleCollectorPanel()
    end)
    btn:SetScript("OnEnter", function(self)
        if F.collectorPanel and F.collectorPanel:IsShown() then return end
        if not GetFFD(self).freeMoveJustDragged then
            GameTooltip:SetOwner(self, "ANCHOR_" .. string.upper(F.Grow.TT()))
            GameTooltip:SetText(ns.L and ns.L.SECTION_FLYOUT or "Addon Buttons", 1, 1, 1)
            GameTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    btn:HookScript("OnShow", function(self)
        if not self:IsMouseEnabled() then self:EnableMouse(true) end
    end)
    F.collectorToggle = btn
    F.collectorOwnedFrames[btn] = true
    return btn
end

return F
