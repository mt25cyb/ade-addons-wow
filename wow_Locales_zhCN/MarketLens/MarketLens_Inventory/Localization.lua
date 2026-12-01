-- MarketLens_Inventory 1.7.1 · zhCN 本地化（基准 enUS 1.7.1）
local _, ns = ...

local L = {
    OWNED = "Owned",
    BAGS = "Bags",
    BANK = "Bank",
    WARBAND_BANK = "Warband Bank",
}

if GetLocale and GetLocale() == "zhCN" then
    L.OWNED = "持有"
    L.BAGS = "背包"
    L.BANK = "银行"
    L.WARBAND_BANK = "战团银行"
end

if GetLocale and GetLocale() == "deDE" then
    L.OWNED = "Besitz"
    L.BAGS = "Taschen"
    L.BANK = "Bank"
    L.WARBAND_BANK = "Kriegsmeutenbank"
end

ns.L = L
