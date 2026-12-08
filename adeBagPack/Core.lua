-- adeBagPack / Core.lua — v7.2 入口与模块调度（旧 adeBackpack Core 移植）
-- 碎片库随 embeds.xml 直接加载到私有表 _G.adeBagPack，零外部依赖。
-- 存档 ADEDB_BACKPACK.settings.*，缺失键由 adeUtilKit MergeDefaults 补全。
-- 名称/版本走 C_AddOns.GetAddOnMetadata。
-- 模块调度 MODULE_KEYS = {Config, Rule, Bag, Slot, Item, Group, Pack}
-- P3 追加 Minimap/Blizzard/Baganator 三入口（各自 Init 读 profile 自驱，加载序在 Pack 之后）
-- （旧 Junk/Repair/Settings/JunkFrame/Blizzard/Baganator/Minimap：前四者随功能删除，后三者 P2/P3 接入）
-- /adebp debug 诊断工具拆至 Debug.lua（加载序末尾）。

local addonName = ...
-- statPlus 同款：Locales 先于本文件建表（_G.adeBagPack or {}），此处复用同一表
local ABP = _G.adeBagPack or {}
_G.adeBagPack = ABP
ABP.name = addonName or "adeBagPack"

-- v7.2：碎片库随 embeds.xml 直接加载到宿主 ns，不再经 UIKit 取库。
ABP.title = C_AddOns.GetAddOnMetadata(addonName, "Title") or "BagPack"
ABP.version = C_AddOns.GetAddOnMetadata(addonName, "Version") or ""

ABP.Debug = function() end

-- ContextMenu 碎片的「关闭」文案由宿主提供（避免库自带 locale）
ABP.ContextMenuCloseLabel = ABP.L and ABP.L["MENU_CLOSE"] or "Close"

ABP.MODULE_KEYS = { "Config", "Rule", "Bag", "Slot", "Item", "Group", "Pack", "External", "Minimap", "Blizzard", "Baganator", "Bagnon" }

function ABP:InitModules()
    for _, key in ipairs(self.MODULE_KEYS) do
        local m = self[key]
        if m and m.Init then
            m:Init()
        end
    end
end

ABP.Base = {
    SetParent = function(self, parent) self.parent = parent end,
    GetParent = function(self) return self.parent end,
}
-- ============ 共享数据层（旧 Core.lua 原样移植，12.1.0 容器/物品 API 收口 C_*） ============

local GetItemInfo = C_Item.GetItemInfo
local GetItemInfoInstant = C_Item.GetItemInfoInstant
local PickupContainerItem = C_Container.PickupContainerItem
local GetContainerItemID = C_Container.GetContainerItemID
local GetContainerItemInfo = C_Container.GetContainerItemInfo
local GetContainerItemLink = C_Container.GetContainerItemLink
local GetContainerNumFreeSlots = C_Container.GetContainerNumFreeSlots
local GetContainerNumSlots = C_Container.GetContainerNumSlots
local GetItemFamily = C_Item.GetItemFamily

function ABP:GetItemID(itemLink)
    if not itemLink then
        return
    end
    if type(itemLink) == "number" then
        return itemLink
    end
    if type(itemLink) == "string" and itemLink:find("battlepet") then
        local id = itemLink:match("battlepet:(%d+)")
        return id and ("battlepet:" .. id) or nil
    end
    if type(itemLink) == "string" then
        return tonumber(itemLink:match("item:(%d+)"))
    end
end

function ABP:GetItemInfo(itemID)
    if type(itemID) == "number" then
        -- 还原为 Item.lua 约定的 7 元组顺序：name, type, subType, equipLoc, quality, level, texture。
        -- C_Item.GetItemInfo 原生顺序为 name,link,quality,level,minLevel,type,subType,stack,equipLoc,texture…，
        -- 直接透传会让 itemLevel 错位成 type 字符串（"消耗品"）→ Rule 排序算术报错。
        local name, _, quality, level, _, itemType, itemSubType, _, equipLoc, texture = GetItemInfo(itemID)
        return name, itemType, itemSubType, equipLoc, quality, level, texture
    end
    local species = itemID and itemID:match("battlepet:(%d+)")
    if species then
        local _, _, _, _, _, _, _, _, _, _, _, classID = GetItemInfoInstant(tonumber(species))
        return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, classID
    end
    return nil
end

function ABP:GetBagSlotLink(bag, slot) return GetContainerItemLink(bag, slot) end

-- 取槽位物品 ID：优先 GetContainerItemID（不要求物品数据已缓存），链接仅作回落。
-- 旧实现只用链接 → 未缓存物品漏进待排集合 → 钥石不动/多次整理才完成。
function ABP:GetBagSlotID(bag, slot)
    local id = GetContainerItemID(bag, slot)
    if id ~= nil then
        return id
    end
    local link = GetContainerItemLink(bag, slot)
    if link then
        return self:GetItemID(link)
    end
end

function ABP:GetBagSlotFamily(bag, slot)
    local id = self:GetBagSlotID(bag, slot)
    if not id then
        return 0
    end
    return type(id) == "string" and 0 or (GetItemFamily(id) or 0)
end

function ABP:IsBagSlotEmpty(bag, slot) return not GetContainerItemID(bag, slot) end

function ABP:IsBagSlotFull(bag, slot)
    local id = GetContainerItemID(bag, slot)
    if not id then
        return false
    end
    local _, _, _, _, _, _, _, stackCount = GetItemInfo(id)
    if stackCount == 1 then
        return true
    end
    local info = GetContainerItemInfo(bag, slot)
    return info and stackCount == info.stackCount or false
end

function ABP:IsBagSlotLocked(bag, slot)
    local info = GetContainerItemInfo(bag, slot)
    return info and info.isLocked or false
end

function ABP:PickupBagSlot(bag, slot) PickupContainerItem(bag, slot) end

function ABP:GetBagFamily(bag) return select(2, GetContainerNumFreeSlots(bag)) or 0 end
function ABP:GetBagNumSlots(bag) return GetContainerNumSlots(bag) or 0 end

-- 逆序整理状态：从 profile 读取/写入（设置面板与暴雪右键菜单共用同一持久化档）。
function ABP:IsReversePack()
    local p = self:GetProfile()
    return p and p.desc or false
end
function ABP:SetReversePack(desc)
    local p = self:GetProfile()
    if p then
        p.desc = desc and true or false
    end
end

function ABP:ShowMessage(text, r, g, b)
    local p = self:GetProfile()
    if not p or not p.showmessage then
        return
    end
    (p.messageframe == 1 and DEFAULT_CHAT_FRAME or UIErrorsFrame):AddMessage(text, r or 1, g or 1, b or 1, 1)
end
-- ============ 存档装配 + 初始化（ADDON_LOADED 自驱，statPlus 模式） ============

local initialized = false
function ABP:Init()
    if initialized then return end
    initialized = true

    -- v7.2：存档结构对齐 settings.*，用户决定不考虑旧档迁移。
    local db = _G.ADEDB_BACKPACK
    if type(db) ~= "table" then db = {}; _G.ADEDB_BACKPACK = db end
    if type(db.settings) ~= "table" then db.settings = {} end
    if ABP.defaults and ABP.defaults.settings then
        ABP.MergeDefaults(db.settings, ABP.defaults.settings)
    end
    self.db = db

    -- 首启：Orders 为空时填入默认分类顺序（Config.lua 提供），DeepCopy 避免污染默认表。
    local settings = db.settings
    if #(settings.orders.CustomOrder or {}) == 0 then
        settings.orders.CustomOrder = ABP.DeepCopy(self.DefaultCategoryOrder or {})
    end
    if #(settings.orders.EquipLocOrder or {}) == 0 then
        settings.orders.EquipLocOrder = ABP.DeepCopy(self.DefaultEquipLocOrder or {})
    end

    function self.GetProfile()
        return self.db and self.db.settings or nil
    end

    self:InitModules()
    self.RegisterSlash()
    -- v7.2 对齐：不使用 OptionsStub，设置窗由 Options.lua 的 S.Window.Create 提供。
end

-- 斜杠命令（/adebp）。空参数 = 打开设置（P2 前提示）；debug = 诊断扫描（Debug.lua）。
function ABP.RegisterSlash()
    SlashCmdList["ADEBAGPACK"] = function(msg)
        msg = strtrim(strlower(msg or ""))
        if msg == "" then
            if ABP.OpenSettings then
                ABP.OpenSettings()
            else
                print("|cff00AAFF[ADE]|r 背包整理: " .. ABP.L["SLASH_NO_SETTINGS"])
            end
        elseif msg == "debug" then
            ABP.DebugScan()
        elseif msg:sub(1, 6) == "debug " then
            local ids = {}
            for id in msg:sub(7):gmatch("%d+") do
                table.insert(ids, id)
            end
            ABP.DebugScan(ids)
        else
            ABP.Pack:Start(msg)
        end
    end
    _G.SLASH_ADEBAGPACK1 = "/adeBackpack"
    _G.SLASH_ADEBAGPACK2 = "/adebp"
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        ABP:Init()
        frame:UnregisterEvent("ADDON_LOADED")
        if ABP.db then
            print(("|cff00AAFF[ADE]|r %s v%s 已加载 - /adebp"):format(tostring(ABP.title), tostring(ABP.version)))
        end
    end
end)