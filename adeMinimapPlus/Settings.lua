-- adeMinimapPlus / Settings.lua — 设置窗（单页，完整对齐 EUI「微缩地图与便捷功能按钮」+ 隐藏开关）
local addonName = ...
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local S = ns.SettingsUI
local L = ns.L

local win

-- b036：先写值再 Show——ShowCollectorPanel 会读 collectorAsList 决定锚到
-- ScrollFrame 还是面板自身；若先 Show（读旧值）再写值，Build 会用新值把面板
-- 挂到仍未锚定/显示的 scroll 上，导致布局不变、关闭再开内容为空。
-- S.SetValue 内部走 ApplyAll → Collector/mod.Apply（面板已显示时重建）。
local function CollectorSet(key, value)
    S.SetValue(key, value)
    if ns.Collector and ns.Collector.ShowCollectorPanel then
        ns.Collector.ShowCollectorPanel()
    end
end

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
        { kind = "Range", key = "addonBtnSize", label = L.BTN_SIZE, min = 14, max = 40, step = 1,
          set = function(v) CollectorSet("addonBtnSize", v) end },
        { kind = "Range", key = "collectorSpacing", label = L.COLLECTOR_SPACING, min = 0, max = 20, step = 1,
          set = function(v) CollectorSet("collectorSpacing", v) end },
    }, { 1, 1 })
    -- b039：收纳盒选项并入「小地图图标收纳」分组（原独立分组标题已删）
    S.SideBySide({
        { kind = "Select", key = "collectorGrowDir", label = L.GROW_DIR, set = function(v) CollectorSet("collectorGrowDir", v) end,
          items = S.Items({
            auto = L.GROW_DIR_AUTO, up = L.GROW_DIR_UP, down = L.GROW_DIR_DOWN,
            left = L.GROW_DIR_LEFT, right = L.GROW_DIR_RIGHT,
          }) },
        { kind = "Range", key = "collectorCols", label = L.COLLECTOR_COLS, min = 4, max = 16, step = 1,
          set = function(v) CollectorSet("collectorCols", v) end },
    })
    S.SideBySide({
        { kind = "Toggle", key = "collectorAsList", label = L.FLYOUT_LIST,
          set = function(v) CollectorSet("collectorAsList", v) end },
        { kind = "Toggle", key = "collectorMasque", label = L.COLLECTOR_MASQUE,
          set = function(v) CollectorSet("collectorMasque", v) end,
          disabled = function()
              return not (ns.Collector and ns.Collector.Masque
                          and ns.Collector.Masque.Available())
          end },
    })
    S.Note(L.COLLECTOR_MASQUE_NOTE)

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
        { kind = "Range", key = "interactableBtnSize", label = L.INTERACT_BTN_SIZE, min = 16, max = 46, step = 1 },
        { kind = "Range", key = "btnRowSpacing", label = L.ROW_SPACING, min = -20, max = 40, step = 1 },
    })
    S.SideBySide({
        { kind = "Toggle", key = "mouseoverExtraBtns", label = L.MOUSEOVER_EXTRA },
        { kind = "Toggle", key = "groupFreeMove", label = L.GROUP_FREE_MOVE },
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
    -- 全 ADEv7.2 统一：文案「显示小地图图标」、勾选=显示（bind minimapEnabled）。
    S.SideBySide({
        { kind = "Toggle", key = "minimapEnabled", label = L.LABEL_MINIMAP_ICON },
    })
    S.SideBySide({
        { kind = "Toggle", key = "hideCompartmentButton", label = L.HIDE_COMPARTMENT },
        { kind = "Toggle", key = "hideActivityButton", label = L.HIDE_ACTIVITY },
        { kind = "Toggle", key = "hideExpansionButton", label = L.HIDE_EXPANSION, disabled = HideExpansionDisabled },
    })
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
