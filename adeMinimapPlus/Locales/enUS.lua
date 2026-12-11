-- adeMinimapPlus / Locales/enUS.lua — 文案（v7r2 Locale API 注册）
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
ns.Locale.Register("enUS", {

    -- 设置页

    -- 收纳
    SECTION_FLYOUT = "Button Flyout",
    FLYOUT_LIST = "List view (show button names)",

    -- 信息

    -- 额外按钮

    -- 视图

    -- Tooltip
    SECTION_TOOLTIP = "Tooltips",
    TT_VAULT = "Show Great Vault progress",

    -- 通用

    -- v3 新增：微缩地图与便捷功能按钮
    SECTION_BUTTONS = "Minimap & QOL Buttons",
    MOUSEOVER_EXTRA = "Mouseover Extra Buttons",
    SCROLL_ZOOM = "Scroll to Zoom",
    FLYOUT_LIST = "Show as List",

    -- v4 完整复刻
    SECTION_FLYOUT = "Minimap Icon Flyout",
    SECTION_BUTTONS = "Button Row",
    INTERACT_BTN_SIZE = "Group Button Size",
    ROW_SPACING = "Group Button Spacing",
    GROW_DIR = "Collector Popup Direction",
    SECTION_TOOLTIP = "Tooltips",
    FRIENDS_CAP = "Friends Tooltip Cap",
    TOOLTIP_SCALE = "Tooltip Size",
    SHOW_NOTES = "Show Notes",
    SECTION_HIDE = "Hide & Cleanup",
    HIDE_COMPARTMENT = "Hide Addon Compartment",
    HIDE_ACTIVITY = "Hide Activity Button",
    HIDE_EXPANSION = "Hide Expansion Button",

    -- b008 按钮组重构
    SECTION_BUTTONS = "Button Group",
    BTN_SIZE = "Collected Button Size",
    ANCHOR_TR = "Top Right",
    ANCHOR_BR = "Bottom Right",
    ANCHOR_BL = "Bottom Left",
    ANCHOR_TL = "Top Left",
    GROUP_ANCHOR = "Anchor",
    GROUP_GROW = "Growth Direction",
    GROW_CW = "Clockwise",
    GROW_CCW = "Counterclockwise",
    GROUP_FREE_MOVE = "Group Free Move",
    PLUMBER_NOTE = "When Plumber is loaded, Hide Expansion Button is disabled but its setting is kept.",
    SECTION_FRIENDS = "Friend Groups",

    -- b022 收纳盒结构
    COLLECTOR_COLS = "Buttons Per Row",
    COLLECTOR_SPACING = "Collected Button Spacing",

    -- b024 收纳弹出方向
    GROW_DIR_AUTO = "Auto",
    GROW_DIR_UP = "Up",
    GROW_DIR_DOWN = "Down",
    GROW_DIR_LEFT = "Left",
    GROW_DIR_RIGHT = "Right",
    COLLECTOR_MASQUE = "Masque skin",
    COLLECTOR_MASQUE_NOTE = "When enabled and Masque is installed, collected icons use the Masque skin. Off by default; icons keep their original look otherwise.",
    MASQUE_GROUP_COLLECTOR = "Collector Buttons",
    LABEL_MINIMAP_ICON = "Show Minimap Icon",
})
