-- adeAchDateFormat / Locales/enUS.lua — English
local ns = _G.adeAchDateFormat or {}
_G.adeAchDateFormat = ns
ns.Locale.Register("enUS", {
    ADDON_TITLE = "adeAchDateFormat",
    GROUP_FORMAT = "Date format",
    GROUP_SCOPE = "Scope",
    HEADING_DATE_FORMAT = "ACHIEVEMENT DATE FORMAT",
    HEADING_SCOPE = "WHERE IT APPLIES",

    LABEL_PRESET = "Preset",
    LABEL_HIDE_TIME = "Hide Time (no HH:MM)",
    LABEL_CUSTOM = "Custom format",
    LABEL_ENABLE_NATIVE = "Blizzard achievement UI",
    LABEL_ENABLE_KROWI = "Krowi's Achievement Filter",
    LABEL_ENABLE_PRAT = "Prat 3.0 (chat achievement date)",

    PRESET_1 = "Day/Month/Year 24h",
    PRESET_2 = "Day/Month/Year 12h",
    PRESET_3 = "Month/Day/Year 24h",
    PRESET_4 = "Month/Day/Year 12h",
    PRESET_5 = "Year/Month/Day 24h",
    PRESET_6 = "Year/Month/Day 12h",
    PRESET_7 = "Locale full date",
    PRESET_CUSTOM = "Custom",

    NOTE_FORMAT = "Presets mirror Krowi's event reminder formats. Achievement dates have no time, so %R / %I:%M %p show 00:00 / 12:00 AM — enable \"Hide Time\" to strip them. Custom is used only when Custom is selected.",
    NOTE_FORMAT_TOKENS = "%Y year (4 digits) | %y year (2 digits) | %m month | %d day | %H hour | %M minute | %R HH:MM | %I 12-hour | %p AM/PM | %B full month | %b short month | %A full weekday | %a short weekday | %c locale date/time. Month and weekday names use your client's locale.",
    NOTE_SCOPE = "Direct text writes apply to every locale. The achievement-link tooltip rewrite is active only on zhCN. Disable Z_AchievementDateFormat when using this addon to avoid two addons writing the same text.",
    NOTE_Z_CONFLICT = "If Z_AchievementDateFormat is also enabled, both addons may write the same date text; disable Z to keep one format.",

    MSG_RESET = "settings reset to defaults.",
    MSG_REFRESH_ERROR = "refresh error: %s",
    MSG_NATIVE_HOOKED = "Blizzard achievement UI date hooks installed.",
    MSG_KROWI_HOOKED = "Krowi's Achievement Filter date hook installed.",
    MSG_PRAT_HOOKED = "Prat 3.0 achievements date hook installed.",
    MSG_PRAT_UNHOOKED = "Prat 3.0 achievements date hook removed.",
    MSG_LINK_HOOKED = "achievement link tooltip hook installed.",
    CMD_HELP = "commands: /aadf, /aadf reset",

    DESC_ENABLE_KROWI = "Apply the date format to Krowi's Achievement Filter list display.",
    DESC_NEED_KROWI = "Krowi's Achievement Filter not detected; this option is disabled.",
    DESC_ENABLE_PRAT = "Apply the date format to achievement links in chat via Prat 3.0.",
    DESC_NEED_PRAT = "Prat 3.0 not detected; this option is disabled.",

    BTN_DEFAULTS = "Restore defaults",
    CHANGED_COUNT = "%d changed",
    MM_LEFT = "Left-click: open settings",
    LABEL_MINIMAP_ICON = "Show Minimap Icon",
})
