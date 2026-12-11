-- adeMapExt — 核心：存档、设置读写、刷新调度、slash 入口（v7.2）。
local addonName = ...
local ME = _G.adeMapExt or {}
_G.adeMapExt = ME
ME.name = addonName or "adeMapExt"
local S = ME.SettingsUI

local _, metaTitle = ME.Metadata.Title(addonName)
ME.title = metaTitle or ME.name
ME.version = C_AddOns.GetAddOnMetadata(addonName, "Version")
ME.ACCENT = "|cff" .. ME.Color.ToHex(238 / 255, 228 / 255, 174 / 255):upper()

-- v6 的 L.Panel.XXX / L.Sections.XXX 嵌套访问保留：从扁平前缀键重组。
local function BuildLocalView(flat)
    local L = {}
    for k, v in pairs(flat) do L[k] = v end
    L.Sections, L.Panel = {}, {}
    for k, v in pairs(flat) do
        if k:match("^SECTION_") then L.Sections[k:sub(8)] = v end
        if k:match("^PANEL_") then L.Panel[k:sub(7)] = v end
    end
    return L
end
ME.L = BuildLocalView(ME.L or ME.Locale.Pick())

-- v6 工具函数（Panel.lua 依赖）
local isSecret = issecretvalue and issecrettable and function(value)
    return issecretvalue(value) or (type(value) == "table" and issecrettable(value))
end or function() return false end
ME.isSecret = isSecret

function ME.rgbHex(r, g, b)
    return string.format("ff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end
function ME.colorizeHex(text, hex) return "|c" .. hex .. text .. "|r" end
function ME.colorizeRow(prefix, value, pr, pg, pb, vr, vg, vb)
    return ME.colorizeHex(prefix, ME.rgbHex(pr, pg, pb)) .. " " .. ME.colorizeHex(value, ME.rgbHex(vr, vg, vb))
end
function ME.parseHexColor(hex, fr, fg, fb)
    return CreateColorFromHexString(hex) or CreateColor(fr, fg, fb, 1)
end
function ME.clamp(value, lo, hi) return math.min(hi, math.max(lo, value)) end
function ME.hookScript(target, script, callback)
    if callback and target and target.HasScript and target:HasScript(script) then target:HookScript(script, callback) end
end
ME.onAddonLoaded = {}
function ME.RegisterOnAddonLoaded(fn) ME.onAddonLoaded[#ME.onAddonLoaded + 1] = fn end

function ME.classColor(unit)
    if not unit or not UnitClass then return end
    local ok, _, classFilename = pcall(UnitClass, unit)
    if not ok or not classFilename or isSecret(classFilename) then return end
    local r, g, b
    if C_ClassColor and C_ClassColor.GetClassColor then
        local okColor, color = pcall(C_ClassColor.GetClassColor, classFilename)
        if okColor and color and not isSecret(color.r) then r, g, b = color.r, color.g, color.b end
    end
    if not r and GetClassColor then
        local okColor, cr, cg, cb = pcall(GetClassColor, classFilename)
        if okColor and not isSecret(cr) then r, g, b = cr, cg, cb end
    end
    if not r then return end
    return r, g, b, ME.rgbHex(r, g, b)
end

function ME.prefixColor(opts)
    local db = ME.GetDB()
    if db.gwPrefixClassColorEnabled then
        local r, g, b = ME.classColor(opts and opts.unit or "player")
        if r then return r, g, b end
    end
    local color = ME.parseHexColor(db.gwPrefixColor or ME.DEFAULTS.settings.appearance.prefixColor, 1, 1, 1)
    return color.r, color.g, color.b
end

function ME.PrintPanelMsg(msg)
    if msg and DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cFF00BFFF[" .. ME.name .. "]|r " .. msg)
    end
end
ME.Print = ME.PrintPanelMsg
ME.OpenSettings = function() ME:ToggleOptions() end

-- v6 DB_DEFAULTS 扁平视图（Panel.lua 用 ns.DB_DEFAULTS.gwXXX 取兜底）
ME.DB_DEFAULTS = setmetatable({}, {
    __index = function(_, key)
        local path = DB_MAP[key]
        if not path then return nil end
        local cur = ME.DEFAULTS and ME.DEFAULTS.settings
        for seg in path:gmatch("[^%.]+") do
            if type(cur) ~= "table" then return nil end
            cur = cur[seg]
        end
        return cur
    end,
})

local refreshers = {}

local function MinimapDB()
    return (ME.db and ME.db.settings.minimap) or {}
end

local function InitMinimapButton()
    if ME.minimapBtn then return end
    ME.minimapBtn = ME.MinimapButton.Create({
        name = "adeMapExtMinimapButton",
        addonName = addonName,
        db = MinimapDB,
        onClick = function() ME:ToggleOptions() end,
        onTooltip = function()
            if ME.L.MM_LEFT then GameTooltip:AddLine(ME.L.MM_LEFT) end
        end,
    })
end

-- v6 扁平键 → v7.2 settings 路径（Panel.lua 沿用 db().gwXXX 写法，经代理层映射）
local DB_MAP = {
    gwShowPhase = "panel.showPhase", gwUseHexadecimal = "panel.useHexadecimal",
    gwShowMap = "panel.showMap", gwShowWorldMap = "panel.showWorldMap",
    gwShowInstance = "panel.showInstance", gwShowZone = "panel.showZone",
    gwShowPanel = "panel.showPanel", gwWorldMapPanel = "panel.worldMapPanel",
    gwWorldMapPosition = "panel.worldMapPosition",
    gwWorldMapOffsetTop = "panel.worldMapOffsetTop", gwWorldMapOffsetBottom = "panel.worldMapOffsetBottom",
    style = "appearance.style", gwMapNameMode = "appearance.mapNameMode",
    gwPanelWidth = "appearance.panelWidth", gwFontSize = "appearance.fontSize",
    gwAlpha = "appearance.alpha", gwBgColor = "appearance.bgColor", gwBgAlpha = "appearance.bgAlpha",
    gwBorderColor = "appearance.borderColor", gwBorderAlpha = "appearance.borderAlpha",
    gwPrefixClassColorEnabled = "appearance.prefixClassColorEnabled", gwPrefixColor = "appearance.prefixColor",
    gwIsLocked = "behavior.locked", gwAutoHideInCombat = "behavior.autoHideInCombat",
    gwShowTooltip = "behavior.showTooltip", gwGrowDirection = "behavior.growDirection",
    gwUpdateInterval = "behavior.updateInterval",
}
local dbProxy
local function ReadPath(path)
    local cur = ME.db and ME.db.settings
    for seg in path:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end
local function WritePath(path, value)
    local cur = ME.db.settings
    local segs = {}
    for seg in path:gmatch("[^%.]+") do segs[#segs + 1] = seg end
    for i = 1, #segs - 1 do
        if type(cur[segs[i]]) ~= "table" then cur[segs[i]] = {} end
        cur = cur[segs[i]]
    end
    cur[segs[#segs]] = value
end
local function GetDBProxy()
    if dbProxy then return dbProxy end
    dbProxy = setmetatable({}, {
        __index = function(_, key)
            if DB_MAP[key] then return ReadPath(DB_MAP[key]) end
            return (ME.db and ME.db.runtime and ME.db.runtime[key]) or nil
        end,
        __newindex = function(_, key, value)
            if DB_MAP[key] then WritePath(DB_MAP[key], value)
            else
                if not ME.db.runtime then ME.db.runtime = {} end
                ME.db.runtime[key] = value
            end
        end,
    })
    return dbProxy
end
function ME.GetDB() return GetDBProxy() end

-- b002：settings 路径 → v6 gw 键反向映射，供 Panel.OnPanelSettingChanged 归一化
ME.PATH_TO_GW = {}
for gwKey, path in pairs(DB_MAP) do ME.PATH_TO_GW[path] = gwKey end

function ME:Get(key) return S.ReadPath(key) end
function ME:Set(key, value)
    S.WritePath(key, value)
    self:ApplyAll()
end

function ME:RegisterRefresh(fn)
    if type(fn) == "function" then refreshers[#refreshers + 1] = fn end
end

function ME:ApplyAll()
    for _, fn in ipairs(refreshers) do
        local ok, err = pcall(fn)
        if not ok and DEFAULT_CHAT_FRAME then
            DEFAULT_CHAT_FRAME:AddMessage("|cffff5555" .. self.title .. ": " .. tostring(err) .. "|r")
        end
    end
    if self.RefreshOptions then self:RefreshOptions() end
    if self.minimapBtn and self.minimapBtn.Refresh then self.minimapBtn:Refresh() end
end

function ME:ResetSettings()
    if not self.db then return end
    self.db.settings = {}
    if ME.MergeDefaults then ME.MergeDefaults(self.db.settings, ME.DEFAULTS.settings) end
    self:ApplyAll()
end

function ME:Print(msg)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(self.title .. ": " .. tostring(msg)) end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ME.name then
        ME:InitDB()
        events:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        if not ME.db then ME:InitDB() end
        InitMinimapButton()
        ME:ApplyAll()
        events:UnregisterEvent("PLAYER_LOGIN")
    end
end)
