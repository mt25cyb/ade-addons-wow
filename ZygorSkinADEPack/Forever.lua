-- 永恒皮肤：照搬 ZygorForeverSkin 的控件着色 hook，改用本插件的 style 守卫。
-- 不引入参考插件的第三方字体，字体沿用 Zygor / 客户端默认。
local _, ns = ...
local ZGV = ZygorGuidesViewer
local color = ns.Palettes.F

ns.Forever = {}

local decorated = setmetatable({}, { __mode = "k" })
local viewers = setmetatable({}, { __mode = "k" })
local skinnedProgress = setmetatable({}, { __mode = "k" })
local installed = false

local function Active() return ns.IsActive(ns.STYLES.forever) end

local function canStyle(frame)
	if not frame or frame:IsForbidden() or frame:IsProtected() then return false end
	if ns.InCombat() then return false end
	return true
end

local function setTextColor(region, c)
	if region and c then region:SetTextColor(unpack(c)) end
end

local function setPanel(frame, background)
	frame:SetBackdrop(ns.Palettes.panel or {
		bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1,
		insets = { left = 1, right = 1, top = 1, bottom = 1 } })
	frame:SetBackdropColor(unpack(background))
	frame:SetBackdropBorderColor(unpack(color.border))
end

local function decorateHeader(frame, hasBase)
	if not canStyle(frame) or decorated[frame] then return end
	local base
	if not hasBase then
		base = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
		base:SetAllPoints(frame)
		base:SetColorTexture(unpack(color.header))
	end
	decorated[frame] = { base = base }
end

local buttonTints = {
	{ "GetNormalTexture", color.text }, { "GetPushedTexture", color.gold },
	{ "GetHighlightTexture", color.gold }, { "GetDisabledTexture", color.disabled },
}
local corners = { "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner" }

local function tintButton(button)
	if not canStyle(button) then return end
	for _, state in ipairs(buttonTints) do
		local texture = button[state[1]](button)
		if texture then texture:SetVertexColor(unpack(state[2])) end
	end
end

local function tintCorners(frame)
	if not canStyle(frame) then return end
	for _, corner in ipairs(corners) do
		if frame[corner] then frame[corner]:SetVertexColor(unpack(color.border)) end
	end
end

local function skinProgress(bar)
	if not canStyle(bar) or skinnedProgress[bar] then return end
	setPanel(bar, color.inset)
	bar.Texture:SetTexCoord(0, 1, 0, 1)
	bar.CapLeft:SetAlpha(0)
	bar.CapRight:SetAlpha(0)
	setTextColor(bar.Text, color.text)
	skinnedProgress[bar] = true
end

local function skinViewer(frame)
	if not Active() or not canStyle(frame) then return end
	local controls = frame.Controls
	if frame.Border then tintCorners(frame.Border.Back) end
	decorateHeader(controls.TitleBar)
	tintButton(controls.PrevButton)
	tintButton(controls.NextButton)
	tintButton(controls.CloseButton)
	if canStyle(controls.StepNum) then setTextColor(controls.StepNum.Step, color.gold) end
	if canStyle(controls.DefaultStateButton) then setTextColor(controls.DefaultStateButton:GetFontString(), color.text) end
	local scrollbar = controls.Scroll.Bar
	if canStyle(scrollbar) then scrollbar.ThumbTexture:SetVertexColor(unpack(color.bronze)) end
	skinProgress(controls.ProgressBar)
	if frame.stickySepPool then
		for separator in frame.stickySepPool:EnumerateActive() do
			separator:SetVertexColor(unpack(color.bronze))
		end
	end
end

local function observeViewer(frame)
	if not Active() or not canStyle(frame) or viewers[frame] or not frame.Controls or type(frame.ApplySkin) ~= "function" then return end
	hooksecurefunc(frame, "ApplySkin", skinViewer)
	if type(frame.AlignFrame) == "function" then
		hooksecurefunc(frame, "AlignFrame", function(self) tintCorners(self.Border.Back) end)
	end
	viewers[frame] = true
	skinViewer(frame)
end

local function skinGuideRows(menu)
	local main = menu.MainFrame
	if not canStyle(main) or not main.GuideListScrollFrame then return end
	for _, row in ipairs(main.GuideListScrollFrame.rows) do
		if row:IsShown() and canStyle(row) then setTextColor(row.title) end
	end
end

local function skinGuideTabs(menu)
	local main = menu.MainFrame
	if not canStyle(main) then return end
	for _, button in pairs(main.Header.Tabs) do
		if canStyle(button) then
			button:SetNormalTextColor(unpack(color.muted))
			button:SetHighlightTextColor(unpack(color.gold))
			setTextColor(button:GetFontString(), button.isHighlightLocked and color.gold or color.muted)
		end
	end
end

local function skinMenuButtons(buttons)
	for _, button in pairs(buttons or {}) do
		if canStyle(button) then setTextColor(button.caption) end
	end
end

local function skinGuideMenu(menu)
	if not Active() then return end
	local main = menu.MainFrame
	if not canStyle(main) then return end
	decorateHeader(main.Header, true)
	tintButton(main.Header.CloseButton)
	tintCorners(main.WideColumn)
	tintCorners(main.MenuColumn)
	tintCorners(main.RightColumn)
	tintCorners(main.FullColumn)
	local section = main.CenterColumn.SectionInfo
	for _, column in ipairs({ section, main.WideColumn, main.FullColumn }) do
		setTextColor(column.Name, color.gold)
		if canStyle(column.Decor) then
			column.Decor:SetBackdrop(ns.Palettes.fill or { bgFile = "Interface\\Buttons\\WHITE8X8" })
			column.Decor:SetBackdropColor(unpack(color.bronze))
		end
	end
	if canStyle(main.MenuGuides.SearchEdit) then setTextColor(main.MenuGuides.SearchEdit) end
	local searchOptions = main.MenuGuides.Options
	if canStyle(searchOptions) then setTextColor(searchOptions.caption) end
	if main.MenuGuides.OptionsDecor then main.MenuGuides.OptionsDecor:SetVertexColor(unpack(color.border)) end
	setTextColor(main.RightColumn.GuideTitle, color.gold)
	setTextColor(main.RightColumn.GuideDesc, color.text)
	setTextColor(main.RightColumn.GuideProgressLabel, color.muted)
	skinProgress(main.RightColumn.GuideProgress)
	if canStyle(menu.FeaturedTooltip) then
		setPanel(menu.FeaturedTooltip, color.inset)
		setTextColor(menu.FeaturedTooltip.Text, color.text)
	end
	if menu.MissingPopup and canStyle(menu.MissingPopup.Frame) then
		setPanel(menu.MissingPopup.Frame, color.window)
		setTextColor(menu.MissingPopup.Text, color.text)
	end
	skinGuideTabs(menu)
	skinGuideRows(menu)
	skinMenuButtons(main.MenuColumn.GuideButtons)
	skinMenuButtons(main.MenuOptions.buttons)
end

local function skinOptions(addon)
	for _, key in ipairs({ "font_dialog", "font_dialog_gray", "font_dialoglarge", "font_dialogsmall", "font_dialog_red" }) do
		setTextColor(addon[key])
	end
end

local function restyle()
	if not Active() then return end
	if ZGV.Frame and viewers[ZGV.Frame] then skinViewer(ZGV.Frame) end
	if ZGV.GuideMenu then skinGuideMenu(ZGV.GuideMenu) end
	if ZGV.Tabs then
		for _, tab in ipairs(ZGV.Tabs.Pool) do
			if canStyle(tab.Button) then setTextColor(tab.Text) end
		end
	end
end

function ns.Forever.Refresh() restyle() end

function ns.Forever.Install()
	if installed then return end
	if not ZGV or not ZGV.Skins or type(ZGV.Skins.GetSkin) ~= "function" then return end
	installed = true
	hooksecurefunc(ZGV.Skins:GetSkin("default"), "CreateFrame", function(self) observeViewer(self.frame) end)
	observeViewer(ZGV.Frame)

	local menu = ZGV.GuideMenu
	if menu and type(menu.ApplySkin) == "function" then
		menu.BUTTONS_NORMAL_COLOR = color.muted
		menu.BUTTONS_HIGHLIGHT_COLOR = color.gold
		hooksecurefunc(menu, "ApplySkin", function() skinGuideMenu(menu) end)
		if type(menu.Update) == "function" then hooksecurefunc(menu, "Update", function() skinGuideRows(menu) end) end
		if type(menu.Open) == "function" then hooksecurefunc(menu, "Open", function() skinGuideTabs(menu) end) end
		if type(menu.PrepareGuidesMenuButtons) == "function" then
			hooksecurefunc(menu, "PrepareGuidesMenuButtons", function()
				skinMenuButtons(menu.MainFrame.MenuColumn.GuideButtons)
			end)
		end
		if type(menu.ShowOptionButtons) == "function" then
			hooksecurefunc(menu, "ShowOptionButtons", function()
				skinMenuButtons(menu.MainFrame.MenuOptions.buttons)
			end)
		end
		skinGuideMenu(menu)
	end
	if ZGV.Tabs and type(ZGV.Tabs.CreateTab) == "function" then
		hooksecurefunc(ZGV.Tabs, "CreateTab", function(tabs)
			local tab = tabs.Pool[#tabs.Pool]
			if tab and canStyle(tab.Button) then setTextColor(tab.Text) end
		end)
	end
	if type(ZGV.Options_Initialize) == "function" then hooksecurefunc(ZGV, "Options_Initialize", skinOptions) end
	skinOptions(ZGV)
end

local regen = CreateFrame("Frame")
regen:RegisterEvent("PLAYER_REGEN_ENABLED")
regen:SetScript("OnEvent", restyle)
