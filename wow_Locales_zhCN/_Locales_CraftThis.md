# CraftThis 本地化维护

> 类型：B 类单文件三分支 + E 类数据字段；基准版本：0.1.4。

## 机制

- `Localization.lua` 单文件内 `if isFR then ... else ...` 两分支，frFR 与 enUS 各 81 key；zhCN 原先走 else 回退英文。
- TOC 直接加载 `Localization.lua`，无清单改动。
- 改造后：头部加 `local isZH = ... == "zhCN"`，在 FR 段后插入 `elseif isZH then` 分支（81 条全译），整体覆盖同步镜像。
- 三语各 81 key，占位符 `%d` / `%s` 与色码 `|cff00ff00` 零不一致；Lua 运行桩验证三分支各自命中（zhCN=制作队列/商人，enUS=Crafting Queue/Vendor，frFR=File d'attente/PNJ Vendeur）。
- 同值保留：`CHOICE_2 = "Alt"`（修饰键官方按键名）、色码结构、全部占位符与 `%s` 前导空格。

## E 类数据与源码改造

- `Data.lua` 的 FR/EN 双语数据补 zhCN 字段：RankUpgrades 三分支、54 `textZH` + 54 `shortZH` + 92 `zoneZH` + 143 `recipeZH` + 143 `sourceZH` + 143 `matsZH`，共 **629 个 zh 字段**。
- `Localization.lua` 加 `CT.isZH = isZH`；`Scanner.lua` 10 处 + `UI.lua` 2 处选择点改为三级（FR / zhCN / EN）。
- 官译来源：wago DB2 `ItemSparse`（132 条 recipeZH 按 itemID 取官译，如 2862=劣质磨刀石）、`AreaTable` 地名官译；法文材料名经 `_zh_dict.py` 117 条人工词典转中文，并与 itemID 官译交叉验证。
- NPC 名（Bengus Deepforge 等）在 DB2 Creature / damijing / wowhead CN 均无 zhCN 数据，按「取不到就是取不到」保留英文；Theramore 已补「塞拉摩」。

## 术语

- Trainer 训练师、Reagent 材料、Vendor 商人、Bank 银行、Queue 队列、Recipe 配方（`wow_dict confirmed`）。

## 校验与工具

- 629 个 zh 字段零法文残留；仅 NPC 名保留英文；zhCN 端到端取值正确；4 文件 Lua 语法通过；sync 4 文件幂等 EQUAL。
- 工具登记：sync `ADDONS` 含 4 文件（Localization / Data / Scanner / UI）；check_versions 只核 `Localization` 版本头；diff_keys 不登记（三分支结构与 SEGMENT 模式不同，齐平用一次性脚本比对）。
- 版本 0.1.4 MATCH。
