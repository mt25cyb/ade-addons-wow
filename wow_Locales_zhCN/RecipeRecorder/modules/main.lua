local addonName, ns = ...;

-- zhCN：插件私有语言表（key=英文原文，缺键回退），由 RecipeRecorderLocale.lua 提供
local L = ns.L;
local print = function(...)
	_G["print"](format("|cff1eff00%s: |r", addonName), ...);
end

local myRealm = GetRealmName();
local unitID = "player";
local myGUID = UnitGUID(unitID) or 0;
local myName = UnitName(unitID);
local color = C_ClassColor.GetClassColor((select(2, UnitClass(unitID))));

local Funcs = {};
Funcs.Setup = function()
	RecipeRecorder = RecipeRecorder or {};

	-- [realmName] = { [guid] = name, ... }
	RecipeRecorder.Names = RecipeRecorder.Names or {};
	RecipeRecorder.Names[myRealm] = RecipeRecorder.Names[myRealm] or {};
	RecipeRecorder.Names[myRealm][myGUID] = format("|c%s%s|r", color:GenerateHexColor(), myName);

	-- [itemID] = { [realmName] = { [guid] = true, ... }, ... }
	RecipeRecorder.Recipes = RecipeRecorder.Recipes or {};
	Funcs.UpdateAllItems();
end

Funcs.UpdateItem = function(itemID)
	RecipeRecorder.Recipes[itemID] = RecipeRecorder.Recipes[itemID] or {};
	RecipeRecorder.Recipes[itemID][myRealm] = RecipeRecorder.Recipes[itemID][myRealm] or {};

	local itemLink = select(2, C_Item.GetItemInfo(itemID));
	local tooltip = itemLink and C_TooltipInfo.GetHyperlink(itemLink);
	if tooltip and tooltip.lines then
		for _, line in ipairs(tooltip.lines) do
			if line.leftText == _G["ITEM_SPELL_KNOWN"] then
				RecipeRecorder.Recipes[itemID][myRealm][myGUID] = true;
				return true;
			end
		end

		RecipeRecorder.Recipes[itemID][myRealm][myGUID] = nil;
		return true;
	else
		return false;
	end
end

local maxTryCount = 5;
local retryDelay = 0.1;
local UpdateItems = {};
Funcs.UpdateAllItems = function(tryCount)
	if not tryCount then
		print(L["Updating items..."]);
		tryCount = 1;
		UpdateItems = {};
		for itemID in pairs(RecipeRecorder.Recipes) do
			UpdateItems[itemID] = true;
		end
	end

	local isSuccess = true;
	for itemID in pairs(UpdateItems) do
		if Funcs.UpdateItem(itemID) then
			UpdateItems[itemID] = nil;
		else
			isSuccess = false;
		end
	end

	if isSuccess then
		print(L["Updating completed."]);
	else
		if tryCount <= maxTryCount then
			tryCount = tryCount + 1;
			C_Timer.After(
				retryDelay,
				function()
					Funcs.UpdateAllItems(tryCount);
				end
			);
		else
			print(L["Update failed."]);
		end
	end
end

local updateDelay = 0.1;
local lastUpdateTime = nil;
Funcs.RequestUpdateAllItems = function()
	local now = GetTime();
	local last = lastUpdateTime;
	if last and now - last < updateDelay then
		return;
	end

	lastUpdateTime = now;
	C_Timer.After(updateDelay, Funcs.UpdateAllItems);
end

local maxAlts = 3;
Funcs.SetItemTooltip = function(tooltip)
	-- Don't get itemLink here, because may be result item's.
	local itemID = select(3, TooltipUtil.GetDisplayedItem(tooltip));
	if not itemID or select(12, C_Item.GetItemInfo(itemID)) ~= Enum.ItemClass.Recipe then
		return;
	end

	Funcs.UpdateItem(itemID);

	local text = "";
	local count = 0;

	-- My Realm
	for guid, isKnown in pairs(RecipeRecorder.Recipes[itemID][myRealm]) do
		local name = RecipeRecorder.Names[myRealm][guid];
		if isKnown and name and guid ~= myGUID then
			count = count + 1;
			if count <= maxAlts then
				text = format("%s %s", text, name);
			end
		end
	end

	-- Other Realms
	for realm, list in pairs(RecipeRecorder.Recipes[itemID]) do
		if realm ~= myRealm then
			for guid, isKnown in pairs(list) do
				local name = RecipeRecorder.Names[realm][guid];
				if isKnown and name then
					count = count + 1;
					if count <= maxAlts then
						name = name:gsub("|r", format("-%s|r", realm));
						text = format("%s %s", text, name);
					end
				end
			end
		end
	end

	if count == 0 then
		text = L[" none"];
	elseif count > maxAlts then
		text = format(L["%s and %d more"], text, count - maxAlts);
	end

	tooltip:AddLine(L["|cff00ccffKnown alts:|r"]..text, 1, 1, 1);
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, Funcs.SetItemTooltip);

local loadFrame = CreateFrame("Frame");
loadFrame:RegisterEvent("LOADING_SCREEN_DISABLED");
loadFrame:RegisterEvent("NEW_RECIPE_LEARNED");
loadFrame:SetScript(
	"OnEvent",
	function(_, event, ...)
		if event == "LOADING_SCREEN_DISABLED" then
			Funcs.Setup();
		elseif event == "NEW_RECIPE_LEARNED" then
			Funcs.RequestUpdateAllItems();
		end
	end
);
