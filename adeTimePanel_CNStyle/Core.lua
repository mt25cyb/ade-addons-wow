-- adeTimePanel_CNStyle / Core.lua — 中式风格扩展入口
-- 依附主插件 adeTimePanel（TOC 声明 Dependencies），加载时注册中式能力。
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local L = ns.L or {}
local TF = ns.TimeFormat
local S = ns.SettingsUI

if not TF or not TF.RegisterCNStyle then return end

local MTraditional, MMeridiem, MWeekday, MLunar, MRepublic

-- 模块由 TOC 顺序加载并挂到 ns，这里直接取。
MTraditional = ns.CNStyle_Traditional
MMeridiem = ns.CNStyle_ChineseMeridiem
MWeekday = ns.CNStyle_ChineseWeekday
MLunar = ns.CNStyle_LunarDate
MRepublic = ns.CNStyle_RepublicEra
if not MTraditional or not MMeridiem or not MWeekday or not MLunar or not MRepublic then return end

MMeridiem.SetLocale(L)

--- 农历日期文本：<干支年|生肖年|共和国年><月日|传统节日或节气>。
--- 传统节日与节气同日时只显示传统节日（LunarDate.festival 优先于 solarTerm）。
---@param y number 公历年
---@param m number 公历月
---@param d number 公历日
---@param opts table {hideYear, showFestival, yearStyle="GANZHI"|"ZODIAC"|"REPUBLIC"}
local function LunarText(y, m, d, opts)
    local r = MLunar.Convert(y, m, d)
    if not r then return end
    opts = opts or {}
    local suffix = r.lunarDate
    if opts.showFestival == true then
        if r.festival then suffix = r.festival
        elseif r.solarTerm then suffix = r.solarTerm end
    end
    if opts.hideYear == true then return suffix end
    if opts.yearStyle == "REPUBLIC" then
        -- 年份文本由 Modules/RepublicEra.lua 提供，此处只拼农历月日/节日后缀
        return MRepublic.YearText(y) .. suffix
    end
    if opts.yearStyle == "ZODIAC" then
        -- 生肖纪年：地支 + 生肖 + 年，如「午马年」。地支取 LunarDate.yearZhi；
        -- 不用 yearGanZhi:sub(2)——Lua 按字节截取 UTF-8 汉字会产生乱码。
        return r.yearZhi .. r.zodiac .. "年" .. suffix
    end
    return r.yearGanZhi .. "年" .. suffix
end

--- 覆盖主插件 FormatWeekday：只在 LOCAL_SHORT 用中文表，其余回退原实现。
local originalWeekday = TF.FormatWeekday

TF.RegisterCNStyle({
    TraditionalParts = MTraditional.TraditionalParts,
    Traditional = MTraditional.Traditional,
    ChineseSeason = MMeridiem.ChineseSeason,
    IsCJKLocale = MMeridiem.IsCJKLocale,
    CanUseChinese = MMeridiem.CanUseChinese,
    EffectiveStyle = MMeridiem.EffectiveStyle,
    Format = MMeridiem.Format,
    Styles = MMeridiem.Styles,
    WeekdayLocal = MWeekday.LOCAL_WEEKDAYS_SHORT,
    LunarText = LunarText,
})

TF.FormatWeekday = function(style) return MWeekday.FormatWeekday(originalWeekday, style) end

--- 设置项接入：在主插件预留的 cnStyle 分组中渲染。
if not S or not S.RegisterRows then return end

local TRAD_CONFIRM = "ADE_TIMEPANEL_CONFIRM_TRADITIONAL"
StaticPopupDialogs[TRAD_CONFIRM] = {
    text = L.CONFIRM_TRADITIONAL_TIME,
    button1 = L.CONFIRM_TRADITIONAL_YES,
    button2 = L.CONFIRM_TRADITIONAL_NO,
    OnAccept = function()
        S.WritePath("useTraditionalTime", true)
        S.Apply("useTraditionalTime")
        ns.RefreshSettings()
    end,
    OnCancel = function() ns.RefreshSettings() end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function ToggleTraditional(value)
    if value and not MMeridiem.IsCJKLocale() then
        StaticPopup_Show(TRAD_CONFIRM)
        return
    end
    S.WritePath("useTraditionalTime", value)
    S.Apply("useTraditionalTime")
    ns.RefreshSettings()
end

local function SetLunar(key, value)
    S.WritePath(key, value)
    S.Apply(key)
    ns.RefreshSettings()
end

S.RegisterRows("cnStyle", function(ui)
    ui.Subheading(L.SUBH_CN_STYLE)
    ui.Note(C_AddOns.GetAddOnMetadata(addonName, "Notes"))
    ui.SideBySide({
        { kind = "Toggle", key = "useTraditionalTime", label = L.LABEL_USE_TRADITIONAL_TIME,
          set = ToggleTraditional },
        { kind = "Toggle", key = "lunarEnabled", label = L.LABEL_LUNAR_ENABLED,
          set = function(value) SetLunar("lunarEnabled", value) end },
    }, { 1, 1 })
    local disabled = function() return S.P().lunarEnabled ~= true end
    ui.SideBySide({
        { kind = "Toggle", key = "lunarShowFestival", label = L.LABEL_LUNAR_FESTIVAL,
          disabled = disabled, set = function(value) SetLunar("lunarShowFestival", value) end },
        { kind = "Select", key = "lunarYearStyle", label = L.LABEL_LUNAR_YEAR_STYLE,
          items = {
              { value = "GANZHI", text = L.LUNAR_YEAR_GANZHI },
              { value = "ZODIAC", text = L.LUNAR_YEAR_ZODIAC },
              { value = "REPUBLIC", text = L.LUNAR_YEAR_REPUBLIC },
          }, disabled = disabled, set = function(value) SetLunar("lunarYearStyle", value) end },
        { kind = "Toggle", key = "lunarShowGregorian", label = L.LABEL_LUNAR_GREGORIAN,
          disabled = disabled, set = function(value) SetLunar("lunarShowGregorian", value) end },
    }, { 1.5, 1.5, 1 })
end)

S.RegisterRows("meridiem", function(ui)
    if MMeridiem.IsCJKLocale() then return end
    ui.Note(L.NOTE_FORCE_CHINESE_MERIDIEM)
    ui.Toggle({ key = "forceChineseMeridiem", label = L.LABEL_FORCE_CHINESE_MERIDIEM,
        set = function(value)
            ui.WritePath("forceChineseMeridiem", value)
            ui.Apply("forceChineseMeridiem")
            ns.RefreshSettings()
        end })
end)
