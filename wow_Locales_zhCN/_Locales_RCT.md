# RCT 本地化维护

> 类型：A-① AceLocale-3.0；基准版本：14.5.5。

## 机制

- 注册名 `RdysCrateTracker`；`Locale/enUS.lua` 通过 `NewLocale(..., "enUS", true)` 建立默认表，其余语言用 `NewLocale` 覆盖。
- `Locale/locale.lua` 用 `GetLocale(..., true)` 取表并挂 `_G.RCT_LOCALE`。
- TOC 中 `Locale/` 段在所有主文件之前加载。

## 当前状态

- 主档：`RCT_zhCN.lua`，版本头 14.5.5，全译 **438 条**。
- 3 条跨行/单引号长文本：`ADDON_ADVERTISEMENT`、`VERSION_UPDATE_MESSAGE`、`WAR_CRATE_GUIDELINES`。
- TOC：在 `Locale/ruRU.lua` 后、`Locale/locale.lua` 前登记 `Locale/zhCN.lua`。
- enUS 453 / zhCN 453，缺失 0、多余 0。
- 同值保留 15 条：插件名 4 条、`X` / `Opt`、Discord URL、格式串 `WINDOW_LABEL` / `WINDOW_TIMER` / `%dh %dm`、字体表 5 条。

## 术语与例外

- 官方地名：多恩岛、喧鸣深窟、陨圣峪、艾基-卡赫特、海妖岛、安德麦。
- `DF` / `DRGF` / `DragonFlight` 统一为「巨龙时代」。
- Shard 位面、War Supply Crate 战争补给箱、Raid Warning 团队警告、War Mode 战争模式。
- 长 HOWTO 指南 10 章全译；`/rct` 命令字面量与 `%s` / `%d` 占位符保留。

## 维护

- 工具链：diff_keys、sync、check_versions；落点 `RCT/Locale/zhCN.lua`；版本 14.5.5 MATCH。
- 首次同步为 `SYNC->MISSING`（创建文件），复跑为 `EQUAL`。
