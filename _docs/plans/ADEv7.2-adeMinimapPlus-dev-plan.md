# ADE v7.2 adeMinimapPlus 开发计划（v4 完整一比一复刻版）

> 制定：2026-12-03　状态：**b019 排除系统时钟等暴雪原生按钮已落地（v7-r002-b020），待进游戏复验**
> 客户端：12.1.7 / Interface 120107
> 铁律：一切基于真实代码与文档；禁止臆想 API；过程信息一律简体中文。

## 〇、v4 重构缘由（用户 2026-12-03 第二轮反馈）

v3 只做了按钮行外观，用户确认「外观初步达到预期」，但：
1. **EUI 的「微缩地图按钮分组」= 小地图图标收纳（飞出面板）**；「组内按钮大小」、额外按钮中的「组」都是收纳的一部分——v3 误删了飞出面板与三条杠触发按钮，必须完整恢复并一比一复刻。
2. **宝库/好友按钮在 EUI 中带 tooltip**，v3 没有——必须完整复刻（数据一比一，外观用暴雪原生）。
3. **v3 选项太弱**，没有把 EUI 功能完整移植——必须按 EUI 源码全量复刻后再调整。
4. **不要**：「中键单击打开微型菜单」功能；传送门按钮功能（待后续传送门类插件开放接口后再做）。
5. **新增三个隐藏开关**（同页底部）：隐藏插件收纳按钮（默认启用）、隐藏活动按钮（默认启用）、隐藏资料片按钮（默认启用隐藏）。
6. 文案对齐「小地图图标收纳」语义，不沿用 EUI 的泛化「按钮分组」措辞。

## 一、功能范围（v4，全部一比一）

### 1.1 小地图图标收纳（飞出面板）——用户最重视

严格复刻 EUI 10.0.7：
- **扫描/过滤**：`EUI_Minimap_Buttons.lua:184-210,268-284,317-366`（黑名单、POI 模式、solo 判定、宽度门槛）。
- **隐藏与意图跟踪**：`Buttons.lua:215-265`（`hooksecurefunc` Show/Hide、`_suppressVisTrack`、战斗中受保护帧排到脱战）。
- **飞出面板**：`EUI_Minimap_Flyout.lua:43-124`（装饰剥离/还原）、`:145-156`（收集排序）、`:160-187`（列表视图）、`:215-264`（关闭判定辅助）、`:266-413`（网格布局、父级快照、LibDBIcon 解锁、图标裁剪、ring）、`:421-450`（方向表）、`:454-566`（面板/开合）。
- **触发按钮（三条杠）**：`Flyout.lua:620-701`（`Map-Filter-Button` 三态 + 黑底，EUI 绿换 ADE 主题色），位置由按钮行游标决定（`Layout.lua:849-859,1163-1171`）。
- **tooltip 重定向**：`Buttons.lua:290-314`（`GameTooltip`/`LibDBIconTooltip` 按方向重锚）。
- **自由移动**：`Buttons.lua:35-157`（Shift 拖动、位置存档、防误触）。
- **战斗安全五要点**：战斗中跳过受保护帧 Hide、布局剔除 protected、`_suppressVisTrack`、面板开着时不归零、LibDBIcon `SetFixedFrameStrata/Level(false)`。

### 1.2 按钮行（左侧原生圆环按钮组）

- 6 个额外按钮 + 收纳触发按钮，atlas/尺寸/三态照 `EUI_Minimap_Layout.lua:107-291`、`Indicators.lua:58-124`。
- 外观照 `_ClassicRingButton`（`Layout.lua:618-667`）：`MiniMap-TrackingBorder` + `UI-Minimap-Background` + 高亮 + 圆形遮罩（暴雪 130937）。
- 8 种行位置（`Flyout.lua:580-593`）、arc 半径与起点（`Layout.lua:1084-1160`）、组内尺寸 `addonBtnSize`、悬停显影、自由移动。

### 1.3 Tooltip（数据一比一，外观暴雪原生）

- **宝库**：`Indicators.lua:129-330`（周常活动 3 行 × 3 token、状态色、排序、点击开 WeeklyRewardsFrame）。
- **好友**：`Tooltips.lua:27-135,186-634`（公会/战网/角色好友聚合、两列、私聊/邀请右键菜单、行数上限 `friendsMaxRows`、备注、自定义缩放）。
- **邮件**：`Layout.lua:196-225`（`GetLatestThreeSenders`）。
- **制造订单**：`Layout.lua:227-258`（`C_CraftingOrders.GetPersonalOrdersInfo`）。
- **日历**：`Tooltips.lua:666-879`（服务器时间、周重置、副本锁定）。
- 外观：GameTooltip 或自绘 Frame + 暴雪原生字体 + 1px 边，不引入 EUI 字体、不做淡入动画。

### 1.4 选项（完整对齐 EUI，一比一）

按 `EUI_Minimap_Options.lua:740-1137` 全量：
- 取消小地图图标收纳分组（多选 + 拖动排序）、组内按钮大小（14–40，默认 24）、Show as List。
- 显示额外按钮（多选 + 拖动排序：Great Vault / Friends Online / M+ Portals / Group Button）、悬停额外按钮。
- M+ Portals Scale（仅参数，功能不做）、Friends Tooltip Cap、Show Notes、Custom Tooltip Size。
- 按钮行位置（8 选）、Icon Spacing、Distance from Map、Grow Tooltip/Popup、Free Move Buttons、Button Backgrounds、Reset。
- 不移植：中键微型菜单。
- 底部新增：隐藏插件收纳按钮（默认启用）、隐藏活动按钮（默认启用）、隐藏资料片按钮（默认启用隐藏）。
- 滚动缩放（EUI 在 BLIZZARD ELEMENTS 分组，用户点名要）：`Options.lua:1267-1273`。

## 二、模块结构（v4）

```
Modules/
  Flyout\              ← 恢复完整收纳：State/Grow/Decorations/Scan/HideTrack/Panel/ToggleBtn/TooltipHook/Init
  ButtonRow\           ← RowModes/RingButton/Buttons/Hover/FreeMove/Init
  Tooltip\             ← Vault/Friends/Mail/Crafting/Calendar/SharedTooltip
  HideButtons.lua      ← 三个隐藏开关（活动/资料片/插件隔间）
  Zoom.lua             ← 滚动缩放
UI\MinimapIcon.lua     ← 设置入口（保留）
Core.lua / Settings.lua（单页 + 底部隐藏分组）
```

## 三、状态标识

图例：✅ 已移植　🔍 待验证　⏳ 未移植　🚫 已排除

| 功能 | 状态（v4） |
|---|---|
| 小地图图标收纳（飞出面板 + 三条杠按钮） | ⏳ 未移植（v4 重做） |
| 按钮行 6 按钮 + 8 位置 + 组内大小 + 悬停 + 自由移动 | 🔍 待验证（v3 已有，v4 对齐文案） |
| 宝库/好友/邮件/制造订单/日历 tooltip | ⏳ 未移植（v4 新做） |
| 完整选项（EUI 740-1137） | ⏳ 未移植（v4 重做） |
| 滚动缩放 | 🔍 待验证（v3 已有） |
| 三个隐藏开关 | ⏳ 未移植（v4 新做） |
| 中键微型菜单 | 🚫 已排除（用户不要） |
| M+ 传送门按钮 | 🚫 已排除（待后续插件接口） |
| 信息文字层 / 住宅 / 形状引擎 | 🚫 已排除 |

## 四、验证与交付

- 版本四件套：TOC v7-r002-b004、CHANGELOG、README、本计划。
- 语法 + 加载 + Lua 实跑；进游戏验证：收纳扫描/隐藏/飞出/拖排序/tooltip 重定向、按钮行、各 tooltip、隐藏开关、选项即时生效。
- 不打包（除非明确指令）。

## 五、v4 落地记录（2026-12-03）

- **恢复收纳**：新增 `Modules/Flyout/{State,Grow,Decorations,Scan,HideTrack,Panel,ToggleBtn,Init}.lua`，完整一比一复刻 EUI：扫描/黑名单/POI 排除/solo 判定、`hooksecurefunc` 意图跟踪与战斗安全、飞出面板网格/列表布局、装饰剥离、图标 `SetTexCoord(0.05,0.95,...)`、ring、三条杠触发按钮（`Map-Filter-Button`，ADE 色替代 EUI 绿）、tooltip 方向重定向。
- **按钮行**：`interactableBtnSize` 控制行按钮尺寸、`addonBtnSize` 控制收纳网格尺寸（两者区分，照 EUI）。
- **Tooltip**：新增 `Modules/Tooltip/{SharedTooltip,Vault,Friends,MailCraft}.lua`，数据一比一（周常 token/颜色、好友聚合/行数上限、邮件发件人、制造订单），外观用暴雪原生字体 + 1px 边，不引入 EUI 字体/皮肤。
- **隐藏开关**：`Modules/HideButtons.lua` 合并活动按钮（掐事件+回调）、资料片按钮、插件隔间三个隐藏，默认全启用；`hideActivityButton/hideExpansionButton/hideCompartmentButton` 存档。
- **设置页**：单页完整选项（收纳/按钮行/提示框/隐藏与清理），文案对齐「小地图图标收纳」语义；中键微型菜单与传送门按钮明确不做。
- **验证**：51 个 Lua 语法通过；TOC 引用零缺失；48 文件加载零失败；实跑 `modules=9, flyout=true, hideAct=true, hideExp=true, lang=小地图图标收纳`。

## 六、b005 运行时 bug 根因与修复（2026-12-03，用户实测反馈）

| # | 症状 | 根因（真实代码） | 修复 |
|---|---|---|---|
| 1 | `SharedTooltip.lua:33 attempt to call a nil value`，宝库/好友 tooltip 不显示 | 12.x 普通 `CreateFrame("Frame")` 无 `SetBackdrop` 方法；EUI 用 `MakeTooltipLook` 自建边框，我误用了 `SetBackdrop` | `T.CreateFrame` 改 WHITE8X8 + 四条 1px 边；同清 Panel/ToggleBtn 的 `SetBackdrop`（同类全量） |
| 2 | 所有选项需重载才生效 | `adeUtilKit/SettingsUI/Path.lua:29-36` 的 `S.Apply` 写死 `ns.Clock`（adeTimePanel 残留），本插件无 `ns.Clock` → 早退，从不调 `ApplyAll` | `S.Apply` 改调 `ns.ApplyAll()` |
| 3 | 三条杠收纳按钮不显示 | `CreateFlyoutToggle` 创建后无尺寸（EUI 在 Layout:849 才 SetSize），CreateFrame 默认 100×28 或不可见 | 创建处即 `SetSize(interactableBtnSize)` + `SetFrameLevel` + 临时锚点（照 Flyout.lua:632-635） |
| 4 | 按钮行按钮不贴边 / 高亮错位 | `RingButton` 用 `interactableBtnSize=21` 作环按钮尺寸，但 EUI `_ClassicRingButton:620` 固定 31×31；disc/icon/mask 的 `TOPLEFT+16.6,-16.2` 偏移是为 31 设计的 | RingButton 固定 31×31；弧长推进也用 31 |
| 5 | 隐藏资料片按钮失效（重载也失效） | 暴雪 `RefreshButton`/加载屏后重新 Show 资料片按钮，裸 `Hide()` 被撤销；EUI 用 `RefreshButton(true)` + hook `Show/SetParent/SetPoint/SetScale` 重断言（Layout.lua:1600-1603） | HideExpansionLandingPage 加 `RefreshButton(true)` + 四 hook 重断言 + `HookScript("OnShow")` 兜底 |
| 6 | 仅工匠/邮件 tooltip 显示 | 它们走 `GameTooltip`（无 CreateFrame），宝库/好友走报错的 `T.CreateFrame` | 随 #1 修复 |

**验证**：51 Lua 语法通过；严格桩（不提供 SetBackdrop）加载 48 文件零失败；好友 tooltip 创建 `ok=true`；`S.Apply` 存在。

## 七、b006 资料片按钮隐藏机制实证（2026-12-03，用户提问触发）

用户问：资料片按钮是否与活动按钮同机制，能否复用同一套彻底隐藏法？结论：**同源但掐断目标不同**，已按原生源码实证改造。

### 原生源码对比（只读镜像，真实行号）

| 按钮 | 源文件 | 复活路径 |
|---|---|---|
| 活动按钮 `ExternalEventURLButton` | `z-ref_wow-dev-git/wow-ui-source/Interface/AddOns/Blizzard_Minimap/Shared/ExternalEventURLMinimapButton.lua:41-52,114-125` | `OnLoad` 注册 `EXTERNAL_EVENT_URL_CHANGED` + `EventRegistry:RegisterCallback("Minimap.OnScaleUpdated", self.UpdateTransform, self)`；`Refresh()` 无条件 `SetShown(canShow and hasURL)` |
| 资料片按钮 `ExpansionLandingPageMinimapButton` | `.../Blizzard_Minimap/Mainline/Minimap.lua:960-986,1005-1031,1047-1063` | `OnLoad` 注册 `EventRegistry:RegisterCallback("ExpansionLandingPage.OverlayChanged", self.OnOverlayChanged, self)`；Garrison 模式另注册 12 个 `GarrisonLandingPageEvents` 帧事件；`OnOverlayChanged → RefreshButton(force) → SetBestLandingPageMode() → Hide()/Show()` |

两者共同点：事件/回调驱动「无条件重设显隐」，所以裸 `Hide()` 会被撤销；思路可复用（掐断事件+回调+刷新入口）。差异：活动按钮掐 `UpdateTransform`/`Refresh`；资料片按钮要掐 `OverlayChanged` 回调 + `RefreshButton`/`OnOverlayChanged`/`HandleGarrisonEvent`。

### 实施（Modules/HideButtons.lua）

- `UnregisterAllEvents()`（Garrison 帧事件）
- `EventRegistry:UnregisterCallback("ExpansionLandingPage.OverlayChanged", btn)`（依据：项目内 LibWorldMapTabs 等真实用法）
- 覆盖 `btn.RefreshButton / OnOverlayChanged / HandleGarrisonEvent = function() end`
- `HookScript("OnShow")` 兜底 + 迟到加载 1s×10 重试
- 活动按钮同步补 `btn.Refresh = function() end`（同源完备）

验证：51 Lua 语法通过。待进游戏复验资料片按钮是否彻底消失。

## 八、b007 运行时 bug 根因与修复（2026-12-03，用户实测第二轮）

| # | 症状 | 根因 | 修复 |
|---|---|---|---|
| 1 | `Vault.lua:92 bad argument #1 to 'max' (number expected, got nil)`、宝库无 tooltip | `colW = {0,0,0,0}` 索引 1–4，但代码用 `colW[0]` → `math.max(nil, ...)` | 按用户要求改暴雪原生 `GameTooltip`，整个自绘列宽算法删除，根因消失 |
| 2 | 好友 tooltip 显示自绘框架但无内容 | 自绘行池的锚点/尺寸在 `tt:SetSize` 之前计算，行未正确落位 | 同上，改 `GameTooltip:AddLine/AddDoubleLine`，数据一比一保留 |
| 3 | 三条杠外观与其他按钮不匹配 | toggle 用 EUI `Map-Filter-Button`+黑底+绿着色（`ToggleBtn.lua`），其他用原生圆环 | toggle 改原生圆环（`MiniMap-TrackingBorder`+`UI-Minimap-Background`+遮罩），仅图标保留三条杠 `Map-Filter-Button` |
| 4 | 三条杠在按钮行末尾 | `OrderedButtons` 把 flyoutToggle 放最后 | 移到首位（照 EUI Layout.lua:1163-1171，toggle 先占第一槽） |
| 5 | tooltip 格式不符合预期 | 自绘框架与 EUI 视觉不一致 | Vault/Friends/MailCraft 全改 `GameTooltip`；删 SharedTooltip 的 `T.CreateFrame` 死代码 |

**验证**：51 Lua 语法通过；严格桩加载 48 文件零失败；触发宝库/好友 tooltip `ok=true`；按钮行首槽 `_flyoutToggle`。

## 九、b008 按钮组重构（用户确认的需求，2026-12-03）

用户逐条确认后的需求（本轮先梳理确认，再实施）：

### 术语与选项
- 「飞出收纳网格」统一改称 **按钮收纳盒**；「组内按钮大小」→「被收纳按钮的大小」（仍对应 `addonBtnSize`）。
- 设置分组「按钮行」→「按钮组」；锚点按钮固定为三条杠收纳按钮（b007 已实现），其余为额外按钮。
- 「按钮组位置」拆成两个下拉：**定位**（右上/右下/左下/左上 → 45°/315°/225°/135°）与 **增长方向**（顺时针/逆时针）。
  - 映射（用户确认符合直觉）：右上 顺时针=`trDown`/逆时针=`trLeft`；右下 顺时针=`brLeft`/逆时针=`brUp`；左下 顺时针=`blUp`/逆时针=`blRight`；左上 顺时针=`tlDown`/逆时针=`tlRight`。
- 删除「离地图距离」（`btnRowDistance` 从 defaults 与存档一次性清除），半径固定原生贴边。

### 自由移动
- 删除 EUI 式「每个按钮可拖到屏幕任意位置」；改为 **按钮组自由移动**：启用后拖锚点按钮，整组沿圆周滑动（只改起始角度，半径固定贴边），组内其他按钮不可单独拖动。

### 资料片按钮兼容
- Plumber 加载且 `PlumberLandingPageMinimapButton` 存在可见时，「隐藏资料片按钮」选项**禁用但保留勾选值**，且不执行隐藏。检测顺序：先 `C_AddOns.IsAddOnLoaded("Plumber")`，再查替换按钮可见（Plumber 1.9.6d，TOC 加载名 `Plumber`，`Modules/ExpansionLandingPage/MinimapButton.lua`）。
- 资料片按钮（或 Plumber 替换按钮）显示时，「定位」的 **左下** 禁止选择；若设置已是左下，保留设置值但渲染时把按钮组起点挪开避开资料片空间。

### 版本
- b008（v7-r002-b008）。

### b008 落地记录

- InitDB：新增 `btnGroupAnchor(BL)` / `btnGroupGrowDir(cw)` / `groupAngleOffset(0)` / `groupFreeMove(false)`；删 `btnRowDistance/freeMoveBtns/btnPositions/btnRowPosition` 并加一次性迁移清除。
- RowModes：4 定位（TR/BR/BL/TL → 45/315/225/135°）× 2 方向（cw/ccw）映射到 EUI 8 模式；半径固定原生贴边；资料片显示且 BL 时保留设置、渲染起点 +30° 避让。
- FreeMove：改为只拖锚点按钮（三条杠），按鼠标相对地图中心的角度差累加 `groupAngleOffset`，整组沿圆周滑动；其他按钮不再单独可拖。
- HideButtons：新增 `IsPlumberActive()`（先 `C_AddOns.IsAddOnLoaded("Plumber")`，再查 `PlumberLandingPageMinimapButton` 可见）与 `IsFolioVisible()`；Plumber 接管时隐藏资料片按钮不执行。
- Settings：术语「按钮组」「被收纳按钮的大小」；定位/增长方向两下拉；左下项在资料片显示时禁用（Dropdown 副本加 `itemDisabled` 支持，未改顶层库）；隐藏资料片按钮在 Plumber 时禁用但保留值；删离地图距离。
- 验证：51 Lua 语法通过；48 文件严格桩加载零失败；旧键清除确认；4×2 映射实跑正确。

### b009 避让失效根因与修正

用户反馈：Plumber 已加载运行，但按钮组仍等距连贯、未给资料片按钮让位。

根因（两处）：
1. b008 的避让只在 `anchor == "BL"` 时整组平移 30°；若用户定位非 BL（或资料片按钮不在 225°），完全不生效。
2. 用户要的是「资料片按钮插入按钮组，组内按钮跳过它的槽位」——不是整组平移，而是**插入式跳过**。

Plumber 按钮实证：`_temp/_Mili's_UI_Package/Plumber/Modules/ExpansionLandingPage/MinimapButton.xml:4` 全局名 `PlumberLandingPageMinimapButton`（父 UIParent，不在 Minimap:GetChildren()，所以不会被收纳扫描收集）；默认 `minimapPos = 225`（MinimapButton.lua:1256）；用 `GetPoint("CENTER", Minimap, "CENTER", x, y)` 定位（:275-282）。

修正（RowModes.lua）：
- 新增 `FolioAngle()`：从资料片按钮（Plumber 或原生）的 `GetPoint(1)` 的 CENTER 偏移用 `atan2(y,x)` 反算角度，通用。
- `PlaceRow` 改为：遍历按钮时，若下一个槽位角度与资料片按钮角度差 < 一个槽位步长，就把该槽位后移一步（跳过），后续按钮接着排；对所有定位/方向生效。
- 删除 b008 的 `anchor=="BL" → +30°` 整组平移。

验证：语法 51 通过；严格桩加载零失败；4×2 映射不变；模拟 Plumber 加载 + 按钮可见时 `IsPlumberActive/IsFolioVisible/BR.IsFolioVisible` 全 true。

### b010 跳位落到资料片按钮上的根因与修正

用户反馈：b009 的避让会「跳到资料片按钮上」。根因两处：

1. **取错按钮**：Plumber 默认通过 LibDBIcon 显示资料片按钮——dataObjectName=`PlumberLandingButton`（MinimapButton.lua:1161），全局名 `LibDBIcon10_PlumberLandingButton`（LibDBIcon-1.0.lua:252 的 `"LibDBIcon10_"..name`）；XML 按钮 `PlumberLandingPageMinimapButton` 此时是隐藏的。b009 的 `FolioAngle()` 只读 XML 按钮 → 读到隐藏帧或错误角度 → 避让失效/方向错。
2. **跳过距离不足**：b009 的跳过判定阈值是一个槽位 `stepDeg≈22°`（31px/半径），但资料片按钮与组内按钮各半宽约 16px，两者中心相距一个槽位仍会重叠。

修正：
- `HideButtons.GetPlumberButton()`：Plumber 加载时优先返回可见的 LibDBIcon 按钮，其次 XML 按钮；`IsPlumberActive` 改用它。
- `RowModes.FolioAngle()`：改用 `GetPlumberButton()` 取真正显示的按钮。
- `PlaceRow` 跳过距离改为 `clearDeg = max(stepDeg*2, 36/radius 弧度)`，并用 `while` 循环沿增长方向跳过直到离开资料片占位扇区（guard 8 防死循环）。

验证：语法 51 通过；Plumber 模拟下 `GetPlumberButton()` 返回 `LibDBIcon10_PlumberLandingButton`（优先 LibDBIcon），检测链全 true。

### b011 避让空位过大根因与修正

用户反馈：b010 的避让空位又太大。根因是**判定与步长不匹配（重复计数）**：

- b010 判定阈值 `clearDeg = max(stepDeg*2, 36/radius)` ≈ 2 个槽位，但 while 循环每次只跳 `stepDeg`；
- 于是要跳 2 次才离开判定区，再正常前进 1 次 → 实际空出约 3 个槽位。

修正（RowModes.lua）：资料片按钮只占一个槽位，`clearDeg = stepDeg * 0.9`（略小于一槽，避免边界抖动反复触发），命中后**只跳一次** `stepDeg`。这样资料片按钮位置正好留一个槽位，其后的按钮接着排，空位不再放大。

验证：语法 51 通过；加载零失败；LibDBIcon 按钮优先仍正确。

### b012 避让完全失效的真正根因（b008-b011 连续失败）

用户反馈：连续多轮调跳位距离都无效，"又回到原来的情况，按钮起始位置盖住资料片按钮"。

**真正的根因不是距离参数，而是避让检测返回 nil**：
- `FolioAngle()` 此前用 `btn:GetPoint(1)` 且要求 `p=="CENTER" and rp=="CENTER"`；
- Plumber 经 LibDBIcon 显示的按钮锚点形式不符合该条件 → 返回 nil；
- 于是 `BR.IsFolioVisible()==true` 但 `folioDeg==nil`，`if folioDeg and ...` 整段跳过 → **完全没有避让**。
- 这就是 b008-b011 反复调 `clearDeg`/步长始终无效的原因。

**修复**：
1. `FolioAngle()` 改用 `btn:GetCenter()` 相对 `Minimap:GetCenter()` 的屏幕坐标差 `atan2` 计算角度，与锚点形式无关；GetPoint 仅作兜底。新增 `FolioButton()` 统一取可见按钮。
2. 跳位算法改为**确定性虚拟槽位索引**：先算资料片按钮落在第几槽（相对起点、按 arcDir 的整数索引），放置时跳过该索引；判定/步长一致，空位恰好一槽，消除 b010 的 double-counting。
3. 数值模拟验证：资料片在起点/第1槽/第2槽时分别跳过对应槽；不在组路径上或不可见时不跳。

**验证**：51 Lua 语法通过；加载零失败；LibDBIcon 按钮优先正确；槽位算法数值模拟通过。

### b013 避让几何算法重写（用户两张对比截图定位）

用户提供避让前/后两张截图 + 明确信息：按钮组顺时针增长，顺序 三杠→宝库→好友→追踪→日历→邮件→工匠；资料片按钮是 Plumber 蓝色圆；避让前好友左上压资料片，刚触发避让后好友右下压资料片——即好友沿圆周穿过资料片。

**根因**：b012 用「吸附到整数槽位再跳过」。资料片角度落在两个槽位之间时（如槽位 225/207.9，资料片在 208.5~216），跳过一个槽位后好友仍落在资料片重叠区；且资料片按钮 42px 比组按钮 31px 宽，重叠阈值应按两者半宽之和（36.5px→20.1°）算，而非一个槽位（17.1°）。

**修正**：锚点固定起点；其余按钮逐个沿增长方向放置，若与资料片角度差 < clearDeg（20.1°），把该按钮推到 `folioDeg + arcDir*clearDeg`（占位边界外），后续按钮基于该实际位置继续 stepDeg 累积。

**数值模拟**（5 种资料片角度含槽位之间）：所有场景按钮与资料片最小间距恰好 20.1°（=不重叠阈值），锚点 225 不动。

**验证**：语法 51 通过；加载零失败。

### b014 取消隐藏资料片按钮后不显示——根因与修复

用户反馈：未加载 Plumber，取消「隐藏资料片按钮」后按钮未显示，重载也一样。

根因（两处，均为不可逆操作）：
1. `HideExpansionLandingPage()` 一旦执行就 `UnregisterAllEvents()` + 把 `RefreshButton/OnOverlayChanged/HandleGarrisonEvent` 永久覆盖为 `function() end`；`mod.Apply()` 只在开关为真时处理，取消隐藏后不执行任何恢复 → 原生显示入口已被毁掉。
2. `mod.Init()` 无条件 `TryHideFolio()`，即使设置是「不隐藏」也会走一次隐藏流程。

修复：
- 新增 `folioOrig` 保存三个原生入口函数；新增 `RestoreExpansionLandingPage()`：恢复入口 + 调原生 `btn:RefreshButton(true)` 重显（Minimap.lua:1005-1031 forceUpdateIcon=true 会走 Show）。
- `mod.Apply()` 加 else 分支调用恢复；`TryHideFolio()` 与 Init 均按 `hideExpansionButton` 开关判定。
- `OnShow` 兜底 hook 保留但按当前开关判定，取消隐藏后不再压制。

验证：干净桩模拟「先隐藏→取消隐藏」：隐藏后 shown=false，取消后 shown=true 且 refreshCalls=1；语法 51 通过；加载零失败。

## 十、b015 删减与 Collector 重命名（2026-12-03，用户确认）

用户确认范围：Collector 命名；`extraFlyoutScale` 一并删除；额外按钮创建做成 API（插件内复用、外挂子插件、第三方插件）。

### 实施
- **删除四按钮**：追踪/日历/邮件/制造订单的创建、点击、tooltip 挂载全删；删 `Modules/Tooltip/MailCraft.lua` 与 `SharedTooltip.lua`；删 `extraFlyoutScale`、`extraBtnOrder` 中的 `portals`；清 TOC 引用与本地化死文案（三语键一致性确认）。
- **Flyout → Collector**：目录 `Modules/Flyout` → `Modules/Collector`；命名空间 `ns.Flyout` → `ns.Collector`；模块 key `ns.Modules.Collector`；全部内部 `flyout*` 标识符 → `collector*`；存档键 `flyoutAsList/flyoutGrowDir/flyoutEnabled` → `collectorAsList/collectorGrowDir/collectorEnabled` 并在 InitDB 加迁移（先备份旧键→合并默认→覆盖新键）。EUI 参考源注释里的 `Flyout.lua` 保留（真实文件名）。
- **额外按钮 API**：新增 `Modules/ButtonRow/ExtraButtonAPI.lua`：`ns.RegisterExtraButton(spec)` / `ns.UnregisterExtraButton(key)`，spec 含 key/atlas/over/down/onClick/tooltip/order/addon；按 order 稳定排序；第三方入口 `_G.ADEMinimapPlusAPI`。内置宝库/好友改走同一 API（order 10/20），tooltip 由 `spec.tooltip` 回调提供（Vault/Friends 导出 `mod.Show`）。
- 加载顺序：ExtraButtonAPI 在 Buttons 之前（TOC 已调整）。

### 验证
- 50 Lua 语法通过；TOC 引用零缺失；严格桩加载零失败。
- API 实跑：内置 2 spec（greatVault, friendsOnline），第三方注册后 3 spec；按钮组 4 个（三杠锚点 + 3 额外），首槽 `_collectorToggle`。
- 三语本地化键 32 个完全一致（含 `SECTION_FRIENDS`）。

## 十一、b016 模块结构重构（2026-12-03，用户要求）

用户要求：模块按「收纳」与「按钮组（自建按钮 + 外部扩展的额外按钮）」区分；tooltip 先做成模板，内容由自建按钮提供。

### 新结构
```
Modules/
  Collector/                  收纳（8 文件，不变）
  Tooltip/Template.lua        tooltip 模板（Begin/Title/Line/DoubleLine/Finish/Hide/Side）
  ButtonGroup/
    RowModes.lua              定位/方向/资料片避让（原 ButtonRow/RowModes）
    RingButton.lua            圆环按钮工厂
    ExtraButtonAPI.lua        外部扩展注册 API
    Buttons.lua               装配（消费 spec，不再硬编码内置按钮）
    Hover.lua / FreeMove.lua / Zoom.lua / Init.lua
    Builtin/
      Vault.lua               自建按钮：注册 spec + 提供 tooltip 内容
      Friends.lua             自建按钮：注册 spec + 提供 tooltip 内容
  HideButtons.lua             隐藏开关（跨两类，保持顶层）
```
- 命名空间 `ns.ButtonRow` → `ns.ButtonGroup`；模块 key `ns.Modules.ButtonGroup`（Init.lua 统一，Buttons.lua 不再重复注册）。
- 自建宝库/好友从 Tooltip 模块迁到 ButtonGroup/Builtin，自己调 `ns.RegisterExtraButton` 注册，tooltip 由 spec.tooltip 回调提供内容、由 Tooltip.Template 负责外观。
- TOC 加载顺序：Template → Collector → RowModes/RingButton/API → Builtin → Buttons → Hover/FreeMove/Zoom/Init。
- Locales 键完全匹配（无未定义/未引用）。

### 验证
- 51 Lua 语法通过；TOC 零缺失；旧引用零残留。
- 严格桩加载零失败；API 实跑：内置 2 spec（自建按钮注册），第三方注册后 3 spec，按钮组 4 个首槽 `_collectorToggle`。
- Tooltip 模板实跑：Vault/Friends 的 tooltip 回调均 `ok=true`。

## 原 README 归档（adeMinimapPlus）

> 插件目录 README 已精简；本节保留原文完整信息。

# adeMinimapPlus

ADE v7.2 微缩地图增强插件。**v4 完整一比一复刻** EUI「微缩地图与便捷功能按钮」分组；功能与外观严格对齐，设置界面用 ADE v7.2 风格。

- 版本：`v7-r002-b017`
- 客户端：12.1.7 / Interface 120107
- 存档：`ADEDB_MINIMAPPLUS.settings.*`
- 入口：小地图图标（左键）或 `/amp`、`/ademinimapplus`

## 功能

- **小地图图标收纳**（核心，`Modules/Collector`）：扫描第三方按钮 → 过滤 → 隐藏并跟踪意图 → 收纳盒网格/列表 → 四向开合 → 三条杠触发按钮 → tooltip 重定向。战斗安全完整照搬。
- **按钮组**：三杠锚点 + 额外按钮（内置宝库/好友）；4 定位 × 2 方向、组内/`被收纳按钮`尺寸区分、间距、悬停显影、整组沿圆周自由移动、资料片按钮插入式避让（兼容 Plumber）。
- **额外按钮 API**：`ns.RegisterExtraButton(spec)` 或 `_G.ADEMinimapPlusAPI.RegisterExtraButton(spec)`；自建宝库/好友（ButtonGroup/Builtin）也走同一 API，支持插件内复用、外挂子插件与第三方插件扩展。
- **Tooltip 模板**：`Modules/Tooltip/Template.lua` 只负责暴雪原生 GameTooltip 的锚点/行渲染；内容由自建按钮各自提供（大宝库周常 token、好友在线聚合）。
- **隐藏开关**：隐藏插件收纳按钮、隐藏活动按钮、隐藏资料片按钮（Plumber 加载时禁用但保留设置；取消隐藏时恢复原生刷新入口）——默认全启用。
- **滚动缩放**。

## 明确不做

中键微型菜单（用户不要）、M+ 传送门按钮（待传送门插件开放接口）、信息文字层、住宅覆盖层、形状/边框引擎。

## 文档

- 开发计划：`_docs/plans/ADEv7.2-adeMinimapPlus-dev-plan.md`（功能状态标识、真实行号、落地记录）
- 12.x API：`_docs/api/api-changes-overview-12.x.md`（已收录 12.1.7）

<!-- README-ARCHIVE -->


## 完整变更记录（原 CHANGELOG 合并归档）

> 本节由插件目录 `CHANGELOG.md` 合并而来（adeMinimapPlus）；插件目录不再保留 CHANGELOG。

## v7-r002-b018 - 2026-12-04

**小地图图标 tooltip 固定显示：无自定义信息时显示 TOC 本地化插件名；adeUtilKit/MinimapButton 碎片及三份插件副本同步。**

## v7-r002-b017 - 2026-12-03

**清理过期代码与冗余库：删除「中键打开微型菜单」存档键与传送门说明；三插件共删 7 个未被 embeds 加载的孤儿库文件，清理 SideBySide 中对应死条目。**

## v7-r002-b016 - 2026-12-03

**重构文件结构：模块按「收纳 Collector」与「按钮组 ButtonGroup（自建按钮 + 外部扩展）」区分；tooltip 做成通用模板（Modules/Tooltip/Template），内容由自建按钮（ButtonGroup/Builtin/Vault、Friends）提供并各自注册 spec。**

## v7-r002-b015 - 2026-12-03

**删除追踪/日历/邮件/制造订单四按钮及其 tooltip；Flyout 全面重命名为 Collector（目录/命名空间/模块/函数名/存档键迁移）；新增额外按钮注册 API（ns.RegisterExtraButton / _G.ADEMinimapPlusAPI），宝库好友改走同一 API 并支持第三方与子插件扩展；清理死文案。**

## v7-r002-b014 - 2026-12-03

**修复取消「隐藏资料片按钮」后按钮不显示：隐藏时保存原生刷新入口，取消时恢复并调用 RefreshButton(true) 重显；Init/迟到重试改为按开关判定，不再无条件隐藏。**

## v7-r002-b013 - 2026-12-03

**避让算法重写：资料片角度落在槽位之间时，整数槽位跳过仍会压住；改为判定重叠则把按钮推到资料片占位边界外（按 42px+31px 半宽算），后续基于实际位置累积；锚点按钮固定不动。数值模拟确认最小间距恰好等于不重叠阈值。**

## v7-r002-b012 - 2026-12-03

**根因修复：避让检测此前用 GetPoint 锚点形式，Plumber/LibDBIcon 按钮不符时返回 nil 导致完全不避让；改用 GetCenter 相对地图中心算角度。跳位改为确定性「虚拟槽位索引跳过」，数值模拟确认空位恰好一槽。**

## v7-r002-b011 - 2026-12-03

**修正资料片按钮避让空位过大：判定阈值从 2 槽位改为略小于 1 槽位，且只跳一次（资料片只占一个槽位），不再空出 3 槽。**

## v7-r002-b010 - 2026-12-03

**修复资料片按钮避让：Plumber 默认用 LibDBIcon（LibDBIcon10_PlumberLandingButton），改为优先取真正显示的按钮；跳过距离扩到两槽位并循环避让，不再跳到资料片按钮上。**

## v7-r002-b009 - 2026-12-03

**资料片按钮避让改为「插入式跳过槽位」：按按钮实际 GetPoint 角度反算，组内按钮遇到资料片按钮角度时跳过一槽，不再只做整组平移 30°。**

## v7-r002-b008 - 2026-12-03

**按钮行改按钮组：自由移动改为整组沿圆周滑动（拖三条杠锚点）；定位拆为 4 点×2 方向；资料片显示时左下禁选且自动避让；Plumber 加载时隐藏资料片按钮禁用但不执行；删除离地图距离并清除旧存档键；术语对齐「按钮收纳盒/被收纳按钮的大小」。**

## v7-r002-b007 - 2026-12-03

**宝库/好友 tooltip 改用暴雪原生 GameTooltip（修复 colW[0] 报错与好友无内容）；三条杠按钮改原生圆环外观并作为按钮行起点；清理自绘 tooltip 死代码。**

## v7-r002-b006 - 2026-12-03

**资料片按钮改用与活动按钮同源的彻底隐藏法（原生源码实证）：UnregisterAllEvents + 掐断 ExpansionLandingPage.OverlayChanged 回调 + 覆盖 RefreshButton/OnOverlayChanged/HandleGarrisonEvent + OnShow 兜底 + 迟到加载重试。**

## v7-r002-b005 - 2026-12-03

**修复 12.x SetBackdrop 报错导致 tooltip 不显示；修复选项不能即时生效（S.Apply 误用其他插件 ns.Clock）；修复三条杠按钮尺寸、按钮行贴边与高亮错位；修复资料片按钮隐藏（RefreshButton + hook 重断言）。**

## v7-r002-b004 - 2026-12-03

**v4 完整一比一复刻：恢复小地图图标收纳（飞出面板+三条杠按钮）、宝库/好友/邮件/制造订单 tooltip（数据一比一、外观暴雪原生）、完整选项；新增三个隐藏开关（隔间/活动按钮/资料片按钮，默认全启用）；移除中键微型菜单与传送门按钮。**

## v7-r002-b003 - 2026-12-03

**v3 重构：只保留按钮行、插件隔间、滚动缩放与 12.1.7 活动/资料片按钮隐藏；移除全部信息文字与 tooltip；升级 Interface 120107；选项严格对齐 EUI 截图。**

## v7-r002-b002 - 2026-12-03

**修正收纳触发按钮为暴雪样式（罗盘环定位 + 原生圆环，非 EUI 绿黑底）；补设置入口（小地图图标 + /amp 命令）；开发计划加功能状态标识。**

## v7-r002-b001 - 2026-12-03

**首版：按钮收纳、信息文字、额外按钮、视图功能落地；EUI 暴雪样式功能与外观一比一复刻，设置窗用 ADE v7.2 风格。**

<!-- CHANGELOG-ARCHIVE -->

## 十二、b018 收纳精简与优化（A+B，2026-12-03）

基于 5 个参考插件（BetterMinimapButtons / KiwiMBC / MBBe / MinimapButtonButton / MinimapButtonDrawer）机制对比分析，用户确认 A+B 同步落地。

### A 精简
- **A1 死代码**：删 `collectorSavedParents`（State 初始化 + Panel 写入，全仓无读取）。
- **A2 装饰简化**：删 ring 圆环装饰与子帧 strata 递归；`boxes` 恒 false 分支简化为固定 margin 8。**保留** `collectorAsList` 列表模式的 name 功能（有效设置项）。
- **A3 轮询降频**：面板关闭从每帧 `OnUpdate` 改为 `C_Timer.NewTicker(0.1)`，OnHide 时 Cancel。
- **A4 方向表合并**：Grow.lua 的 edge/center 两表合为一张 DIRS 参数表。

### B 补强
- **B1 扫描源**：`Scan.lua:43-45` 补齐 MinimapBackdrop / MinimapCluster / Cluster.MinimapContainer，并加 seen 去重。
- **B2 图标创建回调**：`Init.lua` 用 `LibStub("LibDBIcon-1.0"):RegisterCallback(poll, "LibDBIcon_IconCreated", fn)`——核实参考插件用库自身回调而非 EventRegistry（KiwiMBC.lua:918 / MinimapButtonDrawer Core.lua:1165-1168）。
- **B3 Release 还原**：借鉴 MinimapButtonDrawer Capture/Release 对称设计；`Decorations.lua` 新增 `CaptureButtonPlacement`/`ReleaseButton`/`ReleaseAllButtons`，捕获父级/锚点/strata/level/scale/拖拽/alpha，禁用收纳时还原。alpha 特殊处理：`HideMinimapChild` 先置 0，捕获时用 `_addonVisible` 推导真实 alpha，避免还原后不可见。

### 验证
48 Lua 语法通过；严格桩加载零失败；针对性验证：Grow 新表值、Capture/Release 对称、扫描函数存在、死代码清零。

## 十三、b019 排除系统时钟等暴雪原生按钮（2026-12-04）

用户截图反馈：`TimeManagerClockButton`（显示 18:09 的系统时钟）被收进收纳盒，此功能不需要。

### 依据与处理
- 当前 `Scan.lua` 黑名单只有 6 项，无 `TimeManagerClockButton`；该帧是 Button、宽度达标、名字不以数字结尾，故被收录。
- 三款参考插件均排除它：BetterMinimapButtons:12、MinimapButtonDrawer Core.lua:134、KiwiMBC:83。
- 按「挖掘同类」要求，`Scan.lua:6-25` 把暴雪原生小地图帧名单补全为 40 项（地图容器/缩放/方向、时钟/日历/追踪/邮件/队列/世界地图、难度/资料片/活动），参考上述三插件共识；不含参考插件自身按钮。
- `AdeMinimapButton_TimePanel`（adeTimePanel 的小地图按钮）**保留收录**——用户只明确要排除系统时钟，未要求排除自己插件的按钮。

### 验证
48 Lua 语法通过；严格桩加载零失败；黑名单覆盖核对：9 个抽样帧中 8 个原生帧已排除、`AdeMinimapButton_TimePanel` 保留。

### 进游戏复验
`/reload` 后确认系统时钟显示在原位、不在收纳盒内；其余第三方按钮收纳不受影响。

## 兜底清理（v7-r002-b020，2026-12-04）

**清除 L.KEY or 中文兜底与 ns.L or {} 静默兜底，缺失文案直接暴露；三语键已核对 100% 覆盖。**

- 清除前核对三语键齐全，清除后 100% `L.KEY` 引用有定义。
- 138 个 Lua 语法通过；adeMinimapPlus 严格桩加载零失败。
