-- MarketLens_Sales 1.7.1 · zhCN 本地化（基准 enUS 1.7.1）
local addonName, ns = ...

local isZh = GetLocale and GetLocale() == "zhCN"
local isGerman = GetLocale and GetLocale() == "deDE"
local L = isZh and {
    TAB = "销售",
    TITLE = "销售",
    DESC = "仅在打开邮箱时从拍卖行邮件中记录销售。",
    INFO_TITLE = "销售",
    INFO_SUBTITLE = "从拍卖行邮件导入的账号通用个人销售历史。",
    INFO_CAPTURE_LABEL = "记录",
    INFO_CAPTURE_DESC = "打开邮箱后，销售就会出现在 MarketLens 中。为了尽可能可靠地识别同名变体和品质等级，MarketLens 会在你挂单时记住物品、品质、数量和价格。不会在后台自动查询任何拍卖或销售。",
    INFO_VALUES_LABEL = "销售价值",
    INFO_VALUES_DESC = "单价是每件物品的销售价格。「扣除拍卖行手续费后」是扣除拍卖行费用后实际剩余的金额。",
    INFO_HISTORY_LABEL = "历史",
    INFO_HISTORY_DESC = "数据按账号保存在本地，也会计入 MarketLens 物品提示中显示的平均销售价格。",
    TODAY = "今天",
    DAYS7 = "7 天",
    DAYS30 = "30 天",
    DAYS90 = "90 天",
    THIS_YEAR = "今年",
    DAYS365 = "365 天",
    ALL_TIME = "全部历史",
    ALL_CHARS = "所有角色",
    PERIOD = "时段",
    CHARACTER = "角色",
    SEARCH = "搜索物品...",
    FILTER_SUMMARY = "%s · %s 件物品 · %s 笔销售",
    ITEM = "物品",
    QTY = "数量",
    UNIT = "单价",
    TOTAL = "扣费后",
    WHEN = "售出时间",
    EMPTY = "尚无销售记录。打开邮箱以导入拍卖行销售。",
    SORT_NEW = "最新优先",
    SORT_OLD = "最旧优先",
    SORT_NET_DESC = "收入最高",
    SORT_NET_ASC = "收入最低",
    SORT_UNIT_DESC = "单价最高",
    SORT_ITEM = "物品 A-Z",
    RESET = "重置历史",
    RESET_CONFIRM = "确定重置本地 MarketLens 销售历史吗？",
} or isGerman and {
    TAB = "Sales",
    TITLE = "Verkäufe",
    DESC = "Verkäufe werden ausschließlich beim Öffnen des Postfachs aus Auktionshaus-Mails erfasst.",
    INFO_TITLE = "Verkäufe",
    INFO_SUBTITLE = "Deine persönliche, accountweite Verkaufshistorie aus Auktionshaus-Mails.",
    INFO_CAPTURE_LABEL = "Erfassung",
    INFO_CAPTURE_DESC = "Verkäufe erscheinen in MarketLens, sobald du dein Postfach öffnest. Damit gleichnamige Varianten und Qualitätsstufen möglichst zuverlässig erkannt werden, merkt sich MarketLens beim Einstellen Item, Qualität, Menge und Preis. Dafür werden keine Auktionen oder Verkäufe automatisch im Hintergrund abgefragt.",
    INFO_VALUES_LABEL = "Verkaufswerte",
    INFO_VALUES_DESC = "Stückpreis zeigt den Verkaufspreis pro Item. „Nach AH-Gebühr“ ist der tatsächlich verbleibende Erlös nach der Auktionshausgebühr.",
    INFO_HISTORY_LABEL = "Historie",
    INFO_HISTORY_DESC = "Die Daten werden accountweit lokal gespeichert und fließen auch in den durchschnittlichen Verkaufspreis im MarketLens-Tooltip ein.",
    TODAY = "Heute",
    DAYS7 = "7 Tage",
    DAYS30 = "30 Tage",
    DAYS90 = "90 Tage",
    THIS_YEAR = "Dieses Jahr",
    DAYS365 = "365 Tage",
    ALL_TIME = "Gesamter Verlauf",
    ALL_CHARS = "Alle Charaktere",
    PERIOD = "Zeitraum",
    CHARACTER = "Charakter",
    SEARCH = "Item suchen...",
    FILTER_SUMMARY = "%s · %s Items · %s Verkäufe",
    ITEM = "Item",
    QTY = "Menge",
    UNIT = "Stückpreis",
    TOTAL = "Nach AH-Gebühr",
    WHEN = "Verkauft",
    EMPTY = "Noch keine Verkäufe erfasst. Öffne dein Postfach, um Auktionshaus-Verkäufe einzulesen.",
    SORT_NEW = "Neueste zuerst", SORT_OLD = "Älteste zuerst", SORT_NET_DESC = "Höchster Erlös", SORT_NET_ASC = "Niedrigster Erlös",
    SORT_UNIT_DESC = "Höchster Stückpreis", SORT_ITEM = "Item A-Z", RESET = "Verlauf zurücksetzen", RESET_CONFIRM = "Lokalen MarketLens-Verkaufsverlauf wirklich zurücksetzen?",
} or {
    TAB = "Sales",
    TITLE = "Sales",
    DESC = "Sales are recorded exclusively from Auction House mail when you open your mailbox.",
    INFO_TITLE = "Sales",
    INFO_SUBTITLE = "Your personal account-wide sales history imported from Auction House mail.",
    INFO_CAPTURE_LABEL = "Capture",
    INFO_CAPTURE_DESC = "Sales appear in MarketLens when you open your mailbox. To identify same-name variants and quality ranks as reliably as possible, MarketLens remembers the item, quality, quantity and price when you post it. No auctions or sales are queried automatically in the background.",
    INFO_VALUES_LABEL = "Sale values",
    INFO_VALUES_DESC = "Unit price is the sale price per item. 'After AH cut' is the amount remaining after the Auction House fee.",
    INFO_HISTORY_LABEL = "History",
    INFO_HISTORY_DESC = "Data is stored locally account-wide and also contributes to the average sale price shown in MarketLens item tooltips.",
    TODAY = "Today",
    DAYS7 = "7 days",
    DAYS30 = "30 days",
    DAYS90 = "90 days",
    THIS_YEAR = "This year",
    DAYS365 = "365 days",
    ALL_TIME = "All history",
    ALL_CHARS = "All characters",
    PERIOD = "Period",
    CHARACTER = "Character",
    SEARCH = "Search item...",
    FILTER_SUMMARY = "%s · %s items · %s sales",
    ITEM = "Item",
    QTY = "Quantity",
    UNIT = "Unit price",
    TOTAL = "After AH cut",
    WHEN = "Sold",
    EMPTY = "No sales recorded yet. Open your mailbox to import Auction House sales.",
    SORT_NEW = "Newest first", SORT_OLD = "Oldest first", SORT_NET_DESC = "Highest revenue", SORT_NET_ASC = "Lowest revenue",
    SORT_UNIT_DESC = "Highest unit price", SORT_ITEM = "Item A-Z", RESET = "Reset history", RESET_CONFIRM = "Really reset the local MarketLens sales history?",
}

local frame, contentOverlay, listFrame, listOverlay, scrollFrame, scrollChild, emptyText
local sortDropdown, resetButton, infoButton, scrollTrack, scrollThumb, scrollThumbTexture
local periodDropdown, characterDropdown, searchBox, filteredSummary
local metricCards = {}
local metricToday, metric7, metric30
local rows, offset = {}, 0
local salesView = {}
local sortMode = "newest"
local periodMode = "30d"
local characterFilter = "all"
local registered = false
local mailboxOpen = false
local euiSkin
local euiLooksHooked = false
local skinFontStrings = {}
local ROW_HEIGHT = 38
local LEGACY_DUPLICATE_TOLERANCE = 120
local MAIL_MATCH_TOLERANCE = 5 * 60
local resolutionByName = {}
local resolutionDirty = true
local itemInfoRefreshScheduled = false
local lastItemInfoEventAt = 0
local MigrateMailDedup
local postingHooksInstalled = false
local pendingPosts = {}
local createdAuctionIDs = {}
local createdFlushScheduled = false
local createdFlushRetry = 0
local pendingMultiSellExpected
local POST_LEDGER_RETENTION = 35 * 86400
local POST_MATCH_WINDOW = 4 * 86400
local SOLD_HINT_RETENTION = 7 * 86400

local FALLBACK_THEME = {
    id = "blizzard",
    contentOverlay = { 0, 0, 0, 0 },
    insetOverlay = { 0, 0, 0, 0 },
    row = { 1, 1, 1, 0.02 },
}

local function API()
    return type(_G.MarketLensAPI) == "table" and _G.MarketLensAPI or nil
end

local function IsCharacterExcluded(characterKey)
    local api = API()
    return api and type(api.IsCharacterExcluded) == "function" and api.IsCharacterExcluded(characterKey) == true or false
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

local function ApplyTheme()
    local theme = GetTheme()
    local nativeEUI = IsEllesmereSkinEnabled()
    local ellesmere = theme.id == "ellesmere"

    if contentOverlay then
        SetTextureColor(contentOverlay, theme.contentOverlay or FALLBACK_THEME.contentOverlay)
        contentOverlay:SetShown(ellesmere and not nativeEUI)
    end
    if listOverlay then
        SetTextureColor(listOverlay, theme.insetOverlay or FALLBACK_THEME.insetOverlay)
        listOverlay:SetShown(ellesmere and not nativeEUI)
    end
    for _, card in ipairs(metricCards) do
        if card.overlay then
            SetTextureColor(card.overlay, theme.insetOverlay or FALLBACK_THEME.insetOverlay)
            card.overlay:SetShown(ellesmere and not nativeEUI)
        end
    end
    -- Keep Ledger-style alternating backgrounds across skin/theme refreshes.
    -- The visible row pool is recycled, so each row's alpha is updated
    -- from its absolute (filtered) position while painting the list.
    for _, row in ipairs(rows) do
        if row.bg then row.bg:SetColorTexture(1, 1, 1, row._baseAlpha or .035) end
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

    for _, card in ipairs(metricCards) do
        if type(euiSkin.Inset) == "function" then euiSkin.Inset(card.frame) end
        if type(euiSkin.Panel) == "function" then euiSkin.Panel(card.frame, { inset = true }) end
    end
    if listFrame then
        if type(euiSkin.Inset) == "function" then euiSkin.Inset(listFrame) end
        if type(euiSkin.Panel) == "function" then euiSkin.Panel(listFrame, { inset = true }) end
    end
    if sortDropdown and type(euiSkin.Dropdown) == "function" then euiSkin.Dropdown(sortDropdown) end
    if periodDropdown and type(euiSkin.Dropdown) == "function" then euiSkin.Dropdown(periodDropdown) end
    if characterDropdown and type(euiSkin.Dropdown) == "function" then euiSkin.Dropdown(characterDropdown) end
    if resetButton and type(euiSkin.Button) == "function" then euiSkin.Button(resetButton) end
    if searchBox and type(euiSkin.EditBox) == "function" then euiSkin.EditBox(searchBox) end

    if type(euiSkin.Font) == "function" then
        for _, fontString in ipairs(skinFontStrings) do euiSkin.Font(fontString) end
    end
    if type(euiSkin.SquareIcon) == "function" then
        for _, row in ipairs(rows) do if row.icon then euiSkin.SquareIcon(row.icon) end end
    end

    if not euiLooksHooked and type(euiSkin.OnLooksChanged) == "function" then
        euiLooksHooked = true
        euiSkin.OnLooksChanged(function() ApplyTheme() end)
    end
    ApplyTheme()
end

local function NormalizeName(name)
    name = tostring(name or "")
    name = name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    name = name:gsub("%s+", " "):match("^%s*(.-)%s*$") or ""
    return name:lower()
end

local function AddAggregate(bucket, quantity, gross, net)
    if type(bucket) ~= "table" then return end
    quantity = math.max(0, tonumber(quantity) or 0)
    gross = math.max(0, tonumber(gross) or 0)
    net = math.max(0, tonumber(net) or 0)
    bucket.quantity = (tonumber(bucket.quantity) or 0) + quantity
    bucket.totalGross = (tonumber(bucket.totalGross) or 0) + gross
    bucket.totalNet = (tonumber(bucket.totalNet) or 0) + net
    bucket.sales = (tonumber(bucket.sales) or 0) + 1
end

local function RebuildStats()
    MarketLensSalesDB.statsByExactKey = {}
    MarketLensSalesDB.statsByItemID = {}
    MarketLensSalesDB.unresolvedStatsByName = {}
    for _, sale in ipairs(MarketLensSalesDB.sales or {}) do
        if not IsCharacterExcluded(sale.sourceCharacter) then
        local itemID = tonumber(sale.itemID)
        local exactKey = type(sale.exactKey) == "string" and sale.exactKey or nil
        if not exactKey and itemID and sale.itemLink then
            local api = API()
            local identity = api and type(api.GetItemIdentity) == "function" and api.GetItemIdentity(sale.itemLink, itemID) or nil
            exactKey = identity and identity.exactKey or nil
            sale.exactKey = exactKey
        end
        if itemID then
            if exactKey then
                local exact = MarketLensSalesDB.statsByExactKey[exactKey] or {}
                MarketLensSalesDB.statsByExactKey[exactKey] = exact
                AddAggregate(exact, sale.quantity, sale.gross, sale.net)
            end
            local key = tostring(itemID)
            local bucket = MarketLensSalesDB.statsByItemID[key] or {}
            MarketLensSalesDB.statsByItemID[key] = bucket
            AddAggregate(bucket, sale.quantity, sale.gross, sale.net)
        else
            local key = NormalizeName(sale.itemName)
            if key ~= "" then
                local bucket = MarketLensSalesDB.unresolvedStatsByName[key] or {}
                MarketLensSalesDB.unresolvedStatsByName[key] = bucket
                AddAggregate(bucket, sale.quantity, sale.gross, sale.net)
            end
        end
        end
    end
    MarketLensSalesDB.statsVersion = 3
end

local function EnsureDB()
    MarketLensSalesDB = type(MarketLensSalesDB) == "table" and MarketLensSalesDB or {}
    MarketLensSalesDB.version = 8
    MarketLensSalesDB.sales = type(MarketLensSalesDB.sales) == "table" and MarketLensSalesDB.sales or {}
    MarketLensSalesDB.processed = type(MarketLensSalesDB.processed) == "table" and MarketLensSalesDB.processed or {}
    MarketLensSalesDB.mailDedup = type(MarketLensSalesDB.mailDedup) == "table" and MarketLensSalesDB.mailDedup or {}
    MarketLensSalesDB.statsByExactKey = type(MarketLensSalesDB.statsByExactKey) == "table" and MarketLensSalesDB.statsByExactKey or {}
    MarketLensSalesDB.statsByItemID = type(MarketLensSalesDB.statsByItemID) == "table" and MarketLensSalesDB.statsByItemID or {}
    MarketLensSalesDB.unresolvedStatsByName = type(MarketLensSalesDB.unresolvedStatsByName) == "table" and MarketLensSalesDB.unresolvedStatsByName or {}
    MarketLensSalesDB.postedAuctions = type(MarketLensSalesDB.postedAuctions) == "table" and MarketLensSalesDB.postedAuctions or {}
    MarketLensSalesDB.soldAuctionHints = type(MarketLensSalesDB.soldAuctionHints) == "table" and MarketLensSalesDB.soldAuctionHints or {}
    MarketLensSalesDB.activeAuctions = nil
    sortMode = type(MarketLensSalesDB.sortMode) == "string" and MarketLensSalesDB.sortMode or "newest"
    periodMode = type(MarketLensSalesDB.periodMode) == "string" and MarketLensSalesDB.periodMode or "30d"
    characterFilter = type(MarketLensSalesDB.characterFilter) == "string" and MarketLensSalesDB.characterFilter or "all"
    MigrateMailDedup()
    if tonumber(MarketLensSalesDB.statsVersion) ~= 3 then RebuildStats() end
end

local function Money(value)
    local api = API()
    return api and api.FormatMoney and api.FormatMoney(value) or tostring(value or "-")
end

local function CountText(value)
    value = math.floor((tonumber(value) or 0) + 0.5)
    return BreakUpLargeNumbers and BreakUpLargeNumbers(value) or tostring(value)
end

local function CurrentCharacterKey()
    local name, realm
    if UnitFullName then name, realm = UnitFullName("player") end
    name = name or (UnitName and UnitName("player")) or "?"
    realm = realm or (GetRealmName and GetRealmName()) or "?"
    return tostring(name) .. "-" .. tostring(realm)
end

local function IsCurrentCharacterExcluded()
    return IsCharacterExcluded(CurrentCharacterKey())
end

local function CopyItemKey(itemKey)
    if type(itemKey) ~= "table" then return nil end
    return {
        itemID = tonumber(itemKey.itemID) or 0,
        itemLevel = tonumber(itemKey.itemLevel) or 0,
        itemSuffix = tonumber(itemKey.itemSuffix) or 0,
        battlePetSpeciesID = tonumber(itemKey.battlePetSpeciesID) or 0,
    }
end

local function GetExactItemKey(itemLink, itemID)
    local api = API()
    if api and type(api.GetItemIdentity) == "function" then
        local ok, identity = pcall(api.GetItemIdentity, itemLink, itemID)
        if ok and type(identity) == "table" and type(identity.exactKey) == "string" then return identity.exactKey end
    end
    return itemID and tostring(itemID) or nil
end

local function QualityAtlasFromInfo(info)
    if type(info) ~= "table" then return nil end
    for _, field in ipairs({ "iconChat", "iconSmall", "iconInventory", "icon" }) do
        local atlas = info[field]
        if type(atlas) == "string" and atlas ~= "" then return atlas end
    end
    return nil
end

local function FallbackQualityAtlas(quality)
    quality = tonumber(quality)
    if not quality or quality <= 0 then return nil end
    local atlas = "Professions-ChatIcon-Quality-Tier" .. tostring(math.floor(quality))
    if C_Texture and type(C_Texture.GetAtlasInfo) == "function" then
        local ok, info = pcall(C_Texture.GetAtlasInfo, atlas)
        if ok and info then return atlas end
        return nil
    end
    return atlas
end

local function GetCraftingQualityInfo(itemLink, itemID)
    if not C_TradeSkillUI then return nil end

    -- Mirror Blizzard's Auction House display logic: profession quality is
    -- resolved from the concrete itemID first. Quality-ranked commodities such
    -- as oils use separate itemIDs per rank, so the numeric ID is the most
    -- stable identity after the original bag ItemLocation no longer exists.
    -- Keep the full hyperlink as a secondary probe for non-standard variants.
    local probes = {}
    itemID = tonumber(itemID)
    if itemID and itemID > 0 then probes[#probes + 1] = itemID end
    if type(itemLink) == "string" and itemLink ~= "" then probes[#probes + 1] = itemLink end

    local function QueryInfo(funcName, itemInfo)
        local func = C_TradeSkillUI[funcName]
        if type(func) ~= "function" then return nil end
        local ok, value = pcall(func, itemInfo)
        if not ok or type(value) ~= "table" then return nil end
        local quality = tonumber(value.quality)
        if not quality or quality <= 0 then return nil end
        value.iconChat = QualityAtlasFromInfo(value) or FallbackQualityAtlas(quality)
        return value
    end

    for _, itemInfo in ipairs(probes) do
        local value = QueryInfo("GetItemReagentQualityInfo", itemInfo)
        if value then return value end
        value = QueryInfo("GetItemCraftedQualityInfo", itemInfo)
        if value then return value end
    end

    -- The older ByItemInfo helpers are still useful as a fallback if the item
    -- data cache can provide the rank but the richer CraftingQualityInfo call
    -- is temporarily unavailable. Synthesize only the badge metadata; the
    -- exact item identity still comes from the posting ledger.
    local byInfoNames = {
        "GetItemReagentQualityByItemInfo",
        "GetItemCraftedQualityByItemInfo",
    }
    for _, itemInfo in ipairs(probes) do
        for _, funcName in ipairs(byInfoNames) do
            local func = C_TradeSkillUI[funcName]
            if type(func) == "function" then
                local ok, quality = pcall(func, itemInfo)
                quality = ok and tonumber(quality) or nil
                if quality and quality > 0 then
                    return { quality = quality, iconChat = FallbackQualityAtlas(quality) }
                end
            end
        end
    end
    return nil
end

local function RefreshCraftingQuality(target, itemLink, itemID)
    if type(target) ~= "table" then return nil end
    local info = GetCraftingQualityInfo(itemLink, itemID)
    if info then
        target.craftingQuality = tonumber(info.quality) or target.craftingQuality
        target.craftingQualityAtlas = QualityAtlasFromInfo(info)
            or FallbackQualityAtlas(target.craftingQuality)
            or target.craftingQualityAtlas
        target.craftingQualityChecked = true
    elseif tonumber(target.craftingQuality) and not target.craftingQualityAtlas then
        target.craftingQualityAtlas = FallbackQualityAtlas(target.craftingQuality)
        target.craftingQualityChecked = true
    else
        -- A normal, non-quality item is a valid result. Remember that it has
        -- already been probed once item data is cached instead of repeating the
        -- profession-quality lookup on every row refresh.
        local concreteID = tonumber(itemID)
        local cached = concreteID == nil
        if concreteID and C_Item and type(C_Item.IsItemDataCachedByID) == "function" then
            local ok, value = pcall(C_Item.IsItemDataCachedByID, concreteID)
            cached = ok and value == true
        elseif concreteID and C_Item and type(C_Item.GetItemInfo) == "function" then
            cached = C_Item.GetItemInfo(concreteID) ~= nil
        end
        if cached then target.craftingQualityChecked = true end
    end

    -- Do not erase a quality that was captured while the item was still in the
    -- player's bag. Owned-auction refreshes and Sales rendering can happen
    -- after that item data is no longer cached; clearing here caused valid
    -- quality badges to disappear before the seller mail was imported.
    return info
end

local function CleanupPostedAuctions()
    EnsureDB()
    local cutoff = time() - POST_LEDGER_RETENTION
    for key, posting in pairs(MarketLensSalesDB.postedAuctions or {}) do
        if type(posting) ~= "table" or (tonumber(posting.postedAt) or 0) < cutoff then
            MarketLensSalesDB.postedAuctions[key] = nil
        end
    end

    local hintCutoff = time() - SOLD_HINT_RETENTION
    for auctionID, seenAt in pairs(MarketLensSalesDB.soldAuctionHints or {}) do
        if (tonumber(seenAt) or 0) < hintCutoff then
            MarketLensSalesDB.soldAuctionHints[auctionID] = nil
        end
    end
end

local function PostingAuctionIDs(posting)
    local result = {}
    if type(posting) ~= "table" then return result end
    if type(posting.auctionIDs) == "table" then
        for _, value in ipairs(posting.auctionIDs) do
            local auctionID = tonumber(value)
            if auctionID and auctionID > 0 then result[#result + 1] = auctionID end
        end
    elseif tonumber(posting.auctionID) then
        result[1] = tonumber(posting.auctionID)
    end
    return result
end

local function PostingHasAuctionID(posting, auctionID)
    auctionID = tonumber(auctionID)
    if not auctionID then return false end
    for _, value in ipairs(PostingAuctionIDs(posting)) do
        if value == auctionID then return true end
    end
    return false
end

local function RememberSoldAuction(auctionID)
    auctionID = tonumber(auctionID)
    if not auctionID or auctionID <= 0 then return end
    EnsureDB()
    MarketLensSalesDB.soldAuctionHints[tostring(auctionID)] = time()
end

local function HasSoldAuctionHint(posting, soldAt)
    if type(posting) ~= "table" then return false end
    soldAt = tonumber(soldAt) or time()
    for _, auctionID in ipairs(PostingAuctionIDs(posting)) do
        local seenAt = tonumber(MarketLensSalesDB.soldAuctionHints and MarketLensSalesDB.soldAuctionHints[tostring(auctionID)])
        if seenAt and math.abs(soldAt - seenAt) <= POST_MATCH_WINDOW then
            return true
        end
    end
    return false
end

local function DurationSeconds(duration)
    duration = tonumber(duration)
    if duration == 1 then return 12 * 3600 end
    if duration == 2 then return 24 * 3600 end
    if duration == 3 then return 48 * 3600 end
    return 48 * 3600
end

local function PrunePendingPosts()
    local cutoff = time() - 30
    local kept = {}
    for _, posting in ipairs(pendingPosts) do
        if type(posting) == "table" and (tonumber(posting.capturedAt) or 0) >= cutoff then
            kept[#kept + 1] = posting
        end
    end
    pendingPosts = kept
end

local function PendingPostMatches(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    if NormalizeName(a.sourceCharacter) ~= NormalizeName(b.sourceCharacter) then return false end
    if (a.isCommodity == true) ~= (b.isCommodity == true) then return false end
    if math.max(1, tonumber(a.quantity) or 1) ~= math.max(1, tonumber(b.quantity) or 1) then return false end
    if math.floor(tonumber(a.unitPrice) or 0) ~= math.floor(tonumber(b.unitPrice) or 0) then return false end
    if math.floor(tonumber(a.bidPrice) or 0) ~= math.floor(tonumber(b.bidPrice) or 0) then return false end
    if math.floor(tonumber(a.buyoutPrice) or 0) ~= math.floor(tonumber(b.buyoutPrice) or 0) then return false end

    if a.exactKey and b.exactKey then return a.exactKey == b.exactKey end
    if tonumber(a.itemID) and tonumber(b.itemID) then return tonumber(a.itemID) == tonumber(b.itemID) end
    return NormalizeName(a.itemName) ~= "" and NormalizeName(a.itemName) == NormalizeName(b.itemName)
end

local function BuildPendingPost(itemLocation, duration, quantity, unitPrice, isCommodity, bidPrice, buyoutPrice)
    if not itemLocation or not itemLocation.IsValid or not itemLocation:IsValid() then return nil end
    local itemID = C_Item and C_Item.GetItemID and C_Item.GetItemID(itemLocation) or nil
    local itemLink = C_Item and C_Item.GetItemLink and C_Item.GetItemLink(itemLocation) or nil
    local itemName = C_Item and C_Item.GetItemName and C_Item.GetItemName(itemLocation) or nil
    local icon = C_Item and C_Item.GetItemIcon and C_Item.GetItemIcon(itemLocation) or nil
    local itemQuality = C_Item and C_Item.GetItemQuality and C_Item.GetItemQuality(itemLocation) or nil
    local itemKey = C_AuctionHouse and C_AuctionHouse.GetItemKeyFromItem and C_AuctionHouse.GetItemKeyFromItem(itemLocation) or nil
    local craftingQuality = GetCraftingQualityInfo(itemLink, itemID)

    return {
        capturedAt = time(),
        sourceCharacter = CurrentCharacterKey(),
        itemID = tonumber(itemID),
        itemLink = itemLink,
        itemName = itemName,
        icon = tonumber(icon),
        itemQuality = tonumber(itemQuality),
        itemKey = CopyItemKey(itemKey),
        exactKey = GetExactItemKey(itemLink, itemID),
        craftingQuality = craftingQuality and tonumber(craftingQuality.quality) or nil,
        craftingQualityAtlas = craftingQuality and craftingQuality.iconChat or nil,
        quantity = math.max(1, math.floor(tonumber(quantity) or 1)),
        duration = tonumber(duration),
        unitPrice = math.max(0, math.floor(tonumber(unitPrice) or 0)),
        bidPrice = math.max(0, math.floor(tonumber(bidPrice) or 0)),
        buyoutPrice = math.max(0, math.floor(tonumber(buyoutPrice) or 0)),
        isCommodity = isCommodity == true,
    }
end

local function CapturePost(itemLocation, duration, quantity, unitPrice, isCommodity, bidPrice, buyoutPrice, captureStage)
    local posting = BuildPendingPost(itemLocation, duration, quantity, unitPrice, isCommodity, bidPrice, buyoutPrice)
    if not posting then return end

    PrunePendingPosts()

    if not posting.isCommodity and tonumber(pendingMultiSellExpected) and tonumber(pendingMultiSellExpected) > 0 then
        posting.expectedAuctionCount = math.max(1, math.floor(tonumber(pendingMultiSellExpected)))
        pendingMultiSellExpected = nil
    end

    if captureStage == "confirm" then
        for index = #pendingPosts, 1, -1 do
            local existing = pendingPosts[index]
            if PendingPostMatches(existing, posting) then
                posting.expectedAuctionCount = posting.expectedAuctionCount or existing.expectedAuctionCount
                pendingPosts[index] = posting
                return
            end
        end
    end

    pendingPosts[#pendingPosts + 1] = posting
end

local function EnrichPostingFromAuctionInfo(posting, auctionID)
    if type(posting) ~= "table" then return end
    auctionID = tonumber(auctionID)

    if auctionID and C_AuctionHouse and type(C_AuctionHouse.GetAuctionInfoByID) == "function" then
        local ok, info = pcall(C_AuctionHouse.GetAuctionInfoByID, auctionID)
        if ok and type(info) == "table" then
            posting.itemLink = info.itemLink or posting.itemLink
            posting.itemKey = CopyItemKey(info.itemKey) or posting.itemKey
            if posting.itemKey and tonumber(posting.itemKey.itemID) and tonumber(posting.itemKey.itemID) > 0 then
                posting.itemID = tonumber(posting.itemKey.itemID)
            end
            if (not posting.buyoutPrice or posting.buyoutPrice <= 0) and tonumber(info.buyoutAmount) then
                posting.buyoutPrice = tonumber(info.buyoutAmount)
            end
            if (not posting.bidPrice or posting.bidPrice <= 0) and tonumber(info.minBid) then
                posting.bidPrice = tonumber(info.minBid)
            end
        end
    end

    if not posting.itemName or not posting.itemLink or not posting.icon or posting.itemQuality == nil then
        local getter = C_Item and C_Item.GetItemInfo
        if type(getter) == "function" then
            local ok, name, link, quality, _, _, _, _, _, _, icon = pcall(getter, posting.itemLink or posting.itemID or 0)
            if ok then
                posting.itemName = name or posting.itemName
                posting.itemLink = link or posting.itemLink
                posting.itemQuality = tonumber(quality) or posting.itemQuality
                posting.icon = tonumber(icon) or posting.icon
            end
        end
    end

    posting.exactKey = GetExactItemKey(posting.itemLink, posting.itemID) or posting.exactKey
    RefreshCraftingQuality(posting, posting.itemLink, posting.itemID)
end

local function CommitPostedAuction(posting, auctionIDs)
    if type(posting) ~= "table" then return end
    EnsureDB()
    CleanupPostedAuctions()

    auctionIDs = type(auctionIDs) == "table" and auctionIDs or {}
    local cleanedIDs = {}
    for _, value in ipairs(auctionIDs) do
        local auctionID = tonumber(value)
        if auctionID and auctionID > 0 then cleanedIDs[#cleanedIDs + 1] = auctionID end
    end

    for _, auctionID in ipairs(cleanedIDs) do
        EnrichPostingFromAuctionInfo(posting, auctionID)
    end
    if #cleanedIDs == 0 then EnrichPostingFromAuctionInfo(posting, nil) end

    posting.auctionIDs = cleanedIDs
    posting.auctionID = cleanedIDs[1]
    posting.postedAt = tonumber(posting.postedAt) or time()
    posting.expiresAt = tonumber(posting.expiresAt) or (posting.postedAt + DurationSeconds(posting.duration))
    posting.remainingQuantity = math.max(1, tonumber(posting.quantity) or 1)
    posting.matchedQuantity = 0
    posting.saleEligible = true

    local key = posting.auctionID and tostring(posting.auctionID) or table.concat({
        "post", NormalizeName(posting.sourceCharacter), NormalizeName(posting.itemName),
        tostring(posting.postedAt), tostring(posting.unitPrice), tostring(posting.quantity), tostring(posting.capturedAt or 0)
    }, ":")
    MarketLensSalesDB.postedAuctions[key] = posting
end

-- If the secure post hook runs after the posted bag slot has already become
-- invalid (common for single non-commodity items), rebuild the ledger entry
-- from the auctionID emitted by AUCTION_HOUSE_AUCTION_CREATED. This is a local
-- read of Blizzard's already available owned-auction data and does not start an
-- Auction House search or background scan.
local function BuildPostingFromCreatedAuction(auctionID)
    auctionID = tonumber(auctionID)
    if not auctionID or auctionID <= 0 then return nil end

    local info
    if C_AuctionHouse and type(C_AuctionHouse.GetOwnedAuctions) == "function" then
        local ok, owned = pcall(C_AuctionHouse.GetOwnedAuctions)
        if ok and type(owned) == "table" then
            for _, candidate in ipairs(owned) do
                if type(candidate) == "table" and tonumber(candidate.auctionID) == auctionID then
                    info = candidate
                    break
                end
            end
        end
    end

    if not info and C_AuctionHouse and type(C_AuctionHouse.GetAuctionInfoByID) == "function" then
        local ok, candidate = pcall(C_AuctionHouse.GetAuctionInfoByID, auctionID)
        if ok and type(candidate) == "table" then info = candidate end
    end
    if type(info) ~= "table" then return nil end

    local itemKey = CopyItemKey(info.itemKey)
    local itemID = itemKey and tonumber(itemKey.itemID) or nil
    local itemLink = info.itemLink
    local itemName, itemQuality, icon
    local getter = C_Item and C_Item.GetItemInfo
    if type(getter) == "function" then
        local ok, name, link, quality, _, _, _, _, _, _, resolvedIcon = pcall(getter, itemLink or itemID or 0)
        if ok then
            itemName = name
            itemLink = link or itemLink
            itemQuality = tonumber(quality)
            icon = tonumber(resolvedIcon)
        end
    end

    -- Without at least an item identity the fallback would be unsafe for later
    -- mail matching. Keep retrying instead of creating a generic ledger row.
    if not itemID and not itemLink then return nil end

    local now = time()
    local buyout = math.max(0, math.floor(tonumber(info.buyoutAmount) or 0))
    local bid = math.max(0, math.floor(tonumber(info.minBid or info.bidAmount) or 0))
    local timeLeft = tonumber(info.timeLeftSeconds)
    local quantity = math.max(1, math.floor(tonumber(info.quantity) or 1))
    local craftingQuality = GetCraftingQualityInfo(itemLink, itemID)

    return {
        capturedAt = now,
        postedAt = now,
        expiresAt = timeLeft and timeLeft > 0 and (now + timeLeft) or nil,
        sourceCharacter = CurrentCharacterKey(),
        itemID = itemID,
        itemLink = itemLink,
        itemName = itemName,
        icon = icon,
        itemQuality = itemQuality,
        itemKey = itemKey,
        exactKey = GetExactItemKey(itemLink, itemID),
        craftingQuality = craftingQuality and tonumber(craftingQuality.quality) or nil,
        craftingQualityAtlas = craftingQuality and craftingQuality.iconChat or nil,
        quantity = quantity,
        duration = nil,
        unitPrice = buyout > 0 and buyout or bid,
        bidPrice = bid,
        buyoutPrice = buyout,
        -- The owned-auction structure does not expose commodity status. Nil is
        -- deliberately treated as unknown during matching rather than guessed.
        isCommodity = nil,
        createdEventFallback = true,
    }
end

local function CommitCreatedAuctionFallback(auctionID)
    auctionID = tonumber(auctionID)
    if not auctionID then return false end
    EnsureDB()

    for _, posting in pairs(MarketLensSalesDB.postedAuctions or {}) do
        if type(posting) == "table" and PostingHasAuctionID(posting, auctionID) then return true end
    end

    local posting = BuildPostingFromCreatedAuction(auctionID)
    if not posting then return false end
    CommitPostedAuction(posting, { auctionID })
    return true
end

local function PendingMatchesCreatedAuction(posting, auctionID)
    if type(posting) ~= "table" then return false end
    local created = BuildPostingFromCreatedAuction(auctionID)
    if type(created) ~= "table" then return true end -- identity not available yet; keep FIFO as fallback

    if posting.exactKey and created.exactKey and posting.exactKey ~= created.exactKey then return false end

    local aKey, bKey = posting.itemKey, created.itemKey
    if type(aKey) == "table" and type(bKey) == "table" then
        if tonumber(aKey.itemID) and tonumber(bKey.itemID) and tonumber(aKey.itemID) ~= tonumber(bKey.itemID) then return false end
        if tonumber(aKey.itemLevel or 0) ~= tonumber(bKey.itemLevel or 0) then return false end
        if tonumber(aKey.itemSuffix or 0) ~= tonumber(bKey.itemSuffix or 0) then return false end
        if tonumber(aKey.battlePetSpeciesID or 0) ~= tonumber(bKey.battlePetSpeciesID or 0) then return false end
    elseif tonumber(posting.itemID) and tonumber(created.itemID) and tonumber(posting.itemID) ~= tonumber(created.itemID) then
        return false
    end

    local pendingPrices = { posting.unitPrice, posting.buyoutPrice, posting.bidPrice }
    local createdPrices = { created.unitPrice, created.buyoutPrice, created.bidPrice }
    local hasPendingPrice, hasCreatedPrice, priceMatch = false, false, false
    for _, pendingPrice in ipairs(pendingPrices) do
        pendingPrice = math.floor(tonumber(pendingPrice) or 0)
        if pendingPrice > 0 then
            hasPendingPrice = true
            for _, createdPrice in ipairs(createdPrices) do
                createdPrice = math.floor(tonumber(createdPrice) or 0)
                if createdPrice > 0 then
                    hasCreatedPrice = true
                    local quantity = math.max(1, tonumber(posting.quantity) or 1)
                    if pendingPrice == createdPrice or pendingPrice * quantity == createdPrice or createdPrice * quantity == pendingPrice then
                        priceMatch = true
                    end
                end
            end
        end
    end
    if hasPendingPrice and hasCreatedPrice and not priceMatch then return false end

    return true
end

local function ScheduleCreatedAuctionFlush()
    if createdFlushScheduled then return end
    createdFlushScheduled = true

    local function Run()
        createdFlushScheduled = false
        PrunePendingPosts()

        while #createdAuctionIDs > 0 and #pendingPosts > 0 do
            local posting = pendingPosts[1]
            local expected = math.max(1, math.floor(tonumber(posting.expectedAuctionCount) or 1))
            local age = time() - (tonumber(posting.capturedAt) or time())

            -- A cancelled price-warning/confirmation can leave an old secure-hook
            -- capture behind. Verify the created auction identity before binding
            -- the auctionID so a later post cannot inherit the wrong item/quality.
            if not PendingMatchesCreatedAuction(posting, createdAuctionIDs[1]) then
                table.remove(pendingPosts, 1)
            else
                if #createdAuctionIDs < expected and age < 2 then
                    createdFlushScheduled = true
                    if C_Timer and type(C_Timer.After) == "function" then
                        C_Timer.After(0.05, Run)
                    end
                    return
                end

                table.remove(pendingPosts, 1)
                local ids = {}
                local take = math.min(expected, #createdAuctionIDs)
                for _ = 1, take do
                    ids[#ids + 1] = table.remove(createdAuctionIDs, 1)
                end
                CommitPostedAuction(posting, ids)
            end
        end

        if #createdAuctionIDs > 0 and #pendingPosts == 0 then
            createdFlushRetry = (tonumber(createdFlushRetry) or 0) + 1
            if createdFlushRetry <= 20 and C_Timer and type(C_Timer.After) == "function" then
                createdFlushScheduled = true
                C_Timer.After(0.05, Run)
            else
                -- The post hook may have lost the ItemLocation after Blizzard
                -- removed the item from the bag. Preserve those created IDs by
                -- rebuilding their ledger entries from owned-auction data.
                local unresolved = {}
                for _, auctionID in ipairs(createdAuctionIDs) do unresolved[#unresolved + 1] = auctionID end
                wipe(createdAuctionIDs)
                for _, auctionID in ipairs(unresolved) do CommitCreatedAuctionFallback(auctionID) end
                createdFlushRetry = 0
            end
        else
            createdFlushRetry = 0
        end
    end

    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(0, Run)
    else
        Run()
    end
end

local function QueueCreatedAuction(auctionID)
    auctionID = tonumber(auctionID)
    if not auctionID or auctionID <= 0 then return end
    createdAuctionIDs[#createdAuctionIDs + 1] = auctionID
    ScheduleCreatedAuctionFlush()
end

local function FindPostingByAuctionID(auctionID)
    auctionID = tonumber(auctionID)
    if not auctionID then return nil end
    EnsureDB()
    for _, posting in pairs(MarketLensSalesDB.postedAuctions or {}) do
        if type(posting) == "table" and PostingHasAuctionID(posting, auctionID) then
            return posting
        end
    end
    return nil
end

local function MarkPostedAuctionInactive(auctionID, reason)
    auctionID = tonumber(auctionID)
    local posting = FindPostingByAuctionID(auctionID)
    if not posting then return end

    local ids = PostingAuctionIDs(posting)
    if #ids <= 1 then
        posting.saleEligible = false
        posting.inactiveAt = time()
        posting.inactiveReason = reason
        posting.remainingQuantity = 0
        return
    end

    -- A multi-post can contain several auctionIDs. Cancelling or expiring one
    -- of them must not make every sibling auction in the same ledger row
    -- ineligible for a later seller mail.
    posting.inactiveAuctionIDs = type(posting.inactiveAuctionIDs) == "table" and posting.inactiveAuctionIDs or {}
    local key = tostring(auctionID)
    if not posting.inactiveAuctionIDs[key] then
        posting.inactiveAuctionIDs[key] = { at = time(), reason = reason }
        posting.remainingQuantity = math.max(0, (tonumber(posting.remainingQuantity) or tonumber(posting.quantity) or 0) - 1)
    end

    local inactiveCount = 0
    for _ in pairs(posting.inactiveAuctionIDs) do inactiveCount = inactiveCount + 1 end
    if inactiveCount >= #ids or (tonumber(posting.remainingQuantity) or 0) <= 0 then
        posting.saleEligible = false
        posting.inactiveAt = time()
        posting.inactiveReason = reason
    end
end

local function RefreshPostedAuctionDetails()
    EnsureDB()
    local sourceCharacter = NormalizeName(CurrentCharacterKey())
    local ownedByID = {}

    if C_AuctionHouse and type(C_AuctionHouse.GetOwnedAuctions) == "function" then
        local ok, owned = pcall(C_AuctionHouse.GetOwnedAuctions)
        if ok and type(owned) == "table" then
            for _, info in ipairs(owned) do
                if type(info) == "table" and tonumber(info.auctionID) then
                    ownedByID[tonumber(info.auctionID)] = info
                end
            end
        end
    end

    for _, posting in pairs(MarketLensSalesDB.postedAuctions or {}) do
        if type(posting) == "table" and NormalizeName(posting.sourceCharacter) == sourceCharacter then
            for _, auctionID in ipairs(PostingAuctionIDs(posting)) do
                local owned = ownedByID[auctionID]
                if type(owned) == "table" then
                    posting.itemLink = owned.itemLink or posting.itemLink
                    posting.itemKey = CopyItemKey(owned.itemKey) or posting.itemKey
                    if posting.itemKey and tonumber(posting.itemKey.itemID) and tonumber(posting.itemKey.itemID) > 0 then
                        posting.itemID = tonumber(posting.itemKey.itemID)
                    end

                    local ownedQuantity = tonumber(owned.quantity)
                    if posting.createdEventFallback and ownedQuantity and ownedQuantity > 0 then
                        -- Fallback rows are one auctionID each, so the owned row
                        -- can safely restore the quantity that the lost bag-slot
                        -- hook could not capture. Grouped multi-posts keep their
                        -- original total quantity from PostItem.
                        posting.quantity = math.max(1, math.floor(ownedQuantity))
                        posting.remainingQuantity = math.max(0, posting.quantity - (tonumber(posting.matchedQuantity) or 0))
                    end
                    local timeLeft = tonumber(owned.timeLeftSeconds)
                    if timeLeft and timeLeft > 0 then posting.expiresAt = time() + timeLeft end

                    local buyout = tonumber(owned.buyoutAmount)
                    if buyout and buyout > 0 then
                        posting.buyoutPrice = buyout
                        if not posting.unitPrice or posting.unitPrice <= 0 then posting.unitPrice = buyout end
                    end
                    local bid = tonumber(owned.minBid or owned.bidAmount)
                    if bid and bid > 0 then posting.bidPrice = bid end
                end
                EnrichPostingFromAuctionInfo(posting, auctionID)
            end
        end
    end
end

local function InstallPostingHooks()
    if postingHooksInstalled or not C_AuctionHouse or type(hooksecurefunc) ~= "function" then return end
    if type(C_AuctionHouse.PostCommodity) ~= "function" and type(C_AuctionHouse.PostItem) ~= "function" then return end
    postingHooksInstalled = true

    if type(C_AuctionHouse.PostCommodity) == "function" then
        hooksecurefunc(C_AuctionHouse, "PostCommodity", function(item, duration, quantity, unitPrice)
            CapturePost(item, duration, quantity, unitPrice, true, nil, unitPrice, "post")
        end)
    end
    if type(C_AuctionHouse.ConfirmPostCommodity) == "function" then
        hooksecurefunc(C_AuctionHouse, "ConfirmPostCommodity", function(item, duration, quantity, unitPrice)
            CapturePost(item, duration, quantity, unitPrice, true, nil, unitPrice, "confirm")
        end)
    end
    if type(C_AuctionHouse.PostItem) == "function" then
        hooksecurefunc(C_AuctionHouse, "PostItem", function(item, duration, quantity, bid, buyout)
            CapturePost(item, duration, quantity, buyout or bid, false, bid, buyout, "post")
        end)
    end
    if type(C_AuctionHouse.ConfirmPostItem) == "function" then
        hooksecurefunc(C_AuctionHouse, "ConfirmPostItem", function(item, duration, quantity, bid, buyout)
            CapturePost(item, duration, quantity, buyout or bid, false, bid, buyout, "confirm")
        end)
    end
end

local function PostingIdentityKey(posting)
    if type(posting) ~= "table" then return nil end
    if type(posting.exactKey) == "string" and posting.exactKey ~= "" then return "exact:" .. posting.exactKey end
    if type(posting.itemLink) == "string" and posting.itemLink ~= "" then return "link:" .. posting.itemLink end
    local key = posting.itemKey
    if type(key) == "table" and tonumber(key.itemID) and tonumber(key.itemID) > 0 then
        return table.concat({
            "key", tostring(key.itemID), tostring(key.itemLevel or 0), tostring(key.itemSuffix or 0), tostring(key.battlePetSpeciesID or 0)
        }, ":")
    end
    if tonumber(posting.itemID) then return "id:" .. tostring(posting.itemID) end
    return nil
end

local function PostingPriceMatches(posting, gross, quantity, invoiceBid, invoiceBuyout)
    quantity = math.max(1, math.floor(tonumber(quantity) or 1))
    local postedPrices = { posting.unitPrice, posting.buyoutPrice, posting.bidPrice }
    local invoicePrices = { gross, invoiceBuyout, invoiceBid }
    for _, posted in ipairs(postedPrices) do
        posted = math.floor(tonumber(posted) or 0)
        if posted > 0 then
            for _, invoicePrice in ipairs(invoicePrices) do
                invoicePrice = math.floor(tonumber(invoicePrice) or 0)
                if invoicePrice > 0 then
                    local invoiceUnit = math.floor((invoicePrice / quantity) + 0.5)
                    if posted == invoicePrice or posted == invoiceUnit or posted * quantity == invoicePrice then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function MatchPostedAuction(itemName, gross, quantity, commerceAuction, soldAt, sourceCharacter, invoiceBid, invoiceBuyout)
    EnsureDB()
    CleanupPostedAuctions()
    local nameKey = NormalizeName(itemName)
    if nameKey == "" then return nil end
    quantity = math.max(1, math.floor(tonumber(quantity) or 1))
    soldAt = tonumber(soldAt) or time()

    local candidates = {}
    for key, posting in pairs(MarketLensSalesDB.postedAuctions or {}) do
        if type(posting) == "table"
            and NormalizeName(posting.sourceCharacter) == NormalizeName(sourceCharacter)
            and NormalizeName(posting.itemName) == nameKey
            and PostingPriceMatches(posting, gross, quantity, invoiceBid, invoiceBuyout)
        then
            local postedAt = tonumber(posting.postedAt) or 0
            local expiresAt = tonumber(posting.expiresAt) or (postedAt > 0 and (postedAt + DurationSeconds(posting.duration)) or 0)
            local age = soldAt - postedAt
            local soldHint = HasSoldAuctionHint(posting, soldAt)
            local withinLifetime = expiresAt <= 0 or soldAt <= (expiresAt + 7200)

            -- Retail currently can report commerceAuction=false on seller mails
            -- for items that were definitely posted through PostCommodity. The
            -- durable posting ledger has the authoritative auction-side type, so
            -- the invoice boolean must not reject an otherwise exact name/price
            -- match. A sold notification is also authoritative enough to revive
            -- a posting that AuctionRemoved already marked inactive/empty.
            local originalQuantity = math.max(0, tonumber(posting.quantity) or 0)
            local matchedQuantity = math.max(0, tonumber(posting.matchedQuantity) or 0)
            local available = math.max(0, tonumber(posting.remainingQuantity) or (originalQuantity - matchedQuantity))
            if soldHint and available <= 0 then
                available = math.max(0, originalQuantity - matchedQuantity)
            end
            local saleEligible = posting.saleEligible ~= false or soldHint

            if saleEligible and available > 0
                and postedAt > 0 and age >= -7200 and age <= POST_MATCH_WINDOW
                and (soldHint or withinLifetime)
            then
                local score = 0
                if soldHint then score = score + 1000 end
                if available == quantity then score = score + 20 end
                if tonumber(posting.quantity) == quantity then score = score + 10 end
                candidates[#candidates + 1] = { key = key, posting = posting, score = score, available = available }
            end
        end
    end
    if #candidates == 0 then return nil end

    local identities = {}
    local bestScore = -1
    for _, candidate in ipairs(candidates) do
        local identity = PostingIdentityKey(candidate.posting)
        if identity then
            local bucket = identities[identity]
            if not bucket then
                bucket = { identity = identity, candidates = {}, score = candidate.score, representative = candidate.posting }
                identities[identity] = bucket
            end
            bucket.candidates[#bucket.candidates + 1] = candidate
            if candidate.score > bucket.score then
                bucket.score = candidate.score
                bucket.representative = candidate.posting
            end
            if bucket.score > bestScore then bestScore = bucket.score end
        end
    end

    local winning
    for _, bucket in pairs(identities) do
        if bucket.score == bestScore then
            if winning then
                -- Same name + price was posted with more than one exact item identity.
                -- The seller mail does not contain an auctionID/itemLink, so do not guess the quality.
                return nil
            end
            winning = bucket
        end
    end
    if not winning then return nil end

    local totalAvailable = 0
    for _, candidate in ipairs(winning.candidates) do
        totalAvailable = totalAvailable + math.max(0, tonumber(candidate.available) or tonumber(candidate.posting.remainingQuantity) or tonumber(candidate.posting.quantity) or 0)
    end
    if totalAvailable < quantity then return nil end

    table.sort(winning.candidates, function(a, b)
        return (tonumber(a.posting.postedAt) or 0) < (tonumber(b.posting.postedAt) or 0)
    end)
    local remaining = quantity
    local auctionIDs, seenAuctionIDs = {}, {}
    for _, candidate in ipairs(winning.candidates) do
        if remaining <= 0 then break end
        local posting = candidate.posting
        local available = math.max(0, tonumber(candidate.available) or tonumber(posting.remainingQuantity) or tonumber(posting.quantity) or 0)
        local used = math.min(available, remaining)
        if used > 0 then
            posting.matchedQuantity = (tonumber(posting.matchedQuantity) or 0) + used
            posting.remainingQuantity = math.max(0, (tonumber(posting.quantity) or available) - posting.matchedQuantity)
            if posting.remainingQuantity <= 0 then posting.fullyMatchedAt = time() end
            remaining = remaining - used
            for _, auctionID in ipairs(PostingAuctionIDs(posting)) do
                if not seenAuctionIDs[auctionID] then
                    seenAuctionIDs[auctionID] = true
                    auctionIDs[#auctionIDs + 1] = auctionID
                end
            end
        end
    end
    if remaining > 0 then return nil end

    local posting = winning.representative
    RefreshCraftingQuality(posting, posting.itemLink, posting.itemID)
    return {
        itemID = tonumber(posting.itemID),
        itemLink = posting.itemLink,
        itemKey = CopyItemKey(posting.itemKey),
        exactKey = posting.exactKey or GetExactItemKey(posting.itemLink, posting.itemID),
        icon = tonumber(posting.icon),
        itemQuality = tonumber(posting.itemQuality),
        craftingQuality = tonumber(posting.craftingQuality),
        craftingQualityAtlas = posting.craftingQualityAtlas,
        auctionIDs = auctionIDs,
    }
end

local function CleanupProcessed()
    EnsureDB()
    local cutoff = time() - 370 * 86400
    for key, timestamp in pairs(MarketLensSalesDB.processed) do
        if (tonumber(timestamp) or 0) < cutoff then MarketLensSalesDB.processed[key] = nil end
    end
    for signature, records in pairs(MarketLensSalesDB.mailDedup or {}) do
        local kept = {}
        for _, record in ipairs(records) do
            if type(record) == "table" and (tonumber(record.seenAt) or 0) >= cutoff then
                kept[#kept + 1] = record
            end
        end
        if #kept > 0 then MarketLensSalesDB.mailDedup[signature] = kept else MarketLensSalesDB.mailDedup[signature] = nil end
    end
end

local function EstimateSoldAt(daysLeft)
    daysLeft = tonumber(daysLeft)
    if not daysLeft or daysLeft < 0 or daysLeft > 30.5 then return time() end
    return math.floor(time() - math.max(0, 30 - daysLeft) * 86400 + 0.5)
end

local function BuildMailSignature(itemName, playerName, gross, deposit, fee, count, commerceAuction, subject, sourceCharacter)
    -- Use only invoice fields that stay stable while the mailbox refreshes.
    -- playerName can be nil for multi-buyer commodity sales, and Retail has
    -- been observed to report commerceAuction inconsistently on seller mail.
    -- Subject/deposit are not needed to distinguish occurrences because the
    -- per-scan occurrence matcher already preserves multiple identical mails.
    return table.concat({
        "mail4",
        NormalizeName(sourceCharacter),
        NormalizeName(itemName),
        tostring(math.floor(tonumber(gross) or 0)),
        tostring(math.floor(tonumber(fee) or 0)),
        tostring(math.floor(tonumber(count) or 1)),
    }, ":")
end

local function LegacyKeyParts(sale)
    if type(sale) ~= "table" or type(sale.dedupKey) ~= "string" then return nil end
    local prefix = table.concat({
        "mail",
        NormalizeName(sale.itemName),
        NormalizeName(sale.buyer),
        tostring(math.floor(tonumber(sale.gross) or 0)),
        tostring(math.floor(tonumber(sale.deposit) or 0)),
        tostring(math.floor(tonumber(sale.fee) or 0)),
        tostring(math.floor(tonumber(sale.quantity) or 1)),
        sale.commerceAuction == true and "1" or "0",
    }, ":") .. ":"
    if sale.dedupKey:sub(1, #prefix) ~= prefix then return nil end
    local rest = sale.dedupKey:sub(#prefix + 1)
    local expiry, subject, occurrence = rest:match("^(%d+):(.*):(%d+)$")
    if not expiry then return nil end
    return tonumber(expiry), subject or "", math.max(1, tonumber(occurrence) or 1)
end

local function SalesSharePostingAuctionID(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    if type(a.postingAuctionIDs) ~= "table" or type(b.postingAuctionIDs) ~= "table" then return false end

    local ids = {}
    for _, auctionID in ipairs(a.postingAuctionIDs) do
        auctionID = tonumber(auctionID)
        if auctionID and auctionID > 0 then ids[auctionID] = true end
    end
    for _, auctionID in ipairs(b.postingAuctionIDs) do
        auctionID = tonumber(auctionID)
        if auctionID and ids[auctionID] then return true end
    end
    return false
end

local function MergeDuplicateSaleIdentity(target, duplicate)
    if type(target) ~= "table" or type(duplicate) ~= "table" then return end

    -- If one copy has the durable auction-side identity and the other does not,
    -- retain the richer identity while dropping the duplicate history row.
    local preferDuplicate = target.identitySource ~= "posting" and duplicate.identitySource == "posting"
    if preferDuplicate then
        for _, field in ipairs({
            "itemID", "itemLink", "exactKey", "displayItemID", "displayItemLink", "displayIcon",
            "itemQuality", "craftingQuality", "craftingQualityAtlas", "postingAuctionIDs",
            "identitySource", "identityResolvedAt",
        }) do
            if duplicate[field] ~= nil then target[field] = duplicate[field] end
        end
    elseif not target.postingAuctionIDs and duplicate.postingAuctionIDs then
        target.postingAuctionIDs = duplicate.postingAuctionIDs
    end
end

MigrateMailDedup = function()
    local version = tonumber(MarketLensSalesDB.dedupVersion) or 0
    if version >= 4 then return end

    -- First normalize the pre-v3 key format if this profile still contains it.
    if version < 3 then
        local oldProcessed = type(MarketLensSalesDB.processed) == "table" and MarketLensSalesDB.processed or {}
        local kept, legacyGroups = {}, {}
        for _, sale in ipairs(MarketLensSalesDB.sales or {}) do
            local keep = true
            if type(sale) == "table" and sale.source == "mail" then
                local expiry, subject, occurrence = LegacyKeyParts(sale)
                if expiry then
                    local identity = table.concat({
                        NormalizeName(sale.sourceCharacter),
                        NormalizeName(sale.itemName),
                        NormalizeName(sale.buyer),
                        tostring(math.floor(tonumber(sale.gross) or 0)),
                        tostring(math.floor(tonumber(sale.deposit) or 0)),
                        tostring(math.floor(tonumber(sale.fee) or 0)),
                        tostring(math.floor(tonumber(sale.quantity) or 1)),
                        sale.commerceAuction == true and "1" or "0",
                        NormalizeName(subject),
                        tostring(occurrence),
                    }, ":")
                    local importAt = tonumber(oldProcessed[sale.dedupKey])
                    local prior = legacyGroups[identity]
                    if type(prior) == "table" then
                        for _, priorInfo in ipairs(prior) do
                            local closeExpiry = math.abs(expiry - (tonumber(priorInfo.expiry) or 0)) <= LEGACY_DUPLICATE_TOLERANCE
                            local differentScan = importAt and priorInfo.importAt and math.abs(importAt - priorInfo.importAt) >= 2
                            local exactKey = sale.dedupKey == priorInfo.dedupKey
                            if closeExpiry and (differentScan or exactKey) then
                                keep = false
                                break
                            end
                        end
                    end
                    if keep then
                        prior = prior or {}
                        legacyGroups[identity] = prior
                        prior[#prior + 1] = { expiry = expiry, importAt = importAt, dedupKey = sale.dedupKey }
                        sale.subject = sale.subject or subject
                    end
                end
            end
            if keep then kept[#kept + 1] = sale end
        end
        MarketLensSalesDB.sales = kept
    end

    -- v4 deliberately removes unstable mailbox fields from the persistent
    -- signature. This prevents the same seller invoice from being re-added when
    -- Blizzard refreshes playerName/commerceAuction/subject data between events.
    -- Existing history is preserved. We only collapse an already-stored pair
    -- when both rows point at the same durable auctionID, which is unambiguous.
    local kept = {}
    local bySignature = {}
    for _, sale in ipairs(MarketLensSalesDB.sales or {}) do
        local keep = true
        if type(sale) == "table" and sale.source == "mail" then
            local signature = BuildMailSignature(
                sale.itemName, sale.buyer, sale.gross, sale.deposit, sale.fee, sale.quantity,
                sale.commerceAuction == true, sale.subject or "", sale.sourceCharacter
            )
            sale.mailSignature = signature
            sale.dedupKey = nil

            local candidates = bySignature[signature]
            if type(candidates) == "table" then
                for _, prior in ipairs(candidates) do
                    local delta = math.abs((tonumber(prior.timestamp) or 0) - (tonumber(sale.timestamp) or 0))
                    if delta <= MAIL_MATCH_TOLERANCE and SalesSharePostingAuctionID(prior, sale) then
                        MergeDuplicateSaleIdentity(prior, sale)
                        keep = false
                        break
                    end
                end
            end

            if keep then
                candidates = candidates or {}
                bySignature[signature] = candidates
                candidates[#candidates + 1] = sale
            end
        end
        if keep then kept[#kept + 1] = sale end
    end

    MarketLensSalesDB.sales = kept
    MarketLensSalesDB.processed = {}
    MarketLensSalesDB.mailDedup = {}
    for _, sale in ipairs(MarketLensSalesDB.sales) do
        if type(sale) == "table" and sale.source == "mail" then
            local signature = sale.mailSignature or BuildMailSignature(
                sale.itemName, sale.buyer, sale.gross, sale.deposit, sale.fee, sale.quantity,
                sale.commerceAuction == true, sale.subject or "", sale.sourceCharacter
            )
            sale.mailSignature = signature
            local records = MarketLensSalesDB.mailDedup[signature] or {}
            MarketLensSalesDB.mailDedup[signature] = records
            records[#records + 1] = {
                soldAt = tonumber(sale.timestamp) or time(),
                seenAt = time(),
            }
        elseif type(sale) == "table" and sale.dedupKey then
            MarketLensSalesDB.processed[sale.dedupKey] = time()
        end
    end

    MarketLensSalesDB.dedupVersion = 4
    MarketLensSalesDB.statsVersion = 0
    RebuildStats()
end

local function MatchKnownMail(signature, soldAt, usedRecords)
    local records = MarketLensSalesDB.mailDedup and MarketLensSalesDB.mailDedup[signature]
    if type(records) ~= "table" then return nil end
    usedRecords[signature] = usedRecords[signature] or {}
    local used = usedRecords[signature]
    local bestIndex, bestDelta
    for index, record in ipairs(records) do
        if not used[index] and type(record) == "table" then
            local delta = math.abs((tonumber(record.soldAt) or 0) - (tonumber(soldAt) or 0))
            if delta <= MAIL_MATCH_TOLERANCE and (not bestDelta or delta < bestDelta) then
                bestIndex, bestDelta = index, delta
            end
        end
    end
    if bestIndex then
        used[bestIndex] = true
        local record = records[bestIndex]
        -- Follow tiny changes in Blizzard's fractional daysLeft estimate without creating a new sale.
        record.soldAt = tonumber(soldAt) or record.soldAt
        record.seenAt = time()
        return record
    end
    return nil
end

local function RememberMail(signature, soldAt)
    MarketLensSalesDB.mailDedup = type(MarketLensSalesDB.mailDedup) == "table" and MarketLensSalesDB.mailDedup or {}
    local records = MarketLensSalesDB.mailDedup[signature] or {}
    MarketLensSalesDB.mailDedup[signature] = records
    local record = { soldAt = tonumber(soldAt) or time(), seenAt = time() }
    records[#records + 1] = record
    return record
end

local function RegisterResolution(name, itemID, itemLink, icon)
    local key = NormalizeName(name)
    if key == "" then return end
    itemID = tonumber(itemID)
    icon = tonumber(icon)
    local current = resolutionByName[key]
    if not current then
        resolutionByName[key] = { itemID = itemID, itemLink = itemLink, icon = icon, ambiguous = false }
        return
    end
    if current.itemID and itemID and current.itemID ~= itemID then
        current.ambiguous = true
        current.itemID = nil
        current.itemLink = nil
    elseif not current.itemID and not current.ambiguous and itemID then
        current.itemID = itemID
        current.itemLink = itemLink or current.itemLink
    end
    if not current.icon then
        current.icon = icon
    elseif icon and current.icon ~= icon then
        -- Different qualities/variants can share a name. Do not guess an icon if even the icon differs.
        current.icon = nil
    end
end

local function RefreshKnownResolutions()
    if not resolutionDirty then return end
    wipe(resolutionByName)

    local function AddEntry(entry)
        if type(entry) ~= "table" then return end
        RegisterResolution(entry.name, entry.itemID, entry.itemLink, entry.icon)
    end

    local function AddItemID(itemID)
        itemID = tonumber(itemID)
        if not itemID or itemID <= 0 then return end
        local getter = C_Item and C_Item.GetItemInfo
        if type(getter) ~= "function" then return end
        local ok, name, link, _, _, _, _, _, _, _, icon = pcall(getter, itemID)
        if ok and name then RegisterResolution(name, itemID, link, icon) end
    end

    if type(_G.MarketLensWatchDB) == "table" then
        for _, entry in pairs(_G.MarketLensWatchDB.items or {}) do AddEntry(entry) end
        for _, entry in pairs(_G.MarketLensWatchDB.shoppingItems or {}) do AddEntry(entry) end
    end
    if type(_G.MarketLensBuyerDB) == "table" then
        for _, list in pairs(_G.MarketLensBuyerDB.lists or {}) do
            if type(list) == "table" then
                for _, entry in pairs(list.items or {}) do AddEntry(entry) end
            end
        end
        for itemID in pairs(_G.MarketLensBuyerDB.purchases or {}) do AddItemID(itemID) end
    end
    if type(_G.MarketLensCraftingDB) == "table" then
        for _, stat in pairs(_G.MarketLensCraftingDB.recipes or {}) do
            if type(stat) == "table" then
                for itemID in pairs(stat.processingOutputs or {}) do AddItemID(itemID) end
                for itemID in pairs(stat.returnedItems or {}) do AddItemID(itemID) end
            end
        end
        for _, qualities in pairs(_G.MarketLensCraftingDB.enchantResults or {}) do
            if type(qualities) == "table" then for _, itemID in pairs(qualities) do AddItemID(itemID) end end
        end
    end
    -- MarketLens knows concrete identities from posted auctions and stored
    -- inventory, even if an older seller invoice contained only an item name.
    for _, posting in pairs(MarketLensSalesDB.postedAuctions or {}) do
        if type(posting)=="table" then
            RegisterResolution(posting.itemName, posting.itemID, posting.itemLink, posting.icon)
        end
    end
    local inventory = _G.MarketLensInventoryAPI
    if type(inventory)=="table" and type(inventory.GetAccountItems)=="function" then
        local ok, inventoryItems = pcall(inventory.GetAccountItems, true)
        if ok and type(inventoryItems)=="table" then
            for _, item in ipairs(inventoryItems) do
                local id=tonumber(item.itemID)
                if id and id>0 then
                    local getter = C_Item and C_Item.GetItemInfo
                    if type(getter)=="function" then
                        local success, name, link, _, _, _, _, _, _, _, icon = pcall(getter, item.itemLink or id)
                        if success and name then
                            RegisterResolution(name, id, link or item.itemLink, icon or item.icon)
                        end
                    end
                end
            end
        end
    end
    for _, sale in ipairs(MarketLensSalesDB.sales or {}) do
        if type(sale) == "table" then
            RegisterResolution(sale.itemName, sale.displayItemID or sale.itemID, sale.displayItemLink or sale.itemLink, sale.displayIcon)
        end
    end
    resolutionDirty = false
end

local function ResolveSaleDisplay(sale)
    if type(sale) ~= "table" then return nil, nil, nil end
    local itemID = tonumber(sale.displayItemID or sale.itemID)
    if itemID and itemID <= 0 then itemID = nil end
    local itemLink = sale.displayItemLink or sale.itemLink
    local icon = tonumber(sale.displayIcon)
    if icon and icon <= 0 then icon = nil end
    local name = sale.itemName
    if not itemID and type(itemLink)=="string" then
        local fromLink = tonumber(itemLink:match("item:(%d+)"))
        if fromLink and fromLink>0 then itemID = fromLink end
    end

    local getter = C_Item and C_Item.GetItemInfo
    -- Seller mails may contain only a name shared by several qualities or
    -- equipment variants. Do not call the name-based item APIs here: they can
    -- return an unrelated variant and create a misleading clickable tooltip.
    if (itemLink or itemID) and type(getter)=="function" then
        local ok, resolvedName, resolvedLink, _, _, _, _, _, _, _, resolvedIcon = pcall(getter, itemLink or itemID)
        if ok and resolvedName then
            name = resolvedName or name
            itemLink = resolvedLink or itemLink
            if tonumber(resolvedIcon) and tonumber(resolvedIcon)>0 then icon=tonumber(resolvedIcon) end
        end
    end
    if (not icon or not itemLink) and name then
        local cached = resolutionByName[NormalizeName(name)]
        if type(cached) == "table" then
            icon = icon or cached.icon
            if not cached.ambiguous then
                itemID = itemID or cached.itemID
                itemLink = itemLink or cached.itemLink
            end
        end
    end
    if itemID and (not icon or not itemLink) and type(getter) == "function" then
        local ok, resolvedName, resolvedLink, _, _, _, _, _, _, _, resolvedIcon = pcall(getter, itemID)
        if ok and resolvedName then
            name = resolvedName or name
            itemLink = itemLink or resolvedLink
            icon = icon or tonumber(resolvedIcon)
        end
    end
    if not icon and itemID and C_Item and type(C_Item.GetItemIconByID) == "function" then
        local ok, resolvedIcon = pcall(C_Item.GetItemIconByID, itemID)
        if ok and tonumber(resolvedIcon) and tonumber(resolvedIcon)>0 then icon=tonumber(resolvedIcon) end
    end
    if itemID and (not icon or not itemLink) and C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
        pcall(C_Item.RequestLoadItemDataByID, itemID)
    end

    sale.displayItemID = itemID
    sale.displayItemLink = itemLink
    sale.displayIcon = icon
    if name and name ~= "" then sale.itemName = name end
    RegisterResolution(sale.itemName, itemID, itemLink, icon)
    return sale.itemName, icon, itemLink
end

local function FindExistingMailSale(signature, soldAt, usedSales)
    if type(signature) ~= "string" or signature == "" then return nil end
    usedSales = type(usedSales) == "table" and usedSales or {}
    usedSales[signature] = usedSales[signature] or {}
    local used = usedSales[signature]
    local bestIndex, bestDelta

    for index, sale in ipairs(MarketLensSalesDB.sales or {}) do
        if not used[index] and type(sale) == "table" and sale.source == "mail" and sale.mailSignature == signature then
            local delta = math.abs((tonumber(sale.timestamp) or 0) - (tonumber(soldAt) or 0))
            if delta <= MAIL_MATCH_TOLERANCE and (not bestDelta or delta < bestDelta) then
                bestIndex, bestDelta = index, delta
            end
        end
    end

    if not bestIndex then return nil end
    used[bestIndex] = true
    return MarketLensSalesDB.sales[bestIndex]
end

local function ApplyPostingIdentityToSale(sale, postingMatch)
    if type(sale) ~= "table" or type(postingMatch) ~= "table" then return false end
    if not tonumber(postingMatch.itemID) and not postingMatch.itemLink then return false end

    sale.itemID = tonumber(postingMatch.itemID) or sale.itemID
    sale.itemLink = postingMatch.itemLink or sale.itemLink
    sale.exactKey = postingMatch.exactKey or sale.exactKey
    sale.displayItemID = tonumber(postingMatch.itemID) or sale.displayItemID
    sale.displayItemLink = postingMatch.itemLink or sale.displayItemLink
    sale.displayIcon = tonumber(postingMatch.icon) or sale.displayIcon
    sale.itemQuality = tonumber(postingMatch.itemQuality) or sale.itemQuality
    -- A ledger identity can be authoritative even while Blizzard's profession
    -- quality cache is temporarily unavailable. Never erase a rank that was
    -- already captured earlier; only improve it when the posting supplies one.
    sale.craftingQuality = tonumber(postingMatch.craftingQuality) or sale.craftingQuality
    sale.craftingQualityAtlas = postingMatch.craftingQualityAtlas or sale.craftingQualityAtlas
    sale.postingAuctionIDs = postingMatch.auctionIDs or sale.postingAuctionIDs
    sale.identitySource = "posting"
    sale.identityResolvedAt = time()
    return true
end

local function PostingToIdentityMatch(posting)
    if type(posting) ~= "table" then return nil end
    if posting.itemKey and tonumber(posting.itemKey.itemID) and tonumber(posting.itemKey.itemID) > 0 then
        posting.itemID = tonumber(posting.itemKey.itemID)
    end
    RefreshCraftingQuality(posting, posting.itemLink, posting.itemID)
    return {
        itemID = tonumber(posting.itemID),
        itemLink = posting.itemLink,
        itemKey = CopyItemKey(posting.itemKey),
        exactKey = posting.exactKey or GetExactItemKey(posting.itemLink, posting.itemID),
        icon = tonumber(posting.icon),
        itemQuality = tonumber(posting.itemQuality),
        craftingQuality = tonumber(posting.craftingQuality),
        craftingQualityAtlas = posting.craftingQualityAtlas,
        auctionIDs = PostingAuctionIDs(posting),
    }
end

-- Repair Sales rows from the durable posting ledger. This is intentionally a
-- read-only identity recovery: unlike MatchPostedAuction it does not consume
-- remainingQuantity a second time. It allows previously imported rows
-- build to regain their exact quality even after the seller mail has vanished.
-- Do not trust the mail commerceAuction flag as an identity discriminator: on
-- current Retail seller invoices it can be false even for PostCommodity sales.
local function FindHistoricalPostingIdentity(sale)
    if type(sale) ~= "table" then return nil end
    EnsureDB()

    -- Best case: the original mail match already stored auction IDs, but the
    -- quality lookup returned nil at that moment. Re-open that exact ledger row.
    if type(sale.postingAuctionIDs) == "table" then
        local byIdentity = {}
        for _, auctionID in ipairs(sale.postingAuctionIDs) do
            local posting = FindPostingByAuctionID(auctionID)
            if type(posting) == "table" then
                local identity = PostingIdentityKey(posting)
                if identity then byIdentity[identity] = posting end
            end
        end
        local only
        for _, posting in pairs(byIdentity) do
            if only then return nil end
            only = posting
        end
        if only then return PostingToIdentityMatch(only) end
    end

    local nameKey = NormalizeName(sale.itemName)
    if nameKey == "" then return nil end
    local soldAt = tonumber(sale.timestamp) or time()
    local quantity = math.max(1, math.floor(tonumber(sale.quantity) or 1))
    local sourceCharacter = NormalizeName(sale.sourceCharacter)
    local identities = {}

    for _, posting in pairs(MarketLensSalesDB.postedAuctions or {}) do
        if type(posting) == "table"
            and NormalizeName(posting.itemName) == nameKey
            and (sourceCharacter == "" or NormalizeName(posting.sourceCharacter) == sourceCharacter)
            and PostingPriceMatches(posting, sale.gross or sale.unitPrice, quantity, sale.gross, sale.gross)
        then
            local postedAt = tonumber(posting.postedAt) or 0
            local expiresAt = tonumber(posting.expiresAt) or (postedAt > 0 and (postedAt + DurationSeconds(posting.duration)) or 0)
            local age = soldAt - postedAt
            local soldHint = HasSoldAuctionHint(posting, soldAt)
            if postedAt > 0 and age >= -7200 and age <= POST_MATCH_WINDOW
                and (soldHint or expiresAt <= 0 or soldAt <= expiresAt + 7200)
            then
                local identity = PostingIdentityKey(posting)
                if identity then
                    local candidate = identities[identity]
                    local score = 0
                    if soldHint then score = score + 1000 end
                    if math.max(1, tonumber(posting.quantity) or 1) == quantity then score = score + 20 end
                    score = score - math.min(100, math.abs(age) / 3600)
                    if not candidate or score > candidate.score then
                        identities[identity] = { posting = posting, score = score }
                    end
                end
            end
        end
    end

    local best, bestScore, tied
    for _, candidate in pairs(identities) do
        if bestScore == nil or candidate.score > bestScore then
            best, bestScore, tied = candidate.posting, candidate.score, false
        elseif math.abs(candidate.score - bestScore) < 0.001 then
            tied = true
        end
    end
    if tied or not best then return nil end

    -- If more than one quality/identity matches the same historical mail, only
    -- accept a uniquely sold-hinted candidate. Otherwise a same-name/same-price
    -- pair is fundamentally ambiguous and MarketLens must not guess.
    local identityCount = 0
    for _ in pairs(identities) do identityCount = identityCount + 1 end
    if identityCount > 1 and not HasSoldAuctionHint(best, soldAt) then return nil end

    return PostingToIdentityMatch(best)
end

local function RepairStoredSaleIdentities()
    EnsureDB()
    local repaired = false

    for _, sale in ipairs(MarketLensSalesDB.sales or {}) do
        if type(sale) == "table" and sale.source == "mail" then
            local hasIdentity = tonumber(sale.itemID) ~= nil and sale.itemLink ~= nil
            local needsIdentityRepair = sale.identityRepairChecked ~= true
                and (sale.identitySource ~= "posting" or not hasIdentity)

            if needsIdentityRepair then
                local match = FindHistoricalPostingIdentity(sale)
                if match then
                    local beforeID = tonumber(sale.itemID)
                    local beforeQuality = tonumber(sale.craftingQuality)
                    local beforeAtlas = sale.craftingQualityAtlas
                    local beforeSource = sale.identitySource
                    if ApplyPostingIdentityToSale(sale, match) then
                        if sale.craftingQualityChecked ~= true then RefreshCraftingQuality(sale, sale.itemLink, sale.itemID) end
                        if beforeID ~= tonumber(sale.itemID)
                            or beforeQuality ~= tonumber(sale.craftingQuality)
                            or beforeAtlas ~= sale.craftingQualityAtlas
                            or beforeSource ~= sale.identitySource
                        then
                            repaired = true
                        end
                    end
                end
                -- Historical ledger matching is expensive and deterministic for
                -- the stored Sales/Post ledger. Do it once per sale, not on every
                -- UI refresh or item-info event.
                sale.identityRepairChecked = true
            end

            if (sale.itemID or sale.itemLink) and sale.craftingQualityChecked ~= true then
                local beforeQuality = tonumber(sale.craftingQuality)
                local beforeAtlas = sale.craftingQualityAtlas
                RefreshCraftingQuality(sale, sale.itemLink, sale.itemID)
                if beforeQuality ~= tonumber(sale.craftingQuality) or beforeAtlas ~= sale.craftingQualityAtlas then repaired = true end
            end
        end
    end

    if repaired then
        resolutionDirty = true
        RebuildStats()
    end
    return repaired
end

local function RecordMailSale(index, usedRecords, usedSales)
    if type(GetInboxInvoiceInfo) ~= "function" or type(GetInboxHeaderInfo) ~= "function" then return false end

    local _, _, _, subject, _, _, daysLeft = GetInboxHeaderInfo(index)
    local invoiceType, itemName, playerName, bid, buyout, deposit, consignment, _, _, _, count, commerceAuction = GetInboxInvoiceInfo(index)
    if invoiceType ~= "seller" or not itemName then return false end

    local gross = math.max(0, tonumber(bid) or 0)
    if gross <= 0 then gross = math.max(0, tonumber(buyout) or 0) end
    local quantity = math.max(1, math.floor(tonumber(count) or 1))
    if gross <= 0 then return false end

    local fee = math.max(0, tonumber(consignment) or 0)
    local net = math.max(0, gross - fee)
    local unit = math.floor((gross / quantity) + 0.5)
    local soldAt = EstimateSoldAt(daysLeft)
    local sourceCharacter = CurrentCharacterKey()
    local signature = BuildMailSignature(itemName, playerName, gross, deposit, fee, quantity, commerceAuction, subject, sourceCharacter)

    EnsureDB()
    usedRecords = type(usedRecords) == "table" and usedRecords or {}
    usedSales = type(usedSales) == "table" and usedSales or {}
    local knownMail = MatchKnownMail(signature, soldAt, usedRecords)
    if knownMail then
        -- Retry identity resolution for existing mailbox sales that are still incomplete.
        local existingSale = FindExistingMailSale(signature, soldAt, usedSales)
        if existingSale then
            -- Prefer an already-associated posting identity before matching a new ledger row.
            local historical = FindHistoricalPostingIdentity(existingSale)
            if historical and ApplyPostingIdentityToSale(existingSale, historical) then
                existingSale.timestamp = soldAt
                RefreshCraftingQuality(existingSale, existingSale.itemLink, existingSale.itemID)
                RebuildStats()
                return true
            end

            if existingSale.identitySource ~= "posting" then
                local postingMatch = MatchPostedAuction(itemName, gross, quantity, commerceAuction, soldAt, sourceCharacter, bid, buyout)
                if postingMatch and ApplyPostingIdentityToSale(existingSale, postingMatch) then
                    existingSale.timestamp = soldAt
                    RebuildStats()
                    return true
                end
            end
        end
        return false
    end

    local postingMatch = MatchPostedAuction(itemName, gross, quantity, commerceAuction, soldAt, sourceCharacter, bid, buyout)

    local sale = {
        timestamp = soldAt,
        itemID = postingMatch and postingMatch.itemID or nil,
        itemLink = postingMatch and postingMatch.itemLink or nil,
        exactKey = postingMatch and postingMatch.exactKey or nil,
        itemName = itemName,
        quantity = quantity,
        unitPrice = unit,
        gross = gross,
        net = net,
        fee = fee,
        deposit = math.max(0, tonumber(deposit) or 0),
        buyer = playerName,
        commerceAuction = commerceAuction == true,
        sourceCharacter = sourceCharacter,
        source = "mail",
        subject = subject,
        mailSignature = signature,
        displayItemID = postingMatch and postingMatch.itemID or nil,
        displayItemLink = postingMatch and postingMatch.itemLink or nil,
        displayIcon = postingMatch and postingMatch.icon or nil,
        itemQuality = postingMatch and postingMatch.itemQuality or nil,
        craftingQuality = postingMatch and postingMatch.craftingQuality or nil,
        craftingQualityAtlas = postingMatch and postingMatch.craftingQualityAtlas or nil,
        postingAuctionIDs = postingMatch and postingMatch.auctionIDs or nil,
        identitySource = postingMatch and "posting" or "mail",
    }

    RememberMail(signature, soldAt)
    table.insert(MarketLensSalesDB.sales, 1, sale)

    local analytics = type(_G.MarketLensAnalyticsAPI) == "table" and _G.MarketLensAnalyticsAPI or nil
    if analytics and type(analytics.RecordSale) == "function" then
        pcall(analytics.RecordSale, sale)
    end

    -- Always keep the raw sale history. Hidden characters are only omitted
    -- from derived visible statistics; reenabling them rebuilds these aggregates.
    if not IsCharacterExcluded(sale.sourceCharacter) then
        if sale.itemID then
            if sale.exactKey then
                local exact = MarketLensSalesDB.statsByExactKey[sale.exactKey] or {}
                MarketLensSalesDB.statsByExactKey[sale.exactKey] = exact
                AddAggregate(exact, quantity, gross, net)
            end
            local key = tostring(sale.itemID)
            local bucket = MarketLensSalesDB.statsByItemID[key] or {}
            MarketLensSalesDB.statsByItemID[key] = bucket
            AddAggregate(bucket, quantity, gross, net)
        else
            local nameKey = NormalizeName(itemName)
            if nameKey ~= "" then
                local bucket = MarketLensSalesDB.unresolvedStatsByName[nameKey] or {}
                MarketLensSalesDB.unresolvedStatsByName[nameKey] = bucket
                AddAggregate(bucket, quantity, gross, net)
            end
        end
    end

    while #MarketLensSalesDB.sales > 10000 do table.remove(MarketLensSalesDB.sales) end
    local cutoff = time() - 730 * 86400
    while #MarketLensSalesDB.sales > 0 and (tonumber(MarketLensSalesDB.sales[#MarketLensSalesDB.sales].timestamp) or 0) < cutoff do
        table.remove(MarketLensSalesDB.sales)
    end
    CleanupProcessed()
    return true
end

local function ScanMailbox()
    if not mailboxOpen then return 0 end
    if type(GetInboxNumItems) ~= "function" then return 0 end

    local count = tonumber((select(1, GetInboxNumItems()))) or 0
    local added = 0
    local usedRecords = {}
    local usedSales = {}
    for index = 1, count do
        if RecordMailSale(index, usedRecords, usedSales) then added = added + 1 end
    end

    if added > 0 and frame and frame:IsShown() then ns.RefreshUI() end
    return added
end

local function GetSaleStats(itemID, itemLink, itemName)
    EnsureDB()
    itemID = tonumber(itemID)
    if not itemID and type(itemLink) == "string" then itemID = tonumber(itemLink:match("item:(%d+)")) end
    if not itemName then
        itemName = C_Item and type(C_Item.GetItemInfo) == "function" and C_Item.GetItemInfo(itemLink or itemID or 0) or nil
    end

    local quantity, totalGross, totalNet, sales = 0, 0, 0, 0
    local exactKey = itemID and GetExactItemKey(itemLink, itemID) or nil
    local exactBucket = exactKey and MarketLensSalesDB.statsByExactKey[exactKey] or nil
    if type(exactBucket) == "table" then
        quantity = quantity + (tonumber(exactBucket.quantity) or 0)
        totalGross = totalGross + (tonumber(exactBucket.totalGross) or 0)
        totalNet = totalNet + (tonumber(exactBucket.totalNet) or 0)
        sales = sales + (tonumber(exactBucket.sales) or 0)
    elseif itemID and (not itemLink or exactKey == tostring(itemID)) then
        local byID = MarketLensSalesDB.statsByItemID[tostring(itemID)]
        if type(byID) == "table" then
            quantity = quantity + (tonumber(byID.quantity) or 0)
            totalGross = totalGross + (tonumber(byID.totalGross) or 0)
            totalNet = totalNet + (tonumber(byID.totalNet) or 0)
            sales = sales + (tonumber(byID.sales) or 0)
        end
    end

    -- Name-only seller mail is ambiguous when multiple crafting qualities share the same name.
    -- Never blend those legacy/unresolved sales into an exact itemID statistic.
    if not itemID then
        local nameKey = NormalizeName(itemName)
        if nameKey ~= "" then
            local unresolved = MarketLensSalesDB.unresolvedStatsByName[nameKey]
            if type(unresolved) == "table" then
                quantity = quantity + (tonumber(unresolved.quantity) or 0)
                totalGross = totalGross + (tonumber(unresolved.totalGross) or 0)
                totalNet = totalNet + (tonumber(unresolved.totalNet) or 0)
                sales = sales + (tonumber(unresolved.sales) or 0)
            end
        end
    end

    if quantity <= 0 then return nil end
    return {
        quantity = quantity,
        totalGross = totalGross,
        totalNet = totalNet,
        sales = sales,
        averageUnitPrice = totalGross / quantity,
        averageNetUnitPrice = totalNet / quantity,
    }
end

local salesAPI = type(_G.MarketLensSalesAPI) == "table" and _G.MarketLensSalesAPI or {}
_G.MarketLensSalesAPI = salesAPI
salesAPI.GetSaleStats = GetSaleStats
salesAPI.ScanMailbox = ScanMailbox
salesAPI.GetSales = function() EnsureDB(); return MarketLensSalesDB.sales end

local function SumAfter(cutoff)
    local total = 0
    for _, sale in ipairs(MarketLensSalesDB.sales) do
        if not IsCharacterExcluded(sale.sourceCharacter) and (tonumber(sale.timestamp) or 0) >= cutoff then total = total + (tonumber(sale.net) or 0) end
    end
    return total
end

local function TodayStart()
    local current = date("*t")
    return time({ year = current.year, month = current.month, day = current.day, hour = 0, min = 0, sec = 0 })
end

local function NameIcon(sale)
    local name, icon = ResolveSaleDisplay(sale)
    return name or sale.itemName or ("Item " .. tostring(sale.itemID or "?")), icon
end

local SORT_LABELS = {
    newest = L.SORT_NEW, oldest = L.SORT_OLD, net_desc = L.SORT_NET_DESC,
    net_asc = L.SORT_NET_ASC, unit_desc = L.SORT_UNIT_DESC, item = L.SORT_ITEM,
}

local PERIOD_LABELS = {
    today = L.TODAY, ["7d"] = L.DAYS7, ["30d"] = L.DAYS30, ["90d"] = L.DAYS90,
    year = L.THIS_YEAR, ["365d"] = L.DAYS365, all = L.ALL_TIME,
}

local function PeriodCutoff()
    local now = time()
    if periodMode == "today" then return TodayStart() end
    if periodMode == "7d" then return now - 7 * 86400 end
    if periodMode == "30d" then return now - 30 * 86400 end
    if periodMode == "90d" then return now - 90 * 86400 end
    if periodMode == "365d" then return now - 365 * 86400 end
    if periodMode == "year" then
        local year = tonumber(date("%Y", now)) or 1970
        return time({ year = year, month = 1, day = 1, hour = 0, min = 0, sec = 0 })
    end
    return 0
end

local function ResolvedCharacterKey(value)
    local api = API()
    return api and type(api.ResolveCharacterKey) == "function" and api.ResolveCharacterKey(value) or value
end

local function BuildCharacterList()
    local seen, values = {}, {}
    for _, sale in ipairs(MarketLensSalesDB.sales or {}) do
        local raw = sale.sourceCharacter
        local value = raw and ResolvedCharacterKey(raw) or ""
        if value ~= "" and not IsCharacterExcluded(value) and not seen[value] then seen[value] = true; values[#values + 1] = value end
    end
    table.sort(values)
    return values
end

local function SaleMatchesFilters(sale)
    if IsCharacterExcluded(sale.sourceCharacter) then return false end
    if (tonumber(sale.timestamp) or 0) < PeriodCutoff() then return false end
    if characterFilter ~= "all" and ResolvedCharacterKey(sale.sourceCharacter) ~= ResolvedCharacterKey(characterFilter) then return false end
    local query = searchBox and tostring(searchBox:GetText() or ""):lower() or ""
    if query ~= "" then
        local name = tostring((NameIcon(sale)) or sale.itemName or ""):lower()
        if not name:find(query, 1, true) then return false end
    end
    return true
end

local function BuildSalesView()
    wipe(salesView)
    local filteredNet, filteredQty, filteredCount = 0, 0, 0
    for _, sale in ipairs(MarketLensSalesDB.sales) do
        if SaleMatchesFilters(sale) then
            salesView[#salesView + 1] = sale
            filteredNet = filteredNet + (tonumber(sale.net) or 0)
            filteredQty = filteredQty + (tonumber(sale.quantity) or 1)
            filteredCount = filteredCount + 1
        end
    end
    table.sort(salesView, function(a, b)
        if sortMode == "oldest" then return (tonumber(a.timestamp) or 0) < (tonumber(b.timestamp) or 0) end
        if sortMode == "net_desc" then
            if (tonumber(a.net) or 0) ~= (tonumber(b.net) or 0) then return (tonumber(a.net) or 0) > (tonumber(b.net) or 0) end
        elseif sortMode == "net_asc" then
            if (tonumber(a.net) or 0) ~= (tonumber(b.net) or 0) then return (tonumber(a.net) or 0) < (tonumber(b.net) or 0) end
        elseif sortMode == "unit_desc" then
            if (tonumber(a.unitPrice) or 0) ~= (tonumber(b.unitPrice) or 0) then return (tonumber(a.unitPrice) or 0) > (tonumber(b.unitPrice) or 0) end
        elseif sortMode == "item" then
            local an, bn = tostring((NameIcon(a)) or ""), tostring((NameIcon(b)) or "")
            if an ~= bn then return an < bn end
        end
        return (tonumber(a.timestamp) or 0) > (tonumber(b.timestamp) or 0)
    end)
    if filteredSummary then
        filteredSummary:SetText(string.format(L.FILTER_SUMMARY, Money(filteredNet), CountText(filteredQty), CountText(filteredCount)))
    end
end

local function UpdatePeriodDropdownText()
    if not periodDropdown then return end
    local text = PERIOD_LABELS[periodMode] or L.DAYS30
    if type(periodDropdown.SetDefaultText) == "function" then periodDropdown:SetDefaultText(text) elseif type(periodDropdown.SetText) == "function" then periodDropdown:SetText(text) end
end

local function SetupPeriodMenu()
    if not periodDropdown or type(periodDropdown.SetupMenu) ~= "function" then return end
    periodDropdown:SetupMenu(function(_, root)
        root:SetTag("MENU_MARKETLENS_SALES_PERIOD")
        for _, key in ipairs({"today","7d","30d","90d","year","365d","all"}) do
            root:CreateRadio(PERIOD_LABELS[key], function(v) return periodMode == v end, function(v)
                periodMode = v; MarketLensSalesDB.periodMode = v; offset = 0; UpdatePeriodDropdownText(); ns.RefreshUI()
            end, key)
        end
    end)
    UpdatePeriodDropdownText()
end

local function UpdateCharacterDropdownText()
    if not characterDropdown then return end
    local text = characterFilter == "all" and L.ALL_CHARS or characterFilter
    if type(characterDropdown.SetDefaultText) == "function" then characterDropdown:SetDefaultText(text) elseif type(characterDropdown.SetText) == "function" then characterDropdown:SetText(text) end
end

local function SetupCharacterMenu()
    if not characterDropdown or type(characterDropdown.SetupMenu) ~= "function" then return end
    characterDropdown:SetupMenu(function(_, root)
        root:SetTag("MENU_MARKETLENS_SALES_CHARACTER")
        root:CreateRadio(L.ALL_CHARS, function(v) return characterFilter == v end, function(v)
            characterFilter=v; MarketLensSalesDB.characterFilter=v; offset=0; UpdateCharacterDropdownText(); ns.RefreshUI()
        end, "all")
        for _, value in ipairs(BuildCharacterList()) do
            root:CreateRadio(value, function(v) return characterFilter == v end, function(v)
                characterFilter=v; MarketLensSalesDB.characterFilter=v; offset=0; UpdateCharacterDropdownText(); ns.RefreshUI()
            end, value)
        end
    end)
    UpdateCharacterDropdownText()
end

local function UpdateSortDropdownText()
    if not sortDropdown then return end
    local text = SORT_LABELS[sortMode] or L.SORT_NEW
    if type(sortDropdown.SetDefaultText) == "function" then sortDropdown:SetDefaultText(text)
    elseif type(sortDropdown.SetText) == "function" then sortDropdown:SetText(text) end
end

local function SetupSortMenu()
    if not sortDropdown or type(sortDropdown.SetupMenu) ~= "function" then return end
    sortDropdown:SetupMenu(function(_, rootDescription)
        rootDescription:SetTag("MENU_MARKETLENS_SALES_SORT")
        for _, key in ipairs({ "newest", "oldest", "net_desc", "net_asc", "unit_desc", "item" }) do
            rootDescription:CreateRadio(
                SORT_LABELS[key],
                function(value) return sortMode == value end,
                function(value)
                    sortMode = value
                    MarketLensSalesDB.sortMode = value
                    offset = 0
                    ns.RefreshUI()
                    UpdateSortDropdownText()
                end,
                key
            )
        end
    end)
    UpdateSortDropdownText()
end

local function MaxOffset()
    if not scrollFrame then return 0 end
    local visible = math.max(1, math.floor((scrollFrame:GetHeight() or 300) / ROW_HEIGHT))
    return math.max(0, #salesView - visible)
end

local function UpdateScrollBar()
    if not scrollTrack or not scrollThumb or not scrollFrame then return end
    local maxOffset = MaxOffset()
    local shown = maxOffset > 0
    scrollTrack:SetShown(shown)
    scrollThumb:SetShown(shown)
    if not shown then return end

    local trackHeight = math.max(1, scrollFrame:GetHeight() - 4)
    local visible = math.max(1, math.floor((scrollFrame:GetHeight() or 300) / ROW_HEIGHT))
    local thumbHeight = math.max(24, math.min(trackHeight, trackHeight * visible / math.max(visible, #salesView)))
    local travel = math.max(0, trackHeight - thumbHeight)
    local pos = maxOffset > 0 and (travel * offset / maxOffset) or 0
    scrollThumb:SetHeight(thumbHeight)
    scrollThumb:ClearAllPoints()
    scrollThumb:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 12, -2 - pos)

    local accent
    if euiSkin and IsEllesmereSkinEnabled() and type(euiSkin.GetAccentColor) == "function" then
        local ok, r, g, b = pcall(euiSkin.GetAccentColor)
        if ok and tonumber(r) then accent = {r,g,b} end
    end
    scrollThumbTexture:SetColorTexture(accent and accent[1] or .62, accent and accent[2] or .62, accent and accent[3] or .62, .78)
end

local function CreateMetricCard(parent, label, anchorPoint, relativeTo, relativePoint, x)
    local card = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
    card:SetSize(235, 72)
    if relativeTo then
        card:SetPoint(anchorPoint, relativeTo, relativePoint, x or 0, 0)
    else
        card:SetPoint(anchorPoint, 8, -44)
    end

    card.overlay = card:CreateTexture(nil, "BACKGROUND", nil, 7)
    card.overlay:SetAllPoints()
    card.overlay:Hide()

    local labelText = card:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    labelText:SetPoint("TOPLEFT", 12, -11)
    labelText:SetText(label)
    skinFontStrings[#skinFontStrings + 1] = labelText

    local valueText = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    valueText:SetPoint("TOPLEFT", labelText, "BOTTOMLEFT", 0, -6)
    valueText:SetPoint("RIGHT", card, "RIGHT", -12, 0)
    valueText:SetJustifyH("LEFT")
    skinFontStrings[#skinFontStrings + 1] = valueText

    metricCards[#metricCards + 1] = { frame = card, overlay = card.overlay }
    return card, valueText
end

local function LayoutMetricCards()
    if not frame or #metricCards == 0 then return end
    local gap = 8
    local available = math.max(1, (frame:GetWidth() or 0) - 16)
    local width = math.max(150, (available - gap * (#metricCards - 1)) / #metricCards)
    for index, entry in ipairs(metricCards) do
        local card = entry.frame
        card:ClearAllPoints()
        card:SetWidth(width)
        if index == 1 then
            card:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -44)
        else
            card:SetPoint("LEFT", metricCards[index - 1].frame, "RIGHT", gap, 0)
        end
    end
end

function ns.RefreshUI(skipRebuild)
    if not frame then return end
    if not skipRebuild then EnsureDB() end

    if not skipRebuild then
        metricToday:SetText(Money(SumAfter(TodayStart())))
        metric7:SetText(Money(SumAfter(time() - 7 * 86400)))
        metric30:SetText(Money(SumAfter(time() - 30 * 86400)))
        RefreshKnownResolutions()
        BuildSalesView()
    end
    UpdatePeriodDropdownText()
    UpdateCharacterDropdownText()
    emptyText:SetShown(#salesView == 0)
    local visible = math.max(1, math.floor((scrollFrame:GetHeight() or 300) / ROW_HEIGHT))
    offset = math.max(0, math.min(offset, math.max(0, #salesView - visible)))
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
            row._baseAlpha = .035
            row.bg:SetColorTexture(1, 1, 1, row._baseAlpha)

            row.hover = row:CreateTexture(nil, "BACKGROUND", nil, 1)
            row.hover:SetAllPoints()
            row.hover:SetColorTexture(1, 1, 1, 0.035)
            row.hover:Hide()

            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(28, 28)
            row.icon:SetPoint("LEFT", 8, 0)

            row.qualityBadge = row:CreateTexture(nil, "OVERLAY", nil, 2)
            row.qualityBadge:SetSize(16, 16)
            row.qualityBadge:SetPoint("TOPLEFT", row.icon, "TOPLEFT", -3, 3)
            row.qualityBadge:Hide()

            row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            row.name:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
            row.name:SetWidth(245)
            row.name:SetJustifyH("LEFT")

            row.qty = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.qty:SetPoint("LEFT", 300, 0)
            row.qty:SetWidth(55)
            row.qty:SetJustifyH("RIGHT")

            row.unit = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.unit:SetPoint("LEFT", 370, 0)
            row.unit:SetWidth(110)
            row.unit:SetJustifyH("RIGHT")

            row.total = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            row.total:SetPoint("LEFT", 495, 0)
            row.total:SetWidth(120)
            row.total:SetJustifyH("RIGHT")

            row.when = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            row.when:SetPoint("LEFT", 625, 0)
            row.when:SetWidth(105)
            row.when:SetJustifyH("RIGHT")

            for _, fontString in ipairs({ row.name, row.qty, row.unit, row.total, row.when }) do
                skinFontStrings[#skinFontStrings + 1] = fontString
            end

            row:SetScript("OnEnter", function(self)
                self.hover:Show()
                if self.sale then
                    local sale = self.sale
                    local name, _, link = ResolveSaleDisplay(sale)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:ClearLines()
                    -- Old mails sometimes contain only an item name. Never
                    -- fabricate a hyperlink/variant for those sales.
                    local resolved = false
                    if link then
                        resolved = pcall(GameTooltip.SetHyperlink, GameTooltip, link)
                    elseif tonumber(sale.displayItemID) and tonumber(sale.displayItemID)>0 then
                        resolved = pcall(GameTooltip.SetItemByID, GameTooltip, sale.displayItemID)
                    end
                    if not resolved or GameTooltip:NumLines()==0 then
                        GameTooltip:AddLine(name or sale.itemName or "Item", 1, 1, 1)
                        GameTooltip:AddLine(isZh and
                            "已保存的卖家邮件中没有唯一物品 ID；此处无法显示物品提示。" or isGerman and
                            "Keine eindeutige Item-ID in der gespeicherten Verkäufer-E-Mail; ein Itemtooltip ist hier nicht verfügbar." or
                            "The saved seller mail has no unique item ID; no item tooltip is available.",
                            .78,.78,.78,true)
                    end
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine(isZh and "MarketLens 销售" or isGerman and "MarketLens Verkauf" or "MarketLens Sale", 1, 0.82, 0)
                    GameTooltip:AddDoubleLine(L.QTY, tostring(sale.quantity or 1), 0.75, 0.75, 0.75, 1, 1, 1)
                    GameTooltip:AddDoubleLine(L.UNIT, Money(sale.unitPrice), 0.75, 0.75, 0.75, 1, 1, 1)
                    GameTooltip:AddDoubleLine(L.TOTAL, Money(sale.net), 0.75, 0.75, 0.75, 1, 1, 1)
                    GameTooltip:AddDoubleLine(L.WHEN, (API() and type(API().FormatDate)=="function" and API().FormatDate(sale.timestamp or time(), "shorttime") or date("%d.%m. %H:%M", sale.timestamp or time())), 0.75, 0.75, 0.75, 1, 1, 1)
                    GameTooltip:Show()
                end
            end)
            row:SetScript("OnLeave", function(self) self.hover:Hide(); GameTooltip_Hide() end)
            rows[i] = row

            if euiSkin and IsEllesmereSkinEnabled() then
                if type(euiSkin.SquareIcon) == "function" then euiSkin.SquareIcon(row.icon) end
                if type(euiSkin.Font) == "function" then
                    euiSkin.Font(row.name); euiSkin.Font(row.qty); euiSkin.Font(row.unit); euiSkin.Font(row.total); euiSkin.Font(row.when)
                end
            end
        end

        local sale = salesView[offset + i]
        row.sale = sale
        -- Position in the complete filtered list, not the reused frame slot.
        row._baseAlpha = ((offset + i) % 2 == 0) and .018 or .035
        row.bg:SetColorTexture(1, 1, 1, row._baseAlpha)
        if sale then
            local name, icon = NameIcon(sale)
            -- Neutral placeholder instead of a broken/empty icon when only
            -- the seller-mail name is known. The sale remains fully visible.
            row.icon:SetTexture((tonumber(icon) and tonumber(icon)>0) and icon or "Interface\\Icons\\INV_Misc_Note_01")
            -- Profession quality is authoritative only when an exact posting identity exists.
            if (sale.itemLink or tonumber(sale.itemID)) and sale.craftingQualityChecked ~= true then
                RefreshCraftingQuality(sale, sale.itemLink, sale.itemID)
            elseif not sale.itemLink and not tonumber(sale.itemID) then
                -- Do not infer quality from a name-only mailbox row.
                sale.craftingQuality = nil
                sale.craftingQualityAtlas = nil
            end
            if not sale.craftingQualityAtlas and tonumber(sale.craftingQuality) then
                sale.craftingQualityAtlas = FallbackQualityAtlas(sale.craftingQuality)
            end
            if sale.craftingQualityAtlas and type(row.qualityBadge.SetAtlas) == "function" then
                local ok = pcall(row.qualityBadge.SetAtlas, row.qualityBadge, sale.craftingQualityAtlas, false)
                row.qualityBadge:SetShown(ok == true)
            else
                row.qualityBadge:Hide()
            end
            row.name:SetText(name)
            row.qty:SetText(tostring(sale.quantity or 1))
            row.unit:SetText(Money(sale.unitPrice))
            row.total:SetText(Money(sale.net))
            row.when:SetText((API() and type(API().FormatDate)=="function" and API().FormatDate(sale.timestamp or time(), "shorttime") or date("%d.%m. %H:%M", sale.timestamp or time())))
            row:Show()
        else
            if row.qualityBadge then row.qualityBadge:Hide() end
            row:Hide()
        end
    end

    scrollChild:SetHeight(math.max(scrollFrame:GetHeight() or 1, math.max(1, visible + 1) * ROW_HEIGHT))
    UpdateScrollBar()
    ApplyTheme()
end

local function SetSalesInfoFont(fontObject)
    if not fontObject or not GameTooltip or type(GameTooltip.NumLines) ~= "function" then return end
    local line = _G["GameTooltipTextLeft" .. tostring(GameTooltip:NumLines())]
    if line and type(line.SetFontObject) == "function" then line:SetFontObject(fontObject) end
end

local function ShowSalesInfoTooltip(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    if type(GameTooltip.SetMinimumWidth) == "function" then GameTooltip:SetMinimumWidth(400) end
    GameTooltip:AddLine(L.INFO_TITLE or L.TITLE,1,.82,0); SetSalesInfoFont(GameFontNormalLarge)
    GameTooltip:AddLine(L.INFO_SUBTITLE or L.DESC,.72,.72,.72,true); SetSalesInfoFont(GameFontHighlightSmall)
    for _, entry in ipairs({{L.INFO_CAPTURE_LABEL,L.INFO_CAPTURE_DESC},{L.INFO_VALUES_LABEL,L.INFO_VALUES_DESC},{L.INFO_HISTORY_LABEL,L.INFO_HISTORY_DESC}}) do
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(entry[1] or "",1,1,1); SetSalesInfoFont(GameFontNormalSmall)
        GameTooltip:AddLine(entry[2] or "",.76,.76,.76,true); SetSalesInfoFont(GameFontHighlightSmall)
    end
    GameTooltip:Show()
end

local function CreatePage(parent)
    if frame then return frame end

    local api = API()
    if not euiSkin and api and type(api.GetEllesmereSkin) == "function" then euiSkin = api.GetEllesmereSkin() end

    frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints(parent)
    frame:EnableMouse(true)

    contentOverlay = frame:CreateTexture(nil, "BACKGROUND", nil, 7)
    contentOverlay:SetAllPoints()
    contentOverlay:Hide()

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -12)
    title:SetText(L.TITLE)
    skinFontStrings[#skinFontStrings + 1] = title

    infoButton = CreateFrame("Button", nil, frame)
    infoButton:SetSize(18,18)
    infoButton:SetPoint("LEFT", title, "RIGHT", 5, 0)
    local infoText = infoButton:CreateFontString(nil,"OVERLAY","GameFontNormal")
    infoText:SetPoint("CENTER"); infoText:SetText("i")
    infoButton:SetScript("OnEnter", ShowSalesInfoTooltip)
    infoButton:SetScript("OnLeave", GameTooltip_Hide)
    infoButton:SetScript("OnClick", ShowSalesInfoTooltip)

    local desc = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    desc:SetText(L.DESC)
    desc:Hide()
    skinFontStrings[#skinFontStrings + 1] = desc

    sortDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
    sortDropdown:SetSize(175, 24)
    sortDropdown:SetPoint("TOPRIGHT", -8, -12)
    SetupSortMenu()

    local cardToday
    cardToday, metricToday = CreateMetricCard(frame, L.TODAY, "TOPLEFT", nil, nil, nil)
    local card7
    card7, metric7 = CreateMetricCard(frame, L.DAYS7, "LEFT", cardToday, "RIGHT", 8)
    local card30
    card30, metric30 = CreateMetricCard(frame, L.DAYS30, "LEFT", card7, "RIGHT", 8)
    LayoutMetricCards()
    frame:HookScript("OnSizeChanged", LayoutMetricCards)

    characterDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
    characterDropdown:SetSize(170, 24)
    characterDropdown:SetPoint("RIGHT", sortDropdown, "LEFT", -8, 0)
    SetupCharacterMenu()

    periodDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
    periodDropdown:SetSize(130, 24)
    periodDropdown:SetPoint("RIGHT", characterDropdown, "LEFT", -8, 0)
    SetupPeriodMenu()

    searchBox = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
    searchBox:SetSize(190, 24)
    searchBox:SetPoint("TOPRIGHT", -8, -122)
    searchBox:SetAutoFocus(false)
    if searchBox.Instructions then searchBox.Instructions:SetText(L.SEARCH) end
    local lastSearchText = searchBox:GetText() or ""
    searchBox:SetScript("OnTextChanged", function(self)
        if SearchBoxTemplate_OnTextChanged then SearchBoxTemplate_OnTextChanged(self) end
        local query = self:GetText() or ""
        if query == lastSearchText then return end
        lastSearchText = query
        offset = 0
        ns.RefreshUI()
    end)

    filteredSummary = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    filteredSummary:SetPoint("TOPLEFT", 8, -128)
    filteredSummary:SetPoint("TOPRIGHT", searchBox, "TOPLEFT", -12, -5)
    filteredSummary:SetJustifyH("LEFT")
    skinFontStrings[#skinFontStrings + 1] = filteredSummary

    listFrame = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
    listFrame:SetPoint("TOPLEFT", 8, -154)
    listFrame:SetPoint("BOTTOMRIGHT", -8, 8)

    listOverlay = listFrame:CreateTexture(nil, "BACKGROUND", nil, 7)
    listOverlay:SetAllPoints()
    listOverlay:Hide()

    local headers = {
        { text = L.ITEM, x = 42, width = 245, justify = "LEFT" },
        { text = L.QTY, x = 300, width = 55, justify = "RIGHT" },
        { text = L.UNIT, x = 370, width = 110, justify = "RIGHT" },
        { text = L.TOTAL, x = 495, width = 120, justify = "RIGHT" },
        { text = L.WHEN, x = 625, width = 105, justify = "RIGHT" },
    }
    for _, info in ipairs(headers) do
        local label = listFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("TOPLEFT", info.x, -12)
        label:SetWidth(info.width)
        label:SetJustifyH(info.justify)
        label:SetText(info.text)
        skinFontStrings[#skinFontStrings + 1] = label
    end

    local separator = listFrame:CreateTexture(nil, "ARTWORK")
    separator:SetPoint("TOPLEFT", 8, -34)
    separator:SetPoint("TOPRIGHT", -8, -34)
    separator:SetHeight(1)
    separator:SetColorTexture(1, 1, 1, 0.08)

    scrollFrame = CreateFrame("ScrollFrame", nil, listFrame)
    scrollFrame:SetPoint("TOPLEFT", 8, -38)
    scrollFrame:SetPoint("BOTTOMRIGHT", -14, 8)
    scrollFrame:EnableMouseWheel(true)

    scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetWidth(740)
    scrollChild:SetHeight(1)
    scrollFrame:SetScrollChild(scrollChild)
    scrollFrame:SetScript("OnMouseWheel", function(_, delta)
        offset = math.max(0, math.min(MaxOffset(), offset - delta * 3))
        ns.RefreshUI(true)
    end)

    scrollTrack = listFrame:CreateTexture(nil, "ARTWORK")
    scrollTrack:SetWidth(1)
    scrollTrack:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 9, -2)
    scrollTrack:SetPoint("BOTTOMRIGHT", scrollFrame, "BOTTOMRIGHT", 9, 2)
    scrollTrack:SetColorTexture(1, 1, 1, 0.08)

    scrollThumb = CreateFrame("Button", nil, listFrame)
    scrollThumb:SetWidth(9)
    scrollThumb:SetFrameLevel(listFrame:GetFrameLevel() + 12)
    scrollThumb:SetHeight(24)
    scrollThumbTexture = scrollThumb:CreateTexture(nil, "ARTWORK")
    scrollThumbTexture:SetWidth(3)
    scrollThumbTexture:SetPoint("TOP", scrollThumb, "TOP", 0, 0)
    scrollThumbTexture:SetPoint("BOTTOM", scrollThumb, "BOTTOM", 0, 0)
    scrollThumbTexture:SetColorTexture(.62, .62, .62, .78)
    scrollThumb:SetScript("OnMouseDown", function(self)
        local _, cursorY = GetCursorPosition()
        local scale = scrollFrame:GetEffectiveScale()
        if not scale or scale <= 0 then scale = 1 end
        self._dragStartY = cursorY / scale
        self._dragStartOffset = offset
        self:SetScript("OnUpdate", function(button)
            local maxOffset = MaxOffset()
            if maxOffset <= 0 then return end
            local _, y = GetCursorPosition()
            local currentScale = scrollFrame:GetEffectiveScale()
            if not currentScale or currentScale <= 0 then currentScale = 1 end
            y = y / currentScale
            local trackHeight = math.max(1, scrollFrame:GetHeight() - 4)
            local visibleRows = math.max(1, math.floor((scrollFrame:GetHeight() or 300) / ROW_HEIGHT))
            local thumbHeight = math.max(24, math.min(trackHeight, trackHeight * visibleRows / math.max(visibleRows, #salesView)))
            local travel = math.max(1, trackHeight - thumbHeight)
            local deltaY = (button._dragStartY or y) - y
            offset = math.max(0, math.min(maxOffset, math.floor((button._dragStartOffset or 0) + deltaY * maxOffset / travel + 0.5)))
            ns.RefreshUI(true)
        end)
    end)
    local function StopScrollDrag(self) self:SetScript("OnUpdate", nil) end
    scrollThumb:SetScript("OnMouseUp", StopScrollDrag)
    scrollThumb:SetScript("OnHide", StopScrollDrag)

    emptyText = listFrame:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    emptyText:SetPoint("CENTER", scrollFrame, "CENTER")
    emptyText:SetText(L.EMPTY)
    skinFontStrings[#skinFontStrings + 1] = emptyText

    frame:SetScript("OnShow", function()
        local currentAPI = API()
        if not euiSkin and currentAPI and type(currentAPI.GetEllesmereSkin) == "function" then euiSkin = currentAPI.GetEllesmereSkin() end
        ScanMailbox()
        LayoutMetricCards()
        ApplyEllesmereSkin(euiSkin)
        ns.RefreshUI()
    end)

    ApplyEllesmereSkin(euiSkin)
    ns.RefreshUI()
    return frame
end

local function Register()
    if registered then return end
    local api = API()
    if api and type(api.RegisterAuctionHousePage) == "function" then
        registered = api.RegisterAuctionHousePage("sales", {
            label = L.TAB,
            order = 40,
            create = CreatePage,
            refresh = ns.RefreshUI,
        }) == true
    end
end

StaticPopupDialogs["MARKETLENS_SALES_RESET"] = {
    text = L.RESET_CONFIRM,
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        EnsureDB()
        wipe(MarketLensSalesDB.sales)
        wipe(MarketLensSalesDB.processed)
        wipe(MarketLensSalesDB.mailDedup)
        wipe(MarketLensSalesDB.statsByExactKey)
        wipe(MarketLensSalesDB.statsByItemID)
        wipe(MarketLensSalesDB.unresolvedStatsByName)
        MarketLensSalesDB.statsVersion = 3
        local analytics = type(_G.MarketLensAnalyticsAPI)=="table" and _G.MarketLensAnalyticsAPI or nil
        if analytics and type(analytics.ResetSaleAnalytics)=="function" then pcall(analytics.ResetSaleAnalytics) end
        offset = 0
        if frame then ns.RefreshUI() end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

EnsureDB()
InstallPostingHooks()
local skinAPI = API()
if skinAPI and type(skinAPI.RegisterEllesmereSkinCallback) == "function" then
    skinAPI.RegisterEllesmereSkinCallback(function(S)
        euiSkin = S
        ApplyEllesmereSkin(S)
    end)
end

local characterAPI = API()
if characterAPI and type(characterAPI.RegisterCharacterVisibilityListener) == "function" then
    characterAPI.RegisterCharacterVisibilityListener(function(characterKey, excluded, reason)
        -- A deleted character cannot remain the active local filter, even if
        -- it was visible just before deletion (so IsCharacterExcluded=false).
        local deletedSelection = reason == "deleted" and characterKey
            and ResolvedCharacterKey(characterFilter) == ResolvedCharacterKey(characterKey)
        if characterFilter ~= "all" and (IsCharacterExcluded(characterFilter) or deletedSelection) then
            characterFilter = "all"
            MarketLensSalesDB.characterFilter = "all"
        end
        RebuildStats()
        offset = 0
        if frame and frame:IsShown() then ns.RefreshUI() end
    end)
end

local event = CreateFrame("Frame")
for _, name in ipairs({
    "PLAYER_LOGIN",
    "AUCTION_HOUSE_SHOW",
    "AUCTION_HOUSE_AUCTION_CREATED",
    "AUCTION_MULTISELL_START",
    "AUCTION_MULTISELL_FAILURE",
    "AUCTION_HOUSE_POST_ERROR",
    "AUCTION_CANCELED",
    "AUCTION_HOUSE_AUCTIONS_EXPIRED",
    "AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION",
    "OWNED_AUCTIONS_UPDATED",
    "MAIL_SHOW",
    "MAIL_INBOX_UPDATE",
    "MAIL_CLOSED",
    "GET_ITEM_INFO_RECEIVED",
}) do
    event:RegisterEvent(name)
end

event:SetScript("OnEvent", function(_, eventName, arg1, arg2, arg3)
    resolutionDirty = true
    Register()
    InstallPostingHooks()

    if eventName == "PLAYER_LOGIN" then
        RepairStoredSaleIdentities()
    elseif eventName == "AUCTION_HOUSE_SHOW" then
        CleanupPostedAuctions()
        if C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0, RefreshPostedAuctionDetails)
        else
            RefreshPostedAuctionDetails()
        end
    elseif eventName == "AUCTION_MULTISELL_START" then
        pendingMultiSellExpected = math.max(1, math.floor(tonumber(arg1) or 1))
    elseif eventName == "AUCTION_HOUSE_AUCTION_CREATED" then
        -- The event can fire from inside the protected post call before the
        -- hooksecurefunc callback runs. Queue the auctionID and bind it after
        -- the call has returned; this also preserves all IDs from multi-posts.
        QueueCreatedAuction(arg1)
    elseif eventName == "AUCTION_MULTISELL_FAILURE" or eventName == "AUCTION_HOUSE_POST_ERROR" then
        pendingMultiSellExpected = nil
        local function CleanupFailedPost()
            -- A multi-post can fail after some auctions were already created.
            -- Keep only the successful repetitions in the ledger instead of
            -- leaving the original requested quantity matchable.
            if eventName == "AUCTION_MULTISELL_FAILURE" and #createdAuctionIDs > 0 and #pendingPosts > 0 then
                local posting = pendingPosts[1]
                if type(posting) == "table" and tonumber(posting.expectedAuctionCount) then
                    posting.expectedAuctionCount = #createdAuctionIDs
                    if posting.isCommodity ~= true then
                        posting.quantity = math.max(1, math.min(math.floor(tonumber(posting.quantity) or #createdAuctionIDs), #createdAuctionIDs))
                    end
                end
            end
            ScheduleCreatedAuctionFlush()
            if #createdAuctionIDs == 0 and #pendingPosts > 0 then
                table.remove(pendingPosts, #pendingPosts)
            end
        end
        if C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(0, CleanupFailedPost)
        else
            CleanupFailedPost()
        end
    elseif eventName == "AUCTION_CANCELED" then
        MarkPostedAuctionInactive(arg1, "cancelled")
    elseif eventName == "AUCTION_HOUSE_AUCTIONS_EXPIRED" then
        MarkPostedAuctionInactive(arg1, "expired")
    elseif eventName == "AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION" then
        local notification, auctionID = arg1, arg3
        local values = Enum and Enum.AuctionHouseNotification
        local soldValue = values and values.AuctionSold or 4
        local removedValue = values and values.AuctionRemoved or 1
        local expiredValue = values and values.AuctionExpired or 5

        if tonumber(notification) == tonumber(soldValue) and tonumber(auctionID) then
            RememberSoldAuction(auctionID)
        elseif tonumber(notification) == tonumber(removedValue) and tonumber(auctionID) then
            MarkPostedAuctionInactive(auctionID, "removed")
        elseif tonumber(notification) == tonumber(expiredValue) and tonumber(auctionID) then
            MarkPostedAuctionInactive(auctionID, "expired")
        end
    elseif eventName == "OWNED_AUCTIONS_UPDATED" then
        RefreshPostedAuctionDetails()
        RepairStoredSaleIdentities()
    elseif eventName == "MAIL_SHOW" then
        mailboxOpen = true
        -- Refresh cached posting identity first so seller mails can be matched
        -- against any item data that finished loading after the auction was posted.
        RefreshPostedAuctionDetails()
        ScanMailbox()
    elseif eventName == "MAIL_INBOX_UPDATE" then
        ScanMailbox()
    elseif eventName == "MAIL_CLOSED" then
        mailboxOpen = false
    elseif eventName == "GET_ITEM_INFO_RECEIVED" then
        -- A full Auction House snapshot can cause a long burst of item-info
        -- events. Use a trailing debounce so Sales refreshes once after that
        -- burst has gone quiet instead of rescanning the ledger every 0.75s.
        lastItemInfoEventAt = type(GetTime) == "function" and GetTime() or 0
        if not itemInfoRefreshScheduled then
            itemInfoRefreshScheduled = true
            local function FlushItemInfoRefresh()
                local now = type(GetTime) == "function" and GetTime() or 0
                if now > 0 and lastItemInfoEventAt > 0 and (now - lastItemInfoEventAt) < 0.70
                    and C_Timer and type(C_Timer.After) == "function"
                then
                    C_Timer.After(0.75, FlushItemInfoRefresh)
                    return
                end

                itemInfoRefreshScheduled = false
                resolutionDirty = true
                RefreshPostedAuctionDetails()
                RepairStoredSaleIdentities()
                if mailboxOpen then ScanMailbox() end
                if frame and frame:IsShown() then ns.RefreshUI() end
            end
            if C_Timer and type(C_Timer.After) == "function" then
                C_Timer.After(0.75, FlushItemInfoRefresh)
            else
                FlushItemInfoRefresh()
            end
        end
    end
end)
