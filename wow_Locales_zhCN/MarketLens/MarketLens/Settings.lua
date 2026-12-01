local _, ns = ...
local L = ns.L

local panel
local category
local marketDropdown
local marketLabel
local descriptionText
local dealsMarketDropdown
local dealsMarketLabel
local characterDropdown
local characterLabel
local characterDescriptionText
local registered = false
local tooltipControls = {}

local MARKET_DESCRIPTIONS = {
    smart = function() return L.SETTINGS_MARKET_SMART_DESC end,
    current = function() return L.SETTINGS_MARKET_CURRENT_DESC end,
    ["24h"] = function() return L.SETTINGS_MARKET_24H_DESC end,
    ["7d"] = function() return L.SETTINGS_MARKET_7D_DESC end,
    ["30d"] = function() return L.SETTINGS_MARKET_30D_DESC end,
}

local TOOLTIP_DEFAULTS = {
    minBuyout = true,
    marketValue = true,
    market24 = true,
    market7 = true,
    market30 = true,
    quantity = true,
    auctions = true,
    dataAge = true,
    avgBuy = true,
    avgSell = true,
    owned = true,
    ownedBreakdown = true,
}

local function EnsureSettings()
    MarketLensDB = type(MarketLensDB) == "table" and MarketLensDB or {}
    MarketLensDB.settings = type(MarketLensDB.settings) == "table" and MarketLensDB.settings or {}
    MarketLensDB.settings.tooltip = type(MarketLensDB.settings.tooltip) == "table" and MarketLensDB.settings.tooltip or {}
    return MarketLensDB.settings
end

function ns.GetTooltipSetting(key)
    local settings = EnsureSettings().tooltip
    if TOOLTIP_DEFAULTS[key] == nil then
        return nil
    end
    if settings[key] == nil then
        return TOOLTIP_DEFAULTS[key]
    end
    return settings[key] == true
end

function ns.SetTooltipSetting(key, enabled)
    if TOOLTIP_DEFAULTS[key] == nil then
        return false
    end
    EnsureSettings().tooltip[key] = enabled == true
    return true
end

local function IsAddonLoaded(addonName)
    if C_AddOns and type(C_AddOns.IsAddOnLoaded) == "function" then
        return C_AddOns.IsAddOnLoaded(addonName) == true
    end
    if type(IsAddOnLoaded) == "function" then
        return IsAddOnLoaded(addonName) == true
    end
    return false
end

local function RefreshVisibleTooltips()
    for _, tooltip in ipairs({ GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }) do
        if tooltip then
            tooltip.__MarketLensLastKey = nil
            tooltip.__MarketLensInventoryLastItemID = nil
            if tooltip.IsShown and tooltip:IsShown() and type(tooltip.RefreshData) == "function" then
                pcall(tooltip.RefreshData, tooltip)
            end
        end
    end
end
local function HasScannerSupport()
    return IsAddonLoaded("MarketLens_Scanner")
end

local function GetSettingsAvailableMarketValueTypes()
    local available = type(ns.GetAvailableMarketValueTypes) == "function" and ns.GetAvailableMarketValueTypes() or {}
    if #available == 0 and HasScannerSupport() then
        return { "current" }
    end
    return available
end

local function IsTooltipMetricAvailable(key)
    if key == "market24" then
        return type(ns.IsMarketValueTypeAvailable) == "function" and ns.IsMarketValueTypeAvailable("24h")
    elseif key == "market7" then
        return type(ns.IsMarketValueTypeAvailable) == "function" and ns.IsMarketValueTypeAvailable("7d")
    elseif key == "market30" then
        return type(ns.IsMarketValueTypeAvailable) == "function" and ns.IsMarketValueTypeAvailable("30d")
    end
    return true
end


local function UpdateMarketControl()
    if not marketDropdown then return end

    local selected = ns.GetPreferredMarketValueType()
    local available = GetSettingsAvailableMarketValueTypes()
    if type(ns.GetAvailableMarketValueType) == "function" then
        selected = ns.GetAvailableMarketValueType(selected)
    end
    if selected == nil then
        selected = available[1]
    end

    local visible = selected ~= nil
    if marketLabel then marketLabel:SetShown(visible) end
    marketDropdown:SetShown(visible)
    if descriptionText then descriptionText:SetShown(visible) end
    if not visible then return end

    local label = ns.GetMarketValueTypeLabel(selected)
    if type(marketDropdown.SetDefaultText) == "function" then
        marketDropdown:SetDefaultText(label)
    end
    if type(marketDropdown.SetText) == "function" then
        marketDropdown:SetText(label)
    end

    if descriptionText then
        local provider = MARKET_DESCRIPTIONS[selected]
        descriptionText:SetText(provider and provider() or "")
    end
end

local function SelectMarketValue(value)
    ns.SetPreferredMarketValueType(value)
    UpdateMarketControl()
    RefreshVisibleTooltips()
end

local function GetDealsAPI()
    return type(_G.MarketLensDealsAPI) == "table" and _G.MarketLensDealsAPI or nil
end

local function GetDealsSettingsAvailableMarketValueTypes()
    local api = GetDealsAPI()
    if api and type(api.GetAvailableMarketValueTypes) == "function" then
        local available = api.GetAvailableMarketValueTypes()
        if type(available) == "table" and #available > 0 then return available end
    end
    if HasScannerSupport() then return { "scan" } end
    return GetSettingsAvailableMarketValueTypes()
end

local function GetDealsSettingsMarketValueLabel(value)
    local api = GetDealsAPI()
    if api and type(api.GetMarketValueTypeLabel) == "function" then
        local label = api.GetMarketValueTypeLabel(value)
        if type(label) == "string" and label ~= "" then return label end
    end
    if value == "scan" then
        return GetLocale and GetLocale() == "zhCN" and "扫描市场价值" or GetLocale and GetLocale() == "deDE" and "Scan-Marktwert" or "Scan market value"
    end
    return ns.GetMarketValueTypeLabel(value)
end

local function ResolveDealsSettingsMarketValueType(value)
    local available = GetDealsSettingsAvailableMarketValueTypes()
    for _, option in ipairs(available) do
        if option == value then return value end
    end
    return available[1]
end

local function UpdateDealsMarketControl()
    if not dealsMarketDropdown then return end

    local api = GetDealsAPI()
    local selected = api and type(api.GetMarketValueType) == "function" and api.GetMarketValueType() or "scan"
    selected = ResolveDealsSettingsMarketValueType(selected)

    local visible = selected ~= nil
    if dealsMarketLabel then dealsMarketLabel:SetShown(visible) end
    dealsMarketDropdown:SetShown(visible)
    if not visible then return end

    local label = GetDealsSettingsMarketValueLabel(selected)
    if type(dealsMarketDropdown.SetDefaultText) == "function" then
        dealsMarketDropdown:SetDefaultText(label)
    end
    if type(dealsMarketDropdown.SetText) == "function" then
        dealsMarketDropdown:SetText(label)
    end
end

local function SelectDealsMarketValue(value)
    local api = GetDealsAPI()
    if api and type(api.SetMarketValueType) == "function" then
        api.SetMarketValueType(value)
    elseif type(_G.MarketLensDealsDB) == "table" then
        _G.MarketLensDealsDB.marketValueType = value
    end
    UpdateDealsMarketControl()
end

local function SyncKnownCharacters()
    if type(ns.RegisterCurrentCharacter) == "function" then ns.RegisterCurrentCharacter() end

    if type(_G.MarketLensInventoryDB) == "table" and type(_G.MarketLensInventoryDB.characters) == "table" then
        for guid, character in pairs(_G.MarketLensInventoryDB.characters) do
            if type(character) == "table" and character.name and type(ns.RegisterCharacter) == "function" then
                ns.RegisterCharacter(character.name, character.realm, guid)
            end
        end
    end

    -- Import each distinct key only once; histories can contain tens of
    -- thousands of records, but usually only a handful of characters.
    local seen = {}
    local function RegisterOnce(key)
        if type(key) ~= "string" or key == "" then return end
        local normalized = key:lower()
        if not seen[normalized] and type(ns.RegisterCharacterKey) == "function" then
            seen[normalized] = true
            ns.RegisterCharacterKey(key)
        end
    end
    if type(_G.MarketLensSalesDB) == "table" and type(_G.MarketLensSalesDB.sales) == "table" then
        for _, sale in ipairs(_G.MarketLensSalesDB.sales) do
            if type(sale) == "table" then RegisterOnce(sale.sourceCharacter) end
        end
    end
    if type(_G.MarketLensAnalyticsDB) == "table" and type(_G.MarketLensAnalyticsDB.ledger) == "table" then
        for _, event in ipairs(_G.MarketLensAnalyticsDB.ledger) do
            if type(event) == "table" then RegisterOnce(event.character) end
        end
    end
    if type(_G.MarketLensBuyerDB) == "table" and type(_G.MarketLensBuyerDB.purchaseHistory) == "table" then
        for _, purchase in ipairs(_G.MarketLensBuyerDB.purchaseHistory) do
            if type(purchase) == "table" then RegisterOnce(purchase.character) end
        end
    end
end

local function CharacterDisplay(row)
    if type(row) ~= "table" then return "?" end
    return row.displayName or tostring(row.key or row.name or "?")
end

local function UpdateCharacterControl()
    if not characterDropdown then return end
    SyncKnownCharacters()
    local rows = type(ns.GetKnownCharacters) == "function" and ns.GetKnownCharacters() or {}
    local included = 0
    for _, row in ipairs(rows) do if not row.excluded then included = included + 1 end end
    local text = #rows > 0 and string.format(L.SETTINGS_CHARACTERS_SUMMARY, included, #rows) or L.SETTINGS_CHARACTERS_NONE
    if type(characterDropdown.SetDefaultText) == "function" then characterDropdown:SetDefaultText(text) end
    if type(characterDropdown.SetText) == "function" then characterDropdown:SetText(text) end
end

-- Two explicit confirmations protect permanent deletion from accidental
-- menu clicks. Nothing is changed by merely opening the delete submenu.
StaticPopupDialogs["MARKETLENS_CHARACTER_DELETE_FIRST"] = {
    text = "%s", button1 = YES, button2 = NO,
    OnAccept = function(_, characterKey)
        local info, reason = ns.PreviewCharacterDeletion(characterKey)
        if not info then
            ns.Print(reason == "current" and L.SETTINGS_CHARACTERS_DELETE_CURRENT
                or string.format(L.SETTINGS_CHARACTERS_DELETE_ERROR, reason or "unknown"))
            return
        end
        StaticPopup_Show("MARKETLENS_CHARACTER_DELETE_FINAL",
            string.format(L.SETTINGS_CHARACTERS_DELETE_FINAL, info.key), nil, info.key)
    end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}
StaticPopupDialogs["MARKETLENS_CHARACTER_DELETE_FINAL"] = {
    text = "%s", button1 = DELETE or YES, button2 = CANCEL or NO,
    OnAccept = function(_, characterKey)
        local result, reason = ns.DeleteCharacterData(characterKey)
        if not result then
            ns.Print(reason == "current" and L.SETTINGS_CHARACTERS_DELETE_CURRENT
                or string.format(L.SETTINGS_CHARACTERS_DELETE_ERROR, reason or "unknown"))
            return
        end
        ns.Print(string.format(L.SETTINGS_CHARACTERS_DELETE_DONE, result.key))
        UpdateCharacterControl()
        RefreshVisibleTooltips()
    end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function RequestCharacterDeletion(characterKey)
    local info, reason = ns.PreviewCharacterDeletion(characterKey)
    if not info then
        ns.Print(reason == "current" and L.SETTINGS_CHARACTERS_DELETE_CURRENT
            or string.format(L.SETTINGS_CHARACTERS_DELETE_ERROR, reason or "unknown"))
        return
    end
    local message = string.format(L.SETTINGS_CHARACTERS_DELETE_CONFIRM,
        info.key, info.inventory, info.sales, info.postings,
        info.purchases, info.ledger, info.lots)
    StaticPopup_Show("MARKETLENS_CHARACTER_DELETE_FIRST", message, nil, info.key)
end

local function SetupCharacterMenu()
    if not characterDropdown or type(characterDropdown.SetupMenu) ~= "function" then return end
    characterDropdown:SetupMenu(function(_, root)
        root:SetTag("MENU_MARKETLENS_CHARACTERS")
        SyncKnownCharacters()
        local rows = type(ns.GetKnownCharacters) == "function" and ns.GetKnownCharacters() or {}
        for _, row in ipairs(rows) do
            local key = row.key
            local label = CharacterDisplay(row)
            root:CreateCheckbox(
                label,
                function(value) return not ns.IsCharacterExcluded(value) end,
                function(value)
                    ns.SetCharacterExcluded(value, not ns.IsCharacterExcluded(value))
                    UpdateCharacterControl()
                    RefreshVisibleTooltips()
                end,
                key
            )
        end
        -- Dangerous actions are deliberately separated in their own submenu.
        -- Each selection still requires two additional confirmations.
        if #rows > 0 then
            if type(root.CreateDivider) == "function" then root:CreateDivider() end
            local deletionMenu = root:CreateButton(L.SETTINGS_CHARACTERS_DELETE_MENU)
            for _, row in ipairs(rows) do
                local key = row.key
                deletionMenu:CreateButton(CharacterDisplay(row), function()
                    RequestCharacterDeletion(key)
                end)
            end
        end
    end)
    UpdateCharacterControl()
end

local function CreateSectionTitle(parent, text, y)
    local label = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    label:SetPoint("TOPLEFT", 16, y)
    label:SetText(text)
    return label
end

local function CreateCheckBox(parent, text, key, x, y)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check:SetPoint("TOPLEFT", x, y)

    local label = check:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("LEFT", check, "RIGHT", 4, 0)
    label:SetText(text)
    check.Label = label

    check:SetScript("OnClick", function(self)
        ns.SetTooltipSetting(key, self:GetChecked() == true)
        RefreshVisibleTooltips()
    end)

    tooltipControls[#tooltipControls + 1] = { frame = check, key = key }
    return check
end

local function RefreshControls()
    UpdateMarketControl()
    UpdateDealsMarketControl()
    UpdateCharacterControl()
    for _, control in ipairs(tooltipControls) do
        control.frame:SetChecked(ns.GetTooltipSetting(control.key) == true)
    end
end

local function RegisterPanel()
    if registered then return true end
    if type(Settings) ~= "table"
        or type(Settings.RegisterCanvasLayoutCategory) ~= "function"
        or type(Settings.RegisterAddOnCategory) ~= "function" then
        return false
    end

    panel = CreateFrame("Frame")
    panel.name = "MarketLens"

    local y = -16
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, y)
    title:SetText("MarketLens")

    local settingsAvailableMarkets = GetSettingsAvailableMarketValueTypes()
    y = y - 42
    CreateSectionTitle(panel, L.SETTINGS_GENERAL, y)

    y = y - 30
    if #settingsAvailableMarkets > 0 then
        marketLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        marketLabel:SetPoint("TOPLEFT", 16, y)
        marketLabel:SetText(L.SETTINGS_PREFERRED_MARKET)
    end

    characterLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    characterLabel:SetPoint("TOPLEFT", 322, y)
    characterLabel:SetText(L.SETTINGS_CHARACTERS_ACTIVE)

    y = y - 25
    if #settingsAvailableMarkets > 0 then
        marketDropdown = CreateFrame("DropdownButton", nil, panel, "WowStyle1DropdownTemplate")
        marketDropdown:SetSize(290, 26)
        marketDropdown:SetPoint("TOPLEFT", 14, y)

        if type(marketDropdown.SetupMenu) == "function" then
            marketDropdown:SetupMenu(function(_, rootDescription)
                local available = GetSettingsAvailableMarketValueTypes()
                for _, value in ipairs(available) do
                    local option = value
                    rootDescription:CreateRadio(
                        ns.GetMarketValueTypeLabel(option),
                        function()
                            local selected = ns.GetPreferredMarketValueType()
                            if type(ns.GetAvailableMarketValueType) == "function" then
                                selected = ns.GetAvailableMarketValueType(selected)
                            end
                            if selected == nil then selected = available[1] end
                            return selected == option
                        end,
                        function() SelectMarketValue(option) end
                    )
                end
            end)
        end
    end

    characterDropdown = CreateFrame("DropdownButton", nil, panel, "WowStyle1DropdownTemplate")
    characterDropdown:SetSize(304, 26)
    characterDropdown:SetPoint("TOPLEFT", 318, y)
    SetupCharacterMenu()

    y = y - 35
    if #settingsAvailableMarkets > 0 then
        descriptionText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        descriptionText:SetPoint("TOPLEFT", 16, y)
        descriptionText:SetWidth(286)
        descriptionText:SetHeight(44)
        descriptionText:SetJustifyH("LEFT")
        descriptionText:SetJustifyV("TOP")
    end

    characterDescriptionText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    characterDescriptionText:SetPoint("TOPLEFT", 322, y)
    characterDescriptionText:SetWidth(300)
    characterDescriptionText:SetHeight(54)
    characterDescriptionText:SetJustifyH("LEFT")
    characterDescriptionText:SetJustifyV("TOP")
    characterDescriptionText:SetText(L.SETTINGS_CHARACTERS_DESC)

    y = y - 62
    CreateSectionTitle(panel, L.SETTINGS_TOOLTIP, y)
    y = y - 29

    local tooltipOptions = {
        { L.SETTINGS_SHOW_MIN_BUYOUT, "minBuyout" },
        { L.SETTINGS_SHOW_MARKET_VALUE, "marketValue" },
        { L.SETTINGS_SHOW_QUANTITY, "quantity" },
        { L.SETTINGS_SHOW_AUCTIONS, "auctions" },
        { L.SETTINGS_SHOW_DATA_AGE, "dataAge" },
    }

    if IsTooltipMetricAvailable("market24") then
        tooltipOptions[#tooltipOptions + 1] = { L.SETTINGS_SHOW_MARKET_24H, "market24" }
    end
    if IsTooltipMetricAvailable("market7") then
        tooltipOptions[#tooltipOptions + 1] = { L.SETTINGS_SHOW_MARKET_7D, "market7" }
    end
    if IsTooltipMetricAvailable("market30") then
        tooltipOptions[#tooltipOptions + 1] = { L.SETTINGS_SHOW_MARKET_30D, "market30" }
    end

    if IsAddonLoaded("MarketLens_Buyer") then
        tooltipOptions[#tooltipOptions + 1] = { L.SETTINGS_SHOW_AVG_BUY, "avgBuy" }
    end
    if IsAddonLoaded("MarketLens_Sales") then
        tooltipOptions[#tooltipOptions + 1] = { L.SETTINGS_SHOW_AVG_SELL, "avgSell" }
    end
    if IsAddonLoaded("MarketLens_Inventory") then
        tooltipOptions[#tooltipOptions + 1] = { L.SETTINGS_SHOW_OWNED, "owned" }
        tooltipOptions[#tooltipOptions + 1] = { L.SETTINGS_SHOW_OWNED_BREAKDOWN, "ownedBreakdown" }
    end

    for index, option in ipairs(tooltipOptions) do
        local column = (index - 1) % 2
        local row = math.floor((index - 1) / 2)
        CreateCheckBox(panel, option[1], option[2], column == 0 and 14 or 320, y - (row * 25))
    end
    y = y - (math.ceil(#tooltipOptions / 2) * 25)

    if IsAddonLoaded("MarketLens_Deals") and #GetDealsSettingsAvailableMarketValueTypes() > 0 then
        y = y - 16
        CreateSectionTitle(panel, L.SETTINGS_DEALS, y)
        y = y - 30

        dealsMarketLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        dealsMarketLabel:SetPoint("TOPLEFT", 16, y)
        dealsMarketLabel:SetText(L.SETTINGS_DEALS_MARKET)

        y = y - 25
        dealsMarketDropdown = CreateFrame("DropdownButton", nil, panel, "WowStyle1DropdownTemplate")
        dealsMarketDropdown:SetSize(260, 26)
        dealsMarketDropdown:SetPoint("TOPLEFT", 14, y)

        if type(dealsMarketDropdown.SetupMenu) == "function" then
            dealsMarketDropdown:SetupMenu(function(_, rootDescription)
                local available = GetDealsSettingsAvailableMarketValueTypes()
                for _, value in ipairs(available) do
                    local option = value
                    rootDescription:CreateRadio(
                        GetDealsSettingsMarketValueLabel(option),
                        function()
                            local api = GetDealsAPI()
                            local selected = api and type(api.GetMarketValueType) == "function" and api.GetMarketValueType() or "scan"
                            return ResolveDealsSettingsMarketValueType(selected) == option
                        end,
                        function() SelectDealsMarketValue(option) end
                    )
                end
            end)
        end
    end

    if IsAddonLoaded("MarketLens_Sales") then
        y = y - 72
        CreateSectionTitle(panel, L.SETTINGS_SALES, y)
        y = y - 30

        local resetSalesButton = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        resetSalesButton:SetSize(220, 26)
        resetSalesButton:SetPoint("TOPLEFT", 14, y)
        resetSalesButton:SetText(L.SETTINGS_SALES_RESET)
        resetSalesButton:SetScript("OnClick", function()
            if StaticPopup_Show then StaticPopup_Show("MARKETLENS_SALES_RESET") end
        end)

        local resetSalesDesc = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        resetSalesDesc:SetPoint("TOPLEFT", resetSalesButton, "BOTTOMLEFT", 2, -8)
        resetSalesDesc:SetWidth(620)
        resetSalesDesc:SetJustifyH("LEFT")
        resetSalesDesc:SetJustifyV("TOP")
        resetSalesDesc:SetText(L.SETTINGS_SALES_RESET_DESC)
    end

    panel:SetScript("OnShow", RefreshControls)

    category = Settings.RegisterCanvasLayoutCategory(panel, "MarketLens")
    Settings.RegisterAddOnCategory(category)
    ns.SettingsCategory = category
    registered = true
    RefreshControls()
    return true
end

if type(ns.RegisterCharacterVisibilityListener) == "function" then
    ns.RegisterCharacterVisibilityListener(function()
        UpdateCharacterControl()
        RefreshVisibleTooltips()
    end)
end

function ns.OpenSettings()
    RegisterPanel()
    if not category or type(Settings) ~= "table" or type(Settings.OpenToCategory) ~= "function" then
        return false
    end

    local categoryID = type(category.GetID) == "function" and category:GetID() or category.ID or category
    Settings.OpenToCategory(categoryID)
    return true
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    if C_Timer and C_Timer.After then
        C_Timer.After(0, RegisterPanel)
    else
        RegisterPanel()
    end
end)

local api = type(_G.MarketLensAPI) == "table" and _G.MarketLensAPI or {}
_G.MarketLensAPI = api
api.OpenSettings = ns.OpenSettings
api.GetTooltipSetting = ns.GetTooltipSetting
api.SetTooltipSetting = ns.SetTooltipSetting
