--[==[==========================================================================
    ade_FontPack / Settings.lua — 原生界面字体设置窗口（v6-r003 重写）

    五页：常规 / 分类 / 插件 / 字体 / 预设。自绘，不强依赖 ade_UIKit。
    只调用 ns.SetValue / ns.SetCategory / ns.SetExcluded / 预设 API，写入面由 FontEngine 保证。
==========================================================================]==]
local addonName, ns = ...
local L, U = ns.L, ns.Util
local Catalog, Engine = ns.Catalog, ns.FontEngine
if not (L and U and Catalog and Engine) then return end

local W, H = 860, 680
local CONTENT_X, CONTENT_W = 188, 660
local ROW_H = 26
local ACCENT = { 0.9333, 0.8941, 0.6824 }
local BG = { 0.09, 0.09, 0.09, 0.94 }
local PANEL = { 0.14, 0.14, 0.14, 0.92 }
local LINE = { 0.38, 0.38, 0.38, 0.85 }
local TEXT = { 0.88, 0.88, 0.88, 1 }
local MUTED = { 0.62, 0.62, 0.62, 1 }

local win, pages, navButtons, refreshFns = nil, {}, {}, {}
local previewFS, statusLabel
local fontTargetCat, currentCat = "ui", "ui"
local searchBox, fontContent, fontRows = nil, nil, {}
local addonContent, addonRows = nil, {}
local presetButtons = {}
local RefreshAllSafe, RefreshCategoryRows

local function Fill(parent, color, layer)
    local tex = parent:CreateTexture(nil, layer or "ARTWORK")
    tex:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    tex:SetAllPoints(parent)
    return tex
end

local function Edge(parent, point, w, h, color, x, y)
    local tex = parent:CreateTexture(nil, "BORDER")
    tex:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    tex:SetPoint(point, x or 0, y or 0)
    tex:SetSize(w, h)
    return tex
end

local function Label(parent, text, size, x, y, width, color)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetWidth(width or 300)
    fs:SetFont(STANDARD_TEXT_FONT, size or 14, "")
    fs:SetTextColor((color or TEXT)[1], (color or TEXT)[2], (color or TEXT)[3], (color or TEXT)[4] or 1)
    fs:SetText(text or "")
    return fs
end

local function MakeButton(parent, text, x, y, w, h, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    b:SetPoint("TOPLEFT", x, y)
    Fill(b, PANEL)
    b.edge = Edge(b, "TOPLEFT", w, 1, LINE, 0, 0)
    Edge(b, "TOPLEFT", 1, h, LINE, 0, 0)
    Edge(b, "TOPLEFT", 1, h, LINE, w - 1, 0)
    Edge(b, "TOPLEFT", w, 1, LINE, 0, -h + 1)
    b.label = Label(b, text or "", 13, 8, -math.floor((h - 14) / 2), w - 16, TEXT)
    b:SetScript("OnEnter", function(self) self.edge:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 0.9) end)
    b:SetScript("OnLeave", function(self) self.edge:SetColorTexture(LINE[1], LINE[2], LINE[3], LINE[4]) end)
    b:SetScript("OnClick", function() if onClick then onClick() end end)
    return b
end

-- 开关统一用普通 Button + 存档取反 + 显式刷新（TextTools Settings.lua:36-57,207,221 同款）。
-- 不使用 CheckButton：无模板 CheckButton 的 checked 切换在客户端不可靠。
local function MakeCheck(parent, x, y, text, get, set)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(18, 18)
    b:SetPoint("TOPLEFT", x, y)
    Fill(b, PANEL)
    Edge(b, "TOPLEFT", 18, 1, LINE, 0, 0)
    Edge(b, "TOPLEFT", 1, 18, LINE, 0, 0)
    Edge(b, "TOPLEFT", 1, 18, LINE, 17, 0)
    Edge(b, "TOPLEFT", 18, 1, LINE, 0, -17)
    b.mark = Fill(b, ACCENT)
    b.mark:SetSize(10, 10)
    b.mark:ClearAllPoints()
    b.mark:SetPoint("CENTER")
    b.mark:Hide()
    Label(parent, text or "", 14, x + 26, y - 2, 420, TEXT)
    b:SetScript("OnClick", function() set(not (get() == true)) end)
    b.Refresh = function() b.mark:SetShown(get() == true) end
    return b
end

local function ValueFromCursor(track, min, max, step)
    local scale = track:GetEffectiveScale()
    local mx = select(1, GetCursorPosition()) / scale
    local ratio = U.Clamp01((mx - track:GetLeft()) / math.max(1, track:GetWidth()))
    return U.Clamp(U.SnapValue(min + ratio * (max - min), step), min, max)
end

local function MakeSlider(parent, x, y, width, min, max, step, get, set)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(width + 70, 34)
    holder:SetPoint("TOPLEFT", x, y)
    local track = CreateFrame("Frame", nil, holder)
    track:SetSize(width, 6)
    track:SetPoint("LEFT", 0, -8)
    Fill(track, { 0.30, 0.30, 0.30, 1 })
    local knob = CreateFrame("Button", nil, holder)
    knob:SetSize(12, 20)
    knob:SetPoint("LEFT", 0, -4)
    Fill(knob, ACCENT)
    knob:RegisterForDrag("LeftButton")
    local box = CreateFrame("EditBox", nil, holder, "InputBoxTemplate")
    box:SetSize(52, 24)
    box:SetPoint("LEFT", width + 12, -2)
    box:SetAutoFocus(false)
    box:SetFont(STANDARD_TEXT_FONT, 13, "")
    local function ApplyValue(value)
        local v = U.Clamp(U.SnapValue(value, step), min, max)
        set(v)
        box:SetText(tostring(v))
        knob:SetPoint("LEFT", track, "LEFT", math.max(0, (track:GetWidth() - 12) * U.Clamp01((v - min) / math.max(0.0001, max - min))), -4)
    end
    knob:SetScript("OnMouseDown", function() ApplyValue(ValueFromCursor(track, min, max, step)) end)
    knob:SetScript("OnDragStart", function(self) self.dragging = true end)
    knob:SetScript("OnDragStop", function(self) self.dragging = nil end)
    knob:SetScript("OnUpdate", function(self)
        if self.dragging then ApplyValue(ValueFromCursor(track, min, max, step)) end
    end)
    box:SetScript("OnEnterPressed", function(self)
        ApplyValue(tonumber(self:GetText()) or get())
        self:ClearFocus()
    end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus(); self:SetText(tostring(get())) end)
    holder.Refresh = function()
        local v = U.Clamp(get() or min, min, max)
        box:SetText(tostring(v))
        knob:SetPoint("LEFT", track, "LEFT", math.max(0, (track:GetWidth() - 12) * U.Clamp01((v - min) / math.max(0.0001, max - min))), -4)
        knob:Enable()
        knob:SetAlpha(1)
    end
    holder.SetEnabled = function(self, enabled)
        if enabled then knob:Enable(); box:Enable() else knob:Disable(); box:Disable() end
    end
    return holder
end

local function MakeChoices(parent, x, y, items, get, set)
    local buttons = {}
    for i, item in ipairs(items) do
        local b
        b = MakeButton(parent, item.label, x + (i - 1) * 164, y, 152, 30, function()
            set(item.value)
            RefreshAllSafe()
        end)
        b.value = item.value
        buttons[#buttons + 1] = b
    end
    local refresh = function()
        for _, b in ipairs(buttons) do
            local on = (b.value == get())
            b.edge:SetColorTexture(on and ACCENT[1] or LINE[1], on and ACCENT[2] or LINE[2], on and ACCENT[3] or LINE[3], on and 0.9 or LINE[4])
            b.label:SetTextColor(on and 1 or TEXT[1], on and 1 or TEXT[2], on and 1 or TEXT[3], 1)
        end
    end
    return refresh
end

local function Locked(def, field)
    return def and def.locked and def.locked[field]
end

local function CategoryDef(key)
    for _, def in ipairs(Catalog.CATEGORIES) do
        if def.key == key then return def end
    end
    return Catalog.CATEGORIES[1]
end

local function PreviewFontPath(cat)
    local p = ns.GetProfile()
    local name = p.fonts and ((p.allFont and cat ~= "ui" and p.fonts.ui) or p.fonts[cat]) or nil
    if not name or name == "DEFAULT" or name == "INHERIT" then
        return _G.STANDARD_TEXT_FONT or STANDARD_TEXT_FONT
    end
    local entry = Catalog.FindFont(name)
    return entry and entry.path or (_G.STANDARD_TEXT_FONT or STANDARD_TEXT_FONT)
end

local function RefreshPreview()
    local p = ns.GetProfile()
    local def = CategoryDef(currentCat)
    local path = PreviewFontPath(currentCat)
    local scale = (p.sizes and p.sizes[currentCat]) or 1
    if Locked(def, "size") then scale = 1 end
    local outline = (p.outlines and p.outlines[currentCat]) or "DEFAULT"
    if Locked(def, "outline") then outline = "DEFAULT" end
    local flags = (outline == "OUTLINE" or outline == "THICKOUTLINE") and outline or ""
    local ok = pcall(previewFS.SetFont, previewFS, path, 18 * scale, flags)
    if not ok then previewFS:SetFont(STANDARD_TEXT_FONT, 18, "") end
    local shadow = (p.shadows and p.shadows[currentCat]) or "DEFAULT"
    if Locked(def, "shadow") then shadow = "DEFAULT" end
    if shadow == "SHADOW" then
        previewFS:SetShadowColor(0, 0, 0, 1)
        previewFS:SetShadowOffset(1, -1)
    elseif shadow == "NONE" then
        previewFS:SetShadowOffset(0, 0)
    else
        previewFS:SetShadowColor(0, 0, 0, 0)
        previewFS:SetShadowOffset(0, 0)
    end
end

local function RefreshFontList()
    local query = searchBox and searchBox:GetText():lower() or ""
    local entries = Catalog.FontEntries()
    local shown = {}
    for _, entry in ipairs(entries) do
        if query == "" or entry.name:lower():find(query, 1, true) then shown[#shown + 1] = entry end
    end
    fontContent:SetHeight(math.max(1, #shown * ROW_H))
    local p = ns.GetProfile()
    local chosen = p.fonts and (p.fonts[fontTargetCat] or p.fonts.ui) or nil
    for i, row in ipairs(fontRows) do
        local entry = shown[i]
        if entry then
            row:Show()
            row.entry = entry
            row.label:SetText(entry.name)
            local on = entry.name == chosen
            row.label:SetTextColor(on and ACCENT[1] or TEXT[1], on and ACCENT[2] or TEXT[2], on and ACCENT[3] or TEXT[3], 1)
            row.mark:SetShown(on)
        else
            row:Hide()
            row.entry = nil
        end
    end
    if statusLabel then
        statusLabel:SetText((L.TARGET or "Applying to") .. ": " .. (L[CategoryDef(fontTargetCat).label] or fontTargetCat))
    end
end

local function RefreshAddonList()
    local ex = (ns.GetProfile() and ns.GetProfile().excluded) or {}
    local list = {}
    if C_AddOns and C_AddOns.GetNumAddOns then
        for i = 1, C_AddOns.GetNumAddOns() do
            local name = C_AddOns.GetAddOnInfo(i)
            if name and name ~= "ade_FontPack" and not name:find("^Blizzard_") then
                local loaded = C_AddOns.IsAddOnLoaded and select(1, C_AddOns.IsAddOnLoaded(name)) or false
                list[#list + 1] = { name = name, loaded = loaded }
            end
        end
    end
    table.sort(list, function(a, b)
        if a.loaded ~= b.loaded then return a.loaded end
        return a.name:lower() < b.name:lower()
    end)
    addonContent:SetHeight(math.max(1, #list * ROW_H))
    for i, row in ipairs(addonRows) do
        local item = list[i]
        if item then
            row:Show()
            row.addon = item.name
            row.cb.mark:SetShown(ex[item.name] == true)
            row.label:SetText(item.name .. (item.loaded and (L.LOADED or " (loaded)") or ""))
        else
            row:Hide()
            row.addon = nil
        end
    end
end

local function RefreshPresetList()
    for _, b in ipairs(presetButtons) do b:Hide() end
    presetButtons = {}
    local names = ns.ProfileNames()
    for i, name in ipairs(names) do
        local col, rowIdx = (i - 1) % 2, math.floor((i - 1) / 2)
        local b = MakeButton(pages.preset, name, 12 + col * 320, -74 - rowIdx * 34, 300, 28, function()
            ns.SwitchProfile(name)
            RefreshAllSafe()
        end)
        if name == ns.ActiveProfileName() then
            b.edge:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 0.9)
        end
        presetButtons[#presetButtons + 1] = b
    end
end

RefreshAllSafe = function()
    if not win or not win:IsShown() then return end
    for _, fn in ipairs(refreshFns) do fn() end
    RefreshFontList()
    RefreshAddonList()
    RefreshPresetList()
    RefreshPreview()
end

local function BuildWindow()
    win = CreateFrame("Frame", "AdeFontPackOptions", UIParent)
    win:SetSize(W, H)
    win:SetPoint("CENTER")
    win:SetFrameStrata("DIALOG")
    win:SetToplevel(true)
    win:SetMovable(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", function(self) self:StartMoving() end)
    win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    win:Hide()
    tinsert(UISpecialFrames, "AdeFontPackOptions")
    Fill(win, BG)
    Edge(win, "TOPLEFT", W, 1, LINE, 0, 0)
    Edge(win, "TOPLEFT", 1, H, LINE, 0, 0)
    Edge(win, "TOPLEFT", 1, H, LINE, W - 1, 0)
    Edge(win, "TOPLEFT", W, 1, LINE, 0, -H + 1)
    Label(win, L.SETTINGS or "Font Settings", 20, 18, -16, 500, ACCENT)
    Edge(win, "TOPLEFT", W - 36, 1, ACCENT, 18, -48)
    local close = MakeButton(win, "X", W - 44, -14, 28, 26, function() win:Hide() end)
    close.label:ClearAllPoints()
    close.label:SetPoint("CENTER")
    close.label:SetWidth(24)
    close.label:SetJustifyH("CENTER")

    local items = {
        { key = "general", label = L.TAB_GENERAL or "General" },
        { key = "category", label = L.TAB_CATEGORY or "Categories" },
        { key = "addons", label = L.TAB_ADDONS or "AddOns" },
        { key = "fonts", label = L.TAB_FONTS or "Fonts" },
        { key = "preset", label = L.TAB_PRESET or "Presets" },
    }
    for i, item in ipairs(items) do
        local b = MakeButton(win, item.label, 16, -80 - (i - 1) * 38, 156, 32, function()
            for key, page in pairs(pages) do page:SetShown(key == item.key) end
            for _, nav in ipairs(navButtons) do nav.mark:SetShown(nav.key == item.key) end
            RefreshAllSafe()
        end)
        b.key = item.key
        b.mark = Edge(b, "TOPLEFT", 3, 32, ACCENT, 0, 0)
        b.mark:SetShown(i == 1)
        navButtons[#navButtons + 1] = b
    end

    local area = CreateFrame("Frame", nil, win)
    area:SetPoint("TOPLEFT", CONTENT_X, -70)
    area:SetSize(CONTENT_W, 470)
    for _, item in ipairs(items) do
        local page = CreateFrame("Frame", nil, area)
        page:SetAllPoints(area)
        page:SetShown(item.key == "general")
        pages[item.key] = page
    end
end

local function MakeScroller(parent, x, y, w, h, rowFactory, count)
    local box = CreateFrame("Frame", nil, parent)
    box:SetPoint("TOPLEFT", x, y)
    box:SetSize(w, h)
    Fill(box, PANEL)
    Edge(box, "TOPLEFT", w, 1, LINE, 0, 0)
    Edge(box, "TOPLEFT", 1, h, LINE, 0, 0)
    Edge(box, "TOPLEFT", 1, h, LINE, w - 1, 0)
    Edge(box, "TOPLEFT", w, 1, LINE, 0, -h + 1)
    local scroll = CreateFrame("ScrollFrame", nil, box, "ScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 8, -8)
    scroll:SetPoint("BOTTOMRIGHT", -26, 8)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, scroll.ScrollBar)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(w - 52, 1)
    scroll:SetScrollChild(content)
    local rows = {}
    for i = 1, count do
        local row = rowFactory(content, w - 52, i)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
        rows[i] = row
    end
    return content, rows
end

local function BuildGeneralPage()
    local page = pages.general
    local p = function() return ns.GetProfile() end
    local enabled = MakeCheck(page, 12, -8, L.ENABLE or "Enable font replacement",
        function() return p().enabled end,
        function(v) ns.SetValue("enabled", v) end)
    refreshFns[#refreshFns + 1] = function() enabled:Refresh() end
    local unified = MakeCheck(page, 12, -44, L.UNIFIED or "Use one font for all categories",
        function() return p().allFont end,
        function(v) ns.SetValue("allFont", v) end)
    refreshFns[#refreshFns + 1] = function() unified:Refresh() end

    Label(page, L.UNIFIED_HINT or "When enabled, every category uses the General UI font (size/outline/shadow stay per category).", 13, 12, -78, CONTENT_W - 24, MUTED)
    local choose = MakeButton(page, L.CHOOSE_FONT or "Choose font", 12, -108, 160, 28, function()
        fontTargetCat = "ui"
        for key, pg in pairs(pages) do pg:SetShown(key == "fonts") end
        for _, nav in ipairs(navButtons) do nav.mark:SetShown(nav.key == "fonts") end
        RefreshFontList()
    end)
    local chosen = Label(page, "", 13, 184, -112, 400, ACCENT)
    refreshFns[#refreshFns + 1] = function()
        local name = p().fonts and p().fonts.ui or "DEFAULT"
        chosen:SetText((L.FONT or "Font") .. ": " .. tostring(name))
        choose:SetEnabled(p().enabled)
    end
    local scale = MakeSlider(page, 12, -156, 280, 0.5, 2, 0.05,
        function() return (p().sizes and p().sizes.ui) or 1 end,
        function(v) ns.SetCategory("ui", "sizes", v) end)
    Label(page, L.SIZE_SCALE or "Size scale (relative to original)", 13, 12, -138, 300, MUTED)
    refreshFns[#refreshFns + 1] = scale.Refresh

    Label(page, L.OUTLINE or "Outline", 13, 12, -202, 200, MUTED)
    refreshFns[#refreshFns + 1] = MakeChoices(page, 12, -224, {
        { value = "DEFAULT", label = L.KEEP_DEFAULT or "Original" },
        { value = "NONE", label = L.NONE or "None" },
        { value = "OUTLINE", label = L.OUTLINE_THIN or "Outline" },
        { value = "THICKOUTLINE", label = L.OUTLINE_THICK or "Thick" },
    }, function() return (p().outlines and p().outlines.ui) or "DEFAULT" end,
       function(v) ns.SetCategory("ui", "outlines", v) end)

    Label(page, L.SHADOW or "Shadow", 13, 12, -268, 200, MUTED)
    refreshFns[#refreshFns + 1] = MakeChoices(page, 12, -290, {
        { value = "DEFAULT", label = L.KEEP_DEFAULT or "Original" },
        { value = "NONE", label = L.NONE or "None" },
        { value = "SHADOW", label = L.SHADOW or "Shadow" },
    }, function() return (p().shadows and p().shadows.ui) or "DEFAULT" end,
       function(v) ns.SetCategory("ui", "shadows", v) end)

    Label(page, L.NO_LAYOUT or "Only font and shadow are changed. UI scale and layout are never touched.", 12, 12, -340, CONTENT_W - 24, MUTED)
    Label(page, L.RELOG_NOTE or "Name/combat text may need a relog; unit frame names a reload.", 12, 12, -362, CONTENT_W - 24, MUTED)
end

local function BuildCategoryPage()
    local page = pages.category
    local p = function() return ns.GetProfile() end
    -- 类别按钮（两列）
    local catButtons = {}
    for i, def in ipairs(Catalog.CATEGORIES) do
        local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
        local b = MakeButton(page, L[def.label] or def.key, 12 + col * 320, -8 - row * 34, 300, 28, function()
            currentCat = def.key
            RefreshCategoryRows()
        end)
        b.cat = def.key
        catButtons[#catButtons + 1] = b
    end

    local info = Label(page, "", 15, 12, -226, CONTENT_W - 24, ACCENT)
    local btn = MakeButton(page, L.CHOOSE_FONT or "Choose font", 12, -258, 160, 28, function()
        fontTargetCat = currentCat
        for key, pg in pairs(pages) do pg:SetShown(key == "fonts") end
        for _, nav in ipairs(navButtons) do nav.mark:SetShown(nav.key == "fonts") end
        RefreshFontList()
    end)
    local fontName = Label(page, "", 13, 184, -262, 420, TEXT)

    local scale = MakeSlider(page, 12, -318, 280, 0.5, 2, 0.05,
        function() return (p().sizes and p().sizes[currentCat]) or 1 end,
        function(v) ns.SetCategory(currentCat, "sizes", v) end)
    local scaleLabel = Label(page, L.SIZE_SCALE or "Size scale", 13, 12, -300, 300, MUTED)

    local outlineLabel = Label(page, L.OUTLINE or "Outline", 13, 12, -360, 200, MUTED)
    local outline = MakeChoices(page, 12, -382, {
        { value = "DEFAULT", label = L.KEEP_DEFAULT or "Original" },
        { value = "NONE", label = L.NONE or "None" },
        { value = "OUTLINE", label = L.OUTLINE_THIN or "Outline" },
        { value = "THICKOUTLINE", label = L.OUTLINE_THICK or "Thick" },
    }, function() return (p().outlines and p().outlines[currentCat]) or "DEFAULT" end,
       function(v) ns.SetCategory(currentCat, "outlines", v) end)

    local shadowLabel = Label(page, L.SHADOW or "Shadow", 13, 12, -414, 200, MUTED)
    local shadow = MakeChoices(page, 12, -436, {
        { value = "DEFAULT", label = L.KEEP_DEFAULT or "Original" },
        { value = "NONE", label = L.NONE or "None" },
        { value = "SHADOW", label = L.SHADOW or "Shadow" },
    }, function() return (p().shadows and p().shadows[currentCat]) or "DEFAULT" end,
       function(v) ns.SetCategory(currentCat, "shadows", v) end)

    RefreshCategoryRows = function()
        local def = CategoryDef(currentCat)
        info:SetText((L[def.label] or def.key) .. "  " .. (L[def.desc] or "") .. "  " .. (def.tag and (L[def.tag] or def.tag) or ""))
        fontName:SetText(tostring((p().fonts and p().fonts[currentCat]) or "DEFAULT"))
        for _, b in ipairs(catButtons) do
            local on = b.cat == currentCat
            b.edge:SetColorTexture(on and ACCENT[1] or LINE[1], on and ACCENT[2] or LINE[2], on and ACCENT[3] or LINE[3], on and 0.9 or LINE[4])
        end
        btn:SetEnabled(p().enabled)
        scale.Refresh()
        scale.SetEnabled(scale, not Locked(def, "size"))
        scaleLabel:SetTextColor(Locked(def, "size") and MUTED[1] or TEXT[1], Locked(def, "size") and MUTED[2] or TEXT[2], Locked(def, "size") and MUTED[3] or TEXT[3], 1)
        outline()
        outlineLabel:SetTextColor(Locked(def, "outline") and MUTED[1] or TEXT[1], Locked(def, "outline") and MUTED[2] or TEXT[2], Locked(def, "outline") and MUTED[3] or TEXT[3], 1)
        shadow()
        shadowLabel:SetTextColor(Locked(def, "shadow") and MUTED[1] or TEXT[1], Locked(def, "shadow") and MUTED[2] or TEXT[2], Locked(def, "shadow") and MUTED[3] or TEXT[3], 1)
        RefreshPreview()
    end
    refreshFns[#refreshFns + 1] = function() RefreshCategoryRows() end
end

local function BuildAddonPage()
    local page = pages.addons
    Label(page, L.ADDON_HINT or "Checked addons may keep their own text fonts; unchecked ones are managed by FontPack.", 13, 12, -4, CONTENT_W - 24, MUTED)
    addonContent, addonRows = MakeScroller(page, 12, -36, CONTENT_W - 24, 380, function(parent, width, i)
        local row = CreateFrame("Button", nil, parent)
        row:SetSize(width, ROW_H)
        if i % 2 == 0 then Fill(row, { 0.16, 0.16, 0.16, 1 }) end
        row.cb = CreateFrame("Button", nil, row)
        row.cb:SetSize(18, 18)
        row.cb:SetPoint("LEFT", 3, 0)
        Fill(row.cb, { 0.06, 0.06, 0.06, 1 })
        Edge(row.cb, "TOPLEFT", 18, 1, LINE, 0, 0)
        Edge(row.cb, "TOPLEFT", 1, 18, LINE, 0, 0)
        Edge(row.cb, "TOPLEFT", 1, 18, LINE, 17, 0)
        Edge(row.cb, "TOPLEFT", 18, 1, LINE, 0, -17)
        row.cb.mark = Fill(row.cb, ACCENT)
        row.cb.mark:SetSize(10, 10)
        row.cb.mark:ClearAllPoints()
        row.cb.mark:SetPoint("CENTER")
        row.cb.mark:Hide()
        row.cb:SetScript("OnClick", function()
            if not row.addon then return end
            local excluded = ns.GetProfile().excluded[row.addon] ~= true
            ns.SetExcluded(row.addon, excluded)
            row.cb.mark:SetShown(excluded)
        end)
        row:SetScript("OnClick", function() row.cb:Click() end)
        row.label = Label(row, "", 13, 30, -5, width - 42, TEXT)
        return row
    end, 24)
end

local function BuildFontPage()
    local page = pages.fonts
    statusLabel = Label(page, "", 13, 12, -4, CONTENT_W - 24, ACCENT)
    searchBox = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
    searchBox:SetSize(280, 24)
    searchBox:SetPoint("TOPLEFT", 12, -30)
    searchBox:SetAutoFocus(false)
    searchBox:SetFont(STANDARD_TEXT_FONT, 13, "")
    searchBox:SetScript("OnTextChanged", RefreshFontList)
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    fontContent, fontRows = MakeScroller(page, 12, -62, CONTENT_W - 24, 300, function(parent, width, i)
        local row = CreateFrame("Button", nil, parent)
        row:SetSize(width, ROW_H)
        if i % 2 == 0 then Fill(row, { 0.16, 0.16, 0.16, 1 }) end
        row.mark = Edge(row, "TOPLEFT", 3, ROW_H, ACCENT, 0, 0)
        row.mark:Hide()
        row.label = Label(row, "", 14, 10, -5, width - 20, TEXT)
        row:SetScript("OnClick", function()
            if not row.entry then return end
            ns.SetCategory(fontTargetCat, "fonts", row.entry.name)
            RefreshFontList()
            RefreshPreview()
        end)
        row:SetScript("OnEnter", function(self)
            local entry = self.entry
            if not entry then return end
            C_Timer.After(0.15, function()
                if not self:IsMouseOver() or self.entry ~= entry then return end
                local ok = pcall(self.label.SetFont, self.label, entry.path, 14, "")
                if not ok then self.label:SetFont(STANDARD_TEXT_FONT, 14, "") end
            end)
        end)
        row:SetScript("OnLeave", function(self) self.label:SetFont(STANDARD_TEXT_FONT, 14, "") end)
        return row
    end, 24)

    Label(page, L.ADD_FONT_HINT or "Copy the .ttf into Interface\\AddOns\\ade_FontPack\\user_fonts and fully restart WoW (/reload is not enough), then enter the file name here.", 12, 12, -372, CONTENT_W - 24, MUTED)
    local fileBox = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
    fileBox:SetSize(180, 24)
    fileBox:SetPoint("TOPLEFT", 12, -398)
    fileBox:SetAutoFocus(false)
    fileBox:SetFont(STANDARD_TEXT_FONT, 13, "")
    local nameBox = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
    nameBox:SetSize(180, 24)
    nameBox:SetPoint("TOPLEFT", 204, -398)
    nameBox:SetAutoFocus(false)
    nameBox:SetFont(STANDARD_TEXT_FONT, 13, "")
    MakeButton(page, L.ADD or "Add", 398, -398, 90, 24, function()
        if ns.AddUserFont(fileBox:GetText(), nameBox:GetText()) then
            fileBox:SetText("")
            nameBox:SetText("")
            RefreshFontList()
        end
    end)
end

local function BuildPresetPage()
    local page = pages.preset
    Label(page, (L.CURRENT or "Current") .. ": " .. ns.ActiveProfileName(), 16, 12, -8, CONTENT_W - 24, ACCENT)
    local nameBox = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
    nameBox:SetSize(170, 24)
    nameBox:SetPoint("TOPLEFT", 12, -42)
    nameBox:SetAutoFocus(false)
    nameBox:SetFont(STANDARD_TEXT_FONT, 13, "")
    MakeButton(page, L.SAVE_AS or "Save as new", 190, -42, 110, 24, function()
        if ns.SaveProfile(nameBox:GetText()) then RefreshAllSafe() end
    end)
    MakeButton(page, L.COPY_CURRENT or "Copy current", 308, -42, 110, 24, function()
        if ns.CopyProfile(ns.ActiveProfileName(), nameBox:GetText()) then RefreshAllSafe() end
    end)
    MakeButton(page, L.DELETE or "Delete", 426, -42, 90, 24, function()
        if ns.DeleteProfile(ns.ActiveProfileName()) then RefreshAllSafe() end
    end)
    MakeButton(page, L.RESET or "Reset", 524, -42, 110, 24, function()
        ns.ResetProfile()
        RefreshAllSafe()
    end)
    Label(page, L.PRESET_HINT or "Presets store fonts, sizes, outlines, shadows and addon exclusions for every category.", 12, 12, -74, CONTENT_W - 24, MUTED)
end

local function BuildPreview()
    local preview = CreateFrame("Frame", nil, win)
    preview:SetPoint("TOPLEFT", CONTENT_X, -556)
    preview:SetSize(CONTENT_W, 104)
    Fill(preview, PANEL)
    Edge(preview, "TOPLEFT", CONTENT_W, 1, LINE, 0, 0)
    Edge(preview, "TOPLEFT", 1, 104, LINE, 0, 0)
    Edge(preview, "TOPLEFT", 1, 104, LINE, CONTENT_W - 1, 0)
    Edge(preview, "TOPLEFT", CONTENT_W, 1, LINE, 0, -103)
    Label(preview, L.PREVIEW or "Preview", 12, 10, -6, 200, MUTED)
    previewFS = Label(preview, "The quick brown fox  0123456789", 18, 16, -30, CONTENT_W - 32, TEXT)
    previewFS:SetHeight(60)
end

local function BuildOptionsStub()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local stub = CreateFrame("Frame")
    local title = stub:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(L.SETTINGS or "Font Settings")
    local text = stub:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -16)
    text:SetText(L.STUB_HINT or "Font settings are shown in a standalone window.")
    local button = CreateFrame("Button", nil, stub, "UIPanelButtonTemplate")
    button:SetSize(180, 26)
    button:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -16)
    button:SetText(L.OPEN_SETTINGS or "Open settings")
    button:SetScript("OnClick", function() ns.Settings.Open() end)
    local category = Settings.RegisterCanvasLayoutCategory(stub, L.SETTINGS or "Font Settings")
    Settings.RegisterAddOnCategory(category)
end

BuildWindow()
BuildGeneralPage()
BuildCategoryPage()
BuildAddonPage()
BuildFontPage()
BuildPresetPage()
BuildPreview()
BuildOptionsStub()

ns.Callbacks.Register("FONT_SETTING_CHANGED", "FontPackSettings", RefreshAllSafe)
ns.Callbacks.Register("FONT_APPLIED", "FontPackSettings", RefreshAllSafe)

ns.Settings = {
    Open = function() win:Show(); RefreshAllSafe() end,
    Toggle = function() if win:IsShown() then win:Hide() else ns.Settings.Open() end end,
}
