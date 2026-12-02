-- ADE_TimePanel / Modules/TimeFormat/DateTime.lua — 时钟文本 / 日期 / 星期格式化
-- 中文星期表已剥离到扩展子插件 adeTimePanel_CNStyle；主插件 LOCAL_FULL 走暴雪 CALENDAR_WEEKDAY_NAMES。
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

--- 本地语言全称走暴雪 CALENDAR_WEEKDAY_NAMES；中文缩写表由扩展子插件覆盖。
function D.FormatWeekday(style)
    local idx = tonumber(date("*t").wday) or 1
    if style == "EN_FULL" then
        return EN_WEEKDAYS_FULL[idx] or ""
    elseif style == "EN_SHORT" then
        return EN_WEEKDAYS_SHORT[idx] or ""
    end
    local weekdays = _G.CALENDAR_WEEKDAY_NAMES
    return (weekdays and weekdays[idx]) or EN_WEEKDAYS_FULL[idx] or ""
end
