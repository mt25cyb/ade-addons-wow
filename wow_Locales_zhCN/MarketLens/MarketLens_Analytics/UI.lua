local _, ns = ...

local isZh = GetLocale and GetLocale() == "zhCN"
local isGerman = GetLocale and GetLocale()=="deDE"
local L = isZh and {
    TAB = "概览",
    TITLE = "概览",
    SUB = "账号价值、销售与金币收入的来源。",
    VALUE = "可出售背包价值",
    SALES30 = "30 天销售",
    SALES365 = "365 天销售",
    PROFIT30 = "30 天已追踪利润",
    ITEMS = "最有价值的可出售物品",
    SOURCES = "金币来源 - 30 天",
    ITEM = "物品",
    QTY = "数量",
    TOTAL = "总价值",
    NO_ITEMS = "尚无可估值的背包数据。",
    NO_SOURCES = "尚无溯源数据。从现在起会记录新的销售、拾取与购买。",
    TRACKING = "溯源记录始于 %s",
    RAW = "原始金币",
    CRAFT_TIP = "制造小费",
    FARM_SALE = "刷怪／拾取 + 出售",
    FARM_CRAFT = "刷怪 + 制造 + 出售",
    BUY_CRAFT = "购买 + 制造 + 出售",
    FLIP = "拍卖行倒卖",
    MIXED = "混合制造 + 出售",
    UNKNOWN = "出售 - 来源未知",
    OTHER = "其他收入",
    TRADE_PURCHASE_SALE = "交易购买 + 出售",
    TRADE_GIFT_SALE = "交易赠予 + 出售",
    TRADE_BARTER_SALE = "以物易物 + 出售",
    TRADE_PURCHASE_CRAFT = "交易购买 + 制造 + 出售",
    TRADE_GIFT_CRAFT = "交易赠予 + 制造 + 出售",
    TRADE_BARTER_CRAFT = "以物易物 + 制造 + 出售",
    TRADE_GOLD = "交易 - 收到金币",
    TRADE_MIXED = "交易 - 混合交易",
} or isGerman and {
    TAB="Overview", TITLE="Übersicht", SUB="Bestandswert, Verkäufe und Herkunft deiner Gold-Einnahmen.",
    VALUE="Verkaufbarer Bestandswert", SALES30="Verkäufe 30 Tage", SALES365="Verkäufe 365 Tage", PROFIT30="Getrackter Profit 30 Tage",
    ITEMS="Wertvollste verkaufbare Items", SOURCES="Goldquellen - 30 Tage", ITEM="Item", QTY="Menge", TOTAL="Gesamtwert",
    NO_ITEMS="Noch keine bewertbaren Inventardaten.", NO_SOURCES="Noch keine Herkunftsdaten. Neue Verkäufe, Loot und Käufe werden ab jetzt zugeordnet.",
    TRACKING="Herkunfts-Tracking seit %s", RAW="Rohgold", CRAFT_TIP="Crafting-Trinkgeld", FARM_SALE="Farming/Loot + Verkauf", FARM_CRAFT="Farming + Crafting + Verkauf",
    BUY_CRAFT="Einkauf + Crafting + Verkauf", FLIP="AH-Handel / Flip", MIXED="Gemischtes Crafting + Verkauf", UNKNOWN="Verkauf - Herkunft unbekannt", OTHER="Sonstige Einnahmen",
    TRADE_PURCHASE_SALE="Trade-Kauf + Verkauf", TRADE_GIFT_SALE="Trade-Geschenk + Verkauf", TRADE_BARTER_SALE="Tausch + Verkauf",
    TRADE_PURCHASE_CRAFT="Trade-Kauf + Crafting + Verkauf", TRADE_GIFT_CRAFT="Trade-Geschenk + Crafting + Verkauf", TRADE_BARTER_CRAFT="Tausch + Crafting + Verkauf",
    TRADE_GOLD="Trade - Gold erhalten", TRADE_MIXED="Trade - gemischter Handel",
} or {
    TAB="Overview", TITLE="Overview", SUB="Account value, sales and the origin of your gold income.",
    VALUE="Sellable inventory value", SALES30="Sales 30 days", SALES365="Sales 365 days", PROFIT30="Tracked profit 30 days",
    ITEMS="Most valuable sellable items", SOURCES="Gold sources - 30 days", ITEM="Item", QTY="Qty", TOTAL="Total value",
    NO_ITEMS="No market-valued inventory data yet.", NO_SOURCES="No provenance data yet. New sales, loot and purchases are tracked from now on.",
    TRACKING="Provenance tracking since %s", RAW="Raw gold", CRAFT_TIP="Crafting tips", FARM_SALE="Farming/Loot + sale", FARM_CRAFT="Farming + crafting + sale",
    BUY_CRAFT="Purchase + crafting + sale", FLIP="AH trading / flip", MIXED="Mixed crafting + sale", UNKNOWN="Sale - unknown origin", OTHER="Other income",
    TRADE_PURCHASE_SALE="Trade purchase + sale", TRADE_GIFT_SALE="Trade gift + sale", TRADE_BARTER_SALE="Barter + sale",
    TRADE_PURCHASE_CRAFT="Trade purchase + crafting + sale", TRADE_GIFT_CRAFT="Trade gift + crafting + sale", TRADE_BARTER_CRAFT="Barter + crafting + sale",
    TRADE_GOLD="Trade - gold received", TRADE_MIXED="Trade - mixed transaction",
}

local frame, accountValueText, sales30Text, sales365Text, profit30Text, itemPanel, sourcePanel, itemEmpty, sourceEmpty, footer
local euiSkin, euiLooksHooked
local cards, skinFonts = {}, {}
local itemRows, sourceRows = {}, {}
local registered=false
local cache={at=0,items=nil,total=0}

local function API() return ns.API() end

local function IsEllesmereEnabled()
    if not euiSkin then return false end
    local api = _G.MarketLensAPI
    return type(api) == "table" and type(api.IsEllesmereSkinActive) == "function"
        and api.IsEllesmereSkinActive() == true
end

local function ApplyEllesmereSkin(S)
    if S then euiSkin=S end
    if not IsEllesmereEnabled() then return end
    if frame and type(euiSkin.Shell)=="function" then euiSkin.Shell(frame,{noBorder=true,noTopBar=true}) end
    for _,panel in ipairs(cards) do
        if panel and type(euiSkin.Inset)=="function" then euiSkin.Inset(panel) end
        if panel and type(euiSkin.Panel)=="function" then euiSkin.Panel(panel,{inset=true}) end
    end
    for _,panel in ipairs({itemPanel,sourcePanel}) do
        if panel and type(euiSkin.Inset)=="function" then euiSkin.Inset(panel) end
        if panel and type(euiSkin.Panel)=="function" then euiSkin.Panel(panel,{inset=true}) end
    end
    if type(euiSkin.Font)=="function" then for _,font in ipairs(skinFonts) do euiSkin.Font(font) end end
    if not euiLooksHooked and type(euiSkin.OnLooksChanged)=="function" then euiLooksHooked=true; euiSkin.OnLooksChanged(function() ApplyEllesmereSkin(euiSkin) end) end
end
local function GetItemNameAndIcon(item)
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        local ok, name, _, _, _, _, _, _, _, _, icon = pcall(C_Item.GetItemInfo, item)
        if ok and (name or icon) then return name, icon end
    end
    if C_Item and type(C_Item.GetItemInfoInstant) == "function" then
        local ok, _, _, _, _, icon = pcall(C_Item.GetItemInfoInstant, item)
        if ok then return nil, icon end
    end
    return nil, nil
end

local function ItemName(row)
    if row._name then return row._name end
    local name, icon = GetItemNameAndIcon(row.itemLink or row.itemID)
    row._name=name or ("Item "..tostring(row.itemID or "?")); row.icon=row.icon or icon; return row._name
end

local function InventoryValuation()
    local now=GetTime and GetTime() or 0
    if cache.items and now-cache.at<15 then return cache.total,cache.items end
    local inv=type(_G.MarketLensInventoryAPI)=="table" and _G.MarketLensInventoryAPI or nil
    local api=API(); local result,total={},0
    if inv and type(inv.GetAccountItems)=="function" and api and type(api.GetItemData)=="function" and type(api.GetMarketValue)=="function" then
        for _,row in ipairs(inv.GetAccountItems()) do
            local qty=tonumber(row.sellableQuantity) or 0
            if qty>0 then
                local data=api.GetItemData(row.itemLink,row.itemID)
                local value=type(data)=="table" and select(1,api.GetMarketValue(data,api.GetPreferredMarketValueType and api.GetPreferredMarketValueType() or "smart")) or nil
                value=tonumber(value)
                if value and value>0 then
                    row._value=value; row._total=value*qty; row._qty=qty; total=total+row._total; result[#result+1]=row
                end
            end
        end
    end
    table.sort(result,function(a,b) if a._total~=b._total then return a._total>b._total end return ItemName(a)<ItemName(b) end)
    cache={at=now,items=result,total=total}; return total,result
end

local function SalesTotal(cutoff)
    local sales=type(MarketLensSalesDB)=="table" and MarketLensSalesDB.sales or {}
    local total=0
    local api=API()
    for _,sale in ipairs(sales) do
        local excluded=api and type(api.IsCharacterExcluded)=="function" and api.IsCharacterExcluded(sale.sourceCharacter)==true
        if not excluded and (tonumber(sale.timestamp) or 0)>=cutoff then total=total+(tonumber(sale.net) or 0) end
    end
    return total
end

local SOURCE_LABELS={ raw_gold=L.RAW, crafting_tip=L.CRAFT_TIP, farming_sale=L.FARM_SALE, farming_crafting_sale=L.FARM_CRAFT, purchase_crafting_sale=L.BUY_CRAFT, flipping=L.FLIP, mixed_crafting_sale=L.MIXED, sale_unknown=L.UNKNOWN, other_income=L.OTHER, trade_purchase_sale=L.TRADE_PURCHASE_SALE, trade_gift_sale=L.TRADE_GIFT_SALE, trade_barter_sale=L.TRADE_BARTER_SALE, trade_purchase_crafting_sale=L.TRADE_PURCHASE_CRAFT, trade_gift_crafting_sale=L.TRADE_GIFT_CRAFT, trade_barter_crafting_sale=L.TRADE_BARTER_CRAFT, trade_gold_received=L.TRADE_GOLD, trade_mixed_gold=L.TRADE_MIXED, quest_gold=isGerman and "Questbelohnungen" or "Quest rewards", vendor_sale=isGerman and "Händlerverkäufe" or "Vendor sales", vendor_mixed=isGerman and "Händler - Gemischt" or "Vendor - mixed", vendor_purchase_sale=isGerman and "Händlerkauf + Verkauf" or "Vendor purchase + sale", vendor_crafting_sale=isGerman and "Händlerkauf + Crafting" or "Vendor purchase + crafting" }

local function CreateCard(parent,label,x)
    local card=CreateFrame("Frame",nil,parent,"InsetFrameTemplate")
    card:SetSize(176,70)
    card:SetPoint("TOPLEFT",x,-44)
    cards[#cards+1]=card
    local l=card:CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
    l:SetPoint("TOPLEFT",11,-10)
    l:SetPoint("RIGHT",card,"RIGHT",-11,0)
    l:SetJustifyH("LEFT")
    l:SetText(label)
    skinFonts[#skinFonts+1]=l
    local v=card:CreateFontString(nil,"OVERLAY","GameFontHighlightLarge")
    v:SetPoint("TOPLEFT",l,"BOTTOMLEFT",0,-7)
    v:SetPoint("RIGHT",card,"RIGHT",-11,0)
    v:SetJustifyH("LEFT")
    skinFonts[#skinFonts+1]=v
    return v
end

local function LayoutOverviewCards()
    if not frame or #cards == 0 then return end
    local gap = 8
    local available = math.max(1, (frame:GetWidth() or 0) - 16)
    local width = math.max(120, (available - gap * (#cards - 1)) / #cards)
    for index, card in ipairs(cards) do
        card:ClearAllPoints()
        card:SetWidth(width)
        if index == 1 then
            card:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -44)
        else
            card:SetPoint("LEFT", cards[index - 1], "RIGHT", gap, 0)
        end
    end
end

local function EnsureItemRow(i)
    if itemRows[i] then return itemRows[i] end
    local row=CreateFrame("Button",nil,itemPanel); row:SetHeight(32); row:SetPoint("TOPLEFT",8,-40-((i-1)*32)); row:SetPoint("RIGHT",-8,0)
    row.bg=row:CreateTexture(nil,"BACKGROUND"); row.bg:SetAllPoints(); row.bg:SetColorTexture(1,1,1,i%2==0 and .018 or .035)
    row.icon=row:CreateTexture(nil,"ARTWORK"); row.icon:SetSize(24,24); row.icon:SetPoint("LEFT",2,0)
    row.name=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); row.name:SetPoint("LEFT",row.icon,"RIGHT",7,0); row.name:SetWidth(230); row.name:SetJustifyH("LEFT")
    row.qty=row:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); row.qty:SetPoint("LEFT",270,0); row.qty:SetWidth(45); row.qty:SetJustifyH("RIGHT")
    row.total=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); row.total:SetPoint("RIGHT",-4,0); row.total:SetWidth(105); row.total:SetJustifyH("RIGHT")
    row:SetScript("OnEnter",function(self) if self.data then GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); if self.data.itemLink then GameTooltip:SetHyperlink(self.data.itemLink) else GameTooltip:SetItemByID(self.data.itemID) end; GameTooltip:Show() end end)
    row:SetScript("OnLeave",GameTooltip_Hide); itemRows[i]=row
    if IsEllesmereEnabled() then
        if type(euiSkin.SquareIcon)=="function" then euiSkin.SquareIcon(row.icon) end
        if type(euiSkin.Font)=="function" then euiSkin.Font(row.name); euiSkin.Font(row.qty); euiSkin.Font(row.total) end
    end
    return row
end

local function EnsureSourceRow(i)
    if sourceRows[i] then return sourceRows[i] end
    local row=CreateFrame("Frame",nil,sourcePanel); row:SetHeight(34); row:SetPoint("TOPLEFT",10,-40-((i-1)*34)); row:SetPoint("RIGHT",-10,0)
    row.bg=row:CreateTexture(nil,"BACKGROUND"); row.bg:SetAllPoints(); row.bg:SetColorTexture(1,1,1,i%2==0 and .018 or .035)
    -- A gold amount can be longer than 95px. Give label and amount their
    -- own line so neither wraps unpredictably or overlaps the other.
    row.label=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    row.label:SetPoint("TOPLEFT",4,-3)
    row.label:SetPoint("RIGHT",row,"RIGHT",-4,0)
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(false)
    row.value=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    row.value:SetPoint("BOTTOMRIGHT",-4,3)
    row.value:SetPoint("LEFT",row,"LEFT",4,0)
    row.value:SetJustifyH("RIGHT")
    row.value:SetWordWrap(false)
    skinFonts[#skinFonts+1]=row.label
    skinFonts[#skinFonts+1]=row.value
    if IsEllesmereEnabled() and type(euiSkin.Font)=="function" then
        euiSkin.Font(row.label)
        euiSkin.Font(row.value)
    end
    sourceRows[i]=row; return row
end

function ns.RefreshOverview()
    if not frame then return end
    cache.at=0
    local now=time(); local total,items=InventoryValuation()
    local report = type(ns.BuildAnalyticsReport)=="function" and ns.BuildAnalyticsReport({period="30d",now=now}) or nil
    accountValueText:SetText(ns.Money(total)); sales30Text:SetText(ns.Money(SalesTotal(now-30*86400))); sales365Text:SetText(ns.Money(SalesTotal(now-365*86400)))
    profit30Text:SetText(ns.Money(report and report.knownProfit or ns.GetTrackedProfit(now-30*86400)))
    for i=1,7 do
        local row=EnsureItemRow(i); local data=items[i]; row.data=data
        if data then row.icon:SetTexture(data.icon or 134400); row.name:SetText(ItemName(data)); row.qty:SetText(ns.FormatNumber(data._qty)); row.total:SetText(ns.Money(data._total)); row:Show() else row:Hide() end
    end
    itemEmpty:SetShown(#items==0)
    local sources={}
    if report then
        for _,item in ipairs(report.sources) do sources[#sources+1]={category=item.key,amount=item.amount} end
    else
        sources=ns.GetGoldSourceStats(now-30*86400)
    end
    for i=1,7 do local row=EnsureSourceRow(i); local data=sources[i]; if data then row.label:SetText(SOURCE_LABELS[data.category] or data.category); row.value:SetText(ns.Money(data.amount)); row:Show() else row:Hide() end end
    sourceEmpty:SetShown(#sources==0)
    local db=ns.GetDB(); footer:SetText(string.format(L.TRACKING,((API() and API().FormatDate) and API().FormatDate(tonumber(db.createdAt) or now, "date") or date("%d.%m.%Y",tonumber(db.createdAt) or now))))
end

function ns.NotifyAnalyticsChanged()
    if type(ns.RequestAnalyticsRefresh)=="function" then ns.RequestAnalyticsRefresh() end
    cache.at=0
    if frame and frame:IsShown() and C_Timer and C_Timer.After then C_Timer.After(0.05,ns.RefreshOverview) end
    if type(ns.RefreshLedgerUI)=="function" and C_Timer and C_Timer.After then C_Timer.After(0.05,function() ns.RefreshLedgerUI(true) end) end
end

local function CreatePage(parent)
    if frame then return frame end
    frame=CreateFrame("Frame",nil,parent); frame:SetAllPoints(parent)
    local title=frame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOPLEFT",16,-12); title:SetText(L.TITLE); skinFonts[#skinFonts+1]=title
    local sub=frame:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); sub:SetPoint("LEFT",title,"RIGHT",10,0); sub:SetText(L.SUB); skinFonts[#skinFonts+1]=sub
    accountValueText=CreateCard(frame,L.VALUE,8); sales30Text=CreateCard(frame,L.SALES30,192); sales365Text=CreateCard(frame,L.SALES365,376); profit30Text=CreateCard(frame,L.PROFIT30,560); LayoutOverviewCards()

    itemPanel=CreateFrame("Frame",nil,frame,"InsetFrameTemplate"); itemPanel:SetPoint("TOPLEFT",8,-124); itemPanel:SetPoint("BOTTOMLEFT",8,36); itemPanel:SetWidth(465)
    local ih=itemPanel:CreateFontString(nil,"OVERLAY","GameFontNormal"); ih:SetPoint("TOPLEFT",12,-12); ih:SetText(L.ITEMS)
    local iq=itemPanel:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); iq:SetPoint("TOPLEFT",278,-14); iq:SetText(L.QTY)
    local it=itemPanel:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); it:SetPoint("TOPRIGHT",-12,-14); it:SetText(L.TOTAL)
    itemEmpty=itemPanel:CreateFontString(nil,"OVERLAY","GameFontDisable"); itemEmpty:SetPoint("CENTER"); itemEmpty:SetWidth(380); itemEmpty:SetText(L.NO_ITEMS)

    sourcePanel=CreateFrame("Frame",nil,frame,"InsetFrameTemplate"); sourcePanel:SetPoint("TOPLEFT",itemPanel,"TOPRIGHT",10,0); sourcePanel:SetPoint("BOTTOMRIGHT",-8,36)
    local sh=sourcePanel:CreateFontString(nil,"OVERLAY","GameFontNormal"); sh:SetPoint("TOPLEFT",12,-12); sh:SetText(L.SOURCES)
    sourceEmpty=sourcePanel:CreateFontString(nil,"OVERLAY","GameFontDisable"); sourceEmpty:SetPoint("CENTER"); sourceEmpty:SetWidth(220); sourceEmpty:SetJustifyH("CENTER"); sourceEmpty:SetText(L.NO_SOURCES)

    footer=frame:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); footer:SetPoint("BOTTOMLEFT",12,10)
    frame:HookScript("OnSizeChanged", LayoutOverviewCards)
    frame:SetScript("OnShow",function() LayoutOverviewCards(); ApplyEllesmereSkin(euiSkin); ns.RefreshOverview() end)
    local a=API(); if a and type(a.GetEllesmereSkin)=="function" then euiSkin=a.GetEllesmereSkin() end
    ApplyEllesmereSkin(euiSkin)
    ns.RefreshOverview(); return frame
end

local function Register()
    if registered then return end
    local api=API(); if api and type(api.RegisterAuctionHousePage)=="function" then registered=api.RegisterAuctionHousePage("overview",{label=L.TAB,order=5,create=CreatePage,refresh=ns.RefreshOverview})==true end
end
Register(); C_Timer.After(0,Register)

local api=API()
if api and type(api.RegisterMarketDataUpdateListener)=="function" then api.RegisterMarketDataUpdateListener(function() cache.at=0; if frame and frame:IsShown() then ns.RefreshOverview() end end) end
if api and type(api.RegisterEllesmereSkinCallback)=="function" then api.RegisterEllesmereSkinCallback(function(S) euiSkin=S; ApplyEllesmereSkin(S) end) end
