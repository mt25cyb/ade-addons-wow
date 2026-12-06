-- adeMinimapPlus / Modules/Flyout/Decorations.lua — 装饰剥离/还原与列表视图（一比一复刻 Flyout.lua:38-187）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local GetFFD = F.GetFFD

F.COLLECTOR_BTN_SIZE = 24
F.COLLECTOR_PADDING = 4
F.COLLECTOR_COLS = 4
F.COLLECTOR_NAME_GAP = 6

local MINIMAP_BTN_JUNK = {
    [136467] = true, [136430] = true, [136477] = true,
}
local MINIMAP_BTN_JUNK_PATH = {
    ["Interface\\Minimap\\MiniMap%-TrackingBorder"] = true,
    ["Interface\\Minimap\\UI%-Minimap%-Background"] = true,
    ["Interface\\Minimap\\UI%-Minimap%-ZoomButton%-Highlight"] = true,
}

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
        local icon = btn.icon or btn.Icon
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

--- 释放收纳：把按钮还原到捕获时的父级与状态（B3）。
function F.ReleaseButton(btn)
    F.RestoreButtonDecorations(btn)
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
    return (name:gsub("^LibDBIcon10_", ""):gsub("^Lib_GPI_Minimap_", ""):gsub("_MinimapButton$", ""):gsub("MinimapButton$", ""))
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
        btn:SetHitRectInsets(unpack(d.collectorHitRect))
        d.collectorHitRect = nil
    end
end

return F
