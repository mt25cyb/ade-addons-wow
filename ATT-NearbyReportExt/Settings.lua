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
    -- 面板缩放即时刷新：锚点/预览打开时拖动滑块直接看到效果
    if key == "scale" and Settings.SetOnValueChangedCallback then
        Settings.SetOnValueChangedCallback(varKey(key), function()
            if ns.Popup and ns.Popup.RefreshPreview then ns.Popup.RefreshPreview() end
        end, ns)
    end
    return setting
end

----------------------------------------------------------------------------
-- 忽略清单窗口（独立 Frame，避免自定义 layout initializer）
----------------------------------------------------------------------------
local function BuildIgnoreWindow()
    if ignoreWin then return ignoreWin end
    ignoreWin = CreateFrame("Frame", "ATTNearbyReportExtIgnoreWindow", UIParent, "BackdropTemplate")
    ignoreWin:SetSize(320, 320)
    ignoreWin:SetPoint("CENTER")
    ignoreWin:SetFrameStrata("DIALOG")
    ignoreWin:EnableMouse(true)
    ignoreWin:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                            edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    ignoreWin:SetBackdropColor(0, 0, 0, 0.85)
    ignoreWin:SetBackdropBorderColor(0.5, 0.5, 0.5, 0.9)
    ignoreWin:SetMovable(true)
    ignoreWin:RegisterForDrag("LeftButton")
    ignoreWin:SetScript("OnDragStart", function(self) self:StartMoving() end)
    ignoreWin:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    ignoreWin:SetScript("OnShow", function() RefreshIgnoreRows() end)

    local title = ignoreWin:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", 0, -10)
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

    ignoreWin.rows = {}
    ignoreWin:Hide()
    return ignoreWin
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
    for _, row in ipairs(win.rows) do row:Hide() end
    for i, key in ipairs(keys) do
        local row = win.rows[i]
        if not row then
            row = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
            win.rows[i] = row
            row:SetSize(280, 22)
            row:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -68 - (i - 1) * 24)
            row:SetScript("OnClick", function()
                ns.Data.SetIgnored(row._key, false)
                RefreshIgnoreRows()
            end)
        end
        row._key = key
        local name = ns.Data and ns.Data.GetIgnoredName and ns.Data.GetIgnoredName(key)
        row:SetText(key .. (name and ("  " .. name) or "") .. "  ×")
        row:Show()
    end
end

function ns.OpenIgnoreList()
    BuildIgnoreWindow():Show()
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
    if Settings.CreateDropdown then
        addGrowDropdown("listGrow", L.OPT_LIST_GROW, "down")
    end
    if Settings.CreateDropdown then
        addOutlineDropdown("listFontOutline", L.OPT_LIST_FONT_OUTLINE)
    end
end

function ns.OpenSettings()
    if not category then return end
    Settings.OpenToCategory(category:GetID())
end
