-- adeMinimapPlus / Modules/Flyout/HideTrack.lua — 隐藏按钮与意图跟踪（一比一复刻 Buttons.lua:212-265,375-387）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector

local function HideMinimapChild(btn)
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
            if not (collectorOpen and btn:GetParent() == F.collectorPanel) then
                HideMinimapChild(btn)
            end
        end
    end
end

return F
