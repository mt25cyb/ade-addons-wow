--[==[==========================================================================
    ade_FontPack / ade_FontPack.lua

    ADE 套件共享字体库主入口，职责：
      1. 取 LibSharedMedia-3.0 实例，向 ns 暴露统一注册入口 ns.Register；
      2. 注册本插件精选字库（font/ 目录）。
    第三方来源字体由 FontPack_<来源>.lua 各自注册，文件放 font_3rd-party/<来源>/。

    LSM 由本插件 libs\ 下的 LibStub / CallbackHandler-1.0 / LibSharedMedia-3.0
    按 TOC 顺序自行注册，不依赖任何外部插件；统一经全局 LibStub 取用。
    库缺失时本文件静默返回，后续来源文件检测 ns.Register 后同样跳过，不注册任何假数据。

    关于 langmask：LSM 的 Register 会在非 western 客户端过滤掉未带掩码的 font。
    这里统一传 zhALL，让 zhCN/zhTW 客户端也能取到这些字体；不含中文字形的
    拉丁字体在显示名后补 "(无中文)" 提示，避免被误用于中文文本。
==========================================================================]==]

local _, ns = ...
local L = ns.L

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
if not LSM then
    return
end

ns.LSM = LSM

--[==[
    r003 数据层：预设（profiles）+ 角色映射 + 用户自定义字体清单。
    参照 FontManager.lua:115-160（PROFILE_FIELDS/PrepareProfile）、:1353-1445（预设操作），
    TextTools/Configuration.lua:202-224（名字校验/白名单清洗）。
]==]
local SAVE_KEY = "ADEDB_FONTPACK"
_G[SAVE_KEY] = _G[SAVE_KEY] or {}
ns.db = _G[SAVE_KEY]
ns.db.profiles = ns.db.profiles or {}
ns.db.profileKeys = ns.db.profileKeys or {}
ns.db.userFonts = ns.db.userFonts or {}
ns.db.userFontNames = ns.db.userFontNames or {}

local function DefaultProfile()
    return {
        enabled = true,
        allFont = false,  -- true = 统一字体（分类字体视为 INHERIT ui）
        fonts = {}, sizes = {}, outlines = {}, shadows = {}, excluded = {},
    }
end
ns.DefaultProfile = DefaultProfile

local function CharKey()
    local name = UnitName and UnitName("player") or "Unknown"
    local realm = GetRealmName and GetRealmName() or "Unknown"
    return tostring(name) .. " - " .. tostring(realm)
end

local function PrepareProfile(src)
    local dst = DefaultProfile()
    if type(src) ~= "table" then return dst end
    for _, key in ipairs({ "enabled", "allFont" }) do
        if src[key] ~= nil then dst[key] = src[key] end
    end
    for _, key in ipairs({ "fonts", "sizes", "outlines", "shadows", "excluded" }) do
        if type(src[key]) == "table" then
            for k, v in pairs(src[key]) do dst[key][k] = v end
        end
    end
    return dst
end

local activeName = ns.db.profileKeys[CharKey()] or "Default"
if not ns.db.profiles[activeName] then activeName = "Default" end
ns.db.profiles[activeName] = PrepareProfile(ns.db.profiles[activeName])
ns.db.profileKeys[CharKey()] = activeName

function ns.GetProfile()
    return ns.db.profiles[activeName]
end

function ns.ActiveProfileName()
    return activeName
end

function ns.ProfileNames()
    local names = {}
    for name in pairs(ns.db.profiles) do names[#names + 1] = name end
    table.sort(names, function(a, b) return a:lower() < b:lower() end)
    return names
end

local function Changed()
    if ns.FontEngine then ns.FontEngine.Apply() end
    ns.Callbacks.Fire("FONT_SETTING_CHANGED")
end

function ns.SetValue(key, value)
    if key ~= "enabled" and key ~= "allFont" then return end
    ns.GetProfile()[key] = value
    Changed()
end

function ns.SetCategory(cat, field, value)
    local valid = { fonts = true, sizes = true, outlines = true, shadows = true }
    if not valid[field] then return end
    ns.GetProfile()[field][cat] = value
    Changed()
end

function ns.SetExcluded(addon, excluded)
    local ex = ns.GetProfile().excluded
    if excluded then ex[addon] = true else ex[addon] = nil end
    Changed()
end

function ns.SwitchProfile(name)
    if not name or not ns.db.profiles[name] then return false end
    activeName = name
    ns.db.profiles[name] = PrepareProfile(ns.db.profiles[name])
    ns.db.profileKeys[CharKey()] = name
    if ns.FontEngine then ns.FontEngine.RestoreAll() end
    Changed()
    return true
end

function ns.SaveProfile(name)
    if type(name) ~= "string" or name == "" or name:find("|") then return false end
    if name ~= "Default" and ns.db.profiles[name] then return false end
    ns.db.profiles[name] = ns.DB.DeepCopy(ns.GetProfile())
    return ns.SwitchProfile(name)
end

function ns.CopyProfile(source, target)
    if not ns.db.profiles[source] or not target or target == "" then return false end
    ns.db.profiles[target] = ns.DB.DeepCopy(ns.db.profiles[source])
    return ns.SwitchProfile(target)
end

function ns.DeleteProfile(name)
    if name == "Default" or not ns.db.profiles[name] then return false end
    ns.db.profiles[name] = nil
    for key, value in pairs(ns.db.profileKeys) do
        if value == name then ns.db.profileKeys[key] = "Default" end
    end
    if activeName == name then return ns.SwitchProfile("Default") end
    return true
end

function ns.ResetProfile()
    ns.db.profiles[activeName] = DefaultProfile()
    if ns.FontEngine then ns.FontEngine.RestoreAll() end
    Changed()
end

function ns.AddUserFont(file, display)
    if type(file) ~= "string" or file == "" then return false end
    if not file:lower():find("%.ttf$") then file = file .. ".ttf" end
    for _, existing in ipairs(ns.db.userFonts) do
        if existing:lower() == file:lower() then return false end
    end
    local path = ns.Catalog.USER_FONT_DIR .. file
    if not ns.Catalog.FontLoads(path) then return false end
    ns.db.userFonts[#ns.db.userFonts + 1] = file
    ns.db.userFontNames[file:lower()] = (display and display ~= "" and display) or file
    return true
end

function ns.RenameUserFont(file, display)
    if not file or not display or display == "" then return false end
    ns.db.userFontNames[file:lower()] = display
    return true
end

--- 取字体路径（保留给宿主主动取值；主功能为 FontEngine 的原生对象接管）。
function ns.GetFont(key)
    if key == nil then return LSM:Fetch("font", nil, false) end
    return LSM:Fetch("font", key, true)
end

function ns.Apply()
    if ns.FontEngine then ns.FontEngine.Apply() end
end

function ns.OpenSettings()
    if ns.Settings then ns.Settings.Open() end
end

local events = CreateFrame("Frame")
-- 12.x 纪律：SetScript 必须先于 RegisterEvent
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        if ns.Apply then ns.Apply() end
    elseif ns.FontEngine then
        ns.FontEngine.OnCombatEnd()
    end
end)
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_LOGIN")

SLASH_ADE_FONTPACK1 = "/fp"
SLASH_ADE_FONTPACK2 = "/fontpack"
SlashCmdList["ADE_FONTPACK"] = function() ns.OpenSettings() end

local MediaType_FONT = LSM.MediaType.FONT
local zhALL = LSM.LOCALE_BIT_zhCN + LSM.LOCALE_BIT_zhTW + LSM.LOCALE_BIT_western

--- 统一注册入口，供各来源注册文件经 ns.Register 调用。
---@param mediaType string
---@param name string
---@param path string 完整的 Interface\... 路径
---@param mask number? 字体区域掩码
---@return boolean?
function ns.Register(mediaType, name, path, mask)
    return LSM:Register(mediaType, name, path, mask)
end

local ROOTFONT = [[Interface\AddOns\ade_FontPack\font\]]
local P_ADE = "-ade- "

local function AddFont(name, file)
    ns.Register(MediaType_FONT, P_ADE .. name, ROOTFONT .. file, zhALL)
end

-- 精选通用字体（9 个，拉丁字形，显示名带"无中文"提示）
AddFont("Vells Mono" .. L["NO_CHINESE"], "VellsMono.ttf")
AddFont("FFXLCD" .. L["NO_CHINESE"], "FFXLCD.ttf")
AddFont("REDCIRCL" .. L["NO_CHINESE"], "REDCIRCL.ttf")
AddFont("Batolah" .. L["NO_CHINESE"], "Batolah.ttf")
AddFont("DeadKansas" .. L["NO_CHINESE"], "DeadKansas.ttf")
AddFont("Fish" .. L["NO_CHINESE"], "Fish.ttf")
AddFont("HotelCoralEssex" .. L["NO_CHINESE"], "HotelCoralEssex.ttf")
AddFont("RacingNumbers" .. L["NO_CHINESE"], "RacingNumbers.ttf")
AddFont("Showpop" .. L["NO_CHINESE"], "Showpop.ttf")

-- 游戏字体（2 个拉丁字形 + 3 个含中文字形）
AddFont(L["FONT_DIABLO"] .. " Light" .. L["NO_CHINESE"], "Diablo-Light.ttf")
AddFont(L["FONT_DIABLO"] .. " Medium" .. L["NO_CHINESE"], "Diablo-Medium.ttf")
AddFont(L["FONT_GENSHIN"], "Genshin.ttf")
AddFont(L["FONT_OVERWATCH"], "Overwatch.ttf")
AddFont(L["FONT_TARISLAND"], "TARISLAND.ttf")

-- 中文大字库（4 个）
AddFont(L["FONT_FZCY_GBK"], "FZCY_GBK.ttf")
AddFont(L["FONT_FZKT_GBK"], "FZKT_GBK.ttf")
AddFont(L["FONT_WDYQH"], "WDYQH.ttf")
AddFont(L["FONT_GENKAIMINCHO"], "genkai-mincho.ttf")
AddFont(L["FONT_AAGDKBSYMB"], "AaGuDianKeBenSongYouMoBan.ttf")
AddFont(L["FONT_AAFSBS"], "AaFengShenBangShu.ttf")
AddFont(L["FONT_AALYLS"], "AaLieYanLiShu.ttf")
