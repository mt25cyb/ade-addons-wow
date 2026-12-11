# ADEv7.2 adeMapExt_EventTracker 开发计划

> 制定：2026-12-10　状态：**v1.0.0 已落地，待进游戏验证**
> 宿主：`adeMapExt/`（ADE v7.2，全局 `adeMapExt`、`ADEDB_MAPEXT`）。
> 原始出处：`z-ref_retail_Interface_AddOns/DFCN_AutoQuestHelper/EventSchedulerOverlay.lua`（只读）。
> 已验证移植：`adeTrackList/Modules/EventTracker.lua` + `UI/WorldMapOverlay.lua`（直接复用其去耦合结果，不重抄 DFCN）。
> 铁律：基于真实代码与文档、不臆造 API、过程信息简体中文。

## 〇、目标

把「最近事件显示在世界地图」从 DFCN 移植为 `adeMapExt` 的**顶层独立子插件** `adeMapExt_EventTracker`。DFCN 固定显示 3 条；本子插件极致精简，只提供两个设置：启用、最多显示条数（1–10），并支持按事件名（按资料片分组预留）勾选显示。

**用户已确认（2026-12-10）**：顶层独立子插件；最多显示条数 + 按事件名（按资料片分组）勾选；为后续「在对应资料片地图显示 / 引入其他资料片事件计时」预留接口（本期只预留，不实现）。

## 一、依据

| 项 | 依据 |
|---|---|
| DFCN 原实现：3 行 180×34、DIALOG/4000、最大化 scale 1.5、时钟四档、超级追踪勾选、tooltip、绿色+正弦闪烁 | `DFCN_AutoQuestHelper/EventSchedulerOverlay.lua:62-69,87-145,148-167,206-247,266-348,389-414` |
| 去耦合数据层（已验证） | `adeTrackList/Modules/EventTracker.lua`：`GetUpcoming(limit)`(284-307)、`FormatCountdown`(50-57)、`GetClockAtlas`(60-65)、`IsExpired`(68-76)、`Focus`(310-320)、`Request`(328-330) |
| 去耦合显示层（已验证） | `adeTrackList/UI/WorldMapOverlay.lua`：`Build`(143-256)、`Refresh`(97-141)、`Layout`(56-95) |
| `ScheduledEventInfo` 字段（无资料片字段） | `EventSchedulerUIDocumentation.lua:168-178` |
| `GetEventUiMapID(areaPoiID) -> uiMapID?` 可作分组接入点 | 同上 `:44-56` |
| 子插件形态先例：顶层目录 + 自己 TOC + `Dependencies: 宿主` | `Boussole_TrackerExt/Boussole_TrackerExt.toc:1-27` |
| 宿主子插件扩展点 | `adeMapExt/Core.lua:46-47` `RegisterOnAddonLoaded`；`Libs/adeUtilKit/Locale.lua:3,13` 后加载子插件补键 |

## 二、结构（极致精简）

```
adeMapExt_EventTracker/
  adeMapExt_EventTracker.toc   -- Dependencies: adeMapExt；SavedVariables: ADEDB_MAPEXT_EVENTTRACKER
  InitDB.lua                   -- settings.enabled / maxEvents / hiddenEvents
  Locales/{enUS,zhCN,zhTW}.lua -- 最小词条集
  Core.lua                     -- 数据 + 叠加层 + 事件挂载（合并 EventTracker/WorldMapOverlay 并精简为单文件）
  README.md
```

不引入 Libs 副本、不建 CHANGELOG、不建独立设置窗——设置通过原生 Settings 面板注册到自己的分类（仅 3 个控件）。

## 三、存档

`ADEDB_MAPEXT_EVENTTRACKER = { settings = { enabled=true, maxEvents=3, hiddenEvents={} } }`

- `hiddenEvents`：键值对，`eventKey -> true` 表示隐藏。事件名分组以 `eventKey` 为主键（DFCN/adeTrackList 均无资料片字段，uiMapID 作为后续分组依据）。
- 无旧存档迁移。

## 四、设置项（原生 Settings）

- `启用世界地图事件叠加`（boolean）
- `最多显示条数`（slider 1–10，step 1）
- `按事件名勾选`：为每个最近出现的事件生成勾选行；以 `C_EventScheduler.GetEventUiMapID` 取 mapID 作为**分组预留字段**，本期只按事件名列出。

设置分类注册沿用本仓库已验证的 `Settings.RegisterVerticalLayoutCategory` + `RegisterAddOnSetting` + `CreateCheckbox/CreateSlider`（参照 `idTipExt/Options.lua:29-31,69-87` 与 `ZygorGlass.lua:213-280`）。注意 `SetParentInitializer` 只能用于 `CreateCheckbox` 返回的 initializer。

## 五、显示层（复用已验证实现，精简）

从 `adeTrackList/UI/WorldMapOverlay.lua` 拷贝并改造：
- 行数由 `MAX_EVENTS=3` 改为读 `settings.maxEvents`（上限 10），帧池按上限创建。
- `Enabled()` 读本子插件 `settings.enabled`，不再依赖 `adeTrackList` 的 `ModuleEnabled/Setting`。
- 数据源用本文件内的 `GetUpcoming(limit)`（来自 EventTracker.lua:284-307），不依赖 ADE_TrackList 全局。
- 保留：锚 `WorldMapFrame.ScrollContainer` 左缘、DIALOG/4000、最大化 1.5 倍、时钟 atlas 四档、HH:MM:SS、事件 atlas、超级追踪勾选、tooltip、已开始绿色 + 0.5s 正弦闪烁、`EVENT_SCHEDULER_UPDATE/AREA_POIS_UPDATED/PLAYER_ENTERING_WORLD/SUPER_TRACKING_CHANGED` 事件、Maximize/Minimize hook。
- 过滤：按 `hiddenEvents[eventKey]` 剔除后再取前 N 条。

## 六、预留接口（本期只声明不实现）

- `EventTracker.GetExpansionGroup(data)`：入参事件条目，返回 `uiMapID` 与资料片键；本期默认返回 `nil, nil`。
- 设置面板按分组渲染的钩子位置留空注释；后续引入资料片事件计时时在此扩展。
- README 与规划文档明确标注「资料片地图专属显示为后续计划」。

## 七、验证

1. Lua 块结构检查通过；三语键齐平；TOC 声明文件齐全。
2. 进游戏：打开世界地图显示事件叠加；改条数即时生效；勾选隐藏某事件后不再显示；左键切换超级追踪与勾选标记；已开始条目绿色闪烁；最大化地图缩放 1.5；关闭启用后完全隐藏；重载后设置保持。

## 八、版本

子插件首版 `1.0.0`（参考轻量子插件 Boussole_TrackerExt 的语义化版本），TOC/README/本计划统一。

## 实施结果（v1.0.0）
- 顶层独立子插件 `adeMapExt_EventTracker/`：`adeMapExt_EventTracker.toc`（`Dependencies: adeMapExt`、`ADEDB_MAPEXT_EVENTTRACKER`）、`InitDB.lua`、`Core.lua`、`Settings.lua`、三语 `Locales/`、README。
- `Core.lua` 合并 DFCN 数据层与显示层为单文件：事件缓存/倒计时/时钟四档/atlas/超级追踪/tooltip/绿色闪烁/最大化 1.5 倍；行数读 `settings.maxEvents`（1–10，帧池 10）；按 `showEvents[eventKey]==false` 过滤。
- 预留 `ET.GetExpansionGroup(data)`，注释标明接 `C_EventScheduler.GetEventUiMapID(areaPoiID)` 的 `uiMapID` 做资料片分组；本期返回 nil。
- `Settings.lua`：分类在事件数据就绪（`EVENT_SCHEDULER_UPDATE`/`PLAYER_ENTERING_WORLD`）后才注册，避免按事件名勾选为空；三项设置（启用、条数、按事件名勾选）。勾选存 `showEvents[key]`，默认 true。
- 三语各 5 键齐平；6 个 Lua 块配对检查通过；TOC 声明的 6 个文件全部存在。
- 进游戏验证：打开世界地图显示最近事件；改条数即时生效；取消勾选某事件后消失；左键超级追踪与勾选标记；已开始绿色闪烁；最大化缩放 1.5；关闭启用后隐藏；重载后设置保持。
