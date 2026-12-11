-- ItemEra 3.2.1 · zhCN 本地化（基准 enUS 3.2.1）

local addonName = ...
local L = LibStub("AceLocale-3.0"):NewLocale(addonName, "zhCN")

if not L then
    return
end

-- @Translator: Maple Saint @nanjuekaien1

L["SELECT_EXPANSION"] = "选择资料片"
L["ALL_EXPANSION"] = "所有资料片"
L["EXPANSION"] = "资料片:"
L["PROFESSION"] = "专业:"
L["SPELL_REAGENT"] = "法术:"

L["Classic"] = "经典旧世"
L["The Burning Crusade"] = "燃烧的远征"
L["Wrath of the Lich King"] = "巫妖王之怒"
L["Cataclysm"] = "大地的裂变"
L["Mists of Pandaria"] = "熊猫人之谜"
L["Warlords of Draenor"] = "德拉诺之王"
L["Legion"] = "军团再临"
L["Battle for Azeroth"] = "争霸艾泽拉斯"
L["Shadowlands"] = "暗影国度"
L["Dragonflight"] = "巨龙时代"
L["The War Within"] = "地心之战"
L["Midnight"] = "至暗之夜"

L["SETTINGS_MAIN_DESCRIPTION"] = "为您的物品筛选并显示资料片信息。"
L["SETTINGS_SUBPAGE_TOOLTIP"] = "工具提示"
L["SETTINGS_SUBPAGE_FILTERS"] = "过滤器"

L["SETTINGS_TOOLTIP_HEADER_NAME"] = "资料片显示"
L["SETTINGS_TOOLTIP_DESCRIPTION_NAME"] = "配置 ItemEra 的显示选项。"

L["SETTINGS_SHOW_EXPANSION_LITERAL_NAME"] = "'资料片'文字"
L["SETTINGS_SHOW_EXPANSION_LITERAL_DESC"] = "在工具提示中显示名称和标志之前的'资料片'文字"

L["SETTINGS_SHOW_EXPANSION_NAME_NAME"] = "资料片名称"
L["SETTINGS_SHOW_EXPANSION_NAME_DESC"] = "在工具提示中显示图标旁边的资料片名称"

L["SETTINGS_SHOW_EXPANSION_LOGO_NAME"] = "资料片标志"
L["SETTINGS_SHOW_EXPANSION_LOGO_DESC"] = "在工具提示中显示图标旁边的资料片标志"

L["SETTINGS_PROFESSION_HEADER_NAME"] = "专业显示"
L["SETTINGS_PROFESSION_DESCRIPTION_NAME"] = "配置制作材料的专业显示选项。"

L["SETTINGS_SHOW_PROFESSION_LITERAL_NAME"] = "'专业'文字"
L["SETTINGS_SHOW_PROFESSION_LITERAL_DESC"] = "在工具提示中显示名称和图标之前的'专业'文字"

L["SETTINGS_SHOW_PROFESSION_NAME_NAME"] = "专业名称"
L["SETTINGS_SHOW_PROFESSION_NAME_DESC"] = "在工具提示中显示专业名称"

L["SETTINGS_SHOW_PROFESSION_INITIALS_NAME"] = "仅显示首字"
L["SETTINGS_SHOW_PROFESSION_INITIALS_DESC"] = "仅显示专业名称每个词的首字（例如：急救 → 急）"

L["SETTINGS_SHOW_PROFESSION_ICON_NAME"] = "专业图标"
L["SETTINGS_SHOW_PROFESSION_ICON_DESC"] = "在工具提示中显示专业图标"

L["SETTINGS_WRAP_PROFESSION_TEXT_NAME"] = "专业文字换行"
L["SETTINGS_WRAP_PROFESSION_TEXT_DESC"] = "当专业文字过长时，将其换行显示"

L["SETTINGS_SPELL_REAGENT_HEADER_NAME"] = "职业法术施法材料"
L["SETTINGS_SPELL_REAGENT_DESCRIPTION_NAME"] =
"有些物品会被职业法术消耗（例如萨满的水上行走消耗鱼油、重生消耗重生十字章），但游戏既没有把它们标记为施法材料，也没有标记为杂物。可在此显示是哪些职业以及哪些法术使用它们。"
L["SETTINGS_SHOW_SPELL_REAGENT_NAME"] = "职业法术施法材料"
L["SETTINGS_SHOW_SPELL_REAGENT_DESC"] = "在工具提示中显示消耗该物品的职业"
L["SETTINGS_SHOW_SPELL_REAGENT_SPELLS_NAME"] = "法术名称"
L["SETTINGS_SHOW_SPELL_REAGENT_SPELLS_DESC"] = "在职业名称旁列出消耗该物品的法术"

L["SETTINGS_TOOLTIP_PREVIEW_HIDDEN"] = "（不会显示工具提示）"
L["SETTINGS_TOOLTIP_PREVIEW_NAME"] = "工具提示预览："

L["SETTINGS_KEY_MODIFIER_HEADER_NAME"] = "修饰键"

L["SETTINGS_USE_KEY_MODIFIER_NAME"] = "使用修饰键"
L["SETTINGS_USE_KEY_MODIFIER_DESC"] = "仅在按住修饰键时显示工具提示信息（资料片、专业）。"

L["SETTINGS_KEY_MODIFIER_NAME"] = "修饰键"
L["SETTINGS_KEY_MODIFIER_DESC"] = "选择用于显示工具提示信息的修饰键。"

L["SETTINGS_FILTERS_HEADER_NAME"] = "资料片过滤器"
L["SETTINGS_FILTERS_DESCRIPTION_NAME"] = "在游戏的不同窗口中启用或禁用资料片过滤器。"
L["SETTINGS_TOOLTIP_SINGLE_EXPANSION_NOTE"] =
"此游戏版本仅包含经典旧世物品：工具提示只显示会使用各制作材料的专业。"

L["SETTINGS_FILTERS_INVENTORY_NAME"] = "背包"
L["SETTINGS_FILTERS_INVENTORY_DESC"] = "在背包中启用资料片过滤器"

L["SETTINGS_FILTERS_BANK_NAME"] = "个人银行"
L["SETTINGS_FILTERS_BANK_DESC"] = "在个人银行中启用资料片过滤器"

L["SETTINGS_FILTERS_GUILD_BANK_NAME"] = "公会银行"
L["SETTINGS_FILTERS_GUILD_BANK_DESC"] = "在公会银行中启用资料片过滤器"

L["SETTINGS_RELOAD_REQUIRED"] = "过滤器更改需要重新加载界面（/reload）才能生效。"
L["SETTINGS_RELOAD_POPUP_TEXT"] = "过滤器更改需要重新加载界面才能生效。"
L["SETTINGS_RELOAD_POPUP_BUTTON1"] = "立即重新加载"
L["SETTINGS_RELOAD_POPUP_BUTTON2"] = "稍后"
L["SETTINGS_RESET_NAME"] = "重置设置"
L["SETTINGS_RESET_DESC"] = "将所有设置重置为默认值"

L["SETTINGS_DISCORD_NAME"] = "加入 Discord"
L["SETTINGS_DISCORD_DESC"] = "加入我们的 Discord 社区获取支持和更新"
L["SETTINGS_DISCORD_POPUP_TEXT"] = "复制此链接加入我们的 Discord："

L["SETTINGS_FEATURES_POPUP_NAME"] = "新功能"
L["SETTINGS_FEATURES_POPUP_DESC"] = "查看此版本的新功能"

L["SETTINGS_DECORATIONS_HEADER_NAME"] = "物品装饰"
L["SETTINGS_DECORATIONS_DESCRIPTION_NAME"] = "在您背包中的物品上显示资料片图标。"
L["SETTINGS_DECORATIONS_ENABLED_NAME"] = "启用物品装饰"
L["SETTINGS_DECORATIONS_ENABLED_DESC"] = "在背包中每个物品上显示一个小的资料片图标。将鼠标悬停在图标上可查看资料片名称。"

L["SETTINGS_BAGANATOR_HEADER_NAME"] = "Baganator 集成"
L["SETTINGS_BAGANATOR_DETECTED"] = "检测到 Baganator！"
L["SETTINGS_BAGANATOR_NOT_DETECTED"] = "未检测到 Baganator。"
L["SETTINGS_BAGANATOR_DESCRIPTION_ACTIVE"] = "ItemEra 将在 Baganator 中为物品角落添加资料片图标。当 Baganator 激活时，原生过滤器将被禁用。"
L["SETTINGS_BAGANATOR_DESCRIPTION_INACTIVE"] = "安装 Baganator 以使用资料片分类集成。"
L["SETTINGS_BAGANATOR_ENABLED_NAME"] = "启用 Baganator 集成"
L["SETTINGS_BAGANATOR_ENABLED_DESC"] = "使用 Baganator 时在物品上显示资料片图标"

L["SETTINGS_BAGNON_HEADER_NAME"] = "Bagnon 集成"
L["SETTINGS_BAGNON_DETECTED"] = "检测到 Bagnon！"
L["SETTINGS_BAGNON_NOT_DETECTED"] = "未检测到 Bagnon。"
L["SETTINGS_BAGNON_DESCRIPTION_ACTIVE"] = "ItemEra 将在 Bagnon 中添加资料片过滤器。当 Bagnon 激活时，原生过滤器将被禁用。"
L["SETTINGS_BAGNON_DESCRIPTION_INACTIVE"] = "安装 Bagnon 以使用资料片过滤集成。"
L["SETTINGS_BAGNON_ENABLED_NAME"] = "启用 Bagnon 集成"
L["SETTINGS_BAGNON_ENABLED_DESC"] = "使用 Bagnon 时显示资料片过滤器下拉框"

L["SETTINGS_SUBPAGE_ADVANCED"] = "高级"
L["SETTINGS_API_HOOK_HEADER_NAME"] = "API 覆盖"
L["SETTINGS_API_HOOK_DESCRIPTION"] = "覆盖游戏的 C_Item.GetItemInfo 函数，使所有插件都能接收到 ItemEra 修正后的资料片 ID，而不是游戏的默认值。"
L["SETTINGS_API_HOOK_WARNING"] = "警告：此功能为实验性功能，会修改游戏的核心函数，可能会导致与其他插件的兼容性问题。请自行承担风险。"
L["SETTINGS_API_HOOK_ENABLED_NAME"] = "启用 API 覆盖"
L["SETTINGS_API_HOOK_ENABLED_DESC"] = "替换 C_Item.GetItemInfo，使其全局返回 ItemEra 的资料片 ID"

-- Features Popup
L["FEATURES_POPUP_TITLE"] = "新功能"
L["FEATURES_POPUP_VERSION"] = "版本"
L["FEATURES_POPUP_CLOSE"] = "关闭"
L["FEATURES_POPUP_DONT_SHOW_AGAIN"] = "此版本不再显示"
L["FEATURES_POPUP_CONTENT"] = [[
|cff00ff00嘿！版本 3 有什么新内容？|r

|cffffd700支持“无限”|r
ItemEra 现在也可以在“无限”中使用。那里的所有物品都属于经典旧世，因此工具提示只显示配方会用到该材料的专业（包括急救）。

|cffffd700基于游戏数据重建的材料数据库|r
专业材料现在直接来自游戏的配方数据表，包括暗影国度之后的品质等级和可选材料。数据库和支持的游戏版本每周自动更新。

|cffffd700新选项：仅显示首字|r
用专业名称的首字代替完整名称（急救 → 急），让工具提示更简短。

|cffffd700上一版本：|r
- 工具提示显示使用各材料的专业，可配置图标/名称显示方式

感谢使用 ItemEra！
]]
