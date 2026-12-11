-- adeAchDateFormat — 核心：存档、设置读写、刷新调度、slash 入口。
-- 日期格式化统一委托内置碎片 Function/DateFormat.lua；本插件只持有设置与 hook。
local addonName = ...
local ADF = _G.adeAchDateFormat or {}
_G.adeAchDateFormat = ADF
ADF.name = addonName or "adeAchDateFormat"
local L = ADF.L
local S = ADF.SettingsUI

-- TOC 元数据经 v7.2 碎片读取；版本另取同一 TOC 字段。
local _, metaTitle = ADF.Metadata.Title(addonName)
ADF.title = metaTitle or ADF.name
ADF.version = C_AddOns.GetAddOnMetadata(addonName, "Version")
-- 与 v6 OF.ColorHex 同值：|cff + 6 位大写 RRGGBB（#EEE4AE）。
ADF.ACCENT = "|cff" .. ADF.Color.ToHex(238 / 255, 228 / 255, 174 / 255):upper()

local refreshers = {}

-- 小地图按钮：设置界面入口。db 传 getter，避免 ResetSettings 整表替换后闭包拿到旧表。
local function MinimapDB()
    return (ADF.db and ADF.db.settings) or {}
end

local function InitMinimapButton()
    if ADF.minimapBtn then return end
    ADF.minimapBtn = ADF.MinimapButton.Create({
        name = "adeAchDateFormatMinimapButton",
        addonName = addonName,
        db = MinimapDB,
        onClick = function() ADF:ToggleOptions() end,
        onTooltip = function()
            if L.MM_LEFT then GameTooltip:AddLine(L.MM_LEFT) end
        end,
    })
end

-- 与 S.ReadPath 同口径，但显式以默认值表为根；S.ReadPath 固定读 ns.db.settings。
local function ReadDefaultPath(key)
    local cur = ADF.DEFAULTS and ADF.DEFAULTS.settings
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

function ADF:Get(key)
    if not self.db then return nil end
    return S.ReadPath(key)
end

function ADF:Set(key, value)
    if not self.db then return end
    S.WritePath(key, value)
end

function ADF:GetDefault(key)
    if not self.DEFAULTS then return nil end
    return ReadDefaultPath(key)
end

function ADF:InitDB()
    if type(_G.ADEDB_ACHDATEFORMAT) ~= "table" then _G.ADEDB_ACHDATEFORMAT = {} end
    local db = _G.ADEDB_ACHDATEFORMAT
    if type(db.settings) ~= "table" then db.settings = {} end
    self.db = db
    ADF.MergeDefaults(db.settings, self.DEFAULTS.settings)
    db.version = self.version
    return db
end

function ADF:ResetSettings()
    if not self.db then return end
    self.db.settings = {}
    ADF.MergeDefaults(self.db.settings, self.DEFAULTS.settings)
    self:ApplyAll()
end

--- 注册设置变更后的重绘回调（NativeHooks / Ext_Krowi_AF / Ext_Prat 各自注册）。
function ADF.RegisterRefresh(fn)
    if type(fn) == "function" then refreshers[#refreshers + 1] = fn end
end

function ADF:ApplyAll()
    for _, fn in ipairs(refreshers) do
        local ok, err = pcall(fn)
        if not ok and DEFAULT_CHAT_FRAME then
            DEFAULT_CHAT_FRAME:AddMessage("|cffff5555" .. self.title .. " " .. L.MSG_REFRESH_ERROR:format(tostring(err)) .. "|r")
        end
    end
    if self.RefreshOptions then self:RefreshOptions() end
    if self.minimapBtn and self.minimapBtn.Refresh then self.minimapBtn:Refresh() end
end

function ADF:Print(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage(self.title .. ": " .. tostring(msg))
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADF.name then
        ADF:InitDB()
        -- v7.2 不注册原生设置 stub；设置窗由 /aadf 直接打开。
        events:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        if not ADF.db then ADF:InitDB() end
        InitMinimapButton()
        ADF:ApplyAll()
        events:UnregisterEvent("PLAYER_LOGIN")
    end
end)

_G.SLASH_ADEACHDATEFORMAT1 = "/adeadf"
_G.SLASH_ADEACHDATEFORMAT2 = "/adeachdateformat"
SlashCmdList["ADEACHDATEFORMAT"] = function(msg)
    local cmd = (msg or ""):lower():match("^%s*(%S*)") or ""
    if cmd == "" or cmd == "options" or cmd == "config" then
        ADF:ToggleOptions()
    elseif cmd == "reset" then
        ADF:ResetSettings()
        ADF:Print(L.MSG_RESET)
    else
        ADF:Print(L.CMD_HELP)
    end
end
