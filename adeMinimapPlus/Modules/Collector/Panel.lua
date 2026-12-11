-- adeMinimapPlus / Modules/Flyout/Panel.lua — 飞出面板与网格布局（一比一复刻 Flyout.lua:198-566）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector
local GetFFD = F.GetFFD

local COLLECTOR_BTN_SIZE = F.COLLECTOR_BTN_SIZE
local COLLECTOR_PADDING = F.COLLECTOR_PADDING
local COLLECTOR_COLS = F.COLLECTOR_COLS
local COLLECTOR_NAME_GAP = F.COLLECTOR_NAME_GAP

local listScroll                  -- b034：列表模式滚动容器（网格模式不用）

function F.RaiseLateCollectorChildren(btn)
    -- b046：切换瞬间设置已改但 parent 仍是旧宿主，panel/content 任一都算收纳中。
    local par = btn:GetParent()
    if not F.collectorPanel or (par ~= F.collectorPanel and par ~= F.listContent) then return end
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
    -- b046：切换瞬间设置已改但 parent 仍是旧宿主，panel/content 任一都算收纳中。
    local par = btn:GetParent()
    if not F.collectorPanel or (par ~= F.collectorPanel and par ~= F.listContent) then return end
    if InCombatLockdown() and btn:IsProtected() then return end
    local d = GetFFD(btn)
    if not d.collectorX then return end
    -- b031：守卫启动后 btn:ClearAllPoints/SetPoint 是 no-op，自身回钉必须走 base 原生方法。
    local base = F.Native and F.Native(btn)
    if base then
        base.ClearAllPoints(btn)
        base.SetPoint(btn, "TOPLEFT", F.GetCollectorHost(), "TOPLEFT", d.collectorX, d.collectorY)
    else
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", F.GetCollectorHost(), "TOPLEFT", d.collectorX, d.collectorY)
    end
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

--- b043：列表模式滚动容器——建在 collectorPanel 内部，panel 本身仍是 UIParent
--- 子帧，锚定/显隐/Clamp 全部不变；按钮挂在 content 上（F.GetCollectorHost 统一识别）。
--- 12.x 标准：ScrollFrameTemplate + ScrollUtil.InitScrollFrameWithScrollBar。
local function EnsureListScroll()
    if listScroll then return listScroll end
    local panel = F.collectorPanel
    local scroll = CreateFrame("ScrollFrame", nil, panel, "ScrollFrameTemplate", {
        -- 滚动条左边缘 = panel 右边缘 + scrollBarX；-20 使其整体落在 panel 内侧。
        scrollBarX = -20, scrollBarTopY = -6, scrollBarBottomY = 6,
        scrollBarHideIfUnscrollable = true,
    })
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
    -- b045：keyValues 的 scrollBarX 实测不生效（ScrollFrame_OnLoad 在 CreateFrame 期
    -- 已按模板默认定位），必须显式 SetPoint 把滚动条钉在 panel 内侧右缘。
    scroll.ScrollBar:ClearAllPoints()
    scroll.ScrollBar:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -4, -6)
    scroll.ScrollBar:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -4, 6)
    scroll:EnableMouseWheel(true)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, scroll.ScrollBar)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange()
        if range <= 0 then return end
        local cur = self:GetVerticalScroll()
        self:SetVerticalScroll(math.max(0, math.min(range, cur - delta * 24)))
    end)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    F.listContent = content
    F.collectorOwnedFrames[scroll] = true
    F.collectorOwnedFrames[content] = true
    listScroll = scroll
    return scroll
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
    -- b030：间距读设置（横纵同步），收纳盒尺寸随按钮大小/间距同步变化。
    local spacing = (s and s.collectorSpacing) or COLLECTOR_PADDING
    local margin = 8
    local names = s and s.collectorAsList
    local nameW = 0
    if names then
        for _, btn in ipairs(buttons) do nameW = math.max(nameW, F.ShowCollectorName(btn)) end
        nameW = math.ceil(nameW)
    end
    local cols = names and 1 or math.min(count, math.max(4, math.min(16, s and s.collectorCols or COLLECTOR_COLS)))
    local rows = math.ceil(count / cols)
    local pw = margin * 2 + cols * btnSize + (cols - 1) * spacing
    if names then pw = pw + COLLECTOR_NAME_GAP + nameW end
    local ph = margin * 2 + rows * btnSize + (rows - 1) * spacing
    -- b043：列表模式 panel=视口（限高 70% 屏），content=完整内容高；网格模式 panel=内容。
    local host = F.collectorPanel
    if names then
        local scroll = EnsureListScroll()
        local maxH = math.floor((UIParent:GetHeight() or 768) * 0.7)
        local viewH = math.min(ph, maxH)
        F.collectorPanel:SetSize(pw, viewH)
        F.listContent:SetSize(pw - 20, ph)  -- b044：给内侧滚动条留空间
        host = F.listContent
        scroll:SetVerticalScroll(0)
    else
        F.collectorPanel:SetSize(pw, ph)
    end

    for i, btn in ipairs(buttons) do
        -- b034：不再卸守卫——布局全程走 F.Native 元表原生方法，卸守卫只会制造裸奔窗口。
        F.CaptureButtonPlacement(btn)
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)
        local xOff = margin + col * (btnSize + spacing)
        local yOff = -(margin + row * (btnSize + spacing))

        -- b032：自身布局一律走元表原生方法，避免被 HidingBar/自身 void 拦住。
        local base = F.Native and F.Native(btn)
        local np = base and base.SetParent or btn.SetParent
        local nf = base and base.SetFrameStrata or btn.SetFrameStrata
        local nfl = base and base.SetFrameLevel or btn.SetFrameLevel
        local nc = base and base.ClearAllPoints or btn.ClearAllPoints
        local npt = base and base.SetPoint or btn.SetPoint
        local ns = base and base.SetSize or btn.SetSize
        local na = base and base.SetAlpha or btn.SetAlpha
        local nshow = base and base.Show or btn.Show
        local nffs = base and base.SetFixedFrameStrata or btn.SetFixedFrameStrata
        local nffl = base and base.SetFixedFrameLevel or btn.SetFixedFrameLevel
        local nhi = base and base.SetHitRectInsets or btn.SetHitRectInsets
        np(btn, host)
        if btn.SetFixedFrameStrata then nffs(btn, false) end
        if btn.SetFixedFrameLevel then nffl(btn, false) end
        nf(btn, "DIALOG")
        if btn.SetFixedFrameStrata then nffs(btn, true) end
        nc(btn)
        npt(btn, "TOPLEFT", host, "TOPLEFT", xOff, yOff)
        -- b023：统一按钮外层尺寸到收纳格（MBB 同款 SetSize），图标视觉尺寸由此一致；
        -- b025 实测等比缩放/四方锚定会致大小不一，已弃用，仅改外层、不碰内部图标。
        ns(btn, btnSize, btnSize)
        local d = GetFFD(btn)
        d.collectorX, d.collectorY = xOff, yOff
        btn:RegisterForDrag()
        if not d.collectorShowHook then
            d.collectorShowHook = true
            btn:HookScript("OnShow", RepinCollectorButton)
        end
        F._suppressVisTrack = true
        na(btn, 1)
        nshow(btn)   -- b050：走原生 Show，不受受控 Show（no-op）影响
        F._suppressVisTrack = false
        nfl(btn, F.collectorPanel:GetFrameLevel() + 5)
        if btn.SetFixedFrameLevel then nffl(btn, true) end
        F.StripButtonDecorations(btn)
        if names then nhi(btn, 0, -(COLLECTOR_NAME_GAP + nameW), 0, 0)
        else F.ClearCollectorName(btn) end
        if GetFFD(btn).ungroupBg then GetFFD(btn).ungroupBg:Hide() end
        if btn._ungroupRing then btn._ungroupRing:Hide() end
        if not GetFFD(btn).lateChildHook then
            GetFFD(btn).lateChildHook = true
            if btn:HasScript("OnClick") then btn:HookScript("OnClick", F.RaiseLateCollectorChildren) end
        end
        -- b025：遵循 MBB 策略——只统一按钮外层尺寸，绝不碰内部图标的
        -- texCoord / 锚点 / 遮罩 / 各插件原生绘制内容。外观差异交给可选 Masque。
        -- b023 的四方锚定会把不同内容占比的图标强行拉满格子，正是大小不一之源。
        -- b025：可选 Masque 皮肤（默认关闭，未安装 Masque 时静默跳过）。
        if F.Masque then F.Masque.Skin(btn) end
        -- A2 精简：去掉 ring 圆环装饰，统一背板即可。
        if not boxes and GetFFD(btn).ungroupBg then GetFFD(btn).ungroupBg:Hide() end
        if btn._ungroupRing then btn._ungroupRing:Hide() end
        -- b031：所有自身布局完成后再装守卫，守卫期任何外部 SetPoint/ClearAllPoints/
        -- SetParent/Show 等改位操作都是 no-op（HidingBar 同款），防止 ATT 脱离收纳。
        if F.InstallCollectorGuard then F.InstallCollectorGuard(btn) end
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
    -- A3：0.1s ticker 替代每帧 OnUpdate（借鉴 MinimapButtonDrawer），降开销。
    local closeTicker = nil
    panel:HookScript("OnShow", function(self)
        if closeTicker then return end
        closeTicker = C_Timer.NewTicker(0.1, function()
            if not self:IsShown() then return end
            if IsMouseButtonDown("LeftButton")
               and not self:IsMouseOver()
               and not (F.collectorToggle and F.collectorToggle:IsMouseOver())
               and not F.MouseOverCollectorChild(self)
               and not F.AnyDropdownOpen() then
                self:Hide()
            end
        end)
    end)
    panel:HookScript("OnHide", function()
        if closeTicker then closeTicker:Cancel(); closeTicker = nil end
        -- b047：不再显式 Hide listScroll——它是 panel 的内部子帧，panel 隐藏时
        -- 自然不显示；显式 Hide 后再次 Show panel 不会自动恢复，导致二次进列表只显背景。
    end)
    F.collectorPanel = panel
end

function F.BuildCollectorContents()
    F.EnsureCollectorPanel()
    -- b025：重建前先移除旧 Masque 绑定（可能来自关闭开关前的上一次构建）。
    if F.Masque and F.cachedAddonButtons then
        for _, btn in ipairs(F.cachedAddonButtons) do F.Masque.Unskin(btn) end
    end
    F.LayoutCollectorButtons()
    _collectorBuilt = true
end

function F.InvalidateCollector() _collectorBuilt = false end

function F.ShowCollectorPanel()
    F.EnsureCollectorPanel()
    local dir = F.Grow.Dir()
    local p = F.collectorPanel
    local gap = 2
    -- b024 锚点规则；b043 列表模式 ScrollFrame 在 panel 内部，锚定规则不变。
    local function AnchorTo(frame)
        frame:ClearAllPoints()
        if dir == "up" then
            frame:SetPoint("BOTTOM", F.collectorToggle, "TOP", 0, gap)
        elseif dir == "down" then
            frame:SetPoint("TOP", F.collectorToggle, "BOTTOM", 0, -gap)
        elseif dir == "left" then
            frame:SetPoint("TOPRIGHT", F.collectorToggle, "LEFT", -gap, 0)
        else -- right
            frame:SetPoint("TOPLEFT", F.collectorToggle, "RIGHT", gap, 0)
        end
    end
    -- b043：ScrollFrame 在 panel 内部，panel 始终按同一规则锚定；
    -- 列表/网格只切换内部 content 的挂载与 panel 尺寸，外层不再换 parent。
    if p:GetParent() ~= UIParent then p:SetParent(UIParent) end
    p:SetClampedToScreen(true)
    p:ClearAllPoints()
    AnchorTo(p)
    p:Show()
    -- b049：内部 scroll 的显隐跟随当前模式——网格模式必须 Hide，否则二次进网格
    -- 时列表残留的滚动条会留在框架上（b047 无条件 Show 引入的回归）。
    if listScroll then
        local s = ns.db and ns.db.settings
        if s and s.collectorAsList then listScroll:Show() else listScroll:Hide() end
    end
    if not _collectorBuilt then F.BuildCollectorContents() end
end

function F.HideCollectorPanel()
    if F.collectorPanel then F.collectorPanel:Hide() end
    -- b036：关闭后标记需重建——否则再开时沿用旧布局，按钮 alpha 停在 0（内容为空）。
    F.InvalidateCollector()
end

function F.ToggleCollectorPanel()
    if F.collectorPanel and F.collectorPanel:IsShown() then F.HideCollectorPanel() else F.ShowCollectorPanel() end
end

return F
