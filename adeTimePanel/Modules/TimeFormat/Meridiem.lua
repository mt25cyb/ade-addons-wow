-- ADE_TimePanel / Modules/TimeFormat/Meridiem.lua — 时段标记（国际通用 AM/PM）
-- 中式时段/传统时辰已剥离到扩展子插件 adeTimePanel_CNStyle（通过 RegisterCNStyle 接入）。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local TF = ns.TimeFormat or {}
ns.TimeFormat = TF
local M = {}
TF.Meridiem = M

function M.IsCJKLocale()
    local locales = { zhCN = true, zhTW = true, koKR = true }
    return locales[GetLocale()] == true
end

function M.CanUseChinese(force)
    return M.IsCJKLocale() or force == true
end

function M.EffectiveStyle(style, force)
    if M.CanUseChinese(force) then return style end
    return "INTERNATIONAL"
end

--- 国际通用格式；CHINESE 分支由扩展子插件覆盖。
function M.Format(hour, minute, style)
    local h = tonumber(hour) or 0
    return (h >= 12) and "PM" or "AM"
end

function M.Styles()
    return {
        { value = "INTERNATIONAL", text = "AM/PM" },
    }
end
