-- adeMapExt_EventTracker — 原生设置面板（启用 / 条数 / 按事件名勾选）
-- API 依据：Blizzard_Settings.lua:174-176,388-395,410-413；
--           idTipExt/Options.lua:29-31,69-87（字面量 varType / dropdown）
local addonName = ...
local ET = _G.adeMapExt_EventTracker or {}
_G.adeMapExt_EventTracker = ET
local L = ET.L

local category
local function DB() return ET.db and ET.db.settings or {} end

local function Register(key, varType, name, default)
    return Settings.RegisterAddOnSetting(category, "AMET_" .. key:upper(), key,
        DB(), varType, name, default)
end

local function Changed()
    ET.Refresh()
end

local function RefreshCategory()
    if not category or not SettingsPanel then return end
    if not SettingsPanel.GetCurrentCategory or not SettingsPanel.DisplayCategory then return end
    if SettingsPanel:GetCurrentCategory() ~= category then return end
    SettingsPanel:DisplayCategory(category)
end
ET.RefreshControls = RefreshCategory

local function RegisterPanel()
    if category then return end
    if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnSetting) then
        return
    end
    category = Settings.RegisterVerticalLayoutCategory(L.CATEGORY)

    local enabled = Register("enabled", Settings.VarType.Boolean, L.ENABLE, ET.DEFAULTS.settings.enabled)
    enabled:SetValueChangedCallback(Changed)
    Settings.CreateCheckbox(category, enabled, L.ENABLE_DESC)

    if Settings.CreateSlider and Settings.CreateSliderOptions then
        local opts = Settings.CreateSliderOptions(1, 10, 1)
        local maxEvents = Register("maxEvents", Settings.VarType.Number, L.MAX_EVENTS,
            ET.DEFAULTS.settings.maxEvents)
        maxEvents:SetValueChangedCallback(Changed)
        Settings.CreateSlider(category, maxEvents, opts)
    end

    -- 按事件名勾选：事件在运行时才出现，这里用刷新分类时动态追加 checkbox initializer。
    -- 资料片分组接口 ET.GetExpansionGroup 已预留（本期返回 nil），后续按 mapID 分组扩展。
    local show = DB().showEvents
    if type(show) ~= "table" then show = {}; DB().showEvents = show end
    local known = ET.GetKnownEvents and ET.GetKnownEvents() or {}
    for _, info in ipairs(known) do
        if show[info.key] == nil then show[info.key] = true end
        local varKey = "AMET_SHOW_" .. (info.key:gsub("[^%w]", "_"):upper())
        local setting = Settings.RegisterAddOnSetting(category, varKey,
            info.key, show, Settings.VarType.Boolean, info.name, true)
        setting:SetValueChangedCallback(Changed)
        Settings.CreateCheckbox(category, setting, L.HIDDEN_EVENTS_DESC)
    end

    Settings.RegisterAddOnCategory(category)
    if category.GetID then ET.CategoryID = category:GetID() end
end

-- 事件数据由 C_EventScheduler.RequestEvents() 异步返回，需等数据就绪后再注册分类，
-- 否则「按事件名勾选」将为空且 layout 快照无法追加。
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("EVENT_SCHEDULER_UPDATE")
ev:SetScript("OnEvent", function(self, event)
    if category then return end
    local known = ET.GetKnownEvents and ET.GetKnownEvents() or {}
    if #known == 0 then return end
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    self:UnregisterEvent("EVENT_SCHEDULER_UPDATE")
    RegisterPanel()
end)
