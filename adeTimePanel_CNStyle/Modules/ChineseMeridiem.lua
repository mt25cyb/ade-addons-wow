-- adeTimePanel_CNStyle / Modules/ChineseMeridiem.lua — 中文时段（季节边界）
-- 从 adeTimePanel/Modules/TimeFormat/Meridiem.lua:11-69 原样迁入；L 由子插件本地化注入。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local M = {}
local L = {}

function M.SetLocale(table) L = table or {} end

local SEASON_BOUNDS = {
    MID = { 360, 480, 660, 780, 1020, 1110 },
    SUMMER = { 330, 480, 660, 780, 1020, 1140 },
    WINTER = { 390, 480, 660, 780, 1020, 1080 },
}
local CJK_LOCALES = { zhCN = true, zhTW = true, koKR = true }

function M.ChineseSeason()
    local t = date("*t")
    local md = (tonumber(t.month) or 1) * 100 + (tonumber(t.day) or 1)
    if (md >= 206 and md <= 505) or (md >= 806 and md <= 1105) then
        return "MID"
    elseif md >= 506 and md <= 805 then
        return "SUMMER"
    end
    return "WINTER"
end

local function Labels(csv)
    local out = {}
    for part in tostring(csv or ""):gmatch("[^,]+") do out[#out + 1] = part end
    return out
end

function M.IsCJKLocale()
    return CJK_LOCALES[GetLocale()] == true
end

function M.CanUseChinese(force)
    return M.IsCJKLocale() or force == true
end

function M.EffectiveStyle(style, force)
    if M.CanUseChinese(force) then return style end
    return "INTERNATIONAL"
end

--- CHINESE 分支返回季节时段标签；其它风格回退国际格式（主插件 AM/PM 语义）。
function M.Format(hour, minute, style)
    local h = tonumber(hour) or 0
    if style == "CHINESE" then
        local labels = Labels(L.CN_PERIOD_LABELS)
        local mins = h * 60 + (tonumber(minute) or 0)
        if mins < 0 then mins = 0 elseif mins > 1439 then mins = 1439 end
        local bounds = SEASON_BOUNDS[M.ChineseSeason()] or SEASON_BOUNDS.MID
        for i, b in ipairs(bounds) do
            if mins < b then return labels[i] or "" end
        end
        return labels[#labels] or ""
    end
    return (h >= 12) and "PM" or "AM"
end

function M.Styles()
    return {
        { value = "INTERNATIONAL", text = "AM/PM" },
        { value = "CHINESE", text = L.MERIDIEM_CHINESE or "Chinese periods" },
    }
end

ns.CNStyle_ChineseMeridiem = M
return M
