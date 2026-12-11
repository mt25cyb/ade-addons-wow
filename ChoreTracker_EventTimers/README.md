# ChoreTracker - Event Timers

ChoreTracker 的独立子插件，把资料片周期性事件计时补进 CT 的计时区与设置页。主插件零改动，范式参照 `ChoreTracker_CaptainTokka`。

## 安装与依赖

- 与 `ChoreTracker` 同时放在 `Interface/AddOns/` 下；TOC 声明 `## Dependencies: ChoreTracker`，由客户端保证加载顺序。
- 客户端基线：12.x（TOC `120105`）。

## 已补齐的事件

| 资料片 | 事件 | 周期 / 持续 | 名称增强 |
|---|---|---|---|
| 军团再临 | 军团突袭 Legion Invasion | 14.5h / 6h（Remix 参数） | 当前突袭地图 |
| 争霸艾泽拉斯 | 阵营突袭 Faction Assault | 19h / 7h | 轮转地图名 |
| 暗影国度 | 托加斯特的折磨者 | 2h / 2h | 轮转折磨者名 |
| 巨龙时代 | 元素风暴 Elemental Storm | 3h / 2h | 当前元素/地点 |
| 巨龙时代 | 幼鳞日托所 Little Scales Daycare | 24h / 24h | 轮转日常/竞速名 |

事件数据与基准时间来自 `_temp/_Event/InvasionTimer`（12.1.5 版），按资料片分文件放在 `Data/`。世界任务成就倒计时与战争前线因 CT 数据结构不支持，列为后续计划。

## 实现要点

- **相位换算（方案 a）**：参考插件用「区域 baseTime 取模」，CT 用「周重置 + offset 回推」。本插件在 `Core/Phase.lua` 令 `weeklyReset + offset ≡ baseTime (mod interval)`，把基准时间换算成 CT 数据模型可接受的 `offset`，不 hook CT 的 `UpdateTimers`；跨周重置时由低频 ticker 重算并触发一次标准刷新。偏差大的事件后续可改用方案 b（hook `startsAt/endsAt`）。
- **名称增强（B 类）**：`Core/Names.lua` 在 CT 的 `Display:AddTimers` 前刷新 `Addon.L['timer:<key>']`，显示当前轮转/POI 名称；不修改 CT 显示函数。
- **数据与选项**：`Init.lua` 按 CaptainTokka 范式注入 `Addon.data.timers`、克隆并重注册 defaults、重建 options 根表并向 `AceConfigRegistry` 广播变更。
- **默认值**：新增计时默认开启，可在 CT 设置页「计时」分组逐项关闭。

## 验证清单（进游戏）

1. 加载顺序：`ChoreTracker` 先加载，本插件后加载，无 Lua 报错；`/chores` 设置页出现 4 个「事件计时」分组。
2. 倒计时：5 个事件分别在「活动中 / 下一次」两种状态下显示正确；切换角色/重载后仍准确。
3. 相位校准：用 `GetServerTime()` 与 POI 剩余时间核对军团突袭、元素风暴的起止，误差应在分钟级以内。
4. 跨周重置：在线跨越周重置后，5 个计时未被周锚点带偏；必要时确认 ticker 触发了刷新。
5. 名称：日托所/折磨者轮转名、突袭地图名、元素风暴图标与地点显示正常，无缺字形。
6. 冲突检查：与 CT 已有 `curseSurge`（权威时间表 areaPois）同时启用时互不干扰。

## 文件结构

```
ChoreTracker_EventTimers/
├── ChoreTracker_EventTimers.toc
├── Init.lua                 入口：数据/defaults/选项注入
├── Core/
│   ├── Registry.lua         共享命名空间、区域判定、轮转索引
│   ├── Phase.lua            baseTime -> offset 换算与跨周刷新
│   └── Names.lua            动态名称 hook
├── Data/                    按资料片拆分的事件定义
│   ├── Legion.lua
│   ├── BattleForAzeroth.lua
│   ├── Shadowlands.lua
│   └── Dragonflight.lua
└── Locales/                 enUS / zhCN
```
