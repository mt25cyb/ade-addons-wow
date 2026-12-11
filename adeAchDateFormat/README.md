# adeAchDateFormat

把成就完成日期按所选格式显示：暴雪原生成就 UI、`Krowi_AchievementFilter` 与 `Prat 3.0` 聊天成就链接同时覆盖。由 `Z_AchievementDateFormat` 重构，Krowi 扩展已在 v6 游戏内证实生效。

- 版本：`v7-r002-b003`
- 客户端：12.1.5（`## Interface: 120105`）
- 依赖：无顶层 AddOn 硬依赖；共享能力内置于 `Libs\adeUtilKit\`，由 `Libs\embeds.xml` 逐行加载
- 开发计划：[`_docs/plans/ADEv7.2-adeAchDateFormat-dev-plan.md`](../_docs/plans/ADEv7.2-adeAchDateFormat-dev-plan.md)

## 功能

- 暴雪原生成就列表、详情前序/子成就、首页近期成就、成就比较、同盟种族解锁 tooltip、成就链接 tooltip。
- Krowi 主列表（Small/Normal）、首页总览 Light 行、日历侧栏成就行；兼容 Krowi 的 `HideDateCompleted` 选项。
- Prat 3.0「成就 -> 显示完成日期」模块；目标插件未加载时对应开关禁用并给出说明。
- 7 种日期预设（照搬 Krowi 事件提醒格式，含时分）+ 自定义 `date()` 格式串；`%B/%b/%A/%a` 使用客户端本地化的月/星期名称。
- 「不显示 时:分」开关可剥除 `%R` / `%I:%M %p`，`%c` 改用 `%x` 本地纯日期。
- 原生成就 UI、Krowi、Prat 三处可分别开关；`format` / `scope` 两个设置页各自显示变更计数与恢复默认按钮。

## 设置界面

`/aadf` 或 `/adeachdateformat` 打开 v7.2 设置窗；保留「日期格式」「生效范围」两页，不再注册原生设置 stub 页。窗口、控件、路径读写分别走 `S.Window.Create`、`S.Note` / `S.Select` / `S.Toggle` / `S.Edit`、`S.ReadPath` / `S.WritePath`。小地图图标（左键打开设置，可拖动改角度）是另一入口，由「生效范围」页的「小地图图标（设置入口）」开关控制显隐，默认开启。

| 命令 | 作用 |
|---|---|
| `/aadf` | 打开/关闭设置窗口 |
| `/aadf reset` | 全部设置恢复默认 |

## 语言策略

- 直接写 FontString 的格式化：全语言生效。
- 成就链接 tooltip 的中文正则改写：仅 zhCN。
- enUS / zhCN / zhTW 通过 `Locale.Register` 注册，`InitDB.lua` 用 `Locale.Pick()` 选定当前语言。
- 与 `Z_AchievementDateFormat` 并存会重复写同一处日期文本，请停用 Z 插件。

## 架构

- `Libs/adeUtilKit/Function/DateFormat.lua` 是唯一日期格式化出口（`FormatDate(day, month, year, fmt, opts)`），并已回流顶层 `!adeUtilKit/`。
- `Format.lua` 只把本插件设置翻译成 DateFormat 调用；中文 tooltip 文本改写仍留在本插件。
- `NativeHooks.lua` / `Ext_Krowi_AF.lua` / `Ext_Prat.lua` 各自注册刷新回调，设置变更即时重绘可见行。
- 存档键 `ADEDB_ACHDATEFORMAT.settings.*` 与 v6 一致，旧设置无需迁移。

## 进游戏验证清单（待用户执行）

1. `/reload` 后 `/aadf` 可打开两页设置窗，7 预设逐项切换即时生效；Custom 任意格式串即时生效。
2. 暴雪原生 6 处日期按所选格式显示；非 zhCN 客户端直写路径仍生效，链接 tooltip 改写不触发。
3. Krowi 主列表、总览、日历侧栏日期按所选格式；`HideDateCompleted` 开启时仍隐藏。
4. Prat 已加载时开关可用且聊天成就链接日期即时变化；未加载时开关禁用并显示提示。
5. 逐页恢复默认与 `/aadf reset` 正常；停用 Z 插件后无双重写入。
6. 小地图图标显示为成就 Atlas 图标，左键打开设置、拖动改变位置且重载保留；「生效范围」页开关可隐藏/显示图标，重置后恢复默认（显示）。
7. 语法与结构检查通过，`Libs\embeds.xml` 加载集合与目录实际文件集合一致，三语键齐平。
