-- adeMinimapPlus / Modules/Flyout/Init.lua — 收纳组合入口（消费 State/Grow/Decorations/Scan/HideTrack/Panel/ToggleBtn）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local mod = {}
ns.Modules.Collector = mod

local poll
local applied = false

-- 延迟创建的 LibDBIcon 图标：照 HidingBar.lua:1132-1139 的 ldbi_add 做法，
-- 直接用回调传入的 button 对象收纳，不依赖重扫（重扫可能因按钮还没挂到扫描源而漏掉）。
local function OnLibIconCreated(_, button, name)
  local s = ns.db and ns.db.settings
  if not s or s.collectorEnabled == false then return end
  C_Timer.After(0.1, function()
    -- 新按钮可能刚创建还没进扫描源：登记意图并主动收纳（HidingBar ldbi_add 同款）。
    if button and type(button) == "table" and button.GetParent and button:GetParent() == Minimap then
      if F._addonVisible[button] == nil then F._addonVisible[button] = button:IsShown() end
      if F.HideMinimapChild then F.HideMinimapChild(button) end
    end
    F.HideAllMinimapButtons()
    F.InvalidateCollector()
    if F.EnsureCollectorGuard then
      for btn in pairs(F.capturedButtons or {}) do F.EnsureCollectorGuard(btn) end
    end
    if F.collectorPanel and F.collectorPanel:IsShown() then F.BuildCollectorContents() end
  end)
end

function mod.Init()
    F.CreateCollectorToggle()
    applied = true
    -- b054：照 HidingBar.lua:690-693，Init 时先主动抓取已存在的按钮，
    -- 不依赖 Apply/事件——这是「初入游戏全部不收纳」的直接修复。
    if F.HideAllMinimapButtons then F.HideAllMinimapButtons() end
    poll = CreateFrame("Frame")
    poll:RegisterEvent("ADDON_LOADED")
    poll:RegisterEvent("PLAYER_LOGIN")
    poll:RegisterEvent("LOADING_SCREEN_DISABLED")
    poll:SetScript("OnEvent", function(_, event, addon)
        local s = ns.db and ns.db.settings
        if not s then return end
        if event == "ADDON_LOADED" then
            -- b025：ATT 手动路径（无 LibDBIcon）在应用加载后才延迟建按钮。
            if addon == "AllTheThings" then C_Timer.After(0.3, OnLibIconCreated) end
            OnLibIconCreated()
        elseif event == "PLAYER_LOGIN" then
            -- b051：加载屏结束后 ATT 等插件在 LOADING_SCREEN_DISABLED 才 SetPoint 改位
            -- （Minimap Button.lua:145-147）。分批重扫覆盖晚建/晚改位的按钮（MBB 3/10/20/90s 同款）。
            C_Timer.After(3, OnLibIconCreated)
            C_Timer.After(10, OnLibIconCreated)
            C_Timer.After(20, OnLibIconCreated)
        elseif event == "LOADING_SCREEN_DISABLED" then
            C_Timer.After(0.5, OnLibIconCreated)
            C_Timer.After(2, OnLibIconCreated)
        end
    end)
    -- b050：ticker 升级为「状态复核」——不只补 void，还复位 alpha/锚点/显隐
    -- （HidingBar unsetHooks 清除实例字段后的每个窗口都能自愈）。
    C_Timer.NewTicker(0.8, function()
        local s = ns.db and ns.db.settings
        if not s or s.collectorEnabled == false or not F.VerifyCollectorGuard then return end
        -- b057：扫描并接管新出现的按钮（ATT 等 LibDBIcon_IconCreated 回调漏掉时兜底）。
        -- HidingBar 也有 1s 延迟重扫（HidingBar.lua:695-704）同款兜底。
        if F.GatherMinimapButtons then
            F.GatherMinimapButtons()
            for _, btn in ipairs(F.cachedAddonButtons or {}) do
                if not F.btnParams[btn] and not F.IsUngrouped(btn) and F.CollectorAddMButton then
                    F.CollectorAddMButton(btn)
                end
            end
        end
        for btn in pairs(F.capturedButtons or {}) do
            F.EnsureCollectorGuard(btn)
            F.VerifyCollectorGuard(btn)
        end
    end)
    -- LibDBIcon 自身暴露 RegisterCallback（KiwiMBC.lua:918 / MinimapButtonDrawer Core.lua:1165-1168），
    -- 不是 EventRegistry。adeMinimapPlus 不内置 LibDBIcon，用 LibStub 软探测。
    if LibStub and LibStub.GetLibrary then
        local ok, libDBIcon = pcall(LibStub.GetLibrary, LibStub, "LibDBIcon-1.0")
        if ok and libDBIcon and libDBIcon.RegisterCallback then
            if F.CollectorLDBIAdd then
                libDBIcon:RegisterCallback(poll, "LibDBIcon_IconCreated", F.CollectorLDBIAdd)
            else
                libDBIcon:RegisterCallback(poll, "LibDBIcon_IconCreated", OnLibIconCreated)
            end
        end
    end
end

function mod.Apply(s)
    if not applied then return end
    local enabled = s and s.collectorEnabled
    if enabled == false then
        F.HideCollectorPanel()
        -- B3：禁用收纳时把已收纳按钮还原到原父级/锚点，避免按钮永久留在面板里。
        F.ReleaseAllButtons()
        return
    end
    F.HideAllMinimapButtons()
    F.InvalidateCollector()
    -- b055：Init 抓取时 panel 未创建、reparent 被跳过；这里补做批量 reparent
    -- （HidingBar.lua:790-811 init→updateBars 两段式），否则按钮留在 Minimap 需点开关才收纳。
    if F.CollectorReparentAll then F.CollectorReparentAll() end
    -- b025：设置变更（如 Masque 开关）时若面板正开着，立即重建以应用新外观。
    if F.collectorPanel and F.collectorPanel:IsShown() then F.BuildCollectorContents() end
end

return mod
