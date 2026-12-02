-- ADE_TimePanel / Modules/TimeFormat/Meridiem.lua — 时段标记（AM/PM、中文时段、传统时辰）
-- 拆分自 Modules/TimeFormat.lua；由 TimeFormat.lua 聚合为 ns.TimeFormat 对外 API。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local L = ns.L or {}
local TF = ns.TimeFormat or {}
ns.TimeFormat = TF
local M = {}
TF.Meridiem = M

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
        { value = "INTERNATIONAL", text = L.MERIDIEM_INTERNATIONAL or "AM/PM" },
        { value = "CHINESE", text = L.MERIDIEM_CHINESE or "Chinese" },
    }
end

local SHICHEN_LABELS = { "子时", "丑时", "寅时", "卯时", "辰时", "巳时",
    "午时", "未时", "申时", "酉时", "戌时", "亥时" }
local KE_LABELS = { "初刻", "一刻", "二刻", "三刻", "四刻", "五刻", "六刻", "七刻", "八刻" }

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
