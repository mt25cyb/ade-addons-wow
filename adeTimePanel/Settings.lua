-- ADE_TimePanel / Settings.lua — 设置界面构建（消费方）
-- 消费 Function/Color、UIKit/Common、UIKit/OptionRow 与 Modules 的 API。
-- 加载顺序：Function → Modules → UIKit → Settings → Core（见 .toc）。
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local S = ns.SettingsUI
local L = ns.L or {}
local WIN_W, WIN_H = S.WIN_W, S.WIN_H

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
    -- 「显示时钟」与「阵营图标显示」同行并列。
    local function ApplyIcon()
        if ns.UI_FactionIcon and ns.UI_FactionIcon.Apply then ns.UI_FactionIcon.Apply() end
        if ns.Clock then ns.Clock.ApplyAll() end
        ns.RefreshSettings()
    end
    S.SideBySide({
        { kind = "Toggle", key = "shown", label = L.LABEL_SHOWN },
        { kind = "Select", key = "icon.mode", label = L.OPT_ICON_MODE,
          get = function() return (P().icon and P().icon.mode) or "ALWAYS" end,
          set = function(value) WritePath("icon.mode", value); ApplyIcon() end,
          items = Items({ ALWAYS = L.ICON_ALWAYS, HOVER = L.ICON_HOVER }) },
    }, { 1, 1 })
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

local function Layout()
    -- content 必须有真实宽度：行 RIGHT 锚到 content，宽为 1 会把标签压竖排。
    -- scroll 锚点 +4/-28，ScrollBar 在右缘外侧 scrollBarX=8 → 内缘约 frame-20；
    -- content 是 scrollChild（左缘 frame+4），故 contentW = 720-28 = 692。
    S.content:SetWidth(WIN_W - 28)
    local y = -8
    for _, row in ipairs(S.rows) do
        row:SetPoint("TOPLEFT", S.content, "TOPLEFT", 0, y)
        row:SetPoint("RIGHT", S.content, "RIGHT", 0)
        y = y - row:GetHeight() - 4
    end
    S.content:SetHeight(math.max(1, -y + 8))
end

local function Build()
    if S.built then return end
    S.built = true
    local frame = CreateFrame("Frame", "AdeTimePanelSettings", UIParent, "BackdropTemplate")
    S.frame = frame
    frame:SetSize(WIN_W, WIN_H)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    frame:SetBackdropColor(0.08, 0.08, 0.08, 0.8)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) ns.FramePosition.BeginDrag(self) end)
    frame:SetScript("OnDragStop", function(self) ns.FramePosition.FinishDrag(self) end)

    -- 标题行背景：叠加在主面板上，故 alpha 取 0.4（原 0.8 叠加后过深）。
    local titleBar = frame:CreateTexture(nil, "BACKGROUND")
    titleBar:SetTexture("Interface\\Buttons\\WHITE8X8")
    titleBar:SetVertexColor(0.03, 0.03, 0.03, 0.4)
    titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
    titleBar:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -4, -30)

    -- 标题 = <插件图标><插件名称>，元数据拼装走 adeUtilKit/Metadata。
    local iconText, metaTitle = ns.Metadata.Title(addonName)
    local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("LEFT", titleBar, "LEFT", 4, 0)
    title:SetText(iconText .. metaTitle)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("RIGHT", titleBar, "RIGHT", 0, 0)
    close:SetScript("OnClick", function() frame:Hide() end)

    local scroll = CreateFrame("ScrollFrame", nil, frame, "ScrollFrameTemplate", {
        scrollBarX = 8, scrollBarTopY = -2, scrollBarBottomY = 4,
        scrollBarHideIfUnscrollable = true,
    })
    S.scroll = scroll
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -36)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -28, 12)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, scroll.ScrollBar)
    local content = CreateFrame("Frame", nil, scroll)
    S.content = content
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)

    S.BuildRows()
    Layout()
    frame:Hide()
    tinsert(UISpecialFrames, frame:GetName())
end

function ns.RefreshSettings()
    if not S.built then return end
    for _, row in ipairs(S.rows) do
        for _, fn in ipairs(row.Refreshes or {}) do fn() end
    end
end

function ns.ToggleSettings()
    if not ns.db then ns:Init() end
    Build()
    if S.frame:IsShown() then
        S.frame:Hide()
    else
        ns.RefreshSettings()
        S.frame:Show()
    end
end

function ns.GetSettingsFrame()
    return S.frame
end
