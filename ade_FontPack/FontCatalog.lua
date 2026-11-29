--[==[==========================================================================
    ade_FontPack / FontCatalog.lua — 类别定义与字体清单（v6-r003）

    类别/对象名依据 z-ref_retail_Interface_AddOns/FontManager/FontManager.lua:7-70
    （12 类原生文本对象 + 4 个全局字体变量 + 内置字体）；不做运行时目录扫描。
==========================================================================]==]
local _, ns = ...
local LSM = ns.LSM
if not LSM then return end

local Catalog = {}
ns.Catalog = Catalog

-- 锁定项实证：FontManager.lua:93-96（姓名尺寸/描边/阴影、战斗文字描边/阴影由客户端控制）
Catalog.CATEGORIES = {
    { key = "ui",        label = "CAT_UI",        desc = "CAT_UI_DESC",        section = "general" },
    { key = "chat",      label = "CAT_CHAT",      desc = "CAT_CHAT_DESC",      section = "chat" },
    { key = "tooltips",  label = "CAT_TOOLTIPS",  desc = "CAT_TOOLTIPS_DESC",  section = "chat" },
    { key = "names",     label = "CAT_NAMES",     desc = "CAT_NAMES_DESC",     section = "combat", tag = "TAG_RELOG",
      locked = { size = true, outline = true, shadow = true } },
    { key = "combat",    label = "CAT_COMBAT",    desc = "CAT_COMBAT_DESC",    section = "combat", tag = "TAG_RELOG",
      locked = { outline = true, shadow = true } },
    { key = "unitframes",label = "CAT_UNITFRAMES",desc = "CAT_UNITFRAMES_DESC",section = "combat", tag = "TAG_RELOAD" },
    { key = "actionbars",label = "CAT_ACTIONBARS",desc = "CAT_ACTIONBARS_DESC",section = "combat" },
    { key = "quests",    label = "CAT_QUESTS",    desc = "CAT_QUESTS_DESC",    section = "quests" },
    { key = "tracker",   label = "CAT_TRACKER",   desc = "CAT_TRACKER_DESC",   section = "quests" },
    { key = "zone",      label = "CAT_ZONE",      desc = "CAT_ZONE_DESC",      section = "world" },
    { key = "errors",    label = "CAT_ERRORS",    desc = "CAT_ERRORS_DESC",    section = "world" },
    { key = "books",     label = "CAT_BOOKS",     desc = "CAT_BOOKS_DESC",     section = "world" },
}

Catalog.CATEGORY_OBJECTS = {
    names = { "SystemFont_NamePlate", "SystemFont_NamePlateFixed", "SystemFont_LargeNamePlate",
              "SystemFont_LargeNamePlateFixed", "SystemFont_NamePlateCastBar" },
    combat = { "CombatTextFont", "CombatTextFontOutline" },
    tooltips = { "GameTooltipHeader", "GameTooltipHeaderText", "GameTooltipText", "GameTooltipTextSmall",
                 "Tooltip_Med", "Tooltip_Small" },
    chat = { "ChatFontNormal", "ChatFontSmall", "ChatBubbleFont" },
    quests = { "QuestFont", "QuestFont_Large", "QuestFont_Huge", "QuestFont_Super_Huge",
               "QuestFont_Shadow_Small", "QuestFont_Shadow_Huge", "QuestFont_Enormous",
               "QuestFontNormalSmall", "QuestFontHighlight", "QuestFontLeft",
               "QuestTitleFont", "QuestTitleFontBlackShadow" },
    tracker = { "ObjectiveFont", "ObjectiveTrackerHeaderFont", "ObjectiveTrackerLineFont" },
    unitframes = { "TextStatusBarText", "TextStatusBarTextLarge" },
    actionbars = { "NumberFontNormal", "NumberFontNormalSmall", "NumberFontNormalSmallGray", "NumberFontNormalLarge" },
    zone = { "ZoneTextFont", "SubZoneTextFont", "PVPInfoTextFont" },
    errors = { "ErrorFont" },
    books = { "MailTextFontNormal", "InvoiceTextFontNormal", "InvoiceTextFontSmall", "ItemTextFontNormal" },
}

Catalog.GLOBAL_KEYS = {
    STANDARD_TEXT_FONT = "ui",
    UNIT_NAME_FONT = "names",
    NAMEPLATE_FONT = "names",
    DAMAGE_TEXT_FONT = "combat",
}

-- FontManager.lua:65-70 内置 + 12.x 客户端自带中文字体（TextTools/Core.lua:19-23）
Catalog.BUILTIN_FONTS = {
    { name = "Friz Quadrata", path = "Fonts\\FRIZQT__.TTF" },
    { name = "Arial Narrow", path = "Fonts\\ARIALN.TTF" },
    { name = "Morpheus", path = "Fonts\\MORPHEUS.TTF" },
    { name = "Skurri", path = "Fonts\\SKURRI.TTF" },
    { name = "AR Hei", path = "Fonts\\ARHei.TTF" },
    { name = "AR Kai", path = "Fonts\\ARKai_C.TTF" },
    { name = "AR Heiti", path = "Fonts\\bHEI00M.TTF" },
    { name = "AR Kaiti", path = "Fonts\\bKAI00M.TTF" },
}

Catalog.USER_FONT_DIR = [[Interface\AddOns\ade_FontPack\user_fonts\]]

local tester = CreateFont("AdeFontPackFontTester")
local loadCache = {}

local function PathKey(path)
    return tostring(path):lower():gsub("/", "\\")
end

--- 试加载校验（FontManager.lua:285-297）：tester SetFont 后 GetFont 回读；
--- 客户端可能把路径解析为数字资产 ID，数字结果视为成功。
function Catalog.FontLoads(path)
    if not path then return false end
    local key = PathKey(path)
    if loadCache[key] == nil then
        local ok = pcall(tester.SetFont, tester, path, 12, "")
        if ok then
            local okGet, got = pcall(tester.GetFont, tester)
            loadCache[key] = okGet and (got == path or type(got) == "number" or PathKey(got) == key)
        else
            loadCache[key] = false
        end
    end
    return loadCache[key]
end

function Catalog.InvalidateFont(path)
    loadCache[PathKey(path)] = nil
end

--- 字体清单：内置 + LSM 动态 + 用户登记（去重、按显示名排序）。
function Catalog.FontEntries()
    local list, seen = {}, {}
    local function add(name, path)
        if not name or not path or seen[name] then return end
        seen[name] = true
        list[#list + 1] = { name = name, path = path }
    end
    for _, f in ipairs(Catalog.BUILTIN_FONTS) do add(f.name, f.path) end
    for _, name in ipairs(LSM:List("font") or {}) do
        local path = LSM:Fetch("font", name, true)
        if path then add(name, path) end
    end
    local db = ns.db
    if db then
        for _, file in ipairs(db.userFonts or {}) do
            local display = (db.userFontNames and db.userFontNames[file:lower()]) or file
            add(display, Catalog.USER_FONT_DIR .. file)
        end
    end
    table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
    return list
end

function Catalog.FindFont(name)
    if not name then return nil end
    for _, entry in ipairs(Catalog.FontEntries()) do
        if entry.name == name then return entry end
    end
    return nil
end
