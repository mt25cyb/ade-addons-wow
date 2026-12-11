-- adeMinimapPlus / Modules/Collector/Core.lua — HidingBar 核心收纳机制复刻（b053）
-- 只复刻小地图按钮收纳核心；UI/配置/排序/排除/额外抓取等暂不引入。
-- 依据：_temp/_Minimap/HidingBar/HidingBar.lua（行号见各段注释）。
-- 原生通道：HidingBar 自身是 FRAME，用 hb.Method(btn,...) 绕过实例 void；
-- AMP 的 F 是普通 table，改用 F.Native(btn).Method(btn,...)（Decorations.lua:123-126）。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector

local VOID_METHODS = {
    "SetFrameStrata", "SetFixedFrameStrata", "SetFrameLevel", "SetFixedFrameLevel",
    "SetHitRectInsets", "ClearAllPoints", "StartMoving", "SetParent", "SetPoint",
    "SetAlpha", "SetIgnoreParentScale", "SetScale", "SetSize", "SetWidth", "SetHeight",
    "SetMotionScriptsWhileDisabled",
}
local function void() end
local function native(btn, name)
    local base = F.Native(btn)
    return base and base[name] or nil
end

-- 意图写入器（HB.lua:1260-1269）：只记录 isShown 意图，不改实际显隐。
local function SetShown(btn, show)
    local p = F.btnParams[btn]
    if not p or p.isShown == show then return end
    p.isShown = show and true or false
end

-- Show/Hide 转调受控 SetShown（HB.lua:1272-1279）。
local function Show(btn) btn:SetShown(true) end
local function Hide(btn) btn:SetShown(false) end

-- 决策器 + 原生强制落地（HB.lua:1282-1289）：每次读 IsShown 都把真实显隐对齐到收纳盒决定。
local function IsShown(btn)
    local show = true   -- 收纳即显示（HB 默认 btnData 为空 → show=true）
    local setShownNative = native(btn, "SetShown")
    if setShownNative then setShownNative(btn, show) end
    return show
end

-- 掐断动画与拖拽脚本（HB.lua:1292-1313）。
local function CreateAnimationGroup(self, ...)
    local group = native(self, "CreateAnimationGroup")(self, ...)
    group.Play, group.Restart = void, void
    return group
end
local function SetScript(self, event, func, ...)
    event = event and event:lower() or ""
    local m = native(self, "SetScript")
    if func == nil or (event ~= "ondragstart" and event ~= "ondragstop") then
        m(self, event, func, ...)
    end
end
local function HookScript(self, event, ...)
    event = event and event:lower() or ""
    if event ~= "ondragstart" and event ~= "ondragstop" then
        local m = native(self, "HookScript")
        if m then m(self, event, ...) end
    end
end

--- 装守卫（HB.lua:1316-1346）：void 全部写方法 + 受控显隐 + 掐断动画/拖拽。
function F.CollectorSetHooks(btn)
    F.btnParams[btn] = F.btnParams[btn] or { isShown = true }
    btn.CreateAnimationGroup = CreateAnimationGroup
    for _, ag in ipairs({ btn:GetAnimationGroups() }) do
        local disable
        for _, anim in ipairs({ ag:GetAnimations() }) do
            if anim:GetTarget() == btn then
                local t = anim:GetObjectType()
                if t ~= "Animation" and t ~= "Rotation" then disable = true; break end
            end
        end
        if disable then
            ag:Stop(); ag.Play, ag.Restart = void, void
        end
    end
    for _, name in ipairs(VOID_METHODS) do btn[name] = void end
    btn.SetShown, btn.Show, btn.Hide, btn.IsShown = SetShown, Show, Hide, IsShown
    btn.SetScript, btn.HookScript = SetScript, HookScript
end

--- 卸守卫（HB.lua:1349-1364）：置 nil 恢复元表原生方法。
function F.CollectorUnsetHooks(btn)
    for _, name in ipairs(VOID_METHODS) do btn[name] = nil end
    btn.SetShown, btn.Show, btn.Hide, btn.IsShown = nil, nil, nil, nil
    btn.SetScript, btn.HookScript = nil, nil
    btn.CreateAnimationGroup = nil
end

--- 快照 + 强制收纳态（HB.lua:1418-1485，走 F.Native 通道）。
function F.CollectorSetParams(btn)
    local p = F.btnParams[btn] or {}
    F.btnParams[btn] = p
    local function g(name, ...) local m = native(btn, name); return m and m(btn, ...) or nil end
    local function s(name, ...) local m = native(btn, name); if m then m(btn, ...) end end
    p.isShown = true
    p.parent = g("GetParent")
    p.alpha = g("GetAlpha")
    p.scale = g("GetScale")
    p.strata = g("GetFrameStrata")
    p.level = g("GetFrameLevel")
    p.fixedFrameStrata = g("HasFixedFrameStrata")
    p.fixedFrameLevel = g("HasFixedFrameLevel")
    p.points = {}
    for i = 1, (g("GetNumPoints") or 0) do p.points[i] = { g("GetPoint", i) } end
    -- 强制收纳态（HB.lua:1472-1476）
    s("SetIgnoreParentScale", false)
    s("SetFixedFrameStrata", false)
    s("SetFixedFrameLevel", false)
    s("SetAlpha", 1)
    local w, h = g("GetWidth"), g("GetHeight")
    if w and h then s("SetSize", w, h) end
    return p
end

--- 还原（HB.lua:1488-1523）：先显隐→父级→alpha→缩放→层级→锚点（锚点必须最后）。
function F.CollectorRestoreParams(btn)
    local p = F.btnParams[btn]
    if not p then return end
    local function s(name, ...) local m = native(btn, name); if m then m(btn, ...) end end
    s("SetShown", p.isShown ~= false)
    if p.parent then s("SetParent", p.parent) end
    if p.alpha then s("SetAlpha", p.alpha) end
    if p.ignoreParentScale ~= nil then s("SetIgnoreParentScale", p.ignoreParentScale) end
    if p.scale then s("SetScale", p.scale) end
    if p.strata then s("SetFrameStrata", p.strata) end
    if p.level then s("SetFrameLevel", p.level) end
    if p.fixedFrameStrata ~= nil then s("SetFixedFrameStrata", p.fixedFrameStrata) end
    if p.fixedFrameLevel ~= nil then s("SetFixedFrameLevel", p.fixedFrameLevel) end
    s("ClearAllPoints")
    for _, pt in ipairs(p.points or {}) do s("SetPoint", unpack(pt)) end
    F.btnParams[btn] = nil
end

--- reparent 到收纳宿主（HB.lua:916-919，走原生通道绕过 void）。
function F.CollectorSetBtnParent(btn)
    -- b055：HidingBar 的 setBtnParent 依赖 bars 已由 updateBars 创建；AMP 早期
    -- collectorPanel 可能尚未创建，这里主动确保，不能跳过 reparent（否则按钮留在 Minimap）。
    if not F.collectorPanel and F.EnsureCollectorPanel then F.EnsureCollectorPanel() end
    local host = F.GetCollectorHost()
    if not host then return end
    local m = native(btn, "SetParent")
    if m then m(btn, host) end
end

--- 可点击性判定（HB.lua:1163-1166,1180-1191）。
local function hasClickScript(btn)
    if btn:HasScript("OnClick") and btn:GetScript("OnClick") then return true end
    if btn:HasScript("OnMouseUp") and btn:GetScript("OnMouseUp") then return true end
    if btn:HasScript("OnMouseDown") and btn:GetScript("OnMouseDown") then return true end
    local function walk(f)
        for _, child in ipairs({ f:GetChildren() }) do
            if child:HasScript("OnClick") and child:GetScript("OnClick") then return true end
            if child:HasScript("OnMouseUp") and child:GetScript("OnMouseUp") then return true end
            if child:HasScript("OnMouseDown") and child:GetScript("OnMouseDown") then return true end
            if walk(child) then return true end
        end
        return false
    end
    return walk(btn)
end

--- 接管一个按钮（HB.lua:1160-1202 addMButton + 1133-1141 ldbi_add 的主动接管）。
function F.CollectorAddMButton(btn)
    if not btn or F.btnParams[btn] then return false end
    if btn:IsProtected() then return false end
    if not hasClickScript(btn) then return false end
    F.CollectorSetHooks(btn)
    F.CollectorSetParams(btn)
    F.minimapButtons[btn] = true
    F.capturedButtons[btn] = true
    -- b056：接管时同步加入缓存——LayoutCollectorButtons 基于缓存构建，
    -- 否则 ldbi_add 直接接管的晚到按钮（ATT）不在缓存里、永远不显示。
    local cached = false
    for _, b in ipairs(F.cachedAddonButtons) do if b == btn then cached = true; break end end
    if not cached then F.cachedAddonButtons[#F.cachedAddonButtons + 1] = btn end
    if F._addonVisible[btn] == nil then F._addonVisible[btn] = true end
    F.CollectorSetBtnParent(btn)
    if F.InvalidateCollector then F.InvalidateCollector() end
    return true
end

--- 批量 reparent 已接管按钮到宿主（HidingBar.lua:666-676 updateMinimapButtons 同款）。
--- 关键：init 抓取时 bar 未建、reparent 被跳过；bar 建好后必须补做这一步。
function F.CollectorReparentAll()
    if not F.collectorPanel and F.EnsureCollectorPanel then F.EnsureCollectorPanel() end
    for btn in pairs(F.minimapButtons or {}) do
        F.CollectorSetBtnParent(btn)
    end
end

--- LibDBIcon_IconCreated 回调（HB.lua:1133-1141）：直接接管传入的 button，
--- 不检查 parent、不依赖重扫——ATT 等晚到按钮的根治点。
function F.CollectorLDBIAdd(_, button, name)
    local s = ns.db and ns.db.settings
    if not s or s.collectorEnabled == false then return end
    if not button or type(button) ~= "table" or not button.GetName then return end
    local bname = button:GetName() or ""
    if bname:match("^ADDON_HidingBar_") then return end   -- 排除 HidingBar 自建（HB.lua:14,1134）
    if F.CollectorAddMButton(button) then
        if F.collectorPanel and F.collectorPanel:IsShown() and F.BuildCollectorContents then
            F.BuildCollectorContents()
        end
    end
end
