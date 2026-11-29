----------------------------------------------------------------------------
-- idTipExt 坐骑信息子模块（收藏状态 / 来源 / 故事 / 当前坐骑 / 坐骑速度）
-- 共用「显示坐骑信息」一套选项，覆盖两类提示框：
--   ① 坐骑物品/法术/光环提示框：显示收藏状态、来源、故事；
--   ② 指向玩家的单位提示框：显示该玩家当前坐骑名称与速度，
--      并沿用独立的「坐骑ID」开关写坐骑ID 行（不级联法术/图标）。
-- 坐骑ID / 法术ID 的级联仍由 Core+Base 提供，本模块只写上面这些附属行。
-- API 依据：
--   C_MountJournal.GetMountFromSpell / GetMountFromItem（Warcraft Wiki: API C_MountJournal.GetMountFromSpell / GetMountFromItem）
--   C_MountJournal.GetMountInfoByID 第 11 返回值 isCollected（Warcraft Wiki: API C_MountJournal.GetMountInfoByID）
--   C_MountJournal.GetMountInfoExtraByID 第 2/3 返回值 description / source
--     （Warcraft Wiki: API C_MountJournal.GetMountInfoExtraByID；Gethe/wow-ui-source:Interface/AddOns/Blizzard_Collections/Mainline/Blizzard_MountCollection.lua:736）
--   AuraUtil.ForEachAura(unit, filter, maxCount, func, usePackedAura)
--     （Warcraft Wiki: API AuraUtil.ForEachAura；Gethe/wow-ui-source:Interface/AddOns/Blizzard_FrameXMLUtil/AuraUtil.lua:116）
--   C_TooltipInfo.GetUnitAura(unitToken, index [, filter]) 第 2 行 leftText 即光环说明
--     （Warcraft Wiki: API C_TooltipInfo.GetUnitAura）
--   TooltipDataProcessor 的 postCall 回调第二个参数即 info.tooltipData，
--     与 C_TooltipInfo.GetUnitAura 的返回值是同一张表，说明行直接在 data.lines 里，
--     不需要 index 也能取到速度（Gethe/wow-ui-source:Interface/AddOns/Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua:245-307）
--   GameTooltip:GetPrimaryTooltipData().guid → UnitTokenFromGUID 解析真实单位 token：
--     tooltip:GetUnit() 对复合 token 会退化为 mouseover（Warcraft Wiki: API UnitTokenFromGUID）
--   12.x 的 GameTooltip 已无 OnTooltipSetUnit script，单位钩子必须走
--     TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ...)
--     （Gethe/wow-ui-source 全库仅 PTRFeedback 提及该 script；
--      参考实现 LibFroznFunctions-1.0.lua:441-456 同款兼容）
--   坐骑光环 spellID → mountID 的内嵌映射表见 MountSpellLookup.lua
----------------------------------------------------------------------------

local addonName = ...
local ns = _G[addonName]
local L = ns.L.MountInfo

local TD = Enum and Enum.TooltipDataType
local GetMountFromSpell = C_MountJournal and C_MountJournal.GetMountFromSpell
local GetMountFromItem = C_MountJournal and C_MountJournal.GetMountFromItem
local GetMountInfoByID = C_MountJournal and C_MountJournal.GetMountInfoByID
local GetMountInfoExtraByID = C_MountJournal and C_MountJournal.GetMountInfoExtraByID
local GetAuraDataByAuraInstanceID = C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID
local ForEachAura = AuraUtil and AuraUtil.ForEachAura
local GetUnitAuraTooltip = C_TooltipInfo and C_TooltipInfo.GetUnitAura
local IsSpellDataCached = C_Spell and C_Spell.IsSpellDataCached
local RequestLoadSpellData = C_Spell and C_Spell.RequestLoadSpellData
local GetSpellDescription = C_Spell and C_Spell.GetSpellDescription
local AURA_TYPE = TD and TD.UnitAura or 7

local mountIDCache = {}  -- [spellID 或 itemID] = mountID 或 false
local mountDataCache = {} -- [mountID] = { collected, source, lore }
local COLOR_COLLECTED = { 0, 1, 0 }     -- 已收藏：绿色
local COLOR_NOT_OWNED = { 1, 0.25, 0.25 } -- 未拥有：红色

local db = ns.db
local mountSpeedText -- 前置声明：process 在速度工具定义之前调用

-- 提示框行文本查重统一走 Core 公共设施
local hasLeftText = ns.hasTooltipText

local function addLine(tooltip, name, text, r, g, b, wrap)
	if not text or text == "" or hasLeftText(tooltip, name, text) then return false end
	tooltip:AddLine(text, r, g, b, wrap)
	return true
end

local function addDoubleLine(tooltip, name, left, right, pr, pg, pb, rr, rg, rb)
	if hasLeftText(tooltip, name, left) then return false end
	tooltip:AddDoubleLine(left, right, pr, pg, pb, rr or 1, rg or 1, rb or 1)
	return true
end

-- UnitAura 的 data.id 可能是 auraInstanceID，需还原为 spellID
-- （Warcraft Wiki: API C_UnitAuras.GetAuraDataByAuraInstanceID）
local function auraSpellID(tooltip, data)
	if data.spellId and not ns.isSecret(data.spellId) then return tonumber(data.spellId) end
	if data.spellID and not ns.isSecret(data.spellID) then return tonumber(data.spellID) end

	local unit = data.unitToken or data.unit
	if (not unit or ns.isSecret(unit)) and tooltip and tooltip.GetUnit then
		local ok, _, token = pcall(tooltip.GetUnit, tooltip)
		if ok and token and not ns.isSecret(token) and UnitExists and UnitExists(token) then unit = token end
	end
	if not unit and UnitExists and UnitExists("mouseover") then unit = "mouseover" end
	if unit and GetAuraDataByAuraInstanceID and data.id then
		local ok, aura = pcall(GetAuraDataByAuraInstanceID, unit, data.id)
		if ok and type(aura) == "table" and aura.spellId and not ns.isSecret(aura.spellId) then
			return tonumber(aura.spellId)
		end
	end
	return tonumber(data.id)
end

-- 由 tooltip 的 id 解析坐骑ID：物品/玩具走 GetMountFromItem，其余走 GetMountFromSpell；
-- 兼容 data.id 本身已是 mountID 的情况（Core.lua:373 的 mount→spell 级联即把该值当 mountID）
local function resolveMountID(tooltip, data, typeID, itemTypes)
	if not data or ns.isSecret(data.type) or ns.isSecret(data.id) then return nil end
	local id = (typeID == AURA_TYPE) and auraSpellID(tooltip, data) or tonumber(data.id)
	if not id then return nil end

	local cacheKey = (itemTypes[typeID] and "i" or "s") .. id
	local cached = mountIDCache[cacheKey]
	if cached ~= nil then return cached or nil end

	local mountID
	local getter = itemTypes[typeID] and GetMountFromItem or GetMountFromSpell
	if getter then
		local ok, result = pcall(getter, id)
		if ok and type(result) == "number" and result ~= 0 then mountID = result end
	end
	if not mountID and GetMountInfoByID then
		local ok, name = pcall(GetMountInfoByID, id)
		if ok and name then mountID = id end
	end

	mountIDCache[cacheKey] = mountID or false
	return mountID
end

local function getMountData(mountID)
	local cached = mountDataCache[mountID]
	if cached then return cached end

	-- 返回值顺序（Warcraft Wiki: API C_MountJournal.GetMountInfoByID）：name, spellID, icon, isActive, isUsable,
	-- sourceType, isFavorite, isFactionSpecific, faction, shouldHideOnChar, isCollected, ...
	local ok, name, spellID, icon, isActive, isUsable, sourceType, isFavorite,
		isFactionSpecific, faction, shouldHideOnChar, isCollected = pcall(GetMountInfoByID, mountID)
	if not ok then return nil end

	local source, lore
	if GetMountInfoExtraByID then
		local okExtra, _, description, sourceText = pcall(GetMountInfoExtraByID, mountID)
		if okExtra then
			if type(sourceText) == "string" and sourceText ~= "" then source = sourceText end
			if type(description) == "string" and description ~= "" then lore = description end
		end
	end

	local data = { collected = isCollected and true or false, source = source, lore = lore }
	mountDataCache[mountID] = data
	return data
end

-- 提示框左列是否已有指定前缀的行（用于避免重复补空行）
local function hasPrefixLine(tooltip, tooltipName, prefixes)
	if type(prefixes) == "string" then prefixes = { prefixes } end
	for index = 1, tooltip:NumLines() do
		local text = ns.tooltipCell(tooltipName, "Left", index)
		if type(text) == "string" then
			for _, prefix in ipairs(prefixes) do
				if string.sub(text, 1, #prefix) == prefix then return true end
			end
		end
	end
	return false
end

local function lastLeftText(tooltip, tooltipName)
	local count = tooltip and tooltip.NumLines and tooltip:NumLines() or 0
	if count == 0 then return end
	return ns.tooltipCell(tooltipName, "Left", count)
end

local function isBlankText(text)
	return type(text) == "string" and string.match(text, "^%s*$") ~= nil
end

-- 坐骑速度：取坐骑光环说明中形如「100%」的数值，
-- 地面/飞行/游泳等多段百分比用 / 连接。
local function speedFromDescription(description)
	if type(description) ~= "string" or ns.isSecret(description) then return end
	local speeds = {}
	for value in description:gmatch("(%d+)%%") do speeds[#speeds + 1] = value end
	if #speeds == 0 then return end
	return table.concat(speeds, "/") .. "%"
end

-- 光环提示框的速度：直接读 postCall 收到的 tooltipData.lines。
-- 该表即 C_TooltipInfo.GetUnitAura 的返回值（TooltipDataHandler.lua 的
-- info.tooltipData → ProcessTooltipPostCalls 传给回调），与改动前
-- GetUnitAura(unit, index, filter) 取到的是同一份数据，因此不再依赖 index。
-- 取值顺序：第 2 行（改动前已验证的说明行位置）→ SpellDescription 类型行。
local function speedFromTooltipData(data)
	if type(data) ~= "table" or type(data.lines) ~= "table" then return end
	local lines = data.lines
	local second = lines[2]
	local speed = speedFromDescription(type(second) == "table" and second.leftText or nil)
	if speed then return speed end
	local descriptionType = Enum and Enum.TooltipDataLineType and Enum.TooltipDataLineType.SpellDescription
	if descriptionType then
		for index = 1, #lines do
			local line = lines[index]
			if type(line) == "table" and line.type == descriptionType then
				speed = speedFromDescription(line.leftText)
				if speed then return speed end
			end
		end
	end
end

-- 坐骑来源三态：不显示 / 总是显示 / 未收集时显示（按实际收藏状态，与「显示收藏状态」开关无关）
local function showMountSource(settings, info)
	local mode = settings.mountSourceDisplay
	return mode == "always" or (mode == "uncollected" and not info.collected)
end

-- 两类提示框共用的信息写入器：opts.name / opts.speed 只在玩家单位提示框传入。
-- 整块一次性写完，顺序固定为：前空行 → 坐骑名（单位框体，附收藏）→ 收藏（光环）
-- → 来源 → 故事 → 速度 → 后空行；施法者等独立钩子只会出现在整块之外。
local function writeMountInfo(tooltip, tooltipName, info, opts)
	opts = opts or {}
	local settings = db()
	local mountName, speed = opts.name, opts.speed
	local pr, pg, pb = ns.prefixColor(opts)
	local status = info.collected and L.Collected or L.NotOwned
	local color = info.collected and COLOR_COLLECTED or COLOR_NOT_OWNED

	local showSource = showMountSource(settings, info)
	local willShow = mountName
		or settings.mountCollectedEnabled
		or (showSource and info.source)
		or (showSource and settings.mountLoreEnabled and info.lore)
		or (settings.mountSpeedEnabled and speed)
	if not willShow then return end

	if settings.mountInfoBlankLine
		and not hasPrefixLine(tooltip, tooltipName,
			{ L.MountPrefix, L.CollectedPrefix, L.SourcePrefix, L.LorePrefix, L.SpeedPrefix })
		and not isBlankText(lastLeftText(tooltip, tooltipName)) then
		tooltip:AddLine(" ")
	end

	local wrote = false
	-- 坐骑名称：仅玩家单位提示框；收藏状态按规则附加在名称后
	if mountName then
		local value
		if settings.mountCollectedEnabled then
			local statusText = ns.colorize(status, color[1], color[2], color[3])
			if settings.style == "single" then
				value = ns.colorize(mountName, 1, 1, 1) .. " (" .. statusText .. ")"
			else
				value = mountName .. " (" .. statusText .. ")"
			end
		else
			value = settings.style == "single" and ns.colorize(mountName, 1, 1, 1) or mountName
		end
		if settings.style == "single" then
			wrote = addLine(tooltip, tooltipName, L.MountPrefix .. " " .. value, pr, pg, pb) or wrote
		else
			wrote = addDoubleLine(tooltip, tooltipName, L.MountPrefix, value, pr, pg, pb, 1, 1, 1) or wrote
		end
	end

	-- 收藏状态：光环提示框单独一行；单位提示框已附加到坐骑行
	if settings.mountCollectedEnabled and not mountName then
		if settings.style == "single" then
			wrote = addLine(tooltip, tooltipName,
				L.CollectedPrefix .. " " .. ns.colorize(status, color[1], color[2], color[3]), pr, pg, pb) or wrote
		else
			wrote = addDoubleLine(tooltip, tooltipName, L.CollectedPrefix, status,
				pr, pg, pb, color[1], color[2], color[3]) or wrote
		end
	end

	-- 来源 / 故事：固定单段式，前缀与内容分两行；内容不存在时不显示
	if showSource and info.source then
		wrote = addLine(tooltip, tooltipName, L.SourcePrefix, pr, pg, pb) or wrote
		wrote = addLine(tooltip, tooltipName, info.source, 1, 1, 1, true) or wrote
	end
	if showSource and settings.mountLoreEnabled and info.lore then
		wrote = addLine(tooltip, tooltipName, L.LorePrefix, pr, pg, pb) or wrote
		wrote = addLine(tooltip, tooltipName, info.lore, 1, 1, 1, true) or wrote
	end

	-- 速度：从坐骑光环说明提取的百分比，放在整块最后
	if speed and settings.mountSpeedEnabled then
		if settings.style == "single" then
			wrote = addLine(tooltip, tooltipName,
				L.SpeedPrefix .. " " .. ns.colorize(speed, 1, 1, 1), pr, pg, pb) or wrote
		else
			wrote = addDoubleLine(tooltip, tooltipName, L.SpeedPrefix, speed, pr, pg, pb, 1, 1, 1) or wrote
		end
	end

	-- 后空行：只在整块确实写入新行时补，且避免同帧重复补空行
	if settings.mountInfoBlankLineAfter and wrote
		and not isBlankText(lastLeftText(tooltip, tooltipName)) then
		tooltip:AddLine(" ")
	end
end

local function process(tooltip, data, typeID, itemTypes)
	-- 临时诊断开关：按提示框数据类型分别关闭光环链与其它链
	if ns.diagOff("mountaura") and typeID == AURA_TYPE then return end
	if ns.diagOff("mountother") and typeID ~= AURA_TYPE then return end
	if not db().mountInfoEnabled then return end
	if not tooltip or not data then return end
	if InCombatLockdown and InCombatLockdown() then return end -- 战斗中不改提示框
	if not GetMountInfoByID then return end

	local mountID = resolveMountID(tooltip, data, typeID, itemTypes)
	if not mountID then return end
	local info = getMountData(mountID)
	if not info then return end

	local okName, name = pcall(tooltip.GetName, tooltip)
	if not okName then return end

	-- 光环提示框的速度并入同一次写入，避免被施法者等独立钩子插在中间
	local unit = data.unitToken or data.unit
	local speed
	if typeID == AURA_TYPE and db().mountSpeedEnabled then
		-- postCall 的 data 即 C_TooltipInfo.GetUnitAura 的返回值，说明行就在 data.lines 里
		speed = speedFromTooltipData(data)
		if not speed then
			-- 说明行缺失时再用法术说明兜底（同一段文本的同步来源）
			local spellID = auraSpellID(tooltip, data)
			if spellID and not ns.isSecret(spellID) then
				if IsSpellDataCached then
					local okCached, cached = pcall(IsSpellDataCached, spellID)
					if okCached and not cached and RequestLoadSpellData then
						pcall(RequestLoadSpellData, spellID)
					end
				end
				speed = mountSpeedText(unit, nil, nil, spellID)
			end
		end
	end

	writeMountInfo(tooltip, name, info, { unit = unit, speed = speed })
end

-- 坐骑速度：取坐骑光环说明中形如「100%」的数值，
-- 地面/飞行/游泳等多段百分比用 / 连接；光环说明未缓存时请求加载，下次悬停即能显示。
function mountSpeedText(unit, index, filter, spellID)
	filter = filter or "HELPFUL"
	if GetUnitAuraTooltip then
		local ok, data = pcall(GetUnitAuraTooltip, unit, index, filter)
		if ok and type(data) == "table" and type(data.lines) == "table" then
			local line = data.lines[2]
			local speed = speedFromDescription(line and line.leftText)
			if speed then return speed end
		end
	end
	-- 光环说明尚未进入提示框缓存时，法术说明是同一段文本的同步来源
	-- （Warcraft Wiki: API C_Spell.GetSpellDescription）
	if spellID and not ns.isSecret(spellID) and GetSpellDescription then
		local ok, description = pcall(GetSpellDescription, spellID)
		if ok then return speedFromDescription(description) end
	end
end

-- 从提示框取真实单位 token：12.x 的 tooltip:GetUnit() 对 nameplate/targettarget 等
-- 复合 token 会退化成 mouseover，且在 OnTooltipSetUnit 时该 token 可能尚不可用。
-- 解析顺序：优先 GetPrimaryTooltipData().guid → UnitTokenFromGUID，再退到鼠标焦点框架。
local function normalizeUnit(unit)
	if not unit or ns.isSecret(unit) then return end
	-- 参考实现：若该单位就是鼠标下的单位，固定用 mouseover —— targettarget 等复合 token
	-- 在 OnTooltipSetUnit 时无法由 GetUnit 正确返回
	if UnitIsUnit then
		local ok, isMouseOver = pcall(UnitIsUnit, unit, "mouseover")
		if ok and isMouseOver and not ns.isSecret(isMouseOver) then unit = "mouseover" end
	end
	if UnitExists and UnitExists(unit) then return unit end
end

local function tooltipUnit(tooltip)
	if not tooltip then return end
	if TooltipUtil and tooltip.IsTooltipType and tooltip.GetPrimaryTooltipData then
		local ok = pcall(tooltip.IsTooltipType, tooltip, TD and TD.Unit or 2)
		if ok then
			local okData, data = pcall(tooltip.GetPrimaryTooltipData, tooltip)
			local guid = okData and data and data.guid
			local normalized = normalizeUnit(guid and UnitTokenFromGUID and UnitTokenFromGUID(guid))
			if normalized then return normalized end
		end
	end
	local ok, unit = pcall(tooltip.GetUnit, tooltip)
	local normalized = normalizeUnit(ok and unit or nil)
	if normalized then return normalized end
	local focus
	if _G.GetMouseFoci then
		local frames = _G.GetMouseFoci()
		focus = frames and frames[1]
	elseif _G.GetMouseFocus then
		focus = _G.GetMouseFocus()
	end
	local focusedUnit = focus and focus.GetAttribute and focus:GetAttribute("unit")
	return normalizeUnit(focusedUnit)
end

-- 坐骑光环的法术ID 不等于坐骑日志的 spellID；按参考实现同款顺序解析：
-- C_MountJournal.GetMountFromSpell(spellID) or MOUNT_SPELL_LOOKUP[spellID]
-- （映射表数据来自 DB2 SpellEffect，见 MountSpellLookup.lua）
local function auraMountID(aura)
	if not aura then return end
	local spellID = aura.spellId
	if not spellID or ns.isSecret(spellID) then return end
	local id = GetMountFromSpell and GetMountFromSpell(spellID) or nil
	if not id or ns.isSecret(id) or id == 0 then
		id = ns.MOUNT_SPELL_LOOKUP and ns.MOUNT_SPELL_LOOKUP[tonumber(spellID)] or nil
	end
	-- secret 判断必须先于数值比较：受污染值参与比较会直接报错
	if id and not ns.isSecret(id) and id ~= 0 then return id end
end

-- 指向玩家时显示其当前坐骑：遍历 HELPFUL 光环，
-- 首个能映射到坐骑ID 的光环即当前坐骑；战斗中光环字段可能是 secret，直接跳过。
local function addUnitMount(tooltip)
	if ns.diagOff("mountunit") then return end -- 临时诊断开关
	if not db().mountInfoEnabled then return end
	if not ForEachAura then return end
	if InCombatLockdown and InCombatLockdown() then return end
	local unit = tooltipUnit(tooltip)
	if not unit then return end
	if UnitIsPlayer and not UnitIsPlayer(unit) then return end

	local okName, name = pcall(tooltip.GetName, tooltip)
	if not okName or not name then return end

	local index, added = 0, false
	local function scan(aura)
		index = index + 1
		local mountID = auraMountID(aura)
		if not mountID then return end
		local info = getMountData(mountID)
		if not info then return end

		local spellID = aura and aura.spellId
		if db().mountSpeedEnabled and spellID and not ns.isSecret(spellID) and IsSpellDataCached then
			local okCached, cached = pcall(IsSpellDataCached, spellID)
			if okCached and not cached and RequestLoadSpellData then
				pcall(RequestLoadSpellData, spellID)
			end
		end

		local mountName = aura.name
		if type(mountName) ~= "string" or ns.isSecret(mountName) then mountName = nil end
		local speed = db().mountSpeedEnabled and mountSpeedText(unit, index, "HELPFUL", spellID) or nil
		local opts = { unit = unit }

		-- 坐骑ID 沿用独立的「坐骑ID」开关，这里只写 ID 行，不触发 Core 的级联
		ns.addLine(tooltip, mountID, "mount", opts)
		writeMountInfo(tooltip, name, info, { unit = unit, name = mountName, speed = speed })
		added = true
		return true
	end

	pcall(ForEachAura, unit, "HELPFUL", nil, scan, true)
	if added then tooltip:Show() end
end
ns.addUnitMount = addUnitMount

-- 玩家单位提示框钩子：12.x 的 GameTooltip 已无 OnTooltipSetUnit script，
-- ns.hookScript 会因 HasScript=false 静默跳过（wow-ui-source 全库仅 PTRFeedback 提及该 script）。
-- 与参考实现同款：HasScript 为 false 时改走 TooltipDataProcessor 的 Unit postCall
-- （依据：TipTac/libs/LibFroznFunctions-1.0/LibFroznFunctions-1.0.lua:441-456）。
if GameTooltip and TooltipDataProcessor and TD and TD.Unit then
	if GameTooltip.HasScript and GameTooltip:HasScript("OnTooltipSetUnit") then
		GameTooltip:HookScript("OnTooltipSetUnit", function(tooltip) addUnitMount(tooltip) end)
	else
		TooltipDataProcessor.AddTooltipPostCall(TD.Unit, function(tooltip) addUnitMount(tooltip) end)
	end
end

if TooltipDataProcessor and TD then
	local itemTypes = { [TD.Item or 0] = true, [TD.Toy or 19] = true }
	local registered = {}
	for _, typeID in ipairs({ TD.Item or 0, TD.Spell or 1, TD.UnitAura or 7, TD.Mount or 10, TD.Toy or 19 }) do
		if type(typeID) == "number" and not registered[typeID] then
			registered[typeID] = true
			TooltipDataProcessor.AddTooltipPostCall(typeID, function(tooltip, data)
				process(tooltip, data, typeID, itemTypes)
			end)
		end
	end
end
