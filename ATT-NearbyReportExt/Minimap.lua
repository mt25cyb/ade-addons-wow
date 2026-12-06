-- ATT-NearbyReportExt / Minimap.lua — 原生小地图按钮 + Addon Compartment 入口
-- 不依赖 LibDBIcon：挂 UIParent，按 Minimap 半径环绕定位，左键清单、右键设置。
local addonName = ...
local ns = _G.ATTNearbyReportExt or {}
_G.ATTNearbyReportExt = ns
local M = {}
ns.Minimap = M
local L = ns.L

local button
local angle = 220   -- 默认左下方向（度）

local function Place()
    if not button then return end
    local radius = (Minimap:GetWidth() or 140) * 0.5 + 12
    local rad = math.rad(angle)
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * radius, math.sin(rad) * radius)
end

local function Build()
    if button then return button end
    -- 父级必须是 Minimap：adeMinimapPlus 只扫描小地图容器的直接子帧
    -- （adeMinimapPlus/Modules/Collector/Scan.lua:57-64）；挂 UIParent 会导致无法收纳。
    button = CreateFrame("Button", "ATTNearbyReportExtMinimap", Minimap)
    button:SetSize(32, 32)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnDragStart", function(self)
        self.dragging = true
    end)
    button:SetScript("OnDragStop", function(self)
        self.dragging = nil
        local mx, my = Minimap:GetCenter()
        local px, py = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        px, py = px / scale, py / scale
        angle = math.deg(math.atan2(py - my, px - mx))
        ns.WriteSetting("minimapAngle", angle)
        Place()
    end)
    button:SetScript("OnUpdate", function(self)
        if not self.dragging then return end
        local mx, my = Minimap:GetCenter()
        local px, py = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        px, py = px / scale, py / scale
        angle = math.deg(math.atan2(py - my, px - mx))
        Place()
    end)

    -- 传统小地图样式（ADE !adeUtilKit/MinimapButton.lua:20-33 同款）：
    -- 圆形边框 MiniMap-TrackingBorder + 20×20 图标 + ZoomButton 高亮，无方形按钮底。
    button.icon = button:CreateTexture(nil, "BACKGROUND")
    button.icon:SetSize(20, 20)
    button.icon:SetPoint("CENTER")
    button.icon:SetAtlas(C_AddOns.GetAddOnMetadata(addonName, "IconAtlas")
        or "nameplates-icon-elite-silver")

    button.border = button:CreateTexture(nil, "OVERLAY")
    button.border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    button.border:SetSize(54, 54)
    button.border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)

    button.highlight = button:CreateTexture(nil, "OVERLAY")
    button.highlight:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    button.highlight:SetBlendMode("ADD")
    button.highlight:SetAllPoints(button)
    button.highlight:Hide()

    button:SetScript("OnClick", function(self, b)
        if b == "RightButton" then
            if ns.OpenSettings then ns.OpenSettings() end
        else
            if ns.List then ns.List.Toggle() end
        end
    end)
    button:SetScript("OnEnter", function(self)
        button.highlight:Show()
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(L.MINIMAP_TITLE)
        GameTooltip:AddLine(L.MINIMAP_HINT, 1, 0.82, 0)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        button.highlight:Hide()
        GameTooltip:Hide()
    end)

    angle = ns.Setting("minimapAngle") or angle
    Place()
    return button
end

function M.Init()
    if ns.Setting("showMinimap") == false then return end
    Build()
end

--- Addon Compartment 回调（TOC 声明 AddonCompartmentFunc）
function M.OnAddonCompartmentClick()
    if ns.List then ns.List.Toggle() end
end

return M
