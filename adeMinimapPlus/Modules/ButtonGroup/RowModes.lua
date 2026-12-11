-- adeMinimapPlus / Modules/ButtonGroup/RowModes.lua — 按钮组定位/增长方向/整组圆周滑动（单功能）
-- 4 定位 × 2 方向映射到 EUI 8 模式（Flyout.lua:580-593）；半径固定原生贴边（Layout.lua:1085）。
-- 资料片按钮（含 Plumber 替换按钮）显示时，把它当作按钮组的一个槽位：组内按钮沿圆周遇到它的角度就跳过一槽。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local M = {}
ns.ButtonGroup = ns.ButtonGroup or {}
local BR = ns.ButtonGroup

-- EUI 8 模式表（保留作映射目标）
local MODES = {
    blUp    = { point = "BOTTOMRIGHT", rel = "BOTTOMLEFT",  dirX = 0,  dirY = 1,  arc = 225, arcDir = -1 },
    tlDown  = { point = "TOPRIGHT",    rel = "TOPLEFT",     dirX = 0,  dirY = -1, arc = 135, arcDir = 1 },
    brUp    = { point = "BOTTOMLEFT",  rel = "BOTTOMRIGHT", dirX = 0,  dirY = 1,  arc = 315, arcDir = 1 },
    trDown  = { point = "TOPLEFT",     rel = "TOPRIGHT",    dirX = 0,  dirY = -1, arc = 45,  arcDir = -1 },
    tlRight = { point = "BOTTOMLEFT",  rel = "TOPLEFT",     dirX = 1,  dirY = 0,  arc = 135, arcDir = -1 },
    trLeft  = { point = "BOTTOMRIGHT", rel = "TOPRIGHT",    dirX = -1, dirY = 0,  arc = 45,  arcDir = 1 },
    blRight = { point = "TOPLEFT",     rel = "BOTTOMLEFT",  dirX = 1,  dirY = 0,  arc = 225, arcDir = 1 },
    brLeft  = { point = "TOPRIGHT",    rel = "BOTTOMRIGHT", dirX = -1, dirY = 0,  arc = 315, arcDir = -1 },
}
BR.Modes = MODES

local ANCHOR_DEG = { TR = 45, BR = 315, BL = 225, TL = 135 }
local MODE_FOR = {
    TR = { cw = "trDown", ccw = "trLeft" },
    BR = { cw = "brLeft", ccw = "brUp" },
    BL = { cw = "blUp",   ccw = "blRight" },
    TL = { cw = "tlDown", ccw = "tlRight" },
}

function BR.GetMode()
    local s = ns.db and ns.db.settings
    local anchor = (s and s.btnGroupAnchor) or "BL"
    local dir = (s and s.btnGroupGrowDir) or "cw"
    local key = (MODE_FOR[anchor] and MODE_FOR[anchor][dir]) or "blUp"
    return MODES[key], ANCHOR_DEG[anchor] or 225
end

-- 原生插件按钮半径（照 Layout.lua:1085：mapW/2 + 5*(mapW/198)）
function BR.ArcRadius()
    local mapW = Minimap:GetWidth() or 140
    return mapW / 2 + 5 * (mapW / 198)
end

function BR.ArcPoint(btn, radius, degrees)
    local t = math.rad(degrees)
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", Minimap, "CENTER", radius * math.cos(t), radius * math.sin(t))
end

--- 资料片按钮（或 Plumber 替换按钮）当前是否显示。
function BR.IsFolioVisible()
    if ns.Modules.HideButtons and ns.Modules.HideButtons.IsFolioVisible then
        return ns.Modules.HideButtons.IsFolioVisible()
    end
    local btn = _G.ExpansionLandingPageMinimapButton
    return (btn and btn:IsShown()) or false
end

--- 读取资料片按钮（或 Plumber 替换按钮）相对小地图中心的角度（度，0=右，逆时针为正）。
--- 关键：用 GetCenter() 相对 Minimap:GetCenter() 的屏幕坐标差计算——与按钮的锚点形式无关。
--- 此前用 GetPoint(1) 且要求 CENTER/CENTER，Plumber/LibDBIcon 按钮锚点不符时返回 nil，
--- 导致「IsFolioVisible=true 但 folioDeg=nil」→ 避让整段被跳过（b008-b011 反复失效的根因）。
local function FolioButton()
    if ns.Modules.HideButtons then
        -- Plumber 优先：LibDBIcon 按钮（真实显示）→ XML 按钮。
        if ns.Modules.HideButtons.GetPlumberButton then
            local btn = ns.Modules.HideButtons.GetPlumberButton()
            if btn then return btn end
        end
    end
    local btn = _G.ExpansionLandingPageMinimapButton
    if btn and btn:IsShown() then return btn end
    return nil
end

local function FolioAngle()
    local btn = FolioButton()
    if not btn or not btn:IsShown() then return nil end
    if Minimap.GetCenter and btn.GetCenter then
        local mx, my = Minimap:GetCenter()
        local bx, by = btn:GetCenter()
        if mx and bx then
            return math.deg(math.atan2(by - my, bx - mx))
        end
    end
    -- 兜底：GetPoint 的 CENTER 偏移（部分按钮无 GetCenter 时）
    local p, rel, rp, x, y = btn:GetPoint(1)
    if p == "CENTER" and rp == "CENTER" and x and y then
        return math.deg(math.atan2(y, x))
    end
    return nil
end

--- 角度差（度），归一到 [-180,180]。
local function DeltaDeg(a, b)
    local d = a - b
    while d > 180 do d = d - 360 end
    while d < -180 do d = d + 360 end
    return d
end

--- 按按钮组定位/方向/整组角度偏移放置所有按钮。
--- 资料片按钮显示时：把它当作组内一个槽位，组内按钮沿圆周遇到它的角度就跳过一槽（插入式避让）。
function BR.PlaceRow(buttons)
    local s = ns.db and ns.db.settings
    local mode, baseDeg = BR.GetMode()
    local radius = BR.ArcRadius()
    local offset = (s and s.groupAngleOffset) or 0
    local gap = (s and s.btnRowSpacing) or 0
    -- b030：槽位步长随组按钮大小变化（原写死 31），间距设置才与按钮尺寸同步。
    local stepPx = (ns.Collector and ns.Collector.GroupButtonSize and ns.Collector.GroupButtonSize()) or 31
    local stepDeg = (stepPx + gap) / radius * 180 / math.pi
    -- 资料片按钮(42px) + 组按钮(31px) 半宽之和 = 36.5px，换算成角度即不重叠所需最小中心距。
    local folioDeg = BR.IsFolioVisible() and FolioAngle() or nil
    local clearDeg = folioDeg and ((42 + stepPx) / 2 / radius * 180 / math.pi) or 0

    -- 锚点按钮（三条杠）固定在起点；其余按钮沿增长方向逐个放置。
    -- 某按钮若与资料片按钮重叠，就把它推到资料片占位边界之外（folioDeg + arcDir*clearDeg），
    -- 后续按钮基于该「实际位置」继续累积——这样资料片角度落在槽位之间也能正确避让，
    -- 且每个按钮离资料片恰好 clearDeg，不多留空位。
    local arcDeg = baseDeg + offset
    local index = 0
    for _, btn in ipairs(buttons) do
        if btn:IsShown() then
            if index > 0 and folioDeg and math.abs(DeltaDeg(arcDeg, folioDeg)) < clearDeg then
                arcDeg = folioDeg + mode.arcDir * clearDeg
            end
            BR.ArcPoint(btn, radius, arcDeg)
            arcDeg = arcDeg + mode.arcDir * stepDeg
            index = index + 1
        end
    end
end

return M
