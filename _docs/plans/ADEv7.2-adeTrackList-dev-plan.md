# ADE v7.2 adeTrackList 开发计划

> 制定：2026-12-04　状态：**v7-r002-b001 v6→v7.2 移植已落地，待进游戏验证**
> 基线：`_backup/ADEv6-2026-12-01/ADE_TrackList/` 的 `v6-r001-b046`（用户 2026-11-30 确认结案状态，不再重做已回退方案）。
> 铁律：基于真实代码；不兜底；过程信息简体中文。

## 一、目标与边界

把 v6 `ADE_TrackList` 移植为 v7.2 `adeTrackList`，**功能完整保留**：事件追踪、专业知识点、主面板、世界地图叠加、小地图按钮、设置窗。

- 命名空间保留 `_G.ADE_TrackList`、存档键保留 `ADEDB_TRACKLIST`（用户设置不丢）。
- 保留 v6 已拍板决策（项目记忆）：主面板缩放点顶部居中、一级折叠仅事件追踪/专业知识点、即将开始事件主面板只显示 1 小时内、字体设置结构 `settings.panel.font`、粗描边默认。
- 剔除：v6 内置 UIKit 完整副本（约 3900 行），只保留小地图按钮/面板定位所需的最小链；所有 `L.KEY or "中文兜底"` 式静默兜底。

## 二、目录结构

```
adeTrackList/
├── adeTrackList.toc
├── InitDB.lua                    # 存档默认值（v6 原值）
├── Core.lua                      # 模块注册/生命周期/命令
├── Locales/{enUS,zhCN,zhTW}.lua  # 78 键，改 Locale.Register
├── Modules/
│   ├── Media.lua                 # 字体列表（LSM 软探测）
│   ├── EventTracker.lua          # C_EventScheduler 数据层
│   └── ProfKnowledge*.lua (8)    # 专业知识点（Data 依赖全套，不可单拷）
├── UI/
│   ├── Panel.lua                 # 主面板（原生 CreateFrame）
│   ├── Settings.lua              # v7.2 重写：S.Window.Create，3 页 720×600
│   └── RightClickMenu.lua
└── Libs/
    ├── embeds.xml
    ├── adeUtilKit/               # 24 碎片（Locale/Color/FramePosition/SettingsUI/Widgets/MinimapButton 链）
```

## 三、v6 → v7.2 迁移映射

| v6 | v7.2 | 说明 |
|---|---|---|
| `Locales/*`（`ns.Loc[x]`） | `Locale.Register` + `ns.L = ns.Locale.Pick()` | 78 键原值，三语一致 |
| `Core/InitDB/Modules/*` 的 `ns.L or {}` | `local L = ns.L` | 去兜底 |
| `L.KEY or "中文兜底"`（8 处） | `L.KEY` | 键已核对 100% 存在 |
| v6 `UI/Settings.lua`（UIKit RegisterTab，920 宽） | v7.2 重写 `S.Window.Create` 3 页 720×600 | 按公约 §三.5/三.6 |
| v6 UIKit 完整副本 | `atlUIKit/` 5 文件 + `adeUtilKit/` 20 碎片 | 小地图按钮契约不同，保留最小自洽链 |
| 颜色 `{red,green,blue}` | 不变 | 改 Color.lua 副本支持表格式（写回也保持表） |
| `## Author` / Version | `ADE 阿德` / `v7-r002-b001` | v7.2 规范 |

## 四、验证（2026-12-04）

- 44 个 Lua 语法全通过；TOC 加载项零缺失；embeds 加载项零缺失。
- 三语各 78 键、完全一致；代码中 55 个 `L.KEY` 引用全部有定义（去兜底不会 nil）。
- 36 个设置项键与 InitDB 默认值核对（35 个设置键 + 1 个分页 key 误报）通过。
- 业务模块（Core/EventTracker/ProfKnowledge*/Media）未改逻辑，仅改命名空间绑定与去兜底。
- 兜底清理：12 处 `L.KEY or "中文兜底"` / `L.KEY or ""` 与 5 处 `local L = ns.L or {}` 全部清除，全仓复查零残留；55 个 `L.KEY` 引用键 100% 存在，去兜底不会 nil。
- 加载顺序修正：Core.lua 必须早于 ProfKnowledge_Env（后者 `local ns = _G.ADE_TrackList` 无兜底、直接取 `ns.ProfKnowledge`），最终顺序 embeds → Locales → InitDB → Core → Modules → UI。
- 严格桩加载 44 文件：41 个零错误，3 个因桩缺 `CreateTextureMarkup`/`C_CurrencyInfo`/addon 名传参，非代码缺陷。

## 五、进游戏验证清单

1. `/reload` 无 Lua 报错；`/atl` 打开主面板与设置窗。
2. 设置窗三页（常规/事件/专业知识点）切换正常，控件显示当前存档值。
3. 改动设置后即时生效；颜色控件改色后存档仍是 `{red,green,blue}` 表、面板颜色正确。
4. 小地图按钮可拖拽改角度并存档；面板位置拖拽后重载仍在。
5. 事件追踪/专业知识点条目正常显示，两级折叠状态存档。
6. 世界地图叠加层正常显示事件。
7. 老存档（v6 `ADEDB_TRACKLIST`）加载后设置不丢。

## 统一库改造（v7-r002-b002，2026-12-04）

**删除 atlUIKit 5 文件，全面改用 adeUtilKit，消除两套库并存。**

- `UI/Panel.lua:11`、`UI/Settings.lua:123-124` 的 FramePosition 改用 `ns.FramePosition`（adeUtilKit 版，9 方法同源）。
- `Core.lua` 小地图按钮改用 `ns.MinimapButton.Create` + `ns.MinimapOrbit`；库按 `minimapEnabled`/`minimapAngle` 读写，用元表代理确定性映射到宿主 `minimap.show`/`minimap.angle`（非 or 兜底），用户存档无需迁移。
- 删 `GetUIKit`/`GetATLOptionsFrame` 全部引用；embeds.xml 加载 4 个新碎片（Metadata/IconTexture/MinimapOrbit/MinimapButton）。
- 验证：43 Lua 语法通过；embeds 零缺失；UIKit 引用零残留；端到端桩验证库按钮创建 + Refresh + 角度写回均通过。

## 修复三处运行时问题（v7-r002-b003，2026-12-04）

**根因：v6 语言文件 172 键，移植时只提取 78 键；另字体下拉 items 数据结构误用。**

- 症状：专业知识点只显示标题行无内容（`_docs/_debug.log` 报 `Panel.lua:337 attempt to concatenate field 'W:'`）、右键菜单失效、字体下拉显示异常无法选择。
- 根因 1：语言键提取正则只匹配 `^[A-Z][A-Z0-9_]*`，漏掉 `L["W:"]` / `L["Unique Treasures"]` / `ProfKnowledge_*` 等 94 键；`W:` nil 令 `AddModuleRow` 抛错、整个 Render 中断，专业知识点子条目全丢；右键菜单 11 个 `L["Show/Hide"]` 类键同样为 nil。
- 根因 2：设置窗对 `Media.FontItems()` 等数组误用 `S.Items()`（该函数用 pairs 把数组转成 `{[1]=table,...}`），Dropdown 用 ipairs 遍历得到 table 型 text，显示异常且无法选择。
- 修复：三语重新生成全量 172 键（保留 v6 原值与 `\n` 转义），121 个 `L.KEY` / `L["KEY"]` 引用 100% 覆盖；4 处 items 改为直接传数组。
- 验证：43 Lua 语法通过；三语 172 键一致零差异、引用零缺失；L 兜底零残留。

## 设置界面完整性修复与交互排查（v7-r002-b004，2026-12-04）

**设置界面**：逐项对比确认 v6 40 条 / v7.2 40 条控件零缺失（删掉一条误加的重复标题后精确一致）。用户看到「内容少很多」的根因是**缺 TabBar 碎片**：`Window.lua:27` 的 `withTabBar = spec.pages and S.TabBar and S.TabBar.ShouldShow(...)` 因 `S.TabBar` 未定义而跳过，只构建默认页 `general`。修复：从 adeMacroAssistant 复制 `SettingsUI/TabBar.lua`（改宿主绑定），在 embeds.xml 中置于 `Window.lua` 之前。另补 `Core.lua` 一处残留 bug：`/atl minimap` 调用已删除的 `MinimapShown()`，改为直接 `ns.Setting("minimap.show")`。

**交互排查结论（展开延迟 / Pin / 详情）**：逐行对比 v6 与 v7.2 的 `UI/Panel.lua`、`Modules/ProfKnowledge*.lua`、`Modules/EventTracker.lua`——业务代码完全等价，仅 ns/L/FP 声明与小地图按钮改动（详见本节开头对比）。Pin（`C_SuperTrack.SetSuperTrackedMapPin` 等）、条目详情（`Panel.UpdateDetail`）、展开点击处理两版一致；二级专业模块在 `PLAYER_ENTERING_WORLD` 才注册（`ProfKnowledge.lua:295-301`）也是 v6 原有设计。按「主要差异只在设置界面」原则，恢复 v6 的 EventTracker 加载顺序（原误提前），不擅自改动 InitializeData 时机（其依赖 `C_TradeSkillUI` 等专业 API，提前有风险）。**待用户提供新运行时错误日志再定**：若 v7.2 确有独有交互失效，需实机复现与报错证据，当前静态证据不支持「代码缺失」结论。

验证：44 Lua 语法通过；embeds 零缺失；TabBar 在 Window 之前加载；MinimapShown 残留清零。

## 二级分组展开材质区分（v7-r002-b005，2026-12-04）

**需求**：二级专业分组的展开/收缩按钮与一级 +/- 材质区分，用 `CovenantSanctum-Renown-DoubleArrow-Depressed`（原生 48×67、箭头向左）；收缩时向右、展开时向下。

**实现**：`UI/Panel.lua:31-33` 定义二级专用常量，`AddModuleRow` 的 `isProfession` 分支（:388-393）设专用 atlas + `SetRotation`：
- 依据项目实证 `UIKit/Widget/ListRow.lua:118-120`（b041）：该系列原生向左，`SetRotation` +90°=向下、-90°=向上；`Boussole_TrackerExt/Overlay.lua:11` 确认 WoW `SetRotation` 正值逆时针。
- 收缩 = 原生向左旋转 180° → 向右；展开 = 旋转 90° → 向下。
- 尺寸：`SetAtlas(atlas, false)` + `SetSize(14, 10)`，按旋转后 67:48 比例、适配 ROW_H=20（不能用 `useAtlasSize=true`，否则覆盖自定义尺寸）。
- 一级分支显式 `SetRotation(0)` 清除行池复用残留，沿用 v6 的 +/- 材质。

验证：44 Lua 语法通过。

## 修复点击 Pin/详情失效与折叠状态开关（v7-r002-b006，2026-12-04）

**根因（确凿）**：原始 MKPT 的条目点击直接绑 `self.item:ToggleTrack()`（`MKPT_Ui.lua:398-408`），无中间查表。ADE 移植引入 `ns.registeredModules[data.moduleKey].onClick` 间接层（`Panel.lua:474`），但 `ProfKnowledge.RegisterModuleSpec`（`ProfKnowledge.lua:160-165`）只写私有 `registered[key]` 表，**从不调用 `ns.RegisterModule`**，导致 Core 的全局表 `ns.registeredModules` 里没有二级专业模块——点击条目时 `mod` 为 nil、静默 return，Pin 与详情全失效且无报错。v6 同样带此缺陷，非 v7.2 回归。

**修复**：
- `RegisterModuleSpec` 增加 `ns.RegisterModule(spec)`（spec.key 与 key 一致、`hiddenFromPanel=true` 不进面板顺序）；`RemoveModule` 对称增加 `ns.UnregisterModule(key)`。
- 新增设置 `modules.profKnowledge.rememberProfessionExpanded`（默认 true=依最后状态，false=每次重载收缩）：`InitDB.lua:45`、`SyncExpanded`（`ProfKnowledge.lua:27-38`）、设置页 Toggle（`Settings.lua:99`），三语新增 `REMEMBER_EXPANDED`（173 键一致）。

**展开延迟**：与 Pin/详情不同，二级分组在 `PLAYER_ENTERING_WORLD` 才 `InitProfessions`（原始源 `MKPT.lua:27-31`、adeTrackList `ProfKnowledge.lua:295-301`），是原始设计，未改。

验证：44 Lua 语法通过；三语 173 键一致、122 引用全覆盖；注册/注销对称确认。

## 修正展开策略为创建时固化（v7-r002-b007，2026-12-04）

**用户澄清**：不要设置项开关；要在创建 API 中加开关，创建分组条目时固化属性。

- 撤销 b006 的设置项方案：删 `InitDB` 的 `rememberProfessionExpanded`、三语 `REMEMBER_EXPANDED`、设置页 Toggle（三语恢复 172 键）。
- `Core.RegisterModule` 契约新增 `expandedPersist?`（创建时固化）：`true`=依最后存档状态读写；`false/nil`=每次重载收缩、不读写存档。
- `ProfKnowledge` 创建二级专业 spec 时固化 `expandedPersist = false`（与原始 MKPT 一致：每次重载收缩）；`SyncExpanded` 按字段决定是否读存档；`onExpandChanged` 按字段决定是否写存档。调用方要改为「依最后状态」只需把该字段改为 `true`。

验证：44 Lua 语法通过；三语 172 键一致；设置项零残留；策略链 6 处引用完整。

## 分组行图标与展开图标对调（v7-r002-b008，2026-12-04）

分组行布局由 `<图标><展开/收缩><其他内容>` 改为 `<展开/收缩><图标><其他内容>`。

- `UI/Panel.lua:388` 分组行 expander 锚到行左缘；:402 icon 锚到 expander 右侧；:406 文本锚到 icon 右侧（二级的 leftText 同步）。
- `UI/Panel.lua:430` 条目行 AddEntryRow 恢复 icon 靠左——行池复用时分组行的锚点会污染条目行，必须显式复位。
- 进度条 bar 只在条目行显示（AddModuleRow 不操作），锚点无需改。

验证：44 Lua 语法通过；锚定链核对（388/402/406 分组，430/438 条目）。

## 2026-12-08 小地图图标选项统一

文案统一为「显示小地图图标 / Show Minimap Icon / 顯示小地圖圖示」，功能统一为勾选=显示。adeStatPlus 的 minimap.hide 存档键加 get/set 反转；adeMinimapPlus 补缺失开关并新增本地化键 LABEL_MINIMAP_ICON。版本 v7-r002-b009。

## 2026-12-08 滑动条值编辑框字号

Widgets/Range.lua 值编辑框由 NumberFont_Shadow_Small（12px ARIALN+阴影）改为 SetFont("Fonts\ARIALN.TTF", 10, "OUTLINE")，字号 12→10（用户选小两号）。SetFont 不支持阴影，改用 OUTLINE。主库 !adeUtilKit 与 6 个内嵌副本共 7 份同步。版本 v7-r002-b010。

## 移除「最近事件显示在世界地图」（v7-r002-b011）

用户要求移除该功能（已独立为 `adeMapExt_EventTracker`）。全量引用点删除：

- 删除 `UI/WorldMapOverlay.lua` 文件；TOC 去加载行。
- `Core.lua` 去 `ns.WorldMapOverlay.Refresh()/Init()` 两处调用。
- `UI/Settings.lua` 去 `modules.event.worldMapOverlay` 开关，SideBySide 退化为单个 showBar Toggle。
- `InitDB.lua` 去 `modules.event.worldMapOverlay` 默认值。
- `Modules/EventTracker.lua` 删除只服务该功能的 `GetUpcoming()` 与 `MAX_EVENTS`。
- 三语删 `OPT_WORLD_MAP` / `_TIP` / `_DESC` 共 9 条；规划文档目录清单去 `WorldMapOverlay.lua`。
- 全仓 grep `WorldMapOverlay|worldMapOverlay|OPT_WORLD_MAP|GetUpcoming` 零命中。
- 需验证：事件追踪主面板与专业知识点功能不受影响，设置页事件分组正常。
