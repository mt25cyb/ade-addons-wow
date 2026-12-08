-- Lueur：小地图上的矿脉与草药
-- 开着草药或矿石追踪时，游戏会在小地图上给每个采集点点一个点，全都一模一样。
-- Lueur 把每个点换成它产出物的图标，外面套一个圆环，圆环的颜色说明它对玩家技能意味着什么；点在山洞里时则置灰（Nodes.lua 知道什么算一个采集点）。
--
-- 游戏不会告诉插件这些点在哪。但它会对一把「虚拟鼠标」作出回应 —— 把它在小地图上移动（Minimap:SetUsingSoftCursor、Minimap:UpdateMouseoverAtPoint，用屏幕像素）——
-- 回报的就是那里的提示框会说的内容（C_TooltipInfo.GetMinimapMouseover）：
-- 该处各点的名字，山洞里的采集点用灰色。一个点在它周围一个圆盘范围内响应，半径随点而异，大约十到二十个单位。
-- 于是有了扫描：
-- 每帧试探几十个网格点：
--   1. 网格：回答了同一个名字的相邻点组成一个组；
--   2. 圆形的组就是一个采集点，不论它的半径多大，圆心靠二分法找它的各条边界得出；
--   3. 细长的组，或被小地图边缘截断的组，要凑近再看：它的各个采集点就是它轮廓所画出的那些圆的圆心，各取自己的半径。
-- 找到的每个采集点按它在区域地图上的位置归档：两次扫描之间，它的图标就这样逐帧跟着玩家。
-- 已定位的采集点会保持原位，只要每次扫描都还在那里找到它：每次重做的只是网格。
--
-- 已知的采集点在两次扫描之间保持同一身份（Finish）：它保留自己的图标，只有量到更好的位置才挪窝，而且是滑过去而不是跳过去；要连续两次扫描都找不到它才消失。
-- 它的图标像游戏自己的点一样在像素之间跟随玩家，淡入淡出，并在小地图边缘渐隐。
--
-- 本文件有自己的框体与自己的事件。它通过 ns.GetOption 读取设置，与 Lueur.lua 之间只通过几个带守卫的钩子相连：ns.UpdateNodes、ns.NodesFailure、ns.ScanReport。
-- 2026-10-13 在游戏中看过两次：图标确实落在那些点上。

local ADDON_NAME, ns = ...
local L = ns.L
local SafeCall, IsSecret = ns.SafeCall, ns.IsSecret
local MEDIA = "Interface\\AddOns\\" .. ADDON_NAME .. "\\Media\\"

local STEP = 10           -- 网格两点之间相隔的小地图单位数
local FINE = 3            -- 以及凑近看时两点之间的间隔
local PER_FRAME = 60      -- 每帧试探的点数
local WAIT = 0.75         -- 两次扫描之间相隔的秒数
local MAX_SLOW = 8        -- 站着不动又没有新东西时，等待时长最多延长到这个倍数
local IDLE_WAIT = 5       -- 没有开启追踪时：隔很久才去看一眼有没有
local SWITCH_WAIT = 1     -- 追踪切换之后，等游戏自己的点跟上来的时间
local SWITCH_RETRY = 1.5  -- 游戏没有执行的切换，过这么多秒后重新请求一次
local SWITCH_TRIES = 3    -- 同一次切换最多请求几次，含第一次
local SWITCH_SETTLE = 0.6 -- 追踪切换后这么多秒内不扫描：游戏自己的点会比它晚一瞬才变
local SWITCH_POLL = 0.5   -- 两次追踪之间只隔一个法术的时间：过会儿再看一眼
local MAX_ICONS = 40
local MAX_FINE = 1000     -- 每次扫描用于凑近看的点数；第一组若需要更多则例外；超出后某个组就保留它的圆心
local MAX_DISCS = 6       -- 在一个组里最多找几个采集点
local MIN_VOTES = 6       -- 一个圆要解释多少个轮廓点才算数
local MIN_LOOSE = 5       -- 组里没有任何已找到的采集点能解释的点数：再多加一个点必须解释其中多少，以及剩多少时说明还缺一个
local TOLERANCE = 2       -- 轮廓点与它所属圆之间允许的偏差（单位）
local AHEAD, WIDE = 1.75, 3.75  -- 凑近看时离某个圆心最近的点至多差两个单位：从它算起，轮廓保持在「到第一个无响应点的距离」再加这个半径的范围内，误差到此为止
local SNUG = 1.5          -- 一个圆盘内不含任何没有响应的点，误差到此为止（单位）
local TIGHT, HUG = 1.25, 0.6  -- 而越过边界 WIDE 距离的轮廓，其中这个比例的部分仍按 TIGHT 计
local SPARE = 3           -- 一个采集点解释的点少于此数、且其他点也解释不了这些点，那它就是多余的
local SHARE = 0.2         -- 把组当作所有采集点半径相同重新解读：第一个点所解释的那些点中，其余每个点必须解释的比例
local WELL, CLEARLY = 3, 3  -- 这种解读最多能留下多少未解释的点，以及它要比另一种解读好多少才被采纳（点）
local RINGS = 24           -- 凑近看的方格网里，用来找某个组边界的圈数：超过 MAX_REACH 的两倍
local HALVINGS = 5        -- 每条边界做几次二分：精确到四分之一单位
local ROUND = 2           -- 单个圆盘的最大与最小宽度之间允许的偏差
local MIN_APART = 4.5     -- 比这更近的两个采集点不再拆开（单位）
local SQUARE_RATIO, SQUARE_FILL = 1.25, 0.95  -- 一个组的外接矩形不比这更细长、且它的点填满了这个比例，就算作一个方形单点（Fit）
local MIN_SHARED, SHARED_IN = 5, 1  -- 在两个圆盘内部至少试探这么多个点；此处名字只出现一次，说明这是单个采集点（Fit）
local MIN_REACH, MAX_REACH = 6, 30  -- 游戏某个点的响应半径的上下限（单位）
local PIN_REACH = 0.6     -- 按网格步长计：一个组到多远还算作已经摆在那里的那个采集点
local REFIT = 10          -- 已经拆开过的组，隔这么多次扫描再凑近看一次
local MERGE = 15          -- 米：在这个距离内，新量到的位置就算作同名的已知采集点（若圆盘半径更大，则取半径）
local TWIN = 0.6          -- 按圆盘半径计：某个没被重新找到的采集点，若离本次扫描刚摆好的同名采集点这么近，就算作是它
local AVERAGE = 8         -- 取多少次扫描来平均一个近似位置
local STILL = 1.5         -- 单位：已精确定位的采集点，不会因为这么近的一次精确测量而移动，
local SLACK = 3           -- 也不会因为近于此的近似测量而移动
local MISSES = 2          -- 连续这么多次扫描都没读到它所属专业的任何名字后，该采集点丢掉图标
local GLIDE = 0.12        -- 秒：位置被修正的图标滑过去所用的时间常数
local GLIDE_END = 0.3     -- 米：在这个距离内就算到位
local PICK_REACH = 10     -- 米：玩家刚采集过的采集点，它的图标不再等待，直接消失
local PICK_TIME = 3       -- 游戏最后一次看向某个采集点到战利品结束之间的秒数，以及由此到扫描的时间
local CAVE_SHADE = 0.55   -- 山洞里的采集点图标的亮度，它同时也被置灰
local RING = "node"       -- Media\node.tga：套在每个图标外面那圈带浮雕感的圆环，按采集点的难度着色
local RING_HOLE = 17.5 / 32  -- 被套住的图标占这张图边长的比例（Lueur-outils\gen_node.py）
local FLAT_RIM = 3        -- 没有这张图时，改用彩色圆盘，四周各比图标多出这么多
local PLAIN = { 0.32, 0.29, 0.25 }  -- 难度未知的采集点所用圆环的颜色
local FADE_IN, FADE_OUT = 0.25, 0.2 -- 图标淡入、淡出各用多少秒
local EDGE_IN, EDGE_OUT = 7, 1      -- 单位：图标从小地图边缘前 EDGE_IN 处开始淡出，到边缘后 EDGE_OUT 处淡尽

-- 追踪法术，取自 Blizzard_Minimap\Mainline\Minimap.lua（build 1.60.1.70245）
-- 木料那条（1256697 = 寻找木料）是正式服才有：取自 HousingLumberHelper/Modules/TrackingAPI.lua:6。
-- 伐木没有 professions_tracking_ 那张 atlas 的实证，故只给图标
local FINDERS = { [2383] = "herb", [8387] = "herb", [2580] = "ore", [8388] = "ore", [1256697] = "wood" }
local OPTION = { herb = "nodeHerbs", ore = "nodeOre", wood = "nodeWood" }
-- 产出物未知的采集点所用的图：追踪按钮那张，否则用专业图标
local KIND_ATLAS = { herb = "professions_tracking_herb", ore = "professions_tracking_ore" }
local KIND_ICON = { herb = "Interface\\Icons\\Trade_Herbalism", ore = "Interface\\Icons\\Trade_Mining",
	wood = "Interface\\Icons\\INV_Misc_1h_LumberAxe_A_01" }
local CIRCLE = "CircleMask"
local CIRCLE_FILE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
-- 小地图中心的玩家箭头：客户端在小地图箭头里命名的那个 atlas，（WowB.exe，build 70338），否则用旧客户端那张图，尺寸是估的
local PLAYER_ARROW = "ui-hud-minimap-arrow-player"
local PLAYER_ARROW_FILE, PLAYER_ARROW_SIZE = "Interface\\Minimap\\MinimapArrow", 24

local driver = CreateFrame("Frame")  -- 驱动扫描（OnUpdate）并接收事件
local holder              -- 摆在小地图上、承载那些图标的框体
local pointer             -- 玩家箭头，重画在遮住它的那个图标之上
local covering = false    -- 有没有图标盖住了玩家箭头？
local spare = {}          -- 没有采集点再使用的图标：下一个需要图标的会把它拿回去
local markers = {}        -- 已知的采集点：上次扫描的那些、它刚刚漏掉的那些、以及从另一次追踪保留下来的那些
local ghosts = {}         -- 已经不算已知的采集点，留着等它们的图标淡出
local busy = false        -- 至少还有一个图标在滑向位置、淡入或淡出：跟随不停止
local pickedAt            -- 战利品最后一次关闭的时刻
local probes = 0          -- 本次加载以来试探过的点数
local last = {}           -- 上次扫描的开销：点数、秒数、凑近看过的组数
local scan                -- 正在进行的扫描
local wait, slow = 0, 1   -- 距下一次扫描的秒数，以及等待被延长了多少
-- 游戏某个点当前的响应半径（单位），按专业分：`value` 按孤立的采集点调整，`measured` 说明它是量出来的还是仍只是估计。
-- 每个采集点自己有一份（`marker.reach`），从它自己的圆盘读出：这里的只在缺它时兜底，也用于把一簇密集的采集点当作半径全都相同重新解读（Fit）。
-- 「所有点共用一个半径」和「每个专业一个半径」在游戏中都站不住（2026-10-13：有采集点被一对图标表示，先相距十八个单位、后又并排，正是用太小的半径找圆盘的结果）。
local reaches = { herb = { value = 15, measured = false }, ore = { value = 15, measured = false } }
local grid, gridWidth     -- 按这个宽度的小地图，网格有多少个点
local left, bottom, scale, width  -- 扫描期间小地图的位置与缩放
local broken              -- 扫描期间游戏抛出的错误：不再继续扫描
local masks               -- nil：还没试过；false：这个客户端不会裁切图标
local lastNames = {}      -- 上次扫描读到的名字 -> { 点数, 是否置灰 }
local seen = {}           -- 上次跟随的起点：地图、位置、朝向、半径
local spot = {}           -- 上次扫描结束时玩家在哪
-- 追踪轮换：当前专业（kind）、上次切换的位置（map、x、y）、此后做过的扫描次数（scanned）、只要游戏还没执行就一直请求的切换：想要的专业（want）、请求时刻（at）、请求次数（tries）；以及游戏最后一次宣布追踪变化的时刻（changed）
local turn = {}
local looting = false
local refit = false       -- 玩家刚采集过：已经拆开过的组要重新看一遍
local hooked = false      -- 小地图的提示框有没有被补过内容？

local function Wanted(kind)
	return ns.GetOption(OPTION[kind])
end

-- 说明当前客户端为何不能扫描的那个文本的名字，或 nil
local function Failure()
	if broken then return "FAIL_SCAN_ERROR" end
	if not (Minimap and Minimap.UpdateMouseoverAtPoint and Minimap.SetUsingSoftCursor
		and C_TooltipInfo and C_TooltipInfo.GetMinimapMouseover
		and C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo) then
		return "FAIL_NO_SCAN"
	end
end

function ns.NodesFailure()
	local failure = Failure()
	return failure and L[failure]
end

local function HasAtlas(atlas)
	if not (C_Texture and C_Texture.GetAtlasInfo) then return false end
	local ok, info = pcall(C_Texture.GetAtlasInfo, atlas)
	return ok and info ~= nil
end

local function Round(value)
	return math.floor(value + 0.5)
end

---------------------------------------------------------------------------
-- 玩家在哪，以及小地图显示着什么
---------------------------------------------------------------------------

-- 区域地图、玩家在它上面的位置（0 到 1，y 朝南）、以及地图的尺寸（米）；游戏不提供时为 nil（在副本里）
local function MapPosition()
	if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition and C_Map.GetMapWorldSize) then return nil end
	local map = SafeCall(C_Map.GetBestMapForUnit, "player")
	if type(map) ~= "number" then return nil end
	local position = SafeCall(C_Map.GetPlayerMapPosition, map, "player")
	if type(position) ~= "table" or not position.GetXY then return nil end
	local ok, x, y = pcall(position.GetXY, position)
	if not ok or IsSecret(x) or IsSecret(y) or type(x) ~= "number" or type(y) ~= "number" then return nil end
	local sized, wide, tall = pcall(C_Map.GetMapWorldSize, map)
	if not sized or IsSecret(wide) or IsSecret(tall) or type(wide) ~= "number" or type(tall) ~= "number" then return nil end
	if wide <= 0 or tall <= 0 then return nil end
	return map, x, y, wide, tall
end

-- 小地图的半径（米）、它是否随玩家旋转，以及玩家的朝向（弧度，从正北起逆时针）
local function View()
	local radius = SafeCall(C_Minimap.GetViewRadius)
	if type(radius) ~= "number" or radius <= 0 then return nil end
	local turning = C_CVar and C_CVar.GetCVar and SafeCall(C_CVar.GetCVar, "rotateMinimap") == "1"
	if turning and C_Minimap.IsRotateMinimapIgnored and SafeCall(C_Minimap.IsRotateMinimapIgnored) == true then turning = false end
	local facing = GetPlayerFacing and SafeCall(GetPlayerFacing)
	if type(facing) ~= "number" then facing = nil end
	return radius, turning or false, facing
end

---------------------------------------------------------------------------
-- 图标
---------------------------------------------------------------------------

-- 游戏把每张贴图吸附到像素网格上。
-- 跟着玩家走的图标若也这样，就会一像素一像素地顿挫前进，而游戏自己的点是滑动的：所以它的贴图不吸附，而是像那些点一样落在像素之间。
-- （2026-10-13 在游戏中看过：先吸附、再由 Lueur 摆到整数像素上：「角色每走一步就刷新一次」。）
local function Loose(region)
	if region.SetSnapToPixelGrid then region:SetSnapToPixelGrid(false) end
	if region.SetTexelSnappingBias then region:SetTexelSnappingBias(0) end
end

-- 把图标的贴图裁成圆形；在不会裁切的客户端上没有效果
local function Clip(icon, region)
	if masks == false then return end
	local ok, mask = pcall(icon.frame.CreateMaskTexture, icon.frame)
	if ok and mask then
		local set
		if HasAtlas(CIRCLE) then
			set = pcall(mask.SetAtlas, mask, CIRCLE)
		else
			local done, loaded = pcall(mask.SetTexture, mask, CIRCLE_FILE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
			set = done and loaded ~= false
		end
		if set and pcall(region.AddMaskTexture, region, mask) then
			mask:SetAllPoints(region)
			Loose(mask)
			masks = true
			return
		end
	end
	masks = false
end

-- 一个图标：一个框体（`frame`，它靠这个来定位），里面装着裁成圆形的采集点图片（`face`），上面压着套住它的圆环（`ring`）。
-- 每个图标一个框体：两个相互重叠的图标各自仍是一整块。
-- 没有圆环那张图时（更新了 Lueur 但没重启游戏，而游戏只在启动时加载新文件），圆环改用图片下方的一个彩色圆盘（`flat`）。
local function NewIcon(parent)
	local frame = CreateFrame("Frame", nil, parent)
	local icon = { frame = frame }
	icon.face = frame:CreateTexture(nil, "ARTWORK", nil, 1)
	icon.face:SetAllPoints(frame)
	icon.ring = frame:CreateTexture(nil, "ARTWORK", nil, 2)
	icon.ring:SetPoint("CENTER")
	if icon.ring:SetTexture(MEDIA .. RING .. ".tga") == false then
		icon.flat = true
		icon.ring:SetDrawLayer("ARTWORK", 0)
	end
	Clip(icon, icon.face)
	if icon.flat then Clip(icon, icon.ring) end
	Loose(icon.face)
	Loose(icon.ring)
	frame:Hide()
	return icon
end

-- 游戏把玩家箭头和小地图本身一起绘制，位于插件摆上去的任何东西之下：
-- 玩家站上去的那个图标会把它挡住。所以要在图标之上重画它，位置和朝向都与原来一致，只在有图标盖住它期间这么做。
-- （2026-10-15 收到要求：« 小地图上代表玩家的那个导航图标（指针）应当盖在资源图标之上 »。）
local function Turn()
	local _, turning, facing = View()
	-- （会旋转的小地图保持箭头朝上）
	if turning then facing = 0 end
	if facing then pointer.texture:SetRotation(facing) end
	pointer.texture:SetShown(facing ~= nil)
end

local function Pointer(shown)
	if not pointer then
		if not shown then return end
		local frame = CreateFrame("Frame", nil, holder)
		frame:SetAllPoints(holder)
		frame:SetFrameLevel(holder:GetFrameLevel() + 10)
		local texture = frame:CreateTexture(nil, "OVERLAY")
		texture:SetPoint("CENTER", holder, "CENTER")
		if HasAtlas(PLAYER_ARROW) then
			texture:SetAtlas(PLAYER_ARROW, true)
		else
			texture:SetTexture(PLAYER_ARROW_FILE)
		end
		if (texture:GetWidth() or 0) <= 0 then texture:SetSize(PLAYER_ARROW_SIZE, PLAYER_ARROW_SIZE) end
		Loose(texture)
		pointer = { frame = frame, texture = texture }
		frame:SetScript("OnUpdate", Turn)
		frame:Hide()
	end
	if shown and not pointer.frame:IsShown() then Turn() end
	pointer.frame:SetShown(shown)
end

-- 箭头对角线的一半：某个图标若离小地图中心近于此（再加上它自己的半径），就算盖住了箭头
local function PointerReach()
	if not pointer then return PLAYER_ARROW_SIZE / 2 end
	local w, h = pointer.texture:GetWidth() or 0, pointer.texture:GetHeight() or 0
	return math.sqrt(w * w + h * h) / 2
end

-- 某个采集点的图，以及它是不是 atlas
local function Picture(node)
	local file = ns.NodeIcon(node)
	if file then return file, false end
	if HasAtlas(KIND_ATLAS[node.kind]) then return KIND_ATLAS[node.kind], true end
	return KIND_ICON[node.kind], false
end

-- 给图标换上某个采集点的图，给它的圆环换上难度对应的颜色（`level`，未知时为 nil）；采集点在山洞里时则置灰。
-- `size` 是图片的直径；圆环套在它外面。没变的东西一律不重做。
local function DrawIcon(icon, node, level, cave, size)
	local picture, atlas = Picture(node)
	if icon.picture ~= picture then
		icon.picture = picture
		if atlas then
			icon.face:SetAtlas(picture)
		else
			icon.face:SetTexture(picture)
			icon.face:SetTexCoord(0.08, 0.92, 0.08, 0.92) -- 去掉游戏图标自带的那圈边
		end
	end
	if icon.size ~= size then
		icon.size = size
		icon.frame:SetSize(size, size)
		local around = icon.flat and size + 2 * FLAT_RIM or size / RING_HOLE
		icon.ring:SetSize(around, around)
	end
	level = level or false
	if icon.level ~= level then
		icon.level = level
		local r, g, b = PLAIN[1], PLAIN[2], PLAIN[3]
		if level then r, g, b = ns.DifficultyColor(level) end
		-- 圆环本身是一张灰色的图，由颜色来染：它的描边与阴影保持黑色
		if icon.flat then icon.ring:SetColorTexture(r, g, b, 1) else icon.ring:SetVertexColor(r, g, b) end
	end
	cave = cave and true or false
	if icon.cave ~= cave then
		icon.cave = cave
		local shade = cave and CAVE_SHADE or 1
		icon.face:SetDesaturated(cave)
		icon.face:SetVertexColor(shade, shade, shade)
	end
end

local function ShowIcon(icon, shown)
	if icon.shown == shown then return end
	icon.shown = shown
	icon.frame:SetShown(shown)
end

-- 交还某个采集点的图标，供另一个采集点使用
local function Free(marker)
	local icon = marker.icon
	if not icon then return end
	marker.icon = nil
	ShowIcon(icon, false)
	spare[#spare + 1] = icon
end

-- 某个采集点没了：它的图标在原地淡出，而不是一下消失
local function Fade(marker)
	if not (marker.icon and marker.icon.shown) then
		Free(marker)
		return
	end
	marker.gone = GetTime()
	ghosts[#ghosts + 1] = marker
	busy = true
end

-- 图标在某个位置还保留多少不透明度：它在越过小地图边缘时淡出，而不是先溢出边缘再一下消失
local function Edge(marker, half)
	if marker.lost or not Wanted(marker.node.kind) then return 0 end
	local x, y = (marker.sx or marker.x) - half, (marker.sy or marker.y) - half
	return math.max(0, math.min(1, (half + EDGE_OUT - math.sqrt(x * x + y * y)) / (EDGE_IN + EDGE_OUT)))
end

-- 把某个采集点的图标摆到它的位置，用这个不透明度。
-- 只要采集点还在显示，它就一直持有自己的那个：不会因为采集点列表换了顺序就有图标换图。
local function Paint(marker, alpha, size)
	local icon = marker.icon
	if not icon then
		icon = table.remove(spare) or NewIcon(holder)
		marker.icon = icon
	end
	DrawIcon(icon, marker.node, ns.NodeDifficulty(marker.node), marker.gray, size)
	local x, y = marker.sx or marker.x, marker.sy or marker.y
	icon.frame:SetPoint("CENTER", holder, "BOTTOMLEFT", x, y)
	-- 圆环比图片大：RING_HOLE 说明大出的比例
	local half, reach = Minimap:GetWidth() / 2, size / RING_HOLE / 2 + PointerReach()
	if alpha > 0 and (x - half) ^ 2 + (y - half) ^ 2 < reach * reach then covering = true end
	if icon.alpha ~= alpha then
		icon.alpha = alpha
		icon.frame:SetAlpha(alpha)
	end
	ShowIcon(icon, true)
end

-- 让图标与已知的采集点、以及正在消失的那些保持一致
local function Draw()
	if not holder then return end
	local size, shown, now, half = ns.GetOption("nodeSize"), 0, GetTime(), Minimap:GetWidth() / 2
	covering = false
	for _, marker in ipairs(markers) do
		local edge = Edge(marker, half)
		if shown < MAX_ICONS and edge > 0 then
			shown = shown + 1
			local life = math.min(1, (now - marker.born) / FADE_IN)
			if life < 1 then busy = true end
			Paint(marker, edge * life, size)
		else
			Free(marker)
		end
	end
	for index = #ghosts, 1, -1 do
		local marker = ghosts[index]
		local life = math.min(1, (now - marker.born) / FADE_IN, 1 - (now - marker.gone) / FADE_OUT)
		local edge = Edge(marker, half)
		if marker.icon and life > 0 and edge > 0 then
			busy = true
			Paint(marker, edge * life, size)
		else
			Free(marker)
			table.remove(ghosts, index)
		end
	end
	Pointer(covering)
end

-- 立刻忘掉所有采集点
local function Clear()
	for _, marker in ipairs(markers) do Free(marker) end
	for _, marker in ipairs(ghosts) do Free(marker) end
	markers, ghosts = {}, {}
	Pointer(false)
end

-- 区域地图上的点（mx、my）落在小地图的哪里，依据 `seen` 所描述的玩家与小地图：x、y、它到中心的距离（单位），以及换算成米
local function Spot(mx, my)
	local east, north = (mx - seen.x) * seen.wide, (seen.y - my) * seen.tall
	local yards = math.sqrt(east * east + north * north)
	local way = math.atan2(east, north) -- 从正北起顺时针方向
	if seen.turning then way = way + seen.facing end
	local distance = yards / seen.radius * seen.half
	return seen.half + distance * math.sin(way), seen.half + distance * math.cos(way), distance, yards
end

-- 两次扫描之间采集点不动，玩家在动：每个图标按采集点在地图上的位置重新摆放。
-- 没有地图时（在副本里），它们留在扫描看到的位置。
-- 某个采集点的位置刚被一次扫描修正过（`dmx`、`dmy` 表示还差多少）时，它的图标显示在移动途中（`sx`、`sy`）。
local function Track(marker, rest)
	if marker.map == seen.map then
		local distance
		marker.x, marker.y, distance, marker.yards = Spot(marker.mx, marker.my)
		marker.far, marker.lost = distance > seen.half, nil
		if marker.dmx then
			marker.dmx, marker.dmy = marker.dmx * rest, marker.dmy * rest
			if (marker.dmx * seen.wide) ^ 2 + (marker.dmy * seen.tall) ^ 2 < GLIDE_END * GLIDE_END then
				marker.dmx, marker.dmy, marker.sx, marker.sy = nil, nil, nil, nil
			else
				marker.sx, marker.sy = Spot(marker.mx + marker.dmx, marker.my + marker.dmy)
				busy = true
			end
		end
	elseif marker.map then
		-- 归档在与玩家刚经过的那张地图不同的地图上：
		-- 它的位置无从得知了，下次扫描若它还在，会重新找到它
		marker.far, marker.lost = true, true
	end
end

local function Follow(elapsed)
	if not (markers[1] or ghosts[1]) then return end
	local map, x, y, wide, tall = MapPosition()
	local radius, turning, facing
	if map then radius, turning, facing = View() end
	if radius and not (turning and not facing) then
		if not busy and map == seen.map and x == seen.x and y == seen.y and radius == seen.radius and turning == seen.turning
			and (not turning or facing == seen.facing) then
			return
		end
		seen.map, seen.x, seen.y, seen.radius, seen.turning, seen.facing = map, x, y, radius, turning, facing
		seen.wide, seen.tall, seen.half = wide, tall, Minimap:GetWidth() / 2
		local rest = math.exp(-(elapsed or 0) / GLIDE)
		busy = false
		for _, marker in ipairs(markers) do Track(marker, rest) end
		for _, marker in ipairs(ghosts) do Track(marker, rest) end
	elseif busy then
		busy = false -- 没有地图时，没有东西跟随玩家；正在淡入或淡出的图标继续
	else
		return
	end
	Draw()
end

---------------------------------------------------------------------------
-- 小地图提示框里说了什么
---------------------------------------------------------------------------

-- 游戏把山洞里的采集点名字写成灰色
local function Gray(r, g, b)
	if IsSecret(r) or IsSecret(g) or IsSecret(b) or type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return false end
	return math.abs(r - g) < 0.1 and math.abs(g - b) < 0.1 and r < 0.9
end

-- 提示框某一行里的名字：每行一个，各自带着自己的图片（|T…|t、|A…|a），有时还带自己的颜色（|cAARRGGBB、|cnNOM:）。
-- `gray` 对没有专属颜色的名字取 nil：那种情况以整行的颜色为准。
-- `arrow`：这个名字出现在比玩家更高或更低的采集点的箭头（Minimap-PositionArrows）之后，游戏显示箭头而不是一个点。
-- 同样的行会反复出现：从中提取出的内容会被缓存。
local parsed, parsedCount = {}, 0

local function Names(text)
	local list = parsed[text]
	if list then return list end
	list = {}
	for row in text:gmatch("[^\n]+") do
		local gray
		local r, g, b = row:match("|c%x%x(%x%x)(%x%x)(%x%x)")
		local named = row:match("|cn([%w_]+):")
		if r then
			gray = Gray(tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255)
		elseif named then
			gray = named:find("GRAY", 1, true) ~= nil or named:find("DISABLED", 1, true) ~= nil
		end
		local name = row:gsub("|A.-|a", ""):gsub("|T.-|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|r", "")
		name = name:match("^%s*(.-)%s*$")
		if name ~= "" then list[#list + 1] = { name = name, gray = gray, arrow = row:find("PositionArrows", 1, true) ~= nil } end
	end
	if parsedCount >= 300 then parsed, parsedCount = {}, 0 end
	parsed[text], parsedCount = list, parsedCount + 1
	return list
end

-- 游戏有没有在某一个点上把同一个名字写过两次 —— 就像同名的两个游戏点一起在那里响应时那样？
-- 这个结论跨会话保留（db.nodeTwice）：事先没有依据说它会这么做，而 Fit 只有在这种情况下才采信「名字只写了一次」，除非它出现在箭头之后。
local function Doubled()
	return ns.db ~= nil and ns.db.nodeTwice == true
end

-- 试探小地图上的某个点（x、y 以左下角为原点的单位表示），并在`point` 下为游戏在那里给出的每个名字记 1，写成灰色则记 2。
-- 凑近看时（`job`）还额外记录游戏写了多次的名字（job.many），以及写在箭头之后的名字（job.arrows）。
local written, writtenCount = {}, 0

local function Probe(x, y, hits, point, job)
	probes = probes + 1
	Minimap:UpdateMouseoverAtPoint((left + x) * scale, (bottom + y) * scale)
	local data = SafeCall(C_TooltipInfo.GetMinimapMouseover)
	local lines = type(data) == "table" and data.lines
	if IsSecret(lines) or type(lines) ~= "table" then return end
	writtenCount = 0
	for _, line in ipairs(lines) do
		local text = line.leftText
		if not IsSecret(text) and type(text) == "string" then
			local color = line.leftColor
			local lineGray = not IsSecret(color) and type(color) == "table" and Gray(color.r, color.g, color.b)
			for _, entry in ipairs(Names(text)) do
				local set = hits[entry.name]
				if not set then
					set = {}
					hits[entry.name] = set
				end
				local gray = entry.gray
				if gray == nil then gray = lineGray end
				set[point] = gray and 2 or 1
				local twice = false
				for index = 1, writtenCount do
					if written[index] == entry.name then twice = true end
				end
				writtenCount = writtenCount + 1
				written[writtenCount] = entry.name
				if twice and ns.db and not ns.db.nodeTwice then ns.db.nodeTwice = true end
				if job then
					if twice then
						job.many[entry.name] = job.many[entry.name] or {}
						job.many[entry.name][point] = true
					end
					if entry.arrow then job.arrows[entry.name] = true end
				end
			end
		end
	end
end

local scratch = {}

-- 游戏在（x、y）处是否叫出了这个游戏点？
local function Under(name, x, y)
	for key in pairs(scratch) do scratch[key] = nil end
	Probe(x, y, scratch, 1)
	return scratch[name] ~= nil
end

---------------------------------------------------------------------------
-- 从网格点到采集点
---------------------------------------------------------------------------

-- 一个网格点的编号是「列 + 1024 × 行」；下面是它的八个邻居，以及与它直接相邻的那四个
local ROW = 1024
local AROUND = { -ROW - 1, -ROW, -ROW + 1, -1, 1, ROW - 1, ROW, ROW + 1 }
local BESIDE = { { -1, -1, 0 }, { 1, 1, 0 }, { -ROW, 0, -1 }, { ROW, 0, 1 } }

-- 某个集合里相邻的点的分组：一个由编号列表组成的列表
local function Groups(set)
	local groups, taken = {}, {}
	for first in pairs(set) do
		if not taken[first] then
			taken[first] = true
			local keys, stack = {}, { first }
			while #stack > 0 do
				local key = table.remove(stack)
				keys[#keys + 1] = key
				for _, step in ipairs(AROUND) do
					local other = key + step
					if set[other] and not taken[other] then
						taken[other] = true
						stack[#stack + 1] = other
					end
				end
			end
			groups[#groups + 1] = keys
		end
	end
	return groups
end

-- 容纳某个组的矩形及其中点，单位为：左、下、右、上、x、y
local function Box(keys)
	local x0, y0, x1, y1, sx, sy = math.huge, math.huge, -math.huge, -math.huge, 0, 0
	for _, key in ipairs(keys) do
		local x, y = key % ROW * STEP, math.floor(key / ROW) * STEP
		x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
		sx, sy = sx + x, sy + y
	end
	return x0, y0, x1, y1, sx / #keys, sy / #keys
end

-- 在集合里离（x、y）最近的那个点上，游戏是否把这个名字写成灰色？
-- 该点不属于集合时返回 nil
local function GrayAt(set, x, y, step)
	local value = set[Round(x / step) + ROW * Round(y / step)]
	if value then return value == 2 end
end

-- 一次扫描给出的采集点位置有多可靠。由差到好：没能拆开的组的中心；
-- 被小地图边缘截断的圆盘，其位置被拉向中心；
-- 组里的某个采集点，从轮廓读出；边界都找到了的孤立采集点。
local ROUGH, RIM_PLACE, FITTED, SURE = 0, 1, 2, 3

local function Worth(place)
	if place.rim then return RIM_PLACE end
	if place.fitted then return FITTED end
	return place.exact and SURE or ROUGH
end

-- 这个采集点响应的圆盘半径：读出来了就用它自己的，否则用该专业当前的半径
local function Radius(marker)
	return marker.reach or reaches[marker.node.kind].value
end

-- 刚量出一个孤立采集点：该专业当前的半径向它靠拢，而第一个量到的值取代最初的估计
local function Learn(kind, radius)
	local known = reaches[kind]
	radius = math.max(MIN_REACH, math.min(MAX_REACH, radius))
	if known.measured then
		known.value = known.value + (radius - known.value) / 4
	else
		known.value, known.measured = radius, true
	end
end

-- 已经摆好的那些采集点（逐个摆好的，或从所在组的轮廓读出的）中，圆盘碰到这个组的，以及它们是否把这个组整个解释清楚。
-- `map` 是玩家所在的地图。
local function Placed(name, keys, map)
	local mine, used, whole = {}, {}, true
	for _, key in ipairs(keys) do
		local x, y = key % ROW * STEP, math.floor(key / ROW) * STEP
		local covered = false
		for _, marker in ipairs(markers) do
			if marker.name == name and marker.map == map and marker.worth >= FITTED
				and (marker.x - x) ^ 2 + (marker.y - y) ^ 2 <= (Radius(marker) + STEP / 2 + 1) ^ 2 then
				covered = true
				if not used[marker] then
					used[marker] = true
					mine[#mine + 1] = marker
				end
			end
		end
		whole = whole and covered
	end
	return mine, whole
end

-- 某个组是否碰到小地图边缘 —— 在那里采集点的圆盘会被截断？
local function AtRim(keys)
	local half = width / 2
	local edge = (half - 1.5 * STEP) ^ 2
	for _, key in ipairs(keys) do
		if (key % ROW * STEP - half) ^ 2 + (math.floor(key / ROW) * STEP - half) ^ 2 >= edge then return true end
	end
	return false
end

-- 已经精确摆在那个位置的孤立采集点（如果有的话）：它保持原位。
-- `wide` 是组的宽度；若该点独自在那里，宽度不会超过它的圆盘。
local function Pinned(name, x, y, wide)
	local near = (PIN_REACH * STEP) ^ 2
	for _, marker in ipairs(markers) do
		if marker.exact and marker.name == name and not marker.far and (marker.x - x) ^ 2 + (marker.y - y) ^ 2 <= near
			and wide <= 2 * Radius(marker) + 2 then
			return marker
		end
	end
end

-- 上一次扫描已经在这个组里拆出来的那些采集点，若它们仍能把整个组解释清楚，就保留：拆开它们开销大，而且它们不会移动。
-- 除非在它们中间有单个圆盘解释得同样好：那可能是凑近看时把单个采集点看成了几个，保留它们会让它在 REFIT 次扫描里一直重复显示。此时这个组会被重新解读。
-- （2026-10-14 在游戏中看到：两处 Feuillargent「在一个组里」，相距十个单位，而小地图上只有一处，是上次没凑近看的扫描把它们保留下来的。）
local function Known(name, keys)
	if refit then return nil end
	local inside, mine = {}, {}
	local cx, cy, reach = 0, 0, 0
	for _, key in ipairs(keys) do inside[key] = true end
	for _, marker in ipairs(markers) do
		if marker.fitted and marker.name == name and not marker.far and marker.age < REFIT
			and inside[Round(marker.x / STEP) + ROW * Round(marker.y / STEP)] then
			mine[#mine + 1] = marker
			cx, cy, reach = cx + marker.x, cy + marker.y, math.max(reach, Radius(marker))
		end
	end
	if #mine < 2 then return nil end
	cx, cy = cx / #mine, cy / #mine
	local single = true
	for _, key in ipairs(keys) do
		local x, y = key % ROW * STEP, math.floor(key / ROW) * STEP
		local covered = false
		for _, marker in ipairs(mine) do
			if (marker.x - x) ^ 2 + (marker.y - y) ^ 2 <= (Radius(marker) + STEP / 2 + 1) ^ 2 then
				covered = true
				break
			end
		end
		if not covered then return nil end
		if (cx - x) ^ 2 + (cy - y) ^ 2 > (reach + STEP / 2 + 1) ^ 2 then single = false end
	end
	if single then return nil end
	return mine
end

-- 从（x、y）沿（dx、dy）方向，这个名字响应到多远，最多找 `limit` 个单位。
-- 到头还在响应就返回 nil；此时第二个返回值说明是不是小地图边缘中止了这次查找。
local function Edge(name, x, y, dx, dy, limit)
	local half = width / 2
	local px, py, rim = x - half, y - half, half - 1
	local along = px * dx + py * dy
	local room = along * along - (px * px + py * py - rim * rim)
	if room <= 0 then return nil, true end
	local far, atRim = math.sqrt(room) - along, true
	if far > limit then far, atRim = limit, false end
	if far <= 0 then return nil, true end
	if Under(name, x + dx * far, y + dy * far) then return nil, atRim end
	local near = 0
	for _ = 1, HALVINGS do
		local middle = (near + far) / 2
		if Under(name, x + dx * middle, y + dy * middle) then near = middle else far = middle end
	end
	return (near + far) / 2
end

-- 找出「可能只是一个圆盘」的组的精确圆心。返回时：
-- 找到了就写 place.exact （以及 place.reach，即这个圆盘的半径）；
-- 小地图边缘遮住某条边时写 place.rim；
-- 形状不像单个圆盘时写 place.merged。圆形的组就是一个采集点，不论半径多大：并没有依据说游戏的所有点都从同样远的地方响应。
local function Refine(place)
	local name, x, y = place.name, place.x, place.y
	-- 每条边界一直找到比网格所看到的组稍微超出一点的地方
	local box = place.box
	local limit = math.min(2 * MAX_REACH, math.max(box[3] - box[1], box[4] - box[2]) / 2 + 2 * STEP)
	if not Under(name, x, y) then
		place.merged = true
		return
	end
	-- 组在过（x、y）的那条直线上的半宽，以及它的中点偏离该点多少；缺一条边时返回 nil
	local function Chord(dx, dy)
		local back, backRim = Edge(name, x, y, -dx, -dy, limit)
		local ahead, aheadRim = Edge(name, x, y, dx, dy, limit)
		if back and ahead then return (ahead + back) / 2, (ahead - back) / 2 end
		if backRim or aheadRim then place.rim = true else place.merged = true end
	end
	local half, shift = Chord(1, 0)
	if not half then return end
	x = x + shift
	half, shift = Chord(0, 1)
	if not half then return end
	y = y + shift
	-- 单个圆盘在各个方向上的宽度都相同。两个相邻的采集点若圆盘相互重叠，就会形成一个细长的组，而这个组在网格上不一定超过一个圆盘的大小。
	local slant = math.sqrt(0.5)
	local least, most, sum = math.huge, 0, 0
	for _, way in ipairs({ { 1, 0 }, { 0, 1 }, { slant, slant }, { slant, -slant } }) do
		half = Chord(way[1], way[2])
		if not half then return end
		least, most, sum = math.min(least, half), math.max(most, half), sum + half
	end
	local radius = sum / 4
	if most - least > ROUND or radius < MIN_REACH or radius > MAX_REACH then
		place.merged = true
		return
	end
	place.x, place.y, place.exact, place.reach = x, y, true, radius
	Learn(place.node.kind, radius)
end

-- 凑近看某个组：把它外接矩形放宽一个网格步长，在其中按 FINE 单位间隔取点，只取碰到了「组有响应的格子或其邻格」的那些点
local function NewJob(place, x0, y0, x1, y1)
	local half = width / 2
	local nearby, points = {}, {}
	for _, key in ipairs(place.keys) do
		nearby[key] = true
		for _, step in ipairs(AROUND) do nearby[key + step] = true end
	end
	for column = math.max(0, math.ceil((x0 - STEP) / FINE)), math.floor((x1 + STEP) / FINE) do
		for line = math.max(0, math.ceil((y0 - STEP) / FINE)), math.floor((y1 + STEP) / FINE) do
			local x, y = column * FINE, line * FINE
			if nearby[Round(x / STEP) + ROW * Round(y / STEP)] and (x - half) ^ 2 + (y - half) ^ 2 <= half * half then
				points[#points + 1] = column + ROW * line
			end
		end
	end
	return { place = place, points = points, next = 1, hits = {}, many = {}, arrows = {} }
end

-- 过这些点最贴近的那个圆（最小二乘）：它的圆心与半径，点太少或共线时返回 nil
local function Circle(points)
	local count = #points
	if count < 3 then return nil end
	local mx, my = 0, 0
	for _, point in ipairs(points) do mx, my = mx + point[1], my + point[2] end
	mx, my = mx / count, my / count
	local uu, uv, vv, uuu, vvv, uvv, vuu = 0, 0, 0, 0, 0, 0, 0
	for _, point in ipairs(points) do
		local u, v = point[1] - mx, point[2] - my
		uu, uv, vv = uu + u * u, uv + u * v, vv + v * v
		uuu, vvv, uvv, vuu = uuu + u * u * u, vvv + v * v * v, uvv + u * v * v, vuu + v * u * u
	end
	local det = uu * vv - uv * uv
	if det < 1e-6 * (uu + vv) ^ 2 then return nil end
	local a, b = (uuu + uvv) / 2, (vvv + vuu) / 2
	local x, y = (a * vv - b * uv) / det, (b * uu - a * uv) / det
	return mx + x, my + y, math.sqrt(x * x + y * y + (uu + vv) / count)
end

-- 凑近看某个组时会越界看到它的邻居：在那些有响应的点里，从组有响应的某个网格点出发逐点相连的，才算属于这个组。
-- 其余的属于另一个组里某个采集点的圆盘，那个组有自己的一次凑近查看。
local function Own(job, inside)
	local at, mine, stack = {}, {}, {}
	for _, point in ipairs(inside) do at[point[4]] = point end
	for _, key in ipairs(job.place.keys) do
		local x, y = key % ROW * STEP, math.floor(key / ROW) * STEP
		local column, line = Round(x / FINE), Round(y / FINE)
		for dx = -1, 1 do
			for dy = -1, 1 do
				local point = at[column + dx + ROW * (line + dy)]
				if point and not mine[point] and (point[1] - x) ^ 2 + (point[2] - y) ^ 2 <= FINE * FINE then
					mine[point] = true
					stack[#stack + 1] = point
				end
			end
		end
	end
	local list = {}
	while #stack > 0 do
		local point = table.remove(stack)
		list[#list + 1] = point
		for _, step in ipairs(AROUND) do
			local other = at[point[4] + step]
			if other and not mine[other] then
				mine[other] = true
				stack[#stack + 1] = other
			end
		end
	end
	return list
end

-- 凑近看过的组里的采集点：一个由 { x, y, 半径 } 组成的列表。
--
-- 游戏的每个点各有自己的半径，事先无从得知：要从组里读出来。某个采集点的圆心是组里的某个点；
-- 它的圆盘止于第一个没有响应的点，而组的轮廓就保持在离它这么远的地方。
-- 能据此看到最多轮廓的那个点给出一个采集点，那段轮廓被移除，如此重复直到剩下的不够为止。
-- 只有能解释「已找到的采集点都解释不了的」那些组点时，才允许再加一个采集点；
-- 最后若某个采集点所解释的东西别人也能解释，就把它去掉：单个圆盘不论半径多大，就是一个采集点，只算一个。
-- （2026-10-13 在游戏中看到：当时圆盘是按同一专业其他采集点量出的半径去找的，那天是 11.2 个单位。于是从稍远处响应的点被画成了两个并排的图标，「实际并不存在的重复」。）
--
-- 一簇密集、半径全都相同的采集点这样读会读错：排成方形的四个会被看成两个或三个更大的圆盘。
-- 所以要用该专业当前的半径把组再读一遍，当作它的所有采集点都是这个半径；
-- 只有当这种读法把组解释得明显更好时才被采纳（Misfit）。
--
-- 在游戏外用随机生成的点簇试过（Lueur-outils\harness\scan.py），半径相同或混合，也在跑着穿过的一片采集点上试过（walk.py，MIX=2）：
-- 单个采集点绝不会给出两个图标；倒是当某个圆盘几乎被邻居盖住时会少一个。
local function Fit(job)
	local set = job.hits[job.place.name]
	if not set then return nil end
	local inside, outline, outside = {}, {}, {}
	local asked = {}
	for _, key in ipairs(job.points) do asked[key] = true end
	for _, key in ipairs(job.points) do
		local x, y = key % ROW * FINE, math.floor(key / ROW) * FINE
		if set[key] then
			inside[#inside + 1] = { x, y, 0, key }
		else
			outside[#outside + 1] = { x, y }
		end
	end
	if #inside == 0 or #outside == 0 then return nil end
	inside = Own(job, inside)
	-- 轮廓取在有响应的点与没有响应的邻点的正中间。
	-- 每个组点到最近的「没有响应的点」之间的距离，是在凑近看的方格网上一圈一圈往外找的，一旦某一圈比已找到的更远就停下。（把它们两两逐一比较在大组上要花几十毫秒，会掉帧。）
	-- 某个点只要放得下一个圆盘，它就是一个可能的圆心。
	local centers = {}
	for _, point in ipairs(inside) do
		local key, ox, oy = point[4], 0, 0
		for _, side in ipairs(BESIDE) do
			local other = key + side[1]
			if asked[other] and not set[other] then ox, oy = ox + side[2], oy + side[3] end
		end
		if ox ~= 0 or oy ~= 0 then outline[#outline + 1] = { point[1] + ox * FINE / 2, point[2] + oy * FINE / 2 } end
		local nearest, ring = math.huge, 1
		while ring <= RINGS and ((ring - 1) * FINE) ^ 2 < nearest do
			for along = -ring, ring do
				for _, other in ipairs({ key + along + ROW * ring, key + along - ROW * ring, key + ring + ROW * along, key - ring + ROW * along }) do
					if asked[other] and not set[other] then
						local gap = (point[1] - other % ROW * FINE) ^ 2 + (point[2] - math.floor(other / ROW) * FINE) ^ 2
						if gap < nearest then nearest = gap end
					end
				end
			end
			ring = ring + 1
		end
		point[3] = math.sqrt(math.min(nearest, (RINGS * FINE) ^ 2))
		if point[3] >= MIN_REACH and point[3] <= MAX_REACH + FINE then centers[#centers + 1] = point end
	end

	local contour, discs -- 已找到的采集点还没解释的那些轮廓，以及这些采集点剩余轮廓中保持在离（x、y）这么远的半径上的点，误差不超过 `slack`；以及它们的数量
	local function Near(x, y, radius, slack)
		local low, high, list = math.max(0, radius - slack) ^ 2, (radius + slack) ^ 2, {}
		for _, point in ipairs(contour) do
			local gap = (point[1] - x) ^ 2 + (point[2] - y) ^ 2
			if gap >= low and gap <= high then list[#list + 1] = point end
		end
		return list
	end
	local function Votes(x, y, radius, slack)
		local low, high, count = math.max(0, radius - slack) ^ 2, (radius + slack) ^ 2, 0
		for _, point in ipairs(contour) do
			local gap = (point[1] - x) ^ 2 + (point[2] - y) ^ 2
			if gap >= low and gap <= high then count = count + 1 end
		end
		return count
	end
	-- 组里那些「已找到的采集点都解释不了」的点（point[6]）中，有多少落在离（x、y）这么远的半径上
	local function Gain(x, y, radius)
		local near, count = radius * radius, 0
		for _, point in ipairs(inside) do
			if not point[6] and (point[1] - x) ^ 2 + (point[2] - y) ^ 2 <= near then count = count + 1 end
		end
		return count
	end
	-- （x、y）到最近的「没有响应的点」之间的距离
	local function Room(x, y)
		local room = math.huge
		for _, point in ipairs(outside) do
			local gap = (point[1] - x) ^ 2 + (point[2] - y) ^ 2
			if gap < room then room = gap end
		end
		return math.sqrt(room)
	end
	local function Apart(x, y)
		for _, disc in ipairs(discs) do
			-- 离已找到的某个采集点太近：那会是同一个
			if (disc[1] - x) ^ 2 + (disc[2] - y) ^ 2 < MIN_APART * MIN_APART then return false end
		end
		return true
	end
	-- 多加一个采集点：它的圆盘所解释的那些组点，以及它所解释的轮廓，都不再计入下一个（连它圆盘里剩余的轮廓也不算）
	local function Add(x, y, radius)
		discs[#discs + 1] = { x, y, radius }
		local cover, high, rest = (radius + 1) ^ 2, (radius + TOLERANCE) ^ 2, {}
		for _, point in ipairs(inside) do
			if (point[1] - x) ^ 2 + (point[2] - y) ^ 2 <= cover then point[6] = true end
		end
		for _, point in ipairs(contour) do
			if (point[1] - x) ^ 2 + (point[2] - y) ^ 2 > high then rest[#rest + 1] = point end
		end
		contour = rest
	end
	-- 真正的圆心落在凑近看的各点之间：在（x、y）周围精确到单位，它是「以这个半径解释轮廓最多」的那些位置的中点
	local function Center(x, y, radius)
		local tries, top = {}, 0
		for dx = -2, 2 do
			for dy = -2, 2 do
				local count = Votes(x + dx, y + dy, radius, TOLERANCE)
				tries[#tries + 1] = { x + dx, y + dy, count }
				if count > top then top = count end
			end
		end
		local sx, sy, count = 0, 0, 0
		for _, try in ipairs(tries) do
			if try[3] >= top - 1 then sx, sy, count = sx + try[1], sy + try[2], count + 1 end
		end
		return sx / count, sy / count
	end
	-- 从这里附近经过的那个圆盘的圆心与半径：半径是轮廓离圆心的平均距离。
	-- 邻居的轮廓在与它相接的地方会把这个平均值拉高：但圆盘确实止于第一个没有响应的点之前。
	local function Polish(x, y, radius)
		for _ = 1, 2 do
			x, y = Center(x, y, radius)
			for _ = 1, 2 do
				local list, sum = Near(x, y, radius, TOLERANCE), 0
				for _, point in ipairs(list) do sum = sum + math.sqrt((point[1] - x) ^ 2 + (point[2] - y) ^ 2) end
				if list[1] then radius = sum / #list end
			end
		end
		return x, y, math.min(radius, Room(x, y) + SNUG / 3)
	end
	-- 那里放得下一个圆盘吗？它内部不能含有任何没有响应的点，而且贴着它边缘经过的轮廓要顺着它走：
	-- 一个把多个采集点圈进去的圆会把它们的轮廓切断而不是顺着走。
	local function Sound(x, y, radius)
		return radius >= MIN_REACH and radius <= MAX_REACH and Room(x, y) >= radius - SNUG
			and Votes(x, y, radius, TIGHT) >= HUG * Votes(x, y, radius, WIDE)
	end
	-- 这个点所看到的轮廓对应的圆盘：它的圆心、半径，以及它解释了多少轮廓（那里放不下圆盘时为 0）。
	-- 给出它的是贴着从这个点看到的轮廓最贴近的那个圆，不论这个点从哪个方向看到；
	-- 看的范围太宽时，这段轮廓有时属于好几个采集点：那就凑得更近再看，最后只看这个点本身。
	local function Disc(center)
		local x, y, radius
		for _, slack in ipairs({ WIDE, TOLERANCE }) do
			x, y, radius = Circle(Near(center[1], center[2], center[3] + (slack == WIDE and AHEAD or 0.5), slack))
			if x then
				x, y, radius = Polish(x, y, radius)
				if Sound(x, y, radius) then return x, y, radius, Votes(x, y, radius, TOLERANCE) end
			end
		end
		x, y, radius = Polish(center[1], center[2], center[3] + 0.5)
		return x, y, radius, Sound(x, y, radius) and Votes(x, y, radius, TOLERANCE) or 0
	end

	-- 解读这个组：每个采集点各用自己的半径，或全都用 `same` 这个半径
	local function Read(same)
		contour, discs = outline, {}
		for _, point in ipairs(inside) do point[5], point[6] = math.huge, nil end
		local first
		while #discs < MAX_DISCS do
			-- 最好的圆心：它周围等距处聚集的轮廓最多。
			-- 剩余轮廓只会减少：某个圆心当初解释的轮廓不够多的话，（point[5]）就不再重算它。
			local best, bestVotes = nil, MIN_VOTES - 1
			for _, center in ipairs(centers) do
				if center[5] > bestVotes then
					local count = 0
					if not Apart(center[1], center[2]) then
						count = 0
					elseif not same then
						count = Votes(center[1], center[2], center[3] + AHEAD, WIDE)
					elseif center[3] >= same - TOLERANCE - 0.5 then
						count = Votes(center[1], center[2], same, TOLERANCE)
					end
					center[5] = count
					if count > bestVotes then best, bestVotes = center, count end
				end
			end
			if not best then break end
			if same then
				-- 要的是一整段轮廓弧，而不是已找到的采集点留下的碎屑
				local x, y = Center(best[1], best[2], same)
				local votes = Votes(x, y, same, TOLERANCE)
				first = first or votes
				if votes < MIN_VOTES or votes < first * SHARE or not Apart(x, y) then break end
				Add(x, y, same)
			else
				-- 它周围要有一段轮廓弧；若要再加一个采集点，还要有已找到的采集点都解释不了的组点：否则这个圆心被排除，换下一个。
				local x, y, radius, votes = Disc(best)
				if votes >= MIN_VOTES and Apart(x, y) and (not discs[1] or Gain(x, y, radius) >= MIN_LOOSE) then
					Add(x, y, radius)
				else
					best[5] = 0
				end
			end
		end
		if not discs[1] then return nil end
		-- 夹在另外两个中间的采集点几乎露不出自己的轮廓。
		-- 于是会剩下一些已找到的采集点都解释不了的组点：
		-- 解释得最多的那个点给出一个采集点，读不出它自己的半径时，就借用组里第一个采集点的半径。
		local radius = discs[1][3]
		while #discs < MAX_DISCS do
			local best, bestCount, counts = nil, 0, {}
			for index, center in ipairs(centers) do
				local count = (not same or center[3] >= same - TOLERANCE - 0.5) and Apart(center[1], center[2]) and Gain(center[1], center[2], radius) or 0
				counts[index] = count
				if count > bestCount then best, bestCount = center, count end
			end
			if bestCount < MIN_LOOSE then break end
			local sx, sy, count = 0, 0, 0
			for index, center in ipairs(centers) do
				if counts[index] == bestCount and (center[1] - best[1]) ^ 2 + (center[2] - best[2]) ^ 2 <= (2 * FINE) ^ 2 then
					sx, sy, count = sx + center[1], sy + center[2], count + 1
				end
			end
			Add(sx / count, sy / count, radius)
		end
		return discs
	end
	-- 某次解读没能解释清楚组里的哪些东西：
	-- 轮廓点不在任何圆盘边缘上的，或落在某个圆盘内部的；
	-- 没有响应却被某个圆盘包含的点；
	-- 以及按半权重计的、没有任何圆盘包含的组点。
	local function Misfit(list)
		local count = 0
		for _, point in ipairs(outline) do
			local on, within = false, false
			for _, disc in ipairs(list) do
				local gap = math.sqrt((point[1] - disc[1]) ^ 2 + (point[2] - disc[2]) ^ 2) - disc[3]
				if gap < -TOLERANCE then within = true elseif gap <= TOLERANCE then on = true end
			end
			if within or not on then count = count + 1 end
		end
		for _, point in ipairs(outside) do
			for _, disc in ipairs(list) do
				if (point[1] - disc[1]) ^ 2 + (point[2] - disc[2]) ^ 2 < math.max(0, disc[3] - SNUG) ^ 2 then
					count = count + 1
					break
				end
			end
		end
		for _, point in ipairs(inside) do
			local covered = false
			for _, disc in ipairs(list) do
				if (point[1] - disc[1]) ^ 2 + (point[2] - disc[2]) ^ 2 <= (disc[3] + 1) ^ 2 then
					covered = true
					break
				end
			end
			if not covered then count = count + 0.5 end
		end
		return count
	end

	-- 采集点要尽可能少：
	-- 某个采集点解释的东西别人也能解释，那它就是多余的，组点和轮廓都算。
	-- （两个紧挨的采集点有时被读成一个更大的圆盘，后来又各自分开：走掉的是那个大的。）
	local function Idle(list, index)
		local disc, own = list[index], 0
		local function Elsewhere(point, slack)
			for other, with in ipairs(list) do
				if other ~= index and (point[1] - with[1]) ^ 2 + (point[2] - with[2]) ^ 2 <= (with[3] + slack) ^ 2 then return true end
			end
			return false
		end
		for _, point in ipairs(inside) do
			if (point[1] - disc[1]) ^ 2 + (point[2] - disc[2]) ^ 2 <= (disc[3] + 1) ^ 2 and not Elsewhere(point, 1) then own = own + 1 end
		end
		for _, point in ipairs(outline) do
			local gap = math.sqrt((point[1] - disc[1]) ^ 2 + (point[2] - disc[2]) ^ 2) - disc[3]
			if gap >= -TOLERANCE and gap <= TOLERANCE and not Elsewhere(point, TOLERANCE) then own = own + 1 end
		end
		return own < SPARE
	end
	local function Prune(list)
		local index = 1
		while list[2] and index <= #list do
			if Idle(list, index) then
				table.remove(list, index)
				index = 1
			else
				index = index + 1
			end
		end
		return list, Misfit(list)
	end

	-- 游戏的两个点一起响应时，提示框会把它们的名字写两遍，各占一行。
	-- 于是有两个圆盘，重叠区域被试探过、而名字从未被写两遍的，就说明是游戏的单个点，只是它不以圆形响应：它们合成一个，大小足以盖住那两个（第四个字段会说明：它的半径不是量出来的）。
	-- （2026-10-15 在游戏中看到两次：一处 Pacifique，然后一处 Terrestrine，都被两个图标表示、「在一个组里」，相距十个单位，半径与其他草药相同；两次鼠标下的那个点都带着「采集点比玩家低」的箭头。
	-- 在假客户端里，一个横向响应距离是纵向 1.2 倍的点，每次扫描都会给出两个图标：光看组的形状，在凑近看的精度下分不出它和两个圆点。
	-- 至于游戏会不会把两个重叠点的名字写两遍，还没见到；如果它不这么做，两个靠近的采集点就只会有一个图标（在假客户端里，密集的点对有一半以上是这种情况）。
	-- 所以 Lueur 只在见过游戏这么做之后才采信它，或者在有箭头时采信：游戏中见到的三处重复都属于这种情况，而同名的两个箭头相互重叠本来就少见。
	local twice = job.many[job.place.name] or {}
	local trusted = Doubled() or job.arrows[job.place.name] == true
	local function Alone(a, b)
		local shared = 0
		for _, point in ipairs(inside) do
			if (point[1] - a[1]) ^ 2 + (point[2] - a[2]) ^ 2 <= (a[3] - SHARED_IN) ^ 2
				and (point[1] - b[1]) ^ 2 + (point[2] - b[2]) ^ 2 <= (b[3] - SHARED_IN) ^ 2 then
				if twice[point[4]] then return false end
				shared = shared + 1
			end
		end
		return shared >= MIN_SHARED
	end
	local function Join(list)
		if not list or not trusted then return list end
		local index = 1
		while list[2] and index < #list do
			local a, joined = list[index], false
			for other = index + 1, #list do
				local b = list[other]
				if Alone(a, b) then
					-- 它的圆心是这两个圆盘原先覆盖的那些组点的中点，半径取到其中最远的那个点
					local sx, sy, count, mine = 0, 0, 0, {}
					for _, point in ipairs(inside) do
						if (point[1] - a[1]) ^ 2 + (point[2] - a[2]) ^ 2 <= (a[3] + 1) ^ 2
							or (point[1] - b[1]) ^ 2 + (point[2] - b[2]) ^ 2 <= (b[3] + 1) ^ 2 then
							sx, sy, count = sx + point[1], sy + point[2], count + 1
							mine[#mine + 1] = point
						end
					end
					local x, y, radius = sx / count, sy / count, 0
					for _, point in ipairs(mine) do radius = math.max(radius, math.sqrt((point[1] - x) ^ 2 + (point[2] - y) ^ 2)) end
					list[index] = { x, y, radius + 1, true }
					table.remove(list, other)
					joined = true
					break
				end
			end
			if joined then index = 1 else index = index + 1 end
		end
		return list
	end

	-- 游戏的某个点可能以方形响应，而不是圆形：
	-- 2026-10-15 在游戏中看到（/lueur scan，一处 Terrestrine 的区域：边长 22 个单位、边缘笔直；其他草药读出 11 到 14 个单位的半径，也印证了这一点）。
	-- 单个方形有时被读成两个并排的圆盘，相距十个单位：那天见到的重复就是这么来的，排列方式与假客户端一致（十个方形里有一个，横向或纵向）。
	-- 所以一个组里填满外接矩形、近乎正方的那些点，就是这个单独的点：正中放一个圆盘盖住那个方形。
	-- 两个重叠的圆点会让矩形的四角空着，而两个并排的方形会组成一个大长方形。
	local function Square(list)
		if not list or not list[2] then return list end
		local x0, y0, x1, y1, mine = math.huge, math.huge, -math.huge, -math.huge, {}
		for _, point in ipairs(inside) do
			x0, y0, x1, y1 = math.min(x0, point[1]), math.min(y0, point[2]), math.max(x1, point[1]), math.max(y1, point[2])
			mine[point[4]] = true
		end
		local wide, tall = x1 - x0 + FINE, y1 - y0 + FINE
		if math.max(wide, tall) > SQUARE_RATIO * math.min(wide, tall) then return list end
		-- 也不比游戏的一个点更大：两个紧挨的方形会组成更宽的矩形
		if math.max(wide, tall) > 2 * reaches[job.place.node.kind].value + FINE then return list end
		local asked, answered = 0, 0
		for _, key in ipairs(job.points) do
			local x, y = key % ROW * FINE, math.floor(key / ROW) * FINE
			if x >= x0 and x <= x1 and y >= y0 and y <= y1 then
				asked = asked + 1
				if mine[key] then answered = answered + 1 end
			end
		end
		if answered < SQUARE_FILL * asked then return list end
		return { { (x0 + x1) / 2, (y0 + y1) / 2, math.sqrt(wide * wide + tall * tall) / 2, true } }
	end

	-- 只有在第二种读法有可能胜出时才做：它必须把组解释得足够好，而且明显优于第一种读法。
	local own, left = Read(), math.huge
	if own then own, left = Prune(own) end
	local known = reaches[job.place.node.kind]
	if known.measured and left >= CLEARLY then
		local same = Read(known.value)
		if same then
			local rest
			same, rest = Prune(same)
			if rest <= WELL and rest + CLEARLY <= left then return Join(Square(same)) end
		end
	end
	return Join(Square(own))
end

-- 本次扫描不凑近看的组（免得花太多时间）：
-- 碰到它的、已摆好的采集点留在原地；
-- 没有的话它就只有一个位置，即它的中心。
local function Rough(places, place, map)
	local mine = map and Placed(place.name, place.keys, map) or {}
	if not mine[1] then
		places[#places + 1] = place
		return
	end
	for _, marker in ipairs(mine) do
		places[#places + 1] = { name = place.name, node = place.node, set = place.set, pin = marker }
	end
end

-- 网格做完了：属于所需采集点的每个点组都变成一个位置，若上次扫描已经知道它就立刻精确，否则要 refine 或凑近看
local function Sort()
	local places, refines, jobs, fine = {}, {}, {}, 0
	local map = MapPosition() -- 没有地图时，位置不在两次扫描之间保留

	local heard = {} -- 本次扫描至少读到过一个名字的那些专业
	lastNames = {}
	for name, set in pairs(scan.hits) do
		local points, gray = 0, false
		for _, value in pairs(set) do
			points = points + 1
			if value == 2 then gray = true end
		end
		lastNames[name] = { points = points, gray = gray }
		local node = ns.NodeOf(name)
		if node then heard[node.kind] = true end
		if node and Wanted(node.kind) then
			for _, keys in ipairs(Groups(set)) do
				local x0, y0, x1, y1, x, y = Box(keys)
				local place = { name = name, node = node, set = set, keys = keys, x = x, y = y, box = { x0, y0, x1, y1 } }
				-- 单个圆盘最多能覆盖多少网格：任何可能是它的组都会照此试一遍，不论已量出的采集点半径是多少
				local span = 2 * MAX_REACH + 1
				local single = x1 - x0 <= span and y1 - y0 <= span
				local pin = map and Pinned(name, x, y, math.max(x1 - x0, y1 - y0)) or nil
				-- 当初被小地图边缘截断时摆下的，如今整个都落在里面：它的圆心可以靠各条边界来找
				if pin and pin.rim and math.sqrt((x - width / 2) ^ 2 + (y - width / 2) ^ 2) + Radius(pin) + STEP < width / 2 then
					pin = nil
				end
				local split = map and not pin and Known(name, keys) or nil
				if map and not pin and not split and AtRim(keys) then
					-- 在小地图边缘，采集点的位置读不准，被截断的圆盘会被当成好几个：单靠它们就能解释这个组的、已摆好的采集点留在原地。
					local mine, whole = Placed(name, keys, map)
					if whole then split = mine end
				end
				if pin then
					place.pin, place.single = pin, true
					places[#places + 1] = place
				elseif split then
					for _, marker in ipairs(split) do
						places[#places + 1] = { name = name, node = node, set = set, pin = marker }
					end
				elseif single then
					refines[#refines + 1] = place
					places[#places + 1] = place
				else
					local job = NewJob(place, x0, y0, x1, y1)
					if fine + #job.points <= MAX_FINE or (fine == 0 and #job.points <= 3 * MAX_FINE) then
						fine = fine + #job.points
						jobs[#jobs + 1] = job
					else
						Rough(places, place, map)
					end
				end
			end
		end
	end
	scan.places, scan.refines, scan.jobs, scan.fine, scan.map, scan.heard = places, refines, jobs, fine, map, heard
	scan.phase = "refine"
end

-- 某个组里的采集点是否在山洞里？
-- 在组里好几个采集点一起响应的地方，游戏按采集点各写一次它们的名字，有的灰有的不灰，却不说哪个对应哪个：
-- 所以只看这个采集点单独响应的那些点，没有的话就取它的圆心。
local function GrayOf(job, set, discs, disc)
	local gray, plain = 0, 0
	for _, key in ipairs(job.points) do
		local value = set[key]
		if value then
			local x, y = key % ROW * FINE, math.floor(key / ROW) * FINE
			local alone = (x - disc[1]) ^ 2 + (y - disc[2]) ^ 2 <= disc[3] * disc[3]
			for _, other in ipairs(discs) do
				if other ~= disc and (x - other[1]) ^ 2 + (y - other[2]) ^ 2 <= other[3] * other[3] then alone = false end
			end
			if alone then
				if value == 2 then gray = gray + 1 else plain = plain + 1 end
			end
		end
	end
	if gray + plain == 0 then return GrayAt(set, disc[1], disc[2], FINE) end
	return gray > plain
end

-- 凑近看过的组给出它的各个采集点，没有的话给出它的中心
local function EndJob(job)
	local place = job.place
	local discs = Fit(job)
	local set = job.hits[place.name]
	scan.looked = scan.looked + 1
	if discs then
		-- 单个采集点，整个都在小地图内：它的圆盘说明这个专业的点能响应多远
		local alone = #discs == 1
		if alone and not discs[1][4] and not place.rim and not AtRim(place.keys) then Learn(place.node.kind, discs[1][3]) end
		for _, disc in ipairs(discs) do
			scan.places[#scan.places + 1] = { name = place.name, node = place.node, set = place.set, keys = place.keys, x = disc[1], y = disc[2],
				fitted = not alone, exact = alone, reach = disc[3], rim = place.rim, gray = GrayOf(job, set, discs, disc) }
		end
	else
		scan.places[#scan.places + 1] = place
	end
end

-- 这个集合的网格里有没有点在离（x、y）不到 `range` 个单位的地方？
-- 集合可以是某个名字的响应结果（点编号 -> 值），也可以是某个组的点列表（`list`）。
local function Heard(set, x, y, range, list)
	if not set then return false end
	for first, second in pairs(set) do
		local key = list and second or first
		if (key % ROW * STEP - x) ^ 2 + (math.floor(key / ROW) * STEP - y) ^ 2 <= range * range then return true end
	end
	return false
end

-- 扫描完成：它的各个位置变成已知的采集点。每个位置依次尝试：
-- 已经摆在那里的采集点（`pin`），否则离它最近的同名已知采集点，否则新建一个。
-- 已知的采集点在两次扫描之间是同一个对象：它保留自己的图标，而且只有量到比现有更好的位置才改变位置。
local function Finish()
	local half = width / 2
	local radius, turning, facing = View()
	local map, px, py, wide, tall = MapPosition()
	local anchored = map ~= nil and radius ~= nil and not (turning and not facing)
	local found, claimed, loose, fresh, again = {}, {}, {}, false, false

	local function Keep(marker, place)
		claimed[marker] = true
		-- Lueur 对这个名字的了解此后可能变了：客户端刚加载完的某株草药的产出物
		marker.node, marker.held, marker.missed = place.node, nil, 0
		found[#found + 1] = marker
	end
	for _, place in ipairs(scan.places) do
		local marker = place.pin
		if not marker then
			loose[#loose + 1] = place
		elseif not claimed[marker] then
			Keep(marker, place)
			marker.age = marker.age + 1
			if place.single then marker.fitted = nil end
			-- （组里的采集点沿用凑近看时得出的结论：网格分不出这一个与它邻居哪个是灰的）
			if not marker.fitted then
				local gray = GrayAt(place.set, marker.x, marker.y, STEP)
				if gray ~= nil then marker.gray = gray end
			end
		end
	end

	-- 其余的位置，各自带上它在区域地图上的位置，以及与每个同名已知采集点相隔多少：
	-- 有地图时按米计，没有地图时按小地图单位计
	local perYard = anchored and half / radius or 1 -- 每单位间距折合多少个小地图单位
	local matches = {}
	for _, place in ipairs(loose) do
		-- 同名的两个采集点若相距不到一个圆盘半径，会一起响应，一次扫描会把它们都摆上：所以单独一个位置若离某个已知采集点这么近，就是它。
		-- 在小地图边缘，采集点的圆盘被截断、位置读不准，它的轮廓有时被当成两个采集点：所以在那里看到的位置，要在更远的距离上才认作已知的那个点。
		local reach = place.reach or reaches[place.node.kind].value
		local limit = math.max(anchored and MERGE or 0, reach / perYard)
		local rimLimit = limit + 2 * reach / perYard
		place.depth = half - math.sqrt((place.x - half) ^ 2 + (place.y - half) ^ 2)
		if anchored then
			local dx, dy = place.x - half, place.y - half
			local yards = math.sqrt(dx * dx + dy * dy) / half * radius
			local way = math.atan2(dx, dy) -- 从小地图上方起顺时针方向
			if turning then way = way - facing end
			place.yards = yards
			place.mx, place.my = px + yards * math.sin(way) / wide, py - yards * math.cos(way) / tall
		end
		for _, old in ipairs(markers) do
			if not claimed[old] and old.name == place.name and old.map == (anchored and map or nil) then
				local gap
				if anchored then
					gap = math.sqrt(((old.mx - place.mx) * wide) ^ 2 + ((old.my - place.my) * tall) ^ 2)
				else
					gap = math.sqrt((old.x - place.x) ^ 2 + (old.y - place.y) ^ 2)
				end
				-- （距离放宽时，还要这个采集点有可能是那里响应的东西：它的圆盘碰到这个组）
				if gap <= limit or ((place.rim or old.rim) and gap <= rimLimit and Heard(place.keys, old.x, old.y, Radius(old) + STEP / 2 + 1, true)) then
					matches[#matches + 1] = { gap = gap, place = place, marker = old }
				end
			end
		end
	end
	table.sort(matches, function(a, b) return a.gap < b.gap end)

	-- 把某次测量的位置交给一个采集点，权重是它原有位置的 `weight` 分之一（0 表示直接替换）。
	-- 它的图标从原来所在的地方出发。
	local function Put(marker, place, weight)
		if anchored then
			local mx, my = (marker.mx * weight + place.mx) / (weight + 1), (marker.my * weight + place.my) / (weight + 1)
			marker.dmx, marker.dmy = (marker.dmx or 0) + marker.mx - mx, (marker.dmy or 0) + marker.my - my
			marker.mx, marker.my = mx, my
		else
			marker.x, marker.y = (marker.x * weight + place.x) / (weight + 1), (marker.y * weight + place.y) / (weight + 1)
		end
		marker.count = weight + 1
	end
	for _, match in ipairs(matches) do
		local place, marker = match.place, match.marker
		if not place.marker and not claimed[marker] then
			place.marker = marker
			Keep(marker, place)
			local gray = place.gray
			if gray == nil then gray = GrayAt(place.set, place.x, place.y, STEP) end
			if gray ~= nil then marker.gray = gray end
			local units = match.gap * perYard
			local worth, had = Worth(place), marker.worth
			local weight -- 已知位置相对新位置的权重；nil 表示保留原位置
			if worth > had then
				weight = 0
			elseif worth < had then
				-- 权重更低的测量不会移动采集点，除非凑近看时在远处找到一个「按边界看是孤立」的采集点：那是两个采集点被当成了一个
				if worth == FITTED and units >= SLACK then weight = 0 end
			elseif worth == SURE then
				-- 在测量误差范围内就在那里被重新找到：它不动
				if units >= STILL then weight = 0 end
			elseif worth == RIM_PLACE then
				-- 在边缘处，两者中较好的是看到圆盘更多的那个：也就是更靠里的那个
				if place.depth > marker.depth + 1 then weight = 0 end
			else
				-- 两个近似位置每次扫描都会略微变化：取它们的平均
				weight = math.min(marker.count, AVERAGE)
			end
			if weight then
				Put(marker, place, weight)
				marker.exact, marker.fitted, marker.rim, marker.worth, marker.depth = place.exact, place.fitted, place.rim, worth, place.depth
				marker.reach = place.reach or marker.reach
			elseif place.fitted then
				marker.fitted = true -- 它属于某个拆开过的组：Known 会用到它
			end
			if place.fitted or place.exact then marker.age = 0 end
		end
	end
	for _, place in ipairs(loose) do
		if not place.marker then
			local gray = place.gray
			if gray == nil then gray = GrayAt(place.set, place.x, place.y, STEP) end
			found[#found + 1] = { name = place.name, node = place.node, x = place.x, y = place.y, gray = gray or false,
				exact = place.exact, fitted = place.fitted, rim = place.rim, worth = Worth(place), depth = place.depth, reach = place.reach,
				age = 0, count = 1, missed = 0, far = false, born = GetTime(),
				map = anchored and map or nil, mx = place.mx, my = place.my, yards = place.yards }
			fresh = true
		end
	end

	-- 本次扫描没能重新找到的那些已知采集点。
	-- 任何一个都不会留在扫描所见之物的旁边：一个采集点绝不显示两次。
	-- （2026-10-13 在游戏中看到，配合轮换：「小地图经常把同一处资源显示好几次」。当时没被重新找到的采集点会留两次扫描，而只要追踪轮换间隔不到三秒，就没有上限。）
	local other = turn.kind and anchored and (turn.kind == "herb" and "ore" or "herb") or nil
	local now = GetTime()
	local picked = pickedAt ~= nil and now - pickedAt <= PICK_TIME
	local sighted = #found -- 在此之前，`found` 只装本次扫描所看到的
	for _, old in ipairs(markers) do
		if not claimed[old] then
			local kind, keep = old.node.kind, false
			local twin = false -- 这次扫描有没有在很近处摆下同名的采集点？那就是它
			for index = 1, sighted do
				local near = found[index]
				if near.name == old.name and (near.x - old.x) ^ 2 + (near.y - old.y) ^ 2 < (TWIN * Radius(old)) ^ 2 then twin = true end
			end
			if twin or old.map ~= map or not Wanted(kind) then
				-- 重复的、留在另一张地图上的，或不再需要的
			elseif kind == other then
				-- 追踪轮换：被关掉的那个专业没有可供查找的点。
				-- 它的采集点就一直保持原样，直到轮到它。
				-- 但若某个采集点的名字在它附近响应过，它的点还看得见，扫描就会把它当成另一个采集点。
				keep = not Heard(scan.hits[old.name], old.x, old.y, Radius(old) + STEP)
				old.held = keep or nil
			elseif not old.far and not scan.heard[kind] then
				-- 本次扫描没读到这个专业的任何名字：切换追踪之后游戏的点会慢一拍，或者提示框什么也没回答。
				-- 这种情况下它的采集点要连续两次扫描都这样才消失。
				-- 但玩家刚采集过的那个，以及因为没有更好的选择而摆在组中心的那个除外。
				old.missed = (old.missed or 0) + 1
				keep = old.missed < MISSES and old.worth > ROUGH and not (picked and old.yards ~= nil and old.yards <= PICK_REACH)
				again = again or keep
			end
			-- （其他情况下扫描读到了这个专业的采集点却没读到它：它已经不在那里了）
			if keep then found[#found + 1] = old else Fade(old) end
		end
	end

	turn.scanned = true
	-- 站着不动时，没有东西从小地图边缘进来：没有新东西，扫描就拉长间隔
	local moved = map ~= spot.map or px ~= spot.x or py ~= spot.y
	spot.map, spot.x, spot.y = map, px, py
	if fresh or moved or again then slow = 1 else slow = math.min(slow * 2, MAX_SLOW) end
	wait = WAIT * slow
	last.points, last.seconds, last.jobs = probes - scan.probes, now - scan.started, scan.looked
	markers, scan, refit = found, nil, false
	seen.map = nil -- 跟随会在下一帧把一切重新摆放
	ns.ForgetSkills()
	Draw()
end

-- 把扫描推进一帧。虚拟鼠标只在这个调用期间开启。
local function Advance()
	if scan.phase == "grid" then
		for index = scan.next, math.min(scan.next + PER_FRAME - 1, #grid) do
			local key = grid[index]
			Probe(key % ROW * STEP, math.floor(key / ROW) * STEP, scan.hits, key)
		end
		scan.next = scan.next + PER_FRAME
		if scan.next > #grid then Sort() end
	elseif scan.refines[1] then
		do -- 每帧处理一个位置：它所需的试探次数和一帧的网格量相当
			local place = table.remove(scan.refines)
			Refine(place)
			if place.merged or place.rim then
				-- 尽管它不大，也不是单个圆盘，或者是被小地图边缘截断的圆盘：
				-- 它的采集点要靠轮廓来找，和大组一起处理
				for index, other in ipairs(scan.places) do
					if other == place then
						table.remove(scan.places, index)
						break
					end
				end
				local job = NewJob(place, place.box[1], place.box[2], place.box[3], place.box[4])
				if scan.fine + #job.points <= MAX_FINE or (scan.fine == 0 and #job.points <= 3 * MAX_FINE) then
					scan.fine = scan.fine + #job.points
					scan.jobs[#scan.jobs + 1] = job
				else
					Rough(scan.places, place, scan.map)
				end
			end
		end
	elseif scan.jobs[1] then
		local job = scan.jobs[1]
		for index = job.next, math.min(job.next + PER_FRAME - 1, #job.points) do
			local key = job.points[index]
			Probe(key % ROW * FINE, math.floor(key / ROW) * FINE, job.hits, key, job)
		end
		job.next = job.next + PER_FRAME
		if job.next > #job.points then
			table.remove(scan.jobs, 1)
			EndJob(job)
		end
	else
		Finish()
	end
end

---------------------------------------------------------------------------
-- 追踪，以及它们的轮换
---------------------------------------------------------------------------

-- 已开启追踪的那些专业，以及每个采集追踪在游戏列表中的位置；
-- 游戏不提供时为 nil
local function Finders()
	local count = SafeCall(C_Minimap.GetNumTrackingTypes)
	if type(count) ~= "number" then return nil end
	local on, listed = {}, {}
	for index = 1, count do
		local info = SafeCall(C_Minimap.GetTrackingInfo, index)
		if type(info) == "table" then
			local spell, active = info.spellID, info.active
			if IsSecret(spell) or IsSecret(active) then return nil end
			local kind = spell and FINDERS[spell]
			if kind then
				listed[kind] = index
				if active then on[kind] = true end
			end
		end
	end
	return on, listed
end

local function Casting(read)
	if not read then return false end
	local ok, name = pcall(read, "player")
	return ok and (IsSecret(name) or name ~= nil)
end

-- 切换追踪会施放一个法术：玩家正在采集、引导或搜索时不做
local function Busy()
	return looting or Casting(UnitCastingInfo) or Casting(UnitChannelInfo)
end

-- 请游戏打开这个专业的追踪（`index`，游戏列表里的序号）。
-- 游戏会施放一个法术：追踪要过一瞬才变（Blizzard_Minimap 自己的菜单里这么说），而且法术没准备好就完全不变。
-- 请求发出去了就返回 true。
local function Ask(kind, index)
	turn.want, turn.at, turn.tries = kind, GetTime(), (turn.tries or 0) + 1
	return (pcall(C_Minimap.SetTracking, index, true))
end

-- 两个采集专业：游戏一次只显示一种追踪的点。
-- 所以当玩家离开上次切换的地点足够远、且这中间至少做过一次扫描时，Lueur 就打开另一个。
-- 发出请求则返回 true。
local function Switch(kind, index)
	if not C_Minimap.SetTracking or Busy() then return false end
	local map, x, y, wide, tall = MapPosition()
	if not map then return false end
	if map ~= turn.map then -- 换了地图：距离从这里算起
		turn.map, turn.x, turn.y = map, x, y
		return false
	end
	local east, north = (x - turn.x) * wide, (y - turn.y) * tall
	local yards = ns.GetOption("nodeSwitchYards")
	if not turn.scanned or east * east + north * north < yards * yards then return false end
	turn.x, turn.y, turn.scanned, turn.tries = x, y, false, 0
	return Ask(kind, index)
end

local function StartScan()
	wait = WAIT * slow
	-- 战斗中不做，小地图被隐藏时不做，真正的鼠标停在上面时也不做：虚拟鼠标会改变它的提示框所显示的内容
	if InCombatLockdown() or not Minimap:IsVisible() or Minimap:IsMouseOver() then return end
	-- 追踪刚变过：游戏的点还不是它所显示的那些
	local since = turn.changed and GetTime() - turn.changed
	if since and since < SWITCH_SETTLE then
		wait = SWITCH_SETTLE - since
		return
	end
	local on, listed = Finders()
	turn.kind = nil
	if on then
		local alternating = ns.GetOption("nodeSwitch") and Wanted("herb") and Wanted("ore") and listed.herb and listed.ore
		if turn.want then
			if on[turn.want] or not alternating then
				turn.want = nil -- 切换已经发生，或者不再需要切换了
			elseif GetTime() - turn.at >= SWITCH_RETRY then
				-- 游戏没有执行请求的切换：法术还没准备好。
				-- 于是重新请求，请求几次；之后就等下一次机会。
				if turn.tries >= SWITCH_TRIES then
					turn.want = nil
				elseif C_Minimap.SetTracking and not Busy() then
					Ask(turn.want, listed[turn.want])
					wait, slow = SWITCH_WAIT, 1
					return
				end
			end
		end
		if alternating and (on.herb == true) ~= (on.ore == true) then
			turn.kind = on.herb and "herb" or "ore"
			local other = on.herb and "ore" or "herb"
			if not turn.want and Switch(other, listed[other]) then
				wait, slow = SWITCH_WAIT, 1
				return
			end
		end
		if not ((on.herb and Wanted("herb")) or (on.ore and Wanted("ore"))) then
			if turn.want then
				-- 两种追踪之间，等切换用的法术发出去的这段时间：什么都不会消失
				wait = SWITCH_POLL
				return
			end
			-- 小地图上没有什么可找的
			wait = IDLE_WAIT
			Clear()
			return
		end
	end
	left, bottom, scale, width = Minimap:GetLeft(), Minimap:GetBottom(), Minimap:GetEffectiveScale(), Minimap:GetWidth()
	if not (left and bottom and scale and width) or width <= 0 then return end
	if gridWidth ~= width then
		gridWidth, grid = width, {}
		local half = width / 2
		for column = 0, math.floor(width / STEP) do
			for line = 0, math.floor(width / STEP) do
				local dx, dy = column * STEP - half, line * STEP - half
				if dx * dx + dy * dy <= half * half then grid[#grid + 1] = column + ROW * line end
			end
		end
	end
	scan = { phase = "grid", next = 1, hits = {}, probes = probes, started = GetTime(), looked = 0 }
end

local function Lit()
	Minimap:SetUsingSoftCursor(true)
	Advance()
end

local function OnUpdate(_, elapsed)
	if scan then
		left, bottom, scale = Minimap:GetLeft(), Minimap:GetBottom(), Minimap:GetEffectiveScale()
		if InCombatLockdown() or not Minimap:IsVisible() or Minimap:IsMouseOver() or not (left and bottom and scale) then
			scan, wait = nil, WAIT
		else
			local ok, problem = pcall(Lit)
			pcall(Minimap.SetUsingSoftCursor, Minimap, false)
			if not ok then
				-- 游戏拒绝了：不再坚持，/lueur scan 会说明原因
				broken, scan = tostring(problem), nil
				ns.UpdateNodes()
				if ns.Refresh then ns.Refresh() end -- Menu.lua：小地图那一页置灰
				return
			end
		end
	else
		wait = wait - elapsed
		if wait <= 0 then StartScan() end
	end
	Follow(elapsed)
end

---------------------------------------------------------------------------
-- 小地图的提示框
---------------------------------------------------------------------------

-- 鼠标停在玩家技能还采不了的采集点上时：在它的名字下方，写出它所需的要求，写法与游戏对不可用物品的写法一致
local function OnTooltip(tooltip, data)
	if not (ns.db and ns.db.enabled) or IsSecret(data) or type(data) ~= "table" then return end
	local lines = data.lines
	if IsSecret(lines) or type(lines) ~= "table" then return end
	local said
	for _, line in ipairs(lines) do
		local text = line.leftText
		if not IsSecret(text) and type(text) == "string" then
			for _, entry in ipairs(Names(text)) do
				local node = ns.NodeOf(entry.name)
				local needs = node and Wanted(node.kind) and ns.NodeRequirement(node)
				if needs and not (said and said[needs]) then
					said = said or {}
					said[needs] = true
					pcall(tooltip.AddLine, tooltip, needs, ns.DifficultyColor("impossible"))
				end
			end
		end
	end
end

local function HookTooltip()
	if hooked then return end
	local kind = Enum and Enum.TooltipDataType and Enum.TooltipDataType.MinimapMouseover
	if kind and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
		hooked = pcall(TooltipDataProcessor.AddTooltipPostCall, kind, OnTooltip)
	end
end

---------------------------------------------------------------------------
-- 与 Lueur.lua 及游戏的衔接
---------------------------------------------------------------------------

-- 由 Lueur.lua 在图标相关设置变化时、以及 Lueur 开关时调用：
-- 启动或停止扫描，扫描从头开始
function ns.UpdateNodes()
	if not ns.db then return end
	local on = ns.db.enabled and (Wanted("herb") or Wanted("ore")) and not Failure()
	scan, wait, slow = nil, 0, 1
	turn.map, turn.kind, turn.want = nil, nil, nil
	if on then
		if not holder then
			holder = CreateFrame("Frame", nil, Minimap)
			holder:SetAllPoints(Minimap)
		end
		HookTooltip()
		-- 不轮换的话，就没有理由再保留已关闭追踪的那些采集点
		if not ns.GetOption("nodeSwitch") then
			for index = #markers, 1, -1 do
				if markers[index].held then Free(table.remove(markers, index)) end
			end
		end
	else
		Clear()
	end
	driver:SetScript("OnUpdate", on and OnUpdate or nil)
	Draw()
end

local handlers = {}

function handlers.PLAYER_LOGIN()
	ns.UpdateNodes()
end

-- 出现读条界面：玩家可能已经在别处了
function handlers.PLAYER_ENTERING_WORLD()
	scan, wait, slow = nil, 0, 1
	Clear()
end

-- 玩家起步、缩放小地图或切换追踪：下一次扫描不会等太久
local function Hurry(delay)
	slow = 1
	if wait > delay then wait = delay end
end

function handlers.PLAYER_STARTED_MOVING() Hurry(WAIT) end
function handlers.MINIMAP_UPDATE_ZOOM() Hurry(WAIT) end
function handlers.MINIMAP_UPDATE_TRACKING()
	turn.changed = GetTime()
	Hurry(SWITCH_WAIT)
end

function handlers.LOOT_OPENED()
	looting = true
end

-- 战利品关闭。若那是某个采集点的战利品，它对应的游戏点即将消失：立刻扫描。
-- 而保留下来的、属于已关闭追踪的那个图标，在轮到它之前不会有扫描看到它消失，所以立刻让它消失。
function handlers.LOOT_CLOSED()
	looting, refit, pickedAt = false, true, GetTime()
	Hurry(0)
	local kind = ns.LastNodeKind(PICK_TIME)
	if not kind then return end
	for index = #markers, 1, -1 do
		local marker = markers[index]
		if marker.held and marker.node.kind == kind and marker.yards and marker.yards <= PICK_REACH then
			Fade(table.remove(markers, index))
		end
	end
end

-- 技能等级变了：颜色可能也该跟着变
function handlers.SKILL_LINES_CHANGED()
	ns.ForgetSkills()
	Draw()
end

driver:SetScript("OnEvent", function(_, event)
	if ns.db then handlers[event]() end
end)
for event in pairs(handlers) do
	pcall(driver.RegisterEvent, driver, event)
end

---------------------------------------------------------------------------
-- 诊断（/lueur scan）
---------------------------------------------------------------------------

local function SkillText(kind)
	local skill = ns.GatherSkill(kind)
	if not skill then return "?" end
	return skill.total == skill.rank and tostring(skill.rank) or ("%d (%d)"):format(skill.total, skill.rank)
end

-- 游戏某张表的各个字段，除 `skip` 里列出的：按「名字 = 值」排好序。
-- 用来查看除名字之外，游戏对小地图上某个点还说了些什么。
local function Fields(value, skip)
	local parts = {}
	for key, item in pairs(value) do
		if not skip[key] then
			local text = "?"
			if not IsSecret(item) then text = type(item) == "table" and "{…}" or tostring(item) end
			parts[#parts + 1] = tostring(key) .. " = " .. text
		end
	end
	table.sort(parts)
	return table.concat(parts, ", ")
end

local TEXT_FIELDS = { lines = true, leftText = true, leftColor = true, rightColor = true, args = true }
local SCAN_LINES = 12     -- /lueur scan 会逐个细说的那些图标

-- 真实鼠标下方，小地图提示框按游戏的写法说了什么；以及它的数据里除这段文字之外还带着什么。
-- 游戏并没有给这些数据写文档：
-- 要是它把点的标识符塞在里面，就会在这里露出来。
-- 第三个返回值是读到的第一个名字，第四个是鼠标的位置：按屏幕像素计。
local function UnderPointer()
	if InCombatLockdown() or not GetCursorPosition then return nil end
	local texts, others, first, cursor = {}, {}, nil, nil
	pcall(function()
		local x, y = GetCursorPosition()
		cursor = { x, y }
		Minimap:SetUsingSoftCursor(true)
		Minimap:UpdateMouseoverAtPoint(x, y)
		local data = SafeCall(C_TooltipInfo.GetMinimapMouseover)
		local lines = type(data) == "table" and data.lines
		if IsSecret(lines) or type(lines) ~= "table" then return end
		others[1] = Fields(data, TEXT_FIELDS)
		for index, line in ipairs(lines) do
			local text = line.leftText
			if not IsSecret(text) and type(text) == "string" then
				texts[#texts + 1] = (text:gsub("|", "||"):gsub("\n", " / "))
				first = first or (Names(text)[1] or {}).name
			end
			local more = Fields(line, TEXT_FIELDS)
			if type(line.args) == "table" then
				for _, arg in ipairs(line.args) do
					if type(arg) == "table" then more = more .. (more ~= "" and ", " or "") .. "args { " .. Fields(arg, {}) .. " }" end
				end
			end
			if more ~= "" then others[#others + 1] = ("%d { %s }"):format(index, more) end
		end
	end)
	pcall(Minimap.SetUsingSoftCursor, Minimap, false)
	if not texts[1] then return nil end
	return table.concat(texts, " // "), table.concat(others, " ; "), first, cursor
end

-- 游戏会在多大范围内叫出鼠标下那个点的名字：
-- 在它周围每隔 ZONE_STEP 个单位试探一次，先像扫描那样逐列来一遍，再逐行来一遍。
-- 游戏的回答本不该依赖试探的顺序，而游戏的一个点本该在圆盘内响应：
-- 它的宽度、高度、中心、各行，以及名字被写两遍的那些点，都能说明这一点。
-- （2026-10-15 补充：有些采集点被两个图标表示，总是在同一行上相距十个单位，而假客户端只有把区域弄成长条形才会这样。）
local ZONE_STEP, ZONE_REACH = 2, 34

local function Zone(name, cursor)
	left, bottom, scale, width = Minimap:GetLeft(), Minimap:GetBottom(), Minimap:GetEffectiveScale(), Minimap:GetWidth()
	if not (left and bottom and scale and width) then return end
	local px, py = cursor[1] / scale - left, cursor[2] / scale - bottom
	local size = math.floor(ZONE_REACH / ZONE_STEP)
	local rows -- 第一遍的结果：行 -> 该行有响应的最小与最大横向跨度
	for pass = 1, 2 do
		local hits, job = {}, { many = {}, arrows = {} }
		pcall(function()
			Minimap:SetUsingSoftCursor(true)
			for outer = -size, size do
				for inner = -size, size do
					local column, line = outer, inner
					if pass == 2 then column, line = inner, outer end
					if column * column + line * line <= size * size then
						Probe(px + column * ZONE_STEP, py + line * ZONE_STEP, hits, (column + size) + ROW * (line + size), job)
					end
				end
			end
		end)
		pcall(Minimap.SetUsingSoftCursor, Minimap, false)
		local set, count, sx, sy = hits[name] or {}, 0, 0, 0
		local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
		local spans = {}
		for key in pairs(set) do
			local x, y = (key % ROW - size) * ZONE_STEP, (math.floor(key / ROW) - size) * ZONE_STEP
			count, sx, sy = count + 1, sx + x, sy + y
			x0, x1, y0, y1 = math.min(x0, x), math.max(x1, x), math.min(y0, y), math.max(y1, y)
			local span = spans[y] or { x, x }
			spans[y] = { math.min(span[1], x), math.max(span[2], x) }
		end
		local twice = 0
		for _ in pairs(job.many[name] or {}) do twice = twice + 1 end
		if count == 0 then return end
		print("  " .. L.SCAN_ZONE:format(name, pass == 1 and L.SCAN_ZONE_COLUMNS or L.SCAN_ZONE_ROWS, count,
			x1 - x0 + ZONE_STEP, y1 - y0 + ZONE_STEP, sx / count, sy / count, twice))
		rows = rows or spans
	end
	-- 各行，从上到下，隔一行取一行
	local list, ys = {}, {}
	for y in pairs(rows) do ys[#ys + 1] = y end
	table.sort(ys, function(a, b) return a > b end)
	for index = 1, #ys, 2 do
		local y = ys[index]
		list[#list + 1] = ("%+d: %+d..%+d"):format(y, rows[y][1], rows[y][2])
	end
	print("  " .. L.SCAN_ZONE_LINES:format(table.concat(list, " | ")))
end

-- 游戏的「缩略图」对象：小地图上一些带有标识符和地图位置的物体。
-- 没有依据说草药与矿脉属于这一类；看它们的数量与名字就知道了。
local function Vignettes()
	if not (C_VignetteInfo and C_VignetteInfo.GetVignettes and C_VignetteInfo.GetVignetteInfo) then return "?" end
	local guids = SafeCall(C_VignetteInfo.GetVignettes)
	if type(guids) ~= "table" then return "?" end
	local names = {}
	for index = 1, math.min(#guids, 8) do
		local info = SafeCall(C_VignetteInfo.GetVignetteInfo, guids[index])
		local name = type(info) == "table" and info.name
		names[#names + 1] = (not IsSecret(name) and type(name) == "string") and name or "?"
	end
	return #guids .. (names[1] and " : " .. table.concat(names, ", ") or "")
end

function ns.ScanReport()
	local failure = ns.NodesFailure()
	ns.Print(L.SCAN_HEADER:format(failure or L.SCAN_READY))
	if broken then print("  " .. broken) end
	-- 即使本客户端不能扫描也要列出 vignette：判断「能否改用 vignette 定位采集点」
	-- 靠的就是这一行（见开发计划 A5）
	print("  " .. L.SCAN_VIGNETTES:format(Vignettes()))
	if failure then return end
	local finders = {}
	for index = 1, SafeCall(C_Minimap.GetNumTrackingTypes) or 0 do
		local info = SafeCall(C_Minimap.GetTrackingInfo, index)
		if type(info) == "table" and not IsSecret(info.spellID) and FINDERS[info.spellID or 0] then
			finders[#finders + 1] = L.SETTING:format(("%s (%s)"):format(tostring(info.name), tostring(info.spellID)),
				ns.Flag(not IsSecret(info.active) and info.active == true))
		end
	end
	print("  " .. L.SCAN_TRACKING:format(#finders > 0 and table.concat(finders, ", ") or L.NAME_NONE))
	ns.ForgetSkills()
	print("  " .. L.SCAN_SKILL:format(SkillText("herb"), SkillText("ore")))
	local radius, turning = View()
	print("  " .. L.SCAN_VIEW:format(radius and ("%.0f"):format(radius) or "?", ns.Flag(turning), ns.Flag(MapPosition() ~= nil),
		("%s %.1f%s, %s %.1f%s"):format(L.NAME_HERB, reaches.herb.value, reaches.herb.measured and "" or " ?",
			L.NAME_ORE, reaches.ore.value, reaches.ore.measured and "" or " ?")))
	print("  " .. L.SCAN_TWICE:format(Doubled() and L.YES or L.STATUS_NOT_YET))
	-- 每个已知采集点是怎么定位的，以及上次扫描的开销
	local exact, fitted, rough, held, missed = 0, 0, 0, 0, 0
	for _, marker in ipairs(markers) do
		if marker.held then held = held + 1
		elseif (marker.missed or 0) > 0 then missed = missed + 1
		elseif marker.worth == SURE then exact = exact + 1
		elseif marker.worth == FITTED then fitted = fitted + 1
		else rough = rough + 1 end
	end
	print("  " .. L.SCAN_PLACED:format(exact, fitted, rough, held, missed, last.points or 0, last.seconds or 0, last.jobs or 0))
	-- 然后逐个列出图标，离玩家最近的排前面：
	-- 一个采集点被画成两个图标时，从它们的位置就能看出来，而各自读出的半径能说明游戏的各个点是否都是同一个半径
	local half, near = Minimap:GetWidth() / 2, {}
	for _, marker in ipairs(markers) do near[#near + 1] = marker end
	table.sort(near, function(a, b) return (a.x - half) ^ 2 + (a.y - half) ^ 2 < (b.x - half) ^ 2 + (b.y - half) ^ 2 end)
	for index = 1, math.min(#near, SCAN_LINES) do
		local marker = near[index]
		local how = marker.held and L.SCAN_HOW_HELD or (marker.missed or 0) > 0 and L.SCAN_HOW_MISSED
			or marker.worth == SURE and L.SCAN_HOW_EXACT or marker.worth == FITTED and L.SCAN_HOW_CLUSTER or L.SCAN_HOW_ROUGH
		print("    " .. L.SCAN_NODE:format(marker.name, how, marker.reach and ("%.1f"):format(marker.reach) or "?", marker.x - half, marker.y - half))
	end
	local names = {}
	for name in pairs(lastNames) do names[#names + 1] = name end
	table.sort(names)
	print("  " .. L.SCAN_FOUND:format(#names, #markers))
	for _, name in ipairs(names) do
		local node = ns.NodeOf(name)
		local text = L.SCAN_NOT_NODE
		if node then
			text = L["NAME_" .. node.kind:upper()]
			if node.skill then text = text .. L.SCAN_NEEDS:format(node.skill) end
			if lastNames[name].gray then text = text .. L.SCAN_CAVE end
		end
		print(("    %s → %s"):format(name, text))
	end
	local text, others, name, cursor = UnderPointer()
	if text then print("  " .. L.SCAN_DATA:format(others)) end
	print("  " .. L.SCAN_POINTER:format(text or L.SCAN_NOTHING))
	if name and cursor and not InCombatLockdown() then Zone(name, cursor) end
end
