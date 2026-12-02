# adePerfGuard v7 移植开发计划

> - v7 第一版 **（历史文档）** 本文描述基于 `!LibAdeKit` 的 v7-r001 架构，该架构已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。


> 用户 2026-12-01 指令：首期 v7 移植 5 个 v6 插件，`adePerfGuard` 为 P0。每插件独立维护开发计划，附属实现归入主插件计划。
>
> 引用格式：`起始行:结束行:文件`。源码基线：`_backup/ADEv6-2026-12-01/adePerfGuard/`（只读，v6 归档）；v7 公共库：`!LibAdeKit/`（`v7-r001-b002`）。

## 〇、目标与 v7 约定

ADE v7 移植，保持零外部库依赖的小插件定位：进副本时检测 `taintLog` / `scriptProfile` 两个调试 CVar 并一次性提醒，一键禁用并重载。

- 不依赖 `!LibAdeKit`、`ade_UIKit` 或任何第三方库。
- 插件名称/描述/版本统一经 `C_AddOns.GetAddOnMetadata` 读取，非必要不设兜底。
- 无设置界面 → 不引入 `CreateSettingsSideTabs`，不纳入统一界面。
- TOC 保留已有 `IconAtlas: lemixArtifact-node-FX`（已单独指定图标，不适用 `ade_64.tga` 默认方案）。
- 版本四件套：TOC / CHANGELOG / README / 本计划同步 `v7-r001-b001`。

## 一、真实依据

- `adePerfGuard.toc:1-19`：本地化 Title/Notes 齐全，`IconAtlas`，`SavedVariables: ADEDB_PERF_GUARD`，无 `Dependencies`。
- `Core.lua:1-81`：事件检查（ADDON_LOADED / PLAYER_ENTERING_WORLD）、`StaticPopupDialogs["ADE_PERF_GUARD"]`、`/adeperfguard` 与 `/adeperf` 命令。
- `InitDB.lua:1-29`：`ADEDB_PERF_GUARD.settings.enabled` 默认 true，自带递归 MergeDefaults。
- `Locales/enUS.lua:1-16`、`zhCN.lua`、`zhTW.lua`：三语文案；原 `PERF_CMD_ENABLED/DISABLED` 内硬编码插件名。
- 底本：EllesmereUI `EllesmereUI.lua:4783-4826`（Performance Reminder）。

## 二、移植要点与完成情况

| 项 | 动作 | 状态 |
|---|---|---|
| TOC | 版本升 `v7-r001-b001`，Author 统一 `ADE 阿德`，保留本地化 Title/Notes 与 IconAtlas | ✅ |
| 元数据 | `Core.lua` 新增 `metaTitle = C_AddOns.GetAddOnMetadata(addonName, "Title")`，三语 `PERF_CMD_ENABLED/DISABLED` 改 `%s` 占位由元数据填充 | ✅ |
| 存档 | 保留 `InitDB.lua` 自带 29 行 MergeDefaults（引入 LibAdeKit 会破坏零依赖） | ✅ |
| 设置界面 | 无，不引入统一切换 | ✅ |
| 四件套 | TOC / CHANGELOG / README / 本计划一致 | ✅ |

## 三、验收清单（进游戏复核）

1. `/adeperf on|off` 与无参状态输出正常，三语插件名来自元数据。
2. 进副本且 CVar 开启时只弹一次；"禁用并重载"写回 0 后 ReloadUI。
3. 野外不弹；`/reload` 后重新允许一次。
4. 停用所有外部库仍可独立运行（插件目录只含 TOC + Locales + InitDB + Core）。

## 四、完成记录

### v7-r001-b004 - 2026-12-02 01:55

**原生设置页添加启用/禁用按钮，点击等价于 /adeperfguard on|off；按钮文案随状态刷新。**


### v7-r001-b003 - 2026-12-01 23:55

**原生设置页改用自包含 AdeRegisterOptionsStub API，移除手写重复代码；单拷 OptionsStub.lua。**


### v7-r001-b002 - 2026-12-01 23:38

**原生设置页补纯命令说明（/adeperf on|off），无独立设置窗。**


### v7-r001-b001 - 2026-12-01 16:49

**ADE v7 首版移植：保留零依赖与原有检测/提醒逻辑；插件名称改经 C_AddOns.GetAddOnMetadata 读取，本地化文案去掉硬编码插件名。**

**现象**：v6 版三语命令文案内硬编码 `adePerfGuard` 字符串，未走元数据；版本仍为 v6.5。
**根因**：v6 时期未建立"插件名称/描述/版本/图标统一经 `C_AddOns.GetAddOnMetadata` 获取"的约定。
**修法**：新建 `adePerfGuard/` 独立目录（TOC + Locales 三语 + InitDB + Core + README/CHANGELOG）；`Core.lua` 读取元数据 Title 并填充本地化 `%s`；TOC 版本升 v7、Author 统一；`InitDB.lua` 保留自带 MergeDefaults 以维持零依赖。
**验证**：102 个 Lua 文件结构检查通过；旧库全局名零命中；运行行为待按 §三清单进游戏复核。
