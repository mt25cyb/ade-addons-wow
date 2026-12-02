-- ADE_TimePanel / Modules/TimeFormat/DateTime.lua — 时钟文本 / 日期 / 星期格式化
-- 拆分自 Modules/TimeFormat.lua；由 TimeFormat.lua 聚合为 ns.TimeFormat 对外 API。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local TF = ns.TimeFormat or {}
ns.TimeFormat = TF
local D = {}
TF.DateTime = D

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

function D.ClockText(h, m, use24)
    h = tonumber(h) or 0
    if not use24 then
        h = h % 12
        if h == 0 then h = 12 end
    end
    return format("%d:%02d", h, m or 0)
end

function D.FormatDateText(fmt, showYear)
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

function D.FormatWeekday(style)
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
