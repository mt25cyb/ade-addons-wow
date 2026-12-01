local addonName, ns = ...

local PREFIX = "|cff33ff99MarketLens:|r "

ns.ADDON_NAME = addonName
ns.VERSION = "1.7.1"
ns.SUPPORTED_SCHEMA = 2

function ns.Print(message)
    print(PREFIX .. tostring(message))
end

function ns.NormalizeName(value)
    if not value then
        return ""
    end

    return tostring(value):lower():gsub("[%s%-%.']", "")
end

local characterVisibilityCallbacks = {}

local function EnsureCharacterSettings()
    MarketLensDB = type(MarketLensDB) == "table" and MarketLensDB or {}
    MarketLensDB.settings = type(MarketLensDB.settings) == "table" and MarketLensDB.settings or {}
    MarketLensDB.settings.excludedCharacters = type(MarketLensDB.settings.excludedCharacters) == "table" and MarketLensDB.settings.excludedCharacters or {}
    MarketLensDB.settings.knownCharacters = type(MarketLensDB.settings.knownCharacters) == "table" and MarketLensDB.settings.knownCharacters or {}
    return MarketLensDB.settings
end

local function CharacterStorageKey(value)
    value = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
    return value:lower()
end

-- Older Sales/Analytics records may contain only the character name. Never
-- assume the current realm: a bare name can be linked only when exactly one
-- realm-qualified character with that name is known on this account.
local function FindUniqueQualifiedCharacter(settings, name)
    local target = CharacterStorageKey(name)
    if target == "" then return nil end
    local match, seen = nil, {}
    for _, row in pairs(settings.knownCharacters) do
        if type(row) == "table" and type(row.realm) == "string" and row.realm ~= "" then
            if CharacterStorageKey(row.name) == target and type(row.key) == "string" then
                local key = CharacterStorageKey(row.key)
                if not seen[key] then
                    if match and CharacterStorageKey(match) ~= key then return nil end
                    seen[key] = true
                    match = row.key
                end
            end
        end
    end
    return match
end

local function ParseCharacterKey(characterKey)
    local name, realm = tostring(characterKey or ""):match("^([^%-]+)%-(.+)$")
    if name and realm then
        name = name:match("^%s*(.-)%s*$")
        realm = realm:match("^%s*(.-)%s*$")
        if name ~= "" and realm ~= "" then return name, realm end
    end
    return nil, nil
end

-- View-only alias resolution. The original character field in saved sales,
-- purchases and ledger records is intentionally left untouched.
function ns.ResolveCharacterKey(characterKey)
    characterKey = tostring(characterKey or ""):match("^%s*(.-)%s*$")
    if characterKey == "" then return nil end
    local name, realm = ParseCharacterKey(characterKey)
    if name and realm then return ns.MakeCharacterKey(name, realm) end
    local settings = EnsureCharacterSettings()
    -- Once the name is known to have been ambiguous, deleting one of its
    -- realm-qualified characters must not silently assign the old bare-name
    -- records to the remaining one.
    if type(settings.ambiguousBareNames) == "table"
        and settings.ambiguousBareNames[CharacterStorageKey(characterKey)] == true then
        return characterKey
    end
    return FindUniqueQualifiedCharacter(settings, characterKey) or characterKey
end

function ns.MakeCharacterKey(name, realm)
    name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    realm = tostring(realm or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return nil end
    if realm == "" then return name end
    return name .. "-" .. realm
end

function ns.RegisterCharacter(name, realm, guid)
    local key = ns.MakeCharacterKey(name, realm)
    if not key then return nil end
    local settings = EnsureCharacterSettings()
    local storageKey = CharacterStorageKey(key)
    local row = type(settings.knownCharacters[storageKey]) == "table" and settings.knownCharacters[storageKey] or {}
    settings.knownCharacters[storageKey] = row
    row.key = key
    row.name = tostring(name or row.name or key)
    row.realm = realm and tostring(realm) or row.realm
    row.guid = guid or row.guid
    row.lastSeen = time and time() or row.lastSeen
    return key
end

function ns.RegisterCharacterKey(characterKey)
    characterKey = tostring(characterKey or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if characterKey == "" then return nil end
    local name, realm = characterKey:match("^([^%-]+)%-(.+)$")
    if name and realm then return ns.RegisterCharacter(name, realm) end
    local settings = EnsureCharacterSettings()
    local storageKey = CharacterStorageKey(characterKey)
    local row = type(settings.knownCharacters[storageKey]) == "table" and settings.knownCharacters[storageKey] or {}
    settings.knownCharacters[storageKey] = row
    row.key = characterKey
    row.name = row.name or characterKey
    row.lastSeen = time and time() or row.lastSeen
    return characterKey
end

function ns.RegisterCurrentCharacter()
    local name, realm
    if UnitFullName then name, realm = UnitFullName("player") end
    name = name or (UnitName and UnitName("player")) or nil
    realm = realm or (GetRealmName and GetRealmName()) or nil
    if not name then return nil end
    return ns.RegisterCharacter(name, realm, UnitGUID and UnitGUID("player") or nil)
end

function ns.IsCharacterExcluded(characterKey, realm)
    if realm ~= nil then characterKey = ns.MakeCharacterKey(characterKey, realm) end
    if not characterKey or characterKey == "" then return false end
    local settings = EnsureCharacterSettings()
    local resolved = ns.ResolveCharacterKey(characterKey)
    if settings.excludedCharacters[CharacterStorageKey(resolved)] == true then return true end
    -- Respect legacy hidden bare-name entries until the user changes the
    -- checkbox. Only do so if there is one unique matching full character.
    local name = ParseCharacterKey(resolved)
    if name and CharacterStorageKey(FindUniqueQualifiedCharacter(settings, name)) == CharacterStorageKey(resolved) then
        return settings.excludedCharacters[CharacterStorageKey(name)] == true
    end
    return false
end

function ns.IsCurrentCharacterExcluded()
    local key = ns.RegisterCurrentCharacter()
    return key and ns.IsCharacterExcluded(key) or false
end

function ns.GetKnownCharacters()
    ns.RegisterCurrentCharacter()
    local settings = EnsureCharacterSettings()
    local result, shown = {}, {}
    for _, row in pairs(settings.knownCharacters) do
        if type(row) == "table" and row.key then
            local key = ns.ResolveCharacterKey(row.key)
            local storageKey = CharacterStorageKey(key)
            if not shown[storageKey] then
                shown[storageKey] = true
                local canonicalRow = settings.knownCharacters[storageKey] or row
                local name, realm = ParseCharacterKey(key)
                name = name or canonicalRow.name or key
                realm = realm or canonicalRow.realm
                result[#result + 1] = {
                    key = key, name = name, realm = realm, guid = canonicalRow.guid,
                    displayName = realm and (tostring(name) .. " - " .. tostring(realm))
                        or (tostring(name) .. (GetLocale and GetLocale() == "zhCN" and "（未知服务器）" or GetLocale and GetLocale() == "deDE" and " (Realm unbekannt)" or " (Unknown realm)")),
                    excluded = ns.IsCharacterExcluded(key),
                }
            end
        end
    end
    table.sort(result, function(a, b) return tostring(a.key):lower() < tostring(b.key):lower() end)
    return result
end

function ns.RegisterCharacterVisibilityListener(callback)
    if type(callback) ~= "function" then return false end
    characterVisibilityCallbacks[#characterVisibilityCallbacks + 1] = callback
    return true
end

-- Let dependent pages invalidate their caches after permanent deletion.
function ns.NotifyCharacterRecordsChanged(characterKey)
    for _, callback in ipairs(characterVisibilityCallbacks) do
        local ok, err = pcall(callback, characterKey, false, "deleted")
        if not ok and geterrorhandler then geterrorhandler()(err) end
    end
end

function ns.SetCharacterExcluded(characterKey, excluded)
    characterKey = ns.ResolveCharacterKey(characterKey)
    if not characterKey then return false end
    characterKey = ns.RegisterCharacterKey(characterKey)
    local settings = EnsureCharacterSettings()
    local storageKey = CharacterStorageKey(characterKey)
    local nextValue = excluded == true
    local previous = ns.IsCharacterExcluded(characterKey)
    if nextValue then settings.excludedCharacters[storageKey] = true else settings.excludedCharacters[storageKey] = nil end
    -- A legacy bare-name visibility flag must not keep a newly re-enabled
    -- qualified character hidden. This never deletes sales/ledger/inventory.
    local name = ParseCharacterKey(characterKey)
    if name and CharacterStorageKey(FindUniqueQualifiedCharacter(settings, name)) == storageKey then
        settings.excludedCharacters[CharacterStorageKey(name)] = nil
    end
    if previous ~= nextValue then
        for _, callback in ipairs(characterVisibilityCallbacks) do
            local ok, err = pcall(callback, characterKey, nextValue)
            if not ok and geterrorhandler then geterrorhandler()(err) end
        end
    end
    return true
end

local REGION_NAMES = {
    [1] = "us",
    [2] = "kr",
    [3] = "eu",
    [4] = "tw",
    [5] = "cn",
}

function ns.GetRegion()
    local data = _G.MarketLensData
    if type(data) == "table" and type(data.Companion) == "table" and type(data.Companion.region) == "string" then
        return data.Companion.region:lower()
    end

    if GetCurrentRegion then
        local region = REGION_NAMES[GetCurrentRegion()]
        if region then
            return region
        end
    end

    local portal = GetCVar and GetCVar("portal") or nil
    if portal and portal ~= "" and portal ~= "public-test" then
        return tostring(portal):lower()
    end

    return nil
end

function ns.GetRealmInfo()
    local realmID = GetRealmID and tonumber(GetRealmID()) or nil
    local realmName = GetRealmName and GetRealmName() or "?"
    return realmID, realmName
end

function ns.RecordCurrentRealm()
    MarketLensDB = type(MarketLensDB) == "table" and MarketLensDB or {}
    -- Vendor purchase prices are static addon data since 1.4.0. Remove the
    -- legacy per-character merchant cache left by older versions.
    MarketLensDB.vendorPurchasePrices = nil
    MarketLensDB.detectedRealms = type(MarketLensDB.detectedRealms) == "table" and MarketLensDB.detectedRealms or {}
    MarketLensDB.realmSources = type(MarketLensDB.realmSources) == "table" and MarketLensDB.realmSources or {}

    local realmID, realmName = ns.GetRealmInfo()
    if realmID and realmID > 0 and realmName and realmName ~= "" then
        MarketLensDB.detectedRealms[realmID] = realmName
    end
end

function ns.CountEntries(tbl)
    if type(tbl) ~= "table" then
        return 0
    end

    local count = 0
    for _ in pairs(tbl) do
        count = count + 1
    end
    return count
end

-- Use explicit separators instead of relying on the WoW client or
-- GetCoinTextureString to group large gold amounts inconsistently.
local THOUSANDS_SEPARATOR = (GetLocale and GetLocale() == "deDE") and "." or ","

local function GroupThousands(value)
    local digits = tostring(math.floor(math.abs(tonumber(value) or 0)))
    local formatted = digits:reverse():gsub("(%d%d%d)", "%1" .. THOUSANDS_SEPARATOR):reverse()
    if formatted:sub(1, 1) == THOUSANDS_SEPARATOR then
        formatted = formatted:sub(2)
    end
    return formatted
end

function ns.FormatNumber(value)
    value = tonumber(value)
    if not value then return "-" end
    local negative = value < 0
    value = math.floor(math.abs(value) + 0.5)
    return (negative and "-" or "") .. GroupThousands(value)
end

-- Formats used by Analytics, Ledger and Sales. The grouping keys of the
-- Analytics time series remain ISO dates; only presentation is localized.
function ns.FormatDate(timestamp, style)
    timestamp = tonumber(timestamp)
    if not timestamp then return "-" end
    local german = GetLocale and GetLocale() == "deDE"
    local formats = german and {
        date = "%d.%m.%Y", datetime = "%d.%m.%Y %H:%M",
        short = "%d.%m.", shorttime = "%d.%m. %H:%M",
    } or {
        date = "%m/%d/%Y", datetime = "%m/%d/%Y %H:%M",
        short = "%m/%d", shorttime = "%m/%d %H:%M",
    }
    return date(formats[style] or formats.date, timestamp)
end

function ns.FormatAge(timestamp)
    timestamp = tonumber(timestamp)
    if not timestamp or timestamp <= 0 then
        return nil
    end

    local age = time() - timestamp
    if age < 0 then
        age = 0
    end

    local L = ns.L
    local minutes = math.floor(age / 60)
    if minutes < 60 then
        return string.format(L.AGE_MINUTES, minutes)
    end

    local hours = math.floor(minutes / 60)
    minutes = minutes % 60
    if hours < 24 then
        if minutes > 0 then
            return string.format(L.AGE_HOURS_MINUTES, hours, minutes)
        end
        return string.format(L.AGE_HOURS, hours)
    end

    local days = math.floor(hours / 24)
    hours = hours % 24
    if hours > 0 then
        return string.format(L.AGE_DAYS_HOURS, days, hours)
    end
    return string.format(L.AGE_DAYS, days)
end

-- WoW's GetCoinTextureString() does not consistently group the gold
-- portion in all clients. Render the familiar native coin icons ourselves,
-- with one locale-aware amount formatter for every MarketLens module.
local GOLD_ICON = "|TInterface\\MoneyFrame\\UI-GoldIcon:12:12:2:0|t"
local SILVER_ICON = "|TInterface\\MoneyFrame\\UI-SilverIcon:12:12:2:0|t"
local COPPER_ICON = "|TInterface\\MoneyFrame\\UI-CopperIcon:12:12:2:0|t"

function ns.FormatMoney(copper)
    copper = tonumber(copper)
    if not copper then return "-" end
    local negative = copper < 0
    copper = math.floor(math.abs(copper) + 0.5)
    local gold = math.floor(copper / 10000)
    local silver = math.floor((copper % 10000) / 100)
    local copperOnly = copper % 100
    local parts = {}
    if gold > 0 then parts[#parts + 1] = GroupThousands(gold) .. GOLD_ICON end
    if silver > 0 then parts[#parts + 1] = tostring(silver) .. SILVER_ICON end
    if copperOnly > 0 or #parts == 0 then
        parts[#parts + 1] = tostring(copperOnly) .. COPPER_ICON
    end
    return (negative and "-" or "") .. table.concat(parts, " ")
end


local api = type(_G.MarketLensAPI) == "table" and _G.MarketLensAPI or {}
_G.MarketLensAPI = api
api.FormatMoney = ns.FormatMoney
api.FormatNumber = ns.FormatNumber
api.FormatAge = ns.FormatAge
api.FormatDate = ns.FormatDate
api.MakeCharacterKey = ns.MakeCharacterKey
api.ResolveCharacterKey = ns.ResolveCharacterKey
api.RegisterCharacter = ns.RegisterCharacter
api.RegisterCharacterKey = ns.RegisterCharacterKey
api.RegisterCurrentCharacter = ns.RegisterCurrentCharacter
api.GetKnownCharacters = ns.GetKnownCharacters
api.IsCharacterExcluded = ns.IsCharacterExcluded
api.IsCurrentCharacterExcluded = ns.IsCurrentCharacterExcluded
api.SetCharacterExcluded = ns.SetCharacterExcluded
api.RegisterCharacterVisibilityListener = ns.RegisterCharacterVisibilityListener

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:SetScript("OnEvent", function()
    ns.RegisterCurrentCharacter()
    ns.RecordCurrentRealm()

    if ns.RefreshDataState then
        ns.RefreshDataState()
    end

    local dataState = ns.GetDataState and ns.GetDataState() or nil
    if dataState and dataState.schema and dataState.schema > ns.SUPPORTED_SCHEMA then
        ns.Print(string.format(ns.L.SCHEMA_UNSUPPORTED, dataState.schema, ns.SUPPORTED_SCHEMA))
    elseif ns.HasUsableData and not ns.HasUsableData() then
        ns.Print(ns.L.NO_LOCAL_DATA)
    end
end)
