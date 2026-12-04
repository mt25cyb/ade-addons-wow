-- adeMinimapPlus / Modules/Flyout/Scan.lua — 按钮扫描/过滤/tooltip 重定向（一比一复刻 Buttons.lua:184-210,268-366）
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local F = ns.Collector

local FOLIO_REPLACEMENT_BUTTONS = { "PlumberLandingPageMinimapButton" }
local collectorBlacklist = {
    MinimapZoomIn = true, MinimapZoomOut = true, MinimapBackdrop = true,
    GameTimeFrame = true, ExpansionLandingPageMinimapButton = true, AddonCompartmentFrame = true,
}
for _, name in ipairs(FOLIO_REPLACEMENT_BUTTONS) do collectorBlacklist[name] = true end

local collectorPinPatterns = {
    "^HandyNotes", "^TomTom", "^HereBeDragons", "^Questie", "^GatherMate", "^pin", "^Pin",
}
local function IsPinFrame(name)
    if not name then return false end
    for _, pat in ipairs(collectorPinPatterns) do if name:match(pat) then return true end end
    return false
end

-- tooltip 重定向（照 Buttons.lua:290-314）
local hooked = {}
function F.HookAddonBtnTT(btn)
    if hooked[btn] then return end
    hooked[btn] = true
    btn:HookScript("OnEnter", function(self)
        local gpt = F.Grow.Edge()
        for _, tt in ipairs({ _G.GameTooltip, _G.LibDBIconTooltip }) do
            if tt and tt:IsShown() and tt:GetOwner() == self then
                tt:ClearAllPoints()
                tt:SetPoint(gpt[1], self, gpt[2], gpt[3], gpt[4])
            end
        end
    end)
end

function F.GatherMinimapButtons()
    wipe(F.cachedAddonButtons)
    if not Minimap then return end
    local sources = { Minimap }
    if F.collectorPanel then sources[2] = F.collectorPanel end
    for _, source in ipairs(sources) do
        for _, child in ipairs({ source:GetChildren() }) do
            if not F.collectorOwnedFrames[child] then
                local name = child:GetName()
                if not collectorBlacklist[name] and not IsPinFrame(name) then
                    local isBtn = child:IsObjectType("Button") and name
                        and (not name:match("%d+$") or name:match("^LibDBIcon10_"))
                    local isLibDB = (not child:IsObjectType("Button")) and name and name:match("^LibDBIcon10_")
                    if isBtn or isLibDB then
                        local w = child:GetWidth() or 0
                        if w >= 20 or F._addonVisible[child] ~= nil then
                            if F._addonVisible[child] == nil then F._addonVisible[child] = child:IsShown() end
                            F.cachedAddonButtons[#F.cachedAddonButtons + 1] = child
                            F.HookAddonBtnTT(child)
                        end
                    end
                end
            end
        end
    end
    local solo, count = nil, 0
    for _, btn in ipairs(F.cachedAddonButtons) do
        if F._addonVisible[btn] ~= false then count = count + 1; solo = btn end
    end
    F._soloAddonButton = (count == 1) and solo or nil
end

function F.IsUngrouped(btn)
    -- 单按钮：不建收纳（照 Flyout.lua:126-134）
    if btn == F._soloAddonButton then return true end
    local s = ns.db and ns.db.settings
    if not s then return false end
    local ug = s.ungroupedButtons
    if type(ug) ~= "table" then return false end
    local name = btn:GetName()
    if not name then return false end
    local v = ug[name]
    if type(v) == "number" or v == true then return true end
    return false
end

function F.CollectCollectorButtons()
    local collected = {}
    for _, btn in ipairs(F.cachedAddonButtons) do
        if F._addonVisible[btn] ~= false and not F.IsUngrouped(btn) then
            collected[#collected + 1] = btn
        end
    end
    table.sort(collected, function(a, b)
        return F.GetMinimapButtonLabel(a):lower() < F.GetMinimapButtonLabel(b):lower()
    end)
    return collected
end

return F
