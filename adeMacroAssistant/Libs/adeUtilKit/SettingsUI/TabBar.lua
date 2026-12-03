-- adeUtilKit / SettingsUI/TabBar.lua — 标题栏下方的选项页标签行
-- 高与标题栏一致（30px）；每个标签为带 1px 边框的独立按钮，
-- 三态：激活=白字 + 亮边框 + 底部白线；未激活=灰字 + 暗边框；指向=边框提亮 + 文字提亮。
-- 着色纪律：固定黑白灰，不随主题色变化；不做底色填充。
-- 只有 1 页时整行隐藏，调用方据 M.ShouldShow(pages) 把内容区上移 TAB_H 释放空间。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local S = ns.SettingsUI or {}
ns.SettingsUI = S
local M = {}
S.TabBar = M

local TAB_H = 30
local LEFT = 16
local GAP = 8
local PAD_X = 12
M.TAB_H = TAB_H

--- 标签行是否需要显示：页数 >= 2 才显示。
function M.ShouldShow(pages)
    return type(pages) == "table" and #pages >= 2
end

local function Paint(btn, state, selected)
    local label = btn.label
    local under = btn.underline
    if state == "hover" then
        btn:SetBackdropBorderColor(0.72, 0.72, 0.72, 1)
        label:SetTextColor(0.95, 0.95, 0.95, 1)
    elseif state == "active" then
        btn:SetBackdropBorderColor(1, 1, 1, 0.9)
        label:SetTextColor(1, 1, 1, 1)
    else
        btn:SetBackdropBorderColor(0.35, 0.35, 0.35, 1)
        label:SetTextColor(0.72, 0.72, 0.72, 1)
    end
    under:SetShown(selected)
    label:SetFontObject(selected and GameFontHighlightSmall or GameFontNormalSmall)
end

--- 在 parent 上创建标签行，锚 TOPLEFT/TOPRIGHT 在 y=-titleH 处。
---@param parent Frame
---@param pages table {{key=string,text=string}, ...}
---@param onSelect fun(key:string)|nil 选中回调（点击时触发；初始化不触发，由调用方显式 Select）
---@param titleH number|nil 标题栏高度，默认 30
---@return Frame|nil bar 单页时返回 nil（不建任何控件）
function M.Create(parent, pages, onSelect, titleH)
    if not M.ShouldShow(pages) then return nil end
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(TAB_H)
    bar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -(titleH or 30))
    bar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, -(titleH or 30))

    local buttons = {}
    local current

    local function StateOf(key)
        if key == current then
            local btn = buttons[key]
            return (btn and btn.hovered) and "hover" or "active"
        end
        local btn = buttons[key]
        return (btn and btn.hovered) and "hover" or "normal"
    end

    local function Refresh()
        for _, page in ipairs(pages) do
            local btn = buttons[page.key]
            Paint(btn, StateOf(page.key), page.key == current)
        end
    end

    local x = LEFT
    for _, page in ipairs(pages) do
        local btn = CreateFrame("Button", nil, bar, "BackdropTemplate")
        btn:SetHeight(TAB_H - 4)
        btn:SetPoint("TOPLEFT", bar, "TOPLEFT", x, -2)

        local label = btn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        label:SetPoint("LEFT", btn, "LEFT", PAD_X, 0)
        label:SetText(page.text or page.key)
        btn.label = label
        btn:SetWidth(label:GetStringWidth() + PAD_X * 2)

        -- 1px 边框走按钮自身 BackdropTemplate（固定黑白灰，不随主题色）
        btn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            tile = false, edgeSize = 1,
            insets = { left = 0, right = 0, top = 0, bottom = 0 },
        })
        btn:SetBackdropColor(0.06, 0.06, 0.06, 0.7)
        btn:SetBackdropBorderColor(0.35, 0.35, 0.35, 1)

        local under = btn:CreateTexture(nil, "OVERLAY")
        under:SetColorTexture(1, 1, 1, 0.9)
        under:SetHeight(1)
        under:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 1, 0)
        under:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -1, 0)
        btn.underline = under

        btn:SetScript("OnEnter", function() btn.hovered = true; Refresh() end)
        btn:SetScript("OnLeave", function() btn.hovered = false; Refresh() end)
        btn:SetScript("OnClick", function()
            current = page.key
            Refresh()
            if onSelect then onSelect(page.key) end
        end)

        buttons[page.key] = btn
        x = x + btn:GetWidth() + GAP
    end

    -- 只更新视觉：初始化与 Refresh 时不应触发 onSelect（否则会重建页面/递归）。
    function bar:Highlight(key)
        current = key
        Refresh()
    end
    -- 完整选中：更新视觉 + 触发回调（仅用户点击时调用）。
    function bar:Select(key)
        current = key
        Refresh()
        if onSelect then onSelect(key) end
    end
    bar:Highlight(pages[1].key)
    return bar
end

return M
