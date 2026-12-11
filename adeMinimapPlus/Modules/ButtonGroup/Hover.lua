-- adeMinimapPlus / Modules/ButtonGroup/Hover.lua — 悬停显影（单功能）
-- 照 EUI 10.0.7 Layout.lua:489-589：鼠标移到微缩地图才显示额外按钮。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local BR = ns.ButtonGroup
local mod = {}
ns.Modules.Hover = mod

local timer
local ticker

local function Evaluate()
    local s = ns.db and ns.db.settings
    if not s then return end
    -- b036：指向小地图框架内「或」任一额外按钮本身都显示（原先只判小地图，
    -- 指向小地图外的额外图标时不显示）。extra 按钮有独立 OnEnter/OnLeave，
    -- 用 IsMouseOver 主动探测，避免只靠 Minimap 事件漏判。
    local over = Minimap:IsMouseOver(4, -4, -4, 4) == true
    if not over then
        for key, btn in pairs(BR.buttons or {}) do
            if key ~= "groupButton" and btn:IsShown() and btn:IsMouseOver() then
                over = true
                break
            end
        end
    end
    local show = not s.mouseoverExtraBtns or over
    for key, btn in pairs(BR.buttons or {}) do
        if key ~= "groupButton" then
            btn:SetAlpha(show and 1 or 0)
        end
    end
end

-- 额外按钮的 OnEnter/OnLeave 也触发评估（扩展了可悬停区域）。
local function HookExtra(btn)
    if btn._hoverHooked then return end
    btn._hoverHooked = true
    btn:HookScript("OnEnter", function()
        if timer then timer:Cancel() end
        Evaluate()
    end)
    btn:HookScript("OnLeave", function()
        if timer then timer:Cancel() end
        timer = C_Timer.NewTimer(0.12, Evaluate)
    end)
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
    -- 0.25s 兜底轮询：覆盖鼠标从额外按钮直接移到其它帧、事件未触发的情况，
    -- 防止「有时不会自动隐藏」。
    if not ticker then
        ticker = C_Timer.NewTicker(0.25, function()
            local s = ns.db and ns.db.settings
            if s and s.mouseoverExtraBtns then Evaluate() end
        end)
    end
end

function mod.Apply()
    for key, btn in pairs(BR.buttons or {}) do
        if key ~= "groupButton" then HookExtra(btn) end
    end
    Evaluate()
end

return mod
