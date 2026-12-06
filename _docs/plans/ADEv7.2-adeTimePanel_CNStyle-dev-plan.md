# adeTimePanel_CNStyle 开发计划（中式风格扩展子插件）

> 状态：**C1–C4 已执行（2026-12-03）**，待进游戏验证。
> 目标：把三项中式时间格式从 `adeTimePanel` 剥离为独立扩展子插件；主插件可独立运行且不含中式能力，子插件加载后才恢复。
> 一切结论基于真实代码，行号格式 `起始行:结束行:文件`。主插件当前基线 `v7-r002-b012`，子插件当前基线 `v7-r002-b008`。

## 〇、用户已确认的四项决策（2026-12-03）

| 决策点 | 结论 |
|---|---|
| 存档 | **复用主插件 `ADEDB_TIMEPANEL.settings`**；主插件保留 4 个默认值但不读，旧档设置不丢 |
| 设置项 | **在主插件原选项位置留下接口**，子插件加载时接入，保持单一设置窗 |
| 中文星期 | 主插件保留 `LOCAL_FULL`（走暴雪 `_G.CALENDAR_WEEKDAY_NAMES`）+ `EN_FULL`/`EN_SHORT`；删除硬编码「周日/周一」表与 `LOCAL_SHORT` 选项 |
| 扩展点 | **专用 `RegisterCNStyle`**，不做通用扩展框架 |

农历（如「五月初一」）：**已实现**（v7-r002-b003，`Modules/LunarDate.lua`）。

## 一、三项功能的真实落点

### 1.1 中国传统计时法

| 层 | 位置 |
|---|---|
| 实现 | `Modules/TimeFormat/Meridiem.lua:71-72`（`SHICHEN_LABELS`/`KE_LABELS`）、`:75-85`（`TraditionalParts`）、`:87-90`（`Traditional`） |
| 聚合 | `Modules/TimeFormat.lua:16-17`（`TF.TraditionalParts`/`TF.Traditional`） |
| 消费 | `Modules/Clock.lua:63`（`useTrad` 判定）、`:67-76`（主时间三段 + `normalTime` 常规时间行） |
| 设置 | `Settings.lua:55-68`（`TRAD_CONFIRM` 弹窗）、`:119-127`（开关） |
| 存档 | `InitDB.lua:34`（`useTraditionalTime = false`） |
| 本地化 | `LABEL_USE_TRADITIONAL_TIME`、`CONFIRM_TRADITIONAL_TIME`、`CONFIRM_TRADITIONAL_YES`、`CONFIRM_TRADITIONAL_NO`（三语各 4 键） |

### 1.2 AM/PM 中文格式

| 层 | 位置 |
|---|---|
| 实现 | `Modules/TimeFormat/Meridiem.lua:11-15`（`SEASON_BOUNDS`）、`:17`（`ChineseSeason`）、`:21-27`（`Labels`）、`:36-38`（`IsCJKLocale`）、`:40-42`（`CanUseChinese`）、`:44-47`（`EffectiveStyle`）、`:49-62`（`Format` 的 `CHINESE` 分支）、`:64-69`（`Styles` 的 `CHINESE` 项） |
| 聚合 | `Modules/TimeFormat.lua:10-15`（6 个函数） |
| 消费 | `Modules/Clock.lua:89-91`（`EffectiveStyle` + `Format`） |
| 设置 | `Settings.lua:130-136`（`meridiemStyle` 下拉）、`:155-157`（`forceChineseMeridiem` 开关，仅非 CJK 客户端） |
| 存档 | `InitDB.lua:43-44`（`meridiemStyle`、`forceChineseMeridiem`） |
| 本地化 | `MERIDIEM_CHINESE`、`CN_PERIOD_LABELS`、`LABEL_FORCE_CHINESE_MERIDIEM`、`NOTE_FORCE_CHINESE_MERIDIEM`（三语各 4 键） |

### 1.3 中文星期文本

| 层 | 位置 |
|---|---|
| 实现 | `Modules/TimeFormat/DateTime.lua:16-23`（`LOCAL_WEEKDAYS_FULL`/`LOCAL_WEEKDAYS_SHORT` 的 zhCN/zhTW 硬编码表）、`:70-85`（`FormatWeekday` 的 LOCAL 分支） |
| 聚合 | `Modules/TimeFormat.lua:21`（`TF.FormatWeekday`） |
| 消费 | `Modules/Clock.lua:84`（`FormatWeekday(s.weekdayStyle)`） |
| 设置 | `Settings.lua:33-37`（`WeekdayStyleItems`）、`:146-149`（下拉） |
| 存档 | `InitDB.lua:49`（`weekdayStyle = "LOCAL_SHORT"`） |
| 本地化 | `WEEKDAY_LOCAL_FULL`、`WEEKDAY_LOCAL_SHORT`（三语各 2 键） |

## 二、主插件 `adeTimePanel` 改动清单

1. **`Modules/TimeFormat/Meridiem.lua`**：删除 §1.1/§1.2 全部中式实现，只保留 `Format` 的 AM/PM 分支与 `Styles` 的 `INTERNATIONAL` 项。
2. **`Modules/TimeFormat/DateTime.lua`**：删除 `LOCAL_WEEKDAYS_FULL/SHORT` 硬编码表；`FormatWeekday` 的 `LOCAL_FULL` 走 `_G.CALENDAR_WEEKDAY_NAMES`，删除 `LOCAL_SHORT` 分支。
3. **`Modules/TimeFormat.lua`**：保留聚合入口，新增 `TF.RegisterCNStyle(style)` 与 `TF.CNStyle` 槽位（见 §三）。
4. **`Modules/Clock.lua`**：`:63` 的 `useTrad` 加 `ns.TimeFormat.CNStyle ~= nil` 条件；`:67-76` 分支保留但只在子插件注册后可达；`:89-91` 保持调用 `EffectiveStyle`/`Format`（由注册覆盖）。
5. **`Settings.lua`**：删除 `TRAD_CONFIRM` 弹窗（`:55-68`）、三个中式选项（`:119-127`、`:130-136` 的 CHINESE 项、`:155-157`），改为调用 §四 的扩展槽渲染；`WeekdayStyleItems` 只留 3 项。
6. **`InitDB.lua`**：保留 4 个默认值（见决策 1），不动。
7. **`Locales/*.lua`**：删除 §1 表列的 10 个中式键（三语同步），保留 `LABEL_USE_TRADITIONAL_TIME` 等键移至子插件。
8. **版本四件套**：bump `v7-r002-b007`。

## 三、扩展点 API（`ns.TimeFormat.RegisterCNStyle`）

项目自定义 API，基于现有 `ns.TimeFormat` 聚合模式（`Modules/TimeFormat.lua:8-21`），非暴雪 API。

```lua
-- 子插件调用一次；style 为能力表，字段全部可选
ns.TimeFormat.RegisterCNStyle({
    TraditionalParts = fn(h, m) -> shichen, ke,
    Traditional      = fn(h, m) -> "戌时:七刻",
    ChineseSeason    = fn() -> "MID"|"SUMMER"|"WINTER",
    IsCJKLocale      = fn() -> bool,
    CanUseChinese    = fn(force) -> bool,
    EffectiveStyle   = fn(style, force) -> style,
    Format           = fn(h, m, style) -> "凌晨"|"AM"|...,
    Styles           = fn() -> { {value="CHINESE", text=...}, ... },
    WeekdayLocal     = fn() -> { [locale] = { 7 个中文星期 } },
})
```

主插件行为：
- 注册后把上述函数覆盖到 `TF.*`（供 `Clock.lua` 现有调用点无感使用），并置 `TF.CNStyle = style`。
- 未注册时 `TF.CNStyle = nil`，所有中式逻辑不可达；`Format` 只返回 `AM/PM`，`Styles` 只有 `INTERNATIONAL`。
- 只接受首次注册（后续注册忽略），避免多副本互相覆盖。

## 四、设置项扩展槽（保持单一设置窗）

在 `Settings.lua` 的三个原位置放槽位，子插件通过 `S.RegisterRows(slot, builder)` 注入行：

| 槽位 | 原位置 | 注入内容 |
|---|---|---|
| `traditional` | 原 `:119-127` | 「使用中国传统计时法」开关 + 非 CJK 确认弹窗 |
| `meridiem` | 原 `:130-136` | `meridiemStyle` 增加 `CHINESE` 项 + `forceChineseMeridiem` 开关 |
| `weekday` | 原 `:146-149` | `weekdayStyle` 增加 `LOCAL_FULL`/`LOCAL_SHORT`（中文表） |

主插件 `S.BuildRows()` 在槽位处遍历已注册 builder 并调用，未注册时该位置不产生任何行。

## 五、子插件 `adeTimePanel_CNStyle/` 结构

```
adeTimePanel_CNStyle/
├── adeTimePanel_CNStyle.toc     ## Dependencies: adeTimePanel；Locale 三语
├── Core.lua                     加载期调用 RegisterCNStyle + RegisterRows
├── Modules/
│   ├── TraditionalTime.lua      时辰/刻（从 Meridiem.lua:71-90 原样迁入）
│   ├── ChineseMeridiem.lua      时段/季节（从 Meridiem.lua:11-69 原样迁入）
│   └── ChineseWeekday.lua       中文星期表（从 DateTime.lua:16-23 原样迁入）
├── Locales/{enUS,zhCN,zhTW}.lua 只放中式文案
├── README.md / CHANGELOG.md
```

- 首个版本 `v7-r002-b004`，与 `adeMapMark_Portal` 一样用 `## Dependencies: adeTimePanel` 依附主插件。
- 无任何 `Libs/`、`assets/`：全部逻辑复用主插件的 `adeUtilKit` 碎片与暴雪原生 API。
- 加载期通过 `ns.TimeFormat.RegisterCNStyle` 与 `S.RegisterRows` 接入；主插件未加载时 TOC 依赖保证不会单独运行。

## 六、阶段划分

| 阶段 | 内容 | 验收 |
|---|---|---|
| C1 | 主插件删中式实现 + 加 `RegisterCNStyle` 与设置槽，保留 4 个存档键 | 主插件独立运行无中式选项；`CNStyle=nil`；三语键无中式残留 |
| C2 | 建 `adeTimePanel_CNStyle` 骨架 + 三个模块 + 三语文件 | 子插件加载后 `CNStyle` 非 nil，三个设置槽出现行 |
| C3 | 逐项功能对接（传统计时/中文时段/中文星期） | 加载子插件后三项能力与剥离前逐字一致 |
| C4 | 四件套同步、全仓检索旧实现零残留、进游戏验证清单 | 版本一致；主/子插件分别加载行为正确 |

## 七、验收清单（进游戏复核）

1. **只加载主插件**：设置窗无「中国传统计时法」「中文格式」「强制使用中文格式」「本地语言·缩写」；主时间恒为 HH:MM，AM/PM 恒为国际格式，星期为英文或暴雪本地化全称。
2. **同时加载子插件**：三项选项在原位置恢复；开启传统计时显示「戌时:七刻」且常规时间行在下方；中文时段按季节边界；中文星期「周一/星期二」正确。
3. **存档**：在加载子插件时设置的三个开关，重载后仍生效（复用 `ADEDB_TIMEPANEL.settings`）。
4. **卸载子插件**：主插件仍能独立运行，旧存档值不导致报错。
5. **非 CJK 客户端**：`forceChineseMeridiem` 提示与确认弹窗行为与剥离前一致（由子插件注册后提供）。

## 八、待办：农历日期（列入计划，暂不开发）

- 目标：`dayFormat` 支持农历显示（如「五月初一」）。
- 依赖：需要一个农历换算数据源（暴雪 API 是否有现成接口待查证，禁止臆造）。
- 接入方式：通过 `RegisterCNStyle` 增加 `LunarDate` 字段，主插件 `FormatDateText` 预留调用点。
- 本轮**不实现、不占位代码**，仅在此记录。

## 九、相关文档

- 主插件计划：`_docs/plans/ADEv7.2-adeTimePanel-dev-plan.md`
- v7.2 公约：`_docs/ADE-v7.2-CodeStyle-Convention.md`
- 共享库权威：`!adeUtilKit/README.md`
- 子插件依附范式：`_backup/ADEv6-2026-12-01/adeMapMark_Portal/adeMapMark_Portal.toc:13`（`## Dependencies: adeMapMark`）

## 十、追加变更：共和国纪年与生肖纪年乱码修复（v7-r002-b005 → b008，2026-12-03）

**需求**：为「传统纪年」下拉新增第三项「共和国纪年」，以公历 1949 年为共和国元年；年数用中文数字显示。用户 2026-12-03 确认按公历年 `y - 1948` 计算（非农历年），年数用中文数字（如 2026 → 「共和国七十八年」）。同日追加：首年显示「共和国元年」而非「共和国一年」（`b006`）；用户要求把纪年逻辑独立成模块（`b007`）；用户报告「生肖纪年」前缀乱码、干支纪年无此问题（`b008`）。

**真实落点**：

| 层 | 位置 |
|---|---|
| 独立模块 | `adeTimePanel_CNStyle/Modules/RepublicEra.lua:7-33`（`CN_DIGITS`/`ChineseNumber` 在 `:7-23`，`M.YearText(y)` 在 `:25-30`，导出 `ns.CNStyle_RepublicEra` 在 `:33`） |
| 模块取用 | `Core.lua:12-20`（新增 `MRepublic = ns.CNStyle_RepublicEra`，加入缺模块提前返回判断） |
| 下拉定义 | `Core.lua:115-120`（现为 3 项：GANZHI / ZODIAC / REPUBLIC） |
| 年文本拼装 | `Core.lua:30-49`（`REPUBLIC` 分支 `:40-43` 调 `MRepublic.YearText(y)`；`ZODIAC` 分支 `:44-48` 用 `r.yearZhi .. r.zodiac .. "年"`） |
| 地支字段 | `Modules/LunarDate.lua:268`（`yearZhi = DI_ZHI[(l.year - 4) % 12 + 1]`），返回注释 `:5`、`:254` 同步 |
| 主插件透传 | `adeTimePanel/Modules/Clock.lua:91-95`（`yearStyle = s.lunarYearStyle` 原样传入，无需改动） |
| 三语键 | `Locales/{zhCN,zhTW,enUS}.lua` 的 `LUNAR_YEAR_REPUBLIC` |

**乱码根因与修复**：`Core.lua` 原用 `r.yearGanZhi:sub(2)` 取地支，但 Lua 的 `string.sub` 按字节操作，汉字「丙」占 3 字节；实跑 `"丙午":sub(2)` 得到无效 UTF-8 首字节 `0xb8`，暴雪字体渲染为问号方框，故截图出现「??午马年」。干支纪年直接使用完整 `yearGanZhi` 字符串，所以不受影响。修复改为从 `LunarDate.Convert` 取由 `DI_ZHI` 表直接算出的 `yearZhi`，全仓不再有按字节截取中文的调用（仅保留说明注释）。

**TOC 加载顺序**：`Modules\LunarDate.lua` → `Modules\RepublicEra.lua` → `Core.lua`（`adeTimePanel_CNStyle.toc:20-22`），保证 Core 取模块时已挂载。

**约束**：`hideYear` 时仍省略年份；节日/节气替换月日的优先级不变；旧档 `GANZHI`/`ZODIAC` 行为不变。1949 年之前按同公式得到「零/负N年」，不额外兜底。

**四件套**：TOC / CHANGELOG / README 与本计划同步 bump `v7-r002-b008`；主插件同步 `InitDB.lua:53` 的枚举注释与 README 的子插件版本引用并 bump `v7-r002-b012`（仅注释与文档引用，无行为变更）。

## 原 README 归档（adeTimePanel_CNStyle）

> 插件目录 README 已精简；本节保留原文完整信息。

# adeTimePanel_CNStyle — 中式风格扩展子插件

`adeTimePanel` 的扩展子插件。主插件独立运行时只有国际通用格式；加载本插件后恢复三项中式能力：

- **中国传统计时法**：主时间显示「戌时:七刻」，常规 h:mm 作为下方小字。
- **AM/PM 中文格式**：中文时段标签（凌晨/早晨/上午/…），按季节边界取值；非中日韩客户端可强制开启。
- **中文星期文本**：`LOCAL_SHORT` 显示「周一/周二」，`LOCAL_FULL` 仍走暴雪本地化全称。

## 依赖与加载

TOC 声明 `## Dependencies: adeTimePanel`，主插件先加载。本插件无 `Libs/`、无 `assets/`、无独立存档——复用主插件 `ADEDB_TIMEPANEL.settings` 的 `useTraditionalTime`、`meridiemStyle`、`forceChineseMeridiem`、`weekdayStyle` 四个键，旧档设置不丢。

加载时通过主插件的 `ns.TimeFormat.RegisterCNStyle` 注册能力，通过 `ns.SettingsUI.RegisterRows` 在主插件设置页原位置接入选项；单一设置窗，不另开窗口。

## 文件结构

| 文件 | 职责 |
|---|---|
| `Modules/TraditionalTime.lua` | 时辰/刻（`TraditionalParts`/`Traditional`） |
| `Modules/ChineseMeridiem.lua` | 中文时段、季节边界、CJK 判断 |
| `Modules/ChineseWeekday.lua` | 中文星期缩写表与 `FormatWeekday` 覆盖 |
| `Modules/LunarDate.lua` | 公历转农历（1901–2099）、节日/节气、干支/地支/生肖 |
| `Modules/RepublicEra.lua` | 共和国纪年（`YearText`：1949 为元年、中文数字） |
| `Core.lua` | 注册入口 + 设置项接入 + 非 CJK 确认弹窗 |
| `Locales/*.lua` | 中式文案（写入主插件 `ns.L`） |

## 农历日期显示

`Modules/LunarDate.lua` 提供 1901–2099 的公历转农历（数据源 `lunarDay_A.lua`），节气用 Meeus ch.25 太阳视黄经 + Newton 求根 + Espenak–Meeus ΔT；通过 `LunarText` 注册到主插件。选项：「显示农历」「显示传统节日/节气」「传统纪年（干支/生肖/共和国）」「显示公历日期」，节日与节气同日时节日优先。「共和国纪年」以公历 1949 年为元年（1949 年显示「共和国元年」，2026 年显示「共和国七十八年」），年数用中文数字。

<!-- README-ARCHIVE -->


## 完整变更记录（原 CHANGELOG 合并归档）

> 本节为插件目录原 `CHANGELOG.md` 的完整归档（adeTimePanel_CNStyle）；插件目录不再保留 CHANGELOG。

# adeTimePanel_CNStyle CHANGELOG

## v7-r002-b008 - 2026-12-03

**修复生肖纪年前缀乱码：改用 LunarDate 新增的 `yearZhi` 地支字段，不再按字节截取 UTF-8 干支字符串。**

## v7-r002-b007 - 2026-12-03

**共和国纪年逻辑抽为独立模块 `Modules/RepublicEra.lua`（`YearText`），Core.lua 只拼农历后缀；TOC 顺序加载。**

## v7-r002-b006 - 2026-12-03

**共和国纪年首年显示改为「共和国元年」（原「共和国一年」）。**

## v7-r002-b005 - 2026-12-03

**「传统纪年」新增「共和国纪年」：1949 年为共和国元年，年数用中文数字显示。**

## v7-r002-b004 - 2026-12-03

**「中式风格计时」分组选项前显示子插件 TOC Notes 描述。**

## v7-r002-b003 - 2026-12-03

**实现农历日期显示：LunarDate 模块、LunarText 格式化（干支/生肖纪年、节日节气优先）、「中式风格计时」设置分组与四个选项。**

## v7-r002-b002 - 2026-12-03

**语言文件改用主插件 Locale API 注册，修复加载后固定显示繁体的问题。**

## v7-r002-b001 - 2026-12-03

**首个版本：从 adeTimePanel 剥离的中国传统计时法、AM/PM 中文格式、中文星期文本三项能力；通过 RegisterCNStyle 与 RegisterRows 接入主插件，复用主插件存档。**

<!-- CHANGELOG-ARCHIVE -->

## 兜底清理（v7-r002-b009，2026-12-04）

**清除 L.KEY or 中文兜底与 ns.L or {} 静默兜底，缺失文案直接暴露；三语键已核对 100% 覆盖。**

- 清除前核对三语键齐全，清除后 100% `L.KEY` 引用有定义。
- 138 个 Lua 语法通过；adeMinimapPlus 严格桩加载零失败。
