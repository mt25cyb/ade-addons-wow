----------------------------------------------------------------------------
-- ATT-NearbyReportExt / Settings.lua — 暴雪原生设置界面注册
-- 存档：ns.db.settings 顶层标量键，RegisterAddOnSetting 第 4 参直接传该表，与 ns.Setting 同源。
-- 忽略清单用 CreateSettingsButtonInitializer（Blizzard_SettingControls.lua:1040-1052）
-- 打开独立窗口——Settings layout 的 AddInitializer 只接受 initializer 对象，
-- 传裸函数会在 CategoryList.lua:86 / SettingsList.lua:143 报 "index a function value"。
----------------------------------------------------------------------------
local addonName = ...
local ns = _G.ATTNearbyReportExt or {}
_G.ATTNearbyReportExt = ns
local L = ns.L

local category
local ignoreWin
local RefreshIgnoreRows

local function SettingsTable()
    return ns.db and ns.db.settings or {}
end

local function Defaults()
    return ns.defaults and ns.defaults.settings or {}
end

local function varKey(key)
    return "ATTNRE_" .. key:upper()
end

local function RegisterSetting(key, varType, name, defaultValue)
    return Settings.RegisterAddOnSetting(category, varKey(key), key, SettingsTable(),
        varType, name, defaultValue)
end

local function AddCheckbox(key, name, tooltip)
    local setting = RegisterSetting(key, Settings.VarType.Boolean, name, Defaults()[key] == true)
    -- 行为类开关改动后需要立即重算自动隐藏/锁定，不能只等游戏事件。
    if key == "listHideInCombat" or key == "listHideInInstance" or key == "listLock" then
        setting:SetValueChangedCallback(function()
            if ns.List then
                if key == "listLock" then
                    if ns.List.ApplyLock then ns.List.ApplyLock() end
                elseif ns.List.ApplyAutoHide then
                    ns.List.ApplyAutoHide()
                end
            end
        end)
    end
    Settings.CreateCheckbox(category, setting, tooltip)
    return setting
end

local function AddSlider(key, name, minValue, maxValue, step)
    local setting = RegisterSetting(key, Settings.VarType.Number, name, Defaults()[key])
    local options = Settings.CreateSliderOptions(minValue, maxValue, step)
    -- 右侧显示当前值（Blizzard_ImplementationReadme.lua:139 同款）
    if MinimalSliderWithSteppersMixin and options.SetLabelFormatter then
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right,
            function(value) return tostring(math.floor(value * 100 + 0.5) / 100) end)
    end
    Settings.CreateSlider(category, setting, options)
    -- 即时预览：面板缩放 / 清单淡出透明度在拖动滑块时直接看到效果
    if Settings.SetOnValueChangedCallback and (key == "scale" or key == "listFadeAlpha") then
        Settings.SetOnValueChangedCallback(varKey(key), function()
            if key == "scale" then
                if ns.Popup and ns.Popup.RefreshPreview then ns.Popup.RefreshPreview() end
            elseif ns.List and ns.List.ApplyFade then
                ns.List.ApplyFade()
            end
        end, ns)
    end
    return setting
end

----------------------------------------------------------------------------
-- 忽略清单窗口（独立 Frame，避免自定义 layout initializer）
----------------------------------------------------------------------------
local function SettingsContent()
    local container = SettingsPanel and SettingsPanel.Container
    return container and container.SettingsList or nil
end

local function BuildIgnoreWindow()
    if ignoreWin then return ignoreWin end
    ignoreWin = CreateFrame("Frame", "ATTNearbyReportExtIgnoreWindow", UIParent, "BackdropTemplate")
    ignoreWin:SetFrameStrata("DIALOG")
    ignoreWin:EnableMouse(true)
    ignoreWin:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                            edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    ignoreWin:SetBackdropColor(0, 0, 0, 0.85)
    ignoreWin:SetBackdropBorderColor(0.5, 0.5, 0.5, 0.9)

    local title = ignoreWin:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", 10, -10)
    title:SetText(L.OPT_IGNORE)

    local close = CreateFrame("Button", nil, ignoreWin, "UIPanelCloseButton")
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", -2, -2)
    close:SetScript("OnClick", function() ignoreWin:Hide() end)

    local edit = CreateFrame("EditBox", nil, ignoreWin, "InputBoxTemplate")
    edit:SetSize(200, 24)
    edit:SetPoint("TOPLEFT", 10, -36)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(64)

    local addBtn = CreateFrame("Button", nil, ignoreWin, "UIPanelButtonTemplate")
    addBtn:SetSize(72, 24)
    addBtn:SetPoint("LEFT", edit, "RIGHT", 8, 0)
    addBtn:SetText(L.OPT_IGNORE_ADD)
    addBtn:SetScript("OnClick", function()
        local key = edit:GetText():match("^%s*(.-)%s*$")
        if key ~= "" and ns.Data then
            ns.Data.SetIgnored(key, true)
            edit:SetText("")
            RefreshIgnoreRows()
        end
    end)
    edit:SetScript("OnEnterPressed", function(self)
        addBtn:GetScript("OnClick")(addBtn)
        self:ClearFocus()
    end)

    -- 条目区：WowScrollBoxList + MinimalScrollBar（List.lua:205-214 同款已验证）
    local scroll = CreateFrame("Frame", nil, ignoreWin, "WowScrollBoxList")
    scroll:SetPoint("TOPLEFT", ignoreWin, "TOPLEFT", 4, -66)
    scroll:SetPoint("BOTTOMRIGHT", ignoreWin, "BOTTOMRIGHT", -22, 6)
    local bar = CreateFrame("EventFrame", nil, ignoreWin, "MinimalScrollBar")
    bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 2, -3)
    bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 2, 3)
    bar:SetHideTrackIfThumbExceedsTrack(true)
    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(22)
    ScrollUtil.InitScrollBoxListWithScrollBar(scroll, bar, view)
    ignoreWin.scroll = scroll
    ignoreWin.scrollBar = bar
    ignoreWin.view = view
    ignoreWin:SetScript("OnSizeChanged", function()
        RefreshIgnoreRows()
    end)

    ignoreWin:Hide()
    return ignoreWin
end

-- 窗口显示时贴住设置界面右侧内容区（SettingsPanel.Container.SettingsList，
-- Blizzard_SettingsPanel.xml:76 的 parentKey）；双锚点自动跟随尺寸变化。
local function FitIgnoreWindow()
    if not ignoreWin then return end
    local content = SettingsContent()
    if not content then return end
    ignoreWin:ClearAllPoints()
    ignoreWin:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
    ignoreWin:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", 0, 0)
end

RefreshIgnoreRows = function()
    local win = BuildIgnoreWindow()
    local keys = {}
    if ns.Data then
        for k, v in pairs(ns.Data.GetIgnored()) do
            if v then keys[#keys + 1] = k end
        end
    end
    table.sort(keys)
    local provider = CreateDataProvider()
    for i = 1, #keys, 2 do
        provider:Insert({ keys[i], keys[i + 1] })
    end
    win.view:SetElementInitializer("Button", function(row, pair)
        if not row.initialized then
            row.initialized = true
            row.cells = {}
            for col = 1, 2 do
                local cell = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
                cell:SetScript("OnClick", function(self)
                    local key = self._key
                    if key then
                        ns.Data.SetIgnored(key, false)
                        RefreshIgnoreRows()
                    end
                end)
                cell.text = cell:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                cell.text:SetJustifyH("LEFT")
                cell.text:SetPoint("LEFT", 4, 0)
                cell.text:SetPoint("RIGHT", -4, 0)
                cell.text:SetWordWrap(false)
                row.cells[col] = cell
            end
        end
        local w = win.scroll:GetWidth() or 0
        local cellW = math.max(80, (w - 12) / 2)
        for col = 1, 2 do
            local cell = row.cells[col]
            local key = pair[col]
            cell:ClearAllPoints()
            cell:SetPoint("LEFT", (col - 1) * cellW, 0)
            cell:SetSize(cellW - 4, 20)
            cell._key = key
            if key then
                local name = ns.Data and ns.Data.GetIgnoredName and ns.Data.GetIgnoredName(key)
                cell.text:SetText(key .. (name and ("  " .. name) or "") .. "  ×")
                cell:Show()
            else
                cell.text:SetText("")
                cell:Hide()
            end
        end
    end)
    win.scroll:SetDataProvider(provider)
end

function ns.OpenIgnoreList()
    BuildIgnoreWindow():Show()
    FitIgnoreWindow()
    RefreshIgnoreRows()
end

-- 切换设置分类时关闭忽略清单窗口：它是贴在本插件分类内容区上的临时层，
-- 留在别的分类上会遮挡内容。依据 SelectCategory 派发的 Settings.CategoryChanged
--（Blizzard_SettingsPanel.lua:849）与 SettingsPanel:OnHide 的 SettingsPanel.OnHide(:244)。
local function CloseIgnoreListOnCategoryChange(newCategory)
    if ignoreWin and ignoreWin:IsShown() and newCategory ~= category then
        ignoreWin:Hide()
    end
end

if EventRegistry and EventRegistry.RegisterCallback then
    EventRegistry:RegisterCallback("Settings.CategoryChanged", CloseIgnoreListOnCategoryChange, ns)
    EventRegistry:RegisterCallback("SettingsPanel.OnHide", function()
        if ignoreWin then ignoreWin:Hide() end
    end, ns)
end

function ns.RegisterSettings()
    if category then return end
    local version = C_AddOns.GetAddOnMetadata(addonName, "Version") or ""
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory(addonName .. " " .. version)
    Settings.RegisterAddOnCategory(category)
    ns.Category = category

    -- optionData 必须同时带 text 和 label（CreateTextContainerData，Blizzard_Settings.lua:243）
    -- 且带 controlType=Radio（Blizzard_Settings.lua:527）
    local function growValues()
        return {
            { text = L.VALUE_DOWN, label = L.VALUE_DOWN, value = "down", controlType = Settings.ControlType.Radio },
            { text = L.VALUE_UP, label = L.VALUE_UP, value = "up", controlType = Settings.ControlType.Radio },
        }
    end
    local function addGrowDropdown(key, name, defaultValue)
        local setting = Settings.RegisterAddOnSetting(category, varKey(key), key,
            SettingsTable(), Settings.VarType.String, name, defaultValue)
        if key == "listGrow" then
            setting:SetValueChangedCallback(function()
                if ns.List and ns.List.ApplyLayout then ns.List.ApplyLayout() end
            end)
        end
        Settings.CreateDropdown(category, setting, growValues)
    end
    local function outlineValues()
        return {
            { text = L.OUTLINE_NONE,  label = L.OUTLINE_NONE,  value = "none",    controlType = Settings.ControlType.Radio },
            { text = L.OUTLINE_THIN,  label = L.OUTLINE_THIN,  value = "outline", controlType = Settings.ControlType.Radio },
            { text = L.OUTLINE_THICK, label = L.OUTLINE_THICK, value = "thick",   controlType = Settings.ControlType.Radio },
        }
    end
    local function addOutlineDropdown(key, name)
        local setting = Settings.RegisterAddOnSetting(category, varKey(key), key,
            SettingsTable(), Settings.VarType.String, name, Defaults()[key])
        Settings.CreateDropdown(category, setting, outlineValues)
    end

    ------------------------------------------------------------------
    -- 分组 1：附近内容报告设置
    ------------------------------------------------------------------
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.SETTINGS))
    AddCheckbox("showMinimap", L.OPT_SHOW_MINIMAP)
    AddCheckbox("showNPC", L.OPT_SHOW_NPC)
    AddCheckbox("showObject", L.OPT_SHOW_OBJECT)
    AddCheckbox("showCompleted", L.OPT_SHOW_COMPLETED)
    AddCheckbox("showUnknown", L.OPT_SHOW_UNKNOWN)
    AddCheckbox("showMapID", L.OPT_SHOW_MAPID)

    -- 忽略清单入口：用官方按钮 initializer（不是裸函数）
    if CreateSettingsButtonInitializer then
        layout:AddInitializer(CreateSettingsButtonInitializer(L.OPT_IGNORE, L.OPT_IGNORE_MANAGE,
            function() ns.OpenIgnoreList() end, L.OPT_IGNORE_DESC, false))
    end

    ------------------------------------------------------------------
    -- 分组 2：弹出提示面板
    ------------------------------------------------------------------
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.OPT_POPUP_PANEL))
    AddCheckbox("enabled", L.OPT_ENABLE)
    AddSlider("duration", L.OPT_DURATION, 5, 120, 1)
    AddSlider("maxStack", L.OPT_MAX_STACK, 1, 10, 1)
    AddSlider("scale", L.OPT_SCALE, 0.6, 1.6, 0.05)
    if Settings.CreateDropdown then
        addGrowDropdown("popupGrow", L.OPT_POPUP_GROW, "up")
    end
    if Settings.CreateDropdown then
        addOutlineDropdown("popupFontOutline", L.OPT_POPUP_FONT_OUTLINE)
    end
    if CreateSettingsButtonInitializer then
        -- 选项标题保持「调整位置」，按钮文案改为「显示锚点」
        layout:AddInitializer(CreateSettingsButtonInitializer(L.OPT_ADJUST_POS, L.BTN_SHOW_ANCHOR,
            function() if ns.Popup and ns.Popup.ToggleAnchor then ns.Popup.ToggleAnchor() end end,
            L.OPT_ADJUST_POS_DESC, false))
        -- 第二行：空标题 + 「显示预览」按钮
        layout:AddInitializer(CreateSettingsButtonInitializer(" ", L.BTN_SHOW_PREVIEW,
            function() if ns.Popup and ns.Popup.TogglePreview then ns.Popup.TogglePreview() end end,
            L.BTN_SHOW_PREVIEW_DESC, false))
    end

    ------------------------------------------------------------------
    -- 分组 3：最近发现清单
    ------------------------------------------------------------------
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L.OPT_LIST_PANEL))
    AddCheckbox("listEnabled", L.OPT_LIST_ENABLED)
    AddSlider("listMax", L.OPT_LIST_MAX, 10, 200, 10)
    AddCheckbox("listAutoShow", L.OPT_LIST_AUTO)
    AddCheckbox("listDynamicHeight", L.OPT_LIST_DYNAMIC_HEIGHT)
    AddCheckbox("listLock", L.OPT_LIST_LOCK)
    AddCheckbox("listHideInCombat", L.OPT_LIST_HIDE_COMBAT)
    AddCheckbox("listHideInInstance", L.OPT_LIST_HIDE_INSTANCE, L.OPT_LIST_HIDE_INSTANCE_DESC)
    AddCheckbox("listFade", L.OPT_LIST_FADE, L.OPT_LIST_FADE_DESC)
    AddSlider("listFadeAlpha", L.OPT_LIST_FADE_ALPHA, 0, 1, 0.05)
    if Settings.CreateDropdown then
        addGrowDropdown("listGrow", L.OPT_LIST_GROW, "down")
    end
    if Settings.CreateDropdown then
        addOutlineDropdown("listFontOutline", L.OPT_LIST_FONT_OUTLINE)
    end
end

local pendingOpenSettings = false
function ns.OpenSettings()
    if not category then return end
    -- OpenToCategory 内部调 OpenSettingsPanel（受保护），战斗中不可调用，延后到脱战。
    if InCombatLockdown and InCombatLockdown() then
        pendingOpenSettings = true
        return
    end
    Settings.OpenToCategory(category:GetID())
end

local openFrame = CreateFrame("Frame")
openFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
openFrame:SetScript("OnEvent", function()
    if pendingOpenSettings and category then
        pendingOpenSettings = false
        Settings.OpenToCategory(category:GetID())
    end
end)
