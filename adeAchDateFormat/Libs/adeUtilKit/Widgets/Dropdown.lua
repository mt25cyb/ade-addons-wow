-- adeUtilKit / Widgets/Dropdown.lua — 原生 12.x 下拉框与单选行（单功能）。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.adeAchDateFormat or {}
local S = ns.SettingsUI
local ROW_H, SLIDER_H = S.ROW_H, S.SLIDER_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
local WIN_W = S.WIN_W
local ReadPath, SetValue = S.ReadPath, S.SetValue
local MakeLabel = S.MakeLabel
local AddRow, AddRefresh = S.AddRow, S.AddRefresh
local RowFor, ColX, ColW = S.RowFor, S.ColX, S.ColW
local FormatValue = S.FormatValue

--- 原生 12.x 下拉框：SettingsDropdownWithButtonsTemplate（自带左右箭头 + WowStyle2）。
--- 安全边界：IncrementButton 26 宽、锚在 Dropdown 右缘 +4，容器右缘内缩 30。
--- labelText 为 nil 时不建标签（供 FontPair 两个下拉共用一列）。
local STEPPER_OVERHANG = 30
function S._MakeDropdown(row, colX, colW, spec, labelText)
    local labelW = 0
    if labelText then
        labelW = math.min(220, math.floor(colW * 0.3))
        MakeLabel(row, labelText, colX, labelW)
    end
    local control = CreateFrame("Frame", nil, row, "SettingsDropdownWithButtonsTemplate")
    control:SetPoint("LEFT", row, "LEFT", colX + labelW + (labelText and 14 or 0), 0)
    control:SetPoint("RIGHT", row, "LEFT", colX + colW - STEPPER_OVERHANG, 0)
    control:SetHeight(26)
    local dropdown = control.Dropdown
    dropdown:SetHeight(25)
    dropdown:ClearAllPoints()
    dropdown:SetPoint("LEFT", control, "LEFT", 30, 0)
    dropdown:SetPoint("RIGHT", control, "RIGHT", 0, 0)
    control.Label:SetText("")
    local function Current()
        if spec.get ~= nil then return spec.get() end
        return ReadPath(spec.key)
    end
    -- 字体项预览（对齐 v6 公共 UIKit 的 Widget/OptionRow.lua:384-415,494-498）：
    -- Font 对象必须在菜单外创建；initializer 内直接 SetFont 会静默失效（DBM 实证）。
    local previewFonts = {}
    local _, defaultFontSize = GameFontHighlightSmall:GetFont()
    local function PreviewFont(value)
        if type(spec.preview) ~= "function" then return nil end
        local info = spec.preview(value)
        if type(info) ~= "table" or not info.font then return nil end
        local name = "ADEKIT_PREVIEW_FONT_" .. tostring(spec.key or "x") .. "_" .. tostring(value):gsub("[^%w]", "_")
        local font = previewFonts[name]
        if not font then
            font = CreateFont(name)
            font:SetFont(info.font, info.size or defaultFontSize, info.flags or "")
            previewFonts[name] = font
        end
        return font
    end
    dropdown:SetupMenu(function(_, root)
        root:SetScrollMode(500)
        local items = type(spec.items) == "function" and spec.items() or spec.items or {}
        for _, item in ipairs(items) do
            local value = item.value
            local font = PreviewFont(value)
            -- 单项禁用：item.disabled 或 spec.itemDisabled(value) 返回 true 时该项不可选。
            local enabled = true
            if item.disabled ~= nil then enabled = not item.disabled
            elseif spec.itemDisabled then enabled = not spec.itemDisabled(value) end
            local radio = root:CreateRadio(item.text or tostring(value), function() return Current() == value end, function()
                if spec.set then spec.set(value) else SetValue(spec.key, value) end
            end, enabled)
            if font then
                radio:AddInitializer(function(button)
                    if button.fontString then button.fontString:SetFontObject(font) end
                end)
            end
        end
    end)
    AddRefresh(row, function()
        local disabled = spec.disabled and spec.disabled() == true
        dropdown:SetEnabled(not disabled)
        local items = type(spec.items) == "function" and spec.items() or spec.items or {}
        local current = Current()
        for _, item in ipairs(items) do
            if item.value == current then
                if dropdown.SetDefaultText then dropdown:SetDefaultText(item.text or tostring(current)) end
                break
            end
        end
    end)
end

function S.Select(spec)
    local row = RowFor(spec, ROW_H)
    S._MakeDropdown(row, ColX(spec), ColW(spec), spec, spec.label)
end
