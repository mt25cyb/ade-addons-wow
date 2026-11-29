local addonName, _ = ...
local ProfKnowledge_env = _G.ADE_TrackList.ProfKnowledge

---@class ProfKnowledge_Item - Defines an source of knowledge points
---@field profession ProfKnowledge_Profession - Profession which this kp belongs to
---@field itemId number - itemId of the item represented by this kpSource
---@field questId table - array of questIds for this kpSource, can be a hidden quest id to track completion (treasure collected) or an actual quest (DMF/Trainer quest)
---@field waypoint table - table containing mapID and coordinates for the kp location
---@field atlasIcon string - atlasIcon to override default categoryIcon
---@field kp number - amount of kp granted by this source
---@field text string - extra description for this kpSource
local ProfKnowledge_Item = {}
ProfKnowledge_env.ProfKnowledge_Item = ProfKnowledge_Item

local Utils = ProfKnowledge_env.Utils
local L = ProfKnowledge_env.L
local idIdx = {}
local questIdIdx = {}
local spellIdIdx = {}

ProfKnowledge_Item.FindById = function(entryId)
  return idIdx[entryId]
end

ProfKnowledge_Item.FindByQuestId = function(questId)
  return questIdIdx[questId]
end

ProfKnowledge_Item.FindBySpellId = function(spellId)
  return spellIdIdx[spellId]
end

ProfKnowledge_Item.GetTrackedItem = function()
  return ProfKnowledge_env.trackedItem
end

function ProfKnowledge_Item:New(item)
  item = item or {}
  setmetatable(item, self)
  self.__index = self

  if item.spell then spellIdIdx[item.spell] = self end
  if item:GetId() then idIdx[item:GetId()] = self end
  for _, questId in ipairs(item.questId or {}) do
    questIdIdx[questId] = item
  end

  return item
end

function ProfKnowledge_Item:AddRequirement(requirement)
  if not self.requirements then self.requirements = {} end

  table.insert(self.requirements, requirement)

  return self
end

function ProfKnowledge_Item:GetId()
  return self.itemId
end

function ProfKnowledge_Item:IsUnique()
  return false
end

function ProfKnowledge_Item:IsCatchUp()
  return false
end

function ProfKnowledge_Item:Show()
  return self.profession.expanded and self.profession:IsLearned() and self:GetRemainingKnowledgePoints() > 0
end

function ProfKnowledge_Item:GetFormattedName()
  local name = self:GetName()
  if not name then return nil end

  if not self:MeetRequirements() then
    return Utils.RequirementsNotMetColor(name)
  elseif self:IsUnique() then
    return Utils.UniqueTextColor(name)
  elseif self:IsCatchUp() then
    return Utils.CatchUpTextColor(name)
  else
    return Utils.WeeklyTextColor(name)
  end
end

function ProfKnowledge_Item:GetName()
  local name = C_Item.GetItemNameByID(self.itemId)
  if not name then
    C_Item.RequestLoadItemDataByID(self.itemId)
  end
  return name
end

function ProfKnowledge_Item:GetIcon()
  if self.icon then return self.icon end

  self.icon = select(5, C_Item.GetItemInfoInstant(self.itemId))

  return self.icon
end

function ProfKnowledge_Item:GetCategoryIcon()
  return CreateAtlasMarkup(self.atlasIcon, 16, 16)
end

function ProfKnowledge_Item:GetRemainingKnowledgePoints()
  local questCount = #self.questId

  for _, questId in ipairs(self.questId) do
    if C_QuestLog.IsQuestFlaggedCompleted(questId) then
      questCount = questCount - 1
    end
  end

  return questCount * self.kp
end

function ProfKnowledge_Item:IsAvailable()
  return self.profession:IsLearned() and self:GetRemainingKnowledgePoints() > 0
end

function ProfKnowledge_Item:MeetRequirements()
  for _, requirement in ipairs(self.requirements or {}) do
    if not requirement:MeetsRequirement() then
      return false
    end
  end
  return true
end

function ProfKnowledge_Item:ToggleTrack()
  if self:IsHighlighted() then
    self:Untrack()
    return nil
  end

  local untracked = ProfKnowledge_env.trackedItem
  if untracked then untracked:Untrack() end

  local wp = self.waypoint
  if wp then
    local mapPoint = UiMapPoint.CreateFromCoordinates(wp.map, wp.x, wp.y)
    C_Map.SetUserWaypoint(mapPoint)
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    local _, isTomTomLoaded = C_AddOns.IsAddOnLoaded("TomTom")
    if isTomTomLoaded and TomTom then
      local itemName = self:GetName() or L["Item not cached"]
      self.tomtomUid = TomTom:AddWaypoint(wp.map, wp.x, wp.y, { title = itemName, persistent = false, source = "ProfKnowledge_WA" })
    end
  end
  ProfKnowledge_env.trackedItem = self
  return untracked
end

function ProfKnowledge_Item:Untrack()
  if ProfKnowledge_env.trackedItem ~= self then return end

  C_SuperTrack.SetSuperTrackedUserWaypoint(false)
  C_Map.ClearUserWaypoint()
  if TomTom and self.tomtomUid then
    TomTom:RemoveWaypoint(self.tomtomUid)
  end
  ProfKnowledge_env.trackedItem = nil
end

function ProfKnowledge_Item:IsHighlighted()
  return ProfKnowledge_env.trackedItem == self
end

function ProfKnowledge_Item:GetDescription()
  if not self.waypoint then
    return self.text or L["Location unknown"]
  end

  local requirementsText = self.text and self.text.."\n\n" or ""
  if self.requirements then
    for _, v in ipairs(self.requirements) do
      requirementsText = requirementsText..v:GetDescription().."\n"
    end
    requirementsText = requirementsText.."\n"
  end

  local name = self:GetName() or L["Not loaded yet"]
  local mapInfo = C_Map.GetMapInfo(self.waypoint.map)
  return requirementsText..string.format("%s\n%s - x:%.2f y:%.2f", name, mapInfo.name, self.waypoint.x * 100, self.waypoint.y * 100)
end

local ProfKnowledge_CatchUp = ProfKnowledge_Item:New()
ProfKnowledge_env.ProfKnowledge_CatchUp = ProfKnowledge_CatchUp

function ProfKnowledge_CatchUp:GetRemainingKnowledgePoints()
  local weekly = self.profession:GetCatchUpCurrencyLeft()
  for _, requirement in ipairs(self.requirements or {}) do
    if requirement.kpItem then
      weekly = weekly - requirement.kpItem:GetRemainingKnowledgePoints()
    end
  end
  return weekly
end

function ProfKnowledge_CatchUp:GetName()
  return ProfKnowledge_Item.GetName(self)
end

function ProfKnowledge_CatchUp:IsCatchUp()
  return true
end

function ProfKnowledge_CatchUp:Show()
  return ProfKnowledge_env.db.config.showCatchUp and ProfKnowledge_Item.Show(self)
end

function ProfKnowledge_CatchUp:MeetRequirements()
  return ProfKnowledge_Item.MeetRequirements(self)
end

function ProfKnowledge_CatchUp:GetDescription()
  local requirementsText = ""

  if self.text then
    requirementsText = self.text.."\n"
  end

  if self.requirements then
    local lockedText = self:MeetRequirements() and ("\n" .. L["Unlocked"] .. "\n") or ("\n" .. L["Finish to unlock:"] .. "\n")
    requirementsText = requirementsText..lockedText
    for _, v in ipairs(self.requirements) do
      requirementsText = requirementsText..v:GetDescription().."\n"
    end
  end

  return requirementsText
end

local ProfKnowledge_PatronCatchUp = ProfKnowledge_CatchUp:New()
ProfKnowledge_env.ProfKnowledge_PatronCatchUp = ProfKnowledge_PatronCatchUp

function ProfKnowledge_PatronCatchUp:MeetRequirements()
  return true
end

function ProfKnowledge_PatronCatchUp:GetDescription()
  local requirementsText = self.text and self.text.."\n" or ""
  return requirementsText..CreateSimpleTextureMarkup(4914670, 16, 16).." "..L["~24 hours"].." - "..CreateSimpleTextureMarkup(5976939, 16, 16).." "..L["~84 hours"]
end

local ProfKnowledge_DarkmoonQuest = ProfKnowledge_Item:New()
ProfKnowledge_env.ProfKnowledge_DarkmoonQuest = ProfKnowledge_DarkmoonQuest

function ProfKnowledge_DarkmoonQuest:New(o)
  if o.questId and o.questId[1] then
    C_QuestLog.RequestLoadQuestByID(o.questId[1])
  end

  return ProfKnowledge_Item.New(self, o)
end

function ProfKnowledge_DarkmoonQuest:GetId()
  return self.questId and self.questId[1]
end

function ProfKnowledge_DarkmoonQuest:Show()
  return ProfKnowledge_env.db.config.showWeeklyQuests and ProfKnowledge_Item.Show(self)
end

function ProfKnowledge_DarkmoonQuest:GetName()
  if self.name then return self.name end

  self.name = C_QuestLog.GetTitleForQuestID(self:GetId())
  return self.name
end

function ProfKnowledge_DarkmoonQuest:GetIcon()
  -- Darkmoon eye IconId
  return 1100023
end

function ProfKnowledge_DarkmoonQuest:IsDmfUp()
  local playerRegion = Utils.GetPlayerRegion()
  local utcTime = GetServerTime()
  return Utils.IsDmfUp(playerRegion, utcTime)
end

function ProfKnowledge_DarkmoonQuest:GetRemainingKnowledgePoints()
  return not self:IsDmfUp() and 0 or ProfKnowledge_Item.GetRemainingKnowledgePoints(self)
end

function ProfKnowledge_DarkmoonQuest:GetCategoryIcon()
  return Utils.WEEKLY_QUEST_ICON
end

function ProfKnowledge_DarkmoonQuest:GetFormattedName()
  if not self:MeetRequirements() then
    return Utils.RequirementsNotMetColor(self:GetName())
  end
  return Utils.DarkmoonTextColor(self:GetName())
end

local ProfKnowledge_UniqueBook = ProfKnowledge_Item:New()
ProfKnowledge_env.ProfKnowledge_UniqueBook = ProfKnowledge_UniqueBook

function ProfKnowledge_UniqueBook:IsUnique()
  return true
end

function ProfKnowledge_UniqueBook:GetRemainingKnowledgePoints()
  if self._done then return 0 end
  local remainingKp = ProfKnowledge_Item.GetRemainingKnowledgePoints(self)
  self._done = remainingKp == 0
  return remainingKp
end

function ProfKnowledge_UniqueBook:GetCategoryIcon()
  local atlasIcon = self.atlasIcon
  if atlasIcon then
    return CreateAtlasMarkup(atlasIcon, 16, 16)
  end

  return Utils.UNIQUE_BOOK_ICON
end

function ProfKnowledge_UniqueBook:Show()
  return ProfKnowledge_env.db.config.showUniqueBooks and ProfKnowledge_Item.Show(self)
end

local ProfKnowledge_UniqueTreasure = ProfKnowledge_env.ProfKnowledge_UniqueBook:New()
ProfKnowledge_env.ProfKnowledge_UniqueTreasure = ProfKnowledge_UniqueTreasure

function ProfKnowledge_UniqueTreasure:GetCategoryIcon()
  local waypoint = self.waypoint
  local playerMap = C_Map.GetBestMapForUnit("player")

  if waypoint and playerMap then
    local parentMap = C_Map.GetMapInfo(C_Map.GetMapInfo(playerMap).parentMapID or playerMap)
    playerMap = parentMap.mapType == 3 and parentMap.mapID or playerMap

    local waypointMap = waypoint.map
    local parentWaypointMap = C_Map.GetMapInfo(C_Map.GetMapInfo(waypointMap).parentMapID)
    waypointMap = parentWaypointMap.mapType == 3 and parentWaypointMap.mapID or waypointMap

    if waypointMap == playerMap then
      return Utils.UNIQUE_TREASURE_ICON
    end
  end

  return Utils.UNIQUE_TREASURE_ICON_FADED
end

function ProfKnowledge_UniqueTreasure:Show()
  return ProfKnowledge_env.db.config.showUniqueTreasures and ProfKnowledge_Item.Show(self)
end

local ProfKnowledge_WeeklyTreasure = ProfKnowledge_Item:New()
ProfKnowledge_env.ProfKnowledge_WeeklyTreasure = ProfKnowledge_WeeklyTreasure

function ProfKnowledge_WeeklyTreasure:GetCategoryIcon()
  if self.atlasIcon then
    return CreateAtlasMarkup(self.atlasIcon, 16, 16)
  end

  return Utils.WEEKLY_TREASURE_ICON
end

function ProfKnowledge_WeeklyTreasure:Show()
  return ProfKnowledge_env.db.config.showWeeklyTreasures and ProfKnowledge_Item.Show(self)
end

function ProfKnowledge_WeeklyTreasure:GetDescription()
  if self.text then
    return self.text
  end

  local requirementsText = self.text and self.text.."\n\n" or ""
  if self.requirements then
    for _, v in ipairs(self.requirements) do
      requirementsText = requirementsText..v:GetDescription().."\n"
    end
    requirementsText = requirementsText.."\n"
  end

  local zoneName
  local selectedExpansion = ProfKnowledge_env.charDb.state.expansion
  if selectedExpansion == Enum.ExpansionLevel.WarWithin then
    zoneName = C_Map.GetMapInfo(2274).name -- Khaz Algar
  elseif selectedExpansion == Enum.ExpansionLevel.Midnight then
    zoneName = C_Map.GetMapInfo(2537).name -- Quel'Thalas
  else
    zoneName = C_Map.GetMapInfo(1978).name -- Dragon Isles
  end
  return requirementsText .. Utils.WEEKLY_TREASURE_ICON .. " " .. string.format(L["Found on treasures around %s"], zoneName)
end

local ProfKnowledge_WeeklyQuestItem = ProfKnowledge_Item:New()
ProfKnowledge_env.ProfKnowledge_WeeklyQuestItem = ProfKnowledge_WeeklyQuestItem

function ProfKnowledge_WeeklyQuestItem:GetRemainingKnowledgePoints()
  for _, questId in ipairs(self.questId) do
    if C_QuestLog.IsQuestFlaggedCompleted(questId) then
      return 0
    end
  end

  return self.kp
end

function ProfKnowledge_WeeklyQuestItem:GetCategoryIcon()
  return CreateAtlasMarkup("quest-recurring-available", 16, 16)
end

function ProfKnowledge_WeeklyQuestItem:Show()
  return ProfKnowledge_env.db.config.showWeeklyQuests and ProfKnowledge_Item.Show(self)
end

local ProfKnowledge_Treatise = ProfKnowledge_env.ProfKnowledge_WeeklyTreasure:New()
ProfKnowledge_env.ProfKnowledge_Treatise = ProfKnowledge_Treatise

function ProfKnowledge_Treatise:Show()
  return ProfKnowledge_env.db.config.showTreatise and ProfKnowledge_Item.Show(self)
end

function ProfKnowledge_Treatise:GetCategoryIcon()
  return Utils.TREATISE_ICON
end

function ProfKnowledge_Treatise:GetDescription()
  local itemDescription = ProfKnowledge_Item.GetDescription(self)

  return Utils.TREATISE_ICON.." "..L["Inscription work order"].."\n"..itemDescription
end

local ProfKnowledge_FirstTimeRecipe = ProfKnowledge_env.ProfKnowledge_Item:New()
ProfKnowledge_env.ProfKnowledge_FirstTimeRecipe = ProfKnowledge_FirstTimeRecipe


function ProfKnowledge_FirstTimeRecipe:GetDescription()
  local description = nil
  for _, recipe in ipairs(self.recipes) do
    if not C_QuestLog.IsQuestFlaggedCompleted(recipe.questId) then
      description = (not description and "" or description.."\n")..C_Spell.GetSpellName(recipe.spellId)
    end
  end
  return description
end

function ProfKnowledge_FirstTimeRecipe:GetIcon()
  local iconID, _ = C_Spell.GetSpellTexture(self.spellId)
  return iconID
end

function ProfKnowledge_FirstTimeRecipe:GetCategoryIcon()
  if self.atlasIcon then
    return CreateAtlasMarkup(self.atlasIcon, 16, 16)
  end

  return Utils.TREATISE_ICON
end

function ProfKnowledge_FirstTimeRecipe:AddRecipe(questId, objectId, spellId)
  if not self.recipes then self.recipes = {} end
  table.insert(self.recipes, {questId=questId, objectId=objectId, spellId=spellId})
  return self
end

function ProfKnowledge_FirstTimeRecipe:GetName()
  return C_Spell.GetSpellName(self.spellId)
end

function ProfKnowledge_FirstTimeRecipe:GetFormattedName()
  return Utils.UniqueTextColor(self:GetName())
end

function ProfKnowledge_FirstTimeRecipe:IsUnique()
  return true
end

function ProfKnowledge_FirstTimeRecipe:GetRemainingKnowledgePoints()
  local points = 0
  for _, recipe in ipairs(self.recipes) do
    if not C_QuestLog.IsQuestFlaggedCompleted(recipe.questId) then
      points = points + 1
    end
  end
  return points
end

function ProfKnowledge_FirstTimeRecipe:Show()
  return ProfKnowledge_env.db.config.showFirstTimeGather and ProfKnowledge_Item.Show(self)
end
