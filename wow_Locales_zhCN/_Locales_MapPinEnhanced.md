# MapPinEnhanced 本地化维护

> 类型：A-② Phanx 覆盖层；基准版本：4.0.2；主档：`MapPinEnhanced_zhCN.lua`。

## 机制

- `locales/locales.lua` 建立 `MapPinEnhanced.L`，metatable 缺键回退返回 key。
- `_imports.xml` 先加载 enUS 全量默认，再按 `[TextLocale]` 加载 `locales/zhCN.lua`。
- 上游 zhCN 自带 GetLocale 守卫；本项目主档为镜像 zhCN 的副本加版本头。

## 当前状态

- 落点：镜像 `locales/zhCN.lua`。
- 键集合 **600 = 600**，缺失 0、多余 0。
- 同值保留 3 条：`'%s - %s'` 占位格式、`X` / `Y` 坐标轴。
- 已删除 4 条上游改名死条目：`Navigation.Minimap/WorldMap_*` → 4.0.2 的 `Navigation.Lock_*` / `Navigation.RouteMaps_*`。

## 术语与保留项

- 专名：`Shadowforge City` 暗炉城、`Xibala` 希巴拉、`Zalamar` 扎拉玛、`The Masonary` 石匠坊。
- `Location Lexicon` 地址簿（MPE 自有词条，用户指定）。
- 官方术语：Dungeon 地下城、Raid 团队副本、Vignette 小场景、Whisper 密语、Instance 副本、Hearthstone 炉石。
- 第二轮：Track 追踪、Atlas 素材集、Name 名称；Item 道具、Flight Taxi 飞行管理员、Phase Change 相位传送、Tram 矿道地铁。
- 第三轮：19 条 NPC 服务/专业词按 `wow_dict` 修正；尺寸档 Tiny 特小号。
- 仍保留的明显机翻（用户未指示）：Ammunition Vendor 弹药供应商、Food Vendor 食品摊贩、Weapon Vendor 武器商人、Riding 骑行、部分 Pin 引脚。

## 变更记录

- 2026-11-15：完成主要补齐、术语多轮修正。
- 2026-12-07：镜像仍为 4.0.2，zhCN 被上游覆盖；600=600 不变，回同步主档。
