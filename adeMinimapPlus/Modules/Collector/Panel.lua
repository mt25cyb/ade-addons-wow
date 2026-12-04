-- adeMinimapPlus / Modules/Flyout/Panel.lua — 飞出面板与网格布局（一比一复刻 Flyout.lua:198-566）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local GetFFD = F.GetFFD

local COLLECTOR_BTN_SIZE = F.COLLECTOR_BTN_SIZE
local COLLECTOR_PADDING = F.COLLECTOR_PADDING
local COLLECTOR_COLS = F.COLLECTOR_COLS
local COLLECTOR_NAME_GAP = F.COLLECTOR_NAME_GAP

function F.RaiseLateCollectorChildren(btn)
    if not F.collectorPanel or btn:GetParent() ~= F.collectorPanel then return end
    local combat = InCombatLockdown()
    local box = GetFFD(btn).ungroupBg
    local function raise(frame, level)
        for _, child in ipairs({ frame:GetChildren() }) do
            if child ~= box and not (combat and child:IsProtected()) then
                child:SetFrameStrata("DIALOG")
                child:SetFrameLevel(level)
                raise(child, level + 1)
            end
        end
    end
    raise(btn, F.collectorPanel:GetFrameLevel() + 6)
end

local function RepinCollectorButton(btn)
    if not F.collectorPanel or btn:GetParent() ~= F.collectorPanel then return end
    if InCombatLockdown() and btn:IsProtected() then return end
    local d = GetFFD(btn)
    if not d.collectorX then return end
    btn:ClearAllPoints()
    btn:SetPoint("TOPLEFT", F.collectorPanel, "TOPLEFT", d.collectorX, d.collectorY)
end

function F.MouseOverCollectorChild(panel)
    local focus = GetMouseFoci and GetMouseFoci()[1]
    while focus do
        if focus.IsForbidden and focus:IsForbidden() then return false end
        if focus == panel then return true end
        focus = focus:GetParent()
    end
    return false
end

local OLD_DROPDOWNS = { "DropDownList1", "L_DropDownList1" }
function F.AnyDropdownOpen()
    local mgr = Menu and Menu.GetManager and Menu.GetManager()
    if mgr and mgr.IsAnyMenuOpen and mgr:IsAnyMenuOpen() then return true end
    for i = 1, #OLD_DROPDOWNS do
        local list = _G[OLD_DROPDOWNS[i]]
        if list and list.IsShown and list:IsShown() then return true end
    end
    return false
end

function F.ShowAddonBtnBox(btn)
    local d = GetFFD(btn)
    if not d.ungroupBg then
        local ubg = CreateFrame("Frame", nil, btn)
        local ubgTex = ubg:CreateTexture(nil, "BACKGROUND")
        ubgTex:SetTexture("Interface\\Buttons\\WHITE8X8")
        ubgTex:SetVertexColor(0, 0, 0, 0.8)
        ubgTex:SetAllPoints(ubg)
        ubg:SetAllPoints(btn)
        d.ungroupBg = ubg
    end
    local ubg = d.ungroupBg
    ubg:SetFrameStrata(btn:GetFrameStrata())
    ubg:SetFrameLevel(btn:GetFrameLevel() - 1)
    ubg:Show()
end

function F.LayoutCollectorButtons()
    if not F.collectorPanel then return end
    local buttons = F.CollectCollectorButtons()
    if InCombatLockdown() then
        local kept = 0
        for i = 1, #buttons do
            local btn = buttons[i]
            if btn:IsProtected() then F.QueueApplyAll()
            else kept = kept + 1; buttons[kept] = btn end
        end
        for i = #buttons, kept + 1, -1 do buttons[i] = nil end
    end
    local count = #buttons
    if count == 0 then F.collectorPanel:SetSize(1, 1); return end

    local s = ns.db and ns.db.settings
    local btnSize = (s and s.addonBtnSize) or COLLECTOR_BTN_SIZE
    -- 暴雪样式：boxes=false → ring + margin 8
    local boxes = false
    local margin = boxes and COLLECTOR_PADDING or 8
    local names = s and s.collectorAsList
    local nameW = 0
    if names then
        for _, btn in ipairs(buttons) do nameW = math.max(nameW, F.ShowCollectorName(btn)) end
        nameW = math.ceil(nameW)
    end
    local cols = names and 1 or math.min(count, COLLECTOR_COLS)
    local rows = math.ceil(count / cols)
    local pw = margin * 2 + cols * btnSize + (cols - 1) * COLLECTOR_PADDING
    if names then pw = pw + COLLECTOR_NAME_GAP + nameW end
    local ph = margin * 2 + rows * btnSize + (rows - 1) * COLLECTOR_PADDING
    F.collectorPanel:SetSize(pw, ph)

    for i, btn in ipairs(buttons) do
        if not F.collectorSavedParents[btn] then
            local p1, rel, p2, ox, oy = btn:GetPoint(1)
            F.collectorSavedParents[btn] = {
                parent = btn:GetParent(), strata = btn:GetFrameStrata(),
                point = p1, relTo = rel, relPoint = p2, x = ox, y = oy,
            }
        end
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)
        local xOff = margin + col * (btnSize + COLLECTOR_PADDING)
        local yOff = -(margin + row * (btnSize + COLLECTOR_PADDING))

        btn:SetParent(F.collectorPanel)
        if btn.SetFixedFrameStrata then btn:SetFixedFrameStrata(false) end
        if btn.SetFixedFrameLevel then btn:SetFixedFrameLevel(false) end
        btn:SetFrameStrata("DIALOG")
        if btn.SetFixedFrameStrata then btn:SetFixedFrameStrata(true) end
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", F.collectorPanel, "TOPLEFT", xOff, yOff)
        btn:SetSize(btnSize, btnSize)
        local d = GetFFD(btn)
        d.collectorX, d.collectorY = xOff, yOff
        btn:RegisterForDrag()
        if not d.collectorShowHook then
            d.collectorShowHook = true
            btn:HookScript("OnShow", RepinCollectorButton)
        end
        F._suppressVisTrack = true
        btn:SetAlpha(1)
        btn:Show()
        F._suppressVisTrack = false
        btn:SetFrameLevel(F.collectorPanel:GetFrameLevel() + 5)
        if btn.SetFixedFrameLevel then btn:SetFixedFrameLevel(true) end
        F.StripButtonDecorations(btn)
        if names then btn:SetHitRectInsets(0, -(COLLECTOR_NAME_GAP + nameW), 0, 0)
        else F.ClearCollectorName(btn) end
        if not boxes and GetFFD(btn).ungroupBg then GetFFD(btn).ungroupBg:Hide() end
        if boxes and GetFFD(btn).collectorRing then GetFFD(btn).collectorRing:Hide() end
        if btn._ungroupRing then btn._ungroupRing:Hide() end
        for _, child in ipairs({ btn:GetChildren() }) do
            child:SetFrameStrata("DIALOG")
            child:SetFrameLevel(F.collectorPanel:GetFrameLevel() + 6)
        end
        if not GetFFD(btn).lateChildHook then
            GetFFD(btn).lateChildHook = true
            if btn:HasScript("OnClick") then btn:HookScript("OnClick", F.RaiseLateCollectorChildren) end
        end
        local icon = btn.icon or btn.Icon
        if not icon then
            for _, region in ipairs({ btn:GetRegions() }) do
                if region:IsObjectType("Texture") and region:IsShown()
                   and region:GetAlpha() > 0 and not F.IsJunkTexture(region) then
                    icon = region; break
                end
            end
        end
        if icon then
            local inset = boxes and 3 or 2
            icon:ClearAllPoints()
            icon:SetPoint("TOPLEFT", btn, "TOPLEFT", inset, -inset)
            icon:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -inset, inset)
            pcall(icon.SetTexCoord, icon, 0.05, 0.95, 0.05, 0.95)
        end
        if boxes then
            F.ShowAddonBtnBox(btn)
        else
            if not GetFFD(btn).collectorRing then
                local ring = btn:CreateTexture(nil, "OVERLAY", nil, 7)
                ring:SetAtlas("AdventureMap-combatally-ring")
                ring:SetPoint("TOPLEFT", btn, "TOPLEFT", -3, 3)
                ring:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 3, -3)
                GetFFD(btn).collectorRing = ring
            end
            GetFFD(btn).collectorRing:Show()
        end
    end
end

local _collectorBuilt = false

function F.EnsureCollectorPanel()
    if F.collectorPanel then return end
    local panel = CreateFrame("Frame", nil, UIParent)
    panel:SetFrameStrata("DIALOG")
    -- 12.x：WHITE8X8 + 四条 1px 边，不用 SetBackdrop。
    local bg = panel:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bg:SetVertexColor(0.1, 0.1, 0.1, 0.9)
    bg:SetAllPoints(panel)
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local e = panel:CreateTexture(nil, "BORDER")
        e:SetTexture("Interface\\Buttons\\WHITE8X8")
        e:SetVertexColor(0.3, 0.3, 0.3, 1)
        if side == "TOP" then
            e:SetPoint("TOPLEFT", panel, "TOPLEFT"); e:SetPoint("TOPRIGHT", panel, "TOPRIGHT"); e:SetHeight(1)
        elseif side == "BOTTOM" then
            e:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT"); e:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT"); e:SetHeight(1)
        elseif side == "LEFT" then
            e:SetPoint("TOPLEFT", panel, "TOPLEFT"); e:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT"); e:SetWidth(1)
        else
            e:SetPoint("TOPRIGHT", panel, "TOPRIGHT"); e:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT"); e:SetWidth(1)
        end
    end
    panel:SetClampedToScreen(true)
    F.collectorOwnedFrames[panel] = true
    panel:Hide()
    panel:HookScript("OnShow", function(self)
        self:SetScript("OnUpdate", function(m)
            if IsMouseButtonDown("LeftButton")
               and not m:IsMouseOver()
               and not (F.collectorToggle and F.collectorToggle:IsMouseOver())
               and not F.MouseOverCollectorChild(m)
               and not F.AnyDropdownOpen() then
                m:Hide()
            end
        end)
    end)
    panel:HookScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    F.collectorPanel = panel
end

function F.BuildCollectorContents()
    F.EnsureCollectorPanel()
    F.LayoutCollectorButtons()
    _collectorBuilt = true
end

function F.InvalidateCollector() _collectorBuilt = false end

function F.ShowCollectorPanel()
    F.EnsureCollectorPanel()
    local dir = F.Grow.Dir()
    local p = F.collectorPanel
    p:ClearAllPoints()
    if dir == "right" then
        p:SetPoint("BOTTOMLEFT", F.collectorToggle, "BOTTOMRIGHT", 2, 0)
    elseif dir == "up" then
        p:SetPoint("BOTTOMLEFT", F.collectorToggle, "TOPLEFT", 0, 2)
    elseif dir == "down" then
        p:SetPoint("TOPLEFT", F.collectorToggle, "BOTTOMLEFT", 0, -2)
    else
        p:SetPoint("BOTTOMRIGHT", F.collectorToggle, "BOTTOMLEFT", -2, 0)
    end
    p:Show()
    if not _collectorBuilt then F.BuildCollectorContents() end
end

function F.HideCollectorPanel() if F.collectorPanel then F.collectorPanel:Hide() end end

function F.ToggleCollectorPanel()
    if F.collectorPanel and F.collectorPanel:IsShown() then F.HideCollectorPanel() else F.ShowCollectorPanel() end
end

return F
