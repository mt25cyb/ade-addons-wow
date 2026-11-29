--[==[ ADE_TrackList / UI/RightClickMenu.lua — ProfKnowledge 右键菜单复刻
依据：z-ref_retail_Interface_AddOns/MyusKnowledgePointsTracker/ 内原版右键菜单文件:12-199。
结构：内容更新单选 → 显示/隐藏（带分类图标与颜色）→ 设置 → 关闭。
资料片名用客户端 GetExpansionName()：Blizzard_FrameXMLUtil/Mainline/ExpansionUtil.lua:1-4；
标题用 EXPANSION_FILTER_TEXT：Blizzard_Collections/Mainline/Blizzard_ToyBox.lua:131。
]==]
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns
local L = ns.L or {}

local menu = CreateFrame("Frame", "AdeTrackListRightClickMenu", UIParent, "UIDropDownMenuTemplate")

local function AddExpansionOption(expansion)
    local info = UIDropDownMenu_CreateInfo()
    info.text = GetExpansionName(expansion)
    info.checked = ns.Setting("modules.profKnowledge.expansion") == expansion
    info.func = function()
        if info.checked then return end
        ns.WriteSetting("modules.profKnowledge.expansion", expansion)
        if ns.RefreshAll then ns.RefreshAll() end
    end
    UIDropDownMenu_AddButton(info)
end

local function Initialize(self, level, menuList)
    local Utils = ns.ProfKnowledge.Utils
    local currency = ns.ProfKnowledge.ProfKnowledge_ShardOfDundun

    do
        local header = UIDropDownMenu_CreateInfo()
        header.text = EXPANSION_FILTER_TEXT
        header.isTitle = true
        header.notCheckable = true
        UIDropDownMenu_AddButton(header)
        AddExpansionOption(Enum.ExpansionLevel.Midnight)
        AddExpansionOption(Enum.ExpansionLevel.WarWithin)
        AddExpansionOption(Enum.ExpansionLevel.Dragonflight)
    end

    UIDropDownMenu_AddSeparator()
    do
        local header = UIDropDownMenu_CreateInfo()
        header.text = L["Show/Hide"]
        header.isTitle = true
        header.notCheckable = true
        UIDropDownMenu_AddButton(header)

        local function AddFilter(label, icon, colorFn, settingKey)
            local info = UIDropDownMenu_CreateInfo()
            info.text = icon .. " " .. colorFn(label)
            info.checked = ns.Setting(settingKey) == true
            info.isNotRadio = true
            info.keepShownOnClick = true
            info.func = function()
                ns.WriteSetting(settingKey, ns.Setting(settingKey) ~= true)
                if ns.RefreshAll then ns.RefreshAll() end
            end
            UIDropDownMenu_AddButton(info)
        end

        AddFilter(L["Unique Treasures"], Utils.UNIQUE_TREASURE_ICON, Utils.UniqueTextColor,
            "modules.profKnowledge.showUniqueTreasures")
        AddFilter(L["First Time Gather"], Utils.FIRST_GATHER_ICON, Utils.UniqueTextColor,
            "modules.profKnowledge.showFirstTimeGather")
        AddFilter(L["Unique/Renown Books"], Utils.UNIQUE_BOOK_ICON, Utils.UniqueTextColor,
            "modules.profKnowledge.showUniqueBooks")
        AddFilter(L["Treatise"], Utils.TREATISE_ICON, Utils.WeeklyTextColor,
            "modules.profKnowledge.showTreatise")
        AddFilter(L["Weekly Quests"], Utils.WEEKLY_QUEST_ICON, Utils.WeeklyTextColor,
            "modules.profKnowledge.showWeeklyQuests")
        AddFilter(L["Weekly Treasures"], Utils.WEEKLY_TREASURE_ICON, Utils.WeeklyTextColor,
            "modules.profKnowledge.showWeeklyTreasures")
        AddFilter(L["Catch-Up"], Utils.CATCHUP_ICON, Utils.CatchUpTextColor,
            "modules.profKnowledge.showCatchUp")
        if ns.Setting("modules.profKnowledge.expansion") == Enum.ExpansionLevel.Midnight and currency then
            AddFilter(currency:GetName(), Utils.DUNDUN_ICON, Utils.CatchUpTextColor,
                "modules.profKnowledge.showDundun")
        end
        AddFilter(L["Filled Tree"], Utils.FILLED_TREE_ICON, Utils.GoldTextColor,
            "modules.profKnowledge.showFilledTree")
    end

    UIDropDownMenu_AddSeparator()
    do
        local info = UIDropDownMenu_CreateInfo()
        info.text = Utils.SETTINGS_ICON .. " " .. L["Settings"]
        info.func = function() if ns.ToggleSettings then ns.ToggleSettings() end end
        info.disabled = InCombatLockdown()
        info.notCheckable = true
        info.checked = nil
        UIDropDownMenu_AddButton(info)
    end

    UIDropDownMenu_AddSeparator()
    do
        local info = UIDropDownMenu_CreateInfo()
        info.text = L["Close"]
        info.notCheckable = true
        info.checked = nil
        UIDropDownMenu_AddButton(info)
    end
end

function ns.ShowRightClickMenu()
    UIDropDownMenu_Initialize(menu, Initialize, "MENU")
    ToggleDropDownMenu(1, nil, menu, "cursor", 0, 0)
end

function ns.IsShowingRightClickMenu()
    return UIDROPDOWNMENU_OPEN_MENU ~= nil
end
