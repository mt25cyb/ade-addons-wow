local addonName, _ = ...
local ProfKnowledge_env = _G.ADE_TrackList.ProfKnowledge

---@class ProfKnowledge_Currency
local ProfKnowledge_Currency = {}

ProfKnowledge_env.ProfKnowledge_Currency = ProfKnowledge_Currency
local trackedCurrencies = {}

function ProfKnowledge_env.IsTrackedCurrency(currencyId)
    return trackedCurrencies[currencyId]
end

---@class ProfKnowledge_Currency
---@field id number - Currency Id
---@field name string - Currency name
---@field icon number - Icon Id
function ProfKnowledge_Currency:New(currencyId)
    local currency = {}
    setmetatable(currency, self)
    self.__index = self
    currency.id = currencyId

    trackedCurrencies[currencyId] = true

    local info = C_CurrencyInfo.GetCurrencyInfo(currencyId)
    currency.name = info.name
    currency.icon = info.iconFileID
    return currency
end

function ProfKnowledge_Currency:GetName()
    return self.name
end

---Get available quantities for currency
---@return table - with fields quantity, max, weeklyEarned, maxWeeklyEarned and totalEarned
function ProfKnowledge_Currency:GetQuantity()
    local info = C_CurrencyInfo.GetCurrencyInfo(self.id)
    return {
        quantity = info.quantity,
        max = info.maxQuantity,
        weeklyEarned = info.quantityEarnedThisWeek,
        maxWeeklyEarned = info.maxWeeklyQuantity,
        totalEarned = info.totalEarned,
    }
end

function ProfKnowledge_Currency:Show()
    return true
end

local ProfKnowledge_ShardOfDundun = ProfKnowledge_Currency:New(3376)
ProfKnowledge_env.ProfKnowledge_ShardOfDundun = ProfKnowledge_ShardOfDundun

function ProfKnowledge_ShardOfDundun:Show()
    if not ProfKnowledge_env.db.config.showDundun or
        ProfKnowledge_env.charDb.state.expansion ~= Enum.ExpansionLevel.Midnight
    then
        return false
    end
    return true
end

local ProfKnowledge_UnalloyedAbundance = ProfKnowledge_ShardOfDundun:New(3377)
ProfKnowledge_env.ProfKnowledge_UnalloyedAbundance = ProfKnowledge_UnalloyedAbundance