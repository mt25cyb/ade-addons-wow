-- adeTrackList / UI/Settings.lua — 设置界面（v7.2，消费 adeUtilKit/SettingsUI）
-- 加载顺序：Libs\embeds.xml → Locales → InitDB → Modules → UI → Core。
local addonName = ...
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns
local S = ns.SettingsUI
local L = ns.L
local win

local ReadPath = S.ReadPath

local FONT_STYLES = {
    { value = "NONE", text = L.FONT_STYLE_NONE },
    { value = "OUTLINE", text = L.FONT_STYLE_OUTLINE },
    { value = "THICKOUTLINE", text = L.FONT_STYLE_THICK },
    { value = "SHADOW", text = L.FONT_STYLE_SHADOW },
    { value = "OUTLINE_SHADOW", text = L.FONT_STYLE_OUTLINE_SHADOW },
    { value = "THICKOUTLINE_SHADOW", text = L.FONT_STYLE_THICK_SHADOW },
}
local DISPLAY_MODES = {
    { value = "mixed", text = L.OPT_DISPLAY_MIXED },
    { value = "upcoming", text = L.OPT_DISPLAY_UPCOMING },
    { value = "ongoing", text = L.OPT_DISPLAY_ONGOING },
    { value = "all", text = L.OPT_DISPLAY_ALL },
}
local EXPANSIONS = {
    { value = Enum.ExpansionLevel.Midnight, text = L.ProfKnowledge_EXPANSION_MIDNIGHT },
    { value = Enum.ExpansionLevel.WarWithin, text = L.ProfKnowledge_EXPANSION_WW },
    { value = Enum.ExpansionLevel.Dragonflight, text = L.ProfKnowledge_EXPANSION_DF },
}
local FILTER_ROWS = {
    { label = L["Unique Treasures"], key = "modules.profKnowledge.showUniqueTreasures" },
    { label = L["First Time Gather"], key = "modules.profKnowledge.showFirstTimeGather" },
    { label = L["Unique/Renown Books"], key = "modules.profKnowledge.showUniqueBooks" },
    { label = L["Treatise"], key = "modules.profKnowledge.showTreatise" },
    { label = L["Weekly Quests"], key = "modules.profKnowledge.showWeeklyQuests" },
    { label = L["Weekly Treasures"], key = "modules.profKnowledge.showWeeklyTreasures" },
    { label = L["Catch-Up"], key = "modules.profKnowledge.showCatchUp" },
    { label = L.ProfKnowledge_HIDE_DUNDUN, key = "modules.profKnowledge.showDundun" },
    { label = L["Filled Tree"], key = "modules.profKnowledge.showFilledTree" },
}
local COLOR_ROWS = {
    { label = L.ProfKnowledge_COLOR_WEEKLY, key = "modules.profKnowledge.colors.weekly" },
    { label = L.ProfKnowledge_COLOR_CATCH_UP, key = "modules.profKnowledge.colors.catchUp" },
    { label = L.ProfKnowledge_COLOR_UNIQUE, key = "modules.profKnowledge.colors.unique" },
    { label = L.ProfKnowledge_COLOR_MISSING, key = "modules.profKnowledge.colors.missing" },
    { label = L.ProfKnowledge_COLOR_UNSPENT, key = "modules.profKnowledge.colors.unspent" },
}
local PAGES = {
    { key = "general", text = L.TAB_GENERAL },
    { key = "event", text = L.TAB_EVENT },
    { key = "profKnowledge", text = L.ProfKnowledge_TITLE },
}

local function BuildGeneral()
    S.Subheading(L.TAB_GENERAL)
    S.SideBySide({
        { kind = "Toggle", key = "panel.locked", label = L.OPT_LOCK_PANEL },
        { kind = "Toggle", key = "panel.autohide", label = L.OPT_AUTO_HIDE },
    })
    S.SideBySide({
        { kind = "Toggle", key = "panel.hideInCombat", label = L.OPT_HIDE_IN_COMBAT },
        { kind = "Toggle", key = "minimap.show", label = L.OPT_MINIMAP_SHOW },
    })
    S.Range({ key = "panel.scale", label = L.OPT_PANEL_SCALE, min = 0.5, max = 2.0, step = 0.05 })
    S.Range({ key = "panel.width", label = L.OPT_PANEL_WIDTH, min = 260, max = 520, step = 10 })
    S.SideBySide({
        { kind = "Range", key = "panel.bgAlpha", label = L.OPT_PANEL_BG_ALPHA, min = 0, max = 1, step = 0.05 },
        { kind = "Range", key = "panel.rowAlpha", label = L.OPT_ROW_BG_ALPHA, min = 0, max = 1, step = 0.05 },
    })
    S.Select({ key = "panel.font.face", label = L.OPT_FONT_FACE, items = ns.Media.FontItems })
    S.SideBySide({
        { kind = "Range", key = "panel.font.size", label = L.OPT_FONT_SIZE, min = 8, max = 24, step = 1 },
        { kind = "Select", key = "panel.font.style", label = L.OPT_FONT_STYLE, items = FONT_STYLES },
    })
    S.Color({ key = "panel.groupColor", label = L.OPT_GROUP_COLOR })
    S.ExecuteRow({
        { kind = "Execute", label = L.OPT_MINIMAP_RESET, onClick = function()
            if ns.Minimap then ns.Minimap.ResetAngle() end
        end },
    })
end

local function BuildEvent()
    S.Subheading(L.TAB_MODULES)
    S.Toggle({ key = "modules.event.enabled", label = L.OPT_MODULE_ENABLED })
    S.SideBySide({
        { kind = "Toggle", key = "modules.event.worldMapOverlay", label = L.OPT_WORLD_MAP },
        { kind = "Toggle", key = "modules.event.showBar", label = L.OPT_SHOW_BAR },
    })
    S.Toggle({ key = "modules.event.showCompleted", label = L.OPT_SHOW_COMPLETED })
    S.Select({ key = "modules.event.displayMode", label = L.OPT_DISPLAY_MODE, items = DISPLAY_MODES })
    S.Note(L.NOTE_EVENT)
end

local function BuildProfKnowledge()
    S.Subheading(L.ProfKnowledge_TITLE)
    S.Toggle({ key = "modules.profKnowledge.enabled", label = L.ProfKnowledge_ENABLED })
    S.Select({ key = "modules.profKnowledge.expansion", label = L.ProfKnowledge_EXPANSION, items = EXPANSIONS })

    S.Subheading(L.ProfKnowledge_FILTERS)
    for _, row in ipairs(FILTER_ROWS) do
        S.Toggle({ key = row.key, label = row.label })
    end

    S.Subheading(L.ProfKnowledge_COLORS)
    for _, row in ipairs(COLOR_ROWS) do
        S.Color({ key = row.key, label = row.label })
    end
end

local BUILDERS = { general = BuildGeneral, event = BuildEvent, profKnowledge = BuildProfKnowledge }

local function EnsureWindow()
    if win then return end
    win = S.Window.Create({
        name = "AdeTrackListSettings",
        addonName = addonName,
        pages = PAGES,
        onPageChange = function(key) BUILDERS[key]() end,
        onDragStart = function(self) ns.FramePosition.BeginDrag(self) end,
        onDragStop = function(self) ns.FramePosition.FinishDrag(self) end,
    })
end

function ns.RefreshSettings()
    if win then win:Refresh() end
end

function ns.ToggleSettings()
    EnsureWindow()
    win:Toggle()
end

function ns.GetSettingsFrame()
    return win and win:GetFrame()
end
