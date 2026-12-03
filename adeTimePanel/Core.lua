-- ADE_TimePanel / Core.lua — 零依赖入口：存档合并 + 加载期 slash + ADDON_LOADED 装配
-- 范式实证 adeTimerHUD/Core.lua:32-104（去掉 UIKit 依赖，MergeDefaults 自实现）：
--   SetScript 必须先于 RegisterEvent（12.x 纪律）。
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
ns.name = addonName

local L = ns.L or {}
ns.L = L

function ns:Print(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("ADE TimePanel: " .. tostring(msg))
    end
end

-- 存档默认值深合并走 adeUtilKit/MergeDefaults（碎片化共享库）。
local MergeDefaults = ns.MergeDefaults

local function EnsureSettings()
    local db = _G.ADEDB_TIMEPANEL
    if type(db) ~= "table" then db = {}; _G.ADEDB_TIMEPANEL = db end
    if type(db.settings) ~= "table" then db.settings = {} end
    if ns.defaults then MergeDefaults(db.settings, ns.defaults.settings) end
    ns.db = db
end

local function DeepCopy(tbl)
    if type(tbl) ~= "table" then return tbl end
    local out = {}
    for key, value in pairs(tbl) do out[key] = DeepCopy(value) end
    return out
end

--- 恢复默认设置：整份 settings 用默认值替换（含 position），并重排时钟/阵营图标与设置页控件。
function ns.ResetAllSettings()
    if not ns.db then return end
    ns.db.settings = DeepCopy(ns.defaults and ns.defaults.settings or {})
    if ns.Clock and ns.Clock.ApplyAll then ns.Clock.ApplyAll() end
    if ns.UI_FactionIcon and ns.UI_FactionIcon.Apply then ns.UI_FactionIcon.Apply() end
    if ns.UI_MinimapIcon and ns.UI_MinimapIcon.Apply then ns.UI_MinimapIcon.Apply() end
    ns.RefreshSettings()
end

local initialized = false
function ns:Init()
    if initialized then return end
    initialized = true
    EnsureSettings()
    ns.Clock.Init()
    ns.UI_FactionIcon.Build()
    if ns.UI_MinimapIcon then ns.UI_MinimapIcon.Build() end
    -- 图标 Build 后重排一次，Clock 才能预留图标宽度（adeTimerHUD/TimerUI.lua:84 同款）
    ns.Clock.ApplyAll()
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= addonName then return end
        ns:Init()
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        -- 进入世界后字体度量/屏幕尺寸稳定，重排一次
        if ns.Clock and ns.Clock.ApplyAll then ns.Clock.ApplyAll() end
        if ns.UI_FactionIcon and ns.UI_FactionIcon.Apply then ns.UI_FactionIcon.Apply() end
        if ns.UI_MinimapIcon and ns.UI_MinimapIcon.Apply then ns.UI_MinimapIcon.Apply() end
    end
end)
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")

_G.SLASH_ADETIMEPANEL1 = "/atp"
_G.SLASH_ADETIMEPANEL2 = "/adeTimePanel"
SlashCmdList["ADETIMEPANEL"] = function(msg)
    if not ns.db then ns:Init() end
    local cmd = (msg or ""):lower():match("^%s*(%S*)") or ""
    if cmd == "" or cmd == "options" or cmd == "config" then
        ns.ToggleSettings()
    elseif cmd == "reset" then
        ns.Clock.ResetPosition()
        ns:Print(L.MSG_RESET_POSITION or "Clock position and scale reset.")
    else
        ns:Print(L.CMD_HELP or "Commands: /atp, /atp options, /atp reset")
    end
end
