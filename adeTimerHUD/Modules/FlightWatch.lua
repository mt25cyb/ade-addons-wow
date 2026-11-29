--[==[ adeTimerHUD / Modules/FlightWatch.lua — 坐飞行点 / 御龙术自动计时（规划 §三十一）
一比一移植 MiniTimer.lua:334-516、582-694、1728-1772：
  · TakeTaxiNode 钩子取起点/终点/途经点，UnitOnTaxi 轮询计时，按路线键记忆用时；
  · IsFlying 轮询御龙术，落地聊天提示（大字可选）；
  · 共用飞行条 TimerUI.flightBar；飞行地图 pin tooltip 挂 OnEnter 显示已知路线用时。
路线记忆存 `ADEDB_TIMERHUD.taxiRoutes`（账号级，Q4 确认）。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local FlightWatch = {}
ns.FlightWatch = FlightWatch

local L = ns.L or {}

local taxiTimerActive = false
local taxiDestName, taxiSrcName = "", ""
local taxiSrcMap, taxiDestMap = "", ""
local taxiWaypoints = {}
local taxiRouteKey = ""
local skyTimerActive, skyStart = false, 0
local skyCheckTimer, taxiCheckTimer = 0, 0
local tipTimer = 0

local function DB()
    return _G.ADEDB_TIMERHUD
end
local function Settings()
    return (ns.db and ns.db.settings) or {}
end

--- 去掉节点名后附的地图/区域名（MiniTimer.lua:349-357）
local function cleanNodeName(name)
    if not name or name == "" then return "" end
    local s = name
    local cm = string.find(s, "，") or string.find(s, ",")
    if cm then s = string.sub(s, 1, cm - 1) end
    local lp = string.find(s, "（")
    if lp then s = string.sub(s, 1, lp - 1) end
    return s
end

--- 提取节点名后附的地图名
local function getMapName(name)
    if not name or name == "" then return "" end
    local map = ""
    local cm = string.find(name, "，") or string.find(name, ",")
    if cm then
        map = string.sub(name, cm + 1)
        local m2 = string.find(map, "，") or string.find(map, ",")
        if m2 then map = string.sub(map, 1, m2 - 1) end
    else
        local lp = string.find(name, "（")
        if lp then
            local r2 = string.find(name, "）")
            if r2 then map = string.sub(name, lp + 1, r2 - 1) end
        end
    end
    return (map:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function cleanDisplay(s)
    if not s then return "" end
    local t, i, n = {}, 1, #s
    while i <= n do
        local b = string.byte(s, i)
        if b >= 0xE0 then t[#t + 1] = string.sub(s, i, i + 2); i = i + 3
        elseif b < 0x80 and b > 31 then t[#t + 1] = string.sub(s, i, i); i = i + 1
        else i = i + 1 end
    end
    return table.concat(t)
end

local function getCurTaxiSrcName()
    for i = 1, (NumTaxiNodes and NumTaxiNodes()) or 0 do
        if TaxiNodeGetType and TaxiNodeGetType(i) == "CURRENT" then
            local sn = TaxiNodeName and TaxiNodeName(i)
            if sn and sn ~= "" then return cleanNodeName(sn) end
        end
    end
    return ""
end

if hooksecurefunc then
    local ok = pcall(hooksecurefunc, "TakeTaxiNode", function(slot)
        if not slot then return end
        local n = TaxiNodeName and TaxiNodeName(slot)
        if n and n ~= "" then
            taxiDestName, taxiDestMap = cleanNodeName(n), getMapName(n)
        end
        taxiSrcName, taxiSrcMap = "", ""
        for i = 1, (NumTaxiNodes and NumTaxiNodes() or 0) do
            if TaxiNodeGetType and TaxiNodeGetType(i) == "CURRENT" then
                local sn = TaxiNodeName and TaxiNodeName(i)
                if sn and sn ~= "" then
                    taxiSrcName, taxiSrcMap = cleanNodeName(sn), getMapName(sn)
                end
                break
            end
        end
        taxiRouteKey = taxiSrcName .. "→" .. taxiDestName
        taxiWaypoints = {}
        if GetNumRoutes then
            local num = GetNumRoutes(slot)
            if num and num > 1 then
                for hop = 2, num do
                    local ws = TaxiGetNodeSlot and TaxiGetNodeSlot(slot, hop, true)
                    if ws then
                        local wn = TaxiNodeName and TaxiNodeName(ws)
                        if wn and wn ~= "" then taxiWaypoints[#taxiWaypoints + 1] = cleanNodeName(wn) end
                    end
                end
            end
        end
    end)
    if not ok then taxiDestName = "" end
end

local function AddTipLine(tip, text, r, g, b)
    tip:AddLine(" ")
    tip:AddLine(text, r, g, b)
end

local function HookTaxiTooltip(button)
    if not button or not GameTooltip then return end
    local slot = button.GetID and button.GetID()
    if not slot or slot <= 0 then return end
    if TaxiNodeGetType and TaxiNodeGetType(slot) ~= "REACHABLE" then return end
    local dname = TaxiNodeName and TaxiNodeName(slot)
    local srcName = getCurTaxiSrcName()
    if srcName == "" or not dname or dname == "" then return end
    local key = srcName .. "→" .. cleanNodeName(dname)
    local db = DB()
    local total = db and db.taxiRoutes and db.taxiRoutes[key]
    if total and total > 0 then
        AddTipLine(GameTooltip, (L.TIME_USED or "Time ") .. ns.DurationFormat.Text(total, false, false), 1, 0.82, 0.3)
    else
        AddTipLine(GameTooltip, L.NEW_ROUTE_TT or "New route time ???", 0.6, 0.6, 0.6)
    end
    GameTooltip:Show()
end

local function HookFlightTooltip(node)
    if not node or not node.taxiNodeData or not GameTooltip then return end
    local slot, dname = node.taxiNodeData.slotIndex, node.taxiNodeData.name
    if not slot or not dname or dname == "" then return end
    if node.taxiNodeData.state and Enum and Enum.FlightPathState
        and node.taxiNodeData.state ~= Enum.FlightPathState.Reachable then return end
    local srcName = getCurTaxiSrcName()
    if srcName == "" then return end
    local key = srcName .. "→" .. cleanNodeName(dname)
    local db = DB()
    local total = db and db.taxiRoutes and db.taxiRoutes[key]
    if total and total > 0 then
        AddTipLine(GameTooltip, (L.TIME_USED or "Time ") .. ns.DurationFormat.Text(total, false, false), 1, 0.82, 0.3)
    else
        AddTipLine(GameTooltip, L.NEW_ROUTE_TT or "New route time ???", 0.6, 0.6, 0.6)
    end
    GameTooltip:Show()
end

local function RefreshTaxiTooltipHooks()
    if not GameTooltip then return end
    if TaxiFrame and TaxiFrame:IsShown() then
        for i = 1, (NumTaxiNodes and NumTaxiNodes()) or 0 do
            local tb = _G["TaxiButton" .. i]
            if tb and not tb.__athook then
                tb:HookScript("OnEnter", function(self) HookTaxiTooltip(self) end)
                tb.__athook = true
            end
        end
    end
    if FlightMapFrame and FlightMapFrame.pinPools then
        local pool = FlightMapFrame.pinPools.FlightMap_FlightPointPinTemplate
        if pool and pool.EnumerateActive then
            for node in pool:EnumerateActive() do
                if node and not node.__athook then
                    node:HookScript("OnEnter", function(self) HookFlightTooltip(self) end)
                    node.__athook = true
                end
            end
        end
    end
end

local function TaxiStart()
    -- r039：飞行计时独立状态，不再重置/启动手动正计时
    ns.Stopwatch.FlightReset()
    ns.Stopwatch.FlightStart()
    taxiTimerActive = true
    local s = Settings().timer or {}
    if s.taxiWarn ~= false then
        local goMsg = (taxiDestName ~= "" and taxiDestName or (L.REGION or "this area")) .. (L.DEPART or "Departing")
        ns.TimerUI.ShowWarn(goMsg)
    end
    local db = DB()
    local total = db and db.taxiRoutes and db.taxiRoutes[taxiRouteKey]
    local timeStr = total and ((L.EST_TIME or "Est. time ") .. ns.DurationFormat.Text(total, false, false))
        or (L.NEW_ROUTE_UNKNOWN or "New route, time unknown")
    local wpStr = ""
    if #taxiWaypoints > 0 then
        wpStr = (L.WILL_PASS or ", via ") .. #taxiWaypoints .. (L.FLIGHT_POINTS or " flight points: ") .. table.concat(taxiWaypoints, "、")
    end
    local src = (taxiSrcName ~= "" and taxiSrcName or (L.REGION or "this area"))
        .. (taxiSrcMap ~= "" and (" (" .. cleanDisplay(taxiSrcMap) .. ")") or "")
    local dst = (taxiDestName ~= "" and taxiDestName or (L.DEST or "destination"))
        .. (taxiDestMap ~= "" and (" (" .. cleanDisplay(taxiDestMap) .. ")") or "")
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage((L.PREFIX or "TimerHUD: ") .. (L.FLYING_FROM or "Flying from ")
            .. src .. (L.FLYING_TO or " to ") .. dst .. "，" .. timeStr .. wpStr)
    end
end

local function TaxiArrive()
    taxiTimerActive = false
    ns.Stopwatch.FlightPause()
    local elapsed = ns.Stopwatch.FlightElapsed()
    local arriveMsg = (taxiDestName ~= "" and taxiDestName or (L.DEST or "destination"))
        .. (L.ARRIVED or "Arrived") .. (L.TIME_USED or "Time ") .. ns.DurationFormat.Text(elapsed, false, false)
    local s = Settings().timer or {}
    if s.taxiWarn ~= false then ns.TimerUI.ShowWarn(arriveMsg) end
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage((L.PREFIX or "TimerHUD: ") .. arriveMsg) end
    local db = DB()
    if db and taxiRouteKey ~= "" then
        db.taxiRoutes = db.taxiRoutes or {}
        db.taxiRoutes[taxiRouteKey] = elapsed
    end
    ns.TimerUI.FadeOutFlightBar()
    taxiDestName, taxiRouteKey, taxiSrcMap, taxiDestMap = "", "", "", ""
    taxiWaypoints = {}
    local ok = pcall(PlaySound, 888)
    if not ok then pcall(PlaySound, 8960) end
end

local function UpdateTaxiCheck()
    local onTaxi = UnitOnTaxi("player") or false
    if onTaxi and not taxiTimerActive then TaxiStart()
    elseif not onTaxi and taxiTimerActive then TaxiArrive() end
end

local function UpdateSkyridingCheck()
    if not IsFlying then return end
    local skyFlying = IsFlying("player") and not (UnitOnTaxi and UnitOnTaxi("player"))
    if skyFlying and not skyTimerActive then
        skyTimerActive = true
        skyStart = GetTime()
        local s = Settings().timer or {}
        if s.skyridingBar == false then ns.TimerUI.HideFlightBar() end
    elseif not skyFlying and skyTimerActive then
        skyTimerActive = false
        local used = GetTime() - skyStart
        local s = Settings().timer or {}
        if s.skyridingWarn == true then
            ns.TimerUI.ShowWarn((L.SKY_TIME or "Flight time ") .. ns.DurationFormat.Text(used, false, false))
        end
        if DEFAULT_CHAT_FRAME then
            DEFAULT_CHAT_FRAME:AddMessage((L.PREFIX or "TimerHUD: ") .. (L.SKY_TIME or "Flight time ")
                .. ns.DurationFormat.Text(used, false, false))
        end
        ns.TimerUI.FadeOutFlightBar()
    end
end

local events = CreateFrame("Frame")
events:SetScript("OnUpdate", function(_, elapsed)
    taxiCheckTimer = taxiCheckTimer + elapsed
    if taxiCheckTimer >= 0.2 then
        taxiCheckTimer = 0
        UpdateTaxiCheck()
    end
    skyCheckTimer = skyCheckTimer + elapsed
    if skyCheckTimer >= 0.3 then
        skyCheckTimer = 0
        UpdateSkyridingCheck()
    end
    tipTimer = tipTimer + elapsed
    if tipTimer >= 1 then
        tipTimer = 0
        RefreshTaxiTooltipHooks()
    end
end)

function FlightWatch.IsTaxiActive() return taxiTimerActive end
function FlightWatch.IsSkyActive() return skyTimerActive end
function FlightWatch.SkyElapsed() return skyTimerActive and (GetTime() - skyStart) or 0 end
function FlightWatch.GetTaxiRouteKey() return taxiRouteKey end
function FlightWatch.GetRouteText()
    if taxiDestName == "" then return "" end
    local src = cleanDisplay(taxiSrcName or "")
    local sm = cleanDisplay(taxiSrcMap or "")
    local dst = cleanDisplay(taxiDestName or "")
    local dm = cleanDisplay(taxiDestMap or "")
    return src .. (sm ~= "" and (" (" .. sm .. ")") or "") .. " → "
        .. dst .. (dm ~= "" and (" (" .. dm .. ")") or "")
end

return FlightWatch
