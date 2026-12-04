-- adeMinimapPlus / Modules/ButtonGroup/Builtin/Vault.lua — 自建按钮：大宝库
-- 通过额外按钮 API 注册自己；tooltip 内容由本按钮提供，外观走 Modules/Tooltip/Template。
local ns = _G.adeMinimapPlus or {}
_G.adeMinimapPlus = ns
local mod = {}
ns.Modules.BuiltinVault = mod

local ACTIVITY_TYPES = { Raid = 3, Activities = 1, World = 6 }

local function GetActivities(activityType)
    if not C_WeeklyRewards or not C_WeeklyRewards.GetActivities then return nil end
    local acts = C_WeeklyRewards.GetActivities(activityType)
    if type(acts) ~= "table" or #acts == 0 then return nil end
    table.sort(acts, function(a, b)
        local ai, bi = a.index or 0, b.index or 0
        if ai == bi then return (a.threshold or 0) < (b.threshold or 0) end
        return ai < bi
    end)
    return acts
end

local function TokenColor(state)
    if state == "done" then return 0.176, 0.796, 0.349 end
    if state == "partial" then return 0.812, 0.592, 0.212 end
    return 0.58, 0.58, 0.58
end

local function BuildLine(label, activityType, isRaid)
    local acts = GetActivities(activityType)
    local parts = {}
    for i = 1, 3 do
        local a = acts and acts[i]
        local text, state = "-", "empty"
        if a then
            local th, prog = a.threshold or 0, a.progress or 0
            if th > 0 and prog >= th then
                state = "done"
                if isRaid then text = prog .. "/" .. th
                elseif (a.level or 0) > 0 then text = "+" .. a.level
                else text = prog .. "/" .. th end
            elseif th > 0 then
                text = prog .. "/" .. th
                state = prog > 0 and "partial" or "empty"
            end
        end
        local r, g, b = TokenColor(state)
        parts[#parts + 1] = string.format("|cff%02x%02x%02x%s|r",
            math.floor(r*255+0.5), math.floor(g*255+0.5), math.floor(b*255+0.5), text)
    end
    return label, table.concat(parts, "  ")
end

--- tooltip 内容（外观由模板负责）。
function mod.Tooltip(anchor)
    local T = ns.Tooltip
    if not T then return end
    local tt = T.Begin(anchor)
    T.Title(tt, ns.L and ns.L.TT_VAULT or "Great Vault", 0.9, 0.9, 0.9)
    local left, right = BuildLine("Raid", ACTIVITY_TYPES.Raid, true)
    T.DoubleLine(tt, left, right, 0.812, 0.592, 0.212, 1, 1, 1)
    left, right = BuildLine("Mythic+", ACTIVITY_TYPES.Activities, false)
    T.DoubleLine(tt, left, right, 0.812, 0.592, 0.212, 1, 1, 1)
    left, right = BuildLine("World", ACTIVITY_TYPES.World, false)
    T.DoubleLine(tt, left, right, 0.812, 0.592, 0.212, 1, 1, 1)
    T.Finish(tt)
end

local function OnClick()
    if C_AddOns.IsAddOnLoaded("Blizzard_WeeklyRewards") or C_AddOns.LoadAddOn("Blizzard_WeeklyRewards") then
        if WeeklyRewardsFrame then WeeklyRewardsFrame:SetShown(not WeeklyRewardsFrame:IsShown()) end
    end
end

function mod.Init()
    if not ns.RegisterExtraButton then return end
    ns.RegisterExtraButton({
        key = "greatVault", atlas = "greatVault-whole-normal", order = 10, addon = "adeMinimapPlus",
        onClick = OnClick, tooltip = mod.Tooltip,
    })
end
function mod.Apply() end

return mod
