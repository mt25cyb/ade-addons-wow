-- ADE_TimePanel / Modules/TimeFormat.lua — 时段标记格式化 API（聚合入口）
-- 实现已拆分到 Modules/TimeFormat/{Meridiem,DateTime}.lua，本文件按原名绑定全部
-- 对外 API，调用方（Clock / Options）无需改动。加载顺序见 .toc。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local TF = ns.TimeFormat or {}
ns.TimeFormat = TF
local M, D = TF.Meridiem, TF.DateTime

TF.ChineseSeason    = M.ChineseSeason
TF.IsCJKLocale      = M.IsCJKLocale
TF.CanUseChinese    = M.CanUseChinese
TF.EffectiveStyle   = M.EffectiveStyle
TF.Format           = M.Format
TF.Styles           = M.Styles
TF.TraditionalParts = M.TraditionalParts
TF.Traditional      = M.Traditional

TF.ClockText        = D.ClockText
TF.FormatDateText   = D.FormatDateText
TF.FormatWeekday    = D.FormatWeekday
