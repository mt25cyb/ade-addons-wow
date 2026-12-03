-- adeMacroAssistant / Options.lua — ADE v7r2 自绘设置窗（三选项页）
-- 风格照 adeTimePanel/Settings.lua：自绘单窗 + 原生 ScrollFrameTemplate + adeUtilKit 行控件。
-- 标题栏下方加极简标签行（SettingsUI/TabBar，与标题栏等高 30px）切换宏界面/自动宏/导入导出。
-- 只有 1 页时 TabBar 整行隐藏，scroll 顶边上移 30px 释放空间（TabBar.ShouldShow）。
local addonName = ...
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local S = ns.SettingsUI
local L = ns.L or {}
local Set = ns.Settings

local PAGES = {
    { key = "resize", text = L.TAB_RESIZE or "Macro UI" },
    { key = "auto", text = L.TAB_AUTOMACRO or "Auto Macro" },
    { key = "importexport", text = L.TAB_IMPORTEXPORT or "Import/Export" },
}
local currentPage = "resize"

--- 自动宏页控件写值：先写入存档，再驱动业务刷新（S.SetValue 内部会调 S.Apply → ns:ApplyAll）。
local function ApplyValue(key, value)
    S.SetValue(key, value)
end
local function LayoutAfter()
    if ns.MacroUIResize and ns.MacroUIResize.ApplySettings then ns.MacroUIResize.ApplySettings() end
    if ns.RefreshOptions then ns:RefreshOptions() end
end
local function SearchAfter()
    if ns.MacroSearch and ns.MacroSearch.ApplySettings then ns.MacroSearch.ApplySettings() end
end
local function Tip(key, ...)
    local text = L[key]
    if not text then return nil end
    if select("#", ...) > 0 then
        local ok, formatted = pcall(string.format, text, ...)
        if ok then return formatted end
    end
    return text
end

local function LayoutItems()
    return {
        { value = "vertical", text = L.LAYOUT_VERTICAL or "Vertical" },
        { value = "horizontal", text = L.LAYOUT_HORIZONTAL or "Horizontal" },
    }
end

local PLACEHOLDER_COLOR = "|cffEEE4AE"   -- 淡金色（ADE 主题色 #EEE4AE）
local function BodyDesc(typeKey)
    local body = (ns.defaults and ns.defaults.settings.automacro[typeKey] or {}).body or ""
    local hint = L.HINT_TOKEN_ONE or "HINT_TOKEN_ONE"
    local lines, seen = {}, {}
    for token in body:gmatch("([A-Z][A-Z0-9_]*_SPELL)") do
        if not seen[token] then
            seen[token] = true
            -- 占位符 *_SPELL 用淡金色，其余字符保持原色（S.Note 走 FontString:SetText 支持颜色码）。
            local colored = PLACEHOLDER_COLOR .. token .. "|r"
            lines[#lines + 1] = hint:format(colored, L["TOKEN_" .. token] or ("TOKEN_" .. token))
        end
    end
    return table.concat(lines, "\n")
end

-- ============ 页 1：宏界面 / 搜索栏 ============
local function BuildResizePage()
    -- 小地图图标勾选项置于「宏界面尺寸调整」分组之上。
    -- S.SetValue → S.Apply → ns:ApplyAll 已统一调用 UI_MinimapIcon.Apply，无需重复。
    S.Toggle({ key = "minimapEnabled", label = L.LABEL_MINIMAP_ICON })
    S.Subheading(L.SECTION_RESIZE)
    -- 启用界面尺寸调整 / 布局模式 同行。
    S.SideBySide({
        { kind = "Toggle", key = "macroresize.enabled", label = L.ENABLE_RESIZE, desc = Tip("HINT_RESIZE"),
          set = function(v) S.SetValue("macroresize.enabled", v); LayoutAfter() end },
        { kind = "Select", key = "macroresize.layoutMode", label = L.RESIZE_LAYOUT, items = LayoutItems(),
          set = function(v) S.SetValue("macroresize.layoutMode", v); LayoutAfter() end },
    }, { 1, 2 })
    -- 垂直布局：每行宏数 / 图标行数 同行，两行式滑动条。
    S.SideBySide({
        { kind = "Range", key = "macroresize.vertical.buttonCols", label = L.RESIZE_COLS_V, min = 6, max = 12, step = 1,
          sliderLayout = "stacked", desc = Tip("RESIZE_COLS_DESC", 6, 12, 8, 6, 12, 6),
          set = function(v) S.SetValue("macroresize.vertical.buttonCols", v); LayoutAfter() end },
        { kind = "Range", key = "macroresize.vertical.buttonRows", label = L.RESIZE_ROWS_V, min = 3, max = 12, step = 1,
          sliderLayout = "stacked", desc = Tip("RESIZE_ROWS_DESC", 3, 12, 4, 3, 12, 8),
          set = function(v) S.SetValue("macroresize.vertical.buttonRows", v); LayoutAfter() end },
    }, { 1, 1 })
    -- 文本区额外高度：两行式滑动条。
    S.Range({ key = "macroresize.addTextY", label = L.RESIZE_TEXT, min = 0, max = 120, step = 1,
        sliderLayout = "stacked", desc = Tip("RESIZE_TEXT_DESC", 0, 120, 1, 40),
        set = function(v) S.SetValue("macroresize.addTextY", v); LayoutAfter() end })
    -- 水平布局：每行宏数 / 图标行数 同行，两行式滑动条。
    S.SideBySide({
        { kind = "Range", key = "macroresize.horizontal.buttonCols", label = L.RESIZE_COLS_H, min = 6, max = 12, step = 1,
          sliderLayout = "stacked", desc = Tip("RESIZE_COLS_DESC", 6, 12, 8, 6, 12, 6),
          set = function(v) S.SetValue("macroresize.horizontal.buttonCols", v); LayoutAfter() end },
        { kind = "Range", key = "macroresize.horizontal.buttonRows", label = L.RESIZE_ROWS_H, min = 3, max = 12, step = 1,
          sliderLayout = "stacked", desc = Tip("RESIZE_ROWS_DESC", 3, 12, 4, 3, 12, 8),
          set = function(v) S.SetValue("macroresize.horizontal.buttonRows", v); LayoutAfter() end },
    }, { 1, 1 })

    S.Subheading(L.SECTION_SEARCH)
    S.SideBySide({
        { kind = "Toggle", key = "macrosearch.enabled", label = L.SEARCH_ENABLE, desc = Tip("SEARCH_HINT"),
          set = function(v) S.SetValue("macrosearch.enabled", v); SearchAfter() end },
        { kind = "Toggle", key = "macrosearch.includeBody", label = L.SEARCH_BODY, desc = Tip("SEARCH_HINT"),
          set = function(v) S.SetValue("macrosearch.includeBody", v); SearchAfter() end },
    }, { 1, 1 })
    S.ExecuteRow({
        { label = L.BTN_RESET_LAYOUT or "Reset layout", onClick = function()
            local mode = (ns.MacroUIResize and ns.MacroUIResize.GetMode and ns.MacroUIResize.GetMode()) or "vertical"
            local d = ns.defaults.settings.macroresize
            local key = "macroresize." .. mode
            local p = ns.db.settings
            p.macroresize[mode] = ns.CopyTable(d[mode])
            if mode == "vertical" then p.macroresize.addTextY = d.addTextY end
            LayoutAfter()
            ns.RefreshSettings()
        end },
    })
end

-- ============ 页 2：自动宏 ============
local function BuildAutoPage()
    S.Subheading(L.SECTION_PREFIX)
    -- 启用自动宏 / 启用宏名前缀 / 前缀字符 三项同行。
    S.SideBySide({
        { kind = "Toggle", key = "automacro.enabled", label = L.ENABLE_AUTOMACRO, desc = Tip("HINT_PREFIX"),
          set = function(v) ApplyValue("automacro.enabled", v) end },
        { kind = "Toggle", key = "automacro.prefixEnabled", label = L.ENABLE_PREFIX, desc = Tip("ENABLE_PREFIX_DESC"),
          set = function(v) ApplyValue("automacro.prefixEnabled", v) end },
        { kind = "Edit", key = "automacro.prefixChar", label = L.PREFIX_CHAR, desc = Tip("HINT_PREFIX"),
          set = function(v) ApplyValue("automacro.prefixChar", v) end },
    }, { 1, 1, 1 })

    if Set then
        for _, typeKey in ipairs(Set.TYPE_ORDER) do
            local label = L[Set.TYPE_LABELS[typeKey]] or typeKey
            local prefix = "automacro." .. typeKey
            S.Subheading(label)
            S.SideBySide({
                { kind = "Toggle", key = prefix .. ".enabled", label = (L.ENABLE_TYPE or "%s"):format(label), desc = Tip("DESC_TYPE", label),
                  set = function(v) ApplyValue(prefix .. ".enabled", v) end },
                { kind = "Execute", label = L.BTN_RESET_MACRO or "Reset macro", onClick = function()
                    local d = ns.defaults and ns.defaults.settings.automacro[typeKey]
                    if not d or not ns.db then return end
                    local cfg = ns.db.settings.automacro[typeKey]
                    if not cfg then return end
                    cfg.base = d.base
                    cfg.body = d.body
                    if ns.AutoMacro and ns.AutoMacro.Refresh then ns.AutoMacro.Refresh() end
                    if ns.RefreshSettings then ns:RefreshSettings() end
                end },
            }, { 3, 1 })
            -- 宏名：无标题，整行填满，空内容时原生 Instructions 显示暗灰「宏名称」。
            S.Edit({ key = prefix .. ".base", noLabel = true, placeholder = L.NAME_TYPE or "Macro name",
                set = function(v) ApplyValue(prefix .. ".base", v) end })
            -- 宏体：灰色小字「宏命令内容」标题在框上方。
            S.Multiline({ key = prefix .. ".body", label = L.LABEL_MACRO_COMMAND or "Macro commands",
                labelSmall = true, labelColor = { 0.72, 0.72, 0.72, 1 }, height = 96,
                set = function(v) ApplyValue(prefix .. ".body", v) end })
            S.Note(BodyDesc(typeKey))
        end
    end
end

-- ============ 页 3：导入/导出 ============
local pendingImportData
local exportText, importText, importStatus = "", "", ""
local importDisabled = true
local exportEdit, importEdit
local exportPlain = false   -- 「导出为明文」勾选，默认取消（Base64）

local function ShareErr(err) return L[err] or tostring(err) end

local function BuildImportExportPage()
    S.Note(L.EXPORT_HINT or "")
    S.Multiline({ label = L.BTN_EXPORT or "Export", height = 80,
        get = function() return exportText end, set = function(v) exportText = v or "" end,
        onEditBox = function(edit) exportEdit = edit end })
    S.SideBySide({
        { kind = "Execute", label = L.BTN_EXPORT_GEN or "Generate export string", onClick = function()
            if not Set then return end
            local codec = ns.ConfigShare
            if not codec then ns:Print(ShareErr("SHARE_NO_CODEC")); return end
            local str, err = codec.Encode(Set.BuildExport(), Set.SHARE_SPEC, exportPlain)
            if str and exportEdit then
                exportText = str
                exportEdit:SetText(str)
                exportEdit:HighlightText()
                exportEdit:SetFocus()
                ns:Print(L.EXPORT_OK or "Export string generated (Ctrl+C).")
            else
                ns:Print("|cffff5555" .. ShareErr(err or "SHARE_ENCODE_FAILED"))
            end
        end },
        { kind = "Toggle", label = L.LABEL_EXPORT_PLAIN or "Export as plain text",
          get = function() return exportPlain end,
          set = function(v) exportPlain = v == true end },
    }, { 1, 3 })

    S.Note(L.IMPORT_HINT or "")
    S.Multiline({ label = L.IMPORT_BOX_LABEL or "Import string", height = 80,
        get = function() return importText end, set = function(v) importText = v or "" end,
        onEditBox = function(edit) importEdit = edit end,
        onTextChanged = function(edit, userChanged)
            if not userChanged then return end
            importText = edit:GetText()
            pendingImportData, importDisabled = nil, true
            if not Set then return end
            local codec = ns.ConfigShare
            local text = importText
            if text == "" then
                importStatus = ""
            elseif not codec then
                importStatus = "|cffff5555" .. ShareErr("SHARE_NO_CODEC")
            else
                -- 统一 API：自动识别明文 / Base64，兼容旧串。
                local data, err = codec.Decode(text, Set.SHARE_SPEC)
                if data then
                    pendingImportData, importDisabled = data, false
                    importStatus = "|cff44ff44" .. (L.IMPORT_VALID or "String is valid") .. "|r"
                else
                    importStatus = "|cffff5555" .. (L.IMPORT_INVALID or "Invalid string") .. ": " .. ShareErr(err)
                end
            end
            if ns.RefreshOptions then ns:RefreshOptions() end
        end })
    S.Execute({ label = L.BTN_IMPORT_DO or "Import macros", onClick = function()
        if not pendingImportData or not Set then return end
        if Set.ApplyPayload(pendingImportData) then
            ns:Print(L.MSG_IMPORT_OK or "Auto macros imported.")
            pendingImportData, importDisabled, importStatus, importText = nil, true, "", ""
            if importEdit then importEdit:SetText("") end
            if ns.RefreshOptions then ns:RefreshOptions() end
        else
            ns:Print("|cffff5555" .. (L.IMPORT_INVALID or "Invalid string"))
        end
    end })
    S.Note(function() return importStatus end)
end

local PAGE_BUILDERS = { resize = BuildResizePage, auto = BuildAutoPage, importexport = BuildImportExportPage }

-- ============ 窗口：统一走 adeUtilKit/SettingsUI/Window 碎片 ============
local win   -- S.Window.Create 返回对象；延迟到首次 Toggle 创建（需 ns.db 就绪）

local function EnsureWindow()
    if win then return end
    win = S.Window.Create({
        name = "AdeMacroAssistantSettings",
        addonName = addonName,
        pages = PAGES,
        initialPage = currentPage,
        onPageChange = function(key)
            currentPage = key
            local builder = PAGE_BUILDERS[key]
            if builder then builder() end
        end,
        onShow = function()
            -- ShowPage 原逻辑：Rebuild 已在 SelectPage 完成，此处留给业务刷新。
        end,
    })
end

function ns.RefreshSettings()
    if win then win:Refresh() end
end

function ns.Settings.Toggle()
    if not ns.db then ns:Init() end
    EnsureWindow()
    win:Toggle()
end

function ns.GetSettingsFrame() return win and win:GetFrame() end

ns.RefreshOptions = ns.RefreshSettings
