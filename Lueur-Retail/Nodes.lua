-- Lueur：矿脉与草药
-- 这里存放 Lueur 所知道的采集点，供小地图显示用（NodeScan.lua）：每个点属于哪个专业、需要多少技能、产出什么物品（物品的图标就是小地图上用的图）。
-- 小地图只给出一个点的名字，而且是客户端语言的名字，所以只能从名字反查采集点，不能拿一份英文名单来比对。查找顺序：
--   1. 游戏已经认定为矿脉或草药的那个物体的名字（Lueur.lua 通过 ns.LearnNode 报上来，游戏给出编号时连编号一起）；
--   2. 草药的名字 —— 它和它产出的物品同名，客户端能提供；
--   3. 矿脉的名字 —— Lueur 有译文的那些语言在这里写死；
--   4. 读到的名字以某个已知采集点的名字开头或结尾（如「Filon d'argent couvert de limon」）：矿脉适用，草药则要先由规则 1 确认过；
--   5. 都没有时，退到规则 1 记下的东西：只知道专业，没有技能要求也没有产出物品。
--
-- 正式服（Retail）说明：
-- 下面的物品编号与技能要求都是经典版的数据，其中三个经 Forever 客户端缓存（build 70338）核对过：1731、1618、1617。
-- 德语与西班牙语的矿脉名没有和任何客户端核对过。
-- 编号或名字写错，代价只是这个点要等到玩家第一次靠近才认出来；这里没有收录的点（正式服现版本新增的那些）会先显示专业的通用图标、不带颜色，靠近一次后即可由规则 1 补齐。

local _, ns = ...
-- 上游把 NameKey 并入了 Fold；旧分支的 ns.NameKey 在新骨架里不存在。
local SafeCall, IsSecret, NameKey = ns.SafeCall, ns.IsSecret, ns.Fold

-- 草药：所需技能、产出物品、采集点编号
local HERBS = {
	{ 1, 2447, 1618, 3724 },       -- Pacifique
	{ 1, 765, 1617, 3725 },        -- Feuillargent
	{ 15, 2449, 1619, 3726 },      -- Terrestrine
	{ 50, 785, 1620, 3727 },       -- Mage royal
	{ 70, 2450, 1621, 3729 },      -- Églantine
	{ 85, 3820, 2045 },            -- Étouffante
	{ 100, 2453, 1622, 3730 },     -- Doulourante
	{ 115, 3355, 1623 },           -- Aciérite sauvage
	{ 120, 3369, 1628 },           -- Tombeline
	{ 125, 3356, 1624 },           -- Sang-royal
	{ 150, 3357, 2041 },           -- Vietérule
	{ 160, 3818, 2042 },           -- Pâlerette
	{ 170, 3821, 2046 },           -- Dorépine
	{ 185, 3358, 2043 },           -- Moustache de Khadgar
	{ 195, 3819, 2044 },           -- Hivernale
	{ 205, 4625, 2866 },           -- Fleur de feu
	{ 210, 8831, 142140 },         -- Lotus pourpre
	{ 220, 8836, 142141, 176642 }, -- Larmes d'Arthas
	{ 230, 8838, 142142, 176636 }, -- Soleillette
	{ 235, 8839, 142143, 183046 }, -- Aveuglette
	{ 245, 8845, 142144 },         -- Champignon fantôme
	{ 250, 8846, 142145, 176637 }, -- Gromsang
	{ 260, 13464, 176583, 176638 }, -- Sansam doré
	{ 270, 13463, 176584, 176639 }, -- Feuillerêve
	{ 280, 13465, 176586, 176640 }, -- Sauge-argent des montagnes
	{ 285, 13466, 176587, 176641 }, -- Fleur de peste
	{ 290, 13467, 176588 },        -- Calot de glace
	{ 300, 13468, 176589 },        -- Lotus noir
}

-- 矿脉：所需技能、产出物品、VEIN_NAMES 里的矿脉名、采集点编号
local VEINS = {
	{ 1, 2770, "copper", 1731, 2055, 3763, 103713 },
	{ 65, 2771, "tin", 1732, 2054, 3764, 103711 },
	{ 65, 3340, "incendicite", 1610 },
	{ 75, 2775, "silver", 1733, 73940, 105569 },
	{ 75, 4278, "bloodstone", 2653 },
	{ 125, 2772, "iron", 1735 },
	{ 150, 5833, "indurium", 19903 },
	{ 155, 2776, "gold", 1734, 73941 },
	{ 175, 3858, "mithril", 2040, 123310 },
	{ 230, 7911, "truesilver", 2047, 123309 },
	{ 230, 11370, "darkiron", 165658 },
	{ 245, 10620, "thorium", 324, 123848, 150082, 176643 },
	{ 275, 10620, "richthorium", 175404, 177388 },
}

-- 矿脉的名字和它产出的矿石不同名，而且客户端只在玩家站在矿脉前时才把它交给插件。
-- 这里按客户端语言分组存放，和 Locales.lua 里的形容词一个道理：它们是游戏里的名字，不是 Lueur 自己的文案。
local VEIN_NAMES = {
	enUS = {
		copper = "Copper Vein", tin = "Tin Vein", incendicite = "Incendicite Mineral Vein", silver = "Silver Vein",
		bloodstone = "Lesser Bloodstone Deposit", iron = "Iron Deposit", indurium = "Indurium Mineral Vein",
		gold = "Gold Vein", mithril = "Mithril Deposit", truesilver = "Truesilver Deposit",
		darkiron = "Dark Iron Deposit", thorium = "Small Thorium Vein", richthorium = "Rich Thorium Vein",
	},
	frFR = {
		copper = "Filon de cuivre", tin = "Filon d'étain", incendicite = "Filon d'incendicite", silver = "Filon d'argent",
		bloodstone = "Gisement de pierre de sang inférieure", iron = "Gisement de fer", indurium = "Filon d'indurium",
		gold = "Filon d'or", mithril = "Gisement de mithril", truesilver = "Gisement de vrai-argent",
		darkiron = "Gisement de sombrefer", thorium = "Petit filon de thorium", richthorium = "Riche filon de thorium",
	},
	deDE = {
		copper = "Kupfervorkommen", tin = "Zinnvorkommen", silver = "Silbervorkommen", iron = "Eisenvorkommen",
		gold = "Goldvorkommen", mithril = "Mithrilablagerung", truesilver = "Echtsilberablagerung",
		darkiron = "Dunkeleisenablagerung", thorium = "Kleines Thoriumvorkommen", richthorium = "Reiches Thoriumvorkommen",
	},
	esES = {
		copper = "Filón de cobre", tin = "Filón de estaño", silver = "Filón de plata", iron = "Depósito de hierro",
		gold = "Filón de oro", mithril = "Depósito de mitril", truesilver = "Depósito de veraplata",
		darkiron = "Depósito de hierro negro", thorium = "Filón pequeño de torio", richthorium = "Filón de torio enriquecido",
	},
	-- 名字取自 Wowhead Classic 的俄语库（www.wowhead.com/classic/ru/object=<编号>），2026-10-21
	ruRU = {
		copper = "Медная жила", tin = "Оловянная жила", incendicite = "Ароматитовая жила", silver = "Серебряная жила",
		bloodstone = "Малое месторождение кровавого камня", iron = "Залежи железа", indurium = "Индарилиевая жила",
		gold = "Золотая жила", mithril = "Мифриловые залежи", truesilver = "Залежи истинного серебра",
		darkiron = "Залежи черного железа", thorium = "Малая ториевая жила", richthorium = "Богатая ториевая жила",
	},
}
local SAME_AS = { enGB = "enUS", esMX = "esES" }

-- 游戏数据里的草药学与采矿。
-- 182 / 186 是两条「父」技能线，正式服同样成立：GatherPlate 的 Nodes.lua:200-201 就把 SKILL_PARENT_HERBALISM = 182、SKILL_PARENT_MINING = 186 写出来；
-- 而当前资料片（至暗之夜）的子技能线是 herb = 2912、ore = 2916（GatherPlate/Nodes.lua:216）。
local SKILL_LINE = { herb = 182, ore = 186 }
local MAX_AFFIX = 28      -- 一个名字在所含采集点名字之外，最多还能多出几个字母
local MAX_RESOLVED = 400  -- 缓存多少个名字的查询结果；超过就从头再来

-- 难度颜色：游戏暴露了就取游戏的，否则用通常的这几个值
local COLORS = {
	impossible = { "IMPOSSIBLE_DIFFICULTY_COLOR", 1, 0.1, 0.1 },
	difficult = { "DIFFICULT_DIFFICULTY_COLOR", 1, 0.5, 0.25 },
	fair = { "FAIR_DIFFICULTY_COLOR", 1, 1, 0 },
	easy = { "EASY_DIFFICULTY_COLOR", 0.25, 0.75, 0.25 },
	trivial = { "TRIVIAL_DIFFICULTY_COLOR", 0.5, 0.5, 0.5 },
}

local byId = {}           -- 物品编号 -> 采集点
local byName = {}         -- 折叠后的名字 -> 采集点
local pending = {}        -- 客户端还没给出名字的物品 -> 产出它的那株草药
-- 只知道专业的采集点。wood（伐木）是正式服 12.x 才有的一类，本分支新增：
-- item 用当前资料片的木料（256963 = Thalassian，HousingLumberHelper/Core/Config.lua:35，正对应实测到的节点名「萨拉斯木料」），小地图上好歹有个木料图标
local generic = { herb = { kind = "herb" }, ore = { kind = "ore" }, wood = { kind = "wood", item = 256963 } }
local resolved, resolvedCount = {}, 0  -- 折叠后的名字 -> 采集点，或 false（表示查过了、没有）
local built = false       -- 是否已经向客户端要过名字？
local skills = {}         -- 专业 -> { rank, total, name }；游戏不提供时为 false；清空即可重读
local lastKind, lastTime  -- 游戏最近认定的那个采集点属于哪个专业，以及认定的时间

local nodes = {}
for _, entry in ipairs(HERBS) do
	local node = { kind = "herb", skill = entry[1], item = entry[2] }
	for index = 3, #entry do byId[entry[index]] = node end
	nodes[#nodes + 1] = node
end
for _, entry in ipairs(VEINS) do
	local node = { kind = "ore", skill = entry[1], item = entry[2], vein = entry[3] }
	for index = 4, #entry do byId[entry[index]] = node end
	nodes[#nodes + 1] = node
end

local function ClientLocale()
	local code = GetLocale()
	return SAME_AS[code] or code
end

local function Forget()
	resolved, resolvedCount = {}, 0
end

local function Index(name, node)
	if type(name) ~= "string" or name == "" then return end
	byName[NameKey(name)] = node
	Forget()
end

-- 一个物品在客户端语言下的名字；客户端还没把它读进内存时返回 nil
local function ItemName(item)
	local name
	if C_Item and C_Item.GetItemNameByID then
		name = SafeCall(C_Item.GetItemNameByID, item)
	elseif C_Item and C_Item.GetItemInfo then
		name = SafeCall(C_Item.GetItemInfo, item)
	end
	return type(name) == "string" and name ~= "" and name or nil
end

-- 向客户端索取每个采集点的名字。
-- 草药的名字可能还没到位：客户端随后会去加载，并用 GET_ITEM_INFO_RECEIVED 通知。
local function Build()
	built = true
	local veins = VEIN_NAMES[ClientLocale()] or {}
	for _, node in ipairs(nodes) do
		if node.kind == "ore" then
			Index(veins[node.vein], node)
		else
			local name = ItemName(node.item)
			if name then
				Index(name, node)
			else
				pending[node.item] = node
				if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, node.item) end
			end
		end
	end
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, item)
	if event == "SKILL_LINES_CHANGED" then
		skills = {}
		return
	end
	local node = type(item) == "number" and pending[item]
	local name = node and ItemName(item)
	if name then
		pending[item] = nil
		Index(name, node)
	end
end)
pcall(events.RegisterEvent, events, "GET_ITEM_INFO_RECEIVED")
pcall(events.RegisterEvent, events, "SKILL_LINES_CHANGED")

-- 在客户端这门语言下学到的名字
local function Learned(create)
	local db = ns.db
	if not db then return nil end
	local code = ClientLocale()
	if create and type(db.nodeNames[code]) ~= "table" then db.nodeNames[code] = {} end
	return db.nodeNames[code]
end

-- 已知的、名字出现在这个名字开头或结尾的采集点（限同一专业）；名字更长的那个胜出
local function Variant(key, kind)
	local best, length = nil, 0
	-- 多出来的长度按字母数算：一个西里尔字母占两个字节
	local letters = select(2, key:gsub("[^\128-\191]", ""))
	for known, node in pairs(byName) do
		local size = #known
		if node.kind == kind and size > length and #key > size + 1
			and letters - select(2, known:gsub("[^\128-\191]", "")) <= MAX_AFFIX
			and (key:sub(-size - 1) == " " .. known or key:sub(1, size + 1) == known .. " ") then
			best, length = node, size
		end
	end
	return best
end

local function Resolve(key)
	local names = Learned()
	local learned = names and names[key]
	if type(learned) ~= "table" then learned = nil end
	local node = learned and learned.id and byId[learned.id] or byName[key]
	if node then return node end
	-- 草药的名字常常是个日常用词（如「Pacifique」）：只有当游戏已经认定这个物体是草药时，才接受它作为变体
	node = Variant(key, learned and learned.kind or "ore")
	if node then return node end
	return learned and generic[learned.kind] or nil
end

-- 小地图上读到的这个名字指的是哪个采集点；不是采集点就返回 nil。一个采集点有专业（`kind`），多半还有所需技能（`skill`）和产出物品（`item`）。
function ns.NodeOf(name)
	if IsSecret(name) or type(name) ~= "string" then return nil end
	if not built then Build() end
	local key = NameKey(name)
	local node = resolved[key]
	if node == nil then
		if resolvedCount >= MAX_RESOLVED then Forget() end
		node = Resolve(key) or false
		resolved[key], resolvedCount = node, resolvedCount + 1
	end
	return node or nil
end

-- 游戏刚把这个物体认定为矿脉或草药（由 Lueur.lua 报上来）：记下它的名字，编号读得出来就一起记下
function ns.LearnNode(name, id, category)
	if not generic[category] or IsSecret(name) or type(name) ~= "string" then return end
	lastKind, lastTime = category, GetTime()
	local names = Learned(true)
	local key = NameKey(name)
	if not names or key == "" then return end
	local known = names[key]
	if type(known) ~= "table" then known = nil end
	if known and known.kind == category and (not id or known.id == id) then return end
	names[key] = { kind = category, id = id or (known and known.kind == category and known.id) or nil }
	Forget()
end

-- `seconds` 秒之内游戏认定过的那个采集点属于哪个专业：也就是玩家刚采集过的那个
function ns.LastNodeKind(seconds)
	if lastTime and GetTime() - lastTime <= seconds then return lastKind end
end

-- 采集点的图：它产出物品的图标（一个文件编号），没有则为 nil
function ns.NodeIcon(node)
	if not node.icon and node.item then
		local icon
		if C_Item and C_Item.GetItemIconByID then icon = SafeCall(C_Item.GetItemIconByID, node.item) end
		if not icon and C_Item and C_Item.GetItemInfoInstant then
			local ok, _, _, _, _, file = pcall(C_Item.GetItemInfoInstant, node.item)
			if ok and not IsSecret(file) then icon = file end
		end
		node.icon = icon or nil
	end
	return node.icon
end

-- 玩家在采集专业上的技能：本身等级（`rank`）、加上种族与装备加成后的值（`total`），以及专业名；游戏不提供时为 nil
--
-- 正式服的替代读法：
-- C_SkillInfo 在 12.1 是个空命名空间（Blizzard_APIDocumentationGenerated/SkillInfoDocumentation.lua 里 Functions 段为空），
-- GetSkillLineInfoByID / GetNumSkillLines 都不存在，所以改走 C_TradeSkillUI.GetProfessionInfoBySkillLineID（TradeSkillUIDocumentation.lua:473-486），
-- 它返回的 ProfessionInfo 带 skillLevel / maxSkillLevel / skillModifier / professionName （TradeSkillUITypesDocumentation.lua:361-376）。
local function ProfessionInfo(line)
	if not (C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoBySkillLineID) then return nil end
	local info = SafeCall(C_TradeSkillUI.GetProfessionInfoBySkillLineID, line)
	return type(info) == "table" and info or nil
end

-- 同一套含义的两组字段名：
-- 经典版是 rank / modifier / maxRank / name，
-- 正式服是 skillLevel / skillModifier / maxSkillLevel / professionName
local function SkillFields(info)
	if info.skillLevel ~= nil then
		return info.skillLevel, info.skillModifier, info.maxSkillLevel, info.professionName
	end
	return info.rank, info.modifier, info.maxRank, info.name
end

local function Skill(kind)
	local skill = skills[kind]
	if skill == nil then
		skill = false
		local line = SKILL_LINE[kind]
		-- Retail : C_SkillInfo 是空命名空间，直接走 C_TradeSkillUI.GetProfessionInfoBySkillLineID。
		local info = ProfessionInfo(line)
		if type(info) == "table" then
			local rank, bonus, most, name = SkillFields(info)
			if not IsSecret(rank) and not IsSecret(bonus) and not IsSecret(most) and type(rank) == "number"
				and (type(most) ~= "number" or most > 0) then
				skill = { rank = rank, total = rank + (type(bonus) == "number" and bonus or 0),
					name = not IsSecret(name) and type(name) == "string" and name or nil }
			end
		end
		skills[kind] = skill
	end
	return skill or nil
end
ns.GatherSkill = Skill

-- 下次需要时重新读一次技能等级
function ns.ForgetSkills()
	skills = {}
end

-- 这个采集点对玩家的难度，取游戏那套颜色的名字：
-- "impossible"（技能不够）、"difficult"、"fair"、"easy"、"trivial"；无法判断时为 nil。
-- 后四档的阈值是经典版的采集阈值（所需技能，+25、+50、+100）。
-- 已知偏差：正式服的专业是一条 1-100 的资料片技能线，阈值模型并不一样 —— GatherPlate 用的是按节点名给出的 { 橙, 黄, 绿 } 三档（GatherPlate/Nodes.lua:221-250，未列出的点用 30/45/60）。
-- 要照搬需要先有一份「节点名 -> 阈值」的对照，本分支尚未移植（见开发计划 P7）。
function ns.NodeDifficulty(node)
	if not node.skill then return nil end
	local skill = Skill(node.kind)
	if not skill then return nil end
	if skill.total < node.skill then return "impossible" end
	local margin = skill.rank - node.skill
	if margin < 25 then return "difficult" end
	if margin < 50 then return "fair" end
	if margin < 100 then return "easy" end
	return "trivial"
end

function ns.DifficultyColor(level)
	local entry = COLORS[level]
	local color = _G[entry[1]]
	if type(color) == "table" and color.GetRGB then
		local ok, r, g, b = pcall(color.GetRGB, color)
		if ok and type(r) == "number" and type(g) == "number" and type(b) == "number" then return r, g, b end
	end
	return entry[2], entry[3], entry[4]
end

-- 玩家用不了的东西游戏会怎么写（「需要草药学（70）」），用于超出生技能要求的采集点；
-- 其余情况返回 nil
function ns.NodeRequirement(node)
	if ns.NodeDifficulty(node) ~= "impossible" then return nil end
	local skill = Skill(node.kind)
	if not skill.name or type(ITEM_MIN_SKILL) ~= "string" then return nil end
	local ok, text = pcall(string.format, ITEM_MIN_SKILL, skill.name, node.skill)
	return ok and text or nil
end

