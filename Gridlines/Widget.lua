-- Gridlines / Widget.lua — 命令编制时同步显示的可移动自绘组件
-- 手绘布局：左侧深灰方块（拖动柄）+ 4 个浅灰值按钮（16/32/64/128），1px 边框、深色粗体文字。
-- 尺寸为初版的 1/2；初始位置屏幕左上角；层级 TOOLTIP（最高）；位置保存完整锚点。
local addonName = ...
local ns = _G.Gridlines or {}
_G.Gridlines = ns
local W = {}
ns.Widget = W

local HANDLE_W = 16   -- 原 32
local BTN_W = 60      -- 原 88
local BTN_H = 30      -- 原 40
local GAP = 1         -- 1px 边框不缩（低于 1px 无意义）
local TEXT_HEIGHT = 12 -- 原 GameFontNormalLarge 约 15px，取一半
local TEXT_FLAG = ""
local SIZES = { 16, 32, 64, 128 }

local win
local buttons = {}

--- 保存完整锚点（point / relativeTo / relativePoint / x / y）。
--- 原实现只存 x/y、恢复时硬编码 BOTTOMLEFT，拖动后锚点语义一变就会错位或丢失。
local function SavePos()
    if not win then return end
    if type(GRIDLINES_DB) ~= "table" then return end
    local point, relativeTo, relativePoint, x, y = win:GetPoint()
    local relativeToName = "UIParent"
    if type(relativeTo) == "string" then
        relativeToName = relativeTo
    elseif relativeTo and type(relativeTo.GetName) == "function" then
        relativeToName = relativeTo:GetName() or "UIParent"
    end
    GRIDLINES_DB.widget = {
        point = point,
        relativeTo = relativeToName,
        relativePoint = relativePoint,
        x = x,
        y = y,
    }
end

local function RestorePos()
    local pos = GRIDLINES_DB and GRIDLINES_DB.widget
    if not pos or not pos.point or not pos.x or not pos.y then
        return false
    end
    local relativeTo = _G[pos.relativeTo] or UIParent
    win:SetPoint(pos.point, relativeTo, pos.relativePoint or pos.point, pos.x, pos.y)
    return true
end

local function MakeButton(parent, index, size)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(BTN_W, BTN_H)
    b:SetPoint("LEFT", index == 1 and win.handle or buttons[index - 1], "RIGHT", GAP, 0)
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                    edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    b:SetBackdropColor(0.78, 0.78, 0.78, 0.95)
    b:SetBackdropBorderColor(0.35, 0.38, 0.42, 0.6)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.text:SetPoint("CENTER")
    b.text:SetTextColor(0.05, 0.05, 0.05, 1)
    -- 加粗描边：保留字体对象自带字体文件，仅改字号与 flags（依据暴雪原生
    -- Blizzard_PTRFeedback_Frames.lua:120 的 SetFont(...,"OUTLINE, THICK") 写法）。
    local font = b.text:GetFont()
    b.text:SetFont(font, TEXT_HEIGHT, TEXT_FLAG)
    b.text:SetText(size .. "×" .. size)
    b:SetScript("OnClick", function()
        if ns.ApplySize then ns.ApplySize(size) end
    end)
    return b
end

local function Build()
    if win then return win end
    local totalW = HANDLE_W + GAP + #SIZES * (BTN_W + GAP)
    win = CreateFrame("Frame", "GridlinesWidget", UIParent, "BackdropTemplate")
    win:SetSize(totalW, BTN_H)
    win:SetFrameStrata("TOOLTIP")   -- 固定最高层
    win:SetFrameLevel(1000)
    win:SetClampedToScreen(true)
    win:SetMovable(true)

    -- 左侧拖动柄（深灰）
    win.handle = CreateFrame("Frame", nil, win, "BackdropTemplate")
    win.handle:SetSize(HANDLE_W, BTN_H)
    win.handle:SetPoint("LEFT")
    win.handle:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
                             edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    win.handle:SetBackdropColor(0.45, 0.47, 0.50, 0.95)
    win.handle:SetBackdropBorderColor(0.35, 0.38, 0.42, 0.8)
    win.handle:EnableMouse(true)
    win.handle:RegisterForDrag("LeftButton")
    win.handle:SetScript("OnDragStart", function() win:StartMoving() end)
    win.handle:SetScript("OnDragStop", function()
        win:StopMovingOrSizing()
        SavePos()
    end)
    -- 右键关闭网格绘线（左键仍用于拖动）
    win.handle:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" and ns.Hide then ns.Hide() end
    end)

    for i, size in ipairs(SIZES) do
        buttons[i] = MakeButton(win, i, size)
    end

    -- 初始位置：屏幕左上角；有存档则原样恢复（含锚点）
    if not RestorePos() then
        win:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 8, -8)
    end
    win:Hide()
    return win
end

function W.Show()
    Build():Show()
end

function W.Hide()
    if win then win:Hide() end
end

function W.Toggle()
    Build()
    if win:IsShown() then win:Hide() else win:Show() end
end

return W
