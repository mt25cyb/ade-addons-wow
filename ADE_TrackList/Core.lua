--[==[ ADE_TrackList / Core.lua — 命名空间、存档、模块注册、slash、初始化编排
零外部依赖；设置窗源码以内置副本形式放在 UIKit/ 子目录，使用私有命名空间 ADE_TrackList_UIKit，不加载外部 ade_UIKit。
]==]
local addonName = ...
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns
local L = ns.L or {}

ns.Modules = ns.Modules or {}
ns.ProfKnowledge = ns.ProfKnowledge or {}
ns.title = C_AddOns.GetAddOnMetadata(addonName, "Title")
ns.version = C_AddOns.GetAddOnMetadata(addonName, "Version")

local registered = {}
local order = {}
ns.registeredModules = registered
ns.moduleOrder = order

--- 注册一个模块：{ key, title, icon, GetEntries, OnEnable, OnDisable, Refresh }
function ns.RegisterModule(spec)
    if not spec or not spec.key then return end
    if not registered[spec.key] and not spec.hiddenFromPanel then order[#order + 1] = spec.key end
    registered[spec.key] = spec
    ns.Modules[spec.key] = spec
end

function ns.GetModule(key)
    return registered[key]
end

--- 注销一个模块：资料片/技能线变化时移除不再满足条件的知识点模块。
function ns.UnregisterModule(key)
    if type(key) == "table" then key = key.key end
    if not key then return end
    registered[key] = nil
    ns.Modules[key] = nil
    for i = #order, 1, -1 do
        if order[i] == key then table.remove(order, i) end
    end
end

function ns.ModuleEnabled(key)
    if not ns.db then return false end
    if type(key) == "string" and (key == "profKnowledge" or key:match("^profKnowledge:")) and ns.Setting("modules.profKnowledge.enabled") == false then
        return false
    end
    local cfg = ns.db.settings.modules and ns.db.settings.modules[key]
    return cfg == nil or cfg.enabled ~= false
end

local function GetUIKit()
    if not _G.GetATLOptionsFrame then return nil end
    return _G.GetATLOptionsFrame("ADE_TrackList_UIKit", true)
end
ns.GetUIKit = GetUIKit

function ns.Setting(key)
    local cur = ns.db and ns.db.settings
    if type(key) ~= "string" then return nil end
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

function ns.WriteSetting(key, value)
    local cur = ns.db and ns.db.settings
    if type(cur) ~= "table" then return end
    local segs = {}
    for seg in key:gmatch("[^%.]+") do segs[#segs + 1] = seg end
    for i = 1, #segs - 1 do
        if type(cur[segs[i]]) ~= "table" then cur[segs[i]] = {} end
        cur = cur[segs[i]]
    end
    cur[segs[#segs]] = value
end

function ns.RefreshAll()
    if ns.EventTracker then ns.EventTracker.Invalidate() end
    if ns.ProfKnowledge and ns.ProfKnowledge.Sync then ns.ProfKnowledge.Sync() end
    if ns.Panel then ns.Panel.Render() end
    if ns.WorldMapOverlay then ns.WorldMapOverlay.Refresh() end
    if ns.RefreshSettings then ns.RefreshSettings() end
end

function ns.ApplyAll()
    if ns.Panel then ns.Panel.Apply() end
    if ns.Minimap then ns.Minimap.Apply() end
    ns.RefreshAll()
end

local function Print(msg)
    if not msg then return end
    DEFAULT_CHAT_FRAME:AddMessage("|cff00D9FF[" .. ns.title .. "]|r " .. tostring(msg))
end
ns.Print = Print

-- 小地图入口：只做 UIKit 工厂与宿主存档之间的薄适配（UIKit/Widget/MinimapButton.lua:51-143）。
local minimapButton

local function MinimapShown()
    return ns.Setting("minimap.show") ~= false
end

local function SetMinimapShown(shown)
    ns.WriteSetting("minimap.show", shown and true or false)
end

local function SaveMinimapAngle(angle)
    ns.WriteSetting("minimap.angle", angle)
end

local function OnMinimapClick(_, mouseButton)
    if mouseButton == "LeftButton" and ns.Panel then ns.Panel.Toggle() end
end

local function BuildMinimapButton()
    if minimapButton then return minimapButton end
    local lib = GetUIKit()
    if not lib or not lib.CreateMinimapButton then return nil end
    local meta = lib.GetAddonMeta and lib.GetAddonMeta(addonName) or {}
    minimapButton = lib.CreateMinimapButton({
        name = "AdeTrackListMinimapButton",
        angle = ns.Setting("minimap.angle") or (ns.defaults and ns.defaults.settings.minimap.angle) or 200,
        icon = meta.icon,
        onClick = OnMinimapClick,
        onAngleChanged = SaveMinimapAngle,
        tooltip = { title = ns.title, lines = { L.HINT_MINIMAP } },
        getShown = MinimapShown,
        setShown = SetMinimapShown,
    })
    return minimapButton
end

ns.Minimap = {
    GetButton = function() return minimapButton end,
    Init = function()
        BuildMinimapButton()
        ns.Minimap.Apply()
    end,
    Apply = function()
        local button = BuildMinimapButton()
        if not button then return end
        button.angle = tonumber(ns.Setting("minimap.angle"))
            or (ns.defaults and ns.defaults.settings.minimap.angle) or 200
        button:ApplyMinimapPosition()
        button:RefreshShown()
    end,
    ResetAngle = function()
        local button = BuildMinimapButton()
        if not button then return end
        local angle = ns.defaults and ns.defaults.settings.minimap.angle or 200
        button:SetAngle(angle)
    end,
}

local function PrintHelp()
    Print(L.ProfKnowledge_HELP)
end

local function ExpansionId(value)
    if not value then return nil end
    local key = value:lower()
    local aliases = {
        df = Enum.ExpansionLevel.Dragonflight,
        dragonflight = Enum.ExpansionLevel.Dragonflight,
        ww = Enum.ExpansionLevel.WarWithin,
        warwithin = Enum.ExpansionLevel.WarWithin,
        ["war within"] = Enum.ExpansionLevel.WarWithin,
        midnight = Enum.ExpansionLevel.Midnight,
    }
    if aliases[key] then return aliases[key] end
    local number = tonumber(value)
    if number == Enum.ExpansionLevel.Dragonflight or number == Enum.ExpansionLevel.WarWithin
        or number == Enum.ExpansionLevel.Midnight then
        return number
    end
    return nil
end

local function ExpansionName(id)
    if id == Enum.ExpansionLevel.Dragonflight then return L.ProfKnowledge_EXPANSION_DF end
    if id == Enum.ExpansionLevel.WarWithin then return L.ProfKnowledge_EXPANSION_WW end
    if id == Enum.ExpansionLevel.Midnight then return L.ProfKnowledge_EXPANSION_MIDNIGHT end
    return tostring(id)
end

local function SetExpansion(value)
    local id = ExpansionId(value)
    if not id then
        Print(string.format(L.SLASH_INVALID_EXPANSION or "%s", tostring(value)))
        PrintHelp()
        return
    end
    ns.WriteSetting("modules.profKnowledge.expansion", id)
    ns.RefreshAll()
    Print(string.format(L.SLASH_EXPANSION_SET or "%s", ExpansionName(id)))
end

local function SetProfKnowledgeEnabled(enabled)
    ns.WriteSetting("modules.profKnowledge.enabled", enabled and true or false)
    ns.RefreshAll()
    Print(enabled and L.SLASH_ProfKnowledge_ON or L.SLASH_ProfKnowledge_OFF)
end

local function SlashHandler(arg)
    local raw = (arg or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local lower = raw:lower()
    local command, rest = lower:match("^(%S+)%s*(.*)$")
    command = command or ""
    rest = rest or ""

    if command == "" or command == "toggle" then
        if ns.Panel then ns.Panel.Toggle() end
        return
    end
    if command == "options" or command == "config" or command == "opt" then
        if ns.ToggleSettings then ns.ToggleSettings() end
        return
    end
    if command == "reset" then
        ns.db.settings = ns.MergeDefaults({}, ns.defaults.settings)
        ns.ApplyAll()
        Print(L.BTN_RESET_ALL)
        return
    end
    if command == "count" then
        local entries = ns.EventTracker and ns.EventTracker.GetEntries() or {}
        Print(string.format(L.SLASH_COUNT or "%d", #entries))
        return
    end
    if command == "lock" or command == "unlock" then
        ns.WriteSetting("panel.locked", command == "lock")
        ns.ApplyAll()
        Print(command == "lock" and L.SLASH_LOCKED or L.SLASH_UNLOCKED)
        return
    end
    if command == "show" then
        if ns.Panel then ns.Panel.Show() end
        return
    end
    if command == "hide" then
        if ns.Panel then ns.Panel.Hide() end
        return
    end
    if command == "minimap" then
        ns.WriteSetting("minimap.show", not MinimapShown())
        ns.ApplyAll()
        Print(MinimapShown() and L.SLASH_MINIMAP_ON or L.SLASH_MINIMAP_OFF)
        return
    end
    if command == "scale" then
        local scale = tonumber(rest)
        if not scale then
            Print(L.SLASH_SCALE_USAGE)
            return
        end
        scale = math.max(0.5, math.min(2.0, scale))
        ns.WriteSetting("panel.scale", scale)
        ns.ApplyAll()
        Print(string.format(L.SLASH_SCALE_SET or "%0.2f", scale))
        return
    end
    if command == "autohide" then
        ns.WriteSetting("panel.autohide", ns.Setting("panel.autohide") ~= true)
        ns.ApplyAll()
        Print(ns.Setting("panel.autohide") and L.SLASH_AUTOHIDE_ON or L.SLASH_AUTOHIDE_OFF)
        return
    end
    if command == "knowledge" then
        local sub, value = rest:match("^(%S+)%s*(.*)$")
        if not sub then
            SetProfKnowledgeEnabled(ns.Setting("modules.profKnowledge.enabled") == false)
        elseif sub == "expansion" then
            SetExpansion(value)
        elseif sub == "on" or sub == "off" then
            SetProfKnowledgeEnabled(sub == "on")
        else
            Print(string.format(L.SLASH_UNKNOWN or "%s", raw))
            PrintHelp()
        end
        return
    end
    if command == "expansion" then
        SetExpansion(rest)
        return
    end
    if command == "help" then
        PrintHelp()
        return
    end
    Print(string.format(L.SLASH_UNKNOWN or "%s", raw))
    PrintHelp()
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, loaded)
    if loaded ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    ns.InitDB()
    if ns.ProfKnowledge and ns.ProfKnowledge.Init then ns.ProfKnowledge.Init() end
    if ns.EventTracker then ns.EventTracker.Init() end
    if ns.Panel then ns.Panel.Init() end
    if ns.WorldMapOverlay then ns.WorldMapOverlay.Init() end
    if ns.Minimap then ns.Minimap.Init() end
    if ns.Settings and ns.Settings.Init then ns.Settings.Init() end
    ns.ApplyAll()
    SlashCmdList["ADE_TRACKLIST"] = SlashHandler
    SLASH_ADE_TRACKLIST1 = "/atl"
    SLASH_ADE_TRACKLIST2 = "/tracklist"
end)
