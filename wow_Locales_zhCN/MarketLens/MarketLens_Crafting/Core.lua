-- MarketLens_Crafting 1.7.1 · zhCN 本地化（基准 enUS 1.7.1）
local addonName, ns = ...
local isZh = GetLocale and GetLocale() == "zhCN"
local isGerman=GetLocale and GetLocale()=="deDE"
local L=isZh and {
    TITLE = "MarketLens Crafting",
    EMPTY = "请选择配方。",
    NODATA = "该配方缺少市场数据。",
    OUTPUT_SOULBOUND = "拾取后绑定",
    MATERIALS = "材料成本",
    BUY_MISSING = "尚缺购买",
    OUTPUT = "销售价值",
    BASE = "基础利润",
    EXPECTED = "预期利润",
    MARGIN = "利润率",
    CONC_WITHOUT = "不使用专注",
    CONC_WITH = "使用专注",
    CONC_DELTA = "增值",
    CONC_USAGE = "平均消耗",
    CONC_VALUE = "平均价值 / 点",
    QUALITY = "品质",
    CONCENTRATION = "专注",
    OWN_STATS = "你的制造统计",
    COLLECT = "尚未记录该配方的自制次数。",
    TRACK = "为 Buyer 追踪",
    TRACKED = "已为 Buyer 追踪",
    MULTICRAFT = "多重制造",
    RESOURCE = "足智多谋",
    INGENUITY = "独具匠心",
    BUYER_HINT = "通过暴雪的配方追踪功能将配方交给 MarketLens Buyer。",
    PROC_RATE = "%d/%d 次触发（%.1f%%）",
    RETURN_ITEMS = "返还材料",
    RETURN_AVG = "平均返还价值：每次制造 %s",
    RETURN_VALUE_ONLY = "平均返还价值：每次制造 %s",
    EXPECTATION_SAMPLE = "预期利润基于这份观察样本。",
    PROCESS_OUTPUT = "产物的平均购买价值",
    PROCESS_SELF = "制造 vs. 购买",
    PROCESS_SALE = "拍卖行出售利润",
    PROCESS_MARGIN = "拍卖行利润率",
    PROCESS_COLLECT = "尚未记录该加工配方的产物。请先制造一次，以便 MarketLens 学习结果。",
    PROCESSING = "加工",
    PROCESS_OUTPUT_AVG = "平均 %.2f× %s",
    PROCESS_QUALITY = "品质 %d",
    MORE_OUTPUTS = "+%d 个其他产物",
    INGENUITY_LINE = "%.1f%% 几率 · 触发返还 %d 点",
    CONC_EXPECTED = "平均消耗：%.1f / %d 点",
    RESET_STATS = "重置统计",
    RESET_STATS_CONFIRM = "确定重置 %s 的制造统计吗？",
    RESET = "重置",
    MORE_ITEMS = "+%d 件",
    OPTIONAL_UNPRICED = "无市场数据的可选精加工材料不计入成本。",
    NONMARKET_UNPRICED = "无市场价的非交易材料按 0 金计入。",
    MATERIAL_BREAKDOWN = "材料成本明细",
    SOURCE_AH = "拍卖行",
    SOURCE_VENDOR = "商人",
    SOURCE_BOUND = "不可交易",
    TOTAL = "总计",
    CONC_EXTRA = "额外利润",
    CONC_PER_POINT = "每点专注",
    INFO_TITLE = "MarketLens Crafting",
    INFO_SUBTITLE = "快速了解各项数值的含义及其适用时机。",
    INFO_SECTION_PROFIT = "成本与利润",
    INFO_MATERIALS_LABEL = "材料成本",
    INFO_MATERIALS_DESC = "当前所选材料的成本。MarketLens 采用已知的拍卖行或商人最低价。",
    INFO_MISSING_LABEL = "尚缺购买",
    INFO_MISSING_DESC = "仅统计你目前没有、仍需获取所需材料的价值。",
    INFO_OUTPUT_LABEL = "销售价值",
    INFO_OUTPUT_DESC = "扣除拍卖行手续费前，保证可制造的数量的当前已知拍卖行价格。若没有当前价格，MarketLens 会回退到市场价值或历史价格数据。",
    INFO_BASE_LABEL = "基础利润",
    INFO_BASE_DESC = "扣除 5% 拍卖行手续费后的销售收入减去材料成本。此处不包含随机加成效果。",
    INFO_EXPECTED_LABEL = "预期利润",
    INFO_EXPECTED_DESC = "还会计入你此前观察到的多重制造与返还材料。",
    INFO_MARGIN_LABEL = "利润率",
    INFO_MARGIN_DESC = "以百分比表示的利润。有你自己的制造记录时，MarketLens 会显示从基础利润到预期利润的区间。",
    INFO_SECTION_CONC = "专注",
    INFO_CONC_COMPARE_LABEL = "不使用 / 使用专注",
    INFO_CONC_COMPARE_DESC = "展示同一制造在不使用和使用专注时的两种情况，让你可以直接看出专注是否让制造变得有利可图。",
    INFO_CONC_DELTA_LABEL = "增值",
    INFO_CONC_DELTA_DESC = "仅通过投入专注带来的额外预期利润。",
    INFO_CONC_USAGE_LABEL = "平均消耗",
    INFO_CONC_USAGE_DESC = "多次制造中预期消耗的专注。独具匠心按触发几率计算 - 不保证返还。",
    INFO_CONC_VALUE_LABEL = "平均价值 / 点",
    INFO_CONC_VALUE_DESC = "每消耗一点专注带来的额外利润。仅在专注产生增值且使用专注的制造有利可图时显示。",
    INFO_SECTION_PROCESS = "加工",
    INFO_PROCESS_BUY_LABEL = "制造 vs. 购买",
    INFO_PROCESS_BUY_DESC = "比较你的制造成本与平均获得的材料直接购买的价格。不计拍卖行手续费 - 对自用材料尤其有用。",
    INFO_PROCESS_SALE_LABEL = "拍卖行出售利润",
    INFO_PROCESS_SALE_DESC = "显示出售平均获得的材料并扣除 5% 拍卖行手续费后剩余的部分。",
    INFO_SECTION_STATS = "你的统计",
    INFO_OWN_STATS_LABEL = "你的制造统计",
    INFO_OWN_STATS_DESC = "仅针对该配方收集。显示你实际观察到的触发、返还材料及其平均价值。",
} or isGerman and {
    TITLE="MarketLens Crafting", EMPTY="Wähle ein Rezept aus.", NODATA="Für dieses Rezept fehlen Marktdaten.", OUTPUT_SOULBOUND="Wird beim Aufheben seelengebunden",
    MATERIALS="Materialkosten", BUY_MISSING="Fehlender Einkauf", OUTPUT="Verkaufswert", BASE="Basisgewinn", EXPECTED="Erwarteter Gewinn", MARGIN="Marge", CONC_WITHOUT="Ohne Konzentration", CONC_WITH="Mit Konzentration", CONC_DELTA="Mehrwert", CONC_USAGE="Ø Verbrauch", CONC_VALUE="Ø Mehrwert / Pkt.",
    QUALITY="Qualität", CONCENTRATION="Konzentration", OWN_STATS="Eigene Craft-Statistik", COLLECT="Noch keine eigenen Crafts für dieses Rezept erfasst.",
    TRACK="Für Buyer merken", TRACKED="Für Buyer gemerkt", MULTICRAFT="Mehrfachherstellung", RESOURCE="Einfallsreichtum", INGENUITY="Genialität", BUYER_HINT="Das Rezept wird über Blizzards Rezept-Tracking an MarketLens Buyer übergeben.",
    PROC_RATE="%d/%d Procs (%.1f%%)", RETURN_ITEMS="Zurückerhaltene Materialien", RETURN_AVG="Ø Rückgewinnung: %s pro Craft", RETURN_VALUE_ONLY="Ø Rückgewinnung: %s pro Craft", EXPECTATION_SAMPLE="Erwarteter Gewinn nutzt diese beobachtete Stichprobe.",
    PROCESS_OUTPUT="Ø Kaufwert der Ausgabe", PROCESS_SELF="Herstellen vs. Kaufen", PROCESS_SALE="Gewinn bei AH-Verkauf", PROCESS_MARGIN="AH-Marge", PROCESS_COLLECT="Noch keine Ausgabe für diese Verarbeitung erfasst. Stelle das Rezept einmal her, damit MarketLens die Ausgabe lernt.", PROCESSING="Verarbeitung", PROCESS_OUTPUT_AVG="Ø %.2f× %s", PROCESS_QUALITY="Qualität %d", MORE_OUTPUTS="+%d weitere Ausgaben", INGENUITY_LINE="%.1f%% Chance · bei Proc %d Pkt. zurück", CONC_EXPECTED="Ø Verbrauch: %.1f / %d Pkt.",
    RESET_STATS="Statistik zurücksetzen", RESET_STATS_CONFIRM="Craft-Statistik für %s wirklich zurücksetzen?", RESET="Zurücksetzen", MORE_ITEMS="+%d weitere",
    OPTIONAL_UNPRICED="Optionale Fertigungsreagenzien ohne Marktdaten nicht eingerechnet.", NONMARKET_UNPRICED="Nicht handelbare Reagenzien ohne Marktpreis werden mit 0g angesetzt.", MATERIAL_BREAKDOWN="Materialkosten-Aufschlüsselung", SOURCE_AH="Auktionshaus", SOURCE_VENDOR="Händler", SOURCE_BOUND="Nicht handelbar", TOTAL="Gesamt", CONC_EXTRA="Zusätzlicher Gewinn", CONC_PER_POINT="pro Konzentrationspunkt",
    INFO_TITLE="MarketLens Crafting", INFO_SUBTITLE="Kurzer Überblick darüber, was die Werte bedeuten und wann sie für dich wichtig sind.",
    INFO_SECTION_PROFIT="Kosten & Gewinn",
    INFO_MATERIALS_LABEL="Materialkosten", INFO_MATERIALS_DESC="Was die aktuell ausgewählten Reagenzien kosten würden. MarketLens nutzt den günstigsten bekannten Preis aus Auktionshaus oder Händler.",
    INFO_MISSING_LABEL="Fehlender Einkauf", INFO_MISSING_DESC="Nur der Wert der benötigten Reagenzien, die dir aktuell fehlen und die du noch beschaffen müsstest.",
    INFO_OUTPUT_LABEL="Verkaufswert", INFO_OUTPUT_DESC="Aktueller bekannter Auktionshauspreis der garantiert hergestellten Menge vor der Auktionshausgebühr. Falls kein aktueller Preis verfügbar ist, verwendet MarketLens Marktwert oder historische Preisdaten als Fallback.",
    INFO_BASE_LABEL="Basisgewinn", INFO_BASE_DESC="Verkaufserlös nach 5% Auktionshausgebühr minus Materialkosten. Zufällige Bonus-Effekte werden hier nicht eingerechnet.",
    INFO_EXPECTED_LABEL="Erwarteter Gewinn", INFO_EXPECTED_DESC="Berücksichtigt zusätzlich deine eigenen bisherigen Erfahrungen mit Mehrfachherstellung und zurückerhaltenen Materialien.",
    INFO_MARGIN_LABEL="Marge", INFO_MARGIN_DESC="Gewinn in Prozent. Bei eigener Craft-Statistik siehst du die Spanne vom Basis- bis zum erwarteten Gewinn.",
    INFO_SECTION_CONC="Konzentration",
    INFO_CONC_COMPARE_LABEL="Ohne / Mit Konzentration", INFO_CONC_COMPARE_DESC="Zeigt denselben Craft einmal ohne und einmal mit Konzentration. So siehst du direkt, ob Konzentration den Craft profitabel macht.",
    INFO_CONC_DELTA_LABEL="Mehrwert", INFO_CONC_DELTA_DESC="Der zusätzliche erwartete Gewinn, der nur durch den Einsatz von Konzentration entsteht.",
    INFO_CONC_USAGE_LABEL="Ø Verbrauch", INFO_CONC_USAGE_DESC="Erwarteter Konzentrationsverbrauch über viele Crafts. Genialität wird als Proc-Chance berücksichtigt - eine Rückerstattung ist nicht garantiert.",
    INFO_CONC_VALUE_LABEL="Ø Mehrwert / Pkt.", INFO_CONC_VALUE_DESC="Zusätzlicher Gewinn pro erwartbar verbrauchtem Konzentrationspunkt. Der Wert wird nur angezeigt, wenn Konzentration einen positiven Mehrwert erzeugt und der Craft mit Konzentration profitabel ist.",
    INFO_SECTION_PROCESS="Verarbeitung",
    INFO_PROCESS_BUY_LABEL="Herstellen vs. Kaufen", INFO_PROCESS_BUY_DESC="Vergleicht deine Herstellungskosten mit dem Preis, den die durchschnittlich erhaltenen Materialien beim direkten Kauf kosten würden. Ohne Auktionshausgebühr - besonders nützlich für Eigenbedarf.",
    INFO_PROCESS_SALE_LABEL="Gewinn bei AH-Verkauf", INFO_PROCESS_SALE_DESC="Zeigt, was nach Verkauf der durchschnittlich erhaltenen Materialien und nach 5% Auktionshausgebühr übrig bleibt.",
    INFO_SECTION_STATS="Eigene Statistik",
    INFO_OWN_STATS_LABEL="Eigene Craft-Statistik", INFO_OWN_STATS_DESC="Wird nur für dieses Rezept gesammelt. Du siehst dort deine tatsächlich beobachteten Procs, zurückerhaltenen Materialien und deren durchschnittlichen Wert.",
} or {
    TITLE="MarketLens Crafting", EMPTY="Select a recipe.", NODATA="Market data is missing for this recipe.", OUTPUT_SOULBOUND="Binds when picked up",
    MATERIALS="Material cost", BUY_MISSING="Missing to buy", OUTPUT="Sale value", BASE="Base profit", EXPECTED="Expected profit", MARGIN="Margin", CONC_WITHOUT="Without concentration", CONC_WITH="With concentration", CONC_DELTA="Value added", CONC_USAGE="Avg. consumption", CONC_VALUE="Avg. value / pt.",
    QUALITY="Quality", CONCENTRATION="Concentration", OWN_STATS="Your craft statistics", COLLECT="No own crafts recorded for this recipe yet.",
    TRACK="Track for Buyer", TRACKED="Tracked for Buyer", MULTICRAFT="Multicraft", RESOURCE="Resourcefulness", INGENUITY="Ingenuity", BUYER_HINT="Uses Blizzard recipe tracking to hand the recipe to MarketLens Buyer.",
    PROC_RATE="%d/%d procs (%.1f%%)", RETURN_ITEMS="Returned materials", RETURN_AVG="Avg returned value: %s per craft", RETURN_VALUE_ONLY="Avg returned value: %s per craft", EXPECTATION_SAMPLE="Expected profit uses this observed sample.",
    PROCESS_OUTPUT="Avg. buy value of output", PROCESS_SELF="Craft vs. buy", PROCESS_SALE="Profit from AH sale", PROCESS_MARGIN="AH margin", PROCESS_COLLECT="No output recorded for this processing recipe yet. Craft it once so MarketLens can learn the result.", PROCESSING="Processing", PROCESS_OUTPUT_AVG="Avg. %.2f× %s", PROCESS_QUALITY="Quality %d", MORE_OUTPUTS="+%d more outputs", INGENUITY_LINE="%.1f%% chance · proc refunds %d pts.", CONC_EXPECTED="Avg. consumption: %.1f / %d pts.",
    RESET_STATS="Reset statistics", RESET_STATS_CONFIRM="Reset craft statistics for %s?", RESET="Reset", MORE_ITEMS="+%d more",
    OPTIONAL_UNPRICED="Optional finishing reagents without market data are excluded from costs.", NONMARKET_UNPRICED="Non-tradeable reagents without a market price are valued at 0g.", MATERIAL_BREAKDOWN="Material cost breakdown", SOURCE_AH="Auction House", SOURCE_VENDOR="Vendor", SOURCE_BOUND="Not tradeable", TOTAL="Total", CONC_EXTRA="Additional profit", CONC_PER_POINT="per concentration point",
    INFO_TITLE="MarketLens Crafting", INFO_SUBTITLE="A quick overview of what the values mean and when they matter to you.",
    INFO_SECTION_PROFIT="Cost & profit",
    INFO_MATERIALS_LABEL="Material cost", INFO_MATERIALS_DESC="What the currently selected reagents would cost. MarketLens uses the cheapest known Auction House or vendor price.",
    INFO_MISSING_LABEL="Missing to buy", INFO_MISSING_DESC="Only the value of required reagents you do not currently own and would still need to acquire.",
    INFO_OUTPUT_LABEL="Sale value", INFO_OUTPUT_DESC="Current known Auction House price of the guaranteed crafted quantity before the Auction House cut. If no current price is available, MarketLens falls back to market value or historical price data.",
    INFO_BASE_LABEL="Base profit", INFO_BASE_DESC="Sale revenue after the 5% Auction House cut minus material cost. Random bonus effects are not included here.",
    INFO_EXPECTED_LABEL="Expected profit", INFO_EXPECTED_DESC="Also includes your own observed multicrafts and returned materials from previous crafts.",
    INFO_MARGIN_LABEL="Margin", INFO_MARGIN_DESC="Profit as a percentage. With your own craft history, MarketLens shows the range from base to expected profit.",
    INFO_SECTION_CONC="Concentration",
    INFO_CONC_COMPARE_LABEL="Without / With Concentration", INFO_CONC_COMPARE_DESC="Shows the same craft once without and once with Concentration, so you can see whether Concentration makes it profitable.",
    INFO_CONC_DELTA_LABEL="Value added", INFO_CONC_DELTA_DESC="The additional expected profit created only by spending Concentration.",
    INFO_CONC_USAGE_LABEL="Avg. consumption", INFO_CONC_USAGE_DESC="Expected Concentration spent over many crafts. Ingenuity is treated as a proc chance - a refund is not guaranteed.",
    INFO_CONC_VALUE_LABEL="Avg. value / pt.", INFO_CONC_VALUE_DESC="Additional profit per expected Concentration point spent. Shown only when Concentration adds value and the concentrated craft is profitable.",
    INFO_SECTION_PROCESS="Processing",
    INFO_PROCESS_BUY_LABEL="Craft vs. buy", INFO_PROCESS_BUY_DESC="Compares your crafting cost with what the average resulting materials would cost to buy directly. No Auction House cut - especially useful for your own materials.",
    INFO_PROCESS_SALE_LABEL="Profit from AH sale", INFO_PROCESS_SALE_DESC="Shows what remains after selling the average resulting materials and subtracting the 5% Auction House cut.",
    INFO_SECTION_STATS="Your statistics",
    INFO_OWN_STATS_LABEL="Your craft statistics", INFO_OWN_STATS_DESC="Collected only for this recipe. It shows your actually observed procs, returned materials and their average value.",
}

local panel, panelTitle, infoButton, scrollFrame, scrollChild, recipeText, messageText, values, sampleTitle, sampleText, resetStatsButton, materialsInfoButton, wrapMeasureText
local panelBackground, panelTopBorder, panelBottomBorder
local profitSeparator, concentrationSeparator
local euiSkin, euiLooksHooked
values = {}
local currentRecipeID, currentOutputItemID, lastCraftRecipeID, lastCraftOutputItemID
local currentIsProcessing, lastCraftIsProcessing
local pendingProcessingResults = {}
local lastProcessingBagSnapshot
local lastCraftSequence = 0
local currentCraftQuality, currentCraftingDataID, currentSkillLineAbilityID, currentEnchantTargetItemID, lastCraftQuality, lastCraftingDataID, lastCraftSkillLineAbilityID, lastCraftEnchantTargetItemID
local currentMaterialBreakdown, currentConcentrationDetail
local lastTransaction
local tick=0
local pendingResetRecipeID
local Evaluate

local FALLBACK_THEME = {
    panel = { 0.055, 0.050, 0.045, 0.97 },
    panelBorder = { 0.78, 0.62, 0.14, 0.72 },
    panelBorderSubtle = { 1.00, 1.00, 1.00, 0.10 },
}

local function GetTheme()
    local api = _G.MarketLensAPI
    if type(api) == "table" and type(api.GetUITheme) == "function" then
        local theme = api.GetUITheme("professions")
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
        and api.IsEllesmereSkinActive("professions") == true
end

local function ApplyCraftingHeaderLayout()
    if not panel or not panelTitle then return end
    panelTitle:ClearAllPoints()
    local nativeTitle = panel.TitleContainer and panel.TitleContainer.TitleText or nil
    if IsEllesmereSkinEnabled() then
        if nativeTitle then nativeTitle:SetText("") end
        panelTitle:Show()
        panelTitle:SetPoint("TOP", panel, "TOP", 0, -7)
        panelTitle:SetWidth(250)
        panelTitle:SetJustifyH("CENTER")
    else
        if nativeTitle then
            nativeTitle:SetText(L.TITLE)
            panelTitle:Hide()
        else
            panelTitle:Show()
            panelTitle:SetPoint("TOP", panel, "TOP", 0, -6)
            panelTitle:SetWidth(250)
            panelTitle:SetJustifyH("CENTER")
        end
    end
end

local function SetLastTooltipLineFont(fontObject)
    if not fontObject or not GameTooltip or type(GameTooltip.NumLines) ~= "function" then return end
    local line = _G["GameTooltipTextLeft" .. tostring(GameTooltip:NumLines())]
    if line and type(line.SetFontObject) == "function" then line:SetFontObject(fontObject) end
end

local function ShowCraftingInfoTooltip(self)
    if not GameTooltip then return end

    local ownerCenter = self and self:GetCenter()
    local screenCenter = UIParent and UIParent:GetWidth() / 2 or 0
    local anchor = ownerCenter and ownerCenter > screenCenter and "ANCHOR_LEFT" or "ANCHOR_RIGHT"

    GameTooltip:SetOwner(self, anchor)
    GameTooltip:ClearLines()
    if type(GameTooltip.SetMinimumWidth) == "function" then GameTooltip:SetMinimumWidth(410) end

    local function AddTitle(text)
        GameTooltip:AddLine(text or "", 1, 0.82, 0)
        SetLastTooltipLineFont(GameFontNormalLarge)
    end

    local function AddSubtitle(text)
        GameTooltip:AddLine(text or "", 0.72, 0.72, 0.72, true)
        SetLastTooltipLineFont(GameFontHighlightSmall)
    end

    local function AddSection(text)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(text or "", 1, 0.82, 0)
        SetLastTooltipLineFont(GameFontNormal)
    end

    local function AddEntry(label, description)
        GameTooltip:AddLine(label or "", 1, 1, 1)
        SetLastTooltipLineFont(GameFontNormalSmall)
        GameTooltip:AddLine(description or "", 0.76, 0.76, 0.76, true)
        SetLastTooltipLineFont(GameFontHighlightSmall)
    end

    AddTitle(L.INFO_TITLE)
    AddSubtitle(L.INFO_SUBTITLE)

    AddSection(L.INFO_SECTION_PROFIT)
    AddEntry(L.INFO_MATERIALS_LABEL, L.INFO_MATERIALS_DESC)
    AddEntry(L.INFO_MISSING_LABEL, L.INFO_MISSING_DESC)
    AddEntry(L.INFO_OUTPUT_LABEL, L.INFO_OUTPUT_DESC)
    AddEntry(L.INFO_BASE_LABEL, L.INFO_BASE_DESC)
    AddEntry(L.INFO_EXPECTED_LABEL, L.INFO_EXPECTED_DESC)
    AddEntry(L.INFO_MARGIN_LABEL, L.INFO_MARGIN_DESC)

    AddSection(L.INFO_SECTION_CONC)
    AddEntry(L.INFO_CONC_COMPARE_LABEL, L.INFO_CONC_COMPARE_DESC)
    AddEntry(L.INFO_CONC_DELTA_LABEL, L.INFO_CONC_DELTA_DESC)
    AddEntry(L.INFO_CONC_USAGE_LABEL, L.INFO_CONC_USAGE_DESC)
    AddEntry(L.INFO_CONC_VALUE_LABEL, L.INFO_CONC_VALUE_DESC)

    AddSection(L.INFO_SECTION_PROCESS)
    AddEntry(L.INFO_PROCESS_BUY_LABEL, L.INFO_PROCESS_BUY_DESC)
    AddEntry(L.INFO_PROCESS_SALE_LABEL, L.INFO_PROCESS_SALE_DESC)

    AddSection(L.INFO_SECTION_STATS)
    AddEntry(L.INFO_OWN_STATS_LABEL, L.INFO_OWN_STATS_DESC)

    GameTooltip:Show()
end

local function HideCraftingInfoTooltip()
    if GameTooltip then GameTooltip:Hide() end
end

local function FormatMoneyValue(value)
    local api = _G.MarketLensAPI
    if type(api) == "table" and type(api.FormatMoney) == "function" then return api.FormatMoney(value) end
    return tostring(value or "-")
end

local function ShowMaterialBreakdownTooltip(self)
    if type(currentMaterialBreakdown) ~= "table" or #currentMaterialBreakdown == 0 then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L.MATERIAL_BREAKDOWN, 1, 0.82, 0)
    GameTooltip:AddLine(" ")
    local total = 0
    for _, entry in ipairs(currentMaterialBreakdown) do
        local source = entry.source == "vendor" and L.SOURCE_VENDOR or (entry.source == "bound" and L.SOURCE_BOUND or L.SOURCE_AH)
        if entry.source == "vendor" and type(entry.vendorInfo) == "table" and entry.vendorInfo.vendorName and entry.vendorInfo.vendorName ~= "" then
            source = source .. " (" .. tostring(entry.vendorInfo.vendorName) .. ")"
        end
        local displayName = entry.name or ("Item " .. tostring(entry.itemID or "?"))
        if tonumber(entry.quality) and tonumber(entry.quality) > 0 then
            displayName = string.format("%s (Q%d)", displayName, tonumber(entry.quality))
        end
        local line = string.format("%d× %s", entry.quantity or 0, displayName)
        local unit = entry.unitPrice and FormatMoneyValue(entry.unitPrice) or "-"
        local subtotal = entry.total and FormatMoneyValue(entry.total) or "-"
        GameTooltip:AddDoubleLine(line, subtotal, 1, 1, 1, 1, 1, 1)
        GameTooltip:AddLine(string.format("  %s: %s", source, unit), 0.65, 0.65, 0.65)
        total = total + (tonumber(entry.total) or 0)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine(L.TOTAL, FormatMoneyValue(total), 1, 0.82, 0, 1, 1, 1)
    if currentConcentrationDetail and currentConcentrationDetail.vendorHint then
        GameTooltip:AddLine(currentConcentrationDetail.vendorHint, 0.55, 0.75, 1)
    end
    GameTooltip:Show()
end

local function ClampScrollValue(value, low, high)
    value = tonumber(value) or 0
    if value < low then return low end
    if value > high then return high end
    return value
end

local function ApplyCraftingScrollTheme()
    if not scrollFrame or not scrollFrame._mlScrollTrack or not scrollFrame._mlScrollThumbTexture then return end
    local theme = GetTheme()
    local accent = theme and theme.panelBorder or nil
    scrollFrame._mlScrollTrack:SetColorTexture(1, 1, 1, 0.08)
    if type(accent) == "table" then
        scrollFrame._mlScrollThumbTexture:SetColorTexture(accent[1] or .62, accent[2] or .62, accent[3] or .62, 0.78)
    else
        scrollFrame._mlScrollThumbTexture:SetColorTexture(.62, .62, .62, .72)
    end
end

local function UpdateCraftingScrollBar()
    if not scrollFrame or not scrollFrame._mlScrollTrack or not scrollFrame._mlScrollThumb then return end
    local viewportHeight = math.max(1, tonumber(scrollFrame:GetHeight()) or 1)
    local contentHeight = math.max(1, tonumber(scrollFrame._mlContentHeight) or 1)
    local maxScroll = math.max(0, contentHeight - viewportHeight)
    local needsScroll = maxScroll > 0.5
    scrollFrame._mlMaxScroll = maxScroll
    scrollFrame._mlScrollTrack:SetShown(needsScroll)
    scrollFrame._mlScrollThumb:SetShown(needsScroll)

    if not needsScroll then
        if math.abs(tonumber(scrollFrame:GetVerticalScroll()) or 0) > 0.01 then scrollFrame:SetVerticalScroll(0) end
        return
    end

    local trackHeight = math.max(1, viewportHeight - 4)
    local thumbHeight = math.max(24, math.min(trackHeight, trackHeight * viewportHeight / contentHeight))
    local current = ClampScrollValue(scrollFrame:GetVerticalScroll(), 0, maxScroll)
    if math.abs((tonumber(scrollFrame:GetVerticalScroll()) or 0) - current) > 0.01 then scrollFrame:SetVerticalScroll(current) end
    local travel = math.max(0, trackHeight - thumbHeight)
    local offset = maxScroll > 0 and (travel * current / maxScroll) or 0
    scrollFrame._mlScrollThumb:SetHeight(thumbHeight)
    scrollFrame._mlScrollThumb:ClearAllPoints()
    scrollFrame._mlScrollThumb:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", -3, -2 - offset)
end

local function UpdateCraftingScrollLayout()
    if not scrollFrame or not scrollChild then return end
    local viewportHeight = math.max(1, tonumber(scrollFrame:GetHeight()) or 1)
    local contentHeight = 1
    local childTop = scrollChild.GetTop and scrollChild:GetTop() or nil
    local bottom = sampleText and sampleText.GetBottom and sampleText:GetBottom() or nil
    if childTop and bottom then
        contentHeight = math.max(viewportHeight, childTop - bottom + 18)
    else
        local sampleHeight = sampleText and sampleText.GetHeight and (sampleText:GetHeight() or 0) or 0
        contentHeight = math.max(viewportHeight, 590 + sampleHeight)
    end
    scrollChild:SetHeight(contentHeight)
    scrollFrame._mlContentHeight = contentHeight
    local viewportWidth = tonumber(scrollFrame:GetWidth()) or 0
    local needsScroll = contentHeight > viewportHeight + 0.5
    if viewportWidth > 0 then scrollChild:SetWidth(math.max(1, viewportWidth - (needsScroll and 10 or 2))) end
    UpdateCraftingScrollBar()
end

local function CreateCraftingScrollFrame(parent)
    local frame = CreateFrame("ScrollFrame", "MarketLensCraftingScrollFrame", parent)
    if type(frame.SetClipsChildren) == "function" then frame:SetClipsChildren(true) end
    frame:EnableMouse(true)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = tonumber(self._mlMaxScroll) or 0
        if maxScroll <= 0 then return end
        local current = tonumber(self:GetVerticalScroll()) or 0
        self:SetVerticalScroll(ClampScrollValue(current - (tonumber(delta) or 0) * 42, 0, maxScroll))
        UpdateCraftingScrollBar()
    end)
    frame:SetScript("OnVerticalScroll", function() UpdateCraftingScrollBar() end)
    frame:SetScript("OnSizeChanged", function()
        if C_Timer and C_Timer.After then C_Timer.After(0, UpdateCraftingScrollLayout) end
    end)

    local track = frame:CreateTexture(nil, "ARTWORK")
    track:SetWidth(1)
    track:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -2)
    track:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 2)
    frame._mlScrollTrack = track

    local thumb = CreateFrame("Button", nil, frame)
    thumb:SetWidth(3)
    thumb:SetHeight(24)
    thumb:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -2)
    local thumbTexture = thumb:CreateTexture(nil, "ARTWORK")
    thumbTexture:SetAllPoints()
    frame._mlScrollThumb = thumb
    frame._mlScrollThumbTexture = thumbTexture

    local function StopDragging(self)
        self._mlDragging = false
        self:SetScript("OnUpdate", nil)
    end
    thumb:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local owner = self:GetParent()
        if not owner or (tonumber(owner._mlMaxScroll) or 0) <= 0 then return end
        local _, cursorY = GetCursorPosition()
        local scale = owner:GetEffectiveScale(); if not scale or scale <= 0 then scale = 1 end
        self._mlDragging = true
        self._mlDragStartY = cursorY / scale
        self._mlDragStartScroll = tonumber(owner:GetVerticalScroll()) or 0
        self:SetScript("OnUpdate", function(buttonSelf)
            if not buttonSelf._mlDragging or not IsMouseButtonDown("LeftButton") then StopDragging(buttonSelf); return end
            local _, currentCursorY = GetCursorPosition()
            local ownerScale = owner:GetEffectiveScale(); if not ownerScale or ownerScale <= 0 then ownerScale = 1 end
            currentCursorY = currentCursorY / ownerScale
            local trackHeight = math.max(1, (tonumber(owner:GetHeight()) or 1) - 4)
            local travel = math.max(1, trackHeight - (tonumber(buttonSelf:GetHeight()) or 24))
            local maxScroll = tonumber(owner._mlMaxScroll) or 0
            local deltaY = (buttonSelf._mlDragStartY or currentCursorY) - currentCursorY
            owner:SetVerticalScroll(ClampScrollValue((buttonSelf._mlDragStartScroll or 0) + deltaY * maxScroll / travel, 0, maxScroll))
            UpdateCraftingScrollBar()
        end)
    end)
    thumb:SetScript("OnMouseUp", StopDragging)
    thumb:SetScript("OnHide", StopDragging)
    frame._mlScrollTrack:Hide(); frame._mlScrollThumb:Hide()
    return frame
end

local function ApplyPanelTheme()
    if not panel or not panelBackground then return end
    local theme = GetTheme()
    local nativeEUI = IsEllesmereSkinEnabled()
    SetTextureColor(panelBackground, theme.panel or FALLBACK_THEME.panel)
    SetTextureColor(panelTopBorder, theme.panelBorder or FALLBACK_THEME.panelBorder)
    SetTextureColor(panelBottomBorder, theme.panelBorderSubtle or FALLBACK_THEME.panelBorderSubtle)
    SetTextureColor(profitSeparator, theme.panelBorderSubtle or FALLBACK_THEME.panelBorderSubtle)
    SetTextureColor(concentrationSeparator, theme.panelBorderSubtle or FALLBACK_THEME.panelBorderSubtle)
    ApplyCraftingScrollTheme()

    local useNativePanelChrome = panel._marketLensBlizzardPanelTemplate == true
    panelBackground:SetShown(not useNativePanelChrome and not nativeEUI)
    panelTopBorder:SetShown(not useNativePanelChrome and not nativeEUI)
    panelBottomBorder:SetShown(not useNativePanelChrome and not nativeEUI)
end

local function ApplyEllesmereSkin(S)
    if S then euiSkin = S end
    if not IsEllesmereSkinEnabled() then
        ApplyPanelTheme()
        return
    end

    if panel and type(euiSkin.Shell) == "function" then euiSkin.Shell(panel) end
    if infoButton and panel then
        infoButton:SetFrameLevel(panel:GetFrameLevel()+25)
        infoButton:EnableMouse(true)
    end
    ApplyCraftingHeaderLayout()
    if type(euiSkin.Font) == "function" then
        if panelTitle then euiSkin.Font(panelTitle) end
        if recipeText then euiSkin.Font(recipeText) end
        if messageText then euiSkin.Font(messageText) end
        if sampleTitle then euiSkin.Font(sampleTitle) end
        if sampleText then euiSkin.Font(sampleText) end
        for _, row in pairs(values or {}) do
            if row.label then euiSkin.Font(row.label) end
            if row.value then euiSkin.Font(row.value) end
        end
    end
    if not euiLooksHooked and type(euiSkin.OnLooksChanged) == "function" then
        euiLooksHooked = true
        euiSkin.OnLooksChanged(function() ApplyCraftingHeaderLayout(); ApplyPanelTheme() end)
    end
    ApplyPanelTheme()
end


local function EnsureDB()
    MarketLensCraftingDB=type(MarketLensCraftingDB)=="table" and MarketLensCraftingDB or {}
    MarketLensCraftingDB.version=3
    MarketLensCraftingDB.recipes=type(MarketLensCraftingDB.recipes)=="table" and MarketLensCraftingDB.recipes or {}
    MarketLensCraftingDB.enchantResults=type(MarketLensCraftingDB.enchantResults)=="table" and MarketLensCraftingDB.enchantResults or {}
end
local function API() return _G.MarketLensAPI end
local function Money(v) local a=API(); return a and a.FormatMoney and a.FormatMoney(v) or tostring(v or "-") end
local function GetMarketData(itemID,link)
    local a=API(); if not a or type(a.GetItemData)~="function" then return nil end
    return a.GetItemData(link,itemID)
end
-- Crafted outputs use Smart Market as the stable sell-value reference. This
-- avoids treating one unusually cheap listing as the expected value of every
-- crafted result while still following genuine market moves on deep markets.
local function Price(itemID,link)
    local d=GetMarketData(itemID,link); if not d then return nil end
    local a=API()
    local p = a and type(a.GetMarketValue)=="function" and select(1, a.GetMarketValue(d, "smart")) or nil
    p=tonumber(p) or tonumber(d.smartMarket) or tonumber(d.marketValue) or tonumber(d.minBuyout)
    return p,d
end
-- Inputs model what it costs to acquire the reagent now, so current buyout comes
-- first. Vendor cost is still allowed to beat the Auction House.
local function CostPrice(itemID,link)
    local marketData = GetMarketData(itemID,link)
    local a=API()
    local currentReference = marketData and a and type(a.GetMarketValue)=="function" and select(1, a.GetMarketValue(marketData, "current")) or nil
    local marketPrice = marketData and (tonumber(marketData.minBuyout) or tonumber(currentReference) or tonumber(marketData.currentMarket) or tonumber(marketData.marketValue)) or nil
    local vendorPrice = a and type(a.GetVendorPurchasePrice)=="function" and tonumber(a.GetVendorPurchasePrice(itemID)) or nil
    local vendorInfo = a and type(a.GetVendorPurchaseInfo)=="function" and a.GetVendorPurchaseInfo(itemID) or nil
    if vendorPrice and vendorPrice > 0 and (not marketPrice or vendorPrice < marketPrice) then
        return vendorPrice, "vendor", marketPrice, vendorInfo
    end
    if marketPrice and marketPrice > 0 then
        return marketPrice, "market", marketPrice, vendorInfo
    end
    if vendorPrice and vendorPrice > 0 then
        return vendorPrice, "vendor", nil, vendorInfo
    end
    return nil, nil, marketPrice, vendorInfo
end

local GetQualityItemID, ParseItemIDFromLink

local function GetItemBindType(itemID)
    if not itemID then return nil end
    local getter = C_Item and C_Item.GetItemInfo
    if type(getter) ~= "function" then return nil end
    local info = { getter(itemID) }
    local bindType = tonumber(info[14])
    if not info[1] and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
    return bindType
end

local function IsNonMarketBoundItem(itemID)
    local bindType = GetItemBindType(itemID)
    if bindType == nil then return false end
    local itemBind = Enum and Enum.ItemBind or nil
    local blocked = {
        [itemBind and itemBind.OnAcquire or 1] = true,
        [itemBind and itemBind.Quest or 4] = true,
        [itemBind and itemBind.ToWoWAccount or 7] = true,
        [itemBind and itemBind.ToBnetAccount or 8] = true,
        [itemBind and itemBind.ToBnetAccountUntilEquipped or 9] = true,
    }
    return blocked[bindType] == true
end

local function IsBindOnPickupItem(itemID)
    local bindType = GetItemBindType(itemID)
    if bindType == nil then return false end
    local itemBind = Enum and Enum.ItemBind or nil
    return bindType == (itemBind and itemBind.OnAcquire or 1)
end

local function NormalizeTooltipBindingText(text)
    text = tostring(text or "")
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return text:lower()
end

local function TooltipDataIsBindOnPickup(data)
    if type(data) ~= "table" or type(data.lines) ~= "table" then return false end
    local bindingTypes = Enum and Enum.TooltipDataItemBinding or nil
    local bindOnPickup = bindingTypes and bindingTypes.BindOnPickup or 6
    local soulbound = bindingTypes and bindingTypes.Soulbound or 3

    local localizedPickup = NormalizeTooltipBindingText(_G.ITEM_BIND_ON_PICKUP)
    local localizedSoulbound = NormalizeTooltipBindingText(_G.ITEM_SOULBOUND)

    for _, line in ipairs(data.lines) do
        if type(line) == "table" then
            -- Retail exposes bonding on ItemBinding lines, but do not depend on
            -- the line type here. Some recipe-result tooltips have historically
            -- returned the bonding field on a dynamically generated line.
            local bonding = tonumber(line.bonding)
            if bonding == tonumber(bindOnPickup) or bonding == tonumber(soulbound) then
                return true
            end

            -- Last-resort locale-safe fallback: Blizzard's own binding strings.
            local left = NormalizeTooltipBindingText(line.leftText)
            local right = NormalizeTooltipBindingText(line.rightText)
            if localizedPickup ~= "" and (left:find(localizedPickup, 1, true) or right:find(localizedPickup, 1, true)) then
                return true
            end
            if localizedSoulbound ~= "" and (left:find(localizedSoulbound, 1, true) or right:find(localizedSoulbound, 1, true)) then
                return true
            end
        end
    end
    return false
end

local function IsRecipeOutputBindOnPickup(recipeID, optionalReagents, operationReagents, allocationGUID, operation, outputItemID, schematic, recipeInfo)
    local candidateIDs, seen = {}, {}
    local function AddCandidate(itemID)
        itemID = tonumber(itemID)
        if itemID and itemID > 0 and not seen[itemID] then
            seen[itemID] = true
            candidateIDs[#candidateIDs + 1] = itemID
        end
    end

    AddCandidate(outputItemID)
    AddCandidate(GetQualityItemID(recipeID, operation, recipeInfo))
    AddCandidate(schematic and schematic.outputItemID)

    -- GetRecipeItemLink is the most reliable public API for ordinary item crafts:
    -- it returns the result item link even when the schematic/quality APIs do not
    -- expose a concrete outputItemID yet. This is especially important for
    -- profession gear such as Bindungen des Märtyrers.
    local recipeResultLink
    if recipeID and C_TradeSkillUI and type(C_TradeSkillUI.GetRecipeItemLink) == "function" then
        local ok, link = pcall(C_TradeSkillUI.GetRecipeItemLink, recipeID)
        if ok and type(link) == "string" and link ~= "" then
            recipeResultLink = link
            AddCandidate(ParseItemIDFromLink(link))
            if C_TooltipInfo and type(C_TooltipInfo.GetHyperlink) == "function" then
                local tok, tdata = pcall(C_TooltipInfo.GetHyperlink, link)
                if tok and TooltipDataIsBindOnPickup(tdata) then return true end
            end
        end
    end

    -- Check every concrete output candidate through both ItemInfo and tooltip data.
    for _, itemID in ipairs(candidateIDs) do
        if IsBindOnPickupItem(itemID) then return true end
        if C_TooltipInfo and type(C_TooltipInfo.GetItemByID) == "function" then
            local ok, data = pcall(C_TooltipInfo.GetItemByID, itemID)
            if ok and TooltipDataIsBindOnPickup(data) then return true end
        end
    end

    -- Ask Blizzard for the concrete recipe result. The profession UI normally uses
    -- optional reagents, but querying the full operation allocation as a fallback
    -- catches item crafts whose quality/output depends on allocated reagents.
    if recipeID and C_TooltipInfo and type(C_TooltipInfo.GetRecipeResultItem) == "function" then
        local qualityID = operation and (operation.guaranteedCraftingQualityID or operation.craftingQualityID) or nil
        local reagentSets = { optionalReagents, operationReagents }
        for _, reagentInfos in ipairs(reagentSets) do
            if type(reagentInfos) == "table" then
                local ok, data = pcall(C_TooltipInfo.GetRecipeResultItem, recipeID, reagentInfos, allocationGUID, nil, qualityID)
                if ok and type(data) == "table" then
                    if TooltipDataIsBindOnPickup(data) then return true end
                    AddCandidate(data.id)
                    if type(data.hyperlink) == "string" then AddCandidate(ParseItemIDFromLink(data.hyperlink)) end
                end
            end
        end
    end

    -- Re-check IDs discovered from recipe-result tooltip data.
    for _, itemID in ipairs(candidateIDs) do
        if IsBindOnPickupItem(itemID) then return true end
        if C_TooltipInfo and type(C_TooltipInfo.GetItemByID) == "function" then
            local ok, data = pcall(C_TooltipInfo.GetItemByID, itemID)
            if ok and TooltipDataIsBindOnPickup(data) then return true end
        end
    end

    -- Some crafted-item links carry the full generated result information while
    -- GetItemByID only sees the base item. Query the exact result hyperlink as a
    -- final binding check.
    if recipeResultLink and C_TooltipInfo and type(C_TooltipInfo.GetHyperlink) == "function" then
        local ok, data = pcall(C_TooltipInfo.GetHyperlink, recipeResultLink)
        if ok and TooltipDataIsBindOnPickup(data) then return true end
    end

    return false
end
local function GetTransaction()
    local page=ProfessionsFrame and ProfessionsFrame.CraftingPage
    if not page then return nil end

    -- Retail 12.x exposes the active transaction through the schematic form.
    -- Prefer the public mixin method and keep the field lookup as a fallback.
    local form=page.SchematicForm
    if form and type(form.GetTransaction)=="function" then
        local ok,transaction=pcall(form.GetTransaction,form)
        if ok and transaction then return transaction end
    end

    local candidates={form,page.RecipeForm,page.CraftingForm,page}
    for _,c in ipairs(candidates) do
        if c and c.transaction and type(c.transaction.GetRecipeID)=="function" then return c.transaction end
    end
    return nil
end
local function Call(obj,method,...)
    if not obj or type(obj[method])~="function" then return nil end
    local ok,a,b,c=pcall(obj[method],obj,...); if ok then return a,b,c end
    return nil
end
local function IsTracked(recipeID)
    if not C_TradeSkillUI or not C_TradeSkillUI.GetRecipesTracked then return false end
    local ok,list=pcall(C_TradeSkillUI.GetRecipesTracked,false); if not ok or type(list)~="table" then return false end
    for _,id in ipairs(list) do if tonumber(id)==tonumber(recipeID) then return true end end
    return false
end
local function SetLine(key,label,value,color)
    local row=values[key]; if not row then return end
    row.label:SetText(label); row.value:SetText(value or "-")
    if color then row.value:SetTextColor(color[1],color[2],color[3]) else row.value:SetTextColor(1,1,1) end
end
local function Margin(profit,revenue)
    if not revenue or revenue<=0 then return nil end
    return (profit/revenue)*100
end
local function ProfitColor(value)
    if value == nil then return nil end
    return value >= 0 and {0.35,0.9,0.45} or {1,0.35,0.35}
end
local function FormatMarginRange(baseMargin, expectedMargin)
    if baseMargin == nil and expectedMargin == nil then return nil, nil end
    if expectedMargin == nil then
        return string.format("%+.1f%%", baseMargin), ProfitColor(baseMargin)
    end
    if baseMargin == nil then
        return string.format("%+.1f%%", expectedMargin), ProfitColor(expectedMargin)
    end
    local low = math.min(baseMargin, expectedMargin)
    local high = math.max(baseMargin, expectedMargin)
    -- A spaced range separator keeps two negative values readable, e.g.
    -- "-86.5 – -80.1%" instead of the visually ambiguous "-86.5–-80.1%".
    local text = string.format("%+.1f – %+.1f%%", low, high)
    local color
    if low >= 0 then color = {0.35,0.9,0.45}
    elseif high < 0 then color = {1,0.35,0.35}
    else color = {1,0.82,0.15} end
    return text, color
end
local function FindBonus(operation,kind)
    if type(operation)~="table" or type(operation.bonusStats)~="table" then return nil end
    local tokens
    if kind=="multicraft" then tokens={"multicraft","mehrfach"}
    elseif kind=="ingenuity" then tokens={"ingenuity","genial"}
    else tokens={"resourcefulness","resource","einfalls"} end
    for _,s in ipairs(operation.bonusStats) do
        local n=tostring(s.bonusStatName or ""):lower()
        for _,token in ipairs(tokens) do if n:find(token,1,true) then return s end end
    end
    return nil
end
local function FormatBonus(s)
    if not s then return nil end
    local pct=tonumber(s.ratingPct) or 0
    local bonus=tonumber(s.bonusRatingPct) or 0
    if bonus~=0 then return string.format("%s %.1f%% (+%.1f%%)",s.bonusStatName or "",pct,bonus) end
    return string.format("%s %.1f%%",s.bonusStatName or "",pct)
end
local function GetIngenuityExpectation(operation)
    if type(operation) ~= "table" then return 0, 0 end
    local stat = FindBonus(operation, "ingenuity")
    local chance = stat and (tonumber(stat.ratingPct) or 0) / 100 or 0
    chance = math.max(0, math.min(1, chance))
    local refund = math.max(0, tonumber(operation.ingenuityRefund) or 0)
    return chance, refund
end
local function ReagentItemID(info)
    if type(info)~="table" then return nil end
    -- CraftingReagentInfo changed in 12.0.0 from itemID to
    -- reagent={ itemID=... }. Keep the legacy path for compatibility.
    return tonumber(info.itemID or (type(info.reagent)=="table" and info.reagent.itemID) or (type(info.item)=="table" and info.item.itemID))
end
local function GetReagentQuality(itemID)
    if not itemID or not C_TradeSkillUI or type(C_TradeSkillUI.GetItemReagentQualityByItemInfo) ~= "function" then return nil end
    local ok, quality = pcall(C_TradeSkillUI.GetItemReagentQualityByItemInfo, itemID)
    quality = ok and tonumber(quality) or nil
    return quality and quality > 0 and quality or nil
end

-- Processing recipes can award several item results (including specialization
-- bonus materials). The crafted-result event is still collected, but the bag
-- delta is used as the authoritative output list when available so every actual
-- item received by this craft is learned. This only runs around an explicit
-- profession craft; there is no continuous inventory scanning.
local function SnapshotBagItemCounts()
    local out = {}
    if not C_Container or type(C_Container.GetContainerNumSlots) ~= "function" or type(C_Container.GetContainerItemInfo) ~= "function" then return out end

    local bags, seen = {0}, {[0] = true}
    local normalBags = tonumber(NUM_BAG_SLOTS) or 4
    for bag = 1, normalBags do
        if not seen[bag] then bags[#bags + 1] = bag; seen[bag] = true end
    end
    local reagentBag = Enum and Enum.BagIndex and tonumber(Enum.BagIndex.ReagentBag) or 5
    if reagentBag and reagentBag >= 0 and not seen[reagentBag] then bags[#bags + 1] = reagentBag end

    for _, bag in ipairs(bags) do
        local slots = tonumber(C_Container.GetContainerNumSlots(bag)) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local itemID = info and tonumber(info.itemID) or nil
            local quantity = info and (tonumber(info.stackCount) or 0) or 0
            if itemID and itemID > 0 and quantity > 0 then
                out[itemID] = (out[itemID] or 0) + quantity
            end
        end
    end
    return out
end

local function PositiveBagDelta(before, after, ignored)
    local out = {}
    if type(after) ~= "table" then return out end
    before = type(before) == "table" and before or {}
    ignored = type(ignored) == "table" and ignored or {}
    for itemID, afterCount in pairs(after) do
        itemID = tonumber(itemID)
        local delta = (tonumber(afterCount) or 0) - (tonumber(before[itemID]) or 0)
        if itemID and itemID > 0 and delta > 0 and not ignored[itemID] then out[itemID] = delta end
    end
    return out
end
local function IsModifyingRequiredSlot(slot)
    if type(slot) ~= "table" then return false end

    -- Midnight contains recipe ingredients that are technically Modifying
    -- reagent slots but are still mandatory and rendered by Blizzard in the
    -- normal Reagents section. Blizzard's own professions UI uses this helper
    -- to distinguish them from genuinely optional modifying slots.
    if ProfessionsUtil and type(ProfessionsUtil.IsReagentSlotModifyingRequired) == "function" then
        local ok, required = pcall(ProfessionsUtil.IsReagentSlotModifyingRequired, slot)
        if ok and required == true then return true end
    end

    -- Fallback for environments where ProfessionsUtil is not loaded yet.
    local reagentType = slot.reagentType
    local modifying = Enum and Enum.CraftingReagentType and reagentType == Enum.CraftingReagentType.Modifying
    local dataSlotType = slot.dataSlotType
    local normalReagentData = Enum and Enum.TradeskillSlotDataType and dataSlotType == Enum.TradeskillSlotDataType.Reagent
    return modifying and (slot.required == true or normalReagentData == true)
end

local function SlotIsRequired(slot)
    if type(slot) ~= "table" then return false end
    -- Retail recipe ingredients normally live in Basic slots. Some fixed
    -- ingredients are exposed as Automatic, and Midnight also uses mandatory
    -- Modifying slots. All of these are real recipe costs and must never vanish
    -- from the material calculation.
    local reagentType = slot.reagentType
    local basic = Enum and Enum.CraftingReagentType and reagentType == Enum.CraftingReagentType.Basic
    local automatic = Enum and Enum.CraftingReagentType and reagentType == Enum.CraftingReagentType.Automatic
    return basic or automatic or IsModifyingRequiredSlot(slot) or slot.required == true or (type(slot.slotInfo) == "table" and slot.slotInfo.required == true)
end

local function GetSlotQuantityRequired(slot, reagent)
    if type(slot) ~= "table" then return 0 end

    -- 12.0 introduced variableQuantities. Some fixed Basic slots report a
    -- generic/zero quantityRequired while the actual amount is attached to the
    -- concrete reagent in variableQuantities. Prefer the reagent-specific value
    -- when present so fixed ingredients (e.g. Lichtpartikel) cannot disappear
    -- from the cost breakdown.
    local reagentID = ReagentItemID(reagent)
    if reagentID and type(slot.variableQuantities) == "table" then
        for _, variable in ipairs(slot.variableQuantities) do
            if ReagentItemID(variable.reagent) == reagentID then
                local quantity = tonumber(variable.quantity)
                if quantity and quantity > 0 then return quantity end
            end
        end
    end

    if type(slot.GetQuantityRequired) == "function" and reagent then
        local ok, value = pcall(slot.GetQuantityRequired, slot, reagent)
        if ok and tonumber(value) and tonumber(value) > 0 then
            return math.max(0, tonumber(value) or 0)
        end
    end

    return math.max(0, tonumber(slot.quantityRequired) or 0)
end

local function GetDisplayedReagents(form)
    local result = {}
    if not form or type(form.GetSlots) ~= "function" then return result end
    local ok, slots = pcall(form.GetSlots, form)
    if not ok or type(slots) ~= "table" then return result end

    for _, uiSlot in ipairs(slots) do
        local reagent
        if uiSlot and uiSlot.Button and type(uiSlot.Button.GetReagent) == "function" then
            local rok, value = pcall(uiSlot.Button.GetReagent, uiSlot.Button)
            if rok then reagent = value end
        end
        if not reagent and uiSlot and type(uiSlot.GetReagent) == "function" then
            local rok, value = pcall(uiSlot.GetReagent, uiSlot)
            if rok then reagent = value end
        end
        local itemID = ReagentItemID(reagent)
        if itemID then result[itemID] = reagent end
    end
    return result
end

local function FindSelectedReagentForSlot(slot, displayed, allocatedForSlot)
    if type(slot) ~= "table" or type(slot.reagents) ~= "table" then return nil end

    -- A real transaction allocation is authoritative for quality reagents. The
    -- reagent shown on Blizzard's compact recipe button can be the generic/base
    -- reagent even while the transaction is using another quality rank.
    if type(allocatedForSlot) == "table" then
        for _, allocation in ipairs(allocatedForSlot) do
            if ReagentItemID(allocation) and (tonumber(allocation.quantity) or 0) > 0 then
                return allocation
            end
        end
    end

    -- The reagent icon Blizzard is actually displaying is still useful for
    -- fixed/basic slots before a transaction allocation exists.
    for _, reagent in ipairs(slot.reagents) do
        local itemID = ReagentItemID(reagent)
        if itemID and displayed[itemID] then return displayed[itemID] end
    end

    return slot.reagents[1]
end

local function NormalizeSlotAllocations(transaction, slotIndex)
    local result = {}
    if not transaction or type(transaction.GetAllocationsCopy) ~= "function" then return result end

    local ok, allocations = pcall(transaction.GetAllocationsCopy, transaction, slotIndex)
    if not ok or type(allocations) ~= "table" then return result end

    local function add(reagent, quantity)
        local itemID = ReagentItemID(reagent)
        quantity = tonumber(quantity) or 0
        if itemID and quantity > 0 then
            result[#result + 1] = {
                reagent = { itemID = itemID },
                itemID = itemID,
                quantity = quantity,
                _fromAllocation = true,
            }
        end
    end

    -- Current Retail normally returns an array of allocation records. Keep the
    -- map-style fallbacks because Blizzard has changed this transaction shape
    -- before and some profession helpers pass reagent=>quantity pairs around.
    for key, value in pairs(allocations) do
        if type(value) == "table" then
            local reagent = value.reagent or value
            local quantity = value.quantity or value.amount or value.allocatedQuantity
            if quantity then
                add(reagent, quantity)
            elseif type(key) == "table" then
                add(key, value.quantity or value.amount)
            end
        elseif type(value) == "number" and type(key) == "table" then
            add(key, value)
        end
    end

    return result
end

local function BuildCostReagents(transaction, recipeID, schematic, form)
    if type(schematic) ~= "table" then
        local ok, value = pcall(C_TradeSkillUI.GetRecipeSchematic, recipeID, false)
        if ok then schematic = value end
    end
    if type(schematic) ~= "table" then return {} end

    local displayed = GetDisplayedReagents(form)
    local out = {}

    -- Blizzard's operation reagent table contains the concrete item IDs used for
    -- quality reagents, but dataSlotIndex is not a safe 1:1 key back to the
    -- schematic slots. Matching only by dataSlotIndex can therefore charge one
    -- slot with another slot's reagent. Keep the operation entries flat and only
    -- accept an entry when its item ID actually belongs to the current schematic
    -- slot. This preserves the selected quality without ever dropping unrelated
    -- mandatory ingredients.
    local operationInfos = {}
    if transaction and type(transaction.CreateCraftingReagentInfoTbl) == "function" then
        local ok, infos = pcall(transaction.CreateCraftingReagentInfoTbl, transaction)
        if ok and type(infos) == "table" then
            for _, info in ipairs(infos) do
                local itemID = ReagentItemID(info)
                local quantity = tonumber(info.quantity) or 0
                if itemID and quantity > 0 then
                    operationInfos[#operationInfos + 1] = {
                        reagent = { itemID = itemID },
                        itemID = itemID,
                        dataSlotIndex = tonumber(info.dataSlotIndex),
                        quantity = quantity,
                        remaining = quantity,
                    }
                end
            end
        end
    end

    local function BuildCandidateSet(slot)
        local set = {}
        if type(slot.reagents) == "table" then
            for _, reagent in ipairs(slot.reagents) do
                local itemID = ReagentItemID(reagent)
                if itemID then set[itemID] = true end
            end
        end
        if type(slot.variableQuantities) == "table" then
            for _, variable in ipairs(slot.variableQuantities) do
                local itemID = ReagentItemID(variable.reagent or variable)
                if itemID then set[itemID] = true end
            end
        end
        return set
    end

    local function CollectOperationAllocations(candidateSet, dataSlotIndex, requiredQuantity)
        local result, total = {}, 0

        -- Prefer entries whose dataSlotIndex also matches, but only after the
        -- item-ID membership check. This uses the extra signal when it is correct
        -- without allowing it to cross-wire unrelated slots.
        local function collect(requireDataSlotMatch)
            for _, info in ipairs(operationInfos) do
                if info.remaining > 0 and candidateSet[info.itemID] then
                    local dataMatches = dataSlotIndex and info.dataSlotIndex == dataSlotIndex
                    if (not requireDataSlotMatch) or dataMatches then
                        local qty = info.remaining
                        if requiredQuantity and requiredQuantity > 0 then
                            qty = math.min(qty, math.max(0, requiredQuantity - total))
                        end
                        if qty > 0 then
                            result[#result + 1] = {
                                reagent = { itemID = info.itemID },
                                itemID = info.itemID,
                                quantity = qty,
                                _fromCraftingInfo = true,
                            }
                            info.remaining = info.remaining - qty
                            total = total + qty
                        end
                        if requiredQuantity and requiredQuantity > 0 and total >= requiredQuantity then
                            return true
                        end
                    end
                end
            end
            return false
        end

        if dataSlotIndex then collect(true) end
        if not requiredQuantity or requiredQuantity <= 0 or total < requiredQuantity then collect(false) end
        return result, total
    end

    for schematicIndex, slot in ipairs(schematic.reagentSlotSchematics or {}) do
        local slotIndex = tonumber(slot.slotIndex) or schematicIndex
        local dataSlotIndex = tonumber(slot.dataSlotIndex)
        local required = SlotIsRequired(slot)
        local modifyingRequired = IsModifyingRequiredSlot(slot)
        local candidateSet = BuildCandidateSet(slot)

        local modificationReagent
        if modifyingRequired and dataSlotIndex and transaction and type(transaction.GetModification) == "function" then
            local ok, modification = pcall(transaction.GetModification, transaction, dataSlotIndex)
            if ok and type(modification) == "table" then
                local candidate = modification.reagent or modification
                local candidateID = ReagentItemID(candidate)
                if candidateID and candidateSet[candidateID] then
                    modificationReagent = candidate
                end
            end
        end

        -- Work out the required amount from the schematic first. For slots with
        -- variable quantities this may depend on the selected reagent quality, so
        -- probe the concrete modification/displayed/candidate reagent in that order.
        local selectedForQuantity = modificationReagent
        if not selectedForQuantity and type(slot.reagents) == "table" then
            for _, reagent in ipairs(slot.reagents) do
                local itemID = ReagentItemID(reagent)
                if itemID and displayed[itemID] then
                    selectedForQuantity = displayed[itemID]
                    break
                end
            end
        end
        if not selectedForQuantity and type(slot.reagents) == "table" then
            selectedForQuantity = slot.reagents[1]
        end

        local requiredQuantity = 0
        if required then
            requiredQuantity = GetSlotQuantityRequired(slot, selectedForQuantity)
            if requiredQuantity <= 0 and type(slot.reagents) == "table" then
                for _, candidate in ipairs(slot.reagents) do
                    local quantity = GetSlotQuantityRequired(slot, candidate)
                    if quantity > 0 then
                        requiredQuantity = quantity
                        break
                    end
                end
            end
            if requiredQuantity <= 0 then requiredQuantity = tonumber(slot.quantityRequired) or 0 end
        end

        -- First choice for quality-sensitive slots: concrete operation infos whose
        -- item IDs belong to THIS slot. This is what keeps Q2/Q3 pricing accurate.
        local slotAllocations, allocatedQuantity = CollectOperationAllocations(candidateSet, dataSlotIndex, required and requiredQuantity or nil)

        -- If Blizzard did not include this fixed/basic slot in the operation table,
        -- use the transaction allocation – but only when that allocation also
        -- belongs to this slot. This prevents generic/stale allocations crossing
        -- into neighbouring required slots.
        if #slotAllocations == 0 then
            local normalized = NormalizeSlotAllocations(transaction, slotIndex)
            for _, allocation in ipairs(normalized) do
                local itemID = ReagentItemID(allocation)
                local qty = tonumber(allocation.quantity) or 0
                if itemID and candidateSet[itemID] and qty > 0 then
                    if required and requiredQuantity > 0 then
                        qty = math.min(qty, math.max(0, requiredQuantity - allocatedQuantity))
                    end
                    if qty > 0 then
                        slotAllocations[#slotAllocations + 1] = allocation
                        allocatedQuantity = allocatedQuantity + qty
                        allocation.quantity = qty
                    end
                end
            end
        end

        for _, allocation in ipairs(slotAllocations) do
            local itemID = ReagentItemID(allocation)
            local qty = tonumber(allocation.quantity) or 0
            if itemID and qty > 0 then
                out[#out + 1] = {
                    reagent = { itemID = itemID },
                    dataSlotIndex = dataSlotIndex,
                    slotIndex = slotIndex,
                    quantity = qty,
                    _required = required,
                    _fromAllocation = true,
                }
            end
        end

        if required then
            local remainder = math.max(0, requiredQuantity - allocatedQuantity)
            if remainder > 0 then
                -- Fixed mandatory slots often have no operation allocation at all.
                -- Fall back to the reagent Blizzard displays for this exact slot,
                -- then to the modification and finally to the first schematic
                -- candidate. The candidate-set guard above means this fallback can
                -- never steal a quality reagent from a different slot.
                local selected = modificationReagent
                if not selected and type(slot.reagents) == "table" then
                    for _, reagent in ipairs(slot.reagents) do
                        local itemID = ReagentItemID(reagent)
                        if itemID and displayed[itemID] then
                            selected = displayed[itemID]
                            break
                        end
                    end
                end
                if not selected and type(slot.reagents) == "table" then selected = slot.reagents[1] end
                local itemID = ReagentItemID(selected)
                if itemID then
                    out[#out + 1] = {
                        reagent = { itemID = itemID },
                        dataSlotIndex = dataSlotIndex,
                        slotIndex = slotIndex,
                        quantity = remainder,
                        _required = true,
                        _fromAllocation = false,
                    }
                end
            end
        end
        -- Optional/finishing slots are represented only by actual allocations.
    end

    return out
end

local function BuildRequiredReagentSet(schematic)
    local required = {}
    if type(schematic) ~= "table" then return required end
    for _, slot in ipairs(schematic.reagentSlotSchematics or {}) do
        if SlotIsRequired(slot) and type(slot.reagents) == "table" then
            for _, reagent in ipairs(slot.reagents) do
                local itemID = ReagentItemID(reagent)
                if itemID then required[itemID] = true end
            end
        end
    end
    return required
end

local function GetReturnedMarketValue(stat)
    if type(stat) ~= "table" then return 0, false end
    local total, pricedAny = tonumber(stat.legacyReturnedValue) or 0, false
    if type(stat.returnedItems) == "table" then
        for itemID, quantity in pairs(stat.returnedItems) do
            local price = CostPrice(tonumber(itemID))
            if price and (tonumber(quantity) or 0) > 0 then
                total = total + price * (tonumber(quantity) or 0)
                pricedAny = true
            end
        end
    end
    if pricedAny or (tonumber(stat.legacyReturnedValue) or 0) > 0 then return total, pricedAny end
    return tonumber(stat.returnedValue) or 0, false
end


local function GetProcessingOutputEntries(stat)
    if type(stat) ~= "table" or type(stat.processingOutputs) ~= "table" then return nil end
    local crafts = tonumber(stat.crafts) or 0
    if crafts <= 0 then return nil end
    local entries = {}
    for itemID, totalQuantity in pairs(stat.processingOutputs) do
        itemID = tonumber(itemID)
        totalQuantity = tonumber(totalQuantity) or 0
        if itemID and itemID > 0 and totalQuantity > 0 then
            local name = C_Item and type(C_Item.GetItemInfo) == "function" and C_Item.GetItemInfo(itemID) or nil
            if not name and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
            entries[#entries + 1] = {
                itemID = itemID,
                quantity = totalQuantity,
                averageQuantity = totalQuantity / crafts,
                name = name or ("Item " .. tostring(itemID)),
                quality = GetReagentQuality(itemID),
            }
        end
    end
    table.sort(entries, function(a,b)
        if a.averageQuantity ~= b.averageQuantity then return a.averageQuantity > b.averageQuantity end
        return tostring(a.name) < tostring(b.name)
    end)
    return #entries > 0 and entries or nil
end

-- Processing/salvage recipes are valued two ways:
-- 1) own use: what the observed outputs would cost to acquire now (no AH cut),
-- 2) sale: what the observed outputs are worth when sold, after the AH cut.
local function GetProcessingValues(stat, fallbackItemID, fallbackQuantity)
    local entries = GetProcessingOutputEntries(stat)
    if not entries and fallbackItemID and (tonumber(fallbackQuantity) or 0) > 0 then
        local name = C_Item and type(C_Item.GetItemInfo) == "function" and C_Item.GetItemInfo(fallbackItemID) or nil
        entries = {{ itemID = fallbackItemID, averageQuantity = tonumber(fallbackQuantity) or 1, name = name or ("Item " .. tostring(fallbackItemID)) }}
    end
    if not entries then return nil end

    local buyValue, saleGross = 0, 0
    local buyComplete, saleComplete = true, true
    for _, entry in ipairs(entries) do
        local qty = tonumber(entry.averageQuantity) or 0
        local buyPrice = CostPrice(entry.itemID)
        local salePrice = Price(entry.itemID)
        if buyPrice and qty > 0 then buyValue = buyValue + buyPrice * qty else buyComplete = false end
        if salePrice and qty > 0 then saleGross = saleGross + salePrice * qty else saleComplete = false end
    end
    return {
        entries = entries,
        buyValue = buyComplete and buyValue or nil,
        saleGross = saleComplete and saleGross or nil,
        buyComplete = buyComplete,
        saleComplete = saleComplete,
    }
end

local function GetOperationForConcentrationState(recipeID, reagents, allocationGUID, recraftOrderID, applyConcentration)
    if recraftOrderID and C_TradeSkillUI and type(C_TradeSkillUI.GetCraftingOperationInfoForOrder) == "function" then
        local ok, info = pcall(C_TradeSkillUI.GetCraftingOperationInfoForOrder, recipeID, reagents, recraftOrderID, applyConcentration == true)
        if ok then return info end
    elseif C_TradeSkillUI and type(C_TradeSkillUI.GetCraftingOperationInfo) == "function" then
        local ok, info = pcall(C_TradeSkillUI.GetCraftingOperationInfo, recipeID, reagents, allocationGUID, applyConcentration == true)
        if ok then return info end
    end
    return nil
end

ParseItemIDFromLink = function(link)
    if type(link) ~= "string" then return nil end
    return tonumber(link:match("item:(%d+)"))
end

GetQualityItemID = function(recipeID, operation, recipeInfo)
    if not operation then return nil end
    local quality = tonumber(operation.craftingQuality or operation.quality)
    if not quality or quality <= 0 then return nil end
    local ids = recipeInfo and recipeInfo.qualityItemIDs or nil
    if type(ids) ~= "table" and C_TradeSkillUI and type(C_TradeSkillUI.GetRecipeQualityItemIDs) == "function" then
        local ok, result = pcall(C_TradeSkillUI.GetRecipeQualityItemIDs, recipeID)
        if ok then ids = result end
    end
    if type(ids) == "table" then return tonumber(ids[quality]) end
    return nil
end


local ENCHANTING_VELLUM_ITEM_ID = 38682

local function IsEnchantRecipe(recipeInfo, schematic)
    if recipeInfo and recipeInfo.isEnchantingRecipe == true then return true end
    return schematic and Enum and Enum.TradeskillRecipeType and schematic.recipeType == Enum.TradeskillRecipeType.Enchant
end

local function IsProcessingRecipe(recipeInfo, schematic)
    if recipeInfo and recipeInfo.isSalvageRecipe == true then return true end
    return schematic and Enum and Enum.TradeskillRecipeType and schematic.recipeType == Enum.TradeskillRecipeType.Salvage
end

local function GetEnchantTargetItemID(transaction, allocationGUID)
    if transaction and type(transaction.GetEnchantAllocation) == "function" then
        local ok, item = pcall(transaction.GetEnchantAllocation, transaction)
        if ok and item then
            if type(item.GetItemID) == "function" then
                local iok, itemID = pcall(item.GetItemID, item)
                if iok and tonumber(itemID) then return tonumber(itemID) end
            end
            if type(item.GetItemGUID) == "function" and C_Item and type(C_Item.GetItemIDByGUID) == "function" then
                local gok, guid = pcall(item.GetItemGUID, item)
                if gok and guid then
                    local iok, itemID = pcall(C_Item.GetItemIDByGUID, guid)
                    if iok and tonumber(itemID) then return tonumber(itemID) end
                end
            end
        end
    end
    if allocationGUID and C_Item and type(C_Item.GetItemIDByGUID) == "function" then
        local ok, itemID = pcall(C_Item.GetItemIDByGUID, allocationGUID)
        if ok and tonumber(itemID) then return tonumber(itemID) end
    end
    return nil
end

local function GetMappedEnchantResult(recipeInfo, operation)
    local craftingDataID = tonumber(operation and operation.craftingDataID)
    local abilityID = tonumber(recipeInfo and recipeInfo.skillLineAbilityID)
    local quality = tonumber(operation and (operation.craftingQuality or operation.quality))
    if not quality then return nil end

    EnsureDB()

    -- Midnight enchant result tables are keyed by CraftingDataID (the value
    -- Blizzard exposes on CraftingOperationInfo and in the spell's
    -- "Enchant Item Crafting Data" effect), not by SkillLineAbilityID.
    -- Keep the old ability lookup as a migration fallback for builds that may
    -- already have learned entries stored under the previous key.
    if craftingDataID then
        local learned = MarketLensCraftingDB.enchantResults["craftingData:" .. tostring(craftingDataID)]
            or MarketLensCraftingDB.enchantResults[tostring(craftingDataID)]
        local learnedID = type(learned) == "table" and tonumber(learned[tostring(quality)] or learned[quality]) or nil
        if learnedID then return learnedID end

        if type(ns.GetEnchantResultItemID) == "function" then
            local mapped = tonumber(ns.GetEnchantResultItemID(craftingDataID, quality))
            if mapped then return mapped end
        end
    end

    if abilityID then
        local legacy = MarketLensCraftingDB.enchantResults[tostring(abilityID)]
        local legacyID = type(legacy) == "table" and tonumber(legacy[tostring(quality)] or legacy[quality]) or nil
        if legacyID then return legacyID end
    end
    return nil
end

local function ResolveOutputForOperation(recipeID, optionalReagents, allocationGUID, recraftOrderID, operation, schematic, recipeInfo, targetItemID)
    local output
    local qualityID = operation and (operation.guaranteedCraftingQualityID or operation.craftingQualityID) or nil

    -- Enchants do not have the enchant scroll as their normal schematic output.
    -- When the selected target is Enchanting Vellum, resolve the quality-specific
    -- sellable scroll explicitly. A real equipped-item target is not an AH output.
    if IsEnchantRecipe(recipeInfo, schematic) then
        if targetItemID and targetItemID ~= ENCHANTING_VELLUM_ITEM_ID then
            return nil, nil, nil
        end
        if targetItemID == ENCHANTING_VELLUM_ITEM_ID then
            local mappedItemID = GetMappedEnchantResult(recipeInfo, operation)
            if mappedItemID then
                local _, mappedLink = C_Item.GetItemInfo(mappedItemID)
                if not mappedLink and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(mappedItemID) end
                local mappedPrice, mappedData = Price(mappedItemID, mappedLink)
                return mappedPrice, { itemID=mappedItemID, hyperlink=mappedLink }, mappedItemID, mappedLink, mappedData
            end
        end
    end

    -- Blizzard's own profession UI passes only optional/modifying reagents to
    -- GetRecipeOutputItemData(). Passing the full material list can make
    -- enchanting targets and quality-specific outputs resolve incorrectly.
    if C_TradeSkillUI and type(C_TradeSkillUI.GetRecipeOutputItemData) == "function" then
        local ok, result = pcall(C_TradeSkillUI.GetRecipeOutputItemData, recipeID, optionalReagents, allocationGUID, qualityID, recraftOrderID)
        if ok then output = result end
    end

    local itemID = GetQualityItemID(recipeID, operation, recipeInfo)
    if not itemID then itemID = output and tonumber(output.itemID) or nil end

    -- TooltipInfo uses the same result-item resolver as Blizzard tooltips and
    -- also exposes the resulting item id/hyperlink. This is especially useful
    -- for enchanting recipes whose spell itself is not the sellable vellum
    -- result. Keep this before the generic recipe-link fallback.
    local tooltipResultLink
    if (not itemID or not (output and output.hyperlink)) and C_TooltipInfo and type(C_TooltipInfo.GetRecipeResultItem) == "function" then
        local ok, data = pcall(C_TooltipInfo.GetRecipeResultItem, recipeID, optionalReagents, allocationGUID, nil, qualityID)
        if ok and type(data) == "table" then
            itemID = itemID or tonumber(data.id)
            tooltipResultLink = type(data.hyperlink) == "string" and data.hyperlink or nil
            if not itemID and tooltipResultLink then itemID = ParseItemIDFromLink(tooltipResultLink) end
        end
    end

    -- Enchanting recipes with an optional vellum target can have no direct
    -- schematic output item. GetRecipeItemLink() is the final public fallback
    -- for the actual recipe result when Blizzard exposes one.
    local recipeItemLink
    if not itemID and C_TradeSkillUI and type(C_TradeSkillUI.GetRecipeItemLink) == "function" then
        local ok, link = pcall(C_TradeSkillUI.GetRecipeItemLink, recipeID)
        if ok and type(link) == "string" then
            recipeItemLink = link
            itemID = ParseItemIDFromLink(link)
        end
    end

    if not itemID and schematic then itemID = tonumber(schematic.outputItemID) end
    if not itemID then return nil, output, nil end

    local link = output and output.hyperlink or tooltipResultLink or recipeItemLink
    if link and ParseItemIDFromLink(link) ~= itemID then link = nil end
    if not link then
        local _, resolvedLink = C_Item.GetItemInfo(itemID)
        link = resolvedLink
    end

    local price, priceData = Price(itemID, link)
    return price, output, itemID, link, priceData
end

local function GetOutputPriceForOperation(recipeID, optionalReagents, allocationGUID, recraftOrderID, operation, schematic, recipeInfo, targetItemID)
    if not operation then return nil end
    return ResolveOutputForOperation(recipeID, optionalReagents, allocationGUID, recraftOrderID, operation, schematic, recipeInfo, targetItemID)
end

local function CalculateProfitsForOutput(outputPrice, materialCost, qMin, qMax, cut, stat)
    if not outputPrice then return nil, nil, nil, nil end
    local netUnit = outputPrice * (1 - cut)
    local baseRevenue = netUnit * qMin
    local baseProfit = baseRevenue - materialCost
    local expectedProfit, expectedRevenue
    if type(stat) == "table" and (tonumber(stat.crafts) or 0) > 0 then
        local crafts = tonumber(stat.crafts) or 0
        local avgQty = (tonumber(stat.totalQuantity) or 0) / crafts
        if avgQty <= 0 then avgQty = (qMin + qMax) / 2 end
        local returnedValue = GetReturnedMarketValue(stat)
        local avgReturned = (tonumber(returnedValue) or 0) / crafts
        expectedRevenue = netUnit * avgQty
        expectedProfit = expectedRevenue + avgReturned - materialCost
    end
    return baseProfit, expectedProfit, baseRevenue, expectedRevenue
end

local function GetReturnedItemEntries(stat)
    if type(stat) ~= "table" or type(stat.returnedItems) ~= "table" then return nil end
    local entries = {}
    for itemID, quantity in pairs(stat.returnedItems) do
        itemID = tonumber(itemID)
        quantity = tonumber(quantity) or 0
        if itemID and quantity > 0 then
            local name = C_Item and type(C_Item.GetItemInfo) == "function" and C_Item.GetItemInfo(itemID) or nil
            if not name and C_Item and C_Item.RequestLoadItemDataByID then
                C_Item.RequestLoadItemDataByID(itemID)
            end
            entries[#entries + 1] = { itemID = itemID, quantity = quantity, name = name or ("Item " .. tostring(itemID)) }
        end
    end
    table.sort(entries, function(a, b)
        if a.quantity ~= b.quantity then return a.quantity > b.quantity end
        return tostring(a.name) < tostring(b.name)
    end)
    return #entries > 0 and entries or nil
end

local function AppendIndentedCommaList(lines, parts)
    if type(parts) ~= "table" or #parts == 0 then return end

    local indent = "  "
    local maxWidth = sampleText and sampleText.GetWidth and sampleText:GetWidth() or 0
    if not maxWidth or maxWidth <= 0 then
        maxWidth = panel and panel.GetWidth and ((panel:GetWidth() or 338) - 32) or 306
    end

    local function TextWidth(text)
        if wrapMeasureText and wrapMeasureText.SetText then
            wrapMeasureText:SetText(text or "")
            if wrapMeasureText.GetUnboundedStringWidth then
                return wrapMeasureText:GetUnboundedStringWidth() or 0
            elseif wrapMeasureText.GetStringWidth then
                return wrapMeasureText:GetStringWidth() or 0
            end
        end
        -- Conservative fallback for clients where measuring is unavailable.
        return #(text or "") * 5.5
    end

    local current = nil
    for _, part in ipairs(parts) do
        if not current then
            current = part
        else
            local candidate = current .. ", " .. part
            if TextWidth(indent .. candidate) <= maxWidth then
                current = candidate
            else
                lines[#lines + 1] = indent .. current .. ","
                current = part
            end
        end
    end
    if current then lines[#lines + 1] = indent .. current end
end

local function BuildObservedStatsText(stat, operation)
    if type(stat) ~= "table" or (tonumber(stat.crafts) or 0) <= 0 then
        return currentIsProcessing and L.PROCESS_COLLECT or L.COLLECT
    end
    local crafts = tonumber(stat.crafts) or 0
    local lines = {}

    local processingEntries = GetProcessingOutputEntries(stat)
    if processingEntries then
        lines[#lines + 1] = "|cffffd100" .. L.PROCESSING .. "|r"
        for index, entry in ipairs(processingEntries) do
            if index > 3 then
                lines[#lines + 1] = string.format(L.MORE_OUTPUTS, #processingEntries - 3)
                break
            end
            local outputName = entry.name
            if tonumber(entry.quality) and tonumber(entry.quality) > 0 then
                outputName = string.format("%s (%s)", outputName, string.format(L.PROCESS_QUALITY, tonumber(entry.quality)))
            end
            lines[#lines + 1] = string.format(L.PROCESS_OUTPUT_AVG, entry.averageQuantity or 0, outputName)
        end
    end

    local resourceProcCount = tonumber(stat.resourcefulnessProcs) or 0
    local totalReturnedQuantity = tonumber(stat.totalReturnedQuantity) or 0
    local returnedValue = GetReturnedMarketValue(stat)
    local hasResourceStat = FindBonus(operation, "resource") ~= nil or resourceProcCount > 0 or totalReturnedQuantity > 0 or returnedValue > 0
    if hasResourceStat then
        if #lines > 0 then lines[#lines + 1] = "" end
        lines[#lines + 1] = "|cffffd100" .. L.RESOURCE .. "|r"
        lines[#lines + 1] = string.format(L.PROC_RATE, resourceProcCount, crafts, crafts > 0 and (resourceProcCount / crafts * 100) or 0)
        local returnedItems = GetReturnedItemEntries(stat)
        if returnedItems then
            lines[#lines + 1] = L.RETURN_ITEMS .. ":"
            local returnedParts = {}
            for _, entry in ipairs(returnedItems) do
                local displayName = entry.name
                local quality = GetReagentQuality(entry.itemID)
                if quality then
                    displayName = string.format("%s (Q%d)", displayName, quality)
                end
                returnedParts[#returnedParts + 1] = string.format("%s× %s", tostring(entry.quantity), displayName)
            end
            -- Keep the complete list compact, but wrap it ourselves into indented
            -- comma-separated lines. This creates a proper hanging indent instead of
            -- letting the FontString continue wrapped text at the panel's left edge.
            AppendIndentedCommaList(lines, returnedParts)
        end
        if returnedValue > 0 then
            lines[#lines + 1] = string.format(L.RETURN_AVG, Money(crafts > 0 and returnedValue / crafts or 0))
        end
    end

    local multicraftProcs = tonumber(stat.multicraftProcs) or 0
    local hasMulticraftStat = FindBonus(operation, "multicraft") ~= nil or multicraftProcs > 0
    if hasMulticraftStat then
        if #lines > 0 then lines[#lines + 1] = "" end
        lines[#lines + 1] = "|cffffd100" .. L.MULTICRAFT .. "|r"
        local rateLine = string.format(L.PROC_RATE, multicraftProcs, crafts, crafts > 0 and (multicraftProcs / crafts * 100) or 0)
        if multicraftProcs > 0 and (tonumber(stat.totalMulticraftExtra) or 0) > 0 then
            rateLine = rateLine .. string.format(" · Ø +%.2f", (tonumber(stat.totalMulticraftExtra) or 0) / multicraftProcs)
        end
        lines[#lines + 1] = rateLine
    end

    local concentrationCrafts = tonumber(stat.concentrationCrafts) or 0
    local ingenuityProcs = tonumber(stat.ingenuityProcs) or 0
    if concentrationCrafts > 0 or FindBonus(operation, "ingenuity") then
        if #lines > 0 then lines[#lines + 1] = "" end
        lines[#lines + 1] = "|cffffd100" .. L.INGENUITY .. "|r"
        if concentrationCrafts > 0 then
            lines[#lines + 1] = string.format(L.PROC_RATE, ingenuityProcs, concentrationCrafts, ingenuityProcs / concentrationCrafts * 100)
            local refund = tonumber(stat.totalIngenuityRefund) or 0
            if ingenuityProcs > 0 and refund > 0 then
                lines[#lines + 1] = string.format("Ø %.1f Pkt. / Proc", refund / ingenuityProcs)
            end
        end
    end

    return table.concat(lines, "\n")
end

local function ApplyValueLayout(showMessage)
    -- Coordinates are relative to the scrolling content, whose viewport begins
    -- directly below the fixed MarketLens Crafting header.
    local startY = showMessage and -74 or -56
    local positions = {
        materials = startY,
        missing = startY - 28,
        output = startY - 56,
        base = startY - 100,
        expected = startY - 128,
        margin = startY - 156,
        concentrationWithout = startY - 204,
        concentrationWith = startY - 232,
        concentrationDelta = startY - 260,
        concentrationUsage = startY - 288,
        concentration = startY - 316,
    }
    for key, y in pairs(positions) do
        local row = values[key]
        if row then
            row.label:ClearAllPoints(); row.label:SetPoint("TOPLEFT", 16, y)
            row.value:ClearAllPoints(); row.value:SetPoint("TOPRIGHT", -16, y)
        end
    end

    if profitSeparator then
        profitSeparator:ClearAllPoints()
        profitSeparator:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 16, startY - 82)
        profitSeparator:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", -16, startY - 82)
    end
    if concentrationSeparator then
        concentrationSeparator:ClearAllPoints()
        concentrationSeparator:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 16, startY - 184)
        concentrationSeparator:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", -16, startY - 184)
    end

    if sampleTitle and sampleText then
        local shift = showMessage and 18 or 0
        sampleTitle:ClearAllPoints(); sampleTitle:SetPoint("TOPLEFT", 16, -400 - shift)
        sampleText:ClearAllPoints(); sampleText:SetPoint("TOPLEFT", sampleTitle, "BOTTOMLEFT", 0, -10); sampleText:SetPoint("RIGHT", -16, 0)
    end
end

local RESET_POPUP_KEY = "MARKETLENS_CRAFTING_RESET_STATS"
StaticPopupDialogs[RESET_POPUP_KEY] = {
    text = L.RESET_STATS_CONFIRM,
    button1 = L.RESET,
    button2 = CANCEL,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
    OnAccept = function()
        local recipeID = tonumber(pendingResetRecipeID)
        pendingResetRecipeID = nil
        if not recipeID then return end
        EnsureDB()
        MarketLensCraftingDB.recipes[tostring(recipeID)] = nil
        if C_Timer and C_Timer.After then C_Timer.After(0, Evaluate) end
    end,
    OnCancel = function() pendingResetRecipeID = nil end,
}

Evaluate = function()
    if not panel or not panel:IsShown() then return end
    local transaction=GetTransaction(); lastTransaction=transaction
    local recipeID=transaction and tonumber(Call(transaction,"GetRecipeID")) or nil
    currentRecipeID=recipeID
    if not recipeID then
        currentIsProcessing=false
        recipeText:SetText(""); messageText:SetText(L.EMPTY); messageText:Show(); ApplyValueLayout(true); for _,r in pairs(values) do r.label:SetText(""); r.value:SetText("") end; sampleText:SetText(""); currentMaterialBreakdown=nil; currentConcentrationDetail=nil; if materialsInfoButton then materialsInfoButton:Hide() end; if sampleTitle then sampleTitle:SetText(L.OWN_STATS) end; if resetStatsButton then resetStatsButton:Hide() end; UpdateCraftingScrollLayout(); return
    end

    local recipeInfo=C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(recipeID) or nil
    recipeText:SetText((recipeInfo and recipeInfo.name) or ("Recipe "..recipeID)); messageText:Hide()

    local schematic=Call(transaction,"GetRecipeSchematic")
    if type(schematic)~="table" then local ok,v=pcall(C_TradeSkillUI.GetRecipeSchematic,recipeID,false); if ok then schematic=v end end
    currentIsProcessing=IsProcessingRecipe(recipeInfo,schematic)

    -- Keep operation allocations and material-cost reagents separate. Blizzard's
    -- operation API expects the transaction allocation table; the cost list is
    -- intentionally more complete because it also contains fixed ingredients.
    local form=ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.SchematicForm
    local operationReagents=Call(transaction,"CreateCraftingReagentInfoTbl")
    if type(operationReagents)~="table" then operationReagents={} end
    local reagents=BuildCostReagents(transaction,recipeID,schematic,form)
    local optionalReagents=Call(transaction,"CreateOptionalCraftingReagentInfoTbl")
    if type(optionalReagents)~="table" then optionalReagents={} end
    local recraftItemGUID,recraftOrderID=Call(transaction,"GetRecraftAllocation")
    local allocationGUID=Call(transaction,"GetAllocationItemGUID") or recraftItemGUID
    local isEnchantRecipe=IsEnchantRecipe(recipeInfo,schematic)
    local enchantTargetItemID=isEnchantRecipe and GetEnchantTargetItemID(transaction,allocationGUID) or nil
    -- For profitability, an enchant with no explicit target is modeled as a
    -- sellable vellum craft. Selecting a real gear target intentionally disables
    -- the AH-result valuation because no tradeable scroll is produced.
    local pricingEnchantTargetItemID=isEnchantRecipe and (enchantTargetItemID or ENCHANTING_VELLUM_ITEM_ID) or nil
    currentEnchantTargetItemID=enchantTargetItemID
    local applyConcentration=Call(transaction,"IsApplyingConcentration") == true
    local operation

    -- Use Blizzard's own operation calculation when available. It handles
    -- crafting orders and concentration validation exactly like the UI.
    operation=Call(form,"GetRecipeOperationInfo")
    if not operation then
        if recraftOrderID and C_TradeSkillUI.GetCraftingOperationInfoForOrder then
            local ok,v=pcall(C_TradeSkillUI.GetCraftingOperationInfoForOrder,recipeID,operationReagents,recraftOrderID,applyConcentration)
            if ok then operation=v end
        elseif C_TradeSkillUI.GetCraftingOperationInfo then
            local ok,v=pcall(C_TradeSkillUI.GetCraftingOperationInfo,recipeID,operationReagents,allocationGUID,applyConcentration)
            if ok then operation=v end
        end
    end
    currentCraftQuality=operation and tonumber(operation.craftingQuality or operation.quality) or nil
    currentCraftingDataID=operation and tonumber(operation.craftingDataID) or nil
    currentSkillLineAbilityID=tonumber(recipeInfo and recipeInfo.skillLineAbilityID)
    -- Aggregate allocations by item before applying ownership. A recipe can
    -- contain the same reagent in multiple slots, and subtracting inventory per
    -- slot would otherwise count the same owned stack more than once.
    local requirements, requirementOrder={}, {}
    for _,r in ipairs(reagents) do
        local itemID=ReagentItemID(r); local qty=tonumber(r.quantity) or 0
        if itemID and qty>0 then
            if requirements[itemID] == nil then requirementOrder[#requirementOrder+1] = itemID end
            requirements[itemID]=(requirements[itemID] or 0)+qty
        end
    end
    -- Vellum is an enchant target rather than a reagent slot, but it is consumed
    -- to create the sellable enchant scroll and therefore belongs in craft cost.
    if pricingEnchantTargetItemID == ENCHANTING_VELLUM_ITEM_ID then
        if requirements[ENCHANTING_VELLUM_ITEM_ID] == nil then requirementOrder[#requirementOrder+1] = ENCHANTING_VELLUM_ITEM_ID end
        requirements[ENCHANTING_VELLUM_ITEM_ID]=(requirements[ENCHANTING_VELLUM_ITEM_ID] or 0)+1
    end

    local requiredReagents = BuildRequiredReagentSet(schematic)
    if pricingEnchantTargetItemID == ENCHANTING_VELLUM_ITEM_ID then requiredReagents[ENCHANTING_VELLUM_ITEM_ID]=true end
    local materialCost,missingCost,pricedCount,requiredUnpricedCount,optionalUnpricedCount,nonMarketUnpricedCount=0,0,0,0,0,0
    local materialBreakdown = {}
    for _,itemID in ipairs(requirementOrder) do
        local qty=requirements[itemID]
        local itemName, itemLink = C_Item.GetItemInfo(itemID)
        if not itemName and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
        local p, source, marketPrice, vendorInfo = CostPrice(itemID, itemLink)
        local reagentQuality = GetReagentQuality(itemID)
        if p then
            pricedCount=pricedCount+1
            local subtotal = p*qty
            materialCost=materialCost+subtotal
            local owned=C_Item and C_Item.GetItemCount and C_Item.GetItemCount(itemID,true,false,true,true) or 0
            local missing=math.max(0,qty-(tonumber(owned) or 0)); missingCost=missingCost+p*missing
            materialBreakdown[#materialBreakdown+1]={
                itemID=itemID,
                name=itemName or ("Item "..tostring(itemID)),
                quality=reagentQuality,
                quantity=qty,
                unitPrice=p,
                total=subtotal,
                source=source,
                marketPrice=marketPrice,
                vendorInfo=vendorInfo,
            }
        elseif requiredReagents[itemID] and IsNonMarketBoundItem(itemID) then
            -- Soulbound/Warbound required reagents cannot have a normal AH price.
            -- Treat their monetary purchase value as zero rather than making the
            -- entire recipe unpriceable, but make the omission explicit.
            nonMarketUnpricedCount=nonMarketUnpricedCount+1
            pricedCount=pricedCount+1
            materialBreakdown[#materialBreakdown+1]={
                itemID=itemID, name=itemName or ("Item "..tostring(itemID)), quality=reagentQuality, quantity=qty,
                unitPrice=0, total=0, source="bound",
            }
        elseif requiredReagents[itemID] then
            requiredUnpricedCount=requiredUnpricedCount+1
        else
            -- Optional/finishing reagents are not necessarily auctionable. They
            -- must not suppress the entire recipe profit calculation when no
            -- MarketLens price exists. If a price is available above, it is still
            -- fully included in material/missing cost as usual.
            optionalUnpricedCount=optionalUnpricedCount+1
        end
    end
    currentMaterialBreakdown=materialBreakdown

    local outputPrice, output, outputItemID, outputLink, outputData = ResolveOutputForOperation(recipeID,optionalReagents,allocationGUID,recraftOrderID,operation,schematic,recipeInfo,pricingEnchantTargetItemID)
    currentOutputItemID=outputItemID
    local qMin=math.max(1,tonumber(schematic and schematic.quantityMin) or 1)
    local qMax=math.max(qMin,tonumber(schematic and schematic.quantityMax) or qMin)
    local cut=API() and API().GetAuctionCutRate and API().GetAuctionCutRate() or 0.05
    local netUnit=outputPrice and outputPrice*(1-cut) or nil
    local completePricing=requiredUnpricedCount==0 and pricedCount>0 and outputPrice~=nil
    local guaranteedRevenue=completePricing and netUnit and netUnit*qMin or nil
    local baseProfit=guaranteedRevenue and guaranteedRevenue-materialCost or nil
    local baseMargin=baseProfit and Margin(baseProfit,guaranteedRevenue) or nil

    EnsureDB(); local stat=MarketLensCraftingDB.recipes[tostring(recipeID)]
    if currentIsProcessing and type(stat)=="table" and tonumber(stat.processingStatsVersion)~=2 then stat=nil end
    local expectedProfit,expectedMargin
    if not currentIsProcessing and completePricing and stat and (tonumber(stat.crafts) or 0)>0 and netUnit then
        local crafts=stat.crafts
        local avgQty=(tonumber(stat.totalQuantity) or 0)/crafts
        if avgQty<=0 then avgQty=(qMin+qMax)/2 end
        local observedReturnedValue=GetReturnedMarketValue(stat)
        local avgReturned=(tonumber(observedReturnedValue) or 0)/crafts
        local expectedRevenue=netUnit*avgQty
        expectedProfit=expectedRevenue+avgReturned-materialCost
        expectedMargin=Margin(expectedProfit,expectedRevenue)
    end

    -- Salvage/processing recipes are intentionally learned from real craft result
    -- events. This avoids pretending that a random/multi-output recipe has one
    -- deterministic result. Once a sample exists we can answer both questions:
    -- is it cheaper to process for own use, and is processing for AH sale profitable?
    local processingValues, processingSelfProfit, processingSaleProfit, processingSaleRevenue, processingSaleMargin
    if currentIsProcessing then
        processingValues=GetProcessingValues(stat)
        local crafts=stat and (tonumber(stat.crafts) or 0) or 0
        local returnedValue=stat and GetReturnedMarketValue(stat) or 0
        local avgReturned=crafts>0 and (tonumber(returnedValue) or 0)/crafts or 0
        if requiredUnpricedCount==0 and pricedCount>0 and processingValues then
            if processingValues.buyValue then
                processingSelfProfit=processingValues.buyValue+avgReturned-materialCost
            end
            if processingValues.saleGross then
                processingSaleRevenue=processingValues.saleGross*(1-cut)
                processingSaleProfit=processingSaleRevenue+avgReturned-materialCost
                processingSaleMargin=Margin(processingSaleProfit,processingSaleRevenue)
            end
        end
    end

    -- Concentration value is a long-run expected value. Ingenuity remains a proc:
    -- the refund is never subtracted as if it happened on every craft. Instead we
    -- divide the extra profit by the expected concentration consumed over many
    -- crafts: cost - procChance * refundOnProc.
    local concentrationValue, concentrationDelta, concentrationProfitWithout, concentrationProfitWith, concentrationCost, expectedConcentrationCost
    local operationWithout, operationWith
    local concentrationDetail = {}
    if not currentIsProcessing then
        operationWithout = GetOperationForConcentrationState(recipeID,operationReagents,allocationGUID,recraftOrderID,false)
        operationWith = GetOperationForConcentrationState(recipeID,operationReagents,allocationGUID,recraftOrderID,true)
    end
    if operationWithout and operationWith then
        concentrationCost = tonumber(operationWith.concentrationCost) or 0
        local ingenuityChance, ingenuityRefund = GetIngenuityExpectation(operationWith)
        expectedConcentrationCost = math.max(0, concentrationCost - ingenuityChance * ingenuityRefund)
        concentrationDetail.ingenuityChance = ingenuityChance
        concentrationDetail.ingenuityRefund = ingenuityRefund
        concentrationDetail.expectedCost = expectedConcentrationCost

        local priceWithout, _, itemIDWithout, linkWithout, dataWithout = GetOutputPriceForOperation(recipeID,optionalReagents,allocationGUID,recraftOrderID,operationWithout,schematic,recipeInfo,pricingEnchantTargetItemID)
        local priceWith, _, itemIDWith, linkWith, dataWith = GetOutputPriceForOperation(recipeID,optionalReagents,allocationGUID,recraftOrderID,operationWith,schematic,recipeInfo,pricingEnchantTargetItemID)
        local qualityWithout = tonumber(operationWithout.craftingQuality or operationWithout.quality)
        local qualityWith = tonumber(operationWith.craftingQuality or operationWith.quality)
        local qualityIDWithout = tonumber(operationWithout.guaranteedCraftingQualityID or operationWithout.craftingQualityID)
        local qualityIDWith = tonumber(operationWith.guaranteedCraftingQualityID or operationWith.craftingQualityID)
        concentrationDetail.qualityWithout = qualityWithout
        concentrationDetail.qualityWith = qualityWith
        concentrationDetail.qualityIDWithout = qualityIDWithout
        concentrationDetail.qualityIDWith = qualityIDWith
        concentrationDetail.itemIDWithout = itemIDWithout
        concentrationDetail.itemIDWith = itemIDWith
        concentrationDetail.linkWithout = linkWithout
        concentrationDetail.linkWith = linkWith
        concentrationDetail.priceWithout = priceWithout
        concentrationDetail.priceWith = priceWith

        local resolutionWithout = dataWithout and (dataWithout.currentResolution or dataWithout.resolutionMode)
        local resolutionWith = dataWith and (dataWith.currentResolution or dataWith.resolutionMode)
        local exactWithout = resolutionWithout == "exact"
        local exactWith = resolutionWith == "exact"
        local qualityChanges = false
        if qualityIDWithout and qualityIDWith then
            qualityChanges = qualityIDWithout ~= qualityIDWith
        elseif qualityWithout and qualityWith then
            qualityChanges = qualityWithout ~= qualityWith
        end
        local distinguishable = (itemIDWithout and itemIDWith and itemIDWithout ~= itemIDWith) or exactWithout or exactWith or not qualityChanges

        if priceWithout and priceWith and concentrationCost>0 and expectedConcentrationCost>0 and requiredUnpricedCount==0 and distinguishable then
            local baseWithout,expectedWithout=CalculateProfitsForOutput(priceWithout,materialCost,qMin,qMax,cut,stat)
            local baseWith,expectedWith=CalculateProfitsForOutput(priceWith,materialCost,qMin,qMax,cut,stat)
            local profitWithout=expectedWithout or baseWithout
            local profitWith=expectedWith or baseWith
            if profitWithout and profitWith then
                concentrationProfitWithout=profitWithout
                concentrationProfitWith=profitWith
                concentrationDelta=profitWith-profitWithout
                -- Gold per Concentration point is a decision metric for profitable
                -- crafts. A positive uplift that still leaves the craft at a loss
                -- must not look like a good Concentration use.
                if concentrationDelta>0 and profitWith>0 then
                    concentrationValue=concentrationDelta/expectedConcentrationCost
                end
            end
        end
    end
    concentrationDetail.delta=concentrationDelta
    concentrationDetail.profitWithout=concentrationProfitWithout
    concentrationDetail.profitWith=concentrationProfitWith
    concentrationDetail.cost=concentrationCost
    concentrationDetail.value=concentrationValue
    currentConcentrationDetail=concentrationDetail

    local showMessage = false
    local outputIsSoulbound = not currentIsProcessing and IsRecipeOutputBindOnPickup(recipeID, optionalReagents, operationReagents, allocationGUID, operation, outputItemID, schematic, recipeInfo)
    if currentIsProcessing then
        if not processingValues then
            messageText:SetText("|cffffd100" .. L.PROCESS_COLLECT .. "|r")
            messageText:Show()
            showMessage = true
        elseif requiredUnpricedCount>0 or pricedCount<=0 or (not processingValues.buyValue and not processingValues.saleGross) then
            messageText:SetText(L.NODATA)
            messageText:Show()
            showMessage = true
        elseif nonMarketUnpricedCount > 0 or optionalUnpricedCount > 0 then
            local notes = {}
            if nonMarketUnpricedCount > 0 then notes[#notes+1] = L.NONMARKET_UNPRICED end
            if optionalUnpricedCount > 0 then notes[#notes+1] = L.OPTIONAL_UNPRICED end
            messageText:SetText(table.concat(notes, " "))
            messageText:Show()
            showMessage = true
        else
            messageText:Hide()
        end
    elseif outputIsSoulbound then
        messageText:SetText("|cffffd100" .. L.OUTPUT_SOULBOUND .. "|r")
        messageText:Show()
        showMessage = true
    elseif not completePricing then
        messageText:SetText(L.NODATA)
        messageText:Show()
        showMessage = true
    elseif nonMarketUnpricedCount > 0 or optionalUnpricedCount > 0 then
        local notes = {}
        if nonMarketUnpricedCount > 0 then notes[#notes+1] = L.NONMARKET_UNPRICED end
        if optionalUnpricedCount > 0 then notes[#notes+1] = L.OPTIONAL_UNPRICED end
        messageText:SetText(table.concat(notes, " "))
        messageText:Show()
        showMessage = true
    else
        messageText:Hide()
    end

    ApplyValueLayout(showMessage)
    SetLine("materials",L.MATERIALS,pricedCount>0 and Money(materialCost) or "-")
    SetLine("missing",L.BUY_MISSING,(requiredUnpricedCount==0 and pricedCount>0) and Money(missingCost) or "-")
    if currentIsProcessing then
        SetLine("output",L.PROCESS_OUTPUT,processingValues and processingValues.buyValue and Money(processingValues.buyValue) or "-")
        SetLine("base",L.PROCESS_SELF,processingSelfProfit ~= nil and Money(processingSelfProfit) or "-",ProfitColor(processingSelfProfit))
        SetLine("expected",L.PROCESS_SALE,processingSaleProfit ~= nil and Money(processingSaleProfit) or "-",ProfitColor(processingSaleProfit))
        local marginText = processingSaleMargin and string.format("%+.1f%%", processingSaleMargin) or "-"
        SetLine("margin",L.PROCESS_MARGIN,marginText,ProfitColor(processingSaleProfit))
        SetLine("concentrationWithout","","",nil)
        SetLine("concentrationWith","","",nil)
        SetLine("concentrationDelta","","",nil)
        SetLine("concentrationUsage","","",nil)
        SetLine("concentration","","",nil)
        if concentrationSeparator then concentrationSeparator:Hide() end
    else
        SetLine("output",L.OUTPUT,outputPrice and string.format("%s × %d",Money(outputPrice),qMin) or "-")
        SetLine("base",L.BASE,baseProfit ~= nil and Money(baseProfit) or "-",ProfitColor(baseProfit))
        local expectedDisplayProfit = expectedProfit ~= nil and expectedProfit or baseProfit
        SetLine("expected",L.EXPECTED,expectedDisplayProfit ~= nil and Money(expectedDisplayProfit) or "-",ProfitColor(expectedDisplayProfit))
        local marginText, marginColor = FormatMarginRange(baseMargin, expectedMargin)
        SetLine("margin",L.MARGIN,marginText or "-",marginColor)
        SetLine("concentrationWithout", L.CONC_WITHOUT, concentrationProfitWithout ~= nil and Money(concentrationProfitWithout) or "-", ProfitColor(concentrationProfitWithout))
        SetLine("concentrationWith", L.CONC_WITH, concentrationProfitWith ~= nil and Money(concentrationProfitWith) or "-", ProfitColor(concentrationProfitWith))
        SetLine("concentrationDelta", L.CONC_DELTA, concentrationDelta ~= nil and Money(concentrationDelta) or "-", ProfitColor(concentrationDelta))
        local usageText = (concentrationCost and concentrationCost > 0 and expectedConcentrationCost) and string.format("%.1f / %d Pkt.", expectedConcentrationCost, concentrationCost) or "-"
        SetLine("concentrationUsage", L.CONC_USAGE, usageText, nil)
        local concentrationText
        if concentrationValue ~= nil then concentrationText=Money(concentrationValue) end
        SetLine("concentration",L.CONC_VALUE,concentrationText or "-",nil)
        if concentrationSeparator then concentrationSeparator:Show() end
    end
    if materialsInfoButton then materialsInfoButton:SetShown(#materialBreakdown>0) end

    local craftCount = stat and (tonumber(stat.crafts) or 0) or 0
    if sampleTitle then sampleTitle:SetText(craftCount > 0 and string.format("%s (%dx)", L.OWN_STATS, craftCount) or L.OWN_STATS) end
    sampleText:SetText(BuildObservedStatsText(stat, operationWith or operation))
    if resetStatsButton then resetStatsButton:SetShown(craftCount > 0) end
    UpdateCraftingScrollLayout()
    if C_Timer and C_Timer.After then C_Timer.After(0, UpdateCraftingScrollLayout) end

end

local function CreateRow(parent,y)
    local label=parent:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); label:SetPoint("TOPLEFT",16,y); label:SetWidth(130); label:SetJustifyH("LEFT")
    local value=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight"); value:SetPoint("TOPRIGHT",-16,y); value:SetWidth(160); value:SetJustifyH("RIGHT")
    return {label=label,value=value}
end
local function EnsurePanel()
    if panel or not ProfessionsFrame then return end
    panel=CreateFrame("Frame","MarketLensCraftingPanel",ProfessionsFrame,"DefaultPanelTemplate")
    panel._marketLensBlizzardPanelTemplate = true
    panel:SetWidth(330); panel:SetPoint("TOPLEFT",ProfessionsFrame,"TOPRIGHT",6,0); panel:SetPoint("BOTTOMLEFT",ProfessionsFrame,"BOTTOMRIGHT",6,0); panel:SetFrameStrata(ProfessionsFrame:GetFrameStrata()); panel:SetFrameLevel(ProfessionsFrame:GetFrameLevel()+5)
    panel:EnableMouse(true)
    panelBackground = panel:CreateTexture(nil, "BACKGROUND")
    panelBackground:SetAllPoints()
    panelTopBorder = panel:CreateTexture(nil, "BORDER")
    panelTopBorder:SetPoint("TOPLEFT", 0, 0)
    panelTopBorder:SetPoint("TOPRIGHT", 0, 0)
    panelTopBorder:SetHeight(1)
    panelBottomBorder = panel:CreateTexture(nil, "BORDER")
    panelBottomBorder:SetPoint("BOTTOMLEFT", 0, 0)
    panelBottomBorder:SetPoint("BOTTOMRIGHT", 0, 0)
    panelBottomBorder:SetHeight(1)
    panelTitle=panel:CreateFontString(nil,"OVERLAY","GameFontNormal"); panelTitle:SetText(L.TITLE)
    infoButton=CreateFrame("Button",nil,panel); infoButton:SetSize(22,22); infoButton:SetPoint("TOPRIGHT",panel,"TOPRIGHT",-10,-4)
    infoButton:EnableMouse(true)
    infoButton:SetFrameLevel(panel:GetFrameLevel()+25)
    local infoText=infoButton:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); infoText:SetPoint("CENTER",0,0); infoText:SetText("i")
    infoButton:SetScript("OnEnter",ShowCraftingInfoTooltip); infoButton:SetScript("OnLeave",HideCraftingInfoTooltip); infoButton:SetScript("OnClick",ShowCraftingInfoTooltip)
    scrollFrame=CreateCraftingScrollFrame(panel)
    scrollFrame:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -38)
    scrollFrame:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -6, 6)
    scrollFrame:SetFrameLevel(panel:GetFrameLevel()+2)
    scrollChild=CreateFrame("Frame",nil,scrollFrame)
    scrollChild:SetWidth(322); scrollChild:SetHeight(620)
    scrollFrame:SetScrollChild(scrollChild)

    recipeText=scrollChild:CreateFontString(nil,"OVERLAY","GameFontHighlight"); recipeText:SetPoint("TOPLEFT",16,-8); recipeText:SetPoint("RIGHT",-16,0); recipeText:SetJustifyH("LEFT")
    messageText=scrollChild:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); messageText:SetPoint("TOPLEFT",16,-35); messageText:SetPoint("TOPRIGHT",-16,-35); messageText:SetHeight(30); messageText:SetJustifyH("LEFT"); messageText:SetJustifyV("TOP"); messageText:SetSpacing(1)
    values.materials=CreateRow(scrollChild,-56); values.missing=CreateRow(scrollChild,-84); values.output=CreateRow(scrollChild,-112); values.base=CreateRow(scrollChild,-156); values.expected=CreateRow(scrollChild,-184); values.margin=CreateRow(scrollChild,-212)
    values.concentrationWithout=CreateRow(scrollChild,-260); values.concentrationWith=CreateRow(scrollChild,-288); values.concentrationDelta=CreateRow(scrollChild,-316); values.concentrationUsage=CreateRow(scrollChild,-344); values.concentration=CreateRow(scrollChild,-372)
    profitSeparator=scrollChild:CreateTexture(nil,"ARTWORK"); profitSeparator:SetHeight(1)
    concentrationSeparator=scrollChild:CreateTexture(nil,"ARTWORK"); concentrationSeparator:SetHeight(1)
    materialsInfoButton=CreateFrame("Button",nil,scrollChild); materialsInfoButton:SetSize(16,16); materialsInfoButton:SetPoint("LEFT",values.materials.label,"LEFT",88,0); materialsInfoButton:SetFrameLevel(panel:GetFrameLevel()+20)
    local materialsInfoText=materialsInfoButton:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); materialsInfoText:SetPoint("CENTER",0,0); materialsInfoText:SetText("i")
    materialsInfoButton:SetScript("OnEnter",ShowMaterialBreakdownTooltip); materialsInfoButton:SetScript("OnLeave",GameTooltip_Hide); materialsInfoButton:SetScript("OnClick",ShowMaterialBreakdownTooltip); materialsInfoButton:Hide()
    sampleTitle=scrollChild:CreateFontString(nil,"OVERLAY","GameFontNormal"); sampleTitle:SetPoint("TOPLEFT",16,-400); sampleTitle:SetText(L.OWN_STATS)
    resetStatsButton=CreateFrame("Button",nil,scrollChild)
    resetStatsButton:SetSize(18,18)
    resetStatsButton:SetPoint("RIGHT",scrollChild,"RIGHT",-16,0)
    resetStatsButton:SetPoint("TOP",sampleTitle,"TOP",0,2)
    resetStatsButton:SetNormalTexture("Interface\\Buttons\\UI-RefreshButton")
    resetStatsButton:SetHighlightTexture("Interface\\Buttons\\UI-RefreshButton")
    local highlight=resetStatsButton:GetHighlightTexture(); if highlight then highlight:SetAlpha(0.75) end
    resetStatsButton:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText(L.RESET_STATS,1,1,1); GameTooltip:Show() end)
    resetStatsButton:SetScript("OnLeave",GameTooltip_Hide)
    resetStatsButton:SetScript("OnClick",function()
        if not currentRecipeID then return end
        pendingResetRecipeID=currentRecipeID
        local info=C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(currentRecipeID) or nil
        StaticPopup_Show(RESET_POPUP_KEY,(info and info.name) or tostring(currentRecipeID))
    end)
    resetStatsButton:Hide()
    sampleText=scrollChild:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); sampleText:SetPoint("TOPLEFT",sampleTitle,"BOTTOMLEFT",0,-10); sampleText:SetPoint("RIGHT",-16,0); sampleText:SetJustifyH("LEFT"); sampleText:SetSpacing(3)
    wrapMeasureText=scrollChild:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); wrapMeasureText:Hide()
    panel:SetScript("OnUpdate",function(_,elapsed) tick=tick+elapsed; if tick>=0.35 then tick=0; Evaluate() end end)
    panel:SetScript("OnShow",Evaluate)
    ApplyCraftingHeaderLayout()
    ApplyPanelTheme()
    UpdateCraftingScrollLayout()
    local api = _G.MarketLensAPI
    if type(api) == "table" and type(api.RegisterEllesmereSkinCallback) == "function" then
        api.RegisterEllesmereSkinCallback(function(S) ApplyEllesmereSkin(S) end)
    else
        ApplyEllesmereSkin()
    end
end
local function UpdateVisibility()
    if not ProfessionsFrame then return end; EnsurePanel(); if not panel then return end
    local page=ProfessionsFrame.CraftingPage
    panel:SetShown(ProfessionsFrame:IsShown() and page and page:IsShown())
    if panel:IsShown() then Evaluate() end
end
local function CollectReturned(resources)
    local totalValue, totalQuantity = 0, 0
    local items = {}
    if type(resources) ~= "table" then return totalValue, totalQuantity, items, false end
    local hadReturn = false
    for _, r in ipairs(resources) do
        local id = ReagentItemID(r)
        local qty = tonumber(r.quantity or r.amount) or 0
        if id and qty > 0 then
            hadReturn = true
            totalQuantity = totalQuantity + qty
            items[id] = (items[id] or 0) + qty
            local price = CostPrice(id)
            if price then totalValue = totalValue + price * qty end
        end
    end
    return totalValue, totalQuantity, items, hadReturn
end
local function EnsureRecipeStat(recipeID)
    EnsureDB()
    local key=tostring(recipeID)
    local s=MarketLensCraftingDB.recipes[key]
    if type(s)~="table" then
        s={crafts=0,totalQuantity=0,multicraftProcs=0,totalMulticraftExtra=0,returnedValue=0,resourcefulnessProcs=0,totalReturnedQuantity=0,returnedItems={},processingOutputs={}}
        MarketLensCraftingDB.recipes[key]=s
    end
    if type(s.returnedItems)~="table" then
        if (tonumber(s.returnedValue) or 0)>0 and s.legacyReturnedValue==nil then s.legacyReturnedValue=tonumber(s.returnedValue) or 0 end
        s.returnedItems={}
    end
    if type(s.processingOutputs)~="table" then s.processingOutputs={} end
    return s
end

local function ApplyCraftProcStats(s, data)
    if type(s)~="table" or type(data)~="table" then return end

    local multi=data.multicraft
    local extra=type(multi)=="number" and multi or 0
    if multi==true then
        s.multicraftProcs=(s.multicraftProcs or 0)+1
    elseif extra>0 then
        s.multicraftProcs=(s.multicraftProcs or 0)+1
        s.totalMulticraftExtra=(s.totalMulticraftExtra or 0)+extra
    end

    local returnedValue, returnedQuantity, returnedItems, hadReturn=CollectReturned(data.resourcesReturned)
    s.returnedValue=(s.returnedValue or 0)+returnedValue
    s.totalReturnedQuantity=(s.totalReturnedQuantity or 0)+returnedQuantity
    if hadReturn then s.resourcefulnessProcs=(s.resourcefulnessProcs or 0)+1 end
    for itemID, quantity in pairs(returnedItems) do s.returnedItems[itemID]=(s.returnedItems[itemID] or 0)+quantity end

    local concentrationSpent=math.max(0,tonumber(data.concentrationSpent) or 0)
    local ingenuityRefund=math.max(0,tonumber(data.ingenuityRefund) or 0)
    if concentrationSpent>0 or ingenuityRefund>0 then
        s.concentrationCrafts=(s.concentrationCrafts or 0)+1
        s.totalConcentrationSpent=(s.totalConcentrationSpent or 0)+concentrationSpent
        if data.hasIngenuityProc==true then
            s.ingenuityProcs=(s.ingenuityProcs or 0)+1
            s.totalIngenuityRefund=(s.totalIngenuityRefund or 0)+ingenuityRefund
        end
    end
end

local function FinalizeProcessingResult(key, revision)
    local pending=pendingProcessingResults[key]
    if not pending or pending.revision~=revision then return end
    pendingProcessingResults[key]=nil

    local recipeID=tonumber(pending.recipeID)
    if not recipeID then return end
    local s=EnsureRecipeStat(recipeID)
    if tonumber(s.processingStatsVersion)~=2 then
        s.crafts=0
        s.totalQuantity=0
        s.multicraftProcs=0
        s.totalMulticraftExtra=0
        s.returnedValue=0
        s.legacyReturnedValue=nil
        s.resourcefulnessProcs=0
        s.totalReturnedQuantity=0
        s.returnedItems={}
        s.concentrationCrafts=0
        s.totalConcentrationSpent=0
        s.ingenuityProcs=0
        s.totalIngenuityRefund=0
        s.processingOutputs={}
        s.processingStatsVersion=2
    end
    local bagOutputs = PositiveBagDelta(pending.bagBefore, SnapshotBagItemCounts(), pending.ignoredOutputs)
    if next(bagOutputs) ~= nil then
        -- Bag deltas include specialization/bonus outputs that are not always
        -- represented consistently in the primary result event. Prefer the
        -- concrete items that actually arrived in the player's bags.
        pending.outputs = bagOutputs
    end

    s.crafts=(s.crafts or 0)+1
    local totalQty=0
    for itemID, quantity in pairs(pending.outputs or {}) do
        itemID=tonumber(itemID); quantity=tonumber(quantity) or 0
        if itemID and quantity>0 then
            s.processingOutputs[itemID]=(s.processingOutputs[itemID] or 0)+quantity
            totalQty=totalQty+quantity
        end
    end
    s.totalQuantity=(s.totalQuantity or 0)+totalQty
    ApplyCraftProcStats(s,pending.data or {})
    s.lastCraftAt=time()
    C_Timer.After(0.1,Evaluate)
end

local function QueueProcessingCraft(recipeID,data)
    local operationID=tonumber(data and data.operationID)
    if not operationID or operationID <= 0 then operationID=nil end
    local key=operationID and ("op:"..tostring(operationID)) or ("seq:"..tostring(lastCraftSequence)..":"..tostring(recipeID))
    local pending=pendingProcessingResults[key]
    if not pending then
        pending={recipeID=recipeID,outputs={},ignoredOutputs={},data={},revision=0,bagBefore=lastProcessingBagSnapshot}
        pendingProcessingResults[key]=pending
    elseif not pending.bagBefore and lastProcessingBagSnapshot then
        pending.bagBefore=lastProcessingBagSnapshot
    end
    pending.revision=(pending.revision or 0)+1

    local resultItemID=tonumber(data.itemID)
    if (not resultItemID or resultItemID<=0) and type(data.hyperlink)=="string" then
        resultItemID=ParseItemIDFromLink(data.hyperlink)
    end
    local qty=tonumber(data.quantity) or 0
    if resultItemID and resultItemID>0 then
        if data.firstCraftReward==true then
            pending.ignoredOutputs[resultItemID]=true
        elseif qty>0 then
            pending.outputs[resultItemID]=(pending.outputs[resultItemID] or 0)+qty
        end
    end

    if data.firstCraftReward==true then
        local revision=pending.revision
        C_Timer.After(0.6,function() FinalizeProcessingResult(key,revision) end)
        return
    end

    -- Result events for a multi-output salvage operation can repeat the same proc
    -- metadata. Keep a single merged copy so Resourcefulness/Ingenuity is counted
    -- once per operation rather than once per output item.
    local merged=pending.data
    if type(merged.resourcesReturned)~="table" and type(data.resourcesReturned)=="table" then merged.resourcesReturned=data.resourcesReturned end
    if data.multicraft==true then merged.multicraft=true
    elseif type(data.multicraft)=="number" then merged.multicraft=math.max(tonumber(merged.multicraft) or 0,data.multicraft) end
    merged.concentrationSpent=math.max(tonumber(merged.concentrationSpent) or 0,tonumber(data.concentrationSpent) or 0)
    merged.ingenuityRefund=math.max(tonumber(merged.ingenuityRefund) or 0,tonumber(data.ingenuityRefund) or 0)
    if data.hasIngenuityProc==true then merged.hasIngenuityProc=true end

    local revision=pending.revision
    C_Timer.After(0.6,function() FinalizeProcessingResult(key,revision) end)
end

local function RecordCraft(data)
    local recipeID=tonumber(lastCraftRecipeID or currentRecipeID); if not recipeID or type(data)~="table" then return end

    if lastCraftIsProcessing then
        QueueProcessingCraft(recipeID,data)
        return
    end

    if data.firstCraftReward==true then return end

    -- Normal recipes have one primary item result. Ignore secondary item events so
    -- they cannot distort the per-recipe output quantity statistics.
    local resultItemID=tonumber(data.itemID)
    if lastCraftOutputItemID and resultItemID and resultItemID~=lastCraftOutputItemID then return end

    EnsureDB()
    if resultItemID and lastCraftQuality and lastCraftEnchantTargetItemID == ENCHANTING_VELLUM_ITEM_ID and data.isEnchant == true then
        if lastCraftingDataID then
            local craftingKey="craftingData:" .. tostring(lastCraftingDataID)
            MarketLensCraftingDB.enchantResults[craftingKey]=type(MarketLensCraftingDB.enchantResults[craftingKey])=="table" and MarketLensCraftingDB.enchantResults[craftingKey] or {}
            MarketLensCraftingDB.enchantResults[craftingKey][tostring(lastCraftQuality)]=resultItemID
        elseif lastCraftSkillLineAbilityID then
            local abilityKey=tostring(lastCraftSkillLineAbilityID)
            MarketLensCraftingDB.enchantResults[abilityKey]=type(MarketLensCraftingDB.enchantResults[abilityKey])=="table" and MarketLensCraftingDB.enchantResults[abilityKey] or {}
            MarketLensCraftingDB.enchantResults[abilityKey][tostring(lastCraftQuality)]=resultItemID
        end
    end

    local s=EnsureRecipeStat(recipeID)
    s.crafts=(s.crafts or 0)+1
    local qty=tonumber(data.quantity) or 0
    s.totalQuantity=(s.totalQuantity or 0)+qty
    ApplyCraftProcStats(s,data)
    s.lastCraftAt=time()
    C_Timer.After(0.1,Evaluate)
end

EnsureDB()
local event=CreateFrame("Frame"); for _,e in ipairs({"PLAYER_LOGIN","TRADE_SKILL_SHOW","TRADE_SKILL_CLOSE","TRADE_SKILL_LIST_UPDATE","TRADE_SKILL_DETAILS_UPDATE","CRAFTING_DETAILS_UPDATE","TRACKED_RECIPE_UPDATE","TRADE_SKILL_CRAFT_BEGIN","TRADE_SKILL_ITEM_CRAFTED_RESULT","GET_ITEM_INFO_RECEIVED","ADDON_LOADED"}) do event:RegisterEvent(e) end
event:SetScript("OnEvent",function(_,e,...)
    if e=="ADDON_LOADED" then local name=...; if name~="Blizzard_Professions" and name~=addonName then return end end
    if e=="TRADE_SKILL_CRAFT_BEGIN" then
        lastCraftRecipeID=tonumber((...))
        lastCraftSequence=lastCraftSequence+1
        local beginRecipeInfo=lastCraftRecipeID and C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo and C_TradeSkillUI.GetRecipeInfo(lastCraftRecipeID) or nil
        local beginSchematic
        if lastCraftRecipeID and C_TradeSkillUI and type(C_TradeSkillUI.GetRecipeSchematic)=="function" then
            local ok,value=pcall(C_TradeSkillUI.GetRecipeSchematic,lastCraftRecipeID,false)
            if ok then beginSchematic=value end
        end
        lastCraftIsProcessing=currentIsProcessing==true or IsProcessingRecipe(beginRecipeInfo,beginSchematic)
        lastProcessingBagSnapshot=lastCraftIsProcessing and SnapshotBagItemCounts() or nil
        lastCraftOutputItemID=currentOutputItemID
        lastCraftQuality=currentCraftQuality
        lastCraftingDataID=currentCraftingDataID
        lastCraftSkillLineAbilityID=currentSkillLineAbilityID
        lastCraftEnchantTargetItemID=currentEnchantTargetItemID
    elseif e=="TRADE_SKILL_ITEM_CRAFTED_RESULT" then RecordCraft((...))
    else C_Timer.After(0,UpdateVisibility) end
end)
if EventRegistry and ProfessionsRecipeSchematicFormMixin and ProfessionsRecipeSchematicFormMixin.Event and ProfessionsRecipeSchematicFormMixin.Event.AllocationsModified then
    EventRegistry:RegisterCallback(ProfessionsRecipeSchematicFormMixin.Event.AllocationsModified,function() C_Timer.After(0,Evaluate) end,ns)
end
