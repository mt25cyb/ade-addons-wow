-- adeAchDateFormat / Locales/zhTW.lua — 繁體中文
local ns = _G.adeAchDateFormat or {}
_G.adeAchDateFormat = ns
ns.Locale.Register("zhTW", {
    ADDON_TITLE = "adeAchDateFormat",
    GROUP_FORMAT = "日期格式",
    GROUP_SCOPE = "生效範圍",
    HEADING_DATE_FORMAT = "成就完成日期格式",
    HEADING_SCOPE = "生效範圍",

    LABEL_PRESET = "預設格式",
    LABEL_HIDE_TIME = "不顯示 時:分",
    LABEL_CUSTOM = "自訂格式",
    LABEL_ENABLE_NATIVE = "暴雪原生成就介面",
    LABEL_ENABLE_KROWI = "Krowi's Achievement Filter",
    LABEL_ENABLE_PRAT = "Prat 3.0（聊天成就日期）",

    PRESET_1 = "日/月/年 24小時",
    PRESET_2 = "日/月/年 12小時",
    PRESET_3 = "月/日/年 24小時",
    PRESET_4 = "月/日/年 12小時",
    PRESET_5 = "年/月/日 24小時",
    PRESET_6 = "年/月/日 12小時",
    PRESET_7 = "本地完整日期",
    PRESET_CUSTOM = "自訂",

    NOTE_FORMAT = "預設照搬 Krowi 事件提醒的格式。成就日期只有年月日，因此 %R / %I:%M %p 會顯示 00:00 / 12:00 AM——開啟「不顯示 時:分」可剝除。僅當選擇「自訂」時使用下方格式串。",
    NOTE_FORMAT_TOKENS = "%Y 四位年 | %y 兩位年 | %m 月 | %d 日 | %H 小時 | %M 分鐘 | %R 時:分 | %I 12小時 | %p 上午/下午 | %B 完整月份 | %b 縮寫月份 | %A 完整星期 | %a 縮寫星期 | %c 本地日期時間。月份與星期名稱取客戶端本地化。",
    NOTE_SCOPE = "直接寫文字的格式化對所有語言生效；成就連結 tooltip 的文字改寫僅在 zhCN 生效。請停用 Z_AchievementDateFormat，避免兩個插件寫同一處文字。",
    NOTE_Z_CONFLICT = "若同時啟用 Z_AchievementDateFormat，兩個插件可能寫同一處日期文字；停用 Z 可保持單一格式。",

    MSG_RESET = "設定已恢復為預設值。",
    MSG_REFRESH_ERROR = "重新整理回呼出錯：%s",
    MSG_NATIVE_HOOKED = "已設定暴雪成就介面的日期格式。",
    MSG_KROWI_HOOKED = "已設定 Krowi's Achievement Filter 的日期格式。",
    MSG_PRAT_HOOKED = "已接管 Prat 3.0 聊天成就連結的日期格式。",
    MSG_PRAT_UNHOOKED = "已恢復 Prat 3.0 聊天成就連結的原始日期。",
    MSG_LINK_HOOKED = "已設定成就連結 tooltip 的日期格式。",
    CMD_HELP = "可用指令：/aadf、/aadf reset",

    DESC_ENABLE_KROWI = "將成就完成日期格式接入 Krowi's Achievement Filter 的列表顯示。",
    DESC_NEED_KROWI = "未偵測到 Krowi's Achievement Filter，此選項已停用。",
    DESC_ENABLE_PRAT = "將聊天框成就連結的日期格式接入 Prat 3.0。",
    DESC_NEED_PRAT = "未偵測到 Prat 3.0，此選項已停用。",

    BTN_DEFAULTS = "恢復預設",
    CHANGED_COUNT = "%d 項已變更",
    MM_LEFT = "左鍵：開啟設定",
    LABEL_MINIMAP_ICON = "顯示小地圖圖示",
})
