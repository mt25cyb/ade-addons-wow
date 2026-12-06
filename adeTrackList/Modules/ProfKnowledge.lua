--[==[ ADE_TrackList / Modules/ProfKnowledge.lua — ProfKnowledge 0.9.0 模块适配
数据源：z-ref_retail_Interface_AddOns/MyusKnowledgePointsTracker/Init.lua:27-38,56-1616、
Ui.lua:260-503、Item.lua:36-189、Profession.lua:27-218、Currency.lua:17-65。
按当前资料片与 HasSkillLine() 动态注册二级专业规格；由 profKnowledge 父模块统一暴露给主面板；不引入 AceAddon/AceDB/LibDBIcon/LibDataBroker。
]==]
local ns = _G.ADE_TrackList
local env = ns.ProfKnowledge
local L = ns.L

local ProfKnowledge = {}
env.ProfKnowledge = ProfKnowledge

local registered = {}
local orderedKeys = {}
local dataInitialized = false
local currentSignature = nil
local CURRENCY_KEY = "profKnowledge:currency"
local events = CreateFrame("Frame")

local function EnsureSettingsSpec(key)
    local cfg = ns.db and ns.db.settings and ns.db.settings.modules
    if not cfg then return end
    cfg[key] = cfg[key] or {}
    if cfg[key].enabled == nil then cfg[key].enabled = true end
end

local function SyncExpanded(profession, spec)
    local key = "modules.profKnowledge.professions." .. tostring(profession.id)
    -- 展开策略在创建 spec 时由 expandedPersist 固化：
    --   true  = 依最后存档状态（缺省取 startExpanded）
    --   false = 每次重载收缩，不读写存档
    local expanded = false
    if spec and spec.expandedPersist then
        expanded = ns.Setting(key .. ".expanded")
        if expanded == nil then expanded = ns.Setting("modules.profKnowledge.startExpanded") ~= false end
    end
    profession.expanded = expanded and true or false
    if spec then spec.expanded = profession.expanded end
end

local function Safe(value)
    if env.IsSecret(value) then return nil end
    return value
end

local function BuildProfessionEntries(profession, moduleKey)
    local list = {}
    if not profession:IsLearned() then
        list[#list + 1] = {
            key = moduleKey .. ":trainer",
            moduleKey = moduleKey,
            kind = "trainer",
            name = profession.expansionTrainerName or profession.name or tostring(profession.id),
            icon = profession.icon,
            leftMarkup = CreateAtlasMarkup("Crosshair_trainer_32", 16, 16),
            rightMarkup = CreateAtlasMarkup("Waypoint-MapPin-Untracked", 16, 16),
            waypoint = profession.trainerLocation,
            description = profession.GetDescription and profession:GetDescription(),
            tracked = profession.IsHighlighted and profession:IsHighlighted(),
            profession = profession,
        }
        return list
    end

    local entries = profession.GetAvailableItems and profession:GetAvailableItems() or profession.entries or {}
    for index, item in ipairs(entries) do
        if item and not env.IsSecret(item) and item:Show() then
            local kp = Safe(item:GetRemainingKnowledgePoints())
            if kp == nil or kp > 0 then
                local plainName = item:GetName()
                if not plainName and item.itemId then C_Item.RequestLoadItemDataByID(item.itemId) end
                local itemId = item:GetId() or (item.questId and item.questId[1]) or index
                list[#list + 1] = {
                    key = string.format("%s:item:%s", moduleKey, tostring(itemId)),
                    moduleKey = moduleKey,
                    kind = "item",
                    name = plainName or item:GetFormattedName() or L["Not loaded yet"],
                    icon = item:GetIcon(),
                    leftMarkup = item.GetCategoryIcon and item:GetCategoryIcon() or "",
                    middleText = item:GetFormattedName() or plainName or L["Not loaded yet"],
                    rightMarkup = "+" .. tostring(kp),
                    kp = kp,
                    description = item:GetDescription(),
                    waypoint = item.waypoint,
                    vignetteId = item.vignetteId,
                    tracked = item.IsHighlighted and item:IsHighlighted(),
                    item = item,
                    profession = profession,
                }
            end
        end
    end
    return list
end

--- 原版 Ui.lua:417-441：顿顿碎片与纯粹丰饶合并为一行，且没有点击行为。
local function BuildCurrencyEntry()
    local currency = env.ProfKnowledge_ShardOfDundun
    local currency2 = env.ProfKnowledge_UnalloyedAbundance
    if not currency or not currency2 or not currency:Show() then return {} end

    local quantities = currency:GetQuantity() or {}
    local quantities2 = currency2:GetQuantity() or {}
    local weekly = (tonumber(quantities.maxWeeklyEarned) or 0) - (tonumber(quantities.weeklyEarned) or 0)
    local Utils = env.Utils
    local currentText = (quantities.quantity or 0) .. "/" .. (quantities.max or 0)
    local leftText = (Utils and Utils.WhiteTextColor(currency:GetName() .. " " .. currentText)
        or (currency:GetName() .. " " .. currentText)) .. " +" .. weekly
    local rightText = CreateTextureMarkup(currency2.icon, 64, 64, 16, 16, 0.05, 0.95, 0.05, 0.95)
        .. " " .. (quantities2.quantity or 0)

    return {
        {
            key = CURRENCY_KEY .. ":dundun",
            moduleKey = CURRENCY_KEY,
            kind = "currency",
            name = currency:GetName(),
            icon = currency.icon,
            leftMarkup = leftText,
            rightMarkup = rightText,
        },
    }
end

local function TrackVignette()
    local tracked = env.ProfKnowledge_Item and env.ProfKnowledge_Item.GetTrackedItem and env.ProfKnowledge_Item.GetTrackedItem()
    if not tracked or not tracked.vignetteId then return end
    local guids = C_VignetteInfo.GetVignettes() or {}
    for _, vignetteId in ipairs(tracked.vignetteId) do
        for _, guid in pairs(guids) do
            local info = C_VignetteInfo.GetVignetteInfo(guid)
            if info and info.vignetteID == vignetteId then
                securecall(C_SuperTrack.SetSuperTrackedVignette, guid)
                if SuperTrackedFrame and SuperTrackedFrame.SetTargetAlphaForState then
                    SuperTrackedFrame:SetTargetAlphaForState(0, 0.6)
                end
                return
            end
        end
    end
end

--- 原版 Ui.lua:398-408 / 341-355：条目只切换追踪，vignette 由 VIGNETTES_UPDATED 自动处理。
local function HandleClick(data)
    if not data then return end
    if data.item and data.item.ToggleTrack then
        data.item:ToggleTrack()
    elseif data.profession and data.profession.ToggleTrack then
        data.profession:ToggleTrack()
    end
    if ns.Panel and ns.Panel.UpdateDetail then
        local source = data.item or data.profession
        local tracked = source and source.IsHighlighted and source:IsHighlighted()
        ns.Panel.UpdateDetail(tracked and data.description or nil)
    end
    if ns.RefreshAll then ns.RefreshAll() end
end

local function RemoveModule(key)
    local spec = registered[key]
    if not spec then return end
    if spec.OnDisable then spec.OnDisable() end
    registered[key] = nil
    -- 同步 Core 全局表：Panel.AddEntryRow 点击时按 ns.registeredModules[data.moduleKey] 查 onClick。
    if ns.UnregisterModule then ns.UnregisterModule(key) end
end

local function RegisterModuleSpec(key, spec)
    if registered[key] then return end
    EnsureSettingsSpec(key)
    spec.hiddenFromPanel = true
    registered[key] = spec
    -- 关键修复：原实现只写私有 registered 表，Panel 点击查的是 Core 的 ns.registeredModules，
    -- 导致二级专业条目的 onClick（Pin/详情）永远查不到、点击静默失效。
    if ns.RegisterModule then ns.RegisterModule(spec) end
end

--- 按当前资料片与 HasSkillLine() 重建模块集合（原版 Init.lua:27-38 的口径）。
local function RegisterProfessionModules()
    if not dataInitialized then return end

    local expansion = ns.Setting("modules.profKnowledge.expansion")
    local professions = env.GetProfessions and env.GetProfessions() or {}
    local hideFilled = ns.Setting("modules.profKnowledge.showFilledTree") == false
    local active = {}

    for id, profession in pairs(professions) do
        local skip = hideFilled and profession.IsTreeFilled and profession:IsTreeFilled()
        if not skip then
            local moduleKey = string.format("profKnowledge:%s:%s", tostring(expansion), tostring(id))
            active[moduleKey] = true
            if not registered[moduleKey] then
                local spec
                spec = {
                    key = moduleKey,
                    title = profession.expansionName or profession.name or tostring(profession.id),
                    icon = profession.icon,
                    expanded = true,
                    -- 创建时固化展开策略：false=每次重载收缩（与原始 MKPT 一致）；
                    -- 改为 true 则依最后存档状态（需同时保留 onExpandChanged 的写档）。
                    expandedPersist = false,
                    profKnowledge = true,
                    profKnowledgeProfession = profession:IsLearned(),
                    profession = profession,
                    hideHeader = not profession:IsLearned(),
                    GetEntries = function() return BuildProfessionEntries(profession, moduleKey) end,
                    onClick = HandleClick,
                    onExpandChanged = function(value)
                        local expanded = value and true or false
                        profession.expanded = expanded
                        if spec.expandedPersist then
                            ns.WriteSetting("modules.profKnowledge.professions." .. tostring(profession.id) .. ".expanded", expanded)
                        end
                    end,
                    OnDisable = function()
                        local tracked = env.trackedItem
                        if tracked and tracked.Untrack and (tracked == profession or tracked.profession == profession) then
                            tracked:Untrack()
                        end
                    end,
                }
                RegisterModuleSpec(moduleKey, spec)
                SyncExpanded(profession, spec)
            end
        end
    end

    if #BuildCurrencyEntry() > 0 then
        active[CURRENCY_KEY] = true
        RegisterModuleSpec(CURRENCY_KEY, {
            key = CURRENCY_KEY,
            title = L.ProfKnowledge_TITLE,
            expanded = true,
            profKnowledge = true,
            hideHeader = true,
            GetEntries = BuildCurrencyEntry,
        })
    end

    local keys = {}
    for key in pairs(active) do keys[#keys + 1] = key end
    table.sort(keys)
    local signature = table.concat(keys, "|")
    for key, spec in pairs(registered) do
        if spec.profKnowledge and not active[key] then RemoveModule(key) end
    end
    if signature ~= currentSignature then
        currentSignature = signature
        orderedKeys = keys
        if ns.RefreshSettings then ns.RefreshSettings() end
    end
end

--- 一级“专业知识点”模块的数据源：每个已学专业产出二级组行，
--- 展开时紧接该专业的条目；货币条目放在末尾。
local function BuildParentEntries()
    local out = {}
    local currencies = {}
    for _, key in ipairs(orderedKeys) do
        local spec = registered[key]
        if spec then
            if key == CURRENCY_KEY then
                currencies = spec.GetEntries and spec.GetEntries() or {}
            elseif spec.profKnowledgeProfession and spec.profession and spec.profession:IsLearned() then
                out[#out + 1] = { isGroupRow = true, groupModule = spec }
                if spec.expanded then
                    local entries = spec.GetEntries and spec.GetEntries() or {}
                    for _, entry in ipairs(entries) do out[#out + 1] = entry end
                end
            end
        end
    end
    for _, entry in ipairs(currencies) do out[#out + 1] = entry end
    return out
end

local function InitializeData()
    if dataInitialized then return end
    env.InitProfessions()
    dataInitialized = true
    RegisterProfessionModules()
end

local function Sync()
    RegisterProfessionModules()
    for _, spec in pairs(registered) do
        if spec.Refresh then spec.Refresh() end
    end
end
ProfKnowledge.Sync = Sync

local function Refresh()
    Sync()
    if ns.RefreshAll then ns.RefreshAll() end
end
ProfKnowledge.Refresh = Refresh

local parentModule = {
    key = "profKnowledge",
    title = L.ProfKnowledge_TITLE,
    iconAtlas = "Professions-ChatIcon-Quality-Tier5",
    expanded = true,
    enabledKey = "modules.profKnowledge.enabled",
    GetEntries = BuildParentEntries,
    onExpandChanged = function(value)
        ns.WriteSetting("modules.profKnowledge.expanded", value and true or false)
    end,
}
ns.RegisterModule(parentModule)

events:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_ENTERING_WORLD" then
        InitializeData()
        events:UnregisterEvent("PLAYER_ENTERING_WORLD")
        Refresh()
        return
    end
    if event == "CURRENCY_DISPLAY_UPDATE" then
        local currencyId = ...
        if env.IsTrackedCurrency and env.IsTrackedCurrency(currencyId) or
            env.ProfKnowledge_Profession.FindProfessionByCatchUpCurrencyId(currencyId) then
            Refresh()
        end
        return
    end
    if event == "LEARNED_SPELL_IN_SKILL_LINE" then
        local spellId = ...
        if env.FindProfessionBySpellId and env.FindProfessionBySpellId(spellId) then Refresh() end
        return
    end
    if event == "ZONE_CHANGED_NEW_AREA" then
        local inInstance = IsInInstance()
        if ns.Panel and ns.Panel.SetContextHidden then ns.Panel.SetContextHidden(inInstance) end
        Refresh()
        return
    end
    if event == "ACTIVE_DELVE_DATA_UPDATE" then
        if ns.Panel and ns.Panel.SetContextHidden then
            ns.Panel.SetContextHidden(C_PartyInfo.IsDelveInProgress())
        end
        return
    end
    if event == "VIGNETTES_UPDATED" or event == "NAVIGATION_DESTINATION_REACHED" then
        TrackVignette()
        return
    end
    Refresh()
end)

function ProfKnowledge.Init()
    local parent = ns.GetModule("profKnowledge")
    if parent then parent.expanded = ns.Setting("modules.profKnowledge.expanded") ~= false end
    if ns.Setting("modules.profKnowledge.expansion") == nil then
        local expansion = GetExpansionLevel() == Enum.ExpansionLevel.WarWithin
            and Enum.ExpansionLevel.WarWithin or Enum.ExpansionLevel.Midnight
        ns.WriteSetting("modules.profKnowledge.expansion", expansion)
    end
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("LEARNED_SPELL_IN_SKILL_LINE")
    events:RegisterEvent("SKILL_LINES_CHANGED")
    events:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
    events:RegisterEvent("BAG_UPDATE_DELAYED")
    events:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    events:RegisterEvent("ACTIVE_DELVE_DATA_UPDATE")
    events:RegisterEvent("VIGNETTES_UPDATED")
    events:RegisterEvent("NAVIGATION_DESTINATION_REACHED")
    events:RegisterEvent("TRAIT_CONFIG_UPDATED")
    events:RegisterEvent("ITEM_DATA_LOAD_RESULT")
end

function ProfKnowledge.GetProfessions()
    return registered
end

-- 宿主通过 ns.ProfKnowledge 直接调用，不能只挂到嵌套的 env.ProfKnowledge 上。
env.Init = ProfKnowledge.Init
env.Sync = ProfKnowledge.Sync
env.Refresh = ProfKnowledge.Refresh

-- 设置页读取的是当前生效的模块注册表，不是数据层按资料片过滤前的全量专业。
env.GetModuleProfessions = function()
    return registered
end
