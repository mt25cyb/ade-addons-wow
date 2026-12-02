-- adeUtilKit / Widgets/ColorSwatch.lua — 原生色块与勾选+色块同行。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.ADE_TimePanel or {}
local S = ns.SettingsUI
local ROW_H, SLIDER_H = S.ROW_H, S.SLIDER_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
local WIN_W = S.WIN_W
local ReadPath, SetValue = S.ReadPath, S.SetValue
local MakeLabel = S.MakeLabel
local AddRow, AddRefresh = S.AddRow, S.AddRefresh
local RowFor, ColX, ColW = S.RowFor, S.ColX, S.ColW
local FormatValue = S.FormatValue

--- 原生 ColorSwatchTemplate（自带三层方块与 hover 边框，Mixin 提供 SetColorRGB）。
function S._MakeColorSwatch(parent)
    local btn = CreateFrame("Button", nil, parent, "ColorSwatchTemplate")
    btn:RegisterForClicks("LeftButtonUp")
    btn.SetSwatchColor = function(self, r, g, b) self:SetColorRGB(r, g, b) end
    return btn
end

function S.Color(spec)
    local row = RowFor(spec, ROW_H)
    local colX, colW = ColX(spec), ColW(spec)
    MakeLabel(row, spec.label, colX, colW - 30)
    local swatch = S._MakeColorSwatch(row)
    swatch:SetPoint("LEFT", row, "LEFT", colX + colW - 20, 0)
    swatch:SetScript("OnClick", function() S._OpenColorPicker(spec.key) end)
    AddRefresh(row, function()
        local r, g, b = ns.Color.HexParts(ReadPath(spec.key))
        swatch:SetSwatchColor(r / 255, g / 255, b / 255)
        swatch:SetEnabled(not (spec.disabled and spec.disabled() == true))
    end)
end

--- 「<勾选框> 显示职业颜色 <颜色控件>」：勾选职业色时仅色块禁用，标签始终正常。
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
