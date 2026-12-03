-- adeTimePanel_CNStyle / Modules/TraditionalTime.lua — 中国传统计时（时辰/刻）
-- 从 adeTimePanel/Modules/TimeFormat/Meridiem.lua:71-90 原样迁入。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local M = {}

local SHICHEN_LABELS = {
    "子时", "丑时", "寅时", "卯时", "辰时", "巳时",
    "午时", "未时", "申时", "酉时", "戌时", "亥时"
}
local KE_LABELS = {
    "初刻", "一刻", "二刻", "三刻", "四刻", "五刻", "六刻", "七刻", "八刻"
}

function M.TraditionalParts(hour, minute)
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

function M.Traditional(hour, minute)
    local a, b = M.TraditionalParts(hour, minute)
    return a .. ":" .. b
end

ns.CNStyle_Traditional = M
return M
