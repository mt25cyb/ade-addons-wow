# HandyNotes_WorldMapButton_fork 开发计划

> 非 ADE 生态插件（fork 自 fuba 的 HandyNotes: WorldMapButton，GPL-3.0）。本文为唯一完整开发记录与 CHANGELOG；插件内 `CHANGELOG.md` / `README.md` 只保留精简内容。
>
> 当前版本 `v6.5-r004`（`HandyNotes_WorldMapButton_fork/HandyNotes_WorldMapButton_fork.toc:7`）；客户端多版本声明 `120105, 120100, 120007, 110207, 50503, 40402, 38001, 30405, 20506, 16001, 11508`（`:1`）。引用格式 `起始行:结束行:文件`。

## 〇、目标与边界

在世界地图最大化按钮左侧放置一个开关按钮，左键切换 HandyNotes 显隐、右键打开其设置；在暴雪追踪菜单插入同功能复选框；对 Leatrix Maps「使用简易地图框体」做定位适配。不改 HandyNotes 源码，不自带存档。

## 一、参考源与依据

| 项 | 依据 | 处理 |
|---|---|---|
| 上游 fork | `HandyNotes_WorldMapButton_fork.toc:14`（`X-Fork-Of: ... 20261106.02-Release by fuba (GPL-3.0)`）；镜像原版 `z-ref_retail_Interface_AddOns/HandyNotes_WorldMapButton/` | 保留 GPL-3.0 许可；按钮全局名改名 `_fork` 避免与原版共存冲突（主 lua `:38-41`） |
| HandyNotes 开关 | `HandyNotes_WorldMapButton_fork.lua:85-107` | `AceDB-3.0:New("HandyNotesDB", defaults)` 取 profile，写 `profile.enabled` 后 `Disable()/Enable()`；右键 `AceConfigDialog-3.0:Open("HandyNotes")`（`:102`） |
| Leatrix 简易框体定位 | 同文件 `:127-180`（`PositionInLeatrixSimpleFrame`）、`:235-237` | 读 `LeaMapsDB["SimpleMapFrame"]`，锚 `WorldMapFrame.BorderFrame.MaximizeMinimizeFrame`，`dx=-14`，`size=max(12,min(32,maxButton:GetHeight()))`，任务日志打开时按 `ScrollContainer` 缩放差左移（`:161-171`），最终 `SetPoint("RIGHT", maxButton, "LEFT", dx-size-2, 0)`（`:173-174`） |
| 多版本定位 | 同文件 `:182-243`（`UpdateButtonPosition`） | 按 `WOW_PROJECT_ID` 分零售/怀旧各版本选 alignmentFrame 与偏移（`:21-28, :191-223`） |
| 追踪菜单 | 同文件 `:264-304` | 仅零售走 `MenuUtil.CreateCheckbox` + `Menu.ModifyMenu("MENU_WORLD_MAP_TRACKING", ...)`（`:269-298`） |
| secret 守卫 | 同文件 `:144-151`（`IsSecretNum`） | `issecretvalue` 包装数值，避免在 Leatrix 坐标计算中污染 secret 值 |
| 本地化 | `Locale/{enUS,deDE,ruRU,zhCN}.lua` | `AceLocale-3.0` 三键（`TEXT_TOOLTIP_HIDE_ICONS` / `SHOW_ICONS` / `TOGGLE_ICONS`）；zhCN 为 ADE 新增 |

## 二、文件清单

```
HandyNotes_WorldMapButton_fork/
├── HandyNotes_WorldMapButton_fork.toc   ## Interface 多版本 / RequiredDeps: HandyNotes / OptionalDeps: Ace3, Leatrix_Maps
├── HandyNotes_WorldMapButton_fork.lua   主逻辑 304 行
├── Locale/{enUS,deDE,ruRU,zhCN}.lua     AceLocale 三键
├── Buttons/{Default,Disabled}.blp       按钮贴图
├── fubaLogo.blp / LICENSE.txt / README.md / CHANGELOG.md
└── Libs/（XML 块内 AceAddon / AceLocale / LibStub）
```

## 三、关键契约与已知问题

- 自身**无 `SavedVariables`**；读写的是 `HandyNotesDB.profile.enabled`（`:87,89,95,98,271,278,282`）与 `LeaMapsDB`（`:154`）。
- `defaults` 在 `:87` 与 `:271` 传入 `AceDB-3.0:New` 但全文未定义（nil），依赖 AceDB 对 nil 默认值的容错——属待修隐患，后续应显式定义空表。
- `Locale/ruRU.lua:6` 重复赋值 `TEXT_TOOLTIP_SHOW_ICONS`，覆盖 `:5` 的「显示」文案，且真正的 `TEXT_TOOLTIP_TOGGLE_ICONS` 键在 ruRU 缺失——待修。
- `WorldMapFrame:HookScript("OnShow")`（`:245-247`）与 `QuestMapFrame OnShow/OnHide`（`:249-258`）共同驱动重定位，简易框体下必须覆盖任务日志开合。

## 四、验证清单（待进游戏复核）

1. 未装 Leatrix：按钮在最大化按钮左侧（回退分支 `:182-231`）。
2. 简易框体 + 关「显示探索按钮」后 `/reload`：按钮占探索按钮位置、不与关闭按钮重叠。
3. 简易框体 + 开「显示探索按钮」：两按钮不重叠、留 2px 间隙（`:174`）。
4. 简易框体下开合任务日志：两按钮同步移动，不落入搜索框/设置按钮区（`:249-258`）。
5. 左键切换图标显隐、右键打开 HandyNotes 设置、悬停 tooltip（`:85-107`）；零售追踪菜单复选框（`:264-300`）。
6. secret 守卫路径（`:144-151`）在战斗中/任务日志动画时无报错。

## 五、变更记录（完整 CHANGELOG）

### v6.5-r004 - 2026-12-01

**补齐开发计划；记录 ruRU 重复键与 defaults 未定义两处待修隐患。**

### v6.5-r004 之前

版本沿革与改动明细见插件内 `CHANGELOG.md`（精简摘要）与 git 历史；本计划自 v7 归档时起作为完整记录源。
