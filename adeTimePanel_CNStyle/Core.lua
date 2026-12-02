-- adeTimePanel_CNStyle / Core.lua — 中式风格扩展入口
-- 依附主插件 adeTimePanel（TOC 声明 Dependencies），加载时把三项能力注册进去。
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local L = ns.L or {}
local TF = ns.TimeFormat
local S = ns.SettingsUI

if not TF or not TF.RegisterCNStyle then return end

local MTraditional, MMeridiem, MWeekday

-- 模块由 TOC 顺序加载并挂到 ns，这里直接取。
MTraditional = ns.CNStyle_Traditional
MMeridiem = ns.CNStyle_ChineseMeridiem
MWeekday = ns.CNStyle_ChineseWeekday
if not MTraditional or not MMeridiem or not MWeekday then return end

MMeridiem.SetLocale(L)

--- 覆盖主插件 FormatWeekday：只在 LOCAL_SHORT 用中文表，其余回退原实现。
local originalWeekday = TF.FormatWeekday

TF.RegisterCNStyle({
    TraditionalParts = MTraditional.TraditionalParts,
    Traditional = MTraditional.Traditional,
    ChineseSeason = MMeridiem.ChineseSeason,
    IsCJKLocale = MMeridiem.IsCJKLocale,
    CanUseChinese = MMeridiem.CanUseChinese,
    EffectiveStyle = MMeridiem.EffectiveStyle,
    Format = MMeridiem.Format,
    Styles = MMeridiem.Styles,
    WeekdayLocal = MWeekday.LOCAL_WEEKDAYS_SHORT,
})

TF.FormatWeekday = function(style) return MWeekday.FormatWeekday(originalWeekday, style) end

--- 设置项接入：在原位置恢复三个中式选项。
if not S or not S.RegisterRows then return end

local TRAD_CONFIRM = "ADE_TIMEPANEL_CONFIRM_TRADITIONAL"
StaticPopupDialogs[TRAD_CONFIRM] = {
    text = L.CONFIRM_TRADITIONAL_TIME,
    button1 = L.CONFIRM_TRADITIONAL_YES,
    button2 = L.CONFIRM_TRADITIONAL_NO,
    OnAccept = function()
        S.WritePath("useTraditionalTime", true)
        S.Apply("useTraditionalTime")
        ns.RefreshSettings()
    end,
    OnCancel = function() ns.RefreshSettings() end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

S.RegisterRows("traditional", function(ui)
    ui.Toggle({ key = "useTraditionalTime", label = L.LABEL_USE_TRADITIONAL_TIME,
        set = function(value)
            if value and not MMeridiem.IsCJKLocale() then
                StaticPopup_Show(TRAD_CONFIRM)
                return
            end
            ui.WritePath("useTraditionalTime", value)
            ui.Apply("useTraditionalTime")
            ns.RefreshSettings()
        end })
end)

S.RegisterRows("meridiem", function(ui)
    if MMeridiem.IsCJKLocale() then return end
    ui.Note(L.NOTE_FORCE_CHINESE_MERIDIEM)
    ui.Toggle({ key = "forceChineseMeridiem", label = L.LABEL_FORCE_CHINESE_MERIDIEM,
        set = function(value)
            ui.WritePath("forceChineseMeridiem", value)
            ui.Apply("forceChineseMeridiem")
            ns.RefreshSettings()
        end })
end)

-- weekday 槽：主插件 WeekdayStyleItems 检测到 CNStyle.WeekdayLocal 后自动恢复 LOCAL_SHORT 选项，
-- 无需额外行；保留注册位供后续农历等扩展使用。
