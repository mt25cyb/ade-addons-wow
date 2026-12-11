-- adeMinimapPlus / Modules/ButtonGroup/Init.lua — 按钮行组合入口
-- 消费 RowModes/RingButton/Buttons/Hover/FreeMove/Zoom/Compartment。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local BR = ns.ButtonGroup

local mod = ns.Modules.ButtonGroup or {}
ns.Modules.ButtonGroup = mod

function mod.Init()
    if ns.Modules.FreeMove and ns.Modules.FreeMove.Init then ns.Modules.FreeMove.Init() end
    if ns.Modules.Hover and ns.Modules.Hover.Init then ns.Modules.Hover.Init() end
    if ns.Modules.Zoom and ns.Modules.Zoom.Init then ns.Modules.Zoom.Init() end
    if ns.Modules.Compartment and ns.Modules.Compartment.Init then ns.Modules.Compartment.Init() end
end

function mod.Apply(s)
    if BR.EnsureButtons then BR.EnsureButtons() end
    -- b030：设置变更即时重刷环按钮尺寸（组按钮大小），再重排保持间距与贴边。
    for _, btn in pairs(BR.buttons or {}) do
        if btn.ApplyRingSize then btn.ApplyRingSize() end
    end
    -- 三条杠收纳触发按钮与组按钮外观同款，一起缩放。
    local toggle = ns.Collector and ns.Collector.collectorToggle
    if toggle and toggle.ApplyRingSize then toggle.ApplyRingSize() end
    if BR.PlaceRow and BR.OrderedButtons then BR.PlaceRow(BR.OrderedButtons()) end
    if ns.Modules.Hover and ns.Modules.Hover.Apply then ns.Modules.Hover.Apply() end
    if ns.Modules.Zoom and ns.Modules.Zoom.Apply then ns.Modules.Zoom.Apply(s) end
    if ns.Modules.Compartment and ns.Modules.Compartment.Apply then ns.Modules.Compartment.Apply(s) end
end

return mod
