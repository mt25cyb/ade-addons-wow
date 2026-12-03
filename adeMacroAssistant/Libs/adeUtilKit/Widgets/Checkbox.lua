-- adeUtilKit / Widgets/Checkbox.lua — 原生 SettingsCheckboxTemplate 勾选行。
-- 碎片化单拷：从 v6 ADE_TimePanel 抽出，按需逐行加载。
local ns = _G.adeMacroAssistant or {}
local S = ns.SettingsUI
local ROW_H, SLIDER_H = S.ROW_H, S.SLIDER_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
local WIN_W = S.WIN_W
local ReadPath, SetValue = S.ReadPath, S.SetValue
local MakeLabel = S.MakeLabel
local AddRow, AddRefresh = S.AddRow, S.AddRefresh
local RowFor, ColX, ColW = S.RowFor, S.ColX, S.ColW
local FormatValue = S.FormatValue

--- 原生 SettingsCheckboxTemplate（四态 atlas + 禁用勾选态）。
--- 模板自带 HoverBackground 锚到 $parent.$parent 会整行高亮，这里禁用保留四态反馈。
function S._MakeCheckbox(parent)
    local check = CreateFrame("CheckButton", nil, parent, "SettingsCheckboxTemplate")
    check:SetSize(22, 22)
    if check.HoverBackground then
        check.HoverBackground:Hide()
        check.HoverBackground.Show = function() end
    end
    return check
end

function S.Toggle(spec)
    local row = RowFor(spec, ROW_H)
    local colX, colW = ColX(spec), ColW(spec)
    local check = S._MakeCheckbox(row)
    check:SetPoint("LEFT", row, "LEFT", colX, 0)
    local label = MakeLabel(row, spec.label, colX + 30, colW - 30)
    check:SetScript("OnClick", function(self)
        local value = self:GetChecked() == true
        if spec.set then spec.set(value) else SetValue(spec.key, value) end
    end)
    AddRefresh(row, function()
        local value
        if spec.get ~= nil then value = spec.get() else value = ReadPath(spec.key) end
        check:SetChecked(value == true)
        local disabled = spec.disabled and spec.disabled() == true
        check:SetEnabled(not disabled)
        label:SetFontObject(disabled and GameFontDisable or GameFontNormal)
    end)
end
