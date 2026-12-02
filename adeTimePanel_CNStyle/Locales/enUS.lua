-- adeTimePanel_CNStyle / Locales/enUS.lua — 中式风格文案
local addonName = ...
local ns = _G.ADE_TimePanel or {}
ns.Locale.Register("enUS", {
    LABEL_USE_TRADITIONAL_TIME = "Use Traditional Chinese Time",
    CONFIRM_TRADITIONAL_TIME = "Non-CJK clients may lack the required Chinese glyphs; the shichen/ke labels could render as tofu. Enable Traditional Chinese Time anyway?",
    CONFIRM_TRADITIONAL_YES = "Enable anyway",
    CONFIRM_TRADITIONAL_NO = "Cancel",
    MERIDIEM_CHINESE = "Chinese periods (凌晨/上午/...)",
    CN_PERIOD_LABELS = "凌晨,早晨,上午,中午,下午,傍晚,晚上",
    LABEL_FORCE_CHINESE_MERIDIEM = "Force Chinese format",
    NOTE_FORCE_CHINESE_MERIDIEM = "Chinese period labels need glyphs missing on non-CJK clients. Turn on the switch below to use them (may render as tofu).",
    WEEKDAY_LOCAL_FULL = "Local · Full",
    WEEKDAY_LOCAL_SHORT = "Local · Short",
})
