-- adeMapExt_EventTracker — 默认存档（v7.2 settings.*）
local addonName = ...
local ET = _G.adeMapExt_EventTracker or {}
_G.adeMapExt_EventTracker = ET

local locale = ET.Locale and (ET.Locale[GetLocale()] or ET.Locale.enUS) or {}
ET.L = setmetatable(locale, { __index = ET.Locale and ET.Locale.enUS or {} })

local defaults = {
    settings = {
        enabled = true,
        maxEvents = 3,
        showEvents = {},   -- eventKey -> true 表示显示；未记录 = 默认显示
    },
}
ET.DEFAULTS = defaults

local function Merge(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            Merge(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

function ET:InitDB()
    if type(_G.ADEDB_MAPEXT_EVENTTRACKER) ~= "table" then
        _G.ADEDB_MAPEXT_EVENTTRACKER = {}
    end
    local db = _G.ADEDB_MAPEXT_EVENTTRACKER
    if type(db.settings) ~= "table" then db.settings = {} end
    Merge(db.settings, defaults.settings)
    self.db = db
    return db
end

function ET.Setting(key)
    local cur = ET.db and ET.db.settings
    if type(key) ~= "string" or type(cur) ~= "table" then return nil end
    for seg in key:gmatch("[^%.]+") do
        if type(cur) ~= "table" then return nil end
        cur = cur[seg]
    end
    return cur
end

function ET.WriteSetting(key, value)
    local cur = ET.db and ET.db.settings
    if type(key) ~= "string" or type(cur) ~= "table" then return end
    local parts = {}
    for seg in key:gmatch("[^%.]+") do parts[#parts + 1] = seg end
    for i = 1, #parts - 1 do
        if type(cur[parts[i]]) ~= "table" then cur[parts[i]] = {} end
        cur = cur[parts[i]]
    end
    cur[parts[#parts]] = value
end
