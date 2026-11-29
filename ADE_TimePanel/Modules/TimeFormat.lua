--[==[ ADE_TimePanel / Modules/TimeFormat.lua — 时段标记格式化 API
公开接口（脱库、只依赖本插件 Locales，从 adeTimerHUD/Modules/TimeFormat.lua 迁移）：
  ns.TimeFormat.Format(hour, minute, style) → string
    · INTERNATIONAL（默认）：hour>=12 → "PM"，否则 "AM"
    · CHINESE：按本地日期分三套季节边界（见 SEASON_BOUNDS）
  ns.TimeFormat.ChineseSeason() → "MID"|"SUMMER"|"WINTER"
  ns.TimeFormat.IsCJKLocale() → bool（zhCN/zhTW/koKR）
  ns.TimeFormat.CanUseChinese(force) → bool
  ns.TimeFormat.EffectiveStyle(style, force) → string
  ns.TimeFormat.Styles() → {{value,text},...}
  ns.TimeFormat.TraditionalParts / Traditional / ClockText / FormatDateText / FormatWeekday
]==]
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns

local L = ns.L or {}
local TimeFormat = {}
ns.TimeFormat = TimeFormat

local SEASON_BOUNDS = {
    MID = { 360, 480, 660, 780, 1020, 1110 },
    SUMMER = { 330, 480, 660, 780, 1020, 1140 },
    WINTER = { 390, 480, 660, 780, 1020, 1080 },
}

function TimeFormat.ChineseSeason()
    local t = date("*t")
    local md = (tonumber(t.month) or 1) * 100 + (tonumber(t.day) or 1)
    if (md >= 206 and md <= 505) or (md >= 806 and md <= 1105) then
        return "MID"
    elseif md >= 506 and md <= 805 then
        return "SUMMER"
    end
    return "WINTER"
end

local CJK_LOCALES = { zhCN = true, zhTW = true, koKR = true }

local function Labels(csv)
    local out = {}
    for part in tostring(csv or ""):gmatch("[^,]+") do out[#out + 1] = part end
    return out
end

function TimeFormat.IsCJKLocale()
    return CJK_LOCALES[GetLocale()] == true
end

function TimeFormat.CanUseChinese(force)
    return TimeFormat.IsCJKLocale() or force == true
end

function TimeFormat.EffectiveStyle(style, force)
    if TimeFormat.CanUseChinese(force) then return style end
    return "INTERNATIONAL"
end

function TimeFormat.Format(hour, minute, style)
    local h = tonumber(hour) or 0
    if style == "CHINESE" then
        local labels = Labels(L.CN_PERIOD_LABELS)
        local mins = h * 60 + (tonumber(minute) or 0)
        if mins < 0 then mins = 0 elseif mins > 1439 then mins = 1439 end
        local bounds = SEASON_BOUNDS[TimeFormat.ChineseSeason()] or SEASON_BOUNDS.MID
        for i, b in ipairs(bounds) do
            if mins < b then return labels[i] or "" end
        end
        return labels[#labels] or ""
    end
    return (h >= 12) and "PM" or "AM"
end

function TimeFormat.Styles()
    return {
        { value = "INTERNATIONAL", text = L.MERIDIEM_INTERNATIONAL or "AM/PM" },
        { value = "CHINESE", text = L.MERIDIEM_CHINESE or "Chinese" },
    }
end

local SHICHEN_LABELS = { "子时", "丑时", "寅时", "卯时", "辰时", "巳时",
    "午时", "未时", "申时", "酉时", "戌时", "亥时" }
local KE_LABELS = { "初刻", "一刻", "二刻", "三刻", "四刻", "五刻", "六刻", "七刻", "八刻" }

function TimeFormat.TraditionalParts(hour, minute)
    local h = tonumber(hour) or 0
    local m = tonumber(minute) or 0
    local total = h * 60 + m
    local shifted = (total + 60) % 1440
    local idx = math.floor(shifted / 120) + 1
    local elapsed = shifted % 120
    local ke = math.ceil(elapsed / 15)
    if ke < 0 then ke = 0 elseif ke > 8 then ke = 8 end
    return SHICHEN_LABELS[idx] or "子时", KE_LABELS[ke + 1] or "初刻"
end

function TimeFormat.Traditional(hour, minute)
    local a, b = TimeFormat.TraditionalParts(hour, minute)
    return a .. ":" .. b
end

local EN_MONTHS_FULL = { "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December" }
local EN_MONTHS_SHORT = { "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
local EN_WEEKDAYS_FULL = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }
local EN_WEEKDAYS_SHORT = { "Sun.", "Mon.", "Tue.", "Wed.", "Thu.", "Fri.", "Sat." }
local LOCAL_WEEKDAYS_FULL = {
    zhCN = { "星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六" },
    zhTW = { "星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六" },
}
local LOCAL_WEEKDAYS_SHORT = {
    zhCN = { "周日", "周一", "周二", "周三", "周四", "周五", "周六" },
    zhTW = { "週日", "週一", "週二", "週三", "週四", "週五", "週六" },
}

local function PlainReplace(fmt, pat, value)
    if not fmt:find(pat, 1, true) then return fmt end
    return fmt:gsub(pat, (tostring(value):gsub("%%", "%%%%")))
end

local function StripYear(text)
    if not text then return text end
    text = text:gsub("^%d%d%d%d年", "")
    text = text:gsub("[,，]%s*%d%d%d%d$", "")
    text = text:gsub("%s+%d%d%d%d$", "")
    text = text:gsub("[/%.%-]%d%d%d%d$", "")
    text = text:gsub("^%d%d%d%d[/%.%-]", "")
    return text
end

function TimeFormat.ClockText(h, m, use24)
    h = tonumber(h) or 0
    if not use24 then
        h = h % 12
        if h == 0 then h = 12 end
    end
    return format("%d:%02d", h, m or 0)
end

function TimeFormat.FormatDateText(fmt, showYear)
    fmt = tostring(fmt or "")
    if fmt == "" then fmt = "%Y/%m/%d" end
    local t = date("*t")
    local weekdays = _G.CALENDAR_WEEKDAY_NAMES
    local months = _G.CALENDAR_FULLDATE_MONTH_NAMES
    if weekdays and weekdays[t.wday] then
        fmt = PlainReplace(fmt, "%A", weekdays[t.wday])
        fmt = PlainReplace(fmt, "%a", weekdays[t.wday])
    end
    if months and months[t.month] then
        fmt = PlainReplace(fmt, "%B", months[t.month])
        fmt = PlainReplace(fmt, "%b", months[t.month])
    end
    fmt = PlainReplace(fmt, "{EN_MON_SHORT}", EN_MONTHS_SHORT[t.month] or "")
    fmt = PlainReplace(fmt, "{EN_MON_FULL}", EN_MONTHS_FULL[t.month] or "")
    local out = date(fmt)
    if showYear == false then out = StripYear(out) end
    return out
end

function TimeFormat.FormatWeekday(style)
    local idx = tonumber(date("*t").wday) or 1
    if style == "EN_FULL" then
        return EN_WEEKDAYS_FULL[idx] or ""
    elseif style == "EN_SHORT" then
        return EN_WEEKDAYS_SHORT[idx] or ""
    else
        local locale = GetLocale()
        local tbl = (style == "LOCAL_SHORT" and LOCAL_WEEKDAYS_SHORT[locale])
            or LOCAL_WEEKDAYS_FULL[locale]
        if tbl and tbl[idx] then return tbl[idx] end
        if style == "LOCAL_SHORT" then return EN_WEEKDAYS_SHORT[idx] or "" end
        local weekdays = _G.CALENDAR_WEEKDAY_NAMES
        return (weekdays and weekdays[idx]) or ""
    end
end
