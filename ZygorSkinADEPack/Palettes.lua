-- 三套皮肤的调色板与 Zygor style 注册。
-- 色值、backdrop 键名全部照搬只读参考源，不臆造 style 属性。
local _, ns = ...
local ZGV = ZygorGuidesViewer
local MEDIA = ns.MEDIA

local WHITE8 = "Interface\\Buttons\\WHITE8X8"
local TOOLTIP_BG = "Interface\\Tooltips\\UI-Tooltip-Background"
local TOOLTIP_EDGE = "Interface\\Tooltips\\UI-Tooltip-Border"
local STATUSBAR = "Interface\\TargetingFrame\\UI-StatusBar"

local panel = { bgFile = WHITE8, edgeFile = WHITE8, edgeSize = 1,
	insets = { left = 1, right = 1, top = 1, bottom = 1 } }
local fill = { bgFile = WHITE8 }
local function Tooltip(edgeSize, inset)
	return { bgFile = TOOLTIP_BG, edgeFile = TOOLTIP_EDGE, tile = true, tileSize = 16,
		edgeSize = edgeSize, insets = { left = inset, right = inset, top = inset, bottom = inset } }
end
local flat = { bgFile = WHITE8, tile = true, tileSize = 16, edgeSize = 0,
	insets = { left = 0, right = 0, top = 0, bottom = 0 } }

--------------------------------------------------------------------
-- 永恒（ZygorForeverSkin/Style.lua）
--------------------------------------------------------------------
local F = {
	window = { .048, .035, .024, .96 },
	inset  = { .026, .021, .016, .93 },
	header = { .20, .12, .055, .92 },
	border = { .56, .40, .22, .83 },
	bronze = { .68, .49, .28, 1 },
	gold   = { 1, .82, .44, 1 },
	text   = { .96, .91, .81, 1 },
	muted  = { .76, .70, .61, 1 },
	disabled = { .58, .54, .48, 1 },
	button = { .31, .24, .16, 1 },
	hover  = { .41, .30, .18, 1 },
	highlight = { 1, .74, .35, .18 },
	selected  = { .27, .18, .095, 1 },
}

local function ApplyForever(style)
	local o = {
		MainBackdrop = panel, MainBackdropColor = F.window, MainBackdropBorderColor = F.border,
		SecBackdrop = fill, SecBackdropColor = F.inset, TriBackdropColor = F.selected,
		Backdrop = panel, BackdropColor = F.window, BackdropBorderColor = F.border,
		Accent = F.hover, ActiveSectionColor = F.gold,
		WindowBackdrop = panel, WindowBackdropColor = F.window, WindowBackdropBorderColor = F.border,
		WindowBottomBackdrop = panel, WindowBottomBackdropColor = F.inset, WindowBottomBackdropBorderColor = F.border,
		SystemBarBackdropColor = F.header, SystemBarBackdropBorderColor = F.border,
		TabBackdropColor = F.inset, TabsBackdropActive = F.bronze, TabsTextColor = F.text,
		TabsTextColorOver = F.gold, TabsSeparatorColor = F.border, TabsBorderColor = F.border,
		StepBackdrop = fill, StepBackdropColor = F.inset, StepBackdropBorderColor = F.inset,
		StepStickySeparatorColor = F.bronze, StepLineIconMarginRight = 4,
		ButtonHighlight = F.highlight, TitleButtonHighlightAlpha = .4,
		ButtonBackdrop1 = panel, ButtonColor1 = F.button, ButtonBorderColor1 = F.border,
		ButtonHighlightColor1 = F.hover, ButtonTextColor1Over = F.gold, ButtonTextColor1Out = F.text,
		ButtonBackdrop2 = fill, ButtonColor2 = F.button, ButtonHighlightColor2 = F.hover,
		ButtonBackdrop3 = panel, ButtonBorderColor3 = F.border,
		ButtonHighlightColor3 = F.hover, ButtonBorderColorHighlightColor3 = F.bronze,
		ScrollBarColor = F.bronze,
		ProgressBarBackdrop = panel, ProgressBarBackdropColor = F.inset,
		ProgressBarBackdropBorderColor = F.border, ProgressBarTextureFile = "Interface\\TargetingFrame\\UI-TargetingFrame-BarFill",
		ProgressBarTextureFileOffset = { 0, 1, 0, 1 }, ProgressBarTextureColor = F.gold,
		ProgressBarCapsColor = { 0, 0, 0, 0 }, ProgressBarDecorUse = 0,
		FloatMenuBackdrop = panel, FloatMenuBackdropColor = F.window,
		FloatMenuBackdropBorderColor = F.border, FloatMenuSeparatorolor = F.border,
		FloatMenuSmallBackdrop = panel, FloatMenuSmallBackdropColor = F.window,
		FloatMenuSmallBackdropBorderColor = F.border,
		UIDropDownBackdrop = panel, UIDropDownBackdropColor = F.inset,
		UIDropDownBorderColor = F.border, UIDropDownLabelColor = F.text,
		DropDownBackdrop1 = panel, DropDownBackdrop1Color = F.inset,
		DropDownBackdrop2 = panel, DropDownBackdrop2Color = F.inset, DropDownBackdrop2BorderColor = F.border,
		DropDownPulloutBackdrop = panel, DropDownPulloutColor = F.window, DropDownPulloutBorderColor = F.border,
		DropDownItemColor = F.inset,
		SearchBackdrop = panel, SearchEditBackdropColor = F.inset, SearchEditBorderColor = F.border,
		SearchEditTextColor = F.muted, SearchEditTextColorActive = F.text,
		StyleAceGUI = true, AceGUIDropDownBackdrop = panel, AceGUIDropDownBackdropColor = F.window,
		AceGUIDropDownBackdropBorderColor = F.border,
		AceGUIEditBackdrop = panel, AceGUIEditBackdropMultiline = panel,
		AceGUIEditBackdropColor = F.inset, AceGUIEditBackdropBorderColor = F.border,
		AceGUIButtonTexture = panel, AceGUIButtonTextureColor = F.button,
		AceGUIButtonTextColor = F.text, AceGUIButtonTextColorDisabled = F.disabled,
		GuideMenuBackdrop = panel, GuideMenuBackdropColor = F.window, GuideMenuBackdropBorderColor = F.border,
		GuideMenuHeaderFooterBackground = F.header, GuideMenuHeaderFooterBorder = F.border,
		GuideMenuSectionBorder = F.border, GuideMenuGuideButtonDecorColor = F.gold,
		GuideMenuContentBackground = F.inset, GuideMenuDetailsBackground = F.window,
		GuideMenuContentBackdrop = panel, GuideMenuContentBackdropColor = F.inset,
		GuideMenuContentBackdropBorderColor = F.border,
		GuideMenuMenuBackground = panel, GuideMenuMenuBackgroundColor = F.window,
		GuideMenuMenuBackdropBorderColor = F.border,
		GuideMenuDetailsBackdrop = panel, GuideMenuDetailsBackdropColor = F.window,
		GuideMenuDetailsBackdropBorderColor = F.border,
		GuideMenuExpandedBackdrop = panel, GuideMenuExpandedBackdropColor = F.inset,
		GuideMenuExpandedBackdropBorderColor = F.border,
		NotificationDecorColor = F.bronze, NotificationTextColor = F.text,
		NotificationTextColorOver = F.gold, NotificationBubbleColor = F.gold, MessageNotify = F.gold,
		WidgetsTextColor = F.text, WidgetsDragColor = F.header,
		WidgetsPopupBackdropColor = F.inset, WidgetsPopupBackdropBorderColor = F.border,
		CreatureViewerLabelBackground = F.header, CreatureViewerLabelColor = F.text,
		GoldguideHeaderFooterColor = F.header,
		AuctionToolsHeaderFooterBackground = F.header, AuctionToolsHeaderFooterBorder = F.border,
	}
	for k, v in pairs(o) do style[k] = v end
	for _, key in ipairs({
		"ActionBar", "FindNearest", "Notification", "NotificationPopupHeader", "NotificationPopupContent",
		"Goldguide", "WorldQuest", "AuctionTools", "Bug", "GearFinder", "Widgets", "Creature", "Money",
	}) do
		style[key .. "Backdrop"] = panel
		style[key .. "BackdropColor"] = F.window
		style[key .. "BackdropBorderColor"] = F.border
	end
end

--------------------------------------------------------------------
-- 暴雪（ZygorBlizzardStyle/Style.lua）
--------------------------------------------------------------------
local GOLD = { 1, 0.82, 0, 1 }
local WHITE = { 1, 1, 1, 1 }
local BLACK = { 0, 0, 0, 1 }
local TRANSPARENT = { 0, 0, 0, 0 }
local BORDER = { 0.75, 0.75, 0.75, 1 }
local PANEL = { 0.03, 0.03, 0.05, 0.92 }
local PANEL_INNER = { 0.09, 0.09, 0.11, 1 }
local PANEL_DETAILS = { 0.13, 0.12, 0.10, 1 }
local STEPBACK = { 0.10, 0.10, 0.12, 1 }
local CONTROLBAR = { 0.17, 0.13, 0.06, 1 }
local TAB_TEXT_INACTIVE = { 0.5, 0.5, 0.5, 1 }
local SEARCH_BACK = { 0.02, 0.02, 0.02, 1 }
local SEPARATOR = { 0.45, 0.36, 0.12, 1 }
local RED_BUTTON = { 0.42, 0.04, 0.03, 1 }
local RED_BUTTON_HOVER = { 0.58, 0.08, 0.05, 1 }
local GOLD_BUTTON = { 0.55, 0.40, 0.02, 1 }
local GOLD_BUTTON_HOVER = { 0.70, 0.52, 0.06, 1 }
local PANEL_BACKDROP = Tooltip(16, 4)
local SMALL_BACKDROP = Tooltip(12, 3)

local function ApplyBlizzlike(style, window, inner)
	style.zbsPanel = window
	style.Accent = GOLD
	style.ButtonHighlight = { 0.3, 0.25, 0.1, 1 }
	style.TitleButtons = MEDIA .. "titlebuttons"
	style.FloatingButtons = MEDIA .. "floatingbuttons"
	style.InteractionTexture = MEDIA .. "checkradio"
	style.ScrollBarTexture = MEDIA .. "scroll-bar"
	style.ScrollBarArrowsTexture = MEDIA .. "scroll-arrows"
	style.ScrollBarColor = WHITE
	style.ScrollBackColor = TRANSPARENT

	style.MainBackdrop = flat
	style.MainBackdropColor = window
	style.MainBackdropBorderColor = TRANSPARENT
	style.Backdrop = flat
	style.BackdropColor = window
	style.BackdropBorderColor = TRANSPARENT
	style.SecBackdrop = flat
	style.SecBackdropColor = inner
	style.TriBackdropColor = PANEL_DETAILS

	style.RoundedOpaqueBackdrop = PANEL_BACKDROP
	style.RoundedOpaqueBackdropColor = window
	style.RoundedOpaqueBackdropBorderColor = BORDER
	style.SmallOpaqueBackdrop = SMALL_BACKDROP
	style.SmallOpaqueBackdropColor = window
	style.SmallOpaqueBackdropBorderColor = BORDER
	style.SmallButtonBackdrop = SMALL_BACKDROP
	style.SmallButtonBackdropColor = inner
	style.SmallButtonBackdropBorderColor = BORDER

	style.WindowBackdrop = flat
	style.WindowBackdropFlipped = flat
	style.WindowBackdropColor = TRANSPARENT
	style.WindowBackdropBorderColor = TRANSPARENT
	style.WindowBottomBackdrop = flat
	style.WindowBottomBackdropColor = TRANSPARENT
	style.WindowBottomBackdropBorderColor = TRANSPARENT
	style.SystemBarBackdropColor = TRANSPARENT
	style.SystemBarBackdropBorderColor = TRANSPARENT

	style.StepBackdropColor = STEPBACK
	style.StepBackdropBorderColor = STEPBACK
	style.StepStickySeparatorColor = SEPARATOR

	style.ButtonBackdrop1 = flat
	style.ButtonColor1 = RED_BUTTON
	style.ButtonBorderColor1 = TRANSPARENT
	style.ButtonHighlightColor1 = RED_BUTTON_HOVER
	style.ButtonTextColor1Over = WHITE
	style.ButtonTextColor1Out = GOLD
	style.ButtonBackdrop2 = flat
	style.ButtonColor2 = GOLD_BUTTON
	style.ButtonHighlightColor2 = GOLD_BUTTON_HOVER
	style.ButtonBackdrop3 = SMALL_BACKDROP
	style.ButtonBorderColor3 = BORDER
	style.ButtonHighlightColor3 = { 0.25, 0.2, 0.08, 1 }
	style.ButtonBorderColorHighlightColor3 = GOLD

	style.DropDownBackdrop1 = flat
	style.DropDownBackdrop2 = flat
	style.DropDownPulloutBackdrop = PANEL_BACKDROP
	style.DropDownPulloutColor = { 0, 0, 0, 0.95 }
	style.DropDownPulloutBorderColor = BORDER
	style.DropDownItemColor = { 0.3, 0.25, 0.1, 1 }
	style.UIDropDownBackdrop = SMALL_BACKDROP
	style.UIDropDownBackdropColor = BLACK
	style.UIDropDownBorderColor = BORDER
	style.SearchEditBackdropColor = SEARCH_BACK
	style.SearchEditBorderColor = SEARCH_BACK
	style.SearchEditTextColor = { 0.6, 0.6, 0.6, 1 }
	style.AceGUIDropDownBackdrop = PANEL_BACKDROP
	style.AceGUIDropDownBackdropColor = BLACK
	style.AceGUIDropDownBackdropBorderColor = BORDER
	style.AceGUIEditBackdrop = SMALL_BACKDROP
	style.AceGUIEditBackdropMultiline = PANEL_BACKDROP
	style.AceGUIEditBackdropColor = BLACK
	style.AceGUIEditBackdropBorderColor = BORDER
	style.AceGUIButtonTexture = SMALL_BACKDROP
	style.AceGUIButtonTextureColor = RED_BUTTON
	style.AceGUIButtonTextColor = GOLD

	style.FloatMenuBackdrop = PANEL_BACKDROP
	style.FloatMenuBackdropColor = { 0, 0, 0, 0.95 }
	style.FloatMenuBackdropBorderColor = BORDER
	style.FloatMenuSeparatorolor = SEPARATOR
	style.FloatMenuSmallBackdrop = SMALL_BACKDROP
	style.FloatMenuSmallBackdropColor = { 0, 0, 0, 0.95 }
	style.FloatMenuSmallBackdropBorderColor = BORDER

	style.ProgressBarBackdrop = flat
	style.ProgressBarBackdropColor = { 0, 0, 0, 0.6 }
	style.ProgressBarBackdropBorderColor = TRANSPARENT
	style.ProgressBarTextureFile = STATUSBAR
	style.ProgressBarTextureColor = { 0, 0.75, 0, 1 }
	style.ProgressBarCapsColor = TRANSPARENT

	style.TabsDecor = MEDIA .. "viewer8-tabs"
	style.TabsBackdropActive = TRANSPARENT
	style.TabsBackdropInactive = TRANSPARENT
	style.TabsContainerBackdropActive = window
	style.TabsContainerBackdropInactive = window
	style.TabsTextColor = TAB_TEXT_INACTIVE
	style.TabsTextColorOver = WHITE

	style.NotificationBackdrop = PANEL_BACKDROP
	style.NotificationBackdropColor = window
	style.NotificationBackdropBorderColor = BORDER
	style.NotificationDecorColor = CONTROLBAR
	style.NotificationBubbleColor = { 0.8, 0.1, 0.1, 1 }
	style.NotificationPopupHeaderBackdrop = PANEL_BACKDROP
	style.NotificationPopupHeaderBackdropColor = window
	style.NotificationPopupHeaderBackdropBorderColor = BORDER
	style.NotificationPopupContentBackdrop = PANEL_BACKDROP
	style.NotificationPopupContentBackdropColor = inner
	style.NotificationPopupContentBackdropBorderColor = BORDER
	style.MessageNotify = GOLD

	style.GuideMenuBackdrop = flat
	style.GuideMenuBackdropColor = TRANSPARENT
	style.GuideMenuBackdropBorderColor = TRANSPARENT
	style.GuideMenuGuideButtonDecorColor = GOLD
	style.GuideMenuContentBackground = TRANSPARENT
	style.GuideMenuDetailsBackground = PANEL_DETAILS
	style.GuideMenuMenuBackground = flat
	style.GuideMenuMenuBackgroundColor = TRANSPARENT
	style.GuideMenuMenuBackdropBorderColor = TRANSPARENT
	style.GuideMenuDetailsBackdrop = flat
	style.GuideMenuDetailsBackdropColor = TRANSPARENT
	style.GuideMenuDetailsBackdropBorderColor = TRANSPARENT
	style.GuideMenuContentBackdrop = flat
	style.GuideMenuContentBackdropColor = TRANSPARENT
	style.GuideMenuContentBackdropBorderColor = TRANSPARENT
	style.GuideMenuExpandedBackdrop = flat
	style.GuideMenuExpandedBackdropColor = PANEL_DETAILS
	style.GuideMenuExpandedBackdropBorderColor = TRANSPARENT
	style.GuideMenuFeaturedDropdown = PANEL_BACKDROP
	style.GuideMenuFeaturedDropdownBackdropColor = BLACK
	style.GuideMenuFeaturedDropdownBackdropBorderColor = BORDER

	for _, key in ipairs({ "Goldguide", "AuctionTools", "GearFinder", "ActionBar" }) do
		style[key .. "Backdrop"] = flat
		style[key .. "BackdropColor"] = TRANSPARENT
		style[key .. "BackdropBorderColor"] = TRANSPARENT
	end
	for _, key in ipairs({ "WorldQuest", "Bug" }) do
		style[key .. "Backdrop"] = PANEL_BACKDROP
		style[key .. "BackdropColor"] = window
		style[key .. "BackdropBorderColor"] = BORDER
	end
	style.BugEditBackdrop = flat
	style.BugEditBackdropColor = inner
	for _, key in ipairs({ "FindNearest", "Widgets" }) do
		style[key .. "Backdrop"] = SMALL_BACKDROP
		style[key .. "BackdropColor"] = window
		style[key .. "BackdropBorderColor"] = BORDER
	end
	style.WidgetsPopupBackdropColor = inner
	style.WidgetsPopupBackdropBorderColor = BORDER
	style.WidgetsDragColor = CONTROLBAR
	style.ActiveSectionColor = GOLD
end

local function ApplySolid(style)
	style.TabsBackdropActive = { 0.12, 0.09, 0.06, 1 }
	style.TabsBackdropInactive = TRANSPARENT
	style.SystemBarBackdropColor = { 0.12, 0.09, 0.06, 1 }
	style.StepBackdropColor = { 0.12, 0.09, 0.06, 1 }
	style.StepBackdropBorderColor = { 0.12, 0.09, 0.06, 1 }
	style.WindowBackdropColor = TRANSPARENT
	style.WindowBackdropBorderColor = TRANSPARENT
	style.GuideMenuBackdropColor = TRANSPARENT
	style.GuideMenuBackdropBorderColor = TRANSPARENT
	for _, key in ipairs({ "Goldguide", "WorldQuest", "AuctionTools", "Bug", "GearFinder", "ActionBar" }) do
		style[key .. "BackdropColor"] = TRANSPARENT
		style[key .. "BackdropBorderColor"] = TRANSPARENT
	end
end

ns.Palettes = {}
ns.Palettes.F = F
ns.Palettes.panel = panel
ns.Palettes.fill = fill
ns.Palettes.BORDER = BORDER
function ns.Palettes.RegisterStyles()
	local skin = ZGV.Skins:GetSkin("default")
	if not skin then return end
	local starlight = skin:GetStyle("starlight")
	local starDir = (starlight and type(starlight.GetDir) == "function") and starlight:GetDir() or nil

	local function prepare(id, name, inherit)
		local style = skin:GetStyle(id)
		if not style then style = skin:AddStyle(id, name, inherit) end
		style.GUIHidden = true
		-- 自定义 style 没有自己的贴图目录，沿用 Starlight 的资源路径。
		if starDir then
			style.GetDir = function() return starDir end
		end
		return style
	end

	local L = ns.L
	local blizzard = prepare(ns.STYLES.blizzard, L.STYLE_BLIZZARD, "starlight")
	ApplyBlizzlike(blizzard, PANEL, PANEL_INNER)
	blizzard.UseOpacity = false
	local blizzardGlass = prepare(ns.STYLES.blizzard .. "-glass", L.STYLE_BLIZZARD .. " Glass", ns.STYLES.blizzard)
	ApplyBlizzlike(blizzardGlass, { 0.03, 0.03, 0.05, 0.70 }, { 0.09, 0.09, 0.11, 0.75 })
	blizzardGlass.UseOpacity = true
	-- Heavy 变体沿用同一绘制逻辑，由 Blizzard.lua 按 style id 绘制金属边框。
	local heavy = prepare(ns.STYLES.blizzard .. "-heavy", "Blizzard Heavy", ns.STYLES.blizzard)
	ApplySolid(heavy)
	heavy.UseOpacity = false
	local heavyGlass = prepare(ns.STYLES.blizzard .. "-heavy-glass", "Blizzard Heavy Glass", ns.STYLES.blizzard .. "-heavy")
	ApplySolid(heavyGlass)
	heavyGlass.UseOpacity = true

	local forever = prepare(ns.STYLES.forever, L.STYLE_FOREVER, "starlight")
	ApplyForever(forever)
	forever.UseOpacity = false
	local foreverGlass = prepare(ns.STYLES.forever .. "-glass", L.STYLE_FOREVER .. " Glass", ns.STYLES.forever)
	ApplyForever(foreverGlass)
	foreverGlass.UseOpacity = true

	-- 玻璃风格保留 Starlight 原有配色，透明度由 Glass.lua 的 hook 控制。
	prepare(ns.STYLES.glass, L.STYLE_GLASS, "starlight").UseOpacity = true
	prepare(ns.STYLES.glass .. "-glass", L.STYLE_GLASS .. " Glass", ns.STYLES.glass).UseOpacity = true
end
