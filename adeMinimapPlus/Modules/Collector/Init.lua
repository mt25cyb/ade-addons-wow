-- adeMinimapPlus / Modules/Flyout/Init.lua — 收纳组合入口（消费 State/Grow/Decorations/Scan/HideTrack/Panel/ToggleBtn）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local mod = {}
ns.Modules.Collector = mod

local poll
local applied = false

function mod.Init()
    F.CreateCollectorToggle()
    applied = true
    poll = CreateFrame("Frame")
    poll:RegisterEvent("ADDON_LOADED")
    poll:SetScript("OnEvent", function()
        local s = ns.db and ns.db.settings
        if not s then return end
        C_Timer.After(0.1, function()
            F.HideAllMinimapButtons()
            F.InvalidateCollector()
            if F.collectorPanel and F.collectorPanel:IsShown() then F.BuildCollectorContents() end
        end)
    end)
end

function mod.Apply(s)
    if not applied then return end
    local enabled = s and s.collectorEnabled
    if enabled == false then
        F.HideCollectorPanel()
        return
    end
    F.HideAllMinimapButtons()
    F.InvalidateCollector()
end

return mod
