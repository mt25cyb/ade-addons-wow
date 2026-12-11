# ReputationGuide 本地化维护

> 类型：A-② 全局变量赋值；基准版本：2.1.0-release。

## 机制

- 语言文件直接给全局表赋值：`REP_TXT.xxx = "..."`，另有少量 `BINDING_*` 全局。
- 整个文件包在 `if (GetLocale() == "zhCN") then ... end` 中；英文基准为 `enUS.lua`（含 `REP_TXT.Mob = {}` 等子表）。
- `locales/locale.xml` 已含 `<Include file="zhCN.lua"/>`，无需改清单；镜像侧 8 个 TOC 版本一致。

## 当前状态

- 主档：`ReputationGuide_zhCN.lua`，覆盖同步至 `locales/zhCN.lua`。
- 现 **366 / 366**，缺失 0、多余 0。
- 官方 zhCN 曾缺 4 个 key，且漏建 `REP_TXT.Mob = {}` 子表声明（会导致 Mob 赋值报错），本项目已补。
- 官方 zhCN 未翻译 value 61 处，已逐条翻译。

## 术语与保留项

- 同值保留 5 个方括号单字母 UI 标签：`[G]` / `[M]` / `[Q]` / `[D]` / `[I]`（`*Short` 键）。
- `manualNpcID`（NPC ID）、`manualPvp`（PvP）同文保留。
- 手动录入表单 `manual*` 约 45 条、详细信息框设置、声望同步消息、未知来源记录、联盟/部落描述长文均已译。

## 变更记录

- 2026-11-24：从 1.6.0 升到 2.0.0-release，新增 85 键全部自译，330 键齐平。
- 2026-11-30：升到 2.1.0-release，以新版镜像 zhCN 为底重建主档，保留旧主档 51 条既有修正，补回缺失键与 `REP_TXT.Mob = {}` 子表；366/366。
