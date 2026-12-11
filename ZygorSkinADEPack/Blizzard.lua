-- 暴雪皮肤：照搬 ZygorBlizzardStyle 的金属边框 / 贴图 / 箭头皮肤。
-- 布局常量取自其 Knobs.lua 的 retail 分支，绘制逻辑取自 Core.lua。
local _, ns = ...
local ZGV = ZygorGuidesViewer
ns.Blizzard = {}
local MEDIA = ns.MEDIA
local TOOLTIP_EDGE = "Interface\\Tooltips\\UI-Tooltip-Border"

local ART = { bandTop = 33 / 150, bandBottom = 76 / 150 }
local WINDOW_BORDER_LAYOUT = "ButtonFrameTemplateNoPortrait"

-- 以 Zygor 真实当前 style 为准：玩家可能在 Zygor 原生下拉里切换，那时本插件 db 未同步。
-- CurrentSkinStyle 在 opacitytoggle 打开时是 -glass 变体，需剥掉后缀再判断。
local function CurrentID()
	local id = ZGV.CurrentSkinStyle and ZGV.CurrentSkinStyle.id
	if not id then return ns.GetDB().style end
	local base = id:gsub("%-glass$", "")
	return base
end
local function IsBlizzardStyle()
	local id = CurrentID()
	return id == ns.STYLES.blizzard or id == ns.STYLES.blizzard .. "-heavy"
end
local function IsSolid()
	return CurrentID() == ns.STYLES.blizzard .. "-heavy"
end

-- 每个窗口的边框与背景偏移，照搬 Knobs.lua retail 段。
local WINDOWS = {
	{ name = "Viewer", frame = function() return ZGV.Frame and ZGV.Frame.Border end, flips = true },
	{ name = "GuideMenu", module = ZGV.GuideMenu, create = "CreateFrames", opacityKey = "opacitymenu" },
	{ name = "Goldguide", module = ZGV.Goldguide, create = "CreateMainFrame" },
	{ name = "Appraiser", module = ZGV.Gold and ZGV.Gold.Appraiser, create = "CreateMainFrame" },
	{ name = "GearFinder", module = ZGV.ItemScore and ZGV.ItemScore.GearFinder, create = "CreateMainFrame" },
	{ name = "ActionBar", module = ZGV.ActionBar, create = "CreateFrame", frameKey = "Frame", noBand = true },
}

-- Light 布局（ZygorBlizzardStyle/Knobs.lua retail light 段）：bg 用 top/bottom，
-- 与 Heavy 的 band/thin 不同；混用会对 nil 取负并中断整个边框绘制。
local LIGHT_KNOBS = {
	Viewer = { edge = 16, outset = 5, bg = { left = -2, right = -1, top = -2, bottom = -1 } },
	GuideMenu = { edge = 16, outset = 5, bg = { left = -2, right = -1, top = -2, bottom = -1 } },
	Goldguide = { edge = 16, outset = 5, bg = { left = -2, right = -1, top = -2, bottom = -1 } },
	Appraiser = { edge = 16, outset = 5, bg = { left = -2, right = -1, top = -2, bottom = -1 } },
	GearFinder = { edge = 16, outset = 5, bg = { left = -2, right = -1, top = -2, bottom = -1 } },
	ActionBar = { edge = 16, outset = 5, bg = { left = -2, right = -1, top = -2, bottom = -1 } },
}

local KNOBS = {
	Viewer = { band = 30, border = { left = 9, right = 3.5, band = 0, thin = 4.5 },
		thickness = { left = 1, right = 1, thin = 1 }, bg = { left = -3, right = -2, band = 0, thin = -2 } },
	GuideMenu = { band = 40, border = { left = 9, right = 3.5, band = 0, thin = 4.5 },
		thickness = { left = 1, right = 1, thin = 1 }, bg = { left = -3, right = -2, band = 0, thin = -2 } },
	Goldguide = { band = 36, border = { left = 9, right = 3.5, band = 0, thin = 4.5 },
		thickness = { left = 1, right = 1, thin = 1 }, bg = { left = -3, right = -2, band = 0, thin = -2 } },
	Appraiser = { band = 30, border = { left = 9, right = 3.5, band = 0, thin = 4.5 },
		thickness = { left = 1, right = 1, thin = 1 }, bg = { left = -3, right = -2, band = 0, thin = -2 } },
	GearFinder = { border = { left = 9, right = 3.5, band = 0, thin = 4.5 },
		thickness = { left = 1, right = 1, thin = 1 }, bg = { left = -3, right = -2, band = 0, thin = -2 } },
	ActionBar = { height = 40, border = { left = 9, right = 3.5, band = 4.5, thin = 4.5 },
		thickness = { left = 1, right = 1, thin = 1 }, bg = { left = -3, right = -2, band = -2, thin = -2 } },
}

local CORNER_POINTS = {
	TopLeftCorner = "TOPLEFT", TopRightCorner = "TOPRIGHT",
	BottomLeftCorner = "BOTTOMLEFT", BottomRightCorner = "BOTTOMRIGHT",
}
local OPPOSITE_PIECE = {
	TopLeftCorner = "BottomLeftCorner", TopRightCorner = "BottomRightCorner", TopEdge = "BottomEdge",
	BottomLeftCorner = "TopLeftCorner", BottomRightCorner = "TopRightCorner", BottomEdge = "TopEdge",
}

local function SetBorderOrientation(border, flipped, noBand)
	local layout = NineSliceUtil.GetLayout(WINDOW_BORDER_LAYOUT)
	for name, opposite in pairs(OPPOSITE_PIECE) do
		local piece = border[name]
		if piece then
			local mirrored = flipped or (noBand and name:find("^Top") ~= nil)
			local atlas = layout[mirrored and opposite or name].atlas
			local info = C_Texture.GetAtlasInfo(atlas)
			piece:SetTexCoord(0, 1, mirrored and 1 or 0, mirrored and 0 or 1)
			piece:SetHorizTile(info.tilesHorizontally)
			piece:SetVertTile(info.tilesVertically)
			piece:SetAtlas(atlas, true)
			local point = CORNER_POINTS[name]
			if point then
				local source = layout[mirrored and opposite or name]
				piece:ClearAllPoints()
				piece:SetPoint(point, border, point, layout[name].x, mirrored and -source.y or source.y)
			end
		end
	end
end

local function FitBandToHeader(border, header, flipped)
	local layout = NineSliceUtil.GetLayout(WINDOW_BORDER_LAYOUT)
	local side = flipped and "Bottom" or "Top"
	local height = header / (ART.bandBottom - ART.bandTop)
	local y = ART.bandTop * height * (flipped and -1 or 1)
	border[side .. "Edge"]:SetHeight(height)
	for _, name in ipairs({ side .. "LeftCorner", side .. "RightCorner" }) do
		local piece, point = border[name], CORNER_POINTS[name]
		piece:SetHeight(height)
		piece:ClearAllPoints()
		piece:SetPoint(point, border, point, layout[name].x, y)
	end
end

local THICKNESS_PIECES = {
	left = { "LeftEdge", "TopLeftCorner", "BottomLeftCorner" },
	right = { "RightEdge", "TopRightCorner", "BottomRightCorner" },
}
local function ApplyThickness(border, thickness, flipped, noBand)
	for side, names in pairs(THICKNESS_PIECES) do
		for _, name in ipairs(names) do
			local piece = border[name]
			if piece then
				local info = C_Texture.GetAtlasInfo(piece:GetAtlas())
				if info then piece:SetWidth(info.width * thickness[side]) end
			end
		end
	end
	local thinSides = noBand and { "Top", "Bottom" } or { flipped and "Top" or "Bottom" }
	for _, thin in ipairs(thinSides) do
		for _, name in ipairs({ thin .. "Edge", thin .. "LeftCorner", thin .. "RightCorner" }) do
			local piece = border[name]
			if piece then
				local info = C_Texture.GetAtlasInfo(piece:GetAtlas())
				if info then piece:SetHeight(info.height * thickness.thin) end
			end
		end
	end
end

local function FitCorners(border, knobs, width)
	local layout = NineSliceUtil.GetLayout(WINDOW_BORDER_LAYOUT)
	local out = knobs.border
	local halfHeight = (knobs.height + out.band + out.thin) / 2
	local halfWidth = (width + out.left + out.right) / 2
	local cutHeight, cutWidth = false, false
	for _, vertical in ipairs({ "Top", "Bottom" }) do
		for _, side in ipairs({ "Left", "Right" }) do
			local source = layout["Bottom" .. side .. "Corner"]
			local info = C_Texture.GetAtlasInfo(source.atlas)
			local naturalWidth = info.width * knobs.thickness[side:lower()]
			local naturalHeight = info.height * knobs.thickness.thin
			local shownWidth = min(halfWidth + math.abs(source.x), naturalWidth)
			local shownHeight = min(halfHeight + math.abs(source.y), naturalHeight)
			cutWidth = cutWidth or shownWidth < naturalWidth
			cutHeight = cutHeight or shownHeight < naturalHeight
			local left, right, top, bottom = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
			local keep = (right - left) * shownWidth / naturalWidth
			if side == "Left" then right = left + keep else left = right - keep end
			local cut = bottom - (bottom - top) * shownHeight / naturalHeight
			local piece = border[vertical .. side .. "Corner"]
			piece:SetTexture(info.file)
			if vertical == "Top" then piece:SetTexCoord(left, right, bottom, cut)
			else piece:SetTexCoord(left, right, cut, bottom) end
			piece:SetSize(shownWidth, shownHeight)
		end
	end
	border.LeftEdge:SetShown(not cutHeight)
	border.RightEdge:SetShown(not cutHeight)
	border.TopEdge:SetShown(not cutWidth)
	border.BottomEdge:SetShown(not cutWidth)
end

local function PlaceInFrame(region, frame, left, right, band, thin, flipped)
	local top, bottom = band, thin
	if flipped then top, bottom = thin, band end
	region:ClearAllPoints()
	region:SetPoint("TOPLEFT", frame, "TOPLEFT", left, -top)
	region:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -right, bottom)
end

local function UpdateBorder(window, frame)
	local flipped = window.flips == true and ZGV.db.profile.resizeup == true
	local border = frame.zbsSolidBorder
	if border.zbsFlipped == flipped then return end
	border.zbsFlipped = flipped
	local knobs = KNOBS[window.name]
	local out, bg = knobs.border, knobs.bg
	PlaceInFrame(border, frame, -out.left, -out.right, -out.band, -out.thin, flipped)
	PlaceInFrame(frame.zbsSolidBg, frame, bg.left, bg.right, bg.band, bg.thin, flipped)
	SetBorderOrientation(border, flipped, window.noBand)
	if knobs.band then FitBandToHeader(border, knobs.band, flipped) end
	ApplyThickness(border, knobs.thickness, flipped, window.noBand)
	if window.noBand and frame.zbsWidth then FitCorners(border, knobs, frame.zbsWidth) end
end

local function UpdateLightBorder(window, frame)
	local light = IsBlizzardStyle() and not IsSolid()
	if not frame.zbsLightBorder then
		if not light then return end
		local knobs = LIGHT_KNOBS[window.name]
		if not knobs then return end
		local bg = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
		bg:SetPoint("TOPLEFT", knobs.bg.left, -knobs.bg.top)
		bg:SetPoint("BOTTOMRIGHT", -knobs.bg.right, knobs.bg.bottom)
		frame.zbsLightBg = bg
		local border = CreateFrame("Frame", nil, frame, "BackdropTemplate")
		border:SetPoint("TOPLEFT", -knobs.outset, knobs.outset)
		border:SetPoint("BOTTOMRIGHT", knobs.outset, -knobs.outset)
		border:SetFrameLevel(frame:GetFrameLevel())
		border:SetBackdrop({ edgeFile = TOOLTIP_EDGE, edgeSize = knobs.edge })
		border:SetBackdropBorderColor(unpack(ns.Palettes.BORDER))
		frame.zbsLightBorder = border
	end
	frame.zbsLightBorder:SetShown(light)
	frame.zbsLightBg:SetShown(light)
	if not light then return end
	local style = ZGV.CurrentSkinStyle
	local r, g, b, a = unpack(style.zbsPanel or { 0.03, 0.03, 0.05, 0.92 })
	local opacity = style.UseOpacity and ZGV.db.profile[window.opacityKey or "opacity"] or 1
	frame.zbsLightBg:SetColorTexture(r, g, b, a * opacity)
end

local function UpdateSolidWindow(window)
	local frame
	if window.frame then
		frame = window.frame()
	elseif window.module then
		frame = window.module[window.frameKey or "MainFrame"]
	end
	if not frame then return end
	UpdateLightBorder(window, frame)
	if window.noBand and not frame.zbsWidthHooked then
		frame.zbsWidthHooked = true
		hooksecurefunc(frame, "SetWidth", function(_, width)
			frame.zbsWidth = width
			if frame.zbsSolidBorder then FitCorners(frame.zbsSolidBorder, KNOBS[window.name], width) end
		end)
	end
	local solid = IsSolid()
	if not frame.zbsSolidBg then
		if not solid then return end
		local level = frame:GetFrameLevel()
		local bg = CreateFrame("Frame", nil, frame, "FlatPanelBackgroundTemplate")
		bg:SetFrameLevel(max(level - 1, 0))
		frame.zbsSolidBg = bg
		local border = CreateFrame("Frame", nil, frame, "NineSlicePanelTemplate")
		border:SetFrameLevel(level)
		NineSliceUtil.ApplyLayoutByName(border, WINDOW_BORDER_LAYOUT)
		frame.zbsSolidBorder = border
	end
	UpdateBorder(window, frame)
	frame.zbsSolidBg:SetShown(solid)
	frame.zbsSolidBorder:SetShown(solid)
	local glass = ZGV.CurrentSkinStyle.UseOpacity
	local opacity = glass and ZGV.db.profile[window.opacityKey or "opacity"] or 1
	frame.zbsSolidBg:SetAlpha(opacity)
end

local function SetScrollThumb()
	if not IsBlizzardStyle() then return end
	local bar = ZGV.Frame.Controls.Scroll.Bar
	if bar and bar.ThumbTexture then bar.ThumbTexture:SetTexture(MEDIA .. "scrollbutton") end
end

local function ApplyTabs()
	if not IsBlizzardStyle() or not (ZGV.Tabs and ZGV.Tabs.Pool) then return end
	local active = { 1, 0.82, 0 }
	local inactive = { 0.5, 0.5, 0.5 }
	for _, tab in pairs(ZGV.Tabs.Pool) do
		if tab.guide and tab.Text then
			tab.Text:SetTextColor(unpack(tab.isActive and active or inactive))
		end
	end
end

local installed = false
function ns.Blizzard.Refresh()
	if not installed then return end
	if not IsBlizzardStyle() then
		for _, window in ipairs(WINDOWS) do
			local frame = window.frame and window.frame() or (window.module and window.module[window.frameKey or "MainFrame"])
			if frame then
				if frame.zbsLightBorder then frame.zbsLightBorder:Hide() end
				if frame.zbsLightBg then frame.zbsLightBg:Hide() end
				if frame.zbsSolidBg then frame.zbsSolidBg:Hide() end
				if frame.zbsSolidBorder then frame.zbsSolidBorder:Hide() end
			end
		end
		return
	end
	for _, window in ipairs(WINDOWS) do UpdateSolidWindow(window) end
	SetScrollThumb()
	ApplyTabs()
end

function ns.Blizzard.Install()
	if installed then return end
	if not ZGV or not ZGV.Frame then return end
	installed = true
	hooksecurefunc(ZGV, "SetSkin", function() ns.Blizzard.Refresh() end)
	if ZGV.Frame.ApplySkin then hooksecurefunc(ZGV.Frame, "ApplySkin", function() ns.Blizzard.Refresh() end) end
	if ZGV.Tabs then
		hooksecurefunc(ZGV.Tabs, "SetAsCurrent", ApplyTabs)
		hooksecurefunc(ZGV.Tabs, "ReanchorTabs", ApplyTabs)
	end
	for _, window in ipairs(WINDOWS) do
		if window.module and type(window.module[window.create]) == "function" then
			hooksecurefunc(window.module, window.create, function()
				if IsBlizzardStyle() then UpdateSolidWindow(window) end
			end)
		end
	end
end

--------------------------------------------------------------------
-- 暴雪风格箭头皮肤（照搬 Arrow.lua）
--------------------------------------------------------------------
local SKIN_ID = "Blizzlike"
local ARROW = { size = 45, precise = 3, redFrom = 0.75, redTo = 0.25 }
local function InstallArrow()
	if not (ZGV.Pointer and ZGV.Pointer.AddArrowSkin) then return end
	local skin = ZGV.Pointer:AddArrowSkin(SKIN_ID, SKIN_ID)
	if not skin then return end
	skin.options = {
		spritecount = 1, spr_w = 256, spr_h = 256, img_w = 256, img_h = 256,
		precise = { range = ARROW.precise },
		texture = MEDIA .. "arrow-gold",
		template = "ZygorGuidesViewerFrame_ArrowSkin_Template",
	}
	local STARLIGHT = ZGV.Pointer.ArrowSkins.Starlight and ZGV.Pointer.ArrowSkins.Starlight.icons
	local function StarlightIcon(name)
		if not STARLIGHT then return { 1, 1, 32, 32 } end
		local col, row, width, height = unpack(STARLIGHT[name])
		local cols, rows = STARLIGHT.cols, STARLIGHT.rows
		local icon = { 1, 1, width, height, file = STARLIGHT.file,
			cell = { (col - 1) / cols, col / cols, (row - 1) / rows, row / rows } }
		return icon
	end
	skin.icons = {
		here = { 1, 1, 36, 36, atlas = "Ping_Wheel_Icon_OnMyWay_Disabled", color = { 0.45, 1, 0.35 } },
		upstairs = StarlightIcon("upstairs"), downstairs = StarlightIcon("downstairs"),
		taxi = { 1, 1, 40, 40, atlas = "Taxi_Frame_Gray" },
		ship = { 1, 1, 44, 29, atlas = "FlightMaster_Ferry-Taxi_Frame_Gray" },
		instance = { 1, 1, 36, 36, atlas = "dungeon" },
		instancehide = { 1, 1, 36, 36, atlas = "dungeon" },
		error = { 1, 1, 32, 32, atlas = "common-icon-redx" },
		waiting = { 1, 1, 32, 32, atlas = "plunderstorm-glues-queue-pending-spinner-back" },
		cols = 1, rows = 1, padding = 0,
	}
	local STILL = { here = true, taxi = true, ship = true }
	local MixinTable = {}
	function MixinTable:SetupADE()
		local arrow = self.arrow
		arrow:SetSize(ARROW.size, ARROW.size)
		arrow.arr:SetTexCoord(0, 1, 0, 1)
		arrow.red = arrow:CreateTexture(nil, "ARTWORK", nil, 2)
		arrow.red:SetTexture(MEDIA .. "arrow-red")
		arrow.green = arrow:CreateTexture(nil, "ARTWORK", nil, 3)
		arrow.green:SetTexture(MEDIA .. "arrow-green")
		for _, texture in ipairs({ arrow.red, arrow.green }) do texture:SetAllPoints() end
		for name in pairs(STILL) do
			if self.special[name] then self.special[name].Play = nop end
		end
		for _, icon in pairs(self.icons) do
			if type(icon) == "table" then
				function icon:AssignToTexture(texture)
					if self.atlas then
						texture:SetTexCoord(0, 1, 0, 1)
						texture:SetAtlas(self.atlas)
					else
						texture:SetTexture(self.file)
						texture:SetTexCoord(unpack(self.cell))
					end
					texture:SetVertexColor(unpack(self.color or { 1, 1, 1 }))
					texture:SetSize(self[3], self[4])
				end
			end
		end
	end
	function MixinTable:ShowTraveling(_, angle)
		self.arrow:Show()
		self.special:Hide()
		self.title:Show()
		self.specialmode = nil
		local arrow = self.arrow
		local ahead = math.abs(1 - angle / math.pi)
		local red = math.min(math.max((ARROW.redFrom - ahead) / (ARROW.redFrom - ARROW.redTo), 0), 1)
		local precise = self:GetPrecisionMeter(math.deg(angle)) > 0
		arrow.arr:SetVertexColor(1, 1, 1)
		arrow.red:SetAlpha(red)
		arrow.green:SetAlpha(precise and 1 or 0)
		for _, texture in ipairs({ arrow.arr, arrow.red, arrow.green }) do texture:SetRotation(angle) end
	end
	function MixinTable:SetOption() end
	local Create = skin.CreateFrame
	function skin:CreateFrame()
		local isNew = not self.frame
		local frame = Create(self)
		if isNew then
			Mixin(frame, MixinTable)
			frame:SetupADE()
		end
		return frame
	end
end

local arrowInstalled = false
local regen = CreateFrame("Frame")
regen:RegisterEvent("PLAYER_LOGIN")
regen:SetScript("OnEvent", function()
	if arrowInstalled then return end
	arrowInstalled = true
	InstallArrow()
end)
