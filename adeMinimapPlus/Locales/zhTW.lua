-- adeMinimapPlus / Locales/zhTW.lua — 文案（v7r2 Locale API 注册）
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
ns.Locale.Register("zhTW", {

    -- 設定頁

    -- 收納
    SECTION_FLYOUT = "按鈕收納",
    FLYOUT_LIST = "清單檢視（顯示按鈕名稱）",

    -- 資訊

    -- 額外按鈕

    -- 檢視

    -- 提示
    SECTION_TOOLTIP = "滑鼠提示",
    TT_VAULT = "顯示大寶庫進度",

    -- 通用

    -- v3 新增：微缩地图与便捷功能按钮
    SECTION_BUTTONS = "微縮地圖與便捷功能按鈕",
    BTN_SIZE = "組內按鈕大小",
    MOUSEOVER_EXTRA = "懸停額外按鈕",
    SCROLL_ZOOM = "滾動縮放",
    FLYOUT_LIST = "顯示為清單",

    -- v4 完整复刻
    SECTION_FLYOUT = "小地圖圖標收納",
    FLYOUT_NOTE = "逐按鈕取消收納列表暫未提供；默認全部收納。",
    BTN_BG = "按鈕背景",
    SECTION_BUTTONS = "按鈕行",
    INTERACT_BTN_SIZE = "按鈕大小",
    ROW_SPACING = "圖標間距",
    GROW_DIR = "彈出方向",
    SECTION_TOOLTIP = "提示框",
    FRIENDS_CAP = "好友提示上限",
    TOOLTIP_SCALE = "提示框大小",
    SHOW_NOTES = "顯示備註",
    SECTION_HIDE = "隱藏與清理",
    HIDE_COMPARTMENT = "隱藏插件收納按鈕",
    HIDE_ACTIVITY = "隱藏活動按鈕",
    HIDE_EXPANSION = "隱藏資料片按鈕",

    -- b008 按钮组重构
    SECTION_BUTTONS = "按鈕組",
    BTN_SIZE = "被收納按鈕的大小",
    ANCHOR_TR = "右上",
    ANCHOR_BR = "右下",
    ANCHOR_BL = "左下",
    ANCHOR_TL = "左上",
    GROUP_ANCHOR = "定位",
    GROUP_GROW = "增長方向",
    GROW_CW = "順時針方向",
    GROW_CCW = "逆時針方向",
    GROUP_FREE_MOVE = "按鈕組自由移動",
    PLUMBER_NOTE = "Plumber 載入時「隱藏資料片按鈕」由 Plumber 接管，此項停用但保留設定值。",
    SECTION_FRIENDS = "好友分組",
})
