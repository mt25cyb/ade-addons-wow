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

## 原 README 归档（HandyNotes_WorldMapButton_fork）

> 插件目录 README 已精简；本节保留原文完整信息。

# HandyNotes: WorldMapButton (fork)

基于 fuba 的 `HandyNotes_WorldMapButton`（`20261106.02-Release`，GPL-3.0，见 `LICENSE.txt`）的修复分支。原插件功能不变：在世界地图上添加一个按钮，点击切换 HandyNotes 图标显隐、右键打开 HandyNotes 设置；世界地图追踪菜单内也有开关项。

## 为什么 fork

原插件对 Leatrix Maps 的适配使用判断键 `LeaMapsDB["UseDefaultMap"] == "Off"`，但该键**已从当前 Leatrix Maps 移除**（12.x 主文件 `Leatrix_Maps.lua` 全文检索 0 命中），判断永远不成立——正式版路径（`HandyNotes_WorldMapButton.lua:161-166` 原版行号）锚在世界地图最大化按钮左侧 `x=-2`，在 Leatrix「使用简易地图框体」下会与 Leatrix 的**探索按钮**（discBtn）重叠/覆盖。

## 修改内容（v6.5-r001，2026-11-23）

### 1. 按用户规格重写 retail 的 Leatrix 适配（判断键 + 定位）

判断键（均为 Leatrix 的 SavedVariables 全局，`LeaMapsDB`，`Leatrix_Maps.toc` `LoadSavedVariablesFirst` 早加载）：

| 键 | 语义 | 证据 |
|---|---|---|
| `LeaMapsDB["SimpleMapFrame"] == "On"` | 使用简易地图框体（切换需 `/reload`，`ReloadCheck`） | `Leatrix_Maps.lua:339`（运行判据）、`:8640`（LoadVarChk）、`:8784`（保存） |
| `LeaMapsDB["ShowDiscoveryAreas"] == "On"` | 显示探索按钮（默认 "On"） | `Leatrix_Maps.lua:8674`、`:8907`（选项描述） |

定位规则（复刻 Leatrix 探索按钮的 `PlaceDiscBtn` 算法，`Leatrix_Maps.lua:6873-6914`）：

- **简易框体 + 不显示探索按钮** → 按钮放在**探索按钮的位置**：`RIGHT to MaximizeMinimizeFrame LEFT, dx, 0`；
- **简易框体 + 显示探索按钮** → 按钮放在**探索按钮的左侧**（间隙 2px）：探索按钮宽 = 最大化按钮高度（`:6878-6880`，钳制 12~32，默认 22），故偏移为 `dx - size - 2`；
- `dx` 与探索按钮同款：默认 `-14`，**任务日志打开时**按标题栏内搜索框/设置按钮的位置动态左移（`:6885-6891`，以 `WorldMapFrame.ScrollContainer` 右缘为基准）；
- 层级与探索按钮同款：同 strata、`FrameLevel + 1`（`:6894-6897`）；战斗中 secret 值防护与 Leatrix 的 `IsSecret` 包装（`:5976-5977`，`issecretvalue`）同款思路。

简易框体下最大化按钮保留（`Leatrix_Maps.lua:369/:443`，20×20），因此该定位在简易框体下总是可用；最大化按钮不可见时回退原版通用锚定。探索按钮本体是 Leatrix 的匿名局部帧（`:6862`），外部拿不到引用，只能按同款算法复算位置——Leatrix 调整其定位规则时需同步本插件。

### 2. 任务日志开合同步重定位

简易框体下任务日志（`QuestMapFrame`）开合会改变探索按钮的动态 `dx`，fork 挂 `QuestMapFrame` 的 OnShow/OnHide 同步重定位按钮（仅世界地图可见时执行），避免标题栏内错位。

### 2b. 「显示探索按钮」与按钮位置的关系（r002→r003→r004 演进，最终为固定定位）

「显示探索按钮」复选框在 Leatrix 里**即时生效**（`Leatrix_Maps.lua:7052-7055`），但其运行时表 `LeaMapsLC` 是文件内 local（`:16`）、SavedVariables `LeaMapsDB` 同步滞后到 reload 前保存流程（`:7909-7917`、`:8784`）——外部插件**无法可靠获知该选项的运行时状态**（r002 读 DB、r003 探测探索按钮本体均未在用户环境稳定生效）。

**r004 最终方案（用户拍板）**：放弃跟随切换，简易框体下把按钮**固定**在探索按钮左侧的位置：

```
RIGHT to WorldMapFrame.BorderFrame.MaximizeMinimizeFrame LEFT, (dx - size - 2), 0
```

- `size` = 最大化按钮高度（探索按钮 Show 时同款尺寸，`Leatrix_Maps.lua:6878-6880`，钳 12~32 默认 22；简易框体保留最大化按钮 20×20，`:369/:443`）；
- `dx` 与探索按钮 PlaceDiscBtn 同款（`:6885-6891`）：默认 -14，任务日志打开时按标题栏内搜索框/设置按钮位置动态左移，由 `QuestMapFrame` OnShow/OnHide 钩子同步；
- 探索按钮隐藏（不勾选项/区域全探索锁定）时该位置空着，按钮固定占据——勾/取消「显示探索按钮」不再引起位置变化。

### 3. fork 改名（可与原版共存）

- 目录 / TOC / 主文件：`HandyNotes_WorldMapButton_fork`；
- 全局帧名：`HandyNotesWorldMapButton_fork`（原版为 `HandyNotesWorldMapButton`，避免复用同一帧）；
- AceLocale 命名空间：`HandyNotes_WorldMapButton_fork`（4 个 Locale 文件同步）；
- 新增 `Locale/zhCN.lua` 中文文案并注册进 TOC；
- 图标路径随 `AddOnName` 自动指向 fork 目录。

## 验证清单

1. 不装 / 不开 Leatrix Maps：按钮位置与原版一致（最大化按钮左侧）。
2. Leatrix 开「使用简易地图框体」+ 关「显示探索按钮」→ `/reload`：按钮出现在原探索按钮位置（最大化按钮左侧），不与关闭按钮重叠。
3. 同上但开「显示探索按钮」：探索按钮在最大化按钮左侧，HandyNotes 按钮紧贴其左侧，两个按钮都不重叠。
4. 简易框体下开合任务日志侧栏：两个按钮同步移动，不落入搜索框/设置按钮区域。
5. 点击按钮切换 HandyNotes 图标显隐、右键打开设置、指向显示 tooltip，均正常。

<!-- README-ARCHIVE -->


## 完整变更记录（原 CHANGELOG 合并归档）

> 本节为插件目录原 `CHANGELOG.md` 的完整归档（HandyNotes_WorldMapButton_fork）；插件目录不再保留 CHANGELOG。

# HandyNotes: WorldMapButton (fork)

## v6.5-r004 - 2026-11-23（用户拍板简化：简易框体下固定在探索按钮左侧，不再跟随「显示探索按钮」）

**r003 探测方案在用户环境仍不生效，用户拍板简化行为：简易框体下本按钮**固定**在探索按钮左侧的位置（`RIGHT to MaximizeMinimizeFrame LEFT, dx - size - 2, 0`），不管「显示探索按钮」勾还是取消。`size` = 最大化按钮高度（探索按钮 Show 时同款尺寸，`Leatrix_Maps.lua:6878-6880`，钳 12~32 默认 22；简易框体保留最大化按钮 20×20，`:369/:443`）；`dx` 与探索按钮 PlaceDiscBtn 同款（`:6885-6891`，默认 -14，任务日志打开时按搜索框/设置按钮位置动态左移，由 QuestMapFrame OnShow/OnHide 钩子同步）。探索按钮隐藏时该位置空着、本按钮固定占据，勾/取消选项不再引起位置变化。删除 r003 的探测/显隐钩子逻辑（`FindDiscButton`/`HookDiscButton`）与 r002 的 `GLOBAL_MOUSE_UP` 监听（固定定位后均无必要），`UpdateButtonPosition` 还原为 local function。TOC bump v6.5-r004。**

## v6.5-r003 - 2026-11-23（r002 仍不刷新的根因：LeaMapsDB 同步滞后，改为探测探索按钮本体）

**用户实测 r002 仍未解决。深挖根因：Leatrix 复选框 OnClick 只更新文件内 local 运行时表 `LeaMapsLC`（`Leatrix_Maps.lua:7909-7917`），SavedVariables 同步 `LeaMapsDB["ShowDiscoveryAreas"] = LeaMapsLC[...]` 在 `:8784`、随 reload 前保存流程才发生——点击当下读 `LeaMapsDB` 是旧值，r002 的"GLOBAL_MOUSE_UP 重定位 + 读 DB 判断"算出的仍是旧位置；探索按钮的运行判据同样是 `LeaMapsLC`（`:6920`）。r003 改为不读任何滞后配置键、直接探测探索按钮本体：`discBtn` 是 `WorldMapFrame.ScrollContainer` 直接子 Button（`:6862`）、图标 `Interface\Icons\Ability_Hunter_Pathfinding`（`:6864`），按 父级+Button 类型+图标纹理 三重特征探测并缓存（`FindDiscButton`）。定位规则升级：探索按钮可见 → 本按钮锚到它本体左侧（`RIGHT to discBtn LEFT, -2, 0`，Leatrix 动态重排时自动跟随）；不可见 → 读它当前已设置的锚点复刻占位（隐藏帧 SetPoint 仍在，`GetPoint` 可读；读不到回退 PlaceDiscBtn 同款 dx 算法）；探测不到（未启用探索系统 `:5962`）回退配置键判断。并挂探索按钮 OnShow/OnHide 钩子精确跟随显隐切换（含选项切换与探索状态锁定）；r002 的 GLOBAL_MOUSE_UP 保留为首次探测触发（已挂钩后直接短路）。修复 HookDiscButton 对 `UpdateButtonPosition` 的前向引用（local 前向声明）。TOC bump v6.5-r003。**

## v6.5-r002 - 2026-11-23（修复：切换「显示探索按钮」时按钮位置不即时刷新）

---

以下为上游原版 CHANGELOG（fuba，GPL-3.0）：

## v6.5-r001 - 2026-11-23（fork：修复 Leatrix Maps 简易地图框体下的按钮定位）

**基于 fuba `HandyNotes_WorldMapButton 20261106.02-Release`（GPL-3.0）的修复分支：原版 Leatrix 适配判断键 `LeaMapsDB["UseDefaultMap"]` 已从当前 Leatrix Maps 移除（12.x 主文件全文 0 命中），判断恒不生效，正式版按钮（锚最大化按钮左侧 -2）在「使用简易地图框体」下与探索按钮重叠。按用户规格重写 retail 适配：判断键改为 `LeaMapsDB["SimpleMapFrame"] == "On"`（简易框体）与 `LeaMapsDB["ShowDiscoveryAreas"] == "On"`（探索按钮，实证 `Leatrix_Maps.lua:339/:8674/:8640`）；定位复刻探索按钮 `PlaceDiscBtn` 算法（`Leatrix_Maps.lua:6873-6914`）——简易框体且不显示探索按钮时占用探索按钮位置（`RIGHT to MaximizeMinimizeFrame LEFT, dx, 0`），显示时放在其左侧（`dx - size - 2`，size=最大化按钮高度钳 12~32），`dx=-14` 且任务日志打开时按标题栏搜索框/设置按钮位置动态左移（`:6885-6891`，基准 `WorldMapFrame.ScrollContainer`）；层级同款（同 strata、FrameLevel+1，`:6894-6897`）；secret 防护同款（`issecretvalue` 包装，`:5976-5977`）。新增 `QuestMapFrame` OnShow/OnHide 同步重定位（任务日志开合改变动态 dx）。fork 改名：目录/TOC/主文件 `_fork`、全局帧名 `HandyNotesWorldMapButton_fork`、AceLocale 命名空间 `_fork`（4 语言文件），新增 `Locale/zhCN.lua` 并注册 TOC，`OptionalDeps` 加 `Leatrix_Maps`；GPL-3.0 LICENSE 全文保留。**

---

以下为上游原版 CHANGELOG（fuba，GPL-3.0）：

## [20261106.02-Release](https://github.com/fubaWoW/HandyNotes_WorldMapButton/tree/20261106.02-Release) (2026-11-06)
[Full Changelog](https://github.com/fubaWoW/HandyNotes_WorldMapButton/compare/20261106.01-Release...20261106.02-Release) [Previous Releases](https://github.com/fubaWoW/HandyNotes_WorldMapButton/releases)

- Updated code to detect game version  
    Fixed Positioning for Forever

<!-- CHANGELOG-ARCHIVE -->
