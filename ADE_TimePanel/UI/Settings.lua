--[==[ ADE_TimePanel / UI/Settings.lua — 精简自绘设置窗口（零依赖）
依 adeTimerHUD/Options.lua:184-288 的行结构与顺序，改为暴雪原生控件自绘：
  · 无顶部插件标签 / 搜索栏 / 左侧选项树 / 底部搜索加强 / 关闭按钮
  · 关闭走阵营图标左键（ns.ToggleSettings）与 ESC（UISpecialFrames 代理帧）
控件依据（仓库实证）：
  DropdownButton + WowStyle1DropdownTemplate + SetupMenu（adeMapTab_Delve/UI/SettingsPanel.lua:250,264）
  MinimalSliderWithSteppersTemplate + :Init + RegisterCallback（adeMapTab_Portal/UI/SettingsPanel.lua:299,332,334）
  CheckButton atlas（adeMapTab_Portal/UI/SettingsPanel.lua:158-176）
  ScrollFrameTemplate + ScrollUtil.InitScrollFrameWithScrollBar（adeStatPlus/Modules/SortWindow.lua:349-363）
  ColorPickerFrame 取色（ade_UIKit/Widget/OptionRow.lua:192,174-185 同源）
]==]
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns

local L = ns.L or {}
local frame, scroll, content
local rows = {}
local built = false

local ROW_H = 28
local SUBH_H = 26
local NOTE_H = 32
local SLIDER_H = 44
local LEFT = 16
local RIGHT = 16
local WIN_W, WIN_H = 720, 560

local function P() return (ns.db and ns.db.settings) or {} end

local function ReadPath(key)
    local cur = P()
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

local function WritePath(key, value)
    local cur = ns.db.settings
    local segs = {}
    for seg in key:gmatch("[^%.]+") do segs[#segs + 1] = seg end
    for i = 1, #segs - 1 do
        if type(cur[segs[i]]) ~= "table" then cur[segs[i]] = {} end
        cur = cur[segs[i]]
    end
    cur[segs[#segs]] = value
end

local function Apply(key)
    if not ns.Clock then return end
    if key == "frameLocked" and ns.Clock.ApplyLock then
        ns.Clock.ApplyLock()
    else
        ns.Clock.ApplyAll()
    end
end

local function SetValue(key, value)
    WritePath(key, value)
    Apply(key)
    ns.RefreshSettings()
end

local function MakeLabel(row, text, x, width)
    local fs = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs:SetPoint("LEFT", row, "LEFT", x or LEFT, 0)
    if width then fs:SetWidth(width) else fs:SetPoint("RIGHT", row, "RIGHT", -RIGHT, 0) end
    fs:SetJustifyH("LEFT")
    fs:SetText(text or "")
    return fs
end

local function AddRow(height)
    local row = CreateFrame("Frame", nil, content)
    row:SetHeight(height or ROW_H)
    rows[#rows + 1] = row
    return row
end

local function Subheading(text)
    local row = AddRow(SUBH_H)
    local fs = MakeLabel(row, text, LEFT)
    fs:SetFontObject(GameFontNormalLarge)
    fs:SetTextColor(1, 1, 1, 1)  -- 分组标题白色（覆盖 GameFontNormalLarge 默认金色）
    local line = row:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 1, 1, 0.25)
    line:SetHeight(1)
    line:SetPoint("LEFT", row, "LEFT", LEFT, -10)
    line:SetPoint("RIGHT", row, "RIGHT", -RIGHT, -10)
end

local function Note(text)
    local row = AddRow(NOTE_H)
    local fs = MakeLabel(row, text, LEFT)
    fs:SetFontObject(GameFontNormalSmall)
    fs:SetTextColor(0.82, 0.82, 0.82, 1)  -- 描述文本灰白（覆盖默认金色）
    fs:SetJustifyV("TOP")
    fs:SetSpacing(2)
end

local function Toggle(spec)
    local row = AddRow(ROW_H)
    local check = CreateFrame("CheckButton", nil, row)
    check:SetSize(22, 22)
    check:SetPoint("LEFT", row, "LEFT", LEFT, 0)
    check:SetNormalTexture("Interface\\Buttons\\WHITE8X8")
    check:SetPushedTexture("Interface\\Buttons\\WHITE8X8")
    check:SetCheckedTexture("Interface\\Buttons\\WHITE8X8")
    local function Atlas(tex, name)
        if tex and tex.SetAtlas then tex:SetAtlas(name, false) end
    end
    Atlas(check:GetNormalTexture(), "checkbox-minimal")
    Atlas(check:GetPushedTexture(), "checkbox-minimal")
    Atlas(check:GetCheckedTexture(), "checkmark-minimal")
    local label = MakeLabel(row, spec.label, LEFT + 30)
    check:SetScript("OnClick", function(self)
        local value = self:GetChecked() == true
        if spec.set then spec.set(value) else SetValue(spec.key, value) end
    end)
    row.Refresh = function()
        local value = spec.get and spec.get() or ReadPath(spec.key)
        check:SetChecked(value == true)
        local disabled = spec.disabled and spec.disabled() == true
        check:SetEnabled(not disabled)
        label:SetFontObject(disabled and GameFontDisable or GameFontNormal)
    end
end

local function Select(spec)
    local row = AddRow(ROW_H)
    MakeLabel(row, spec.label, LEFT, 220)
    local dropdown = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
    dropdown:SetHeight(24)
    dropdown:SetPoint("LEFT", row, "LEFT", 250, 0)
    dropdown:SetPoint("RIGHT", row, "RIGHT", -RIGHT, 0)
    row.Dropdown = dropdown
    local function Current()
        return spec.get and spec.get() or ReadPath(spec.key)
    end
    dropdown:SetupMenu(function(_, root)
        root:SetScrollMode(500)
        local items = type(spec.items) == "function" and spec.items() or spec.items or {}
        for _, item in ipairs(items) do
            local value = item.value
            root:CreateRadio(item.text or tostring(value), function() return Current() == value end, function()
                if spec.set then spec.set(value) else SetValue(spec.key, value) end
            end)
        end
    end)
    row.Refresh = function()
        local disabled = spec.disabled and spec.disabled() == true
        dropdown:SetEnabled(not disabled)
        local items = type(spec.items) == "function" and spec.items() or spec.items or {}
        local current = Current()
        for _, item in ipairs(items) do
            if item.value == current then
                if dropdown.SetDefaultText then dropdown:SetDefaultText(item.text or tostring(current)) end
                break
            end
        end
    end
end

local function Range(spec)
    local row = AddRow(SLIDER_H)
    local label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    label:SetPoint("TOPLEFT", row, "TOPLEFT", LEFT, -2)
    label:SetPoint("TOPRIGHT", row, "TOPRIGHT", -RIGHT, -2)
    label:SetJustifyH("LEFT")
    label:SetText(spec.label or "")

    local slider = CreateFrame("Frame", nil, row, "MinimalSliderWithSteppersTemplate")
    slider:SetHeight(20)
    slider:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", LEFT + 24, 4)
    slider:SetPoint("RIGHT", row, "RIGHT", -90, 0)
    local box = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    box:SetSize(56, 20)
    box:SetPoint("LEFT", slider, "RIGHT", 10, 0)
    box:SetAutoFocus(false)
    box:SetJustifyH("CENTER")
    box:SetMaxLetters(8)
    if NumberFont_Shadow_Small then box:SetFontObject(NumberFont_Shadow_Small) end

    local function Current()
        local v = spec.get and spec.get() or ReadPath(spec.key)
        return tonumber(v) or spec.min
    end
    local function Write(v)
        local value = math.max(spec.min, math.min(spec.max, tonumber(v) or spec.min))
        if spec.set then spec.set(value) else SetValue(spec.key, value) end
    end
    local steps = math.max(1, math.floor((spec.max - spec.min) / spec.step))
    slider:Init(Current(), spec.min, spec.max, steps)
    slider:RegisterCallback("OnValueChanged", function(_, newValue)
        local value = tonumber(newValue) or spec.min
        if not box:HasFocus() then box:SetText(tostring(math.floor(value * 100 + 0.5) / 100)) end
        Write(value)
    end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self)
        self:SetText(tostring(Current()))
        self:ClearFocus()
    end)
    box:SetScript("OnEditFocusLost", function(self)
        local raw = tonumber(self:GetText())
        if raw then Write(raw) end
        self:SetText(tostring(Current()))
    end)
    row.Refresh = function()
        local disabled = spec.disabled and spec.disabled() == true
        slider:SetEnabled(not disabled)
        box:SetEnabled(not disabled)
        label:SetFontObject(disabled and GameFontDisable or GameFontNormal)
        box:SetText(tostring(Current()))
    end
end

local function Color(spec)
    local row = AddRow(ROW_H)
    MakeLabel(row, spec.label, LEFT, 300)
    local swatch = CreateFrame("Button", nil, row)
    swatch:SetSize(26, 18)
    swatch:SetPoint("LEFT", row, "LEFT", 330, 0)
    local tex = swatch:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints()
    tex:SetColorTexture(1, 1, 1, 1)
    local function HexParts()
        local hex = tostring(ReadPath(spec.key) or "ffffffff")
        local a = tonumber(hex:sub(1, 2), 16) or 255
        local r = tonumber(hex:sub(3, 4), 16) or 255
        local g = tonumber(hex:sub(5, 6), 16) or 255
        local b = tonumber(hex:sub(7, 8), 16) or 255
        return r, g, b, a
    end
    swatch:SetScript("OnClick", function()
        local r, g, b, a = HexParts()
        -- 12.x 契约：SetupColorPickerAndShow + swatchFunc/cancelFunc（实证
        -- ade_UIKit/Widget/OptionRow.lua:644-654、adeMapMark/Panel.lua:1050-1061）。
        ColorPickerFrame:SetupColorPickerAndShow({
            r = r / 255, g = g / 255, b = b / 255,
            opacity = a / 255, hasOpacity = true,
            swatchFunc = function()
                local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                local na = ColorPickerFrame:GetColorAlpha()
                SetValue(spec.key, string.format("%02x%02x%02x%02x",
                    math.floor(na * 255 + 0.5), math.floor(nr * 255 + 0.5),
                    math.floor(ng * 255 + 0.5), math.floor(nb * 255 + 0.5)))
            end,
            cancelFunc = function()
                local orr, og, ob, oa = HexParts()
                SetValue(spec.key, string.format("%02x%02x%02x%02x",
                    oa, orr, og, ob))
            end,
        })
    end)
    row.Refresh = function()
        local r, g, b, a = HexParts()
        tex:SetColorTexture(r / 255, g / 255, b / 255, a / 255)
        local disabled = spec.disabled and spec.disabled() == true
        swatch:SetEnabled(not disabled)
    end
end

local function Execute(spec)
    local row = AddRow(ROW_H)
    local btn = CreateFrame("Button", nil, row, "UIPanelButtonNoTooltipTemplate")
    btn:SetSize(240, 24)
    btn:SetPoint("LEFT", row, "LEFT", LEFT, 0)
    btn:SetText(spec.label or "")
    btn:SetScript("OnClick", function() if spec.onClick then spec.onClick() end end)
end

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
    { value = "LOCAL_SHORT", label = "WEEKDAY_LOCAL_SHORT" },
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
    return out
end

local TRAD_CONFIRM = "ADE_TIMEPANEL_CONFIRM_TRADITIONAL"
StaticPopupDialogs[TRAD_CONFIRM] = {
    text = L.CONFIRM_TRADITIONAL_TIME,
    button1 = L.CONFIRM_TRADITIONAL_YES,
    button2 = L.CONFIRM_TRADITIONAL_NO,
    OnAccept = function()
        WritePath("useTraditionalTime", true)
        Apply("useTraditionalTime")
        ns.RefreshSettings()
    end,
    OnCancel = function() ns.RefreshSettings() end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function Items(tbl)
    local out = {}
    for value, text in pairs(tbl) do out[#out + 1] = { value = value, text = text } end
    return out
end

local function FontRows(base, disabled, classColor)
    Select({ key = base .. ".face", label = L.OPT_FONT,
        items = function() return ns.Media.FontItems() end, disabled = disabled })
    Select({ key = base .. ".outline", label = L.OPT_OUTLINE,
        items = Items({ NONE = L.OUTLINE_NONE, OUTLINE = L.OUTLINE_NORMAL, THICKOUTLINE = L.OUTLINE_THICK }),
        disabled = disabled })
    Color({ key = base .. ".color", label = L.OPT_COLOR,
        disabled = function()
            if classColor and ReadPath(base .. ".useClassColor") == true then return true end
            return disabled and disabled() == true
        end })
    if classColor then
        Toggle({ key = base .. ".useClassColor", label = L.LABEL_USE_CLASS_COLOR, disabled = disabled })
    end
end

local function BuildRows()
    rows = {}
    Note(L.NOTE_CLOCK)

    Subheading(L.SUBH_CONTENT)
    Toggle({ key = "shown", label = L.LABEL_SHOWN })
    -- 阵营图标「仅鼠标指向时显示」：映射现有 icon.mode（ALWAYS ↔ HOVER），
    -- 不新增存档键；HOVER 分支实证 FactionIcon.lua:25-26（非 hover 时 iconTex alpha=0）。
    Toggle({ key = "icon.mode", label = L.LABEL_ICON_HOVER,
        get = function() return P().icon and P().icon.mode == "HOVER" end,
        set = function(value)
            WritePath("icon.mode", value and "HOVER" or "ALWAYS")
            if ns.UI_FactionIcon and ns.UI_FactionIcon.Apply then ns.UI_FactionIcon.Apply() end
            if ns.Clock then ns.Clock.ApplyAll() end
            ns.RefreshSettings()
        end })
    Select({ key = "timeSource", label = L.OPT_TIMESOURCE,
        items = Items({ SERVER = L.SRC_SERVER, LOCAL = L.SRC_LOCAL }) })
    Toggle({ key = "showPrefix", label = L.LABEL_SHOW_PREFIX })
    Toggle({ key = "use24", label = L.LABEL_USE24 })
    Toggle({ key = "useTraditionalTime", label = L.LABEL_USE_TRADITIONAL_TIME,
        set = function(value)
            if value and ns.TimeFormat and not ns.TimeFormat.IsCJKLocale() then
                StaticPopup_Show(TRAD_CONFIRM)
                return
            end
            WritePath("useTraditionalTime", value)
            Apply("useTraditionalTime")
            ns.RefreshSettings()
        end })
    Select({ key = "meridiemStyle", label = L.OPT_MERIDIEM,
        items = function() return ns.TimeFormat.Styles() end,
        disabled = function()
            return P().use24 == true or not ns.TimeFormat.CanUseChinese(P().forceChineseMeridiem)
        end })
    Select({ key = "dateMode", label = L.OPT_DATEMODE,
        items = Items({ NONE = L.DATE_NONE, DATE = L.DATE_DATE, WEEKDAY = L.DATE_WEEKDAY, BOTH = L.DATE_BOTH }) })
    Select({ key = "dateFormat", label = L.OPT_DATEFORMAT,
        items = DateFormatItems, disabled = function() return P().dateMode == "NONE" end })
    Toggle({ key = "dateHideYear", label = L.LABEL_DATE_HIDE_YEAR,
        disabled = function() return P().dateMode == "NONE" end })
    Select({ key = "weekdayStyle", label = L.OPT_WEEKDAY_STYLE,
        items = WeekdayStyleItems, disabled = function() return P().dateMode == "NONE" end })

    if not ({ zhCN = true, zhTW = true, koKR = true })[GetLocale()] then
        Note(L.NOTE_FORCE_CHINESE_MERIDIEM)
        Toggle({ key = "forceChineseMeridiem", label = L.LABEL_FORCE_CHINESE_MERIDIEM })
    end

    Subheading(L.SUBH_APPEARANCE)
    Toggle({ key = "frameLocked", label = L.LABEL_LOCKED,
        set = function(value)
            WritePath("frameLocked", value)
            if ns.Clock.ApplyLock then ns.Clock.ApplyLock() end
            ns.RefreshSettings()
        end })
    Toggle({ key = "showBorder", label = L.LABEL_SHOW_BORDER })
    Color({ key = "frameColor", label = L.LABEL_FRAME_COLOR })
    Range({ key = "frameAlpha", label = L.LABEL_FRAME_ALPHA, min = 0, max = 1, step = 0.05 })
    Color({ key = "borderColor", label = L.LABEL_BORDER_COLOR })
    Range({ key = "panelScale", label = L.LABEL_SCALE, min = 0.5, max = 2, step = 0.05 })
    Range({ key = "panelAlpha", label = L.LABEL_PANEL_ALPHA, min = 0, max = 1, step = 0.05 })
    Note(L.NOTE_CHILD_FONT_OFFSET)
    Range({ key = "childFontOffset", label = L.LABEL_CHILD_FONT_OFFSET, min = -8, max = 8, step = 1 })
    Execute({ label = L.LABEL_CENTER_X, onClick = function() ns.Clock.CenterHorizontally() end })
    Execute({ label = L.LABEL_CENTER_PANEL, onClick = function() ns.Clock.CenterPanelHorizontally() end })
    Execute({ label = L.LABEL_RESET_POSITION, onClick = function() ns.Clock.ResetPosition() end })

    Subheading(L.SUBH_FONT_TIME)
    FontRows("font.time")
    Subheading(L.SUBH_FONT_DATE)
    FontRows("font.date", function() return P().dateMode == "NONE" end)
    Subheading(L.SUBH_FONT_WEEKDAY)
    FontRows("font.weekday", function() return P().dateMode == "NONE" or P().dateMode == "DATE" end)
    Subheading(L.SUBH_FONT_MERIDIEM)
    FontRows("font.meridiem", function() return P().use24 == true end, true)
    Subheading(L.SUBH_FONT_PREFIX)
    FontRows("font.prefix", function() return P().showPrefix ~= true end, true)
end

local function Layout()
    -- 内容区必须有真实宽度：行的 RIGHT 锚点锚到 content，若 content 宽为 1
    -- 会把标签压成竖排、下拉挤成小块（用户实拍 2026-11-25 控件错乱根因）。
    -- 宽度 = 窗口宽 - 左右内缩 - 滚动条占位（scroll 右缘 -28，滚动条约 12）。
    local contentW = WIN_W - LEFT - RIGHT - 24
    content:SetWidth(contentW)
    local y = -8
    for _, row in ipairs(rows) do
        row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        row:SetPoint("RIGHT", content, "RIGHT", 0)
        y = y - row:GetHeight() - 4
    end
    content:SetHeight(math.max(1, -y + 8))
end

local function Build()
    if built then return end
    built = true
    frame = CreateFrame("Frame", "AdeTimePanelSettings", UIParent, "BackdropTemplate")
    frame:SetSize(WIN_W, WIN_H)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    frame:SetBackdropColor(0.08, 0.08, 0.08, 0.96)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) ns.FramePosition.BeginDrag(self) end)
    frame:SetScript("OnDragStop", function(self) ns.FramePosition.FinishDrag(self) end)

    local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", frame, "TOPLEFT", LEFT, -12)
    title:SetText(L.TITLE or "Clock Panel")

    -- 右上角关闭按钮（用户 2026-11-25 追加；原生 X 纹理，实证
    -- adeStatPlus/Modules/SortWindow.lua:390-392、adeBagPack/UI/RuleDialog.lua:209-211）
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -3)
    close:SetScript("OnClick", function() frame:Hide() end)

    scroll = CreateFrame("ScrollFrame", nil, frame, "ScrollFrameTemplate", {
        scrollBarX = 8, scrollBarTopY = -2, scrollBarBottomY = 4,
        scrollBarHideIfUnscrollable = true,
    })
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -44)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -28, 12)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, scroll.ScrollBar)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)

    BuildRows()
    Layout()
    frame:Hide()
    tinsert(UISpecialFrames, frame:GetName())
end

function ns.RefreshSettings()
    if not built then return end
    for _, row in ipairs(rows) do
        if row.Refresh then row.Refresh() end
    end
end

function ns.ToggleSettings()
    if not ns.db then ns:Init() end
    Build()
    if frame:IsShown() then
        frame:Hide()
    else
        ns.RefreshSettings()
        frame:Show()
    end
end

function ns.GetSettingsFrame()
    return frame
end
