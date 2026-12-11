-- adeMinimapPlus / Modules/Flyout/Decorations.lua — 装饰剥离/还原与列表视图（一比一复刻 Flyout.lua:38-187）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local GetFFD = F.GetFFD

F.COLLECTOR_BTN_SIZE = 31  -- b026：与 MBB 同尺寸基准（原 24）
F.COLLECTOR_PADDING = 4
F.COLLECTOR_COLS = 6
F.COLLECTOR_NAME_GAP = 6

local MINIMAP_BTN_JUNK = {
    [136467] = true, [136430] = true, [136477] = true,
}
local MINIMAP_BTN_JUNK_PATH = {
    ["Interface\\Minimap\\MiniMap%-TrackingBorder"] = true,
    ["Interface\\Minimap\\UI%-Minimap%-Background"] = true,
    ["Interface\\Minimap\\UI%-Minimap%-ZoomButton%-Highlight"] = true,
}

--- 统一图标纹理识别：优先 btn.icon/btn.Icon（AAD 等单纹理），否则退回
--- GetRegions() 第一个可见且非 junk 纹理（Narcissus 的图标是 parentKey="Background"，
--- 无 icon/Icon 字段；MinimapButton.xml:78-86 实证）。保存/保护/还原必须指向同一纹理。
function F.FindIconRegion(btn)
    if not btn then return nil end
    local icon = btn.icon or btn.Icon
    if icon and icon.IsObjectType and icon:IsObjectType("Texture") then return icon end
    for _, region in ipairs({ btn:GetRegions() }) do
        if region:IsObjectType("Texture") and region:IsShown()
           and region:GetAlpha() > 0 and not F.IsJunkTexture(region) then
            return region
        end
    end
    return nil
end

function F.IsJunkTexture(region)
    if not region or not region.IsObjectType or not region:IsObjectType("Texture") then return false end
    local texID = region.GetTextureFileID and region:GetTextureFileID()
    if texID and MINIMAP_BTN_JUNK[texID] then return true end
    local texPath = region:GetTexture()
    if texPath and type(texPath) == "string" then
        for pattern in pairs(MINIMAP_BTN_JUNK_PATH) do
            if texPath:match(pattern) then return true end
        end
    end
    return false
end

function F.StripButtonDecorations(btn)
    local saved = F.collectorSavedRegions[btn]
    if not saved then
        saved = { junk = {} }
        for _, region in ipairs({ btn:GetRegions() }) do
            if F.IsJunkTexture(region) then
                saved.junk[#saved.junk + 1] = { region = region, alpha = region:GetAlpha(), shown = region:IsShown() }
            end
        end
        local hl = btn.GetHighlightTexture and btn:GetHighlightTexture()
        if hl and F.IsJunkTexture(hl) then
            saved.junk[#saved.junk + 1] = { region = hl, alpha = hl:GetAlpha(), shown = hl:IsShown() }
        end
        local icon = F.FindIconRegion(btn)
        if icon then
            local pts = {}
            for i = 1, icon:GetNumPoints() do pts[i] = { icon:GetPoint(i) } end
            saved.icon = icon; saved.iconPoints = pts; saved.iconTC = { icon:GetTexCoord() }
        end
        saved.btnW, saved.btnH = btn:GetWidth(), btn:GetHeight()
        F.collectorSavedRegions[btn] = saved
    end
    for _, info in ipairs(saved.junk) do
        info.region:SetAlpha(0)
        info.region:Hide()
    end
end

F.capturedButtons = F.capturedButtons or {}

--- 释放所有被收纳按钮（禁用收纳时调用）。
function F.ReleaseAllButtons()
    for btn in pairs(F.capturedButtons) do
        F.ReleaseButton(btn)
    end
end

--- 收纳前捕获完整外部状态（父级/锚点/strata/level/scale/拖拽/alpha），供 Release 还原。
--- 借鉴 MinimapButtonDrawer Core.lua:666-678 的 Capture/Release 对称设计。
function F.CaptureButtonPlacement(btn)
    local d = GetFFD(btn)
    if d.capturedPlacement then return end
    local pts = {}
    for i = 1, btn:GetNumPoints() do pts[i] = { btn:GetPoint(i) } end
    -- alpha：HideMinimapChild 会先把按钮 alpha 置 0，此时捕获到的 0 是「收纳导致」而非用户本意。
    -- 用 _addonVisible（收纳前记录的原始显隐）还原真实 alpha。
    local alpha = btn:GetAlpha()
    if alpha == 0 and F._addonVisible[btn] ~= false then alpha = 1 end
    F.capturedButtons[btn] = true
    d.capturedPlacement = {
        parent = btn:GetParent(),
        strata = btn:GetFrameStrata(), level = btn:GetFrameLevel(),
        scale = btn:GetScale(), alpha = alpha,
        movable = btn:IsMovable(),
        dragStart = btn:GetScript("OnDragStart"), dragStop = btn:GetScript("OnDragStop"),
        points = pts,
    }
end

-- b031：HidingBar 式全 void 守卫（HidingBar.lua:1240-1257,1337-1343 实证）。
-- 上次的选择性守卫漏掉 ClearAllPoints、非白名单参照、Show/Hide/SetSize 与
-- HidingBar unsetHooks 清除实例字段，ATT 仍能脱离；这里把插件可改位置/尺寸/
-- 层级/显隐的入口整体 no-op，按钮位置完全由收纳盒格位决定。
local VOID_METHODS = {
    "SetFrameStrata", "SetFixedFrameStrata", "SetFrameLevel", "SetFixedFrameLevel",
    "SetHitRectInsets", "ClearAllPoints", "StartMoving", "SetParent", "SetPoint",
    "SetAlpha", "SetIgnoreParentScale", "SetScale", "SetSize", "SetWidth", "SetHeight",
    "SetMotionScriptsWhileDisabled",
}
local function void() end

--- 自身布局通道：守卫期间用原生方法改父级/锚点/尺寸，不被自己的 void 拦。
--- 返回 base 元表方法表（与 HidingBar 用未改写 Frame 元表方法同款，HidingBar.lua:916,1492）。
function F.Native(btn)
    local mt = getmetatable(btn)
    return mt and mt.__index or nil
end

function F.InstallCollectorGuard(btn)
    if not btn or not F.collectorPanel then return end
    -- b053：Core.lua 的 HidingBar 式守卫已接管时不再重复安装（两套守卫会互相覆盖）。
    if F.btnParams and F.btnParams[btn] then return end
    local d = GetFFD(btn)
    if d.collectorGuard then return end
    local base = F.Native(btn)
    if not base then return end
    local guard = { base = base }
    for _, name in ipairs(VOID_METHODS) do
        guard[name] = btn[name]        -- 保存实例现值（可能已被 HidingBar void）
        btn[name] = void               -- b050：无条件覆盖（HidingBar.lua:1337-1339 同款）
    end
    -- b050：显隐所有权接管（HidingBar.lua:1260-1289 / MBB.lua:1892-1931）。
    -- 收纳期间按钮实际显隐由收纳盒全权决定：IsShown 恒 true；Show/Hide/SetShown
    -- 只记录宿主意图，不改实际状态——掐断 PSJ/ATT 的 Refresh→SetShown 复活/隐藏路径。
    d.collectorWantedShown = nil
    for _, name in ipairs({ "Show", "Hide", "SetShown", "IsShown" }) do
        guard[name] = btn[name]
    end
    btn.Show = function(self) local dd = GetFFD(self); dd.collectorWantedShown = true end
    btn.Hide = function(self) local dd = GetFFD(self); dd.collectorWantedShown = false end
    btn.SetShown = function(self, v) local dd = GetFFD(self); dd.collectorWantedShown = v and true or false end
    btn.IsShown = function() return true end
    d.collectorGuard = guard
end

--- b050：每个兜底周期把收纳按钮的完整状态复位到收纳盒决定值——
--- alpha=1、父级=宿主、锚点=格位、显示=是。HidingBar 靠事件即时重排，AMP 保留 ticker
--- 但改为「状态复核」而非只补 void，覆盖 HidingBar unsetHooks 后的每个窗口。
function F.VerifyCollectorGuard(btn)
    if not btn then return end
    local d = GetFFD(btn)
    if not d or not d.collectorGuard or not F.capturedButtons[btn] then return end
    local base = F.Native(btn)
    if not base then return end
    local host = F.GetCollectorHost()
    if btn:GetParent() ~= host and d.collectorX then
        base.SetParent(btn, host)
        base.ClearAllPoints(btn)
        base.SetPoint(btn, "TOPLEFT", host, "TOPLEFT", d.collectorX, d.collectorY)
    else
        -- 锚点复核：parent 对但被外部 SetPoint 拉走（ATT 症状）时回钉。
        local _, relTo = base.GetPoint(btn, 1)
        if d.collectorX and relTo and relTo ~= host then
            base.ClearAllPoints(btn)
            base.SetPoint(btn, "TOPLEFT", host, "TOPLEFT", d.collectorX, d.collectorY)
        end
    end
    if base.GetAlpha(btn) ~= 1 then base.SetAlpha(btn, 1) end
    if not base.IsShown(btn) then base.Show(btn) end
end

--- b032：守卫完整性校验——HidingBar unsetHooks 会把实例字段置 nil 恢复原生方法，
--- 但 d.collectorGuard 标记仍在；补装只看标记会漏。这里检查关键方法是否仍是 void。
function F.EnsureCollectorGuard(btn)
    if not btn or not F.collectorPanel then return end
    local d = GetFFD(btn)
    local base = F.Native(btn)
    -- b044：仅当按钮 parent 既不是 panel 也不是 content（真正脱离收纳系统，
    -- 如被外部 SetParent 到 Minimap）时才拉回；不按「当前宿主」判断，
    -- 避免列表/网格切换时与 Layout 的挂载竞争造成内容错乱。
    local parent = btn:GetParent()
    if base and parent ~= F.collectorPanel and parent ~= F.listContent
       and d.collectorX and F.capturedButtons[btn] then
        base.SetParent(btn, F.GetCollectorHost())
        base.ClearAllPoints(btn)
        base.SetPoint(btn, "TOPLEFT", F.GetCollectorHost(), "TOPLEFT", d.collectorX, d.collectorY)
    end
    if d.collectorGuard and btn.SetParent == void and btn.SetPoint == void then return end
    d.collectorGuard = nil                 -- 旧标记已失效，清掉后重装
    F.InstallCollectorGuard(btn)
end

--- 卸载守卫：把实例字段恢复为安装前的值（HidingBar 也靠置 nil 恢复元表方法）。
function F.RemoveCollectorGuard(btn)
    if not btn then return end
    local d = GetFFD(btn)
    local guard = d and d.collectorGuard
    if not guard then return end
    d.collectorGuard = nil
    for _, name in ipairs(VOID_METHODS) do btn[name] = guard[name] end
    for _, name in ipairs({ "Show", "Hide", "SetShown", "IsShown" }) do btn[name] = guard[name] end
    d.collectorWantedShown = nil
end

--- 释放收纳：把按钮还原到捕获时的父级与状态（B3）。
function F.ReleaseButton(btn)
    -- b053：Core 的 HidingBar 式守卫用 Core 的还原路径；否则走原 Decorations 路径。
    if F.btnParams and F.btnParams[btn] then
        F.CollectorUnsetHooks(btn)
        F.CollectorRestoreParams(btn)
        F.minimapButtons[btn] = nil
        return
    end
    F.RemoveCollectorGuard(btn)   -- b029：必须先卸守卫，否则下面的 SetParent/SetPoint 会被拦
    F.RestoreButtonDecorations(btn)
    if F.Masque then F.Masque.Unskin(btn) end
    local d = GetFFD(btn)
    local cap = d.capturedPlacement
    if not cap then return end
    d.capturedPlacement = nil
    F.capturedButtons[btn] = nil

    btn:SetParent(cap.parent)
    btn:ClearAllPoints()
    for _, pt in ipairs(cap.points) do
        btn:SetPoint(pt[1], pt[2], pt[3], pt[4], pt[5])
    end
    btn:SetFrameStrata(cap.strata)
    btn:SetFrameLevel(cap.level)
    btn:SetScale(cap.scale)
    btn:SetAlpha(cap.alpha)
    btn:SetMovable(cap.movable)
    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnDragStart", cap.dragStart)
    btn:SetScript("OnDragStop", cap.dragStop)
    F.ClearCollectorName(btn)
    d.collectorX, d.collectorY = nil, nil
end

function F.RestoreButtonDecorations(btn)
    local saved = F.collectorSavedRegions[btn]
    if not saved then return end
    for _, info in ipairs(saved.junk) do
        info.region:SetAlpha(info.alpha)
        if info.shown then info.region:Show() end
    end
    if saved.icon and saved.iconPoints then
        saved.icon:ClearAllPoints()
        for _, pt in ipairs(saved.iconPoints) do
            saved.icon:SetPoint(pt[1], pt[2], pt[3], pt[4], pt[5])
        end
        if saved.iconTC and #saved.iconTC >= 8 then saved.icon:SetTexCoord(unpack(saved.iconTC)) end
    end
    if saved.btnW and saved.btnH then btn:SetSize(saved.btnW, saved.btnH) end
    F.collectorSavedRegions[btn] = nil
end

function F.GetMinimapButtonLabel(btn)
    local name = btn:GetName() or ""
    return (name:gsub("^LibDBIcon10_", ""):gsub("^Lib_GPI_Minimap_", ""):gsub("_MinimapButton$", ""):gsub("MinimapButton$", ""):gsub("%-Minimap$", ""))
end

function F.ShowCollectorName(btn)
    local d = GetFFD(btn)
    local fs = d.collectorName
    if not fs then
        fs = btn:CreateFontString(nil, "OVERLAY")
        fs:SetTextColor(0.9, 0.9, 0.9)
        fs:SetWordWrap(false)
        fs:SetPoint("LEFT", btn, "RIGHT", F.COLLECTOR_NAME_GAP, 0)
        d.collectorName = fs
    end
    fs:SetFontObject("GameFontNormalSmall")
    fs:SetText(F.GetMinimapButtonLabel(btn))
    fs:Show()
    if not d.collectorHitRect then d.collectorHitRect = { btn:GetHitRectInsets() } end
    return fs:GetStringWidth()
end

function F.ClearCollectorName(btn)
    local d = GetFFD(btn)
    if d.collectorName then d.collectorName:Hide() end
    if d.collectorHitRect then
        local base = F.Native and F.Native(btn)
        local setInsets = (base and base.SetHitRectInsets) or btn.SetHitRectInsets
        setInsets(btn, unpack(d.collectorHitRect))
        d.collectorHitRect = nil
    end
end

return F
