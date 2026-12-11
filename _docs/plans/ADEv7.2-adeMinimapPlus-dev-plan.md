# ADE v7.2 adeMinimapPlus 开发计划（v4 完整一比一复刻版）

> 制定：2026-12-03　状态：**b057 ticker 扫描兜底（v7-r002-b057），待进游戏复验**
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

## b022 收纳盒分组与每行按钮数（v7-r002-b022，2026-12-08）

**用户要求**：① 设置新增分组「小地图图标收纳盒」，放在「按钮组」与「提示框」之间；②「弹出方向」文案改「收纳弹出方向」并移入新分组；③ 收纳盒结构由固定每行 4 个改为可调 n（4~16），默认 6。

**改动（基于真实代码）**：
- `Settings.lua`：新增 `S.Subheading(L.SECTION_COLLECTOR_BOX)`，位置在 `SECTION_BUTTONS` 之后、`SECTION_TOOLTIP` 之前；`collectorGrowDir` 下拉从按钮组移入新分组；新增 `collectorCols` 滑动条（min=4/max=16/step=1）。原与弹出方向同排的 `groupFreeMove` 仍留在按钮组，改为独占一行。
- `Locales/{enUS,zhCN,zhTW}.lua`：`GROW_DIR` 分别改为 Collector Popup Direction / 收纳弹出方向 / 收納彈出方向；新增 `SECTION_COLLECTOR_BOX`、`COLLECTOR_COLS` 三语键（小地图图标收纳盒 / 每行按钮数 等）。
- `InitDB.lua`：新增 `collectorCols = 6`（旧档经 MergeDefaults 补齐、免迁移）。
- `Modules/Collector/{Decorations,Panel}.lua`：`COLLECTOR_COLS` 回退常量 4→6；`Panel.lua` 的 `cols` 改为读 `s.collectorCols` 并 clamp 到 4~16（列表视图仍固定 1 列）。

**验证**：全部 Lua 语法通过；三语键齐平且改动键各有定义；`cols` clamp 与分组顺序静态核对。进游戏复验：新分组出现在按钮组与提示框之间、弹出方向文案与位置正确、每行按钮数 4~16 实时改变收纳盒列数、默认 6、列表视图不受影响。

## b021 异形图标收纳变形根因修复（v7-r002-b021，2026-12-08）

**用户截图反馈**：AzerothAdventureAlbum、Narcissus 两个图标在收纳盒内变形，MBB 收纳同两个图标正常。

**根因（实证，非补丁）**：`Panel.lua` 原收纳逻辑把按钮整体 `SetSize(24,24)` 后，再把内部图标四方锚定成方形并强制 `SetTexCoord(0.05,0.95,0.05,0.95)`。该值源自 EUI 一比一复刻（本文 §b003/「图标裁剪」），对标准圆形图标只是裁边；但两个异形按钮的图标是**图集半切**：AAD `AzerothAdventureAlbum.xml:1445-1449` 的 `Icon` = `TexCoords 0~0.5, 0~1`（36×36），Narcissus `MinimapButton.xml:78-86` 的 `Background` = `TexCoords 0~0.5, 0~1`（42×42）。强制覆写把整张图集横压进方块，致图标变形。MBB 从不改按钮内部纹理，仅重定位/`SetScale` 整个按钮（`MBB.lua:2322,2336`），故显示正常。这条覆写是机制性错误，非个别插件兼容问题。

**修法**：`Modules/Collector/Panel.lua` 收纳时不再 `SetSize(btnSize,btnSize)`、不再四方锚定图标、不再 `SetTexCoord`；改为读取按钮原始布局宽高，按 `min(btnSize/origW, btnSize/origH)` 对按钮整体 `SetScale`（baseScale 来自 `capturedPlacement.scale`），图标自身 texCoord/锚点/长宽比完全保留。取消收纳时 `ReleaseButton` 仍按 `cap.scale` 还原（`Decorations.lua:109`），缩放可逆。`Decorations.lua` 的 `saved.btnW/H` 恢复保留（防御其它路径改尺寸）。同类覆写点全仓复核：Collector 内已零命中 `SetTexCoord(0.05...)` 与 `SetSize(btnSize...)`。

**验证**：48 Lua 语法通过；4 组尺寸桩模拟（36×36/42×42/32×32/64×32）等比缩放后视觉 ≤24px、scale 完整还原；收/放对称链复核无残留改写。

**进游戏复验**：AAD/Narcissus 收纳图标形状与 MBB 一致、无横压；其它按钮收纳尺寸正常；调「被收纳按钮的大小」后等比生效；取消收纳后各按钮恢复原位原尺寸。

## 兜底清理（v7-r002-b020，2026-12-04）

**清除 L.KEY or 中文兜底与 ns.L or {} 静默兜底，缺失文案直接暴露；三语键已核对 100% 覆盖。**

- 清除前核对三语键齐全，清除后 100% `L.KEY` 引用有定义。
- 138 个 Lua 语法通过；adeMinimapPlus 严格桩加载零失败。

## b023 收纳图标尺寸/空白/飘移修复（v7-r002-b023，2026-12-08）

**用户截图反馈**：b022 后面板留下大量空白、图标大小不一、Narcissus 图标飘移；MBB 收纳同批按钮无此问题。

**根因**：b021 为修 b020 图集图标变形，把「按钮整体 SetSize 到收纳格 + 图标四方锚定」连同有害的 `SetTexCoord(0.05,0.95,...)` 覆写一起移除了，改为按各按钮原始宽高等比 `SetScale`。但各按钮 icon 在按钮内的相对尺寸不同（LibDBIcon 20/32、AAD 36/36、Narcissus 42/36），等比缩放后 icon 视觉尺寸仍各异 → 大小不一；格子仍按 `btnSize` 排布而 icon 更小 → 累积空白；Narcissus 的 42×42 icon 以 CENTER 锚在 36×36 按钮上，缩放后溢出按钮 → 飘移。

**真正有害的只有 texCoord 覆写**（b020 已实证：AAD/Narcissus 用图集半切 `TexCoords 0~0.5`，覆写 `0.05~0.95` 把整张图集横压进方块）。统一 `SetSize` + 四方锚定不会改变 texCoord，图集图标不会变形。

**修法**：`Modules/Collector/Panel.lua` 恢复 `btn:SetSize(btnSize, btnSize)` 与 icon 四方锚定（`TOPLEFT/BOTTOMRIGHT` inset=2），彻底移除 b021 的等比缩放（`origW/origH/scale/baseScale`），**永远不调用 `SetTexCoord` 覆写**。`Decorations.lua:131` 的 `SetTexCoord(unpack(saved.iconTC))` 是还原收纳前原值（对称恢复），保留。

**验证**：48 Lua 语法通过；实际 `SetTexCoord(0.05` 调用零命中（仅注释说明）；等比缩放符号零残留；网格桩：24px 格子/20px 图标/4px 间距/底边 8px 余量，无累积空白。进游戏复验：图标尺寸一致无空白、Narcissus 不飘移、AAD/Narcissus 图集图标不变形、每行 n 个仍可调、取消收纳后各按钮恢复原位原尺寸。

## b024 收纳弹出方向锚点与多语言（v7-r002-b024，2026-12-08）

**用户要求**：调整「收纳弹出方向」——「上」= 收纳盒下锚图标上；「下」= 盒上锚图标下；「左」= 盒右上锚图标左；「右」= 盒左上锚图标右；并为该选项五个值添加多语言。

**改动**：
- `Modules/Collector/Panel.lua` 的 `ShowCollectorPanel()`：按上述规则重写四向 `SetPoint`（上 `BOTTOM`/`TOP`、下 `TOP`/`BOTTOM`、左 `TOPRIGHT`/`LEFT`、右 `TOPLEFT`/`RIGHT`，gap=2）；`auto` 仍走 `Grow.Dir()` 解析后落到四向之一。`Grow.DIRS` 的 edge/center 供扫描避让与 tooltip 方向使用，与面板锚定是不同关注点，未改动。
- `Locales/{enUS,zhCN,zhTW}.lua` 新增 `GROW_DIR_AUTO/UP/DOWN/LEFT/RIGHT`（enUS Auto/Up/Down/Left/Right；zhCN 自动/上/下/左/右；zhTW 自動/上/下/左/右）。
- `Settings.lua`：五个方向项由硬编码英文改为 `L.GROW_DIR_*`，不再写死英文。
- 四件套同步 `v7-r002-b024`。

**验证**：48 Lua 语法通过；三语键齐平含 5 个新键；设置页硬编码方向项零命中；四向锚点桩确认上/下位于图标上下、左/右水平偏移 ±108px（左在左、右在右）。进游戏复验：切换五个方向后收纳盒按指定锚点弹出、选项文案随语言切换。

## b025 图标外观、ATT 收纳与可选 Masque（v7-r002-b025，2026-12-08）

**用户反馈**：收纳盒部分图标大小仍不一致；希望图标遵循各插件原生绘制外观或 MBB 式统一外观；AllTheThings 图标未被收纳；希望可选支持 Masque（提示 HidingBar 支持）。

**已确认方案**：MBB 式统一外层（用户选）；Masque 默认关闭（用户选）。

**根因与改动**：
- **大小不一**：b023 的四方锚定把不同内容占比/遮罩的图标拉满格子，反而暴露差异；MBB 实证从不碰内部纹理，只 `SetSize(31,31)`（`MBB.lua:2336-2337`）。`Panel.lua` 移除四方锚定，只保留 `btn:SetSize(btnSize,btnSize)`，图标 texCoord/锚点/遮罩完全原样。
- **ATT 漏收**：ATT 尺寸可设到 18（`AllTheThings/src/Settings/Pages/Features.lua:61`），低于 `Scan.lua` 的 `w>=20`；且被 HidingBar reparent 到自建 bar（`HidingBar.lua:816-829,918`）后不在扫描容器；手动路径延迟创建（`Minimap Button.lua:240-243`）无通知。`Scan.lua` 放宽下限到 18、按 `AllTheThings-Minimap`/`LibDBIcon10_AllTheThings`/`button.texture` 识别、把 `HidingBar.bars` 纳入扫描源；`Decorations.lua` 清理显示名 `-Minimap` 后缀；`Init.lua` 对 `ADDON_LOADED "AllTheThings"` 延时重扫。
- **可选 Masque**：新增单功能碎片 `Modules/Collector/Masque.lua`（TOC 在 Panel 前加载），按 HidingBar 实证 `LibStub("Masque", true)` 软探测 + `MSQ:Group` + `AddButton(btn, data, "Legacy", true)`（`HidingBar.lua:23,167,423-428`）；还原用 `group:RemoveButton`（`Masque/Core/Group.lua:246`）。`InitDB.lua` 新增 `collectorMasque = false`；`Settings.lua` 收纳盒分组加开关（未装 Masque 时禁用）与说明；三语新增 `COLLECTOR_MASQUE` / `COLLECTOR_MASQUE_NOTE`；`Init.lua Apply` 在面板开着时即时重建；`Panel.BuildCollectorContents` 重建前先 Unskin 全部。
- 四件套同步 `v7-r002-b025`。

**验证**：49 Lua 语法通过；三语键齐平含 2 个新键；TOC 含 Masque.lua；Masque API 有工作区实证。进游戏复验：图标保持各插件原生外观且无飘移；ATT 出现在收纳盒且显示名正确；装/未装 Masque 时开关状态正确、勾选后皮肤生效且取消后还原。

## b026 默认格 31 与 Masque 图集图标保护（v7-r002-b026，2026-12-08）

**用户截图反馈**：① 未启用 Masque 时图标大小不一，MBB/HidingBar 无此问题；② 启用 Masque 时大小一致，但 AAD/Narcissus 图标内容异常，HidingBar 无此问题。

**深挖根因（非补丁）**：
- 未启用 Masque：MBB 实证也只统一按钮 frame 尺寸（31×31）不碰图标纹理（`MBB.lua:2331-2339`），adeMinimapPlus 同策略但格子默认 24 而非 31，小格子放大了各图标相对尺寸差异。用户确认采用「默认格改 31」。
- 启用 Masque：Masque 的 `Skin_Icon` 无条件 `Region:SetTexCoord(GetTexCoords(Skin.TexCoords))`（`_temp/_Mili's_UI_Package/Masque/Core/Regions/Icon.lua:154`），皮肤未指定时 `0,1,0,1`；AAD/Narcissus 是图集半切 `0~0.5`，被整图覆写即内容错乱。HidingBar 用 `prevCoord/curCoord/MSQ_Coord` 三表在皮肤回调里恢复原始 texCoord（`HidingBar.lua:185-198,201-245`）故无此问题。

**改动**：
- `InitDB.lua addonBtnSize` 与 `Decorations.lua COLLECTOR_BTN_SIZE` 回退常量 24→31（与 MBB 同基准；存量档由用户自行调）。面板注释同步；顺手清掉 Panel.lua 一行重复 `if not boxes`。
- `Modules/Collector/Masque.lua`：新增 `origTC[icon]` 保存原始 texCoord（优先取 `Decorations.lua:51` 已存的 `saved.iconTC`）；`g:AddButton` 后立即 `icon:SetTexCoord(unpack(tc))`（AddButton 内部会覆写）；`group:RegisterCallback`（Masque/Core/Group.lua:212,342 标准 API）在每次换肤后对 `self.Buttons` 逐个恢复；`Unskin` 恢复并清理缓存。不照搬 HidingBar 的方法劫持（其 `config.noIcon` 无本地定义，移植会引入未定义符号）。
- 四件套同步 `v7-r002-b026`。

**验证**：49 Lua 语法通过；默认格 31 两处一致；texCoord 保护点齐全；8 元半切坐标桩通过。进游戏复验：未启用 Masque 时图标大小更接近 MBB；启用后 AAD/Narcissus 显示正常图集内容且大小一致；换肤/取消勾选后仍正确。

## b027 Masque 注册名多语言（v7-r002-b027，2026-12-08）

**用户要求**：为 adeMinimapPlus 的 Masque 注册名添加多语言支持。

**实证**：Masque `MSQ:Group(Addon, Group, StaticID)` 第 2 参是显示名；`Masque/Core/Groups.lua:40-55` 的 `GetID` 用 `Addon_StaticID`（本插件为 `adeMinimapPlus_CollectorButtons`）作稳定标识，改显示名不影响已有皮肤配置。HidingBar 同款用 `L["DataBroker Buttons"]` 等本地化显示名（`HidingBar.lua:167,178,181,1651`）。

**改动**：三语新增 `MASQUE_GROUP_COLLECTOR`（enUS Collector Buttons / zhCN 收纳按钮 / zhTW 收納按鈕）；`Modules/Collector/Masque.lua` 的 `lib:Group` 第 2 参改用 `L.MASQUE_GROUP_COLLECTOR`，StaticID 保持 `CollectorButtons` 不变。按「不做无谓保底」纪律不加 `or` 兜底，三语键已核对齐平。四件套同步 `v7-r002-b027`。

**验证**：49 Lua 语法通过；三语键齐平含新键。进游戏复验：Masque 面板中本插件分组名随客户端语言显示，切换语言后名称正确，已有皮肤配置不丢失。

## b028 统一图标纹理识别与诊断（v7-r002-b028，2026-12-08）

**用户反馈**：大小已正常；AAD 图标内容已正常，但 Narcissus 图标内容仍异常，且不区分是否启用 Masque（一个正常一个异常）。

**代码实证的关键差异**：
- AAD：`AzerothAdventureAlbum.xml:1445` 图标是 `parentKey="Icon"` → `btn.Icon` 存在，被精确识别 → 保护生效 → 已正常。
- Narcissus：`Modules/MinimapButton/MinimapButton.xml:78-86` 图标是 `parentKey="Background"`（42×42、CENTER 锚、texCoord 由 `SetBackground()` 按图集像素动态设为 `0~0.25,0.75~1` 或 `0~0.5,0~0.5`，`MinimapButton.lua:629-640`），**没有 icon/Icon 字段**。原先 `StripButtonDecorations` 只用 `btn.icon or btn.Icon` 保存图标几何/texCoord → 对 Narci 存的是 nil；而 `Masque.IconRegion` 用 fallback 抓到 `Background`。保存/保护/还原指向不同纹理，是「一个正常一个异常」的机制性根因。

**改动**：
- `Decorations.lua` 新增 `F.FindIconRegion(btn)` 统一识别（优先 btn.icon/Icon，否则 GetRegions 首个可见非 junk 纹理），`StripButtonDecorations` 改用它；`Masque.lua` 的 Skin/回调/Unskin 全部复用它，保证同一纹理。
- `UI/MinimapIcon.lua` 加 `/ademp diag` 临时诊断命令：打印 Narci/AAD/ATT 按钮的 parent/size/scale 与每个纹理 region 的 shown/alpha/size/texCoord/texture，用于取真实运行时数据。

**验证**：49 Lua 语法通过。因「内容异常」最后一环无法仅凭静态代码确定，需用户进游戏跑 `/ademp diag` 取数据后再定最终修法——不臆造、不再叠加盲补丁。四件套（TOC 版本号、README、本计划）同步 `v7-r002-b028`（本插件无 CHANGELOG.md，不新建）。

## b029 收纳期父级/锚点守卫（v7-r002-b029，2026-12-08）

**用户反馈**：问题基本解决，但 ATT 图标会随机从收纳状态变回未收纳；HidingBar 无此问题，其他插件也可能有。

**根因（实证，非补丁）**：ATT 在 `LOADING_SCREEN_DISABLED` 事件触发 `button.update()` → `SetPoint("CENTER", "Minimap", ...)`（`AllTheThings/src/UI/Minimap Button.lua:122,145-146`），读条结束/换区时用户感知为「随机」。adeMinimapPlus 收纳时只改 parent + 锚点（`Panel.lua:114,120`），回钉只在 `OnShow`（`Panel.lua:28-35,130`）；按钮已显示不会再 OnShow，于是被 ATT 按 Minimap 重新定位。HidingBar 把按钮实例的 `SetParent`/`SetPoint`/`ClearAllPoints` 覆盖为 void（`HidingBar.lua:1246-1249,1337-1339`），外部调用被吞掉，故无此问题。

**改动**：`Decorations.lua` 新增 `F.InstallCollectorGuard` / `F.RemoveCollectorGuard`（实例字段覆盖，取 `getmetatable(btn).__index` 原生方法）：
- `SetParent` 仅放行 `F.collectorPanel`，其余吞掉；
- `SetPoint` 若 relTo 是 `Minimap`/`MinimapCluster` 则改钉回 `d.collectorX/Y` 的收纳格位，其余放行；
- `ReleaseButton` 开头先 `RemoveCollectorGuard` 再还原（与 HidingBar `unsetHooks`→`restoreParams` 顺序一致）；
- 幂等，且仅当按钮未被 HidingBar void 化时才安装，避免两个收纳器互相覆盖。
`Panel.lua:128` 收纳成功后装守卫。`ToggleBtn.lua:14` 的 Minimap SetPoint 是切换按钮自身，不受守卫。

**验证**：49 Lua 语法通过；装/卸点齐全；守卫不误拦本插件合法 SetPoint。四件套（TOC、README、本计划；本插件无 CHANGELOG.md）同步 `v7-r002-b029`。进游戏复验：读条结束/换区/进副本后 ATT 仍在收纳盒；关闭收纳后 ATT 回原父级与原锚点；HidingBar 同时启用无方法互相覆盖。

## b030 选项文案/功能更正与收纳盒即时预览（v7-r002-b030，2026-12-08）

**用户要求**：①「按钮大小」文案、功能更正为「组按钮大小」；②「图标间距」文案改「组按钮间距」；③ 为收纳按钮添加「收纳按钮大小」「收纳按钮间距」（间距横纵同步），加在 Masque 上面一行，且调整时收纳盒大小同步；④ 调整收纳盒相关选项时收纳盒自动展开显示实际效果（HidingBar 同款）。用户确认：组按钮图标等比缩放、保持间距与贴边；每次调整都展开。

**根因/实证**：
- `interactableBtnSize` 原是死选项（只有默认值、设置页、一句注释），EUI 原版用它 `SetSize`（`EUI_Minimap_Flyout.lua:632`、`EUI_Minimap_Indicators.lua:60`）；我们的 `RingButton.lua:19` 写死 31。
- `btnRowSpacing` 有效（`RowModes.lua:110`），仅文案需改。
- `BTN_SIZE` 在三语各定义两次（旧值被覆盖），本次清掉旧值。
- 收纳盒尺寸 `Panel.lua:102-105` 原用常量 `COLLECTOR_PADDING=4`，无设置项。

**改动**：
- 三语：`INTERACT_BTN_SIZE`→组按钮大小、`ROW_SPACING`→组按钮间距、`BTN_SIZE`→收纳按钮大小（删旧重复键）、新增 `COLLECTOR_SPACING` 收纳按钮间距。
- `InitDB.lua` 新增 `collectorSpacing = 4`。
- `Panel.lua` 收纳盒间距横纵同读 `s.collectorSpacing`，`pw/ph/xOff/yOff` 随按钮大小与间距同步。
- `Settings.lua`：`CollectorSet()` 先 `ShowCollectorPanel()` 再 `S.SetValue()`；收纳相关选项（addonBtnSize/collectorAsList/collectorGrowDir/collectorCols/collectorSpacing/collectorMasque）都加 set 回调；Masque 上面一行新增「收纳按钮大小 + 收纳按钮间距」。
- 组按钮大小真正生效：`State.lua` 新增 `GroupButtonSize()`/`RING_BASE_SIZE=31`；`RingButton.lua` 与 `ToggleBtn.lua` 的环 53/圆盘 20/图标遮罩 16/偏移 16.6,-16.2 按 `size/31` 等比缩放，暴露 `btn.ApplyRingSize()`；`ButtonGroup/Init.lua Apply` 重刷全部环按钮与三条杠按钮尺寸后再 PlaceRow；`RowModes.lua stepPx` 改读组按钮大小，间距与贴边同步。
- 四件套（TOC、README、本计划）同步 `v7-r002-b030`。

**验证**：49 Lua 语法通过；三语键齐平；盒尺寸桩（31/4→222×82、40/10→306×106、21/0→142×58）确认随按钮大小/间距同步；等比缩放桩（14→ring23.9、40→ring68.4）比例正确。进游戏复验：组按钮大小滑动即时缩放且间距/贴边正常；收纳大小/间距滑动时盒尺寸同步且自动展开；文案随语言正确。

## b031 组按钮默认 32 与全 void 守卫（v7-r002-b031，2026-12-08）

**用户要求**：① 组按钮大小默认 32、范围 16–46；② ATT 仍随机脱离收纳，HidingBar 无此问题。

**根因（实证，非补丁）**：b029 的选择性守卫漏了多个入口——`ClearAllPoints` 未 void、非白名单 relTo（UIParent/MinimapBackdrop/nil）放行、Show/Hide/SetSize/SetFrameLevel 全放行；且 HidingBar 的 `unsetHooks`（HidingBar.lua:1355-1356）把实例字段置 nil 时直接抹掉守卫。HidingBar 之所以彻底：它把 14 个方法整体 void（HidingBar.lua:1240-1257,1337-1339），Show/Hide 受控替换（1260-1289），位置完全由 bar 布局决定。ATT 不重建按钮（Minimap Button.lua:69/77/166/207 实证），但有自绘→LibDBIcon 换对象分支（:77→:207）。

**改动**：
- `InitDB.lua` `interactableBtnSize` 21→32；`Settings.lua` 范围 14–40→16–46。
- `Decorations.lua`：`InstallCollectorGuard` 升级为 HidingBar 式——`VOID_METHODS` 14 项按 HidingBar 清单全部覆盖为 void，仅当实例方法仍是元表原生时才覆盖（不破坏 HidingBar 已有 void）；新增 `F.Native(btn)` 返回元表 `__index` 供自身布局走原生通道；`RemoveCollectorGuard` 恢复安装前值。
- `Panel.lua`：`RepinCollectorButton` 自身回钉改走 `base.ClearAllPoints/SetPoint`；守卫安装推迟到整个按钮布局循环末尾（所有自身 SetAlpha/SetFrameLevel/SetHitRectInsets 等在守卫前完成）。
- `Init.lua OnLibIconCreated`：对已在 collectorPanel 但缺 `d.collectorGuard` 的按钮补装守卫（修复 HidingBar unsetHooks 抹掉守卫后无人重装）。
- 四件套（TOC、README、本计划）同步 `v7-r002-b031`。

**验证**：49 Lua 语法通过；守卫 void/还原桩通过（守卫中外部 SetPoint 无效、还原后回原生）；组按钮默认值 32/范围 16–46 确认。进游戏复验：读条/换区/ATT 设置调整后按钮仍在收纳盒；关闭收纳后各按钮回原父级与锚点；HidingBar 同时启用时守卫不被抹掉。

## b032 列表视图布局修复与守卫完整性兜底（v7-r002-b032，2026-12-08）

**用户截图反馈**：① 切换「显示为列表」后排列异常（图标全堆在顶部、名称文字重叠）；② ATT 图标仍会脱离收纳。

**根因（实证，非补丁）**：
- 列表异常：b031 的全 void 守卫装在按钮上后，`LayoutCollectorButtons` 每次重建都用 `btn:SetPoint/SetSize/ClearAllPoints/SetHitRectInsets` 等自身布局——这些已被自己的 void 变成 no-op，画面停在旧位置；而 `nameW` 按列表模式重算，导致文字重叠。
- ATT 仍脱离：`InstallCollectorGuard` 仅当实例方法仍是元表原生才 void；若 HidingBar 已 void 则不覆盖但仍写 `d.collectorGuard`，之后 HidingBar `unsetHooks` 把实例字段置 nil 恢复原生方法时，补装只看 `not d.collectorGuard` 为假 → 守卫永久丢失，ATT 得以重定位。

**改动**：
- `Panel.lua`：布局循环开头 `RemoveCollectorGuard(btn)`，所有自身布局（SetParent/ClearAllPoints/SetPoint/SetSize/SetAlpha/SetFrameLevel/SetHitRectInsets）改走 `F.Native(btn)` 元表原生方法，末尾重装守卫；`RepinCollectorButton` 同样走 base。
- `Decorations.lua`：新增 `F.EnsureCollectorGuard(btn)`——不只检查 `d.collectorGuard`，还检查 `btn.SetParent == void and btn.SetPoint == void`，失效则清标记重装；`ClearCollectorName` 的 `SetHitRectInsets` 走 base。
- `Init.lua`：事件兜底改调 `EnsureCollectorGuard`；新增 0.8s 低频 ticker 持续校验已收纳按钮守卫完整性（覆盖 HidingBar unsetHooks 等不触发事件的时机）。
- 四件套（TOC、README、本计划）同步 `v7-r002-b032`。

**验证**：49 Lua 语法通过；列表布局原生通道与守卫兜底点齐全。进游戏复验：反复切换「显示为列表」排列正常、名称不重叠；读条/换区/调整 ATT 设置后按钮仍留在收纳盒；HidingBar 同时启用守卫不被抹掉。

## b033 修复 Lua 5.1 语法错误（v7-r002-b033，2026-12-08）

**用户报错**：`Decorations.lua:238: ambiguous syntax (function call x new statement) near '('`，以及 `Scan.lua:125: attempt to call a nil value`（`F.GetMinimapButtonLabel`），收纳盒无法展开、ATT 仍脱离。

**根因（单一错误连锁）**：b032 在 `Decorations.lua:238` 写了 `(base and base.SetHitRectInsets or btn.SetHitRectInsets)(btn, unpack(...))`——行首括号立即调用在 WoW 的 Lua 5.1 下是 ambiguous syntax，导致**整个 Decorations.lua 加载失败**。因此 F 表缺少该文件定义的全部函数（`GetMinimapButtonLabel` / `FindIconRegion` / `InstallCollectorGuard` / `EnsureCollectorGuard` 等），进而 Scan 排序报 nil、Panel 布局/守卫全失效、收纳盒打不开、ATT 无守卫。此前本地用 lupa（Lua 5.5）做语法检查未报，是漏检根因（5.5 允许该写法，5.1 不允许）。

**改动**：
- `Decorations.lua:238` 改为局部变量 `local setInsets = (base and base.SetHitRectInsets) or btn.SetHitRectInsets; setInsets(btn, unpack(...))`。
- `Panel.lua` 5 处同类括号立即调用（SetFixedFrameStrata/SetFixedFrameLevel/SetHitRectInsets）统一改为先存局部变量 `nffs/nffl/nhi` 再调用。
- 校验工具升级：改用 `luaparser` 按 Lua 5.1 语法全量检查（49 文件 ALL_OK），不再单独依赖 lupa 5.5。
- 四件套（TOC、README、本计划）同步 `v7-r002-b033`。

**验证**：Lua 5.1 语法 49 文件全通过；Decorations 导出函数齐全（`GetMinimapButtonLabel`/`InstallCollectorGuard`/`EnsureCollectorGuard` 均在）；Scan 排序调用点不再 nil。进游戏复验：收纳盒可正常展开、列表视图排列正常、ATT 守卫正常安装。

## b034 列表滚动与 ATT 横跳修复（v7-r002-b034，2026-12-08）

**用户要求**：① ATT 仍会「脱离又收纳」（反复横跳）；② 列表状态条目过多、高度撑满屏幕时需可滚动（当前底部条目堆叠不可见）。

**根因（实证）**：
- 列表不可滚动：列表模式 `rows*btnSize` 无上限，面板直接 SetSize 到内容高度，超出屏幕不裁剪。
- ATT 横跳：调研纠正「卸守卫窗口期异步插入」不成立（Lua 单线程）；真正机制是 ① `HideTrack.lua:17-41` 的 Show/Hide hook 与面板开关对打，外部 Hide→`_addonVisible=false`→从收纳列表消失，外部 Show→`true`→重建回收纳；② HidingBar `unsetHooks` 把实例 void 置 nil 后，b032 的 `EnsureCollectorGuard` 因 `btn:GetParent() ~= collectorPanel` 直接 return，按钮被 reparent 走后永久失管；③ `Scan.lua:60-65` 纳入 HidingBar.bars 后，同插件两个表示（LibDBIcon10_* 与 ADDON_HidingBar_*，`HidingBar.lua:995-997`）同时收纳/隐藏放大抖动。

**改动**：
- **列表滚动**：`Panel.lua` 新增列表模式专用 ScrollFrame（`ScrollFrameTemplate` + `ScrollUtil.InitScrollFrameWithScrollBar`，按 12.x 标准 `ScrollContent.lua:19-25`），滚轮 24px/格；列表模式下收纳盒作为 scrollChild（按钮父级仍是 collectorPanel，守卫/回钉判断不变），视口限高屏幕 70%；`ShowCollectorPanel` 列表模式锚到 scrollFrame、网格模式锚回 UIParent；`HideCollectorPanel` 同步隐藏 scrollFrame。
- **ATT 横跳**：① `Panel.lua` 删掉布局循环的 `RemoveCollectorGuard`（布局已全走 `F.Native` 元表原生方法，卸守卫只制造裸奔窗口）；② `Decorations.lua EnsureCollectorGuard` 改为：若按钮被 reparent 走且有 `d.collectorX`，先用 base 方法回挂 collectorPanel + 回钉格位，再校验/重装守卫（移除 hard return）；③ `Scan.lua` 加 `seenBtn` 按钮去重，并排除 `^ADDON_HidingBar_` 自建按钮。
- 四件套（TOC、README、本计划）同步 `v7-r002-b034`。

**验证**：Lua 5.1 语法 49 文件全通过（`luaparser`）。进游戏复验：列表条目超屏时可滚轮滚动、底部条目可见且不堆叠；网格/列表切换布局正常；读条/换区/ATT 设置调整后按钮不再反复脱离又收纳。

## 2026-12-08 小地图图标选项统一

文案统一为「显示小地图图标 / Show Minimap Icon / 顯示小地圖圖示」，功能统一为勾选=显示。adeStatPlus 的 minimap.hide 存档键加 get/set 反转；adeMinimapPlus 补缺失开关并新增本地化键 LABEL_MINIMAP_ICON。版本 v7-r002-b035。

## b036 列表切换与悬停显影修复（v7-r002-b036，2026-12-08）

**用户反馈**：① 点「显示为列表」后仍是网格布局、取消后不变、关闭再开内容为空；② 悬停额外按钮不稳定、有时不自动隐藏、需指向小地图框架内才显示（期望指向额外图标或小地图内都显示）。

**根因**：
- `CollectorSet` 先 Show（读旧 collectorAsList 按网格锚定）再写值，Build 用新值把 panel 挂到未锚定/隐藏的 scroll 上→布局不变/内容空。
- `HideCollectorPanel` 不置 `_collectorBuilt=false`，再开不重建，按钮 alpha 停在 0。
- `Hover.lua` 只判 `Minimap:IsMouseOver`，不含额外按钮本身；且仅 Minimap OnEnter/Leave 评估，鼠标直接移到外部按钮无事件→漏判/不隐藏。

**改动**：`Settings.lua CollectorSet` 改为先写值再 Show；`Panel.lua HideCollectorPanel` 加 `F.InvalidateCollector()`；`Hover.lua Evaluate` 扩展为「小地图内 或 任一额外按钮 IsMouseOver」，按钮加 OnEnter/OnLeave hook，加 0.25s 兜底 ticker 防不隐藏。四件套同步 v7-r002-b036。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：列表/网格切换布局正确、关闭再开内容正常；鼠标指向额外图标或小地图均显示、移开后自动隐藏。

## b037 前置调用 nil 报错修复（v7-r002-b037，2026-12-08）

**用户报错**：`Panel.lua:118: attempt to call a nil value`（LayoutCollectorButtons），32 次；发生在 b036 之前但实际当前版本仍在。

**根因**：b034 把 `local function EnsureListScroll()` 定义在 197 行，却在 118 行的 `LayoutCollectorButtons` 调用它——Lua 的 local function 必须先定义后使用，调用时该 local 仍是 nil。之前只把 `listScroll` 变量声明提前，漏了函数定义本身。

**改动**：将 `EnsureListScroll` 整个函数定义前移到 `LayoutCollectorButtons` 之前（现 88 行定义、143/299 行调用）。全模块同类扫描又发现 `Masque.lua` 的 `IconRegion` 在 28 行回调里调用、41 行才定义，一并前移（现 13 行定义）。四件套同步 v7-r002-b037。

**验证**：Lua 5.1 语法 49 文件通过；Collector 模块「local function 定义晚于调用」同类扫描零命中。

## b038 滚动条位置/内容/残留与 ATT 显隐修复（v7-r002-b038，2026-12-08）

**用户反馈**：① ATT 仍会有未收纳状态；② 列表内容不能滚动但滚动条变化；③ 滚动条偏右（提醒往左修正）；④ 列表关闭后滚动条残留屏幕。

**根因**：
- 偏右：`scrollBarX = 4` 是正值=右移；原生默认 `-10`（SecureUIPanelTemplates.xml:29，SetPoint("TOPLEFT", self, "TOPRIGHT", left, top)，负值左内缩）。
- 内容不滚：`collectorPanel` 作为 scrollChild 仍 `SetClampedToScreen(true)`，滚动时被夹在屏幕内，ScrollFrame 靠移动 scrollChild 实现滚动→失效。
- 残留：`closeTicker` 直接 `panel:Hide()` 不走 HideCollectorPanel，OnHide 未隐藏 listScroll。
- ATT 未收纳：`HideTrack.lua` 的 Show/Hide hook 在外部插件（ATT/LibDBIcon 的 PLAYER_LOGIN/LOADING_SCREEN_DISABLED）调用时翻转 `_addonVisible`，导致扫描时收时不收。

**改动**：scrollBarX 4→-10；列表模式 `SetClampedToScreen(false)`、网格恢复 true；panel OnHide 同步隐藏 listScroll；HideTrack 两个 hook 对 `F.capturedButtons[self]`（已收纳按钮）直接 return，显隐由收纳盒全权决定。四件套同步 v7-r002-b038。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：滚动条贴面板右缘内侧、内容可滚动、关闭无残留；ATT 不再出现未收纳状态。

## b039 设置项整理（v7-r002-b039，2026-12-08）

**用户要求**：①「小地图图标收纳盒」分组与「小地图图标收纳」重复，合并；②「按钮背景」无实际外观作用，删除。

**实证**：`btnBackgrounds` 全仓只有 InitDB 默认值 + Settings 控件，无任何消费点（死选项）。`SECTION_COLLECTOR_BOX` 只用于一个 Subheading。

**改动**：`Settings.lua` 把 collectorGrowDir/collectorCols/collectorMasque/Masque Note 移入 SECTION_FLYOUT 分组，删除重复分组标题、重复的 addonBtnSize 控件、btnBackgrounds 控件与冗余 FLYOUT_NOTE；`InitDB.lua` 删除 btnBackgrounds 默认值并加入旧键清除列表；三语删除 BTN_BG / SECTION_COLLECTOR_BOX / FLYOUT_NOTE 键。四件套同步 v7-r002-b039。

**验证**：Lua 5.1 语法 49 文件通过；死键残留仅剩迁移清除行（有意保留）。进游戏复验：设置页收纳分组含全部收纳选项、无重复分组，按钮背景选项消失。

## b040 撤销旧键清理（v7-r002-b040，2026-12-08）

**用户指令**：不用考虑旧存档的迁移或清理。

**改动**：删除 b039 在 `InitDB.lua` 加入的 `db.settings.btnBackgrounds = nil` 清理行；历史遗留的迁移代码保持不动。已记入项目记忆：今后删除选项只做「删控件 + 删默认值 + 删本地化键」，不写迁移/清理行。四件套同步 v7-r002-b040。

**验证**：Lua 5.1 语法通过；btnBackgrounds 全仓零命中。

## 2026-12-08 滑动条值编辑框字号

Widgets/Range.lua 值编辑框由 NumberFont_Shadow_Small（12px ARIALN+阴影）改为 SetFont("Fonts\ARIALN.TTF", 10, "OUTLINE")，字号 12→10（用户选小两号）。SetFont 不支持阴影，改用 OUTLINE。主库 !adeUtilKit 与 6 个内嵌副本共 7 份同步。版本 v7-r002-b041。

## b042 滚动条位置与选项重排（v7-r002-b042，2026-12-08）

**用户反馈**：① 列表状态滚动条仍偏右（b038 的 -10 修正不够）；②「悬停额外按钮」移入「按钮组」与「按钮组自由移动」同行；③「显示为列表」移到「Masque 皮肤」同行且在前。

**滚动条方向实证**：原生 `ScrollBar:SetPoint("TOPLEFT", self, "TOPRIGHT", left, top)`（SecureUIPanelTemplates.lua:26），左边缘 = scroll 右边缘 + scrollBarX。本实现 scroll 宽 pw+18；scrollBarX=-10 时滚动条左边缘落在面板内容右边缘外侧 8px→偏右。改为 -18 使滚动条左边缘恰对齐面板内容右边缘（向左移 8px）。用户特别提醒方向易改错，本次按锚点公式核算而非凭印象。

**改动**：Panel.lua scrollBarX -10→-18；Settings.lua 把 collectorAsList 与 collectorMasque 并排（AsList 在前），mouseoverExtraBtns 与 groupFreeMove 并排（按钮组分组）。四件套同步 v7-r002-b042。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：列表滚动条紧贴面板右缘内侧、选项位置正确。

## b043 列表滚动架构重构（v7-r002-b043，2026-12-08）

**用户反馈**：滚动条残留、打开只显示滚动条、右偏移调了没变化。用户怀疑 parent 兜底；选择重构方案。

**根因**：b034 的外层 ScrollFrame 包裹 panel 架构有缺陷——scroll 是 toggle 子帧、panel 成其孙帧，与守卫 parent 兜底/锚定/显隐判断冲突；反复 ClearAllPoints+SetScrollChild 导致 scrollChild 错乱（只显示滚动条），且外层 scroll 的 Hide 路径不完整（残留）。

**改动（经用户确认）**：
- `State.lua` 新增 `F.GetCollectorHost()`：列表模式返回内部 `F.listContent`，网格返回 `F.collectorPanel`；守卫/回钉/显隐判断统一走它。
- `Panel.lua EnsureListScroll` 改为建在 panel **内部**：ScrollFrame + content，panel 保持 UIParent 子帧与锚定不变；列表模式 panel=视口(限高70%屏)、content=完整内容高、按钮挂 content；网格 panel=内容、按钮挂 panel。Show 简化为 panel 统一锚定，不再换 parent。
- `Panel.lua/Decorations.lua/HideTrack.lua` 所有 `GetParent() == F.collectorPanel` 判断改走 `F.GetCollectorHost()`。四件套同步 v7-r002-b043。

**验证**：Lua 5.1 语法 49 文件通过；旧 parent 判断零命中。进游戏复验：列表正常显示内容且可滚动、滚动条位置正确、关闭无残留、网格/列表切换正常。

## b044 宿主切换与扫描修复（v7-r002-b044，2026-12-08）

**用户反馈（b043 后）**：列表滚动条仍在框架外侧；切网格不重排（保留一行一图标+文本、只少背景）；再切列表只显示背景无内容无滚动条；以网格进游戏正常，一切换就循环异常。

**根因**：
- parent 兜底 `EnsureCollectorGuard` 在 0.8s ticker 里按「当前宿主」强行拉回，与 Layout 的宿主切换（panel↔listContent）竞争，造成切换后状态错乱。
- `GatherMinimapButtons` 扫描源只含 collectorPanel，不含 listContent，列表模式下 Apply 重建抓不到按钮→内容丢失。
- 滚动条 scrollBarX=-10 时左边缘=panel右缘-10、滚动条宽约16px，右半仍超出 panel 约6px→外侧。

**改动**：`EnsureCollectorGuard` 改为仅当 parent 既非 panel 也非 listContent（真正脱离）时才拉回，不再按当前宿主判断；`Scan.lua` 扫描源纳入 `F.listContent`，`Panel.lua` 把 scroll/content 标记 collectorOwnedFrames；`scrollBarX -10→-20` 使滚动条整体在 panel 内侧，`listContent` 宽度减 20 留滚动条空间。四件套同步 v7-r002-b044。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：列表内容/滚动条显示正常且在框内、切网格正确重排、切回列表内容正常。

## b045 滚动条显式锚定与收纳按钮强制纳入（v7-r002-b045，2026-12-08）

**用户反馈（b044 后）**：滚动条仍在框架外侧；切网格正常、第一次切列表正常，但切网格再切回列表只剩背景；以网格进游戏正常，一切换就循环异常。

**根因（实证）**：
- `ScrollFrameTemplate` 的 KeyValues 在原生 xml 里被注释（SecureUIPanelTemplates.xml:25-33），`ScrollFrame_OnLoad` 在 CreateFrame 期按模板默认定位 ScrollBar；keyValues 的 scrollBarX 实测不生效→滚动条外移。
- `CollectCollectorButtons` 按 `F._addonVisible ~= false` 过滤；宿主切换时 Hide hook 把已收纳按钮的 _addonVisible 翻成 false→全部被过滤→count=0→SetSize(1,1) 只剩背景。

**改动**：`Panel.lua EnsureListScroll` 在 CreateFrame 后对 ScrollBar 显式 `SetPoint("TOPRIGHT/BOTTOMRIGHT", panel, ..., -4, ...)`，不依赖 keyValues；`Scan.lua CollectCollectorButtons` 对 parent 已是宿主（panel/content）的按钮强制纳入，不依赖 _addonVisible。四件套同步 v7-r002-b045。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：滚动条在框内、反复切换列表/网格内容不丢。

## b046 切换瞬间宿主判断修正（v7-r002-b046，2026-12-08）

**用户反馈（b045 后）**：滚动条位置正确；第二次切列表仍只显示背景（无条目无滚动条），网格视图一直正常。

**根因**：b045 用 `GetCollectorHost()`（依赖当前 collectorAsList）判断按钮是否在收纳系统。切换瞬间设置已改、按钮 parent 仍是旧宿主（panel↔content），判定失败：CollectCollectorButtons 把按钮全过滤→count=0→只剩背景；HideAllMinimapButtons 误把旧宿主按钮当外部按钮 Hide。

**改动**：`Scan.lua CollectCollectorButtons`、`HideTrack.lua HideAllMinimapButtons`、`Panel.lua RaiseLateCollectorChildren/RepinCollectorButton` 四处判断统一改为「parent 是 collectorPanel 或 listContent 之一即为收纳中」，不依赖当前设置。四件套同步 v7-r002-b046。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：反复切换列表/网格内容不丢、滚动条保持正确。

## b047 滚动容器显隐恢复修复（v7-r002-b047，2026-12-08）

**用户反馈**：多次切换，首次列表正常、第二次起列表只显背景（无条目无滚动条），网格始终正常。用户反思「为何网格一直正常、列表只有首次正常」。

**根因（确定性）**：`panel:OnHide` 与 `HideCollectorPanel` 在 b038 为修残留加了对 listScroll 的显式 Hide。b043 把 scroll 改为 panel 内部子帧后，显式 Hide 过的子帧不会随父帧 Show 自动恢复。网格按钮挂 panel、不依赖 scroll，所以一直正常；列表按钮挂 content（scroll 的子帧），scroll 被 Hide 后第二次进列表只显背景。

**改动**：删除 OnHide 与 HideCollectorPanel 里对 listScroll 的显式 Hide；ShowCollectorPanel 里加 `if listScroll and not listScroll:IsShown() then listScroll:Show() end` 双保险。四件套同步 v7-r002-b047。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：反复切换列表/网格均正常显示。

## b048 PSJ 图标诊断（v7-r002-b048，2026-12-08）

**用户反馈**：PSJ 小地图未显示（收纳盒中也没有）；存档 showMinimapButton=false，但用户称改为 true 也一样不显示。

**实证**：真实存档 `F:/BlizzardGames/.../SavedVariables/ProtoformSynthesisJournal.lua:4` 为 false——b011 默认只在 nil 时补，不覆盖 false，故 b011 无效。但用户称 true 也不显示，需运行时数据。PSJ 按钮 XML hidden=true、由 PLAYER_LOGIN 的 Update() SetShown(true) 显示；收纳盒 HideMinimapChild 会 Hide+SetAlpha(0)，时序可能导致 _addonVisible=false 被过滤。

**改动**：扩展 `/ademp diag` 增加 PSJ 专项输出（btn 是否存在、parent/shown/alpha、captured/cached/visibleFlag），并把 Protoform 纳入详情循环。四件套同步 v7-r002-b048。

**待办**：用户提供 `/ademp diag` 输出后按真实状态定位根因，不再猜测。

## b049 网格滚动条回归修复（v7-r002-b049，2026-12-08）

**用户反馈**：多次切换布局正常，但第二次之后的网格视图多了滚动条。

**根因**：b047 为修「二次列表只显背景」，在 ShowCollectorPanel 里无条件 `if listScroll and not IsShown then Show`——网格模式下也把它 Show 出来，导致列表残留的滚动条留在网格视图。

**改动**：Show 里按当前 collectorAsList 决定 listScroll 显隐（列表 Show、网格 Hide），同时保留 Show 恢复能力。四件套同步 v7-r002-b049。

## b050 收纳机制重构：引入显隐所有权接管（规划，2026-12-08）

### 三机制对比结论（实证）
- **MBB**（F:/.../MBB/MBB.lua）：void 覆盖 ClearAllPoints/SetPoint（:2056,2058）+ reparent 到专用普通 Frame 容器（:2026-2033）；**受控替换 Show/Hide**（:1892-1922，含 SetShown→Show/Hide 路由 :1924-1931）；每次显隐主动 `MBB_SetPositions()` 重排（:1870,1887,1898,1920）；保存完整锚点并用原始方法回放（:2363-2364）；**关掉 LibDBIcon 悬停淡出**（:2044-2047）而非 SetAlpha(1)。晚到按钮靠 4 次启动扫描（:3384-3392）。
- **HidingBar**（_temp/_Minimap/HidingBar/HidingBar.lua）：普通第三方按钮全部硬 void 16 项（:1240-1257,1337-1339，含 SetAlpha）；**受控替换 SetShown/Show/Hide/IsShown**（:1260-1289），IsShown 统一决策并原生强制落地（:1286-1287）；自身布局走 `hb.Method(btn,...)` 元表原生通道（:916,1492,2093）；抓取时 `SetAlpha(btn,1)`（:1475）且 SetAlpha 被 void（:1250）；掐断动画 Play/Restart（:1292-1297,1317-1336）与拖拽（:1300-1313）；事件驱动即时 applyLayout（:1369-1396），无轮询。
- **AMP 现状缺陷**：16 项 void 清单一致但**条件覆盖**（Decorations.lua:137-139）；**无 SetShown/Show/Hide/IsShown 受控替换**；alpha 只在 Layout 强制一次（Panel.lua:207）无复核；`_addonVisible` 对初始 hidden 按钮记 false 被 Collect 过滤（Scan.lua:132）；0.8s ticker（Init.lua:45-49）只补 void 且只看 parent 不看锚点，制造窗口期。

### 两症状归因
- ATT 偶发脱离：HidingBar unsetHooks 清守卫后 0.8s 窗口内 ATT SetPoint 生效，AMP 只查 parent 不查锚点，不回钉。
- PSJ 收纳后不显示：`_addonVisible=false` 被过滤→不 Layout→不 Show；HideMinimapChild SetAlpha(0)（HideTrack.lua:14）后无强制恢复；PSJ 的 Refresh SetShown 未受控，可再次隐藏已收纳按钮。

### 重构方案（最小且根本）
1. Decorations.lua：守卫内新增 Show/Hide/SetShown/IsShown 受控替换——收纳期间 IsShown 恒 true（由收纳盒决定），Show/Hide/SetShown 只记意图不改实际显隐；自身布局 Show 改走 base。
2. void 改无条件覆盖（保留 HidingBar 共存时 ticker 重装）。
3. alpha 闭环：Layout 强制 base.SetAlpha(1)（已有）+ ticker 校验 alpha 非 1 时用 base 恢复。
4. Scan.lua:132 修正：初始 hidden 的按钮也应纳入收纳（收纳即显示，与 HidingBar 一致）。
5. ticker 校验锚点（不只 parent），发现锚点非宿主则 base 回钉。
6. 保留 0.8s ticker 仅作兜底，不替代机制。

### 状态
已实施 b050；待进游戏复验。

## b050 实施记录（v7-r002-b050）

1. Decorations.InstallCollectorGuard：void 改无条件覆盖（HidingBar 1337-1339）；新增 Show/Hide/SetShown/IsShown 受控替换（HidingBar 1260-1289 / MBB 1892-1931），收纳期间 IsShown 恒 true、Show/Hide/SetShown 只记意图。
2. Decorations.VerifyCollectorGuard：新增状态复核（alpha=1、parent=宿主、锚点=格位、显示=是），ticker 每 0.8s 调用；修正锚点复核用 GetPoint 第二返回值 relTo 比对。
3. Scan.CollectCollectorButtons：移除 `_addonVisible=false` 过滤（收纳即显示，HidingBar 1286-1287），初始 hidden 按钮（PSJ）也能收纳。
4. Panel 布局 Show 改走 base.Show（nshow），不受受控 Show no-op 影响。
5. RemoveCollectorGuard 恢复 Show/Hide/SetShown/IsShown。
四件套同步 v7-r002-b050。验证：Lua 5.1 语法 49 文件通过。

## b051 重载脱离与重复收集修复（v7-r002-b051，2026-12-08）

**用户反馈**：重载进游戏时 ATT 脱离收纳，需任意选项变更才收纳；SimpleNotepad 收纳盒显示两个；Plumber 资料片按钮小地图一个、收纳盒一个。

**根因（实证）**：
- 重载脱离：ATT 在 LOADING_SCREEN_DISABLED 才 SetPoint 改位（Minimap Button.lua:145-147），AMP 只在 ADDON_LOADED 扫一次（0.1s），那时 ATT 未建好；之后改位未被重新捕获，守卫没装。选项变更触发 Apply 才重新捕获。MBB 用 3/10/20/90s 多次启动扫描（MBB.lua:3384-3392）。
- 重复：SimpleNotepad 有 LibDBIcon frame（父 Minimap）+ 自绘 frame（父 MinimapCluster，插件 Hide 但 b050 移除 visible 过滤后照收）；Plumber 的 LibDBIcon10_PlumberLandingButton 不在黑名单。GoMinimapButtonLabel 归一化后同名→显示两个。

**改动**：① Scan.lua 加 EXTRA_BLACKLIST 含 LibDBIcon10_PlumberLandingButton；加 seenKey 按 GetMinimapButtonLabel 归一化逻辑名去重（Minimap 源先扫，优先保留 LibDBIcon 表示）。② Init.lua poll 注册 PLAYER_LOGIN/LOADING_SCREEN_DISABLED，分批延迟重扫（0.5/2/3/10/20s）覆盖晚建/晚改位按钮。四件套同步 v7-r002-b051。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：重载后 ATT 自动收纳、SimpleNotepad/Plumber 不再重复。

## b052 晚到按钮主动收纳（v7-r002-b052，2026-12-08）

**用户反馈**：ATT 晚生成，先出现在小地图边缘但不能收纳，只有改选项才收纳。问 HidingBar 为何无此问题。

**根因（实证）**：HidingBar 的 `ldbi_add(_, button, name)` 回调（HidingBar.lua:1132-1139）直接用 CallbackHandler 传入的 button 对象调 `addMButton(button)`+`setBtnParent(button)`——主动抓取，不依赖重扫。AMP 的 `OnLibIconCreated()` 忽略回调参数，只 `HideAllMinimapButtons()` 重扫；回调触发时新按钮可能还没挂到扫描源（Minimap/MinimapCluster/HidingBar.bars），漏掉。

**改动**：① HideTrack 暴露 `F.HideMinimapChild`（原 local）；② OnLibIconCreated 改为接收 `(_, button, name)`，回调带 button 时直接 `F.HideMinimapChild(button)` 主动收纳（HidingBar ldbi_add 同款），再走原重扫；定时调用无 button 时走纯重扫。③ 确认 CallbackHandler 函数引用签名（`Dispatch(events[eventname], eventname, ...)`，CallbackHandler-1.0.lua:49-56）参数顺序正确，加 type/GetParent 保护。四件套同步 v7-r002-b052。

**验证**：Lua 5.1 语法 49 文件通过。进游戏复验：重载后 ATT 一出现即被收纳，无需改选项。

## b053 完整复刻 HidingBar 核心收纳机制（规划，2026-12-08）

### 用户要求
ATT 延迟出现仍不被收纳；不再打补丁，完整复刻 HidingBar 收纳机制，为后续「排除/调整顺序/额外抓取」留扩展点（这些后续功能暂不引入）。

### 复刻范围（核心必须）
基于 HidingBar.lua 真实代码，只复刻小地图按钮收纳核心：
1. 数据结构：`F.minimapButtons` / `F.btnParams` / `F.btnSettings`（HB.lua:11-17）。
2. `grabMinimapAddonsButtons`（1144-1157）：父级半宽/非 protected/尺寸过滤 → addMButton。
3. `addMButton`（1160-1202）：可点击性判定（含递归子帧 1180-1191）→ setHooks → setParams → 入表。
4. `setHooks`（1316-1346）：16 项 void（1317-1339 同 HB 1240-1257）+ 显隐受控替换（1260-1289）+ 动画/脚本掐断（1292-1313）。
5. `setParams` / `restoreParams`（1418-1523）：完整快照 + 强制 alpha=1 + 严格还原顺序。
6. `setBtnParent`（916-919）：走 F.Native 原生通道 reparent。
7. `setShown/show/hide/isShown`（1260-1289）：**IsShown 必须含原生 SetShown 强制落地**（HB:1287），AMP 现 b050 的「恒 true」缺这一步。
8. `ldbi_add`（1133-1141）：回调传入 button 直接 addMButton + setBtnParent，**不依赖 parent 已设好**（解决 ATT）。
9. `applyLayout`/`setPointBtn`（2084-2149）：复用 AMP 现有 Panel.LayoutCollectorButtons（已网格布局 + F.Native）。

### 排除（后续再加，本轮不引入）
DataBroker 创建按钮、Masque 全套、ignore 列表（AMP 已有黑名单）、排序（AMP 已有按名排序）、额外抓取、自建 OMB、条框 UI/外观、淡入淡出、配置存档多 profile。

### 实施结构
- 新增 `adeMinimapPlus/Modules/Collector/Core.lua`，集中上述核心函数。
- TOC 在 State.lua 后、Scan.lua 前插入 Core.lua。
- State.lua 新增三张表。
- Decorations.lua 的受控显隐改为 HidingBar 同款（补原生 SetShown 强制落地）。
- HideTrack.lua 的 HideMinimapChild 接入 addMButton 流程。
- Init.lua 的 OnLibIconCreated 改为 F.ldbi_add 同款。
- Panel.lua 布局复用，守卫安装保持。

### 状态
已实施 b053；待进游戏复验。

## b053 实施记录（v7-r002-b053）

1. 新增 Modules/Collector/Core.lua：忠实移植 HidingBar 核心——VOID_METHODS 16 项、受控 SetShown/Show/Hide/IsShown（IsShown 含原生 SetShown 强制落地，HB:1287）、掐断动画/拖拽、setParams/restoreParams 完整快照与严格还原顺序、setBtnParent 走 F.Native 通道、可点击性递归判定、addMButton/ldbi_add 主动接管。
2. State.lua 新增 minimapButtons/btnParams/btnSettings；TOC 在 Decorations 后加载 Core.lua。
3. Init.lua 的 LibDBIcon_IconCreated 回调改走 F.CollectorLDBIAdd（主动接管 button，不依赖 parent）。
4. HideTrack.HideAllMinimapButtons 对未接管按钮走 F.CollectorAddMButton（幂等）。
5. Decorations.InstallCollectorGuard 检测 btnParams 存在时早退（两套守卫不冲突）；ReleaseButton 走 Core 还原路径。
6. setBtnParent 加 host nil 保护（早期 panel 未创建）。
四件套同步 v7-r002-b053。验证：Lua 5.1 语法 50 文件通过；相关 API 在原生文档实证存在。

## b054 初始抓取补齐（v7-r002-b054，2026-12-08）

**用户反馈**：b053 后初入游戏所有图标都没被收纳，需改选项才收纳；ATT 生成后仍不被收纳。问是否还有 HidingBar 隐藏机制未复刻。

**根因**：HidingBar.lua:690-693 的 `init()` 第一件事就是 `grabMinimapAddonsButtons(Minimap)` 主动抓取已存在按钮；AMP 的 mod.Init 只 CreateCollectorToggle + 注册事件，初始抓取依赖 ApplyAll → mod.Apply → HideAllMinimapButtons（PLAYER_LOGIN），但 Core 接管路径在新代码下有时序/判定问题。

**改动**：① mod.Init 开头加 `F.HideAllMinimapButtons()` 主动抓取（HB 同款）；② 新增 `/ademp core` 诊断命令输出 enabled/cached/captured/btnParams 与各按钮 click/parent/alpha 状态，便于定位仍未收纳的原因。四件套同步 v7-r002-b054。

**验证**：Lua 5.1 语法 50 文件通过。进游戏复验：初入游戏图标即收纳；若 ATT 仍不收纳，用户跑 `/ademp core` 提供输出。

## b055 reparent 两段式补齐（v7-r002-b055，2026-12-08）

**诊断数据**（_dev_diagnostic_info.log）：初入游戏 cached=61/captured=61/btnParams=61，click=true，但 parent=Minimap；点击收纳按钮后 parent=nil（无名 collectorPanel，reparent 成功）。

**根因**：Core 接管（setHooks/setParams/入表）全部成功，但 init 抓取时 collectorPanel 未创建，setBtnParent 被 nil 保护跳过；之后无步骤在 panel 创建后补 reparent。HidingBar 是两段式：init 抓取（HidingBar.lua:690-693）→ updateBars 批量 setBtnParent（:790-811,839-841）。

**改动**：① CollectorSetBtnParent 在 host 不存在时主动 EnsureCollectorPanel（不再跳过）；② 新增 CollectorReparentAll（HB updateMinimapButtons :666-676 同款）；③ mod.Apply 里无论面板是否显示都调 CollectorReparentAll。四件套同步 v7-r002-b055。

**验证**：Lua 5.1 语法 50 文件通过。进游戏复验：初入游戏图标即在收纳盒（parent 非 Minimap）、ATT 生成后自动收纳。

## b056 晚到按钮入缓存（v7-r002-b056，2026-12-08）

**诊断数据**：b055 后 cached=60 captured=61 btnParams=61，初始按钮 parent=nil（reparent 成功）。ATT 生成后仍不被收纳。

**根因**：ldbi_add 回调直接 `CollectorAddMButton` 接管 ATT（captured/params 均有），但没加入 `F.cachedAddonButtons`；而 LayoutCollectorButtons 基于 `CollectCollectorButtons()`（读缓存）构建 → ATT 不在构建列表 → 不显示。cached(60) < captured(61) 正是此证据。

**改动**：① CollectorAddMButton 接管时同步把按钮加入 cachedAddonButtons（幂等去重）并设 _addonVisible=true；② 新增 `/ademp att` 诊断命令。四件套同步 v7-r002-b056。

**验证**：Lua 5.1 语法 50 文件通过。进游戏复验：ATT 生成后自动出现在收纳盒；若仍异常，跑 `/ademp att` 提供输出。

## b057 ticker 扫描兜底（v7-r002-b057，2026-12-08）

**诊断数据**：ATT 生成时 ldbi=true 但 params/captured/cached 全 false（ldbi_add 回调未触发）；点开关后常规扫描才接管。

**根因**：LibDBIcon_IconCreated 回调未能可靠触发接管（可能 AMP Init 在 PLAYER_LOGIN 才注册，ATT 的 OnLoad 延迟注册早于/晚于它），而 0.8s ticker 只复核已 captured 按钮，不扫描新按钮。

**改动**：ticker（0.8s）加「GatherMinimapButtons 扫描 + 对未接管按钮 CollectorAddMButton」兜底（HidingBar 1s 延迟重扫 :695-704 同款）。四件套同步 v7-r002-b057。

**验证**：Lua 5.1 语法 50 文件通过。进游戏复验：ATT 生成后 1 秒内自动收纳。
