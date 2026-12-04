--[==[ ADE_TimePanel / UI/FactionIcon.lua — 阵营图标 + 设置入口
对齐 adeTimerHUD v6.5-r072 的图标交互（去掉其记录面板等非时钟入口）：
· 左键开合设置面板；右键弹暴雪原生 MenuUtil.CreateContextMenu（锁定/设置/关闭）。
· 图标外观/锚点由 Clock 负责；本文件只管建图标、显隐/透明度、交互、Tooltip。
· 导出 ns.icon 供 Clock 预留左列宽度并锚定（对应 adeTimerHUD 的 ns.timerIcon）。
]==]
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns

local ICON_SIZE = 28
local icon, iconTex, iconHighlight

local M = {}
ns.UI_FactionIcon = M

local function Settings()
    return ns.db and ns.db.settings or nil
end

local function RefreshIconVisual()
    if not icon or not iconTex then return end
    local cfg = Settings() and Settings().icon or {}
    -- 仅 ALWAYS / HOVER 两态；旧档残留 HIDDEN 按 ALWAYS 处理。
    local mode = cfg.mode == "HOVER" and "HOVER" or "ALWAYS"
    icon:Show()
    local hovered = icon.__hovered == true
    if mode == "HOVER" then
        iconTex:SetAlpha(hovered and 1 or 0)
    else
        iconTex:SetAlpha(hovered and 1 or 0.85)
    end
    iconHighlight:SetShown(hovered)
end

local function UpdateAtlas()
    if not iconTex then return end
    local _, faction = UnitFactionGroup("player")
    iconTex:SetAtlas(faction == "Horde" and "HordeSymbol" or "AllianceSymbol")
end

--- 右键菜单：暴雪原生菜单系统（Blizzard_Menu/MenuUtil.lua:151 CreateContextMenu）。
--- 时钟面板相关项：锁定时间面板、打开设置、关闭；不含 adeTimerHUD 的记录/其它面板入口。
function M.OpenContextMenu(owner)
    local L = ns.L or {}
    MenuUtil.CreateContextMenu(owner, function(_, root)
        root:CreateTitle(L.MENU_TITLE or "Time Panel")
        root:CreateDivider()
        root:CreateCheckbox(L.MENU_CLOCK_LOCK or "Lock time panel", function()
            local s = Settings()
            return s and s.frameLocked == true
        end, function()
            local s = Settings()
            if not s then return end
            s.frameLocked = not s.frameLocked
            if ns.Clock and ns.Clock.ApplyLock then ns.Clock.ApplyLock() end
            ns.RefreshSettings()
        end)
        root:CreateButton(L.MENU_SETTINGS or "Settings", function()
            if ns.ToggleSettings then ns.ToggleSettings() end
        end)
        -- 原生菜单按 ESC / 点击外部即关闭，无需自建「关闭」项。
    end)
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

    icon:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    icon:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            M.OpenContextMenu(self)
        elseif ns.ToggleSettings then
            ns.ToggleSettings()
        end
    end)
--- 共用 tooltip 内容行；标题行由 MinimapButton 碎片统一设置为插件名。
function M.AppendTooltip(owner)
    GameTooltip:AddLine(ns.L and ns.L.ICON_TIP or "Left-click: settings | Right-click: menu")
    -- 时间数据 tooltip：服务器/本地时间（自 EnhanceQoL Stream_Time 移植，排除副本与重置行）。
    local s = Settings() or {}
    if ns.TimeTooltip and ns.TimeTooltip.Append then
        ns.TimeTooltip.Append(owner, { use24 = s.use24 == true, showSeconds = false })
    end
end

--- 阵营图标自身 tooltip：设置 owner → 追加内容 → 显示。
function M.ShowTooltip(owner, anchor)
    GameTooltip:SetOwner(owner, anchor or "ANCHOR_LEFT")
    M.AppendTooltip(owner)
    GameTooltip:Show()
end

    icon:SetScript("OnEnter", function()
        icon.__hovered = true
        RefreshIconVisual()
        M.ShowTooltip(icon, "ANCHOR_LEFT")
    end)
    icon:SetScript("OnLeave", function()
        icon.__hovered = false
        RefreshIconVisual()
        GameTooltip:Hide()
    end)
    ns.icon = icon
    RefreshIconVisual()
end

M.Build = Build
function M.Apply()
    if not icon then return end
    UpdateAtlas()
    RefreshIconVisual()
end
return M
