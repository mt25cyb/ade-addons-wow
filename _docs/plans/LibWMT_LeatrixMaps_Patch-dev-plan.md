# LibWMT_LeatrixMaps_Patch 开发计划

> 非 ADE 生态插件（纯运行时补丁，零侵入）。本文为唯一完整开发记录与 CHANGELOG；插件内 `CHANGELOG.md` / `README.md` 只保留精简内容。
>
> 当前版本 `v6.5-r002`（`LibWMT_LeatrixMaps_Patch/LibWMT_LeatrixMaps_Patch.toc:8`），客户端 `120105`（`:1`）。引用格式 `起始行:结束行:文件`。

## 〇、目标与边界

Leatrix Maps 开启「使用简易地图框体」后，`LibWorldMapTabs` 系内容面板顶栏会被 Leatrix 标题栏遮挡。本插件在运行时把相关面板的 `TOPLEFT y` 从原生的 `-29` 改到 `-80`（r002 再下沉 30px），不改任何被补丁插件的源码。仅零售生效。

## 一、参考源与依据

| 项 | 依据 | 处理 |
|---|---|---|
| 根因与判据 | `LibWMT_LeatrixMaps_Patch.lua:1-82`（文件头完整论证）、`:121-137`（`Active`） | 生效条件 = Leatrix 已加载 + `LeaMapsDB["SimpleMapFrame"]=="On"` + `QuestScrollFrame` 的 `TOPLEFT y≈-50`（`:126-136`） |
| 常量 | 同文件 `:85-91` | `NATIVE_TOP_Y=-29`、`LEATRIX_TOP_Y=-50`、`PATCH_TOP_Y=-80`、`EPS=0.6`、`RETRY_DELAY=0.2` |
| 帧收集 | 同文件 `:141-185`（`BuildSpreadSet` / `CollectFrames`） | 收集 `LibStub("LibWorldMapTabs", true)` 登记的 contentFrame（`:117-119`）及其子帧；`isNative()` 排除 `QuestsFrame/MapLegend/EventsFrame/DetailsFrame/ContentsAnchor`（`:163-166`） |
| 锚点修正 | 同文件 `:190-216`（`SnapTop`） | 遍历 `GetNumPoints/GetPoint`，把 `y≈-29` 或 `y≈appliedTopY` 且 `rel==ContentsAnchor or spread[rel]` 的锚点改为 `-80`；`applying` 重入保护（`:207,214`） |
| 钩子回放 | 同文件 `:219-227`（`InstallSetPointHook`）、`:266-292`（`HookLib`/`HookMap`） | 实例级 `hooksecurefunc(frame,"SetPoint", ...)` + `_LWMTPatchHooked` 去重；`hooksecurefunc(lib,"LinkTabToContentFrame",Schedule)` 捕获新建帧；`WorldMapFrame:OnShow` + `EventRegistry.RegisterCallback("WorldMapOnShow", ...)` + `QuestMapFrame OnShow/OnHide` |
| 去抖 | 同文件 `:254-264`（`Schedule`） | `C_Timer.After(0)` + `C_Timer.After(0.2)` 两阶段 |
| 事件 | 同文件 `:294-307` | `PLAYER_LOGIN` / `PLAYER_ENTERING_WORLD` / `PLAYER_REGEN_ENABLED` / `ADDON_LOADED`（仅放行本插件、`Blizzard_WorldMap`、`Blizzard_UIPanels_Game`） |
| 方法学先例 | 同文件 `:63`、README `:67` | 实例级 `SetPoint` 钩子借鉴 `MapPinEnhanced_FixTrackerPatch/Core.lua:149-152` |
| 库副本 | `z-ref_wow-addons-libs/LibWorldMapTabs/libs/LibWorldMapTabs-1.6/LibWorldMapTabs-1.6.lua:20,28-29` | `LibStub:NewLibrary('LibWorldMapTabs', 6)`；`lib.tabs` / `lib.contentFrames` 为收集依据 |

## 二、文件清单

```
LibWMT_LeatrixMaps_Patch/
├── LibWMT_LeatrixMaps_Patch.toc   ## Interface: 120105 / OptionalDeps 6 个目标插件
├── LibWMT_LeatrixMaps_Patch.lua   主逻辑 361 行（含 /lwmtlmp 诊断命令）
├── README.md / CHANGELOG.md
```

## 三、覆盖对象与命令

- 覆盖对象（README `:37-50`）：`WorldQuestTab`（容器全铺不改，主界面 `WQT_WorldQuestFrame` 改）、`adeMapTab_Portal`、`adeMapTab_Delve`、`adeMapMark`（容器全铺不改，主/设置面板改）、`adeMapTab`（基座，经子插件内容帧生效）、`adeMapMark_Portal`（纯数据包，不适用）。
- 诊断命令 `/lwmtlmp`（`:309-361`）：`apply` 手动重放（`:314-320`）、`offset <n>` 会话内改 `PATCH_TOP_Y`（29~160，默认 80，`:323-336`）、`status` 输出 Leatrix 加载态 / SimpleMapFrame / QuestScrollFrame y / lib 实例 / 判据 / 目标 y / 钩子数 / 修正帧列表（`:337-360`）。
- **无 `SavedVariables`**：全部状态为 local 变量（`:85-112`），`offset` 不写盘；`/reload` 复位。

## 四、验证清单（待进游戏复核）

1. Leatrix 勾「使用简易地图框体」→ `/reload` → 开世界地图/任务日志；`/lwmtlmp status` 应显示已加载、SV On、`QuestScrollFrame TOPLEFT y=-50`、判据通过、目标 y=-80、列出修正帧。
2. 逐个切 WQT / Portal / Delve / adeMapMark Tab：顶栏标题不与 Leatrix 标题栏的地图标题/搜索框/设置按钮互相遮盖；内容比原生低 30px；滚动条不外溢。
3. `/lwmtlmp offset 75~95` 微调；确认后改 `PATCH_TOP_Y`（`:88`）固化。
4. 切图 / 最大化 / 最小化 / 折叠展开任务日志后位置稳定（钩子回放 `:219-227, :276-292`）。
5. 关简易框体 → `/reload` → status 判据未通过、面板回 -29；未装 Leatrix 时静默不生效（`:121-125`）。
6. 战斗中不触碰锚点（`:230`）。

## 五、变更记录（完整 CHANGELOG）

### v6.5-r002 - 2026-12-01

**补齐开发计划；记录 r002 相对原生再下沉 30px（`-50` → `-80`）与 `/lwmtlmp status` 判据。**

### v6.5-r001

初版：识别 Leatrix 简易框体，把 `LibWorldMapTabs` 内容帧顶栏从 `-29` 修正到 `-50`；实例级 `SetPoint` 钩子 + 两阶段去抖 + `EventRegistry` 回放。
