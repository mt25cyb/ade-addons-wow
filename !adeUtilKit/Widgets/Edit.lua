-- adeUtilKit / Widgets/Edit.lua — 单行 / 多行文本输入行（原生 InputBoxTemplate + ScrollFrame）
-- v7r2 新增碎片：adeMacroAssistant 的宏名前缀、宏名、宏体与导入导出字符串使用。
local ns = _G.ADE_TimePanel or {}
local S = ns.SettingsUI
local ROW_H = S.ROW_H
local LEFT, RIGHT = S.LEFT, S.RIGHT
local WIN_W = S.WIN_W
local ReadPath, SetValue = S.ReadPath, S.SetValue
local MakeLabel = S.MakeLabel
local AddRow, AddRefresh = S.AddRow, S.AddRefresh

--- 单行输入：标题 + 原生 InputBoxTemplate 编辑框同一行，失焦/回车写回。
function S.Edit(spec)
    local row = AddRow(ROW_H)
    local labelW = math.min(220, math.floor((WIN_W - 28) * 0.3))
    MakeLabel(row, spec.label, LEFT, labelW)
    local box = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    box:SetHeight(24)
    box:SetPoint("LEFT", row, "LEFT", LEFT + labelW + 14, 0)
    box:SetPoint("RIGHT", row, "RIGHT", -RIGHT, 0)
    box:SetAutoFocus(false)
    box:SetMaxLetters(spec.maxLetters or 64)
    local function Current()
        return spec.get and spec.get() or ReadPath(spec.key)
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

--- 多行输入：标题 + 可滚动 EditBox（原生 ScrollFrameTemplate）。
--- 失焦写回；onTextChanged(edit, userChanged) 供导入框实时校验。
function S.Multiline(spec)
    local h = spec.height or 80
    local row = AddRow(h + 26)
    MakeLabel(row, spec.label, LEFT, WIN_W - 28 - LEFT - RIGHT)
    local scroll = CreateFrame("ScrollFrame", nil, row, "ScrollFrameTemplate", {
        scrollBarX = 8, scrollBarTopY = -2, scrollBarBottomY = 2,
        scrollBarHideIfUnscrollable = true,
    })
    scroll:SetPoint("TOPLEFT", row, "TOPLEFT", LEFT, -22)
    scroll:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -RIGHT, 2)
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetWidth(scroll:GetWidth() - 22)
    edit:SetMinMaxHeight(0, 0)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject(GameFontNormalSmall)
    edit:SetJustifyV("TOP")
    edit:SetTextInsets(4, 4, 2, 2)
    scroll:SetScrollChild(edit)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, scroll.ScrollBar)

    local function Current()
        return spec.get and spec.get() or ReadPath(spec.key)
    end
    edit:SetScript("OnTextChanged", function(self, userChanged)
        if spec.onTextChanged then spec.onTextChanged(self, userChanged) end
    end)
    edit:SetScript("OnEditFocusLost", function(self)
        if spec.set then spec.set(self:GetText()) end
    end)
    AddRefresh(row, function()
        local disabled = spec.disabled and spec.disabled() == true
        edit:SetEnabled(not disabled)
        if not edit:HasFocus() then edit:SetText(Current() or "") end
    end)
    if spec.onEditBox then spec.onEditBox(edit) end
end
