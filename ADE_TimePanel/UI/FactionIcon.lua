--[==[ ADE_TimePanel / UI/FactionIcon.lua — 阵营图标 + 设置入口
从 adeTimerHUD/UI/FactionIcon.lua:41-60,93-115 精简：图标外观/锚点由 Clock 负责；
本文件只管建图标、显隐/透明度、左键开合设置面板（右键不再注册）、Tooltip。
导出 ns.icon 供 Clock 预留左列宽度并锚定（对应原 ns.timerIcon）。
]==]
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns

local ICON_SIZE = 28
local icon, iconTex, iconHighlight

local function Settings()
    return ns.db and ns.db.settings or nil
end

local function RefreshIconVisual()
    if not icon or not iconTex then return end
    local cfg = Settings() and Settings().icon or {}
    local mode = cfg.mode or "ALWAYS"
    if mode == "HIDDEN" then icon:Hide(); return end
    icon:Show()
    local hovered = icon.__hovered == true
    local alpha = tonumber(cfg.alpha) or 1
    if mode == "HOVER" then
        iconTex:SetAlpha(hovered and 1 or 0)
    else
        iconTex:SetAlpha(hovered and math.min(1, alpha + 0.25) or math.max(0, math.min(1, alpha)))
    end
    iconHighlight:SetShown(hovered and mode ~= "HIDDEN")
end

local function UpdateAtlas()
    if not iconTex then return end
    local _, faction = UnitFactionGroup("player")
    iconTex:SetAtlas(faction == "Horde" and "HordeSymbol" or "AllianceSymbol")
end

local function Build()
    local parent = ns.clockFrame
    if not parent then return end
    icon = CreateFrame("Button", "AdeTimePanelFactionIcon", parent, "BackdropTemplate")
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:EnableMouse(true)
    icon:SetFrameLevel(parent:GetFrameLevel() + 5)
    iconTex = icon:CreateTexture(nil, "ARTWORK")
    iconTex:SetAllPoints(icon)
    iconHighlight = icon:CreateTexture(nil, "OVERLAY")
    iconHighlight:SetAllPoints(icon)
    iconHighlight:SetTexture("Interface\\Buttons\\UI-Common-MouseHilight")
    iconHighlight:SetBlendMode("ADD")
    iconHighlight:Hide()
    UpdateAtlas()

    icon:RegisterForClicks("LeftButtonUp")
    icon:SetScript("OnClick", function()
        if ns.ToggleSettings then ns.ToggleSettings() end
    end)
    icon:SetScript("OnEnter", function()
        icon.__hovered = true
        RefreshIconVisual()
        GameTooltip:SetOwner(icon, "ANCHOR_LEFT")
        GameTooltip:AddLine(ns.L and ns.L.ICON_TIP or "Open settings panel")
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave", function()
        icon.__hovered = false
        RefreshIconVisual()
        GameTooltip:Hide()
    end)
    ns.icon = icon
    RefreshIconVisual()
end

local M = {}
M.Build = Build
function M.Apply()
    if not icon then return end
    UpdateAtlas()
    RefreshIconVisual()
end
ns.UI_FactionIcon = M
return M
