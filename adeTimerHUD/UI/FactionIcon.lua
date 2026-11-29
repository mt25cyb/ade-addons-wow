--[==[ adeTimerHUD / UI/FactionIcon.lua — 阵营图标与右键菜单

从原 Modules/TimerUI.lua（r039）拆分（r040）。导出 ns.timerIcon 供 Clock.lua 定位。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local UICommon = ns.UICommon
local L = ns.L or {}

local ICON_SIZE = 28
local icon, iconTex, iconHighlight

-- 菜单行定义必须前置于 OnClick 闭包（r015 教训）
local MENU_ROWS = {
    { key = "stopwatch", label = "MENU_STOPWATCH" },
    { key = "countdown", label = "MENU_COUNTDOWN" },
    { key = "dungeon", label = "MENU_DUNGEON" },
    { key = "combat", label = "MENU_COMBAT" },
    { key = "records", label = "MENU_RECORDS" },
    { key = "settings", label = "MENU_SETTINGS" },
}

local function RefreshIconVisual()
    if not icon or not iconTex then return end
    local cfg = UICommon.Settings().icon or {}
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
    icon = CreateFrame("Button", "AdeTimerHudFactionIcon", parent, "BackdropTemplate")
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

    icon:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    icon:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            local kit = ns.UIKit or (GetBlizzOptionsFrame and GetBlizzOptionsFrame("ade_UIKit", true))
            if kit and kit.ShowContextMenu then
                kit.ShowContextMenu(self, function(rows)
                    rows:Title(L.MENU_TITLE)
                    rows:Divider()
                    for _, def in ipairs(MENU_ROWS) do
                        if def.key ~= "records" and def.key ~= "settings" then
                            rows:Checkbox(L[def.label], function()
                                local cfg = UICommon.Settings().panels or {}
                                return cfg[def.key] and cfg[def.key].enabled == true
                            end, function()
                                ns.TimerUI.TogglePanel(def.key)
                                ns.RefreshOptions()
                            end)
                        end
                    end
                    rows:Divider()
                    rows:Checkbox(L.MENU_CLOCK_LOCK, function()
                        return UICommon.Settings().frameLocked == true
                    end, function()
                        local s = UICommon.Settings()
                        s.frameLocked = not s.frameLocked
                        if ns.Clock and ns.Clock.ApplyLock then ns.Clock.ApplyLock() end
                        ns.RefreshOptions()
                    end)
                    for _, def in ipairs(MENU_ROWS) do
                        if def.key == "records" or def.key == "settings" then
                            rows:Action(L[def.label], def.key == "settings" and ns.OpenSettings or ns.TimerUI.ToggleRecords,
                                { disabledInCombat = def.key == "settings" })
                        end
                    end
                    rows:Divider()
                    rows:Close()
                end)
            end
        else
            ns.TimerUI.ToggleRecords()
        end
    end)
    icon:SetScript("OnEnter", function()
        icon.__hovered = true
        RefreshIconVisual()
        GameTooltip:SetOwner(icon, "ANCHOR_LEFT")
        GameTooltip:AddLine(L.ICON_TIP or "Left-click: records | Right-click: menu")
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave", function()
        icon.__hovered = false
        RefreshIconVisual()
        GameTooltip:Hide()
    end)
    ns.timerIcon = icon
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
