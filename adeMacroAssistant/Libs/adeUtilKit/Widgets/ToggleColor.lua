-- adeUtilKit / Widgets/ToggleColor.lua — 勾选+颜色组合行（消费 Checkbox + ColorSwatch 原语）
-- 「<勾选框> <标签> <颜色控件>」：勾选职业色时仅色块禁用，标签始终正常。
local ns = _G.adeMacroAssistant or {}
local S = ns.SettingsUI
local ROW_H = S.ROW_H
local ReadPath, SetValue = S.ReadPath, S.SetValue
local MakeLabel = S.MakeLabel
local AddRefresh = S.AddRefresh
local RowFor, ColX, ColW = S.RowFor, S.ColX, S.ColW

function S.ToggleColor(spec)
    local row = RowFor(spec, ROW_H)
    local colX, colW = ColX(spec), ColW(spec)
    local toggleKey, colorKey = spec.key, spec.colorKey
    local check = S._MakeCheckbox(row)
    check:SetPoint("LEFT", row, "LEFT", colX, 0)
    MakeLabel(row, spec.label, colX + 30, colW - 30 - 24)
    local swatch = S._MakeColorSwatch(row)
    swatch:SetPoint("RIGHT", row, "LEFT", colX + colW - 4, 0)
    check:SetScript("OnClick", function(self) SetValue(toggleKey, self:GetChecked() == true) end)
    swatch:SetScript("OnClick", function() S._OpenColorPicker(colorKey) end)
    AddRefresh(row, function()
        check:SetChecked(ReadPath(toggleKey) == true)
        local r, g, b = ns.Color.HexParts(ReadPath(colorKey))
        swatch:SetSwatchColor(r / 255, g / 255, b / 255)
        local disabled = check:GetChecked() == true or (spec.disabled and spec.disabled() == true)
        swatch:SetEnabled(not disabled)
    end)
end

return S
