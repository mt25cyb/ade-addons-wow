-- MarketLens_Analytics 1.7.1 · zhCN 本地化（基准 enUS 1.7.1）
local _, ns = ...
local zh = GetLocale and GetLocale() == "zhCN"
local de = GetLocale and GetLocale() == "deDE"
local L = zh and {
    TAB = "分析",
    TITLE = "分析",
    SUB = "金币流向与可追溯的收入。",
    DAYS30 = "30 天",
    DAYS90 = "90 天",
    YEAR = "今年",
    DAYS365 = "365 天",
    ALL = "全部时间",
    CHARS = "所有角色",
    RECEIVED = "已记录收入",
    SPENT = "已记录支出",
    CASH = "净现金流",
    PROFIT = "已知利润",
    SOURCES = "金币来源",
    TOP = "高价值物品",
    TOP_PROFIT = "按利润",
    TOP_REV = "按收入",
    TIMELINE = "时间线",
    QUALITY = "利润与数据质量",
    REV = "拍卖行销售收入",
    KNOWN_COST = "已归属成本",
    KNOWN_SALES = "成本已知的销售",
    UNKNOWN = "成本未知",
    GOLD_HINT = "仅统计已记录的交易；利润需要已知的成本基础。",
    EMPTY = "所选时段内没有数据。",
    SCROLL = "滚动查看更多条目",
    NO_PROFIT = "成本基础未知",
    NO_KNOWN_ITEMS = "没有利润已验证的物品",
    RAW = "原始金币",
    TIP = "制造小费",
    QUEST = "任务奖励",
    VENDOR = "商人出售",
    FARM = "刷怪 + 出售",
    FARMCRAFT = "刷怪 + 制造 + 出售",
    BUYCRAFT = "拍卖行购买 + 制造 + 出售",
    FLIP = "拍卖行倒卖",
    MIXED = "混合制造",
    UNTRACKED = "来源未知",
    OTHER = "其他收入",
    TBUY = "交易购买 + 出售",
    TGIFT = "交易赠予 + 出售",
    TBARTER = "以物易物 + 出售",
    TBUYCRAFT = "交易购买 + 制造",
    TGIFTCRAFT = "交易赠予 + 制造",
    TBARTERCRAFT = "以物易物 + 制造",
    TGOLD = "交易获得金币",
    TMIXED = "混合交易",
    VBUY = "商人购买 + 出售",
    VCRAFT = "商人购买 + 制造",
    VMIXED = "商人 - 混合",
    ACTIVE_DAYS = "最近交易（天）",
    ACTIVE_MONTHS = "最近交易（月）",
    CASH_NOTICE = "收到的金币减去支出的金币（非利润）",
} or de and {
    TAB="Analytics", TITLE="Analytics", SUB="Goldflüsse und tatsächlich nachvollziehbare Erträge.",
    DAYS30="30 Tage",DAYS90="90 Tage",YEAR="Dieses Jahr",DAYS365="365 Tage",ALL="Gesamt",CHARS="Alle Charaktere",
    RECEIVED="Erfasste Einnahmen",SPENT="Erfasste Ausgaben",CASH="Netto-Geldfluss",PROFIT="Bekannter Profit",
    SOURCES="Goldherkunft",TOP="Top-Items",TOP_PROFIT="Nach Profit",TOP_REV="Nach Umsatz",TIMELINE="Zeitliche Entwicklung",QUALITY="Gewinn & Datenqualität",
    REV="AH-Umsatz (Sales)",KNOWN_COST="Zugeordnete Kosten",KNOWN_SALES="Verkäufe mit Kostenbasis",UNKNOWN="Ohne Kostenbasis",
    GOLD_HINT="Nur erfasste Vorgänge; Profit ausschließlich bei bekannter Kostenbasis.",
    EMPTY="Keine erfassten Daten für diese Auswahl.",SCROLL="Mausrad für weitere Einträge",NO_PROFIT="Kostenbasis unbekannt",
    NO_KNOWN_ITEMS="Keine Items mit belegbarem Profit",
    RAW="Rohgold",TIP="Crafting-Trinkgeld",QUEST="Questbelohnungen",VENDOR="Händlerverkauf",
    FARM="Farming + Verkauf",FARMCRAFT="Farming + Crafting + Verkauf",BUYCRAFT="AH-Kauf + Crafting + Verkauf",
    FLIP="AH-Flipping",MIXED="Gemischtes Crafting",UNTRACKED="Herkunft unbekannt",OTHER="Sonstige Einnahmen",
    TBUY="Trade-Kauf + Verkauf",TGIFT="Trade-Geschenk + Verkauf",TBARTER="Itemtausch + Verkauf",
    TBUYCRAFT="Trade-Kauf + Crafting",TGIFTCRAFT="Trade-Geschenk + Crafting",TBARTERCRAFT="Tausch + Crafting",
    TGOLD="Trade - Gold erhalten",TMIXED="Trade - gemischt",VBUY="Händlerkauf + Verkauf",VCRAFT="Händlerkauf + Crafting",VMIXED="Händler - Gemischt",
    ACTIVE_DAYS="Letzte Tage mit Buchungen",ACTIVE_MONTHS="Letzte Monate mit Buchungen",CASH_NOTICE="Einnahmen minus Ausgaben (keine Gewinnberechnung)",
} or {
    TAB="Analytics",TITLE="Analytics",SUB="Gold flows and traceable earnings.",
    DAYS30="30 days",DAYS90="90 days",YEAR="This year",DAYS365="365 days",ALL="All time",CHARS="All characters",
    RECEIVED="Recorded income",SPENT="Recorded expenses",CASH="Net cash flow",PROFIT="Known profit",
    SOURCES="Sources of gold",TOP="Top items",TOP_PROFIT="By profit",TOP_REV="By revenue",TIMELINE="Timeline",QUALITY="Profit & data quality",
    REV="AH sales revenue",KNOWN_COST="Attributed cost",KNOWN_SALES="Sales with known basis",UNKNOWN="Unknown cost basis",
    GOLD_HINT="Recorded transactions only; profit requires a known cost basis.",
    EMPTY="No data in the selected period.",SCROLL="Scroll for more entries",NO_PROFIT="Unknown cost basis",
    NO_KNOWN_ITEMS="No items with verified profit",
    RAW="Raw gold",TIP="Crafting tips",QUEST="Quest rewards",VENDOR="Vendor sales",FARM="Farming + sale",FARMCRAFT="Farming + crafting + sale",
    BUYCRAFT="AH purchase + crafting + sale",FLIP="AH flipping",MIXED="Mixed crafting",UNTRACKED="Unknown origin",OTHER="Other income",
    TBUY="Trade purchase + sale",TGIFT="Trade gift + sale",TBARTER="Barter + sale",TBUYCRAFT="Trade purchase + crafting",
    TGIFTCRAFT="Trade gift + crafting",TBARTERCRAFT="Barter + crafting",TGOLD="Trade gold received",TMIXED="Mixed trade",
    VBUY="Vendor purchase + sale",VCRAFT="Vendor purchase + crafting",VMIXED="Vendor - mixed",ACTIVE_DAYS="Last transaction days",ACTIVE_MONTHS="Last transaction months",
    CASH_NOTICE="Money received less money spent (not profit)",
}
local SOURCE={raw_gold=L.RAW,crafting_tip=L.TIP,quest_gold=L.QUEST,vendor_sale=L.VENDOR,
    farming_sale=L.FARM,farming_crafting_sale=L.FARMCRAFT,purchase_crafting_sale=L.BUYCRAFT,
    flipping=L.FLIP,mixed_crafting_sale=L.MIXED,sale_unknown=L.UNTRACKED,other_income=L.OTHER,
    trade_purchase_sale=L.TBUY,trade_gift_sale=L.TGIFT,trade_barter_sale=L.TBARTER,
    trade_purchase_crafting_sale=L.TBUYCRAFT,trade_gift_crafting_sale=L.TGIFTCRAFT,
    trade_barter_crafting_sale=L.TBARTERCRAFT,trade_gold_received=L.TGOLD,trade_mixed_gold=L.TMIXED,
    vendor_purchase_sale=L.VBUY,vendor_crafting_sale=L.VCRAFT,vendor_mixed=L.VMIXED}
local PERIOD={ ["30d"]=L.DAYS30,["90d"]=L.DAYS90,year=L.YEAR,["365d"]=L.DAYS365,all=L.ALL}
local frame, periodDropdown, characterDropdown, itemsSortDropdown, subTitle, note
local cards, panels, fonts = {}, {}, {}
local sourceRows, itemRows, trendRows, qualityRows = {}, {}, {}, {}
local skin, looksHooked, registered
local period="30d"
local itemsMode="profit"
local selectedCharacter="all"
local sourceOffset, itemOffset = 0,0
local report, dirty = nil,true
-- Item names load asynchronously in Retail. Never cache the "Item <id>" placeholder.
-- Only visible Top Items request data, so large historical reports do not
-- result in thousands of item-data requests.
local itemDataPending = {}
local itemDataAttempts = {}
local itemLabelRefreshQueued = false

local function API() return ns.API() end
local function Enabled()
    if not skin then return false end
    local api = _G.MarketLensAPI
    return type(api) == "table" and type(api.IsEllesmereSkinActive) == "function"
        and api.IsEllesmereSkinActive() == true
end
local function SkinUI(s)
    if s then skin=s end
    if not Enabled() then return end
    if frame and type(skin.Shell)=="function" then skin.Shell(frame,{noBorder=true,noTopBar=true}) end
    for _,obj in ipairs(cards) do
        if type(skin.Inset)=="function" then skin.Inset(obj.frame) end
        if type(skin.Panel)=="function" then skin.Panel(obj.frame,{inset=true}) end
    end
    for _,obj in pairs(panels) do
        if type(skin.Inset)=="function" then skin.Inset(obj.frame) end
        if type(skin.Panel)=="function" then skin.Panel(obj.frame,{inset=true}) end
    end
    if periodDropdown and type(skin.Dropdown)=="function" then skin.Dropdown(periodDropdown) end
    if characterDropdown and type(skin.Dropdown)=="function" then skin.Dropdown(characterDropdown) end
    if itemsSortDropdown and type(skin.Dropdown)=="function" then skin.Dropdown(itemsSortDropdown) end
    if type(skin.Font)=="function" then for _,font in ipairs(fonts) do skin.Font(font) end end
    if not looksHooked and type(skin.OnLooksChanged)=="function" then
        looksHooked=true;skin.OnLooksChanged(function() SkinUI(skin) end)
    end
end
local function Text(parent,font,x,y)
    local f=parent:CreateFontString(nil,"OVERLAY",font)
    f:SetPoint("TOPLEFT",x,y)
    f:SetJustifyH("LEFT")
    fonts[#fonts+1]=f
    return f
end
local function Money(value)
    local v=tonumber(value) or 0
    if v<0 then return "-"..ns.Money(math.abs(v)) end
    return ns.Money(v)
end
local function CreateMetric(parent,label)
    local card=CreateFrame("Frame",nil,parent,"InsetFrameTemplate")
    card:SetHeight(67)
    local l=Text(card,"GameFontDisableSmall",10,-9);l:SetText(label)
    local v=Text(card,"GameFontHighlightLarge",10,-28)
    v:SetPoint("RIGHT",card,"RIGHT",-7,0)
    cards[#cards+1]={frame=card,value=v}
end
local function CreatePanel(parent,title)
    local f=CreateFrame("Frame",nil,parent,"InsetFrameTemplate")
    local h=Text(f,"GameFontNormal",11,-10)
    h:SetText(title)
    return {frame=f,title=h}
end
local function Layout()
    if not frame or not panels.sources then return end
    local total=math.max(1,frame:GetWidth()-16)
    local gap=8
    local cardWidth=(total-3*gap)/4
    for i,entry in ipairs(cards) do
        entry.frame:ClearAllPoints();entry.frame:SetWidth(cardWidth)
        entry.frame:SetPoint("TOPLEFT",frame,"TOPLEFT",8+(i-1)*(cardWidth+gap),-43)
    end
    local availableHeight=math.max(240,(frame:GetHeight() or 470)-124-28)
    local panelHeight=(availableHeight-gap)/2
    local panelWidth=(total-gap)/2
    local topLeft=panels.sources.frame
    topLeft:ClearAllPoints();topLeft:SetSize(panelWidth,panelHeight);topLeft:SetPoint("TOPLEFT",frame,"TOPLEFT",8,-121)
    local topRight=panels.items.frame
    topRight:ClearAllPoints();topRight:SetSize(panelWidth,panelHeight);topRight:SetPoint("TOPLEFT",topLeft,"TOPRIGHT",gap,0)
    local bottomLeft=panels.timeline.frame
    bottomLeft:ClearAllPoints();bottomLeft:SetSize(panelWidth,panelHeight);bottomLeft:SetPoint("TOPLEFT",topLeft,"BOTTOMLEFT",0,-gap)
    local bottomRight=panels.quality.frame
    bottomRight:ClearAllPoints();bottomRight:SetSize(panelWidth,panelHeight);bottomRight:SetPoint("TOPLEFT",bottomLeft,"TOPRIGHT",gap,0)
end
local function FormatPeriodLabel(key)
    if type(key) ~= "string" then return "-" end
    local year, month, day = key:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if year then return de and (day .. "." .. month .. ".") or (month .. "/" .. day) end
    year, month = key:match("^(%d%d%d%d)%-(%d%d)$")
    if year then return de and (month .. "." .. year) or (month .. "/" .. year) end
    return key
end

local function VisibleRows(panel, rowHeight, max)
    if not panel then return 4 end
    return math.min(max or 7, math.max(2,math.floor(((panel:GetHeight() or 160)-39)/rowHeight)))
end
local function EnsureSourceRow(i)
    if sourceRows[i] then return sourceRows[i] end
    local panel=panels.sources.frame
    local row=CreateFrame("Frame",nil,panel);row:SetHeight(23)
    row:SetPoint("TOPLEFT",10,-35-23*(i-1));row:SetPoint("RIGHT",-10,0)
    local label=Text(row,"GameFontHighlightSmall",0,-5)
    label:SetPoint("RIGHT",row,"RIGHT",-110,0);label:SetWordWrap(false)
    local value=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    value:SetPoint("RIGHT",-2,0);value:SetWidth(110);value:SetJustifyH("RIGHT");fonts[#fonts+1]=value
    sourceRows[i]={row=row,label=label,value=value}
    return sourceRows[i]
end
local function ItemName(item)
    if not item then return "?" end
    -- A successfully resolved name may be cached; a numeric placeholder may not.
    if type(item._analyticsName)=="string" and item._analyticsName~="" then
        return item._analyticsName
    end
    local itemID=tonumber(item.itemID)
    local name
    if C_Item and type(C_Item.GetItemInfo)=="function" then
        if type(item.itemLink)=="string" and item.itemLink~="" then
            local ok,result=pcall(C_Item.GetItemInfo,item.itemLink)
            if ok and type(result)=="string" and result~="" then name=result end
        end
        if not name and itemID and itemID>0 then
            local ok,result=pcall(C_Item.GetItemInfo,itemID)
            if ok and type(result)=="string" and result~="" then name=result end
        end
    end
    if name then
        item._analyticsName=name
        if itemID then itemDataPending[itemID]=nil end
        return name
    end
    if itemID and itemID>0 and not itemDataPending[itemID] and (itemDataAttempts[itemID] or 0)<2 then
        itemDataAttempts[itemID]=(itemDataAttempts[itemID] or 0)+1
        itemDataPending[itemID]=true
        if C_Item and type(C_Item.RequestLoadItemDataByID)=="function" then
            local ok=pcall(C_Item.RequestLoadItemDataByID,itemID)
            if not ok then itemDataPending[itemID]=nil end
        end
    end
    -- Some saved item links already contain a readable display name.
    -- This is a temporary label, not a cached GetItemInfo result.
    if type(item.itemLink)=="string" then
        local linkName=item.itemLink:match("|h%[([^%]]+)%]|h")
        if linkName and linkName~="" then return linkName end
    end
    return "Item "..tostring(itemID or "?")
end

-- Refresh only the on-screen name labels when the item cache finishes loading.
-- Rebuilding BuildAnalyticsReport here would be wasteful on large sale histories.
local function RefreshVisibleItemNames()
    if not frame or not frame:IsShown() then return end
    for _,widget in ipairs(itemRows) do
        if widget.row:IsShown() and widget.row.data then
            local resolved=ItemName(widget.row.data)
            if widget.label:GetText()~=resolved then widget.label:SetText(resolved) end
        end
    end
end
local function QueueItemLabelRefresh()
    if itemLabelRefreshQueued then return end
    if not C_Timer or type(C_Timer.After)~="function" then
        RefreshVisibleItemNames()
        return
    end
    itemLabelRefreshQueued=true
    C_Timer.After(0.10,function()
        itemLabelRefreshQueued=false
        RefreshVisibleItemNames()
    end)
end
local function EnsureItemRow(i)
    if itemRows[i] then return itemRows[i] end
    local panel=panels.items.frame
    local row=CreateFrame("Button",nil,panel);row:SetHeight(23)
    row:SetPoint("TOPLEFT",9,-35-23*(i-1));row:SetPoint("RIGHT",-10,0)
    local icon=row:CreateTexture(nil,"ARTWORK");icon:SetSize(18,18);icon:SetPoint("LEFT",0,0)
    local label=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("LEFT",icon,"RIGHT",5,0);label:SetPoint("RIGHT",row,"RIGHT",-114,0)
    label:SetJustifyH("LEFT");label:SetWordWrap(false);fonts[#fonts+1]=label
    local value=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    value:SetPoint("RIGHT",-2,0);value:SetWidth(107);value:SetJustifyH("RIGHT");fonts[#fonts+1]=value
    row:SetScript("OnEnter",function(self)
        if not self.data then return end
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        if self.data.itemLink then GameTooltip:SetHyperlink(self.data.itemLink)
        elseif self.data.itemID then GameTooltip:SetItemByID(self.data.itemID) end
        GameTooltip:AddLine(" ")
        GameTooltip:AddDoubleLine(L.REV,Money(self.data.revenue),.8,.8,.8,1,1,1)
        GameTooltip:AddDoubleLine(L.PROFIT, self.data.sales==self.data.unknownSales and L.NO_PROFIT or Money(self.data.profit),.8,.8,.8,1,1,1)
        if self.data.unknownSales>0 then GameTooltip:AddLine(L.NO_PROFIT..": "..tostring(self.data.unknownSales),.8,.7,.4) end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave",GameTooltip_Hide)
    itemRows[i]={row=row,label=label,value=value,icon=icon}
    return itemRows[i]
end
local function EnsureTrendRow(i)
    if trendRows[i] then return trendRows[i] end
    local panel=panels.timeline.frame
    local row=CreateFrame("Frame",nil,panel);row:SetHeight(23);row:SetPoint("TOPLEFT",10,-35-23*(i-1));row:SetPoint("RIGHT",-10,0)
    local label=Text(row,"GameFontDisableSmall",0,-4);label:SetWidth(80)
    local barBack=row:CreateTexture(nil,"BACKGROUND");barBack:SetPoint("LEFT",82,0);barBack:SetSize(130,7);barBack:SetColorTexture(1,1,1,.04)
    local bar=row:CreateTexture(nil,"ARTWORK");bar:SetPoint("LEFT",82,0);bar:SetSize(0,7);bar:SetColorTexture(.78,.64,.22,.86)
    local value=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    value:SetPoint("RIGHT",-2,0);value:SetWidth(122);value:SetJustifyH("RIGHT");fonts[#fonts+1]=value
    trendRows[i]={row=row,label=label,bar=bar,value=value}
    return trendRows[i]
end
local function EnsureQualityRow(i)
    if qualityRows[i] then return qualityRows[i] end
    local panel=panels.quality.frame
    local row=CreateFrame("Frame",nil,panel);row:SetHeight(23);row:SetPoint("TOPLEFT",11,-37-23*(i-1));row:SetPoint("RIGHT",-10,0)
    local label=Text(row,"GameFontHighlightSmall",0,-4)
    label:SetPoint("RIGHT",row,"RIGHT",-115,0);label:SetWordWrap(false)
    local value=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");value:SetPoint("RIGHT",-2,0)
    value:SetWidth(110);value:SetJustifyH("RIGHT");fonts[#fonts+1]=value
    qualityRows[i]={row=row,label=label,value=value}
    return qualityRows[i]
end
local function Draw()
    if not frame then return end
    if dirty or not report then
        report=ns.BuildAnalyticsReport({period=period,character=selectedCharacter})
        dirty=false
    end
    local r=report
    cards[1].value:SetText(Money(r.received));cards[2].value:SetText(Money(r.spent))
    cards[3].value:SetText(Money(r.cashflow));cards[4].value:SetText(Money(r.knownProfit))
    local sourceVisible=VisibleRows(panels.sources.frame,23,7)
    sourceOffset=math.min(sourceOffset,math.max(0,#r.sources-sourceVisible))
    for i=1,7 do
        local widget=EnsureSourceRow(i)
        local row=i<=sourceVisible and r.sources[i+sourceOffset] or nil
        if row then widget.label:SetText(SOURCE[row.key] or row.key);widget.value:SetText(Money(row.amount));widget.row:Show()
        else widget.row:Hide() end
    end
    if r._itemsSortedMode~=itemsMode then
        local display={}
        local missing=0
        for _,item in ipairs(r.topItems) do
            if itemsMode=="profit" and (item.sales or 0)<=(item.unknownSales or 0) then
                missing=missing+1
            else
                display[#display+1]=item
            end
        end
        table.sort(display,function(a,b)
            if itemsMode=="profit" and a.profit~=b.profit then return a.profit>b.profit end
            if a.revenue~=b.revenue then return a.revenue>b.revenue end
            return tostring(a.exactKey or a.itemID)<tostring(b.exactKey or b.itemID)
        end)
        r._displayItems=display
        r._unknownProfitItems=missing
        r._itemsSortedMode=itemsMode
    end
    local display=r._displayItems or {}
    local itemVisible=VisibleRows(panels.items.frame,23,7)
    itemOffset=math.min(itemOffset,math.max(0,#display-itemVisible))
    for i=1,7 do
        local widget=EnsureItemRow(i)
        local row=i<=itemVisible and display[i+itemOffset] or nil
        widget.row.data=row
        if row then
            widget.icon:Show()
            widget.icon:SetTexture((C_Item and type(C_Item.GetItemIconByID)=="function" and C_Item.GetItemIconByID(row.itemID)) or 134400)
            widget.label:SetText(ItemName(row))
            widget.value:SetText(itemsMode=="profit" and Money(row.profit) or Money(row.revenue))
            widget.row:Show()
        elseif i==1 and itemsMode=="profit" and #display==0 then
            widget.icon:Hide()
            widget.label:SetText(L.NO_KNOWN_ITEMS)
            widget.value:SetText("")
            widget.row:Show()
        else widget.row:Hide() end
    end
    local visibleTrend=VisibleRows(panels.timeline.frame,23,7)
    local first=math.max(1,#r.series-visibleTrend+1)
    local maximum=1
    for i=first,#r.series do maximum=math.max(maximum, math.abs(r.series[i].net)) end
    for i=1,7 do
        local widget=EnsureTrendRow(i)
        local data=i<=visibleTrend and r.series[first+i-1] or nil
        if data then
            widget.label:SetText(FormatPeriodLabel(data.key))
            widget.value:SetText(Money(data.net))
            widget.bar:SetWidth(math.max(1,130*math.abs(data.net)/maximum))
            if data.net<0 then widget.bar:SetColorTexture(.81,.33,.25,.85) else widget.bar:SetColorTexture(.77,.64,.22,.85) end
            widget.row:Show()
        else widget.row:Hide() end
    end
    local data={
        {L.REV, r.auctionRevenue},
        {L.KNOWN_COST, r.knownCosts},
        {L.KNOWN_SALES,ns.FormatNumber(r.knownSales).." / "..ns.FormatNumber(r.saleCount)},
        {L.UNKNOWN,ns.FormatNumber(r.unknownSales)},
    }
    for i,entry in ipairs(data) do local w=EnsureQualityRow(i);w.label:SetText(entry[1]);w.value:SetText(type(entry[2])=="string" and entry[2] or Money(entry[2])) end
    note:SetText(L.GOLD_HINT .. (itemsMode=="profit" and ("  ·  "..ns.FormatNumber(r.unknownSales).." "..L.NO_PROFIT) or ""))
end
local function SelectPeriod(value)
    period=value
    ns.GetDB().settings.analyticsPeriod=value
    dirty=true;sourceOffset=0;itemOffset=0
    if periodDropdown then periodDropdown:SetDefaultText(PERIOD[value] or L.DAYS30) end
    Draw()
end
local function SetupPeriods()
    if periodDropdown and type(periodDropdown.SetupMenu)=="function" then
        periodDropdown:SetupMenu(function(_,root)
            root:SetTag("MENU_MARKETLENS_ANALYTICS_PERIOD")
            for _,key in ipairs({"30d","90d","year","365d","all"}) do
                root:CreateRadio(PERIOD[key],function(v) return period==v end,SelectPeriod,key)
            end
        end)
    end
    if periodDropdown and type(periodDropdown.SetDefaultText)=="function" then periodDropdown:SetDefaultText(PERIOD[period] or L.DAYS30) end
end
local function SelectCharacter(key)
    selectedCharacter=key
    ns.GetDB().settings.analyticsCharacter=key
    if characterDropdown then characterDropdown:SetDefaultText(key=="all" and L.CHARS or key) end
    sourceOffset=0;itemOffset=0;dirty=true;Draw()
end
local function SetupCharacters()
    if characterDropdown and type(characterDropdown.SetupMenu)=="function" then
        characterDropdown:SetupMenu(function(_,root)
            root:SetTag("MENU_MARKETLENS_ANALYTICS_CHARACTER")
            root:CreateRadio(L.CHARS,function(v) return selectedCharacter==v end,SelectCharacter,"all")
            local api=API()
            local characters=api and type(api.GetKnownCharacters)=="function" and api.GetKnownCharacters() or {}
            for _,row in ipairs(characters) do
                if not row.excluded then
                    root:CreateRadio(row.displayName or row.key,function(v) return selectedCharacter==v end,SelectCharacter,row.key)
                end
            end
        end)
    end
    if characterDropdown and type(characterDropdown.SetDefaultText)=="function" then
        characterDropdown:SetDefaultText(selectedCharacter=="all" and L.CHARS or selectedCharacter)
    end
end
function ns.RequestAnalyticsRefresh()
    dirty=true
    if frame and frame:IsShown() and C_Timer and C_Timer.After then
        if frame._updateQueued then return end
        frame._updateQueued=true
        C_Timer.After(.3,function()
            if frame then frame._updateQueued=false end
            if frame and frame:IsShown() then Draw() end
        end)
    end
end
local function CreatePage(parent)
    if frame then return frame end
    local settings=ns.GetDB().settings
    period=PERIOD[settings.analyticsPeriod] and settings.analyticsPeriod or "30d"
    selectedCharacter=type(settings.analyticsCharacter)=="string" and settings.analyticsCharacter or "all"
    local api=API()
    if api and type(api.IsCharacterExcluded)=="function" and api.IsCharacterExcluded(selectedCharacter) then selectedCharacter="all" end
    frame=CreateFrame("Frame",nil,parent);frame:SetAllPoints(parent)
    local title=Text(frame,"GameFontNormalLarge",16,-12);title:SetText(L.TITLE)
    subTitle=Text(frame,"GameFontDisableSmall",100,-16);subTitle:SetText(L.SUB)
    periodDropdown=CreateFrame("DropdownButton",nil,frame,"WowStyle1DropdownTemplate")
    periodDropdown:SetSize(125,24);periodDropdown:SetPoint("TOPRIGHT",-8,-12);SetupPeriods()
    characterDropdown=CreateFrame("DropdownButton",nil,frame,"WowStyle1DropdownTemplate")
    characterDropdown:SetSize(175,24);characterDropdown:SetPoint("RIGHT",periodDropdown,"LEFT",-8,0);SetupCharacters()
    for _,titleLabel in ipairs({L.RECEIVED,L.SPENT,L.CASH,L.PROFIT}) do CreateMetric(frame,titleLabel) end
    panels.sources=CreatePanel(frame,L.SOURCES)
    panels.items=CreatePanel(frame,L.TOP)
    panels.timeline=CreatePanel(frame,L.TIMELINE)
    panels.quality=CreatePanel(frame,L.QUALITY)
    itemsSortDropdown=CreateFrame("DropdownButton",nil,panels.items.frame,"WowStyle1DropdownTemplate")
    itemsSortDropdown:SetSize(116,21)
    itemsSortDropdown:SetPoint("TOPRIGHT",-8,-7)
    if type(itemsSortDropdown.SetupMenu)=="function" then
        itemsSortDropdown:SetupMenu(function(_,root)
            root:SetTag("MENU_MARKETLENS_ANALYTICS_ITEM_SORT")
            for _,v in ipairs({"profit","revenue"}) do
                local label=v=="profit" and L.TOP_PROFIT or L.TOP_REV
                root:CreateRadio(label,function(key) return itemsMode==key end,function(key)
                    itemsMode=key;ns.GetDB().settings.analyticsItemSort=key;itemOffset=0
                    itemsSortDropdown:SetDefaultText(label);Draw()
                end,v)
            end
        end)
    end
    itemsMode=settings.analyticsItemSort=="revenue" and "revenue" or "profit"
    itemsSortDropdown:SetDefaultText(itemsMode=="profit" and L.TOP_PROFIT or L.TOP_REV)
    panels.sources.frame:EnableMouseWheel(true)
    panels.sources.frame:SetScript("OnMouseWheel",function(_,delta)
        if not report then return end
        sourceOffset=math.max(0,math.min(math.max(0,#report.sources-VisibleRows(panels.sources.frame,23,7)),sourceOffset-delta))
        Draw()
    end)
    panels.items.frame:EnableMouseWheel(true)
    panels.items.frame:SetScript("OnMouseWheel",function(_,delta)
        if not report then return end
        itemOffset=math.max(0,math.min(math.max(0,#report.topItems-VisibleRows(panels.items.frame,23,7)),itemOffset-delta))
        Draw()
    end)
    note=Text(frame,"GameFontDisableSmall",12,-12)
    note:ClearAllPoints();note:SetPoint("BOTTOMLEFT",frame,"BOTTOMLEFT",12,10)
    -- The report is built by Draw(); no local "r" exists while the page is being created.
    note:SetText(L.GOLD_HINT)
    Layout()
    frame:HookScript("OnSizeChanged",function()Layout();Draw() end)
    frame:SetScript("OnShow",function()
        local a=API()
        if selectedCharacter~="all" and a and type(a.IsCharacterExcluded)=="function" and a.IsCharacterExcluded(selectedCharacter) then selectedCharacter="all" end
        for id,state in pairs(itemDataPending) do
            if state=="failed" then
                itemDataPending[id]=nil
                itemDataAttempts[id]=0
            end
        end
        SetupCharacters();dirty=true;Layout();SkinUI(skin);Draw()
    end)
    if api and type(api.GetEllesmereSkin)=="function" then skin=api.GetEllesmereSkin() end
    SkinUI(skin)
    Draw()
    return frame
end
local function Register()
    if registered then return end
    local api=API()
    if api and type(api.RegisterAuctionHousePage)=="function" then
        registered=api.RegisterAuctionHousePage("analytics",{label=L.TAB,order=40,create=CreatePage,refresh=ns.RequestAnalyticsRefresh})==true
    end
end
Register();if C_Timer and C_Timer.After then C_Timer.After(0,Register) end
local api=API()
if api and type(api.RegisterEllesmereSkinCallback)=="function" then
    api.RegisterEllesmereSkinCallback(function(s)skin=s;SkinUI(s) end)
end
if api and type(api.RegisterCharacterVisibilityListener)=="function" then
    api.RegisterCharacterVisibilityListener(function()
        selectedCharacter="all";ns.RequestAnalyticsRefresh()
    end)
end

-- WoW delivers metadata after a successful item-data request. The report is
-- unchanged; only already-created Top Items labels are updated. Ignore the
-- much larger stream of unrelated GET_ITEM_INFO_RECEIVED events from AH scans.
local itemInfoEvents=CreateFrame("Frame")
itemInfoEvents:RegisterEvent("GET_ITEM_INFO_RECEIVED")
itemInfoEvents:RegisterEvent("ITEM_DATA_LOAD_RESULT")
itemInfoEvents:SetScript("OnEvent",function(_,eventName,itemID,success)
    itemID=tonumber(itemID)
    if not itemID or not itemDataPending[itemID] then return end
    -- Failure must not trigger a busy retry loop during a redraw.
    if success==false then
        itemDataPending[itemID]="failed"
        return
    end
    itemDataPending[itemID]=nil
    QueueItemLabelRefresh()
end)
