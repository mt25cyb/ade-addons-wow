# adeAchDateFormat v7 移植开发计划 — 已并入 adeTimePanel

> - v7 第一版 **（历史文档）** 本文描述基于 `!LibAdeKit` 的 v7-r001 架构，该架构已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。


> **状态更新（2026-12-01 18:02）**：按用户指令，本插件已作为功能模块并入 `adeTimePanel`，代码位于 `adeTimePanel/Modules/AchDateFormat/`，配置走 `ADEDB_TIMEPANEL.settings.achDateFormat`，设置入口在 adeTimePanel 自绘设置窗的「成就完成日期格式」分区。本文保留为移植过程记录；后续变更见 `ADEv7-adeTimePanel-dev-plan.md`，不再独立发布。

> 用户 2026-12-01 指令：首期 v7 移植 5 个 v6 插件，`adeAchDateFormat` 为 P3。每插件独立维护计划，附属实现（`NativeHooks.lua`、`Ext_Krowi_AF.lua`、`Ext_Prat.lua` 三个扩展）归入本计划，不另建文档。
>
> 引用格式：`起始行:结束行:文件`。源码基线：`_backup/ADEv6-2026-12-01/adeAchDateFormat/`（只读）；v7 公共库：`!LibAdeKit/`（`v7-r001-b002`）。

## 〇、目标与 v7 约定

成就完成日期格式化（暴雪原生成就 UI + Krowi_AchievementFilter + Prat）。ADE v7 移植后零外部库依赖。

- 日期格式化改调 `Kit.FormatDate` / `Kit.FormatTimestamp`（底本已抽出为 `!LibAdeKit/Function/DateFormat.lua`）。
- 设置界面走 LibAdeKit `RegisterTab`，加 `addonName`，标题栏显示插件名。
- 插件名称/描述/版本/图标经 `GetAddonMeta` 读取，不设兜底。
- 保留 `IconAtlas: StoryHeader-CheevoIcon`（已单独指定图标）。
- "统一设置页签"按选项可选引入，默认保持独立。
- 版本四件套在落地时同步 `v7-rXXX-bXXX`。

## 一、真实依据

- `adeAchDateFormat.toc`：v6.5-r007，`## Dependencies: ade_UIKit`，`IconAtlas: StoryHeader-CheevoIcon`，`SavedVariables: adeAchDateFormatDB`。
- `Format.lua`：日期格式化底本，已抽出为 `!LibAdeKit/Function/Format.lua:15-91` → v7 `DateFormat.lua`（含 `FormatTimestamp`）。
- `Options.lua`：v6.5 设置页，依赖旧 UIKit。
- `NativeHooks.lua`：暴雪原生成就 UI hook；`Ext_Krowi_AF.lua`：Krowi_AchievementFilter 扩展；`Ext_Prat.lua`：Prat 扩展。三者均为本插件附属，随主计划一并移植。
- `ade_UIKit/Function/Format.lua:15-91`：7 预设 + Custom、`%B/%b/%A/%a` 用暴雪 `CALENDAR_*` 本地化名称（无需自备翻译）。

## 二、移植阶段

| 阶段 | 内容 | 验收 |
|---|---|---|
| A1 骨架 | 新建 `adeAchDateFormat/`；TOC 去 `Dependencies: ade_UIKit`、升 v7、Author 统一、保留 IconAtlas；复制业务文件与三个扩展 | 目录/TOC 一致，扩展文件齐全 |
| A2 内置库 | `Libs/` 内置 LibAdeKit 设置子集（Core/Config + Widget + Locales + Meta + DateFormat + ShareString 按需裁剪） | 停用外部库仍可运行 |
| A3 格式化 | `Format.lua` 改调 `Kit.FormatDate` / `Kit.FormatTimestamp`；保留 7 预设与本地化日历名 | 中/英客户端日期显示正确 |
| A4 设置页 | `Options.lua` 改用 v7 `RegisterTab`，加 `addonName`；按选项可选统一切换 | 标题栏显示插件名，三语无硬编码 |
| A5 扩展 | `NativeHooks` / `Ext_Krowi_AF` / `Ext_Prat` hook 保持，去掉对旧库日期函数的引用 | Krowi/Prat 不报错 |
| A6 四件套 | TOC/CHANGELOG/README/本计划同步 | 版本串一致 |

## 三、验收清单（落地后进游戏复核）

1. 成就完成日期在本地化格式下显示正确（含两位年份补全）。
2. 暴雪原生成就 UI、Krowi 成就面板、Prat 聊天链接三处均正确显示。
3. 设置页三语、标题栏显示插件名；停用外部库后独立运行。

## 四、完成记录

### v7-r001-b001 - 2026-12-01 17:13

**ADE v7 首版移植：内置 LibAdeKit 子集零外部库依赖；格式化改走 Kit.FormatDate/FormatTimestamp；设置页标题栏显示插件名，新增可选「统一设置页签」开关。**

**现象**：v6.5 硬依赖 `ade_UIKit`，`Format.lua` 自带旧库兜底分支，三个扩展的本地化输出带 `or "..."` 保底；版本仍为 v6.5-r007。
**根因**：v6.5 的 `GetBlizzOptionsFrame`/`BOF_LIBS` 入口与 v7 命名空间不兼容；v7 要求元数据统一、非必要不设兜底、可选统一界面。
**修法**：新建 `adeAchDateFormat/`；`Libs/` 内置 LibAdeKit 子集（含 DateFormat）；`Core.lua` 走 `GetAdeKit` → `ResolveAdeKitNamespace`，`GetPath/SetPath/DB.MergeDefaults` 直取不设兜底；`Format.lua` 去掉 `ADF.UIKit and ... or ...` 三处保底，统一走 `Kit.DatePresetFormat`/`Kit.FormatDate`；`Options.lua` 的 `RegisterTab` 加 `addonName`、外部插件判定改 `Kit.IsAddOnLoaded`、新增 `unifiedTabs` 开关与三语键；`Ext_*`/`NativeHooks` 去除本地化 `or` 兜底；TOC 去 `Dependencies: ade_UIKit`，四件套同步 v7。
**验证**：grep 确认旧库名与本地化兜底零命中（排除 `Libs/` 参考副本）；Lua 结构检查通过；运行行为待按 §三清单进游戏复核。
