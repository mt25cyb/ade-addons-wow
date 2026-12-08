local _, CT = ...

local SafeStr = CT.SafeStr
local SafeNum = CT.SafeNum
local SafeTable = CT.SafeTable
local NormalizeText = CT.NormalizeText
local tblWipe = table.wipe or wipe

local SCAN_STATE = {
    recipes = {},
    pool = {},
    poolUsed = 0,
    unlearned = {},
    unlearnedPool = {},
    unlearnedUsed = 0,
    schematicCache = {},
    sourceCache = {},
    skillLineCache = {},
    trainerServices = {},
    learnedCache = {}
}

local DIFF_WEIGHT = {
    optimal = 1.0,
    orange  = 1.0,
    medium  = 0.60,
    yellow  = 0.60,
    easy    = 0.25,
    green   = 0.25,
    [0]     = 1.0,
    [1]     = 0.60,
    [2]     = 0.25
}

local STATION_KEYWORDS = {
    "enclume", "anvil", "forge", "fourneau", "furnace", "fonderie",
    "feu de ", "cooking fire", "campfire",
    "laboratoire", "lab", "autel", "altar", "puits de lune", "moonwell", "metier a tisser", "loom"
}

local EXCLUDED_SOURCE_KEYWORDS = {
    "butin", "drop", "boss", "raid", "donjon", "dungeon",
    "reputation", "exalt", "revere", "decouverte", "discovery", "evenement", "world event", "saison"
}

local function ContainsAnyKeyword(norm, list)
    if not norm or norm == "" then return false end
    for i = 1, #list do
        if string.find(norm, list[i], 1, true) then
            return true
        end
    end
    return false
end

local function StripMarkup(s)
    s = SafeStr(s)
    if not s or s == "" then return "" end
    s = string.gsub(s, "|T.-|t", "")
    s = string.gsub(s, "|c%x%x%x%x%x%x%x%x", "")
    s = string.gsub(s, "|r", "")
    s = string.gsub(s, "%s+", " ")
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    return s
end

local function ParseItemIDFromLink(link)
    link = SafeStr(link)
    if not link then return nil end
    local idStr = string.match(link, "item:(%d+)")
    return idStr and tonumber(idStr) or nil
end

local function FindProfessionEntry(map, profName, parentName)
    if not map then return nil end
    if parentName and map[parentName] then return map[parentName] end
    if profName and map[profName] then return map[profName] end
    local nParent = NormalizeText(parentName)
    local nProf = NormalizeText(profName)
    for k, v in pairs(map) do
        local nk = NormalizeText(k)
        if nk ~= "" and (nk == nParent or nk == nProf) then
            return v
        end
    end
    for k, v in pairs(map) do
        local nk = NormalizeText(k)
        if nk ~= "" then
            if (nParent ~= "" and string.find(nParent, nk, 1, true)) or (nProf ~= "" and string.find(nProf, nk, 1, true)) then
                return v
            end
        end
    end
    return nil
end

local function GetPlayerFactionKey()
    if UnitFactionGroup then
        local ok, fac = pcall(UnitFactionGroup, "player")
        if ok and fac == "Horde" then
            return "Horde"
        end
    end
    return "Alliance"
end

local function ExtractTierLoc(tierObj, isFR)
    if not SafeTable(tierObj) then return nil, nil, nil end
    local full, short
    if CT.isZH then
        full = tierObj.textZH or tierObj.textEN or tierObj.textFR
        short = tierObj.shortZH or tierObj.shortEN or tierObj.shortFR or full
    elseif isFR then
        full = tierObj.textFR or tierObj.textEN
        short = tierObj.shortFR or tierObj.shortEN or full
    else
        full = tierObj.textEN or tierObj.textFR
        short = tierObj.shortEN or tierObj.shortFR or full
    end
    return full, short, tierObj.pins
end

function CT:GetTrainerLocationForSkill(profName, parentName, reqSkill, curRank)
    local loc = FindProfessionEntry(self.TrainerLocations, profName, parentName)
    if not SafeTable(loc) then return nil, nil, nil end
    local fac = GetPlayerFactionKey()
    local fLoc = SafeTable(loc[fac]) and loc[fac] or loc.Alliance or loc.Horde
    if not SafeTable(fLoc) then return nil, nil, nil end

    local eff = math.max(SafeNum(reqSkill, 0), SafeNum(curRank, 0))
    local req = SafeNum(reqSkill, eff)
    if req >= 200 or eff >= 215 then
        return ExtractTierLoc(fLoc.artisan or fLoc.expert or fLoc.capital, self.isFR)
    elseif req >= 180 and fLoc.artisan and fLoc.expert and fLoc.artisan ~= fLoc.expert then
        local aFull, aShort, aPins = ExtractTierLoc(fLoc.artisan, self.isFR)
        local eFull, eShort, ePins = ExtractTierLoc(fLoc.expert, self.isFR)
        local pins = {}
        if SafeTable(aPins) then
            for i = 1, #aPins do pins[#pins + 1] = aPins[i] end
        end
        if SafeTable(ePins) then
            for i = 1, #ePins do pins[#pins + 1] = ePins[i] end
        end
        return (aFull or "") .. "  ·  " .. (eFull or ""), (aShort or "") .. " / " .. (eShort or ""), pins
    elseif req >= 125 or eff >= 145 then
        return ExtractTierLoc(fLoc.expert or fLoc.capital, self.isFR)
    end
    return ExtractTierLoc(fLoc.capital or fLoc.expert, self.isFR)
end

function CT:GetRankUpgradeAlert(profName, parentName, curRank, maxRank)
    if not curRank or not maxRank or maxRank <= 0 then return nil end
    local loc = FindProfessionEntry(self.TrainerLocations, profName, parentName)
    local fac = GetPlayerFactionKey()
    local fLoc = SafeTable(loc) and (SafeTable(loc[fac]) and loc[fac] or loc.Alliance or loc.Horde) or nil
    for _, up in ipairs(self.RankUpgrades or {}) do
        if maxRank <= up.maxCap and curRank >= up.learnAt then
            local where = up.hint
            local whereShort = nil
            local pins = nil
            if SafeTable(fLoc) then
                local tierObj = fLoc.capital
                if up.maxCap == 150 then
                    tierObj = fLoc.expert or fLoc.capital
                elseif up.maxCap == 225 then
                    tierObj = fLoc.artisan or fLoc.expert or fLoc.capital
                end
                local tFull, tShort, tPins = ExtractTierLoc(tierObj, self.isFR)
                if tFull then where = tFull end
                whereShort = tShort
                pins = tPins
            end
            return {
                nextRank = up.nextRank,
                where = where,
                whereShort = whereShort,
                pins = pins,
                urgent = (curRank >= up.maxCap - 5)
            }
        end
    end
    return nil
end

function CT:GetGuideStep(profName, parentName, curRank)
    if not curRank then return nil end
    local list = FindProfessionEntry(self.GuideBrackets, profName, parentName)
    if not list then return nil end
    for i = 1, #list do
        local step = list[i]
        if curRank >= step.min and curRank < step.max then
            if step.itemID and self.IsOneOffToolRecipe and self:IsOneOffToolRecipe(step.itemID, NormalizeText(step.recipe)) then
                local _, _, haveTotal = 0, 0, 0
                if self.GetItemStockBreakdown then
                    _, _, haveTotal = self:GetItemStockBreakdown(step.itemID, step.recipe)
                elseif self.GetItemCountInBags then
                    haveTotal = self:GetItemCountInBags(step.itemID, step.recipe)
                end
                if SafeNum(haveTotal, 0) > 0 and list[i + 1] then
                    return list[i + 1]
                end
            end
            return step
        end
    end
    if curRank < 300 then
        return list[#list]
    end
    return nil
end

local function AcquirePoolRecord(pool, counterKey)
    SCAN_STATE[counterKey] = SCAN_STATE[counterKey] + 1
    local idx = SCAN_STATE[counterKey]
    local rec = pool[idx]
    if not rec then
        rec = { reagents = {}, reagentObjs = {} }
        pool[idx] = rec
    else
        local rg = rec.reagents or {}
        local ro = rec.reagentObjs or {}
        tblWipe(rg)
        tblWipe(rec)
        rec.reagents = rg
        rec.reagentObjs = ro
    end
    return rec
end

local function AppendReagentEntry(rec, itemID, qty, name)
    local idx = #rec.reagents + 1
    local obj = rec.reagentObjs[idx]
    if not obj then
        obj = {}
        rec.reagentObjs[idx] = obj
    end
    obj.itemID = itemID
    obj.qty = math.max(1, SafeNum(qty, 1))
    obj.name = SafeStr(name) or ""
    obj.normName = NormalizeText(name)
    rec.reagents[idx] = obj
end

local function NormalizeEnchantKey(raw)
    local n = NormalizeText(raw)
    if n == "" then return "" end
    n = string.gsub(n, "^ench de ", "enchantement de ")
    n = string.gsub(n, "^ench d ", "enchantement d ")
    return n
end

local scanTooltip = nil
local function GetScanTooltip()
    if scanTooltip then return scanTooltip end
    if not CreateFrame then return nil end
    local ok, tip = pcall(CreateFrame, "GameTooltip", "CraftThisScanTooltip", nil, "GameTooltipTemplate")
    if ok and tip then
        if tip.SetOwner and WorldFrame then
            pcall(tip.SetOwner, tip, WorldFrame, "ANCHOR_NONE")
        end
        scanTooltip = tip
    end
    return scanTooltip
end

local function StripTooltipCodes(txt)
    txt = SafeStr(txt, "")
    if txt == "" then return "" end
    txt = string.gsub(txt, "|c%x%x%x%x%x%x%x%x", "")
    txt = string.gsub(txt, "|r", "")
    txt = string.gsub(txt, "\194\160", " ")
    txt = string.gsub(txt, "^%s+", "")
    txt = string.gsub(txt, "%s+$", "")
    return txt
end

local function ResolveItemIDByName(rawName, nameToIDMap)
    if not rawName or rawName == "" then return nil end
    local norm = NormalizeText(rawName)
    if nameToIDMap and nameToIDMap[norm] then
        return nameToIDMap[norm]
    end
    if C_Item and C_Item.GetItemInfoInstant then
        local ok, id = pcall(C_Item.GetItemInfoInstant, rawName)
        if ok and SafeNum(id, 0) > 0 then
            return SafeNum(id, nil)
        end
    end
    if GetItemInfo then
        local ok, _, link = pcall(GetItemInfo, rawName)
        if ok and link then
            local id = ParseItemIDFromLink(link)
            if id and id > 0 then return id end
        end
    end
    return nil
end

local function ParseTrainerServiceTooltip(serviceIdx)
    local outID = nil
    if GetTrainerServiceItemLink then
        local okL, link = pcall(GetTrainerServiceItemLink, serviceIdx)
        if okL and link then
            outID = ParseItemIDFromLink(link)
        end
    end

    local reags = {}
    local matsParts = {}
    local tip = GetScanTooltip()
    if tip and tip.SetTrainerService then
        if tip.SetOwner and WorldFrame then
            pcall(tip.SetOwner, tip, WorldFrame, "ANCHOR_NONE")
        end
        if tip.ClearLines then pcall(tip.ClearLines, tip) end
        local okSet = pcall(tip.SetTrainerService, tip, serviceIdx)
        if okSet then
            if (not outID or outID <= 0) and tip.GetItem then
                local okIt, _, itLink = pcall(tip.GetItem, tip)
                if okIt and itLink then
                    outID = ParseItemIDFromLink(itLink)
                end
            end
            local numLines = (tip.NumLines and tip:NumLines()) or 0
            for l = 1, math.min(numLines, 15) do
                local fs = _G["CraftThisScanTooltipTextLeft" .. l]
                local rawLine = fs and fs.GetText and fs:GetText() or nil
                local clean = StripTooltipCodes(rawLine)
                if clean ~= "" then
                    local listStr = nil
                    if type(SPELL_REAGENTS) == "string" and SPELL_REAGENTS ~= "" then
                        local prefix = StripTooltipCodes(SPELL_REAGENTS)
                        if prefix ~= "" and string.sub(clean, 1, #prefix) == prefix then
                            listStr = string.gsub(string.sub(clean, #prefix + 1), "^%s*:%s*", "")
                        end
                    end
                    if not listStr or listStr == "" then
                        listStr = string.match(clean, "^[Cc]omposants%s*:%s*(.+)$")
                            or string.match(clean, "^[Rr]eagents%s*:%s*(.+)$")
                            or string.match(clean, "^[Rr]eagenzien%s*:%s*(.+)$")
                            or string.match(clean, "^[Cc]omponentes%s*:%s*(.+)$")
                            or string.match(clean, "^[Rr]eagentes%s*:%s*(.+)$")
                    end
                    if listStr and listStr ~= "" then
                        for token in string.gmatch(listStr, "([^,]+)") do
                            local tok = StripTooltipCodes(token)
                            if tok ~= "" then
                                local rName, qtyStr = string.match(tok, "^(.-)%s*%((%d+)%)%s*$")
                                local qty = 1
                                if rName and rName ~= "" then
                                    qty = math.max(1, tonumber(qtyStr) or 1)
                                else
                                    local qPrefix, nRest = string.match(tok, "^(%d+)%s*[xX]?%s+(.+)$")
                                    if qPrefix and nRest and nRest ~= "" then
                                        qty = math.max(1, tonumber(qPrefix) or 1)
                                        rName = nRest
                                    else
                                        rName = tok
                                    end
                                end
                                rName = StripTooltipCodes(rName)
                                if rName ~= "" then
                                    reags[#reags + 1] = {
                                        name = rName,
                                        qty = qty,
                                        id = ResolveItemIDByName(rName, nil)
                                    }
                                    matsParts[#matsParts + 1] = qty .. "x " .. rName
                                end
                            end
                        end
                        break
                    end
                end
            end
        end
    end

    return outID, reags, table.concat(matsParts, ", ")
end

local function GetLearnedMap(self, normProf, normParent)
    local key = (normProf and normProf ~= "") and normProf or normParent or "default"
    local entry = SCAN_STATE.learnedCache[key]
    if not entry then
        entry = { byID = {}, byName = {} }
        SCAN_STATE.learnedCache[key] = entry
        if normParent and normParent ~= "" and normParent ~= key then
            SCAN_STATE.learnedCache[normParent] = entry
        end
    end
    local charKey = self.GetCharacterKey and self:GetCharacterKey() or nil
    if charKey and self.db then
        self.db.learnedRecipes = SafeTable(self.db.learnedRecipes) and self.db.learnedRecipes or {}
        self.db.learnedRecipes[charKey] = SafeTable(self.db.learnedRecipes[charKey]) and self.db.learnedRecipes[charKey] or {}
        local pMap = self.db.learnedRecipes[charKey][key]
        if not SafeTable(pMap) then
            pMap = { byID = {}, byName = {} }
            self.db.learnedRecipes[charKey][key] = pMap
        else
            pMap.byID = SafeTable(pMap.byID) and pMap.byID or {}
            pMap.byName = SafeTable(pMap.byName) and pMap.byName or {}
        end
        entry.persisted = pMap
    end
    return entry
end

local function PurgeTrainerCacheEntry(self, normKey, normName, itemID)
    if not normKey or normKey == "" or not self.db or not SafeTable(self.db.trainerCache) then return end
    local tMap = self.db.trainerCache[normKey]
    if not SafeTable(tMap) then return end
    if normName and normName ~= "" and tMap[normName] then
        tMap[normName] = nil
    end
    if itemID and itemID > 0 then
        for k, srv in pairs(tMap) do
            if SafeTable(srv) and SafeNum(srv.itemID, 0) == itemID then
                tMap[k] = nil
            end
        end
    end
end

local function RecordLearnedRecipe(self, learnedMap, normProf, normParent, itemID, rawName)
    if not learnedMap then return end
    local pMap = learnedMap.persisted
    local iid = SafeNum(itemID, 0)
    if iid > 0 then
        learnedMap.byID[iid] = true
        if pMap then pMap.byID[iid] = true end
    end
    local k1 = NormalizeEnchantKey(rawName)
    local k2 = NormalizeText(rawName)
    if k1 ~= "" then
        learnedMap.byName[k1] = true
        if pMap then pMap.byName[k1] = true end
    end
    if k2 ~= "" then
        learnedMap.byName[k2] = true
        if pMap then pMap.byName[k2] = true end
    end
    PurgeTrainerCacheEntry(self, normProf, k1, iid)
    if normParent and normParent ~= "" and normParent ~= normProf then
        PurgeTrainerCacheEntry(self, normParent, k1, iid)
    end
end

local function IsKnownByMap(learnedMap, itemID, rawName)
    if not learnedMap then return false end
    local pMap = learnedMap.persisted
    local iid = SafeNum(itemID, 0)
    if iid > 0 then
        if learnedMap.byID[iid] or (pMap and pMap.byID[iid]) then
            return true
        end
    end
    local k1 = NormalizeEnchantKey(rawName)
    if k1 ~= "" and (learnedMap.byName[k1] or (pMap and pMap.byName[k1])) then
        return true
    end
    local k2 = NormalizeText(rawName)
    if k2 ~= "" and (learnedMap.byName[k2] or (pMap and pMap.byName[k2])) then
        return true
    end
    return false
end

local function InjectTrainerUnlearned(self, profName, parentName, curRank, primaryProb, learnedMap)
    local normProf = NormalizeText(profName)
    local normParent = NormalizeText(parentName)
    if ClassTrainerFrame and ClassTrainerFrame.IsShown and ClassTrainerFrame:IsShown() and self.ScanTrainerWindow then
        if not SCAN_STATE.trainerServices[normProf] and (normParent == "" or not SCAN_STATE.trainerServices[normParent]) then
            self:ScanTrainerWindow()
        end
    end

    local cacheMap = nil
    if self.db and SafeTable(self.db.trainerCache) then
        cacheMap = self.db.trainerCache[normProf] or (normParent ~= "" and self.db.trainerCache[normParent]) or nil
    end
    local liveList = SCAN_STATE.trainerServices[normProf] or (normParent ~= "" and SCAN_STATE.trainerServices[normParent]) or nil
    if not SafeTable(cacheMap) and not SafeTable(liveList) then return end

    local knownItemIDByName = {}
    for _, rec in pairs(SCAN_STATE.recipes) do
        local nk = NormalizeEnchantKey(rec.name)
        if rec.outputItemID and rec.outputItemID > 0 and nk ~= "" then
            knownItemIDByName[nk] = rec.outputItemID
        end
        if SafeTable(rec.reagents) then
            for j = 1, #rec.reagents do
                local rg = rec.reagents[j]
                if rg and rg.itemID and rg.itemID > 0 and rg.normName and rg.normName ~= "" then
                    knownItemIDByName[rg.normName] = rg.itemID
                end
            end
        end
    end

    local seenUnlearnedID = {}
    local seenUnlearnedName = {}
    for i = 1, #SCAN_STATE.unlearned do
        local u = SCAN_STATE.unlearned[i]
        if u then
            if u.outputItemID and u.outputItemID > 0 then
                seenUnlearnedID[u.outputItemID] = true
            end
            local uk = NormalizeEnchantKey(u.name)
            if uk ~= "" then
                seenUnlearnedName[uk] = true
            end
        end
    end

    local merged = {}
    if SafeTable(cacheMap) then
        for k, srv in pairs(cacheMap) do
            if SafeTable(srv) then
                merged[k] = srv
            end
        end
    end
    if SafeTable(liveList) then
        for i = 1, #liveList do
            local srv = liveList[i]
            if SafeTable(srv) and srv.normName then
                merged[srv.normName] = srv
            end
        end
    end

    for _, srv in pairs(merged) do
        local sName = SafeStr(srv.name, "")
        local reqRank = SafeNum(srv.reqRank, 0)
        local iid = SafeNum(srv.itemID, 0)
        local kName = NormalizeEnchantKey(sName)
        if sName ~= "" and reqRank > 0 and reqRank <= curRank and curRank < (reqRank + 28) then
            local isLearned = IsKnownByMap(learnedMap, iid, sName)
            local isSeen = (iid > 0 and seenUnlearnedID[iid]) or (kName ~= "" and seenUnlearnedName[kName])
            if not isLearned and not isSeen then
                local gainProb = 0.25
                if curRank <= (reqRank + 15) then
                    gainProb = 1.0
                elseif curRank <= (reqRank + 24) then
                    gainProb = 0.60
                end

                if gainProb >= primaryProb and (gainProb >= 1.0 or (gainProb >= 0.60 and (primaryProb <= 0.25 or reqRank >= (curRank - 15)))) then
                    local skipTool = false
                    if self.IsOneOffToolRecipe and self:IsOneOffToolRecipe(iid > 0 and iid or nil, kName) then
                        local _, _, haveTotal = 0, 0, 0
                        if self.GetItemStockBreakdown then
                            _, _, haveTotal = self:GetItemStockBreakdown(iid > 0 and iid or nil, sName)
                        end
                        if SafeNum(haveTotal, 0) > 0 then
                            skipTool = true
                        end
                    end

                    if not skipTool then
                        local uRec = AcquirePoolRecord(SCAN_STATE.unlearnedPool, "unlearnedUsed")
                        uRec.index = nil
                        uRec.name = sName
                        uRec.outputItemID = iid > 0 and iid or nil
                        uRec.outputQty = 1
                        uRec.reqSkill = reqRank
                        uRec.gainProb = gainProb
                        uRec.sourceKind = "TRAINER"
                        uRec.source = ((CT.isZH and "训练师 (" or (self.isFR and "Maître (" or "Trainer ("))) .. reqRank .. ")"
                        uRec.mats = SafeStr(srv.mats, "")

                        local totalReag = 0
                        if SafeTable(srv.reagents) and #srv.reagents > 0 then
                            for r = 1, #srv.reagents do
                                local rg = srv.reagents[r]
                                if SafeTable(rg) and rg.name then
                                    local rQty = math.max(1, SafeNum(rg.qty, 1))
                                    local rID = SafeNum(rg.id, nil) or ResolveItemIDByName(rg.name, knownItemIDByName)
                                    totalReag = totalReag + rQty
                                    AppendReagentEntry(uRec, rID, rQty, rg.name)
                                end
                            end
                        end
                        uRec.totalReagents = math.max(1, totalReag)
                        table.insert(SCAN_STATE.unlearned, uRec)
                    end
                end
            end
        end
    end
end

local function GetCachedModernSchematic(recipeID)
    local cached = SCAN_STATE.schematicCache[recipeID]
    if cached then
        if cached.matsSummary == "" and #cached.reagents > 0 and C_Item and C_Item.GetItemNameByID then
            local parts = nil
            for i = 1, #cached.reagents do
                local rg = cached.reagents[i]
                if rg.name == "" and rg.itemID then
                    local okN, nm = pcall(C_Item.GetItemNameByID, rg.itemID)
                    if okN and SafeStr(nm) and nm ~= "" then
                        rg.name = SafeStr(nm)
                        rg.normName = NormalizeText(rg.name)
                    end
                end
                if rg.name ~= "" then
                    parts = parts or {}
                    parts[#parts + 1] = rg.qty .. "x " .. rg.name
                end
            end
            if parts then
                cached.matsSummary = table.concat(parts, ", ")
            end
        end
        return cached
    end

    local entry = {
        outputItemID = nil,
        outputQty = 1,
        totalReagents = 0,
        reagents = {},
        matsSummary = ""
    }
    if C_TradeSkillUI and C_TradeSkillUI.GetRecipeSchematic then
        local ok, schematic = pcall(C_TradeSkillUI.GetRecipeSchematic, recipeID, false)
        if ok and SafeTable(schematic) then
            local outID = SafeNum(schematic.outputItemID, nil)
            entry.outputItemID = (outID and outID > 0) and outID or nil
            local qMin = SafeNum(schematic.quantityMin, 1)
            local qMax = SafeNum(schematic.quantityMax, qMin)
            entry.outputQty = math.max(1, math.floor((qMin + qMax) * 0.5))

            if SafeTable(schematic.reagentSlotSchematics) then
                local basicType = Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic
                local parts = {}
                for _, slot in ipairs(schematic.reagentSlotSchematics) do
                    if SafeTable(slot) and (basicType == nil or slot.reagentType == basicType or slot.required) then
                        local qty = math.max(1, SafeNum(slot.quantityRequired, 1))
                        local firstRg = SafeTable(slot.reagents) and SafeTable(slot.reagents[1]) and slot.reagents[1] or nil
                        local itemID = firstRg and SafeNum(firstRg.itemID, nil) or nil
                        if itemID and itemID <= 0 then itemID = nil end
                        local rName = SafeStr(slot.slotInfo and slot.slotInfo.slotText)
                        if (not rName or rName == "") and itemID and C_Item and C_Item.GetItemNameByID then
                            local okN, nm = pcall(C_Item.GetItemNameByID, itemID)
                            if okN then rName = SafeStr(nm) end
                        end
                        entry.totalReagents = entry.totalReagents + qty
                        entry.reagents[#entry.reagents + 1] = {
                            itemID = itemID,
                            qty = qty,
                            name = rName or "",
                            normName = NormalizeText(rName)
                        }
                        if rName and rName ~= "" then
                            parts[#parts + 1] = qty .. "x " .. rName
                        end
                    end
                end
                entry.matsSummary = table.concat(parts, ", ")
            end
        end
    end
    if entry.totalReagents <= 0 then
        entry.totalReagents = 1
    end
    SCAN_STATE.schematicCache[recipeID] = entry
    return entry
end

local function CheckModernToolMissing(api, recipeID)
    if not api.GetRecipeRequirements then return false end
    local ok, reqs = pcall(api.GetRecipeRequirements, recipeID)
    if not ok or not SafeTable(reqs) then return false end
    for i = 1, #reqs do
        local req = reqs[i]
        if SafeTable(req) and req.met == false then
            local nm = NormalizeText(SafeStr(req.name))
            if nm ~= "" and not ContainsAnyKeyword(nm, STATION_KEYWORDS) then
                return true
            end
        end
    end
    return false
end

local function MatchesGuideBracket(step, normRecName, outputItemID)
    if not step then return false end
    if outputItemID and step.itemID and outputItemID == step.itemID then
        return true
    end
    if not normRecName or normRecName == "" then return false end
    local g1 = NormalizeText(step.recipe)
    local g2 = NormalizeText(step.alt)
    local g3 = NormalizeText(step.altFR)
    if g1 ~= "" and (normRecName == g1 or string.find(normRecName, g1, 1, true)) then return true end
    if g2 ~= "" and (normRecName == g2 or string.find(normRecName, g2, 1, true)) then return true end
    if g3 ~= "" and (normRecName == g3 or string.find(normRecName, g3, 1, true)) then return true end
    return false
end

local function LocalizeGuideSource(self, src)
    src = SafeStr(src, "")
    if self.isFR or CT.isZH or src == "" then return src end
    local out = string.gsub(src, "Maître", "Trainer")
    out = string.gsub(out, "Vendeur", "Vendor")
    out = string.gsub(out, "Livre", "Book")
    out = string.gsub(out, "Quête", "Quest")
    out = string.gsub(out, "Butin", "Drop")
    return out
end

local function IsTrainerSourceString(src)
    local n = NormalizeText(src)
    if n == "" then return false end
    if string.find(n, "^maitre") or string.find(n, "^trainer") or string.find(n, "^entraineur") or string.find(n, "^instructeur") then
        return true
    end
    if string.find(n, "vendeur", 1, true) or string.find(n, "vendor", 1, true) or string.find(n, "livre", 1, true) or string.find(n, "book", 1, true) or string.find(n, "quete", 1, true) or string.find(n, "quest", 1, true) then
        return false
    end
    return string.find(n, "maitre", 1, true) ~= nil
        or string.find(n, "entraineur", 1, true) ~= nil
        or string.find(n, "instructeur", 1, true) ~= nil
        or string.find(n, "enseigne", 1, true) ~= nil
        or string.find(n, "trainer", 1, true) ~= nil
end

local function ExtractUnlearnedPlanInfo(self, api, recipeID, info, profName, parentName, curRank, outputItemID)
    local cachedSrc = SCAN_STATE.sourceCache[recipeID]
    if not cachedSrc then
        local rawSource = api.GetRecipeSourceText and select(2, pcall(api.GetRecipeSourceText, recipeID)) or nil
        local cleanSource = StripMarkup(rawSource)
        local normSource = NormalizeText(cleanSource)
        local reqSkill = SafeNum(info.unlockedRecipeLevel, nil)
        if reqSkill and reqSkill <= 0 then reqSkill = nil end

        if not reqSkill and api.GetRecipeRequirements then
            local okReq, reqs = pcall(api.GetRecipeRequirements, recipeID)
            if okReq and SafeTable(reqs) then
                for i = 1, #reqs do
                    local r = reqs[i]
                    if SafeTable(r) then
                        local txt = StripMarkup(r.name)
                        local num = tonumber(string.match(txt, "%((%d+)%)") or string.match(txt, "(%d+)"))
                        if num and num >= 1 and num <= 450 then
                            reqSkill = num
                            break
                        end
                    end
                end
            end
        end

        if not reqSkill and info.disabledReason then
            local disTxt = StripMarkup(SafeStr(info.disabledReason))
            local num = tonumber(string.match(disTxt, "%((%d+)%)") or string.match(disTxt, "(%d+)"))
            if num and num >= 1 and num <= 450 then
                reqSkill = num
            end
        end

        if not reqSkill and cleanSource ~= "" then
            local num = tonumber(string.match(cleanSource, "%((%d+)%)") or string.match(cleanSource, "(%d+)"))
            if num and num >= 1 and num <= 450 then
                reqSkill = num
            end
        end

        cachedSrc = {
            cleanSource = cleanSource,
            normSource = normSource,
            excluded = (normSource ~= "" and ContainsAnyKeyword(normSource, EXCLUDED_SOURCE_KEYWORDS)) or false,
            reqSkill = reqSkill
        }
        SCAN_STATE.sourceCache[recipeID] = cachedSrc
    end

    if cachedSrc.excluded then
        return nil, nil, nil, nil
    end

    local cleanSource = cachedSrc.cleanSource
    local normSource = cachedSrc.normSource
    local reqSkill = cachedSrc.reqSkill

    local normRec = NormalizeText(info.name)
    local brackets = FindProfessionEntry(self.GuideBrackets, profName, parentName)
    local matchedGuideStep = nil
    if SafeTable(brackets) then
        for i = 1, #brackets do
            local st = brackets[i]
            if MatchesGuideBracket(st, normRec, outputItemID) then
                matchedGuideStep = st
                if not reqSkill then
                    local sNum = tonumber(string.match(st.source or "", "%((%d+)%)"))
                    reqSkill = sNum or st.min
                end
                break
            end
        end
    end

    local isTrainerSrc = IsTrainerSourceString(cleanSource)
    if not reqSkill and isTrainerSrc and SafeNum(info.relativeDifficulty, 1) <= 1 and curRank and curRank > 0 then
        reqSkill = curRank
    end

    local L = self.L
    local displaySource = nil
    local sourceKind = "VENDOR"
    if matchedGuideStep and matchedGuideStep.source then
        displaySource = LocalizeGuideSource(self, matchedGuideStep.source)
        if IsTrainerSourceString(matchedGuideStep.source) then
            sourceKind = "TRAINER"
        end
    elseif normSource ~= "" then
        if string.find(normSource, "vendeur", 1, true) or string.find(normSource, "vendor", 1, true) or string.find(normSource, "marchand", 1, true) then
            displaySource = reqSkill and (L.SRC_VENDOR .. " (" .. reqSkill .. ")") or L.SRC_VENDOR
            sourceKind = "VENDOR"
        elseif string.find(normSource, "quete", 1, true) or string.find(normSource, "quest", 1, true) then
            displaySource = L.SRC_QUEST
            sourceKind = "VENDOR"
        elseif isTrainerSrc then
            displaySource = reqSkill and (L.SRC_TRAINER .. " (" .. reqSkill .. ")") or L.SRC_TRAINER
            sourceKind = "TRAINER"
        end
    elseif reqSkill then
        displaySource = L.SRC_TRAINER .. " (" .. reqSkill .. ")"
        sourceKind = "TRAINER"
    end

    if not reqSkill or not displaySource then
        return nil, nil, nil, nil
    end
    return reqSkill, displaySource, matchedGuideStep, sourceKind
end

local function EstimateGuideStepCost(self, step, isMining, pointsNeeded)
    if not step then return 999999 end
    local mats = SafeStr(step.mats) or ""
    local cost = 0
    local found = false
    for qtyStr, itemLabel in string.gmatch(mats, "(%d+)x%s*([^,(]+)") do
        local qty = math.max(1, tonumber(qtyStr) or 1)
        local w = self.GetReagentBaseWeight and self:GetReagentBaseWeight(nil, itemLabel) or 1.0
        cost = cost + (qty * w)
        found = true
    end
    if not found then
        cost = 2.0
    end
    if isMining then
        cost = math.min(cost, 1.0)
    end
    return cost * 0.90
end

local function IsStepLearned(step, learnedMap)
    if not step then return false end
    if IsKnownByMap(learnedMap, step.itemID, step.recipe) then return true end
    if step.alt and IsKnownByMap(learnedMap, nil, step.alt) then return true end
    if step.altFR and IsKnownByMap(learnedMap, nil, step.altFR) then return true end
    if CT.isZH and step.recipeZH and IsKnownByMap(learnedMap, nil, step.recipeZH) then return true end
    for _, r in pairs(SCAN_STATE.recipes) do
        if MatchesGuideBracket(step, NormalizeText(r.name), r.outputItemID) then
            return true
        end
    end
    return false
end

local function GetStepMaxGainProbInRecipes(step)
    if not step then return nil end
    local maxProb = nil
    for _, r in pairs(SCAN_STATE.recipes) do
        if MatchesGuideBracket(step, NormalizeText(r.name), r.outputItemID) then
            local p = SafeNum(r.gainProb, 0)
            if not maxProb or p > maxProb then
                maxProb = p
            end
        end
    end
    return maxProb
end

local function BuildScanResult(self, profName, parentName, curRank, maxRank, isCraft, isModern)
    profName = SafeStr(profName)
    parentName = SafeStr(parentName)
    curRank = SafeNum(curRank, 0)
    maxRank = SafeNum(maxRank, 0)
    if not profName or profName == "" or profName == "UNKNOWN" or maxRank <= 0 then
        return nil
    end

    local normProf = NormalizeText(profName)
    local normParent = NormalizeText(parentName)
    local learnedMap = GetLearnedMap(self, normProf, normParent)
    for _, rec in pairs(SCAN_STATE.recipes) do
        RecordLearnedRecipe(self, learnedMap, normProf, normParent, rec.outputItemID, rec.name)
    end

    local allBrackets = FindProfessionEntry(self.GuideBrackets, profName, parentName)
    local rawGuideStep = self:GetGuideStep(profName, parentName, curRank)
    local guideStep = rawGuideStep
    if guideStep and SafeTable(allBrackets) and curRank < maxRank then
        local gProb = GetStepMaxGainProbInRecipes(guideStep)
        if gProb ~= nil and gProb <= 0 then
            local replacement = nil
            for i = 1, #allBrackets do
                local st = allBrackets[i]
                if st and st.max > curRank and st ~= guideStep then
                    local stProb = GetStepMaxGainProbInRecipes(st)
                    if stProb and stProb > 0 then
                        replacement = st
                        if stProb >= 0.60 then
                            break
                        end
                    end
                end
            end
            if replacement then
                guideStep = replacement
            end
        end
    end

    local bracketMax = (rawGuideStep and rawGuideStep.max) or (guideStep and guideStep.max)
    local targetGoal = bracketMax or math.min(maxRank, (math.floor(curRank / 5) + 1) * 5)
    if targetGoal <= curRank then
        targetGoal = math.min(maxRank, curRank + 5)
    end
    local pointsNeeded = math.max(1, targetGoal - curRank)

    local isMining = false
    if self.PrepareProfessionEconomy then
        isMining = self:PrepareProfessionEconomy(profName, parentName, SCAN_STATE.recipes, SCAN_STATE.unlearned)
    end

    local bestGuideKey, bestKey, secondKey = nil, nil, nil
    local guideStepLearned = IsStepLearned(guideStep, learnedMap)
    local bestCost, secondCost = 999999, 999999

    for key, rec in pairs(SCAN_STATE.recipes) do
        local normName = NormalizeText(rec.name)
        local isGuideMatch = MatchesGuideBracket(guideStep, normName, rec.outputItemID)
        rec.isGuideMatch = isGuideMatch
        if isGuideMatch then
            guideStepLearned = true
        end

        if curRank < maxRank and self.EvaluateRecipeEconomy then
            self:EvaluateRecipeEconomy(rec, isMining, pointsNeeded)
        else
            rec.estCrafts = 0
            rec.costPerPoint = 999999
        end

        if isGuideMatch and rec.gainProb > 0 and curRank < maxRank and not bestGuideKey then
            bestGuideKey = key
        end

        if rec.gainProb > 0 and not rec.hasCooldown and curRank < maxRank and rec.costPerPoint < 900000 then
            local c = rec.costPerPoint
            if c < bestCost - 0.001 or (math.abs(c - bestCost) <= 0.001 and rec.numAvail > (SCAN_STATE.recipes[bestKey] and SCAN_STATE.recipes[bestKey].numAvail or 0)) then
                secondCost = bestCost
                secondKey = bestKey
                bestCost = c
                bestKey = key
            elseif c < secondCost then
                secondCost = c
                secondKey = key
            end
        end
    end

    local primaryKey = bestKey
    local altKey = secondKey
    local primaryRec = primaryKey and SCAN_STATE.recipes[primaryKey] or nil
    local primaryProb = primaryRec and SafeNum(primaryRec.gainProb, 0) or 0

    if curRank < maxRank then
        InjectTrainerUnlearned(self, profName, parentName, curRank, primaryProb, learnedMap)
    end

    local bestTrainerUnlearned, bestVendorUnlearned = nil, nil
    local bestTrainerCost, bestVendorCost = 999999, 999999
    local bestTrainerProb = 0
    if curRank < maxRank then
        for i = 1, #SCAN_STATE.unlearned do
            local u = SCAN_STATE.unlearned[i]
            if u then
                local uNorm = NormalizeText(u.name)
                u.isGuideMatch = MatchesGuideBracket(guideStep, uNorm, u.outputItemID)
                local alreadyKnown = IsKnownByMap(learnedMap, u.outputItemID, u.name) or (u.isGuideMatch and guideStepLearned)
                if not alreadyKnown then
                    if self.EvaluateRecipeEconomy then
                        self:EvaluateRecipeEconomy(u, isMining, pointsNeeded)
                    end
                    if u.costPerPoint and u.costPerPoint < 900000 then
                        if u.sourceKind == "TRAINER" then
                            local uProb = SafeNum(u.gainProb, 0)
                            if uProb >= primaryProb then
                                local isBetterTier = (uProb >= 1.0 and bestTrainerProb < 1.0)
                                local isSameOrOpenTier = (uProb >= 1.0 or bestTrainerProb < 1.0)
                                if isBetterTier or (isSameOrOpenTier and u.costPerPoint < bestTrainerCost) then
                                    bestTrainerCost = u.costPerPoint
                                    bestTrainerProb = uProb
                                    bestTrainerUnlearned = u
                                end
                            end
                        else
                            if u.costPerPoint < bestVendorCost then
                                bestVendorCost = u.costPerPoint
                                bestVendorUnlearned = u
                            end
                        end
                    end
                end
            end
        end
    end

    local trainerPlan = nil
    local vendorPlan = nil
    local upcomingTrainerPlan = nil
    local isPrimaryWeak = (not primaryRec) or (primaryProb <= 0.25)
    local trainerThreshold = primaryRec and (primaryRec.costPerPoint * 0.95) or 999999
    local vendorThreshold = primaryRec and (primaryRec.costPerPoint * 0.80) or 999999

    local nextUnlockedTrainerStep = nil
    local nextUnlockedProb = 0
    if SafeTable(allBrackets) and curRank < maxRank then
        for i = 1, #allBrackets do
            local st = allBrackets[i]
            if st and st ~= guideStep and st.min <= (curRank + 15) and st.max > curRank and IsTrainerSourceString(st.source) then
                local stReq = tonumber(string.match(st.source or "", "%((%d+)%)")) or st.min
                local deltaReq = curRank - stReq
                if stReq <= curRank and ((stReq == 1 and curRank < 45) or deltaReq < 25) then
                    local stProb = (deltaReq <= 15) and 1.0 or 0.60
                    if stProb >= primaryProb then
                        local skipTool = false
                        if st.itemID and self.IsOneOffToolRecipe and self:IsOneOffToolRecipe(st.itemID, NormalizeText(st.recipe)) then
                            local _, _, haveTotal = 0, 0, 0
                            if self.GetItemStockBreakdown then
                                _, _, haveTotal = self:GetItemStockBreakdown(st.itemID, st.recipe)
                            end
                            if SafeNum(haveTotal, 0) > 0 then skipTool = true end
                        end
                        if not skipTool and not IsStepLearned(st, learnedMap) then
                            nextUnlockedTrainerStep = st
                            nextUnlockedProb = stProb
                            if st.min >= curRank then
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    if curRank < maxRank and not (primaryRec and primaryRec.isRequiredTool) then
        local useScannedTrainer = false
        if bestTrainerUnlearned then
            local uProb = SafeNum(bestTrainerUnlearned.gainProb, 0)
            if uProb >= primaryProb then
                if not primaryRec or isPrimaryWeak or bestTrainerUnlearned.costPerPoint < trainerThreshold then
                    useScannedTrainer = true
                elseif bestTrainerUnlearned.isGuideMatch and bestTrainerUnlearned.costPerPoint <= (primaryRec.costPerPoint * 1.15) then
                    useScannedTrainer = true
                elseif primaryProb < 1.0 and uProb >= 1.0 and bestTrainerUnlearned.costPerPoint <= (primaryRec.costPerPoint * 2.25) then
                    useScannedTrainer = true
                end
            end
        end

        if useScannedTrainer then
            trainerPlan = {
                recipeID = bestTrainerUnlearned.index,
                name = bestTrainerUnlearned.name,
                source = bestTrainerUnlearned.source,
                mats = bestTrainerUnlearned.mats or "",
                min = bestTrainerUnlearned.reqSkill or curRank,
                max = targetGoal,
                costPerPoint = bestTrainerUnlearned.costPerPoint,
                isTrainer = true
            }
        elseif bestTrainerUnlearned and SafeNum(bestTrainerUnlearned.gainProb, 0) >= 1.0 and SafeNum(bestTrainerUnlearned.reqSkill, 0) >= (curRank - 15) and bestTrainerUnlearned.costPerPoint <= (primaryRec.costPerPoint * 1.40) then
            upcomingTrainerPlan = {
                recipeID = bestTrainerUnlearned.index,
                name = bestTrainerUnlearned.name,
                source = bestTrainerUnlearned.source,
                mats = bestTrainerUnlearned.mats or "",
                min = bestTrainerUnlearned.reqSkill or curRank,
                max = targetGoal,
                costPerPoint = bestTrainerUnlearned.costPerPoint,
                isTrainer = true
            }
        elseif guideStep and not guideStepLearned and IsTrainerSourceString(guideStep.source) then
            local guideReq = tonumber(string.match(guideStep.source or "", "%((%d+)%)")) or guideStep.min
            local deltaReq = curRank - guideReq
            if guideReq <= curRank and ((guideReq == 1 and curRank < 45) or deltaReq < 25) then
                local guideProb = (deltaReq <= 15) and 1.0 or 0.60
                if guideProb >= primaryProb then
                    local gCost = EstimateGuideStepCost(self, guideStep, isMining, pointsNeeded)
                    if not primaryRec or isPrimaryWeak or gCost < trainerThreshold or (primaryProb < 1.0 and guideProb >= 1.0 and gCost <= (primaryRec.costPerPoint * 2.25)) then
                        trainerPlan = {
                            recipeID = nil,
                            name = (CT.isZH and (guideStep.recipeZH or guideStep.alt) or ((self.isFR or not guideStep.alt) and guideStep.recipe or guideStep.alt)),
                            source = LocalizeGuideSource(self, guideStep.source),
                            mats = (CT.isZH and (guideStep.matsZH or guideStep.mats or "") or (self.isFR and (guideStep.mats or "") or "")),
                            min = guideStep.min,
                            max = guideStep.max,
                            costPerPoint = gCost,
                            isTrainer = true
                        }
                    end
                end
            end
        elseif nextUnlockedTrainerStep then
            local nCost = EstimateGuideStepCost(self, nextUnlockedTrainerStep, isMining, pointsNeeded)
            local planObj = {
                recipeID = nil,
                name = (CT.isZH and (nextUnlockedTrainerStep.recipeZH or nextUnlockedTrainerStep.alt) or ((self.isFR or not nextUnlockedTrainerStep.alt) and nextUnlockedTrainerStep.recipe or nextUnlockedTrainerStep.alt)),
                source = LocalizeGuideSource(self, nextUnlockedTrainerStep.source),
                mats = (CT.isZH and (nextUnlockedTrainerStep.matsZH or nextUnlockedTrainerStep.mats or "") or (self.isFR and (nextUnlockedTrainerStep.mats or "") or "")),
                min = nextUnlockedTrainerStep.min,
                max = nextUnlockedTrainerStep.max,
                costPerPoint = nCost,
                isTrainer = true
            }
            if not primaryRec or primaryProb < 1.0 then
                trainerPlan = planObj
            elseif nextUnlockedProb >= 1.0 and nCost <= (primaryRec.costPerPoint * 1.40) then
                upcomingTrainerPlan = planObj
            end
        end

        if bestVendorUnlearned and (not primaryRec or bestVendorUnlearned.isGuideMatch or bestVendorUnlearned.costPerPoint < vendorThreshold) then
            vendorPlan = {
                recipeID = bestVendorUnlearned.index,
                name = bestVendorUnlearned.name,
                source = bestVendorUnlearned.source,
                mats = bestVendorUnlearned.mats or "",
                min = bestVendorUnlearned.reqSkill or curRank,
                max = targetGoal,
                costPerPoint = bestVendorUnlearned.costPerPoint,
                isTrainer = false
            }
        elseif guideStep and not guideStepLearned and not IsTrainerSourceString(guideStep.source) then
            local gCost = EstimateGuideStepCost(self, guideStep, isMining, pointsNeeded)
            if not primaryRec or isPrimaryWeak or gCost < vendorThreshold then
                vendorPlan = {
                    recipeID = nil,
                    name = (CT.isZH and (guideStep.recipeZH or guideStep.alt) or ((self.isFR or not guideStep.alt) and guideStep.recipe or guideStep.alt)),
                    source = LocalizeGuideSource(self, guideStep.source),
                    mats = (CT.isZH and (guideStep.matsZH or guideStep.mats or "") or (self.isFR and (guideStep.mats or "") or "")),
                    min = guideStep.min,
                    max = guideStep.max,
                    costPerPoint = gCost,
                    isTrainer = false
                }
            end
        end
    end

    if trainerPlan then
        local wFull, wShort, wPins = self:GetTrainerLocationForSkill(profName, parentName, trainerPlan.min, curRank)
        trainerPlan.where = wFull
        trainerPlan.whereShort = wShort
        trainerPlan.pins = wPins
    end
    if upcomingTrainerPlan then
        local wFull, wShort, wPins = self:GetTrainerLocationForSkill(profName, parentName, upcomingTrainerPlan.min, curRank)
        upcomingTrainerPlan.where = wFull
        upcomingTrainerPlan.whereShort = wShort
        upcomingTrainerPlan.pins = wPins
    end

    local res = {
        isCraft = isCraft,
        isModern = isModern,
        profName = profName,
        parentName = parentName,
        curRank = curRank,
        maxRank = maxRank,
        targetGoal = targetGoal,
        guideStep = guideStep,
        guideLearned = guideStepLearned,
        trainerPlan = trainerPlan,
        upcomingTrainerPlan = upcomingTrainerPlan,
        vendorPlan = vendorPlan,
        suggestedPlan = trainerPlan or vendorPlan or upcomingTrainerPlan,
        primaryIdx = primaryKey,
        altIdx = altKey,
        recipes = SCAN_STATE.recipes,
        rankAlert = self:GetRankUpgradeAlert(profName, parentName, curRank, maxRank)
    }
    if self.SyncProfessionCrossNeeds then
        self:SyncProfessionCrossNeeds(res)
    end
    if self.BuildQueueMapForState then
        self:BuildQueueMapForState(res)
    end
    return res
end

function CT:ScanModernProfession()
    local api = C_TradeSkillUI
    if not api or not api.GetRecipeInfo then return nil end

    tblWipe(SCAN_STATE.recipes)
    tblWipe(SCAN_STATE.unlearned)
    SCAN_STATE.poolUsed = 0
    SCAN_STATE.unlearnedUsed = 0

    local prof = api.GetChildProfessionInfo and api.GetChildProfessionInfo() or nil
    local baseProf = api.GetBaseProfessionInfo and api.GetBaseProfessionInfo() or nil
    if not SafeTable(prof) or SafeNum(prof.maxSkillLevel, 0) <= 0 then
        prof = SafeTable(baseProf) and baseProf or prof
    end

    local profName = SafeTable(prof) and SafeStr(prof.professionName) or nil
    local parentName = (SafeTable(prof) and SafeStr(prof.parentProfessionName)) or (SafeTable(baseProf) and SafeStr(baseProf.professionName)) or nil
    local curRank = SafeTable(prof) and SafeNum(prof.skillLevel, 0) or 0
    local maxRank = SafeTable(prof) and SafeNum(prof.maxSkillLevel, 0) or 0
    local filterSkillLine = SafeTable(prof) and SafeNum(prof.professionID, nil) or nil

    local ids = (api.GetFilteredRecipeIDs and api.GetFilteredRecipeIDs()) or (api.GetAllRecipeIDs and api.GetAllRecipeIDs())
    local firstRecipeID = nil

    if SafeTable(ids) and maxRank <= 0 then
        for i = 1, #ids do
            local rid = SafeNum(ids[i], nil)
            if rid then
                firstRecipeID = rid
                break
            end
        end
        if firstRecipeID and api.GetTradeSkillLineForRecipe and GetProfessions and GetProfessionInfo then
            local okLine, lineID, _, parentLineID = pcall(api.GetTradeSkillLineForRecipe, firstRecipeID)
            if okLine then
                if not filterSkillLine or filterSkillLine <= 0 then
                    filterSkillLine = SafeNum(lineID, nil) or SafeNum(parentLineID, nil)
                end
                local p1, p2, p3, p4, p5, p6 = GetProfessions()
                local slots = { p1, p2, p3, p4, p5, p6 }
                for s = 1, 6 do
                    local idx = slots[s]
                    if idx then
                        local name, _, rank, mRank, _, _, skillLine = GetProfessionInfo(idx)
                        if name and skillLine and (skillLine == lineID or skillLine == parentLineID) then
                            profName = SafeStr(name) or profName
                            curRank = SafeNum(rank, 0)
                            maxRank = SafeNum(mRank, 0)
                            if not filterSkillLine or filterSkillLine <= 0 then
                                filterSkillLine = SafeNum(skillLine, nil)
                            end
                            break
                        end
                    end
                end
            end
        end
    end

    if SafeTable(ids) then
        local brackets = FindProfessionEntry(self.GuideBrackets, profName, parentName)
        local lineCache = nil
        if filterSkillLine and filterSkillLine > 0 then
            lineCache = SCAN_STATE.skillLineCache[filterSkillLine]
            if not lineCache then
                lineCache = {}
                SCAN_STATE.skillLineCache[filterSkillLine] = lineCache
            end
        end
        for i = 1, #ids do
            local recipeID = SafeNum(ids[i], nil)
            if recipeID then
                local inLine = true
                if lineCache and api.IsRecipeInSkillLine then
                    local cachedInLine = lineCache[recipeID]
                    if cachedInLine == nil then
                        local okLine, resLine = pcall(api.IsRecipeInSkillLine, recipeID, filterSkillLine)
                        cachedInLine = (not okLine or resLine ~= false) and true or false
                        lineCache[recipeID] = cachedInLine
                    end
                    inLine = cachedInLine
                end
                if inLine then
                    local okInfo, info = pcall(api.GetRecipeInfo, recipeID)
                    if okInfo and SafeTable(info) and not info.isDummyRecipe and not info.isRecraft and not info.isSalvageRecipe and not info.isGatheringRecipe then
                        local rName = SafeStr(info.name)
                        if rName and rName ~= "" then
                            if info.learned ~= false then
                                local relDiff = SafeNum(info.relativeDifficulty, 3)
                                local gainProb = DIFF_WEIGHT[relDiff] or 0
                                local cooldown = (gainProb > 0 and api.GetRecipeCooldown and select(2, pcall(api.GetRecipeCooldown, recipeID))) or 0
                                local hasCooldown = SafeNum(cooldown, 0) > 0
                                local schem = GetCachedModernSchematic(recipeID)
                                local rec = AcquirePoolRecord(SCAN_STATE.pool, "poolUsed")
                                rec.index = recipeID
                                rec.name = rName
                                rec.gainProb = gainProb
                                rec.numAvail = SafeNum(info.numAvailable, 0)
                                rec.totalReagents = schem.totalReagents
                                rec.outputItemID = schem.outputItemID
                                rec.outputQty = schem.outputQty
                                rec.hasCooldown = hasCooldown
                                rec.missingTool = (gainProb > 0) and CheckModernToolMissing(api, recipeID) or false
                                for r = 1, #schem.reagents do
                                    rec.reagents[r] = schem.reagents[r]
                                end
                                SCAN_STATE.recipes[recipeID] = rec
                            elseif curRank > 0 and curRank < maxRank and not (self.db and self.db.onlyKnown) then
                                local unlockedLvl = SafeNum(info.unlockedRecipeLevel, 0)
                                local worthChecking = (unlockedLvl > 0 and unlockedLvl <= curRank and (curRank - unlockedLvl) <= 30)
                                if not worthChecking and SafeTable(brackets) then
                                    local normRec = NormalizeText(rName)
                                    for b = 1, #brackets do
                                        local st = brackets[b]
                                        if st and st.min <= (curRank + 15) and st.max > curRank and MatchesGuideBracket(st, normRec, nil) then
                                            worthChecking = true
                                            break
                                        end
                                    end
                                end
                                if worthChecking then
                                    local cooldown = api.GetRecipeCooldown and select(2, pcall(api.GetRecipeCooldown, recipeID)) or 0
                                    if SafeNum(cooldown, 0) <= 0 then
                                        local schem = GetCachedModernSchematic(recipeID)
                                        local reqSkill, displaySource, matchedStep, sourceKind = ExtractUnlearnedPlanInfo(self, api, recipeID, info, profName, parentName, curRank, schem.outputItemID)
                                        local sKind = sourceKind or "TRAINER"
                                        local maxSpan = 28
                                        if sKind ~= "TRAINER" then
                                            maxSpan = matchedStep and math.max(35, (matchedStep.max - matchedStep.min) + 15) or 35
                                        elseif reqSkill == 1 then
                                            maxSpan = 45
                                        end
                                        if reqSkill and reqSkill <= curRank and (curRank - reqSkill) < maxSpan then
                                            local uRec = AcquirePoolRecord(SCAN_STATE.unlearnedPool, "unlearnedUsed")
                                            local delta = curRank - reqSkill
                                            uRec.index = recipeID
                                            uRec.name = rName
                                            uRec.unlearned = true
                                            uRec.reqSkill = reqSkill
                                            uRec.source = displaySource
                                            uRec.sourceKind = sKind
                                            uRec.mats = (schem.matsSummary ~= "" and schem.matsSummary) or (matchedStep and matchedStep.mats) or ""
                                            uRec.gainProb = (delta <= 15) and 1.0 or ((delta <= 24) and 0.60 or 0.25)
                                            uRec.numAvail = 0
                                            uRec.totalReagents = schem.totalReagents
                                            uRec.outputItemID = schem.outputItemID
                                            uRec.outputQty = schem.outputQty
                                            uRec.hasCooldown = false
                                            for r = 1, #schem.reagents do
                                                uRec.reagents[r] = schem.reagents[r]
                                            end
                                            SCAN_STATE.unlearned[#SCAN_STATE.unlearned + 1] = uRec
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return BuildScanResult(self, profName, parentName, curRank, maxRank, false, true)
end

function CT:ScanClassicProfession(isCraftFrame)
    local profName, curRank, maxRank = nil, 0, 0
    if isCraftFrame then
        if not GetCraftDisplaySkillLine then return nil end
        profName, curRank, maxRank = GetCraftDisplaySkillLine()
    else
        if not GetTradeSkillLine then return nil end
        profName, curRank, maxRank = GetTradeSkillLine()
    end

    tblWipe(SCAN_STATE.recipes)
    tblWipe(SCAN_STATE.unlearned)
    SCAN_STATE.poolUsed = 0
    SCAN_STATE.unlearnedUsed = 0

    local numSkills = isCraftFrame and (GetNumCrafts and GetNumCrafts() or 0) or (GetNumTradeSkills and GetNumTradeSkills() or 0)
    numSkills = SafeNum(numSkills, 0)

    for i = 1, numSkills do
        local sName, sType, numAvail = nil, nil, 0
        if isCraftFrame then
            local n, _, t, na = GetCraftInfo(i)
            sName, sType, numAvail = SafeStr(n), SafeStr(t), SafeNum(na, 0)
        else
            local n, t, na = GetTradeSkillInfo(i)
            sName, sType, numAvail = SafeStr(n), SafeStr(t), SafeNum(na, 0)
        end
        if sName and sType and sType ~= "header" and sType ~= "subheader" then
            local rec = AcquirePoolRecord(SCAN_STATE.pool, "poolUsed")
            local outLink = isCraftFrame and (GetCraftItemLink and GetCraftItemLink(i)) or (GetTradeSkillItemLink and GetTradeSkillItemLink(i))
            local outID = ParseItemIDFromLink(outLink)
            local cooldown = (not isCraftFrame and GetTradeSkillCooldown and GetTradeSkillCooldown(i)) or 0
            local minMade = (not isCraftFrame and GetTradeSkillNumMade and GetTradeSkillNumMade(i)) or 1

            local totalReagents = 0
            local numReag = isCraftFrame and (GetCraftNumReagents and GetCraftNumReagents(i) or 0) or (GetTradeSkillNumReagents and GetTradeSkillNumReagents(i) or 0)
            numReag = SafeNum(numReag, 0)
            for r = 1, numReag do
                local rName, rCount, rLink = nil, 1, nil
                if isCraftFrame and GetCraftReagentInfo then
                    rName, _, rCount = GetCraftReagentInfo(i, r)
                    rLink = GetCraftReagentItemLink and GetCraftReagentItemLink(i, r)
                elseif not isCraftFrame and GetTradeSkillReagentInfo then
                    rName, _, rCount = GetTradeSkillReagentInfo(i, r)
                    rLink = GetTradeSkillReagentItemLink and GetTradeSkillReagentItemLink(i, r)
                end
                local qty = math.max(1, SafeNum(rCount, 1))
                totalReagents = totalReagents + qty
                AppendReagentEntry(rec, ParseItemIDFromLink(rLink), qty, rName)
            end
            if totalReagents <= 0 then totalReagents = 1 end

            rec.index = i
            rec.name = sName
            rec.gainProb = DIFF_WEIGHT[sType] or 0
            rec.numAvail = numAvail
            rec.totalReagents = totalReagents
            rec.outputItemID = outID
            rec.outputQty = math.max(1, SafeNum(minMade, 1))
            rec.hasCooldown = SafeNum(cooldown, 0) > 0
            rec.missingTool = false
            SCAN_STATE.recipes[i] = rec
        end
    end

    return BuildScanResult(self, profName, nil, curRank, maxRank, isCraftFrame, false)
end

function CT:ScanTrainerWindow()
    if not GetNumTrainerServices or not GetTrainerServiceInfo then return end
    local okNum, numServices = pcall(GetNumTrainerServices)
    numServices = okNum and SafeNum(numServices, 0) or 0
    if numServices <= 0 then return end

    if self.db and not SafeTable(self.db.trainerCache) then
        self.db.trainerCache = {}
    end

    local touchedSkills = {}
    for i = 1, numServices do
        local okInfo, sName, sKind, _, _, _, sCat = pcall(GetTrainerServiceInfo, i)
        sName = okInfo and SafeStr(sName, "") or ""
        sKind = okInfo and SafeStr(sKind, "") or ""
        sCat = okInfo and SafeStr(sCat, "") or ""
        if sName ~= "" and sKind ~= "header" and sCat ~= "header" and GetTrainerServiceSkillReq then
            local okReq, reqSkill, reqRank = pcall(GetTrainerServiceSkillReq, i)
            reqSkill = okReq and SafeStr(reqSkill, "") or ""
            reqRank = okReq and SafeNum(reqRank, 0) or 0
            local normSkill = NormalizeText(reqSkill)
            if normSkill ~= "" then
                if not touchedSkills[normSkill] then
                    touchedSkills[normSkill] = true
                    SCAN_STATE.trainerServices[normSkill] = {}
                end
                local normName = NormalizeEnchantKey(sName)
                local isRankTier = string.find(normName, "apprenti", 1, true)
                    or string.find(normName, "compagnon", 1, true)
                    or string.find(normName, "expert", 1, true)
                    or string.find(normName, "artisan", 1, true)
                    or string.find(normName, "apprentice", 1, true)
                    or string.find(normName, "journeyman", 1, true)
                    or string.find(normName, "master", 1, true)
                    or string.find(normName, "maitre", 1, true)
                    or normName == normSkill

                if not isRankTier and reqRank > 0 then
                    if sKind == "used" then
                        local lMap = GetLearnedMap(self, normSkill, nil)
                        RecordLearnedRecipe(self, lMap, normSkill, nil, nil, sName)
                    elseif sKind == "available" or sKind == "unavailable" then
                        local cached = self.db and SafeTable(self.db.trainerCache) and SafeTable(self.db.trainerCache[normSkill]) and self.db.trainerCache[normSkill][normName] or nil
                        local outID, parsedReags, matsStr = nil, nil, ""
                        if SafeTable(cached) and SafeTable(cached.reagents) and #cached.reagents > 0 then
                            outID = cached.itemID
                            parsedReags = cached.reagents
                            matsStr = cached.mats or ""
                        else
                            outID, parsedReags, matsStr = ParseTrainerServiceTooltip(i)
                        end
                        local entry = {
                            name = sName,
                            normName = normName,
                            reqRank = reqRank,
                            itemID = outID,
                            reagents = parsedReags,
                            mats = matsStr
                        }
                        if sKind == "available" then
                            table.insert(SCAN_STATE.trainerServices[normSkill], entry)
                        end
                        if self.db and SafeTable(self.db.trainerCache) then
                            self.db.trainerCache[normSkill] = SafeTable(self.db.trainerCache[normSkill]) and self.db.trainerCache[normSkill] or {}
                            self.db.trainerCache[normSkill][normName] = entry
                        end
                    end
                end
            end
        end
    end
end
