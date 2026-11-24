--[==[ adeBagPack / Extra / Bagnon.lua — Bagnon / Bagnonium 背包与银行整理按钮注入
实现方法参考 BankStack_Button_for_Bagnon_and_Bagnonium v2.0.1（原作者 Fr0stwing，
只读镜像 z-ref_retail_Interface_AddOns/.../Main.lua，原插件零修改）：沿用其
「Frames:New 取帧 + hook Bagnon PlaceMenuButtons/PlaceSearchBar/PlaceTitle 预留标题栏槽位
 + Bagnonium GetExtraButtons/Layout 插 spacer」注入手法，但排序动作改为直接调用本插件
的 Pack:Start / SetTransfer（不再经聊天框 slash 命令）。

与参考插件的差异：
· 无公会银行入口（adeBagPack 未支持公会银行整理）。
· 无 BankStack 的 account bank 兼容补丁（本插件自带 isBankOpened 判定）。
· 右键菜单换成 adeBagPack 的目标（bag/bank/accountbank/reagent）与转移方向。

模式对齐 Extra/Baganator.lua：模块表挂 ABP.Bagnon，Init 监听目标插件加载，
ApplySettings 随 external.bagnonButton 即时挂/卸。 ]==]
local ABP = _G.adeBagPack
if not ABP then return end
local L = ABP.L

local Bagnon = {}
ABP.Bagnon = Bagnon

local injected = {}          -- frame → { button, field, addon, id }
local regenTicker             -- 银行帧按需加载时的重试
local listenerFrame

local function Enabled()
    local p = ABP:GetProfile()
    return p and p.external and p.external.bagnonButton == true
end

-- 当前是否在整理中：Pack.status 0 = 空闲（STATUS_FREE），>0 = 有流程在跑。
-- 仅用于把左键做成「整理中点击 = 中止」，不依赖私有状态枚举的具体名称。
local function IsPacking()
    return ABP.Pack and ABP.Pack.status and ABP.Pack.status ~= 0 or false
end

local function DoSort(target, transfer)
    if IsPacking() then
        ABP.Pack:Stop()
        return
    end
    ABP.Pack:SetTransfer(transfer)
    ABP.Pack:Start(target)
end

-- 战团银行判定：照参考插件 getActiveBankType —— 先问 Bagnon / Bagnonium，再问原生 BankFrame。
local function isAccountBankType(bankType)
    if Enum and Enum.BankType and bankType == Enum.BankType.Account then return true end
    if type(bankType) == "string" then
        bankType = bankType:lower()
        return bankType == "account" or bankType == "warband" or bankType == "warbandbank"
    end
    return false
end

local function getActiveBankType()
    local providers = {}
    if _G.Bagnon then providers[#providers + 1] = _G.Bagnon end
    if _G.Bagnonium then providers[#providers + 1] = _G.Bagnonium end
    providers[#providers + 1] = _G
    for _, provider in ipairs(providers) do
        local getBankType = provider and provider.Addon_GetBankType
        if type(getBankType) == "function" then
            local ok, bankType = pcall(getBankType, provider)
            if ok and bankType ~= nil then return bankType end
            ok, bankType = pcall(getBankType)
            if ok and bankType ~= nil then return bankType end
        end
    end
    local bankFrame = BankFrame
    if bankFrame and type(bankFrame.GetActiveBankType) == "function" then
        local ok, bankType = pcall(bankFrame.GetActiveBankType, bankFrame)
        if ok and bankType ~= nil then return bankType end
    end
end

local function isWarbandBankActive()
    local bankType = getActiveBankType()
    if bankType ~= nil then return isAccountBankType(bankType) end
    -- 兜底：原生银行面板选中的 tab 落在战团银行容器区间（12~16）即视为战团银行。
    local bankPanel = BankPanel or (BankFrame and BankFrame.BankPanel)
    if bankPanel and bankPanel.IsVisible and bankPanel:IsVisible()
        and type(bankPanel.GetSelectedTabID) == "function" then
        local ok, selectedTab = pcall(bankPanel.GetSelectedTabID, bankPanel)
        if ok and type(selectedTab) == "number" and selectedTab >= 12 and selectedTab <= 16 then
            return true
        end
    end
    return false
end

-------------------------------------------------------------------------------
-- 右键菜单：adeBagPack 目标 + 转移方向 + 设置
-------------------------------------------------------------------------------

local commandMenuFrame

local function addMenuTitle(level, text)
    local info = UIDropDownMenu_CreateInfo()
    info.text = text
    info.isTitle = true
    info.notCheckable = true
    UIDropDownMenu_AddButton(info, level)
end

local function menuSeparator(level)
    local info = UIDropDownMenu_CreateInfo()
    info.text = ""
    info.isTitle = true
    info.notCheckable = true
    info.disabled = true
    UIDropDownMenu_AddButton(info, level)
end

local function addMenuCommand(level, label, fn)
    local info = UIDropDownMenu_CreateInfo()
    info.text = label
    info.notCheckable = true
    info.func = fn
    UIDropDownMenu_AddButton(info, level)
end

local function initializeCommandMenu(_, level)
    if level ~= 1 then return end
    addMenuTitle(level, L["BAGANATOR_LABEL"])
    addMenuCommand(level, L["BAGANATOR_BTN_BAG"], function() DoSort("bag") end)
    addMenuCommand(level, L["BAGANATOR_BTN_BANK"], function() DoSort("bank") end)
    addMenuCommand(level, L["BAGANATOR_BTN_WARBAND"], function() DoSort("accountbank") end)
    addMenuCommand(level, L["Reagent"], function() DoSort("reagent") end)
    menuSeparator(level)
    addMenuCommand(level, L["TRANSFER_BAG2BANK"], function() DoSort(nil, "bag2bank") end)
    addMenuCommand(level, L["TRANSFER_BANK2BAG"], function() DoSort(nil, "bank2bag") end)
    addMenuCommand(level, L["TRANSFER_ABANK2BAG"], function() DoSort(nil, "abank2bag") end)
    menuSeparator(level)
    addMenuCommand(level, L["MENU_SETTINGS"], function()
        if ABP.OpenSettings then ABP.OpenSettings() end
    end)
end

local function showCommandMenu(anchorButton)
    if not UIDropDownMenu_Initialize or not ToggleDropDownMenu then return end
    if not commandMenuFrame then
        commandMenuFrame = CreateFrame("Frame", nil, UIParent, "UIDropDownMenuTemplate")
    end
    UIDropDownMenu_Initialize(commandMenuFrame, initializeCommandMenu, "MENU")
    ToggleDropDownMenu(1, nil, commandMenuFrame, "cursor", 0, 0)
end

-------------------------------------------------------------------------------
-- 按钮
-------------------------------------------------------------------------------

local function createSortButton(addon, parent)
    local button = CreateFrame("Button", nil, parent)
    if addon == _G.Bagnonium then
        button:SetSize(28, 26)
    else
        button:SetSize(20, 20)
    end

    -- 材质与 Baganator 注入按钮同款（暴雪原生整理按钮 atlas）。
    local normal = button:CreateTexture(nil, "ARTWORK")
    normal:SetAtlas("bags-button-autosort-up")
    normal:SetAllPoints(button)
    button:SetNormalTexture(normal)

    local pushed = button:CreateTexture(nil, "ARTWORK")
    pushed:SetAtlas("bags-button-autosort-down")
    pushed:SetAllPoints(button)
    button:SetPushedTexture(pushed)

    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    highlight:SetBlendMode("ADD")
    highlight:SetSize(20, 19)
    highlight:SetPoint("CENTER")
    button:SetHighlightTexture(highlight)
    return button
end

-- Bagnon 的标题按钮同时是拖拽区，必须给它让出位置（照参考插件 PlaceMenuButtons 逻辑）。
local function addBagnonHeaderButton(frame, field)
    if not frame.SearchBar or type(frame.PlaceMenuButtons) ~= "function"
        or type(frame.PlaceSearchBar) ~= "function" or type(frame.PlaceTitle) ~= "function" then
        return false
    end

    local placeMenuButtons = frame.PlaceMenuButtons
    frame.PlaceMenuButtons = function(self, ...)
        local width, height = placeMenuButtons(self, ...)
        return width + 24, height
    end

    local placeSearchBar = frame.PlaceSearchBar
    frame.PlaceSearchBar = function(self, ...)
        placeSearchBar(self, ...)
        local button = self[field]
        if button and self.SearchBar then
            self.SearchBar:ClearAllPoints()
            self.SearchBar:SetPoint("RIGHT", button, "LEFT", -2, 0)
            self.SearchBar:SetHeight(28)
            if #self.MenuButtons > 0 then
                self.SearchBar:SetPoint("LEFT", self.MenuButtons[#self.MenuButtons], "RIGHT", 2, 0)
            else
                self.SearchBar:SetPoint("TOPLEFT", self, "TOPLEFT", 8, -8)
            end
        end
    end

    local placeTitle = frame.PlaceTitle
    frame.PlaceTitle = function(self, ...)
        local width, height = placeTitle(self, ...)
        local button = self[field]
        local anchor = self:HasOptionsToggle() and self.OptionsToggle or self.CloseButton
        if button and anchor then
            button:ClearAllPoints()
            button:SetPoint("RIGHT", anchor, "LEFT", -2, 0)
            button:Show()
        end
        if button and self.Title then
            self.Title:ClearAllPoints()
            self.Title:SetPoint("RIGHT", button, "LEFT", -4, 0)
            self.Title:SetHeight(20)
            if #self.MenuButtons > 0 then
                self.Title:SetPoint("LEFT", self.MenuButtons[#self.MenuButtons], "RIGHT", 4, 0)
            else
                self.Title:SetPoint("TOPLEFT", self, "TOPLEFT", 8, -8)
            end
        end
        return width, height
    end

    return true
end

local function injectButton(addon, id)
    local frames = addon and addon.Frames
    if not frames or not frames.New then return false end

    local ok, frame = pcall(frames.New, frames, id)
    if not ok or not frame or not (frame.SearchBox or (addon == _G.Bagnon and frame.SearchBar)) then return false end

    local field = id == "inventory" and "AdeBagPackInventoryButton" or "AdeBagPackBankButton"
    if frame[field] then return true end

    local button = createSortButton(addon, frame)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(L["BAGANATOR_LABEL"], 1, 1, 1)
        GameTooltip:AddLine(L["NATIVE_SORT_BUTTON_TIP"], 0.8, 0.8, 0.8)
        GameTooltip:AddLine((L["TIP_LEFT"] or "左键") .. "：" .. (L["MENU_SORT_BAGS"] or "整理"), 0.8, 0.8, 0.8)
        GameTooltip:AddLine((L["TIP_RIGHT"] or "右键") .. "：" .. (L["TIP_RIGHT_FUNCS"] or "整理菜单"), 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then
            showCommandMenu(self)
            return
        end
        if id == "inventory" then
            if IsShiftKeyDown() then
                DoSort(nil, "bag2bank")
            else
                DoSort("bag")
            end
            return
        end
        -- 银行帧：按激活 tab 选角色银行 / 战团银行。
        local warband = isWarbandBankActive()
        if IsShiftKeyDown() then
            DoSort(nil, warband and "abank2bag" or "bank2bag")
        else
            DoSort(warband and "accountbank" or "bank")
        end
    end)
    frame[field] = button
    injected[frame] = { button = button, field = field, addon = addon, id = id }

    local getExtraButtons = frame.GetExtraButtons
    if addon == _G.Bagnon and addBagnonHeaderButton(frame, field) then
        if frame.Layout and frame.skin then frame:Layout() end
    elseif type(getExtraButtons) == "function" then
        local isBagnoniumBagFrame = addon == _G.Bagnonium
            and (id == "inventory" or id == "bank" or id == "guild")
        if isBagnoniumBagFrame and type(frame.Layout) == "function" then
            local spacer = CreateFrame("Frame", nil, frame)
            spacer:SetSize(button:GetWidth() + 1, button:GetHeight())
            spacer:SetAlpha(0)
            spacer:EnableMouse(false)
            frame.AdeBagPackLayoutSpacer = spacer
            frame.GetExtraButtons = function(self)
                local nativeButtons = getExtraButtons(self) or {}
                local buttons = {}
                for i = 1, #nativeButtons do buttons[i] = nativeButtons[i] end
                table.insert(buttons, spacer)
                return buttons
            end

            local layout = frame.Layout
            frame.Layout = function(self, ...)
                layout(self, ...)
                if self.SearchBox and self.SortButton then
                    button:ClearAllPoints()
                    button:SetPoint("LEFT", self.SearchBox, "RIGHT", 6, -2)
                    self.SortButton:ClearAllPoints()
                    self.SortButton:SetPoint("LEFT", button, "RIGHT", 6, -1)
                    if id == "inventory" then
                        if self.BagToggle then
                            self.BagToggle:ClearAllPoints()
                            self.BagToggle:SetPoint("LEFT", self.SortButton, "RIGHT", 5, 0)
                        end
                    else
                        local extras = getExtraButtons(self) or {}
                        local anchor = self.SortButton
                        for i = #extras, 1, -1 do
                            local extra = extras[i]
                            if extra then
                                extra:ClearAllPoints()
                                extra:SetPoint("LEFT", anchor, "RIGHT", extra.off or 0, 0)
                                anchor = extra
                            end
                        end
                    end
                end
            end
        else
            frame.GetExtraButtons = function(self)
                local nativeButtons = getExtraButtons(self) or {}
                local buttons = {}
                for i = 1, #nativeButtons do buttons[i] = nativeButtons[i] end
                table.insert(buttons, button)
                return buttons
            end
        end
        if frame.Layout and frame.skin then frame:Layout() end
    else
        button:SetPoint("LEFT", frame.SearchBox, "RIGHT", 8, 0)
    end
    return true
end

local function injectAll()
    if not Enabled() then return false end
    local foundInventory = injectButton(_G.Bagnonium, "inventory")
    local foundBank = injectButton(_G.Bagnonium, "bank")
    foundInventory = injectButton(_G.Bagnon, "inventory") or foundInventory
    foundBank = injectButton(_G.Bagnon, "bank") or foundBank
    return foundInventory and foundBank
end

function Bagnon:ApplySettings()
    if Enabled() then
        injectAll()
        for frame, state in pairs(injected) do
            state.button:Show()
        end
    else
        for frame, state in pairs(injected) do
            state.button:Hide()
        end
    end
end

function Bagnon:Init()
    if not listenerFrame then
        listenerFrame = CreateFrame("Frame")
        listenerFrame:SetScript("OnEvent", function(_, event, name)
            if event == "ADDON_LOADED" and name ~= "Bagnon" and name ~= "Bagnonium" then return end
            Bagnon:ApplySettings()
            if event == "PLAYER_LOGIN" and Enabled() and C_Timer and C_Timer.NewTicker and not regenTicker then
                local attempts = 0
                regenTicker = C_Timer.NewTicker(1, function()
                    attempts = attempts + 1
                    if injectAll() or attempts >= 15 or not Enabled() then
                        regenTicker:Cancel()
                        regenTicker = nil
                    end
                end)
            end
        end)
        listenerFrame:RegisterEvent("ADDON_LOADED")
        listenerFrame:RegisterEvent("PLAYER_LOGIN")
    end
    Bagnon:ApplySettings()
end
