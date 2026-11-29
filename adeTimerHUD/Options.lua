-- adeTimerHUD / Options.lua — 设置页（ade_UIKit v6.5 RegisterTab + RegisterOptionsStub）
-- 范式实证 adeChatBar/Options.lua:9-158：RegisterTab(sections/groups/sectionName/elements/
-- landing/changedCount/resetSection) → RegisterOptionsStub。
-- v3（2026-11-20，规划 §九）：四组字体（时间/闹钟/日期/星期）以 subheading 分组，
-- 每组 face/outline/color（字号固定不进设置）；新增缩放滑条与「水平居中」execute 行；
-- 字体行逐条 append（r003 教训：数组构造器不会展开嵌套表）；
-- 联动禁用用函数式 disabled（实证 adeStatPlus/Options.lua:129）。
-- r018（规划 §十六）：新增第六组 font.prefix（缩写前缀独立 FS），showPrefix 关闭时禁用。
-- r019（规划 §十七）：日期格式 9 项带括号说明；dateShowYear → dateHideYear；新增 weekdayStyle 下拉。
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns
local L = ns.L or {}

local function GetOF()
    if ns.UIKit then return ns.UIKit end  -- Core 加载期缓存（adeBagPack/Options.lua:7 同款）
    local lib = GetBlizzOptionsFrame and GetBlizzOptionsFrame("ade_UIKit", true)
    if lib then return lib end
    return BOF_LIBS and BOF_LIBS["ade_UIKit"]
end

local function P()
    return (ns.db and ns.db.settings) or {}
end

local function CopyValue(v)
    if type(v) ~= "table" then return v end
    local copy = {}
    for key, sub in pairs(v) do copy[key] = CopyValue(sub) end
    return copy
end

-- 多级键路径（v3：font.time.color 三级；gmatch 分段后用索引语法，
-- 兼容任意层级的 settings.* 键）
local function ReadPath(t, key)
    local cur = t
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

local function WritePath(t, key, value)
    local segs = {}
    for seg in key:gmatch("[^%.]+") do segs[#segs + 1] = seg end
    local cur = t
    for i = 1, #segs - 1 do
        if type(cur[segs[i]]) ~= "table" then cur[segs[i]] = {} end
        cur = cur[segs[i]]
    end
    cur[segs[#segs]] = value
end

-- r036：非 CJK 端启用「中国传统计时法」弹窗二次确认；CJK 端一次点击直接生效。
-- 必须定义在 WritePath 之后——闭包按词法作用域捕获，定义在前面会把 local WritePath
-- 解析成全局 nil（r015 同款崩溃）。
local TRAD_CONFIRM_DIALOG = "ADE_TIMERHUD_CONFIRM_TRADITIONAL"
StaticPopupDialogs[TRAD_CONFIRM_DIALOG] = {
    text = L.CONFIRM_TRADITIONAL_TIME,
    button1 = L.CONFIRM_TRADITIONAL_YES,
    button2 = L.CONFIRM_TRADITIONAL_NO,
    OnAccept = function()
        WritePath(ns.db.settings, "useTraditionalTime", true)
        if ns.Clock then ns.Clock.ApplyAll() end
        if ns.RefreshOptions then ns.RefreshOptions() end
    end,
    OnCancel = function()
        if ns.RefreshOptions then ns.RefreshOptions() end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

local function KeySpec(spec, key)
    spec.key = key
    spec.get = spec.get or function() return ReadPath(P(), key) end
    spec.set = spec.set or function(value)
        WritePath(ns.db.settings, key, value)
        if spec.apply == "timer" and ns.TimerUI then
            ns.TimerUI.ApplyAll()
        elseif ns.Clock then
            ns.Clock.ApplyAll()
        end
    end
    if spec.default == nil then spec.default = ReadPath(ns.defaults.settings, key) end
    return spec
end

local function Items(tbl)
    local out = {}
    for value, text in pairs(tbl) do out[#out + 1] = { value = value, text = text } end
    return out
end

-- 日期格式预设 9 项（规划 §十七）：fmt=格式串，style=括号说明的三语键。
-- 首项 fmt=nil 表示按 locale 取默认格式；{EN_MON_*} 占位符取模块内英文月份表。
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

-- 星期样式标签按当天实际星期动态生成（函数式 items 每次刷新重求值，
-- 实证 ade_UIKit/Widget/OptionRow.lua:74-78），与日期格式下拉口径一致。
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

-- v3 字体三件套：face/outline/color（字号在 Clock.lua 固定 64/10/20±8，设置项不含大小）
-- 下拉函数式 items + preview（adeStatPlus/Options.lua:113 范式）
-- classColor=true：颜色行改「使用职业色」开关 + 同行色块（UIKit b051 ToggleColorOption，
-- 加载时序兜底用本地等价实现；勾选时色块禁用，关闭时用自定义色）。
local function ToggleColorRow(toggleSpec, colorSpec)
    local kit = GetOF()
    if kit and kit.ToggleColorOption then return kit.ToggleColorOption(toggleSpec, colorSpec) end
    local ownDisabled = colorSpec.disabled
    colorSpec.disabled = function()
        if toggleSpec.get and toggleSpec.get() == true then return true end
        if type(ownDisabled) == "function" then return ownDisabled() == true end
        return ownDisabled == true
    end
    toggleSpec.kind, colorSpec.kind, toggleSpec.with = "toggle", "color", colorSpec
    return toggleSpec
end

local function FontRows(groupKey, disabled, noColor, classColor, applyMode)
    local base = "font." .. groupKey
    local function Spec(spec, key)
        if applyMode then spec.apply = applyMode end
        return KeySpec(spec, key)
    end
    local rows = {
        Spec({ kind = "select", label = L.OPT_FONT,
            items = function() return ns.Media.FontItems() end,
            preview = function(key) return { font = ns.Media.FontPath(key) } end,
            disabled = disabled }, base .. ".face"),
        Spec({ kind = "select", label = L.OPT_OUTLINE, items = Items({
            NONE = L.OUTLINE_NONE, OUTLINE = L.OUTLINE_NORMAL, THICKOUTLINE = L.OUTLINE_THICK,
        }), disabled = disabled }, base .. ".outline"),
    }
    if not noColor then
        local colorSpec = Spec({ kind = "color", label = L.OPT_COLOR, disabled = disabled }, base .. ".color")
        if classColor then
            local toggleSpec = Spec({ label = L.LABEL_USE_CLASS_COLOR,
                disabled = disabled }, base .. ".useClassColor")
            rows[#rows + 1] = ToggleColorRow(toggleSpec, colorSpec)
        else
            rows[#rows + 1] = colorSpec
        end
    end
    return rows
end

local sections = {
    clock = {
        { kind = "note", text = L.NOTE_CLOCK or "" },

        { kind = "subheading", label = L.SUBH_CONTENT or "Content" },
        KeySpec({ kind = "toggle", label = L.LABEL_SHOWN }, "shown"),
        KeySpec({ kind = "select", label = L.OPT_TIMESOURCE, items = Items({
            SERVER = L.SRC_SERVER, LOCAL = L.SRC_LOCAL,
        }) }, "timeSource"),
        KeySpec({ kind = "toggle", label = L.LABEL_SHOW_PREFIX }, "showPrefix"),
        KeySpec({ kind = "toggle", label = L.LABEL_USE24 }, "use24"),
        -- r038：12h/24h 均可启用中国传统计时（时辰:刻）；非 CJK 勾选时弹窗二次确认，
        -- 确认后才写存档（Refresh 会自动把未确认的勾选弹回）。AM/PM 的显隐与格式仍
        -- 由 use24 与「AM/PM 格式」按常规逻辑独立控制，不受本开关影响。
        KeySpec({ kind = "toggle", label = L.LABEL_USE_TRADITIONAL_TIME,
            set = function(value)
                if value and ns.TimeFormat and not ns.TimeFormat.IsCJKLocale() then
                    StaticPopup_Show(TRAD_CONFIRM_DIALOG)
                    return
                end
                WritePath(ns.db.settings, "useTraditionalTime", value)
                if ns.Clock then ns.Clock.ApplyAll() end
            end }, "useTraditionalTime"),
        KeySpec({ kind = "select", label = L.OPT_MERIDIEM,
            items = function() return ns.TimeFormat.Styles() end,
            disabled = function()
                local tf = ns.TimeFormat
                return P().use24 == true or not (tf and tf.CanUseChinese(P().forceChineseMeridiem))
            end }, "meridiemStyle"),
        KeySpec({ kind = "select", label = L.OPT_DATEMODE, items = Items({
            NONE = L.DATE_NONE, DATE = L.DATE_DATE, WEEKDAY = L.DATE_WEEKDAY, BOTH = L.DATE_BOTH,
        }) }, "dateMode"),
        KeySpec({ kind = "select", label = L.OPT_DATEFORMAT,
            items = function() return DateFormatItems() end,
            disabled = function() return P().dateMode == "NONE" end }, "dateFormat"),
        KeySpec({ kind = "toggle", label = L.LABEL_DATE_HIDE_YEAR,
            disabled = function() return P().dateMode == "NONE" end }, "dateHideYear"),
        KeySpec({ kind = "select", label = L.OPT_WEEKDAY_STYLE,
            items = function() return WeekdayStyleItems() end,
            disabled = function() return P().dateMode == "NONE" end }, "weekdayStyle"),
        { kind = "subheading", label = L.SUBH_APPEARANCE or "Appearance" },
        -- r055：锁定/解锁只切可移动性，不触发 ApplyAll 重定位（跳位元凶）
        KeySpec({ kind = "toggle", label = L.LABEL_LOCKED,
            set = function(value)
                WritePath(ns.db.settings, "frameLocked", value)
                if ns.Clock and ns.Clock.ApplyLock then ns.Clock.ApplyLock() end
            end }, "frameLocked"),
        KeySpec({ kind = "toggle", label = L.LABEL_SHOW_BORDER }, "showBorder"),
        KeySpec({ kind = "color", label = L.LABEL_FRAME_COLOR }, "frameColor"),
        KeySpec({ kind = "range", label = L.LABEL_FRAME_ALPHA, min = 0, max = 1, step = 0.05 }, "frameAlpha"),
        KeySpec({ kind = "color", label = L.LABEL_BORDER_COLOR }, "borderColor"),
        KeySpec({ kind = "range", label = L.LABEL_SCALE, min = 0.5, max = 2, step = 0.05 }, "panelScale"),
        KeySpec({ kind = "range", label = L.LABEL_PANEL_ALPHA, min = 0, max = 1, step = 0.05 }, "panelAlpha"),
        { kind = "note", text = L.NOTE_CHILD_FONT_OFFSET or "" },
        KeySpec({ kind = "range", label = L.LABEL_CHILD_FONT_OFFSET, min = -8, max = 8, step = 1 }, "childFontOffset"),
        -- execute 行必须用 onClick（UIKit OptionRow.lua:618-628：execute 类型 onClick 优先于
        -- set，spec 的 func 字段不被消费）。
        { kind = "execute", label = L.LABEL_CENTER_X, onClick = function()
            ns.Clock.CenterHorizontally()
        end },
        { kind = "execute", label = L.LABEL_CENTER_PANEL, onClick = function()
            ns.Clock.CenterPanelHorizontally()
        end },
        { kind = "execute", label = L.LABEL_RESET_POSITION, onClick = function()
            ns.Clock.ResetPosition()
        end },
    },
}

-- 非 CJK 客户端：格式下拉默认禁用，按 row.key 定位在下拉前插入专用开关与说明；
-- CJK 端两行都不出现（该设置在这些客户端无意义）。
-- 加载期用本地表判定，不依赖 TimeFormat 模块是否已就绪——避免该模块异常时
-- 整个 Options.lua 中断（表现为设置页与入口同时消失）。
if not ({ zhCN = true, zhTW = true, koKR = true })[GetLocale()] then
    for i, row in ipairs(sections.clock) do
        if row.key == "meridiemStyle" then
            table.insert(sections.clock, i, { kind = "note", text = L.NOTE_FORCE_CHINESE_MERIDIEM or "" })
            table.insert(sections.clock, i + 1, KeySpec({ kind = "toggle", label = L.LABEL_FORCE_CHINESE_MERIDIEM }, "forceChineseMeridiem"))
            break
        end
    end
end

-- 字体分组：FontRows() 返回的是「行数组」，Lua 数组构造器不会展开嵌套表，
-- 必须逐行 append；否则 UIKit 收到 kind=nil / label=nil 的嵌套表会渲染成空行（空选项）。
local clockRows = sections.clock
local function AddRow(row) clockRows[#clockRows + 1] = row end
local function AddRows(rows)
    for _, row in ipairs(rows) do AddRow(row) end
end

-- 字体分组：时钟区五组（time/date/weekday/meridiem/prefix），字号固定不进选项
AddRow({ kind = "subheading", label = L.SUBH_FONT_TIME or "Time Font" })
AddRows(FontRows("time"))
AddRow({ kind = "subheading", label = L.SUBH_FONT_DATE or "Date Font" })
AddRows(FontRows("date", function() return P().dateMode == "NONE" end))
AddRow({ kind = "subheading", label = L.SUBH_FONT_WEEKDAY or "Weekday Font" })
AddRows(FontRows("weekday", function()
    local dm = P().dateMode
    return dm == "NONE" or dm == "DATE"
end))
AddRow({ kind = "subheading", label = L.SUBH_FONT_MERIDIEM or "AM/PM Font" })
AddRows(FontRows("meridiem", function() return P().use24 == true end, false, true))
AddRow({ kind = "subheading", label = L.SUBH_FONT_PREFIX or "Prefix Font" })
AddRows(FontRows("prefix", function() return P().showPrefix ~= true end, false, true))

-- ===== r034 计时选项树：通用 + 副本计时面板 / 正计时面板 / 倒计时面板 / 飞行计时条 =====
-- 逐行 append（r003 教训：数组构造器不展开函数返回的数组）
local function TKey(spec, key) spec.apply = "timer"; return KeySpec(spec, key) end

--- 面板分页构造器：第一项 = enabled 开关，其后格式 / 字体 / 背景 / 边框 / 整体透明度 / 缩放
local function PanelSection(key, autoRows, fontGroups, withFormat, withRecord)
    local rows = {}
    local function TRow(row) rows[#rows + 1] = row end
    local function TRows(rs) for _, row in ipairs(rs) do TRow(row) end end
    local base = "panels." .. key

    TRow(TKey({ kind = "toggle", label = L.LABEL_PANEL_ENABLED or "Enable" }, base .. ".enabled"))
    if withRecord then
        TRow({ kind = "execute", label = L.LABEL_OPEN_RECORDS, onClick = function() ns.TimerUI.ToggleRecords() end })
    end
    if autoRows then TRows(autoRows) end
    if withFormat then
        TRow({ kind = "subheading", label = L.SUBH_FORMAT or "Timer Format" })
        TRow(TKey({ kind = "toggle", label = L.LABEL_SHOW_HOURS }, base .. ".showHours"))
        TRow(TKey({ kind = "toggle", label = L.LABEL_SHOW_MS }, base .. ".showMs"))
    end
    TRow({ kind = "subheading", label = L.SUBH_FONT or "Font" })
    for _, g in ipairs(fontGroups) do
        TRow({ kind = "subheading", label = L[g.sub] or g.key })
        TRows(FontRows(g.key, nil, nil, nil, "timer"))
    end
    TRow({ kind = "subheading", label = L.SUBH_APPEARANCE or "Appearance" })
    TRow(TKey({ kind = "range", label = L.LABEL_BG_ALPHA, min = 0, max = 1, step = 0.05 }, base .. ".bgAlpha"))
    TRow(TKey({ kind = "range", label = L.LABEL_BORDER_ALPHA, min = 0, max = 1, step = 0.05 }, base .. ".borderAlpha"))
    TRow(TKey({ kind = "range", label = L.LABEL_PANEL_ALPHA, min = 0, max = 1, step = 0.05 }, base .. ".alpha"))
    TRow(TKey({ kind = "range", label = L.LABEL_SCALE, min = 0.5, max = 2, step = 0.05 }, base .. ".scale"))
    return rows
end

-- 通用页：图标 + 吸附（r045：清单改用 kind="list"，对齐 adeBagPack 分类顺序）
-- ListRow 实证 ade_UIKit/Widget/ListRow.lua:5-22/120-144/213-239/337-342：
-- 斑马纹滚动框 + 四个排序按钮（移到最上/上移/下移/移到最下），showDelete=false 去删除；
-- 左侧勾选由 rowBuilder 自绘（UIKit 内置 Parts.CheckButton），标题文本随之后移。
sections.general = {}
local RebuildStackItems
do
    local G = sections.general
    local function GRow(row) G[#G + 1] = row end
    GRow({ kind = "note", text = L.NOTE_TIMER or "" })
    GRow({ kind = "subheading", label = L.SUBH_ICON or "Faction Icon" })
    GRow(TKey({ kind = "select", label = L.OPT_ICON_MODE, items = Items({
        ALWAYS = L.ICON_ALWAYS, HOVER = L.ICON_HOVER, HIDDEN = L.ICON_HIDDEN,
    }) }, "icon.mode"))
    GRow(TKey({ kind = "range", label = L.LABEL_ICON_ALPHA, min = 0, max = 1, step = 0.05,
        disabled = function() return P().icon and P().icon.mode == "HIDDEN" end }, "icon.alpha"))
    GRow(TKey({ kind = "range", label = L.LABEL_RECORD_THRESHOLD, min = 0, max = 30, step = 1 }, "timer.recordThreshold"))

    GRow({ kind = "note", text = L.NOTE_STACK or "" })
    GRow(TKey({ kind = "toggle", label = L.LABEL_STACK_ENABLED }, "stack.enabled"))
    GRow(TKey({ kind = "range", label = L.LABEL_STACK_SCALE, min = 0.5, max = 2, step = 0.05,
        disabled = function() return not (P().stack and P().stack.enabled) end }, "stack.scale"))
    GRow(TKey({ kind = "range", label = L.LABEL_STACK_GAP, min = 0, max = 16, step = 1,
        disabled = function() return not (P().stack and P().stack.enabled) end }, "stack.gap"))

    RebuildStackItems = function()
        local s = P().stack or {}
        local defaults = (ns.defaults and ns.defaults.settings and ns.defaults.settings.stack) or {}
        -- 文件加载期 ns.db 未就绪，Build() 时再调；老档已有数组键，MergeDefaults 不补新成员
        if not s.order or #s.order == 0 then s.order = CopyValue(defaults.order) end
        if not s.members then s.members = CopyValue(defaults.members) end
        for _, key in ipairs(defaults.order or {}) do
            if s.members[key] == nil then s.members[key] = true end
            local found = false
            for _, k in ipairs(s.order) do if k == key then found = true; break end end
            if not found then s.order[#s.order + 1] = key end
        end
    end

    local function StackChanged()
        if ns.TimerUI then ns.TimerUI.ApplyAll() end
        if ns.RefreshOptions then ns.RefreshOptions() end
    end

    local stackElement = {
        kind = "list", key = "stack.order", label = L.SUBH_STACK or "Stack Panels",
        getItems = function()
            local s = P().stack or {}
            if not s.order or #s.order == 0 then RebuildStackItems() end
            return s.order
        end,
        display = function(value)
            local key = tostring(value)
            return L["STACK_" .. key:upper()] or key
        end,
        rowHeight = 26, visibleRows = 4,
        showMove = true, showDelete = false, reorder = "buttons",
        onChanged = StackChanged,
        rowBuilder = function(frame, value)
            if not frame.StackCheck then
                local lib = GetOF()
                local cb = lib.Internal.Build.CheckButton(frame)
                cb:SetSize(20, 20)
                cb:SetPoint("LEFT", frame, "LEFT", 10, 0)
                cb:SetScript("OnClick", function(self)
                    local s = P().stack or {}
                    s.members = s.members or {}
                    local wasIn = s.members[frame.value] == true
                    s.members[frame.value] = self:GetChecked()
                    if wasIn and not self:GetChecked() and ns.UICommon then
                        -- r060：取消吸附走「取消时结算」——剩余成员重排后把该条
                        -- 落到队尾下方，避免预存组内坐标与补位后的成员重叠
                        ns.UICommon.SettleDetachedBar(frame.value)
                    else
                        StackChanged()
                    end
                    if ns.RefreshOptions then ns.RefreshOptions() end
                end)
                frame.StackCheck = cb
            end
            frame.StackCheck:SetChecked(((P().stack or {}).members or {})[value] ~= false)
            frame.Text:ClearAllPoints()
            frame.Text:SetPoint("LEFT", frame.StackCheck, "RIGHT", 6, 0)
            frame.Text:SetPoint("RIGHT", frame, "RIGHT", -((frame.Buttons and #frame.Buttons or 0) * 24 + 10), 0)
        end,
    }
    RebuildStackItems()
    GRow(stackElement)
end

sections.dungeon = PanelSection("dungeon", {
    TKey({ kind = "toggle", label = L.LABEL_AUTO_DUNGEON }, "timer.autoDungeon"),
    TKey({ kind = "toggle", label = L.LABEL_AUTO_BOSS }, "timer.autoBoss"),
}, {
    { key = "dungeon", sub = "SUBH_FONT_DUNGEON" }, { key = "boss", sub = "SUBH_FONT_BOSS" },
    { key = "ms", sub = "SUBH_FONT_MS" },
}, true, false)

sections.stopwatch = PanelSection("stopwatch", nil, {
    { key = "timer", sub = "SUBH_FONT_TIMER" }, { key = "ms", sub = "SUBH_FONT_MS" },
}, true, true)

sections.countdown = PanelSection("countdown", {
    TKey({ kind = "toggle", label = L.LABEL_CD_SOUND }, "timer.countdownSound"),
}, {
    { key = "countdown", sub = "SUBH_FONT_COUNTDOWN" }, { key = "ms", sub = "SUBH_FONT_MS" },
}, true, false)

sections.flight = PanelSection("flight", {
    TKey({ kind = "toggle", label = L.LABEL_TAXI_WARN }, "timer.taxiWarn"),
    TKey({ kind = "toggle", label = L.LABEL_SKY_WARN }, "timer.skyridingWarn"),
}, {
    { key = "ms", sub = "SUBH_FONT_MS" },
}, false, false)

-- r045：战斗计时红条（r047 由蓝改红；Combatter 机制；进战斗计时、脱战定格）
sections.combat = PanelSection("combat", {
    TKey({ kind = "toggle", label = L.LABEL_GROUP_COMBAT }, "timer.groupCombat"),
}, {
    { key = "combat", sub = "SUBH_FONT_COMBAT" }, { key = "ms", sub = "SUBH_FONT_MS" },
}, true, false)

local sectionNames = {
    clock = L.SEC_CLOCK,
    general = L.SEC_GENERAL or "General",
    dungeon = L.SEC_DUNGEON or "Dungeon",
    stopwatch = L.SEC_STOPWATCH or "Stopwatch",
    combat = L.SEC_COMBAT or "Combat Timer",
    countdown = L.SEC_COUNTDOWN or "Countdown",
    flight = L.SEC_FLIGHT or "Flight",
}
local function PanelKeys(key, fontKeys)
    local keys = {
        "panels." .. key .. ".enabled", "panels." .. key .. ".showHours", "panels." .. key .. ".showMs",
        "panels." .. key .. ".bgAlpha", "panels." .. key .. ".borderAlpha",
        "panels." .. key .. ".alpha", "panels." .. key .. ".scale",
    }
    for _, f in ipairs(fontKeys) do
        keys[#keys + 1] = "font." .. f .. ".face"
        keys[#keys + 1] = "font." .. f .. ".outline"
        keys[#keys + 1] = "font." .. f .. ".color"
    end
    return keys
end
local sectionKeys = {
    clock = {
        "shown", "use24", "useTraditionalTime", "frameLocked", "showBorder", "frameColor", "frameAlpha", "borderColor", "panelScale", "panelAlpha", "childFontOffset",
        "timeSource", "showPrefix", "meridiemStyle", "forceChineseMeridiem", "dateMode", "dateFormat", "dateHideYear", "weekdayStyle",
        "font.time.face", "font.time.outline", "font.time.color",
        "font.date.face", "font.date.outline", "font.date.color",
        "font.weekday.face", "font.weekday.outline", "font.weekday.color",
        "font.meridiem.face", "font.meridiem.outline", "font.meridiem.useClassColor", "font.meridiem.color",
        "font.prefix.face", "font.prefix.outline", "font.prefix.useClassColor", "font.prefix.color",
    },
    general = { "icon.mode", "icon.alpha", "timer.recordThreshold", "stack.enabled", "stack.gap", "stack.order", "stack.members" },
    dungeon = PanelKeys("dungeon", { "dungeon", "boss", "ms" }),
    stopwatch = PanelKeys("stopwatch", { "timer", "ms" }),
    combat = PanelKeys("combat", { "combat", "ms" }),
    countdown = PanelKeys("countdown", { "countdown", "ms" }),
    flight = PanelKeys("flight", { "ms" }),
}
-- 自动计时与声音的 sectionKeys（不属面板配置本身）
local function AppendKeys(section, keys)
    for _, key in ipairs(keys) do sectionKeys[section][#sectionKeys[section] + 1] = key end
end
AppendKeys("dungeon", { "timer.autoDungeon", "timer.autoBoss" })
AppendKeys("combat", { "timer.groupCombat" })
AppendKeys("countdown", { "timer.countdownSound" })
AppendKeys("flight", { "timer.taxiWarn", "timer.skyridingWarn" })

local function SameValue(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for key, value in pairs(a) do if not SameValue(value, b[key]) then return false end end
    for key in pairs(b) do if a[key] == nil then return false end end
    return true
end

local function CountChanged()
    local count = 0
    for _, keys in pairs(sectionKeys) do
        for _, key in ipairs(keys) do
            if not SameValue(ReadPath(P(), key), ReadPath(ns.defaults.settings, key)) then
                count = count + 1
            end
        end
    end
    return count
end

local tab  -- r045：前置声明（ResetSection 恢复默认后要刷新清单，r015 闭包教训）

local function ResetSection(id)
    local keys = sectionKeys[id]
    if not keys or not ns.db then return false end
    local changed = false
    for _, key in ipairs(keys) do
        local value = ReadPath(ns.db.settings, key)
        local def = ReadPath(ns.defaults.settings, key)
        if not SameValue(value, def) then
            WritePath(ns.db.settings, key, CopyValue(def))
            changed = true
        end
    end
    if changed then
        if id ~= "clock" and ns.TimerUI then ns.TimerUI.ApplyAll() else ns.Clock.ApplyAll() end
        if tab and tab.Refresh then tab:Refresh() end
    end
    return changed
end

local function Build()
    if tab then return tab end
    local lib = GetOF()
    if not lib then return nil end
    -- db 此时已由 Core.EnsureSettings 就绪：重建吸附清单（加载期 P() 为空）
    if RebuildStackItems then RebuildStackItems() end
    tab = lib.RegisterTab({
        name = ns.title,
        saved = ns.db or {},
        groups = {
            { name = L.GROUP_CLOCK or "Clock", sections = { "clock" } },
            { name = L.GROUP_TIMER or "Timer", sections = { "general", "stopwatch", "countdown", "dungeon", "combat", "flight" } },
        },
        sectionName = function(id) return sectionNames[id] or id end,
        elements = function(id) return sections[id] or sections.clock end,
        landing = function() return "clock" end,
        changedCount = CountChanged,
        resetSection = ResetSection,
    })
    if lib.RegisterOptionsStub then
        lib.RegisterOptionsStub({
            title = ns.title,
            version = ns.version,
            tab = tab,
        })
    end
    return tab
end

--- 加载期注册 tab 与原生 stub 页（Core:Init 调用；adeBagPack/Options.lua:321-327 同款）。
--- ade_UIKit 为 ## Dependencies 硬依赖，失败直接 error 暴露，不做静默降级。
function ns.InitOptionsStub()
    if not Build() then
        error("adeTimerHUD: 加载期注册设置页失败（ade_UIKit RegisterTab 不可用）")
    end
end

function ns.OpenSettings()
    local t = Build()
    if t then t:Open("clock") end
end

function ns.RefreshOptions()
    if tab and tab.Refresh then tab:Refresh() end
end
