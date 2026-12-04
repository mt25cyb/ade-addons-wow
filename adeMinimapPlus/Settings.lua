-- adeMinimapPlus / Settings.lua — 设置窗（单页，完整对齐 EUI「微缩地图与便捷功能按钮」+ 隐藏开关）
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local S = ns.SettingsUI
local L = ns.L or {}

local win

-- 4 定位（用户确认：右上/右下/左下/左上 → 时钟 1:30/4:30/7:30/10:30）
local ANCHORS = {
    TR = L.ANCHOR_TR or "右上",
    BR = L.ANCHOR_BR or "右下",
    BL = L.ANCHOR_BL or "左下",
    TL = L.ANCHOR_TL or "左上",
}
-- 左下禁用：资料片按钮显示时（含 Plumber 替换按钮）
local function BlDisabled()
    return ns.Modules.HideButtons and ns.Modules.HideButtons.IsFolioVisible and ns.Modules.HideButtons.IsFolioVisible()
end
-- 隐藏资料片按钮禁用：Plumber 加载且替换按钮可见
local function HideExpansionDisabled()
    return ns.Modules.HideButtons and ns.Modules.HideButtons.IsPlumberActive and ns.Modules.HideButtons.IsPlumberActive()
end

local function BuildPage()
    S.Subheading(L.SECTION_FLYOUT or "小地图图标收纳")
    S.SideBySide({
        { kind = "Range", key = "addonBtnSize", label = L.BTN_SIZE or "被收纳按钮的大小", min = 14, max = 40, step = 1 },
        { kind = "Toggle", key = "collectorAsList", label = L.FLYOUT_LIST or "显示为列表" },
    })
    S.SideBySide({
        { kind = "Toggle", key = "mouseoverExtraBtns", label = L.MOUSEOVER_EXTRA or "悬停额外按钮" },
        { kind = "Toggle", key = "btnBackgrounds", label = L.BTN_BG or "按钮背景" },
    })
    S.Note(L.FLYOUT_NOTE or "取消收纳分组：在设置中不提供逐按钮列表时，保持默认全部收纳。")

    S.Subheading(L.SECTION_BUTTONS or "按钮组")
    S.SideBySide({
        { kind = "Select", key = "btnGroupAnchor", label = L.GROUP_ANCHOR or "定位",
          items = function()
              local items = S.Items(ANCHORS)
              for _, item in ipairs(items) do
                  if item.value == "BL" then item.disabled = BlDisabled() end
              end
              return items
          end },
        { kind = "Select", key = "btnGroupGrowDir", label = L.GROUP_GROW or "增长方向",
          items = S.Items({ cw = L.GROW_CW or "顺时针方向", ccw = L.GROW_CCW or "逆时针方向" }) },
    })
    S.SideBySide({
        { kind = "Range", key = "interactableBtnSize", label = L.INTERACT_BTN_SIZE or "按钮大小", min = 14, max = 40, step = 1 },
        { kind = "Range", key = "btnRowSpacing", label = L.ROW_SPACING or "图标间距", min = -20, max = 40, step = 1 },
    })
    S.SideBySide({
        { kind = "Toggle", key = "groupFreeMove", label = L.GROUP_FREE_MOVE or "按钮组自由移动" },
        { kind = "Select", key = "collectorGrowDir", label = L.GROW_DIR or "弹出方向",
          items = S.Items({ auto = "Auto", up = "Up", down = "Down", left = "Left", right = "Right" }) },
    })

    S.Subheading(L.SECTION_TOOLTIP or "提示框")
    S.SideBySide({
        { kind = "Range", key = "friendsMaxRows", label = L.FRIENDS_CAP or "好友提示上限", min = 0, max = 30, step = 1 },
        { kind = "Range", key = "customTooltipScale", label = L.TOOLTIP_SCALE or "提示框大小", min = 0.5, max = 2.0, step = 0.01 },
    })
    S.SideBySide({
        { kind = "Toggle", key = "friendsShowNotes", label = L.SHOW_NOTES or "显示备注" },
        { kind = "Toggle", key = "scrollZoom", label = L.SCROLL_ZOOM or "滚动缩放" },
    })

    S.Subheading(L.SECTION_HIDE or "隐藏与清理")
    S.Toggle({ key = "hideCompartmentButton", label = L.HIDE_COMPARTMENT or "隐藏插件收纳按钮" })
    S.Toggle({ key = "hideActivityButton", label = L.HIDE_ACTIVITY or "隐藏活动按钮" })
    S.Toggle({ key = "hideExpansionButton", label = L.HIDE_EXPANSION or "隐藏资料片按钮",
               disabled = HideExpansionDisabled })
    S.Note(L.PLUMBER_NOTE or "Plumber 加载时「隐藏资料片按钮」由 Plumber 接管，此项禁用但保留设置值。")
end

local function EnsureWindow()
    if win then return end
    win = S.Window.Create({
        name = "AdeMinimapPlusSettings",
        addonName = addonName,
        onPageChange = function() BuildPage() end,
    })
    ns.SettingsFrame = win:GetFrame()
end

function ns.RefreshSettings()
    if win then win:Refresh() end
end

function ns.ToggleSettings()
    if not ns.db then ns:Init() end
    EnsureWindow()
    win:Toggle()
end

ns.Settings = ns.Settings or {}
ns.Settings.Toggle = ns.ToggleSettings
