local _, CT = ...

local SafeStr = CT.SafeStr
local SafeNum = CT.SafeNum
local SafeTable = CT.SafeTable
local L = CT.L

local function FormatIconTag(icon, size)
    if not icon or icon == "" then return "" end
    local sz = size or 12
    return "|T" .. tostring(icon) .. ":" .. sz .. ":" .. sz .. ":0:0:64:64:5:59:5:59|t "
end

local GUARD_FLAG_TAG = "|TInterface\\Minimap\\POIIcons:14:14:0:0:256:256:96:112:0:16|t "

local function FormatCraftCount(estCrafts, numAvail)
    local n = SafeNum(estCrafts, 0)
    if n <= 0 then return "" end
    local avail = SafeNum(numAvail, 0)
    if avail >= n then
        return "|cff6ef28cx" .. n .. "|r"
    elseif avail > 0 then
        return "|cffffd166x" .. n .. "|r"
    end
    return "|cff9e9e9ex" .. n .. "|r"
end

local function GetDisplayGuideRecipe(step)
    if not step then return "" end
    if CT.isZH then
        return step.recipeZH or step.recipe or step.alt or ""
    end
    if not CT.isFR and step.alt and step.alt ~= "" then
        return step.alt
    end
    return step.recipe or step.alt or ""
end

local function ShortSourceTag(src)
    src = SafeStr(src)
    if not src or src == "" then return L.SRC_TRAINER end
    local low = string.lower(src)
    if string.find(low, "vendeur", 1, true) or string.find(low, "vendor", 1, true) then
        return L.SRC_VENDOR
    end
    if string.find(low, "livre", 1, true) or string.find(low, "book", 1, true) then
        return L.SRC_BOOK
    end
    if string.find(low, "qu", 1, true) then
        return L.SRC_QUEST
    end
    local lvl = string.match(src, "%((%d+)%)")
    if lvl then
        return L.SRC_TRAINER .. " " .. lvl
    end
    return L.SRC_TRAINER
end

local function GetExactPixelSize(region)
    local scale = (region and region.GetEffectiveScale and SafeNum(region:GetEffectiveScale(), 1)) or 1
    if scale <= 0 then scale = 1 end
    if GetPhysicalScreenSize then
        local _, physH = GetPhysicalScreenSize()
        physH = SafeNum(physH, 0)
        if physH > 0 then
            return (768 / physH) / scale
        end
    end
    return 1 / scale
end

local function DisableTexelSnapping(tex)
    if not tex then return end
    if tex.SetSnapToPixelGrid then pcall(tex.SetSnapToPixelGrid, tex, false) end
    if tex.SetTexelSnappingBias then pcall(tex.SetTexelSnappingBias, tex, 0) end
end

local function SetBoxBorderColor(cb, r, g, b, a)
    if not cb or not cb.Edges then return end
    for i = 1, 4 do
        CT:SetTextureColor(cb.Edges[i], r, g, b, a)
    end
end

local function LayoutPixelPerfectBox(cb)
    if not cb or not cb.Box or not cb.Edges then return end
    local px = GetExactPixelSize(cb)
    local boxPixels = math.max(10, math.floor(12 / px + 0.5))
    local boxSize = boxPixels * px
    cb.Box:SetSize(boxSize, boxSize)

    local top, bot, left, right = cb.Edges[1], cb.Edges[2], cb.Edges[3], cb.Edges[4]
    top:ClearAllPoints()
    top:SetPoint("TOPLEFT", cb.Box, "TOPLEFT", 0, 0)
    top:SetPoint("TOPRIGHT", cb.Box, "TOPRIGHT", 0, 0)
    top:SetHeight(px)

    bot:ClearAllPoints()
    bot:SetPoint("BOTTOMLEFT", cb.Box, "BOTTOMLEFT", 0, 0)
    bot:SetPoint("BOTTOMRIGHT", cb.Box, "BOTTOMRIGHT", 0, 0)
    bot:SetHeight(px)

    left:ClearAllPoints()
    left:SetPoint("TOPLEFT", cb.Box, "TOPLEFT", 0, -px)
    left:SetPoint("BOTTOMLEFT", cb.Box, "BOTTOMLEFT", 0, px)
    left:SetWidth(px)

    right:ClearAllPoints()
    right:SetPoint("TOPRIGHT", cb.Box, "TOPRIGHT", 0, -px)
    right:SetPoint("BOTTOMRIGHT", cb.Box, "BOTTOMRIGHT", 0, px)
    right:SetWidth(px)
end

local function UpdateQueueCheckVisual(cb)
    if not cb then return end
    LayoutPixelPerfectBox(cb)
    if cb.isChecked then
        if cb.isHovered then
            SetBoxBorderColor(cb, 0.52, 0.98, 0.94, 1.0)
        else
            SetBoxBorderColor(cb, 0.34, 0.90, 0.86, 0.95)
        end
        cb.Mark:Show()
    else
        if cb.isHovered then
            SetBoxBorderColor(cb, 0.96, 0.80, 0.30, 0.95)
        else
            SetBoxBorderColor(cb, 0.68, 0.58, 0.38, 0.68)
        end
        cb.Mark:Hide()
    end
end

local function EnsureRowDecoration(btn)
    if not btn or btn.CraftThisDecorated then return end
    btn.CraftThisDecorated = true

    local badge = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    badge:SetFont("Fonts\\FRIZQT__.TTF", 10, "OUTLINE")
    badge:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
    badge:SetJustifyH("RIGHT")
    badge:Hide()
    btn.CraftThisBadge = badge

    local cb = CreateFrame("Button", nil, btn)
    cb:SetSize(16, 16)
    cb:SetPoint("LEFT", btn, "LEFT", 2, 0)
    cb:SetFrameLevel((btn:GetFrameLevel() or 2) + 6)
    cb:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local box = CreateFrame("Frame", nil, cb)
    box:SetSize(12, 12)
    box:SetPoint("CENTER", cb, "CENTER", 0, 0)
    cb.Box = box

    cb.Edges = {}
    for i = 1, 4 do
        local edge = box:CreateTexture(nil, "BORDER")
        DisableTexelSnapping(edge)
        cb.Edges[i] = edge
    end

    local mark = box:CreateTexture(nil, "OVERLAY")
    mark:SetSize(13, 13)
    mark:SetPoint("CENTER", box, "CENTER", 0, 0)
    mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    mark:SetTexCoord(0.12, 0.88, 0.12, 0.88)
    mark:Hide()
    cb.Mark = mark

    cb:SetScript("OnClick", function(selfCb, mouseBtn)
        local parentBtn = selfCb:GetParent()
        local st = parentBtn and parentBtn.CraftThisState
        local key = parentBtn and parentBtn.CraftThisKey
        if not st or not key or not CT.ToggleQueueRecipe then return end
        local inQueue = (st.queueMap and st.queueMap[key]) and true or false
        local useCap = false
        if not inQueue then
            useCap = (mouseBtn == "RightButton") or (IsControlKeyDown and IsControlKeyDown() or false)
        end
        if CT:ToggleQueueRecipe(st, key, "LeftButton", useCap) then
            CT:RefreshActiveProfessionWindow()
        end
    end)

    cb:SetScript("OnEnter", function(selfCb)
        selfCb.isHovered = true
        UpdateQueueCheckVisual(selfCb)
        local parentBtn = selfCb:GetParent()
        local st = parentBtn and parentBtn.CraftThisState
        local key = parentBtn and parentBtn.CraftThisKey
        local qItem = (st and st.queueMap and key) and st.queueMap[key] or nil
        GameTooltip:SetOwner(selfCb, "ANCHOR_RIGHT")
        if qItem then
            GameTooltip:SetText(string.format(L.CHECK_TIP_IN_FMT, qItem.order), 0.36, 0.88, 0.90)
            GameTooltip:AddLine(L.CHECK_TIP_REMOVE, 0.90, 0.90, 0.90)
        else
            GameTooltip:SetText(L.CHECK_TIP_ADD_TITLE, 1, 0.86, 0.32)
            GameTooltip:AddLine(L.CHECK_TIP_LEFT_ADD, 0.90, 0.90, 0.90)
            GameTooltip:AddLine(L.CHECK_TIP_RIGHT_CAP, 0.82, 0.82, 0.82)
        end
        GameTooltip:Show()
    end)

    cb:SetScript("OnLeave", function(selfCb)
        selfCb.isHovered = false
        UpdateQueueCheckVisual(selfCb)
        GameTooltip:Hide()
    end)

    cb:Hide()
    UpdateQueueCheckVisual(cb)
    btn.CraftThisCheck = cb
end

local function AppendGoalReagentsTooltip(goal)
    if not SafeTable(goal) or not SafeTable(goal.reagents) or not CT.GetItemCountInBags then return end
    for i = 1, #goal.reagents do
        local rg = goal.reagents[i]
        if SafeTable(rg) and SafeNum(rg.total, 0) > 0 then
            local label = (rg.name and rg.name ~= "") and rg.name
                or (rg.itemID and C_Item and C_Item.GetItemNameByID and SafeStr(C_Item.GetItemNameByID(rg.itemID)))
                or L.REAGENT_FALLBACK
            local haveBags, haveBank, haveTotal = 0, 0, 0
            if CT.GetItemStockBreakdown then
                haveBags, haveBank, haveTotal = CT:GetItemStockBreakdown(rg.itemID, label)
            else
                haveBags = CT:GetItemCountInBags(rg.itemID, label)
                haveTotal = haveBags
            end
            if haveBags >= rg.total then
                GameTooltip:AddLine(string.format(L.REAGENT_OK_FMT, label, haveBags, rg.total), 0.45, 0.94, 0.58, true)
            elseif haveTotal >= rg.total then
                local withdraw = rg.total - haveBags
                GameTooltip:AddLine(string.format(L.REAGENT_BANK_WITHDRAW_FMT, label, withdraw, haveBags, rg.total), 0.52, 0.88, 1.0, true)
            else
                local missingTotal = rg.total - haveTotal
                if haveBank > 0 then
                    GameTooltip:AddLine(string.format(L.REAGENT_MISSING_BANK_FMT, label, missingTotal, haveBags, rg.total, haveBank), 1.0, 0.56, 0.45, true)
                else
                    GameTooltip:AddLine(string.format(L.REAGENT_MISSING_BAGS_FMT, label, missingTotal, haveBags, rg.total), 1.0, 0.52, 0.45, true)
                end
            end
        end
    end
end

local function SafeHookScript(frame, scriptName, handler)
    if not frame or not handler or not frame.HookScript then return false end
    if frame.HasScript then
        local okSup, supported = pcall(frame.HasScript, frame, scriptName)
        if okSup and supported == false then
            return false
        end
    end
    local okH = pcall(frame.HookScript, frame, scriptName, handler)
    return okH and true or false
end

local function ExtractModernRowRecipeID(f)
    if not f or not f.GetElementData then return nil end
    local ok, ed = pcall(f.GetElementData, f)
    if not ok or not ed then return nil end
    local nodeData = (ed.GetData and ed:GetData()) or (SafeTable(ed) and ed.data) or nil
    local rData = SafeTable(nodeData) and SafeTable(nodeData.recipeInfo) and nodeData.recipeInfo or nil
    return rData and SafeNum(rData.recipeID, nil) or nil
end

local function ShowRowTooltip(self)
    if not self then return end
    if self.CraftThisCheck and self.CraftThisCheck:IsShown() then
        self.CraftThisCheck.isHovered = true
        UpdateQueueCheckVisual(self.CraftThisCheck)
    end
    local st = self.CraftThisState or CT.LastActiveState
    local key = self.CraftThisKey or ExtractModernRowRecipeID(self)
    if not st or not key then return end
    local rInfo = (key == st.primaryIdx or key == st.altIdx) and st.recipes and st.recipes[key] or nil
    local cNeed = st.crossNeeds and st.crossNeeds[key] or nil
    local qItem = st.queueMap and st.queueMap[key] or nil
    local isUnlearnedTrainerRow = (st.trainerPlan and st.trainerPlan.recipeID == key) or (st.upcomingTrainerPlan and st.upcomingTrainerPlan.recipeID == key)
    local isUnlearnedVendorRow = (not (CT.db and CT.db.onlyKnown) and st.vendorPlan and st.vendorPlan.recipeID == key)
    if not rInfo and not cNeed and not qItem and not isUnlearnedTrainerRow and not isUnlearnedVendorRow then return end

    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local uPlan = (st.trainerPlan and st.trainerPlan.recipeID == key and st.trainerPlan)
        or (st.upcomingTrainerPlan and st.upcomingTrainerPlan.recipeID == key and st.upcomingTrainerPlan)
        or (st.vendorPlan and st.vendorPlan.recipeID == key and st.vendorPlan)
        or nil
    local title = (rInfo and rInfo.name) or (cNeed and cNeed.recipeName) or (qItem and qItem.name) or (uPlan and uPlan.name) or ""
    GameTooltip:SetText(title, 1, 0.86, 0.32)
    self.CraftThisOwnsTip = true

    if qItem then
        local qCnt = SafeNum(qItem.craftableNow, 0) > 0 and string.format(L.QUEUE_READY_FMT, qItem.craftableNow) or L.QUEUE_WAIT_LONG
        GameTooltip:AddLine(string.format(L.QUEUE_IN_TOOLTIP_FMT, qItem.order, qCnt), 0.36, 0.88, 0.90, true)
    end

    if isUnlearnedTrainerRow and uPlan then
        GameTooltip:AddLine(string.format(L.TRAINER_ROW_ALERT_FMT, uPlan.name, uPlan.source or L.SRC_TRAINER), 1.0, 0.58, 0.18, true)
        if uPlan.where and uPlan.where ~= "" then
            GameTooltip:AddLine(GUARD_FLAG_TAG .. L.TRAINER_WHERE .. uPlan.where, 0.95, 0.88, 0.68, true)
        end
        if uPlan.mats and uPlan.mats ~= "" then
            GameTooltip:AddLine(L.REAGENTS_LABEL .. uPlan.mats, 0.90, 0.84, 0.72, true)
        end
    elseif isUnlearnedVendorRow and uPlan then
        GameTooltip:AddLine(string.format(L.VENDOR_PLAN_FMT, uPlan.name, uPlan.source or L.SRC_VENDOR), 0.65, 0.90, 1.0, true)
        if uPlan.mats and uPlan.mats ~= "" then
            GameTooltip:AddLine(L.REAGENTS_LABEL .. uPlan.mats, 0.82, 0.82, 0.82, true)
        end
    end

    if rInfo and key == st.primaryIdx then
        if qItem then GameTooltip:AddLine(" ") end
        if st.rankAlert then
            GameTooltip:AddLine(L.TRAINER_AVAIL .. st.rankAlert.nextRank, 1.0, 0.55, 0.18, true)
            if st.rankAlert.where and st.rankAlert.where ~= "" and (not st.trainerPlan or st.trainerPlan.where ~= st.rankAlert.where) then
                GameTooltip:AddLine(GUARD_FLAG_TAG .. L.TRAINER_WHERE .. st.rankAlert.where, 0.95, 0.88, 0.68, true)
            end
            GameTooltip:AddLine(" ")
        end
        if st.trainerPlan then
            GameTooltip:AddLine(string.format(L.TRAINER_ROW_ALERT_FMT, st.trainerPlan.name, st.trainerPlan.source or L.SRC_TRAINER), 1.0, 0.58, 0.18, true)
            if st.trainerPlan.where and st.trainerPlan.where ~= "" then
                GameTooltip:AddLine(GUARD_FLAG_TAG .. L.TRAINER_WHERE .. st.trainerPlan.where, 0.95, 0.88, 0.68, true)
            end
            if st.trainerPlan.mats and st.trainerPlan.mats ~= "" then
                GameTooltip:AddLine(L.REAGENTS_LABEL .. st.trainerPlan.mats, 0.90, 0.84, 0.72, true)
            end
            GameTooltip:AddLine(" ")
        end
        GameTooltip:AddLine(string.format(L.ROW_OPTI_DESC_FMT, rInfo.estCrafts, st.targetGoal), 0.45, 0.96, 0.58, true)
        if rInfo.reasonText then
            GameTooltip:AddLine(L.REASON_PREFIX .. rInfo.reasonText, 0.86, 0.82, 0.68, true)
        end
        AppendGoalReagentsTooltip(st.optiGoal)
    elseif rInfo and key == st.altIdx then
        if qItem then GameTooltip:AddLine(" ") end
        GameTooltip:AddLine(string.format(L.ROW_ALT_DESC_FMT, rInfo.estCrafts, st.targetGoal), 0.48, 0.83, 1.0, true)
        if rInfo.reasonText then
            GameTooltip:AddLine(L.REASON_PREFIX .. rInfo.reasonText, 0.80, 0.86, 0.94, true)
        end
        AppendGoalReagentsTooltip(st.altGoal)
    end

    if cNeed then
        if rInfo or qItem then GameTooltip:AddLine(" ") end
        local itemLabel = (cNeed.itemName and cNeed.itemName ~= "") and cNeed.itemName or cNeed.recipeName
        local haveBags = SafeNum(cNeed.haveBags or cNeed.have, 0)
        local haveBank = SafeNum(cNeed.haveBank, 0)
        local withdraw = SafeNum(cNeed.bankWithdraw, 0)
        local isAltNeed = (cNeed.primaryRole == "ALT")
        local tr, tg, tb = 1.0, 0.82, 0.28
        if isAltNeed then
            tr, tg, tb = 0.48, 0.83, 1.0
        end
        if cNeed.bankCoversAll then
            GameTooltip:AddLine(string.format(L.CROSS_TODO_BANK_FMT, withdraw, itemLabel), tr, tg, tb, true)
        else
            GameTooltip:AddLine(string.format(L.CROSS_TODO_CRAFT_FMT, cNeed.craftsNeeded, itemLabel), tr, tg, tb, true)
        end
        if haveBank > 0 then
            GameTooltip:AddLine(string.format(L.CROSS_STOCK_BANK_FMT, haveBags, cNeed.totalRequired, haveBank), 0.90, 0.90, 0.90, true)
        else
            GameTooltip:AddLine(string.format(L.CROSS_STOCK_BAGS_FMT, haveBags, cNeed.totalRequired), 0.88, 0.88, 0.88, true)
        end
        if SafeTable(cNeed.sources) then
            for i = 1, #cNeed.sources do
                local src = cNeed.sources[i]
                if SafeTable(src) then
                    local whereTxt = src.isSameProf and (src.profName .. L.SUB_REAGENT_SUFFIX) or src.profName
                    local ic = FormatIconTag(src.profIcon, 12)
                    local sr, sg, sb = 1.0, 0.85, 0.45
                    if src.role == "ALT" then
                        sr, sg, sb = 0.56, 0.86, 1.0
                    end
                    GameTooltip:AddLine(string.format(L.CROSS_USED_FOR_FMT, ic, src.recipeName, whereTxt), sr, sg, sb, true)
                end
            end
        end
    end

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.ROW_ALT_CLICK_HINT, 0.72, 0.72, 0.72)
    GameTooltip:Show()
end

local function HideRowTooltip(self)
    if not self then return end
    if self.CraftThisCheck then
        self.CraftThisCheck.isHovered = false
        UpdateQueueCheckVisual(self.CraftThisCheck)
    end
    if self.CraftThisOwnsTip then
        GameTooltip:Hide()
    end
    self.CraftThisOwnsTip = false
end

local SelectRecipeInUI

local function BindRowInteractions(btn, layoutMode)
    if not btn or btn.CraftThisClickHooked then return end
    btn.CraftThisClickHooked = true

    local function OnRowClickOrMouseUp(self, mouseBtn)
        local st = self.CraftThisState or CT.LastActiveState
        local key = self.CraftThisKey or ExtractModernRowRecipeID(self)
        if not st or not key then return end

        if IsAltKeyDown and IsAltKeyDown() and CT.ToggleQueueRecipe then
            local useCap = IsControlKeyDown and IsControlKeyDown() or false
            if CT:ToggleQueueRecipe(st, key, mouseBtn, useCap) then
                CT:RefreshActiveProfessionWindow()
            end
        end
    end

    if not SafeHookScript(btn, "OnClick", OnRowClickOrMouseUp) then
        SafeHookScript(btn, "OnMouseUp", function(self, mouseBtn, upInside)
            if upInside == false then return end
            OnRowClickOrMouseUp(self, mouseBtn)
        end)
    end

    if layoutMode ~= "MODERN" then
        SafeHookScript(btn, "OnEnter", ShowRowTooltip)
        SafeHookScript(btn, "OnLeave", HideRowTooltip)
    end
end

local function ConstrainRowTextForBadge(btn, layoutMode, textRegion, countRegion)
    if not btn or not textRegion then return end
    local hasBadge = (btn.CraftThisBadge and btn.CraftThisBadge:IsShown()) and true or false

    if layoutMode == "MODERN" then
        if not textRegion.SetWidth then return end
        if textRegion.SetWordWrap then pcall(textRegion.SetWordWrap, textRegion, false) end
        if textRegion.SetMaxLines then pcall(textRegion.SetMaxLines, textRegion, 1) end

        local rowW = SafeNum(btn:GetWidth(), 255)
        if rowW <= 20 then rowW = 255 end

        local bLeft = btn.GetLeft and SafeNum(btn:GetLeft(), nil) or nil
        local tLeft = textRegion.GetLeft and SafeNum(textRegion:GetLeft(), nil) or nil
        local leftPad = (bLeft and tLeft and tLeft >= bLeft and (tLeft - bLeft) < 80) and (tLeft - bLeft) or 28

        local countW = 0
        if countRegion and countRegion.IsShown and countRegion:IsShown() and countRegion.GetStringWidth then
            countW = math.max(0, SafeNum(countRegion:GetStringWidth(), 0))
            if countW > 0 then countW = countW + 4 end
        end

        local badgeReserve = 8
        if hasBadge then
            local bw = math.ceil(SafeNum(btn.CraftThisBadge:GetStringWidth(), 78))
            badgeReserve = math.max(54, bw + 14)
        end

        local maxLabelW = math.max(46, rowW - leftPad - countW - badgeReserve)
        textRegion:SetWidth(0)
        local naturalW = SafeNum(textRegion:GetStringWidth(), 0)
        if naturalW > maxLabelW then
            textRegion:SetWidth(maxLabelW)
        end
        return
    end

    if textRegion.SetPoint then
        if textRegion.SetWordWrap then pcall(textRegion.SetWordWrap, textRegion, false) end
        if textRegion.SetMaxLines then pcall(textRegion.SetMaxLines, textRegion, 1) end
        if textRegion.SetJustifyH then pcall(textRegion.SetJustifyH, textRegion, "LEFT") end
        if hasBadge then
            local bw = math.ceil(SafeNum(btn.CraftThisBadge:GetStringWidth(), 76))
            textRegion:SetPoint("RIGHT", btn, "RIGHT", -(bw + 12), 0)
        else
            textRegion:SetPoint("RIGHT", btn, "RIGHT", -4, 0)
        end
    end
end

local function ApplyCheckBoxLeftIndent(btn, layoutMode, textRegion, showCheck)
    local cb = btn and btn.CraftThisCheck
    if not cb then return end

    if not showCheck then
        cb:Hide()
        if layoutMode == "MODERN" and btn.CraftThisShiftedModern then
            btn.CraftThisShiftedModern = false
            if textRegion and textRegion.ClearAllPoints then
                textRegion:ClearAllPoints()
                textRegion:SetPoint("LEFT", btn, "LEFT", 26, 0)
            end
            if btn.SkillUps and btn.SkillUps.ClearAllPoints and textRegion then
                btn.SkillUps:ClearAllPoints()
                btn.SkillUps:SetPoint("RIGHT", textRegion, "LEFT", -3, 0)
            end
        elseif layoutMode == "CLASSIC" and btn.CraftThisShiftedClassic and textRegion and textRegion.SetPoint then
            btn.CraftThisShiftedClassic = false
            textRegion:SetPoint("LEFT", btn, "LEFT", 21, 0)
        end
        return
    end

    if layoutMode == "FCUI" then
        cb:SetPoint("LEFT", btn, "LEFT", 4, 0)
    elseif layoutMode == "MODERN" then
        cb:SetPoint("LEFT", btn, "LEFT", 1, 0)
        btn.CraftThisShiftedModern = true
        if textRegion and textRegion.ClearAllPoints then
            textRegion:ClearAllPoints()
            textRegion:SetPoint("LEFT", btn, "LEFT", 38, 0)
        end
        if btn.SkillUps and btn.SkillUps.ClearAllPoints and textRegion then
            btn.SkillUps:ClearAllPoints()
            btn.SkillUps:SetPoint("RIGHT", textRegion, "LEFT", -3, 0)
        end
    elseif layoutMode == "CLASSIC" then
        cb:SetPoint("LEFT", btn, "LEFT", 2, 0)
        if textRegion and textRegion.SetPoint then
            btn.CraftThisShiftedClassic = true
            textRegion:SetPoint("LEFT", btn, "LEFT", 22, 0)
        end
    end
    cb:Show()
end

local function ApplyBadgeToButton(btn, key, state, showBadges, textRegion, layoutMode, countRegion)
    EnsureRowDecoration(btn)
    BindRowInteractions(btn, layoutMode)
    btn.CraftThisKey = key
    btn.CraftThisState = state
    btn.CraftThisLayoutMode = layoutMode
    btn.CraftThisTextRegion = textRegion
    btn.CraftThisCountRegion = countRegion

    local visible = (state and showBadges and btn:IsShown() and key) and true or false
    local qItem = (visible and state.queueMap) and state.queueMap[key] or nil
    local rInfo = (visible and state.recipes) and state.recipes[key] or nil
    local cNeed = (visible and state.crossNeeds) and state.crossNeeds[key] or nil

    local showCheck = (visible and rInfo ~= nil) and true or false
    if btn.CraftThisCheck then
        btn.CraftThisCheck.isChecked = (qItem ~= nil)
        UpdateQueueCheckVisual(btn.CraftThisCheck)
    end
    ApplyCheckBoxLeftIndent(btn, layoutMode or "ANCHOR", textRegion, showCheck)

    if qItem then
        local qQty = SafeNum(qItem.craftableNow, 0) > 0 and (" · |cff6ef28cx" .. qItem.craftableNow .. "|r") or (" · |cff9e9e9e" .. L.QUEUE_WAIT .. "|r")
        btn.CraftThisBadge:SetText("|cff5ce1e6" .. string.format(L.QUEUE_TAG_FMT, qItem.order) .. "|r" .. qQty)
        btn.CraftThisBadge:Show()
    elseif rInfo and key == state.primaryIdx then
        local cStr = FormatCraftCount(rInfo.estCrafts, rInfo.numAvail)
        local needIcon = cNeed and FormatIconTag(cNeed.primarySourceIcon, 11) or ""
        local needTag = ""
        if cNeed then
            local needCol = (cNeed.primaryRole == "ALT") and "|cff7cd4ff" or "|cffffd147"
            if cNeed.bankCoversAll then
                needTag = " " .. needIcon .. needCol .. L.BANK_TAG_SHORT .. "|r"
            else
                needTag = " " .. needIcon .. needCol .. "+" .. cNeed.craftsNeeded .. "|r"
            end
        end
        local trainerPrefix = ""
        if state.trainerPlan or (state.rankAlert and state.rankAlert.urgent) then
            trainerPrefix = "|cffff8822" .. L.TRAINER_ROW_BADGE .. "|r · "
        end
        local countTag = (cStr ~= "") and (" " .. cStr) or ""
        btn.CraftThisBadge:SetText(trainerPrefix .. "|cffffd147Opti|r" .. countTag .. needTag)
        btn.CraftThisBadge:Show()
    elseif rInfo and key == state.altIdx then
        local cStr = FormatCraftCount(rInfo.estCrafts, rInfo.numAvail)
        local countTag = (cStr ~= "") and (" · " .. cStr) or ""
        btn.CraftThisBadge:SetText("|cff7cd4ff" .. L.CHOICE_2 .. "|r" .. countTag)
        btn.CraftThisBadge:Show()
    elseif visible and ((state.trainerPlan and state.trainerPlan.recipeID == key) or (state.upcomingTrainerPlan and state.upcomingTrainerPlan.recipeID == key)) then
        btn.CraftThisBadge:SetText("|cffff8822" .. L.TRAINER_UNLEARNED_BADGE .. "|r")
        btn.CraftThisBadge:Show()
    elseif visible and not (CT.db and CT.db.onlyKnown) and state.vendorPlan and state.vendorPlan.recipeID == key then
        btn.CraftThisBadge:SetText("|cff7cd4ff" .. L.VENDOR_UNLEARNED_BADGE .. "|r")
        btn.CraftThisBadge:Show()
    elseif cNeed then
        local ic = FormatIconTag(cNeed.primarySourceIcon, 12)
        local isAltNeed = (cNeed.primaryRole == "ALT")
        local textCol = isAltNeed and "|cff7cd4ff" or "|cffffd147"
        local label
        if cNeed.bankCoversAll then
            label = ic .. textCol .. string.format(L.BANK_BADGE_FMT, SafeNum(cNeed.bankWithdraw, 0)) .. "|r"
        else
            local fmt = isAltNeed and L.CHOICE2_NEED_FMT or L.NEED_FMT
            label = ic .. textCol .. string.format(fmt, cNeed.craftsNeeded) .. "|r"
        end
        btn.CraftThisBadge:SetText(label)
        btn.CraftThisBadge:Show()
    else
        btn.CraftThisBadge:Hide()
    end

    ConstrainRowTextForBadge(btn, layoutMode or "ANCHOR", textRegion, countRegion)
end

function CT:UpdateClassicRows(state, isCraftFrame)
    local prefix = isCraftFrame and "Craft" or "TradeSkillSkill"
    local showBadges = (not self.db or self.db.showRowBadges ~= false)
    for i = 1, 40 do
        local btn = _G[prefix .. i]
        if btn then
            local skillIdx = btn.GetID and SafeNum(btn:GetID(), nil) or nil
            local txtReg = _G[prefix .. i .. "Text"] or (btn.GetFontString and btn:GetFontString()) or nil
            ApplyBadgeToButton(btn, skillIdx, state, showBadges, txtReg, "CLASSIC", nil)
        end
    end
end

function CT:UpdateFCUIRows(fcuiPanel, state)
    if not fcuiPanel or not SafeTable(fcuiPanel.rows) then return end
    local showBadges = (not self.db or self.db.showRowBadges ~= false)
    for i = 1, #fcuiPanel.rows do
        local row = fcuiPanel.rows[i]
        if row then
            if not row.CraftThisFCUIRowHooked and row.HookScript then
                row.CraftThisFCUIRowHooked = true
                row:HookScript("OnClick", function() CT:ScheduleDeferredRefresh() end)
            end
            local line = SafeTable(row.line) and row.line or nil
            local info = (line and not line.header and SafeTable(line.info)) and line.info or nil
            local recipeID = info and SafeNum(info.recipeID, nil) or nil
            ApplyBadgeToButton(row, recipeID, state, showBadges, row.text, "FCUI", nil)
        end
    end
end

local function EnsureModernRowHook(f)
    if not f or f.CraftThisModernWidthHooked then return end
    f.CraftThisModernWidthHooked = true
    if hooksecurefunc and type(f.Init) == "function" then
        hooksecurefunc(f, "Init", function(selfFrame)
            local st = CT.LastActiveState
            local recipeID = ExtractModernRowRecipeID(selfFrame)
            if st and (selfFrame.Label or recipeID or selfFrame.CraftThisDecorated) then
                local showBadges = (not CT.db or CT.db.showRowBadges ~= false)
                local labelReg = selfFrame.Label or (selfFrame.GetFontString and selfFrame:GetFontString()) or nil
                ApplyBadgeToButton(selfFrame, recipeID, st, showBadges, labelReg, labelReg == selfFrame.Label and "MODERN" or "ANCHOR", selfFrame.Count)
                return
            end
            local showCheck = (selfFrame.CraftThisCheck and selfFrame.CraftThisCheck:IsShown()) and true or false
            if showCheck then
                ApplyCheckBoxLeftIndent(selfFrame, "MODERN", selfFrame.Label, true)
            end
            if showCheck or (selfFrame.CraftThisBadge and selfFrame.CraftThisBadge:IsShown()) then
                ConstrainRowTextForBadge(selfFrame, "MODERN", selfFrame.Label, selfFrame.Count)
            end
        end)
    end
end

function CT:UpdateModernScrollBoxRows(scrollBox, state)
    if not scrollBox or not scrollBox.GetFrames then return end
    local showBadges = (not self.db or self.db.showRowBadges ~= false)
    local frames = scrollBox:GetFrames()
    if not SafeTable(frames) then return end
    for i = 1, #frames do
        local f = frames[i]
        if f then
            local recipeID = ExtractModernRowRecipeID(f)
            if f.Label or recipeID or f.CraftThisDecorated then
                EnsureModernRowHook(f)
                local labelReg = f.Label or (f.GetFontString and f:GetFontString()) or nil
                ApplyBadgeToButton(f, recipeID, state, showBadges, labelReg, labelReg == f.Label and "MODERN" or "ANCHOR", f.Count)
            end
        end
    end
end

SelectRecipeInUI = function(st, targetKey)
    if not st or not targetKey then return end
    if st.uiKind == "FCUI" and ClassicUIForeverAPI and ClassicUIForeverAPI.Open then
        pcall(ClassicUIForeverAPI.Open, "tradeSkill", "recipe:" .. tostring(targetKey))
        CT:ScheduleDeferredRefresh()
    elseif st.uiKind == "MODERN" and ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.RecipeList then
        local scrollBox = ProfessionsFrame.CraftingPage.RecipeList.ScrollBox
        if scrollBox and scrollBox.ScrollToElementDataByPredicate then
            pcall(scrollBox.ScrollToElementDataByPredicate, scrollBox, function(node)
                local data = node and node.GetData and node:GetData() or nil
                return data and data.recipeInfo and data.recipeInfo.recipeID == targetKey
            end)
        end
    elseif st.isCraft then
        if SelectCraft then pcall(SelectCraft, targetKey) end
        if CraftFrame_SetSelection then pcall(CraftFrame_SetSelection, targetKey) end
        if CraftFrame_Update then pcall(CraftFrame_Update) end
    else
        if SelectTradeSkill then pcall(SelectTradeSkill, targetKey) end
        if TradeSkillFrame_SetSelection then pcall(TradeSkillFrame_SetSelection, targetKey) end
        if TradeSkillFrame_Update then pcall(TradeSkillFrame_Update) end
    end
end

function CT:GetOrCreateAdvisorBar(parentFrame)
    if parentFrame.CraftThisBar then
        return parentFrame.CraftThisBar
    end
    local bar = CreateFrame("Button", nil, parentFrame)
    bar:SetHeight(24)
    bar:SetClampedToScreen(true)
    bar:SetFrameStrata(parentFrame:GetFrameStrata() or "MEDIUM")
    bar:SetFrameLevel(math.max((parentFrame:GetFrameLevel() or 5) + 150, 550))
    bar:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    self:SetTextureColor(bg, 0.045, 0.038, 0.030, 0.96)
    bar.Bg = bg

    local topEdge = bar:CreateTexture(nil, "BORDER")
    topEdge:SetHeight(1)
    topEdge:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    topEdge:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
    self:SetTextureColor(topEdge, 0.85, 0.68, 0.28, 0.90)
    bar.TopEdge = topEdge

    local botEdge = bar:CreateTexture(nil, "BORDER")
    botEdge:SetHeight(1)
    botEdge:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
    botEdge:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)
    self:SetTextureColor(botEdge, 0.85, 0.68, 0.28, 0.90)
    bar.BotEdge = botEdge

    local leftText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    leftText:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
    leftText:SetPoint("LEFT", bar, "LEFT", 8, 0)
    leftText:SetPoint("RIGHT", bar, "RIGHT", -8, 0)
    leftText:SetJustifyH("LEFT")
    leftText:SetWordWrap(false)
    bar.LeftText = leftText

    bar:SetScript("OnClick", function(s, mouseBtn)
        if mouseBtn == "RightButton" then
            if CT.db then
                CT.db.bannerPos = (CT.db.bannerPos == "BOTTOM") and "TOP" or "BOTTOM"
                CT:RefreshActiveProfessionWindow()
            end
            return
        end
        local st = s.state
        if not st then return end
        if st.queue and SafeTable(st.queue.items) and #st.queue.items > 0 and CT.ExecuteNextQueueBatch then
            CT:ExecuteNextQueueBatch(st)
            return
        end
        local onlyKnown = (CT.db and CT.db.onlyKnown)
        local targetKey = st.primaryIdx or st.altIdx or st.bestCrossNeedKey
        if st.trainerPlan and st.trainerPlan.recipeID and not st.primaryIdx then
            targetKey = st.trainerPlan.recipeID
        elseif not onlyKnown and st.vendorPlan and st.vendorPlan.recipeID and not st.primaryIdx then
            targetKey = st.vendorPlan.recipeID
        end
        if st.bestCrossNeedKey and IsShiftKeyDown and IsShiftKeyDown() then
            targetKey = st.bestCrossNeedKey
        end
        if not targetKey then return end
        PlaySound((SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON) or 856)
        SelectRecipeInUI(st, targetKey)
    end)

    bar:SetScript("OnEnter", function(s)
        local st = s.state
        if not st then return end
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:SetText("Craft This — " .. st.profName .. " (" .. st.curRank .. "/" .. st.maxRank .. ")", 1, 0.86, 0.32)

        if st.queue and SafeTable(st.queue.items) and #st.queue.items > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(string.format(L.QUEUE_HEADER_FMT, #st.queue.items), 0.36, 0.88, 0.90)
            for i = 1, #st.queue.items do
                local it = st.queue.items[i]
                local cntTxt = SafeNum(it.craftableNow, 0) > 0 and ("x" .. it.craftableNow) or L.QUEUE_WAIT
                GameTooltip:AddLine(i .. ". " .. it.name .. " — " .. cntTxt, 0.95, 0.95, 0.95)
            end
        end

        if st.rankAlert then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.TRAINER_AVAIL .. st.rankAlert.nextRank, 1.0, 0.55, 0.18)
            if st.rankAlert.where and st.rankAlert.where ~= "" and (not st.trainerPlan or st.trainerPlan.where ~= st.rankAlert.where) then
                GameTooltip:AddLine(GUARD_FLAG_TAG .. L.TRAINER_WHERE .. st.rankAlert.where, 0.95, 0.88, 0.68, true)
            end
        end
        if st.trainerPlan then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(string.format(L.TRAINER_ROW_ALERT_FMT, st.trainerPlan.name, st.trainerPlan.source or L.SRC_TRAINER), 1.0, 0.58, 0.18, true)
            if st.trainerPlan.where and st.trainerPlan.where ~= "" then
                GameTooltip:AddLine(GUARD_FLAG_TAG .. L.TRAINER_WHERE .. st.trainerPlan.where, 0.95, 0.88, 0.68, true)
            end
            if st.trainerPlan.mats and st.trainerPlan.mats ~= "" then
                GameTooltip:AddLine(L.REAGENTS_LABEL .. st.trainerPlan.mats, 0.92, 0.86, 0.72, true)
            end
        elseif st.upcomingTrainerPlan then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(string.format(L.TRAINER_ROW_ALERT_FMT, st.upcomingTrainerPlan.name, st.upcomingTrainerPlan.source or L.SRC_TRAINER), 1.0, 0.68, 0.24, true)
            if st.upcomingTrainerPlan.where and st.upcomingTrainerPlan.where ~= "" then
                GameTooltip:AddLine(GUARD_FLAG_TAG .. L.TRAINER_WHERE .. st.upcomingTrainerPlan.where, 0.95, 0.88, 0.68, true)
            end
            if st.upcomingTrainerPlan.mats and st.upcomingTrainerPlan.mats ~= "" then
                GameTooltip:AddLine(L.REAGENTS_LABEL .. st.upcomingTrainerPlan.mats, 0.92, 0.86, 0.72, true)
            end
        elseif not (CT.db and CT.db.onlyKnown) and st.vendorPlan then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(string.format(L.VENDOR_PLAN_FMT, st.vendorPlan.name, st.vendorPlan.source or L.SRC_VENDOR), 0.65, 0.90, 1.0, true)
            if st.vendorPlan.mats and st.vendorPlan.mats ~= "" then
                GameTooltip:AddLine(L.REAGENTS_LABEL .. st.vendorPlan.mats, 0.82, 0.82, 0.82, true)
            end
        elseif st.guideStep and not st.guideLearned and not st.primaryIdx then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(string.format(L.IDEAL_RECIPE_FMT, st.guideStep.min, st.guideStep.max, GetDisplayGuideRecipe(st.guideStep), st.guideStep.source or L.SRC_TRAINER), 0.65, 0.90, 1.0, true)
            if st.guideStep.mats and st.guideStep.mats ~= "" then
                GameTooltip:AddLine(L.REAGENTS_LABEL .. st.guideStep.mats, 0.82, 0.82, 0.82, true)
            end
        end
        if st.primaryIdx and st.recipes[st.primaryIdx] then
            local pr = st.recipes[st.primaryIdx]
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Opti : " .. pr.name .. " (x" .. pr.estCrafts .. ")", 0.45, 0.96, 0.58)
            if pr.reasonText then
                GameTooltip:AddLine("  " .. L.REASON_PREFIX .. pr.reasonText, 0.84, 0.80, 0.66, true)
            end
        end
        if st.altIdx and st.recipes[st.altIdx] then
            local ar = st.recipes[st.altIdx]
            GameTooltip:AddLine(L.CHOICE_2 .. " : " .. ar.name .. " (x" .. ar.estCrafts .. ")", 0.48, 0.83, 1.0)
        end
        if st.crossNeeds and next(st.crossNeeds) ~= nil then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.CROSS_BAR_HEADER, 1.0, 0.62, 0.26)
            for _, cn in pairs(st.crossNeeds) do
                local src = cn.sources and cn.sources[1]
                local ic = src and FormatIconTag(src.profIcon, 12) or ""
                local detail = src and string.format(L.CROSS_FOR_FMT, src.profName, src.recipeName) or ""
                if cn.bankCoversAll then
                    GameTooltip:AddLine(string.format(L.CROSS_BAR_BANK_LINE_FMT, ic, cn.recipeName, SafeNum(cn.bankWithdraw, 0), detail), 0.56, 0.88, 1.0, true)
                else
                    GameTooltip:AddLine(string.format(L.CROSS_BAR_CRAFT_LINE_FMT, ic, cn.recipeName, cn.craftsNeeded, detail), 0.96, 0.88, 0.74, true)
                end
            end
        end
        if SafeTable(st.unscannedProfs) and #st.unscannedProfs > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.UNSCANNED_HINT .. table.concat(st.unscannedProfs, ", "), 0.72, 0.72, 0.72, true)
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.BAR_CLICK_HINTS, 0.75, 0.75, 0.75)
        GameTooltip:AddLine(L.BAR_QUEUE_HINT, 0.75, 0.75, 0.75)
        GameTooltip:Show()
    end)
    bar:SetScript("OnLeave", function() GameTooltip:Hide() end)

    parentFrame.CraftThisBar = bar
    return bar
end

local function GetNativeCreateAllButton(parentFrame, uiKind)
    if uiKind == "FCUI" and parentFrame then
        return parentFrame.createAll
    elseif uiKind == "MODERN" and ProfessionsFrame and ProfessionsFrame.CraftingPage then
        return ProfessionsFrame.CraftingPage.CreateAllButton
    elseif uiKind == "CLASSIC" then
        if parentFrame == CraftFrame then
            return _G.CraftCreateButton
        end
        return _G.TradeSkillCreateAllButton
    end
    return nil
end

local QUEUE_OVERLAYS = setmetatable({}, { __mode = "k" })
local HOVER_SENSORS = setmetatable({}, { __mode = "k" })

local function GetOrCreateQueueOverlayButton(nativeBtn)
    if not nativeBtn then return nil end
    if QUEUE_OVERLAYS[nativeBtn] then
        return QUEUE_OVERLAYS[nativeBtn]
    end
    local parent = nativeBtn:GetParent() or UIParent
    local ok, overlay = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
    if not ok or not overlay then
        overlay = CreateFrame("Button", nil, parent)
    end
    overlay:SetAllPoints(nativeBtn)
    overlay:SetFrameStrata(nativeBtn:GetFrameStrata() or "HIGH")
    overlay:SetFrameLevel((nativeBtn:GetFrameLevel() or 10) + 15)
    overlay:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    overlay:SetScript("OnClick", function(self, mouseBtn)
        local st = self.CraftThisQueueState or CT.LastActiveState
        local q = st and st.queue
        if not q or not SafeTable(q.items) or #q.items == 0 then
            self:Hide()
            return
        end
        if mouseBtn == "RightButton" then
            if CT.ClearProfessionQueue then
                CT:ClearProfessionQueue(st)
                CT:RefreshActiveProfessionWindow()
            end
            return
        end
        if CT.ExecuteNextQueueBatch then
            CT:ExecuteNextQueueBatch(st)
        end
    end)

    overlay:SetScript("OnEnter", function(self)
        local st = self.CraftThisQueueState or CT.LastActiveState
        local q = st and st.queue
        if not q or not SafeTable(q.items) or #q.items == 0 then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(L.QUEUE_BTN_TITLE, 0.36, 0.88, 0.90)
        for i = 1, #q.items do
            local it = q.items[i]
            local cntTxt = SafeNum(it.craftableNow, 0) > 0 and string.format(L.QUEUE_READY_FMT, it.craftableNow) or L.QUEUE_WAIT
            GameTooltip:AddLine(i .. ". " .. it.name .. " (" .. cntTxt .. ")", 0.94, 0.94, 0.94)
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.QUEUE_TIP_LEFT, 0.78, 0.78, 0.78)
        GameTooltip:AddLine(L.QUEUE_TIP_RIGHT, 0.78, 0.78, 0.78)
        GameTooltip:Show()
    end)

    overlay:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    overlay:Hide()
    QUEUE_OVERLAYS[nativeBtn] = overlay
    return overlay
end

local function SyncNativeCreateAllButton(parentFrame, state, uiKind)
    local nativeBtn = GetNativeCreateAllButton(parentFrame, uiKind)
    if not nativeBtn then return end

    local q = state and state.queue
    if q and SafeTable(q.items) and #q.items > 0 then
        local overlay = GetOrCreateQueueOverlayButton(nativeBtn)
        if overlay then
            overlay.CraftThisQueueState = state
            local lbl = (nativeBtn.GetText and nativeBtn:GetText()) or ALL or "Create All"
            if overlay.SetText and lbl and lbl ~= "" then
                overlay:SetText(lbl)
            end
            overlay:Show()
        end
    elseif QUEUE_OVERLAYS[nativeBtn] then
        QUEUE_OVERLAYS[nativeBtn]:Hide()
    end
end

function CT:UpdateAdvisorBar(parentFrame, state, uiKind)
    if not parentFrame then return end
    SyncNativeCreateAllButton(parentFrame, state, uiKind)
    local bar = self:GetOrCreateAdvisorBar(parentFrame)
    if not state or (self.db and self.db.showBanner == false) then
        bar:Hide()
        return
    end
    state.uiKind = uiKind
    bar.state = state
    CT.LastActiveState = state

    bar:ClearAllPoints()
    local isBottom = (self.db and self.db.bannerPos == "BOTTOM")
    if uiKind == "CLASSIC" then
        if isBottom then
            bar:SetPoint("TOPLEFT", parentFrame, "BOTTOMLEFT", 12, 72)
            bar:SetPoint("TOPRIGHT", parentFrame, "BOTTOMRIGHT", -34, 72)
        else
            bar:SetPoint("BOTTOMLEFT", parentFrame, "TOPLEFT", 60, -10)
            bar:SetPoint("BOTTOMRIGHT", parentFrame, "TOPRIGHT", -34, -10)
        end
    else
        if isBottom then
            bar:SetPoint("TOPLEFT", parentFrame, "BOTTOMLEFT", 2, -3)
            bar:SetPoint("TOPRIGHT", parentFrame, "BOTTOMRIGHT", -2, -3)
        else
            bar:SetPoint("BOTTOMLEFT", parentFrame, "TOPLEFT", 52, 3)
            bar:SetPoint("BOTTOMRIGHT", parentFrame, "TOPRIGHT", -2, 3)
        end
    end

    local q = state.queue
    if q and SafeTable(q.items) and #q.items > 0 then
        local head = q.items[1]
        local totalQ = #q.items
        bar.LeftText:SetPoint("RIGHT", bar, "RIGHT", -8, 0)
        self:SetTextureColor(bar.Bg, 0.045, 0.038, 0.030, 0.96)
        self:SetTextureColor(bar.TopEdge, 0.32, 0.86, 0.80, 0.92)
        self:SetTextureColor(bar.BotEdge, 0.32, 0.86, 0.80, 0.92)

        if q.activeBatch then
            local rem = math.max(1, SafeNum(q.launchedCount, 1) - SafeNum(q.craftedCount, 0))
            local progTxt = "|cffffdc60" .. string.format(L.QUEUE_IN_PROGRESS_FMT, rem) .. "|r"
            bar.LeftText:SetText("|cff5ce1e6" .. string.format(L.QUEUE_BAR_STEP_FMT, totalQ) .. "|r" .. head.name .. " · " .. progTxt)
        elseif SafeNum(head.craftableNow, 0) > 0 then
            local stepPrefix = totalQ > 1 and string.format(L.QUEUE_BAR_STEP_FMT, totalQ) or L.QUEUE_BAR_NEXT
            local runHint = "|cff6ef28c[" .. string.format(L.QUEUE_RUN_ALL_FMT, head.craftableNow) .. "]|r"
            bar.LeftText:SetText("|cff5ce1e6" .. stepPrefix .. "|r" .. head.name .. "  " .. runHint)
        else
            bar.LeftText:SetText("|cffff7b6b" .. L.QUEUE_BAR_MISSING .. "|r" .. head.name .. " |cffff9e90(" .. L.QUEUE_SKIP_FIRST .. ")|r")
        end
        bar:Show()
        return
    end

    bar.LeftText:SetPoint("RIGHT", bar, "RIGHT", -8, 0)

    local hasTrainerAlert = (state.rankAlert and state.rankAlert.urgent) or (state.trainerPlan ~= nil)
    if hasTrainerAlert then
        self:SetTextureColor(bar.Bg, 0.19, 0.075, 0.018, 0.98)
        self:SetTextureColor(bar.TopEdge, 1.00, 0.62, 0.14, 1.00)
        self:SetTextureColor(bar.BotEdge, 1.00, 0.62, 0.14, 1.00)
    else
        self:SetTextureColor(bar.Bg, 0.045, 0.038, 0.030, 0.96)
        self:SetTextureColor(bar.TopEdge, 0.85, 0.68, 0.28, 0.90)
        self:SetTextureColor(bar.BotEdge, 0.85, 0.68, 0.28, 0.90)
    end

    local onlyKnown = (self.db and self.db.onlyKnown)
    local isWide = SafeNum(parentFrame:GetWidth(), 340) >= 480
    local bestNeed = (state.bestCrossNeedKey and state.crossNeeds) and state.crossNeeds[state.bestCrossNeedKey] or nil

    local msg
    if state.rankAlert and state.rankAlert.urgent then
        if isWide then
            local shortW = state.rankAlert.whereShort or state.rankAlert.where
            msg = "|cffff8822" .. L.TRAINER_READY .. "|r |cffffd147" .. state.rankAlert.nextRank .. "|r  ·  " .. GUARD_FLAG_TAG .. "|cfff5ead2" .. shortW .. "|r"
        else
            msg = "|cffff8822" .. L.TRAINER_READY .. "|r |cffffd147" .. state.rankAlert.nextRank .. "|r |cffb8ad99" .. L.HOVER_TAG .. "|r"
        end
    elseif state.trainerPlan then
        local shortSrc = ShortSourceTag(state.trainerPlan.source)
        local baseMsg = "|cffff9933" .. string.format(L.TRAINER_LEARN_BAR_FMT, shortSrc, state.trainerPlan.name) .. "|r"
        if isWide and state.trainerPlan.whereShort and state.trainerPlan.whereShort ~= "" then
            msg = baseMsg .. "  ·  " .. GUARD_FLAG_TAG .. "|cfff5ead2" .. state.trainerPlan.whereShort .. "|r"
        else
            msg = baseMsg .. " |cffb8ad99" .. L.HOVER_TAG .. "|r"
        end
    elseif state.primaryIdx and state.recipes[state.primaryIdx] then
        local pr = state.recipes[state.primaryIdx]
        local cStr = FormatCraftCount(pr.estCrafts, pr.numAvail)
        local goalHdr = "|cffd8ccb8" .. string.format(L.BAR_GOAL_FMT, state.targetGoal) .. "|r "
        local optiPart = "|cffffd147Opti|r " .. pr.name .. " " .. cStr
        local extraPart = ""
        if state.upcomingTrainerPlan then
            local shortSrc = ShortSourceTag(state.upcomingTrainerPlan.source)
            if isWide then
                extraPart = "  ·  |cffff9933" .. shortSrc .. " :|r " .. state.upcomingTrainerPlan.name
            else
                extraPart = "  |cffff9933" .. L.TRAINER_SHORT .. "|r"
            end
        elseif isWide and state.altIdx and state.recipes[state.altIdx] then
            local ar = state.recipes[state.altIdx]
            local aStr = FormatCraftCount(ar.estCrafts, ar.numAvail)
            extraPart = "  ·  |cff7cd4ff" .. L.CHOICE_2 .. "|r " .. ar.name .. " " .. aStr
        end
        local trainerTag = (not state.upcomingTrainerPlan and state.rankAlert) and ("  |cffff9933" .. L.TRAINER_SHORT .. "|r") or ""
        msg = goalHdr .. optiPart .. extraPart .. trainerTag
    elseif state.rankAlert then
        local shortW = state.rankAlert.whereShort or state.rankAlert.where
        if isWide then
            msg = "|cffff9933" .. L.TRAINER_READY .. "|r |cffffd147" .. state.rankAlert.nextRank .. "|r  ·  " .. GUARD_FLAG_TAG .. "|cfff5ead2" .. shortW .. "|r"
        else
            msg = "|cffff9933" .. L.TRAINER_READY .. "|r |cffffd147" .. state.rankAlert.nextRank .. "|r |cffb8ad99" .. L.HOVER_TAG .. "|r"
        end
    elseif not onlyKnown and state.vendorPlan then
        local shortSrc = ShortSourceTag(state.vendorPlan.source)
        msg = "|cffffd147" .. string.format(L.PLAN_PREFIX_FMT, shortSrc, state.vendorPlan.name) .. "|r"
    elseif bestNeed then
        local ic = FormatIconTag(bestNeed.primarySourceIcon, 12)
        local nCol = (bestNeed.primaryRole == "ALT") and "|cff7cd4ff" or "|cffffd147"
        msg = ic .. nCol .. string.format(L.NEED_FMT, bestNeed.craftsNeeded) .. "|r : " .. bestNeed.recipeName
    elseif state.curRank >= state.maxRank then
        msg = "|cff75f095" .. state.profName .. " " .. state.curRank .. "/" .. state.maxRank .. "|r |cffb8ad99" .. L.MAX_TAG .. "|r"
    else
        msg = "|cffff9933" .. string.format(L.NO_SKILLUP_FMT, state.curRank, state.maxRank) .. "|r"
    end

    bar.LeftText:SetText(msg)
    bar:Show()
    self:UpdateWorldMapTrainerPins(state)
end

local MAP_PIN_STATE = {
    pins = {},
    watcher = nil
}

local function GetOrCreateMapPin(idx, canvas)
    local p = MAP_PIN_STATE.pins[idx]
    if not p then
        p = CreateFrame("Button", nil, canvas)
        p:SetSize(22, 22)
        local tex = p:CreateTexture(nil, "OVERLAY")
        tex:SetSize(18, 18)
        tex:SetPoint("CENTER", p, "CENTER", 0, 0)
        tex:SetTexture("Interface\\Minimap\\POIIcons")
        local x1, x2, y1, y2 = 0.375, 0.4375, 0.0, 0.0625
        if C_Minimap and C_Minimap.GetPOITextureCoords then
            local ok, a, b, c, d = pcall(C_Minimap.GetPOITextureCoords, 7)
            if ok and a and b and c and d then x1, x2, y1, y2 = a, b, c, d end
        elseif GetPOITextureCoords then
            local ok, a, b, c, d = pcall(GetPOITextureCoords, 7)
            if ok and a and b and c and d then x1, x2, y1, y2 = a, b, c, d end
        end
        tex:SetTexCoord(x1, x2, y1, y2)
        p.Tex = tex

        p:SetScript("OnEnter", function(selfPin)
            local info = selfPin.pinData
            local st = selfPin.stateData
            if not info or not st then return end
            GameTooltip:SetOwner(selfPin, "ANCHOR_RIGHT")
            GameTooltip:SetText(GUARD_FLAG_TAG .. string.format(L.TRAINER_MAP_PIN_FMT, st.profName or "", info.npc or L.SRC_TRAINER), 1, 0.86, 0.32)
            local zoneLabel = CT.isZH and (info.zoneZH or info.zoneEN or info.zoneFR) or (CT.isFR and (info.zoneFR or info.zoneEN) or (info.zoneEN or info.zoneFR))
            if zoneLabel and zoneLabel ~= "" then
                GameTooltip:AddLine(string.format("%s (%.1f, %.1f)", zoneLabel, SafeNum(info.x, 0), SafeNum(info.y, 0)), 0.95, 0.88, 0.68)
            end
            if selfPin.learnLabel and selfPin.learnLabel ~= "" then
                GameTooltip:AddLine(selfPin.learnLabel, 1.0, 0.58, 0.18, true)
            end
            GameTooltip:Show()
        end)
        p:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        MAP_PIN_STATE.pins[idx] = p
    end
    if p:GetParent() ~= canvas then
        p:SetParent(canvas)
    end
    p:SetFrameStrata("HIGH")
    p:SetFrameLevel((canvas:GetFrameLevel() or 10) + 50)
    return p
end

function CT:UpdateWorldMapTrainerPins(state)
    local st = state or self.LastActiveState
    for i = 1, #MAP_PIN_STATE.pins do
        MAP_PIN_STATE.pins[i]:Hide()
    end
    if not WorldMapFrame or not WorldMapFrame:IsShown() or not SafeTable(st) then return end

    local activeAlert = st.trainerPlan or (st.rankAlert and st.rankAlert.urgent and st.rankAlert) or st.upcomingTrainerPlan or st.rankAlert
    if not SafeTable(activeAlert) or not SafeTable(activeAlert.pins) or #activeAlert.pins == 0 then return end

    local canvas = (WorldMapFrame.GetCanvas and WorldMapFrame:GetCanvas()) or _G.WorldMapDetailFrame or WorldMapFrame.ScrollContainer
    if not canvas or not canvas.GetWidth or not canvas.GetHeight then return end
    local cw = SafeNum(canvas:GetWidth(), 0)
    local ch = SafeNum(canvas:GetHeight(), 0)
    if cw <= 10 or ch <= 10 then return end

    local curMapID = WorldMapFrame.GetMapID and SafeNum(WorldMapFrame:GetMapID(), nil) or nil
    if not curMapID then return end

    local learnTxt = ""
    if st.trainerPlan then
        learnTxt = string.format(L.TRAINER_ROW_ALERT_FMT, st.trainerPlan.name, st.trainerPlan.source or L.SRC_TRAINER)
    elseif st.rankAlert then
        learnTxt = L.TRAINER_AVAIL .. st.rankAlert.nextRank
    elseif st.upcomingTrainerPlan then
        learnTxt = string.format(L.TRAINER_ROW_ALERT_FMT, st.upcomingTrainerPlan.name, st.upcomingTrainerPlan.source or L.SRC_TRAINER)
    end

    local used = 0
    for i = 1, #activeAlert.pins do
        local pin = activeAlert.pins[i]
        if SafeTable(pin) and pin.mapID == curMapID and pin.x and pin.y then
            used = used + 1
            local pinFrame = GetOrCreateMapPin(used, canvas)
            pinFrame.pinData = pin
            pinFrame.stateData = st
            pinFrame.learnLabel = learnTxt
            pinFrame:ClearAllPoints()
            pinFrame:SetPoint("CENTER", canvas, "TOPLEFT", (pin.x / 100) * cw, -(pin.y / 100) * ch)
            pinFrame:Show()
        end
    end

    if not MAP_PIN_STATE.watcher then
        local w = CreateFrame("Frame", nil, WorldMapFrame)
        local acc = 0
        w:SetScript("OnShow", function() CT:UpdateWorldMapTrainerPins() end)
        w:SetScript("OnUpdate", function(_, elapsed)
            acc = acc + (elapsed or 0)
            if acc < 0.20 then return end
            acc = 0
            CT:UpdateWorldMapTrainerPins()
        end)
        MAP_PIN_STATE.watcher = w
    end
end

local function EnsureModernHoverSensor(page)
    if not page or HOVER_SENSORS[page] then return end
    local sensor = CreateFrame("Frame", nil, page)
    HOVER_SENSORS[page] = sensor
    local elapsedAcc = 0
    local hoveredRow = nil

    local function ClearHoveredRow()
        if hoveredRow then
            HideRowTooltip(hoveredRow)
            hoveredRow = nil
        end
    end

    sensor:SetScript("OnHide", ClearHoveredRow)
    sensor:SetScript("OnUpdate", function(_, elapsed)
        elapsedAcc = elapsedAcc + (elapsed or 0)
        if elapsedAcc < 0.03 then return end
        elapsedAcc = 0

        local fcuiPanel = CT.GetFCUIPanel and CT.GetFCUIPanel() or nil
        if fcuiPanel and fcuiPanel:IsShown() then
            ClearHoveredRow()
            return
        end
        if not ProfessionsFrame or not ProfessionsFrame:IsShown() or not page:IsShown() or SafeNum(page:GetAlpha(), 1) <= 0.05 then
            ClearHoveredRow()
            return
        end

        local scrollBox = page.RecipeList and page.RecipeList.ScrollBox
        if not scrollBox or not scrollBox.GetFrames or (scrollBox.IsShown and not scrollBox:IsShown()) then
            ClearHoveredRow()
            return
        end

        local frames = scrollBox:GetFrames()
        if not SafeTable(frames) then
            ClearHoveredRow()
            return
        end

        local foundRow = nil
        for i = 1, #frames do
            local f = frames[i]
            if f and f.IsShown and f:IsShown() and f.IsMouseOver and f:IsMouseOver() then
                local overCheck = (f.CraftThisCheck and f.CraftThisCheck:IsShown() and f.CraftThisCheck.IsMouseOver and f.CraftThisCheck:IsMouseOver()) and true or false
                local overSkillUp = (f.SkillUps and f.SkillUps:IsShown() and f.SkillUps.IsMouseOver and f.SkillUps:IsMouseOver()) and true or false
                if not overCheck and not overSkillUp then
                    local key = f.CraftThisKey or ExtractModernRowRecipeID(f)
                    if key then
                        foundRow = f
                        break
                    end
                end
            end
        end

        if foundRow ~= hoveredRow then
            if hoveredRow then
                HideRowTooltip(hoveredRow)
            end
            hoveredRow = foundRow
            if hoveredRow then
                ShowRowTooltip(hoveredRow)
            end
        elseif hoveredRow and hoveredRow.CraftThisOwnsTip and not GameTooltip:IsShown() then
            ShowRowTooltip(hoveredRow)
        end
    end)
end

local function HookFCUIPanel(panel)
    if not panel or panel.CraftThisHooked then return end
    panel.CraftThisHooked = true
    panel:HookScript("OnShow", function() CT:ScheduleDeferredRefresh() end)
    panel:HookScript("OnHide", function() CT:ScheduleDeferredRefresh() end)
    panel:HookScript("OnSizeChanged", function() CT:ScheduleDeferredRefresh() end)
    if panel.rank and hooksecurefunc and type(panel.rank.SetValue) == "function" then
        hooksecurefunc(panel.rank, "SetValue", function() CT:ScheduleDeferredRefresh() end)
    end
    if panel.bar and panel.bar.HookScript then
        panel.bar:HookScript("OnValueChanged", CT.ScrollRefreshCallback)
    end
    if panel.collapseAll and panel.collapseAll.HookScript then
        panel.collapseAll:HookScript("OnClick", function() CT:ScheduleDeferredRefresh() end)
    end
    if panel.search and panel.search.HookScript then
        panel.search:HookScript("OnTextChanged", function() CT:ScheduleDeferredRefresh() end)
    end
    if SafeTable(panel.rows) then
        for i = 1, #panel.rows do
            local r = panel.rows[i]
            if r and r.HookScript and not r.CraftThisFCUIRowHooked then
                r.CraftThisFCUIRowHooked = true
                r:HookScript("OnClick", CT.ScrollRefreshCallback)
            end
        end
    end
end

function CT:HookProfessionFrames()
    local fcuiPanel = self.GetFCUIPanel()
    if fcuiPanel then
        HookFCUIPanel(fcuiPanel)
    end

    if ProfessionsFrame and not self.hookedModern then
        self.hookedModern = true
        ProfessionsFrame:HookScript("OnShow", function() CT:ScheduleDeferredRefresh() end)
        local page = ProfessionsFrame.CraftingPage
        if page then
            EnsureModernHoverSensor(page)
            page:HookScript("OnShow", function() CT:ScheduleDeferredRefresh() end)
            page:HookScript("OnHide", function() CT:ScheduleDeferredRefresh() end)
            if hooksecurefunc and type(page.SetAlpha) == "function" then
                hooksecurefunc(page, "SetAlpha", function()
                    CT:ScheduleDeferredRefresh()
                end)
            end
            local scrollBox = page.RecipeList and page.RecipeList.ScrollBox
            if scrollBox then
                if scrollBox.Update then
                    hooksecurefunc(scrollBox, "Update", CT.ScrollRefreshCallback)
                end
                if scrollBox.RegisterCallback and ScrollBoxListMixin and ScrollBoxListMixin.Event and ScrollBoxListMixin.Event.OnDataRangeChanged then
                    pcall(scrollBox.RegisterCallback, scrollBox, ScrollBoxListMixin.Event.OnDataRangeChanged, CT.ScrollRefreshCallback, CT)
                end
            end
        end
    end

    if TradeSkillFrame and not self.hookedTradeSkill then
        self.hookedTradeSkill = true
        if TradeSkillFrame_Update then
            hooksecurefunc("TradeSkillFrame_Update", function()
                local fcui = CT.GetFCUIPanel and CT.GetFCUIPanel() or nil
                if fcui and fcui:IsShown() then return end
                CT:ScheduleDeferredRefresh()
            end)
        end
        TradeSkillFrame:HookScript("OnShow", function() CT:ScheduleDeferredRefresh() end)
        if TradeSkillListScrollFrame then
            TradeSkillListScrollFrame:HookScript("OnVerticalScroll", CT.ScrollRefreshCallback)
        end
    end

    if CraftFrame and not self.hookedCraft then
        self.hookedCraft = true
        if CraftFrame_Update then
            hooksecurefunc("CraftFrame_Update", function()
                CT:ScheduleDeferredRefresh()
            end)
        end
        CraftFrame:HookScript("OnShow", function() CT:ScheduleDeferredRefresh() end)
        if CraftListScrollFrame then
            CraftListScrollFrame:HookScript("OnVerticalScroll", CT.ScrollRefreshCallback)
        end
    end

    if WorldMapFrame and not MAP_PIN_STATE.watcher then
        local w = CreateFrame("Frame", nil, WorldMapFrame)
        local acc = 0
        w:SetScript("OnShow", function() CT:UpdateWorldMapTrainerPins() end)
        w:SetScript("OnUpdate", function(_, elapsed)
            acc = acc + (elapsed or 0)
            if acc < 0.20 then return end
            acc = 0
            CT:UpdateWorldMapTrainerPins()
        end)
        MAP_PIN_STATE.watcher = w
    end
end

function CT:RefreshVisibleRowsOnly()
    local st = self.LastActiveState
    if not SafeTable(st) then
        self:RefreshActiveProfessionWindow()
        return
    end

    local fcuiPanel = self.GetFCUIPanel()
    if fcuiPanel and fcuiPanel:IsShown() then
        if not st.isModern then
            self:RefreshActiveProfessionWindow()
            return
        end
        self:UpdateFCUIRows(fcuiPanel, st)
        return
    end

    if ProfessionsFrame and ProfessionsFrame:IsShown() then
        local page = ProfessionsFrame.CraftingPage
        if page and page:IsShown() and SafeNum(page:GetAlpha(), 1) > 0.05 then
            if not st.isModern then
                self:RefreshActiveProfessionWindow()
                return
            end
            local scrollBox = page.RecipeList and page.RecipeList.ScrollBox
            self:UpdateModernScrollBoxRows(scrollBox, st)
            return
        end
    end

    if TradeSkillFrame and TradeSkillFrame:IsShown() then
        local numNow = GetNumTradeSkills and SafeNum(GetNumTradeSkills(), 0) or 0
        if st.isModern or st.isCraft or numNow ~= self.lastClassicNumSkills then
            self:RefreshActiveProfessionWindow()
            return
        end
        self:UpdateClassicRows(st, false)
        return
    end

    if CraftFrame and CraftFrame:IsShown() then
        local numNow = GetNumCrafts and SafeNum(GetNumCrafts(), 0) or 0
        if st.isModern or not st.isCraft or numNow ~= self.lastClassicNumSkills then
            self:RefreshActiveProfessionWindow()
            return
        end
        self:UpdateClassicRows(st, true)
    end
end

function CT:RefreshActiveProfessionWindow()
    self:HookProfessionFrames()

    local fcuiPanel = self.GetFCUIPanel()
    if fcuiPanel and fcuiPanel:IsShown() then
        if ProfessionsFrame and ProfessionsFrame.CraftThisBar then
            ProfessionsFrame.CraftThisBar:Hide()
        end
        local st = self:ScanModernProfession()
        self:UpdateFCUIRows(fcuiPanel, st)
        self:UpdateAdvisorBar(fcuiPanel, st, "FCUI")
        return
    end

    if ProfessionsFrame and ProfessionsFrame:IsShown() then
        local page = ProfessionsFrame.CraftingPage
        if page and page:IsShown() and SafeNum(page:GetAlpha(), 1) > 0.05 then
            local st = self:ScanModernProfession()
            local scrollBox = page.RecipeList and page.RecipeList.ScrollBox
            self:UpdateModernScrollBoxRows(scrollBox, st)
            self:UpdateAdvisorBar(ProfessionsFrame, st, "MODERN")
            return
        elseif ProfessionsFrame.CraftThisBar then
            ProfessionsFrame.CraftThisBar:Hide()
        end
    end

    if TradeSkillFrame and TradeSkillFrame:IsShown() then
        self.lastClassicNumSkills = GetNumTradeSkills and SafeNum(GetNumTradeSkills(), 0) or 0
        local st = self:ScanClassicProfession(false)
        self:UpdateClassicRows(st, false)
        self:UpdateAdvisorBar(TradeSkillFrame, st, "CLASSIC")
        return
    end

    if CraftFrame and CraftFrame:IsShown() then
        self.lastClassicNumSkills = GetNumCrafts and SafeNum(GetNumCrafts(), 0) or 0
        local st = self:ScanClassicProfession(true)
        self:UpdateClassicRows(st, true)
        self:UpdateAdvisorBar(CraftFrame, st, "CLASSIC")
    end
end
