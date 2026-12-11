-- adeMinimapPlus / Modules/Flyout/HideTrack.lua — 隐藏按钮与意图跟踪（一比一复刻 Buttons.lua:212-265,375-387）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector

function F.HideMinimapChild(btn)
    F._suppressVisTrack = true
    -- 战斗中受保护帧 Hide() 被静默拦截；跳过并把真正 Hide 排到脱战。
    if InCombatLockdown() and btn:IsProtected() then
        F.QueueApplyAll()
    else
        btn:Hide()
    end
    btn:SetAlpha(0)
    F._suppressVisTrack = false
    if not F.addonButtonHooks[btn] then
        hooksecurefunc(btn, "Show", function(self)
            -- b038：已收纳按钮的 Show/Hide 由收纳盒全权决定，外部插件（ATT/LibDBIcon
            -- 的 PLAYER_LOGIN/LOADING_SCREEN_DISABLED）调用不能翻转 _addonVisible，
            -- 否则扫描时收时不收，表现为图标「未收纳状态」反复出现。
            if F.capturedButtons[self] then return end
            if not F._suppressVisTrack then
                if not (F.collectorPanel and F.collectorPanel:IsShown()) then
                    F._addonVisible[self] = true
                    F.InvalidateCollector()
                end
            end
            if InCombatLockdown() then return end
            if F.collectorPanel and F.collectorPanel:IsShown() then return end
            if F.IsUngrouped(self) then return end
            local s = ns.db and ns.db.settings
            if s and s.collectorEnabled ~= false and not F.collectorOwnedFrames[self] then
                self:SetAlpha(0)
            end
        end)
        hooksecurefunc(btn, "Hide", function(self)
            if F.capturedButtons[self] then return end   -- b038：同上，已收纳不受外部 Hide 影响
            if not F._suppressVisTrack then
                if F.collectorPanel and F.collectorPanel:IsShown() then
                    self:Show()
                    return
                end
                F._addonVisible[self] = false
                F.InvalidateCollector()
            end
        end)
        F.addonButtonHooks[btn] = true
    end
end

function F.HideAllMinimapButtons()
    F.GatherMinimapButtons()
    local collectorOpen = F.collectorPanel and F.collectorPanel:IsShown()
    for _, btn in ipairs(F.cachedAddonButtons) do
        if not F.IsUngrouped(btn) then
            -- b053：优先走 Core 的 HidingBar 式接管（装守卫+快照+reparent）。
            -- 已接管的按钮幂等跳过；未接管的（早期扫描/非 LibDBIcon）在此接管。
            if F.CollectorAddMButton and not F.btnParams[btn] then
                F.CollectorAddMButton(btn)
            elseif not F.btnParams[btn] then
                local parent = btn:GetParent()
                local inCollector = (parent == F.collectorPanel or parent == F.listContent)
                if not (collectorOpen and inCollector) then
                    F.HideMinimapChild(btn)
                end
            end
        end
    end
end

return F
