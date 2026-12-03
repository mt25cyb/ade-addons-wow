-- adeUtilKit / Widgets/MultiEdit.lua — 多行输入框（单功能，原生 InputScrollFrameTemplate）
-- 自带边框纹理、EditBox、Instructions、滚动条；标题在框上方；宽度 OnSizeChanged 后按原生 :90 重算。
local ns = _G.adeMacroAssistant or {}
local S = ns.SettingsUI
local ROW_H = S.ROW_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
local ReadPath = S.ReadPath
local AddRow, AddRefresh = S.AddRow, S.AddRefresh

function S.Multiline(spec)
    local h = spec.height or 80
    local row = AddRow(h + 30)
    local label = row:CreateFontString(nil, "ARTWORK", spec.labelSmall and "GameFontNormalSmall" or "GameFontNormal")
    label:SetPoint("TOPLEFT", row, "TOPLEFT", LEFT, 0)
    if spec.labelColor then label:SetTextColor(spec.labelColor[1], spec.labelColor[2], spec.labelColor[3], spec.labelColor[4] or 1) end
    label:SetText(spec.label or "")

    local scroll = CreateFrame("ScrollFrame", nil, row, "InputScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", row, "TOPLEFT", LEFT, -24)
    scroll:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -RIGHT, 2)
    if scroll.CharCount then scroll.CharCount:Hide() end
    local edit = scroll.EditBox
    local function ResizeEdit()
        local w = scroll:GetWidth()
        if not w or w <= 18 then return end
        edit:SetWidth(w - 18)
        if edit.Instructions then edit.Instructions:SetWidth(w) end
    end
    scroll:SetScript("OnSizeChanged", ResizeEdit)
    ResizeEdit()

    local function Current()
        if spec.get ~= nil then return spec.get() end
        return ReadPath(spec.key)
    end
    edit:SetText(Current() or "")
    edit:SetScript("OnEditFocusLost", function(self)
        if spec.set then spec.set(self:GetText()) end
    end)
    if spec.onTextChanged then
        local original = edit:GetScript("OnTextChanged")
        edit:SetScript("OnTextChanged", function(self, userChanged)
            if original then original(self, userChanged) end
            spec.onTextChanged(self, userChanged)
        end)
    end
    AddRefresh(row, function()
        local disabled = spec.disabled and spec.disabled() == true
        edit:SetEnabled(not disabled)
        if not edit:HasFocus() then edit:SetText(Current() or "") end
    end)
    if spec.onEditBox then spec.onEditBox(edit) end
end

return S
