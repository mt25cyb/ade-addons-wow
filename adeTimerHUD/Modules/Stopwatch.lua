--[==[ adeTimerHUD / Modules/Stopwatch.lua — 正计时 + 记录 + 副本/首领自动计时（规划 §三十一）
一比一移植 MiniTimer 的 `state/startTime/accumulated`、`RecordTime`、`UpdateAutoCheck`，
并新增 ENCOUNTER_START/END 首领行计时（Q2 确认；事件签名实证 `_2-4_Events.md:1211,1213`）。
r039：手动 / 副本（含首领）/ 飞行拆成三套完全独立的状态机——各写各的记录、互不启动对方。
本模块只管数据与状态，界面刷新由 TimerUI 读取 GetElapsed/GetRecords 完成。
记录按角色隔离（`UnitName-GetRealmName`），上限 20 条，存档 `ADEDB_TIMERHUD.recordsByChar`。
]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns

local Stopwatch = {}
ns.Stopwatch = Stopwatch

local L = ns.L or {}

local RECORD_LIMIT = 20
local charKey = UnitName("player") .. "-" .. GetRealmName()

-- r039：三套独立计时状态（stopped / running / paused），互不驱动对方
-- r045：第四套 combat（r047 由蓝改红）——Combatter 机制：进战斗从 0 计时、脱战定格，独立于前三套
local function NewClock()
    return { state = "stopped", startTime = 0, accumulated = 0 }
end
local manual = NewClock()    -- 手动正计时（蓝条 / 正计时面板；r047 由红改蓝）
local dungeon = NewClock()   -- 副本自动计时（绿条）
local flight = NewClock()    -- 飞行计时（鸟点 / 御龙，FlightWatch 使用）
local combat = NewClock()    -- 战斗计时（红条，r045）

local records = {}
local onRecordsChanged = nil

local autoArmed = false
local autoStarted = false
local autoCheckTimer = 0
local currentInstanceLabel = nil  -- r048：副本记录标签（类型 - 名称 - 难度）

local bossActive = false
local bossStart = 0
local bossLast = 0
local bossName = ""

local function DB()
    return _G.ADEDB_TIMERHUD
end

local function Settings()
    return (ns.db and ns.db.settings) or {}
end

local function GetTimeNow()
    return GetTime()
end

--- 通用状态机操作（r039）
local function ClockElapsed(c)
    if c.state == "running" then return c.accumulated + (GetTimeNow() - c.startTime) end
    return c.accumulated
end
local function ClockStart(c)
    c.startTime = GetTimeNow()
    c.state = "running"
end
local function ClockPause(c)
    if c.state ~= "running" then return end
    c.accumulated = c.accumulated + (GetTimeNow() - c.startTime)
    c.state = "paused"
end
local function ClockReset(c)
    c.accumulated, c.startTime, c.state = 0, 0, "stopped"
end
local function ClockToggle(c)
    if c.state == "running" then ClockPause(c) else ClockStart(c) end
end

function Stopwatch.RecordLabel()
    if IsInInstance() then
        local name = select(1, GetInstanceInfo())
        if name and name ~= "" then return name end
        return L.DUNGEON or "Dungeon"
    end
    return L.OUTDOOR or "Outdoors"
end

-- 手动正计时（原 API 名保留，蓝条/正计时面板调用不变；r047 由红改蓝）
function Stopwatch.GetElapsed() return ClockElapsed(manual) end
function Stopwatch.GetState() return manual.state end
function Stopwatch.Start() ClockStart(manual) end
function Stopwatch.Pause() ClockPause(manual) end
function Stopwatch.Toggle() ClockToggle(manual) end
--- record=false 时归零但不记一条
function Stopwatch.Reset(record)
    local elapsed = Stopwatch.GetElapsed()
    if record ~= false and elapsed > 0 then
        Stopwatch.RecordTime(Stopwatch.RecordLabel(), elapsed)
    end
    ClockReset(manual)
end

-- 副本自动计时（r039 独立）
function Stopwatch.DungeonElapsed() return ClockElapsed(dungeon) end
function Stopwatch.DungeonState() return dungeon.state end
function Stopwatch.DungeonStart() ClockStart(dungeon) end
function Stopwatch.DungeonPause() ClockPause(dungeon) end
function Stopwatch.DungeonReset() ClockReset(dungeon) end

-- 飞行计时（r039 独立，FlightWatch 使用）
function Stopwatch.FlightElapsed() return ClockElapsed(flight) end
function Stopwatch.FlightState() return flight.state end
function Stopwatch.FlightStart() ClockStart(flight) end
function Stopwatch.FlightPause() ClockPause(flight) end
function Stopwatch.FlightReset() ClockReset(flight) end

-- 战斗计时（r045 独立；进入战斗由 EvaluateCombatState 重置并启动，脱战定格）
function Stopwatch.CombatElapsed() return ClockElapsed(combat) end
function Stopwatch.CombatState() return combat.state end
function Stopwatch.CombatStart() ClockReset(combat); ClockStart(combat) end
function Stopwatch.CombatPause() ClockPause(combat) end
function Stopwatch.CombatReset() ClockReset(combat) end

--- 记录写入（头插、上限 20）
function Stopwatch.RecordTime(label, timeSec)
    local t = tonumber(timeSec) or 0
    if t <= 0 then return end
    -- r049：统一入口过滤过短计时；低于阀值（含默认 5 秒）不记录，等于阀值仍记录
    local threshold = tonumber((Settings().timer or {}).recordThreshold) or 5
    if t <= threshold then return end
    table.insert(records, 1, {
        label = label or (L.OUTDOOR or "Outdoors"),
        time = t,
        date = date("%Y/%m/%d"),  -- r048：四位年
    })
    while #records > RECORD_LIMIT do table.remove(records) end
    Stopwatch.SaveRecords()
    if onRecordsChanged then onRecordsChanged() end
end

function Stopwatch.GetRecords()
    return records
end

function Stopwatch.SetRecordsChanged(fn)
    onRecordsChanged = fn
end

function Stopwatch.SaveRecords()
    local db = DB()
    if not db then return end
    db.recordsByChar = db.recordsByChar or {}
    db.recordsByChar[charKey] = records
end

function Stopwatch.DeleteRecord(idx)
    if records[idx] then
        table.remove(records, idx)
        Stopwatch.SaveRecords()
        if onRecordsChanged then onRecordsChanged() end
    end
end

function Stopwatch.ClearRecords()
    wipe(records)
    Stopwatch.SaveRecords()
    if onRecordsChanged then onRecordsChanged() end
end

function Stopwatch.RenameRecord(idx, newName)
    local rec = records[idx]
    if not rec or not newName or newName == "" then return end
    rec.label = newName
    Stopwatch.SaveRecords()
    if onRecordsChanged then onRecordsChanged() end
end

function Stopwatch.LoadRecords()
    local db = DB()
    if db and type(db.recordsByChar) == "table" then
        records = db.recordsByChar[charKey] or {}
    else
        records = {}
    end
end

-- r048：副本记录标签 = <副本类型> - <副本名称> - <副本难度>
-- GetInstanceInfo 返回类型枚举与本地化难度名；类型枚举映射三语，空段不拼入。
local INSTANCE_TYPE_KEYS = {
    party = "INSTANCE_PARTY", raid = "INSTANCE_RAID", scenario = "INSTANCE_SCENARIO",
    pvp = "INSTANCE_PVP", arena = "INSTANCE_ARENA", other = "INSTANCE_OTHER",
}
local function InstanceRecordLabel()
    local name, instType, _, diffName = GetInstanceInfo()
    local parts = {}
    local typeKey = INSTANCE_TYPE_KEYS[instType]
    local typeText = (typeKey and L[typeKey]) or instType
    if typeText and typeText ~= "" and typeText ~= "none" then parts[#parts + 1] = typeText end
    if name and name ~= "" then parts[#parts + 1] = name end
    if diffName and diffName ~= "" then parts[#parts + 1] = diffName end
    return table.concat(parts, " - ")
end

--- 副本自动计时（MiniTimer.lua:701-731）
local function UpdateAutoCheck()
    local s = Settings().timer or {}
    local enabled = s.autoDungeon ~= false
    if IsInInstance() then
        if not autoArmed then currentInstanceLabel = InstanceRecordLabel() end
        autoArmed = true
        if enabled and not autoStarted and UnitAffectingCombat("player") then
            -- r039：只重置/启动副本自己的状态，不再干扰手动正计时
            Stopwatch.DungeonReset()
            Stopwatch.DungeonStart()
            autoStarted = true
        end
    else
        autoArmed = false
        if autoStarted then
            if dungeon.state == "running" then
                Stopwatch.DungeonPause()
                Stopwatch.RecordTime(currentInstanceLabel or (L.DUNGEON or "Dungeon"), Stopwatch.DungeonElapsed())
            end
            autoStarted = false
            Stopwatch.DungeonReset()
        end
        currentInstanceLabel = nil
    end
end

function Stopwatch.BossElapsed()
    if not bossActive then return bossLast or 0 end
    return (GetTimeNow() - bossStart) + (bossLast or 0)
end

function Stopwatch.BossName()
    return bossName or ""
end

function Stopwatch.BossActive()
    return bossActive
end

--- 首领计时（ENCOUNTER_START / ENCOUNTER_END，Q2 确认）
local function OnEncounterStart(_, encounterID, encounterName)
    local s = Settings().timer or {}
    -- 首领计时是副本计时的扩展：只在副本内有效（r034 用户要求）
    if s.autoBoss == false or not IsInInstance() then return end
    bossActive = true
    bossStart = GetTimeNow()
    bossLast = 0
    bossName = encounterName or (L.BOSS or "Boss")
end

local function OnEncounterEnd()
    if not bossActive then return end
    bossLast = Stopwatch.BossElapsed()
    bossActive = false
    if bossLast > 0 then
        Stopwatch.RecordTime((bossName ~= "" and bossName or (L.BOSS or "Boss")), bossLast)
    end
end

-- r045 战斗计时（依据 z-ref_retail_Interface_AddOns/Combatter/Combatter.lua:460-510）：
-- 玩家（或开启 groupCombat 时任一队友）进入战斗 → 从 0 开始计时；
-- 全部脱战 → 定格最终用时并写一条记录（地图名），下次进战斗重新从 0 开始。
local playerInCombat = false
local RAID_UNITS, PARTY_UNITS = {}, {}
for i = 1, 40 do RAID_UNITS[i] = "raid" .. i end
for i = 1, 4 do PARTY_UNITS[i] = "party" .. i end

local function AnyGroupMemberInCombat()
    local uac = UnitAffectingCombat
    if IsInRaid() then
        for i = 1, GetNumGroupMembers() do
            local unit = RAID_UNITS[i]
            if not UnitIsUnit(unit, "player") and uac(unit) then return true end
        end
    elseif IsInGroup() then
        for i = 1, 4 do
            local unit = PARTY_UNITS[i]
            if UnitExists(unit) and uac(unit) then return true end
        end
    end
    return false
end

local function EvaluateCombatState()
    local s = Settings().timer or {}
    local groupActive = s.groupCombat == true and AnyGroupMemberInCombat()
    local shouldCount = playerInCombat or groupActive
    if shouldCount and combat.state ~= "running" then
        Stopwatch.CombatStart()
    elseif not shouldCount and combat.state == "running" then
        ClockPause(combat)
        -- r048：记录 <日期> <用时> <地图名称>；日期/用时由 RecordTime 统一填写
        Stopwatch.RecordTime(GetZoneText() or (L.OUTDOOR or "Outdoors"), Stopwatch.CombatElapsed())
    end
end

local events = CreateFrame("Frame")
events:SetScript("OnUpdate", function(_, elapsed)
    autoCheckTimer = autoCheckTimer + elapsed
    if autoCheckTimer >= 0.2 then
        autoCheckTimer = 0
        UpdateAutoCheck()
    end
end)
-- 12.x 纪律：SetScript 必须先于 RegisterEvent（adeBagPack/Modules/Pack.lua:969-972）
events:SetScript("OnEvent", function(_, event, ...)
    if event == "ENCOUNTER_START" then
        OnEncounterStart(nil, ...)
    elseif event == "ENCOUNTER_END" then
        OnEncounterEnd()
    elseif event == "PLAYER_REGEN_DISABLED" then
        playerInCombat = true
        EvaluateCombatState()
    elseif event == "PLAYER_REGEN_ENABLED" then
        playerInCombat = false
        EvaluateCombatState()
    elseif event == "GROUP_ROSTER_UPDATE" then
        EvaluateCombatState()
    elseif event == "UNIT_FLAGS" then
        local unit = ...
        if unit ~= "player" and (unit:match("^raid%d+$") or unit:match("^party%d+$")) then
            EvaluateCombatState()
        end
    end
end)
events:RegisterEvent("ENCOUNTER_START")
events:RegisterEvent("ENCOUNTER_END")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:RegisterEvent("UNIT_FLAGS")

function Stopwatch.Init()
    Stopwatch.LoadRecords()
    -- 插件在战斗中载入时补一次初态（REGEN 事件已过去）
    playerInCombat = UnitAffectingCombat("player") == true
    EvaluateCombatState()
end

return Stopwatch
