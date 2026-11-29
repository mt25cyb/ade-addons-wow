--[==[ adeTimerHUD / Modules/Clock.lua — v15 单面板布局（规划 §三十二）
单一 Frame（唯一边框/背景）：时间(HH)/冒号/分钟/前缀/附加上/下左/下右 + normalTime（常规时间），
按文本实测自动撑开；r057 定位存档 x = 面板中心、comp = 面板中心 - 时间中心（尺寸重算派生量）。
v9（§十五）：单面板五元素；v9.1（§十六）：前缀独立 FS；
v10（§十七）：附加区宽度回填「附加上」、9 种日期格式、年份开关反转、星期样式；
v12（§二十六）：主时间拆 HH/:/MM 三段——冒号 FS 字体随时间组、颜色随 AM/PM 组；
v13（§二十七）：定位重构（r031）存档改绝对坐标，定位恒 BOTTOMLEFT；
v14（§三十一）：删除闹钟（fs.alarm 与 AlarmClock 模块移除）；时间区左侧新增
  阵营小图标（28×28，TimerUI 创建于 textButton 内）——显示前缀时图标在前缀上方
  （右上锚时间左上），隐藏前缀时图标右下锚时间左下；Clock 负责预留左列宽度并
  锚定图标与前缀；计时横条/菜单由 TimerUI 管理。
v15（§三十二 / r036，r038 放宽）：中国传统计时——useTraditionalTime 开启时主时间三段
  显示「戌时:七刻」，常规 h:mm 移入原闹钟位置（时间串下方居中，小字）；12h/24h 均可
  启用，AM/PM 仍由 not use24 分支按常规时段设置独立渲染；独立函数在
  TimeFormat.Traditional(Parts)；AM/PM 下拉删「中国古代计时」项。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local Clock = {}
ns.Clock = Clock

local L = ns.L or {}

local frame, textButton
local deltaTime = 0
local layoutComp = 0        -- 面板中心 - 时间中心（本地单位，r057 尺寸重算后的派生偏移，不写存档）
local lastComp = 0          -- 仅在布局变化时重定位，避免打断拖动
local lastH = 0             -- 上次面板高度（变化时需重定位保持顶边）

local TIME_SIZE = 64
local EXTRA_BASE_SIZE = 20
local PADX, PADY = 6, 8         -- 面板内边距（减小以紧贴）
local GAPX, GAPY, FULLGAP = 2, 4, 8

local fs = {}

--- 8 位 hex（AARRGGBB）→ r,g,b,a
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

-- 格式化统一在 TimeFormat；保留两个别名供 Options 预览调用（避免外部调用点断裂）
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
    -- color 缺省时不动颜色（字体组未配置颜色时保留现有颜色）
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

--- AM/PM 组颜色（含职业色）：主时间冒号与 AM/PM 标记共用（r029）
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

--- 主冒号唯一着色入口（r037）：常规 HH:MM 与传统「戌时:七刻」共用同一规则——
--- 字体/描边/字号随时间组，颜色由 AM/PM 组（含职业色）覆盖。原先 ApplyFonts 与
--- RefreshLayout 各写一遍，已收敛到此处，避免两种模式日后漂移。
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

-- 前向声明：RefreshLayout 尾部调用；若等到后部 local function 定义再引用，
-- 词法作用域会把它解析为全局 nil（r015 崩溃 Clock.lua:250 的根因）。
local ApplyPosition
local ParentRatio  -- r056：RefreshLayout 补偿左缘要用，提前声明（定义在下方）

--- 全量刷新：决定附加内容 → 实测尺寸 → 锚点 → 定位补偿
local function RefreshLayout()
    local s = Settings()
    if not frame or not s then return end

    -- 时间（单选源）；前缀缩写独立 FS 显示，不再拼接进时间文本
    local src = s.timeSource or "SERVER"
    local h, m
    if src == "LOCAL" then h, m = GetLocalTime() else h, m = GetServerTime() end
    local use24 = s.use24 == true
    local prefix = s.showPrefix and ((src == "LOCAL") and "[L]" or "[S]") or ""
    -- r038：传统计时与 12/24 制解耦——12h 下也可启用。主三段显示「戌时:七刻」，常规
    -- h:mm 移到原闹钟位置（fs.normalTime）；AM/PM 仍由下方 not use24 分支按 meridiemStyle
    -- 的常规设置独立渲染，不受传统计时影响。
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
        -- r029：时间拆为 HH/:/MM 三段，冒号独立 FS 以便随 AM/PM 组着色（含职业色）；
        -- 拆分失败（异常文本）时整体回退到 fs.time、冒号/分钟段为空文本
        fs.time:SetText(hh or timeText)
        fs.timeColon:SetText(hh and ":" or "")
        fs.timeRight:SetText(hh and mm or "")
        fs.normalTime:Hide()
    end
    fs.prefix:SetText(prefix)
    if prefix ~= "" then fs.prefix:Show() else fs.prefix:Hide() end

    -- 附加元素内容（12h/24h × dateMode 映射见规划 §十五）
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
        -- 24h：DATE→下左日期；WEEKDAY→下左星期；
        --      BOTH→「附加上」日期 +「附加下左」星期；「附加下右」留空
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

    -- 附加元素字体组跟随内容（日期用 date 组，星期/标记用 weekday 组）
    local f = (Settings() or {}).font or {}
    local csize = ExtraFontSize()
    ApplyFontTo(fs.time, f.time, TIME_SIZE)
    ApplyFontTo(fs.timeRight, f.time, TIME_SIZE)
    -- 冒号：常规与传统共用 ApplyColonStyle（r037）
    ApplyColonStyle(f)
    ApplyFontTo(fs.prefix, f.prefix, csize)
    ApplyFontTo(fs.top, topIsDate and (f.date or f.weekday) or (f.weekday or f.date), csize)
    -- AM/PM 用独立 meridiem 组；24h 的日期/星期仍走 date/weekday 组
    local blGroup = blIsMeridiem and (f.meridiem or f.weekday)
        or (blIsDate and (f.date or f.weekday) or (f.weekday or f.date))
    ApplyFontTo(fs.bl, blGroup, csize)
    ApplyFontTo(fs.br, f.weekday or f.date, csize)
    if useTrad then
        ApplyFontTo(fs.normalTime, f.meridiem, csize)
        fs.normalTime:SetJustifyH("CENTER")
    end

    -- 实测尺寸（时间 = HH + : + MM 三段之和，口径与单 FS 一致）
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
    -- 左列：前缀显示时「图标 28×28 在上、前缀在下」；前缀隐藏时仅图标（底边对齐时间底边）。
    -- 图标显隐由 TimerUI 维护，Clock 查询其 IsShown 决定预留宽度，避免与时间重叠。
    local icon = ns.timerIcon
    local iconW = (icon and icon:IsShown()) and (icon:GetWidth() or 28) or 0
    local leftW = math.max(iconW, prefixW)
    local timeLeft = PADX + leftW + ((leftW > 0) and GAPX or 0)
    local totalW = timeLeft + timeW + ((extraW > 0) and (GAPX + extraW) or 0) + PADX
    local totalH = PADY + contentH + PADY
    frame:SetSize(math.max(80, totalW), math.max(40, totalH))

    -- 时间区整体（主时间 + 传统计时的常规时间行）在内容区垂直居中；X 从 timeLeft 起，
    -- 冒号/分钟段右接。r069：原先只按 timeH 居中，normalTime 挂在 timeRight BOTTOM
    -- 下方，底部会多吃 (GAPY + normalH)/2；切换字库后描边/字高变大即溢出面板。
    local timeY = -PADY - (contentH - timeBlockH) / 2
    fs.time:ClearAllPoints()
    fs.time:SetPoint("TOPLEFT", frame, "TOPLEFT", timeLeft, timeY)
    fs.timeColon:ClearAllPoints()
    fs.timeColon:SetPoint("TOPLEFT", fs.time, "TOPRIGHT", 0, 0)
    fs.timeRight:ClearAllPoints()
    fs.timeRight:SetPoint("TOPLEFT", fs.timeColon, "TOPRIGHT", 0, 0)
    if useTrad then
        -- 原闹钟位置：时间整串中心（timeRight BOTTOM 中心左移 (hh+冒号)/2）下方 GAPY
        fs.normalTime:ClearAllPoints()
        fs.normalTime:SetPoint("TOP", fs.timeRight, "BOTTOM", -(hhW + colonW) / 2, -GAPY)
    end
    -- 左列图标锚点随「显示缩写前缀」切换（r035 用户要求）：
    --   前缀显示：左列为「图标在上 / 前缀在下」→ 图标右上锚时间左上；
    --   前缀隐藏：左列只有图标 → 图标右下锚时间左下（与时间底边对齐）。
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
    -- 附加上：左下对齐时间右中（整个时间串右缘 = timeRight RIGHT）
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
    -- 附加下右：右上对齐「附加上」右下；右对齐使文本右侧与附加上齐平
    if brW > 0 then
        fs.br:SetJustifyH("RIGHT")
        fs.br:ClearAllPoints()
        fs.br:SetPoint("TOPRIGHT", fs.top, "BOTTOMRIGHT", 0, -GAPY)
    end

    -- r057：layoutComp = 面板中心 - 时间中心（本地单位），尺寸重算后的派生偏移；
    -- 存档 x 是面板中心，comp 变化不写存档，只按新尺寸重定位（面板中心与顶边保持存档值）。
    local newComp = frame:GetWidth() / 2 - (timeLeft + timeW / 2)
    layoutComp = newComp
    -- 尺寸/补偿变化时重定位；防抖避免打断拖动
    if math.abs(newComp - lastComp) > 0.5 or math.abs(frame:GetHeight() - lastH) > 0.5 then
        lastComp = newComp
        lastH = frame:GetHeight()
        ApplyPosition()
    end
end

-- r055：锁定/解锁专用入口——只切可移动性，不重定位、不改缩放（参考 CompassHUD
-- UpdateHUDSettings.lua:5046-5051：Lock 只 EnableMouse/SetMovable/清拖动脚本）。
-- 之前的 frameLocked 走 ApplyAll→ApplyPosition，用存档坐标重算一次导致跳位。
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

-- r031 定位（参考 CompassHUD ResetPosition，_temp/CompassHUD_1.6.4f_zhCN/CompassHUD.lua:5029）：
-- 存档为绝对坐标（UIParent 坐标系），**不存锚点**——拖动后 WoW 会改写 GetPoint 的锚点，
-- 旧的 point+offset 机制因此失效（居中/重置落在错误基准）。
--   r057：position.x = 面板中心 X；position.y = 面板顶边 Y（均为 UIParent 坐标）。
--   r031~r056 的 x 曾是时间文本中心 X；r057 改为面板中心，layoutComp（面板中心 -
--   时间中心，本地单位）降为尺寸重算派生量，仅供测量/居中，不再写入存档。
-- 定位恒 SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", offset)；offset = 面板中心 ÷ ratio
-- 减面板本地半宽（ratio = frame eff ÷ UIParent eff，r032 修正：不能直接用 effectiveScale，
-- 否则含 UIScale 会被重复换算，面板飞出屏幕）。
-- r032 换算系数：SetPoint offset 相对父（UIParent）坐标的缩放比 = frame eff ÷ parent eff。
-- 不能直接用 frame:GetEffectiveScale()——它含 UIParent 的 UIScale，多除一次会让
-- 显示位置 = 存档值 ÷ UIScale，UIScale<1（1080p 默认 ≈0.71）时面板飞出屏幕顶。
-- r070 补充：GetLeft/GetTop 与 SetPoint offset 同为 frame 本地坐标，存档 x/y 则是
-- UIParent 坐标；Apply 除 ratio、Save 乘 ratio 才能往返一致。
ParentRatio = function()
    return ns.FramePosition.Ratio(frame)
end

--- 默认位置：面板中心 = 屏幕水平中线（r057）；面板顶边距屏幕顶边 10（UIParent 坐标单位）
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
    -- 老档防御：残留 point 字段（旧锚点语义）或 x/y 缺失 → 落默认位（r006 不迁移）
    if pos.point ~= nil or not tonumber(pos.x) or not tonumber(pos.y) then
        pos.point = nil
        local d = DefaultPosition()
        pos.x, pos.y = d.x, d.y
    end
    -- r061/r071：落点统一走 FramePosition.Apply，拖动结束统一走 FramePosition.FinishDrag
    -- （内部 Save 含 Clamp），存→取往返一致不跳位；不再保留本地 SavePosition。
    ns.FramePosition.Apply(frame, pos)
end

--- 「水平居中 - 时间」（r057）：面板中心清零（= 屏幕中线）后偏移 layoutComp×ratio，
--- 使时间文本中心落在屏幕中线（comp = 面板中心 - 时间中心 ⇒ x面板 = W/2 + comp×ratio）。
--- 不动 Y；按 UIParent 实际宽度重算，与当前位置无关，拖到屏幕最左/最右也能回来。
function Clock.CenterHorizontally()
    local s = Settings()
    if not s or not frame then return end
    s.position.x = UIParent:GetWidth() / 2 + layoutComp * ParentRatio()
    ApplyPosition()
end

--- 「水平居中 - 面板」（r057）：存档基础值直接清零——面板中心 X = 屏幕中线，无偏移。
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
    RefreshLayout()  -- 内部在 layoutComp 定稿后再 ApplyPosition
end

function Clock.ResetPosition()
    local s = Settings()
    if not s or not frame then return end
    s.panelScale = ns.defaults.settings.panelScale
    ApplyScale()  -- 先复位缩放，eff 变化后再按当前尺寸计算默认坐标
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
    -- 单一面板（唯一边框/背景），所有文本直接挂在其上
    frame = CreateFrame("Frame", "AdeTimerHUDFrame", UIParent, "BackdropTemplate")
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
    fs.timeColon = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")  -- r029 冒号独立段
    fs.timeRight = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")  -- r029 分钟段
    fs.normalTime = textButton:CreateFontString(nil, "ARTWORK", "GameFontNormal")  -- r036：常规 HH:MM（原闹钟位置）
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
