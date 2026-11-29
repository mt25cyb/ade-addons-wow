------------------------------------------------------------
-- ADE_TrackList 内置 UIKit / Function/FramePosition.lua — 公共拖动定位（b053）
--
-- 从 adeTimerHUD/Modules/FramePosition.lua（r061~r071）提取，供 ADE 系列复用。
-- 调用方：OF.FramePosition.Ratio/ScreenSize/Clamp/Apply/Save/Current/
--         ClampToScreen/BeginDrag/FinishDrag。
--
-- 坐标依据（真实来源）：
--   z-ref_wow-dev-doc/wow_API_wiki.gg/_2-1_Widget_API.md:77-83
--     GetRect 为未缩放坐标、GetScaledRect 才是缩放后坐标；
--   z-ref_retail_Interface_AddOns/CompassHUD/CompassHUD.lua:519-520,545,566-567
--     OnDragStop 存 GetLeft/GetBottom，UpdateHUDSettings 直接 SetPoint 回 offset，
--     两者同单位，证明 GetLeft/GetTop 是 frame 本地坐标。
--
-- 存档统一用 UIParent 坐标（x=中心 X、y=顶边 Y，不存锚点）：
--   ratio = frame eff ÷ UIParent eff（不能用 GetEffectiveScale，含 UIScale 会重复换算）；
--   Save 把 GetLeft/GetTop 与半宽一起乘 ratio，Apply 再除回 frame 本地 offset；
--   Clamp 只在 Save 端做，Apply 不钳（Build 期尺寸未定稿会误钳存档）。
--   BeginDrag/FinishDrag 是全插件唯一拖动起止入口：有存档走 Save，无存档原地钳回。
------------------------------------------------------------
local lib = ResolveATLNamespace("ADE_TrackList_UIKit")
if not lib then return end

local FP = {}
lib.FramePosition = FP

local MARGIN = 24

--- 相对 UIParent 的缩放比（SetPoint offset 的换算系数）
function FP.Ratio(frame)
    local eff, parent = frame:GetEffectiveScale(), UIParent:GetEffectiveScale()
    if not eff or not parent or parent <= 0 then return 1 end
    return eff / parent
end

--- 屏幕（UIParent 坐标）尺寸
function FP.ScreenSize(frame)
    local ratio = FP.Ratio(frame)
    return (frame:GetWidth() or 0) * ratio, (frame:GetHeight() or 0) * ratio
end

--- 钳制：x 中心按半宽对称、y 顶边按高度；返回钳制后的 x, top
function FP.Clamp(frame, x, top)
    local pw, ph = UIParent:GetWidth() or 0, UIParent:GetHeight() or 0
    local fw, fh = FP.ScreenSize(frame)
    if pw > 0 and fw > 0 then
        x = math.max(MARGIN - fw / 2, math.min(pw - MARGIN + fw / 2, x))
    end
    if ph > 0 and fh > 0 then
        top = math.max(MARGIN - fh, math.min(ph + MARGIN, top))
    end
    return x, top
end

--- 落点：按存档（中心 x / 顶边 y）SetPoint；返回落点的实际 x, top。
-- 不 Clamp：存档值已由 Save 端钳制；Build 期帧尺寸未定稿时钳制会误改存档。
function FP.Apply(frame, pos)
    local x, top = pos.x, pos.y
    local ratio = FP.Ratio(frame)
    local localX = x / ratio - (frame:GetWidth() or 0) / 2
    local localY = top / ratio - (frame:GetHeight() or 0)
    frame:ClearAllPoints()
    frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", localX, localY)
    return x, top
end

--- 存档：从当前位置算 UIParent 坐标的中心 x / 顶边 y 并钳制，写回 pos
function FP.Save(frame, pos)
    local ratio = FP.Ratio(frame)
    local x = ((frame:GetLeft() or 0) + (frame:GetWidth() or 0) / 2) * ratio
    local top = (frame:GetTop() or 0) * ratio
    pos.x, pos.y = FP.Clamp(frame, x, top)
    return pos.x, pos.y
end

--- 当前位置（UIParent 坐标的中心 x / 顶边 y），不写存档、不钳制
function FP.Current(frame)
    local ratio = FP.Ratio(frame)
    return ((frame:GetLeft() or 0) + (frame:GetWidth() or 0) / 2) * ratio,
        (frame:GetTop() or 0) * ratio
end

--- 无存档面板（详情/设置窗口）：拖动后原地钳回屏幕内
function FP.ClampToScreen(frame)
    if not frame then return end
    local x, top = FP.Current(frame)
    local cx, cy = FP.Clamp(frame, x, top)
    if math.abs(cx - x) < 0.5 and math.abs(cy - top) < 0.5 then return end
    FP.Apply(frame, { x = cx, y = cy })
end

--- 全库唯一拖动起止入口。
--   pos ~= nil → 结束拖动后 Save（统一 Clamp + UIParent 坐标回写存档）；
--   pos == nil → 无存档面板，结束拖动后原地钳回屏幕。
function FP.BeginDrag(frame)
    if frame then frame:StartMoving() end
end

function FP.FinishDrag(frame, pos)
    if not frame then return end
    frame:StopMovingOrSizing()
    if pos ~= nil then
        FP.Save(frame, pos)
    else
        FP.ClampToScreen(frame)
    end
end

return FP
