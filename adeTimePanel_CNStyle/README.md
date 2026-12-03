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
