# MapPinEnhanced_FixTrackerPatch 开发计划

> 非 ADE 生态插件（硬依赖 MapPinEnhanced 的补丁）。本文为唯一完整开发记录与 CHANGELOG；插件内 `CHANGELOG.md` / `README.md` 只保留精简内容。
>
> 当前版本 `1.1.0`（`MapPinEnhanced_FixTrackerPatch/MapPinEnhanced_FixTrackerPatch.toc:6`），客户端 `120105`（`:1`）。引用格式 `起始行:结束行:文件`。

## 〇、目标与边界

修复 MapPinEnhanced（MPE）追踪器在缩放变化后位置漂移的问题：用 UIParent 绝对锚点快照（`GetLeft/GetTop × GetScale`）替代宿主 LibWindow 的相对锚点存档；通过实例级 `SetPoint` 钩子 + 1 秒巡检回放位置。不改 MPE 源码，不接管 LibWindow。

## 一、参考源与依据

| 项 | 依据 | 处理 |
|---|---|---|
| 宿主内部帧 | `MapPinEnhanced_FixTrackerPatch/Core.lua:143-145`（`_G.MapPinEnhancedTrackerPosition`）；镜像 `z-ref_retail_Interface_AddOns/MapPinEnhanced/modules/tracker/tracker.lua:13-14`、`templates/Tracker.lua:198` | 按帧名解析，不依赖 Mixin 全局；若 MPE 改帧名则钩子静默失效（README `:64`） |
| 坐标换算 | `Core.lua:46-81`（`GetCurrentUnits` / `CapturePosition` / `ApplySavedPosition`） | `GetLeft()/GetTop() × GetScale()` 转 UIParent 单位；回放用 `SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x/scale, y/scale)` |
| 钩子回放 | `Core.lua:149-152`（`hooksecurefunc(f,"SetPoint", ...)`）、`:184`（1 秒 `C_Timer.NewTicker`） | `applying` 标志防重入；偏差 `dev<0.25` 收敛（`:98-106`）；连续 5 次未收敛自动停用 `enforceEnabled=false`（`:108-115`） |
| 拖动捕获 | `Core.lua:122-139`（`SetupHeaderHooks`） | `header = positionFrame.display.header`，`OnMouseDown` 置 dragging，`OnMouseUp`/`OnHide` 写快照并清失败计数 |
| 惰性创建重试 | `Core.lua:166-181` | `C_Timer.NewTicker(0.5, ...)` 最多 120 次（60s），成功后延迟 1s 补挂 header |
| 事件兜底 | `Core.lua:158-164` | `PLAYER_LOGIN` / `PLAYER_ENTERING_WORLD` → `TrySetup()` |
| 诊断命令 | `Core.lua:186-224`（`/mpefixpos`、`/mpefixtrackerpos`） | `reset` 清快照/复位标志（`:191-198`）、`status` 输出 MPE 版本 / 宿主帧 / 钩子 / 快照 / 偏差 / 自动停用态（`:198-222`） |
| 本地化 | `Locales.lua:6-59` | `ns.L[GetLocale()] or ns.L.enUS`（`:62`），16 键三语（enUS/zhCN/zhTW） |
| 联动登记 | `_docs/External-Addon-Support-Convention.md:26` | 登记为「硬依赖｜运行时降级+提示」先例 |

## 二、文件清单

```
MapPinEnhanced_FixTrackerPatch/
├── MapPinEnhanced_FixTrackerPatch.toc   ## Dependencies: MapPinEnhanced / SavedVariables: ...DB
├── Locales.lua                          enUS/zhCN/zhTW 三语表
├── Core.lua                             主逻辑 226 行
├── README.md / CHANGELOG.md
```

## 三、存档结构

- `SavedVariables: MapPinEnhancedFixTrackerPatchDB`（TOC `:10`；Core `:27`）。
- 唯一键 `DB.tracker = { x, y }`（UIParent 单位），写入 `:64`、读取 `:47,73,100,203,208`、清除 `:192`。
- 不使用 ADE `settings.*`（非 ADE 生态插件，保持原结构）。

## 四、关键常量

`DEVIATION_EPS=0.25`、`TICKER_INTERVAL=1.0`、`SETUP_RETRY_INTERVAL=0.5`、`SETUP_RETRY_MAX=120`、`ENFORCE_FAILURE_LIMIT=5`（`Core.lua:29-33`）。

## 五、验证清单（待进游戏复核）

1. `/mpefixpos status`：宿主框「已找到」、SetPoint 钩子「已安装」、快照有值（`:198-222`）。
2. 显示追踪器 → 拖到某处 → `/reload`：落点与拖动结束时像素一致；连续 ≥2 次 `/reload` 位置不变。
3. 改 `Tracker.Scale`（如 0.9）：可见位置不挪，仅大小变化（README `:18,23`）。
4. `MapPinEnhancedDB.frames.tracker` 仍被 MPE 改写属预期（README `:55`）。
5. 最小化/关闭再展开、隐藏再显示不偏移（依赖 `OnHide` 捕获 `:135-138`）。
6. `/mpefixpos reset` → status 快照显示「无」（`:191-198`）。
7. 自动停用：连续 5 次未收敛 → status 显示 DISABLED（`:108-113`）。

## 六、变更记录（完整 CHANGELOG）

### 1.1.0 - 2026-12-01

**补齐开发计划；记录 v1→v2 的架构变更（放弃 Mixin 全局、按帧名解析、实例级 SetPoint 钩子、拖动结束捕获、1 秒巡检、连续失败自动停用）。**

### 1.0.x

初版实现 UIParent 绝对锚点快照与缩放换算；后续按实机漂移问题改为帧名解析 + 钩子回放（详见插件内 CHANGELOG 摘要与 git 历史）。
