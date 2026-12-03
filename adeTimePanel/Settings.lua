-- ADE_TimePanel / Settings.lua — 设置界面构建（消费方）
-- 消费 Function/Color、UIKit/Common、UIKit/OptionRow 与 Modules 的 API。
-- 加载顺序：Function → Modules → UIKit → Settings → Core（见 .toc）。
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local S = ns.SettingsUI
local L = ns.L or {}

local P = S.P
local ReadPath = S.ReadPath
local WritePath = S.WritePath
local Apply = S.Apply
local Items = S.Items

local DATE_PRESETS = {
    { fmt = nil, style = "DATE_STYLE_LOCAL" },
    { fmt = "{EN_MON_SHORT} %d, %Y", style = "DATE_STYLE_US" },
    { fmt = "%d {EN_MON_SHORT} %Y", style = "DATE_STYLE_UK" },
    { fmt = "%m/%d/%Y", style = "DATE_STYLE_US" },
    { fmt = "%d/%m/%Y", style = "DATE_STYLE_UK" },
    { fmt = "%m-%d-%Y", style = "DATE_STYLE_US" },
    { fmt = "%d-%m-%Y", style = "DATE_STYLE_UK" },
    { fmt = "%m.%d.%Y", style = "DATE_STYLE_US" },
    { fmt = "%d.%m.%Y", style = "DATE_STYLE_UK" },
}

local function DateFormatItems()
    local out = {}
    for _, preset in ipairs(DATE_PRESETS) do
        local fmt = preset.fmt or ns.defaults.settings.dateFormat
        local ok, rendered = pcall(ns.Clock.FormatDateText, fmt, not P().dateHideYear)
        out[#out + 1] = { value = fmt, text = (ok and rendered or fmt) .. " (" .. (L[preset.style] or "") .. ")" }
    end
    return out
end

local WEEKDAY_STYLES = {
    { value = "LOCAL_FULL", label = "WEEKDAY_LOCAL_FULL" },
    { value = "EN_FULL", label = "WEEKDAY_EN_FULL" },
    { value = "EN_SHORT", label = "WEEKDAY_EN_SHORT" },
}

local function WeekdayStyleItems()
    local out = {}
    for _, item in ipairs(WEEKDAY_STYLES) do
        local ok, rendered = pcall(ns.Clock.FormatWeekday, item.value)
        out[#out + 1] = { value = item.value,
            text = (L[item.label] or item.value) .. "（" .. (ok and rendered or "") .. "）" }
    end
    -- 扩展子插件提供中文星期表时恢复 LOCAL_SHORT 选项（插在 LOCAL_FULL 之后）。
    if ns.TimeFormat and ns.TimeFormat.CNStyle and ns.TimeFormat.CNStyle.WeekdayLocal then
        local ok, rendered = pcall(ns.Clock.FormatWeekday, "LOCAL_SHORT")
        table.insert(out, 2, { value = "LOCAL_SHORT",
            text = (L.WEEKDAY_LOCAL_SHORT or "LOCAL_SHORT") .. "（" .. (ok and rendered or "") .. "）" })
    end
    return out
end

--- 扩展槽：中式风格子插件在原选项位置接入自己的设置行。
S.ExtensionRows = { traditional = {}, meridiem = {}, weekday = {}, cnStyle = {} }
function S.RegisterRows(slot, builder)
    local list = S.ExtensionRows[slot]
    if list and type(builder) == "function" then list[#list + 1] = builder end
end
local function RenderSlot(slot)
    for _, builder in ipairs(S.ExtensionRows[slot]) do builder(S) end
end

--- 字体分组：<字体下拉><描边下拉>（3 份）+ 颜色控件（1 份）。
local function FontRows(base, disabled, classColor)
    local colorDisabled = function()
        if classColor and ReadPath(base .. ".useClassColor") == true then return true end
        return disabled and disabled() == true
    end
    local faceSpec = { key = base .. ".face", desc = L.TIP_FONT_FACE,
        items = function() return ns.Media.FontItems() end, disabled = disabled,
        -- 菜单项字体实时预览（对齐 adeTimerHUD v6.5-r072 Options.lua:163-166）。
        preview = function(key) return { font = ns.Media.FontPath(key) } end }
    local outlineSpec = { key = base .. ".outline", desc = L.TIP_FONT_OUTLINE,
        items = Items({ NONE = L.OUTLINE_NONE, OUTLINE = L.OUTLINE_NORMAL, THICKOUTLINE = L.OUTLINE_THICK }),
        disabled = disabled }
    local specs = {
        { kind = "FontPair", label = L.OPT_FONT, face = faceSpec, outline = outlineSpec },
    }
    if classColor then
        specs[2] = { kind = "ToggleColor", label = L.LABEL_USE_CLASS_COLOR, desc = L.TIP_USE_CLASS_COLOR,
            key = base .. ".useClassColor", colorKey = base .. ".color", disabled = disabled }
    else
        specs[2] = { kind = "Color", key = base .. ".color", label = L.OPT_COLOR, desc = L.TIP_FONT_COLOR, disabled = colorDisabled }
    end
    S.SideBySide(specs, { 3, 1 })
end

function S.BuildRows()
    S.rows = {}
    -- 首行：插件描述（TOC Notes）+ 右侧「恢复默认设置」
    do
        local row = S.AddRow(S.NOTE_H)
        local desc = S.MakeLabel(row, ns.Metadata.Notes(addonName), S.LEFT,
            S.WIN_W - 28 - S.LEFT - S.RIGHT - 176)
        desc:SetFontObject(GameFontNormalSmall)
        desc:SetTextColor(0.82, 0.82, 0.82, 1)
        desc:SetJustifyV("TOP")
        desc:SetSpacing(2)
        local btn = S._MakeButton(row, L.LABEL_RESET_ALL, 0, 160)
        btn:ClearAllPoints()
        btn:SetPoint("RIGHT", row, "RIGHT", -S.RIGHT, 0)
        btn:SetScript("OnClick", function() ns.ResetAllSettings() end)
    end

    S.Subheading(L.SUBH_CONTENT)
    -- 「显示时钟 / 阵营图标显示 / 小地图图标」三项同行（1:1:2）。
    local function ApplyIcon()
        if ns.UI_FactionIcon and ns.UI_FactionIcon.Apply then ns.UI_FactionIcon.Apply() end
        if ns.UI_MinimapIcon and ns.UI_MinimapIcon.Apply then ns.UI_MinimapIcon.Apply() end
        if ns.Clock then ns.Clock.ApplyAll() end
        ns.RefreshSettings()
    end
    S.SideBySide({
        { kind = "Toggle", key = "shown", label = L.LABEL_SHOWN },
        { kind = "Toggle", key = "minimapEnabled", label = L.LABEL_MINIMAP_ICON,
          set = function(v)
              WritePath("minimapEnabled", v)
              if ns.UI_MinimapIcon and ns.UI_MinimapIcon.Apply then ns.UI_MinimapIcon.Apply() end
              ns.RefreshSettings()
          end },
        { kind = "Select", key = "icon.mode", label = L.OPT_ICON_MODE,
          get = function() return (P().icon and P().icon.mode) or "ALWAYS" end,
          set = function(value) WritePath("icon.mode", value); ApplyIcon() end,
          items = Items({ ALWAYS = L.ICON_ALWAYS, HOVER = L.ICON_HOVER }) },
    }, { 1, 1, 2 })
    RenderSlot("traditional")
    S.SideBySide({
        { kind = "Select", key = "timeSource", label = L.OPT_TIMESOURCE,
          desc = L.TIP_TIME_SOURCE,
          items = Items({ SERVER = L.SRC_SERVER, LOCAL = L.SRC_LOCAL }) },
        { kind = "Toggle", key = "showPrefix", label = L.LABEL_SHOW_PREFIX, desc = L.TIP_SHOW_PREFIX },
    })
    S.SideBySide({
        { kind = "Toggle", key = "use24", label = L.LABEL_USE24, desc = L.TIP_USE24 },
        { kind = "Select", key = "meridiemStyle", label = L.OPT_MERIDIEM,
          items = function() return ns.TimeFormat.Styles() end,
          disabled = function() return P().use24 == true end },
    })
    RenderSlot("meridiem")
    S.SideBySide({
        { kind = "Select", key = "dateMode", label = L.OPT_DATEMODE,
          items = Items({ NONE = L.DATE_NONE, DATE = L.DATE_DATE, WEEKDAY = L.DATE_WEEKDAY, BOTH = L.DATE_BOTH }) },
        { kind = "Select", key = "dateFormat", label = L.OPT_DATEFORMAT,
          items = DateFormatItems, disabled = function() return P().dateMode == "NONE" end },
    })
    S.SideBySide({
        { kind = "Toggle", key = "dateHideYear", label = L.LABEL_DATE_HIDE_YEAR,
          disabled = function() return P().dateMode == "NONE" end },
        { kind = "Select", key = "weekdayStyle", label = L.OPT_WEEKDAY_STYLE,
          items = WeekdayStyleItems, disabled = function() return P().dateMode == "NONE" end },
    })

    RenderSlot("weekday")

    RenderSlot("cnStyle")

    S.Subheading(L.SUBH_APPEARANCE)
    S.Toggle({ key = "frameLocked", label = L.LABEL_LOCKED, desc = L.TIP_FRAME_LOCKED,
        set = function(value)
            WritePath("frameLocked", value)
            if ns.Clock.ApplyLock then ns.Clock.ApplyLock() end
            ns.RefreshSettings()
        end })
    S.SideBySide({
        { kind = "Color", key = "frameColor", label = L.LABEL_FRAME_COLOR },
        { kind = "Range", key = "frameAlpha", label = L.LABEL_FRAME_ALPHA, desc = L.TIP_FRAME_ALPHA, min = 0, max = 1, step = 0.05 },
    })
    S.SideBySide({
        { kind = "Toggle", key = "showBorder", label = L.LABEL_SHOW_BORDER, desc = L.TIP_SHOW_BORDER },
        { kind = "Color", key = "borderColor", label = L.LABEL_BORDER_COLOR },
    })
    S.SideBySide({
        { kind = "Range", key = "panelScale", label = L.LABEL_SCALE, desc = L.TIP_PANEL_SCALE, min = 0.5, max = 2, step = 0.05 },
        { kind = "Range", key = "panelAlpha", label = L.LABEL_PANEL_ALPHA, desc = L.TIP_PANEL_ALPHA, min = 0, max = 1, step = 0.05 },
    })
    S.Note(L.NOTE_CHILD_FONT_OFFSET)
    S.Range({ key = "childFontOffset", label = L.LABEL_CHILD_FONT_OFFSET, min = -8, max = 8, step = 1 })
    S.ExecuteRow({
        { label = L.LABEL_CENTER_X, onClick = function() ns.Clock.CenterHorizontally() end },
        { label = L.LABEL_CENTER_PANEL, onClick = function() ns.Clock.CenterPanelHorizontally() end },
        { label = L.LABEL_RESET_POSITION, onClick = function() ns.Clock.ResetPosition() end },
    })

    S.Subheading(L.SUBH_FONT_TIME)
    FontRows("font.time")
    S.Subheading(L.SUBH_FONT_DATE)
    FontRows("font.date", function() return P().dateMode == "NONE" end)
    S.Subheading(L.SUBH_FONT_WEEKDAY)
    FontRows("font.weekday", function() return P().dateMode == "NONE" or P().dateMode == "DATE" end)
    S.Subheading(L.SUBH_FONT_MERIDIEM)
    FontRows("font.meridiem", function() return P().use24 == true end, true)
    S.Subheading(L.SUBH_FONT_PREFIX)
    FontRows("font.prefix", function() return P().showPrefix ~= true end, true)
end

-- ============ 窗口：统一走 adeUtilKit/SettingsUI/Window 碎片 ============
local win

local function EnsureWindow()
    if win then return end
    win = S.Window.Create({
        name = "AdeTimePanelSettings",
        addonName = addonName,
        -- 单页：不传 pages，Window 碎片按统一规则上移内容区（TITLE_H + 6）。
        -- BuildRows 必须走 onPageChange：SelectPage 会先清空 S.rows，onBuild 建的行会被清掉。
        onPageChange = function() S.BuildRows() end,
        onDragStart = function(self) ns.FramePosition.BeginDrag(self) end,
        onDragStop = function(self) ns.FramePosition.FinishDrag(self) end,
    })
end

function ns.RefreshSettings()
    if win then win:Refresh() end
end

function ns.ToggleSettings()
    if not ns.db then ns:Init() end
    EnsureWindow()
    win:Toggle()
end

function ns.GetSettingsFrame()
    return win and win:GetFrame()
end
