local _, ns = ...

local isZh = GetLocale and GetLocale() == "zhCN"
local isGerman = GetLocale and GetLocale() == "deDE"
local L = isZh and {
    TAB = "背包",
    TITLE = "背包",
    SUB = "带 MarketLens 市场价值的账号通用背包。",
    SEARCH = "搜索物品...",
    ALL = "全部",
    SELLABLE = "仅可出售",
    ITEM = "物品",
    QTY = "数量",
    LOCATION = "位置",
    UNIT = "市场价值",
    TOTAL = "总价值",
    EMPTY = "尚未找到有市场价值的物品。请至少打开一次背包和银行，并运行一次 MarketLens 扫描。",
    BAGS = "背包",
    BANK = "银行",
    WARBAND = "战团银行",
    ACCOUNT_VALUE = "可出售背包价值",
} or isGerman and {
    TAB="Inventory", TITLE="Inventar", SUB="Accountweiter Bestand mit MarketLens-Marktwerten.",
    SEARCH="Item suchen...", ALL="Alle", SELLABLE="Nur verkaufbar", ITEM="Item", QTY="Menge", LOCATION="Ort", UNIT="Marktwert", TOTAL="Gesamtwert",
    EMPTY="Noch keine bewertbaren Items gefunden. Öffne Taschen und Banken mindestens einmal und führe einen MarketLens-Scan aus.",
    BAGS="Taschen", BANK="Bank", WARBAND="Kriegsmeutenbank", ACCOUNT_VALUE="Verkaufbarer Bestandswert",
} or {
    TAB="Inventory", TITLE="Inventory", SUB="Account-wide inventory with MarketLens market values.",
    SEARCH="Search item...", ALL="All", SELLABLE="Sellable only", ITEM="Item", QTY="Qty", LOCATION="Location", UNIT="Market value", TOTAL="Total value",
    EMPTY="No market-valued items found yet. Open your bags and banks at least once and run a MarketLens scan.",
    BAGS="Bags", BANK="Bank", WARBAND="Warband Bank", ACCOUNT_VALUE="Sellable inventory value",
}

local frame, listFrame, scrollFrame, scrollChild, emptyText, valueText, searchBox, sellableCheck, valueCard, scrollTrack, scrollThumb, scrollThumbTexture
local euiSkin, euiLooksHooked
local skinFonts = {}
local rows, view, offset = {}, {}, 0
local viewDirty = true
local ROW_HEIGHT = 38
local registered = false

local function API() return type(_G.MarketLensAPI)=="table" and _G.MarketLensAPI or nil end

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
    for _,panel in ipairs({valueCard,listFrame}) do
        if panel and type(euiSkin.Inset)=="function" then euiSkin.Inset(panel) end
        if panel and type(euiSkin.Panel)=="function" then euiSkin.Panel(panel,{inset=true}) end
    end
    if searchBox and type(euiSkin.EditBox)=="function" then euiSkin.EditBox(searchBox) end
    if type(euiSkin.Font)=="function" then for _,font in ipairs(skinFonts) do euiSkin.Font(font) end end
    if not euiLooksHooked and type(euiSkin.OnLooksChanged)=="function" then
        euiLooksHooked=true; euiSkin.OnLooksChanged(function() ApplyEllesmereSkin(euiSkin) end)
    end
end
local function Money(v) local a=API(); return a and a.FormatMoney and a.FormatMoney(v) or tostring(v or 0) end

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
    if row.name then return row.name end
    local name, icon = GetItemNameAndIcon(row.itemLink or row.itemID)
    row.name = name or ("Item "..tostring(row.itemID or "?")); row.icon = row.icon or icon
    return row.name
end

local function MarketValue(row)
    local a=API(); if not a or type(a.GetItemData)~="function" or type(a.GetMarketValue)~="function" then return nil end
    local data = a.GetItemData(row.itemLink, row.itemID)
    if type(data)~="table" then return nil end
    local value = select(1, a.GetMarketValue(data, a.GetPreferredMarketValueType and a.GetPreferredMarketValueType() or "smart"))
    return tonumber(value)
end

local function LocationText(row)
    local parts, seen = {}, {}
    for _, loc in ipairs(row.locations or {}) do
        local label
        if loc.type=="warband" then label=L.WARBAND
        elseif loc.type=="bank" then label=(loc.character and (loc.character.." / ") or "")..L.BANK
        else label=(loc.character and (loc.character.." / ") or "")..L.BAGS end
        if not seen[label] then seen[label]=true; parts[#parts+1]=label end
    end
    if #parts > 2 then return parts[1]..", +"..tostring(#parts-1) end
    return table.concat(parts, ", ")
end

local function BuildView()
    wipe(view)
    local inv = type(_G.MarketLensInventoryAPI)=="table" and _G.MarketLensInventoryAPI or nil
    local query = searchBox and tostring(searchBox:GetText() or ""):lower() or ""
    local sellableOnly = not sellableCheck or sellableCheck:GetChecked()==true
    local totalValue = 0
    for _, row in ipairs(inv and inv.GetAccountItems and inv.GetAccountItems() or {}) do
        local qty = sellableOnly and (tonumber(row.sellableQuantity) or 0) or (tonumber(row.quantity) or 0)
        if qty > 0 then
            local value = MarketValue(row)
            if value and value > 0 then
                row._displayQty=qty; row._marketValue=value; row._totalValue=value*qty
                local name=ItemName(row)
                if query=="" or tostring(name):lower():find(query,1,true) then
                    view[#view+1]=row; totalValue=totalValue+row._totalValue
                end
            end
        end
    end
    table.sort(view,function(a,b) if a._totalValue~=b._totalValue then return a._totalValue>b._totalValue end return ItemName(a)<ItemName(b) end)
    if valueText then valueText:SetText(Money(totalValue)) end
end

local function MaxOffset()
    local visible=math.max(1,math.floor((scrollFrame and scrollFrame:GetHeight() or 300)/ROW_HEIGHT)); return math.max(0,#view-visible)
end


local function UpdateScrollBar()
    if not scrollTrack or not scrollThumb or not scrollFrame then return end
    local maxOffset = MaxOffset()
    local shown = maxOffset > 0
    scrollTrack:SetShown(shown)
    scrollThumb:SetShown(shown)
    if not shown then return end

    local trackHeight = math.max(1, (scrollFrame:GetHeight() or 1) - 4)
    local visible = math.max(1, math.floor((scrollFrame:GetHeight() or 300) / ROW_HEIGHT))
    local thumbHeight = math.max(24, math.min(trackHeight, trackHeight * visible / math.max(visible, #view)))
    local travel = math.max(0, trackHeight - thumbHeight)
    local pos = maxOffset > 0 and (travel * offset / maxOffset) or 0
    scrollThumb:SetHeight(thumbHeight)
    scrollThumb:ClearAllPoints()
    scrollThumb:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 12, -2 - pos)

    local accent
    if euiSkin and IsEllesmereEnabled() and type(euiSkin.GetAccentColor)=="function" then
        local ok, r, g, b = pcall(euiSkin.GetAccentColor)
        if ok and tonumber(r) then accent = {r,g,b} end
    end
    scrollThumbTexture:SetColorTexture(accent and accent[1] or .62, accent and accent[2] or .62, accent and accent[3] or .62, .78)
end

local function StopScrollDrag()
    if frame then frame:SetScript("OnUpdate", nil) end
end

function ns.RefreshInventoryUI()
    if not frame then return end
    if viewDirty then
        BuildView()
        viewDirty = false
    end
    emptyText:SetShown(#view==0)
    offset=math.max(0,math.min(offset,MaxOffset()))
    local visible=math.max(1,math.floor((scrollFrame:GetHeight() or 300)/ROW_HEIGHT))
    for i=1,visible+1 do
        local row=rows[i]
        if not row then
            row=CreateFrame("Button",nil,scrollChild); row:SetHeight(ROW_HEIGHT); row:SetPoint("TOPLEFT",0,-((i-1)*ROW_HEIGHT)); row:SetPoint("RIGHT",0,0)
            row.bg=row:CreateTexture(nil,"BACKGROUND"); row.bg:SetAllPoints(); row.bg:SetColorTexture(1,1,1,i%2==0 and .018 or .035)
            row.icon=row:CreateTexture(nil,"ARTWORK"); row.icon:SetSize(28,28); row.icon:SetPoint("LEFT",8,0)
            row.name=row:CreateFontString(nil,"OVERLAY","GameFontHighlight"); row.name:SetPoint("LEFT",row.icon,"RIGHT",8,0); row.name:SetWidth(230); row.name:SetJustifyH("LEFT")
            row.qty=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); row.qty:SetPoint("LEFT",295,0); row.qty:SetWidth(50); row.qty:SetJustifyH("RIGHT")
            row.loc=row:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); row.loc:SetPoint("LEFT",360,0); row.loc:SetWidth(165); row.loc:SetJustifyH("LEFT")
            row.unit=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); row.unit:SetPoint("LEFT",535,0); row.unit:SetWidth(90); row.unit:SetJustifyH("RIGHT")
            row.total=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); row.total:SetPoint("LEFT",635,0); row.total:SetWidth(100); row.total:SetJustifyH("RIGHT")
            row:SetScript("OnEnter",function(self) if self.data then GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); if self.data.itemLink then GameTooltip:SetHyperlink(self.data.itemLink) else GameTooltip:SetItemByID(self.data.itemID) end; GameTooltip:Show() end end)
            row:SetScript("OnLeave",GameTooltip_Hide); rows[i]=row
            if IsEllesmereEnabled() then
                if type(euiSkin.SquareIcon)=="function" then euiSkin.SquareIcon(row.icon) end
                if type(euiSkin.Font)=="function" then euiSkin.Font(row.name); euiSkin.Font(row.qty); euiSkin.Font(row.loc); euiSkin.Font(row.unit); euiSkin.Font(row.total) end
            end
        end
        local data=view[offset+i]; row.data=data
        if data then
            row.icon:SetTexture(data.icon or 134400); row.name:SetText(ItemName(data)); row.qty:SetText(tostring(data._displayQty or 0)); row.loc:SetText(LocationText(data)); row.unit:SetText(Money(data._marketValue)); row.total:SetText(Money(data._totalValue)); row:Show()
        else row:Hide() end
    end
    scrollChild:SetHeight(math.max(scrollFrame:GetHeight() or 1,(visible+1)*ROW_HEIGHT))
    UpdateScrollBar()
end

function ns.NotifyInventoryChanged()
    viewDirty = true
    if frame and frame:IsShown() then ns.RefreshInventoryUI() end
end

local function CreatePage(parent)
    if frame then return frame end
    frame=CreateFrame("Frame",nil,parent); frame:SetAllPoints(parent)
    local title=frame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOPLEFT",16,-12); title:SetText(L.TITLE); skinFonts[#skinFonts+1]=title
    local sub=frame:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); sub:SetPoint("LEFT",title,"RIGHT",10,0); sub:SetText(L.SUB); skinFonts[#skinFonts+1]=sub

    valueCard=CreateFrame("Frame",nil,frame,"InsetFrameTemplate"); valueCard:SetPoint("TOPLEFT",8,-42); valueCard:SetSize(250,58)
    local valueLabel=valueCard:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); valueLabel:SetPoint("TOPLEFT",12,-10); valueLabel:SetText(L.ACCOUNT_VALUE); skinFonts[#skinFonts+1]=valueLabel
    valueText=valueCard:CreateFontString(nil,"OVERLAY","GameFontHighlightLarge"); valueText:SetPoint("TOPLEFT",valueLabel,"BOTTOMLEFT",0,-5); skinFonts[#skinFonts+1]=valueText

    searchBox=CreateFrame("EditBox",nil,frame,"SearchBoxTemplate"); searchBox:SetSize(210,24); searchBox:SetPoint("TOPRIGHT",-8,-54); searchBox:SetAutoFocus(false)
    if searchBox.Instructions then searchBox.Instructions:SetText(L.SEARCH) end
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local lastSearchText = searchBox:GetText() or ""
    searchBox:SetScript("OnTextChanged",function(self)
        if SearchBoxTemplate_OnTextChanged then SearchBoxTemplate_OnTextChanged(self) end
        local query = self:GetText() or ""
        if query == lastSearchText then return end
        lastSearchText = query
        viewDirty = true
        offset = 0
        ns.RefreshInventoryUI()
    end)

    sellableCheck=CreateFrame("CheckButton",nil,frame,"UICheckButtonTemplate"); sellableCheck:SetPoint("RIGHT",searchBox,"LEFT",-115,0); sellableCheck:SetChecked(true)
    sellableCheck.text=sellableCheck:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); sellableCheck.text:SetPoint("LEFT",sellableCheck,"RIGHT",2,0); sellableCheck.text:SetText(L.SELLABLE)
    sellableCheck:SetScript("OnClick",function() viewDirty=true; offset=0; ns.RefreshInventoryUI() end)

    listFrame=CreateFrame("Frame",nil,frame,"InsetFrameTemplate"); listFrame:SetPoint("TOPLEFT",8,-110); listFrame:SetPoint("BOTTOMRIGHT",-8,8)
    local headers={{L.ITEM,42,230,"LEFT"},{L.QTY,295,50,"RIGHT"},{L.LOCATION,360,165,"LEFT"},{L.UNIT,535,90,"RIGHT"},{L.TOTAL,635,100,"RIGHT"}}
    for _,h in ipairs(headers) do local f=listFrame:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); f:SetPoint("TOPLEFT",h[2],-12); f:SetWidth(h[3]); f:SetJustifyH(h[4]); f:SetText(h[1]) end
    local sep=listFrame:CreateTexture(nil,"ARTWORK"); sep:SetPoint("TOPLEFT",8,-34); sep:SetPoint("TOPRIGHT",-8,-34); sep:SetHeight(1); sep:SetColorTexture(1,1,1,.08)
    scrollFrame=CreateFrame("ScrollFrame",nil,listFrame); scrollFrame:SetPoint("TOPLEFT",8,-38); scrollFrame:SetPoint("BOTTOMRIGHT",-14,8); scrollFrame:EnableMouseWheel(true)
    scrollChild=CreateFrame("Frame",nil,scrollFrame); scrollChild:SetWidth(740); scrollChild:SetHeight(1); scrollFrame:SetScrollChild(scrollChild)
    scrollFrame:SetScript("OnMouseWheel",function(_,delta) offset=math.max(0,math.min(MaxOffset(),offset-delta*3)); ns.RefreshInventoryUI() end)

    scrollTrack=listFrame:CreateTexture(nil,"ARTWORK")
    scrollTrack:SetWidth(1)
    scrollTrack:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 9, -2)
    scrollTrack:SetPoint("BOTTOMRIGHT", scrollFrame, "BOTTOMRIGHT", 9, 2)
    scrollTrack:SetColorTexture(1,1,1,0.08)

    scrollThumb=CreateFrame("Button", nil, listFrame)
    scrollThumb:SetWidth(9)
    scrollThumb:SetFrameLevel(listFrame:GetFrameLevel() + 12)
    scrollThumb:SetHeight(24)
    scrollThumbTexture=scrollThumb:CreateTexture(nil,"ARTWORK")
    scrollThumbTexture:SetWidth(3)
    scrollThumbTexture:SetPoint("TOP", scrollThumb, "TOP", 0, 0)
    scrollThumbTexture:SetPoint("BOTTOM", scrollThumb, "BOTTOM", 0, 0)
    scrollThumbTexture:SetColorTexture(.62,.62,.62,.78)
    scrollThumb:SetScript("OnMouseDown", function(self)
        local maxOffset = MaxOffset()
        if maxOffset <= 0 then return end
        local dragStartY = select(2, GetCursorPosition())
        local startOffset = offset
        local scale = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        local trackHeight = math.max(1, (scrollFrame:GetHeight() or 1) - 4)
        local visible = math.max(1, math.floor((scrollFrame:GetHeight() or 300) / ROW_HEIGHT))
        local thumbHeight = math.max(24, math.min(trackHeight, trackHeight * visible / math.max(visible, #view)))
        local travel = math.max(1, trackHeight - thumbHeight)
        frame:SetScript("OnUpdate", function()
            local cursorY = select(2, GetCursorPosition())
            local delta = (dragStartY - cursorY) / scale
            local newOffset = math.floor(startOffset + (delta / travel) * maxOffset + 0.5)
            offset = math.max(0, math.min(maxOffset, newOffset))
            ns.RefreshInventoryUI()
        end)
    end)
    scrollThumb:SetScript("OnMouseUp", StopScrollDrag)
    scrollThumb:SetScript("OnHide", StopScrollDrag)

    emptyText=listFrame:CreateFontString(nil,"OVERLAY","GameFontDisable"); emptyText:SetPoint("CENTER",scrollFrame,"CENTER"); emptyText:SetWidth(600); emptyText:SetJustifyH("CENTER"); emptyText:SetText(L.EMPTY)
    frame:SetScript("OnShow",function() viewDirty=true; if ns.ScanBags then ns.ScanBags() end; ApplyEllesmereSkin(euiSkin); ns.RefreshInventoryUI() end)
    local a=API(); if a and type(a.GetEllesmereSkin)=="function" then euiSkin=a.GetEllesmereSkin() end
    ApplyEllesmereSkin(euiSkin)
    ns.RefreshInventoryUI(); return frame
end

local function Register()
    if registered then return end
    local a=API(); if a and type(a.RegisterAuctionHousePage)=="function" then registered=a.RegisterAuctionHousePage("inventory",{label=L.TAB,order=50,create=CreatePage,refresh=ns.RefreshInventoryUI})==true end
end
Register(); C_Timer.After(0,Register)
local skinAPI=API()
if skinAPI and type(skinAPI.RegisterEllesmereSkinCallback)=="function" then skinAPI.RegisterEllesmereSkinCallback(function(S) euiSkin=S; ApplyEllesmereSkin(S) end) end

local coreAPI=API()
if coreAPI and type(coreAPI.RegisterMarketDataUpdateListener)=="function" then
    coreAPI.RegisterMarketDataUpdateListener(function()
        viewDirty=true
        if frame and frame:IsShown() then ns.RefreshInventoryUI() end
    end)
end
if coreAPI and type(coreAPI.RegisterCharacterVisibilityListener)=="function" then
    coreAPI.RegisterCharacterVisibilityListener(function()
        viewDirty=true
        offset=0
        if frame and frame:IsShown() then ns.RefreshInventoryUI() end
    end)
end
