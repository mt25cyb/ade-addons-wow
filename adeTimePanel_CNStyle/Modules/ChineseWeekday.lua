-- adeTimePanel_CNStyle / Modules/ChineseWeekday.lua — 中文星期文本
-- 从 adeTimePanel/Modules/TimeFormat/DateTime.lua:16-23 原样迁入。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local M = {}

M.LOCAL_WEEKDAYS_FULL = {
    zhCN = { "星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六" },
    zhTW = { "星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六" },
}
M.LOCAL_WEEKDAYS_SHORT = {
    zhCN = { "周日", "周一", "周二", "周三", "周四", "周五", "周六" },
    zhTW = { "週日", "週一", "週二", "週三", "週四", "週五", "週六" },
}

--- 供主插件 FormatWeekday 覆盖：LOCAL_SHORT 用中文表，LOCAL_FULL 保留暴雪本地化全称。
function M.FormatWeekday(original, style)
    if style == "LOCAL_SHORT" then
        local tbl = M.LOCAL_WEEKDAYS_SHORT[GetLocale()]
        local idx = tonumber(date("*t").wday) or 1
        if tbl and tbl[idx] then return tbl[idx] end
    end
    return original(style)
end

ns.CNStyle_ChineseWeekday = M
return M
