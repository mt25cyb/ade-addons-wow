-- MarketLens_Deals 1.7.1 · zhCN 本地化（基准 enUS 1.7.1）
local addonName, ns = ...
ns.ADDON_NAME = addonName

local isZh = GetLocale and GetLocale() == "zhCN"
local isGerman = GetLocale and GetLocale() == "deDE"
local L = isZh and {
    TAB = "Deals",
    TITLE = "Deals",
    DESC = "从当前拍卖行扫描中寻找优惠。可用的 Companion 数据可进一步细化参考值。",
    INFO_TITLE = "Deals",
    INFO_SUBTITLE = "基于 MarketLens 扫描与可选的 Companion 参考数据寻找当前优惠。",
    INFO_SEARCH_LABEL = "筛选",
    INFO_SEARCH_DESC = "市场数据单独刷新。之后可在本地对同一份扫描数据反复应用最低折扣、参考值、名称和筛选条件，无需再次启动拍卖行扫描。",
    INFO_MARKET_LABEL = "市场价值",
    INFO_MARKET_DESC = "最近一次扫描的市场价值始终是基础。有 Companion 数据时，可保守地用智能、24 小时、7 天或 30 天数值细化参考值。",
    INFO_SAVED_LABEL = "已保存搜索",
    INFO_SAVED_DESC = "保存常用的筛选组合，之后只需几次点击即可再次使用。",
    INFO_NOTE_LABEL = "重要",
    INFO_NOTE_DESC = "低价是市场信号，但不保证能转售获利。MarketLens 会在每条优惠上直接标明清淡市场和可疑的最低价档。",
    THRESHOLD = "至少低于市场 %d%%",
    SEARCH = "应用筛选",
    SEARCH_HINT = "按名称筛选",
    FILTER = "筛选",
    CATEGORY = "分类",
    ALL_CATEGORIES = "所有分类",
    RARITY = "品质",
    CURRENT_EXPANSION = "仅限当前资料片",
    RESET_FILTERS = "重置筛选",
    READY = "刷新市场数据，或筛选现有扫描。",
    NO_MARKET_DATA = "没有当前扫描数据。请先刷新市场数据。",
    SEARCHING = "正在应用筛选 · 已检查 %s 个市场",
    FOUND = "找到 %d 条优惠",
    LIVE_VERIFYING = "找到 %d 条优惠 · 实时检查 %d/%d",
    LIVE_VERIFIED = "%d 条优惠 · 已实时检查",
    LIVE_CHECKED = "已实时检查",
    LIVE_CHECKED_AGO = "%s 前",
    EMPTY = "未找到符合条件的优惠。",
    ITEM = "物品",
    CURRENT = "当前",
    REFERENCE = "市场价值",
    DIFFERENCE = "低于市场",
    PROFIT = "利润/件",
    ROI = "投资回报率",
    ROI_DESC = "扣除 5% 拍卖行手续费后的预估利润相对购买价格的比例。100% 投资回报率表示利润等于投入的购买价格。",
    DIFFERENCE_DESC = "当前一口价低于参考市场价值的幅度。50% 表示购买价格是市场价值的一半。",
    DEPTH = "市场深度",
    DEPTH_DESC = "最低价数量 / 总数量。1 / 4 表示 1 件处于最低价格档，总共找到 4 件。! 表示离群值或清淡市场。",
    WHY = "为什么显示这条？",
    LOCAL_SCAN = "最近扫描",
    LOCAL_REFERENCE = "最近扫描市场价值",
    COMPANION_REFERENCE = "Companion 参考值",
    FINAL_REFERENCE = "使用的参考值",
    PROFIT_AFTER_CUT = "扣除 5% 手续费后的利润/件",
    MARKET_DEPTH = "市场深度",
    CHEAPEST_LEVEL = "%s / %s 件处于最低价",
    PRICE_LEVELS = "%s 个价格档",
    NEXT_PRICE = "下一价格档：%s",
    PRICE_GAP = "与下一价格档的差距：%.1f%%",
    OUTLIER_WARNING = "可疑的最低价档",
    THIN_WARNING = "清淡市场 - 请谨慎看待参考值",
    OPEN = "在拍卖行打开",
    ACTIVE_FILTERS = "已启用：%s",
    SAVED_SEARCHES = "已保存搜索",
    SELECT = "选择",
    MARKET_DEVIATION = "市场偏离",
    MARKET_VALUE_LABEL = "市场价值",
    CURRENT_BUYOUT = "最低一口价",
    SAVE_SEARCH = "保存当前搜索",
    SAVE_SEARCH_TEXT = "此搜索的名称：",
    SAVE = "保存",
    DELETE_SAVED = "删除搜索",
    NO_SAVED = "尚无已保存搜索",
    ALL_RARITIES = "所有品质",
    NAME_FILTER = "名称：%s",
    UPDATE_SCAN = "刷新市场数据",
    SCAN_RUNNING = "正在读取市场数据 · %s/%s 个拍卖",
    SCAN_FINALIZING = "正在准备市场数据 · %s 个市场",
    SCAN_WAITING = "正在向拍卖行请求市场数据 …",
    SCAN_NONE = "市场数据：此服务器尚无扫描",
    SCAN_STATUS = "市场数据：%s 前 · %s 个市场",
    SCAN_COOLDOWN = "%s 后刷新",
    SCAN_UPDATED = "市场数据已刷新 - 现在可以应用筛选。",
    ITEM_LOADING = "物品 #%d（加载中 …）",
    PRICE_LEVELS_MORE = "%s+ 个价格档",
    FILTER_PANEL_TITLE = "Deals - 筛选",
} or isGerman and {
    TAB = "Deals",
    TITLE = "Deals",
    DESC = "Finde Angebote aus dem aktuellen Auktionshausscan. Companion-Daten können die Referenz zusätzlich verfeinern.",
    INFO_TITLE = "Deals",
    INFO_SUBTITLE = "Findet aktuelle Angebote auf Basis des MarketLens-Scans und optional ergänzender Companion-Werte.",
    INFO_SEARCH_LABEL = "Filtern",
    INFO_SEARCH_DESC = "Marktdaten werden separat aktualisiert. Mindestabweichung, Referenz, Name und Filter werden danach beliebig oft lokal auf denselben Scandaten angewendet - ohne neuen Auktionshausscan.",
    INFO_MARKET_LABEL = "Marktwert",
    INFO_MARKET_DESC = "Der Marktwert aus dem letzten Scan ist immer die Basis. Wenn Companion-Daten vorhanden sind, können Smart-, 24-Stunden-, 7-Tage- oder 30-Tage-Werte die Referenz konservativ verfeinern.",
    INFO_SAVED_LABEL = "Gespeicherte Suchen",
    INFO_SAVED_DESC = "Häufig verwendete Filterkombinationen kannst du speichern und später mit wenigen Klicks erneut verwenden.",
    INFO_NOTE_LABEL = "Wichtig",
    INFO_NOTE_DESC = "Ein niedriger Preis ist ein Marktsignal, aber keine Verkaufsgarantie. MarketLens kennzeichnet dünne Märkte und auffällige günstigste Preisstufen direkt am Deal.",
    THRESHOLD = "Mindestens %d%% unter Markt",
    SEARCH = "Filter anwenden",
    SEARCH_HINT = "Name filtern",
    FILTER = "Filter",
    CATEGORY = "Kategorie",
    ALL_CATEGORIES = "Alle Kategorien",
    RARITY = "Seltenheit",
    CURRENT_EXPANSION = "Nur aktuelle Erweiterung",
    RESET_FILTERS = "Filter zurücksetzen",
    READY = "Marktdaten aktualisieren oder vorhandenen Scan filtern.",
    NO_MARKET_DATA = "Keine aktuellen Scandaten vorhanden. Marktdaten zuerst aktualisieren.",
    SEARCHING = "Filter werden angewendet · %s Märkte geprüft",
    FOUND = "%d Deals gefunden",
    LIVE_VERIFYING = "%d Deals gefunden · Live-Prüfung %d/%d",
    LIVE_VERIFIED = "%d Deals · live geprüft",
    LIVE_CHECKED = "Live geprüft",
    LIVE_CHECKED_AGO = "vor %s",
    EMPTY = "Keine passenden Deals gefunden.",
    ITEM = "Item",
    CURRENT = "Aktuell",
    REFERENCE = "Marktwert",
    DIFFERENCE = "Unter Markt",
    PROFIT = "Profit/Stk.",
    ROI = "ROI",
    ROI_DESC = "Geschätzter Gewinn nach 5% Auktionshausgebühr im Verhältnis zum Kaufpreis. 100% ROI bedeutet: Der Gewinn entspricht noch einmal dem eingesetzten Kaufpreis.",
    DIFFERENCE_DESC = "Wie viel günstiger der aktuelle Sofortkauf gegenüber dem verwendeten Marktwert ist. 50% bedeutet: Der Kaufpreis liegt bei der Hälfte des Marktwerts.",
    DEPTH = "Markttiefe",
    DEPTH_DESC = "Günstigste Menge / Gesamtmenge. 1 / 4 bedeutet: 1 Stück liegt auf der günstigsten Preisstufe, insgesamt wurden 4 Stück gefunden. ! markiert einen Ausreißer oder einen dünnen Markt.",
    WHY = "Warum wird das angezeigt?",
    LOCAL_SCAN = "Letzter Scan",
    LOCAL_REFERENCE = "Marktwert letzter Scan",
    COMPANION_REFERENCE = "Companion-Referenz",
    FINAL_REFERENCE = "Verwendete Referenz",
    PROFIT_AFTER_CUT = "Profit/Stk. nach 5% AH-Gebühr",
    MARKET_DEPTH = "Markttiefe",
    CHEAPEST_LEVEL = "%s von %s Stück zum günstigsten Preis",
    PRICE_LEVELS = "%s Preisstufen",
    NEXT_PRICE = "Nächste Preisstufe: %s",
    PRICE_GAP = "Preislücke zur nächsten Stufe: %.1f%%",
    OUTLIER_WARNING = "Auffällige günstigste Preisstufe",
    THIN_WARNING = "Dünner Markt - Referenz mit Vorsicht bewerten",
    OPEN = "Im Auktionshaus öffnen",
    ACTIVE_FILTERS = "Aktiv: %s",
    SAVED_SEARCHES = "Gespeicherte Suchen",
    SELECT = "Auswählen",
    MARKET_DEVIATION = "Marktabweichung",
    MARKET_VALUE_LABEL = "Marktwert",
    CURRENT_BUYOUT = "Min. Sofortkauf",
    SAVE_SEARCH = "Aktuelle Suche speichern",
    SAVE_SEARCH_TEXT = "Name für diese Suche:",
    SAVE = "Speichern",
    DELETE_SAVED = "Suche löschen",
    NO_SAVED = "Noch keine gespeicherten Suchen",
    ALL_RARITIES = "Alle Seltenheiten",
    NAME_FILTER = "Name: %s",
    UPDATE_SCAN = "Marktdaten aktualisieren",
    SCAN_RUNNING = "Marktdaten werden gelesen · %s/%s Auktionen",
    SCAN_FINALIZING = "Marktdaten werden aufbereitet · %s Märkte",
    SCAN_WAITING = "Marktdaten werden vom Auktionshaus angefordert …",
    SCAN_NONE = "Marktdaten: noch kein Scan für diesen Realm",
    SCAN_STATUS = "Marktdaten: %s alt · %s Märkte",
    SCAN_COOLDOWN = "Aktualisieren in %s",
    SCAN_UPDATED = "Marktdaten aktualisiert - Filter können jetzt angewendet werden.",
    ITEM_LOADING = "Item #%d (lädt …)",
    PRICE_LEVELS_MORE = "%s+ Preisstufen",
    FILTER_PANEL_TITLE = "Deals - Filter",
} or {
    TAB = "Deals",
    TITLE = "Deals",
    DESC = "Find offers from the current Auction House scan. Companion data can refine the reference when available.",
    INFO_TITLE = "Deals",
    INFO_SUBTITLE = "Find current offers using the MarketLens scan and optional Companion reference data.",
    INFO_SEARCH_LABEL = "Filtering",
    INFO_SEARCH_DESC = "Market data is refreshed separately. Minimum discount, reference, name and filters are then applied locally to the same scan as often as needed without starting another Auction House scan.",
    INFO_MARKET_LABEL = "Market value",
    INFO_MARKET_DESC = "The market value from the latest scan is always the basis. When Companion data is available, Smart, 24-hour, 7-day or 30-day values can conservatively refine that reference.",
    INFO_SAVED_LABEL = "Saved searches",
    INFO_SAVED_DESC = "Save frequently used filter combinations and run them again later with only a few clicks.",
    INFO_NOTE_LABEL = "Important",
    INFO_NOTE_DESC = "A low price is a market signal, not a guaranteed resale. MarketLens flags thin markets and suspicious cheapest price levels directly on each deal.",
    THRESHOLD = "At least %d%% below market",
    SEARCH = "Apply filters",
    SEARCH_HINT = "Filter by name",
    FILTER = "Filter",
    CATEGORY = "Category",
    ALL_CATEGORIES = "All categories",
    RARITY = "Rarity",
    CURRENT_EXPANSION = "Current expansion only",
    RESET_FILTERS = "Reset filters",
    READY = "Refresh market data or filter the existing scan.",
    NO_MARKET_DATA = "No current scan data available. Refresh market data first.",
    SEARCHING = "Applying filters · %s markets checked",
    FOUND = "%d deals found",
    LIVE_VERIFYING = "%d deals found · live check %d/%d",
    LIVE_VERIFIED = "%d deals · live checked",
    LIVE_CHECKED = "Live checked",
    LIVE_CHECKED_AGO = "%s ago",
    EMPTY = "No matching deals found.",
    ITEM = "Item",
    CURRENT = "Current",
    REFERENCE = "Market value",
    DIFFERENCE = "Below market",
    PROFIT = "Profit/unit",
    ROI = "ROI",
    ROI_DESC = "Estimated profit after the 5% Auction House cut relative to the purchase price. 100% ROI means the profit equals the purchase price invested.",
    DIFFERENCE_DESC = "How far the current buyout is below the reference market value. 50% means the purchase price is half of the market value.",
    DEPTH = "Market depth",
    DEPTH_DESC = "Cheapest quantity / total quantity. 1 / 4 means 1 unit is listed at the cheapest price level and 4 units were found in total. ! marks an outlier or a thin market.",
    WHY = "Why is this shown?",
    LOCAL_SCAN = "Latest scan",
    LOCAL_REFERENCE = "Latest scan market value",
    COMPANION_REFERENCE = "Companion reference",
    FINAL_REFERENCE = "Reference used",
    PROFIT_AFTER_CUT = "Profit/unit after 5% AH cut",
    MARKET_DEPTH = "Market depth",
    CHEAPEST_LEVEL = "%s of %s units at the cheapest price",
    PRICE_LEVELS = "%s price levels",
    NEXT_PRICE = "Next price level: %s",
    PRICE_GAP = "Gap to next price level: %.1f%%",
    OUTLIER_WARNING = "Suspicious cheapest price level",
    THIN_WARNING = "Thin market - treat the reference with caution",
    OPEN = "Open in Auction House",
    ACTIVE_FILTERS = "Active: %s",
    SAVED_SEARCHES = "Saved searches",
    SELECT = "Select",
    MARKET_DEVIATION = "Market deviation",
    MARKET_VALUE_LABEL = "Market value",
    CURRENT_BUYOUT = "Min. buyout",
    SAVE_SEARCH = "Save current search",
    SAVE_SEARCH_TEXT = "Name for this search:",
    SAVE = "Save",
    DELETE_SAVED = "Delete search",
    NO_SAVED = "No saved searches yet",
    ALL_RARITIES = "All rarities",
    NAME_FILTER = "Name: %s",
    UPDATE_SCAN = "Refresh market data",
    SCAN_RUNNING = "Reading market data · %s/%s auctions",
    SCAN_FINALIZING = "Preparing market data · %s markets",
    SCAN_WAITING = "Requesting market data from the Auction House …",
    SCAN_NONE = "Market data: no scan for this realm yet",
    SCAN_STATUS = "Market data: %s old · %s markets",
    SCAN_COOLDOWN = "Refresh in %s",
    SCAN_UPDATED = "Market data refreshed - filters can now be applied.",
    ITEM_LOADING = "Item #%d (loading …)",
    PRICE_LEVELS_MORE = "%s+ price levels",
    FILTER_PANEL_TITLE = "Deals - Filters",
}

local frame, toolbarFrame, resultsFrame, contentThemeOverlay, toolbarThemeOverlay, resultsThemeOverlay
local toolbarTitle
local savedDropdownLabel, filterDropdownLabel, thresholdDropdownLabel, marketValueDropdownLabel
local scrollTrack, scrollThumb, scrollThumbTexture
local thresholdDropdown, marketValueDropdown, filterDropdown, savedDropdown, saveSearchButton, deleteSearchButton, searchButton, updateScanButton, searchBox, searchHint, statusText, filterSummaryText, scanStatusText
local titleText, descriptionText, infoButton, scrollFrame, scrollChild
local rows, skinFontStrings = {}, {}
local deals = {}
local threshold = 20
local dealsMarketValueType = "scan"
local selectedClassID
local selectedSubClassID
local currentExpansionOnly = false
local qualityMask
local lastQuery = ""
local hasSearched = false
local registered = false
local activeSearchToken
local searchSerial = 0
local liveVerifySerial = 0
local liveVerifyRunning = false
local liveVerifyCompleted = 0
local liveVerifyTotal = 0
local itemMetaCache = {}
local requestedItemData = {}
local itemDataQueue = {}
local itemDataQueueHead = 1
local itemDataPumpScheduled = false
local waitingForMetadata = false
local metadataRefilterScheduled = false
local lastMetadataEventAt = 0
local scanTicker
local offset = 0
local ROW_HEIGHT = 36
local FILTER_PANEL_WIDTH = 322
local SCROLLBAR_GUTTER = 14
local euiSkin
local euiLooksHooked = false
local selectedSavedSearchName
local applyingSavedSearch = false
local StartSearch
local StartLiveVerification
local RefreshRows
local SetupSavedSearchMenu
local UpdateFilterSummary
local SetSavedDropdownText
local UpdateSavedSearchActions

local DEAL_MARKET_VALUE_TYPES = { "scan", "smart", "24h", "7d", "30d" }
local VALID_DEAL_MARKET_VALUE_TYPES = { scan = true, smart = true, ["24h"] = true, ["7d"] = true, ["30d"] = true }
local QUALITY_ORDER = { 0, 1, 2, 3, 4, 5, 6, 7 }
local AH_CATEGORY_CLASS_ORDER = {
    2,  -- Weapon
    4,  -- Armor
    1,  -- Container
    3,  -- Gem
    8,  -- Item Enhancement
    0,  -- Consumable
    16, -- Glyph
    7,  -- Tradegoods / Reagents in the modern AH
    9,  -- Recipe
    19, -- Profession
    20, -- Housing (Midnight)
    17, -- Battle Pets
    12, -- Quest
    15, -- Miscellaneous
    18, -- WoW Token
}

local function IsUsableCategoryName(name)
    name = tostring(name or "")
    if name == "" then return false end
    local lowered = strlower and strlower(name) or string.lower(name)
    if lowered:find("obsolete", 1, true) then return false end
    if lowered:find("überflüssig", 1, true) then return false end
    if lowered:find("unused", 1, true) then return false end
    return true
end

local QUALITY_LABELS = isZh and {
    [0] = "劣质", [1] = "普通", [2] = "优良", [3] = "稀有",
    [4] = "史诗", [5] = "传说", [6] = "神器", [7] = "传家宝",
} or isGerman and {
    [0] = "Schlecht", [1] = "Gewöhnlich", [2] = "Ungewöhnlich", [3] = "Selten",
    [4] = "Episch", [5] = "Legendär", [6] = "Artefakt", [7] = "Erbstück",
} or {
    [0] = "Poor", [1] = "Common", [2] = "Uncommon", [3] = "Rare",
    [4] = "Epic", [5] = "Legendary", [6] = "Artifact", [7] = "Heirloom",
}

local FALLBACK_THEME = {
    id = "blizzard",
    contentOverlay = { 0, 0, 0, 0 },
    insetOverlay = { 0, 0, 0, 0 },
    row = { 1, 1, 1, 0.02 },
}

local function API()
    return type(_G.MarketLensAPI) == "table" and _G.MarketLensAPI or nil
end

local function NormalizeDealsMarketValueType(value)
    value = tostring(value or ""):lower()
    if VALID_DEAL_MARKET_VALUE_TYPES[value] then return value end
    return "scan"
end

local function GetAvailableDealsMarketValueTypes()
    local result = { "scan" }
    local seen = { scan = true }
    local api = API()
    if api and type(api.GetAvailableMarketValueTypes) == "function" then
        local available = api.GetAvailableMarketValueTypes()
        if type(available) == "table" then
            for _, option in ipairs(available) do
                option = tostring(option or ""):lower()
                if VALID_DEAL_MARKET_VALUE_TYPES[option] and not seen[option] then
                    seen[option] = true
                    result[#result + 1] = option
                end
            end
        end
    end
    return result
end

local function ResolveDealsMarketValueType(value)
    value = NormalizeDealsMarketValueType(value)
    local available = GetAvailableDealsMarketValueTypes()
    for _, option in ipairs(available) do
        if option == value then return value end
    end
    for _, preferred in ipairs(DEAL_MARKET_VALUE_TYPES) do
        for _, option in ipairs(available) do
            if option == preferred then return option end
        end
    end
    return nil
end

local function GetDealsMarketValueTypeLabel(value)
    value = NormalizeDealsMarketValueType(value)
    if value == "scan" then return L.LOCAL_SCAN end
    local labels = isZh and {
    smart = "智能",
    ["24h"] = "24 小时",
    ["7d"] = "7 天",
    ["30d"] = "30 天",
} or isGerman and {
        smart = "Smart",
        ["24h"] = "24 Std.",
        ["7d"] = "7 Tage",
        ["30d"] = "30 Tage",
    } or {
        smart = "Smart",
        ["24h"] = "24 h",
        ["7d"] = "7 days",
        ["30d"] = "30 days",
    }
    return labels[value] or L.LOCAL_SCAN
end

local function SetMarketValueDropdownText()
    if not marketValueDropdown then return end
    dealsMarketValueType = ResolveDealsMarketValueType(dealsMarketValueType)
    local visible = dealsMarketValueType ~= nil
    marketValueDropdown:SetShown(visible)
    if not visible then return end

    local text = GetDealsMarketValueTypeLabel(dealsMarketValueType)
    if type(marketValueDropdown.SetDefaultText) == "function" then marketValueDropdown:SetDefaultText(text) end
    if type(marketValueDropdown.SetText) == "function" then marketValueDropdown:SetText(text) end
end

local function EnsureDB()
    MarketLensDealsDB = type(MarketLensDealsDB) == "table" and MarketLensDealsDB or {}
    threshold = tonumber(MarketLensDealsDB.threshold) or threshold
    dealsMarketValueType = ResolveDealsMarketValueType(MarketLensDealsDB.marketValueType)
    selectedClassID = tonumber(MarketLensDealsDB.classID)
    selectedSubClassID = tonumber(MarketLensDealsDB.subClassID)
    currentExpansionOnly = MarketLensDealsDB.currentExpansionOnly == true
    qualityMask = type(MarketLensDealsDB.qualityMask) == "table" and MarketLensDealsDB.qualityMask or nil
    lastQuery = type(MarketLensDealsDB.query) == "string" and MarketLensDealsDB.query or ""
    MarketLensDealsDB.savedSearches = type(MarketLensDealsDB.savedSearches) == "table" and MarketLensDealsDB.savedSearches or {}
    selectedSavedSearchName = type(MarketLensDealsDB.selectedSavedSearch) == "string" and MarketLensDealsDB.selectedSavedSearch or nil
end

local function SaveDB()
    MarketLensDealsDB = type(MarketLensDealsDB) == "table" and MarketLensDealsDB or {}
    MarketLensDealsDB.threshold = threshold
    if dealsMarketValueType then MarketLensDealsDB.marketValueType = NormalizeDealsMarketValueType(dealsMarketValueType) end
    MarketLensDealsDB.classID = selectedClassID
    MarketLensDealsDB.subClassID = selectedSubClassID
    MarketLensDealsDB.currentExpansionOnly = currentExpansionOnly == true
    MarketLensDealsDB.qualityMask = qualityMask
    MarketLensDealsDB.query = lastQuery
    MarketLensDealsDB.savedSearches = type(MarketLensDealsDB.savedSearches) == "table" and MarketLensDealsDB.savedSearches or {}
    MarketLensDealsDB.selectedSavedSearch = selectedSavedSearchName
end

local function Money(value)
    local api = API()
    return api and api.FormatMoney and api.FormatMoney(value) or tostring(value or "-")
end

local function FormatNumber(value)
    value = tonumber(value) or 0
    return BreakUpLargeNumbers and BreakUpLargeNumbers(value) or tostring(value)
end

local GOLD_ICON = "|TInterface\\MoneyFrame\\UI-GoldIcon:12:12:2:0|t"
local SILVER_ICON = "|TInterface\\MoneyFrame\\UI-SilverIcon:12:12:2:0|t"
local COPPER_ICON = "|TInterface\\MoneyFrame\\UI-CopperIcon:12:12:2:0|t"

local function CompactMoney(copper)
    copper = tonumber(copper)
    if not copper then return "-" end
    local negative = copper < 0
    copper = math.abs(copper)
    local prefix = negative and "-" or ""
    local gold = copper / 10000
    if gold >= 1000000 then return prefix .. string.format("%.1fM", gold / 1000000) .. " " .. GOLD_ICON end
    if gold >= 1000 then return prefix .. string.format("%.1fk", gold / 1000) .. " " .. GOLD_ICON end
    if gold >= 100 then return prefix .. FormatNumber(math.floor(gold + 0.5)) .. " " .. GOLD_ICON end
    if gold >= 1 then
        if gold >= 10 then return prefix .. string.format("%.0f", gold) .. " " .. GOLD_ICON end
        return prefix .. string.format("%.1f", gold) .. " " .. GOLD_ICON
    end
    local silver = copper / 100
    if silver >= 1 then return prefix .. string.format("%.0f", silver) .. " " .. SILVER_ICON end
    return prefix .. tostring(math.floor(copper + 0.5)) .. " " .. COPPER_ICON
end

local function CompactPercent(value)
    value = tonumber(value) or 0
    local abs = math.abs(value)
    if abs >= 1000000 then return string.format("%.1fM%%", value / 1000000) end
    if abs >= 1000 then return string.format("%.1fk%%", value / 1000) end
    return string.format("%.1f%%", value)
end

local function FormatDuration(seconds)
    seconds = math.max(0, math.floor(tonumber(seconds) or 0))
    if seconds >= 3600 then return string.format("%dh %02dm", math.floor(seconds / 3600), math.floor((seconds % 3600) / 60)) end
    if seconds >= 60 then return string.format("%dm %02ds", math.floor(seconds / 60), seconds % 60) end
    return string.format("%ds", seconds)
end

local function NormalizeText(value)
    value = tostring(value or "")
    return strlower and strlower(value) or string.lower(value)
end

local function GetTheme()
    local api = API()
    if api and type(api.GetUITheme) == "function" then
        local theme = api.GetUITheme()
        if type(theme) == "table" then return theme end
    end
    return FALLBACK_THEME
end

local function SetTextureColor(texture, color)
    if not texture or type(color) ~= "table" then return end
    texture:SetColorTexture(color[1] or 1, color[2] or 1, color[3] or 1, color[4] == nil and 1 or color[4])
end

local function IsEllesmereSkinEnabled()
    if not euiSkin then return false end
    local api = _G.MarketLensAPI
    return type(api) == "table" and type(api.IsEllesmereSkinActive) == "function"
        and api.IsEllesmereSkinActive() == true
end

local function GetCurrentExpansionID()
    if type(GetExpansionLevel) == "function" then
        local ok, value = pcall(GetExpansionLevel)
        if ok and tonumber(value) then return tonumber(value) end
    end
    return tonumber(_G.LE_EXPANSION_LEVEL_CURRENT)
end

local function ApplyToolbarHeaderLayout()
    if not toolbarFrame or not toolbarTitle then return end
    toolbarTitle:ClearAllPoints()
    local nativeTitle = toolbarFrame.TitleContainer and toolbarFrame.TitleContainer.TitleText or nil
    if IsEllesmereSkinEnabled() then
        if nativeTitle then nativeTitle:SetText("") end
        toolbarTitle:Show()
        toolbarTitle:SetPoint("TOP", toolbarFrame, "TOP", 0, -7)
        toolbarTitle:SetWidth(FILTER_PANEL_WIDTH - 20)
        toolbarTitle:SetJustifyH("CENTER")
    else
        if nativeTitle then
            nativeTitle:SetText(L.FILTER_PANEL_TITLE)
            toolbarTitle:Hide()
        else
            toolbarTitle:Show()
            toolbarTitle:SetPoint("TOP", toolbarFrame, "TOP", 0, -6)
            toolbarTitle:SetWidth(FILTER_PANEL_WIDTH - 42)
            toolbarTitle:SetJustifyH("CENTER")
        end
    end
end

local function ApplyTheme()
    local theme = GetTheme()
    local nativeEUI = IsEllesmereSkinEnabled()
    local ellesmere = theme.id == "ellesmere"

    if contentThemeOverlay then
        SetTextureColor(contentThemeOverlay, theme.contentOverlay or FALLBACK_THEME.contentOverlay)
        contentThemeOverlay:SetShown(ellesmere and not nativeEUI)
    end
    if toolbarThemeOverlay then
        SetTextureColor(toolbarThemeOverlay, theme.contentOverlay or FALLBACK_THEME.contentOverlay)
        toolbarThemeOverlay:SetShown(false)
    end
    if resultsThemeOverlay then
        SetTextureColor(resultsThemeOverlay, theme.insetOverlay or FALLBACK_THEME.insetOverlay)
        resultsThemeOverlay:SetShown(ellesmere and not nativeEUI)
    end
    for _, row in ipairs(rows) do
        if row.bg then SetTextureColor(row.bg, theme.row or FALLBACK_THEME.row) end
    end
end

local function ApplyEllesmereSkin(S)
    if S then euiSkin = S end
    if not IsEllesmereSkinEnabled() then
        ApplyTheme()
        return
    end

    if frame and type(euiSkin.Shell) == "function" then
        euiSkin.Shell(frame, { noBorder = true, noTopBar = true })
    end
    if toolbarFrame and type(euiSkin.Shell) == "function" then euiSkin.Shell(toolbarFrame) end
    if resultsFrame then
        if type(euiSkin.Inset) == "function" then euiSkin.Inset(resultsFrame) end
        if type(euiSkin.Panel) == "function" then euiSkin.Panel(resultsFrame, { inset = true }) end
    end
    ApplyToolbarHeaderLayout()
    if thresholdDropdown and type(euiSkin.Dropdown) == "function" then euiSkin.Dropdown(thresholdDropdown) end
    if marketValueDropdown and type(euiSkin.Dropdown) == "function" then euiSkin.Dropdown(marketValueDropdown) end
    if filterDropdown and type(euiSkin.Dropdown) == "function" then euiSkin.Dropdown(filterDropdown) end
    if savedDropdown and type(euiSkin.Dropdown) == "function" then euiSkin.Dropdown(savedDropdown) end
    if searchButton and type(euiSkin.Button) == "function" then euiSkin.Button(searchButton) end
    if updateScanButton and type(euiSkin.Button) == "function" then euiSkin.Button(updateScanButton) end
    if saveSearchButton and type(euiSkin.Button) == "function" then euiSkin.Button(saveSearchButton) end
    if deleteSearchButton and type(euiSkin.Button) == "function" then euiSkin.Button(deleteSearchButton) end
    if searchBox and type(euiSkin.EditBox) == "function" then euiSkin.EditBox(searchBox) end
    if type(euiSkin.Font) == "function" then
        for _, fontString in ipairs(skinFontStrings) do euiSkin.Font(fontString) end
    end
    if type(euiSkin.SquareIcon) == "function" then
        for _, row in ipairs(rows) do if row.icon then euiSkin.SquareIcon(row.icon) end end
    end

    if not euiLooksHooked and type(euiSkin.OnLooksChanged) == "function" then
        euiLooksHooked = true
        euiSkin.OnLooksChanged(function()
            ApplyTheme()
        end)
    end
    ApplyTheme()
end

local function GetScannerAPI()
    return type(_G.MarketLensScannerAPI) == "table" and _G.MarketLensScannerAPI or nil
end

local function IsExactSnapshotKey(key)
    return type(key) == "string" and key:match("^ah:%d+:%-?%d+:%-?%d+$") ~= nil
end

local function ParseSnapshotItemID(key, raw)
    local rawID = type(raw) == "table" and tonumber(raw.itemID) or nil
    if rawID and rawID > 0 then return math.floor(rawID) end
    if type(key) == "number" then return key > 0 and math.floor(key) or nil end
    if type(key) ~= "string" then return nil end
    local itemID = tonumber(key:match("^ah:(%d+):") or key:match("^(%d+)"))
    return itemID and itemID > 0 and math.floor(itemID) or nil
end

local function GetReference(raw, itemID, snapshotKey, requestedType)
    requestedType = ResolveDealsMarketValueType(requestedType or dealsMarketValueType)
    if not requestedType or type(raw) ~= "table" then return nil end

    local scanReference = tonumber(raw.marketValue)
    if not scanReference or scanReference <= 0 then return nil end

    local companionReference
    if requestedType ~= "scan" then
        local api = API()
        if api and type(api.GetCompanionMarketReference) == "function" then
            local exact = IsExactSnapshotKey(snapshotKey)
            local exactKey = raw.companionExactKey
            -- Equipment must never fall back to base-item Companion data. If the
            -- Scanner could not resolve one unambiguous canonical key, the Deal
            -- remains scan-only.
            if not exact or (type(exactKey) == "string" and exactKey ~= "") then
                local ok, value = pcall(api.GetCompanionMarketReference, itemID, exactKey, requestedType, exact)
                value = ok and tonumber(value) or nil
                if value and value > 0 then companionReference = value end
            end
        end
    end

    local reference = scanReference
    if companionReference then reference = math.min(scanReference, companionReference) end
    return reference, scanReference, companionReference
end

local function PumpItemDataQueue()
    if itemDataPumpScheduled then return end
    itemDataPumpScheduled = true

    local function Step()
        itemDataPumpScheduled = false
        if not C_Item or type(C_Item.RequestLoadItemDataByID) ~= "function" then
            wipe(itemDataQueue)
            itemDataQueueHead = 1
            return
        end

        local sent = 0
        while itemDataQueueHead <= #itemDataQueue and sent < 12 do
            local itemID = itemDataQueue[itemDataQueueHead]
            itemDataQueueHead = itemDataQueueHead + 1
            if itemID and requestedItemData[itemID] then
                pcall(C_Item.RequestLoadItemDataByID, itemID)
                sent = sent + 1
            end
        end

        if itemDataQueueHead > #itemDataQueue then
            wipe(itemDataQueue)
            itemDataQueueHead = 1
        elseif C_Timer and type(C_Timer.After) == "function" then
            itemDataPumpScheduled = true
            C_Timer.After(0, function()
                itemDataPumpScheduled = false
                PumpItemDataQueue()
            end)
        end
    end

    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0, Step)
    else
        Step()
    end
end

local function RequestItemData(itemID)
    itemID = tonumber(itemID)
    if not itemID or itemID <= 0 or requestedItemData[itemID] then return end
    requestedItemData[itemID] = true
    itemDataQueue[#itemDataQueue + 1] = itemID
    PumpItemDataQueue()
end

local function ResetPendingItemDataQueue()
    for index = itemDataQueueHead, #itemDataQueue do
        local itemID = itemDataQueue[index]
        if itemID then requestedItemData[itemID] = nil end
    end
    wipe(itemDataQueue)
    itemDataQueueHead = 1
end

local function GetItemMeta(itemID, raw, requestMissing)
    itemID = tonumber(itemID)
    if not itemID then return {} end
    local meta = itemMetaCache[itemID]
    if not meta then
        meta = {}
        itemMetaCache[itemID] = meta
    end

    if type(raw) == "table" then
        if not meta.name and type(raw.name) == "string" and raw.name ~= "" then meta.name = raw.name end
        meta.icon = meta.icon or tonumber(raw.icon)
        if meta.quality == nil then meta.quality = tonumber(raw.quality) end
        if meta.classID == nil then meta.classID = tonumber(raw.classID) end
        if meta.subClassID == nil then meta.subClassID = tonumber(raw.subClassID) end
        if meta.expacID == nil then meta.expacID = tonumber(raw.expacID) end
    end

    if (meta.classID == nil or meta.subClassID == nil or meta.icon == nil) and C_Item and type(C_Item.GetItemInfoInstant) == "function" then
        local ok, _, _, _, equipLoc, icon, classID, subClassID = pcall(C_Item.GetItemInfoInstant, itemID)
        if ok then
            meta.icon = meta.icon or tonumber(icon)
            meta.classID = meta.classID or tonumber(classID)
            meta.subClassID = meta.subClassID or tonumber(subClassID)
        end
    end

    if not meta.fullChecked and C_Item and type(C_Item.GetItemInfo) == "function" then
        local name, _, quality, _, _, _, _, _, _, icon, _, classID, subClassID, _, expacID = C_Item.GetItemInfo(itemID)
        if name then
            meta.name = name
            meta.quality = tonumber(quality) or meta.quality
            meta.icon = tonumber(icon) or meta.icon
            meta.classID = tonumber(classID) or meta.classID
            meta.subClassID = tonumber(subClassID) or meta.subClassID
            meta.expacID = tonumber(expacID) or meta.expacID
            meta.fullChecked = true
        end
    end

    if requestMissing and (not meta.name or meta.quality == nil or meta.expacID == nil) then RequestItemData(itemID) end
    return meta
end

local function IsQualityAllowed(quality)
    if type(qualityMask) ~= "table" then return true end
    if quality == nil then return nil end
    return qualityMask[quality] == true
end

local function PassesFilters(itemID, raw)
    local needsName = NormalizeText(lastQuery) ~= ""
    local needsQuality = type(qualityMask) == "table"
    local needsExpansion = currentExpansionOnly == true
    local needsFull = needsName or needsQuality or needsExpansion
    local meta = GetItemMeta(itemID, raw, needsFull)

    if selectedClassID then
        if meta.classID == nil then return false, true end
        if meta.classID ~= selectedClassID then return false, false end
    end
    if selectedSubClassID then
        if meta.subClassID == nil then return false, true end
        if meta.subClassID ~= selectedSubClassID then return false, false end
    end

    local qualityAllowed = IsQualityAllowed(meta.quality)
    if qualityAllowed == nil then return false, true end
    if qualityAllowed == false then return false, false end

    if currentExpansionOnly then
        local currentExpansionID = GetCurrentExpansionID()
        if meta.expacID == nil then return false, true end
        if not currentExpansionID or meta.expacID ~= currentExpansionID then return false, false end
    end

    local query = NormalizeText(lastQuery)
    if query ~= "" then
        if not meta.name then return false, true end
        if not NormalizeText(meta.name):find(query, 1, true) then return false, false end
    end
    return true, false, meta
end

local function CopyAuctionItemKey(itemKey)
    if type(itemKey) ~= "table" then return nil end
    local itemID = tonumber(itemKey.itemID)
    if not itemID or itemID <= 0 then return nil end
    return {
        itemID = math.floor(itemID),
        itemLevel = math.max(0, math.floor(tonumber(itemKey.itemLevel) or 0)),
        itemSuffix = math.floor(tonumber(itemKey.itemSuffix) or 0),
        battlePetSpeciesID = math.max(0, math.floor(tonumber(itemKey.battlePetSpeciesID) or 0)),
    }
end

local function ParseAuctionItemKey(value, itemID)
    local copied = CopyAuctionItemKey(value)
    if copied then return copied end

    if type(value) == "string" then
        local parsedID, itemLevel, itemSuffix = value:match("^ah:(%d+):(%-?%d+):(%-?%d+)$")
        parsedID = tonumber(parsedID)
        if parsedID then
            return {
                itemID = math.floor(parsedID),
                itemLevel = math.max(0, math.floor(tonumber(itemLevel) or 0)),
                itemSuffix = math.floor(tonumber(itemSuffix) or 0),
                battlePetSpeciesID = 0,
            }
        end
    end

    itemID = tonumber(itemID)
    if not itemID or itemID <= 0 then return nil end
    if C_AuctionHouse and type(C_AuctionHouse.MakeItemKey) == "function" then
        local ok, key = pcall(C_AuctionHouse.MakeItemKey, itemID)
        copied = ok and CopyAuctionItemKey(key) or nil
        if copied then return copied end
    end
    return { itemID = math.floor(itemID), itemLevel = 0, itemSuffix = 0, battlePetSpeciesID = 0 }
end

local function OpenDeal(entry)
    local itemKey = ParseAuctionItemKey(entry.auctionItemKey or entry.itemKey, entry.itemID)
    if not itemKey then return end

    local api = API()
    if api and type(api.OpenBuyerItem) == "function" then
        if api.OpenBuyerItem({ itemID = entry.itemID, itemKey = itemKey, isCommodity = entry.isCommodity }) then return end
    end
    if AuctionHouseFrame and AuctionHouseFrame.SelectBrowseResult then
        AuctionHouseFrame:SetDisplayMode(AuctionHouseFrameDisplayMode.Buy)
        pcall(AuctionHouseFrame.SelectBrowseResult, AuctionHouseFrame, { itemKey = itemKey, minPrice = entry.minBuyout or 0 })
    end
end

local function EnsureQualityMask()
    if type(qualityMask) == "table" then return end
    qualityMask = {}
    for _, quality in ipairs(QUALITY_ORDER) do qualityMask[quality] = true end
end


local function CopyQualityMask(source)
    if type(source) ~= "table" then return nil end
    local copy = {}
    for key, value in pairs(source) do copy[key] = value == true end
    return copy
end

local function MarkFiltersCustom()
    if applyingSavedSearch then return end
    selectedSavedSearchName = nil
    SaveDB()
    SetSavedDropdownText()
    if UpdateFilterSummary then UpdateFilterSummary() end
end

local function GetCategoryLabel()
    if selectedClassID == nil then return L.ALL_CATEGORIES end
    local className = C_Item and C_Item.GetItemClassInfo and C_Item.GetItemClassInfo(selectedClassID) or tostring(selectedClassID)
    if selectedSubClassID ~= nil and C_Item and C_Item.GetItemSubClassInfo then
        local sub = C_Item.GetItemSubClassInfo(selectedClassID, selectedSubClassID)
        if sub and sub ~= "" then return tostring(className) .. " / " .. tostring(sub) end
    end
    return tostring(className or selectedClassID)
end

local function GetRarityLabel()
    if type(qualityMask) ~= "table" then return L.ALL_RARITIES end
    local labels = {}
    for _, quality in ipairs(QUALITY_ORDER) do
        if qualityMask[quality] then labels[#labels + 1] = QUALITY_LABELS[quality] or tostring(quality) end
    end
    if #labels == 0 or #labels == #QUALITY_ORDER then return L.ALL_RARITIES end
    if #labels <= 3 then return table.concat(labels, ", ") end
    return tostring(#labels) .. " " .. L.RARITY
end

UpdateFilterSummary = function()
    if not filterSummaryText then return end
    local parts = {
        string.format(L.THRESHOLD, threshold),
        GetCategoryLabel(),
        GetRarityLabel(),
    }
    if currentExpansionOnly then parts[#parts + 1] = L.CURRENT_EXPANSION end
    if lastQuery and lastQuery ~= "" then parts[#parts + 1] = string.format(L.NAME_FILTER, lastQuery) end
    filterSummaryText:SetText(string.format(L.ACTIVE_FILTERS, table.concat(parts, " · ")))
end

local function UpdateToolbarLayout()
    if not toolbarFrame or not savedDropdown or not saveSearchButton or not marketValueDropdown or not filterDropdown or not thresholdDropdown then return end

    -- Form labels stay separate from the controls so the selected value can be
    -- concise (e.g. "10 %" or "Smart") instead of repeating the field name.
    if savedDropdownLabel then
        savedDropdownLabel:ClearAllPoints()
        savedDropdownLabel:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -36)
    end
    savedDropdown:ClearAllPoints()
    savedDropdown:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -51)

    searchBox:ClearAllPoints()
    searchBox:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -96)

    if filterDropdownLabel then
        filterDropdownLabel:ClearAllPoints()
        filterDropdownLabel:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -134)
    end
    filterDropdown:ClearAllPoints()
    filterDropdown:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -149)

    if thresholdDropdownLabel then
        thresholdDropdownLabel:ClearAllPoints()
        thresholdDropdownLabel:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -187)
    end
    thresholdDropdown:ClearAllPoints()
    thresholdDropdown:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -202)

    if marketValueDropdownLabel then
        marketValueDropdownLabel:ClearAllPoints()
        marketValueDropdownLabel:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -240)
    end
    marketValueDropdown:ClearAllPoints()
    marketValueDropdown:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -255)

    searchButton:ClearAllPoints()
    searchButton:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -293)

    saveSearchButton:ClearAllPoints()
    deleteSearchButton:ClearAllPoints()
    if selectedSavedSearchName and selectedSavedSearchName ~= "" then
        saveSearchButton:SetWidth(190)
        saveSearchButton:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -407)
        deleteSearchButton:SetWidth(98)
        deleteSearchButton:SetPoint("LEFT", saveSearchButton, "RIGHT", 8, 0)
    else
        saveSearchButton:SetWidth(FILTER_PANEL_WIDTH - 26)
        saveSearchButton:SetPoint("TOPLEFT", toolbarFrame, "TOPLEFT", 13, -407)
    end
end

UpdateSavedSearchActions = function()
    if deleteSearchButton then
        deleteSearchButton:SetShown(selectedSavedSearchName ~= nil and selectedSavedSearchName ~= "")
    end
    UpdateToolbarLayout()
end

SetSavedDropdownText = function()
    if not savedDropdown then return end
    local text = selectedSavedSearchName or L.SELECT
    if type(savedDropdown.SetDefaultText) == "function" then savedDropdown:SetDefaultText(text) end
    if type(savedDropdown.SetText) == "function" then savedDropdown:SetText(text) end
    if UpdateSavedSearchActions then UpdateSavedSearchActions() end
end

local function SetThresholdDropdownText()
    if not thresholdDropdown then return end
    local text = string.format("%d %%", threshold)
    if type(thresholdDropdown.SetDefaultText) == "function" then thresholdDropdown:SetDefaultText(text) end
    if type(thresholdDropdown.SetText) == "function" then thresholdDropdown:SetText(text) end
end

local function CaptureSearch(name)
    return {
        name = name,
        threshold = threshold,
        marketValueType = dealsMarketValueType and NormalizeDealsMarketValueType(dealsMarketValueType) or nil,
        classID = selectedClassID,
        subClassID = selectedSubClassID,
        currentExpansionOnly = currentExpansionOnly == true,
        qualityMask = CopyQualityMask(qualityMask),
        query = lastQuery or "",
    }
end

local function ApplySavedSearch(saved)
    if type(saved) ~= "table" then return end
    threshold = tonumber(saved.threshold) or 20
    dealsMarketValueType = ResolveDealsMarketValueType(saved.marketValueType)
    selectedClassID = tonumber(saved.classID)
    selectedSubClassID = tonumber(saved.subClassID)
    currentExpansionOnly = saved.currentExpansionOnly == true
    qualityMask = CopyQualityMask(saved.qualityMask)
    lastQuery = tostring(saved.query or "")
    selectedSavedSearchName = tostring(saved.name or "")
    if searchBox then
        applyingSavedSearch = true
        searchBox:SetText(lastQuery)
        applyingSavedSearch = false
    end
    SaveDB()
    SetSavedDropdownText()
    SetThresholdDropdownText()
    SetMarketValueDropdownText()
    UpdateFilterSummary()
    if StartSearch then C_Timer.After(0, StartSearch) end
end

local function SaveCurrentSearch(name)
    name = strtrim and strtrim(tostring(name or "")) or tostring(name or ""):match("^%s*(.-)%s*$")
    if name == "" then return end
    EnsureDB()
    local list = MarketLensDealsDB.savedSearches
    local replacement
    for index, saved in ipairs(list) do
        if tostring(saved.name or "") == name then replacement = index break end
    end
    local data = CaptureSearch(name)
    if replacement then list[replacement] = data else list[#list + 1] = data end
    selectedSavedSearchName = name
    SaveDB()
    if SetupSavedSearchMenu then SetupSavedSearchMenu() end
    SetSavedDropdownText()
    UpdateFilterSummary()
end

local function DeleteSelectedSavedSearch()
    if not selectedSavedSearchName then return end
    EnsureDB()
    for index = #MarketLensDealsDB.savedSearches, 1, -1 do
        if tostring(MarketLensDealsDB.savedSearches[index].name or "") == selectedSavedSearchName then
            table.remove(MarketLensDealsDB.savedSearches, index)
        end
    end
    selectedSavedSearchName = nil
    SaveDB()
    if SetupSavedSearchMenu then SetupSavedSearchMenu() end
    SetSavedDropdownText()
end

local POPUP_KEY = "MARKETLENS_DEALS_SAVE_SEARCH"

local function GetPopupEditBox(dialog)
    if not dialog then return nil end
    return dialog.editBox or dialog.EditBox or (dialog.GetName and _G[(dialog:GetName() or "") .. "EditBox"]) or nil
end

StaticPopupDialogs[POPUP_KEY] = {
    text = L.SAVE_SEARCH_TEXT,
    button1 = L.SAVE,
    button2 = CANCEL,
    hasEditBox = true,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
    OnShow = function(self)
        local editBox = GetPopupEditBox(self)
        if editBox then
            editBox:SetText(selectedSavedSearchName or "")
            editBox:SetFocus()
            editBox:HighlightText()
        end
    end,
    OnAccept = function(self)
        local editBox = GetPopupEditBox(self)
        local name = editBox and editBox:GetText() or nil
        SaveCurrentSearch(name)
    end,
    EditBoxOnEnterPressed = function(self)
        local parent = self:GetParent()
        if parent and parent.button1 then parent.button1:Click()
        elseif parent and parent.Button1 then parent.Button1:Click() end
    end,
}

SetupSavedSearchMenu = function()
    if not savedDropdown or type(savedDropdown.SetupMenu) ~= "function" then return end
    savedDropdown:SetupMenu(function(_, rootDescription)
        rootDescription:SetTag("MENU_MARKETLENS_DEALS_SAVED")
        EnsureDB()
        local list = MarketLensDealsDB.savedSearches
        if #list == 0 then
            local disabled = rootDescription:CreateButton(L.NO_SAVED)
            if disabled and type(disabled.SetEnabled) == "function" then disabled:SetEnabled(false) end
        else
            for _, saved in ipairs(list) do
                local data = saved
                rootDescription:CreateButton(tostring(saved.name or ""), function() ApplySavedSearch(data) end)
            end
        end
    end)
    SetSavedDropdownText()
end

local function SetupMarketValueMenu()
    if not marketValueDropdown or type(marketValueDropdown.SetupMenu) ~= "function" then return end
    dealsMarketValueType = ResolveDealsMarketValueType(dealsMarketValueType)
    marketValueDropdown:SetupMenu(function(_, rootDescription)
        rootDescription:SetTag("MENU_MARKETLENS_DEALS_MARKET_VALUE")
        for _, value in ipairs(GetAvailableDealsMarketValueTypes()) do
            local option = value
            rootDescription:CreateRadio(
                GetDealsMarketValueTypeLabel(option),
                function() return dealsMarketValueType == option end,
                function()
                    dealsMarketValueType = option
                    SetMarketValueDropdownText()
                    MarkFiltersCustom()
                end
            )
        end
    end)
    SetMarketValueDropdownText()
    if searchButton and not activeSearchToken then
        searchButton:SetEnabled(dealsMarketValueType ~= nil)
    end
    if statusText and dealsMarketValueType == nil and not hasSearched then
        statusText:SetText(L.NO_MARKET_DATA)
    end
end

local function SetupThresholdMenu()
    if not thresholdDropdown or type(thresholdDropdown.SetupMenu) ~= "function" then return end
    thresholdDropdown:SetupMenu(function(_, rootDescription)
        rootDescription:SetTag("MENU_MARKETLENS_DEALS_THRESHOLD")
        for _, value in ipairs({ 10, 20, 30, 50 }) do
            rootDescription:CreateRadio(
                string.format(L.THRESHOLD, value),
                function(v) return threshold == v end,
                function(v)
                    threshold = v
                    SetThresholdDropdownText()
                    MarkFiltersCustom()
                end,
                value
            )
        end
    end)
    SetThresholdDropdownText()
end

local function SetupFilterMenu()
    if not filterDropdown or type(filterDropdown.SetupMenu) ~= "function" then return end
    filterDropdown:SetupMenu(function(_, rootDescription)
        rootDescription:SetTag("MENU_MARKETLENS_DEALS_FILTER")

        local categoryMenu = rootDescription:CreateButton(L.CATEGORY)
        categoryMenu:CreateRadio(
            L.ALL_CATEGORIES,
            function() return selectedClassID == nil end,
            function() selectedClassID = nil; selectedSubClassID = nil; MarkFiltersCustom() end
        )

        if C_Item and C_Item.GetItemClassInfo then
            for _, classID in ipairs(AH_CATEGORY_CLASS_ORDER) do
                local className = C_Item.GetItemClassInfo(classID)
                if IsUsableCategoryName(className) then
                    local classMenu = categoryMenu:CreateButton(className)
                    classMenu:CreateRadio(
                        className,
                        function(id) return selectedClassID == id and selectedSubClassID == nil end,
                        function(id) selectedClassID = id; selectedSubClassID = nil; MarkFiltersCustom() end,
                        classID
                    )
                    if C_Item.GetItemSubClassInfo then
                        for subClassID = 0, 40 do
                            local subClassName = C_Item.GetItemSubClassInfo(classID, subClassID)
                            if IsUsableCategoryName(subClassName) and subClassName ~= className then
                                local data = { classID = classID, subClassID = subClassID }
                                classMenu:CreateRadio(
                                    subClassName,
                                    function(value) return selectedClassID == value.classID and selectedSubClassID == value.subClassID end,
                                    function(value) selectedClassID = value.classID; selectedSubClassID = value.subClassID; MarkFiltersCustom() end,
                                    data
                                )
                            end
                        end
                    end
                end
            end
        end

        local rarityMenu = rootDescription:CreateButton(L.RARITY)
        for _, quality in ipairs(QUALITY_ORDER) do
            rarityMenu:CreateCheckbox(
                QUALITY_LABELS[quality] or tostring(quality),
                function(q) return type(qualityMask) ~= "table" or qualityMask[q] == true end,
                function(q)
                    EnsureQualityMask()
                    qualityMask[q] = not qualityMask[q]
                    local enabled = 0
                    for _, active in pairs(qualityMask) do if active then enabled = enabled + 1 end end
                    if enabled == #QUALITY_ORDER then qualityMask = nil end
                    MarkFiltersCustom()
                end,
                quality
            )
        end

        rootDescription:CreateCheckbox(
            L.CURRENT_EXPANSION,
            function() return currentExpansionOnly end,
            function() currentExpansionOnly = not currentExpansionOnly; MarkFiltersCustom() end
        )

        rootDescription:CreateDivider()
        rootDescription:CreateButton(L.RESET_FILTERS, function()
            selectedClassID = nil
            selectedSubClassID = nil
            currentExpansionOnly = false
            qualityMask = nil
            MarkFiltersCustom()
        end)
    end)
end

local function UpdateStatus()
    if not statusText then return end
    if activeSearchToken then return end
    if liveVerifyRunning then
        statusText:SetText(string.format(L.LIVE_VERIFYING, #deals, liveVerifyCompleted, liveVerifyTotal))
    elseif hasSearched and liveVerifyTotal > 0 and liveVerifyCompleted >= liveVerifyTotal then
        statusText:SetText(string.format(L.LIVE_VERIFIED, #deals))
    elseif not hasSearched then
        statusText:SetText(L.READY)
    elseif #deals > 0 then
        statusText:SetText(string.format(L.FOUND, #deals))
    else
        statusText:SetText(L.EMPTY)
    end
end

local function GetCraftingQualityInfo(itemID)
    itemID = tonumber(itemID)
    if not itemID or itemID <= 0 or not C_TradeSkillUI then
        return nil
    end

    local info
    if type(C_TradeSkillUI.GetItemReagentQualityInfo) == "function" then
        local ok, value = pcall(C_TradeSkillUI.GetItemReagentQualityInfo, itemID)
        if ok and type(value) == "table" then info = value end
    end
    if not info and type(C_TradeSkillUI.GetItemCraftedQualityInfo) == "function" then
        local ok, value = pcall(C_TradeSkillUI.GetItemCraftedQualityInfo, itemID)
        if ok and type(value) == "table" then info = value end
    end
    return info
end

local function UpdateQualityBadge(badge, itemID)
    if not badge then return end
    local info = GetCraftingQualityInfo(itemID)
    if info and type(info.iconChat) == "string" and info.iconChat ~= "" and type(badge.SetAtlas) == "function" then
        local ok = pcall(badge.SetAtlas, badge, info.iconChat, false)
        badge:SetShown(ok == true)
    elseif info and info.icon then
        badge:SetTexture(info.icon)
        badge:Show()
    else
        badge:Hide()
    end
end

local function DealRawField(entry, field)
    if type(entry) ~= "table" then return nil end
    if entry[field] ~= nil then return entry[field] end
    local raw = entry.raw
    if type(raw) == "table" and raw[field] ~= nil then return raw[field] end
    return nil
end

local function GetDealDepthText(entry)
    local cheapest = tonumber(DealRawField(entry, "cheapestQuantity"))
    local total = tonumber(DealRawField(entry, "quantity") or (type(entry.raw) == "table" and entry.raw[2]))
    if not cheapest or cheapest <= 0 or not total or total <= 0 then return "-" end

    local marker = ""
    if DealRawField(entry, "outlier") == true then
        marker = "|cffff6666!|r "
    elseif DealRawField(entry, "thinMarket") == true then
        marker = "|cffffcc00!|r "
    end
    return marker .. FormatNumber(cheapest) .. " / " .. FormatNumber(total)
end

local function GetDealDisplayName(entry)
    local meta = GetItemMeta(entry.itemID, entry.raw, false)
    local name = entry.name or meta.name or (type(entry.raw) == "table" and entry.raw.name)
    if not name then
        RequestItemData(entry.itemID)
        name = string.format(L.ITEM_LOADING, entry.itemID)
    end

    local quality = tonumber(entry.quality) or tonumber(meta.quality) or (type(entry.raw) == "table" and tonumber(entry.raw.quality))
    if quality == nil then RequestItemData(entry.itemID) end
    if quality ~= nil and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality] and ITEM_QUALITY_COLORS[quality].hex then
        name = ITEM_QUALITY_COLORS[quality].hex .. tostring(name) .. "|r"
    end

    local itemKey = ParseAuctionItemKey(entry.itemKey, entry.itemID)
    local itemLevel = type(itemKey) == "table" and tonumber(itemKey.itemLevel) or nil
    if itemLevel and itemLevel > 0 then return string.format("%s |cff888888(%d)|r", name, itemLevel) end
    return name
end

local function AddDealTooltipDetails(entry)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.WHY, 1, 0.82, 0)
    GameTooltip:AddDoubleLine(L.CURRENT_BUYOUT or L.CURRENT, Money(entry.minBuyout), 0.8, 0.8, 0.8, 1, 1, 1)

    if tonumber(entry.scanReference) and entry.scanReference > 0 then
        GameTooltip:AddDoubleLine(L.LOCAL_REFERENCE, Money(entry.scanReference), 0.8, 0.8, 0.8, 1, 1, 1)
    end
    if tonumber(entry.companionReference) and entry.companionReference > 0 then
        local label = L.COMPANION_REFERENCE .. " (" .. GetDealsMarketValueTypeLabel(entry.referenceType) .. ")"
        GameTooltip:AddDoubleLine(label, Money(entry.companionReference), 0.8, 0.8, 0.8, 1, 1, 1)
    end

    GameTooltip:AddDoubleLine(L.FINAL_REFERENCE, Money(entry.reference), 0.8, 0.8, 0.8, 1, 1, 1)
    GameTooltip:AddDoubleLine(L.DIFFERENCE, string.format("%.1f%%", entry.discount or 0), 0.8, 0.8, 0.8, 0.4, 0.9, 0.55)
    GameTooltip:AddDoubleLine(L.PROFIT_AFTER_CUT, Money(entry.profit), 0.8, 0.8, 0.8, 0.4, 0.9, 0.55)
    GameTooltip:AddDoubleLine(L.ROI, string.format("%.1f%%", entry.roi or 0), 0.8, 0.8, 0.8, 0.4, 0.9, 0.55)
    if tonumber(entry.liveCheckedAt) and entry.liveCheckedAt > 0 then
        GameTooltip:AddDoubleLine(L.LIVE_CHECKED, string.format(L.LIVE_CHECKED_AGO, FormatDuration(math.max(0, time() - entry.liveCheckedAt))), 0.8, 0.8, 0.8, 0.55, 0.8, 1)
    end

    local cheapestQuantity = tonumber(DealRawField(entry, "cheapestQuantity"))
    local quantity = tonumber(DealRawField(entry, "quantity") or (type(entry.raw) == "table" and entry.raw[2]))
    if cheapestQuantity and cheapestQuantity > 0 and quantity and quantity > 0 then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.MARKET_DEPTH, 1, 1, 1)
        GameTooltip:AddLine(string.format(L.CHEAPEST_LEVEL, FormatNumber(cheapestQuantity), FormatNumber(quantity)), 0.76, 0.76, 0.76)
        local distinctPrices = tonumber(DealRawField(entry, "distinctPrices"))
        if distinctPrices and distinctPrices > 0 then
            local format = DealRawField(entry, "priceLevelsTruncated") == true and L.PRICE_LEVELS_MORE or L.PRICE_LEVELS
            GameTooltip:AddLine(string.format(format, FormatNumber(distinctPrices)), 0.76, 0.76, 0.76)
        end
        local nextPrice = tonumber(DealRawField(entry, "nextPrice"))
        if nextPrice and nextPrice > 0 then GameTooltip:AddLine(string.format(L.NEXT_PRICE, Money(nextPrice)), 0.76, 0.76, 0.76) end
        local gapRatio = tonumber(DealRawField(entry, "gapRatio"))
        if gapRatio and gapRatio > 0 then GameTooltip:AddLine(string.format(L.PRICE_GAP, gapRatio * 100), 0.76, 0.76, 0.76) end
    end

    if DealRawField(entry, "outlier") == true then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.OUTLIER_WARNING, 1, 0.35, 0.35, true)
    end
    if DealRawField(entry, "thinMarket") == true then GameTooltip:AddLine(L.THIN_WARNING, 1, 0.75, 0.2, true) end

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.OPEN, 0.3, 0.8, 1)
end

local function UpdateDealsScrollBar(visibleRows)
    if not scrollFrame or not scrollTrack or not scrollThumb then return end
    visibleRows = math.max(1, tonumber(visibleRows) or 1)
    local maxOffset = math.max(0, #deals - visibleRows)
    local needsScroll = maxOffset > 0
    scrollTrack:SetShown(needsScroll)
    scrollThumb:SetShown(needsScroll)
    if not needsScroll then return end

    local trackHeight = math.max(1, (tonumber(scrollFrame:GetHeight()) or 1) - 4)
    local thumbHeight = math.max(24, math.min(trackHeight, trackHeight * visibleRows / math.max(1, #deals)))
    local travel = math.max(0, trackHeight - thumbHeight)
    local thumbOffset = maxOffset > 0 and (travel * offset / maxOffset) or 0
    scrollThumb:SetHeight(thumbHeight)
    scrollThumb:ClearAllPoints()
    scrollThumb:SetPoint("TOPLEFT", scrollTrack, "TOPLEFT", -1, -thumbOffset)
end

local function CreateDealsScrollBar()
    if not resultsFrame or scrollTrack then return end
    scrollTrack = resultsFrame:CreateTexture(nil, "ARTWORK")
    scrollTrack:SetWidth(1)
    scrollTrack:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", 7, -2)
    scrollTrack:SetPoint("BOTTOMLEFT", scrollFrame, "BOTTOMRIGHT", 7, 2)
    scrollTrack:SetColorTexture(1, 1, 1, 0.10)

    scrollThumb = CreateFrame("Button", nil, resultsFrame)
    scrollThumb:SetWidth(3)
    scrollThumb:SetHeight(24)
    scrollThumb:SetPoint("TOPLEFT", scrollTrack, "TOPLEFT", -1, 0)
    scrollThumbTexture = scrollThumb:CreateTexture(nil, "ARTWORK")
    scrollThumbTexture:SetAllPoints()
    scrollThumbTexture:SetColorTexture(0.72, 0.72, 0.72, 0.78)

    local function StopDragging(self)
        self._mlDragging = false
        self:SetScript("OnUpdate", nil)
    end

    scrollThumb:SetScript("OnMouseDown", function(self)
        local visibleRows = math.max(1, math.floor((scrollFrame:GetHeight() or 300) / ROW_HEIGHT))
        local maxOffset = math.max(0, #deals - visibleRows)
        if maxOffset <= 0 then return end
        local _, cursorY = GetCursorPosition()
        local scale = resultsFrame:GetEffectiveScale()
        if not scale or scale <= 0 then scale = 1 end
        self._mlDragging = true
        self._mlDragStartY = cursorY / scale
        self._mlDragStartOffset = offset
        self:SetScript("OnUpdate", function(button)
            if not button._mlDragging then return end
            local _, currentY = GetCursorPosition()
            local currentScale = resultsFrame:GetEffectiveScale()
            if not currentScale or currentScale <= 0 then currentScale = 1 end
            currentY = currentY / currentScale
            local trackHeight = math.max(1, (tonumber(scrollFrame:GetHeight()) or 1) - 4)
            local travel = math.max(1, trackHeight - (tonumber(button:GetHeight()) or 24))
            local deltaY = (button._mlDragStartY or currentY) - currentY
            local nextOffset = math.floor(((button._mlDragStartOffset or 0) + deltaY * maxOffset / travel) + 0.5)
            nextOffset = math.max(0, math.min(maxOffset, nextOffset))
            if nextOffset ~= offset then
                offset = nextOffset
                RefreshRows()
            end
        end)
    end)
    scrollThumb:SetScript("OnMouseUp", StopDragging)
    scrollThumb:SetScript("OnHide", StopDragging)
    scrollTrack:Hide()
    scrollThumb:Hide()
end

RefreshRows = function()
    if not frame or not scrollFrame or not scrollChild then return end
    UpdateStatus()

    local visible = math.max(1, math.floor((scrollFrame:GetHeight() or 300) / ROW_HEIGHT))
    offset = math.max(0, math.min(offset, math.max(0, #deals - visible)))
    UpdateDealsScrollBar(visible)
    local theme = GetTheme()

    for i = 1, visible + 1 do
        local row = rows[i]
        if not row then
            row = CreateFrame("Button", nil, scrollChild)
            row:SetHeight(ROW_HEIGHT)
            row:SetPoint("TOPLEFT", 0, -((i - 1) * ROW_HEIGHT))
            row:SetPoint("RIGHT", 0, 0)

            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()
            SetTextureColor(row.bg, theme.row or FALLBACK_THEME.row)

            row.hover = row:CreateTexture(nil, "BACKGROUND", nil, 1)
            row.hover:SetAllPoints()
            row.hover:SetColorTexture(1, 1, 1, 0.035)
            row.hover:Hide()

            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(26, 26)
            row.icon:SetPoint("LEFT", 8, 0)

            row.qualityBadge = row:CreateTexture(nil, "OVERLAY", nil, 2)
            row.qualityBadge:SetSize(16, 16)
            row.qualityBadge:SetPoint("TOPLEFT", row.icon, "TOPLEFT", -3, 3)
            row.qualityBadge:Hide()

            row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
            row.name:SetWidth(194)
            row.name:SetJustifyH("LEFT")

            row.current = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.current:SetPoint("LEFT", 245, 0)
            row.current:SetWidth(78)
            row.current:SetJustifyH("RIGHT")

            row.reference = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.reference:SetPoint("LEFT", 329, 0)
            row.reference:SetWidth(82)
            row.reference:SetJustifyH("RIGHT")

            row.profit = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.profit:SetPoint("LEFT", 417, 0)
            row.profit:SetWidth(86)
            row.profit:SetJustifyH("RIGHT")

            row.roi = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.roi:SetPoint("LEFT", 509, 0)
            row.roi:SetWidth(55)
            row.roi:SetJustifyH("RIGHT")

            row.diff = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.diff:SetPoint("LEFT", 570, 0)
            row.diff:SetWidth(66)
            row.diff:SetJustifyH("RIGHT")

            row.depth = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.depth:SetPoint("LEFT", 642, 0)
            row.depth:SetWidth(76)
            row.depth:SetJustifyH("RIGHT")

            for _, fontString in ipairs({ row.name, row.current, row.reference, row.profit, row.roi, row.diff, row.depth }) do
                skinFontStrings[#skinFontStrings + 1] = fontString
            end

            row:SetScript("OnClick", function(self) if self.entry then OpenDeal(self.entry) end end)
            row:SetScript("OnEnter", function(self)
                self.hover:Show()
                if not self.entry then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(self.entry.itemID)
                AddDealTooltipDetails(self.entry)
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave", function(self) self.hover:Hide(); GameTooltip_Hide() end)
            rows[i] = row

            if euiSkin and IsEllesmereSkinEnabled() then
                if type(euiSkin.SquareIcon) == "function" then euiSkin.SquareIcon(row.icon) end
                if type(euiSkin.Font) == "function" then
                    for _, fontString in ipairs({ row.name, row.current, row.reference, row.profit, row.roi, row.diff, row.depth }) do
                        euiSkin.Font(fontString)
                    end
                end
            end
        end

        local entry = deals[offset + i]
        row.entry = entry
        if entry then
            row.icon:SetTexture(entry.icon or 134400)
            UpdateQualityBadge(row.qualityBadge, entry.itemID)
            row.name:SetText(GetDealDisplayName(entry))
            row.current:SetText(CompactMoney(entry.minBuyout))
            row.reference:SetText(CompactMoney(entry.reference))
            row.profit:SetText(CompactMoney(entry.profit))
            row.roi:SetText(CompactPercent(entry.roi))
            row.diff:SetText(string.format("|cff66dd88%.1f%%|r", entry.discount))
            row.depth:SetText(GetDealDepthText(entry))
            row:Show()
        else
            if row.qualityBadge then row.qualityBadge:Hide() end
            row:Hide()
        end
    end

    -- The result set can contain thousands of entries. Only the visible row
    -- frames exist, so keep the scroll child bounded to the viewport as well.
    -- Scrolling is driven by our virtual offset, not by creating one frame per deal.
    scrollChild:SetHeight(math.max(scrollFrame:GetHeight() or 1, math.max(1, visible + 1) * ROW_HEIGHT))
    ApplyTheme()
end


local function RemoveDealEntry(target)
    for index = #deals, 1, -1 do
        if deals[index] == target then
            table.remove(deals, index)
            return true
        end
    end
    return false
end

local function UpdateLiveDepth(entry, snapshot)
    if type(entry) ~= "table" or type(snapshot) ~= "table" then return end
    local levels = type(snapshot.levels) == "table" and snapshot.levels or {}
    local first = levels[1]
    local second = levels[2]

    local cheapestQuantity = first and math.max(0, math.floor(tonumber(first.quantity) or 0)) or 0
    local totalQuantity = math.max(0, math.floor(tonumber(snapshot.quantity) or 0))
    local auctionCount = math.max(0, math.floor(tonumber(snapshot.auctionCount) or 0))
    local minPrice = tonumber(snapshot.minPrice)
    local nextPrice = second and tonumber(second.price) or nil
    local gapRatio
    if minPrice and minPrice > 0 and nextPrice and nextPrice > minPrice then
        gapRatio = (nextPrice - minPrice) / minPrice
    end

    local cheapestShare = totalQuantity > 0 and (cheapestQuantity / totalQuantity) or 1
    local thinMarket = totalQuantity < 5 or auctionCount < 3
    local outlier = false
    if gapRatio and gapRatio >= 0.35 then
        if cheapestShare <= 0.10 then
            outlier = true
        elseif cheapestQuantity <= 3 and gapRatio >= 0.75 then
            outlier = true
        end
    end

    entry.cheapestQuantity = cheapestQuantity
    entry.quantity = totalQuantity
    entry.auctionCount = auctionCount
    entry.nextPrice = nextPrice
    entry.distinctPrices = #levels
    entry.priceLevelsTruncated = false
    entry.cheapestShare = cheapestShare
    entry.gapRatio = gapRatio
    entry.thinMarket = thinMarket
    entry.outlier = outlier
end

local function ApplyLiveSnapshot(entry, snapshot, verifyThreshold)
    if type(entry) ~= "table" or type(snapshot) ~= "table" then return nil end
    local current = tonumber(snapshot.minPrice)
    local reference = tonumber(entry.reference)
    if not current or current <= 0 then return false end
    if not reference or reference <= current then return false end

    local discount = ((reference - current) / reference) * 100
    if discount < (tonumber(verifyThreshold) or 0) then return false end

    local netSale = math.floor((reference * 0.95) + 0.5)
    local profit = netSale - current
    entry.minBuyout = current
    entry.discount = discount
    entry.profit = profit
    entry.roi = current > 0 and ((profit / current) * 100) or 0
    entry.liveCheckedAt = time()
    UpdateLiveDepth(entry, snapshot)
    return true
end

StartLiveVerification = function(searchSerialAtStart)
    liveVerifySerial = liveVerifySerial + 1
    local verifySerial = liveVerifySerial
    local verifyThreshold = threshold
    local api = API()

    liveVerifyCompleted = 0
    liveVerifyTotal = #deals
    liveVerifyRunning = false

    if liveVerifyTotal <= 0 or not api or type(api.RequestAuctionSnapshot) ~= "function" then
        UpdateStatus()
        return
    end

    -- Work on a stable list of the local candidates. Queries run one at a time,
    -- so changing the filter immediately stops scheduling the old result set.
    local candidates = {}
    for index, entry in ipairs(deals) do candidates[index] = entry end
    liveVerifyRunning = true
    UpdateStatus()

    local refreshScheduled = false
    local function ScheduleVerificationRefresh()
        if refreshScheduled then return end
        refreshScheduled = true
        C_Timer.After(0.12, function()
            refreshScheduled = false
            if verifySerial ~= liveVerifySerial or searchSerialAtStart ~= searchSerial then return end
            table.sort(deals, function(a, b)
                if a.discount ~= b.discount then return a.discount > b.discount end
                return (a.profit or 0) > (b.profit or 0)
            end)
            UpdateStatus()
            RefreshRows()
        end)
    end

    local function FinishVerification()
        if verifySerial ~= liveVerifySerial or searchSerialAtStart ~= searchSerial then return end
        liveVerifyRunning = false
        table.sort(deals, function(a, b)
            if a.discount ~= b.discount then return a.discount > b.discount end
            return (a.profit or 0) > (b.profit or 0)
        end)
        offset = math.max(0, math.min(offset, math.max(0, #deals - 1)))
        UpdateStatus()
        RefreshRows()
    end

    local function VerifyNext(index)
        if verifySerial ~= liveVerifySerial or searchSerialAtStart ~= searchSerial then return end
        local entry = candidates[index]
        if not entry then
            FinishVerification()
            return
        end

        local itemKey = ParseAuctionItemKey(entry.auctionItemKey or entry.itemKey, entry.itemID)
        if not itemKey then
            liveVerifyCompleted = liveVerifyCompleted + 1
            UpdateStatus()
            C_Timer.After(0, function() VerifyNext(index + 1) end)
            return
        end

        local requested = api.RequestAuctionSnapshot(itemKey, { priority = 15 }, function(snapshot, errorMessage)
            if verifySerial ~= liveVerifySerial or searchSerialAtStart ~= searchSerial then return end
            liveVerifyCompleted = liveVerifyCompleted + 1

            -- A real snapshot with no current listings means the scanned deal is
            -- gone. Query errors/timeouts keep the old row instead of creating a
            -- false negative.
            if type(snapshot) == "table" then
                local keep = ApplyLiveSnapshot(entry, snapshot, verifyThreshold)
                if keep == false then RemoveDealEntry(entry) end
            end

            ScheduleVerificationRefresh()
            C_Timer.After(0, function() VerifyNext(index + 1) end)
        end)

        if requested ~= true then
            liveVerifyCompleted = liveVerifyCompleted + 1
            UpdateStatus()
            C_Timer.After(0, function() VerifyNext(index + 1) end)
        end
    end

    VerifyNext(1)
end

local function FinishSearch(serial)
    if serial ~= searchSerial then return end
    table.sort(deals, function(a, b)
        if a.discount ~= b.discount then return a.discount > b.discount end
        return (a.profit or 0) > (b.profit or 0)
    end)
    activeSearchToken = nil
    hasSearched = true
    if searchButton then searchButton:SetEnabled(true) end
    offset = 0
    UpdateStatus()
    RefreshRows()
    if StartLiveVerification then C_Timer.After(0, function() StartLiveVerification(serial) end) end
end

local function FilterSnapshotAsync(snapshot, serial, referenceType)
    local entries = type(snapshot) == "table" and snapshot.entries or nil
    if type(entries) ~= "table" then
        FinishSearch(serial)
        return
    end

    local key
    local processed = 0
    local total = tonumber(snapshot.marketEntryCount or snapshot.storedEntryCount) or 0
    local token = activeSearchToken
    local MAX_PER_FRAME = 180
    local BUDGET_MS = 2.0
    waitingForMetadata = false

    local function Step()
        if serial ~= searchSerial or not token or token.cancelled then return end
        local startedAt = type(debugprofilestop) == "function" and debugprofilestop() or nil
        local thisFrame = 0

        while thisFrame < MAX_PER_FRAME do
            local raw
            key, raw = next(entries, key)
            if key == nil then
                FinishSearch(serial)
                return
            end

            thisFrame = thisFrame + 1
            processed = processed + 1
            if type(raw) == "table" and raw.fallback ~= true then
                local itemID = ParseSnapshotItemID(key, raw)
                local current = tonumber(raw[1])
                local scanReference = tonumber(raw.marketValue)

                -- Companion can only lower the reference, so entries that do not
                -- clear the threshold against the Scanner can be rejected before
                -- any metadata or Companion lookup is performed.
                if itemID and current and current > 0 and scanReference and scanReference > current then
                    local scanDiscount = ((scanReference - current) / scanReference) * 100
                    if scanDiscount >= threshold then
                        local passes, pending, meta = PassesFilters(itemID, raw)
                        if pending then
                            waitingForMetadata = true
                        elseif passes then
                            local reference, finalScanReference, companionReference = GetReference(raw, itemID, key, referenceType)
                            if reference and reference > current then
                                local discount = ((reference - current) / reference) * 100
                                if discount >= threshold then
                                    local netSale = math.floor((reference * 0.95) + 0.5)
                                    local profit = netSale - current
                                    local roi = current > 0 and ((profit / current) * 100) or 0
                                    deals[#deals + 1] = {
                                        itemID = itemID,
                                        itemKey = key,
                                        minBuyout = current,
                                        reference = reference,
                                        scanReference = finalScanReference,
                                        companionReference = companionReference,
                                        referenceType = referenceType,
                                        discount = discount,
                                        profit = profit,
                                        roi = roi,
                                        isCommodity = IsExactSnapshotKey(key) and false or nil,
                                        name = (meta and meta.name) or raw.name,
                                        icon = (meta and meta.icon) or tonumber(raw.icon),
                                        quality = (meta and meta.quality) or tonumber(raw.quality),
                                        raw = raw,
                                    }
                                end
                            end
                        end
                    end
                end
            end

            if startedAt and thisFrame % 16 == 0 and (debugprofilestop() - startedAt) >= BUDGET_MS then break end
        end

        if statusText then
            local shownTotal = total > 0 and total or processed
            statusText:SetText(string.format(L.SEARCHING, FormatNumber(math.min(shownTotal, processed))))
        end
        C_Timer.After(0, Step)
    end

    C_Timer.After(0, Step)
end

StartSearch = function()
    liveVerifySerial = liveVerifySerial + 1
    liveVerifyRunning = false
    liveVerifyCompleted = 0
    liveVerifyTotal = 0
    ResetPendingItemDataQueue()
    lastQuery = searchBox and searchBox:GetText() or ""
    SaveDB()
    UpdateFilterSummary()

    searchSerial = searchSerial + 1
    local serial = searchSerial
    local referenceType = ResolveDealsMarketValueType(dealsMarketValueType) or "scan"
    dealsMarketValueType = referenceType

    if activeSearchToken then activeSearchToken.cancelled = true end
    wipe(deals)
    offset = 0
    hasSearched = false
    activeSearchToken = nil

    local scannerAPI = GetScannerAPI()
    local snapshot = scannerAPI and type(scannerAPI.GetSnapshot) == "function" and scannerAPI.GetSnapshot() or nil
    local usable = type(snapshot) == "table" and type(snapshot.entries) == "table"
    if usable and type(scannerAPI.IsSnapshotForCurrentRealm) == "function" then
        local ok, value = pcall(scannerAPI.IsSnapshotForCurrentRealm, snapshot)
        usable = ok and value == true
    end

    if not usable then
        if searchButton then searchButton:SetEnabled(true) end
        RefreshRows()
        if statusText then statusText:SetText(L.NO_MARKET_DATA) end
        return
    end

    activeSearchToken = { cancelled = false }
    if searchButton then searchButton:SetEnabled(false) end
    if statusText then statusText:SetText(string.format(L.SEARCHING, "0")) end
    RefreshRows()
    FilterSnapshotAsync(snapshot, serial, referenceType)
end

local function UpdateScanStatus()
    local scannerAPI = GetScannerAPI()
    if not scannerAPI then
        if scanStatusText then scanStatusText:SetText(L.SCAN_NONE) end
        if updateScanButton then updateScanButton:SetEnabled(false); updateScanButton:SetText(L.UPDATE_SCAN) end
        return
    end

    local state = type(scannerAPI.GetScanState) == "function" and scannerAPI.GetScanState() or nil
    local phase = type(state) == "table" and state.phase or "idle"
    local active = phase == "waiting" or phase == "requesting" or phase == "receiving" or phase == "processing" or phase == "finalizing"
    if active then
        if scanStatusText then
            if phase == "processing" then
                scanStatusText:SetText(string.format(L.SCAN_RUNNING, FormatNumber(state.processed or 0), FormatNumber(state.totalResults or 0)))
            elseif phase == "finalizing" then
                scanStatusText:SetText(string.format(L.SCAN_FINALIZING, FormatNumber(state.finalized or 0)))
            else
                scanStatusText:SetText(L.SCAN_WAITING)
            end
        end
        if updateScanButton then updateScanButton:SetEnabled(false); updateScanButton:SetText(L.UPDATE_SCAN) end
        return
    end

    local snapshot = type(scannerAPI.GetSnapshot) == "function" and scannerAPI.GetSnapshot() or nil
    local usable = type(snapshot) == "table" and type(snapshot.entries) == "table"
    if usable and type(scannerAPI.IsSnapshotForCurrentRealm) == "function" then
        local ok, value = pcall(scannerAPI.IsSnapshotForCurrentRealm, snapshot)
        usable = ok and value == true
    end

    if scanStatusText then
        if usable then
            local age = math.max(0, time() - (tonumber(snapshot.updatedAt) or time()))
            scanStatusText:SetText(string.format(L.SCAN_STATUS, FormatDuration(age), FormatNumber(snapshot.marketEntryCount or snapshot.storedEntryCount or 0)))
        else
            scanStatusText:SetText(L.SCAN_NONE)
        end
    end

    local cooldown = type(scannerAPI.GetCooldownRemaining) == "function" and tonumber(scannerAPI.GetCooldownRemaining()) or 0
    if updateScanButton then
        if cooldown and cooldown > 0 then
            updateScanButton:SetEnabled(false)
            updateScanButton:SetText(string.format(L.SCAN_COOLDOWN, FormatDuration(cooldown)))
        else
            local ahOpen = type(state) ~= "table" or state.auctionHouseOpen ~= false
            updateScanButton:SetEnabled(ahOpen)
            updateScanButton:SetText(L.UPDATE_SCAN)
        end
    end
end

local function StartMarketScan()
    local scannerAPI = GetScannerAPI()
    if scannerAPI and type(scannerAPI.StartScan) == "function" then
        local ok, started = pcall(scannerAPI.StartScan, "deals")
        if ok and started == true then
            liveVerifySerial = liveVerifySerial + 1
            liveVerifyRunning = false
            UpdateStatus()
        end
    end
    UpdateScanStatus()
end

local function SetDealsInfoFont(fontObject)
    if not fontObject or not GameTooltip or type(GameTooltip.NumLines) ~= "function" then return end
    local line = _G["GameTooltipTextLeft" .. tostring(GameTooltip:NumLines())]
    if line and type(line.SetFontObject) == "function" then line:SetFontObject(fontObject) end
end

local function ShowDealsInfoTooltip(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    if type(GameTooltip.SetMinimumWidth) == "function" then GameTooltip:SetMinimumWidth(390) end
    GameTooltip:AddLine(L.INFO_TITLE or L.TITLE,1,.82,0); SetDealsInfoFont(GameFontNormalLarge)
    GameTooltip:AddLine(L.INFO_SUBTITLE or L.DESC,.72,.72,.72,true); SetDealsInfoFont(GameFontHighlightSmall)
    for _, entry in ipairs({{L.INFO_SEARCH_LABEL,L.INFO_SEARCH_DESC},{L.INFO_MARKET_LABEL,L.INFO_MARKET_DESC},{L.INFO_SAVED_LABEL,L.INFO_SAVED_DESC},{L.INFO_NOTE_LABEL,L.INFO_NOTE_DESC}}) do
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(entry[1] or "",1,1,1); SetDealsInfoFont(GameFontNormalSmall)
        GameTooltip:AddLine(entry[2] or "",.76,.76,.76,true); SetDealsInfoFont(GameFontHighlightSmall)
    end
    GameTooltip:Show()
end

local function CreatePage(parent)
    if frame then return frame end
    EnsureDB()

    local api = API()
    if not euiSkin and api and type(api.GetEllesmereSkin) == "function" then euiSkin = api.GetEllesmereSkin() end

    frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints(parent)
    frame:EnableMouse(true)

    contentThemeOverlay = frame:CreateTexture(nil, "BACKGROUND", nil, 7)
    contentThemeOverlay:SetAllPoints()
    contentThemeOverlay:Hide()

    titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    titleText:SetPoint("TOPLEFT", 16, -12)
    titleText:SetText(L.TITLE)
    skinFontStrings[#skinFontStrings + 1] = titleText

    infoButton = CreateFrame("Button", nil, frame)
    infoButton:SetSize(18,18)
    infoButton:SetPoint("LEFT", titleText, "RIGHT", 5, 0)
    local infoText = infoButton:CreateFontString(nil,"OVERLAY","GameFontNormal")
    infoText:SetPoint("CENTER"); infoText:SetText("i")
    infoButton:SetScript("OnEnter", ShowDealsInfoTooltip)
    infoButton:SetScript("OnLeave", GameTooltip_Hide)
    infoButton:SetScript("OnClick", ShowDealsInfoTooltip)

    descriptionText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descriptionText:SetPoint("TOPLEFT", titleText, "BOTTOMLEFT", 0, -4)
    descriptionText:SetPoint("RIGHT", frame, "RIGHT", -16, 0)
    descriptionText:SetJustifyH("LEFT")
    descriptionText:SetText(L.DESC)
    descriptionText:Hide()
    skinFontStrings[#skinFontStrings + 1] = descriptionText

    toolbarFrame = CreateFrame("Frame", "MarketLensDealsFilterPanel", AuctionHouseFrame, "DefaultPanelTemplate")
    toolbarFrame._marketLensBlizzardPanelTemplate = true
    toolbarFrame:SetWidth(FILTER_PANEL_WIDTH)
    toolbarFrame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 6, 0)
    toolbarFrame:SetPoint("BOTTOMLEFT", AuctionHouseFrame, "BOTTOMRIGHT", 6, 0)
    toolbarFrame:SetFrameStrata(AuctionHouseFrame:GetFrameStrata())
    toolbarFrame:SetFrameLevel(AuctionHouseFrame:GetFrameLevel() + 5)
    toolbarFrame:EnableMouse(true)
    toolbarFrame:Hide()

    toolbarThemeOverlay = toolbarFrame:CreateTexture(nil, "BACKGROUND", nil, 7)
    toolbarThemeOverlay:SetAllPoints()
    toolbarThemeOverlay:Hide()

    toolbarTitle = toolbarFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    toolbarTitle:SetText(L.FILTER_PANEL_TITLE)
    skinFontStrings[#skinFontStrings + 1] = toolbarTitle
    ApplyToolbarHeaderLayout()

    local function CreateFieldLabel(text)
        local label = toolbarFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetText(text)
        label:SetJustifyH("LEFT")
        skinFontStrings[#skinFontStrings + 1] = label
        return label
    end

    savedDropdownLabel = CreateFieldLabel(L.SAVED_SEARCHES)
    filterDropdownLabel = CreateFieldLabel(L.FILTER)
    thresholdDropdownLabel = CreateFieldLabel(L.MARKET_DEVIATION)
    marketValueDropdownLabel = CreateFieldLabel(L.MARKET_VALUE_LABEL)

    filterDropdown = CreateFrame("DropdownButton", nil, toolbarFrame, "WowStyle1DropdownTemplate")
    filterDropdown:SetSize(FILTER_PANEL_WIDTH - 26, 26)
    if type(filterDropdown.SetDefaultText) == "function" then filterDropdown:SetDefaultText(L.SELECT) end
    if type(filterDropdown.SetText) == "function" then filterDropdown:SetText(L.SELECT) end
    SetupFilterMenu()

    thresholdDropdown = CreateFrame("DropdownButton", nil, toolbarFrame, "WowStyle1DropdownTemplate")
    thresholdDropdown:SetSize(FILTER_PANEL_WIDTH - 26, 26)
    SetupThresholdMenu()

    searchBox = CreateFrame("EditBox", nil, toolbarFrame, "InputBoxTemplate")
    searchBox:SetSize(FILTER_PANEL_WIDTH - 26, 26)
    searchBox:SetAutoFocus(false)
    searchBox:SetTextInsets(7, 7, 0, 0)
    searchBox:SetText(lastQuery or "")
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus(); StartSearch() end)
    searchBox:SetScript("OnTextChanged", function(self) lastQuery = self:GetText() or ""; MarkFiltersCustom() end)

    searchHint = searchBox:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    searchHint:SetPoint("LEFT", 7, 0)
    searchHint:SetText(L.SEARCH_HINT)
    searchHint:SetShown((lastQuery or "") == "")
    skinFontStrings[#skinFontStrings + 1] = searchHint
    searchBox:SetScript("OnEditFocusGained", function() searchHint:Hide() end)
    searchBox:HookScript("OnEditFocusLost", function(self) searchHint:SetShown((self:GetText() or "") == "") end)
    searchBox:HookScript("OnTextChanged", function(self) searchHint:SetShown((self:GetText() or "") == "" and not self:HasFocus()) end)

    searchButton = CreateFrame("Button", nil, toolbarFrame, "UIPanelButtonTemplate")
    searchButton:SetSize(FILTER_PANEL_WIDTH - 26, 26)
    searchButton:SetText(L.SEARCH)
    searchButton:SetScript("OnClick", StartSearch)

    marketValueDropdown = CreateFrame("DropdownButton", nil, toolbarFrame, "WowStyle1DropdownTemplate")
    marketValueDropdown:SetSize(FILTER_PANEL_WIDTH - 26, 26)
    SetupMarketValueMenu()

    savedDropdown = CreateFrame("DropdownButton", nil, toolbarFrame, "WowStyle1DropdownTemplate")
    savedDropdown:SetSize(FILTER_PANEL_WIDTH - 26, 26)
    SetupSavedSearchMenu()

    saveSearchButton = CreateFrame("Button", nil, toolbarFrame, "UIPanelButtonTemplate")
    saveSearchButton:SetSize(FILTER_PANEL_WIDTH - 26, 26)
    saveSearchButton:SetText(L.SAVE_SEARCH)
    saveSearchButton:SetScript("OnClick", function() StaticPopup_Show(POPUP_KEY) end)

    deleteSearchButton = CreateFrame("Button", nil, toolbarFrame, "UIPanelButtonTemplate")
    deleteSearchButton:SetSize(98, 26)
    deleteSearchButton:SetText(L.DELETE_SAVED)
    deleteSearchButton:SetScript("OnClick", DeleteSelectedSavedSearch)
    deleteSearchButton:Hide()

    UpdateToolbarLayout()

    local savedSearchDivider = toolbarFrame:CreateTexture(nil, "ARTWORK")
    savedSearchDivider:SetHeight(1)
    savedSearchDivider:SetPoint("TOPLEFT", 13, -86)
    savedSearchDivider:SetPoint("TOPRIGHT", -13, -86)
    savedSearchDivider:SetColorTexture(1, 1, 1, 0.10)

    filterSummaryText = toolbarFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    filterSummaryText:SetPoint("TOPLEFT", 13, -331)
    filterSummaryText:SetPoint("TOPRIGHT", -13, -331)
    filterSummaryText:SetHeight(54)
    filterSummaryText:SetJustifyH("LEFT")
    filterSummaryText:SetJustifyV("TOP")
    filterSummaryText:SetWordWrap(true)
    skinFontStrings[#skinFontStrings + 1] = filterSummaryText
    UpdateFilterSummary()

    local saveSearchDivider = toolbarFrame:CreateTexture(nil, "ARTWORK")
    saveSearchDivider:SetHeight(1)
    saveSearchDivider:SetPoint("TOPLEFT", 13, -393)
    saveSearchDivider:SetPoint("TOPRIGHT", -13, -393)
    saveSearchDivider:SetColorTexture(1, 1, 1, 0.10)

    local panelDivider = toolbarFrame:CreateTexture(nil, "ARTWORK")
    panelDivider:SetHeight(1)
    panelDivider:SetPoint("TOPLEFT", 13, -447)
    panelDivider:SetPoint("TOPRIGHT", -13, -447)
    panelDivider:SetColorTexture(1, 1, 1, 0.10)

    scanStatusText = toolbarFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    scanStatusText:SetPoint("BOTTOMLEFT", 13, 44)
    scanStatusText:SetPoint("BOTTOMRIGHT", -13, 44)
    scanStatusText:SetHeight(42)
    scanStatusText:SetJustifyH("LEFT")
    scanStatusText:SetJustifyV("BOTTOM")
    scanStatusText:SetWordWrap(true)
    skinFontStrings[#skinFontStrings + 1] = scanStatusText

    updateScanButton = CreateFrame("Button", nil, toolbarFrame, "UIPanelButtonTemplate")
    updateScanButton:SetHeight(24)
    updateScanButton:SetPoint("BOTTOMLEFT", 13, 10)
    updateScanButton:SetPoint("BOTTOMRIGHT", -13, 10)
    updateScanButton:SetText(L.UPDATE_SCAN)
    updateScanButton:SetScript("OnClick", StartMarketScan)
    UpdateScanStatus()

    resultsFrame = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
    resultsFrame:SetPoint("TOPLEFT", 8, -42)
    resultsFrame:SetPoint("BOTTOMRIGHT", -8, 8)

    resultsThemeOverlay = resultsFrame:CreateTexture(nil, "BACKGROUND", nil, 7)
    resultsThemeOverlay:SetAllPoints()
    resultsThemeOverlay:Hide()

    statusText = resultsFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    statusText:SetPoint("TOPLEFT", 12, -10)
    statusText:SetPoint("RIGHT", resultsFrame, "RIGHT", -12, 0)
    statusText:SetJustifyH("LEFT")
    statusText:SetText(L.READY)
    skinFontStrings[#skinFontStrings + 1] = statusText

    local headerY = -36
    local headers = {
        { text = L.ITEM, x = 42, width = 194, justify = "LEFT" },
        { text = L.CURRENT, x = 245, width = 78, justify = "RIGHT" },
        { text = L.REFERENCE, x = 329, width = 82, justify = "RIGHT" },
        { text = L.PROFIT, x = 417, width = 86, justify = "RIGHT" },
        { text = L.ROI, x = 509, width = 55, justify = "RIGHT", tooltip = L.ROI_DESC },
        { text = L.DIFFERENCE, x = 570, width = 66, justify = "RIGHT", tooltip = L.DIFFERENCE_DESC },
        { text = L.DEPTH, x = 642, width = 76, justify = "RIGHT", tooltip = L.DEPTH_DESC },
    }
    for _, info in ipairs(headers) do
        local headerInfo = info
        local header = CreateFrame("Button", nil, resultsFrame)
        header:SetPoint("TOPLEFT", headerInfo.x, headerY + 3)
        header:SetSize(headerInfo.width, 16)

        local label = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetAllPoints()
        label:SetJustifyH(headerInfo.justify)
        label:SetText(headerInfo.text)
        skinFontStrings[#skinFontStrings + 1] = label

        if headerInfo.tooltip then
            header:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:AddLine(headerInfo.text, 1, 0.82, 0)
                GameTooltip:AddLine(headerInfo.tooltip, 0.78, 0.78, 0.78, true)
                GameTooltip:Show()
            end)
            header:SetScript("OnLeave", GameTooltip_Hide)
        end
    end

    local separator = resultsFrame:CreateTexture(nil, "ARTWORK")
    separator:SetPoint("TOPLEFT", 8, -54)
    separator:SetPoint("TOPRIGHT", -8, -54)
    separator:SetHeight(1)
    separator:SetColorTexture(1, 1, 1, 0.08)

    scrollFrame = CreateFrame("ScrollFrame", nil, resultsFrame)
    scrollFrame:SetPoint("TOPLEFT", 8, -58)
    scrollFrame:SetPoint("BOTTOMRIGHT", -8 - SCROLLBAR_GUTTER, 8)
    scrollFrame:EnableMouseWheel(true)

    scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetWidth(716)
    scrollChild:SetHeight(1)
    scrollFrame:SetScrollChild(scrollChild)
    CreateDealsScrollBar()
    scrollFrame:SetScript("OnSizeChanged", function(self, width)
        if scrollChild and tonumber(width) and width > 0 then scrollChild:SetWidth(width) end
        if RefreshRows then C_Timer.After(0, RefreshRows) end
    end)
    scrollFrame:SetScript("OnMouseWheel", function(_, delta)
        offset = math.max(0, offset - delta * 3)
        RefreshRows()
    end)

    frame:SetScript("OnShow", function()
        if toolbarFrame then toolbarFrame:Show() end
        local currentAPI = API()
        if not euiSkin and currentAPI and type(currentAPI.GetEllesmereSkin) == "function" then euiSkin = currentAPI.GetEllesmereSkin() end
        ApplyEllesmereSkin(euiSkin)
        ApplyToolbarHeaderLayout()
        SetupSavedSearchMenu()
        SetupMarketValueMenu()
        UpdateFilterSummary()
        UpdateScanStatus()
        if scanTicker then scanTicker:Cancel(); scanTicker = nil end
        if C_Timer and type(C_Timer.NewTicker) == "function" then
            scanTicker = C_Timer.NewTicker(1, UpdateScanStatus)
        end
        RefreshRows()
    end)
    frame:SetScript("OnHide", function()
        if toolbarFrame then toolbarFrame:Hide() end
        liveVerifySerial = liveVerifySerial + 1
        liveVerifyRunning = false
        if scanTicker then scanTicker:Cancel(); scanTicker = nil end
    end)

    ApplyEllesmereSkin(euiSkin)
    RefreshRows()
    return frame
end

local function Register()
    if registered then return end
    local api = API()
    if api and type(api.RegisterAuctionHousePage) == "function" then
        registered = api.RegisterAuctionHousePage("deals", {
            label = L.TAB,
            order = 30,
            create = CreatePage,
            refresh = RefreshRows,
        }) == true
    end
end

EnsureDB()

local dealsAPI = type(_G.MarketLensDealsAPI) == "table" and _G.MarketLensDealsAPI or {}
_G.MarketLensDealsAPI = dealsAPI

function dealsAPI.GetMarketValueType()
    dealsMarketValueType = ResolveDealsMarketValueType(dealsMarketValueType)
    return dealsMarketValueType
end

function dealsAPI.GetAvailableMarketValueTypes()
    local result = {}
    for _, value in ipairs(GetAvailableDealsMarketValueTypes()) do
        result[#result + 1] = value
    end
    return result
end

function dealsAPI.GetMarketValueTypeLabel(value)
    return GetDealsMarketValueTypeLabel(value)
end

function dealsAPI.SetMarketValueType(value)
    local resolved = ResolveDealsMarketValueType(value)
    if not resolved then return false end
    dealsMarketValueType = resolved
    SaveDB()
    SetMarketValueDropdownText()
    if UpdateFilterSummary then UpdateFilterSummary() end
    return true
end

local api = API()
if api and type(api.RegisterEllesmereSkinCallback) == "function" then
    api.RegisterEllesmereSkinCallback(function(S)
        euiSkin = S
        ApplyEllesmereSkin(S)
    end)
end

local function HandleMarketDataUpdated(source)
    if source ~= "scanner" then return end
    liveVerifySerial = liveVerifySerial + 1
    liveVerifyRunning = false
    liveVerifyCompleted = 0
    liveVerifyTotal = 0
    searchSerial = searchSerial + 1
    if activeSearchToken then activeSearchToken.cancelled = true end
    activeSearchToken = nil
    wipe(deals)
    offset = 0
    hasSearched = false
    waitingForMetadata = false
    wipe(itemMetaCache)
    ResetPendingItemDataQueue()
    wipe(requestedItemData)
    UpdateScanStatus()
    if frame and frame:IsShown() then
        RefreshRows()
        if statusText then statusText:SetText(L.SCAN_UPDATED) end
    end
end

if api and type(api.RegisterMarketDataUpdateListener) == "function" then
    api.RegisterMarketDataUpdateListener(HandleMarketDataUpdated)
end

local event = CreateFrame("Frame")
event:RegisterEvent("PLAYER_LOGIN")
event:RegisterEvent("AUCTION_HOUSE_SHOW")
event:RegisterEvent("GET_ITEM_INFO_RECEIVED")
event:SetScript("OnEvent", function(_, eventName, arg1)
    Register()
    if eventName == "AUCTION_HOUSE_SHOW" then
        UpdateScanStatus()
        return
    end
    if eventName == "GET_ITEM_INFO_RECEIVED" then
        local itemID = tonumber(arg1)
        local relevant = false
        if itemID then
            relevant = requestedItemData[itemID] == true or itemMetaCache[itemID] ~= nil
            requestedItemData[itemID] = nil
            local meta = itemMetaCache[itemID]
            if meta then meta.fullChecked = nil; GetItemMeta(itemID, nil, false) end
        end

        -- Ignore unrelated item-info traffic. A ReplicateItems scan can cause a
        -- large number of these events and Deals must not redraw for each one.
        if relevant and frame and frame:IsShown() and hasSearched then RefreshRows() end
        if relevant and waitingForMetadata and frame and frame:IsShown() then
            lastMetadataEventAt = type(GetTime) == "function" and GetTime() or 0
            if not metadataRefilterScheduled then
                metadataRefilterScheduled = true
                local function RefilterWhenQuiet()
                    local now = type(GetTime) == "function" and GetTime() or 0
                    if now > 0 and lastMetadataEventAt > 0 and (now - lastMetadataEventAt) < 0.70 then
                        C_Timer.After(0.75, RefilterWhenQuiet)
                        return
                    end
                    metadataRefilterScheduled = false
                    if frame and frame:IsShown() and waitingForMetadata and StartSearch then StartSearch() end
                end
                C_Timer.After(0.75, RefilterWhenQuiet)
            end
        end
    end
end)
