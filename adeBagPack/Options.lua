-- adeBagPack — 设置页：v7.2 S.Window.Create 多页（原 UIKit RegisterTab 四分组）
-- 分组：整理 / 排序与分类 / 界面 / 外部插件支持。
local ABP = _G.adeBagPack
if not ABP then return end
local L = ABP.L or {}
local S = ABP.SettingsUI

local win
local function RefreshRules()
    if win then win:Refresh() end
end
ABP.RefreshSettings = RefreshRules

-- S.SetValue 会调 S.Apply(key)：把选项变更即时生效挂到这里。
function S.Apply(key)
    if ABP.AfterSet then ABP.AfterSet(key) end
end

-- 排序相关键变更后必须重建 Rule（sortKeyCache / CategoryOrder）。
local SORT_KEYS = { desc = true, symmetricJunk = true }
function ABP.AfterSet(key)
    if SORT_KEYS[key] or key:find("^orders%.") then
        if ABP.Rule and ABP.Rule.OnProfileUpdate then ABP.Rule:OnProfileUpdate() end
    end
    if (key == "overrideNativeSort" or key == "useBlizzardSort")
            and ABP.Blizzard and ABP.Blizzard.ApplyOverride then
        ABP.Blizzard:ApplyOverride()
    end
    if key == "nativeSortButton" and ABP.Blizzard and ABP.Blizzard.ApplyNativeButton then
        ABP.Blizzard:ApplyNativeButton()
    end
    if key == "minimap.hide" and ABP.Minimap and ABP.Minimap.Refresh then
        ABP.Minimap:Refresh()
    end
    if key:find("^external%.") and ABP.External and ABP.External.Apply then
        ABP.External:Apply()
    end
end

local function IsLoaded(name) return C_AddOns.IsAddOnLoaded(name) end

-- ==================== 页构建 ====================
local function BuildPackPage()
    S.Note(L["NOTE_USAGE"])
    S.Toggle({ key = "nativeSortButton", label = L["LABEL_NATIVE_BUTTON"], desc = L["DESC_NATIVE_BUTTON"] })
    S.Toggle({ key = "overrideNativeSort", label = L["LABEL_OVERRIDE_NATIVE"], desc = L["DESC_OVERRIDE_NATIVE"] })
    S.Toggle({ key = "useBlizzardSort", label = L["LABEL_USE_BLIZZARD"], desc = L["DESC_USE_BLIZZARD"] })
    -- 从原「界面」页迁入（用户要求）
    S.Toggle({ key = "showmessage", label = L["LABEL_SHOW_MESSAGE"], desc = L["DESC_SHOW_MESSAGE"] })
    S.Select({ key = "messageframe", label = L["LABEL_MESSAGE_FRAME"], items = {
        { value = 1, text = L["MSG_CHAT"] }, { value = 2, text = L["MSG_ERRORS"] },
    } })
    -- 文案改为「显示小地图图标」，与存档 minimap.hide 语义相反，用 get/set 反转
    S.Toggle({ key = "minimap.hide", label = L["LABEL_MINIMAP_HIDE"], desc = L["DESC_MINIMAP_HIDE"],
        get = function() return not S.ReadPath("minimap.hide") end,
        set = function(v) S.WritePath("minimap.hide", not v); ABP.AfterSet("minimap.hide") end })
end

local function AddRuleItem(value)
    local items = S.ReadPath("orders.CustomOrder")
    if not items then return end
    items[#items + 1] = value
    if ABP.Rule and ABP.Rule.OnProfileUpdate then ABP.Rule:OnProfileUpdate() end
    RefreshRules()
end

local function BuildSortPage()
    S.Note(L["NOTE_SORT"])
    S.Toggle({ key = "desc", label = L["LABEL_REVERSE"], desc = L["DESC_REVERSE"] })
    S.Toggle({ key = "symmetricJunk", label = L["LABEL_SYMMETRIC_JUNK"], desc = L["DESC_SYMMETRIC_JUNK"] })

    -- 分类顺序编辑（v7.2 Widgets/List.lua 碎片）
    S.Subheading(L["SEC_CATEGORIES"])
    S.Note(L["NOTE_CATEGORY_ORDER"])
    S.Execute({ label = L["RULE_ADD_OPEN"], onClick = function()
        if ABP.OpenRuleDialog then ABP.OpenRuleDialog(AddRuleItem) end
    end })
    S.ListRow({
        key = "orders.CustomOrder", label = L["LABEL_CATEGORY_ORDER"],
        getItems = function() return S.ReadPath("orders.CustomOrder") end,
        display = function(value)
            if type(value) == "number" then
                local ok, name = pcall(C_Item.GetItemNameByID, value)
                if ok and name then return name .. " (ID:" .. value .. ")" end
                return "ID:" .. value
            end
            return ABP:GetRuleText(value)
        end,
        accept = { item = true }, unique = true,
        onDrop = function(kind, id, idx)
            local itemID = ABP.GetItemID and ABP:GetItemID(id)
            if not itemID then return end
            local items = S.ReadPath("orders.CustomOrder")
            if not items then return end
            if idx > #items + 1 then idx = #items + 1 end
            for _, v in ipairs(items) do if v == itemID then return end end
            table.insert(items, idx, itemID)
            if ABP.Rule and ABP.Rule.OnProfileUpdate then ABP.Rule:OnProfileUpdate() end
            RefreshRules()
        end,
        showDelete = true, showMove = true, reorder = "buttons",
        onChanged = function()
            if ABP.Rule and ABP.Rule.OnProfileUpdate then ABP.Rule:OnProfileUpdate() end
        end,
    })
    S.Note(L["NOTE_EQUIPLOC_ORDER"])
    S.ListRow({
        key = "orders.EquipLocOrder", label = L["LABEL_EQUIPLOC_ORDER"],
        getItems = function() return S.ReadPath("orders.EquipLocOrder") end,
        display = function(value)
            if type(value) == "string" and _G[value] then return _G[value] end
            return tostring(value)
        end,
        showDelete = true, showMove = true, reorder = "buttons",
        onChanged = function()
            if ABP.Rule and ABP.Rule.OnProfileUpdate then ABP.Rule:OnProfileUpdate() end
        end,
    })
end

local function BuildExternalPage()
    S.Note(L["NOTE_EXTERNAL"])
    S.Select({ key = "external.junkSource", label = L["LABEL_JUNK_SOURCE"],
        items = { { value = "builtin", text = L["SRC_BUILTIN"] }, { value = "dejunk", text = "Dejunk" } },
        disabled = function() return not IsLoaded("Dejunk") end,
        desc = function() return IsLoaded("Dejunk") and L["DESC_JUNK_SOURCE"] or L["DESC_NEED_DEJUNK"] end })
    S.Select({ key = "external.infoSource", label = L["LABEL_INFO_SOURCE"],
        items = { { value = "builtin", text = L["SRC_BUILTIN"] }, { value = "itemera", text = "ItemEra" } },
        disabled = function() return not IsLoaded("ItemEra") end,
        desc = function() return IsLoaded("ItemEra") and L["DESC_INFO_SOURCE"] or L["DESC_NEED_ITEMERA"] end })
    S.Toggle({ key = "external.baganatorSort", label = L["LABEL_BAGANATOR_SORT"],
        disabled = function() return not IsLoaded("Baganator") end,
        desc = function() return IsLoaded("Baganator") and L["DESC_BAGANATOR_SORT"] or L["DESC_NEED_BAGANATOR"] end })
    S.Toggle({ key = "external.baganatorButton", label = L["LABEL_BAGANATOR_BUTTON"],
        disabled = function() return not IsLoaded("Baganator") end,
        desc = function() return IsLoaded("Baganator") and L["DESC_BAGANATOR_BUTTON"] or L["DESC_NEED_BAGANATOR"] end })
    S.Toggle({ key = "external.bagnonButton", label = L["LABEL_BAGNON_BUTTON"],
        disabled = function() return not IsLoaded("Bagnon") and not IsLoaded("Bagnonium") end,
        desc = function() return (IsLoaded("Bagnon") or IsLoaded("Bagnonium"))
            and L["DESC_BAGNON_BUTTON"] or L["DESC_NEED_BAGNON"] end })
end

local PAGE_BUILDERS = {
    pack = BuildPackPage, sort = BuildSortPage, external = BuildExternalPage,
}

local function EnsureWindow()
    if win then return end
    win = S.Window.Create({
        name = "AdeBagPackSettings",
        addonName = ABP.name,
        pages = {
            { key = "pack", text = L["GROUP_PACK"] },
            { key = "sort", text = L["GROUP_SORT"] },
            { key = "external", text = L["GROUP_EXTERNAL"] },
        },
        initialPage = "pack",
        onPageChange = function(key)
            local fn = PAGE_BUILDERS[key]
            if fn then fn() end
        end,
    })
end

function ABP.OpenSettings()
    if not ABP.db then ABP:Init() end
    EnsureWindow()
    win:Toggle()
end

function ABP.GetSettingsFrame()
    return win and win:GetFrame()
end
