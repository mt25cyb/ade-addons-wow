-- adeTimePanel_CNStyle / Locales/zhTW.lua — 中式风格文案
local addonName = ...
local ns = _G.ADE_TimePanel or {}
ns.Locale.Register("zhTW", {
    LABEL_USE_TRADITIONAL_TIME = "使用中國傳統計時法",
    CONFIRM_TRADITIONAL_TIME = "非中文客戶端可能缺少中文字形，啟用後時辰與刻可能顯示為方塊。確認啟用「使用中國傳統計時法」嗎？",
    CONFIRM_TRADITIONAL_YES = "仍然啟用",
    CONFIRM_TRADITIONAL_NO = "取消",
    MERIDIEM_CHINESE = "中文格式（凌晨/上午/…）",
    CN_PERIOD_LABELS = "凌晨,早晨,上午,中午,下午,傍晚,晚上",
    LABEL_FORCE_CHINESE_MERIDIEM = "強制使用中文格式",
    NOTE_FORCE_CHINESE_MERIDIEM = "非中日韓客戶端可能缺少中文字形，開啟後才能選擇中文時段格式（可能顯示亂碼）。",
    WEEKDAY_LOCAL_FULL = "本地語言 · 全稱",
    WEEKDAY_LOCAL_SHORT = "本地語言 · 縮寫",

    SUBH_CN_STYLE = "中式風格計時",
    LABEL_LUNAR_ENABLED = "顯示農曆",
    LABEL_LUNAR_FESTIVAL = "顯示傳統節日/節氣",
    LABEL_LUNAR_YEAR_STYLE = "傳統紀年",
    LUNAR_YEAR_GANZHI = "干支紀年",
    LUNAR_YEAR_ZODIAC = "生肖紀年",
    LUNAR_YEAR_REPUBLIC = "共和國紀年",
    LABEL_LUNAR_GREGORIAN = "顯示公曆日期",
})
