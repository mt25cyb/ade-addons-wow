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
    MOUSEOVER_EXTRA = "懸停額外按鈕",
    SCROLL_ZOOM = "滾動縮放",
    FLYOUT_LIST = "顯示為清單",

    -- v4 完整复刻
    SECTION_FLYOUT = "小地圖圖標收納",
    SECTION_BUTTONS = "按鈕行",
    INTERACT_BTN_SIZE = "組按鈕大小",
    ROW_SPACING = "組按鈕間距",
    GROW_DIR = "收納彈出方向",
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
    BTN_SIZE = "收納按鈕大小",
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

    -- b022 收納盒結構
    COLLECTOR_COLS = "每行按鈕數",
    COLLECTOR_SPACING = "收納按鈕間距",

    -- b024 收納彈出方向
    GROW_DIR_AUTO = "自動",
    GROW_DIR_UP = "上",
    GROW_DIR_DOWN = "下",
    GROW_DIR_LEFT = "左",
    GROW_DIR_RIGHT = "右",
    COLLECTOR_MASQUE = "Masque 皮膚",
    COLLECTOR_MASQUE_NOTE = "啟用且已安裝 Masque 時，收納圖標使用 Masque 皮膚；預設關閉，關閉時圖標保持原外觀。",
    MASQUE_GROUP_COLLECTOR = "收納按鈕",
    LABEL_MINIMAP_ICON = "顯示小地圖圖示",
})
