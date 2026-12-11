local Addon = LibStub('AceAddon-3.0'):GetAddon('ChoreTracker')
local L = LibStub('AceLocale-3.0'):GetLocale('ChoreTracker_CaptainTokka')
local categoryKey = 'captainTokkaDailies'
local category = { key = categoryKey, name = L['category:captainTokkaDailies'], quests = {} }
local function add(key, name, ids)
    local chore = { key = key, minimumLevel = 90, pick = 1, dailyQuest = true,
        noText = true, captainTokka = true, entries = {} }
    for _, id in ipairs(ids) do
        table.insert(chore.entries, {quest = id})
    end
    table.insert(category.quests, chore)
    Addon.L['chore:midnight:' .. categoryKey .. ':quests:' .. key] = name
end
add('gills', L['chore:midnight:captainTokkaDailies:quests:gills'], {97562, 97571, 97557})
add('sluggs', L['chore:midnight:captainTokkaDailies:quests:sluggs'], {94804, 94800, 94796, 94802, 94803, 94798, 94805, 94806})
Addon.L['category:' .. categoryKey] = L['category:captainTokkaDailies']
table.insert(Addon.data.chores.choresMidnight.categories, category)

-- A required dependency may already have run its AceAddon initialization.
-- Extend its defaults and rebuild its settings in that case.
if Addon.db then
    local function clone(t)
        local out = {}
        for k, v in pairs(t) do out[k] = type(v) == 'table' and clone(v) or v end
        return out
    end
    local defaults = clone(Addon.db.defaults)
    defaults.profile.chores.choresMidnight[categoryKey] = {quests = {gills = true, sluggs = true}}
    Addon.db:RegisterDefaults(defaults)
    local options = Addon:GetModule('Options')
    if options.options then
        -- Keep the registered root table identity (the options panel may retain it).
        local old = options.options
        options:CreateOptions()
        local new = options.options
        for k in pairs(old) do old[k] = nil end
        for k,v in pairs(new) do old[k] = v end
        options.options = old
        LibStub('AceConfigRegistry-3.0'):NotifyChange('ChoreTracker')
    end
end

local display = Addon:GetModule('Display')
local originalSections = display.GetSections
local originalAdd = display.AddChores
local originalQuest = display.GetSectionQuests
-- Reuse native status formatting, but never show unrelated rotating quest names
-- or stale objectives saved in the weekly cache.
function display:GetSectionQuests(week, section, chore, account, completed, objectives)
    if not chore.data.captainTokka then
        return originalQuest(self, week, section, chore, account, completed, objectives)
    end
    local scanner = Addon:GetModule('Scanner')
    local best, entry
    for _, candidate in ipairs(chore.data.entries) do
        local state = scanner.quests[candidate.quest]
        if state and (not best or state.status > best.status) then
            best, entry = state, candidate
        end
    end
    section.total = section.total + 1
    if not best then return end
    if best.status == 2 then section.completed = section.completed + 1 end
    if completed or best.status ~= 2 then
        table.insert(section.entries, self:GetEntryText(chore.translated, entry, best, nil, chore.data) .. '|r')
    end
end
-- Split our chores into their own native-style section without editing core files.
function display:GetSections()
    local normal = originalSections(self)
    self.captainTokkaSection = nil
    for _, section in ipairs(self.sections) do
        if section.key == 'choresMidnight' then
            local chores, other = {}, {}
            for _, chore in ipairs(section.chores) do
                table.insert(chore.data.captainTokka and chores or other, chore)
            end
            if #chores > 0 then
                local extra = {key = 'captainTokkaDailies', header = '|cFFFFFFFF' .. L['section:captainTokka'] .. '|r',
                    completed = 0, total = 0, entries = {}}
                local settings = Addon.db.profile.general.display
                for _, chore in ipairs(chores) do
                    self:GetSectionQuests({}, extra, chore, false, settings.showCompleted, 'NONE')
                end
                if settings.showCompletedSections or extra.completed < extra.total then
                    self.captainTokkaSection = extra
                end
                -- Recalculate Midnight without our two rows.
                local saved = self.sections
                local temp = {key = section.key, header = section.header, chores = other}
                self.sections = {temp}
                local recalculated = originalSections(self)
                self.sections = saved
                local found = false
                for i = #normal, 1, -1 do
                    if normal[i].key == section.key then table.remove(normal, i) end
                end
                if recalculated[1] then
                    table.insert(normal, recalculated[1]); found = true
                end
                if not found and self.captainTokkaSection then
                    table.insert(normal, {key = section.key, captainTokkaOnly = true})
                end
            end
            break
        end
    end
    return normal
end
function display:AddChores(changed, children, seen, section)
    if not section.captainTokkaOnly then
        originalAdd(self, changed, children, seen, section)
    end
    if section.key == 'choresMidnight' and self.captainTokkaSection then
        originalAdd(self, nil, children, seen, self.captainTokkaSection)
    end
end
-- Refresh after daily reset even when the player remains logged in.
local lastReset
local function refresh()
    if not IsLoggedIn() then return end
    local remaining = C_DateAndTime.GetSecondsUntilDailyReset()
    if type(remaining) ~= 'number' or remaining <= 0 then return end
    local reset = GetServerTime() + remaining
    if lastReset and math.abs(reset - lastReset) > 3600 then
        local scanner = Addon:GetModule('Scanner')
        if scanner.questPaths then scanner:ScanQuests(true) end
    end
    lastReset = reset
end
C_Timer.NewTicker(30, refresh)
