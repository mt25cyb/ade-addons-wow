----------------------------------------------------------------------------
-- idTipExt NPC 信息子模块（完整并入 NPCTime）
-- 显示顺序：物种 ID（独立）→ NPC ID / 索引 → 分层 ID → 存活时间 → 当前时间。
-- 除物种 ID 外的显示项均为「显示 NPC 信息」主开关的子项：
--   物体提示框、仅修饰键显示、相位切换提示为行为开关；索引跟随 NPC ID。
-- 依据：
--   z-ref_retail_Interface_AddOns/NPCTime/NPCTime.lua:40-78   ProcessGUID（GUID 时间解析）
--   z-ref_retail_Interface_AddOns/NPCTime/NPCTime.lua:80-140  事件/注册与修饰键
--   TipTac/libs/LibFroznFunctions-1.0/LibFroznFunctions-1.0.lua:4045-4055、441-456
----------------------------------------------------------------------------

local addonName = ...
local ns = _G[addonName]
local L = ns.L.NPCInfo
local TD = Enum and Enum.TooltipDataType
local db = ns.db

local TIME_FORMAT = "%m/%d %H:%M"

local timeFormatter = CreateFromMixins(SecondsFormatterMixin)
timeFormatter:Init(1, SecondsFormatter.Abbreviation.Truncate)

local function addLine(tooltip, name, text, r, g, b, wrap)
	if not text or text == "" or ns.hasTooltipText(tooltip, name, text) then return end
	tooltip:AddLine(text, r, g, b, wrap)
end

local function addDoubleLine(tooltip, name, left, right, pr, pg, pb, rr, rg, rb)
	if ns.hasTooltipText(tooltip, name, left) then return end
	tooltip:AddDoubleLine(left, right, pr, pg, pb, rr or 1, rg or 1, rb or 1)
end

-- 统一行写入：前缀职业色 / 值信息色，跟随单段式或两段式
local function writeLine(tooltip, name, prefix, value, unit)
	local pr, pg, pb = ns.prefixColor(unit and { unit = unit } or nil)
	local vr, vg, vb = ns.valueColor()
	if db().style == "single" then
		addLine(tooltip, name, prefix .. " " .. ns.colorize(value, vr, vg, vb), pr, pg, pb)
	else
		addDoubleLine(tooltip, name, prefix, value, pr, pg, pb, vr, vg, vb)
	end
end

-- GUID 解析：Creature / Vehicle 为 NPC；GameObject 仅在物体提示框路径放行
local function npcIdFromGUID(guid, allowObject)
	if type(guid) ~= "string" then return end
	local unitType = strsplit("-", guid)
	if unitType ~= "Creature" and unitType ~= "Vehicle"
		and not (allowObject and unitType == "GameObject") then return end
	return tonumber(guid:match("-(%d+)-%x+$"))
end

-- 与 NPCTime.ProcessGUID 同款：末 6 位十六进制为 spawnTime 低 23 位；
-- 末 10..6 位为 spawnIndex；跨模边界（结果落在未来）减一个 2^23 周期。
local function guidInfo(guid)
	if type(guid) ~= "string" then return end
	local unitType, _, serverID, _, layerUID = strsplit("-", guid)
	local timeRaw = tonumber(strsub(guid, -6), 16)
	if not timeRaw then return end
	if unitType ~= "Creature" and unitType ~= "Vehicle" and unitType ~= "GameObject" then return end

	local serverTime = GetServerTime()
	local spawnTime = (serverTime - (serverTime % 2^23)) + bit.band(timeRaw, 0x7fffff)
	if spawnTime > serverTime then spawnTime = spawnTime - ((2^23) - 1) end
	local spawnIndex = bit.rshift(bit.band(tonumber(strsub(guid, -10, -6), 16), 0xffff8), 3)

	return serverTime, spawnTime, spawnIndex, serverID, layerUID
end

-- NPC ID 走 Core 的统一写入器，保留前缀/信息颜色、单双段式与首行空行策略
local function addNpcId(tooltip, guid, unit, allowObject)
	local npcID = npcIdFromGUID(guid, allowObject)
	if not npcID then return end
	return ns.addLine(tooltip, npcID, "unit", unit and { unit = unit } or nil)
end

local function writeNpcInfo(tooltip, name, guid, unit, allowObject)
	local serverTime, spawnTime, spawnIndex, serverID, layerUID = guidInfo(guid)
	if not serverTime then return end
	local changed = false

	if db().unitEnabled then
		changed = addNpcId(tooltip, guid, unit, allowObject) or changed
		if spawnIndex > 0 then
			writeLine(tooltip, name, L.IndexPrefix, spawnIndex, unit)
			changed = true
		end
	end
	if db().npcLayerEnabled then
		writeLine(tooltip, name, L.LayerPrefix, serverID .. "-" .. layerUID, unit)
		changed = true
	end
	if db().npcAliveTimeEnabled then
		local text = timeFormatter:Format(serverTime - spawnTime, false)
		if db().npcAliveDateTimeEnabled then
			text = text .. " (" .. date(TIME_FORMAT, spawnTime) .. ")"
		end
		writeLine(tooltip, name, L.AlivePrefix, text, unit)
		changed = true
	end
	if db().npcCurrentTimeEnabled then
		writeLine(tooltip, name, L.CurrentTimePrefix, date(TIME_FORMAT, serverTime), unit)
		changed = true
	end
	return changed
end

local function allowedByModifier()
	return not db().npcModifierEnabled or IsModifierKeyDown()
end

-- 单位 token 与 guid：优先 tooltipData.guid（tooltip:GetUnit() 对复合 token
-- 会退化为 mouseover），与参考插件的 GetUnitFromTooltip 同款
local function unitInfoFromTooltip(tooltip)
	if not tooltip then return end
	if TooltipUtil and tooltip.IsTooltipType and tooltip.GetPrimaryTooltipData then
		local ok = pcall(tooltip.IsTooltipType, tooltip, TD and TD.Unit or 2)
		if ok then
			local okData, data = pcall(tooltip.GetPrimaryTooltipData, tooltip)
			local guid = okData and data and data.guid
			local unit = guid and UnitTokenFromGUID and UnitTokenFromGUID(guid)
			if guid and not ns.isSecret(guid) then return unit, guid end
		end
	end
	local ok, unit = pcall(tooltip.GetUnit, tooltip)
	if ok and unit and not ns.isSecret(unit) and UnitGUID then
		local guid = UnitGUID(unit)
		if guid and not ns.isSecret(guid) then return unit, guid end
	end
end

local function onUnitTooltip(tooltip)
	if ns.diagOff("npc") then return end -- 临时诊断开关
	if ns.hideInCombat() then return end
	if ns.inPetBattle and ns.inPetBattle() then return end
	local unit, guid = unitInfoFromTooltip(tooltip)
	if not guid then return end
	local okName, name = pcall(tooltip.GetName, tooltip)
	if not okName or not name then return end

	local changed = false
	-- 物种 ID 是独立选项，不受「显示 NPC 信息」主开关与修饰键控制
	if ns.collect(tooltip, ns.wildPetSpecies(guid), "species") then changed = true end
	if db().npcInfoEnabled and allowedByModifier() then
		changed = writeNpcInfo(tooltip, name, guid, unit, false) or changed
	end
	if changed then tooltip:Show() end
end

-- 物体提示框：需要启用 soft interact，从 npc / softinteract / softtarget 取 GameObject guid
local function objectGUID()
	for _, token in ipairs({ "npc", "softinteract", "softtarget" }) do
		local ok, guid = pcall(UnitGUID, token)
		if ok and guid and not ns.isSecret(guid) and strsplit("-", guid) == "GameObject" then
			return guid
		end
	end
end

local function onObjectTooltip(tooltip)
	if ns.diagOff("npc") then return end -- 临时诊断开关
	if ns.hideInCombat() then return end
	if not db().npcInfoEnabled or not db().npcObjectEnabled then return end
	if not allowedByModifier() then return end
	local guid = objectGUID()
	if not guid then return end
	local okName, name = pcall(tooltip.GetName, tooltip)
	if not okName or not name then return end
	if writeNpcInfo(tooltip, name, guid, nil, true) then tooltip:Show() end
end

if GameTooltip then
	if GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetUnit") then
		GameTooltip:HookScript("OnTooltipSetUnit", onUnitTooltip)
	elseif TooltipDataProcessor and TD and TD.Unit then
		TooltipDataProcessor.AddTooltipPostCall(TD.Unit, onUnitTooltip)
	end
end
if TooltipDataProcessor and TD and TD.Object then
	TooltipDataProcessor.AddTooltipPostCall(TD.Object, onObjectTooltip)
end

-- 相位切换提示：监听控制台 "new connection"，启动后 1 秒内忽略（参考插件同款）
local phaseReady = false
local phaseFrame = CreateFrame("Frame")
phaseFrame:RegisterEvent("CONSOLE_MESSAGE")
phaseFrame:SetScript("OnEvent", function(_, _, message)
	if not phaseReady or not db().npcPhaseEnabled then return end
	if ns.hideInCombat() then return end
	if type(message) ~= "string" or not string.find(message, "new connection") then return end
	_G.DEFAULT_CHAT_FRAME:AddMessage("|cff9BFFA8 # " .. date("%H:%M") .. " New Connection|r")
end)
C_Timer.After(1, function() phaseReady = true end)
