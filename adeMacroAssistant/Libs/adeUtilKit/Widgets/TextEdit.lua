-- adeUtilKit / Widgets/TextEdit.lua — 单行输入框（单功能，原生 InputBoxInstructionsTemplate）
-- 空内容时显示暗灰 Instructions；支持 SideBySide 同行（RowFor/ColX/ColW 按列宽动态布局）。
local ns = _G.adeMacroAssistant or {}
local S = ns.SettingsUI
local ROW_H = S.ROW_H
local ReadPath, SetValue = S.ReadPath, S.SetValue
local MakeLabel = S.MakeLabel
local AddRefresh = S.AddRefresh
local RowFor, ColX, ColW = S.RowFor, S.ColX, S.ColW

function S.Edit(spec)
    local row = RowFor(spec, ROW_H)
    local colX, colW = ColX(spec), ColW(spec)
    local labelW = spec.noLabel and 0 or math.min(200, math.floor(colW * 0.35))
    if not spec.noLabel then MakeLabel(row, spec.label, colX, labelW) end
    local box = CreateFrame("EditBox", nil, row, "InputBoxInstructionsTemplate")
    box:SetHeight(24)
    box:SetPoint("LEFT", row, "LEFT", spec.noLabel and colX or (colX + labelW + 8), 0)
    box:SetPoint("RIGHT", row, "LEFT", colX + colW - 6, 0)
    box:SetAutoFocus(false)
    box:SetMaxLetters(spec.maxLetters or 64)
    if spec.placeholder then box.Instructions:SetText(spec.placeholder) end
    local function Current()
        if spec.get ~= nil then return spec.get() end
        return ReadPath(spec.key)
    end
    local function Write()
        local v = box:GetText()
        if spec.set then spec.set(v) else SetValue(spec.key, v) end
    end
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus(); Write() end)
    box:SetScript("OnEscapePressed", function(self) self:SetText(Current() or ""); self:ClearFocus() end)
    box:SetScript("OnEditFocusLost", function() Write() end)
    AddRefresh(row, function()
        local disabled = spec.disabled and spec.disabled() == true
        box:SetEnabled(not disabled)
        box:SetText(Current() or "")
    end)
    if spec.onEditBox then spec.onEditBox(box) end
end

return S
