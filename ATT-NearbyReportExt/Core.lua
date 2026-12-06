-- ATT-NearbyReportExt / Core.lua — 挂钩 ATT 聊天输出，驱动目标信息面板与清单
-- 核心原则：ATT 聊天输出一条，本插件弹一条；内容直接取自 ATT 输出的 link 原文。
-- 依据：AllTheThings/lib/Print.lua:9-11（app.print）、
--       src/Modules/Vignette.lua:292-325,325-348、src/Commands.lua:85-112。
local addonName = ...
local ns = _G.ATTNearbyReportExt or {}
_G.ATTNearbyReportExt = ns
local L = ns.L
local Data, Popup = ns.Data, ns.Popup
local app
local originalPrint

--- 挂钩 ATT 的 app.print：首参为 NEARBY 时翻译为弹窗 + 清单条目。
--- ATT 已用 ReportedVignettes 去重（Vignette.lua:335,342），本插件不再自行去重。
local function InstallPrintHook(at)
    if originalPrint then return end
    originalPrint = at.print
    at.print = function(...)
        local first = select(1, ...)
        if first == at.L.NEARBY then
            local entry = Data.ParseLink(select(2, ...))
            if entry and ns.db and ns.Setting("enabled") then
                Data.Enrich(entry)
                Popup.Show(entry)
                if ns.List then ns.List.Add(entry) end
            end
        end
        return originalPrint(...)
    end
end

local function Print(msg)
    if _G.DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff00AAFF[ATT-NRE]|r " .. msg) end
end

local function SlashHandler(arg)
    local cmd = (arg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if cmd == "options" or cmd == "config" then
        if ns.OpenSettings then ns.OpenSettings() end
        return
    end
    if cmd == "list" then
        if ns.List then ns.List.Toggle() end
        return
    end
    if cmd == "clear" then Popup.Clear() return end
    if cmd == "clearlist" then
        if ns.List then ns.List.Clear() end
        return
    end
    Print(L.CMD_HELP)
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, loaded)
    if event ~= "ADDON_LOADED" then return end
    if loaded == "AllTheThings" then
        app = _G.ATTC
        if app then InstallPrintHook(app) end
        return
    end
    if loaded ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    ns.InitDB()
    if ns.RegisterSettings then ns.RegisterSettings() end
    Popup.Init()
    if ns.List then ns.List.Init() end
    if ns.Minimap then ns.Minimap.Init() end
    if _G.ATTC then InstallPrintHook(_G.ATTC) end
    SLASH_ATTNEARBYREPORTEXT1 = "/nre"
    SlashCmdList["ATTNEARBYREPORTEXT"] = SlashHandler
end)

-- Addon Compartment 全局入口（TOC AddonCompartmentFunc）
function ATTNearbyReportExt_OnAddonCompartmentClick()
    if ns.Minimap then ns.Minimap.OnAddonCompartmentClick() end
end
