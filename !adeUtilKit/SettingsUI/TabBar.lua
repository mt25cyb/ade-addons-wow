-- adeUtilKit / SettingsUI/TabBar.lua — 标题栏下方的极简选项页标签行
-- 高与标题栏一致（30px）；纯文本 + 1px 下划线，选中白字白线、未选中灰字，无底色填充。
-- 只有 1 页时整行隐藏，调用方据 M.ShouldShow(pages) 把内容区上移 TAB_H 释放空间。
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns
local S = ns.SettingsUI or {}
ns.SettingsUI = S
local M = {}
S.TabBar = M

local TAB_H = 30
local LEFT = 16
local GAP = 20
M.TAB_H = TAB_H

--- 标签行是否需要显示：页数 >= 2 才显示。
function M.ShouldShow(pages)
    return type(pages) == "table" and #pages >= 2
end

--- 在 parent 上创建标签行，锚 TOPLEFT/TOPRIGHT 在 y=-titleH 处。
---@param parent Frame
---@param pages table {{key=string,text=string}, ...}
---@param onSelect fun(key:string)
---@param titleH number|nil 标题栏高度，默认 30
---@return Frame|nil bar 单页时返回 nil（不建任何控件）
function M.Create(parent, pages, onSelect, titleH)
    if not M.ShouldShow(pages) then return nil end
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(TAB_H)
    bar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -(titleH or 30))
    bar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, -(titleH or 30))

    local buttons = {}
    local underline = bar:CreateTexture(nil, "ARTWORK")
    underline:SetColorTexture(1, 1, 1, 0.9)
    underline:SetHeight(1)

    local function Select(key)
        local x = LEFT
        for _, page in ipairs(pages) do
            local btn = buttons[page.key]
            local selected = page.key == key
            btn.label:SetFontObject(selected and GameFontHighlight or GameFontNormalSmall)
            btn.label:SetTextColor(selected and 1 or 0.72, selected and 1 or 0.72, selected and 1 or 0.72, 1)
            if selected then
                underline:ClearAllPoints()
                underline:SetPoint("LEFT", bar, "LEFT", x, 2)
                underline:SetWidth(btn.label:GetStringWidth())
            end
            x = x + btn.label:GetStringWidth() + GAP
        end
        if onSelect then onSelect(key) end
    end

    local x = LEFT
    for _, page in ipairs(pages) do
        local btn = CreateFrame("Button", nil, bar)
        btn:SetHeight(TAB_H - 2)
        local label = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        label:SetPoint("LEFT", btn, "LEFT", 0, 0)
        label:SetText(page.text or page.key)
        btn.label = label
        btn:SetScript("OnClick", function() Select(page.key) end)
        buttons[page.key] = btn
        local w = math.max(1, label:GetStringWidth())
        btn:SetPoint("TOPLEFT", bar, "TOPLEFT", x, -2)
        btn:SetWidth(w)
        x = x + w + GAP
    end

    function bar:Select(key) Select(key) end
    Select(pages[1].key)
    return bar
end

M.Create = M.Create
return M
