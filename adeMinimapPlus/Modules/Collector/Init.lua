-- adeMinimapPlus / Modules/Flyout/Init.lua — 收纳组合入口（消费 State/Grow/Decorations/Scan/HideTrack/Panel/ToggleBtn）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local mod = {}
ns.Modules.Collector = mod

local poll
local applied = false

-- 延迟创建的 LibDBIcon 图标需要回调兜底（借鉴 KiwiMBC KiwiMBC.lua:795-806、918）。
local function OnLibIconCreated()
    local s = ns.db and ns.db.settings
    if not s or s.collectorEnabled == false then return end
    C_Timer.After(0.1, function()
        F.HideAllMinimapButtons()
        F.InvalidateCollector()
        if F.collectorPanel and F.collectorPanel:IsShown() then F.BuildCollectorContents() end
    end)
end

function mod.Init()
    F.CreateCollectorToggle()
    applied = true
    poll = CreateFrame("Frame")
    poll:RegisterEvent("ADDON_LOADED")
    poll:SetScript("OnEvent", function()
        local s = ns.db and ns.db.settings
        if not s then return end
        OnLibIconCreated()
    end)
    -- LibDBIcon 自身暴露 RegisterCallback（KiwiMBC.lua:918 / MinimapButtonDrawer Core.lua:1165-1168），
    -- 不是 EventRegistry。adeMinimapPlus 不内置 LibDBIcon，用 LibStub 软探测。
    if LibStub and LibStub.GetLibrary then
        local ok, libDBIcon = pcall(LibStub.GetLibrary, LibStub, "LibDBIcon-1.0")
        if ok and libDBIcon and libDBIcon.RegisterCallback then
            libDBIcon:RegisterCallback(poll, "LibDBIcon_IconCreated", OnLibIconCreated)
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
end

return mod
