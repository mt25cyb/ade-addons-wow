-- adeUtilKit / SettingsUI/ScrollContent.lua — 设置窗滚动内容区原语（单功能）
-- 只负责：ScrollFrameTemplate + ScrollUtil.InitScrollFrameWithScrollBar + content + Layout 排布。
-- 依据：12.x 手动布局滚动容器标准（ScrollFrameTemplate + InitScrollFrameWithScrollBar）。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local S = ns.SettingsUI or {}
ns.SettingsUI = S
local M = {}
S.ScrollContent = M

local WIN_W = S.WIN_W
local TITLE_H = 30

--- 创建滚动内容区。
---@param frame Frame 父窗口
---@param top number 顶边偏移（负数）
---@return table {scroll, content, Layout}
function M.Create(frame, top)
    local scroll = CreateFrame("ScrollFrame", nil, frame, "ScrollFrameTemplate", {
        scrollBarX = 8, scrollBarTopY = -2, scrollBarBottomY = 4,
        scrollBarHideIfUnscrollable = true,
    })
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, top)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -28, 12)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, scroll.ScrollBar)

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)

    -- 统一写入 S：所有行控件的锚点真源。
    S.frame, S.scroll, S.content = frame, scroll, content

    local obj = { scroll = scroll, content = content }

    function obj:Layout()
        content:SetWidth(WIN_W - 28)
        local y = -8
        for _, row in ipairs(S.rows) do
            row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
            row:SetPoint("RIGHT", content, "RIGHT", 0)
            y = y - row:GetHeight() - 4
        end
        content:SetHeight(math.max(1, -y + 8))
    end

    return obj
end

--- 顶边偏移统一规则：有 TabBar = TITLE_H + TAB_H + 6；无 = TITLE_H + 6。
function M.TopOffset(withTabBar)
    if withTabBar and S.TabBar then return -(TITLE_H + S.TabBar.TAB_H + 6) end
    return -(TITLE_H + 6)
end

return M
