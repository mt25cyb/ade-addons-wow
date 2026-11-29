--[==[ adeTimerHUD / InitDB.lua — 默认配置（唯一来源）
ADE v6.5：存档 ADEDB_TIMERHUD.settings.*，缺失键经 ade_UIKit.DB.MergeDefaults 补全。
颜色沿用 UIKit kind="color" 的 8 位 hex（AARRGGBB，实证 ade_UIKit/Widget/OptionRow.lua:174-185；
面板背景 alpha 由独立 frameAlpha 控制，字体颜色用自己的 alpha 位）。

默认值与设置页（Options.lua sections.clock）逐项对应，按界面分组：
【内容】shown / timeSource(SERVER|LOCAL) / showPrefix / use24 /
        useTraditionalTime（中国传统计时：时辰:刻，非 CJK 弹窗二次确认）/
        meridiemStyle(INTERNATIONAL|CHINESE，r036 删 ANCIENT) / forceChineseMeridiem（非 CJK 端才显示）/
        dateMode(NONE|DATE|WEEKDAY|BOTH) / dateFormat(9 种预设) / dateHideYear /
        weekdayStyle(LOCAL_FULL|LOCAL_SHORT|EN_FULL|EN_SHORT)
【外观】frameLocked / showBorder / frameColor / frameAlpha（仅背景） / panelAlpha（整个面板） /
        borderColor / panelScale / panelAlpha / childFontOffset（附加字号基础 20 ± 8）
【字体】font.{time,date,weekday,meridiem,prefix,timer,countdown,dungeon,boss,combat,ms}.{face,outline,color}；
        字号不进设置（时间 64、附加区 20±8、横条由 TimerUI 固定）。
【计时】icon.{mode,alpha}（阵营小图标 28×28）/ timer.{autoDungeon,autoBoss,groupCombat,taxiWarn,taxiBar,
        skyridingWarn,skyridingBar,countdownWarn,countdownSound}（自动计时开关）；
        panels.{dungeon,stopwatch,countdown,combat,flight}.{enabled,bgAlpha,borderAlpha,alpha,scale,
        showHours,showMs}（面板级开关/外观/格式；背景与边框默认 80%；字号固定不进设置）；
        stack.{enabled,scale,gap,order,members,pos}（三面板纵向吸附：勾选参与+调序+统一拖动；scale=吸附组统一缩放）；
        barPos.{stopwatch,countdown,dungeon,flight}（位置，不进选项行）。
【位置】position（x/y 绝对坐标）不由选项行编辑，由拖动与三个 execute 按钮维护；
        x = 面板中心 X、y = 面板顶边 Y（均 UIParent 坐标，不存锚点——r031 参考
        CompassHUD：拖动后 WoW 会改写 GetPoint 锚点，point+offset 机制不可靠）；
        r057：x 由时间中心改为面板中心；layoutComp（面板中心-时间中心）为尺寸重算派生量，不进存档。
        nil = 未定位，Clock 按默认落位（面板居屏幕中线、顶边距屏幕顶 10px）并写回。

r006：用户明确**不考虑老存档**——本文件只提供默认值，不做任何旧档迁移
（Core.EnsureSettings 仅调 MergeDefaults 补全缺失键）。
r019+：dateShowYear → dateHideYear；新增 weekdayStyle；dateFormat 默认按 locale。
r021+：闹钟改读原生 timeMgrAlarm* CVar（删 alarm.hour/minute）；删 font.alarm.color；
       附加字号基础 24 → 20（r022）。r033（v14）：**删除闹钟全部设置**（alarm.* 与 font.alarm）；
       移植 MiniTimer 计时功能（图标/三横条/记录/倒计时/副本首领/飞行），见规划 §三十一。
r034：修复 ScrollUtil 级联崩溃；面板配置改为 panels.*（各页 enabled/背景/边框/整体透明度/
       缩放/格式）；新增 stack.* 纵向吸附（tablist 勾选+调序）；毫秒段底边对齐；图标 HOVER 高亮。
r036：新增 useTraditionalTime（时辰:刻）；AM/PM 格式删 ANCIENT；关闭按钮 atlas common-icon-redx。
r024：字体默认描边/颜色——时间 粗描边+#FFFFFF、闹钟 描边（颜色仍固定分级）、
       日期与星期 描边+#A0A0A0、AM/PM 与前缀 描边+#66BBFF。
r025：AM/PM 与前缀新增 useClassColor（默认 true，用玩家职业色覆盖 color）；
       设置页为「显示职业颜色」开关 + 同行色块（ade_UIKit b051）。
r026：新增 panelAlpha（整个面板透明度，默认 100%）。
r027：scale → panelScale；面板透明度选项移到面板缩放之后。
r028：默认位置改锚屏幕上方 TOP（y=-10）、x=0 时间文本居屏幕水平中线（删 defaultCenterY）。
r031：position 改绝对坐标（x=时间中心 X / y=面板顶边 Y，UIParent 坐标，不存锚点），
       默认 nil 首次落位；老档 point 字段残留时清掉并落默认。 ]==]
local addonName = ...
local ns = _G.adeTimerHUD or {}
_G.adeTimerHUD = ns
ns.L = ns.Loc and (ns.Loc[GetLocale()] or ns.Loc.enUS) or {}

-- 日期格式默认按客户端 locale：zh 用「年月日」，其余用「月全称 日, 年」
-- （%B 由 Clock.FormatDateText 替换为暴雪本地化月份全称，不依赖 OS locale）。
local defaultDateFormat = "%Y年%m月%d日"
if GetLocale() ~= "zhCN" and GetLocale() ~= "zhTW" then
    defaultDateFormat = "%B %d, %Y"
end

-- r044：第三参 face 可选，用于计时面板组默认 Roboto Mono Regular；其余组仍用 Game Default
local function defaultFont(outline, color, face)
    return {
        face = face or "Game Default",         -- 字体 key（Modules/Media.lua 的 GAME_DEFAULT）
        outline = outline or "NONE",           -- NONE / OUTLINE / THICKOUTLINE
        color = color or "ffffffff",           -- 8 位 hex AARRGGBB（此处 alpha 位有效，SetTextColor 4 参）
    }
end

local TIMER_FONT = "Roboto Mono Regular"      -- 与 Modules/Media.lua CUSTOM_FONT_NAME 一致

-- 带「使用职业色」的字体组：默认启用；关闭时用该组 color（职业色优先）
local function classFont(outline, color)
    local f = defaultFont(outline, color)
    f.useClassColor = true
    return f
end

-- r028 默认锚点：屏幕上方 TOP，面板顶边下移 10px；x=0 即时间文本中心落在屏幕水平中线
-- （r013 定位口径：存档 x = 时间文本中心偏移，ApplyPosition 用 layoutComp 反推面板中心）
-- r057：上一行是历史口径；当前 x = 面板中心 X（UIParent 坐标），layoutComp 为派生偏移。

ns.defaults = {
    settings = {
        shown = true,                 -- 显示时钟
        use24 = false,                -- 24 小时制
        useTraditionalTime = false,   -- 使用中国传统计时法（时辰:刻，12h/24h 均可）；非 CJK 需弹窗二次确认
        frameLocked = false,          -- 锁定位置（仅锁定移动；缩放由 panelScale 设置项控制）
        showBorder = false,           -- 显示边框（r010 默认关；唯一边框由主帧绘制覆盖两区）
        frameColor = "ff000000",    -- 背景色 AARRGGBB（单面板背景）
        frameAlpha = 0.2,             -- 背景不透明度（r012 默认 0.2；color 行的 alpha 位忽略）
        borderColor = "ffffb200",   -- 边框色（showBorder 开启时生效）
        panelScale = 1.0,             -- 面板缩放比例（100%），滑条 0.5~2.0；整体缩放
        panelAlpha = 1.0,             -- 整个面板不透明度（含文字/边框/背景；默认 100%）
        timeSource = "LOCAL",         -- 时间源：SERVER / LOCAL（单选）
        meridiemStyle = "INTERNATIONAL",  -- 时段标记：INTERNATIONAL / CHINESE（仅 12h 用；r036 删 ANCIENT）
        forceChineseMeridiem = false,     -- 非 CJK 专用：开启后中文时段格式才可选且生效
        showPrefix = false,           -- 显示缩写前缀 [S]/[L]（只保留缩写，无全称）
        dateMode = "BOTH",            -- 附加区显示内容：NONE / DATE / WEEKDAY / BOTH
        dateFormat = defaultDateFormat,   -- Lua date() 格式串（设置页预设可选）
        dateHideYear = true,          -- 日期不显示年份（默认剥离年份，保持既有外观）
        weekdayStyle = "LOCAL_SHORT", -- 星期文本：LOCAL_FULL / LOCAL_SHORT / EN_FULL / EN_SHORT
        childFontOffset = 0,          -- 子面板字号微调：基础 20 ± 8（日期/星期/时段标记/前缀）
        -- v14（§三十一）：删除闹钟，新增阵营图标 / 三横条 / 计时功能
        icon = {
            mode = "ALWAYS",          -- ALWAYS / HOVER / HIDDEN
            alpha = 1.0,              -- 常显透明度（ALWAYS 时生效）
        },
        timer = {
            autoDungeon = true,       -- 副本行：进副本战斗自动开始 / 出本暂停并记录
            autoBoss = true,          -- 首领行：ENCOUNTER_START/END 自动计时（仅副本内有效）
            groupCombat = true,       -- r045：战斗计时把队友战斗也计入（Combatter 默认）
            recordThreshold = 5,      -- r049：记录阀值（秒 0-30），低于该值不写记录
            taxiWarn = true,          -- 鸟点起飞/落地屏幕大字
            taxiBar = true,           -- 鸟点飞行条（飞行条总开关在 panels.flight.enabled）
            skyridingWarn = false,    -- 御龙落地屏幕大字
            skyridingBar = true,      -- 御龙飞行条
            countdownWarn = true,     -- 倒计时到期屏幕大字（保留字段供后续扩展）
            countdownSound = true,    -- 倒计时到期声音
        },
        -- r034：面板级配置（各页第一项即 enabled 开关；字号固定不进设置）
        -- r039：横条默认背景透明度 0.8→0.4、边框保持 0.8
        panels = {
            dungeon = {
                enabled = true, bgAlpha = 0.4, borderAlpha = 0.8, alpha = 1.0, scale = 1.0,
                showHours = true, showMs = false,
            },
            stopwatch = {
                enabled = false, bgAlpha = 0.4, borderAlpha = 0.8, alpha = 1.0, scale = 1.0,
                showHours = true, showMs = false,
            },
            countdown = {
                enabled = false, bgAlpha = 0.4, borderAlpha = 0.8, alpha = 1.0, scale = 1.0,
                showHours = true, showMs = false,
            },
            -- r045：战斗计时蓝条（进战斗开始、脱战定格；默认 MM:SS）
            combat = {
                enabled = true, bgAlpha = 0.4, borderAlpha = 0.8, alpha = 1.0, scale = 1.0,
                showHours = false, showMs = false,
            },
            flight = {
                enabled = true, bgAlpha = 0.4, borderAlpha = 0.8, alpha = 1.0, scale = 1.0,
            },
        },
        -- r034：三面板纵向吸附（以最上面面板左上角为定位点，拖一动全动）
        -- r053：scale = 吸附组统一缩放；参与吸附的横条用它，脱离吸附后用 panels.*.scale
        stack = {
            enabled = false,
            scale = 1.0,
            gap = 4,
            order = { "stopwatch", "countdown", "dungeon", "combat" },
            members = { stopwatch = true, countdown = true, dungeon = true, combat = true },
            pos = nil,                -- 吸附组锚点 {x,y}（GetLeft/GetTop 语义）
        },
        barPos = {},                  -- 各面板位置（GetLeft/GetTop 语义）
        font = {
            time = defaultFont("THICKOUTLINE", "ffffffff"),     -- 时间（固定 64；粗描边 / 白）
            date = defaultFont("OUTLINE", "ffa0a0a0"),          -- 日期（附加字号 20±8；描边 / 灰）
            weekday = defaultFont("OUTLINE", "ffa0a0a0"),       -- 星期（附加字号 20±8；描边 / 灰）
            meridiem = classFont("OUTLINE", "ff66bbff"),       -- AM/PM（独立组；默认职业色，关掉用蓝）
            prefix = classFont("OUTLINE", "ff66bbff"),         -- 缩写前缀 [S]/[L]（独立组；默认职业色，关掉用蓝）
            -- 新增 5 组 + r045 战斗组；r044：计时面板组统一默认 Roboto Mono Regular（插件自带）
            timer = defaultFont("OUTLINE", "ff66bbff", TIMER_FONT),      -- r047 蓝条/正计时主段（20 / 32）
            countdown = defaultFont("OUTLINE", "ffffffff", TIMER_FONT),  -- 黄条/倒计时面板主段（20 / 34）
            dungeon = defaultFont("OUTLINE", "ff59ff9e", TIMER_FONT),    -- 绿条副本行（18）
            boss = defaultFont("OUTLINE", "ff59ff9e", TIMER_FONT),       -- 绿条首领行（18）
            combat = defaultFont("OUTLINE", "ffffffff", TIMER_FONT),     -- r047 红条/战斗计时主段（20）
            ms = defaultFont("OUTLINE", "ffa0a0a0", TIMER_FONT),         -- 毫秒段（所属主段字号 × 0.5）


        },
        position = {
            x = nil,  -- 面板中心 X（UIParent 坐标，r057）；nil = 未定位，Clock 首次按默认落位并写回
            y = nil,  -- 面板顶边 Y（UIParent 坐标）；默认 = 距屏幕顶边 10px（r031 绝对坐标，不存锚点）
        },
    },
}
