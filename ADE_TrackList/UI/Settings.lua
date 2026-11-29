--[==[ ADE_TrackList / UI/Settings.lua — 基于内置 UIKit 副本的设置页
b013：ADE_TrackList 仍零外部依赖。插件内置 UIKit 源码副本（私有命名空间
ADE_TrackList_UIKit），通过 lib.RegisterTab 注册“常规 / 追踪模块”两页；常规页含
面板背景透明度与条目背景透明度。设置窗保持高度 720 / 最小高度 560，仅收窄上下留白，
并把 b012 写入的 520/560 高度一次性恢复到 720。
原生设置窗、Nav 树、ScrollBox 选项行、右上角 X、恢复默认与已更改计数全部来自内置副本。
按当前 Tab 隐藏顶部插件标签条/搜索框和底部“搜索描述 / 搜索全部标签页 / 关闭”
（字段实证：WindowFrame.lua:30-88、WindowTabs.lua:14-35、WindowFooter.lua:21-48）。
]==]
local addonName = ...
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns
local L = ns.L or {}
local S = {}
ns.Settings = S

local UIKit = _G.GetATLOptionsFrame and _G.GetATLOptionsFrame("ADE_TrackList_UIKit", true) or nil
local tab
local hookedFrame

local function PathValue(root, key)
    local cur = root
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

local function P() return ns.db and ns.db.settings or {} end
local function Defaults() return ns.defaults and ns.defaults.settings or {} end

-- 设置行悬停说明：UIKit 读取 spec.desc（OptionRow.lua:33-37 → Tooltip.lua:30-51）。
local descKeys = {
    ["panel.locked"] = "OPT_LOCK_PANEL_DESC",
    ["panel.autohide"] = "OPT_AUTO_HIDE_DESC",
    ["panel.hideInCombat"] = "OPT_HIDE_IN_COMBAT_DESC",
    ["minimap.show"] = "OPT_MINIMAP_SHOW_DESC",
    ["panel.scale"] = "OPT_PANEL_SCALE_DESC",
    ["panel.width"] = "OPT_PANEL_WIDTH_DESC",
    ["panel.bgAlpha"] = "OPT_PANEL_BG_ALPHA_DESC",
    ["panel.rowAlpha"] = "OPT_ROW_BG_ALPHA_DESC",
    ["panel.groupColor"] = "OPT_GROUP_COLOR_DESC",
    ["panel.font.face"] = "OPT_FONT_FACE_DESC",
    ["panel.font.size"] = "OPT_FONT_SIZE_DESC",
    ["panel.font.style"] = "OPT_FONT_STYLE_DESC",
    ["modules.event.enabled"] = "OPT_MODULE_ENABLED_DESC",
    ["modules.event.worldMapOverlay"] = "OPT_WORLD_MAP_DESC",
    ["modules.event.showBar"] = "OPT_SHOW_BAR_DESC",
    ["modules.event.showCompleted"] = "OPT_SHOW_COMPLETED_DESC",
    ["modules.event.displayMode"] = "OPT_DISPLAY_MODE_DESC",
    ["modules.profKnowledge.enabled"] = "ProfKnowledge_ENABLED_DESC",
    ["modules.profKnowledge.expansion"] = "ProfKnowledge_EXPANSION_DESC",
    ["modules.profKnowledge.showUniqueTreasures"] = "ProfKnowledge_SHOW_UNIQUE_TREASURES_DESC",
    ["modules.profKnowledge.showFirstTimeGather"] = "ProfKnowledge_SHOW_FIRST_GATHER_DESC",
    ["modules.profKnowledge.showUniqueBooks"] = "ProfKnowledge_SHOW_UNIQUE_BOOKS_DESC",
    ["modules.profKnowledge.showTreatise"] = "ProfKnowledge_SHOW_TREATISE_DESC",
    ["modules.profKnowledge.showWeeklyQuests"] = "ProfKnowledge_SHOW_WEEKLY_QUESTS_DESC",
    ["modules.profKnowledge.showWeeklyTreasures"] = "ProfKnowledge_SHOW_WEEKLY_TREASURES_DESC",
    ["modules.profKnowledge.showCatchUp"] = "ProfKnowledge_SHOW_CATCH_UP_DESC",
    ["modules.profKnowledge.showDundun"] = "ProfKnowledge_SHOW_DUNDUN_DESC",
    ["modules.profKnowledge.showFilledTree"] = "ProfKnowledge_SHOW_FILLED_TREE_DESC",
    ["modules.profKnowledge.colors.weekly"] = "ProfKnowledge_COLOR_WEEKLY_DESC",
    ["modules.profKnowledge.colors.catchUp"] = "ProfKnowledge_COLOR_CATCH_UP_DESC",
    ["modules.profKnowledge.colors.unique"] = "ProfKnowledge_COLOR_UNIQUE_DESC",
    ["modules.profKnowledge.colors.missing"] = "ProfKnowledge_COLOR_MISSING_DESC",
    ["modules.profKnowledge.colors.unspent"] = "ProfKnowledge_COLOR_UNSPENT_DESC",
}

local function CopyValue(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, sub in pairs(v) do out[k] = CopyValue(sub) end
    return out
end

-- UIKit 的 kind="color" 契约是 8 位 hex（AARRGGBB，OptionRow.lua:174-185）；
-- ADE_TrackList 的存档仍是 {red,green,blue}，只在设置行边界转换。
local function ColorHex(c)
    c = c or {}
    local function byte(v) return math.max(0, math.min(255, math.floor((tonumber(v) or 1) * 255 + 0.5))) end
    return string.format("%02x%02x%02x%02x", 255, byte(c.red), byte(c.green), byte(c.blue))
end

local function HexColor(hex)
    hex = tostring(hex or "ffffffff")
    return {
        red = (tonumber(hex:sub(3, 4), 16) or 255) / 255,
        green = (tonumber(hex:sub(5, 6), 16) or 255) / 255,
        blue = (tonumber(hex:sub(7, 8), 16) or 255) / 255,
    }
end

local function KeySpec(spec, key)
    spec.key = key
    if spec.desc == nil and descKeys[key] then spec.desc = L[descKeys[key]] end
    spec.get = spec.get or function() return PathValue(P(), key) end
    spec.set = spec.set or function(value)
        ns.WriteSetting(key, value)
        if ns.ApplyAll then ns.ApplyAll() end
    end
    if spec.default == nil then spec.default = PathValue(Defaults(), key) end
    return spec
end

local function ColorKeySpec(label, key)
    return KeySpec({
        kind = "color",
        label = label,
        get = function() return ColorHex(PathValue(P(), key)) end,
        set = function(value)
            ns.WriteSetting(key, HexColor(value))
            if ns.ApplyAll then ns.ApplyAll() end
        end,
        default = ColorHex(PathValue(Defaults(), key)),
    }, key)
end

-- 筛选键统一为 show*：true = 显示/勾选；设置页与右键菜单直接读写同一值。
local function FilterKeySpec(label, key)
    return KeySpec({
        kind = "toggle",
        label = label,
        get = function() return ns.Setting(key) == true end,
        set = function(value)
            ns.WriteSetting(key, value and true or false)
            if ns.ApplyAll then ns.ApplyAll() end
        end,
        default = PathValue(Defaults(), key) == true,
    }, key)
end

local sections = {
    general = {
        { kind = "subheading", label = L.TAB_GENERAL },
        KeySpec({ kind = "toggle", label = L.OPT_LOCK_PANEL }, "panel.locked"),
        KeySpec({ kind = "toggle", label = L.OPT_AUTO_HIDE }, "panel.autohide"),
        KeySpec({ kind = "toggle", label = L.OPT_HIDE_IN_COMBAT }, "panel.hideInCombat"),
        KeySpec({ kind = "toggle", label = L.OPT_MINIMAP_SHOW }, "minimap.show"),
        KeySpec({ kind = "range", label = L.OPT_PANEL_SCALE, min = 0.5, max = 2.0, step = 0.05 }, "panel.scale"),
        KeySpec({ kind = "range", label = L.OPT_PANEL_WIDTH, min = 260, max = 520, step = 10 }, "panel.width"),
        KeySpec({ kind = "range", label = L.OPT_PANEL_BG_ALPHA, min = 0, max = 1, step = 0.05 }, "panel.bgAlpha"),
        KeySpec({ kind = "range", label = L.OPT_ROW_BG_ALPHA, min = 0, max = 1, step = 0.05 }, "panel.rowAlpha"),
        KeySpec({ kind = "select", label = L.OPT_FONT_FACE, items = function() return ns.Media.FontItems() end }, "panel.font.face"),
        KeySpec({ kind = "range", label = L.OPT_FONT_SIZE, min = 8, max = 24, step = 1 }, "panel.font.size"),
        KeySpec({ kind = "select", label = L.OPT_FONT_STYLE, items = {
            { value = "NONE", text = L.FONT_STYLE_NONE },
            { value = "OUTLINE", text = L.FONT_STYLE_OUTLINE },
            { value = "THICKOUTLINE", text = L.FONT_STYLE_THICK },
            { value = "SHADOW", text = L.FONT_STYLE_SHADOW },
            { value = "OUTLINE_SHADOW", text = L.FONT_STYLE_OUTLINE_SHADOW },
            { value = "THICKOUTLINE_SHADOW", text = L.FONT_STYLE_THICK_SHADOW },
        } }, "panel.font.style"),
        KeySpec({
            kind = "color",
            label = L.OPT_GROUP_COLOR,
            get = function() return ColorHex(PathValue(P(), "panel.groupColor")) end,
            set = function(value)
                ns.WriteSetting("panel.groupColor", HexColor(value))
                if ns.ApplyAll then ns.ApplyAll() end
            end,
            default = ColorHex(PathValue(Defaults(), "panel.groupColor")),
        }, "panel.groupColor"),
        { kind = "execute", label = L.OPT_MINIMAP_RESET, desc = L.OPT_MINIMAP_RESET_DESC, onClick = function()
            if ns.Minimap then ns.Minimap.ResetAngle() end
        end },
    },
    event = {
        { kind = "subheading", label = L.TAB_MODULES },
        KeySpec({ kind = "toggle", label = L.OPT_MODULE_ENABLED }, "modules.event.enabled"),
        KeySpec({ kind = "toggle", label = L.OPT_WORLD_MAP }, "modules.event.worldMapOverlay"),
        KeySpec({ kind = "toggle", label = L.OPT_SHOW_BAR }, "modules.event.showBar"),
        KeySpec({ kind = "toggle", label = L.OPT_SHOW_COMPLETED }, "modules.event.showCompleted"),
        KeySpec({
            kind = "select",
            label = L.OPT_DISPLAY_MODE,
            items = {
                { value = "mixed", text = L.OPT_DISPLAY_MIXED },
                { value = "upcoming", text = L.OPT_DISPLAY_UPCOMING },
                { value = "ongoing", text = L.OPT_DISPLAY_ONGOING },
                { value = "all", text = L.OPT_DISPLAY_ALL },
            },
        }, "modules.event.displayMode"),
        { kind = "note", text = L.NOTE_EVENT },
    },
    profKnowledge = {
        { kind = "subheading", label = L.ProfKnowledge_TITLE },
        KeySpec({ kind = "toggle", label = L.ProfKnowledge_ENABLED }, "modules.profKnowledge.enabled"),
        { kind = "subheading", label = L.ProfKnowledge_FILTERS },
        KeySpec({
            kind = "select",
            label = EXPANSION_FILTER_TEXT,
            items = {
                { value = Enum.ExpansionLevel.Midnight, text = L.ProfKnowledge_EXPANSION_MIDNIGHT },
                { value = Enum.ExpansionLevel.WarWithin, text = L.ProfKnowledge_EXPANSION_WW },
                { value = Enum.ExpansionLevel.Dragonflight, text = L.ProfKnowledge_EXPANSION_DF },
            },
        }, "modules.profKnowledge.expansion"),
        FilterKeySpec(L["Unique Treasures"], "modules.profKnowledge.showUniqueTreasures"),
        FilterKeySpec(L["First Time Gather"], "modules.profKnowledge.showFirstTimeGather"),
        FilterKeySpec(L["Unique/Renown Books"], "modules.profKnowledge.showUniqueBooks"),
        FilterKeySpec(L["Treatise"], "modules.profKnowledge.showTreatise"),
        FilterKeySpec(L["Weekly Quests"], "modules.profKnowledge.showWeeklyQuests"),
        FilterKeySpec(L["Weekly Treasures"], "modules.profKnowledge.showWeeklyTreasures"),
        FilterKeySpec(L["Catch-Up"], "modules.profKnowledge.showCatchUp"),
        FilterKeySpec(L.ProfKnowledge_HIDE_DUNDUN, "modules.profKnowledge.showDundun"),
        FilterKeySpec(L["Filled Tree"], "modules.profKnowledge.showFilledTree"),
        { kind = "subheading", label = L.ProfKnowledge_COLORS },
        ColorKeySpec(L.ProfKnowledge_COLOR_WEEKLY, "modules.profKnowledge.colors.weekly"),
        ColorKeySpec(L.ProfKnowledge_COLOR_CATCH_UP, "modules.profKnowledge.colors.catchUp"),
        ColorKeySpec(L.ProfKnowledge_COLOR_UNIQUE, "modules.profKnowledge.colors.unique"),
        ColorKeySpec(L.ProfKnowledge_COLOR_MISSING, "modules.profKnowledge.colors.missing"),
        ColorKeySpec(L.ProfKnowledge_COLOR_UNSPENT, "modules.profKnowledge.colors.unspent"),
    },
}

local sectionNames = {
    general = L.TAB_GENERAL,
    event = L.TAB_EVENT,
    profKnowledge = L.ProfKnowledge_TITLE,
}

local sectionKeys = {
    general = { "panel.locked", "panel.autohide", "panel.hideInCombat", "minimap.show", "panel.scale", "panel.width", "panel.bgAlpha", "panel.rowAlpha", "panel.font.face", "panel.font.size", "panel.font.style", "panel.groupColor" },
    event = { "modules.event.enabled", "modules.event.worldMapOverlay", "modules.event.showBar", "modules.event.showCompleted", "modules.event.displayMode" },
    profKnowledge = {
        "modules.profKnowledge.enabled", "modules.profKnowledge.expansion",
        "modules.profKnowledge.showUniqueTreasures", "modules.profKnowledge.showFirstTimeGather",
        "modules.profKnowledge.showUniqueBooks", "modules.profKnowledge.showTreatise",
        "modules.profKnowledge.showWeeklyQuests", "modules.profKnowledge.showWeeklyTreasures",
        "modules.profKnowledge.showCatchUp", "modules.profKnowledge.showDundun", "modules.profKnowledge.showFilledTree",
        "modules.profKnowledge.colors.weekly", "modules.profKnowledge.colors.catchUp", "modules.profKnowledge.colors.unique",
        "modules.profKnowledge.colors.missing", "modules.profKnowledge.colors.unspent",
    },
}

local function IsColorKey(key)
    return key == "panel.groupColor" or key:find("^modules%.profKnowledge%.colors%.") ~= nil
end

local function IsSameValue(key, current, default)
    if IsColorKey(key) then return ColorHex(current) == ColorHex(default) end
    return current == default
end

local function ChangedCount(id)
    local count = 0
    for _, key in ipairs(sectionKeys[id] or {}) do
        local current, default = PathValue(P(), key), PathValue(Defaults(), key)
        if not IsSameValue(key, current, default) then count = count + 1 end
    end
    return count
end

local function ResetSection(id)
    local keys = sectionKeys[id]
    if not keys then return false end
    local changed = false
    for _, key in ipairs(keys) do
        local current, default = PathValue(P(), key), PathValue(Defaults(), key)
        if not IsSameValue(key, current, default) then
            ns.WriteSetting(key, CopyValue(default))
            changed = true
        end
    end
    if changed and ns.ApplyAll then ns.ApplyAll() end
    -- UIKit WindowFooter.lua:101 会把 true 解释成需要 ReloadUI；本插件改设置即时生效，返回 false。
    return false
end

-- 内置 UIKit 副本的窗口是全局单例：只在当前 Tab 属于 ADE_TrackList 时隐藏这些部件，
-- 切到别的 Tab 立即恢复，保持 UIKit 原有部件显隐契约。
local function ApplyChrome(frame, ours)
    if not frame then return end
    local several = UIKit.Internal and UIKit.Internal.Tabs and #UIKit.Internal.Tabs > 1
    if frame.TabStrip then frame.TabStrip:SetShown(not ours) end
    frame.SearchBox:SetShown(not ours)
    frame.SearchAll:SetShown(not ours and several)
    frame.SearchAllLabel:SetShown(not ours and several)
    frame.SearchBroad:SetShown(not ours)
    frame.SearchBroadLabel:SetShown(not ours)
    frame.CloseButton:SetShown(not ours)
end

local function InstallChrome(frame)
    if not frame or hookedFrame == frame then return end
    hookedFrame = frame
    local originalShowTab = frame.ShowTab
    if originalShowTab then
        frame.ShowTab = function(self, selected, ...)
            local result = originalShowTab(self, selected, ...)
            ApplyChrome(self, selected == tab)
            return result
        end
    end
    local originalRefreshTabs = frame.RefreshTabs
    if originalRefreshTabs then
        frame.RefreshTabs = function(self, ...)
            local result = originalRefreshTabs(self, ...)
            ApplyChrome(self, self.Tab == tab)
            return result
        end
    end
    frame:HookScript("OnShow", function(self) ApplyChrome(self, self.Tab == tab) end)
    ApplyChrome(frame, frame.Tab == tab)
end

local function Build()
    if tab then return tab end
    if not UIKit then return nil end
    tab = UIKit.RegisterTab({
        name = ns.title,
        saved = function() return ns.db or {} end,
        groups = {
            { name = L.TAB_GENERAL, sections = { "general" } },
            { name = L.TAB_MODULES, sections = { "event", "profKnowledge" } },
        },
        sectionName = function(id) return sectionNames[id] or id end,
        elements = function(id) return sections[id] or sections.general end,
        landing = function() return "general" end,
        changedCount = ChangedCount,
        resetSection = ResetSection,
        onCreated = function(frame) InstallChrome(frame) end,
    })
    local frame = UIKit.Internal and UIKit.Internal.Frame
    if frame then InstallChrome(frame) end
    return tab
end

function S.Init()
    Build()
end

function S.GetTab()
    return tab
end

function ns.ToggleSettings()
    local registered = Build()
    if not registered then
        if ns.Print then ns.Print("内置 UIKit 未加载：请确认 ADE_TrackList/UIKit 源码已由 TOC 加载。") end
        return
    end
    registered:Toggle("general")
end

ns.RefreshSettings = function()
    if tab and tab.Refresh then tab:Refresh() end
end
