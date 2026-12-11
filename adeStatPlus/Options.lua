-- adeStatPlus — 设置窗口：ADE v7.2 走 adeUtilKit/SettingsUI/Window。
-- 两页：general（常规/字体/文本风格/格式/来源/自动隐藏/背景/进度条/显示排序）
--       charpanel（角色面板进度条）。
-- 旧卡片映射为 subheading 分组标题；行工厂按碎片真实签名调用：
--   subheading→S.Subheading、toggle→S.Toggle、range→S.Range、select→S.Select、
--   color→S.Color（ColorSwatch 碎片）、execute→S.Execute（Button 碎片）。
local addonName = ...
local ns = _G.adeStatPlus
if not ns then return end
local S = ns.SettingsUI
local L = ns.L or {}

local function CopyValue(v)
    if type(v) ~= "table" then return v end
    local copy = {}
    for key, sub in pairs(v) do copy[key] = CopyValue(sub) end
    return copy
end

local function SameValue(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for key, value in pairs(a) do if not SameValue(value, b[key]) then return false end end
    for key in pairs(b) do if a[key] == nil then return false end end
    return true
end

local function P() return S.P() end

-- 与 S.ReadPath 同口径，但显式以默认值表为根；S.ReadPath 固定读 ns.db.settings。
-- v6 的 GetPath 支持双参 (table,key)，移植到 v7.2 单参碎片时此处曾漏改，故本地补齐。
local function ReadDefaultPath(key)
    local cur = ns.defaults and ns.defaults.settings
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

local sectionSpecs = {}
local Options = {}
ns.Options = Options
local Bump                 -- 前向声明：KeySpec 的 after 缺省时调用
local ResetSection         -- 前向声明：分页重置按钮
local win
local currentPage = "general"

local function RegisterSpec(section, spec)
    sectionSpecs[section] = sectionSpecs[section] or {}
    sectionSpecs[section][#sectionSpecs[section] + 1] = spec
    return spec
end

--- 行契约：get/set/default 走 SettingsUI/Path 的存档路径读写。
local function KeySpec(section, spec, key, after)
    spec.key = key
    spec.get = spec.get or function() return S.ReadPath(key) end
    spec.set = spec.set or function(value)
        if not ns.db then return end
        S.WritePath(key, value)
        if after then after(value) else Bump() end
    end
    spec.default = ReadDefaultPath(key)
    return RegisterSpec(section, spec)
end

--- 变更统一出口：全量刷新视图 + 重估联动禁用。
Bump = function()
    if ns.RefreshAllViews then ns.RefreshAllViews() end
    if win then win:Refresh() end
end

local function Items(map) return S.Items(map) end

local sections = { general = {}, charpanel = {} }

-- ============ general 页（旧 BuildDataPanel 全量映射） ============
sections.general[#sections.general + 1] = { kind = "subheading", label = L["TAB_GENERAL"] }
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_LOCK"] }, "panel.locked")
-- 统一「显示小地图图标」：勾选=显示，存档键 minimap.hide 反向，get/set 反转
-- （与 adeBagPack Options.lua:55-56 同款；存档键保持不变以兼容存量设置）。
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_MINIMAP_HIDE"],
      get = function() return S.ReadPath("minimap.hide") ~= true end,
      set = function(v)
          if not ns.db then return end
          S.WritePath("minimap.hide", not v)
          if ns.minimapBtn and ns.minimapBtn.Refresh then ns.minimapBtn:Refresh() end
      end }, "minimap.hide")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_SHOW_GROUP_NAMES"] }, "panel.showGroupNames")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_ABBR"] }, "abbr")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "range", label = L["OPT_SCALE"], min = 0.5, max = 2.0, step = 0.05 }, "panel.scale")

sections.general[#sections.general + 1] = { kind = "subheading", label = L["OPT_FONT"] }
-- 动态 items 每次行刷新求值：LSM 介质与外部来源插件可能晚于本插件加载。
sections.general[#sections.general + 1] = KeySpec("general",
    -- 字体项菜单文字直接用该字体渲染：碎片契约 preview → {font=path}。
    { kind = "select", label = L["OPT_FONT"], items = function() return ns.Media.FontItems() end,
        preview = function(key) return { font = ns.Media.FontPath(key) } end }, "font.face")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "range", label = L["OPT_FONT_SIZE"], min = 8, max = 24, step = 1 }, "font.size")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_OUTLINE"], items = Items({
        NONE = L["OUTLINE_NONE"], OUTLINE = L["OUTLINE_NORMAL"], THICKOUTLINE = L["OUTLINE_THICK"],
    }) }, "font.outline")

-- 数值显示风格（D53）：分段开启时禁用 joinedAlign，关闭时禁用 name/data 对齐与拆分
sections.general[#sections.general + 1] = { kind = "subheading", label = L["OPT_TEXT_STYLE"] }
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_SEGMENTED"] }, "format.segmented")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_JOINED_ALIGN"], items = Items({
        LEFT = L["ALIGN_LEFT"], CENTER = L["ALIGN_CENTER"], RIGHT = L["ALIGN_RIGHT"],
    }), disabled = function() return P().format.segmented == true end }, "format.joinedAlign")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_NAME_ALIGN"], items = Items({
        LEFT = L["ALIGN_LEFT"], RIGHT = L["ALIGN_RIGHT"],
    }), disabled = function() return P().format.segmented ~= true end }, "format.nameAlign")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_DATA_ALIGN"], items = Items({
        LEFT = L["ALIGN_LEFT"], RIGHT = L["ALIGN_RIGHT"],
    }), disabled = function() return P().format.segmented ~= true end }, "format.dataAlign")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_SECONDARY_PARTS"], items = Items({
        VALUE = L["PARTS_VALUE"], PERCENT = L["PARTS_PERCENT"],
        VALUE_PERCENT = L["PARTS_VALUE_PERCENT"], PERCENT_VALUE = L["PARTS_PERCENT_VALUE"],
    }), disabled = function() return P().format.segmented ~= true end }, "format.secondaryParts")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_TERTIARY_PARTS"], items = Items({
        VALUE = L["PARTS_VALUE"], PERCENT = L["PARTS_PERCENT"],
        VALUE_PERCENT = L["PARTS_VALUE_PERCENT"], PERCENT_VALUE = L["PARTS_PERCENT_VALUE"],
    }), disabled = function() return P().format.segmented ~= true end }, "format.tertiaryParts")

sections.general[#sections.general + 1] = { kind = "subheading", label = L["OPT_FORMAT"] }
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "range", label = L["OPT_PERCENT_DECIMALS"], min = 0, max = 3, step = 1 }, "format.percentDecimals")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "range", label = L["OPT_ILVL_DECIMALS"], min = 0, max = 3, step = 1 }, "format.ilvlDecimals")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_VERS_MODE"], items = Items({
        combined = L["VERS_COMBINED"], split = L["VERS_SPLIT"],
    }) }, "format.versatility")

-- 推荐值来源（D88）
sections.general[#sections.general + 1] = { kind = "subheading", label = L["OPT_SOURCE"] }
do
    local function SourceItems()
        local sourceItems = { { value = "none", text = L["SOURCE_NONE"] } }
        for _, adapter in ipairs(ns.Registry.Sources.ListAvailable()) do
            sourceItems[#sourceItems + 1] = { value = adapter.key, text = adapter.label }
        end
        table.sort(sourceItems, function(a, b)
            if (a.value == "none") ~= (b.value == "none") then return a.value == "none" end
            return a.text < b.text
        end)
        return sourceItems
    end
    sections.general[#sections.general + 1] = KeySpec("general",
        { kind = "select", label = L["OPT_SOURCE"], items = function() return SourceItems() end }, "recommendSource")
end

-- 自动隐藏属性（D55/D61）
sections.general[#sections.general + 1] = { kind = "subheading", label = L["GRP_AUTO_HIDE"] }
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_AUTO_HIDE_STATS"] }, "panel.autoHideStats")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_HIDE_LEVEL_AT_MAX"] }, "panel.hideLevelAtMax")

-- 背景分组：ColorSwatch 碎片以 8 位 hex 读写 colorHex；Core 同步回 color={r,g,b,a} 表供业务渲染。
sections.general[#sections.general + 1] = { kind = "subheading", label = L["OPT_BG"] }
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_BG_ENABLE"] }, "panel.background.enabled")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_BG_BORDER"] }, "panel.background.border")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "range", label = L["OPT_BG_ALPHA"], min = 0, max = 1, step = 0.05 }, "panel.background.color.a")
sections.general[#sections.general + 1] = RegisterSpec("general", {
    kind = "color", label = L["OPT_BG_COLOR"], key = "panel.background.colorHex",
    default = ReadDefaultPath("panel.background.colorHex"),
    get = function() return S.ReadPath("panel.background.colorHex") end,
    set = function(hex)
        if not ns.db then return end
        S.WritePath("panel.background.colorHex", hex)
        Bump()
    end,
})

-- 进度条分组（数据面板）：条高度在 embedded 时禁用（D53 联动）
sections.general[#sections.general + 1] = { kind = "subheading", label = L["GRP_BARS"] }
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_BAR_ENABLED"] }, "bars.enabled")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_BAR_STYLE"], items = Items({
        separate = L["BAR_STYLE_SEPARATE"], embedded = L["BAR_STYLE_EMBEDDED"],
    }) }, "bars.style")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "select", label = L["OPT_BAR_TEXTURE"],
      items = function() return ns.Media.TextureItems() end }, "bars.texture")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "range", label = L["OPT_BAR_HEIGHT"], min = 4, max = 24, step = 1,
      disabled = function() return P().bars.style == "embedded" end }, "bars.height")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "range", label = L["OPT_BAR_BG_ALPHA"], min = 0, max = 1, step = 0.05 }, "bars.bgAlpha")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "range", label = L["OPT_BAR_TEXTURE_ALPHA"], min = 0, max = 1, step = 0.05 }, "bars.textureAlpha")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_BAR_SPARK"] }, "bars.spark")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_BAR_THRESHOLD"] }, "bars.showThreshold")

-- 显示/颜色/排序分组（D88）
sections.general[#sections.general + 1] = { kind = "subheading", label = L["GRP_DISPLAY_COLOR_SORT"] }
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_COLOR_ILVL_BY_QUALITY"] }, "panel.colorIlvlByQuality")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_AUTO_COLOR_DURABILITY"] }, "panel.autoColorDurability")
sections.general[#sections.general + 1] = KeySpec("general",
    { kind = "toggle", label = L["OPT_SORT_SECONDARY_BY_SOURCE"] }, "order.secondaryBySource")
sections.general[#sections.general + 1] = {
    kind = "execute", text = L["BTN_SORT_WINDOW"],
    onClick = function()
        if ns.SortWindow and ns.SortWindow.Toggle then ns.SortWindow.Toggle() end
    end,
}
sections.general[#sections.general + 1] = {
    kind = "execute", text = L["BTN_RESET_PAGE"], onClick = function() ResetSection("general") end,
}

-- ============ charpanel 页 ============
sections.charpanel[#sections.charpanel + 1] = { kind = "subheading", label = L["GRP_BARS"] }
sections.charpanel[#sections.charpanel + 1] = KeySpec("charpanel",
    { kind = "toggle", label = L["OPT_CP_BAR_ENABLED"] }, "charPanel.bars.enabled")
sections.charpanel[#sections.charpanel + 1] = KeySpec("charpanel",
    { kind = "select", label = L["OPT_BAR_TEXTURE"],
      items = function() return ns.Media.TextureItems() end }, "charPanel.bars.texture")
sections.charpanel[#sections.charpanel + 1] = KeySpec("charpanel",
    { kind = "range", label = L["OPT_BAR_BG_ALPHA"], min = 0, max = 1, step = 0.05 }, "charPanel.bars.bgAlpha")
sections.charpanel[#sections.charpanel + 1] = KeySpec("charpanel",
    { kind = "range", label = L["OPT_BAR_TEXTURE_ALPHA"], min = 0, max = 1, step = 0.05 }, "charPanel.bars.textureAlpha")
sections.charpanel[#sections.charpanel + 1] = KeySpec("charpanel",
    { kind = "toggle", label = L["OPT_BAR_SPARK"] }, "charPanel.bars.spark")
sections.charpanel[#sections.charpanel + 1] = KeySpec("charpanel",
    { kind = "toggle", label = L["OPT_BAR_THRESHOLD"] }, "charPanel.bars.showThreshold")
sections.charpanel[#sections.charpanel + 1] = {
    kind = "execute", text = L["BTN_RESET_PAGE"], onClick = function() ResetSection("charpanel") end,
}

-- 图形内嵌（Radar/Ring）已删除；charts 存档键不再消费。

-- ============ 分页重置与窗口生命周期 ============
local function CountChanged(id)
    local count = 0
    for _, spec in ipairs(sectionSpecs[id] or {}) do
        if spec.get and spec.default ~= nil and not SameValue(spec.get(), spec.default) then
            count = count + 1
        end
    end
    return count
end

ResetSection = function(id)
    local specs = sectionSpecs[id]
    if not specs then return false end
    local changed = false
    for _, spec in ipairs(specs) do
        if spec.get and spec.set and spec.default ~= nil and not SameValue(spec.get(), spec.default) then
            spec.set(CopyValue(spec.default))
            changed = true
        end
    end
    if changed then Bump() end
    return changed
end

local function BuildPage(key)
    for _, spec in ipairs(sections[key] or {}) do
        local kind = spec.kind
        if kind == "subheading" then
            S.Subheading(spec.label)
        elseif kind == "toggle" then
            S.Toggle(spec)
        elseif kind == "range" then
            S.Range(spec)
        elseif kind == "select" then
            S.Select(spec)
        elseif kind == "color" then
            S.Color(spec)
        elseif kind == "execute" then
            S.Execute({ label = spec.text or spec.label, onClick = spec.onClick })
        end
    end
    S.Note(function() return string.format(L["CHANGED_COUNT"] or "%d", CountChanged(key)) end)
end

local function EnsureWindow()
    if win then return end
    win = S.Window.Create({
        name = "AdeStatPlusSettings",
        addonName = addonName,
        pages = {
            { key = "general", text = L["TAB_GENERAL"] },
            { key = "charpanel", text = L["TAB_CHARPANEL"] },
        },
        initialPage = currentPage,
        onPageChange = function(key)
            currentPage = key
            BuildPage(key)
        end,
    })
end

function ns.RefreshSettings()
    if win then win:Refresh() end
end

function Options.Open()
    if not ns.db then ns:Init() end
    EnsureWindow()
    win:Toggle()
    return true
end

function Options.SyncDisabled()
    if win then win:Refresh() end
end

--- 主设置窗 shell 帧（SortWindow 锚定用）；未建窗时先 EnsureWindow。
function Options.GetWindowFrame()
    EnsureWindow()
    return win:GetFrame()
end
