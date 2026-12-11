# QuestPrism 本地化维护

> 类型：A-① 全局共享表点号赋值；基准版本：2026-11-15 时的 enUS。

## 机制

- 非 AceLocale。`Locales/enUS.lua` 建立 `QuestPrism_L = {}` 全局共享表，并直接 `L.KEY = "value"` 点号赋值。
- TOC 只登记 enUS，**没有 GetLocale 分发**。
- zhCN 文件使用 GetLocale 守卫 + 同表覆盖，未覆盖 key 回退英文；**必须排在 TOC 中 enUS 之后**，否则会被 enUS 全量覆盖。

## 当前状态

- 主档：`QuestPrism_zhCN.lua`，新建 `Locales/zhCN.lua` 并登记 TOC。
- 143 键齐平，缺失 0、多余 0；源码调用点扫描 136 个 key 全部被 enUS 定义覆盖，无遗漏。
- 特殊结构：`L.HELP_LINES = {...}` 表值，以及 3 个 `BINDING_*` `_G` 全局赋值；BINDING 保留插件名 `QuestPrism` 英文（同值 2 条为刻意）。

## 术语与例外

- 任务分类：战役、重要、传说、综合（Meta）、可重复、本地故事、活动（Events）、低级任务（Trivial），另含世界任务。
- 指南支持 Zygor / RestedXP / BtWQuests。

## 维护

- `zhcn_diff_keys.py` 使用 `dotted: L\.\w+|BINDING_\w+`；`L.HELP_LINES` 表值会被字符串值过滤跳过，两侧一致。
- 该插件已于 2026-11-15 完成；当前没有独立复查记录。
