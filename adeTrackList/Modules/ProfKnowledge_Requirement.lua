local addonName, _ = ...
local ProfKnowledge_env = _G.ADE_TrackList.ProfKnowledge

local Utils = ProfKnowledge_env.Utils

local ProfKnowledge_Requirement = {}
ProfKnowledge_Requirement.__index = ProfKnowledge_Requirement
ProfKnowledge_env.ProfKnowledge_Requirement = ProfKnowledge_Requirement

--- Represents a requirement to be met in order to
---@class ProfKnowledge_Requirement
function ProfKnowledge_Requirement:New()
  local o = {}
  setmetatable(o, self)
  return o
end

function ProfKnowledge_Requirement:MeetsRequirement()
  error("MeetsRequirement method not implemented", 2)
end

---@class ProfKnowledge_QuestRequirement : ProfKnowledge_Requirement
---@field questId number - QuestId of the required quest to be completed
local ProfKnowledge_QuestRequirement = ProfKnowledge_Requirement:New()
ProfKnowledge_env.ProfKnowledge_QuestRequirement = ProfKnowledge_QuestRequirement

function ProfKnowledge_QuestRequirement:New(questId)
  local o = ProfKnowledge_Requirement.New()
  setmetatable(o, self)

  C_QuestLog.RequestLoadQuestByID(questId)
  self.__index = self
  o.questId = questId

  return o
end

---@return true if quest is completed, false if not
function ProfKnowledge_QuestRequirement:MeetsRequirement()
  return C_QuestLog.IsQuestFlaggedCompleted(self.questId)
end

---Gets quest name concatenated with ✓ for completed quests and X otherwise
---@return string
function ProfKnowledge_QuestRequirement:GetDescription()
  local icon
  if self:MeetsRequirement() then
    icon = CreateAtlasMarkup("groupfinder-icon-greencheckmark", 12, 12)
  else
    icon = CreateAtlasMarkup("groupfinder-icon-redx", 12, 12)
  end

  local questName = C_QuestLog.GetTitleForQuestID(self.questId)

  if not questName then
    C_QuestLog.RequestLoadQuestByID(self.questId)
    questName = "Id "..self.questId
  end

  return CreateAtlasMarkup("Quest-Campaign-Available", 12, 12).." "..questName.." "..icon
end

---@class ProfKnowledge_CurrencyRequirement : ProfKnowledge_Requirement
---@field currencyId number - Id of the required currency
---@field requiredQuantity number - Quantity required to meet the requirement
local ProfKnowledge_CurrencyRequirement = ProfKnowledge_Requirement:New()
ProfKnowledge_env.ProfKnowledge_CurrencyRequirement = ProfKnowledge_CurrencyRequirement

function ProfKnowledge_CurrencyRequirement:New(currencyId, requiredQuantity)
  local o = ProfKnowledge_Requirement.New()
  setmetatable(o, self)
  self.__index = self

  o.currencyId = currencyId
  o.requiredQuantity = requiredQuantity

  return o
end

---@return true if the required quantity of currency is available, false otherwise
function ProfKnowledge_CurrencyRequirement:MeetsRequirement()
  local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(self.currencyId)
  return currencyInfo.quantity >= self.requiredQuantity
end

---Gets Currency name, contatenated with it's current quantity / required quantity
---@return string
function ProfKnowledge_CurrencyRequirement:GetDescription()
  local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(self.currencyId)

  local currencyDescription = CreateSimpleTextureMarkup(currencyInfo.iconFileID, 13, 13).." "..currencyInfo.name

  local currentQuantityStr
  if self:MeetsRequirement() then
    currentQuantityStr = Utils.CatchUpTextColor(currencyInfo.quantity)
  else
    currentQuantityStr = Utils.RequirementsNotMetColor(currencyInfo.quantity)
  end

  return currencyDescription..": "..currentQuantityStr.."/"..self.requiredQuantity
end

---@class ProfKnowledge_ReputationRequirement : ProfKnowledge_Requirement
---@field factionId number - Id of the faction
---@field requiredLevel number - Reputation level required
local ProfKnowledge_ReputationRequirement = ProfKnowledge_Requirement:New()
ProfKnowledge_env.ProfKnowledge_ReputationRequirement = ProfKnowledge_ReputationRequirement

---@param factionId number - Id of the required currency
---@param requiredLevel number - Reputation level required
function ProfKnowledge_ReputationRequirement:New(factionId, requiredLevel)
  local o = ProfKnowledge_Requirement.New()
  setmetatable(o, self)
  self.__index = self

  o.factionId = factionId
  o.requiredLevel = requiredLevel

  return o
end

---@return true if the required level of reputation is met, false otherwise
function ProfKnowledge_ReputationRequirement:MeetsRequirement()
  local reputationRank = C_GossipInfo.GetFriendshipReputationRanks(self.factionId)
  local reactionLevel = reputationRank and reputationRank.currentLevel or 0
  return reactionLevel >= self.requiredLevel
end

---Gets faction name, concatenated with its' current level / required level
---@return string
function ProfKnowledge_ReputationRequirement:GetDescription()
  local factionData = C_Reputation.GetFactionDataByID(self.factionId)
  local reputationRank = C_GossipInfo.GetFriendshipReputationRanks(self.factionId)
  local factionName
  local factionReactionLevel

  if reputationRank then
    factionReactionLevel = reputationRank.currentLevel
  else
    factionReactionLevel = 0
  end

  if factionData then
    factionName = factionData.name
  else
    factionName = "RenownFactionId: "..self.factionId
  end

  local currentLevelStr
  if self:MeetsRequirement() then
    currentLevelStr = Utils.CatchUpTextColor(factionReactionLevel)
  else
    currentLevelStr = Utils.RequirementsNotMetColor(factionReactionLevel)
  end

  return factionName..": "..currentLevelStr.."/"..self.requiredLevel
end

---@class ProfKnowledge_RenownRequirement : ProfKnowledge_Requirement
---@field majorFactionId number - Id of the  Renown Faction
---@field requiredLevel number - Renown level required
local ProfKnowledge_RenownRequirement = ProfKnowledge_Requirement:New()
ProfKnowledge_env.ProfKnowledge_RenownRequirement = ProfKnowledge_RenownRequirement

---@param majorFactionId number - Id of the Renown Faction
---@param requiredLevel number - Renown level required
function ProfKnowledge_RenownRequirement:New(majorFactionId, requiredLevel)
  local o = ProfKnowledge_Requirement.New()
  setmetatable(o, self)
  self.__index = self

  o.majorFactionId = majorFactionId
  o.requiredLevel = requiredLevel

  return o
end

---@return true if the required level of renown is met, false otherwise
function ProfKnowledge_RenownRequirement:MeetsRequirement()
  local renownLevel = C_MajorFactions.GetCurrentRenownLevel(self.majorFactionId) or 0
  return renownLevel >= self.requiredLevel
end

---Gets Renown faction name, contatenated with its' current level / required level
---@return string
function ProfKnowledge_RenownRequirement:GetDescription()
  local renownInfo = C_MajorFactions.GetMajorFactionData(self.majorFactionId)

  local renownFactionName
  local renownCurrentLevel

  if renownInfo then
    renownFactionName = renownInfo.name
    renownCurrentLevel = renownInfo.renownLevel
  else
    renownFactionName = "RenownFactionId: "..self.majorFactionId
    renownCurrentLevel = C_MajorFactions.GetCurrentRenownLevel(self.majorFactionId) or 0
  end

  local currentLevelStr
  if self:MeetsRequirement() then
    currentLevelStr = Utils.CatchUpTextColor(renownCurrentLevel)
  else
    currentLevelStr = Utils.RequirementsNotMetColor(renownCurrentLevel)
  end

  return renownFactionName..": "..currentLevelStr.."/"..self.requiredLevel
end

---@class ProfKnowledge_ItemRequirement : ProfKnowledge_Requirement
---@field itemId number - Id of the required item
---@field requiredQuantity number - Required quantity of the item
local ProfKnowledge_ItemRequirement = ProfKnowledge_Requirement:New()
ProfKnowledge_env.ProfKnowledge_ItemRequirement = ProfKnowledge_ItemRequirement

---@param itemId number - Id of the required item
---@param requiredQuantity number - Required quantity of the item
function ProfKnowledge_ItemRequirement:New(itemId, requiredQuantity)
  local o = ProfKnowledge_Requirement.New()
  setmetatable(o, self)
  self.__index = self

  if not C_Item.IsItemDataCachedByID(itemId) then
    C_Item.RequestLoadItemDataByID(itemId)
  end

  o.itemId = itemId
  o.requiredQuantity = requiredQuantity

  return o
end

---@return true if the required quantity of item is available, false otherwise
function ProfKnowledge_ItemRequirement:MeetsRequirement()
  local itemCount = C_Item.GetItemCount(self.itemId)
  return itemCount >= self.requiredQuantity
end

---Gets Item name, contatenated with its' current quantity / required quantity
---@return string
function ProfKnowledge_ItemRequirement:GetDescription()
  local itemName = C_Item.GetItemNameByID(self.itemId) or ("Item id: "..self.itemId)
  local itemCount = C_Item.GetItemCount(self.itemId)
  local icon = C_Item.GetItemIconByID(self.itemId)

  local quantityStr
  if self:MeetsRequirement() then
    quantityStr = Utils.CatchUpTextColor(itemCount)
  else
    quantityStr = Utils.RequirementsNotMetColor(itemCount)
  end
  return CreateSimpleTextureMarkup(icon, 13, 13).." "..itemName.." "..quantityStr.."/"..self.requiredQuantity
end

---@class ProfKnowledge_KpItemRequirement : ProfKnowledge_Requirement
---@field kpItem ProfKnowledge_Item - a ProfKnowledge_Item object that is required
local ProfKnowledge_KpItemRequirement = ProfKnowledge_Requirement:New()
ProfKnowledge_env.ProfKnowledge_KpItemRequirement = ProfKnowledge_KpItemRequirement

---@param kpItem ProfKnowledge_Item - Add the ProfKnowledge_Item as a requirement
function ProfKnowledge_KpItemRequirement:New(kpItem)
  local o = ProfKnowledge_Requirement.New()
  setmetatable(o, self)
  self.__index = self

  o.kpItem = kpItem
  kpItem:GetName()

  return o
end

---@return boolean - true if the kpItem have been colected, false otherwise
function ProfKnowledge_KpItemRequirement:MeetsRequirement()
  return self.kpItem:GetRemainingKnowledgePoints() == 0
end

---Gets the ProfKnowledge_Item name with a green/red checkmark if it's completed/not completed
---@return string
function ProfKnowledge_KpItemRequirement:GetDescription()
  local icon
  if self:MeetsRequirement() then
    icon = CreateAtlasMarkup("groupfinder-icon-greencheckmark", 12, 12)
  else
    icon = ""
  end

  return self.kpItem:GetCategoryIcon().." "..(self.kpItem:GetFormattedName() or "???").." "..icon
end

---@class ProfKnowledge_ProfessionSkillRequirement : ProfKnowledge_Requirement
---@field skillLineId number - Skill line id of the required profession
---@field requiredSkill number - Required skill level of the profession
local ProfKnowledge_ProfessionSkillRequirement = ProfKnowledge_Requirement:New()
ProfKnowledge_env.ProfKnowledge_ProfessionSkillRequirement = ProfKnowledge_ProfessionSkillRequirement

---@param skillLineId number - Skill line id of the required profession
---@param requiredSkill number - Required skill level of the profession
function ProfKnowledge_ProfessionSkillRequirement:New(skillLineId, requiredSkill)
  local o = ProfKnowledge_Requirement.New()
  setmetatable(o, self)
  self.__index = self

  o.skillLineId = skillLineId
  o.requiredSkill = requiredSkill

  return o
end

---@return boolean - true if the profession is trained and the skill is reached
function ProfKnowledge_ProfessionSkillRequirement:MeetsRequirement()
  local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(self.skillLineId)
  if info and info.skillLevel >= self.requiredSkill then
    return true
  end
  return false
end

---Gets the profession name with skill level, followed of a green/red checkmark if it meets the skill requirement
---@return string
function ProfKnowledge_ProfessionSkillRequirement:GetDescription()
  local info = C_TradeSkillUI.GetProfessionInfoBySkillLineID(self.skillLineId)
  local meetsRequirement = self:MeetsRequirement()
  local icon = meetsRequirement and CreateAtlasMarkup("groupfinder-icon-greencheckmark", 12, 12) or ""
  local formattedSkillLevel = meetsRequirement and Utils.CatchUpTextColor(info.skillLevel) or Utils.RequirementsNotMetColor(info.skillLevel)

  return info.professionName .. " " .. formattedSkillLevel .. "/" .. self.requiredSkill .. icon
end
