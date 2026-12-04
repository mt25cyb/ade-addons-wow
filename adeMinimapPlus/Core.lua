-- adeMinimapPlus / Core.lua — 装配与 ApplyAll（v7r2）
-- 模块以 ns.Modules.<name> = { Init=fn, Apply=fn } 注册，Core 统一驱动。
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns

ns.Modules = ns.Modules or {}

local initialized = false
local applied = false

function ns.ApplyAll()
    if not ns.db then ns:Init() end
    local s = ns.db.settings
    if ns.UI_MinimapIcon and ns.UI_MinimapIcon.Apply then ns.UI_MinimapIcon.Apply() end
    for _, mod in pairs(ns.Modules) do
        if mod.Apply then
            local ok, err = pcall(mod.Apply, s)
            if not ok and _G.defaultHandler then
                _G.defaultHandler("adeMinimapPlus ApplyAll: " .. tostring(err))
            end
        end
    end
end

function ns:Init()
    if initialized then return end
    initialized = true
    if ns.InitDB then ns.InitDB() end
    if ns.UI_MinimapIcon and ns.UI_MinimapIcon.Build then ns.UI_MinimapIcon.Build() end
    for _, mod in pairs(ns.Modules) do
        if mod.Init then
            local ok, err = pcall(mod.Init)
            if not ok and _G.defaultHandler then
                _G.defaultHandler("adeMinimapPlus Init: " .. tostring(err))
            end
        end
    end
    ns.ApplyAll()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        self:UnregisterEvent(event)
        ns:Init()
    end
end)

function ns.GetSettingsFrame()
    return ns.SettingsFrame
end
