-- adeTimePanel_CNStyle / Modules/LunarDate.lua — 公历转农历 API
-- 自 _temp/lunarDay.lua 包装（算法与数据表逐字保留）；数据源 lunarDay_A.lua，
-- 节气 Meeus ch.25 太阳视黄经 + Newton 求根 + Espenak–Meeus ΔT。
-- 支持公历 1901-2099；Convert 返回 {year, monthName, dayName, lunarDate,
-- festival, solarTerm, zodiac, yearGanZhi, yearZhi, dayGanZhi, ...}。
local ns = _G.ADE_TimePanel or {}
local M = {}
local floor, sin, rad = math.floor, math.sin, math.rad

local TIAN_GAN    = {"甲","乙","丙","丁","戊","己","庚","辛","壬","癸"}
local DI_ZHI      = {"子","丑","寅","卯","辰","巳","午","未","申","酉","戌","亥"}
local SHENG_XIAO  = {"鼠","牛","虎","兔","龙","蛇","马","羊","猴","鸡","狗","猪"}
local MONTH_NAMES = {"正","二","三","四","五","六","七","八","九","十","冬","腊"}
local DAY_NAMES   = {
    "初一","初二","初三","初四","初五","初六","初七","初八","初九","初十",
    "十一","十二","十三","十四","十五","十六","十七","十八","十九","二十",
    "廿一","廿二","廿三","廿四","廿五","廿六","廿七","廿八","廿九","三十"
}

local dateLunarInfo = {
    { 0, 2, 19, 19168}, { 0, 2,  8, 42352}, { 5, 1, 29, 21096}, { 0, 2, 16, 53856}, { 0, 2,  4, 55632},
    { 4, 1, 25, 27304}, { 0, 2, 13, 22176}, { 0, 2,  2, 39632}, { 2, 1, 22, 19176}, { 0, 2, 10, 19168},
    { 6, 1, 30, 42200}, { 0, 2, 18, 42192}, { 0, 2,  6, 53840}, { 5, 1, 26, 54568}, { 0, 2, 14, 46400},
    { 0, 2,  3, 54944}, { 2, 1, 23, 38608}, { 0, 2, 11, 38320}, { 7, 2,  1, 18872}, { 0, 2, 20, 18800},
    { 0, 2,  8, 42160}, { 5, 1, 28, 45656}, { 0, 2, 16, 27216}, { 0, 2,  5, 27968}, { 4, 1, 24, 44456},
    { 0, 2, 13, 11104}, { 0, 2,  2, 38256}, { 2, 1, 23, 18808}, { 0, 2, 10, 18800}, { 6, 1, 30, 25776},
    { 0, 2, 17, 54432}, { 0, 2,  6, 59984}, { 5, 1, 26, 27976}, { 0, 2, 14, 23248}, { 0, 2,  4, 11104},
    { 3, 1, 24, 37744}, { 0, 2, 11, 37600}, { 7, 1, 31, 51560}, { 0, 2, 19, 51536}, { 0, 2,  8, 54432},
    { 6, 1, 27, 55888}, { 0, 2, 15, 46416}, { 0, 2,  5, 22176}, { 4, 1, 25, 43736}, { 0, 2, 13,  9680},
    { 0, 2,  2, 37584}, { 2, 1, 22, 51544}, { 0, 2, 10, 43344}, { 7, 1, 29, 46248}, { 0, 2, 17, 27808},
    { 0, 2,  6, 46416}, { 5, 1, 27, 21928}, { 0, 2, 14, 19872}, { 0, 2,  3, 42416}, { 3, 1, 24, 21176},
    { 0, 2, 12, 21168}, { 8, 1, 31, 43344}, { 0, 2, 18, 59728}, { 0, 2,  8, 27296}, { 6, 1, 28, 44368},
    { 0, 2, 15, 43856}, { 0, 2,  5, 19296}, { 4, 1, 25, 42352}, { 0, 2, 13, 42352}, { 0, 2,  2, 21088},
    { 3, 1, 21, 59696}, { 0, 2,  9, 55632}, { 7, 1, 30, 23208}, { 0, 2, 17, 22176}, { 0, 2,  6, 38608},
    { 5, 1, 27, 19176}, { 0, 2, 15, 19152}, { 0, 2,  3, 42192}, { 4, 1, 23, 53864}, { 0, 2, 11, 53840},
    { 8, 1, 31, 54568}, { 0, 2, 18, 46400}, { 0, 2,  7, 46752}, { 6, 1, 28, 38608}, { 0, 2, 16, 38320},
    { 0, 2,  5, 18864}, { 4, 1, 25, 42168}, { 0, 2, 13, 42160}, {10, 2,  2, 45656}, { 0, 2, 20, 27216},
    { 0, 2,  9, 27968}, { 6, 1, 29, 44448}, { 0, 2, 17, 43872}, { 0, 2,  6, 38256}, { 5, 1, 27, 18808},
    { 0, 2, 15, 18800}, { 0, 2,  4, 25776}, { 3, 1, 23, 27216}, { 0, 2, 10, 59984}, { 8, 1, 31, 27432},
    { 0, 2, 19, 23232}, { 0, 2,  7, 43872}, { 5, 1, 28, 37736}, { 0, 2, 16, 37600}, { 0, 2,  5, 51552},
    { 4, 1, 24, 54440}, { 0, 2, 12, 54432}, { 0, 2,  1, 55888}, { 2, 1, 22, 23208}, { 0, 2,  9, 22176},
    { 7, 1, 29, 43736}, { 0, 2, 18,  9680}, { 0, 2,  7, 37584}, { 5, 1, 26, 51544}, { 0, 2, 14, 43344},
    { 0, 2,  3, 46240}, { 4, 1, 23, 46416}, { 0, 2, 10, 44368}, { 9, 1, 31, 21928}, { 0, 2, 19, 19360},
    { 0, 2,  8, 42416}, { 6, 1, 28, 21176}, { 0, 2, 16, 21168}, { 0, 2,  5, 43312}, { 4, 1, 25, 29864},
    { 0, 2, 12, 27296}, { 0, 2,  1, 44368}, { 2, 1, 22, 19880}, { 0, 2, 10, 19296}, { 6, 1, 29, 42352},
    { 0, 2, 17, 42208}, { 0, 2,  6, 53856}, { 5, 1, 26, 59696}, { 0, 2, 13, 54576}, { 0, 2,  3, 23200},
    { 3, 1, 23, 27472}, { 0, 2, 11, 38608}, {11, 1, 31, 19176}, { 0, 2, 19, 19152}, { 0, 2,  8, 42192},
    { 6, 1, 28, 53848}, { 0, 2, 15, 53840}, { 0, 2,  4, 54560}, { 5, 1, 24, 55968}, { 0, 2, 12, 46496},
    { 0, 2,  1, 22224}, { 2, 1, 22, 19160}, { 0, 2, 10, 18864}, { 7, 1, 30, 42168}, { 0, 2, 17, 42160},
    { 0, 2,  6, 43600}, { 5, 1, 26, 46376}, { 0, 2, 14, 27936}, { 0, 2,  2, 44448}, { 3, 1, 23, 21936},
    { 0, 2, 11, 37744}, { 8, 2,  1, 18808}, { 0, 2, 19, 18800}, { 0, 2,  8, 25776}, { 6, 1, 28, 27216},
    { 0, 2, 15, 59984}, { 0, 2,  4, 27424}, { 4, 1, 24, 43872}, { 0, 2, 12, 43744}, { 0, 2,  2, 37600},
    { 3, 1, 21, 51568}, { 0, 2,  9, 51552}, { 7, 1, 29, 54440}, { 0, 2, 17, 54432}, { 0, 2,  5, 55888},
    { 5, 1, 26, 23208}, { 0, 2, 14, 22176}, { 0, 2,  3, 42704}, { 4, 1, 23, 21224}, { 0, 2, 11, 21200},
    { 8, 1, 31, 43352}, { 0, 2, 19, 43344}, { 0, 2,  7, 46240}, { 6, 1, 27, 46416}, { 0, 2, 15, 44368},
    { 0, 2,  5, 21920}, { 4, 1, 24, 42448}, { 0, 2, 12, 42416}, { 0, 2,  2, 21168}, { 3, 1, 22, 43320},
    { 0, 2,  9, 26928}, { 7, 1, 29, 29336}, { 0, 2, 17, 27296}, { 0, 2,  6, 44368}, { 5, 1, 26, 19880},
    { 0, 2, 14, 19296}, { 0, 2,  3, 42352}, { 4, 1, 24, 21104}, { 0, 2, 10, 53856}, { 8, 1, 30, 59696},
    { 0, 2, 18, 54560}, { 0, 2,  7, 55968}, { 6, 1, 27, 27472}, { 0, 2, 15, 22224}, { 0, 2,  5, 19168},
    { 4, 1, 25, 42216}, { 0, 2, 12, 42192}, { 0, 2,  1, 53584}, { 2, 1, 21, 55592}, { 0, 2,  9, 54560}
}

local BEGIN_YEAR, END_YEAR = 1901, 2099

local SOLAR_TERMS = {
    "小寒","大寒","立春","雨水","惊蛰","春分","清明","谷雨",
    "立夏","小满","芒种","夏至","小暑","大暑","立秋","处暑",
    "白露","秋分","寒露","霜降","立冬","小雪","大雪","冬至"
}
-- 各节气太阳视黄经目标（度，小寒 285° 起）
local TERM_LONGITUDE = {285,300,315,330,345,0,15,30,45,60,75,90,105,120,135,150,165,180,195,210,225,240,255,270}

-- 公历当年第几天查表（1 月 1 日 = 1），避免每次调用分配表
local DOY_NORMAL = {0,31,59,90,120,151,181,212,243,273,304,334}
local DOY_LEAP   = {0,31,60,91,121,152,182,213,244,274,305,335}

-- 传统节日（农历固定日期；闰月不匹配）
local FESTIVALS = {
    [1]  = {[1]="春节", [15]="元宵节"}, [2]  = {[2]="龙抬头"},
    [5]  = {[5]="端午节"}, [7]  = {[7]="七夕节", [15]="中元节"},
    [8]  = {[15]="中秋节"}, [9]  = {[9]="重阳节"},
    [10] = {[1]="寒衣节"}, [12] = {[8]="腊八节"},
}

-- ΔT（TT − UT，秒），Espenak–Meeus 分段多项式（1900–2150）
local function deltaTSeconds(year)
    if year < 1920 then
        local t = year - 1900
        return -2.79 + 1.494119*t - 0.0598939*t^2 + 0.0061966*t^3 - 0.000197*t^4
    elseif year < 1941 then
        local t = year - 1920
        return 21.20 + 0.84493*t - 0.076100*t^2 + 0.0020936*t^3
    elseif year < 1961 then
        local t = year - 1950
        return 29.07 + 0.407*t - t^2/233 + t^3/2547
    elseif year < 1986 then
        local t = year - 1975
        return 45.45 + 1.067*t - t^2/260 - t^3/718
    elseif year < 2005 then
        local t = year - 2000
        return 63.86 + 0.3345*t - 0.060374*t^2 + 0.0017275*t^3 + 0.000651814*t^4 + 0.00002373599*t^5
    elseif year < 2050 then
        local t = year - 2000
        return 62.92 + 0.32217*t + 0.005589*t^2
    end
    local u = (year - 1820) / 100
    return -20 + 32*u*u - 0.5628*(2150 - year)
end

-- 公历日期 → 儒略日；JD(UT) → JDE（力学时）
local function julianDay(y, m, d)
    if m <= 2 then y = y - 1; m = m + 12 end
    local a = floor(y / 100)
    return floor(365.25*(y+4716)) + floor(30.6001*(m+1)) + d + 2 - a + floor(a/4) - 1524.5
end

local function jdToJDE(jd)
    return jd + deltaTSeconds(2000 + (jd - 2451545)/365.25) / 86400
end

-- 太阳视黄经（度，[0,360)），输入 JDE；Meeus ch.25 低精度 ~0.01°
local function sunLongitude(jde)
    local T = (jde - 2451545) / 36525
    local l0 = 280.46646 + 36000.76983*T + 0.0003032*T*T
    local m  = 357.52911 + 35999.05029*T - 0.0001537*T*T
    local mr = rad(m)
    local c  = (1.914602 - 0.004817*T - 0.000014*T*T)*sin(mr)
             + (0.019993 - 0.000101*T)*sin(2*mr) + 0.000289*sin(3*mr)
    return (l0 + c - 0.00569 - 0.00478*sin(rad(125.04 - 1934.136*T))) % 360
end

-- 第 idx 个节气（0=小寒）在 year 年的 UT 儒略日：平黄经速度取初值 + Newton 迭代
local function termJD(year, idx)
    local target = TERM_LONGITUDE[idx + 1]
    local jan1 = julianDay(year, 1, 1)
    local jd = jan1 + ((target - sunLongitude(jdToJDE(jan1))) % 360) / 0.98565
    for _ = 1, 10 do
        jd = jd - ((sunLongitude(jdToJDE(jd)) - target + 180) % 360 - 180) / 0.98565
    end
    return jd
end

-- 公历日期 → 距 1970-01-01 天数；天序号 → 公历年月日（互逆）
local function daysFromCivil(y, m, d)
    y = y - (m <= 2 and 1 or 0)
    local era = floor(y/400)
    local yoe = y - era*400
    local mp = m + (m > 2 and -3 or 9)
    local doe = yoe*365 + floor(yoe/4) - floor(yoe/100) + floor((153*mp+2)/5) + d - 1
    return era*146097 + doe - 719468
end

local function civilFromDays(z)
    z = z + 719468
    local era = floor(z/146097)
    local doe = z - era*146097
    local yoe = floor((doe - floor(doe/1460) + floor(doe/36524) - floor(doe/146096))/365)
    local doy = doe - (365*yoe + floor(yoe/4) - floor(yoe/100))
    local mp = floor((5*doy + 2)/153)
    local d = doy - floor((153*mp + 2)/5) + 1
    local m = mp + (mp < 10 and 3 or -9)
    return yoe + era*400 + (m <= 2 and 1 or 0), m, d
end

-- 按年缓存 24 节气日期：Convert 每次调用只需一次查表，避免 24×10 次重复求根
local termCache = {}
local function yearTerms(y)
    local cached = termCache[y]
    if cached then return cached end
    cached = {}
    for i = 0, 23 do
        local jd = termJD(y, i) + 8/24 + 0.5
        local z = floor(jd) - 2440588
        cached[i + 1] = {civilFromDays(z)}
    end
    termCache[y] = cached
    return cached
end

local function solarTermOn(y, m, d)
    local terms = yearTerms(y)
    for i = 1, 24 do
        local t = terms[i]
        if t[1] == y and t[2] == m and t[3] == d then return SOLAR_TERMS[i] end
    end
end

local function isLeapYear(y)
    return (y % 4 == 0 and y % 100 ~= 0) or y % 400 == 0
end

local function dayOfYear(y, m, d)
    return (isLeapYear(y) and DOY_LEAP or DOY_NORMAL)[m] + d
end

local function yearInfo(y, index)
    if y < BEGIN_YEAR or y > END_YEAR then return nil end
    return dateLunarInfo[y - BEGIN_YEAR + 1][index]
end

-- 该农历年第 m 月是否大月（30 天）；掩码：正月 bit15，逐月右移
local function isBigMonth(y, m)
    local mask = yearInfo(y, 4)
    return mask ~= nil and floor(mask / 2^(16 - m)) % 2 == 1
end

-- 核心：公历 → 农历
local function solar2Lunar(y, m, d)
    if y < BEGIN_YEAR or y > END_YEAR then return nil end
    local leapMonth, springM, springD = yearInfo(y, 1), yearInfo(y, 2), yearInfo(y, 3)
    local lunarDayCount = dayOfYear(y, m, d) - dayOfYear(y, springM, springD) + 1
    local lunarYear = y
    if lunarDayCount <= 0 then
        lunarYear = y - 1
        if lunarYear < BEGIN_YEAR then return nil end
        leapMonth, springM, springD = yearInfo(lunarYear, 1), yearInfo(lunarYear, 2), yearInfo(lunarYear, 3)
        lunarDayCount = dayOfYear(y, m, d) - dayOfYear(lunarYear, springM, springD) + 1
            + (isLeapYear(lunarYear) and 366 or 365)
    end
    local lunarMonth = 1
    while lunarMonth <= 13 do
        local days = isBigMonth(lunarYear, lunarMonth) and 30 or 29
        if lunarDayCount <= days then break end
        lunarDayCount = lunarDayCount - days
        lunarMonth = lunarMonth + 1
    end
    local isLeap = false
    if leapMonth > 0 and leapMonth < lunarMonth then
        lunarMonth = lunarMonth - 1
        isLeap = (lunarMonth == leapMonth)
    end
    return {year = lunarYear, month = lunarMonth, day = lunarDayCount, leap = isLeap}
end

local function festivalOn(l)
    if l.leap then return end
    local row = FESTIVALS[l.month]
    if row then return row[l.day] end
    if l.month == 12 and l.day == (isBigMonth(l.year, 12) and 30 or 29) then return "除夕" end
end

-- 干支：甲子日基准 2000-01-07
local GANZHI_BASE = daysFromCivil(2000, 1, 7)
local function ganZhi(n)
    local i = n % 60
    return TIAN_GAN[i % 10 + 1] .. DI_ZHI[i % 12 + 1]
end

--- 公历转农历主 API
---@param y number 公历年（1901-2099）
---@param m number 公历月（1-12）
---@param d number 公历日
---@return table|nil {year, month, day, leap, monthName, dayName, lunarDate,
---                   festival, solarTerm, zodiac, yearGanZhi, yearZhi, dayGanZhi}
function M.Convert(y, m, d)
    y, m, d = tonumber(y), tonumber(m), tonumber(d)
    if not y or not m or not d then return end
    local l = solar2Lunar(y, m, d)
    if not l then return end
    local monthName = (l.leap and "闰" or "") .. MONTH_NAMES[l.month] .. "月"
    local dayName = DAY_NAMES[l.day] or tostring(l.day)
    return {
        year = l.year, month = l.month, day = l.day, leap = l.leap,
        monthName = monthName, dayName = dayName, lunarDate = monthName .. dayName,
        festival = festivalOn(l), solarTerm = solarTermOn(y, m, d),
        zodiac = SHENG_XIAO[(l.year - 4) % 12 + 1],
        yearGanZhi = ganZhi(l.year - 4),
        yearZhi = DI_ZHI[(l.year - 4) % 12 + 1],
        dayGanZhi = ganZhi(daysFromCivil(y, m, d) - GANZHI_BASE),
    }
end

--- 取当天（WoW 全局 date 优先，标准 Lua 回退 os.date）
function M.Today()
    local t = (date and date("*t")) or (os and os.date and os.date("*t"))
    if t then return M.Convert(t.year, t.month, t.day) end
end

M.SOLAR_TERMS = SOLAR_TERMS
M.FESTIVALS = FESTIVALS
M.BEGIN_YEAR, M.END_YEAR = BEGIN_YEAR, END_YEAR

ns.CNStyle_LunarDate = M
return M
