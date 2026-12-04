-- adeMinimapPlus / Modules/ButtonGroup/FreeMove.lua — 按钮组自由移动（单功能）
-- 启用后只拖锚点按钮（三条杠），整组沿圆周滑动（只改 groupAngleOffset，半径固定贴边）。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local BR = ns.ButtonGroup
local mod = {}
ns.Modules.FreeMove = mod

local attached = false

local function Apply()
    if ns.ApplyAll then ns.ApplyAll() end
end

function mod.AttachToggle()
    if attached then return end
    local F = ns.Collector
    local btn = F and F.collectorToggle
    if not btn then return end
    attached = true
    btn:SetMovable(true)
    btn:SetClampedToScreen(false)

    local dragging, startMouseDeg
    local function OnUpdate(self)
        if not IsMouseButtonDown("LeftButton") then
            dragging = false
            self:SetScript("OnUpdate", nil)
            return
        end
        local es = self:GetEffectiveScale()
        local cx, cy = GetCursorPosition()
        cx, cy = cx / es, cy / es
        local mx, my = Minimap:GetCenter()
        if not mx then return end
        local mouseDeg = math.deg(math.atan2(cy - my, cx - mx))
        local delta = mouseDeg - startMouseDeg
        if delta > 180 then delta = delta - 360 end
        if delta < -180 then delta = delta + 360 end
        local s = ns.db and ns.db.settings
        if not s then return end
        s.groupAngleOffset = (s.groupAngleOffset or 0) + delta
        startMouseDeg = mouseDeg
        Apply()
    end

    btn:HookScript("OnMouseDown", function(self, button)
        local s = ns.db and ns.db.settings
        if button ~= "LeftButton" or not s or not s.groupFreeMove then return end
        dragging = true
        local es = self:GetEffectiveScale()
        local cx, cy = GetCursorPosition()
        cx, cy = cx / es, cy / es
        local mx, my = Minimap:GetCenter()
        startMouseDeg = math.deg(math.atan2(cy - my, cx - mx))
        self:SetScript("OnUpdate", OnUpdate)
    end)
    btn:HookScript("OnMouseUp", function(self, button)
        if button ~= "LeftButton" or not dragging then return end
        dragging = false
        self:SetScript("OnUpdate", nil)
    end)
end

function mod.Init()
    -- collectorToggle 在 Collector.Init 中创建；Core 的 Init 阶段已完成，这里可挂。
    mod.AttachToggle()
end

function mod.Apply()
    mod.AttachToggle()
end

return mod
