local _, ns = ...

local isZh = GetLocale and GetLocale() == "zhCN"
local isGerman = GetLocale and GetLocale()=="deDE"
local L = isZh and {
    TAB = "账本",
    TITLE = "账本",
    SUB = "已追踪的金币与物品流动历史。",
    PERIOD30 = "30 天",
    PERIOD90 = "90 天",
    YEAR = "今年",
    DAYS365 = "365 天",
    ALL_TIME = "全部时间",
    ALL_TYPES = "所有事件",
    SALES = "销售",
    PURCHASES = "购买",
    TRADE = "交易",
    LOOT = "拾取",
    CRAFTING = "制造",
    INCOME = "金币收入",
    SEARCH = "搜索账本...",
    TIME = "时间",
    TYPE = "类型",
    DETAILS = "详情",
    GOLD = "金币",
    EMPTY = "当前筛选条件下没有账本条目。",
    AH_SALE = "拍卖行出售",
    AH_PURCHASE = "拍卖行购买",
    LOOT_ROW = "拾取",
    CRAFT_ROW = "制造",
    INCOME_ROW = "收入",
    TRADE_PURCHASE = "交易 - 购买",
    TRADE_SALE = "交易 - 出售",
    TRADE_GIFT_IN = "交易 - 收到赠予",
    TRADE_GIFT_OUT = "交易 - 赠予他人",
    TRADE_GOLD_IN = "交易 - 收到金币",
    TRADE_GOLD_OUT = "交易 - 给出金币",
    TRADE_BARTER = "交易 - 以物易物",
    TRADE_MIXED = "交易 - 混合",
    RAW_GOLD = "原始金币",
    CRAFT_TIP = "制造小费",
    UNKNOWN = "未知",
    WITH = "与 %s",
    RECEIVED = "收到",
    GIVEN = "给出",
    EVENTS = "%s 个事件",
    COST = "已追踪成本",
    PROFIT = "已追踪利润",
    PARTNER = "交易对象",
    VENDOR_BUY = "商人购买",
    VENDOR_SELL = "商人出售",
    VENDOR_MIXED = "商人混合交易",
    QUEST_GOLD = "任务金币",
    GOLD_LOOT = "拾取金币",
    DETAILS_CLICK = "左键：查看完整交易详情",
    EXCLUDE_CLICK = "右键：从统计中排除",
    INCLUDE_CLICK = "右键：纳入统计",
    EXCLUDED = "已排除",
    EXCLUDED_TYPE = "已排除条目",
} or isGerman and {
    TAB="Ledger", TITLE="Ledger", SUB="Chronik der erfassten Gold- und Itembewegungen.",
    PERIOD30="30 Tage", PERIOD90="90 Tage", YEAR="Dieses Jahr", DAYS365="365 Tage", ALL_TIME="Gesamt",
    ALL_TYPES="Alle Vorgänge", SALES="Verkäufe", PURCHASES="Käufe", TRADE="Trade", LOOT="Loot", CRAFTING="Crafting", INCOME="Gold-Eingänge",
    SEARCH="Ledger durchsuchen...", TIME="Zeit", TYPE="Typ", DETAILS="Details", GOLD="Gold", EMPTY="Für diesen Filter sind noch keine Ledger-Einträge vorhanden.",
    AH_SALE="AH-Verkauf", AH_PURCHASE="AH-Kauf", LOOT_ROW="Loot", CRAFT_ROW="Crafting", INCOME_ROW="Einnahme",
    TRADE_PURCHASE="Trade - Kauf", TRADE_SALE="Trade - Verkauf", TRADE_GIFT_IN="Trade - Geschenk erhalten", TRADE_GIFT_OUT="Trade - Geschenk gegeben",
    TRADE_GOLD_IN="Trade - Gold erhalten", TRADE_GOLD_OUT="Trade - Gold gegeben", TRADE_BARTER="Trade - Tausch", TRADE_MIXED="Trade - Gemischt",
    RAW_GOLD="Rohgold", CRAFT_TIP="Crafting-Trinkgeld", UNKNOWN="Unbekannt", WITH="mit %s", RECEIVED="Erhalten", GIVEN="Gegeben",
    EVENTS="%s Vorgänge", COST="Getrackte Kosten", PROFIT="Getrackter Profit", PARTNER="Handelspartner",
    VENDOR_BUY="Händler - Kauf", VENDOR_SELL="Händler - Verkauf", VENDOR_MIXED="Händler - Gemischt", QUEST_GOLD="Questgold",
    GOLD_LOOT="Gold erbeutet", DETAILS_CLICK="Linksklick: vollständige Details", EXCLUDE_CLICK="Rechtsklick: Aus Statistik ausklammern", INCLUDE_CLICK="Rechtsklick: wieder berücksichtigen", EXCLUDED="Ausgeklammert", EXCLUDED_TYPE="Ausgeklammerte",
} or {
    TAB="Ledger", TITLE="Ledger", SUB="History of tracked gold and item movements.",
    PERIOD30="30 days", PERIOD90="90 days", YEAR="This year", DAYS365="365 days", ALL_TIME="All time",
    ALL_TYPES="All events", SALES="Sales", PURCHASES="Purchases", TRADE="Trade", LOOT="Loot", CRAFTING="Crafting", INCOME="Gold income",
    SEARCH="Search ledger...", TIME="Time", TYPE="Type", DETAILS="Details", GOLD="Gold", EMPTY="No ledger entries match this filter yet.",
    AH_SALE="AH sale", AH_PURCHASE="AH purchase", LOOT_ROW="Loot", CRAFT_ROW="Crafting", INCOME_ROW="Income",
    TRADE_PURCHASE="Trade - purchase", TRADE_SALE="Trade - sale", TRADE_GIFT_IN="Trade - gift received", TRADE_GIFT_OUT="Trade - gift given",
    TRADE_GOLD_IN="Trade - gold received", TRADE_GOLD_OUT="Trade - gold given", TRADE_BARTER="Trade - barter", TRADE_MIXED="Trade - mixed",
    RAW_GOLD="Raw gold", CRAFT_TIP="Crafting tip", UNKNOWN="Unknown", WITH="with %s", RECEIVED="Received", GIVEN="Given",
    EVENTS="%s events", COST="Tracked cost", PROFIT="Tracked profit", PARTNER="Trade partner",
    VENDOR_BUY="Vendor purchase", VENDOR_SELL="Vendor sale", VENDOR_MIXED="Vendor mixed", QUEST_GOLD="Quest gold",
    GOLD_LOOT="Looted gold", DETAILS_CLICK="Left click: full transaction details", EXCLUDE_CLICK="Right click: exclude from statistics", INCLUDE_CLICK="Right click: include in statistics", EXCLUDED="Excluded", EXCLUDED_TYPE="Excluded entries",
}

local frame, periodDropdown, typeDropdown, searchBox, summaryText, listFrame, scrollFrame, scrollChild, emptyText
local scrollTrack, scrollThumb, scrollThumbTexture
local euiSkin, euiLooksHooked
local skinFonts, rows, view = {}, {}, {}
local offset, viewDirty = 0, true
local ROW_HEIGHT = 36
local registered = false
-- Only request metadata for currently rendered ledger rows; the history may
-- contain tens of thousands of events and must not trigger bulk item queries.
local itemDataPending, itemDataAttempts = {}, {}
local itemLabelRefreshQueued = false
local questDataPending, questDataAttempts = {}, {}
local detailsDialog, detailsScroll, detailsText, detailsChild, detailsTitle
local activeDetailEvent

local PERIOD_LABELS={ ["30d"]=L.PERIOD30,["90d"]=L.PERIOD90,year=L.YEAR,["365d"]=L.DAYS365,all=L.ALL_TIME }
local TYPE_LABELS={ all=L.ALL_TYPES,sale=L.SALES,purchase=L.PURCHASES,trade=L.TRADE,loot=L.LOOT,craft=L.CRAFTING,income=L.INCOME,excluded=L.EXCLUDED_TYPE }
local periodMode="90d"
local typeMode="all"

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
    if listFrame then
        if type(euiSkin.Inset)=="function" then euiSkin.Inset(listFrame) end
        if type(euiSkin.Panel)=="function" then euiSkin.Panel(listFrame,{inset=true}) end
    end
    if periodDropdown and type(euiSkin.Dropdown)=="function" then euiSkin.Dropdown(periodDropdown) end
    if typeDropdown and type(euiSkin.Dropdown)=="function" then euiSkin.Dropdown(typeDropdown) end
    if searchBox and type(euiSkin.EditBox)=="function" then euiSkin.EditBox(searchBox) end
    if type(euiSkin.Font)=="function" then for _,font in ipairs(skinFonts) do euiSkin.Font(font) end end
    if not euiLooksHooked and type(euiSkin.OnLooksChanged)=="function" then
        euiLooksHooked=true
        euiSkin.OnLooksChanged(function() ApplyEllesmereSkin(euiSkin) end)
    end
end

local function Money(value)
    local amount=math.floor(math.abs(tonumber(value) or 0)+0.5)
    local api=API()
    local text=api and type(api.FormatMoney)=="function" and api.FormatMoney(amount) or tostring(amount)
    if (tonumber(value) or 0)>0 then return "+"..text end
    if (tonumber(value) or 0)<0 then return "-"..text end
    return ""
end

local function QuestName(event, requestMissing)
    local questID=tonumber(event.questID) or (type(event.note)=="string" and tonumber(event.note:match("^Quest #(%d+)$")))
    if not questID or questID<=0 then return nil end
    if C_QuestLog and type(C_QuestLog.GetTitleForQuestID)=="function" then
        local ok,name=pcall(C_QuestLog.GetTitleForQuestID,questID)
        if ok and type(name)=="string" and name~="" then
            questDataPending[questID]=nil
            return name
        end
    end
    if requestMissing and C_QuestLog and type(C_QuestLog.RequestLoadQuestByID)=="function"
        and not questDataPending[questID] and (questDataAttempts[questID] or 0)<2 then
        questDataAttempts[questID]=(questDataAttempts[questID] or 0)+1
        questDataPending[questID]=true
        pcall(C_QuestLog.RequestLoadQuestByID,questID)
    end
    return (isZh and "任务" or isGerman and "Quest" or "Quest").." #"..questID
end

local function RecipeName(recipeID)
    recipeID=tonumber(recipeID)
    if not recipeID or recipeID<=0 then return nil end
    if C_TradeSkillUI and type(C_TradeSkillUI.GetRecipeInfo)=="function" then
        local ok,info=pcall(C_TradeSkillUI.GetRecipeInfo,recipeID)
        if ok and type(info)=="table" and type(info.name)=="string" and info.name~="" then return info.name end
    end
    if C_Spell and type(C_Spell.GetSpellName)=="function" then
        local ok,name=pcall(C_Spell.GetSpellName,recipeID)
        if ok and type(name)=="string" and name~="" then return name end
    end
    return nil
end

local function RequestItemData(itemID)
    itemID=tonumber(itemID)
    if not itemID or itemID<=0 or itemDataPending[itemID] or (itemDataAttempts[itemID] or 0)>=2 then return end
    if not C_Item or type(C_Item.RequestLoadItemDataByID)~="function" then return end
    itemDataAttempts[itemID]=(itemDataAttempts[itemID] or 0)+1
    -- Set pending before calling the API to handle immediate notifications.
    itemDataPending[itemID]=true
    local ok,result=pcall(C_Item.RequestLoadItemDataByID,itemID)
    if not ok or result==false then itemDataPending[itemID]="failed" end
end

local function ValidName(value)
    return type(value)=="string" and value~="" and not value:match("^Item %d+$")
end

local function ItemName(item, requestMissing)
    if type(item)~="table" then return L.UNKNOWN end
    if ValidName(item._ledgerName) then return item._ledgerName end

    local itemID=tonumber(item.itemID)
    if not itemID and type(item.itemLink)=="string" then
        itemID=tonumber(item.itemLink:match("item:(%d+)"))
    end
    local name
    if C_Item and type(C_Item.GetItemInfo)=="function" then
        if type(item.itemLink)=="string" and item.itemLink~="" then
            local ok,value=pcall(C_Item.GetItemInfo,item.itemLink)
            if ok and ValidName(value) then name=value end
        end
        if not name and itemID and itemID>0 then
            local ok,value=pcall(C_Item.GetItemInfo,itemID)
            if ok and ValidName(value) then name=value end
        end
    end
    -- Persisted item names and hyperlinks also work without a warm item cache.
    if not name and type(item.itemLink)=="string" then
        local linkName=item.itemLink:match("|h%[([^%]]+)%]|h")
        if ValidName(linkName) then name=linkName end
    end
    if not name and ValidName(item.itemName) then name=item.itemName end
    if not name and ValidName(item.name) then name=item.name end

    if name then
        item._ledgerName=name
        if itemID then itemDataPending[itemID]=nil end
        return name
    end
    if requestMissing then RequestItemData(itemID) end
    -- Never cache a numeric placeholder. Item metadata may arrive later.
    return itemID and itemID>0 and ("Item "..tostring(itemID)) or L.UNKNOWN
end

local function ItemText(item, requestMissing)
    if type(item)~="table" then return L.UNKNOWN end
    local qty=math.max(1,tonumber(item.quantity) or 1)
    return (qty>1 and (tostring(qty).."x ") or "")..ItemName(item, requestMissing)
end

local function ListText(items,maxItems,requestMissing)
    if type(items)~="table" or #items==0 then return "" end
    local out={}
    maxItems=math.max(1,tonumber(maxItems) or 2)
    for i=1,math.min(#items,maxItems) do out[#out+1]=ItemText(items[i],requestMissing) end
    if #items>maxItems then out[#out+1]="+"..tostring(#items-maxItems) end
    return table.concat(out,", ")
end

local TRADE_KIND_LABELS={
    purchase=L.TRADE_PURCHASE,sale=L.TRADE_SALE,gift_received=L.TRADE_GIFT_IN,gift_given=L.TRADE_GIFT_OUT,
    gold_received=L.TRADE_GOLD_IN,gold_given=L.TRADE_GOLD_OUT,barter=L.TRADE_BARTER,mixed=L.TRADE_MIXED,
}

local function EventType(event)
    if event.type=="sale" then return event.source=="vendor" and L.VENDOR_SELL or L.AH_SALE end
    if event.type=="purchase" then return event.source=="vendor" and L.VENDOR_BUY or L.AH_PURCHASE end
    if event.type=="vendor_mixed" then return L.VENDOR_MIXED end
    if event.type=="item_acquired" then return L.LOOT_ROW end
    if event.type=="craft" then return L.CRAFT_ROW end
    if event.type=="trade" then return TRADE_KIND_LABELS[event.tradeKind] or L.TRADE end
    if event.type=="income" then
        if event.source=="raw_gold" then return L.RAW_GOLD end
        if event.source=="crafting_tip" then return L.CRAFT_TIP end
        if event.source=="quest_gold" then return L.QUEST_GOLD end
        return L.INCOME_ROW
    end
    return tostring(event.type or L.UNKNOWN)
end

local function EventDetails(event, requestMissing)
    if event.type=="sale" or event.type=="purchase" or event.type=="item_acquired" then
        return ItemText(event,requestMissing)
    end
    if event.type=="income" then
        if event.source=="raw_gold" then return L.GOLD_LOOT end
        if event.source=="quest_gold" then return QuestName(event, requestMissing) or L.QUEST_GOLD end
        if event.source=="crafting_tip" then return (event.note and event.note~="") and tostring(event.note) or L.CRAFT_TIP end
        return tostring(event.note or event.source or L.INCOME_ROW)
    end
    if event.type=="craft" then
        local items={}
        for _,item in pairs(event.outputs or {}) do items[#items+1]=item end
        local text=ListText(items,2,requestMissing)
        return text~="" and text or (RecipeName(event.recipeID) or (event.recipeID and ("Rezept #"..tostring(event.recipeID)) or L.CRAFT_ROW))
    end
    if event.type=="vendor_mixed" then
        local parts={}
        local received=ListText(event.itemsReceived,2,requestMissing)
        local given=ListText(event.itemsGiven,2,requestMissing)
        if received~="" then parts[#parts+1]="+ "..received end
        if given~="" then parts[#parts+1]="- "..given end
        return table.concat(parts,"  ·  ")
    end
    if event.type=="trade" then
        local parts={}
        if event.partner and event.partner~="" then parts[#parts+1]=string.format(L.WITH,event.partner) end
        local received=ListText(event.itemsReceived,2,requestMissing)
        local given=ListText(event.itemsGiven,2,requestMissing)
        if received~="" then parts[#parts+1]="+ "..received end
        if given~="" then parts[#parts+1]="- "..given end
        return table.concat(parts,"  ·  ")
    end
    return tostring(event.note or event.source or "")
end

local function PeriodCutoff()
    local now=ns.Now()
    if periodMode=="30d" then return now-30*86400 end
    if periodMode=="90d" then return now-90*86400 end
    if periodMode=="365d" then return now-365*86400 end
    if periodMode=="year" then
        local current=date("*t",now)
        return time({year=current.year,month=1,day=1,hour=0,min=0,sec=0})
    end
    return 0
end

local function MatchesType(event)
    if typeMode=="all" then return not event.ignored end
    if typeMode=="excluded" then return event.ignored==true end
    if event.ignored then return false end
    if typeMode=="sale" then return event.type=="sale" or (event.type=="trade" and event.tradeKind=="sale") end
    if typeMode=="purchase" then return event.type=="purchase" or (event.type=="trade" and event.tradeKind=="purchase") end
    if typeMode=="trade" then return event.type=="trade" end
    if typeMode=="loot" then return event.type=="item_acquired" and (event.source=="loot" or event.source=="farming") end
    if typeMode=="craft" then return event.type=="craft" end
    if typeMode=="income" then return event.type=="income" or event.type=="vendor_mixed" or (event.type=="trade" and (tonumber(event.amount) or 0)>0) end
    return true
end

local function IsHiddenCharacter(character)
    local api=API()
    return api and type(api.IsCharacterExcluded)=="function" and api.IsCharacterExcluded(character)==true or false
end

local function BuildSearchText(event)
    -- table.concat requires a dense array of strings. Older ledger entries can
    -- have any combination of nil character/partner/note/source/origin fields.
    local parts={EventType(event),EventDetails(event),event.character,event.partner,event.note,event.source,event.originCategory}
    -- #parts is undefined for sparse Lua sequences: traverse the fixed fields.
    for i=1,7 do
        if parts[i]==nil then parts[i]="" else parts[i]=tostring(parts[i]) end
    end
    return table.concat(parts," "):lower()
end

local function BuildView()
    wipe(view)
    local cutoff=PeriodCutoff()
    local query=searchBox and tostring(searchBox:GetText() or ""):lower() or ""
    local netGold=0
    for _,event in ipairs(ns.GetLedger()) do
        if (tonumber(event.timestamp) or 0)>=cutoff and not IsHiddenCharacter(event.character) and MatchesType(event) then
            if query=="" or BuildSearchText(event):find(query,1,true) then
                view[#view+1]=event
                if not event.ignored then netGold=netGold+(tonumber(event.amount) or 0) end
            end
        end
    end
    if summaryText then
        local count=ns.FormatNumber(#view)
        local gold=Money(netGold)
        summaryText:SetText(string.format(L.EVENTS,count)..(gold~="" and ("  ·  "..gold) or ""))
    end
    viewDirty=false
end

local function MaxOffset()
    local visible=math.max(1,math.floor((scrollFrame and scrollFrame:GetHeight() or 300)/ROW_HEIGHT))
    return math.max(0,#view-visible)
end

local function UpdateScrollBar()
    if not scrollTrack or not scrollThumb or not scrollFrame then return end
    local maxOffset=MaxOffset()
    local shown=maxOffset>0
    scrollTrack:SetShown(shown); scrollThumb:SetShown(shown)
    if not shown then return end
    local trackHeight=math.max(1,(scrollFrame:GetHeight() or 1)-4)
    local visible=math.max(1,math.floor((scrollFrame:GetHeight() or 300)/ROW_HEIGHT))
    local thumbHeight=math.max(24,math.min(trackHeight,trackHeight*visible/math.max(visible,#view)))
    local travel=math.max(0,trackHeight-thumbHeight)
    local pos=maxOffset>0 and (travel*offset/maxOffset) or 0
    scrollThumb:SetHeight(thumbHeight); scrollThumb:ClearAllPoints(); scrollThumb:SetPoint("TOPRIGHT",scrollFrame,"TOPRIGHT",12,-2-pos)
    local accent
    if euiSkin and IsEllesmereEnabled() and type(euiSkin.GetAccentColor)=="function" then
        local ok,r,g,b=pcall(euiSkin.GetAccentColor); if ok and tonumber(r) then accent={r,g,b} end
    end
    scrollThumbTexture:SetColorTexture(accent and accent[1] or .62,accent and accent[2] or .62,accent and accent[3] or .62,.78)
end

-- Full transaction details are deliberately kept outside the GameTooltip:
-- vendor batches may contain hundreds of items and would leave the screen.
local function EventItemLines(event)
    local lines={}
    local function AddItems(title,items,sign)
        if type(items)~="table" or #items==0 then return end
        lines[#lines+1]=""
        lines[#lines+1]=title.." ("..#items..")"
        for i,item in ipairs(items) do
            lines[#lines+1]=string.format("%d. %s %s",i,sign,ItemText(item,true))
        end
    end
    if event.type=="trade" or event.type=="vendor_mixed" then
        AddItems(L.RECEIVED,event.itemsReceived,"+")
        AddItems(L.GIVEN,event.itemsGiven,"-")
    elseif event.type=="craft" then
        local function SortedItems(values)
            local items={}
            for _,item in pairs(values or {}) do items[#items+1]=item end
            table.sort(items,function(a,b) return (tonumber(a.itemID) or 0)<(tonumber(b.itemID) or 0) end)
            return items
        end
        AddItems(L.RECEIVED,SortedItems(event.outputs),"+")
        AddItems(L.GIVEN,SortedItems(event.inputs),"-")
    else
        lines[#lines+1]=EventDetails(event,true)
    end
    return lines
end

local function DetailsBody(event)
    local api=API()
    local dateText=api and type(api.FormatDate)=="function" and api.FormatDate(tonumber(event.timestamp) or ns.Now(),"datetime")
        or date("%d.%m.%Y %H:%M",tonumber(event.timestamp) or ns.Now())
    local lines={dateText,tostring(event.character or ""),""}
    if event.partner then lines[#lines+1]=L.PARTNER..": "..tostring(event.partner) end
    if event.ignored then lines[#lines+1]=L.EXCLUDED end
    if (tonumber(event.amount) or 0)~=0 then lines[#lines+1]=L.GOLD..": "..Money(event.amount) end
    if tonumber(event.cashCost) then lines[#lines+1]=L.COST..": "..ns.Money(event.cashCost) end
    if tonumber(event.profit) then lines[#lines+1]=L.PROFIT..": "..ns.Money(event.profit) end
    for _,line in ipairs(EventItemLines(event)) do lines[#lines+1]=line end
    return table.concat(lines,"\n")
end

local function ShowDetailsDialog(event)
    if not event then return end
    if not detailsDialog then
        local panel=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
        panel:SetSize(620,460); panel:SetPoint("CENTER",UIParent,"CENTER",0,0)
        panel:SetFrameStrata("DIALOG"); panel:SetClampedToScreen(true)
        panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=18,insets={left=5,right=5,top=5,bottom=5}})
        panel:EnableMouse(true); panel:SetMovable(true); panel:RegisterForDrag("LeftButton")
        panel:SetScript("OnDragStart",function(self) self:StartMoving() end)
        panel:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
        local title=panel:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
        title:SetPoint("TOPLEFT",20,-19); title:SetWidth(560); title:SetJustifyH("LEFT")
        local close=CreateFrame("Button",nil,panel,"UIPanelCloseButton")
        close:SetPoint("TOPRIGHT",-5,-5); close:SetScript("OnClick",function() panel:Hide() end)
        local scroll=CreateFrame("ScrollFrame",nil,panel,"UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT",18,-52); scroll:SetPoint("BOTTOMRIGHT",-43,18)
        scroll:EnableMouseWheel(true)
        local child=CreateFrame("Frame",nil,scroll); child:SetWidth(560); child:SetHeight(1)
        scroll:SetScrollChild(child)
        local content=child:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        content:SetPoint("TOPLEFT",2,-2); content:SetWidth(550)
        content:SetJustifyH("LEFT"); content:SetJustifyV("TOP"); content:SetWordWrap(true)
        scroll:SetScript("OnMouseWheel",function(self,delta)
            self:SetVerticalScroll(math.max(0,math.min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-delta*45)))
        end)
        panel:SetScript("OnHide",function() activeDetailEvent=nil end)
        detailsDialog,detailsScroll,detailsText,detailsChild,detailsTitle=panel,scroll,content,child,title
    end
    activeDetailEvent=event
    detailsTitle:SetText(EventType(event))
    detailsText:SetText(DetailsBody(event))
    detailsChild:SetHeight(math.max(detailsScroll:GetHeight(),detailsText:GetStringHeight()+12))
    detailsScroll:SetVerticalScroll(0)
    detailsDialog:Show()
end

local function ShowTooltip(row)
    local event=row and row.event
    if not event then return end
    GameTooltip:SetOwner(row,"ANCHOR_RIGHT"); GameTooltip:ClearLines()
    GameTooltip:AddLine(EventType(event),1,.82,0)
    GameTooltip:AddLine(((API() and API().FormatDate) and API().FormatDate(tonumber(event.timestamp) or ns.Now(), "datetime") or date("%d.%m.%Y %H:%M",tonumber(event.timestamp) or ns.Now())),.65,.65,.65)
    if event.character then GameTooltip:AddDoubleLine(isZh and "角色" or isGerman and "Charakter" or "Character",event.character,.7,.7,.7,1,1,1) end
    if event.partner then GameTooltip:AddDoubleLine(L.PARTNER,event.partner,.7,.7,.7,1,1,1) end
    local fullItems=(event.type=="trade" or event.type=="vendor_mixed")
    if fullItems then
        local function Preview(items,title,color)
            if type(items)~="table" or #items==0 then return end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(title.." ("..#items..")",1,1,1)
            for i=1,math.min(6,#items) do GameTooltip:AddLine(ItemText(items[i],true),color[1],color[2],color[3]) end
            if #items>6 then GameTooltip:AddLine("+ "..(#items-6).." "..(isZh and "件其他物品" or isGerman and "weitere Items" or "more items"),.65,.65,.65) end
        end
        Preview(event.itemsReceived,L.RECEIVED,{.75,.9,.75})
        Preview(event.itemsGiven,L.GIVEN,{.9,.75,.75})
        if (tonumber(event.goldReceived) or 0)>0 then GameTooltip:AddDoubleLine(isZh and "收到金币" or isGerman and "Gold erhalten" or "Gold received",ns.Money(event.goldReceived),.7,.7,.7,1,1,1) end
        if (tonumber(event.goldGiven) or 0)>0 then GameTooltip:AddDoubleLine(isZh and "给出金币" or isGerman and "Gold gegeben" or "Gold given",ns.Money(event.goldGiven),.7,.7,.7,1,1,1) end
    elseif event.itemLink then
        GameTooltip:AddLine(" "); GameTooltip:AddLine(ItemText(event,true),1,1,1)
    else
        local details=EventDetails(event,true); if details~="" then GameTooltip:AddLine(" "); GameTooltip:AddLine(details,1,1,1,true) end
    end
    if (tonumber(event.amount) or 0)~=0 then GameTooltip:AddDoubleLine(L.GOLD,Money(event.amount),.7,.7,.7,1,1,1) end
    if tonumber(event.cashCost) then GameTooltip:AddDoubleLine(L.COST,ns.Money(event.cashCost),.7,.7,.7,1,1,1) end
    if tonumber(event.profit) then GameTooltip:AddDoubleLine(L.PROFIT,ns.Money(event.profit),.7,.7,.7,1,1,1) end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.DETAILS_CLICK,.68,.83,1)
    GameTooltip:AddLine(event.ignored and L.INCLUDE_CLICK or L.EXCLUDE_CLICK,.65,.65,.65)
    if event.ignored then GameTooltip:AddLine(L.EXCLUDED,1,.55,.4) end
    GameTooltip:Show()
end

local function ToggleIgnored(event)
    if not event then return end
    event.ignored=not event.ignored
    if type(ns.NotifyAnalyticsChanged)=="function" then ns.NotifyAnalyticsChanged() end
    ns.RefreshLedgerUI(true)
end

-- A loaded name only changes visible labels, not the underlying ledger or totals.
local function RefreshVisibleItemNames()
    if not frame or not frame:IsShown() then return end
    for _,row in ipairs(rows) do
        if row:IsShown() and row.event then
            local details=EventDetails(row.event,false)
            if row.details:GetText()~=details then row.details:SetText(details) end
        end
    end
    if activeDetailEvent and detailsDialog and detailsDialog:IsShown() then
        detailsText:SetText(DetailsBody(activeDetailEvent))
        detailsChild:SetHeight(math.max(detailsScroll:GetHeight(),detailsText:GetStringHeight()+12))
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

function ns.RefreshLedgerUI(rebuild)
    if not frame then return end
    if rebuild~=false then viewDirty=true end
    if viewDirty then BuildView() end
    emptyText:SetShown(#view==0)
    offset=math.max(0,math.min(offset,MaxOffset()))
    local visible=math.max(1,math.floor((scrollFrame:GetHeight() or 300)/ROW_HEIGHT))
    for i=1,visible+1 do
        local row=rows[i]
        if not row then
            row=CreateFrame("Button",nil,scrollChild); row:SetHeight(ROW_HEIGHT); row:SetPoint("TOPLEFT",0,-((i-1)*ROW_HEIGHT)); row:SetPoint("RIGHT",0,0)
            row._baseAlpha=i%2==0 and .018 or .035
            row.bg=row:CreateTexture(nil,"BACKGROUND"); row.bg:SetAllPoints(); row.bg:SetColorTexture(1,1,1,row._baseAlpha)
            row.time=row:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); row.time:SetPoint("LEFT",8,0); row.time:SetWidth(105); row.time:SetJustifyH("LEFT")
            row.kind=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); row.kind:SetPoint("LEFT",118,0); row.kind:SetWidth(145); row.kind:SetJustifyH("LEFT")
            row.details=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); row.details:SetPoint("LEFT",270,0); row.details:SetWidth(350); row.details:SetJustifyH("LEFT"); row.details:SetWordWrap(false)
            row.gold=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); row.gold:SetPoint("RIGHT",-8,0); row.gold:SetWidth(115); row.gold:SetJustifyH("RIGHT")
            for _,font in ipairs({row.time,row.kind,row.details,row.gold}) do skinFonts[#skinFonts+1]=font end
            row:SetScript("OnEnter",function(self)
                self.bg:SetColorTexture(1,1,1,.06)
                if self.event then
                    local details=EventDetails(self.event,true)
                    if self.details:GetText()~=details then self.details:SetText(details) end
                end
                ShowTooltip(self)
            end)
            row:RegisterForClicks("LeftButtonUp","RightButtonUp")
            row:SetScript("OnClick",function(self,button)
                if button=="RightButton" then ToggleIgnored(self.event)
                else ShowDetailsDialog(self.event) end
            end)
            row:SetScript("OnLeave",function(self) self.bg:SetColorTexture(1,1,1,self._baseAlpha or .018); GameTooltip_Hide() end)
            rows[i]=row
            if IsEllesmereEnabled() and type(euiSkin.Font)=="function" then euiSkin.Font(row.time); euiSkin.Font(row.kind); euiSkin.Font(row.details); euiSkin.Font(row.gold) end
        end
        local event=view[offset+i]; row.event=event
        if event then
            row.time:SetText(((API() and API().FormatDate) and API().FormatDate(tonumber(event.timestamp) or ns.Now(), "shorttime") or date("%d.%m. %H:%M",tonumber(event.timestamp) or ns.Now())))
            row.kind:SetText(EventType(event)); row.details:SetText(EventDetails(event,true)); row.gold:SetText(event.ignored and L.EXCLUDED or Money(event.amount)); row:Show()
        else row:Hide() end
    end
    scrollChild:SetHeight(math.max(scrollFrame:GetHeight() or 1,(visible+1)*ROW_HEIGHT)); UpdateScrollBar()
end

local function UpdateDropdownText(dropdown,label)
    if type(dropdown.SetDefaultText)=="function" then dropdown:SetDefaultText(label) elseif type(dropdown.SetText)=="function" then dropdown:SetText(label) end
end

local function SetupPeriodMenu()
    if not periodDropdown or type(periodDropdown.SetupMenu)~="function" then return end
    periodDropdown:SetupMenu(function(_,root)
        root:SetTag("MENU_MARKETLENS_LEDGER_PERIOD")
        for _,key in ipairs({"30d","90d","year","365d","all"}) do
            root:CreateRadio(PERIOD_LABELS[key],function(v) return periodMode==v end,function(v)
                periodMode=v; ns.GetDB().settings.ledgerPeriod=v; offset=0; UpdateDropdownText(periodDropdown,PERIOD_LABELS[v]); ns.RefreshLedgerUI(true)
            end,key)
        end
    end)
    UpdateDropdownText(periodDropdown,PERIOD_LABELS[periodMode] or L.PERIOD90)
end

local function SetupTypeMenu()
    if not typeDropdown or type(typeDropdown.SetupMenu)~="function" then return end
    typeDropdown:SetupMenu(function(_,root)
        root:SetTag("MENU_MARKETLENS_LEDGER_TYPE")
        for _,key in ipairs({"all","sale","purchase","trade","loot","craft","income","excluded"}) do
            root:CreateRadio(TYPE_LABELS[key],function(v) return typeMode==v end,function(v)
                typeMode=v; ns.GetDB().settings.ledgerType=v; offset=0; UpdateDropdownText(typeDropdown,TYPE_LABELS[v]); ns.RefreshLedgerUI(true)
            end,key)
        end
    end)
    UpdateDropdownText(typeDropdown,TYPE_LABELS[typeMode] or L.ALL_TYPES)
end

local function StopScrollDrag() if frame then frame:SetScript("OnUpdate",nil) end end

local function CreatePage(parent)
    if frame then return frame end
    local settings=ns.GetDB().settings
    periodMode=PERIOD_LABELS[settings.ledgerPeriod] and settings.ledgerPeriod or "90d"
    typeMode=TYPE_LABELS[settings.ledgerType] and settings.ledgerType or "all"

    frame=CreateFrame("Frame",nil,parent); frame:SetAllPoints(parent)
    local title=frame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOPLEFT",16,-12); title:SetText(L.TITLE); skinFonts[#skinFonts+1]=title
    local sub=frame:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); sub:SetPoint("LEFT",title,"RIGHT",10,0); sub:SetText(L.SUB); skinFonts[#skinFonts+1]=sub

    periodDropdown=CreateFrame("DropdownButton",nil,frame,"WowStyle1DropdownTemplate"); periodDropdown:SetSize(125,24); periodDropdown:SetPoint("TOPRIGHT",-8,-12); SetupPeriodMenu()
    typeDropdown=CreateFrame("DropdownButton",nil,frame,"WowStyle1DropdownTemplate"); typeDropdown:SetSize(155,24); typeDropdown:SetPoint("RIGHT",periodDropdown,"LEFT",-8,0); SetupTypeMenu()

    summaryText=frame:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); summaryText:SetPoint("TOPLEFT",8,-55); summaryText:SetWidth(480); summaryText:SetJustifyH("LEFT"); skinFonts[#skinFonts+1]=summaryText
    searchBox=CreateFrame("EditBox",nil,frame,"SearchBoxTemplate"); searchBox:SetSize(210,24); searchBox:SetPoint("TOPRIGHT",-8,-45); searchBox:SetAutoFocus(false)
    if searchBox.Instructions then searchBox.Instructions:SetText(L.SEARCH) end
    searchBox:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    local lastSearchText = searchBox:GetText() or ""
    searchBox:SetScript("OnTextChanged", function(self)
        if SearchBoxTemplate_OnTextChanged then SearchBoxTemplate_OnTextChanged(self) end
        local query = self:GetText() or ""
        if query == lastSearchText then return end
        lastSearchText = query
        offset = 0
        ns.RefreshLedgerUI(true)
    end)

    listFrame=CreateFrame("Frame",nil,frame,"InsetFrameTemplate"); listFrame:SetPoint("TOPLEFT",8,-78); listFrame:SetPoint("BOTTOMRIGHT",-8,8)
    local headers={{L.TIME,8,105,"LEFT"},{L.TYPE,118,145,"LEFT"},{L.DETAILS,270,350,"LEFT"},{L.GOLD,633,105,"RIGHT"}}
    for _,h in ipairs(headers) do local f=listFrame:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); f:SetPoint("TOPLEFT",h[2],-12); f:SetWidth(h[3]); f:SetJustifyH(h[4]); f:SetText(h[1]); skinFonts[#skinFonts+1]=f end
    local sep=listFrame:CreateTexture(nil,"ARTWORK"); sep:SetPoint("TOPLEFT",8,-34); sep:SetPoint("TOPRIGHT",-8,-34); sep:SetHeight(1); sep:SetColorTexture(1,1,1,.08)

    scrollFrame=CreateFrame("ScrollFrame",nil,listFrame); scrollFrame:SetPoint("TOPLEFT",8,-38); scrollFrame:SetPoint("BOTTOMRIGHT",-14,8); scrollFrame:EnableMouseWheel(true)
    scrollChild=CreateFrame("Frame",nil,scrollFrame); scrollChild:SetWidth(740); scrollChild:SetHeight(1); scrollFrame:SetScrollChild(scrollChild)
    scrollFrame:SetScript("OnMouseWheel",function(_,delta) offset=math.max(0,math.min(MaxOffset(),offset-delta*3)); ns.RefreshLedgerUI(false) end)

    scrollTrack=listFrame:CreateTexture(nil,"ARTWORK"); scrollTrack:SetWidth(1); scrollTrack:SetPoint("TOPRIGHT",scrollFrame,"TOPRIGHT",9,-2); scrollTrack:SetPoint("BOTTOMRIGHT",scrollFrame,"BOTTOMRIGHT",9,2); scrollTrack:SetColorTexture(1,1,1,.08)
    scrollThumb=CreateFrame("Button",nil,listFrame); scrollThumb:SetWidth(9); scrollThumb:SetFrameLevel(listFrame:GetFrameLevel()+12); scrollThumb:SetHeight(24)
    scrollThumbTexture=scrollThumb:CreateTexture(nil,"ARTWORK"); scrollThumbTexture:SetWidth(3); scrollThumbTexture:SetPoint("TOP",scrollThumb,"TOP",0,0); scrollThumbTexture:SetPoint("BOTTOM",scrollThumb,"BOTTOM",0,0); scrollThumbTexture:SetColorTexture(.62,.62,.62,.78)
    scrollThumb:SetScript("OnMouseDown",function()
        local maxOffset=MaxOffset(); if maxOffset<=0 then return end
        local _,startY=GetCursorPosition(); local startOffset=offset; local scale=(UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        local trackHeight=math.max(1,(scrollFrame:GetHeight() or 1)-4); local visible=math.max(1,math.floor((scrollFrame:GetHeight() or 300)/ROW_HEIGHT)); local thumbHeight=math.max(24,math.min(trackHeight,trackHeight*visible/math.max(visible,#view))); local travel=math.max(1,trackHeight-thumbHeight)
        frame:SetScript("OnUpdate",function() local _,cursorY=GetCursorPosition(); local delta=(startY-cursorY)/scale; offset=math.max(0,math.min(maxOffset,math.floor(startOffset+(delta/travel)*maxOffset+.5))); ns.RefreshLedgerUI(false) end)
    end)
    scrollThumb:SetScript("OnMouseUp",StopScrollDrag); scrollThumb:SetScript("OnHide",StopScrollDrag)

    emptyText=listFrame:CreateFontString(nil,"OVERLAY","GameFontDisable"); emptyText:SetPoint("CENTER",scrollFrame,"CENTER"); emptyText:SetWidth(600); emptyText:SetJustifyH("CENTER"); emptyText:SetText(L.EMPTY); skinFonts[#skinFonts+1]=emptyText
    frame:SetScript("OnShow",function() viewDirty=true; ApplyEllesmereSkin(euiSkin); ns.RefreshLedgerUI(true) end)
    local api=API(); if api and type(api.GetEllesmereSkin)=="function" then euiSkin=api.GetEllesmereSkin() end
    ApplyEllesmereSkin(euiSkin); ns.RefreshLedgerUI(true)
    return frame
end

local function Register()
    if registered then return end
    local api=API()
    if api and type(api.RegisterAuctionHousePage)=="function" then registered=api.RegisterAuctionHousePage("ledger",{label=L.TAB,order=45,create=CreatePage,refresh=function() ns.RefreshLedgerUI(true) end})==true end
end
Register(); C_Timer.After(0,Register)

local api=API()
if api and type(api.RegisterEllesmereSkinCallback)=="function" then api.RegisterEllesmereSkinCallback(function(S) euiSkin=S; ApplyEllesmereSkin(S) end) end

-- Resolve names asynchronously in the open ledger instead of requiring a tab switch.
-- Ignore unrelated item events produced by auction scans.
local itemInfoEvents=CreateFrame("Frame")
itemInfoEvents:RegisterEvent("GET_ITEM_INFO_RECEIVED")
itemInfoEvents:RegisterEvent("ITEM_DATA_LOAD_RESULT")
itemInfoEvents:RegisterEvent("QUEST_DATA_LOAD_RESULT")
itemInfoEvents:SetScript("OnEvent",function(_,eventName,itemID,success)
    itemID=tonumber(itemID)
    if eventName=="QUEST_DATA_LOAD_RESULT" then
        if itemID and questDataPending[itemID] then
            questDataPending[itemID]=nil
            QueueItemLabelRefresh()
        end
        return
    end
    if not itemID or not itemDataPending[itemID] then return end
    if success==false then
        itemDataPending[itemID]="failed"
        return
    end
    itemDataPending[itemID]=nil
    QueueItemLabelRefresh()
end)
