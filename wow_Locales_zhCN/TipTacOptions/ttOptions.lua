local L = TTOL.L; -- 多语言改造：2026-11-26 注入，见 locales/locale.lua
-- create addon
local MOD_NAME = ...;
local PARENT_MOD_NAME = "TipTac";
local f = CreateFrame("Frame",MOD_NAME,UIParent,BackdropTemplateMixin and "BackdropTemplate");	-- 9.0.1: Using BackdropTemplate

-- get libs
local LibFroznFunctions = LibStub:GetLibrary("LibFroznFunctions-1.0");

-- set config
local configDb, cfg = LibFroznFunctions:CreateDbWithLibAceDB("TipTac_Config");

-- constants
local TT_OPTIONS_CATEGORY_LIST_WIDTH = 117;

-- DropDown Lists
local DROPDOWN_FONTFLAGS = {
	[TTOL.L["|cffffa0a0None"]] = "",
	[TTOL.L["Outline"]] = "OUTLINE",
	[TTOL.L["Thick Outline"]] = "THICKOUTLINE",
};
local DROPDOWN_ANCHORTYPE = {
	[TTOL.L["Normal Anchor"]] = "normal",
	[TTOL.L["Mouse Anchor"]] = "mouse",
	[TTOL.L["Parent Anchor"]] = "parent",
};

local DROPDOWN_ANCHORPOS = {
	[TTOL.L["Top"]] = "TOP",
	[TTOL.L["Top Left"]] = "TOPLEFT",
	[TTOL.L["Top Right"]] = "TOPRIGHT",
	[TTOL.L["Bottom"]] = "BOTTOM",
	[TTOL.L["Bottom Left"]] = "BOTTOMLEFT",
	[TTOL.L["Bottom Right"]] = "BOTTOMRIGHT",
	[TTOL.L["Left"]] = "LEFT",
	[TTOL.L["Right"]] = "RIGHT",
	[TTOL.L["Center"]] = "CENTER",
};

local DROPDOWN_ANCHORHALIGN = {
	[TTOL.L["Left"]] = "LEFT",
	[TTOL.L["Center"]] = "CENTER",
	[TTOL.L["Right"]] = "RIGHT",
};

local DROPDOWN_ANCHORVALIGN = {
	[TTOL.L["Top"]] = "TOP",
	[TTOL.L["Middle"]] = "MIDDLE",
	[TTOL.L["Bottom"]] = "BOTTOM",
};

local DROPDOWN_ANCHORGROWDIRECTION = {
	[TTOL.L["Up"]] = "UP",
	[TTOL.L["Right"]] = "RIGHT",
	[TTOL.L["Down"]] = "DOWN",
	[TTOL.L["Left"]] = "LEFT",
};

local DROPDOWN_BARTEXTFORMAT = {
	[TTOL.L["|cffffa0a0None"]] = "none",
	[TTOL.L["Percentage"]] = "percent",
	[TTOL.L["Current Only"]] = "current",
	[TTOL.L["Values"]] = "value",
	[TTOL.L["Values & Percent"]] = "full",
	[TTOL.L["Deficit"]] = "deficit",
};

-- colors
local TTO_COLOR = {
	text = {
		default = HIGHLIGHT_FONT_COLOR, -- white
		currentProfile = LIGHTYELLOW_FONT_COLOR
	}
};

-- Options -- The "y" value of a category subtable, will further increase the vertical offset position of the item
--
-- hint for layouting options:
-- to set pixel perfect scale for options to adjust option elements:
-- /run local psw, psh = GetPhysicalScreenSize(); local uf = 768 / psh; local uis = UIParent:GetEffectiveScale(); local ttos = uf / uis; _G["TipTacOptions"]:SetScale(ttos);
local activePage = 1;
local options = {};
local option;

-- General
local ttOptionsGeneral = {
	{ type = "Check", var = "showMinimapIcon", label = TTOL.L["Enable Minimap Icon"], tip = TTOL.L["Will show a minimap icon for "] .. PARENT_MOD_NAME },
	{ type = "Slider", var = "gttScale", label = TTOL.L["Tooltip Scale"], min = 0.2, max = 4, step = 0.05, y = 10 },
	
	{ type = "Header", label = TTOL.L["Unit Tip Appearance"] },
	{ type = "Check", var = "showUnitTip", label = TTOL.L["Enable "] .. PARENT_MOD_NAME .. TTOL.L[" Unit Tip Appearance"], tip = TTOL.L["Will change the appearance of how unit tips look. Many options in "] .. PARENT_MOD_NAME .. TTOL.L[" only work with this setting enabled.\nNOTE: Using this options with a non English client may cause issues!"] },
	
	{ type = "Check", var = "showStatus", label = TTOL.L["Show DC, AFK and DND Status"], tip = TTOL.L["Will show the <DC>, <AFK> and <DND> status after the player name"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 },
	{ type = "Check", var = "showTargetedBy", label = TTOL.L["Show Who Targets the Unit"], tip = TTOL.L["When in a raid or party, the tip will show who from your group is targeting the unit.\nWhen ungrouped, the visible nameplates (can be enabled under WoW options 'Game->Gameplay->Interface->Nameplates') are evaluated instead."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
	{ type = "Check", var = "showPlayerGender", label = TTOL.L["Show Player Gender"], tip = TTOL.L["This will show the gender of the player. E.g. \"85 Female Blood Elf Paladin\"."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
	{ type = "Check", var = "showCurrentUnitSpeed", label = TTOL.L["Show Current Unit Speed"], tip = TTOL.L["This will show the current speed of the unit after race & class."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end }
};

if (C_PlayerInfo.GetPlayerMythicPlusRatingSummary) then
	tinsert(ttOptionsGeneral, { type = "Check", var = "showMythicPlusDungeonScore", label = TTOL.L["Show Mythic+ Dungeon Score"], tip = TTOL.L["This will show the mythic+ dungeon score of the player."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 });
	tinsert(ttOptionsGeneral, { type = "DropDown", var = "mythicPlusDungeonScoreFormat", label = TTOL.L["Format Dungeon Score"], list = { [TTOL.L["Dungeon Score only"]] = "dungeonScore", [TTOL.L["Dungeon Score + Highest successfull run"]] = "both", [TTOL.L["Highest successfull run only"]] = "highestSuccessfullRun" }, enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });
end

if (LibFroznFunctions:IsAddOnEnabled("MythicDungeonTools")) then
	tinsert(ttOptionsGeneral, { type = "Check", var = "showMythicPlusForcesFromMDT", label = TTOL.L["Show Mythic+ Forces from Addon\nMythic Dungeon Tools (MDT) for NPCs"], tip = TTOL.L["This will show the mythic+ forces from addon Mythic Dungeon Tools (MDT) for NPCs."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });
end

option = { type = "Check", var = "showMount", label = TTOL.L["Show Mount"], tip = TTOL.L["This will show the current mount of the player."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 };
if (LibFroznFunctions.hasWoWFlavor.GetMountFromSpellNotPossibleInCombat) then
	option.tip = option.tip .. TTOL.L["\nNOTE: Not available in combat."];
end
tinsert(ttOptionsGeneral, option);

tinsert(ttOptionsGeneral, { type = "Check", var = "showMountCollected", label = TTOL.L["Collected"], tip = TTOL.L["This option makes the tip show an icon indicating if you already have collected the mount."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showMount") end, x = 122, belongsTo = "showMount" });
tinsert(ttOptionsGeneral, { type = "Check", var = "showMountIcon", label = TTOL.L["Icon"], tip = TTOL.L["This option makes the tip show the mount icon."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showMount") end, x = 210, belongsTo = "showMountCollected" });
tinsert(ttOptionsGeneral, { type = "Check", var = "showMountText", label = TTOL.L["Name"], tip = TTOL.L["This option makes the tip show the mount name."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showMount") end, x = 122, belongsTo = "showMount" });
tinsert(ttOptionsGeneral, { type = "Check", var = "showMountSpeed", label = TTOL.L["Speed"], tip = TTOL.L["This option makes the tip show the mount speed."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showMount") end, x = 210, belongsTo = "showMountText" });
tinsert(ttOptionsGeneral, { type = "Check", var = "showMountSourceIfNotCollected", label = TTOL.L["Source If Not Collected"], tip = TTOL.L["This option makes the tip show the source of the mount if collected and available."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showMount") and (not factory:GetConfigValue("showMountSource")) end, x = 122, belongsTo = "showMount" });
tinsert(ttOptionsGeneral, { type = "Check", var = "showMountSource", label = TTOL.L["Source"], tip = TTOL.L["This option makes the tip show the source of the mount if available."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showMount") end, x = 122, belongsTo = "showMount" });
tinsert(ttOptionsGeneral, { type = "Check", var = "showMountLore", label = TTOL.L["Lore"], tip = TTOL.L["This option makes the tip show the lore of the mount if available."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showMount") end, x = 210, belongsTo = "showMountSource" });

tinsert(ttOptionsGeneral, { type = "DropDown", var = "nameType", label = TTOL.L["Name & Title"], list = { [TTOL.L["Name only"]] = "normal", [TTOL.L["Name + title"]] = "title", [TTOL.L["Copy from original tip"]] = "original", [TTOL.L["Mary Sue Protocol"]] = "marysueprot" }, enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 });
tinsert(ttOptionsGeneral, { type = "DropDown", var = "showRealm", label = TTOL.L["Show Unit Realm"], tip = TTOL.L["Unit realm will only be shown if the unit is from a foreign realm."], list = { [TTOL.L["|cffffa0a0Do not show realm"]] = "none", [TTOL.L["Show realm"]] = "show", [TTOL.L["Show realm in new line"]] = "showInNewLine", [TTOL.L["Show (*) instead"]] = "asterisk" }, enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });
tinsert(ttOptionsGeneral, { type = "DropDown", var = "showTarget", label = TTOL.L["Show Unit Target"], list = { [TTOL.L["|cffffa0a0Do not show target"]] = "none", [TTOL.L["After name"]] = "afterName", [TTOL.L["Below name/realm"]] = "belowNameRealm", [TTOL.L["Last line"]] = "last" }, enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });

tinsert(ttOptionsGeneral, { type = "Text", var = "targetYouText", label = TTOL.L["Targeting You Text"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 });

tinsert(ttOptionsGeneral, { type = "Check", var = "showGuild", label = TTOL.L["Show Player Guild"], tip = TTOL.L["This will show the guild of the player."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 });
tinsert(ttOptionsGeneral, { type = "DropDown", var = "showGuildRealm", label = TTOL.L["Show Player Guild\nRealm"], tip = TTOL.L["Player guild realm will only be shown if the guild is from a foreign realm."], list = { [TTOL.L["|cffffa0a0Do not show realm"]] = "none", [TTOL.L["Show realm"]] = "show", [TTOL.L["Show realm in new line"]] = "showInNewLine", [TTOL.L["Show (*) instead"]] = "asterisk" }, enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showGuild") end });
tinsert(ttOptionsGeneral, { type = "Check", var = "showGuildRank", label = TTOL.L["Show Player Guild Rank"], tip = TTOL.L["In addition to the guild name, with this option on, you will also see their guild rank by title and/or level"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showGuild") end });
tinsert(ttOptionsGeneral, { type = "DropDown", var = "guildRankFormat", label = TTOL.L["Format Guild Rank"], list = { [TTOL.L["Title only"]] = "title", [TTOL.L["Title + level"]] = "both", [TTOL.L["Level only"]] = "level" }, enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showGuild") and factory:GetConfigValue("showGuildRank") end });
tinsert(ttOptionsGeneral, { type = "Check", var = "showGuildMemberNote", label = TTOL.L["Show Player Guild Member Note"], tip = TTOL.L["This will show the guild member note of the player."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });
tinsert(ttOptionsGeneral, { type = "Check", var = "showGuildOfficerNote", label = TTOL.L["Show Player Guild Officer Note"], tip = TTOL.L["This will show the guild officer note of the player."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });

tinsert(ttOptionsGeneral, { type = "DropDown", var = "showPlayerLocation", label = TTOL.L["Show Player Location"], tip = TTOL.L["Location data is only available for your player and party members. Zone and Subzone is only available for your player. The map for your player will only be shown if it's different from the zone."], list = { [TTOL.L["|cffffa0a0Do not show"]] = "none", [TTOL.L["Show map/zone/subzone"]] = "mapAndZoneAndSubzone", [TTOL.L["Show map/zone"]] = "mapAndZone", [TTOL.L["Show map only"]] = "map", [TTOL.L["Show zone/subzone"]] = "zoneAndSubzone", [TTOL.L["Show zone only"]] = "zone" }, enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 });
tinsert(ttOptionsGeneral, { type = "Check", var = "showPlayerLocationOnlyForeignMap", label = TTOL.L["Only show map for party members\non a foreign map"], tip = TTOL.L["This will only show the map for party members on a foreign map."], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and LibFroznFunctions:ExistsInTable(factory:GetConfigValue("showPlayerLocation"), { "mapAndZoneAndSubzone", "mapAndZone", "map" }) end });

tinsert(ttOptionsGeneral, { type = "Check", var = "showBattlePetTip", label = TTOL.L["Enable Battle Pet Tips"], tip = TTOL.L["Will show a special tip for both wild and companion battle pets. Might need to be disabled for certain non-English clients"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 });

tinsert(ttOptionsGeneral, { type = "Header", label = TTOL.L["Strip default text from tooltip"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });

tinsert(ttOptionsGeneral, { type = "Check", var = "hidePvpText", label = TTOL.L["Hide PvP Text"], tip = TTOL.L["Strips the PvP line from the tooltip"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });

if (LibFroznFunctions.hasWoWFlavor.specializationAndClassTextInPlayerUnitTip) then
	tinsert(ttOptionsGeneral, { type = "Check", var = "hideSpecializationAndClassText", label = TTOL.L["Hide Specialization & Class Text From Unit Tip"], tip = TTOL.L["Strips the Specialization & Class text from the unit tooltip"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });
end

if (LibFroznFunctions.hasWoWFlavor.rightClickForFrameSettingsTextInUnitTip) then
	tinsert(ttOptionsGeneral, { type = "Check", var = "hideRightClickForFrameSettingsTextInUnitTip", label = TTOL.L["Hide \"Right Click for Frame Settings\" Text From Unit Tip"], tip = TTOL.L["Strips the \"right click for frame settings\" text from the unit tooltip"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end });
end

-- Colors
local ttOptionsColors = {
	{ type = "Check", var = "enableColorName", label = TTOL.L["Enable Coloring of Name"], tip = TTOL.L["Turns on or off coloring names"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
	{ type = "Color", var = "colorName", label = TTOL.L["Name Color"], tip = TTOL.L["Color of the name, when not using the option to make it the same as reaction color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("enableColorName") end },
	{ type = "Check", var = "colorNameByReaction", label = TTOL.L["Color Name by Reaction"], tip = TTOL.L["Name color will have the same color as the reaction\nNOTE: This option is overridden by class colored name for players"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
	{ type = "Check", var = "colorNameByClass", label = TTOL.L["Color Player Names by Class Color"], tip = TTOL.L["With this option on, player names are colored by their class color\nNOTE: This option overrides reaction colored name for players"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
	
	{ type = "Color", var = "colorGuild", label = TTOL.L["Guild Color"], tip = TTOL.L["Color of the guild name, when not using the option to make it the same as reaction color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showGuild") end, y = 10 },
	{ type = "Color", var = "colorSameGuild", label = TTOL.L["Your Guild Color"], tip = TTOL.L["To better recognise players from your guild, you can configure the color of your guild name individually"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showGuild") end, x = 120, belongsTo = "colorGuild" },
	{ type = "Check", var = "colorGuildByReaction", label = TTOL.L["Color Guild by Reaction"], tip = TTOL.L["Guild color will have the same color as the reacion"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("showGuild") end },
	
	{ type = "Color", var = "colorRace", label = TTOL.L["Race & Creature Type Color"], tip = TTOL.L["The color of the race and creature type text"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 },
	{ type = "Color", var = "colorLevel", label = TTOL.L["Neutral Level Color"], tip = TTOL.L["Units you cannot attack will have their level text shown in this color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
	
	{ type = "Check", var = "factionText", label = TTOL.L["Show the unit's Faction Text"], tip = TTOL.L["With this option on, the faction text of the unit will be shown as text below the level line"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 },
	{ type = "Check", var = "enableColorFaction", label = TTOL.L["Enable Coloring of Faction Text"], tip = TTOL.L["Turns on or off coloring faction texts"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("factionText") end },
	{ type = "Color", var = "colorFactionAlliance", label = TTOL.L["Alliance Faction Text Color"], tip = TTOL.L["Color of the Alliance faction text"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("factionText") and factory:GetConfigValue("enableColorFaction") end },
	{ type = "Color", var = "colorFactionHorde", label = TTOL.L["Horde Faction Text Color"], tip = TTOL.L["Color of the Horde faction text"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("factionText") and factory:GetConfigValue("enableColorFaction") end },
	{ type = "Color", var = "colorFactionNeutral", label = TTOL.L["Neutral Faction Text Color"], tip = TTOL.L["Color of the Neutral faction text"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("factionText") and factory:GetConfigValue("enableColorFaction") end },
	
	{ type = "Check", var = "classColoredBorder", label = TTOL.L["Color Border by Class Color"], tip = TTOL.L["For players, the border color will be colored to match the color of their class\nNOTE: This option overrides reaction colored border"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end, y = 10 },
	
	{ type = "Header", label = TTOL.L["Custom Class Colors"] },
	
	{ type = "Check", var = "enableCustomClassColors", label = TTOL.L["Enable Custom Class Colors"], tip = TTOL.L["Turns on or off custom class colors"] }
};

local numClasses = GetNumClasses();
local firstClass = true;

for i = 1, numClasses do
	local className, classFile = GetClassInfo(i);
	
	if (classFile) then
		local camelCasedClassFile = LibFroznFunctions:CamelCaseText(classFile);
		
		tinsert(ttOptionsColors, { type = "Color", var = "colorCustomClass" .. camelCasedClassFile, label = camelCasedClassFile .. TTOL.L[" Color"], enabled = function(factory) return factory:GetConfigValue("enableCustomClassColors") end, y = (firstClass and 10 or nil) });
		
		firstClass = false;
	end
end

-- Auras
local ttOptionsAuras = {
	{ type = "Header", label = TTOL.L["Unit Tip Auras"], enabled = function(factory) return factory:GetConfigValue("enableAuras") end },
	
	{ type = "Check", var = "showBuffs", label = TTOL.L["Show Unit Buffs"], tip = TTOL.L["Show buffs of the unit"], enabled = function(factory) return factory:GetConfigValue("enableAuras") end },
	{ type = "Check", var = "showDebuffs", label = TTOL.L["Show Unit Debuffs"], tip = TTOL.L["Show debuffs of the unit"], enabled = function(factory) return factory:GetConfigValue("enableAuras") end },
	
};

option = { type = "Check", var = "selfAurasOnly", label = TTOL.L["Only Show Auras Coming from You"], tip = TTOL.L["This will filter out and only display auras you cast yourself"], enabled = function(factory) return factory:GetConfigValue("enableAuras") and (factory:GetConfigValue("showBuffs") or factory:GetConfigValue("showDebuffs")) end, y = 10 };
if (LibFroznFunctions.hasWoWFlavor.aurasCooldownCountAndDebuffTypeNotAvailableInCombat) then
	option.tip = option.tip .. TTOL.L[".\nNOTE: Not available in combat. In this case auras are not filtered"];
end
tinsert(ttOptionsAuras, option);

option = { type = "Check", var = "showAuraCooldown", label = TTOL.L["Show Cooldown Models"], tip = TTOL.L["With this option on, you will see a visual progress of the time left on the buff"], enabled = function(factory) return factory:GetConfigValue("enableAuras") and (factory:GetConfigValue("showBuffs") or factory:GetConfigValue("showDebuffs")) end, y = 10 };
if (LibFroznFunctions.hasWoWFlavor.aurasCooldownCountAndDebuffTypeNotAvailableInCombat) then
	option.tip = option.tip .. TTOL.L[".\nNOTE: Not available in combat."];
end
tinsert(ttOptionsAuras, option);

tinsert(ttOptionsAuras, { type = "Check", var = "noCooldownCount", label = TTOL.L["No Cooldown Count Text"], tip = TTOL.L["Tells cooldown enhancement addons, such as OmniCC, not to display cooldown text"], enabled = function(factory) return factory:GetConfigValue("enableAuras") and (factory:GetConfigValue("showBuffs") or factory:GetConfigValue("showDebuffs")) end });
tinsert(ttOptionsAuras, { type = "Check", var = "auraStackCount", label = TTOL.L["Show Amount of Stacks"], tip = TTOL.L["With this option on, you will see the amount of stacks"], enabled = function(factory) return factory:GetConfigValue("enableAuras") and (factory:GetConfigValue("showBuffs") or factory:GetConfigValue("showDebuffs")) end });

tinsert(ttOptionsAuras, { type = "Slider", var = "auraSize", label = TTOL.L["Aura Icon Dimension"], min = 8, max = 60, step = 1, enabled = function(factory) return factory:GetConfigValue("enableAuras") and (factory:GetConfigValue("showBuffs") or factory:GetConfigValue("showDebuffs")) end, y = 10 });
tinsert(ttOptionsAuras, { type = "Slider", var = "auraMaxRows", label = TTOL.L["Max Aura Rows"], min = 1, max = 8, step = 1, enabled = function(factory) return factory:GetConfigValue("enableAuras") and (factory:GetConfigValue("showBuffs") or factory:GetConfigValue("showDebuffs")) end });

tinsert(ttOptionsAuras, { type = "Check", var = "aurasAtBottom", label = TTOL.L["Put Aura Icons at the Bottom Instead of Top"], tip = TTOL.L["Puts the aura icons at the bottom of the tip instead of the default top"], enabled = function(factory) return factory:GetConfigValue("enableAuras") and (factory:GetConfigValue("showBuffs") or factory:GetConfigValue("showDebuffs")) end, y = 10 });
tinsert(ttOptionsAuras, { type = "Slider", var = "auraOffset", label = TTOL.L["Aura Offset"], min = 0, max = 200, step = 0.5, enabled = function(factory) return factory:GetConfigValue("enableAuras") and (factory:GetConfigValue("showBuffs") or factory:GetConfigValue("showDebuffs")) end });

-- Anchors
local ttOptionsAnchors = {
	{ type = "DropDown", var = "anchorWorldUnitType", label = TTOL.L["World Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end },
	{ type = "DropDown", var = "anchorWorldUnitPoint", label = TTOL.L["World Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end },
	
	{ type = "DropDown", var = "anchorWorldTipType", label = TTOL.L["World Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 },
	{ type = "DropDown", var = "anchorWorldTipPoint", label = TTOL.L["World Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end },
	
	{ type = "DropDown", var = "anchorFrameUnitType", label = TTOL.L["Frame Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 },
	{ type = "DropDown", var = "anchorFrameUnitPoint", label = TTOL.L["Frame Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end },
	
	{ type = "DropDown", var = "anchorFrameTipType", label = TTOL.L["Frame Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 },
	{ type = "DropDown", var = "anchorFrameTipPoint", label = TTOL.L["Frame Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end }
};

local priority = 0;

if (LibFroznFunctions.hasWoWFlavor.challengeMode) then
	priority = priority + 1;
	tinsert(ttOptionsAnchors, { type = "Header", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Anchor Overrides During Challenge Mode"], tip = TTOL.L["Special anchor overrides during challenge mode (Mythic+) in and out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });
	
	tinsert(ttOptionsAnchors, { type = "TextOnly", label = TTOL.L["In Combat"] });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldUnitDuringChallengeModeInCombat", label = TTOL.L["World Unit during challenge mode in combat"], tip = TTOL.L["This option will override the anchor for World Unit during challenge mode (Mythic+) in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitTypeDuringChallengeModeInCombat", label = TTOL.L["World Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringChallengeModeInCombat") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitPointDuringChallengeModeInCombat", label = TTOL.L["World Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringChallengeModeInCombat") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldTipDuringChallengeModeInCombat", label = TTOL.L["World Tip during challenge mode in combat"], tip = TTOL.L["This option will override the anchor for World Tip during challenge mode (Mythic+) in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipTypeDuringChallengeModeInCombat", label = TTOL.L["World Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringChallengeModeInCombat") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipPointDuringChallengeModeInCombat", label = TTOL.L["World Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringChallengeModeInCombat") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameUnitDuringChallengeModeInCombat", label = TTOL.L["Frame Unit during challenge mode in combat"], tip = TTOL.L["This option will override the anchor for Frame Unit during challenge mode (Mythic+) in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitTypeDuringChallengeModeInCombat", label = TTOL.L["Frame Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringChallengeModeInCombat") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitPointDuringChallengeModeInCombat", label = TTOL.L["Frame Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringChallengeModeInCombat") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameTipDuringChallengeModeInCombat", label = TTOL.L["Frame Tip during challenge mode in combat"], tip = TTOL.L["This option will override the anchor for Frame Tip during challenge mode (Mythic+) in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipTypeDuringChallengeModeInCombat", label = TTOL.L["Frame Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringChallengeModeInCombat") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipPointDuringChallengeModeInCombat", label = TTOL.L["Frame Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringChallengeModeInCombat") end });
	
	tinsert(ttOptionsAnchors, { type = "TextOnly", label = TTOL.L["Out Of Combat"], y = 10 });

	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldUnitDuringChallengeMode", label = TTOL.L["World Unit during challenge mode out of combat"], tip = TTOL.L["This option will override the anchor for World Unit during challenge mode (Mythic+) out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitTypeDuringChallengeMode", label = TTOL.L["World Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringChallengeMode") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitPointDuringChallengeMode", label = TTOL.L["World Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringChallengeMode") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldTipDuringChallengeMode", label = TTOL.L["World Tip during challenge mode out of combat"], tip = TTOL.L["This option will override the anchor for World Tip during challenge mode (Mythic+) out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipTypeDuringChallengeMode", label = TTOL.L["World Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringChallengeMode") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipPointDuringChallengeMode", label = TTOL.L["World Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringChallengeMode") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameUnitDuringChallengeMode", label = TTOL.L["Frame Unit during challenge mode out of combat"], tip = TTOL.L["This option will override the anchor for Frame Unit during challenge mode (Mythic+) out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitTypeDuringChallengeMode", label = TTOL.L["Frame Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringChallengeMode") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitPointDuringChallengeMode", label = TTOL.L["Frame Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringChallengeMode") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameTipDuringChallengeMode", label = TTOL.L["Frame Tip during challenge mode out of combat"], tip = TTOL.L["This option will override the anchor for Frame Tip during challenge mode (Mythic+) out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipTypeDuringChallengeMode", label = TTOL.L["Frame Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringChallengeMode") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipPointDuringChallengeMode", label = TTOL.L["Frame Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringChallengeMode") end });
end

priority = priority + 1;
tinsert(ttOptionsAnchors, { type = "Header", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Anchor Overrides During An Instance"], tip = TTOL.L["Special anchor overrides during an instance (Dungeon, Raid, PvP, Arena, Scenario) in and out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });

tinsert(ttOptionsAnchors, { type = "TextOnly", label = TTOL.L["In Combat"] });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldUnitDuringInstanceInCombat", label = TTOL.L["World Unit during an instance in combat"], tip = TTOL.L["This option will override the anchor for World Unit during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitTypeDuringInstanceInCombat", label = TTOL.L["World Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringInstanceInCombat") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitPointDuringInstanceInCombat", label = TTOL.L["World Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringInstanceInCombat") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldTipDuringInstanceInCombat", label = TTOL.L["World Tip during an instance in combat"], tip = TTOL.L["This option will override the anchor for World Tip during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipTypeDuringInstanceInCombat", label = TTOL.L["World Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringInstanceInCombat") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipPointDuringInstanceInCombat", label = TTOL.L["World Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringInstanceInCombat") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameUnitDuringInstanceInCombat", label = TTOL.L["Frame Unit during an instance in combat"], tip = TTOL.L["This option will override the anchor for Frame Unit during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitTypeDuringInstanceInCombat", label = TTOL.L["Frame Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringInstanceInCombat") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitPointDuringInstanceInCombat", label = TTOL.L["Frame Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringInstanceInCombat") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameTipDuringInstanceInCombat", label = TTOL.L["Frame Tip during an instance in combat"], tip = TTOL.L["This option will override the anchor for Frame Tip during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipTypeDuringInstanceInCombat", label = TTOL.L["Frame Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringInstanceInCombat") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipPointDuringInstanceInCombat", label = TTOL.L["Frame Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringInstanceInCombat") end });

tinsert(ttOptionsAnchors, { type = "TextOnly", label = TTOL.L["Out Of Combat"], y = 10 });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldUnitDuringInstance", label = TTOL.L["World Unit during an instance out of combat"], tip = TTOL.L["This option will override the anchor for World Unit during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitTypeDuringInstance", label = TTOL.L["World Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringInstance") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitPointDuringInstance", label = TTOL.L["World Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringInstance") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldTipDuringInstance", label = TTOL.L["World Tip during an instance out of combat"], tip = TTOL.L["This option will override the anchor for World Tip during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipTypeDuringInstance", label = TTOL.L["World Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringInstance") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipPointDuringInstance", label = TTOL.L["World Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringInstance") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameUnitDuringInstance", label = TTOL.L["Frame Unit during an instance out of combat"], tip = TTOL.L["This option will override the anchor for Frame Unit during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitTypeDuringInstance", label = TTOL.L["Frame Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringInstance") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitPointDuringInstance", label = TTOL.L["Frame Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringInstance") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameTipDuringInstance", label = TTOL.L["Frame Tip during an instance out of combat"], tip = TTOL.L["This option will override the anchor for Frame Tip during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipTypeDuringInstance", label = TTOL.L["Frame Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringInstance") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipPointDuringInstance", label = TTOL.L["Frame Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringInstance") end });

if (LibFroznFunctions.hasWoWFlavor.skyriding) then
	priority = priority + 1;
	tinsert(ttOptionsAnchors, { type = "Header", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Anchor Overrides During Skyriding"], tip = TTOL.L["Special anchor overrides during skyriding"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldUnitDuringSkyriding", label = TTOL.L["World Unit during skyriding"], tip = TTOL.L["This option will override the anchor for World Unit during skyriding"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitTypeDuringSkyriding", label = TTOL.L["World Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringSkyriding") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitPointDuringSkyriding", label = TTOL.L["World Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitDuringSkyriding") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldTipDuringSkyriding", label = TTOL.L["World Tip during skyriding"], tip = TTOL.L["This option will override the anchor for World Tip during skyriding"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipTypeDuringSkyriding", label = TTOL.L["World Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringSkyriding") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipPointDuringSkyriding", label = TTOL.L["World Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipDuringSkyriding") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameUnitDuringSkyriding", label = TTOL.L["Frame Unit during skyriding"], tip = TTOL.L["This option will override the anchor for Frame Unit during skyriding"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitTypeDuringSkyriding", label = TTOL.L["Frame Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringSkyriding") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitPointDuringSkyriding", label = TTOL.L["Frame Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitDuringSkyriding") end });
	
	tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameTipDuringSkyriding", label = TTOL.L["Frame Tip during skyriding"], tip = TTOL.L["This option will override the anchor for Frame Tip during skyriding"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipTypeDuringSkyriding", label = TTOL.L["Frame Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringSkyriding") end });
	tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipPointDuringSkyriding", label = TTOL.L["Frame Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipDuringSkyriding") end });
end

priority = priority + 1;
tinsert(ttOptionsAnchors, { type = "Header", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Anchor Overrides For In Combat"], tip = TTOL.L["Special anchor overrides for in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldUnitInCombat", label = TTOL.L["World Unit in combat"], tip = TTOL.L["This option will override the anchor for World Unit in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitTypeInCombat", label = TTOL.L["World Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitInCombat") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldUnitPointInCombat", label = TTOL.L["World Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldUnitInCombat") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideWorldTipInCombat", label = TTOL.L["World Tip in combat"], tip = TTOL.L["This option will override the anchor for World Tip in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipTypeInCombat", label = TTOL.L["World Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipInCombat") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorWorldTipPointInCombat", label = TTOL.L["World Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideWorldTipInCombat") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameUnitInCombat", label = TTOL.L["Frame Unit in combat"], tip = TTOL.L["This option will override the anchor for Frame Unit in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitTypeInCombat", label = TTOL.L["Frame Unit Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitInCombat") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameUnitPointInCombat", label = TTOL.L["Frame Unit Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameUnitInCombat") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideFrameTipInCombat", label = TTOL.L["Frame Tip in combat"], tip = TTOL.L["This option will override the anchor for Frame Tip in combat"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end, y = 10 });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipTypeInCombat", label = TTOL.L["Frame Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipInCombat") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorFrameTipPointInCombat", label = TTOL.L["Frame Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideFrameTipInCombat") end });

tinsert(ttOptionsAnchors, { type = "Header", label = TTOL.L["Other Anchor Overrides"], tip = TTOL.L["Other special anchor overrides"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });

tinsert(ttOptionsAnchors, { type = "Check", var = "enableAnchorOverrideCF", label = TTOL.L["(Guild & Community) ChatFrame"], tip = TTOL.L["This option will override the anchor for (Guild & Community, addon WIM) ChatFrame"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorOverrideCFType", label = TTOL.L["Tip Type"], list = DROPDOWN_ANCHORTYPE, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideCF") end });
tinsert(ttOptionsAnchors, { type = "DropDown", var = "anchorOverrideCFPoint", label = TTOL.L["Tip Point"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableAnchor") and factory:GetConfigValue("enableAnchorOverrideCF") end });

tinsert(ttOptionsAnchors, { type = "Header", label = TTOL.L["Mouse Settings"], enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });

tinsert(ttOptionsAnchors, { type = "Slider", var = "mouseOffsetX", label = TTOL.L["Mouse Anchor X Offset"], min = -200, max = 200, step = 1, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });
tinsert(ttOptionsAnchors, { type = "Slider", var = "mouseOffsetY", label = TTOL.L["Mouse Anchor Y Offset"], min = -200, max = 200, step = 1, enabled = function(factory) return factory:GetConfigValue("enableAnchor") end });

-- Icons
local ttOptionsIcons = {
	{ type = "Header", label = TTOL.L["Unit Tip Icons"], enabled = function(factory) return factory:GetConfigValue("enableIcons") end },
};

if (LibFroznFunctions.hasWoWFlavor.unitCanBeSecretValue) then
	tinsert(ttOptionsIcons, { type = "Check", var = "iconUnitIsSecretValue", label = TTOL.L["Show \"Unit is a Secret Value\" Icon"], tip = TTOL.L["Shows a lock icon next to the tip, if the unit is a secret value"], enabled = function(factory) return factory:GetConfigValue("enableIcons") end });
end

tinsert(ttOptionsIcons, { type = "Check", var = "iconRaid", label = TTOL.L["Show Raid Icon"], tip = TTOL.L["Shows the raid icon next to the tip"], enabled = function(factory) return factory:GetConfigValue("enableIcons") end });
tinsert(ttOptionsIcons, { type = "Check", var = "iconFaction", label = TTOL.L["Show Faction Icon"], tip = TTOL.L["Shows the faction icon next to the tip, if the unit is flagged for PvP"], enabled = function(factory) return factory:GetConfigValue("enableIcons") end });
tinsert(ttOptionsIcons, { type = "Check", var = "iconCombat", label = TTOL.L["Show Combat Icon"], tip = TTOL.L["Shows a combat icon next to the tip, if the unit is in combat"], enabled = function(factory) return factory:GetConfigValue("enableIcons") end });
tinsert(ttOptionsIcons, { type = "Check", var = "iconClass", label = TTOL.L["Show Class Icon"], tip = TTOL.L["For players, this will display the class icon next to the tooltip"], enabled = function(factory) return factory:GetConfigValue("enableIcons") end });

tinsert(ttOptionsIcons, { type = "Slider", var = "iconSize", label = TTOL.L["Icon Size"], min = 8, max = 100, step = 1, enabled = function(factory) return factory:GetConfigValue("enableIcons") and (factory:GetConfigValue("iconRaid") or factory:GetConfigValue("iconFaction") or factory:GetConfigValue("iconCombat") or factory:GetConfigValue("iconClass")) end });
tinsert(ttOptionsIcons, { type = "Slider", var = "iconMaxIcons", label = TTOL.L["Max Icons"], min = 1, max = 4, step = 1, enabled = function(factory) return factory:GetConfigValue("enableIcons") and (factory:GetConfigValue("iconRaid") or factory:GetConfigValue("iconFaction") or factory:GetConfigValue("iconCombat") or factory:GetConfigValue("iconClass")) end });
tinsert(ttOptionsIcons, { type = "DropDown", var = "iconAnchor", label = TTOL.L["Icon Anchor"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("enableIcons") and (factory:GetConfigValue("iconRaid") or factory:GetConfigValue("iconFaction") or factory:GetConfigValue("iconCombat") or factory:GetConfigValue("iconClass")) end, y = 10 });
tinsert(ttOptionsIcons, { type = "DropDown", var = "iconAnchorHorizontalAlign", label = TTOL.L["Horizontal Alignment"], list = DROPDOWN_ANCHORHALIGN, enabled = function(factory) return factory:GetConfigValue("enableIcons") and (factory:GetConfigValue("iconRaid") or factory:GetConfigValue("iconFaction") or factory:GetConfigValue("iconCombat") or factory:GetConfigValue("iconClass")) and (factory:GetConfigValue("iconAnchor") == "TOP" or factory:GetConfigValue("iconAnchor") == "BOTTOM") end });
tinsert(ttOptionsIcons, { type = "DropDown", var = "iconAnchorVerticalAlign", label = TTOL.L["Vertical Alignment"], list = DROPDOWN_ANCHORVALIGN, enabled = function(factory) return factory:GetConfigValue("enableIcons") and (factory:GetConfigValue("iconRaid") or factory:GetConfigValue("iconFaction") or factory:GetConfigValue("iconCombat") or factory:GetConfigValue("iconClass")) and (factory:GetConfigValue("iconAnchor") == "LEFT" or factory:GetConfigValue("iconAnchor") == "RIGHT") end });
tinsert(ttOptionsIcons, { type = "DropDown", var = "iconAnchorGrowDirection", label = TTOL.L["Grow Direction"], list = DROPDOWN_ANCHORGROWDIRECTION, enabled = function(factory) return factory:GetConfigValue("enableIcons") and (factory:GetConfigValue("iconRaid") or factory:GetConfigValue("iconFaction") or factory:GetConfigValue("iconCombat") or factory:GetConfigValue("iconClass")) end });
tinsert(ttOptionsIcons, { type = "Slider", var = "iconOffsetX", label = TTOL.L["Icon X Offset"], min = -200, max = 200, step = 0.5, enabled = function(factory) return factory:GetConfigValue("enableIcons") and (factory:GetConfigValue("iconRaid") or factory:GetConfigValue("iconFaction") or factory:GetConfigValue("iconCombat") or factory:GetConfigValue("iconClass")) end });
tinsert(ttOptionsIcons, { type = "Slider", var = "iconOffsetY", label = TTOL.L["Icon Y Offset"], min = -200, max = 200, step = 0.5, enabled = function(factory) return factory:GetConfigValue("enableIcons") and (factory:GetConfigValue("iconRaid") or factory:GetConfigValue("iconFaction") or factory:GetConfigValue("iconCombat") or factory:GetConfigValue("iconClass")) end });

-- Hiding
local ttOptionsHiding = {};
priority = 0;

if (LibFroznFunctions.hasWoWFlavor.challengeMode) then
	priority = priority + 1;
	tinsert(ttOptionsHiding, { type = "Header", var = "hideTipsDuringChallengeModeHeader", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Hide Tips During Challenge Mode"] });
	
	tinsert(ttOptionsHiding, { type = "TextOnly", var = "hideTipsDuringChallengeModeInCombat", label = TTOL.L["In Combat"], belongsTo = "hideTipsDuringChallengeModeHeader" });
	
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatWorldUnits", label = TTOL.L["Hide World Units"], tip = TTOL.L["When you have this option checked, World Units will be hidden during challenge mode (Mythic+) in combat."], y = 10, belongsTo = "hideTipsDuringChallengeModeInCombat" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatFrameUnits", label = TTOL.L["Hide Frame Units"], tip = TTOL.L["When you have this option checked, Frame Units will be hidden during challenge mode (Mythic+) in combat."], x = 160, belongsTo = "hideTipsDuringChallengeModeInCombatWorldUnits" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatWorldTips", label = TTOL.L["Hide World Tips"], tip = TTOL.L["When you have this option checked, World Tips will be hidden during challenge mode (Mythic+) in combat."], belongsTo = "hideTipsDuringChallengeModeInCombat" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatFrameTips", label = TTOL.L["Hide Frame Tips"], tip = TTOL.L["When you have this option checked, Frame Tips will be hidden during challenge mode (Mythic+) in combat."], x = 160, belongsTo = "hideTipsDuringChallengeModeInCombatWorldTips" });
	
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatUnitTips", label = TTOL.L["Hide Unit Tips"], tip = TTOL.L["When you have this option checked, Unit Tips will be hidden during challenge mode (Mythic+) in combat."], y = 10, belongsTo = "hideTipsDuringChallengeModeInCombat" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatSpellTips", label = TTOL.L["Hide Spell Tips"], tip = TTOL.L["When you have this option checked, Spell Tips will be hidden during challenge mode (Mythic+) in combat."], x = 160, belongsTo = "hideTipsDuringChallengeModeInCombatUnitTips" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatItemTips", label = TTOL.L["Hide Item Tips"], tip = TTOL.L["When you have this option checked, Item Tips will be hidden during challenge mode (Mythic+) in combat."], belongsTo = "hideTipsDuringChallengeModeInCombat" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatActionTips", label = TTOL.L["Hide Action Bar Tips"], tip = TTOL.L["When you have this option checked, Action Bar Tips will be hidden during challenge mode (Mythic+) in combat."], belongsTo = "hideTipsDuringChallengeModeInCombat" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeInCombatExpBarTips", label = TTOL.L["Hide Exp Bar Tips"], tip = TTOL.L["When you have this option checked, Experience Bar Tips will be hidden during challenge mode (Mythic+) in combat."], x = 160, belongsTo = "hideTipsDuringChallengeModeInCombatActionTips" });
	
	tinsert(ttOptionsHiding, { type = "TextOnly", var = "hideTipsDuringChallengeMode", label = TTOL.L["Out Of Combat"], y = 10, belongsTo = "hideTipsDuringChallengeModeHeader" });
	
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeWorldUnits", label = TTOL.L["Hide World Units"], tip = TTOL.L["When you have this option checked, World Units will be hidden during challenge mode (Mythic+) out of combat."], y = 10, belongsTo = "hideTipsDuringChallengeMode" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeFrameUnits", label = TTOL.L["Hide Frame Units"], tip = TTOL.L["When you have this option checked, Frame Units will be hidden during challenge mode (Mythic+) out of combat."], x = 160, belongsTo = "hideTipsDuringChallengeModeWorldUnits" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeWorldTips", label = TTOL.L["Hide World Tips"], tip = TTOL.L["When you have this option checked, World Tips will be hidden during challenge mode (Mythic+) out of combat."], belongsTo = "hideTipsDuringChallengeMode" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeFrameTips", label = TTOL.L["Hide Frame Tips"], tip = TTOL.L["When you have this option checked, Frame Tips will be hidden during challenge mode (Mythic+) out of combat."], x = 160, belongsTo = "hideTipsDuringChallengeModeWorldTips" });
	
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeUnitTips", label = TTOL.L["Hide Unit Tips"], tip = TTOL.L["When you have this option checked, Unit Tips will be hidden during challenge mode (Mythic+) out of combat."], y = 10, belongsTo = "hideTipsDuringChallengeMode" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeSpellTips", label = TTOL.L["Hide Spell Tips"], tip = TTOL.L["When you have this option checked, Spell Tips will be hidden during challenge mode (Mythic+) out of combat."], x = 160, belongsTo = "hideTipsDuringChallengeModeUnitTips" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeItemTips", label = TTOL.L["Hide Item Tips"], tip = TTOL.L["When you have this option checked, Item Tips will be hidden during challenge mode (Mythic+) out of combat."], belongsTo = "hideTipsDuringChallengeMode" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeActionTips", label = TTOL.L["Hide Action Bar Tips"], tip = TTOL.L["When you have this option checked, Action Bar Tips will be hidden during challenge mode (Mythic+) out of combat."], belongsTo = "hideTipsDuringChallengeMode" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringChallengeModeExpBarTips", label = TTOL.L["Hide Exp Bar Tips"], tip = TTOL.L["When you have this option checked, Experience Bar Tips will be hidden during challenge mode (Mythic+) out of combat."], x = 160, belongsTo = "hideTipsDuringChallengeModeActionTips" });
end

priority = priority + 1;
tinsert(ttOptionsHiding, { type = "Header", var = "hideTipsDuringInstanceHeader", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Hide Tips During An Instance"] });

tinsert(ttOptionsHiding, { type = "TextOnly", var = "hideTipsDuringInstanceInCombat", label = TTOL.L["In Combat"], belongsTo = "hideTipsDuringInstanceHeader" });

tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatWorldUnits", label = TTOL.L["Hide World Units"], tip = TTOL.L["When you have this option checked, World Units will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], y = 10, belongsTo = "hideTipsDuringInstanceInCombat" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatFrameUnits", label = TTOL.L["Hide Frame Units"], tip = TTOL.L["When you have this option checked, Frame Units will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], x = 160, belongsTo = "hideTipsDuringInstanceInCombatWorldUnits" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatWorldTips", label = TTOL.L["Hide World Tips"], tip = TTOL.L["When you have this option checked, World Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], belongsTo = "hideTipsDuringInstanceInCombat" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatFrameTips", label = TTOL.L["Hide Frame Tips"], tip = TTOL.L["When you have this option checked, Frame Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], x = 160, belongsTo = "hideTipsDuringInstanceInCombatWorldTips" });

tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatUnitTips", label = TTOL.L["Hide Unit Tips"], tip = TTOL.L["When you have this option checked, Unit Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], y = 10, belongsTo = "hideTipsDuringInstanceInCombat" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatSpellTips", label = TTOL.L["Hide Spell Tips"], tip = TTOL.L["When you have this option checked, Spell Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], x = 160, belongsTo = "hideTipsDuringInstanceInCombatUnitTips" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatItemTips", label = TTOL.L["Hide Item Tips"], tip = TTOL.L["When you have this option checked, Item Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], belongsTo = "hideTipsDuringInstanceInCombat" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatActionTips", label = TTOL.L["Hide Action Bar Tips"], tip = TTOL.L["When you have this option checked, Action Bar Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], belongsTo = "hideTipsDuringInstanceInCombat" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceInCombatExpBarTips", label = TTOL.L["Hide Exp Bar Tips"], tip = TTOL.L["When you have this option checked, Experience Bar Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) in combat."], x = 160, belongsTo = "hideTipsDuringInstanceInCombatActionTips" });

tinsert(ttOptionsHiding, { type = "TextOnly", var = "hideTipsDuringInstance", label = TTOL.L["Out Of Combat"], y = 10, belongsTo = "hideTipsDuringInstanceHeader" });

tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceWorldUnits", label = TTOL.L["Hide World Units"], tip = TTOL.L["When you have this option checked, World Units will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], y = 10, belongsTo = "hideTipsDuringInstance" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceFrameUnits", label = TTOL.L["Hide Frame Units"], tip = TTOL.L["When you have this option checked, Frame Units will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], x = 160, belongsTo = "hideTipsDuringInstanceWorldUnits" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceWorldTips", label = TTOL.L["Hide World Tips"], tip = TTOL.L["When you have this option checked, World Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], belongsTo = "hideTipsDuringInstance" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceFrameTips", label = TTOL.L["Hide Frame Tips"], tip = TTOL.L["When you have this option checked, Frame Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], x = 160, belongsTo = "hideTipsDuringInstanceWorldTips" });

tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceUnitTips", label = TTOL.L["Hide Unit Tips"], tip = TTOL.L["When you have this option checked, Unit Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], y = 10, belongsTo = "hideTipsDuringInstance" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceSpellTips", label = TTOL.L["Hide Spell Tips"], tip = TTOL.L["When you have this option checked, Spell Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], x = 160, belongsTo = "hideTipsDuringInstanceUnitTips" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceItemTips", label = TTOL.L["Hide Item Tips"], tip = TTOL.L["When you have this option checked, Item Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], belongsTo = "hideTipsDuringInstance" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceActionTips", label = TTOL.L["Hide Action Bar Tips"], tip = TTOL.L["When you have this option checked, Action Bar Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], belongsTo = "hideTipsDuringInstance" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringInstanceExpBarTips", label = TTOL.L["Hide Exp Bar Tips"], tip = TTOL.L["When you have this option checked, Experience Bar Tips will be hidden during an instance (Dungeon, Raid, PvP, Arena, Scenario) out of combat."], x = 160, belongsTo = "hideTipsDuringInstanceActionTips" });

if (LibFroznFunctions.hasWoWFlavor.skyriding) then
	priority = priority + 1;
	tinsert(ttOptionsHiding, { type = "Header", var = "hideTipsDuringSkyridingHeader", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Hide Tips During Skyriding"] });
	
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingWorldUnits", label = TTOL.L["Hide World Units"], tip = TTOL.L["When you have this option checked, World Units will be hidden during skyriding."], belongsTo = "hideTipsDuringSkyridingHeader" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingFrameUnits", label = TTOL.L["Hide Frame Units"], tip = TTOL.L["When you have this option checked, Frame Units will be hidden during skyriding."], x = 160, belongsTo = "hideTipsDuringSkyridingWorldUnits" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingWorldTips", label = TTOL.L["Hide World Tips"], tip = TTOL.L["When you have this option checked, World Tips will be hidden during skyriding."], belongsTo = "hideTipsDuringSkyridingHeader" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingFrameTips", label = TTOL.L["Hide Frame Tips"], tip = TTOL.L["When you have this option checked, Frame Tips will be hidden during skyriding."], x = 160, belongsTo = "hideTipsDuringSkyridingWorldTips" });
	
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingUnitTips", label = TTOL.L["Hide Unit Tips"], tip = TTOL.L["When you have this option checked, Unit Tips will be hidden during skyriding."], y = 10, belongsTo = "hideTipsDuringSkyridingHeader" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingSpellTips", label = TTOL.L["Hide Spell Tips"], tip = TTOL.L["When you have this option checked, Spell Tips will be hidden during skyriding."], x = 160, belongsTo = "hideTipsDuringSkyridingUnitTips" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingItemTips", label = TTOL.L["Hide Item Tips"], tip = TTOL.L["When you have this option checked, Item Tips will be hidden during skyriding."], belongsTo = "hideTipsDuringSkyridingHeader" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingActionTips", label = TTOL.L["Hide Action Bar Tips"], tip = TTOL.L["When you have this option checked, Action Bar Tips will be hidden during skyriding."], belongsTo = "hideTipsDuringSkyridingHeader" });
	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsDuringSkyridingExpBarTips", label = TTOL.L["Hide Exp Bar Tips"], tip = TTOL.L["When you have this option checked, Experience Bar Tips will be hidden during skyriding."], x = 160, belongsTo = "hideTipsDuringSkyridingActionTips" });
end

priority = priority + 1;
tinsert(ttOptionsHiding, { type = "Header", var = "hideTipsInCombatHeader", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Hide Tips In Combat"] });

tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatWorldUnits", label = TTOL.L["Hide World Units"], tip = TTOL.L["When you have this option checked, World Units will be hidden in combat."], belongsTo = "hideTipsInCombatHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatFrameUnits", label = TTOL.L["Hide Frame Units"], tip = TTOL.L["When you have this option checked, Frame Units will be hidden in combat."], x = 160, belongsTo = "hideTipsInCombatWorldUnits" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatWorldTips", label = TTOL.L["Hide World Tips"], tip = TTOL.L["When you have this option checked, World Tips will be hidden in combat."], belongsTo = "hideTipsInCombatHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatFrameTips", label = TTOL.L["Hide Frame Tips"], tip = TTOL.L["When you have this option checked, Frame Tips will be hidden in combat."], x = 160, belongsTo = "hideTipsInCombatWorldTips" });

tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatUnitTips", label = TTOL.L["Hide Unit Tips"], tip = TTOL.L["When you have this option checked, Unit Tips will be hidden in combat."], y = 10, belongsTo = "hideTipsInCombatHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatSpellTips", label = TTOL.L["Hide Spell Tips"], tip = TTOL.L["When you have this option checked, Spell Tips will be hidden in combat."], x = 160, belongsTo = "hideTipsInCombatUnitTips" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatItemTips", label = TTOL.L["Hide Item Tips"], tip = TTOL.L["When you have this option checked, Item Tips will be hidden in combat."], belongsTo = "hideTipsInCombatHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatActionTips", label = TTOL.L["Hide Action Bar Tips"], tip = TTOL.L["When you have this option checked, Action Bar Tips will be hidden in combat."], belongsTo = "hideTipsInCombatHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsInCombatExpBarTips", label = TTOL.L["Hide Exp Bar Tips"], tip = TTOL.L["When you have this option checked, Experience Bar Tips will be hidden in combat."], x = 160, belongsTo = "hideTipsInCombatActionTips" });

tinsert(ttOptionsHiding, { type = "Header", var = "hideTipsHeader", label = TTOL.L["Prio #"] .. priority .. TTOL.L[": Hide Tips Out Of Combat"] });

tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsWorldUnits", label = TTOL.L["Hide World Units"], tip = TTOL.L["When you have this option checked, World Units will be hidden."], belongsTo = "hideTipsHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsFrameUnits", label = TTOL.L["Hide Frame Units"], tip = TTOL.L["When you have this option checked, Frame Units will be hidden."], x = 160, belongsTo = "hideTipsWorldUnits" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsWorldTips", label = TTOL.L["Hide World Tips"], tip = TTOL.L["When you have this option checked, World Tips will be hidden."], belongsTo = "hideTipsHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsFrameTips", label = TTOL.L["Hide Frame Tips"], tip = TTOL.L["When you have this option checked, Frame Tips will be hidden."], x = 160, belongsTo = "hideTipsWorldTips" });

tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsUnitTips", label = TTOL.L["Hide Unit Tips"], tip = TTOL.L["When you have this option checked, Unit Tips will be hidden."], y = 10, belongsTo = "hideTipsHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsSpellTips", label = TTOL.L["Hide Spell Tips"], tip = TTOL.L["When you have this option checked, Spell Tips will be hidden."], x = 160, belongsTo = "hideTipsUnitTips" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsItemTips", label = TTOL.L["Hide Item Tips"], tip = TTOL.L["When you have this option checked, Item Tips will be hidden."], belongsTo = "hideTipsHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsActionTips", label = TTOL.L["Hide Action Bar Tips"], tip = TTOL.L["When you have this option checked, Action Bar Tips will be hidden."], belongsTo = "hideTipsHeader" });
tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsExpBarTips", label = TTOL.L["Hide Exp Bar Tips"], tip = TTOL.L["When you have this option checked, Experience Bar Tips will be hidden."], x = 160, belongsTo = "hideTipsActionTips" });

if (LibFroznFunctions:IsAddOnEnabled("Blizzard_EncounterJournal")) then
	tinsert(ttOptionsHiding, { type = "Header", label = TTOL.L["Hide Other Tips"] });

	tinsert(ttOptionsHiding, { type = "Check", var = "hideTipsEJDungeonRaidSetItemsSTT", label = TTOL.L["Hide Shopping Tips of Dungeon/Raid/Set Items\nin Adventure Guide"], tip = TTOL.L["When you have this option checked, Shopping Tips of Dungeon/Raid/Set Items in Adventure Guide will be hidden."] });
end

tinsert(ttOptionsHiding, { type = "Header", label = TTOL.L["Others"] });

tinsert(ttOptionsHiding, { type = "DropDown", var = "showHiddenModifierKey", label = TTOL.L["Still Show Hidden Tips\nwhen Holding\nModifier Key"], list = { ["Shift"] = "shift", ["Ctrl"] = "ctrl", ["Alt"] = "alt", [TTOL.L["|cffffa0a0None"]] = "none" } });
tinsert(ttOptionsHiding, { type = "TextOnly", label = "", y = -12 }); -- spacer for multi-line label above

-- build options
local options = {
	-- General
	{
		category = TTOL.L["General"],
		options = ttOptionsGeneral
	},
	-- Colors
	{
		category = TTOL.L["Colors"],
		options = ttOptionsColors
	},
	-- Reactions
	{
		category = TTOL.L["Reactions"],
		options = {
			{ type = "Check", var = "reactColoredBorder", label = TTOL.L["Color border based on the unit's reaction"], tip = TTOL.L["For players, the border color will be colored based on the unit's reaction\nNOTE: This option is overridden by class colored border"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end },
			{ type = "Check", var = "reactIcon", label = TTOL.L["Show the unit's reaction as icon"], tip = TTOL.L["This option makes the tip show the unit's reaction as an icon right behind the level"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			
			{ type = "Check", var = "reactText", label = TTOL.L["Show the unit's reaction as text"], tip = TTOL.L["With this option on, the reaction of the unit will be shown as text below the level line"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 },
			{ type = "Color", var = "colorReactText", label = TTOL.L["Color of unit's reaction as text"], tip = TTOL.L["Color of the unit's reaction as text, when not using the option to make it the same as reaction color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("reactText") end },
			{ type = "Check", var = "reactColoredText", label = TTOL.L["Color unit's reaction as text based on unit's reaction"], tip = TTOL.L["With this option on, the unit's reaction as text will be based on unit's reaction"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") and factory:GetConfigValue("reactText") end },
			
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.tapped, label = TTOL.L["Tapped Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end, y = 10 },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.hostile, label = TTOL.L["Hostile Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.caution, label = TTOL.L["Caution Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.neutral, label = TTOL.L["Neutral Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.friendlyPlayer, label = TTOL.L["Friendly Player Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.friendlyPvPPlayer, label = TTOL.L["Friendly PvP Player Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.friendlyNPC, label = TTOL.L["Friendly NPC Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.honoredNPC, label = TTOL.L["Honored NPC Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.reveredNPC, label = TTOL.L["Revered NPC Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.exaltedNPC, label = TTOL.L["Exalted NPC Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
			{ type = "Color", var = "colorReactText" .. LFF_UNIT_REACTION_INDEX.dead, label = TTOL.L["Dead Color"], enabled = function(factory) return factory:GetConfigValue("showUnitTip") end },
		}
	},
	-- BG Color
	{
		category = TTOL.L["BG Color"],
		options = {
			{ type = "Check", var = "reactColoredBackdrop", label = TTOL.L["Color backdrop based on the unit's reaction"], tip = TTOL.L["If you want the tip's background color to be determined by the unit's reaction towards you, enable this. With the option off, the background color will be the one selected on the 'Backdrop' page"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end },
			
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.tapped, label = TTOL.L["Tapped Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end, y = 10 },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.hostile, label = TTOL.L["Hostile Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.caution, label = TTOL.L["Caution Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.neutral, label = TTOL.L["Neutral Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.friendlyPlayer, label = TTOL.L["Friendly Player Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.friendlyPvPPlayer, label = TTOL.L["Friendly PvP Player Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.friendlyNPC, label = TTOL.L["Friendly NPC Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.honoredNPC, label = TTOL.L["Honored NPC Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.reveredNPC, label = TTOL.L["Revered NPC Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.exaltedNPC, label = TTOL.L["Exalted NPC Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
			{ type = "Color", var = "colorReactBack" .. LFF_UNIT_REACTION_INDEX.dead, label = TTOL.L["Dead Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("reactColoredBackdrop") end },
		}
	},
	-- Backdrop
	{
		category = TTOL.L["Backdrop"],
		enabled = { type = "Check", var = "enableBackdrop", tip = TTOL.L["Turns on or off all modifications of the backdrop\nNOTE: A Reload of the UI (/reload) is required for the setting to take affect"] },
		options = {
			{ type = "DropDown", var = "tipBackdropBG", label = TTOL.L["Background Texture"], media = "background", enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end },
			{ type = "DropDown", var = "tipBackdropBGLayout", label = TTOL.L["BG Texture Layout"], list = { [TTOL.L["Repeat to fit tip"]] = "tile", [TTOL.L["Stretch to fit tip"]] = "stretch" }, enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end },
			{ type = "DropDown", var = "tipBackdropEdge", label = TTOL.L["Border Texture"], media = "border", enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end },
			
			{ type = "Slider", var = "backdropEdgeSize", label = TTOL.L["Backdrop Edge Size"], min = -20, max = 64, step = 0.5, enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end, y = 10 },
			{ type = "Slider", var = "backdropInsets", label = TTOL.L["Backdrop Insets"], min = -20, max = 20, step = 0.5, enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end },
			{ type = "Check", var = "pixelPerfectBackdrop", label = TTOL.L["Pixel Perfect Backdrop Edge Size and Insets"], tip = TTOL.L["Backdrop Edge Size and Insets corresponds to real pixels"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end },
			
			{ type = "Color", var = "tipColor", label = TTOL.L["Tip Background Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end, y = 10 },
			{ type = "Color", var = "tipBorderColor", label = TTOL.L["Tip Border Color"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end, x = 160, belongsTo = "tipColor" },
			{ type = "Check", var = "gradientTip", label = TTOL.L["Show Gradient Tooltips"], tip = TTOL.L["Display a small gradient area at the top of the tip to add a minor 3D effect to it. If you have an addon like Skinner, you may wish to disable this to avoid conflicts"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") end },
			{ type = "Color", var = "gradientColor", label = TTOL.L["Gradient Color"], tip = TTOL.L["Select the base color for the gradient"], enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("gradientTip") end, x = 160, belongsTo = "gradientTip" },
			{ type = "Slider", var = "gradientHeight", label = TTOL.L["Gradient Height"], min = 0, max = 64, step = 0.5, enabled = function(factory) return factory:GetConfigValue("enableBackdrop") and factory:GetConfigValue("gradientTip") end },
		}
	},
	-- Font
	{
		category = TTOL.L["Font"],
		enabled = { type = "Check", var = "modifyFonts", tip = TTOL.L["For "] .. PARENT_MOD_NAME .. TTOL.L[" to change the GameTooltip font templates, and thus all tooltips in the User Interface, you have to enable this option.\nNOTE: If you have an addon such as ClearFont, it might conflict with this option."] },
		options = {
			{ type = "DropDown", var = "fontFace", label = TTOL.L["Font Face"], media = "font", enabled = function(factory) return factory:GetConfigValue("modifyFonts") end },
			{ type = "DropDown", var = "fontFlags", label = TTOL.L["Font Flags"], list = DROPDOWN_FONTFLAGS, enabled = function(factory) return factory:GetConfigValue("modifyFonts") end },
			{ type = "Slider", var = "fontSize", label = TTOL.L["Font Size"], min = 6, max = 29, step = 1, enabled = function(factory) return factory:GetConfigValue("modifyFonts") end },
			
			{ type = "Slider", var = "fontSizeDeltaHeader", label = TTOL.L["Font Size Header Delta"], min = -10, max = 10, step = 1, enabled = function(factory) return factory:GetConfigValue("modifyFonts") end, y = 10 },
			{ type = "Slider", var = "fontSizeDeltaSmall", label = TTOL.L["Font Size Small Delta"], min = -10, max = 10, step = 1, enabled = function(factory) return factory:GetConfigValue("modifyFonts") end },
		}
	},
	-- Classify
	{
		category = TTOL.L["Classify"],
		options = {
			{ type = "Text", var = "classification_minus", label = TTOL.L["Minus"] },
			{ type = "Text", var = "classification_trivial", label = TTOL.L["Trivial"] },
			{ type = "Text", var = "classification_normal", label = TTOL.L["Normal"] },
			{ type = "Text", var = "classification_elite", label = TTOL.L["Elite"] },
			{ type = "Text", var = "classification_worldboss", label = TTOL.L["Boss"] },
			{ type = "Text", var = "classification_rare", label = TTOL.L["Rare"] },
			{ type = "Text", var = "classification_rareelite", label = TTOL.L["Rare Elite"] },
		}
	},
	-- Fading
	{
		category = TTOL.L["Fading"],
		options = {
			{ type = "Header", label = TTOL.L["Fading for Unit Tooltips"] },
			
			{ type = "Check", var = "overrideFade", label = TTOL.L["Enable Override Default GameTooltip Fade for Unit Tooltips"], tip = TTOL.L["Overrides the default fadeout function of the GameTooltip for units. If you are seeing problems regarding fadeout, please disable."] },
			
			{ type = "Slider", var = "preFadeTime", label = TTOL.L["Prefade Time"], min = 0, max = 5, step = 0.05, enabled = function(factory) return factory:GetConfigValue("overrideFade") end, y = 10 },
			{ type = "Slider", var = "fadeTime", label = TTOL.L["Fadeout Time"], min = 0, max = 5, step = 0.05, enabled = function(factory) return factory:GetConfigValue("overrideFade") end },
			
			{ type = "Header", label = TTOL.L["Others"] },
			
			{ type = "Check", var = "hideWorldTips", label = TTOL.L["Instantly Hide World Frame Tips"], tip = TTOL.L["This option will make most tips which appear from objects in the world disappear instantly when you take the mouse off the object. Examples such as mailboxes, herbs or chests.\nNOTE: Does not work for all world objects."] },
		}
	},
	-- Bars
	{
		category = TTOL.L["Bars"],
		enabled = { type = "Check", var = "enableBars", tip = TTOL.L["Enable bars for unit tooltips"] },
		options = {
			{ type = "Header", label = TTOL.L["Unit Tip Bars: Health Bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			
			{ type = "Check", var = "healthBar", label = TTOL.L["Show Health Bar"], tip = TTOL.L["Will show a health bar of the unit."] .. (LibFroznFunctions.hasWoWFlavor.unitCanBeSecretValue and ".\nNOTE: Fallback to the default health bar, if the unit is a secret value." or ""), enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			{ type = "DropDown", var = "healthBarText", label = TTOL.L["Health Bar Text"], list = DROPDOWN_BARTEXTFORMAT, enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("healthBar") end },
			{ type = "Color", var = "healthBarColor", label = TTOL.L["Health Bar Color"], tip = TTOL.L["The color of the health bar. Has no effect for players with the class colored health bar option enabled"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("healthBar") end },
			{ type = "Check", var = "healthBarClassColor", label = TTOL.L["Class Colored Health Bar"], tip = TTOL.L["This options colors the health bar in the same color as the player class"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("healthBar") end, y = 2, x = 130, belongsTo = "healthBarColor" },
			{ type = "Check", var = "enableHealthBarColorLowHP", label = TTOL.L["Enable Health Bar\nColor for Low HP"], tip = TTOL.L["Check this to enable the health bar color for low HP"] .. (LibFroznFunctions.hasWoWFlavor.unitCanBeSecretValue and ".\nNOTE: Fallback to the default health bar, if the unit is a secret value and showing a health bar is enabled." or ""), enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("healthBar") end },
			{ type = "Color", var = "healthBarColorLowHP", label = TTOL.L["Health Bar Color for Low HP"], tip = TTOL.L["The color of the health bar for low HP."], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("healthBar") and factory:GetConfigValue("enableHealthBarColorLowHP") end, x = 130, belongsTo = "enableHealthBarColorLowHP" },
			{ type = "Check", var = "hideDefaultBar", label = TTOL.L["Hide the Default Health Bar"], tip = TTOL.L["Check this to hide the default health bar"] .. (LibFroznFunctions.hasWoWFlavor.unitCanBeSecretValue and ".\nNOTE: Fallback to the default health bar, if the unit is a secret value and showing a health bar is enabled." or ""), enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			
			{ type = "Header", label = TTOL.L["Unit Tip Bars: Mana Bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			
			{ type = "Check", var = "manaBar", label = TTOL.L["Show Mana Bar"], tip = TTOL.L["If the unit has mana, a mana bar will be shown."], enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			{ type = "DropDown", var = "manaBarText", label = TTOL.L["Mana Bar Text"], list = DROPDOWN_BARTEXTFORMAT, enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("manaBar") end },
			{ type = "Color", var = "manaBarColor", label = TTOL.L["Mana Bar Color"], tip = TTOL.L["The color of the mana bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("manaBar") end },
			
			{ type = "Header", label = TTOL.L["Unit Tip Bars: Bar for other Power Types"], enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			
			{ type = "Check", var = "powerBar", label = TTOL.L["Show Bar for other Power Types\n(e.g. Energy, Rage, Runic Power or Focus)"], tip = TTOL.L["If the unit uses other power types than mana (e.g. energy, rage, runic power or focus), a bar for that will be shown."], enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			{ type = "DropDown", var = "powerBarText", label = TTOL.L["Power Bar Text"], list = DROPDOWN_BARTEXTFORMAT, enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("powerBar") end },
			
			{ type = "Header", label = TTOL.L["Unit Tip Bars: Cast Bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			
			{ type = "Check", var = "castBar", label = TTOL.L["Show Cast Bar"], tip = TTOL.L["Will show a cast bar of the unit."], enabled = function(factory) return factory:GetConfigValue("enableBars") end },
			{ type = "Check", var = "castBarAlwaysShow", label = TTOL.L["Always Show Cast Bar"], tip = TTOL.L["Check this to always show the cast bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("castBar") end, x = 130, belongsTo = "castBar" },
			{ type = "Color", var = "castBarCastingColor", label = TTOL.L["Cast Bar Casting Color"], tip = TTOL.L["The casting color of the cast bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("castBar") end, y = 10 },
			{ type = "Color", var = "castBarChannelingColor", label = TTOL.L["Cast Bar Channeling Color"], tip = TTOL.L["The channeling color of the cast bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("castBar") end },
			{ type = "Color", var = "castBarChargingColor", label = TTOL.L["Cast Bar Charging Color"], tip = TTOL.L["The charging color of the cast bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("castBar") end },
			{ type = "Color", var = "castBarCompleteColor", label = TTOL.L["Cast Bar Complete Color"], tip = TTOL.L["The complete color of the cast bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("castBar") end },
			{ type = "Color", var = "castBarFailColor", label = TTOL.L["Cast Bar Fail Color"], tip = TTOL.L["The fail color of the cast bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("castBar") end },
			{ type = "Color", var = "castBarSparkColor", label = TTOL.L["Cast Bar Spark Color"], tip = TTOL.L["The spark color of the cast bar"], enabled = function(factory) return factory:GetConfigValue("enableBars") and factory:GetConfigValue("castBar") end },

			{ type = "Header", var = "unitTipBarsOthersHeader", label = TTOL.L["Unit Tip Bars: Others"], enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar") or factory:GetConfigValue("castBar")) end },

			{ type = "Check", var = "barsCondenseValues", label = TTOL.L["Show Condensed Bar Values"], tip = TTOL.L["You can enable this option to condense values shown on the bars. It does this by showing 57254 as 57.3k as an example"], enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar")) end },

			{ type = "DropDown", var = "barFontFace", label = TTOL.L["Font Face"], media = "font", enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar") or factory:GetConfigValue("castBar")) end, y = 10 },
			{ type = "DropDown", var = "barFontFlags", label = TTOL.L["Font Flags"], list = DROPDOWN_FONTFLAGS, enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar") or factory:GetConfigValue("castBar")) end },
			{ type = "Slider", var = "barFontSize", label = TTOL.L["Font Size"], min = 6, max = 29, step = 1, enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar") or factory:GetConfigValue("castBar")) end },

			{ type = "DropDown", var = "barTexture", label = TTOL.L["Bar Texture"], media = "statusbar", enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar") or factory:GetConfigValue("castBar")) end, y = 10 },
			{ type = "Slider", var = "barHeight", label = TTOL.L["Bar Height"], min = 1, max = 50, step = 1, enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar") or factory:GetConfigValue("castBar")) end },

			{ type = "Check", var = "barEnableTipMinimumWidth", label = TTOL.L["Enable Minimum Width for Tooltip If Showing Bars"], tip = TTOL.L["Check this to enable a minimum width for the tooltip if showing bars, so that numbers are not cut off."], enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar") or factory:GetConfigValue("castBar")) end, y = 10 },
			{ type = "Slider", var = "barTipMinimumWidth", label = TTOL.L["Minimum Width for Tooltip"], min = 10, max = 500, step = 5, enabled = function(factory) return factory:GetConfigValue("enableBars") and (factory:GetConfigValue("healthBar") or factory:GetConfigValue("manaBar") or factory:GetConfigValue("powerBar") or factory:GetConfigValue("castBar")) and factory:GetConfigValue("barEnableTipMinimumWidth") end },
		}
	},
	-- Auras
	{
		category = TTOL.L["Auras"],
		enabled = { type = "Check", var = "enableAuras", tip = TTOL.L["Enable auras for unit tooltips"] },
		options = ttOptionsAuras
	},
	-- Icons
	{
		category = TTOL.L["Icons"],
		enabled = { type = "Check", var = "enableIcons", tip = TTOL.L["Turns on or off all additional icons next to the tooltip"] },
		options = ttOptionsIcons
	},
	-- Anchors
	{
		category = TTOL.L["Anchors"],
		enabled = { type = "Check", var = "enableAnchor", tip = TTOL.L["Turns on or off all modifications of the anchor"] },
		options = ttOptionsAnchors
	},
	-- Hiding
	{
		category = TTOL.L["Hiding"],
		options = ttOptionsHiding
	},
	-- Hyperlink
	{
		category = TTOL.L["Hyperlink"],
		enabled = { type = "Check", var = "enableChatHoverTips", label = TTOL.L["Enable (Guild & Community) ChatFrame Hover Hyperlinks"], tip = TTOL.L["When hovering the mouse over a link in the (Guild & Community) Chatframe, show the tooltip without having to click on it"] }
	},
};

-- TipTacTalents Support
local TipTacTalents = _G[PARENT_MOD_NAME .. "Talents"];

if (TipTacTalents) then
	local tttOptions = {
		{ type = "Header", label = TTOL.L["Talents"], enabled = function(factory) return factory:GetConfigValue("t_enable") end }
	};
	
	option = { type = "Check", var = "t_showTalents", label = TTOL.L["Show Talents"], tip = TTOL.L["This option makes the tip show the talent specialization of other players"], enabled = function(factory) return factory:GetConfigValue("t_enable") end };
	if (not LibFroznFunctions.hasWoWFlavor.talentsAvailableForInspectedUnit) then
		option.tip = option.tip .. TTOL.L[".\nNOTE: Inspecting other players' talents isn't available in Classic Era. Only own talents (available at level 10) will be shown."];
	end
	tinsert(tttOptions, option);
	
	if (LibFroznFunctions.hasWoWFlavor.roleIconAvailable) then
		tinsert(tttOptions, { type = "Check", var = "t_showRoleIcon", label = TTOL.L["Show Role Icon"], tip = TTOL.L["This option makes the tip show the role icon (tank, damager, healer)"], enabled = function(factory) return factory:GetConfigValue("t_enable") and factory:GetConfigValue("t_showTalents") end });
	end
	if (LibFroznFunctions.hasWoWFlavor.talentIconAvailable) then
		tinsert(tttOptions, { type = "Check", var = "t_showTalentIcon", label = TTOL.L["Show Talent Icon"], tip = TTOL.L["This option makes the tip show the talent icon"], enabled = function(factory) return factory:GetConfigValue("t_enable") and factory:GetConfigValue("t_showTalents") end });
	end
	
	tinsert(tttOptions, { type = "Check", var = "t_showTalentText", label = TTOL.L["Show Talent Text"], tip = TTOL.L["This option makes the tip show the talent text"], enabled = function(factory) return factory:GetConfigValue("t_enable") and factory:GetConfigValue("t_showTalents") end, y = 10 });
	tinsert(tttOptions, { type = "Check", var = "t_colorTalentTextByClass", label = TTOL.L["Color Talent Text by Class Color"], tip = TTOL.L["With this option on, talent text is colored by their class color"], enabled = function(factory) return factory:GetConfigValue("t_enable") and factory:GetConfigValue("t_showTalents") and factory:GetConfigValue("t_showTalentText") end });
	
	if (LibFroznFunctions.hasWoWFlavor.numTalentTrees > 0) then
		if (LibFroznFunctions.hasWoWFlavor.numTalentTrees == 2) then
			tinsert(tttOptions, { type = "DropDown", var = "t_talentFormat", label = TTOL.L["Talent Text Format"], list = { [TTOL.L["Elemental (31/30)"]] = 1, [TTOL.L["Elemental"]] = 2, ["31/30"] = 3,}, enabled = function(factory) return factory:GetConfigValue("t_enable") and factory:GetConfigValue("t_showTalents") and factory:GetConfigValue("t_showTalentText") end }); -- not supported with MoP changes
		else
			tinsert(tttOptions, { type = "DropDown", var = "t_talentFormat", label = TTOL.L["Talent Text Format"], list = { [TTOL.L["Elemental (57/14/0)"]] = 1, [TTOL.L["Elemental"]] = 2, ["57/14/0"] = 3,}, enabled = function(factory) return factory:GetConfigValue("t_enable") and factory:GetConfigValue("t_showTalents") and factory:GetConfigValue("t_showTalentText") end }); -- not supported with MoP changes
		end
	end
	
	tinsert(tttOptions, { type = "Header", label = TTOL.L["Average Item Level"], enabled = function(factory) return factory:GetConfigValue("t_enable") end });
	
	tinsert(tttOptions, { type = "Check", var = "t_showAverageItemLevel", label = TTOL.L["Show Average Item Level (AIL)"], tip = TTOL.L["This option makes the tip show the average item level (AIL) of other players"], enabled = function(factory) return factory:GetConfigValue("t_enable") end });
	
	tinsert(tttOptions, { type = "Check", var = "t_showGearScore", label = TTOL.L["Show GearScore"], tip = TTOL.L["This option makes the tip show the GearScore of other players"], enabled = function(factory) return factory:GetConfigValue("t_enable") end, y = 10 });
	tinsert(tttOptions, { type = "DropDown", var = "t_gearScoreAlgorithm", label = TTOL.L["GearScore Algorithm"], list = { ["TacoTip"] = { value = LFF_GEAR_SCORE_ALGORITHM.TacoTip, tip = TTOL.L["The de-facto standard algorithm from addon TacoTip"] }, ["TipTac"] = { value = LFF_GEAR_SCORE_ALGORITHM.TipTac, tip = PARENT_MOD_NAME .. TTOL.L["'s own implementation to simply calculate the GearScore is used here. This is the sum of all item levels weighted by performance per item level above/below base level of first tier set of current expansion, inventory type and item quality. Inventory slots for shirt, tabard and ranged are excluded."] },}, tip = TTOL.L["Switch between different GearScore implementations"], enabled = function(factory) return factory:GetConfigValue("t_enable") and factory:GetConfigValue("t_showGearScore") end });
	
	tinsert(tttOptions, { type = "Check", var = "t_colorAILAndGSTextByQuality", label = TTOL.L["Color Average Item Level and GearScore Text\nby Quality Color"], tip = TTOL.L["With this option on, average item level and GearScore text is colored by the quality"], enabled = function(factory) return factory:GetConfigValue("t_enable") and (factory:GetConfigValue("t_showAverageItemLevel") or factory:GetConfigValue("t_showGearScore")) end, y = 10 });
	
	tinsert(tttOptions, { type = "Header", label = TTOL.L["Others"] });
		
	tinsert(tttOptions, { type = "Check", var = "t_talentOnlyInParty", label = TTOL.L["Only show Talents and Average Item Level\nfor Party and Raid Members"], tip = TTOL.L["When you enable this, only talents and average item level of players in your party or raid will be requested and shown."], enabled = function(factory) return factory:GetConfigValue("t_enable") and (factory:GetConfigValue("t_showTalents") or factory:GetConfigValue("t_showAverageItemLevel") or factory:GetConfigValue("t_showGearScore")) end });
	tinsert(tttOptions, { type = "Check", var = "t_talentDontShowOutOfRange", label = TTOL.L["Don't show Talents and Average Item Level\nfor players out of range"], tip = TTOL.L["When you enable this, talents and average item level of players who are out of range won't be shown, suppressing the \"out of range\" message."], enabled = function(factory) return factory:GetConfigValue("t_enable") and (factory:GetConfigValue("t_showTalents") or factory:GetConfigValue("t_showAverageItemLevel") or factory:GetConfigValue("t_showGearScore")) end, y = 10 });
	
	tinsert(options, {
		category = TTOL.L["Talents/AIL"],
		enabled = { type = "Check", var = "t_enable", tip = TTOL.L["Turns on or off all features of the TipTacTalents addon"] },
		options = tttOptions
	});
end

-- TipTacItemRef Support -- Az: this category page is full -- Frozn45: added scroll frame to config options. the scroll bar appears automatically, if content doesn't fit completely on the page.
local TipTacItemRef = _G[PARENT_MOD_NAME .. "ItemRef"];

if (TipTacItemRef) then
	local ttifOptions = {
		{ type = "Color", var = "if_infoColor", label = TTOL.L["Information Color"], tip = TTOL.L["The color of the various tooltip lines added by these options"], enabled = function(factory) return factory:GetConfigValue("if_enable") end },

		{ type = "Check", var = "if_itemQualityBorder", label = TTOL.L["Show Item Tips with Quality Colored Border"], tip = TTOL.L["When enabled and the tip is showing an item, the tip border will have the color of the item's quality"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 },
		{ type = "Check", var = "if_showItemLevel", label = TTOL.L["Show Item Level"], tip = TTOL.L["For item tooltips, show their itemLevel (Combines with itemID).\nNOTE: This will remove the default itemLevel text shown in tooltips"], enabled = function(factory) return factory:GetConfigValue("if_enable") end },
		{ type = "Check", var = "if_showItemId", label = TTOL.L["Show Item ID"], tip = TTOL.L["For item tooltips, show their itemID (Combines with itemLevel)"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, x = 160, belongsTo = "if_showItemLevel" }
	};
	
	if (LibFroznFunctions.hasWoWFlavor.relatedExpansionForItemAvailable) then
		tinsert(ttifOptions, { type = "Check", var = "if_showExpansionIcon", label = TTOL.L["Show Expansion Icon"], tip = TTOL.L["For item tooltips, show their expansion icon"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
		tinsert(ttifOptions, { type = "Check", var = "if_showExpansionName", label = TTOL.L["Show Expansion Name"], tip = TTOL.L["For item tooltips, show their expansion name"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, x = 160, belongsTo = "if_showExpansionIcon" });
	end
	
	tinsert(ttifOptions, { type = "Check", var = "if_showItemEnchantId", label = TTOL.L["Show Item Enchant ID"], tip = TTOL.L["For item tooltips, show their enchantID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_showItemEnchantInfo", label = TTOL.L["Show Item Enchant Description"], tip = TTOL.L["For item tooltips, show the enchant description"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_showKeystoneRewardLevel", label = TTOL.L["Show Keystone (Weekly) Reward Level"], tip = TTOL.L["For keystone tooltips, show their rewardLevel and weeklyRewardLevel"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showKeystoneTimeLimit", label = TTOL.L["Show Keystone Time Limit"], tip = TTOL.L["For keystone tooltips, show the instance timeLimit"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_showKeystoneAffixInfo", label = TTOL.L["Show Keystone Affix Descriptions"], tip = TTOL.L["For keystone tooltips, show the affix descriptions"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_modifyKeystoneTips", label = TTOL.L["Modify Keystone Tooltips"], tip = TTOL.L["Changes the keystone tooltips to show a bit more information\nWarning: Might conflict with other keystone addons"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_spellColoredBorder", label = TTOL.L["Show Spell Tips with Colored Border"], tip = TTOL.L["When enabled and the tip is showing a spell, the tip border will have the standard spell color"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showSpellIdAndRank", label = TTOL.L["Show Spell ID & Rank/Subtext"], tip = TTOL.L["For spell tooltips, show their spellID and spellRank/subtext"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_auraSpellColoredBorder", label = TTOL.L["Show Aura Tips with Colored Border"], tip = TTOL.L["When enabled and the tip is showing a buff or debuff, the tip border will have the standard spell color"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_showAuraSpellIdAndRank", label = TTOL.L["Show Aura Spell ID & Rank/Subtext"], tip = TTOL.L["For buff and debuff tooltips, show their spellID and spellRank/subtext"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_showMawPowerId", label = TTOL.L["Show Maw Power ID"], tip = TTOL.L["For spell and aura tooltips, show their mawPowerID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_showAuraCaster", label = TTOL.L["Show Aura Tooltip Caster"], tip = TTOL.L["When showing buff and debuff tooltips, it will add an extra line, showing who cast the specific aura"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_colorAuraCasterByReaction", label = TTOL.L["Color Aura Tooltip Caster by Reaction"], tip = TTOL.L["Aura tooltip caster color will have the same color as the reaction\nNOTE: This option is overridden by class colored aura tooltip caster for players"], enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showAuraCaster") end });
	tinsert(ttifOptions, { type = "Check", var = "if_colorAuraCasterByClass", label = TTOL.L["Color Aura Tooltip Caster for Player by Class Color"], tip = TTOL.L["With this option on, color aura tooltip caster for players are colored by their class color\nNOTE: This option overrides reaction colored aura tooltip caster for players"], enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showAuraCaster") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_showNpcId", label = TTOL.L["Show NPC ID"], tip = TTOL.L["For npc or battle pet tooltips, show their npcID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showMountId", label = TTOL.L["Show Mount ID"], tip = TTOL.L["For item, spell and aura tooltips, show their mountID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	if (LibFroznFunctions:IsAddOnEnabled("Blizzard_GlyphUI")) then
		tinsert(ttifOptions, { type = "Check", var = "if_showGlyphId", label = TTOL.L["Show Glyph ID"], tip = TTOL.L["For glyph tooltips, show their glyphID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	end
	
	tinsert(ttifOptions, { type = "Check", var = "if_questDifficultyBorder", label = TTOL.L["Show Quest Tips with Difficulty Colored Border"], tip = TTOL.L["When enabled and the tip is showing a quest, the tip border will have the color of the quest's difficulty"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showQuestLevel", label = TTOL.L["Show Quest Level"], tip = TTOL.L["For quest tooltips, show their questLevel (Combines with questID)"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_showQuestId", label = TTOL.L["Show Quest ID"], tip = TTOL.L["For quest tooltips, show their questID (Combines with questLevel)"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, x = 160, belongsTo = "if_showQuestLevel" });
	
	tinsert(ttifOptions, { type = "Check", var = "if_currencyQualityBorder", label = TTOL.L["Show Currency Tips with Quality Colored Border"], tip = TTOL.L["When enabled and the tip is showing a currency, the tip border will have the color of the currency's quality"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showCurrencyId", label = TTOL.L["Show Currency ID"], tip = TTOL.L["Currency items will now show their ID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_achievmentColoredBorder", label = TTOL.L["Show Achievement Tips with Colored Border"], tip = TTOL.L["When enabled and the tip is showing an achievement, the tip border will have the the standard achievement color"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showAchievementIdAndCategoryId", label = TTOL.L["Show Achievement ID & Category"], tip = TTOL.L["On achievement tooltips, the achievement ID as well as the category will be shown"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_modifyAchievementTips", label = TTOL.L["Modify Achievement Tooltips"], tip = TTOL.L["Changes the achievement tooltips to show a bit more information\nWarning: Might conflict with other achievement addons"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_battlePetQualityBorder", label = TTOL.L["Show Battle Pet Tips with Quality Colored Border"], tip = TTOL.L["When enabled and the tip is showing a battle pet, the tip border will have the color of the battle pet's quality"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showBattlePetLevel", label = TTOL.L["Show Battle Pet Level"], tip = TTOL.L["For battle bet tooltips, show their petLevel (Combines with npcID)"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_battlePetAbilityColoredBorder", label = TTOL.L["Show Battle Pet Ability Tips with Colored Border"], tip = TTOL.L["When enabled and the tip is showing a battle pet ability, the tip border will have the the standard battle pet ability color"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showBattlePetAbilityId", label = TTOL.L["Show Battle Pet Ability ID"], tip = TTOL.L["For battle bet ability tooltips, show their abilityID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_transmogAppearanceItemQualityBorder", label = TTOL.L["Show Transmog Appearance Item Tips with Quality Colored Border"], tip = TTOL.L["When enabled and the tip is showing an transmog appearance item, the tip border will have the color of the transmog appearance item's quality"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showTransmogAppearanceItemId", label = TTOL.L["Show Transmog Appearance Item ID"], tip = TTOL.L["For transmog appearance item tooltips, show their itemID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_transmogIllusionColoredBorder", label = TTOL.L["Show Transmog Illusion Tips with Colored Border"], tip = TTOL.L["When enabled and the tip is showing a transmog illusion, the tip border will have the the standard transmog illusion color"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showTransmogIllusionId", label = TTOL.L["Show Transmog Illusion ID"], tip = TTOL.L["For transmog illusion tooltips, show their illusionID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_transmogSetQualityBorder", label = TTOL.L["Show Transmog Set Tips with Quality Colored Border"], tip = TTOL.L["When enabled and the tip is showing an transmog set, the tip border will have the color of the transmog set's quality"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showTransmogSetId", label = TTOL.L["Show Transmog Set ID"], tip = TTOL.L["For transmog set tooltips, show their setID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_conduitQualityBorder", label = TTOL.L["Show Conduit Tips with Quality Colored Border"], tip = TTOL.L["When enabled and the tip is showing a conduit, the tip border will have the color of the conduit's quality"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showConduitItemLevel", label = TTOL.L["Show Conduit Item Level"], tip = TTOL.L["For conduit tooltips, show their itemLevel (Combines with conduitID)"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_showConduitId", label = TTOL.L["Show Conduit ID"], tip = TTOL.L["For conduit tooltips, show their conduitID (Combines with conduit itemLevel)"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, x = 160, belongsTo = "if_showConduitItemLevel" });
	
	tinsert(ttifOptions, { type = "Check", var = "if_azeriteEssenceQualityBorder", label = TTOL.L["Show Azerite Essence Tips with Quality Colored Border"], tip = TTOL.L["When enabled and the tip is showing an azerite essence, the tip border will have the color of the azerite essence's quality"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showAzeriteEssenceId", label = TTOL.L["Show Azerite Essence ID"], tip = TTOL.L["For azerite essence tooltips, show their essenceID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_runeforgePowerColoredBorder", label = TTOL.L["Show Runeforge Power Tips with Colored Border"], tip = TTOL.L["When enabled and the tip is showing a runeforge power, the tip border will have the the standard runeforge power color"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showRuneforgePowerId", label = TTOL.L["Show Runeforge Power ID"], tip = TTOL.L["For runeforge power tooltips, show their runeforgePowerID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_flyoutColoredBorder", label = TTOL.L["Show Flyout Tips with Colored Border"], tip = TTOL.L["When enabled and the tip is showing a flyout, the tip border will have the the standard spell color"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showFlyoutId", label = TTOL.L["Show Flyout ID"], tip = TTOL.L["For flyout tooltips, show their flyoutID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_petActionColoredBorder", label = TTOL.L["Show Pet Action Tips with Colored Border"], tip = TTOL.L["When enabled and the tip is showing a pet action, the tip border will have the the standard spell color"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	tinsert(ttifOptions, { type = "Check", var = "if_showPetActionId", label = TTOL.L["Show Pet Action ID"], tip = TTOL.L["For flyout tooltips, show their petActionID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_showInstanceLockDifficulty", label = TTOL.L["Show Instance Lock Difficulty"], tip = TTOL.L["For instance lock tooltips, show their difficulty"], enabled = function(factory) return factory:GetConfigValue("if_enable") end, y = 10 });
	
	tinsert(ttifOptions, { type = "Header", label = TTOL.L["Icon"], tip = "Settings about tooltip icon", enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	
	tinsert(ttifOptions, { type = "Check", var = "if_showIcon", label = TTOL.L["Show Icon Texture and Stack Count (when available)"], tip = TTOL.L["Shows an icon next to the tooltip. For items, the stack count will also be shown"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_smartIcons", label = TTOL.L["Smart Icon Appearance"], tip = TTOL.L["When enabled, TipTacItemRef will determine if an icon is needed, based on where the tip is shown. It will not be shown on actionbars or bag slots for example, as they already show an icon"], enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") end });
	tinsert(ttifOptions, { type = "Check", var = "if_smartIconsShowStackCount", label = TTOL.L["Always Show Icon If Stack Count Is Available"], tip = TTOL.L["When eabled, the icon will always be shown if a stack count is available."], enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") and factory:GetConfigValue("if_smartIcons") end });
	tinsert(ttifOptions, { type = "DropDown", var = "if_stackCountToTooltip", label = TTOL.L["Show Stack Count in\nTooltip"], list = { [TTOL.L["|cffffa0a0Do not show"]] = "none", [TTOL.L["Always"]] = "always", [TTOL.L["Only if icon is not shown"]] = "noicon" }, enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_showIconId", label = TTOL.L["Show Icon ID"], tip = TTOL.L["For tooltips with icon, show their iconID"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	tinsert(ttifOptions, { type = "Check", var = "if_borderlessIcons", label = TTOL.L["Borderless Icons"], tip = TTOL.L["Turn off the border on icons"], enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") end });
	tinsert(ttifOptions, { type = "Slider", var = "if_iconSize", label = TTOL.L["Icon Size"], min = 16, max = 128, step = 1, enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") end });
	tinsert(ttifOptions, { type = "DropDown", var = "if_iconAnchor", label = TTOL.L["Icon Anchor"], tip = TTOL.L["The anchor of the icon"], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") end });
	tinsert(ttifOptions, { type = "DropDown", var = "if_iconTooltipAnchor", label = TTOL.L["Icon Tooltip Anchor"], tip = TTOL.L["The anchor of the tooltip that the icon should anchor to."], list = DROPDOWN_ANCHORPOS, enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") end });
	tinsert(ttifOptions, { type = "Slider", var = "if_iconOffsetX", label = TTOL.L["Icon X Offset"], min = -200, max = 200, step = 0.5, enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") end });
	tinsert(ttifOptions, { type = "Slider", var = "if_iconOffsetY", label = TTOL.L["Icon Y Offset"], min = -200, max = 200, step = 0.5, enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") end });
	
	if (LibFroznFunctions.hasWoWFlavor.ShoppingTooltipHasCompareHeader) then
		tinsert(ttifOptions, { type = "Header", label = TTOL.L["Consider Shopping Tooltip Compare Header"], tip = TTOL.L["Settings about shopping tooltip compare header"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
		
		tinsert(ttifOptions, { type = "DropDown", var = "if_modifyShoppingTooltipCH", label = TTOL.L["Modify Compare Header"], list = { [TTOL.L["|cffffa0a0Do nothing"]] = "doNothing", [TTOL.L["Always hide Compare Header"]] = "alwaysHideCH", [TTOL.L["Hide if icon is shown"]] = { value = "hideCHIfIcon", disabled = function(factory) return not factory:GetConfigValue("if_showIcon") end } }, enabled = function(factory) return factory:GetConfigValue("if_enable") end });
		tinsert(ttifOptions, { type = "Check", var = "if_modifyIconOffsetForCH", label = TTOL.L["Modify Icon X/Y Offset"], tip = TTOL.L["Modify the X/Y offset of the icon to prevent overlapping with the shopping tooltip compare header"], enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") end });
		tinsert(ttifOptions, { type = "Slider", var = "if_iconOffsetX_CH", label = TTOL.L["Icon X Offset"], min = -200, max = 200, step = 0.5, enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") and factory:GetConfigValue("if_modifyIconOffsetForCH") end });
		tinsert(ttifOptions, { type = "Check", var = "if_iconOffsetX_CH_addCHWidth", label = TTOL.L["Add Width of Compare Header"], tip = TTOL.L["Dynamically add the width of the shopping tooltip compare header"], enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") and factory:GetConfigValue("if_modifyIconOffsetForCH") end });
		tinsert(ttifOptions, { type = "Slider", var = "if_iconOffsetY_CH", label = TTOL.L["Icon Y Offset"], min = -200, max = 200, step = 0.5, enabled = function(factory) return factory:GetConfigValue("if_enable") and factory:GetConfigValue("if_showIcon") and factory:GetConfigValue("if_modifyIconOffsetForCH") end });
	end
	
	if (LibFroznFunctions.hasWoWFlavor.clickForSettingsTextInCurrencyTip) then
		tinsert(ttifOptions, { type = "Header", label = TTOL.L["Strip default text from tooltip"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
		
		tinsert(ttifOptions, { type = "Check", var = "if_hideClickForSettingsTextInCurrencyTip", label = TTOL.L["Hide \"Click for Settings\" Text From Currency Tip"], tip = TTOL.L["Strips the \"click for settings\" text from the currency tooltip"], enabled = function(factory) return factory:GetConfigValue("if_enable") end });
	end
	
	tinsert(options, {
		category = TTOL.L["ItemRef"],
		enabled = { type = "Check", var = "if_enable", tip = TTOL.L["Turns on or off all features of the TipTacItemRef addon"] },
		options = ttifOptions
	});
end

-- Layouts
tinsert(options, {
	category = TTOL.L["Layouts"],
	btnResetDisabled = true,
	options = {
		{ type = "Header", label = TTOL.L["Available Profiles"] },
		
		{ type = "TextOnly", var = "func_currentProfile", get = function() return TTOL.L["Current Profile: "] .. TTO_COLOR.text.currentProfile:WrapTextInColorCode(configDb:GetCurrentProfile()); end, set = function() end },
		
		{ type = "DropDown", label = TTOL.L["Switch to Profile"], init = TipTacLayouts.SwitchProfile_Init, enabled = function(factory) return #LibFroznFunctions:GetProfilesFromDbFromLibAceDB(configDb, true) >= 1 end },
		
		{ type = "Header", label = TTOL.L["Change Current Profile"] },
		
		{ type = "DropDown", label = TTOL.L["Copy Settings from\nother Profile"], init = TipTacLayouts.CopyProfile_Init, enabled = function(factory) return #LibFroznFunctions:GetProfilesFromDbFromLibAceDB(configDb, true) >= 1 end },
		
		{ type = "DropDown", label = TTOL.L["Load Predefined\nLayout Template"], init = TipTacLayouts.LoadLayout_Init },
--		{ type = "Text", label = TTOL.L["Save Layout"], func = nil },
--		{ type = "DropDown", label = TTOL.L["Delete Layout"], init = TipTacLayouts.DeleteLayout_Init },
		
		{ type = "Button", var = "func_ExportSettings", label = TTOL.L["Export Settings"], width = 140, click = TipTacLayouts.ExportSettings_SelectValue, y = 10 },
		{ type = "Button", label = TTOL.L["Import Settings"], width = 140, click = TipTacLayouts.ImportSettings_SelectValue, x = 163, belongsTo = "func_ExportSettings" },
		
		{ type = "Button", label = TTOL.L["Reset Current Profile to Default Settings"], width = 303, click = TipTacLayouts.ResetProfile_SelectValue, y = 10 },
		
		{ type = "Header", label = TTOL.L["Manage Profiles"] },
		
		{ type = "Text", var = "func_createNewProfile", get = function() return ""; end, set = TipTacLayouts.CreateProfile_SelectValue, label = TTOL.L["Create New Profile\nwith Default Settings"] },
		{ type = "DropDown", label = TTOL.L["Delete Profile"], init = TipTacLayouts.DeleteProfile_Init, tip = TTOL.L["The \"Default\" profile can't be deleted."], enabled = function(factory) return #LibFroznFunctions:GetProfilesFromDbFromLibAceDB(configDb, true, true) >= 1 end },
	}
});

--------------------------------------------------------------------------------------------------------
--                                          Initialize Frame                                          --
--------------------------------------------------------------------------------------------------------

tinsert(UISpecialFrames, f:GetName()); -- hopefully no taint

f.options = options;

f:SetSize(360 + TT_OPTIONS_CATEGORY_LIST_WIDTH,398);
f:SetBackdrop({ bgFile = "Interface\\ChatFrame\\ChatFrameBackground", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = 1, tileSize = 16, edgeSize = 16, insets = { left = 3, right = 3, top = 3, bottom = 3 } });
f:SetBackdropColor(0.1,0.22,0.35,1);
f:SetBackdropBorderColor(0.1,0.1,0.1,1);
f:EnableMouse(true);
f:SetMovable(true);
f:SetFrameStrata("DIALOG");
f:SetToplevel(true);
f:SetClampedToScreen(true);
f:SetScript("OnShow", function(self)
	f.searchBox:SetText("");
	f.searchBox:ClearFocus();
	
	self:BuildCategoryList();
	self:BuildCategoryPage();
end);
f:Hide();

f.outline = CreateFrame("Frame",nil,f,BackdropTemplateMixin and "BackdropTemplate");	-- 9.0.1: Using BackdropTemplate
f.outline:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = 1, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } });
f.outline:SetBackdropColor(0.1,0.1,0.2,1);
f.outline:SetBackdropBorderColor(0.8,0.8,0.9,0.4);
f.outline:SetPoint("TOPLEFT",12,-12);
f.outline:SetPoint("BOTTOMLEFT",12,12);
f.outline:SetWidth(TT_OPTIONS_CATEGORY_LIST_WIDTH);

f:SetScript("OnMouseDown",f.StartMoving);
f:SetScript("OnMouseUp",function(self) self:StopMovingOrSizing(); cfg.optionsLeft = self:GetLeft(); cfg.optionsBottom = self:GetBottom(); end);

if (cfg.optionsLeft) and (cfg.optionsBottom) then
	f:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",cfg.optionsLeft,cfg.optionsBottom);
else
	f:SetPoint("CENTER");
end

f.header = f:CreateFontString(nil,"ARTWORK","GameFontHighlight");
f.header:SetFont(GameFontNormal:GetFont(),22,"THICKOUTLINE");
f.header:SetPoint("TOPLEFT",f.outline,"TOPRIGHT",9,-4);
f.header:SetText(CreateTextureMarkup("Interface\\AddOns\\" .. PARENT_MOD_NAME .. "\\media\\tiptac_logo", 256, 256, nil, nil, 0, 1, 0, 1) .. " " .. PARENT_MOD_NAME..TTOL.L[" Options"]);

f.vers = f:CreateFontString(nil,"ARTWORK","GameFontNormalSmall");
f.vers:SetPoint("TOPRIGHT",-15,-15);
local versionTipTac = C_AddOns.GetAddOnMetadata(PARENT_MOD_NAME, "Version");
local versionWoW, build = GetBuildInfo();
f.vers:SetText(PARENT_MOD_NAME .. ": " .. versionTipTac .. TTOL.L["\nWoW: "] .. versionWoW);
f.vers:SetTextColor(1,1,0.5);

local function SearchBox_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
	GameTooltip:AddLine(TTOL.L["Search all Categories"], 1, 1, 1);
	GameTooltip:AddLine(TTOL.L["Label and tooltip of options will be searched"], nil, nil, nil, 1);
	GameTooltip:Show();
end

local function SearchBox_OnLeave(self)
	GameTooltip:Hide();
end

local function SearchBox_OnTextChanged(self)
	f:BuildCategoryPage();
end

f.searchBox = CreateFrame("EditBox", nil, f, "SearchBoxTemplate");
f.searchBox:SetSize(160, 20);
f.searchBox:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -42);
f.searchBox:SetAutoFocus(false);
f.searchBox.Instructions:SetText(TTOL.L["Search all Categories"]);
f.searchBox:SetScript("OnEnter", SearchBox_OnEnter);
f.searchBox:SetScript("OnLeave", SearchBox_OnLeave);
f.searchBox:HookScript("OnTextChanged", function(self, userInput)
	if (userInput) then
		SearchBox_OnTextChanged(self);
	end
end);
f.searchBox.clearButton:HookScript("OnClick", function(self)
	SearchBox_OnTextChanged(self:GetParent());
end);
f.searchBox:HookScript("OnEscapePressed", function(self)
	self:SetText("");
	self:ClearFocus();
	
	f:BuildCategoryPage();
end);

local function Anchor_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
	GameTooltip:AddLine(TTOL.L["Anchor"], 1, 1, 1);
	GameTooltip:AddLine(TTOL.L["Click to toggle visibility of "] .. PARENT_MOD_NAME .. TTOL.L["'s anchor to set the position for default anchored tooltips."], nil, nil, nil, 1);
	GameTooltip:Show();
end

local function Anchor_OnLeave(self)
	GameTooltip:Hide();
end

f.btnAnchor = CreateFrame("Button",nil,f,"UIPanelButtonTemplate");
f.btnAnchor:SetSize(75,24);
f.btnAnchor:SetPoint("BOTTOMLEFT",f.outline,"BOTTOMRIGHT",9,1);
local TipTac = _G[PARENT_MOD_NAME];
f.btnAnchor:SetScript("OnClick",function() TipTac:SetShown(not TipTac:IsShown()) end);
f.btnAnchor:SetScript("OnEnter", Anchor_OnEnter);
f.btnAnchor:SetScript("OnLeave", Anchor_OnLeave);
f.btnAnchor:SetText(TTOL.L["Anchor"]);

local function Reset_OnClick(self)
	for index, option in ipairs(f.options[activePage].options or {}) do
		if (option.var) then
			cfg[option.var] = nil;	-- when cleared, they will read the default value from the metatable
		end
	end
	configDb:RegisterDefaults(configDb.defaults);
	TipTac:ApplyConfig();
	
	f:BuildCategoryList();
	f:BuildCategoryPage();
end

local function Reset_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
	GameTooltip:AddLine(TTOL.L["Defaults"], 1, 1, 1);
	GameTooltip:AddLine(TTOL.L["Reset options of current page to default settings."], nil, nil, nil, 1);
	GameTooltip:Show();
end

local function Reset_OnLeave(self)
	GameTooltip:Hide();
end

f.btnReset = CreateFrame("Button",nil,f,"UIPanelButtonTemplate");
f.btnReset:SetSize(75,24);
f.btnReset:SetPoint("LEFT",f.btnAnchor,"RIGHT",9,0);
f.btnReset:SetScript("OnClick",Reset_OnClick);
f.btnReset:SetScript("OnEnter", Reset_OnEnter);
f.btnReset:SetScript("OnLeave", Reset_OnLeave);
f.btnReset:SetText(TTOL.L["Defaults"]);

local function Misc_OnClick(self)
	ToggleDropDownMenu(1, nil, f.btnMisc.dropDownMenu, f.btnMisc, 0, 0);
end

local function Misc_SettingsDropDownOnClick(dropDownMenuButton, arg1, arg2)
	-- close dropdown
	CloseDropDownMenus();
end

local function Misc_ReportDropDownOnClick(dropDownMenuButton, arg1, arg2)
	-- build url
	local url;
	
	if (arg1 == "reportBug") then
		if (arg2 == "onGitHub") then
			url = LibFroznFunctions:ReplaceText("https://github.com/frozn/TipTac/issues/new?template=1_bug_report.yml&labels=1_bug&version-tiptac={versionTipTac}&version-wow={versionWoW}", {
				["{versionTipTac}"] = versionTipTac,
				["{versionWoW}"] = versionWoW
			});
		elseif (arg2 == "onCurseForge") then
			url = "https://www.curseforge.com/wow/addons/tiptac-reborn/comments";
		end
	elseif (arg1 == "requestFeature") then
		if (arg2 == "onGitHub") then
			url = "https://github.com/frozn/TipTac/issues/new?template=2_feature_request.yml&labels=1_enhancement";
		elseif (arg2 == "onCurseForge") then
			url = "https://www.curseforge.com/wow/addons/tiptac-reborn/comments";
		end
	end
	
	-- set icon
	local iconFile;
	
	if (arg2 == "onGitHub") then
		iconFile = "Interface\\AddOns\\" .. PARENT_MOD_NAME .. "\\media\\github";
	elseif (arg2 == "onCurseForge") then
		iconFile = "Interface\\AddOns\\" .. PARENT_MOD_NAME .. "\\media\\curseforge";
	end
	
	-- open popup with url
	if (url) then
		LibFroznFunctions:ShowPopupWithTextAndEditBox({
			prompt = TTOL.L["Open this link in your web browser:"],
			lockedText = url,
			iconFile = iconFile,
			acceptButtonText = TTOL.L["Close"],
			onShowHandler = function(self, data)
				-- fix icon position
				local alertIcon = (self.AlertIcon or _G[self:GetName() .. "AlertIcon"]);
				
				if (not alertIcon) then
					return;
				end
				
				alertIcon:ClearAllPoints();
				
				if (self.Resize) then -- GameDialogMixin:Resize() available since tww 11.2.0
					alertIcon:SetPoint("LEFT", 24, 7);
				else
					alertIcon:SetPoint("LEFT", 24, 5);
				end
			end
		});
	end
	
	-- close dropdown
	CloseDropDownMenus();
end

local function Misc_DropDownOnInitialize(dropDownMenu, level, menuList)
	local list = LibFroznFunctions:CreatePushArray();
	
	if (level == 1) then
		list:Push({
			iconText = { "Interface\\HelpFrame\\HelpIcon-Bug", 64, 64, nil, nil, 0.1875, 0.78125, 0.1875, 0.78125 },
			text = TTOL.L["Report bug"],
			menuList = "reportBug"
		});
		list:Push({
			iconText = { "Interface\\HelpFrame\\HelpIcon-Suggestion", 64, 64, nil, nil, 0.21875, 0.765625, 0.234375, 0.78125 },
			text = TTOL.L["Request feature"],
			menuList = "requestFeature"
		});
		list:Push({
			iconText = { "Interface\\AddOns\\" .. PARENT_MOD_NAME .. "\\media\\CommonIcons", 64, 64, nil, nil, 0.126465, 0.251465, 0.504883, 0.754883 },
			text = TTOL.L["Cancel"],
			func = Misc_SettingsDropDownOnClick,
			arg1 = "cancel"
		});
	elseif (menuList == "reportBug") then
		list:Push({
			iconText = { "Interface\\AddOns\\" .. PARENT_MOD_NAME .. "\\media\\github", 32, 32, nil, nil, 0, 1, 0, 1 },
			text = TTOL.L["on GitHub (preferred)"],
			func = Misc_ReportDropDownOnClick,
			arg1 = "reportBug",
			arg2 = "onGitHub"
		});
		list:Push({
			iconText = { "Interface\\AddOns\\" .. PARENT_MOD_NAME .. "\\media\\curseforge", 32, 32, nil, nil, 0, 1, 0, 1 },
			text = TTOL.L["on CurseForge"],
			func = Misc_ReportDropDownOnClick,
			arg1 = "reportBug",
			arg2 = "onCurseForge"
		});
	elseif (menuList == "requestFeature") then
		list:Push({
			iconText = { "Interface\\AddOns\\" .. PARENT_MOD_NAME .. "\\media\\github", 32, 32, nil, nil, 0, 1, 0, 1 },
			text = TTOL.L["on GitHub (preferred)"],
			func = Misc_ReportDropDownOnClick,
			arg1 = "requestFeature",
			arg2 = "onGitHub"
		});
		list:Push({
			iconText = { "Interface\\AddOns\\" .. PARENT_MOD_NAME .. "\\media\\curseforge", 32, 32, nil, nil, 0, 1, 0, 1 },
			text = TTOL.L["on CurseForge"],
			func = Misc_ReportDropDownOnClick,
			arg1 = "requestFeature",
			arg2 = "onCurseForge"
		});
	end
	
	if (list:GetCount() > 0) then
		for _, item in ipairs(list) do
			local info = UIDropDownMenu_CreateInfo();
			
			info.text = (item.iconText and (CreateTextureMarkup(unpack(item.iconText)) .. " ") or "") .. item.text;
			
			if (item.menuList) then
				info.hasArrow = true;
				info.menuList = item.menuList;
				info.keepShownOnClick = true;
			else
				info.func = item.func;
				info.arg1 = item.arg1;
				info.arg2 = item.arg2;
			end
			
			info.notCheckable = true;
			
			UIDropDownMenu_AddButton(info, level);
		end
	end
end

local function Misc_OnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
	GameTooltip:AddLine(TTOL.L["Misc"], 1, 1, 1);
	GameTooltip:AddLine(TTOL.L["Report bugs or request features."], nil, nil, nil, 1);
	GameTooltip:Show();
end

local function Misc_OnLeave(self)
	GameTooltip:Hide();
end

f.btnMisc = CreateFrame("Button",nil,f,"UIPanelButtonTemplate");
f.btnMisc:SetSize(75,24);
f.btnMisc:SetPoint("LEFT",f.btnReset,"RIGHT",9,0);
f.btnMisc:SetScript("OnClick", Misc_OnClick);
f.btnMisc:SetScript("OnEnter", Misc_OnEnter);
f.btnMisc:SetScript("OnLeave", Misc_OnLeave);
f.btnMisc:SetText(TTOL.L["Misc"]);

f.btnMisc.dropDownMenu = CreateFrame("Frame", nil, f.btnMisc, "UIDropDownMenuTemplate");
UIDropDownMenu_Initialize(f.btnMisc.dropDownMenu, Misc_DropDownOnInitialize, "MENU");

f.btnClose = CreateFrame("Button",nil,f,"UIPanelButtonTemplate");
f.btnClose:SetSize(75,24);
f.btnClose:SetPoint("LEFT",f.btnMisc,"RIGHT",10,0);
f.btnClose:SetScript("OnClick",function() f:Hide(); end);
f.btnClose:SetText(TTOL.L["Close"]);

local function SetScroll(value)
	local status = f.scrollFrame.status or f.scrollFrame.localstatus;
	local viewheight = f.scrollFrame:GetHeight();
	local height = f.content:GetHeight();
	local offset;

	if viewheight > height then
		offset = 0;
	else
		offset = floor((height - viewheight) / 1000.0 * value);
	end
	f.content:ClearAllPoints();
	f.content:SetPoint("TOPLEFT", 0, offset);
	f.content:SetPoint("TOPRIGHT", 0, offset);
	status.offset = offset;
	status.scrollvalue = value;
end

local function MoveScroll(self, value)
	local status = f.scrollFrame.status or f.scrollFrame.localstatus;
	local height, viewheight = f.scrollFrame:GetHeight(), f.content:GetHeight();

	if self.scrollBarShown then
		local diff = height - viewheight;
		local delta = 1;
		if value < 0 then
			delta = -1;
		end
		f.scrollBar:SetValue(min(max(status.scrollvalue + delta*(1000/(diff/45)),0), 1000));
	end
end

local function FixScroll(self)
	if self.updateLock then return end
	self.updateLock = true;
	local status = f.scrollFrame.status or f.scrollFrame.localstatus;
	local height, viewheight = f.scrollFrame:GetHeight(), f.content:GetHeight();
	local offset = status.offset or 0;
	-- Give us a margin of error of 2 pixels to stop some conditions that i would blame on floating point inaccuracys
	-- No-one is going to miss 2 pixels at the bottom of the frame, anyhow!
	if viewheight < height + 2 then
		if self.scrollBarShown then
			self.scrollBarShown = nil;
			f.scrollBar:Hide();
			f.scrollBar:SetValue(0);
			local scrollFrameBottomRightPoint, scrollFrameBottomRightRelativeTo, scrollFrameBottomRightRelativePoint, scrollFrameBottomRightXOfs, scrollFrameBottomRightYOfs = f.scrollFrame:GetPoint(3);
			scrollFrameBottomRightXOfs = -13;
			f.scrollFrame:SetPoint(scrollFrameBottomRightPoint, scrollFrameBottomRightRelativeTo, scrollFrameBottomRightRelativePoint, scrollFrameBottomRightXOfs, scrollFrameBottomRightYOfs);
			if f.content.original_width then
				f.content:SetWidth(f.content.original_width);
			end
		end
	else
		if not self.scrollBarShown then
			self.scrollBarShown = true;
			f.scrollBar:Show();
			local scrollFrameBottomRightPoint, scrollFrameBottomRightRelativeTo, scrollFrameBottomRightRelativePoint, scrollFrameBottomRightXOfs, scrollFrameBottomRightYOfs = f.scrollFrame:GetPoint(3);
			scrollFrameBottomRightXOfs = -33;
			f.scrollFrame:SetPoint(scrollFrameBottomRightPoint, scrollFrameBottomRightRelativeTo, scrollFrameBottomRightRelativePoint, scrollFrameBottomRightXOfs, scrollFrameBottomRightYOfs);
			if f.content.original_width then
				f.content:SetWidth(f.content.original_width - 20);
			end
		end
		local value = (offset / (viewheight - height) * 1000);
		if value > 1000 then value = 1000 end
		f.scrollBar:SetValue(value);
		SetScroll(value);
		if value < 1000 then
			f.content:ClearAllPoints();
			f.content:SetPoint("TOPLEFT", 0, offset);
			f.content:SetPoint("TOPRIGHT", 0, offset);
			status.offset = offset;
		end
	end
	self.updateLock = nil;
end

local function FixScrollOnUpdate(frame)
	frame:SetScript("OnUpdate", nil);
	FixScroll(frame);
end

local function ScrollFrame_OnMouseWheel(frame, value)
	MoveScroll(frame, value);
end

local function ScrollFrame_OnSizeChanged(frame)
	frame:SetScript("OnUpdate", FixScrollOnUpdate);
end

f.scrollFrame = CreateFrame("ScrollFrame", nil, f);
f.scrollFrame.status = {};
f.scrollFrame:SetPoint("TOP", f.searchBox, "BOTTOM", 0, -8);
f.scrollFrame:SetPoint("LEFT", f.outline, "RIGHT", 0, 9);
f.scrollFrame:SetPoint("BOTTOM", f.btnClose, "TOP", 0, 9);
f.scrollFrame:SetPoint("RIGHT", f, "RIGHT", -13, 0);
f.scrollFrame:EnableMouseWheel(true);
f.scrollFrame:SetScript("OnMouseWheel", ScrollFrame_OnMouseWheel);
f.scrollFrame:SetScript("OnSizeChanged", ScrollFrame_OnSizeChanged);

local function ScrollBar_OnScrollValueChanged(frame, value)
	SetScroll(value);
end

f.scrollBar = CreateFrame("Slider", nil, f.scrollFrame, "UIPanelScrollBarTemplate");
f.scrollBar:SetPoint("TOPLEFT", f.scrollFrame, "TOPRIGHT", 4, -16);
f.scrollBar:SetPoint("BOTTOMLEFT", f.scrollFrame, "BOTTOMRIGHT", 4, 16);
f.scrollBar:SetMinMaxValues(0, 1000);
f.scrollBar:SetValueStep(1);
f.scrollBar:SetValue(0);
f.scrollBar:SetWidth(16);
f.scrollBar:Hide();
-- set the script as the last step, so it doesn't fire yet
f.scrollBar:SetScript("OnValueChanged", ScrollBar_OnScrollValueChanged);

f.scrollBg = f.scrollBar:CreateTexture(nil, "BACKGROUND");
f.scrollBg:SetAllPoints(f.scrollBar);
f.scrollBg:SetColorTexture(0, 0, 0, 0.4);

--Container Support
f.content = CreateFrame("Frame", nil, f.scrollFrame)
f.content:SetHeight(400);
f.content:SetScript("OnSizeChanged", function(self, ...)
	ScrollFrame_OnSizeChanged(f.scrollFrame, ...);
end);
f.scrollFrame:SetScrollChild(f.content);
f.content:SetPoint("TOPLEFT");
f.content:SetPoint("TOPRIGHT");

--------------------------------------------------------------------------------------------------------
--                                        Build Option Category                                       --
--------------------------------------------------------------------------------------------------------

-- Get Setting
local function GetConfigValue(self,var)
	return cfg[var];
end

-- called when a setting is changed, do not allow
local function SetConfigValue(self,var,value,noBuildCategoryPage)
	if (not self.isBuildingOptions) then
		cfg[var] = value;
		local TipTac = _G[PARENT_MOD_NAME];
		TipTac:ApplyConfig();
		if (not noBuildCategoryPage) then
			f:BuildCategoryPage(true);
			f:BuildCategoryList();
		end
	end
end

-- determine options to display (search box or current category)
local function addOptionToCategoryOptionMatchesFn(category, categoryOptionMatches, option)
	-- check if option has already been added
	for _, categoryOptionMatch in ipairs(categoryOptionMatches) do
		if (categoryOptionMatch == option) then
			return;
		end
	end
	
	-- add belongsTo option before if available
	local belongsTo = option.belongsTo;
	
	if (belongsTo) then
		for _, _option in ipairs(category.options or {}) do
			if (_option.var == belongsTo) then
				addOptionToCategoryOptionMatchesFn(category, categoryOptionMatches, _option);
				break;
			end
		end
	end
	
	-- add option
	tinsert(categoryOptionMatches, option);
end

local function GetOptionsToShow()
	local optionsToShow;
	
	local searchText = f.searchBox:GetText();
	local searchWords = {};
	for word in strlower(searchText):gmatch("%S+") do
		tinsert(searchWords, word);
	end
	
	local searchActive = (#searchWords > 0);
	
	if (searchActive) then
		optionsToShow = {};
		
		for _, category in ipairs(f.options) do
			local categoryOptionMatches = {};
			
			for _, option in ipairs(category.options or {}) do
				if (option.type) and (option.type ~= "Header") and (option.type ~= "TextOnly") then
					-- use label if present. otherwise call get() for dynamic label.
					local labelText = (option.label) or (option.get and LibFroznFunctions:RemoveColorsFromText(option.get(f.factory, option.var)));
					
					if (labelText) and (labelText ~= "") then
						local haystack = strlower(labelText .. " " .. (option.tip or ""));
						local matched = true;
						
						for _, word in ipairs(searchWords) do
							if (not haystack:find(word, 1, true)) then
								matched = false;
								break;
							end
						end
						
						if (matched) then
							addOptionToCategoryOptionMatchesFn(category, categoryOptionMatches, option);
						end
					end
				end
			end
			
			if (#categoryOptionMatches > 0) then
				tinsert(optionsToShow, { type = "Header", label = TTOL.L["Category: "] .. category.category });
				
				for _, _option in ipairs(categoryOptionMatches) do
					tinsert(optionsToShow, _option);
				end
			end
		end
		
		if (#optionsToShow == 0) then
			optionsToShow = { { type = "TextOnly", label = TTOL.L["No options found."] } };
		end
	else
		optionsToShow = f.options[activePage].options;
	end
	
	return optionsToShow, searchActive;
end

-- create new factory instance
local factory = AzOptionsFactory:New(f.content,GetConfigValue,SetConfigValue);
f.factory = factory; 

-- Build Page
function f:BuildCategoryPage(noUpdateScrollFrame)
	-- update scroll frame
	if (not noUpdateScrollFrame) then
		f.scrollBar:SetValue(0);
	end

	-- determine options to display (search box or current category)
	local optionsToShow, searchActive = GetOptionsToShow();
	
	-- build page
	factory:BuildOptionsPage(optionsToShow, f.content, 0, 0);
	
	-- set new content height
	local contentChildren = { f.content:GetChildren() };
	local newContentHeight = nil;
	local contentChildMostBottom = nil;
	
	for index, contentChild in ipairs(contentChildren) do
		local contentChildTopLeftPoint, contentChildTopLeftRelativeTo, contentChildTopLeftRelativePoint, contentChildTopLeftXOfs, contentChildTopLeftYOfs = contentChild:GetPoint();
		if (contentChild:IsShown()) and ((not newContentHeight) or (-contentChildTopLeftYOfs >= newContentHeight)) then
			newContentHeight = -contentChildTopLeftYOfs;
			contentChildMostBottom = contentChild;
		end
	end
	
	local finalContentHeight = (newContentHeight or 0) + (contentChildMostBottom and contentChildMostBottom:GetHeight() or 0);
	
	f.content:SetHeight(finalContentHeight > 0 and finalContentHeight or 1);
	
	-- disable btnReset if search active or page has it disabled
	f.btnReset:SetEnabled((not searchActive) and (not f.options[activePage].btnResetDisabled));
end

--------------------------------------------------------------------------------------------------------
--                                        Options Category List                                       --
--------------------------------------------------------------------------------------------------------

local listButtons = {};

local function CategoryButton_OnClick(self,button)
	f.searchBox:SetText("");
	f.searchBox:ClearFocus();
	if (not listButtons[activePage].check.option) or (GetConfigValue(f.factory, listButtons[activePage].check.option.var)) then
		listButtons[activePage].text:SetTextColor(1, 0.82, 0);
	else
		listButtons[activePage].text:SetTextColor(0.5, 0.5, 0.5);
	end
	listButtons[activePage]:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight");
	listButtons[activePage]:GetHighlightTexture():SetAlpha(0.3);
	listButtons[activePage]:UnlockHighlight();
	activePage = self.index;
	if (not self.check.option) or (GetConfigValue(f.factory, self.check.option.var)) then
		self.text:SetTextColor(1, 1, 1);
	else
		self.text:SetTextColor(0.5, 0.5, 0.5);
	end
	self:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight");
	self:GetHighlightTexture():SetAlpha(0.7);
	self:LockHighlight();
	PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON);	-- "igMainMenuOptionCheckBoxOn"
	f:BuildCategoryPage();
end

local function CheckButton_OnClick(self, button)
	local checked = (self:GetChecked() and true or false); -- WoD patch made GetChecked() return bool instead of 1/nil
	local b = self:GetParent();
	
	SetConfigValue(f.factory, self.option.var, checked);
	
	CategoryButton_OnClick(b, button);
	
	if (checked) then
		b.text:SetTextColor(1, 1, 1);
	else
		b.text:SetTextColor(0.5, 0.5, 0.5);
	end
end

local function CheckButton_OnEnter(self)
	if (self.option.tip) then
		GameTooltip:SetOwner(self,"ANCHOR_RIGHT");
		GameTooltip:AddLine(self.option.label,1,1,1);
		GameTooltip:AddLine(self.option.tip,nil,nil,nil,1);
		GameTooltip:Show();
	end
end

local function CheckButton_OnLeave(self)
	GameTooltip:Hide();
end

local buttonWidth = (f.outline:GetWidth() - 8);
local function CreateCategoryButtonEntry(parent)
	local b = CreateFrame("Button",nil,parent);
	b:SetSize(buttonWidth,18);
	b:SetScript("OnClick",CategoryButton_OnClick);
	b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight");
	b:GetHighlightTexture():SetAlpha(0.3);
	b.text = b:CreateFontString(nil,"ARTWORK","GameFontNormal");
	b.text:SetPoint("LEFT",3,0);
	b.check = CreateFrame("CheckButton", nil, b);
	b.check:SetPoint("TOPLEFT", buttonWidth - 22, 2);
	b.check:SetPoint("BOTTOMRIGHT", 0, -2);
	b.check:SetScript("OnClick", CheckButton_OnClick);
	b.check:SetScript("OnEnter", CheckButton_OnEnter);
	b.check:SetScript("OnLeave", CheckButton_OnLeave);
	b.check:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up");
	b.check:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down");
	b.check:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight");
	b.check:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled");
	b.check:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check");
	b.check:Hide();
	tinsert(listButtons, b);
	return b;
end

-- Build Category List
function f:BuildCategoryList()
	for index, table in ipairs(f.options) do
		local button = listButtons[index] or CreateCategoryButtonEntry(f.outline);
		button.text:SetText(table.category);
		button.text:SetTextColor(1,0.82,0);
		if (table.enabled) then
			local option = table.enabled;
			local cfgValue = GetConfigValue(f.factory, option.var);
			button.check.option = option;
			if (not option.label) then
				option.label = table.category;
			end
			button.check:SetChecked(cfgValue);
			local enabled = (not option.enabled) or (not not option.enabled(f.factory, button.check, option, cfgValue));
			button.check:SetEnabled(enabled);
			if (not cfgValue) or (not enabled) then
				button.text:SetTextColor(0.5, 0.5, 0.5);
			end
			button.check:Show();
		end
		button.index = index;
		if (index == 1) then
			button:SetPoint("TOPLEFT",f.outline,"TOPLEFT",5,-6);
		else
			button:SetPoint("TOPLEFT",listButtons[index - 1],"BOTTOMLEFT");
		end
		if (index == activePage) then
			if (not button.check.option) or (GetConfigValue(f.factory, button.check.option.var)) then
				button.text:SetTextColor(1, 1, 1);
			else
				button.text:SetTextColor(0.5, 0.5, 0.5);
			end
			button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight");
			button:GetHighlightTexture():SetAlpha(0.7);
			button:LockHighlight();
		end
	end
end
