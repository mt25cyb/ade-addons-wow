local _, ns = ...
local L = ns.L

local TITLE_COLOR = "|cffffcc00"
local LABEL_COLOR = "|cff82b5ff"
local RESET = "|r"

local function GetQuantity(tooltipData)
    if type(tooltipData) ~= "table" then
        return 1
    end

    local quantity = tonumber(tooltipData.quantity) or tonumber(tooltipData.stackCount) or tonumber(tooltipData.count)
    if quantity and quantity > 1 then
        return math.floor(quantity)
    end
    return 1
end

local function GetTooltipItem(tooltip, tooltipData)
    local itemLink
    local itemID

    if type(tooltipData) == "table" then
        if type(tooltipData.hyperlink) == "string" then
            itemLink = tooltipData.hyperlink
        end
        itemID = tonumber(tooltipData.id)
    end

    if tooltip and tooltip.GetItem then
        local _, tooltipLink = tooltip:GetItem()
        if tooltipLink then
            itemLink = tooltipLink
        end
    end

    if itemLink then
        itemID = tonumber(itemLink:match("|Hitem:(%d+)")) or tonumber(itemLink:match("item:(%d+)")) or itemID
    end

    return itemID, itemLink
end

local function AddMoneyLine(tooltip, label, value, quantity)
    value = tonumber(value)
    if not value or value <= 0 then
        return
    end

    quantity = quantity or 1
    local shownValue = value * quantity
    if quantity > 1 then
        label = label .. " x" .. quantity
    end

    tooltip:AddDoubleLine(LABEL_COLOR .. label .. RESET, ns.FormatMoney(shownValue), 1, 1, 1, 1, 1, 1)
end

local function AddNumberLine(tooltip, label, value)
    value = tonumber(value)
    if value == nil then
        return
    end

    tooltip:AddDoubleLine(LABEL_COLOR .. label .. RESET, ns.FormatNumber(value), 1, 1, 1, 1, 1, 1)
end

local function AddIndentedMoneyLine(tooltip, label, value, quantity)
    value = tonumber(value)
    if not value or value <= 0 then
        return
    end

    quantity = quantity or 1
    local shownValue = value * quantity
    if quantity > 1 then
        label = label .. " x" .. quantity
    end

    tooltip:AddDoubleLine("  " .. label, ns.FormatMoney(shownValue), 1, 1, 1, 0.82, 0.82, 0.82)
end

function ns.AddItemTooltip(tooltip, tooltipData)
    if not tooltip or (tooltip.IsForbidden and tooltip:IsForbidden()) then
        return
    end

    local itemID, itemLink = GetTooltipItem(tooltip, tooltipData)
    if not itemID then
        return
    end

    local quantity = GetQuantity(tooltipData)
    local uniqueKey = tostring(itemLink or itemID) .. ":" .. tostring(quantity)

    if not tooltip.__MarketLensClearHook then
        tooltip.__MarketLensClearHook = true
        tooltip:HookScript("OnTooltipCleared", function(self)
            self.__MarketLensLastKey = nil
        end)
    end

    if tooltip.__MarketLensLastKey == uniqueKey then
        return
    end

    local data = ns.GetItemData(itemLink, itemID)
    local itemName = C_Item and type(C_Item.GetItemInfo) == "function" and C_Item.GetItemInfo(itemLink or itemID) or nil
    local buyerAPI = type(_G.MarketLensBuyerAPI) == "table" and _G.MarketLensBuyerAPI or nil
    local salesAPI = type(_G.MarketLensSalesAPI) == "table" and _G.MarketLensSalesAPI or nil
    local purchaseStats = buyerAPI and type(buyerAPI.GetPurchaseStats) == "function" and buyerAPI.GetPurchaseStats(itemID, itemLink) or nil
    local saleStats = salesAPI and type(salesAPI.GetSaleStats) == "function" and salesAPI.GetSaleStats(itemID, itemLink, itemName) or nil
    if not data and not purchaseStats and not saleStats then
        return
    end

    tooltip.__MarketLensLastKey = uniqueKey
    tooltip:AddLine(" ")

    local age = data and ns.GetTooltipSetting("dataAge") and ns.FormatAge(data.sourceUpdatedAt) or nil
    if age then
        tooltip:AddDoubleLine(TITLE_COLOR .. "MarketLens" .. RESET, age, 1, 1, 1, 0.65, 1, 0.65)
    else
        tooltip:AddLine(TITLE_COLOR .. "MarketLens" .. RESET)
    end

    if data then
        if ns.GetTooltipSetting("minBuyout") then
            AddMoneyLine(tooltip, L.MIN_BUYOUT, data.minBuyout, quantity)
        end
        if ns.GetTooltipSetting("marketValue") and data.marketValue then
            AddMoneyLine(tooltip, L.MARKET_VALUE, data.marketValue, quantity)
        end

        -- Historical Companion metrics remain visible as context regardless of
        -- which market-value type is selected. Only the selected reference
        -- price itself is labelled simply as "Market Value"/"Marktwert".
        if ns.GetTooltipSetting("market24") then
            AddIndentedMoneyLine(tooltip, L.TOOLTIP_MARKET_24H, data.market24, quantity)
        end
        if ns.GetTooltipSetting("market7") then
            AddIndentedMoneyLine(tooltip, L.TOOLTIP_MARKET_7D, data.market7, quantity)
        end
        if ns.GetTooltipSetting("market30") then
            AddIndentedMoneyLine(tooltip, L.TOOLTIP_MARKET_30D, data.market30, quantity)
        end

        if ns.GetTooltipSetting("quantity") then
            AddNumberLine(tooltip, L.AVAILABLE_QUANTITY, data.quantity)
        end
        if ns.GetTooltipSetting("auctions") then
            AddNumberLine(tooltip, L.AUCTIONS, data.auctionCount)
        end
    end

    if ns.GetTooltipSetting("avgBuy") and purchaseStats and tonumber(purchaseStats.averageUnitPrice) then
        local count = math.floor(tonumber(purchaseStats.quantity) or 0)
        AddMoneyLine(tooltip, string.format("%s (%d)", L.AVG_BUY, count), purchaseStats.averageUnitPrice, 1)
    end
    if ns.GetTooltipSetting("avgSell") and saleStats and tonumber(saleStats.averageUnitPrice) then
        local count = math.floor(tonumber(saleStats.quantity) or 0)
        AddMoneyLine(tooltip, string.format("%s (%d)", L.AVG_SELL, count), saleStats.averageUnitPrice, 1)
    end

    if data and data.currentSource == "scanner"
        and data.resolutionMode == "item-id-summary"
        and ((tonumber(data.itemLevel) or 0) > 0 or (tonumber(data.itemSuffix) or 0) ~= 0) then
        tooltip:AddLine("|cff888888" .. (L.SCANNER_ALL_VARIANTS or (GetLocale and GetLocale() == "zhCN" and "Scanner 数据适用于该物品的所有变体。" or GetLocale and GetLocale() == "deDE" and "Scanner-Daten gelten für alle Varianten dieses Items." or "Scanner data applies to all variants of this item.")) .. "|r")
    end
end

if TooltipDataProcessor and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
        ns.AddItemTooltip(tooltip, data)
    end)
else
    if GameTooltip then
        GameTooltip:HookScript("OnTooltipSetItem", function(tooltip)
            ns.AddItemTooltip(tooltip, nil)
        end)
    end
end

-- A Scanner/Companion refresh can happen while an item tooltip is already
-- visible. Drop MarketLens' per-tooltip cache and ask Retail to rebuild the
-- tooltip when supported so the new source/age is visible immediately.
local function RefreshVisibleMarketTooltip(tooltip)
    if not tooltip then
        return
    end

    tooltip.__MarketLensLastKey = nil
    if tooltip.IsShown and tooltip:IsShown() and type(tooltip.RefreshData) == "function" then
        pcall(tooltip.RefreshData, tooltip)
    end
end

if type(ns.RegisterMarketDataUpdateListener) == "function" then
    ns.RegisterMarketDataUpdateListener(function()
        RefreshVisibleMarketTooltip(GameTooltip)
        RefreshVisibleMarketTooltip(ItemRefTooltip)
        RefreshVisibleMarketTooltip(ShoppingTooltip1)
        RefreshVisibleMarketTooltip(ShoppingTooltip2)
    end)
end

