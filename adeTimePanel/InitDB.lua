--[==[ ADE_TimePanel / InitDB.lua — 默认存档（仅时钟）
从 adeTimerHUD/InitDB.lua:80-100,153-158,169-172 摘取时钟键，零外部依赖。
存档 ADEDB_TIMEPANEL.settings.*；颜色 8 位 hex AARRGGBB（与 Clock HexToRGBA 同口径）。
position.x = 面板中心 X、y = 面板顶边 Y（UIParent 坐标；r057 基准）。
]==]
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
ns.L = ns.Locale and ns.Locale.Pick() or {}

local defaultDateFormat = "%Y年%m月%d日"
if GetLocale() ~= "zhCN" and GetLocale() ~= "zhTW" then
    defaultDateFormat = "%B %d, %Y"
end

local function defaultFont(outline, color)
    return {
        face = "Game Default",
        outline = outline or "NONE",
        color = color or "ffffffff",
    }
end

local function classFont(outline, color)
    local f = defaultFont(outline, color)
    f.useClassColor = true
    return f
end

ns.defaults = {
    settings = {
        shown = true,
        use24 = false,
        useTraditionalTime = false,
        frameLocked = false,
        showBorder = false,
        frameColor = "ff000000",
        frameAlpha = 0.2,
        borderColor = "ffffb200",
        panelScale = 1.0,
        panelAlpha = 1.0,
        timeSource = "LOCAL",
        meridiemStyle = "INTERNATIONAL",
        forceChineseMeridiem = false,
        showPrefix = false,
        dateMode = "BOTH",
        dateFormat = defaultDateFormat,
        dateHideYear = true,
        weekdayStyle = "LOCAL_SHORT",
        -- 中式风格扩展子插件接口（主插件预留，未加载子插件时无行为）
        lunarEnabled = false,
        lunarShowFestival = true,
        lunarYearStyle = "ZODIAC",   -- GANZHI / ZODIAC / REPUBLIC
        lunarShowGregorian = false,
        childFontOffset = 0,
        icon = {
            mode = "ALWAYS",          -- ALWAYS / HOVER / HIDDEN
            alpha = 1.0,
        },
        -- 小地图图标（默认关闭；位置角度与显隐由 MinimapButton 碎片维护）
        minimapEnabled = false,
        minimapAngle = 225,
        font = {
            time = defaultFont("THICKOUTLINE", "ffffffff"),
            date = defaultFont("OUTLINE", "ffa0a0a0"),
            weekday = defaultFont("OUTLINE", "ffa0a0a0"),
            meridiem = classFont("OUTLINE", "ff66bbff"),
            prefix = classFont("OUTLINE", "ff66bbff"),
        },
        position = {
            x = nil,
            y = nil,
        },
    },
}
