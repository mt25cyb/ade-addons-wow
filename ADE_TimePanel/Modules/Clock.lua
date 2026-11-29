--[==[ ADE_TimePanel / Modules/Clock.lua — v15 单面板布局（从 adeTimerHUD r057 迁移）
单一 Frame（唯一边框/背景）：时间(HH)/冒号/分钟/前缀/附加上/下左/下右 + normalTime（常规时间），
按文本实测自动撑开；r057 定位存档 x = 面板中心、comp = 面板中心 - 时间中心（尺寸重算派生量）。
定位改用 ns.FramePosition（与 ade_UIKit b053 同源的零依赖内置副本）：存档 x=面板中心、
y=面板顶边（UIParent 坐标），恒 BOTTOMLEFT 定位，Clamp 只在 Save 端；
r055 ApplyLock 与 r056/r057 派生量逻辑保留。
阵营图标由 UI/FactionIcon.lua 导出 ns.icon，Clock 仅查询其显隐/宽度预留左列并锚定。
]==]
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns

local Clock = {}
ns.Clock = Clock

local frame, textButton
local deltaTime = 0
local layoutComp = 0        -- 面板中心 - 时间中心（本地单位，r057 尺寸重算后的派生偏移，不写存档）
local lastComp = 0
local lastH = 0

local TIME_SIZE = 64
local EXTRA_BASE_SIZE = 20
local PADX, PADY = 6, 8
local GAPX, GAPY, FULLGAP = 2, 4, 8

local fs = {}

local function HexToRGBA(hex)
    hex = tostring(hex or ""):gsub("#", "")
    if #hex == 6 then hex = "ff" .. hex end
    if #hex ~= 8 then return 0, 0, 0, 1 end
    local a = tonumber(hex:sub(1, 2), 16) or 255
    local r = tonumber(hex:sub(3, 4), 16) or 0
    local g = tonumber(hex:sub(5, 6), 16) or 0
    local b = tonumber(hex:sub(7, 8), 16) or 0
    return r / 255, g / 255, b / 255, a / 255
end

local function Settings()
    return ns.db and ns.db.settings or nil
end

local function GetServerTime() return GetGameTime() end
local function GetLocalTime() return tonumber(date("%H")) or 0, tonumber(date("%M")) or 0 end

Clock.FormatDateText = function(...) return ns.TimeFormat.FormatDateText(...) end
Clock.FormatWeekday = function(style) return ns.TimeFormat.FormatWeekday(style) end

local function ExtraFontSize()
    local s = Settings()
    local off = s and tonumber(s.childFontOffset) or 0
    if off < -8 then off = -8 elseif off > 8 then off = 8 end
    return EXTRA_BASE_SIZE + off
end

local function ApplyFontTo(target, group, size)
    if not target or type(group) ~= "table" then return end
    local path = ns.Media.FontPath(group.face)
    target:SetFont(path, size, ns.Media.OutlineFlags(group.outline))
    if group.useClassColor == true then
        local _, class = UnitClass("player")
        local r, g, b = GetClassColor(class)
        if r then target:SetTextColor(r, g, b, 1); return end
    end
    if group.color ~= nil then
        local r, g, b, a = HexToRGBA(group.color)
        target:SetTextColor(r, g, b, a)
    end
end

local function ApplyMeridiemColor(target, group)
    if not target or type(group) ~= "table" then return end
    if group.useClassColor == true then
        local _, class = UnitClass("player")
        local r, g, b = GetClassColor(class)
        if r then target:SetTextColor(r, g, b, 1); return end
    end
    if group.color ~= nil then
        local r, g, b, a = HexToRGBA(group.color)
        target:SetTextColor(r, g, b, a)
    end
end

local function ApplyColonStyle(fonts)
    ApplyFontTo(fs.timeColon, fonts and fonts.time, TIME_SIZE)
    ApplyMeridiemColor(fs.timeColon, fonts and fonts.meridiem)
end

local function ApplyFonts()
    local s = Settings()
    if not s then return end
    ApplyFontTo(fs.time, s.font and s.font.time, TIME_SIZE)
    ApplyFontTo(fs.timeRight, s.font and s.font.time, TIME_SIZE)
    ApplyColonStyle(s.font)
end

local ApplyPosition

local function RefreshLayout()
    local s = Settings()
    if not frame or not s then return end

    local src = s.timeSource or "SERVER"
    local h, m
    if src == "LOCAL" then h, m = GetLocalTime() else h, m = GetServerTime() end
    local use24 = s.use24 == true
    local prefix = s.showPrefix and ((src == "LOCAL") and "[L]" or "[S]") or ""
    local useTrad = s.useTraditionalTime == true and ns.TimeFormat ~= nil
    local timeText = ns.TimeFormat.ClockText(h, m, use24)
    local hh, mm = timeText:match("^(%d+):(%d+)$")
    if useTrad then
        local shichen, ke = ns.TimeFormat.TraditionalParts(h, m)
        fs.time:SetText(shichen)
        fs.timeColon:SetText(":")
        fs.timeRight:SetText(ke)
        fs.normalTime:SetText(timeText)
        fs.normalTime:Show()
    else
        fs.time:SetText(hh or timeText)
        fs.timeColon:SetText(hh and ":" or "")
        fs.timeRight:SetText(hh and mm or "")
        fs.normalTime:Hide()
    end
    fs.prefix:SetText(prefix)
    if prefix ~= "" then fs.prefix:Show() else fs.prefix:Hide() end

    local dm = s.dateMode or "NONE"
    local dateText = ns.TimeFormat.FormatDateText(s.dateFormat, not s.dateHideYear)
    local weekText = ns.TimeFormat.FormatWeekday(s.weekdayStyle)
    local topText, blText, brText = "", "", ""
    local topIsDate, blIsDate, blIsMeridiem = false, false, false
    if not use24 then
        if ns.TimeFormat then
            local style = ns.TimeFormat.EffectiveStyle(s.meridiemStyle, s.forceChineseMeridiem)
            blText = ns.TimeFormat.Format(h, m, style)
            blIsMeridiem = true
        end
        if dm == "DATE" or dm == "BOTH" then
            topText, topIsDate = dateText, true
            if dm == "BOTH" then brText = weekText end
        elseif dm == "WEEKDAY" then
            topText = weekText
        end
    else
        if dm == "DATE" then
            blText, blIsDate = dateText, true
        elseif dm == "WEEKDAY" then
            blText = weekText
        elseif dm == "BOTH" then
            topText, topIsDate = dateText, true
            blText = weekText
        end
    end
    fs.top:SetText(topText)
    fs.bl:SetText(blText)
    fs.br:SetText(brText)

    local f = (Settings() or {}).font or {}
    local csize = ExtraFontSize()
    ApplyFontTo(fs.time, f.time, TIME_SIZE)
    ApplyFontTo(fs.timeRight, f.time, TIME_SIZE)
    ApplyColonStyle(f)
    ApplyFontTo(fs.prefix, f.prefix, csize)
    ApplyFontTo(fs.top, topIsDate and (f.date or f.weekday) or (f.weekday or f.date), csize)
    local blGroup = blIsMeridiem and (f.meridiem or f.weekday)
        or (blIsDate and (f.date or f.weekday) or (f.weekday or f.date))
    ApplyFontTo(fs.bl, blGroup, csize)
    ApplyFontTo(fs.br, f.weekday or f.date, csize)
    if useTrad then
        ApplyFontTo(fs.normalTime, f.meridiem, csize)
        fs.normalTime:SetJustifyH("CENTER")
    end

    local hhW = fs.time:GetStringWidth() or 0
    local colonW = fs.timeColon:GetStringWidth() or 0
    local mmW = fs.timeRight:GetStringWidth() or 0
    local timeW = hhW + colonW + mmW
    local timeH = fs.time:GetStringHeight() or TIME_SIZE
    local normalH = 0
    if useTrad then normalH = fs.normalTime:GetStringHeight() or csize end
    local prefixW = 0
    if prefix ~= "" then prefixW = fs.prefix:GetStringWidth() or 0 end
    local function TextW(fsRef, text)
        return (text ~= "" and (fsRef:GetStringWidth() or 0)) or 0
    end
    local topW = TextW(fs.top, topText)
    local blW = TextW(fs.bl, blText)
    local brW = TextW(fs.br, brText)
    local extraW = math.max(topW, blW + ((brW > 0) and (FULLGAP + brW) or 0))
    local extraH = ((topW > 0) and (csize + GAPY) or 0) + ((blW > 0) and csize or 0)
    local timeBlockH = timeH + ((normalH > 0) and (GAPY + normalH) or 0)
    local contentH = math.max(timeBlockH, extraH)
    local icon = ns.icon
    local iconW = (icon and icon:IsShown()) and (icon:GetWidth() or 28) or 0
    local leftW = math.max(iconW, prefixW)
    local timeLeft = PADX + leftW + ((leftW > 0) and GAPX or 0)
    local totalW = timeLeft + timeW + ((extraW > 0) and (GAPX + extraW) or 0) + PADX
    local totalH = PADY + contentH + PADY
    frame:SetSize(math.max(80, totalW), math.max(40, totalH))

    local timeY = -PADY - (contentH - timeH) / 2
    fs.time:ClearAllPoints()
    fs.time:SetPoint("TOPLEFT", frame, "TOPLEFT", timeLeft, timeY)
    fs.timeColon:ClearAllPoints()
    fs.timeColon:SetPoint("TOPLEFT", fs.time, "TOPRIGHT", 0, 0)
    fs.timeRight:ClearAllPoints()
    fs.timeRight:SetPoint("TOPLEFT", fs.timeColon, "TOPRIGHT", 0, 0)
    if useTrad then
        fs.normalTime:ClearAllPoints()
        fs.normalTime:SetPoint("TOP", fs.timeRight, "BOTTOM", -(hhW + colonW) / 2, -GAPY)
    end
    if icon and icon:IsShown() then
        icon:ClearAllPoints()
        if prefixW > 0 then
            icon:SetPoint("TOPRIGHT", fs.time, "TOPLEFT", -GAPX, 0)
        else
            icon:SetPoint("BOTTOMRIGHT", fs.time, "BOTTOMLEFT", -GAPX, 0)
        end
    end
    if prefixW > 0 then
        fs.prefix:ClearAllPoints()
        if icon and icon:IsShown() then
            fs.prefix:SetPoint("TOPRIGHT", fs.time, "TOPLEFT", -GAPX, -(iconW + GAPY))
        else
            fs.prefix:SetPoint("TOPRIGHT", fs.time, "TOPLEFT", -GAPX, 0)
        end
    end
    if topW > 0 then
        fs.top:ClearAllPoints()
        fs.top:SetPoint("BOTTOMLEFT", fs.timeRight, "RIGHT", GAPX, 0)
        fs.top:SetWidth(extraW)
        fs.top:SetJustifyH(brW > 0 and "RIGHT" or "LEFT")
    end
    if blW > 0 then
        fs.bl:ClearAllPoints()
        fs.bl:SetPoint("TOPLEFT", fs.timeRight, "RIGHT", GAPX, -GAPY)
    end
    if brW > 0 then
        fs.br:SetJustifyH("RIGHT")
        fs.br:ClearAllPoints()
        fs.br:SetPoint("TOPRIGHT", fs.top, "BOTTOMRIGHT", 0, -GAPY)
    end

    local newComp = frame:GetWidth() / 2 - (timeLeft + timeW / 2)
    layoutComp = newComp
    if math.abs(newComp - lastComp) > 0.5 or math.abs(frame:GetHeight() - lastH) > 0.5 then
        lastComp = newComp
        lastH = frame:GetHeight()
        ApplyPosition()
    end
end

function Clock.ApplyLock()
    if not frame then return end
    local s = Settings()
    if not s then return end
    frame:SetMovable(not s.frameLocked)
end

local function ApplyAppearance()
    local s = Settings()
    if not frame or not s then return end
    frame:SetMovable(not s.frameLocked)
    local ar, ag, ab = HexToRGBA(s.frameColor)
    frame:SetBackdropColor(ar, ag, ab, tonumber(s.frameAlpha) or 1)
    local br, bg, bb = HexToRGBA(s.borderColor)
    if s.showBorder then
        frame:SetBackdropBorderColor(br, bg, bb, 1)
    else
        frame:SetBackdropBorderColor(0, 0, 0, 0)
    end
    local panelAlpha = tonumber(s.panelAlpha)
    if panelAlpha == nil then panelAlpha = 1 end
    if panelAlpha < 0 then panelAlpha = 0 elseif panelAlpha > 1 then panelAlpha = 1 end
    frame:SetAlpha(panelAlpha)
    frame:SetShown(s.shown == true)
end

local function ApplyScale()
    local s = Settings()
    if not frame or not s then return end
    local scale = tonumber(s.panelScale) or 1
    if scale < 0.5 then scale = 0.5 elseif scale > 2 then scale = 2 end
    frame:SetScale(scale)
end

local function DefaultPosition()
    return {
        x = UIParent:GetWidth() / 2,
        y = UIParent:GetHeight() - 10,
    }
end

ApplyPosition = function()
    local s = Settings()
    if not frame or not s then return end
    local pos = s.position
    if type(pos) ~= "table" then pos = {}; s.position = pos end
    if pos.point ~= nil or not tonumber(pos.x) or not tonumber(pos.y) then
        pos.point = nil
        local d = DefaultPosition()
        pos.x, pos.y = d.x, d.y
    end
    -- 统一走内置 FramePosition：Apply 不 Clamp，Clamp 只在 Save 端
    ns.FramePosition.Apply(frame, pos)
end

function Clock.CenterHorizontally()
    local s = Settings()
    if not s or not frame then return end
    s.position.x = UIParent:GetWidth() / 2 + layoutComp * ns.FramePosition.Ratio(frame)
    ApplyPosition()
end

function Clock.CenterPanelHorizontally()
    local s = Settings()
    if not s or not frame then return end
    s.position.x = UIParent:GetWidth() / 2
    ApplyPosition()
end

function Clock.ApplyAll()
    ApplyAppearance()
    ApplyScale()
    ApplyPosition()
    ApplyFonts()
    RefreshLayout()
end

function Clock.ResetPosition()
    local s = Settings()
    if not s or not frame then return end
    s.panelScale = ns.defaults.settings.panelScale
    ApplyScale()
    if type(s.position) ~= "table" then s.position = {} end
    local d = DefaultPosition()
    s.position.point = nil
    s.position.x, s.position.y = d.x, d.y
    ApplyPosition()
end

local function NewBackdrop()
    return {
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    }
end

local function BuildFrame()
    frame = CreateFrame("Frame", "AdeTimePanelFrame", UIParent, "BackdropTemplate")
    frame:SetFrameStrata("LOW")
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:SetBackdrop(NewBackdrop())

    textButton = CreateFrame("Button", nil, frame)
    textButton:SetPoint("TOPLEFT")
    textButton:SetPoint("BOTTOMRIGHT")
    textButton:SetScript("OnMouseDown", function(_, button)
        local s = Settings()
        if button == "LeftButton" and s and not s.frameLocked then
            ns.FramePosition.BeginDrag(frame)
        end
    end)
    textButton:SetScript("OnMouseUp", function(_, button)
        if button ~= "LeftButton" then return end
        local s = Settings()
        if not s then return end
        if type(s.position) ~= "table" then s.position = {} end
        s.position.point = nil  -- 清老档锚点标记
        ns.FramePosition.FinishDrag(frame, s.position)
    end)

    fs.time = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs.timeColon = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs.timeRight = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs.normalTime = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs.prefix = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs.top = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs.bl = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fs.br = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    for _, f in pairs(fs) do
        f:SetJustifyV("TOP")
        f:SetJustifyH("LEFT")
    end
    fs.normalTime:SetJustifyH("CENTER")
    fs.normalTime:Hide()

    frame:SetScript("OnUpdate", function(_, elapsed)
        deltaTime = deltaTime + elapsed
        if deltaTime > 1.0 then
            RefreshLayout()
            deltaTime = 0
        end
    end)

    ns.clockFrame = frame
end

function Clock.Init()
    if frame then return end
    BuildFrame()
    Clock.ApplyAll()
end
