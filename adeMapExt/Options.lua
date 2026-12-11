-- adeMapExt — 设置窗（ADE v7.2：S.Window.Create 三页）。
local addonName = ...
local ME = _G.adeMapExt
if not ME then return end
local S = ME.SettingsUI
local L = ME.L

local PAGES = {
    { key = "panel", text = L.SECTION_PANEL or L.GROUP_PANEL },
    { key = "appearance", text = L.SECTION_APPEARANCE or L.GROUP_APPEARANCE },
    { key = "behavior", text = L.SECTION_BEHAVIOR or L.GROUP_BEHAVIOR },
}

local function KeySpec(spec, key)
    spec.key = key
    spec.get = function() return S.ReadPath(key) end
    spec.set = function(value)
        S.WritePath(key, value)
        if ME.OnPanelSettingChanged then ME.OnPanelSettingChanged(key) end
        ME:ApplyAll()
    end
    return spec
end

local function Items(t)
    local out = {}
    for value, label in pairs(t) do out[#out + 1] = { value = value, text = label } end
    return out
end

local function GetDefault(key)
    local cur = ME.DEFAULTS and ME.DEFAULTS.settings
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

local function SameValue(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if not SameValue(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

local sections = {
    panel = {
        KeySpec({ kind = "toggle", label = L.PANEL_ShowPanel }, "panel.showPanel"),
        KeySpec({ kind = "toggle", label = L.PANEL_ShowPhaseID or L.ShowPhaseID }, "panel.showPhase"),
        KeySpec({ kind = "toggle", label = L.PANEL_Hexadecimal or L.Hexadecimal }, "panel.useHexadecimal"),
        KeySpec({ kind = "toggle", label = L.PANEL_ShowMapID or L.ShowMapID }, "panel.showMap"),
        KeySpec({ kind = "toggle", label = L.PANEL_ShowWorldMapID or L.ShowWorldMapID }, "panel.showWorldMap"),
        KeySpec({ kind = "toggle", label = L.PANEL_ShowInstanceID or L.ShowInstanceID }, "panel.showInstance"),
        KeySpec({ kind = "toggle", label = L.PANEL_ShowZoneID or L.ShowZoneID }, "panel.showZone"),
        KeySpec({ kind = "toggle", label = L.PANEL_WorldMapPanel or L.WorldMapPanel }, "panel.worldMapPanel"),
        KeySpec({ kind = "select", label = L.PANEL_WorldMapPosition or L.WorldMapPosition,
            items = { { value = "bottom", text = L.PANEL_WorldMapBottom or L.WorldMapBottom },
                      { value = "top", text = L.PANEL_WorldMapTop or L.WorldMapTop } } }, "panel.worldMapPosition"),
        KeySpec({ kind = "range", label = (L.PANEL_WorldMapOffsetY or L.WorldMapOffsetY) .. " (bottom)",
            min = -80, max = 80, step = 1 }, "panel.worldMapOffsetBottom"),
        KeySpec({ kind = "range", label = (L.PANEL_WorldMapOffsetY or L.WorldMapOffsetY) .. " (top)",
            min = -80, max = 80, step = 1 }, "panel.worldMapOffsetTop"),
    },
    appearance = {
        KeySpec({ kind = "select", label = L.Style,
            items = { { value = "double", text = L.StyleDouble }, { value = "single", text = L.StyleSingle } } }, "appearance.style"),
        KeySpec({ kind = "select", label = L.MapNameMode,
            items = { { value = "none", text = L.MapNameNone }, { value = "inline", text = L.MapNameInline },
                      { value = "separate", text = L.MapNameSeparate } } }, "appearance.mapNameMode"),
        KeySpec({ kind = "color", label = L.PrefixColor }, "appearance.prefixColor"),
        KeySpec({ kind = "toggle", label = L.PrefixClassColor }, "appearance.prefixClassColorEnabled"),
        KeySpec({ kind = "range", label = L.PanelWidth, min = 160, max = 420, step = 10 }, "appearance.panelWidth"),
        KeySpec({ kind = "range", label = L.PANEL_FontSize or L.FontSize, min = 10, max = 32, step = 1 }, "appearance.fontSize"),
        KeySpec({ kind = "range", label = L.PANEL_Alpha or L.Alpha, min = 0.1, max = 1, step = 0.05 }, "appearance.alpha"),
        KeySpec({ kind = "color", label = L.PANEL_BackgroundColor or L.BackgroundColor }, "appearance.bgColor"),
        KeySpec({ kind = "range", label = L.PANEL_BgAlpha or L.BgAlpha, min = 0, max = 1, step = 0.05 }, "appearance.bgAlpha"),
        KeySpec({ kind = "color", label = L.PANEL_BorderColor or L.BorderColor }, "appearance.borderColor"),
        KeySpec({ kind = "range", label = L.PANEL_BorderAlpha or L.BorderAlpha, min = 0, max = 1, step = 0.05 }, "appearance.borderAlpha"),
    },
    behavior = {
        KeySpec({ kind = "toggle", label = L.LABEL_MINIMAP or L.PANEL_ShowPanel }, "minimap.enabled"),
        KeySpec({ kind = "toggle", label = L.PANEL_Lock or L.Lock }, "behavior.locked"),
        KeySpec({ kind = "toggle", label = L.PANEL_AutoHide or L.AutoHide }, "behavior.autoHideInCombat"),
        KeySpec({ kind = "toggle", label = L.PANEL_DetailedTooltip or L.DetailedTooltip }, "behavior.showTooltip"),
        KeySpec({ kind = "select", label = L.GrowDirection,
            items = { { value = "up", text = L.GrowUp }, { value = "down", text = L.GrowDown } } }, "behavior.growDirection"),
        KeySpec({ kind = "range", label = L.PANEL_UpdateInterval or L.UpdateInterval, min = 0.1, max = 2, step = 0.1 }, "behavior.updateInterval"),
    },
}

local sectionKeys = {
    panel = { "panel.showPanel", "panel.showPhase", "panel.useHexadecimal", "panel.showMap", "panel.showWorldMap", "panel.showInstance", "panel.showZone", "panel.worldMapPanel", "panel.worldMapPosition", "panel.worldMapOffsetBottom", "panel.worldMapOffsetTop" },
    appearance = { "appearance.style", "appearance.mapNameMode", "appearance.prefixColor", "appearance.prefixClassColorEnabled", "appearance.panelWidth", "appearance.fontSize", "appearance.alpha", "appearance.bgColor", "appearance.bgAlpha", "appearance.borderColor", "appearance.borderAlpha" },
    behavior = { "minimap.enabled", "behavior.locked", "behavior.autoHideInCombat", "behavior.showTooltip", "behavior.growDirection", "behavior.updateInterval" },
}

local function AddResetRow(id)
    local row = S.AddRow(S.ROW_H)
    local btn = S._MakeButton(row, L.BTN_DEFAULTS or "Defaults", S.LEFT, 240)
    S.AddRefresh(row, function()
        local count = 0
        for _, key in ipairs(sectionKeys[id] or {}) do
            if not SameValue(S.ReadPath(key), GetDefault(key)) then count = count + 1 end
        end
        btn:SetText(count > 0 and string.format("%s (%d)", btn:GetText():gsub(" %(%d+%)", ""), count) or (L.BTN_DEFAULTS or "Defaults"))
        btn:SetEnabled(count > 0)
    end)
    btn:SetScript("OnClick", function()
        for _, key in ipairs(sectionKeys[id] or {}) do
            local def = GetDefault(key)
            S.WritePath(key, type(def) == "table" and ME.DeepCopy(def) or def)
        end
        if ME.OnPanelSettingChanged then
            for _, key in ipairs(sectionKeys[id] or {}) do ME.OnPanelSettingChanged(key) end
        end
        ME:ApplyAll()
    end)
end

local function BuildPage(id)
    S.Subheading(L["HEADING_" .. id:upper()] or id)
    for _, spec in ipairs(sections[id] or {}) do
        if spec.kind == "color" then S.Color(spec)
        elseif spec.kind == "select" then S.Select(spec)
        elseif spec.kind == "toggle" then S.Toggle(spec)
        elseif spec.kind == "range" then S.Range(spec)
        end
    end
    AddResetRow(id)
end

local win
local function EnsureWindow()
    if win then return end
    win = S.Window.Create({
        name = "AdeMapExtSettings",
        addonName = addonName,
        pages = PAGES,
        initialPage = "panel",
        onPageChange = function(key) BuildPage(key) end,
    })
end

function ME:RefreshOptions()
    if win then win:Refresh() end
end

function ME:ToggleOptions()
    if not self.db then self:InitDB() end
    EnsureWindow()
    win:Toggle()
end
