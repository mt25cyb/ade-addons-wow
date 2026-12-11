# WorldQuestHub 本地化维护

> 类型：A-① 标准 AceLocale；基准版本：1.4.2。

## 机制

- 上游 v1.4.2 为标准 A 类：`Locales/enUS.lua`（263 键）为基准，`ns.L` metatable 缺键回退 key。
- `Locales/deDE.lua` 已有 `GetLocale()` 守卫范式，但上游**无 zhCN 且 TOC 未登记**。
- 源码 UI 文案全部走 `L[...]`，无硬编码残留，无需 E 类改造。

## 当前状态

- 主档：`WorldQuestHub_zhCN.lua`，版本头 1.4.2 + GetLocale 守卫 + 263 条全译。
- 镜像落点：`WorldQuestHub/Locales/zhCN.lua`。
- TOC 在 `Locales\deDE.lua` 后追加 `Locales\zhCN.lua` 一行（A-① 加载清单改动，插件重装后需重打）。
- diff_keys 263/263，缺失 0、多余 0；值相同 7（6 个时间格式 + `TYPE_PVP`，均刻意保留）。

## 术语与格式

- World quest 世界任务、Warband 战团、Dungeon 地下城、Raid 团队副本、World boss 世界首领、Pet battle 宠物对战、Reputation 声望、Honor 荣誉。
- `TomTom` 第三方插件名、`PvP` 官方缩写、`super track` 超级追踪、`ilvl` 装等。
- 时间格式串按用户裁决沿用英文缩写（`%dm` / `%dh` / `%dd` / `%d h`），不改中文单位；`·` 分隔符原样保留。

## 工具与校验

- 工具登记：sync `ADDONS`、check_versions `HEADER_FILES`、diff_keys `ADDONS` 三处。
- 校验：占位符/转义门禁不一致 0；Lua 语法 OK；check_versions 1.4.2 MATCH；sync dry-run EQUAL。
