-- adeMinimapPlus / Modules/HideButtons.lua — 三个隐藏开关（活动按钮/资料片按钮/插件隔间）
-- 两个暴雪按钮都靠「事件/回调 → 重设显隐」复活，裸 Hide() 会被撤销；
-- 彻底隐藏 = 掐断事件 + 掐断 EventRegistry 回调 + 覆盖刷新函数 + Hide()。

local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local mod = {}
ns.Modules.HideButtons = mod

-------------------------------------------------------------------------------
-- 活动按钮（ExternalEventURLMinimapButton）
-- 原生：Blizzard_Minimap/Shared/ExternalEventURLMinimapButton.lua:41-52
--   OnLoad: RegisterEvent("EXTERNAL_EVENT_URL_CHANGED")
--           EventRegistry:RegisterCallback("Minimap.OnScaleUpdated", self.UpdateTransform, self)
--   Refresh():114-125 无条件 SetShown(canShow and hasURL)
-------------------------------------------------------------------------------
local function HideExternalEventButton()
    local btn = MinimapBackdrop and MinimapBackdrop.ExternalEventURLButton
    if not btn then return end
    if btn.UnregisterAllEvents then btn:UnregisterAllEvents() end
    btn.UpdateTransform = function() end
    btn.Refresh = function() end          -- 掐断 Refresh→SetShown 复活路径
    btn:Hide()
end

--- Plumber 兼容检测：先查插件加载态，再查替换按钮存在且可见（用户确认的顺序）。
--- Plumber 1.9.6d（Plumber.toc）加载名 = "Plumber"；
--- 替换按钮 = PlumberLandingPageMinimapButton（Modules/ExpansionLandingPage/MinimapButton.lua）。
--- 返回 Plumber 资料片按钮真正显示的那个 frame：
--- Plumber 默认用 LibDBIcon（dataObjectName="PlumberLandingButton" → 全局 LibDBIcon10_PlumberLandingButton，
--- MinimapButton.lua:1161,1260；LibDBIcon-1.0.lua:252），禁用该模式时才用 XML 按钮（MinimapButton.xml:4）。
function mod.GetPlumberButton()
    if not (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("Plumber")) then return nil end
    local lib = _G.LibDBIcon10_PlumberLandingButton
    if lib and lib.IsShown and lib:IsShown() then return lib end
    local xml = _G.PlumberLandingPageMinimapButton
    if xml and xml.IsShown and xml:IsShown() then return xml end
    return nil
end

function mod.IsPlumberActive()
    return mod.GetPlumberButton() ~= nil
end

--- 资料片按钮（或 Plumber 替换按钮）当前是否显示——供按钮组定位避让与设置禁用判定。
function mod.IsFolioVisible()
    if mod.IsPlumberActive() then return true end
    local btn = _G.ExpansionLandingPageMinimapButton
    return (btn and btn:IsShown()) or false
end

-------------------------------------------------------------------------------
-- 资料片按钮（ExpansionLandingPageMinimapButton）
-- 原生：Blizzard_Minimap/Mainline/Minimap.lua:975-986,1005-1031,1053-1063
--   OnLoad: EventRegistry:RegisterCallback("ExpansionLandingPage.OverlayChanged", self.OnOverlayChanged, self)
--           Garrison 模式还注册 12 个 GarrisonLandingPageEvents 帧事件（:960-973,983）
--   OnOverlayChanged():1053 → RefreshButton(force)
--   RefreshButton():1005 → SetBestLandingPageMode() → Hide()/Show()（:1023-1029）
-- 与活动按钮同源：事件/回调驱动无条件重设显隐；但掐断目标不同：
--   UnregisterAllEvents + UnregisterCallback("ExpansionLandingPage.OverlayChanged")
--   + 覆盖 RefreshButton/OnOverlayChanged/HandleGarrisonEvent 三个会 Show 的入口。
-------------------------------------------------------------------------------
-- 保存原生刷新入口（b014：取消隐藏时必须能恢复，否则按钮永久无法再显示）。
local folioOrig = nil

local function SaveFolioOrig(btn)
    if folioOrig then return end
    folioOrig = {
        RefreshButton = btn.RefreshButton,
        OnOverlayChanged = btn.OnOverlayChanged,
        HandleGarrisonEvent = btn.HandleGarrisonEvent,
    }
end

local function HideExpansionLandingPage()
    -- Plumber 接管资料片按钮时不执行隐藏（保留设置值）。
    if mod.IsPlumberActive() then return true end
    local btn = _G.ExpansionLandingPageMinimapButton
    if not btn then return false end
    SaveFolioOrig(btn)

    -- 帧事件（GarrisonLandingPageEvents:960-973，OnEvent:1047）
    if btn.UnregisterAllEvents then btn:UnregisterAllEvents() end

    -- EventRegistry 回调（OnLoad:976）
    if EventRegistry and EventRegistry.UnregisterCallback then
        EventRegistry:UnregisterCallback("ExpansionLandingPage.OverlayChanged", btn)
    end

    -- 覆盖会重新 Show 的入口（原生定义 Minimap.lua:1005/1053/1243）
    btn.RefreshButton = function() end
    btn.OnOverlayChanged = function() end
    btn.HandleGarrisonEvent = function() end

    -- OnShow 兜底：任何漏掉的 Show 路径都被压住；按当前开关判定（取消隐藏后不再压）。
    if not btn._ampHideHooked then
        btn._ampHideHooked = true
        btn:HookScript("OnShow", function(self)
            local s = ns.db and ns.db.settings
            if s and s.hideExpansionButton then self:Hide() end
        end)
    end

    btn:Hide()
    return true
end

--- 取消「隐藏资料片按钮」：恢复原生刷新入口并请求暴雪重新显示。
--- 原生 RefreshButton(true)（Minimap.lua:1005-1031）会 SetBestLandingPageMode + UpdateIcon + Show。
local function RestoreExpansionLandingPage()
    if mod.IsPlumberActive() then return end
    local btn = _G.ExpansionLandingPageMinimapButton
    if not btn then return end
    if folioOrig then
        btn.RefreshButton = folioOrig.RefreshButton
        btn.OnOverlayChanged = folioOrig.OnOverlayChanged
        btn.HandleGarrisonEvent = folioOrig.HandleGarrisonEvent
    end
    if btn.RefreshButton then btn:RefreshButton(true) end
end

-------------------------------------------------------------------------------
-- 插件隔间（AddonCompartmentFrame）：挂到隐藏帧或恢复到暴雪角点
-------------------------------------------------------------------------------
local function ParkCompartment(hide)
    local btn = _G.AddonCompartmentFrame
    if not btn then return end
    if hide then
        if not mod._hidden then mod._hidden = CreateFrame("Frame"); mod._hidden:Hide() end
        btn:SetParent(mod._hidden)
    else
        if mod._origParent then
            btn:SetParent(mod._origParent)
        else
            btn:SetParent(Minimap)
            btn:SetFrameStrata("HIGH")
            btn:SetFrameLevel(Minimap:GetFrameLevel() + 10)
            btn:ClearAllPoints()
            btn:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", 0, 0)
            btn:SetAlpha(1)
            btn:EnableMouse(true)
        end
    end
end

-- 资料片按钮可能迟到加载（Blizzard_ExpansionLandingPage），需多次重试。
local retry = 0
local function TryHideFolio()
    -- 只在该开关确实启用时才尝试隐藏（b014：取消隐藏后不再重复压制）。
    local s = ns.db and ns.db.settings
    if not s or not s.hideExpansionButton then return end
    if _G.ExpansionLandingPageMinimapButton then
        if HideExpansionLandingPage() then return end
    end
    retry = retry + 1
    if retry <= 10 then C_Timer.After(1, TryHideFolio) end
end

function mod.Init()
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:SetScript("OnEvent", function(self, event)
        self:UnregisterEvent(event)
        mod.Apply(ns.db and ns.db.settings)
    end)
    -- 按开关决定是否尝试（Plumber/资料片按钮可能迟到加载）。
    TryHideFolio()
end

function mod.Apply(s)
    if not s then return end
    if s.hideActivityButton then HideExternalEventButton() end
    if s.hideExpansionButton then
        if not HideExpansionLandingPage() then TryHideFolio() end
    else
        RestoreExpansionLandingPage()
    end
    ParkCompartment(s.hideCompartmentButton)
end

return mod
