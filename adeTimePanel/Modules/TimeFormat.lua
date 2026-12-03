-- ADE_TimePanel / Modules/TimeFormat.lua — 时段格式化 API（聚合入口 + 中式风格扩展点）
-- 实现在 Modules/TimeFormat/{Meridiem,DateTime}.lua；中式能力由扩展子插件
-- adeTimePanel_CNStyle 通过 TF.RegisterCNStyle 接入（未加载时主插件纯国际格式）。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local TF = ns.TimeFormat or {}
ns.TimeFormat = TF
local M, D = TF.Meridiem, TF.DateTime

TF.IsCJKLocale      = M.IsCJKLocale
TF.CanUseChinese    = M.CanUseChinese
TF.EffectiveStyle   = M.EffectiveStyle
TF.Format           = M.Format
TF.Styles           = M.Styles

TF.ClockText        = D.ClockText
TF.FormatDateText   = D.FormatDateText
TF.FormatWeekday    = D.FormatWeekday

-- 中式风格扩展点：只接受首次注册，避免多副本互相覆盖。
-- style 可选字段：TraditionalParts / Traditional / ChineseSeason / IsCJKLocale /
-- CanUseChinese / EffectiveStyle / Format / Styles / WeekdayLocal / LunarText。
TF.CNStyle = nil
function TF.RegisterCNStyle(style)
    if TF.CNStyle or type(style) ~= "table" then return false end
    TF.CNStyle = style
    local map = {
        TraditionalParts = "TraditionalParts", Traditional = "Traditional",
        ChineseSeason = "ChineseSeason", IsCJKLocale = "IsCJKLocale",
        CanUseChinese = "CanUseChinese", EffectiveStyle = "EffectiveStyle",
        Format = "Format", Styles = "Styles", LunarText = "LunarText",
    }
    for key, target in pairs(map) do
        if type(style[key]) == "function" then TF[target] = style[key] end
    end
    return true
end
