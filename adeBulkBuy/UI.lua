-- UI.lua: shift-right-click on a vendor item opens a small window to pick an
-- amount, see the total cost, and buy. Every other click is left to the game.
--
-- The number in the box means one of two things, picked by the checkbox:
-- how many to buy, or ("Buy up to") how many you want to end up carrying.
-- Everything below works on the box's number and asks ToBuy() what that
-- means in purchases.

local addonName = ...
local A = _G.adeBulkBuy
local BB = A.BB
local L = A.L

local UI = {}
A.UI = UI

local function costText(i, qty)
    local money, others = BB:Cost(i, qty)
    local parts = {}
    if money > 0 then parts[#parts + 1] = GetMoneyString(money, true) end
    for _, c in ipairs(others) do
        parts[#parts + 1] = ("%s |T%s:0|t %s"):format(BreakUpLargeNumbers and BreakUpLargeNumbers(c.amount) or c.amount,
            tostring(c.texture or ""), c.name)
    end
    return #parts > 0 and table.concat(parts, "  ") or L.FREE
end

-- 单件价格：商人按组出售（i.price 是每组价），单价 = 组价 / 每组个数。
-- 不能复用 Cost(i,1)（floor(1/stackCount)=0 会算成免费，TKBulkBuy 的 Cost 语义是按组）。
local function unitCostText(i)
    local n = math.max(i.stackCount or 1, 1)
    local parts = {}
    local per = math.floor((i.price or 0) / n)
    if per > 0 then parts[#parts + 1] = GetMoneyString(per, true) end
    for _, c in ipairs(i.costs or {}) do
        local amt = math.floor((c.value or 0) / n)
        if amt > 0 then
            parts[#parts + 1] = ("%s |T%s:0|t %s"):format(
                BreakUpLargeNumbers and BreakUpLargeNumbers(amt) or amt,
                tostring(c.texture or ""), c.name)
        end
    end
    return #parts > 0 and table.concat(parts, "  ") or L.FREE
end

-- 本地化数量摘要：中文无复数，组/余量走本地化模板。
local function stacksText(i, qty)
    local per = BB:PerPurchase(i)
    local full, rest = math.floor(qty / per), qty % per
    if full == 0 then return tostring(qty) end
    local inner = (L.STACK_PART):format(full)
    if rest > 0 then inner = inner .. (L.STACK_REST):format(rest) end
    return (L.STACKS_TEXT):format(qty, inner)
end

-- BB:MaxBuyable 返回的 why 是英文标识或替代货币名；标识映射到本地化键。
local WHY_LABEL = {
    ["money"] = "WHY_MONEY", ["stock"] = "WHY_STOCK",
    ["bag space"] = "WHY_BAG", ["per order"] = "WHY_PER_ORDER",
}
local function whyText(why)
    if not why then return L.WHY_UNKNOWN end
    local key = WHY_LABEL[why]
    return key and L[key] or why  -- 替代货币名直接用原名
end

local function button(parent, text, width)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 22)
    b:SetText(text)
    return b
end

function UI:Build()
    if self.frame then return end
    -- 背景与边框：TKBulkBuy 原版 tooltip 风格（UI.lua:44-57）；
    -- 宽度回到 310（230 宽会裁切中文长文案），数量条仍保留 BuyEmAll 外观。
    local f = CreateFrame("Frame", "adeBulkBuyFrame", UIParent, "BackdropTemplate")
    f:SetSize(280, 266)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:EnableKeyboard(true)
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    f:SetBackdropColor(0.05, 0.05, 0.08, 0.97)
    f:SetBackdropBorderColor(0.5, 0.5, 0.6, 1)
    tinsert(UISpecialFrames, "adeBulkBuyFrame")

    -- TKBulkBuy 元素：物品图标 + 名称 + 单价 + 持有量（顶部）
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(32, 32)
    f.icon:SetPoint("TOPLEFT", 12, -12)
    f.name = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    f.name:SetPoint("TOPLEFT", f.icon, "TOPRIGHT", 8, -2)
    f.name:SetPoint("RIGHT", -12, 0)
    f.name:SetJustifyH("LEFT")
    f.name:SetWordWrap(false)
    -- 信息行两段（相对定位）：价格行（每组/单价）+ 持有量行（你拥有 n 个）
    f.priceLine = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.priceLine:SetPoint("TOPLEFT", f.icon, "BOTTOMLEFT", 0, -4)
    f.priceLine:SetPoint("RIGHT", -12, 0)
    f.priceLine:SetJustifyH("LEFT")
    f.priceLine:SetWordWrap(false)
    f.ownCount = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.ownCount:SetPoint("TOPLEFT", f.priceLine, "BOTTOMLEFT", 0, -4)
    f.ownCount:SetPoint("RIGHT", -12, 0)
    f.ownCount:SetJustifyH("LEFT")
    f.ownCount:SetWordWrap(false)

    -- 数量输入区：TKBulkBuy 原版样式（UI.lua:79-93）红方块 -/+ + InputBox 输入框
    -- 输入组件整行居中：- (24) + 间距 + box(120) + 间距 + + (24)
    local box = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    box:SetSize(120, 22)
    box:SetPoint("TOP", f.ownCount, "BOTTOM", 0, -8)
    box:SetAutoFocus(false)
    box:SetNumeric(true)
    box:SetMaxLetters(6)
    box:SetJustifyH("CENTER")
    box:SetText("0")
    local minus = button(f, "-", 24)
    minus:SetPoint("RIGHT", box, "LEFT", -4, 0)
    local plus = button(f, "+", 24)
    plus:SetPoint("LEFT", box, "RIGHT", 4, 0)
    -- 一组 / 最大：输入框下一行（TKBulkBuy 红底金字按钮）
    local stack = button(f, L.STACK, 90)
    stack:SetPoint("TOP", box, "BOTTOM", 0, -8)
    stack:SetPoint("RIGHT", f, "RIGHT", -4)
    local max = button(f, L.MAX, 90)
    max:SetPoint("TOP", box, "BOTTOM", 0, -8)
    max:SetPoint("LEFT", f, "LEFT", 4)
    local upTo = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    upTo:SetSize(22, 22)
    upTo:SetPoint("TOPLEFT", max, "BOTTOMLEFT", 5, -6)
    upTo.label = upTo:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    upTo.label:SetPoint("LEFT", upTo, "RIGHT", 2, 0)
    upTo.label:SetText(L.UP_TO)
    f.total = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.total:SetPoint("TOPLEFT", upTo, "BOTTOMLEFT", 3, -6)
    f.total:SetPoint("RIGHT", -12, 0)
    f.total:SetJustifyH("LEFT")
    f.note = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    f.note:SetPoint("TOPLEFT", f.total, "BOTTOMLEFT", 0, -4)
    f.note:SetPoint("RIGHT", -12, 0)
    f.note:SetJustifyH("LEFT")
    f.note:SetWordWrap(false)
    f.warning = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.warning:SetPoint("TOPLEFT", f.note, "BOTTOMLEFT", 0, -6)
    f.warning:SetPoint("RIGHT", -12, 0)
    f.warning:SetJustifyH("LEFT")
    f.warning:SetWordWrap(false)
    f.warning:SetTextColor(1, 0.55, 0.1)

    -- Buy / Cancel：TKBulkBuy 原版 90x22，底部左右
    local buy = button(f, L.BUY, 90)
    buy:SetPoint("BOTTOMRIGHT", f, "BOTTOM", -4, 12)
    local cancel = button(f, L.CANCEL, 90)
    cancel:SetPoint("BOTTOMLEFT", f, "BOTTOM", 4, 12)

    minus:SetScript("OnClick", function() self:Step(-1) end)
    plus:SetScript("OnClick", function() self:Step(1) end)
    stack:SetScript("OnClick", function() self:AddStack() end)
    max:SetScript("OnClick", function() self:SetMax() end)
    upTo:SetScript("OnClick", function(b) self:SetUpTo(b:GetChecked() and true or false) end)
    -- TKBulkBuy 原版：键盘输入走可见 EditBox，可直接编辑；补方向键快捷调整。
    box:SetScript("OnTextChanged", function(_, userInput) if userInput then self:Render() end end)
    box:SetScript("OnEnterPressed", function() self:Confirm() end)
    box:SetScript("OnEscapePressed", function() self:Close() end)
    box:SetScript("OnKeyDown", function(_, key)
        if key == "LEFT" or key == "DOWN" then self:Step(-1)
        elseif key == "RIGHT" or key == "UP" then self:Step(1) end
    end)
    buy:SetScript("OnClick", function() self:Confirm() end)
    cancel:SetScript("OnClick", function()
        BB:Stop(L.CANCELLED)
        self:Close()
    end)

    f.box, f.buy, f.minus, f.plus, f.stack, f.max, f.upTo = box, buy, minus, plus, stack, max, upTo
    self.frame = f
    f:Hide()
end
function UI:Amount()
    return tonumber(self.frame.box:GetText()) or 0
end

-- What the box's number means in items to buy.
function UI:ToBuy(n)
    n = n or self:Amount()
    if A.db.upTo then return BB:ToReach(self.item, n, self.have) end
    return n
end

function UI:SetAmount(n)
    local i = self.item
    if A.db.upTo then
        -- A total to end up with: anything from one more than you carry to
        -- as many as Max allows on top.
        n = math.min(math.max(math.floor(tonumber(n) or 0), self.have + 1), self.have + math.max(self.max, i.stackCount))
    else
        n = math.min(math.max(BB:Round(i, n), i.stackCount), math.max(self.max, i.stackCount))
    end
    self.frame.box:SetText(tostring(n))
    self:Render()
end

function UI:Step(delta)
    if self.item then self:SetAmount(self:Amount() + delta * self.item.stackCount) end
end

-- Stack: up to the next whole stack, so each click adds one more
-- (20 -> 40 -> 60; 45 -> 60). Never past Max.
function UI:AddStack()
    local i = self.item
    if not i then return end
    local per = BB:PerPurchase(i)
    self:SetAmount((math.floor(self:Amount() / per) + 1) * per)
end

function UI:SetMax()
    if not self.item then return end
    self:SetAmount(A.db.upTo and (self.have + self.max) or self.max)
end

-- Switching keeps the same order: 20 to buy with 37 carried becomes "up to 57".
function UI:SetUpTo(on)
    if not self.item or on == A.db.upTo then return end
    local toBuy = self:ToBuy()
    A.db.upTo = on
    self.frame.upTo:SetChecked(on)
    self:SetAmount(on and (self.have + toBuy) or toBuy)
end

-- Opens the window for vendor slot `index`. Returns false for anything it
-- doesn't handle, so the click goes to the game as usual.
function UI:Open(index, anchor)
    local i = BB:Info(index)
    if not i or not i.itemID or i.currencyID or not i.purchasable or i.numAvailable == 0 then return false end
    if BB.order then return true end -- busy buying; ignore the click
    self:Build()
    self.item = i
    self.max, self.why = BB:MaxBuyable(i)
    self.have, self.haveAll = BB:Owned(i.itemID)
    self.confirming = nil
    local f = self.frame
    f.icon:SetTexture(i.texture)
    -- 名称：纯名称 + 品质色（C_Item.GetItemInfo 第1/3返回，C_Item.GetItemQualityColor；12.x 依据 api-changes-overview-12.x.md:174,176）
    local itemName, _, quality = C_Item.GetItemInfo(i.itemID)
    f.name:SetText(itemName or i.name or i.link)
    local qr, qg, qb = 1, 1, 1
    if quality and C_Item.GetItemQualityColor then
        qr, qg, qb = C_Item.GetItemQualityColor(quality)
    end
    f.name:SetTextColor(qr, qg, qb)
    -- 合并信息行：每组 n 个 <组价>; <单价>/个; 你拥有 n 个
    local each = unitCostText(i)
    local have = self.haveAll > self.have and self.haveAll or self.have
    if i.stackCount > 1 then
        f.priceLine:SetText((L.INFO_STACK):format(i.stackCount, costText(i, i.stackCount), each))
    else
        f.priceLine:SetText((L.INFO_EACH):format(each))
    end
    f.ownCount:SetText((L.OWNED_COUNT):format(have))
    f.upTo:SetChecked(A.db.upTo)
    f:ClearAllPoints()
    if anchor then
        f:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 4)
    else
        f:SetPoint("CENTER")
    end
    f:Show()
    -- Start where you left off with this item, else at one stack as the
    -- game's own split does.
    local last = A.db.last[i.itemID]
    if last and last.upTo == A.db.upTo then
        self:SetAmount(last.n)
    elseif last then
        self:SetAmount(A.db.upTo and (self.have + last.toBuy) or last.toBuy)
    else
        self:SetAmount(A.db.upTo and (self.have + BB:PerPurchase(i)) or BB:PerPurchase(i))
    end
    f.box:SetFocus()
    f.box:HighlightText()
    return true
end

-- Problem with the current amount, or nil when it can be bought.
function UI:Problem()
    local i, n = self.item, self:Amount()
    local toBuy = self:ToBuy(n)
    if self.max < i.stackCount then return L.CANT_BUY end
    if A.db.upTo then
        if toBuy == 0 then return (L.ALREADY_HAVE):format(self.have) end
    elseif n <= 0 then
        return "-"
    elseif n % i.stackCount ~= 0 then
        return (L.STACK_PURCH):format(i.stackCount)
    end
    if toBuy > self.max then return (L.MAX_PURCH):format(self.max) end
end

function UI:Render()
    local f, i = self.frame, self.item
    if not (f and i) then return end
    local toBuy = self:ToBuy()
    local problem = self:Problem()
    if problem then
        f.total:SetText(problem == "-" and L.TOTAL_DASH or ("|cffff4040%s|r"):format(problem))
    else
        f.total:SetText(("%s%s: %s"):format(A.db.upTo and L.BUYS_HEAD or "", stacksText(i, toBuy), costText(i, toBuy)))
    end
    f.note:SetText((L.MAX_LABEL):format(self.max, whyText(self.why), ""))
    -- Any change to the amount takes back a pending confirmation.
    if self.confirming ~= toBuy then self.confirming = nil end
    local warning = not problem and BB:Warning(i, toBuy)
    f.warning:SetText(warning and (warning .. (self.confirming and L.CLICK_CONFIRM or "")) or "")
    f.buy:SetText(self.confirming and L.CONFIRM_BTN or L.BUY)
    f.buy:SetEnabled(not problem and not BB.order)
end

function UI:Confirm()
    local i = self.item
    if not i or BB.order or self:Problem() then return end
    local toBuy = self:ToBuy()
    -- Big or currency-hungry orders take a second click.
    if BB:Warning(i, toBuy) and self.confirming ~= toBuy then
        self.confirming = toBuy
        self:Render()
        return
    end
    self.confirming = nil
    self.frame.box:ClearFocus()
    A.db.last[i.itemID] = { n = self:Amount(), upTo = A.db.upTo, toBuy = toBuy }
    BB:Buy(i, toBuy)
end

function UI:Progress(o)
    local f = self.frame
    if not (f and f:IsShown()) then return end
    f.total:SetText((L.BUYING):format(o.bought, o.total))
    f.warning:SetText("")
    f.buy:SetEnabled(false)
end

function UI:Done(o, problem)
    local f = self.frame
    if not (f and f:IsShown()) then return end
    if problem then
        f.total:SetText(("|cffff4040" .. L.STOPPED .. "|r"):format(o.bought, o.total, problem))
        f.buy:SetEnabled(false)
    else
        self:Close()
    end
end

function UI:Close()
    if self.frame then self.frame:Hide() end
    self.item, self.confirming = nil, nil
end

-- Shift-right-click on a vendor item opens the window; every other click,
-- including shift-left-click (link in chat, the game's own stack split),
-- goes to the game unchanged.
function UI:Hook()
    for n = 1, 12 do
        local btn = _G["MerchantItem" .. n .. "ItemButton"]
        if btn and not btn.tkBulkBuy then
            btn.tkBulkBuy = true
            local original = btn:GetScript("OnClick")
            btn:SetScript("OnClick", function(b, mouse, down)
                if mouse == "RightButton" and IsShiftKeyDown() and not IsControlKeyDown() and not IsAltKeyDown()
                   and MerchantFrame and MerchantFrame.selectedTab == 1 and UI:Open(b:GetID(), b) then
                    return
                end
                if original then return original(b, mouse, down) end
            end)
        end
    end
    -- A line on vendor item tooltips, so the feature can be found.
    if hooksecurefunc and MerchantItemButton_OnEnter and not self.hintHooked then
        self.hintHooked = true
        hooksecurefunc("MerchantItemButton_OnEnter", function(b) self:AddHint(b) end)
    end
end


UI.HINT = L.HINT
function UI:AddHint(b)
    if not A.db then A:InitDB() end
    if not A.db.hint or not (MerchantFrame and MerchantFrame.selectedTab == 1) then return end
    if not (GameTooltip:IsOwned(b) and GameTooltip:IsShown()) then return end
    local info = C_MerchantFrame.GetItemInfo(b:GetID())
    if not info or info.currencyID or info.numAvailable == 0 or info.isPurchasable == false then return end
    GameTooltip:AddLine(self.HINT, 0.4, 0.8, 1)
    GameTooltip:Show()
end
