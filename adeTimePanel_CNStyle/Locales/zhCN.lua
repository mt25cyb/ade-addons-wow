-- adeTimePanel_CNStyle / Locales/zhCN.lua — 中式风格文案
local addonName = ...
local ns = _G.ADE_TimePanel or {}
ns.Locale.Register("zhCN", {
    LABEL_USE_TRADITIONAL_TIME = "使用中国传统计时法",
    CONFIRM_TRADITIONAL_TIME = "非中文客户端可能缺少中文字形，启用后时辰与刻可能显示为方框。确认启用「使用中国传统计时法」吗？",
    CONFIRM_TRADITIONAL_YES = "仍然启用",
    CONFIRM_TRADITIONAL_NO = "取消",
    MERIDIEM_CHINESE = "中文格式（凌晨/上午/…）",
    CN_PERIOD_LABELS = "凌晨,早晨,上午,中午,下午,傍晚,晚上",
    LABEL_FORCE_CHINESE_MERIDIEM = "强制使用中文格式",
    NOTE_FORCE_CHINESE_MERIDIEM = "非中日韩客户端可能缺少中文字形，开启后才能选择中文时段格式（可能显示乱码）。",
    WEEKDAY_LOCAL_FULL = "本地语言 · 全称",
    WEEKDAY_LOCAL_SHORT = "本地语言 · 缩写",

    SUBH_CN_STYLE = "中式风格计时",
    LABEL_LUNAR_ENABLED = "显示农历",
    LABEL_LUNAR_FESTIVAL = "显示传统节日/节气",
    LABEL_LUNAR_YEAR_STYLE = "传统纪年",
    LUNAR_YEAR_GANZHI = "干支纪年",
    LUNAR_YEAR_ZODIAC = "生肖纪年",
    LUNAR_YEAR_REPUBLIC = "共和国纪年",
    LABEL_LUNAR_GREGORIAN = "显示公历日期",
})
