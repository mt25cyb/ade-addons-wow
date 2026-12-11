-- adeMinimapPlus / Locales/zhCN.lua — 文案（v7r2 Locale API 注册）
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
ns.Locale.Register("zhCN", {

    -- 设置页

    -- 收纳
    SECTION_FLYOUT = "按钮收纳",
    FLYOUT_LIST = "列表视图（显示按钮名称）",

    -- 信息

    -- 额外按钮

    -- 视图

    -- Tooltip
    SECTION_TOOLTIP = "鼠标提示",
    TT_VAULT = "显示大宝库进度",

    -- 通用

    -- v3 新增：微缩地图与便捷功能按钮
    SECTION_BUTTONS = "微缩地图与便捷功能按钮",
    MOUSEOVER_EXTRA = "悬停额外按钮",
    SCROLL_ZOOM = "滚动缩放",
    FLYOUT_LIST = "显示为列表",

    -- v4 完整复刻
    SECTION_FLYOUT = "小地图图标收纳",
    SECTION_BUTTONS = "按钮行",
    INTERACT_BTN_SIZE = "组按钮大小",
    ROW_SPACING = "组按钮间距",
    GROW_DIR = "收纳弹出方向",
    SECTION_TOOLTIP = "提示框",
    FRIENDS_CAP = "好友提示上限",
    TOOLTIP_SCALE = "提示框大小",
    SHOW_NOTES = "显示备注",
    SECTION_HIDE = "隐藏与清理",
    HIDE_COMPARTMENT = "隐藏插件收纳按钮",
    HIDE_ACTIVITY = "隐藏活动按钮",
    HIDE_EXPANSION = "隐藏资料片按钮",

    -- b008 按钮组重构
    SECTION_BUTTONS = "按钮组",
    BTN_SIZE = "收纳按钮大小",
    ANCHOR_TR = "右上",
    ANCHOR_BR = "右下",
    ANCHOR_BL = "左下",
    ANCHOR_TL = "左上",
    GROUP_ANCHOR = "定位",
    GROUP_GROW = "增长方向",
    GROW_CW = "顺时针方向",
    GROW_CCW = "逆时针方向",
    GROUP_FREE_MOVE = "按钮组自由移动",
    PLUMBER_NOTE = "Plumber 加载时「隐藏资料片按钮」由 Plumber 接管，此项禁用但保留设置值。",
    SECTION_FRIENDS = "好友分组",

    -- b022 收纳盒结构
    COLLECTOR_COLS = "每行按钮数",
    COLLECTOR_SPACING = "收纳按钮间距",

    -- b024 收纳弹出方向
    GROW_DIR_AUTO = "自动",
    GROW_DIR_UP = "上",
    GROW_DIR_DOWN = "下",
    GROW_DIR_LEFT = "左",
    GROW_DIR_RIGHT = "右",
    COLLECTOR_MASQUE = "Masque 皮肤",
    COLLECTOR_MASQUE_NOTE = "启用且已安装 Masque 时，收纳图标使用 Masque 皮肤；默认关闭，关闭时图标保持原外观。",
    MASQUE_GROUP_COLLECTOR = "收纳按钮",
    LABEL_MINIMAP_ICON = "显示小地图图标",
})
