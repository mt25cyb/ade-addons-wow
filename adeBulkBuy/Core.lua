-- Core.lua: what a vendor item costs, how many you can buy, and the buying
-- itself. The game sells at most one stack per purchase, so a bigger order
-- goes through as several purchases, one every BUY_INTERVAL seconds.

local addonName = ...
local A = _G.adeBulkBuy
local ns = { UI = nil }
A.BB = A


local BB = A

-- 存档装配 + 本地化（ADE v7.2）
function A:InitDB()
    if type(_G.ADEDB_BULKBUY) ~= "table" then _G.ADEDB_BULKBUY = {} end
    local db = _G.ADEDB_BULKBUY
    if type(db.settings) ~= "table" then db.settings = {} end
    if A.MergeDefaults then A.MergeDefaults(db.settings, A.DEFAULTS.settings) end
    self.db = db.settings
    return self.db
end

-- slash：/adebulkbuy hint 开关提示行，其余打印帮助
_G.SLASH_ADEBULKBUY1 = "/adebulkbuy"
_G.SLASH_ADEBULKBUY2 = "/abuy"
SlashCmdList.ADEBULKBUY = function(msg)
    if not A.db then A:InitDB() end
    local cmd = (msg or ""):lower():match("^%s*(%S*)") or ""
    if cmd == "hint" then
        A.db.hint = not A.db.hint
        A.BB:Print(A.L.PRINT_HINT, A.db.hint and A.L.ON or A.L.OFF)
    else
        A.BB:Print(A.L.CMD_HELP)
    end
end

BB.BUY_INTERVAL = 0.3
BB.REAGENT_BAG = (Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag) or 5
BB.LAST_NORMAL_BAG = NUM_BAG_SLOTS or 4

function BB:Print(fmt, ...)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff33ccff adeBulkBuy|r: " .. fmt:format(...)) end
end

local function getItemCount(link)
    if not link or not C_Item.GetItemCount then return 0 end
    return C_Item.GetItemCount(link, false, false, true) or 0
end

-- Everything about vendor slot `index`, or nil when there is nothing to buy
-- there. Prices and costs are per purchase, and one purchase gives
-- `stackCount` items (most things 1; some vendors sell in fives or twenties).
function BB:Info(index)
    local info = C_MerchantFrame and C_MerchantFrame.GetItemInfo and C_MerchantFrame.GetItemInfo(index)
    if not info or not info.name then return nil end
    local itemID = GetMerchantItemID and GetMerchantItemID(index)
    local i = {
        index = index, itemID = itemID, name = info.name, texture = info.texture,
        link = GetMerchantItemLink and GetMerchantItemLink(index) or info.name,
        price = info.price or 0, stackCount = math.max(info.stackCount or 1, 1),
        numAvailable = info.numAvailable or -1, currencyID = info.currencyID,
        purchasable = info.isPurchasable ~= false,
        maxStack = math.max(GetMerchantItemMaxStack and GetMerchantItemMaxStack(index) or 1, 1),
        costs = {},
    }
    if info.hasExtendedCost and GetMerchantItemCostInfo then
        for c = 1, GetMerchantItemCostInfo(index) or 0 do
            local texture, value, link, currencyName = GetMerchantItemCostItem(index, c)
            if value and value > 0 then
                local have, capped
                if currencyName then
                    local ci = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfoFromLink
                        and link and C_CurrencyInfo.GetCurrencyInfoFromLink(link)
                    have = ci and ci.quantity or 0
                    -- A season or weekly cap means it can't simply be earned back.
                    capped = ci and ((ci.maxQuantity or 0) > 0 or (ci.maxWeeklyQuantity or 0) > 0) or false
                else
                    have = link and getItemCount(link) or 0
                end
                i.costs[#i.costs + 1] = {
                    texture = texture, value = value, link = link, have = have,
                    currency = currencyName ~= nil, capped = capped,
                    name = currencyName or (link and link:match("%[(.-)%]")) or "?",
                }
            end
        end
    end
    return i
end

-- How many you carry, and how many counting the bank and warband bank.
function BB:Owned(itemID)
    if not itemID or not C_Item.GetItemCount then return 0, 0 end
    local bags = C_Item.GetItemCount(itemID, false, false, true) or 0
    local all = C_Item.GetItemCount(itemID, true, false, true, true) or bags
    return bags, math.max(all, bags)
end

-- How many to buy to end up carrying `target`, in whole purchases.
function BB:ToReach(i, target, have)
    local need = math.max((tonumber(target) or 0) - (have or 0), 0)
    return math.ceil(need / i.stackCount) * i.stackCount
end

-- Why an order needs a second click to confirm, or nil. The game asks
-- before one purchase over 150 gold; a bulk order is many purchases, so
-- the same goes for the order's total. Currencies with a cap can't just
-- be earned back, and nor can half of what you hold of any currency.
BB.HIGH_PRICE = MERCHANT_HIGH_PRICE_COST or 1500000
function BB:Warning(i, qty)
    local money, others = self:Cost(i, qty)
    for n, c in ipairs(others) do
        local cost = i.costs[n]
        if cost.currency and c.amount > 0 then
            if cost.capped then
                return A.L.SPENDS_CAPPED:format(c.amount, cost.have, c.name)
            elseif c.amount * 2 > cost.have then
                return A.L.SPENDS:format(c.amount, cost.have, c.name)
            end
        end
    end
    if money >= self.HIGH_PRICE then
        return A.L.COSTS:format(GetMoneyString(money, true))
    end
end

-- How many more of itemID fit in the bags: empty slots that take it, plus the
-- room left on stacks of it you already carry. nil when the game hasn't told
-- us the item's stack size yet (then bag space isn't checked).
function BB:BagRoom(itemID)
    local stackSize = itemID and C_Item and C_Item.GetItemMaxStackSizeByID and C_Item.GetItemMaxStackSizeByID(itemID)
    if not stackSize or stackSize < 1 then return nil end
    local family = C_Item.GetItemFamily and C_Item.GetItemFamily(itemID) or 0
    local isReagent = C_Item.GetItemInfo and select(17, C_Item.GetItemInfo(itemID))
    local room = 0
    local function bag(b)
        for slot = 1, C_Container.GetContainerNumSlots(b) or 0 do
            local it = C_Container.GetContainerItemInfo(b, slot)
            if it and it.itemID == itemID then
                room = room + math.max(stackSize - (it.stackCount or 1), 0)
            end
        end
        local free, bagFamily = C_Container.GetContainerNumFreeSlots(b)
        -- Profession bags (herb bag, mining bag...) take only their own kind.
        local takes = not bagFamily or bagFamily == 0 or (bit and bit.band(family or 0, bagFamily) ~= 0)
        if takes then room = room + (free or 0) * stackSize end
    end
    for b = 0, self.LAST_NORMAL_BAG do bag(b) end
    if isReagent then bag(self.REAGENT_BAG) end
    return room
end

-- The most you can buy right now, in items (a whole number of purchases),
-- and what limits it: "money", the name of a cost, "stock" or "bag space".
function BB:MaxBuyable(i)
    local purchases, why = math.huge, nil
    local function limit(n, reason)
        n = math.max(math.floor(n), 0)
        if n < purchases then purchases, why = n, reason end
    end
    if i.price > 0 then limit(GetMoney() / i.price, "money") end
    for _, c in ipairs(i.costs) do limit(c.have / c.value, c.name) end
    if i.numAvailable >= 0 then limit(i.numAvailable, "stock") end
    local room = self:BagRoom(i.itemID)
    if room then limit(room / i.stackCount, "bag space") end
    if purchases == math.huge then purchases, why = 1000, "per order" end
    return purchases * i.stackCount, why
end

-- Round a typed amount to whole purchases (vendors selling in fives can't
-- sell you 7), never below one purchase.
function BB:Round(i, qty)
    qty = math.floor(tonumber(qty) or 0)
    local n = math.max(math.floor(qty / i.stackCount + 0.5), 1)
    return n * i.stackCount
end

-- The most one purchase can be, in items: the game's limit, in whole
-- purchases of stackCount.
function BB:PerPurchase(i)
    return math.max(math.floor(i.maxStack / i.stackCount), 1) * i.stackCount
end

-- An order of qty items as a list of purchase sizes, each at most one stack.
function BB:Chunks(i, qty)
    local per = self:PerPurchase(i)
    local chunks = {}
    while qty > 0 do
        local n = math.min(per, qty)
        chunks[#chunks + 1] = n
        qty = qty - n
    end
    return chunks
end

-- Total cost of qty items: money in copper, and { name, texture, amount } per other cost.
function BB:Cost(i, qty)
    local purchases = math.floor(qty / i.stackCount)
    local others = {}
    for _, c in ipairs(i.costs) do
        others[#others + 1] = { name = c.name, texture = c.texture, link = c.link, amount = c.value * purchases }
    end
    return i.price * purchases, others
end

-- Where the item is now: the list can shift while buying (a limited item
-- selling out drops off it), so check by item ID before every purchase.
function BB:FindIndex(itemID, hint)
    if GetMerchantItemID(hint) == itemID then return hint end
    for idx = 1, GetMerchantNumItems() do
        if GetMerchantItemID(idx) == itemID then return idx end
    end
end

-- Buy qty items of vendor slot `index`, one stack per purchase.
function BB:Buy(i, qty)
    if self.order then return false end
    self.order = { itemID = i.itemID, index = i.index, link = i.link, chunks = self:Chunks(i, qty),
                   total = qty, bought = 0 }
    self:Step()
    return true
end

function BB:Step()
    local o = self.order
    if not o then return end
    local n = table.remove(o.chunks, 1)
    if not n then return self:Finish() end
    local idx = self:FindIndex(o.itemID, o.index)
    if not idx then return self:Finish(A.L.VENDOR_GONE) end
    o.index = idx
    BuyMerchantItem(idx, n)
    o.bought = o.bought + n
    if A.UI and A.UI.Progress then A.UI.Progress(A.UI, o) end
    if #o.chunks == 0 then return self:Finish() end
    C_Timer.After(self.BUY_INTERVAL, function()
        if self.order == o then self:Step() end
    end)
end

function BB:Finish(problem)
    local o = self.order
    self.order = nil
    if not o then return end
    if problem then
        self:Print(A.L.STOPPED_LOG, o.bought, o.total, o.link, problem)
    end
    if A.UI and A.UI.Done then A.UI.Done(A.UI, o, problem) end
end

function BB:Stop(problem)
    if self.order then self:Finish(problem) end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("MERCHANT_CLOSED")
events:RegisterEvent("UI_ERROR_MESSAGE")
events:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_LOGIN" then
        if not A.db then A:InitDB() end
        BB.db = A.db                         -- BB 与 A 同表，db 即 settings 表
        if A.UI and A.UI.Hook then A.UI:Hook() end
    elseif event == "MERCHANT_CLOSED" then
        BB:Stop(A.L.VENDOR_CLOSED)
        if A.UI and A.UI.Close then A.UI:Close() end
    elseif event == "UI_ERROR_MESSAGE" then
        -- Bags full, out of money, item sold out: stop rather than keep trying.
        local _, message = ...
        BB:Stop(message or A.L.GAME_REFUSED)
    end
end)
