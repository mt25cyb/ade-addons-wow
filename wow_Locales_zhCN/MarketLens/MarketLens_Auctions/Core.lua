-- MarketLens_Auctions 1.7.1 · zhCN 本地化（基准 enUS 1.7.1）
local addonName, ns = ...

local isZh = GetLocale and GetLocale() == "zhCN"
local isGerman = GetLocale and GetLocale() == "deDE"
local L = isZh and {
    COLUMN = "MarketLens",
    CHECKING = "检查中…",
    BEST = "最优价格",
    CHECK = "检查价格",
    UNDERCUT = "%d 个被压价",
    ALL_BEST = "全部为最优价格",
    CANCEL_NEXT = "取消压价（%d）",
    CANCELING = "取消中…",
    BID_SKIPPED = "%d 个有出价已跳过",
    CANCEL_TOOLTIP_TITLE = "取消被压价的拍卖",
    CANCEL_TOOLTIP = "每次点击从最近一次价格检查中精确取消一个拍卖。有出价的拍卖出于安全考虑会被跳过。",
    RECHECK_HINT = "市场大幅波动后请再次检查价格。",
} or isGerman and {
    COLUMN = "MarketLens",
    CHECKING = "Prüfe…",
    BEST = "Bestpreis",
    CHECK = "Preise prüfen",
    UNDERCUT = "%d unterboten",
    ALL_BEST = "Alle zum Bestpreis",
    CANCEL_NEXT = "Unterbotene abbrechen (%d)",
    CANCELING = "Breche ab…",
    BID_SKIPPED = "%d mit Gebot übersprungen",
    CANCEL_TOOLTIP_TITLE = "Unterbotene Auktionen abbrechen",
    CANCEL_TOOLTIP = "Bricht pro Klick genau eine Auktion aus der letzten Preisprüfung ab. Auktionen mit bestehendem Gebot werden aus Sicherheitsgründen übersprungen.",
    RECHECK_HINT = "Nach größeren Marktänderungen Preise erneut prüfen.",
} or {
    COLUMN = "MarketLens",
    CHECKING = "Checking…",
    BEST = "Best price",
    CHECK = "Check prices",
    UNDERCUT = "%d undercut",
    ALL_BEST = "All at best price",
    CANCEL_NEXT = "Cancel undercut (%d)",
    CANCELING = "Cancelling…",
    BID_SKIPPED = "%d with bids skipped",
    CANCEL_TOOLTIP_TITLE = "Cancel undercut auctions",
    CANCEL_TOOLTIP = "Cancels exactly one auction per click from the latest price check. Auctions with an existing bid are skipped for safety.",
    RECHECK_HINT = "Run another price check after larger market changes.",
}

local snapshots = {}
local queuedKeys = {}
local layoutInstalled = false
local checkButton
local cancelButton
local summaryText
local euiSkin
local euiLooksHooked = false
local CheckPrices

local checkGeneration = 0
local lastCheckComplete = false
local undercutTotal = 0
local blockedBidCount = 0
local cancelQueue = {}
local pendingCancelAuctionID
local ignoredCancelIDs = {}
local reconcileGeneration = 0
local controlsAreaVisible = true

local function API()
    return type(_G.MarketLensAPI) == "table" and _G.MarketLensAPI or nil
end

local function Serialize(itemKey)
    local api = API()
    if api and type(api.SerializeAuctionItemKey) == "function" then
        return api.SerializeAuctionItemKey(itemKey)
    end
    if not itemKey then return nil end
    return table.concat({
        itemKey.itemID or 0,
        itemKey.itemLevel or 0,
        itemKey.itemSuffix or 0,
        itemKey.battlePetSpeciesID or 0,
    }, ":")
end

local function Money(value)
    local api = API()
    return api and api.FormatMoney and api.FormatMoney(value) or tostring(value or "-")
end

local function AuctionID(rowData)
    return rowData and (tonumber(rowData.auctionID) or tonumber(rowData.ownedAuctionID)) or nil
end

local function OwnedList()
    local out = {}
    if not C_AuctionHouse then return out end

    if type(C_AuctionHouse.GetOwnedAuctions) == "function" then
        local ok, list = pcall(C_AuctionHouse.GetOwnedAuctions)
        if ok and type(list) == "table" then return list end
    end

    if type(C_AuctionHouse.GetNumOwnedAuctions) == "function" and type(C_AuctionHouse.GetOwnedAuctionInfo) == "function" then
        for i = 1, (C_AuctionHouse.GetNumOwnedAuctions() or 0) do
            local info = C_AuctionHouse.GetOwnedAuctionInfo(i)
            if info then out[#out + 1] = info end
        end
    end
    return out
end

local function GetStatus(rowData)
    if not rowData or not rowData.itemKey then return nil end
    if Enum and Enum.AuctionStatus and rowData.status == Enum.AuctionStatus.Sold then return nil end

    local key = Serialize(rowData.itemKey)
    if not key then return nil end
    if queuedKeys[key] then return "checking" end

    local snapshot = snapshots[key]
    if not snapshot or not tonumber(snapshot.minPrice) then return nil end

    local ownPrice = tonumber(rowData.buyoutAmount) or 0
    local lowestPrice = tonumber(snapshot.minPrice) or 0
    if ownPrice <= 0 or lowestPrice <= 0 then return nil end

    if lowestPrice < ownPrice then
        local difference = ownPrice - lowestPrice
        return "under", difference, (difference / ownPrice) * 100, lowestPrice
    end
    return "best", 0, 0, lowestPrice
end

local function Dirty()
    local auctionsFrame = AuctionHouseFrame and AuctionHouseFrame.AuctionsFrame
    local list = auctionsFrame and auctionsFrame.AllAuctionsList
    if list and type(list.DirtyScrollFrame) == "function" then list:DirtyScrollFrame() end
end

local function IsEllesmereSkinEnabled()
    if not euiSkin then return false end
    local api = _G.MarketLensAPI
    return type(api) == "table" and type(api.IsEllesmereSkinActive) == "function"
        and api.IsEllesmereSkinActive() == true
end

local function ApplyEllesmereSkin(S)
    if S then euiSkin = S end
    if not IsEllesmereSkinEnabled() then return end
    if checkButton and type(euiSkin.Button) == "function" then euiSkin.Button(checkButton) end
    if cancelButton and type(euiSkin.Button) == "function" then euiSkin.Button(cancelButton) end
    if summaryText and type(euiSkin.Font) == "function" then euiSkin.Font(summaryText) end
    if not euiLooksHooked and type(euiSkin.OnLooksChanged) == "function" then
        euiLooksHooked = true
        euiSkin.OnLooksChanged(function()
            if checkButton and type(euiSkin.Button) == "function" then euiSkin.Button(checkButton) end
            if cancelButton and type(euiSkin.Button) == "function" then euiSkin.Button(cancelButton) end
            if summaryText and type(euiSkin.Font) == "function" then euiSkin.Font(summaryText) end
        end)
    end
end

local function IsChecking()
    return next(queuedKeys) ~= nil
end

local function QueueCount()
    return #cancelQueue
end

local function UpdateControls()
    local checking = IsChecking()

    if checkButton then
        checkButton:SetEnabled(not checking and pendingCancelAuctionID == nil)
        checkButton:SetText(checking and L.CHECKING or L.CHECK)
    end

    if summaryText then
        if checking then
            summaryText:SetText(L.CHECKING)
        elseif not lastCheckComplete then
            summaryText:SetText("")
        elseif undercutTotal <= 0 then
            summaryText:SetText("|cff66dd88" .. L.ALL_BEST .. "|r")
        else
            local text = string.format(L.UNDERCUT, undercutTotal)
            if blockedBidCount > 0 then
                text = text .. " |cff888888· " .. string.format(L.BID_SKIPPED, blockedBidCount) .. "|r"
            end
            summaryText:SetText(text)
        end
    end

    if cancelButton then
        local count = QueueCount()
        cancelButton:SetEnabled(lastCheckComplete and not checking and pendingCancelAuctionID == nil and count > 0)
        if pendingCancelAuctionID then
            cancelButton:SetText(L.CANCELING)
        else
            cancelButton:SetText(string.format(L.CANCEL_NEXT, count))
        end
        cancelButton:SetShown(controlsAreaVisible and (pendingCancelAuctionID ~= nil or count > 0))
    end
end

local function SetControlsShown(shown)
    controlsAreaVisible = shown == true
    if checkButton then checkButton:SetShown(controlsAreaVisible) end
    if summaryText then summaryText:SetShown(controlsAreaVisible) end
    if cancelButton then
        local count = QueueCount()
        cancelButton:SetShown(controlsAreaVisible and (pendingCancelAuctionID ~= nil or count > 0))
    end
end

local function IsOwnedAuctionPresent(auctionID)
    if not auctionID then return false end
    for _, rowData in ipairs(OwnedList()) do
        if AuctionID(rowData) == auctionID then return true end
    end
    return false
end

local function PruneCancelQueue()
    if #cancelQueue == 0 then return end
    local present = {}
    for _, rowData in ipairs(OwnedList()) do
        local auctionID = AuctionID(rowData)
        if auctionID then present[auctionID] = true end
    end

    local kept = {}
    for _, entry in ipairs(cancelQueue) do
        if entry.auctionID and present[entry.auctionID] then
            kept[#kept + 1] = entry
        end
    end
    cancelQueue = kept
end

local function BuildCancelQueue()
    wipe(cancelQueue)
    undercutTotal = 0
    blockedBidCount = 0

    for _, rowData in ipairs(OwnedList()) do
        local status, difference, percent, lowestPrice = GetStatus(rowData)
        if status == "under" then
            local auctionID = AuctionID(rowData)
            if auctionID and not ignoredCancelIDs[auctionID] then
                undercutTotal = undercutTotal + 1
                local cancelCost = 0
                if C_AuctionHouse and type(C_AuctionHouse.GetCancelCost) == "function" then
                    local ok, value = pcall(C_AuctionHouse.GetCancelCost, auctionID)
                    if ok then cancelCost = tonumber(value) or 0 end
                end

                if cancelCost > 0 then
                    blockedBidCount = blockedBidCount + 1
                else
                    cancelQueue[#cancelQueue + 1] = {
                        auctionID = auctionID,
                        itemKey = rowData.itemKey,
                        ownPrice = tonumber(rowData.buyoutAmount) or 0,
                        lowestPrice = tonumber(lowestPrice) or 0,
                        difference = tonumber(difference) or 0,
                        percent = tonumber(percent) or 0,
                    }
                end
            end
        end
    end
end

local function FinalizePriceCheck(generation)
    if generation ~= checkGeneration then return end
    if IsChecking() then return end
    lastCheckComplete = true
    BuildCancelQueue()
    Dirty()
    UpdateControls()
end

local function ReconcileCancelQueue()
    if not lastCheckComplete or IsChecking() then return end
    BuildCancelQueue()
    UpdateControls()
    Dirty()
end

local function ScheduleReconcile(delay)
    reconcileGeneration = reconcileGeneration + 1
    local generation = reconcileGeneration
    C_Timer.After(tonumber(delay) or 0, function()
        if generation ~= reconcileGeneration then return end
        ReconcileCancelQueue()
    end)
end

local function ResolvePendingCancel(markIgnored)
    if not pendingCancelAuctionID then return end
    local completedID = pendingCancelAuctionID
    pendingCancelAuctionID = nil
    if markIgnored then ignoredCancelIDs[completedID] = true end
    ReconcileCancelQueue()
    -- Blizzard's owned-auction cache can update a frame or two after the event.
    -- Reconcile once more after it settles so the counter/button cannot remain stale.
    ScheduleReconcile(0.35)
end

local function CancelNextUndercut()
    if not C_AuctionHouse or type(C_AuctionHouse.CancelAuction) ~= "function" then return end
    if pendingCancelAuctionID or IsChecking() or not lastCheckComplete then return end

    ReconcileCancelQueue()

    while #cancelQueue > 0 do
        local entry = cancelQueue[1]
        local auctionID = entry and entry.auctionID
        if not auctionID or not IsOwnedAuctionPresent(auctionID) then
            table.remove(cancelQueue, 1)
        else
            local cancelCost = 0
            if type(C_AuctionHouse.GetCancelCost) == "function" then
                local ok, value = pcall(C_AuctionHouse.GetCancelCost, auctionID)
                if ok then cancelCost = tonumber(value) or 0 end
            end
            if cancelCost > 0 then
                ignoredCancelIDs[auctionID] = true
                ReconcileCancelQueue()
            else
                local canCancel = true
                if type(C_AuctionHouse.CanCancelAuction) == "function" then
                    local ok, value = pcall(C_AuctionHouse.CanCancelAuction, auctionID)
                    canCancel = ok and value == true
                end

                if not canCancel then
                    ignoredCancelIDs[auctionID] = true
                    ReconcileCancelQueue()
                else
                    -- CancelAuction is hardware-event protected. This call deliberately
                    -- happens directly inside this button's OnClick handler, so every
                    -- cancelled auction still requires one real player click.
                    pendingCancelAuctionID = auctionID
                    UpdateControls()
                    C_AuctionHouse.CancelAuction(auctionID)

                    -- Safety fallback for clients where AUCTION_CANCELED arrives late or
                    -- the Owned Auctions refresh is delayed. Never auto-cancel another
                    -- auction here; this only re-enables the button for the next click.
                    C_Timer.After(2.0, function()
                        if pendingCancelAuctionID ~= auctionID then return end
                        if not IsOwnedAuctionPresent(auctionID) then
                            ResolvePendingCancel(false)
                        else
                            -- A protected cancel can fail because the auction was sold or
                            -- removed between the price check and this click. Do not keep a
                            -- stale ID in the current queue forever; the next manual price
                            -- check is allowed to consider it again if it really still exists.
                            ResolvePendingCancel(true)
                        end
                    end)
                    return
                end
            end
        end
    end

    UpdateControls()
end

local function EnsureControls()
    if checkButton and cancelButton and summaryText then return true end
    local auctionsFrame = AuctionHouseFrame and AuctionHouseFrame.AuctionsFrame
    if not auctionsFrame then return false end

    if not checkButton then
        checkButton = CreateFrame("Button", "MarketLensAuctionPriceCheckButton", auctionsFrame, "UIPanelButtonTemplate")
        checkButton:SetSize(112, 24)
        local refresh = auctionsFrame.RefreshButton or auctionsFrame.RefreshAuctionsButton or auctionsFrame.Refresh
        if refresh and type(refresh.GetObjectType) == "function" then
            checkButton:SetPoint("RIGHT", refresh, "LEFT", -8, 0)
        else
            checkButton:SetPoint("TOPRIGHT", auctionsFrame, "TOPRIGHT", -42, -8)
        end
        checkButton:SetText(L.CHECK)
        checkButton:SetScript("OnClick", function()
            if CheckPrices then CheckPrices() end
        end)
    end

    if not cancelButton then
        cancelButton = CreateFrame("Button", "MarketLensAuctionCancelNextButton", auctionsFrame, "UIPanelButtonTemplate")
        cancelButton:SetSize(220, 24)
        cancelButton:SetPoint("RIGHT", checkButton, "LEFT", -8, 0)
        cancelButton:SetText(string.format(L.CANCEL_NEXT, 0))
        cancelButton:SetScript("OnClick", CancelNextUndercut)
        cancelButton:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(L.CANCEL_TOOLTIP_TITLE, 1, 0.82, 0)
            GameTooltip:AddLine(L.CANCEL_TOOLTIP, 1, 1, 1, true)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.RECHECK_HINT, 0.65, 0.65, 0.65, true)
            GameTooltip:Show()
        end)
        cancelButton:SetScript("OnLeave", GameTooltip_Hide)
    end

    if not summaryText then
        summaryText = auctionsFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        summaryText:SetJustifyH("RIGHT")
        summaryText:SetPoint("RIGHT", cancelButton, "LEFT", -10, 0)
        summaryText:SetWidth(190)
        summaryText:SetText("")
    end

    local list = auctionsFrame.AllAuctionsList
    if list and not list._marketLensControlVisibilityHooked and type(list.HookScript) == "function" then
        list._marketLensControlVisibilityHooked = true
        list:HookScript("OnShow", function() SetControlsShown(true) end)
        list:HookScript("OnHide", function() SetControlsShown(false) end)
        SetControlsShown(list:IsShown())
    end

    local api = API()
    if not euiSkin and api and type(api.GetEllesmereSkin) == "function" then euiSkin = api.GetEllesmereSkin() end
    ApplyEllesmereSkin(euiSkin)
    UpdateControls()
    return true
end

-- The custom column is deliberately a native TableBuilder column. That means
-- Blizzard/EllesmereUI keeps ownership of the row background, headers, hover
-- state and spacing; MarketLens only supplies the small status text.
MarketLensAuctionStatusCellMixin = MarketLensAuctionStatusCellMixin or CreateFromMixins(TableBuilderCellMixin)

function MarketLensAuctionStatusCellMixin:Init(owner)
    self.owner = owner
    if self.Text then
        self.Text:SetFontObject(Number13FontGray or GameFontHighlightSmall)
        self.Text:SetJustifyH("RIGHT")
    end
end

function MarketLensAuctionStatusCellMixin:Populate(rowData)
    self.rowData = rowData
    if not self.Text then return end

    local status, difference = GetStatus(rowData)
    if status == "checking" then
        self.Text:SetText("|cff888888" .. L.CHECKING .. "|r")
    elseif status == "under" then
        self.Text:SetText("|cffff6666-" .. Money(difference) .. "|r")
    elseif status == "best" then
        self.Text:SetText("|cff66dd88" .. L.BEST .. "|r")
    else
        self.Text:SetText("|cff777777—|r")
    end
end

local function InstallNativeStatusColumn()
    if layoutInstalled then return true end
    local auctionsFrame = AuctionHouseFrame and AuctionHouseFrame.AuctionsFrame
    local list = auctionsFrame and auctionsFrame.AllAuctionsList
    if not auctionsFrame or not list or not AuctionHouseTableBuilder or type(AuctionHouseTableBuilder.GetAllAuctionsLayout) ~= "function" then
        return false
    end

    local originalLayout = AuctionHouseTableBuilder.GetAllAuctionsLayout(auctionsFrame, list)
    if type(originalLayout) ~= "function" then return false end

    local function MarketLensLayout(tableBuilder)
        originalLayout(tableBuilder)
        if type(tableBuilder.AddUnsortableFixedWidthColumn) == "function" then
            tableBuilder:AddUnsortableFixedWidthColumn(
                auctionsFrame,
                0,
                108,
                4,
                8,
                L.COLUMN,
                "MarketLensAuctionStatusCellTemplate"
            )
        end
    end

    list:SetTableBuilderLayout(MarketLensLayout)
    list._marketLensStatusColumn = true
    layoutInstalled = true
    Dirty()
    return true
end

CheckPrices = function()
    local api = API()
    if not api or type(api.RequestAuctionSnapshot) ~= "function" then return end

    local owned = OwnedList()
    checkGeneration = checkGeneration + 1
    local generation = checkGeneration

    wipe(queuedKeys)
    wipe(cancelQueue)
    wipe(ignoredCancelIDs)
    reconcileGeneration = reconcileGeneration + 1
    undercutTotal = 0
    blockedBidCount = 0
    pendingCancelAuctionID = nil
    lastCheckComplete = false

    if #owned == 0 then
        lastCheckComplete = true
        UpdateControls()
        Dirty()
        return
    end

    for _, rowData in ipairs(owned) do
        local key = Serialize(rowData.itemKey)
        if key and not queuedKeys[key] then
            queuedKeys[key] = true
            snapshots[key] = nil
            api.RequestAuctionSnapshot(rowData.itemKey, { priority = 20 }, function(snapshot)
                if generation ~= checkGeneration then return end
                queuedKeys[key] = nil
                if snapshot then snapshots[key] = snapshot end
                Dirty()
                if not IsChecking() then
                    FinalizePriceCheck(generation)
                else
                    UpdateControls()
                end
            end)
        end
    end

    -- If every row was missing an ItemKey there is nothing asynchronous to wait for.
    if not IsChecking() then FinalizePriceCheck(generation) end
    Dirty()
    UpdateControls()
end

local function Ensure()
    InstallNativeStatusColumn()
    EnsureControls()
    UpdateControls()
end

local event = CreateFrame("Frame")
for _, name in ipairs({ "ADDON_LOADED", "AUCTION_HOUSE_SHOW", "OWNED_AUCTIONS_UPDATED", "AUCTION_CANCELED" }) do
    event:RegisterEvent(name)
end

event:SetScript("OnEvent", function(_, eventName, arg1)
    if eventName == "ADDON_LOADED" and arg1 ~= "Blizzard_AuctionHouseUI" and arg1 ~= addonName then return end

    C_Timer.After(0, Ensure)

    if eventName == "AUCTION_CANCELED" then
        local auctionID = tonumber(arg1)
        if pendingCancelAuctionID and (not auctionID or auctionID == pendingCancelAuctionID) then
            ResolvePendingCancel(false)
        elseif lastCheckComplete then
            ReconcileCancelQueue()
        end
    elseif eventName == "OWNED_AUCTIONS_UPDATED" then
        -- Price checks remain intentionally manual. The latest completed check owns
        -- the cancel queue; auction updates only prune entries that no longer exist.
        if pendingCancelAuctionID and not IsOwnedAuctionPresent(pendingCancelAuctionID) then
            ResolvePendingCancel(false)
        elseif lastCheckComplete then
            ReconcileCancelQueue()
        end
        if lastCheckComplete then ScheduleReconcile(0.35) end
        C_Timer.After(0, Dirty)
    end
end)

local skinAPI = API()
if skinAPI and type(skinAPI.RegisterEllesmereSkinCallback) == "function" then
    skinAPI.RegisterEllesmereSkinCallback(function(S)
        euiSkin = S
        ApplyEllesmereSkin(S)
    end)
end
