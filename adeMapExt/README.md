# adeMapExt（ADE v7.2）

地理监视面板与世界地图信息面板：位面 ID / 地图 ID / 世界地图 ID / 副本 ID / 区域 ID。

- 版本：`v7-r002-b002`
- 客户端：12.x（TOC `120105`）
- 存档：`ADEDB_MAPEXT`（旧 `adeMapExtDB` 的 gw* 键会迁移到 `settings.*`）
- 依赖：**无外部依赖**，内置 adeUtilKit 碎片（`Libs/embeds.xml`）
- 图标：`assets/textures/ade_128.tga`

## 命令

`/adeMapExt`（别名 `/ademe`）：`options` / `show` / `hide` / `reset` / `clear` / `hex` / `dec` / `lock` / `debug`

## 功能

- 地理监视面板：7 行可配置（位面/地图名/地图 ID/世界地图名/世界地图 ID/副本 ID/区域 ID），单段/双段样式、上/下增长、拖动与锁定、位置持久化、详细 tooltip、右键菜单。
- 世界地图信息面板：3 cell（位面/地图/世界地图），可置于世界地图上方/下方并调 Y 偏移。
- secret-safe：对 secret 值做 issecretvalue/issecrettable 检查与 pcall 保护。

## 设置

通过小地图按钮或 `/ademe options` 打开三页设置窗：面板 / 外观 / 行为。

## 移植说明

由 v6.5-r004（备份 `_backup/ADEv6-2026-12-01/adeMapExt/`）移植，去除 `ade_UIKit` 硬依赖，改用内置 adeUtilKit 碎片与 `S.Window.Create` 自绘设置窗；存档扁平 gw* 键改为 `settings.*` 分组并迁移；绘制后端改 WHITE8x8 + 1px 边；视觉套用 v7.2 强调色与自备图标。详见 `_docs/plans/ADEv7.2-adeMapExt-dev-plan.md`。
