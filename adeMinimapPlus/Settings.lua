-- adeMinimapPlus / Settings.lua — 设置窗（单页，完整对齐 EUI「微缩地图与便捷功能按钮」+ 隐藏开关）
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local S = ns.SettingsUI
local L = ns.L

local win

-- 4 定位（用户确认：右上/右下/左下/左上 → 时钟 1:30/4:30/7:30/10:30）
local ANCHORS = {
    TR = L.ANCHOR_TR,
    BR = L.ANCHOR_BR,
    BL = L.ANCHOR_BL,
    TL = L.ANCHOR_TL,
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
    S.Subheading(L.SECTION_FLYOUT)
    S.SideBySide({
        { kind = "Range", key = "addonBtnSize", label = L.BTN_SIZE, min = 14, max = 40, step = 1 },
        { kind = "Toggle", key = "collectorAsList", label = L.FLYOUT_LIST },
    }, { 1, 1 })
    S.SideBySide({
        { kind = "Toggle", key = "mouseoverExtraBtns", label = L.MOUSEOVER_EXTRA },
        { kind = "Toggle", key = "btnBackgrounds", label = L.BTN_BG },
    })
    S.Note(L.FLYOUT_NOTE)

    S.Subheading(L.SECTION_BUTTONS)
    S.SideBySide({
        { kind = "Select", key = "btnGroupAnchor", label = L.GROUP_ANCHOR,
          items = function()
              local items = S.Items(ANCHORS)
              for _, item in ipairs(items) do
                  if item.value == "BL" then item.disabled = BlDisabled() end
              end
              return items
          end },
        { kind = "Select", key = "btnGroupGrowDir", label = L.GROUP_GROW,
          items = S.Items({ cw = L.GROW_CW, ccw = L.GROW_CCW }) },
    })
    S.SideBySide({
        { kind = "Range", key = "interactableBtnSize", label = L.INTERACT_BTN_SIZE, min = 14, max = 40, step = 1 },
        { kind = "Range", key = "btnRowSpacing", label = L.ROW_SPACING, min = -20, max = 40, step = 1 },
    })
    S.SideBySide({
        { kind = "Toggle", key = "groupFreeMove", label = L.GROUP_FREE_MOVE },
        { kind = "Select", key = "collectorGrowDir", label = L.GROW_DIR,
          items = S.Items({ auto = "Auto", up = "Up", down = "Down", left = "Left", right = "Right" }) },
    })

    S.Subheading(L.SECTION_TOOLTIP)
    S.SideBySide({
        { kind = "Range", key = "friendsMaxRows", label = L.FRIENDS_CAP, min = 0, max = 30, step = 1 },
        { kind = "Range", key = "customTooltipScale", label = L.TOOLTIP_SCALE, min = 0.5, max = 2.0, step = 0.01 },
    })
    S.SideBySide({
        { kind = "Toggle", key = "friendsShowNotes", label = L.SHOW_NOTES },
        { kind = "Toggle", key = "scrollZoom", label = L.SCROLL_ZOOM },
    })

    S.Subheading(L.SECTION_HIDE)
    S.Toggle({ key = "hideCompartmentButton", label = L.HIDE_COMPARTMENT })
    S.Toggle({ key = "hideActivityButton", label = L.HIDE_ACTIVITY })
    S.Toggle({ key = "hideExpansionButton", label = L.HIDE_EXPANSION,
               disabled = HideExpansionDisabled })
    S.Note(L.PLUMBER_NOTE)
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
