-- adeMinimapPlus / Modules/Tooltip/Template.lua — tooltip 模板（单功能）
-- 只负责暴雪原生 GameTooltip 的通用外观/锚点/行渲染；内容由自建按钮提供。
-- 用法（自建按钮的 spec.tooltip 回调内）：
--   local tt = ns.Tooltip.Begin(anchor)          -- 设 owner + 清空 + 默认方向
--   ns.Tooltip.Title(tt, "标题")
--   ns.Tooltip.Line(tt, "文本", r, g, b)
--   ns.Tooltip.DoubleLine(tt, "左", "右", ...)
--   ns.Tooltip.Finish(tt)
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local T = {}
ns.Tooltip = T

local DEFAULT_SIDE = "left"

--- 弹出方向：优先 Collector.Grow.TT()（按按钮组定位），降级 left。
function T.Side()
    if ns.Collector and ns.Collector.Grow and ns.Collector.Grow.TT then
        return ns.Collector.Grow.TT()
    end
    return DEFAULT_SIDE
end

--- 开始 tooltip：设置 owner/清空行，返回 GameTooltip。
function T.Begin(anchor, side)
    if not anchor then return nil end
    GameTooltip:SetOwner(anchor, "ANCHOR_" .. string.upper(side or T.Side()))
    GameTooltip:ClearLines()
    return GameTooltip
end

function T.Title(tt, text, r, g, b)
    tt:AddLine(text, r or 0.9, g or 0.9, b or 0.9, true)
    return tt
end

function T.Line(tt, text, r, g, b, wrap)
    tt:AddLine(text, r or 1, g or 1, b or 1, wrap ~= false)
    return tt
end

function T.DoubleLine(tt, left, right, lr, lg, lb, rr, rg, rb, wrap)
    tt:AddDoubleLine(left, right, lr or 1, lg or 1, lb or 1, rr or 1, rg or 1, rb or 1, wrap == true)
    return tt
end

function T.Finish(tt) if tt then tt:Show() end end
function T.Hide() GameTooltip:Hide() end

return T
