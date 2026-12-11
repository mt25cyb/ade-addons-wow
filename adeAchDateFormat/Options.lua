-- adeAchDateFormat — 设置页（ADE v7.2：S.Window.Create 两页）。
-- 保留 v6 的 format / scope 两个分组；控件走 adeUtilKit 碎片，/aadf 直接开窗。
local addonName = ...
local ADF = _G.adeAchDateFormat
if not ADF then return end
local S = ADF.SettingsUI
local L = ADF.L

local PAGES = {
    { key = "format", text = L.GROUP_FORMAT },
    { key = "scope", text = L.GROUP_SCOPE },
}

local presetItems
local function PresetItems()
    if presetItems then return presetItems end
    presetItems = {}
    for i = 1, ADF.DateFormat.DATE_PRESET_COUNT do
        presetItems[i] = { value = tostring(i), text = L["PRESET_" .. i] or tostring(i) }
    end
    presetItems[#presetItems + 1] = { value = "custom", text = L.PRESET_CUSTOM }
    return presetItems
end

--- v7.2 行契约：get 读 S.ReadPath，set 写 S.WritePath 后统一 ApplyAll。
local function KeySpec(spec, key)
    spec.key = key
    spec.get = function() return S.ReadPath(key) end
    spec.set = function(value)
        S.WritePath(key, value)
        ADF:ApplyAll()
    end
    return spec
end

local function KrowiLoaded()
    return C_AddOns.IsAddOnLoaded("Krowi_AchievementFilter")
end

local function PratLoaded()
    return C_AddOns.IsAddOnLoaded("Prat-3.0")
end

local sections = {
    format = {
        { kind = "note", text = L.NOTE_FORMAT },
        KeySpec({ kind = "select", label = L.LABEL_PRESET, items = PresetItems() }, "dateFormat.preset"),
        KeySpec({ kind = "toggle", label = L.LABEL_HIDE_TIME }, "dateFormat.hideTime"),
        KeySpec({ kind = "input", label = L.LABEL_CUSTOM }, "dateFormat.custom"),
        { kind = "note", text = L.NOTE_FORMAT_TOKENS },
    },
    scope = {
        { kind = "note", text = L.NOTE_SCOPE },
        KeySpec({ kind = "toggle", label = L.LABEL_MINIMAP_ICON }, "minimapEnabled"),
        KeySpec({ kind = "toggle", label = L.LABEL_ENABLE_NATIVE }, "enableNative"),
        -- 外部插件未加载 → 禁用；说明文字随 Refresh 动态切换（S.Note 支持函数文本）。
        KeySpec({
            kind = "toggle", label = L.LABEL_ENABLE_KROWI,
            disabled = function() return not KrowiLoaded() end,
        }, "enableKrowi"),
        { kind = "note", text = function()
            return KrowiLoaded() and L.DESC_ENABLE_KROWI or L.DESC_NEED_KROWI
        end },
        KeySpec({
            kind = "toggle", label = L.LABEL_ENABLE_PRAT,
            disabled = function() return not PratLoaded() end,
        }, "enablePrat"),
        { kind = "note", text = function()
            return PratLoaded() and L.DESC_ENABLE_PRAT or L.DESC_NEED_PRAT
        end },
        { kind = "note", text = L.NOTE_Z_CONFLICT },
    },
}

local sectionNames = {
    format = L.HEADING_DATE_FORMAT,
    scope = L.HEADING_SCOPE,
}

local sectionKeys = {
    format = { "dateFormat.preset", "dateFormat.hideTime", "dateFormat.custom" },
    scope = { "minimapEnabled", "enableNative", "enableKrowi", "enablePrat" },
}

local function SameValue(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for key, value in pairs(a) do if not SameValue(value, b[key]) then return false end end
    for key in pairs(b) do if a[key] == nil then return false end end
    return true
end

--- 与 v6 changedCount 回调等价：按分组统计与默认值不同的键数。
local function ChangedCount(id)
    local keys = sectionKeys[id]
    if not keys then return 0 end
    local count = 0
    for _, key in ipairs(keys) do
        if not SameValue(ADF:Get(key), ADF:GetDefault(key)) then count = count + 1 end
    end
    return count
end

--- 与 v6 resetSection 回调等价：仅复位本分组，值表走 ns.DeepCopy。
local function ResetSection(id)
    local keys = sectionKeys[id]
    if not keys then return false end
    local changed = false
    for _, key in ipairs(keys) do
        local value, def = ADF:Get(key), ADF:GetDefault(key)
        if not SameValue(value, def) then
            local copy = type(def) == "table" and ADF.DeepCopy(def) or def
            ADF:Set(key, copy)
            changed = true
        end
    end
    if changed then ADF:ApplyAll() end
    return changed
end

local function AddResetRow(id)
    local row = S.AddRow(S.ROW_H)
    local btn = S._MakeButton(row, L.BTN_DEFAULTS, S.LEFT, 240)
    S.AddRefresh(row, function()
        local count = ChangedCount(id)
        btn:SetText(count > 0
            and (L.BTN_DEFAULTS .. " (" .. string.format(L.CHANGED_COUNT, count) .. ")")
            or L.BTN_DEFAULTS)
        btn:SetEnabled(count > 0)
    end)
    btn:SetScript("OnClick", function() ResetSection(id) end)
end

local function BuildPage(id)
    S.Subheading(sectionNames[id] or id)
    for _, spec in ipairs(sections[id] or {}) do
        if spec.kind == "note" then
            S.Note(spec.text)
        elseif spec.kind == "select" then
            S.Select(spec)
        elseif spec.kind == "toggle" then
            S.Toggle(spec)
        elseif spec.kind == "input" then
            S.Edit(spec)
        end
    end
    AddResetRow(id)
end

-- ============ 窗口：统一走 adeUtilKit/SettingsUI/Window 碎片 ============
local win

local function EnsureWindow()
    if win then return end
    win = S.Window.Create({
        name = "AdeAchDateFormatSettings",
        addonName = addonName,
        pages = PAGES,
        initialPage = "format",
        onPageChange = function(key) BuildPage(key) end,
    })
end

function ADF:RefreshOptions()
    if win then win:Refresh() end
end

function ADF:ToggleOptions()
    if not self.db then self:InitDB() end
    EnsureWindow()
    win:Toggle()
end
