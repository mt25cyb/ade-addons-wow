# adeMapExt_EventTracker

`adeMapExt` 的独立子插件：把最近事件显示在世界地图左缘。原始实现出自 `DFCN_AutoQuestHelper`；本插件复用 `adeTrackList` 已验证的去耦合移植结果并极致精简。

- 版本：`1.0.0`
- 依赖：`adeMapExt`（TOC `## Dependencies`）
- 存档：`ADEDB_MAPEXT_EVENTTRACKER`
- 设置：`Esc → 选项 → 插件 → adeMapExt - Event Tracker`，仅三项——启用、最多显示条数（1–10）、按事件名勾选显示
- 开发计划：`_docs/plans/ADEv7.2-adeMapExt_EventTracker-dev-plan.md`

## 后续计划（预留接口，本期未实现）

- 在对应资料片地图显示事件：数据层已留 `ET.GetExpansionGroup(data)`，可接 `C_EventScheduler.GetEventUiMapID(areaPoiID)` 取 `uiMapID` 后按资料片归类。
- 引入其他资料片事件计时：在现有数据层追加来源即可，显示层按条数上限复用。
