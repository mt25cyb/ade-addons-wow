-- adeMinimapPlus / Modules/ButtonGroup/Hover.lua — 悬停显影（单功能）
-- 照 EUI 10.0.7 Layout.lua:489-589：鼠标移到微缩地图才显示额外按钮。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local BR = ns.ButtonGroup
local mod = {}
ns.Modules.Hover = mod

local timer

local function Evaluate()
    local s = ns.db and ns.db.settings
    if not s then return end
    local show = not s.mouseoverExtraBtns or (Minimap:IsMouseOver(4, -4, -4, 4) == true)
    for key, btn in pairs(BR.buttons or {}) do
        if key ~= "groupButton" then
            btn:SetAlpha(show and 1 or 0)
        end
    end
end

function mod.Init()
    Minimap:HookScript("OnEnter", function()
        if timer then timer:Cancel() end
        Evaluate()
    end)
    Minimap:HookScript("OnLeave", function()
        if timer then timer:Cancel() end
        timer = C_Timer.NewTimer(0.12, Evaluate)
    end)
end

function mod.Apply() Evaluate() end

return mod
