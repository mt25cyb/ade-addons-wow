# ATT-NearbyReportExt 开发计划

> 制定：2026-12-05　状态：**v7-r002-b001 首版已落地，待进游戏验证**
> 铁律：基于真实代码与文档、不臆造 API、不兜底；过程信息简体中文。
> 目录只读：`z-ref_retail_Interface_AddOns/` 全程只读。

## 一、目标

做 ATT 的第三方子插件，把「报告附近的内容」以 SilverDragon 式屏幕弹出按钮展示。ATT 原功能只有聊天文字/路径点/音效（`AllTheThings/src/Modules/Vignette.lua:319-323`），无屏幕按钮——本插件补这一环，不改 ATT/SilverDragon 源码。

## 二、来源与依据

### ATT 侧（只读）
- `src/Modules/Vignette.lua:4-5`：`app.ActiveVignettes[type][id] = vignetteInfo`（公开可读表）。
- `:292-325`：`AlertForVignetteInfo` 用 `app.GetCachedSearchResults(app.SearchForLink, "npc:id"/"object:id")` 取 group，字段 `summary/progress/collected/trackable/saved`。
- `:43-68`：`GetWaypointLink` 用 `C_VignetteInfo.GetVignettePosition` + `C_SuperTrack.SetSuperTrackedVignette`。
- `src/base.lua:110-117`：`ATTC` / `AllTheThings` / `app` 是同一张表（外部 API 标 TODO，故只读公开表）。
- `src/Events.lua:90-93`：`app.events` 每事件仅一个函数，第三方不可占用 `VIGNETTES_UPDATED`——本插件自建 frame 监听。
- `ATT-Search/ATT.lua:5-13`：警告 `text`/`name`/`link` 读取会触发服务器请求——本插件 `Data.lua` 用 `rawget` + `pcall` 安全读取。

### SilverDragon 侧（只读，形态参考）
- `targets/popup.lua:230`：`CreateFrame("Button", ..., "SecureActionButtonTemplate, BackdropTemplate")`；`:31-32` NPC 用 `/cleartarget /targetexact` 宏。
- `targets/popup.lua:344-385`：淡入 0.4s / 停留后淡出 2s。
- `targets/queue.lua:126-142`：堆叠（首个居中锚点，其余上下间隔 10px）。
- `targets/module.lua:20,22`：默认停留 30 秒、堆叠 4。

### 子插件约定（只读）
- `ATT-Search.toc:7` `## Dependencies: AllTheThings`；`ATT-Window-Battle-Pets.toc:3-7` 另有 `## Group: AllTheThings`。
- 本插件沿用：目录/TOC `ATT-NearbyReportExt`、命令前缀 `/nre`、命名空间 `ATTNearbyReportExt`、存档 `ATTNEARBYREPORTEXT_DB`。

## 三、结构

```
ATT-NearbyReportExt/
├── ATT-NearbyReportExt.toc     # Dependencies: AllTheThings、Group: AllTheThings
├── InitDB.lua                  # settings.* 默认值 + 读写
├── Popup.lua                   # 自绘弹出按钮 + 队列/堆叠/淡入淡出
├── Settings.lua                # 暴雪原生设置注册（Settings.RegisterVerticalLayoutCategory）
├── Core.lua                    # 初始化 + ATT 事件桥接 + /nre 命令
├── Locales/{enUS,zhCN,zhTW}.lua
└── Libs/embeds.xml + adeUtilKit/Locale.lua（仅 1 碎片）
```

## 四、关键设计

1. **数据源**：挂钩 `ATTC.print`，只在首参为 `app.L.NEARBY` 时把 ATT 输出的 link 原文解析为弹窗——ATT 输出一条就弹一条，名称/类型直接来自 ATT 原文，不再自行扫描/去重。
2. **事件**：自建 frame 监听 `VIGNETTES_UPDATED` / `VIGNETTE_MINIMAP_UPDATED`；另经 `app.AddEventHandler("OnRefreshCollectionsDone", ...)` 订阅 ATT 刷新完成（`Vignette.lua:448` 同款）。不占用 `app.events`。
3. **弹出按钮**：自绘（方案 A），`SecureActionButtonTemplate + BackdropTemplate`，图标 + 名称 + 状态；可拖动锚点（右下 `-260,270`）、堆叠上限 4、停留 30 秒、悬停暂停、淡入淡出。左键 NPC 用 `/targetexact` 宏、有 vignetteGUID 时超级追踪；右键关闭。
4. **过滤**：`showNPC/showObject/showCompleted/showUnknown` 为本插件自有设置（不读 ATT 的 `Nearby:*` 设置——那些控制 ATT 自己的聊天输出，语义相近但耦合不必要）。
5. **设置界面**：按用户要求改用暴雪原生设置注册（参照 ATTCollectionHistory），不走 ADEv7 风格；22 个文案键三语一致。

## 五、验证（2026-12-05）

- 26 个 Lua 语法全通过；TOC/embeds 加载项零缺失。
- 三语各 22 键、完全一致；13 个 `L.KEY` 引用全部有定义。
- 严格 Lua 桩加载 26 文件零错误；模拟 ATTC.ActiveVignettes 后 `Data.Collect()` 成功产出条目（名称/类型/状态正确）。

## 六、进游戏验证清单

1. ATT 先于本插件加载，`/reload` 无 Lua 报错。
2. ATT 开启「报告附近的内容」后，附近 vignette 触发弹出按钮（聊天报告同时存在，互不干扰）。
3. 生物/宝藏/已完成/未知四类过滤生效。
4. 左键 NPC 能选目标；有 vignette 的对象能超级追踪；右键关闭。
5. 堆叠上限、停留淡出、悬停暂停、战斗中排队（脱战 flush）正常。
6. `/nre options` 打开 720×600 设置窗，改缩放/时长即时生效；锚点拖动后重载仍在。
7. `/nre scan` 立即扫描、`/nre clear` 清屏。

## 改用暴雪原生设置界面（v7-r002-b002，2026-12-05）

**用户要求**：不要 ADEv7 风格设置窗，改用暴雪原生界面注册，参照 ATTCollectionHistory。

- `Settings.lua` 重写：`Settings.RegisterVerticalLayoutCategory` + `RegisterAddOnSetting` + `CreateCheckbox` / `CreateSlider` / `CreateSliderOptions`，`Settings.OpenToCategory` 打开（依据 `ATTCollectionHistory.lua:791-823`、`Boussole_TrackerExt/Options.lua:81-98`）。
- 存档直连：`RegisterAddOnSetting` 第 4 参传 `ns.db.settings`、第 3 参传顶层键名，原生控件写入后 `ns.Setting()` 立即读到，无同步层。
- `Core.lua`：`/nre options` 改调 `ns.OpenSettings()`；`InitDB` 后调 `ns.RegisterSettings()`。
- 删除 17 个不再使用的 adeUtilKit 碎片（SettingsUI/Widgets/Metadata/IconTexture），embeds.xml 只留 `Locale.lua`——插件从 26 个 Lua 降到 9 个。

验证：9 Lua 语法通过；TOC/embeds 零缺失；三语 22 键一致、13 引用全覆盖。

## 弹出去重与 ATT 聊天对齐（v7-r002-b003，2026-12-05）

**用户反馈**：聊天只输出一条，弹出目标会显示不止一条。

**根因**：ATT 聊天用 `ReportedVignettes[guid]` 持久去重（`Vignette.lua:71,335,342`，仅 `/att reset-vignettes` 清空），每个 vignette GUID 只报一次；本插件原用 `kind:id` 作 key，且在弹窗移除/清屏/溢出时清 seen，导致同目标反复弹。另 `Data.Collect()` 每次全量扫描 `ActiveVignettes`，启动瞬间会把已存在条目全弹出。

**修复**：
- `Data.lua:87` entry.key 改用 `objectGUID`（回退 `vignetteGUID`），与 ATT 去重键一致；无 GUID 时回退 link。
- `Popup.lua` 的 `seen` 改为会话级持久：Remove/Clear/溢出都不清；新增 `P.MarkSeen(entries)` 用于启动时标记已有条目。
- `Core.lua` 加 `initialized` 标志：首次扫描只 `MarkSeen` 不弹，之后只弹新出现 GUID——与 ATT「启动时已有内容不算新发现」一致。

验证：9 Lua 语法通过；去重链 7 处引用核对；桩验证 MarkSeen/Show 行为通过。

## 触发链改为与 ATT 聊天同源（v7-r002-b004，2026-12-05）

**用户反馈**：弹出目标不显示；询问 ATT 如何触发聊天输出、输出什么。

**ATT 聊天机制（实证）**：
- `VIGNETTES_UPDATED` / `VIGNETTE_MINIMAP_UPDATED` → `UpdateVignette(guid)`（`Vignette.lua:404-412`）→ 赋值 `ActiveVignettes[type][id] = vignetteInfo`。
- `ActiveVignettes` 的 `__index` 元方法(:349-356) 为类型建带 `AlertMeta` 的子表；`AlertMeta.__newindex`(:325-348) 在**写入时**检查 `ReportContent` + `ReportedVignettes[guid]` 去重，再调 `AlertForVignetteInfo(info)`。
- 输出内容 `app.print(L.NEARBY, link)`(:321)：`waypointLink + 链接化名称 + summaryText`，其中 `summaryText = group.summaryText or GetProgressColorText(progress,total) or 收集/完成图标`(:306-315)。

**我方根因与修复**：
- 原 `Data.Collect()` 读 `ATTC.ActiveVignettes`——那张表由 ATT 元方法在写入时消费，我方只读到「已处理完」的结果，时序错位导致新目标漏弹/去重误判。
- 改为直接读 `C_VignetteInfo.GetVignettes()` + `GetVignetteInfo()`（与 ATT 事件同源，`Vignette.lua:368-430`），用 `gmatch` 解析 `objectGUID` 第 1/6 段得类型/ID，不依赖 WoW 专属 `string:split`。
- 过滤改为跟随 ATT 的 `GetTooltipSetting("Nearby:ReportContent"/"Type:<kind>"/"IncludeCompleted"/"IncludeUnknown")`，我方设置作为附加过滤（默认 true 不影响）。
- 保留 b003 的 GUID 持久去重 + 首次 MarkSeen。

验证：9 Lua 语法通过；加载零错误；桩模拟一个 Creature vignette 成功产出条目（key=GUID、name/kind 正确）。

## 严格匹配 ATT 聊天输出（v7-r002-b005，2026-12-05）

**用户要求**：ATT 聊天输出几条就显示几条，名称等信息对应。

**最终方案：挂钩 ATT 的 `app.print`**（`lib/Print.lua:9-11`）。
- ATT 聊天触发链：`VIGNETTES_UPDATED` → `UpdateVignette` 赋值 `ActiveVignettes[type][id]` → `__newindex`（`Vignette.lua:325-348`）检查 `ReportContent` + `ReportedVignettes[guid]` 去重 → `AlertForVignetteInfo` → `app.print(app.L.NEARBY, link)`（:321）。
- 输出 link 格式：`app:Linkify`（`Commands.lua:85-89`）= `|A:NPE_LeftClick...|a|Haddon:ATT:search:<type>:<id>|h|c<color>[<name>]|r|h` + `summaryText`；可选前置 `app:WaypointLink`（`Commands.lua:98-101`）。
- `Core.lua` 在 ATT 加载时 hook `ATTC.print`；首参等于 `app.L.NEARBY` 时调 `ParseATTLink` 解析出 name/type/id/text 并 `Popup.Show`，随后原样调用原 print。**条数、名称与聊天完全一致**。
- 删除 `Data.lua`（不再自行扫描 `ActiveVignettes`，避免元方法时序错位）；删除 Popup 的 `seen`/`MarkSeen`/`initialized` 自有去重——去重完全由 ATT 聊天侧保证。
- 插件从 9 个 Lua 降到 8 个。

验证：8 Lua 语法通过；加载零错误；桩模拟 ATT 输出 2 条 Nearby + 1 条非 Nearby，弹窗恰好 2 条，名称/类型/键全部正确。

## 进度文本与左右键修复（v7-r002-b006，2026-12-05）

**用户反馈**：弹窗显示「未完成」，未对齐聊天的 `6/8 (75.00%)`；左键 Pin、右键关闭失效。

**根因与修复**：
- 进度：`Core.ParseATTLink` 原来把 status 写死 `"incomplete"`。改为解析 ATT link 尾部 `|r|h` 之后的 summaryText（`Vignette.lua:315` 拼的 `" "..summaryText`），原文如 `6/8 (75.00%)`；Popup 显示时优先用该原文，无则回退「未完成」。
- 坐标：`|Hworldmap:mapID:x*10000:y*10000|h`（`Commands.lua:98-101`）解析出 mapID/x/y（除以 10000 还原比例），供 Pin 使用。
- 左右键失效：原按钮用 `SecureActionButtonTemplate` + `SetScript("OnClick")`，secure 环境吞掉右键。改为普通 `CreateFrame("Button", ..., "BackdropTemplate")`（Pin/关闭用的 `C_Map`/`C_SuperTrack` 非 protected，战斗中亦可调用），OnClick 正常触发。
- 左键 Pin：`C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(mapID,x,y))` + `C_SuperTrack.SetSuperTrackedUserWaypoint(true)`（ATT `Vignette.lua:35-42` 同款）；右键 `P.Remove` 关闭。

验证：8 Lua 语法通过；桩解析出「强化的阿杉 / 6/8 (75.00%) / mapID=84」；桩触发 OnClick 左键 Pin、右键关闭均通过。

## 全量重构：复刻 SilverDragon 两面板（v7-r002-b007，2026-12-05）

**用户决策**：不做 3D 模型，其余全量复刻；忽略名单自建存档；清单面板用 `/nre list` + 小地图/Addon 图标，可选自动弹出；ATT 会装、SilverDragon 不装；尽量用 ATT 机制与暴雪原生材质。

**点击失效根因**：anchor 与弹窗是 UIParent 的兄弟帧且完全重叠，anchor 开 `EnableMouse(true)`+`RegisterForDrag` 吞掉所有鼠标——「能拖动、点击/右键全失效」正由此解释。修复：anchor 改 `EnableMouse(false)` 纯定位点，拖动由弹窗自身 OnMouseDown/Up 调 `StartMoving`（SilverDragon popup.lua:570-591 同款）。

**新结构**：Core（hook + 命令）、Data（link 解析/ATT group 查询/忽略/Pin）、Popup（目标信息面板）、List（清单）、Minimap（小地图+Addon Compartment）、Settings、Locales、Libs。从 8 个 Lua 增至 11 个。

**目标信息面板**：`SecureActionButtonTemplate + SecureHandlerShowHideTemplate`，左键 `/cleartarget /targetexact` 宏、右键 `/click CloseButton`（`_onclick` 中右键忽略后隐藏）；元素含大理石底图+Atlas 图标、团队标记、战利品图标+勾+计数、备注图标、死亡叉、标题/来源/状态、关闭按钮、glow/sheen、渐显动画；队列/堆叠/停留/悬停暂停/战斗中延迟/忽略过滤。修饰键：Shift 聊天链接、Ctrl Pin、Alt 拖动。

**清单面板**：`WowScrollBoxList` + `MinimalScrollBar` + `CreateDataProvider`（依据 Blizzard_AchievementUI.lua:781-794）；条目左键目标宏、右键移除、Ctrl Pin、Shift 链接、悬停 tooltip；`/nre list`、小地图按钮左键、Addon Compartment、`/nre clearlist`。`listAutoShow` 可选自动弹出。

**Pin/忽略**：Pin 走 `C_Map.SetUserWaypoint` + `C_SuperTrack.SetSuperTrackedUserWaypoint(true)`（ATT Vignette.lua:35-40 同款）；忽略名单自建 `db.ignored`（ATT 的 Ignored 表是 local 无公开 API）。

**材质**：可确认的原生 Atlas（loottoast-glow/sheen、BonusLoot-Chest、pvpqueue-conquestbar-checkmark、Waypoint-MapPin-ChatIcon）；查不到的 sniper_shot-icon / XMarksTheSpot / profession 用 common-icon-delete / Waypoint-MapPin-ChatIcon 替代。

验证：11 Lua 语法通过；TOC/embeds 零缺失；三语 32 键一致、24 引用覆盖（`at.L.NEARBY` 为 ATT 侧非本地键）；完整加载桩零错误，link 解析（强化的阿杉 / 6/8 (75.00%) / mapID=84 / npc）与 hook 弹窗均通过。

## 面板样式调整（2026-12-05）

- **目标信息面板**：移除 `loottoast-glow` / `loottoast-sheen` 两个 ADD 混合纹理（黄色高亮框来源）；改为手绘图结构——灰色底 `{0.55,0.55,0.57,0.95}` + 1px 黑边、左侧白底黑边图标框、黄色名称 `{1,0.92,0.25}`、白色信息、白色种类、右上原生红X。
- **最近发现清单**：对齐 SilverDragon_History Modern look（`looks/modern.lua:8-24`）——黑底 50% + 1px 黑发丝边、24×24 左上图标、居中标题、28px 标题栏、右上 `128-RedButton-Delete/Refresh` 红按钮；行用 `InsecureActionButtonTemplate` + `SetElementExtent(ROW_H)`，滚动条 `SetHideTrackIfThumbExceedsTrack(true)`。

验证：11 Lua 语法通过；加载桩 11 文件零错误，弹窗与清单构建成功。

## 面板与 tooltip 全面调整（2026-12-06）

- **tooltip 三段式**（Data.SetTooltip）：① ATT 首行项信息（awp 补丁 / npcID·objectID / __type / SourceSearcher 来源 / g 包含），无按键；② Pin 坐标 `<地图名>(<地图ID>) x,y`；③ 仅目标面板的按键说明每项一行（Popup 传 true，List 传 false）。
- **目标信息面板根因**：`b.close` 在文字创建时还未赋值（:138/:145/:151 引用 nil 锚点），导致字体串被压缩不可见，看似「背景盖住文字」——已把 close 创建前移到 iconFrame 之后。Shift 改为打开 ATT 窗口（CreateMiniListForGroup）；面板右键走独立 HideButton 只关闭不忽略；关闭按钮 `_onclick` 右键忽略。
- **清单面板**：滚动区右侧留 18px，滚动条移入面板内（修溢出）；图标改 TOC IconAtlas；右上清空用 `128-RedButton-Delete`、去关闭按钮；新增最小化（`128-RedButton-Minus`，清空左侧）、增长方向（down/up，改锚点）、右下拖动改尺寸、动态高度（`min(#entries*ROW_H+HEADER_H, listHeight)`）、有新发现自动展开。位置/尺寸/折叠状态存 settings。
- **小地图**：父级从 UIParent 改为 Minimap（adeMinimapPlus 只扫描小地图容器直接子帧，Scan.lua:57-64），图标改 TOC IconAtlas。
- **忽略清单**：设置页新增 EditBox + 添加按钮 + 可点击删除的键列表，存 db.ignored。

验证：11 Lua 语法通过；三语 54 键齐平、42 引用零未定义；加载桩 11 文件零错误；tooltip 三段输出、ATT 窗口打开、忽略增删均通过。

## 面板与小地图微调（2026-12-06）

- **清单尺寸拖拽失效**：原 `RegisterForDrag + StartSizing` 与父级拖动冲突，且 OnDragStop 里 `ApplyCollapsed()` 把高度压回内容高度。改为 OnMouseDown/Update/Up 手动计算尺寸、保存 listWidth/listHeight，并加 `manualSized` 标志——手动调整后 ApplyCollapsed 不再压回高度（折叠/展开恢复存档高度）。
- **目标信息面板**：背景由灰色 0.55 改纯黑 0.8（用户要求）。
- **小地图图标**：改为传统样式——`MiniMap-TrackingBorder` 圆形边框（54×54）+ 20×20 图标 + `UI-Minimap-ZoomButton-Highlight` 悬停高亮，按钮 32×32，无方形按钮底（ADE !adeUtilKit/MinimapButton.lua:20-33 同款）。

验证：11 Lua 语法通过。

## 设置报错与面板细节（2026-12-06）

- **设置报错根因**：`layout:AddInitializer(function(frame)...end)` 传裸函数，暴雪 `CategoryList.lua:86`/`SettingsList.lua:143` 会对 initializer 做 `:IsNewTagShown()`/`:ShouldShow()` 索引而报 `index a function value`。改为 `CreateSettingsButtonInitializer` 打开独立忽略清单窗口（EditBox + 添加按钮 + 可点击删除列表）。
- **目标信息面板**：进度（ATT `Modules.Color.GetProgressColor`+`Colorize` 动态色）在上、黄字名称在下。
- **清单条目两行**：左列黄字名称 + 动态色进度，右列发现时间（HH:MM）+ 常规坐标；字体 `SetTextHeight(9)`（原约 13，缩小 1/3）；斑马纹 `bg:SetVertexColor` 交替。
- **清单打开刷新**：Toggle/Open 打开时都调 Rebuild（此前 Add 时无 win 跳过重建，导致未打开期间的新条目不显示）。
- **复合去重**：uid = key + name + 坐标 + time，同名称不同时间/坐标各自成条。
- **交互**：左键 Pin、Ctrl+左键经隐藏 secure 按钮 target、Shift+左键 ATT 窗口、右键移除；tooltip 追加清单专用操作提示。
- **resize 根因**：SD/暴雪用 `Button + OnMouseDown → StartSizing + OnMouseUp → StopMovingOrSizing`（`PanelResizeButtonTemplate` 同款），不用 RegisterForDrag——父帧 `OnDragStop` 的 StopMovingOrSizing 会掐断 sizing。已改为 SD 同款 + SetResizeBounds + 三纹理 SizeGrabber。
- **坐标**：常规值 `x*100` 保留 1 位（SD module.lua:735-737 同款）；地图 ID 显示开关 `showMapID` 同步 tooltip 与清单。

验证：11 Lua 语法通过、三语 61 键齐平、50 引用零未定义；加载桩断言 AddInitializer 全为 table、11 文件零错误；坐标/动态色/uid/静态项全部通过。

## 设置断言报错与小地图图标消失（2026-12-06）

- **报错1**：`CreateSettingsButtonInitializer(name, buttonText, buttonClick, tooltip, addSearchTags, ...)` 的第 5 参 `addSearchTags` 有 `assert(addSearchTags ~= nil)`（`Blizzard_SettingControls.lua:1045`）；原调用只传 4 参 → assertion failed。已补第 5 参 `false`。
- **报错2**：`Settings.CreateDropdown(category, setting, options, tooltip)` 的 `options` 必须是**函数**（内部 `optionsFunc()`，`Blizzard_Settings.lua:526`）；原传 `listGrowValues()` 的返回 table → `attempt to call a nil value`。已改传函数本身 `listGrowValues`。
- **小地图图标消失根因**：两处报错都发生在 `ns.RegisterSettings()`（Core.lua 的 ADDON_LOADED 链：`InitDB → RegisterSettings → Popup.Init → List.Init → Minimap.Init`）。异常中断了整条链，`Minimap.Init()` 从未执行——图标配置本身无误。修复设置报错后链恢复。

验证：桩模拟两个真实断言均通过；11 Lua 语法通过。

## 设置控件与目标面板显示（2026-12-06）

- **Dropdown 报错/点击无反应**：optionData 必须带 `controlType = Settings.ControlType.Radio`（`Blizzard_Settings.lua:526-551` 的 Radio 分支），否则 `assertsafe(false, "Unhandled control type nil")` 且无选项。已给两个选项加 Radio。
- **Slider 右侧无数值**：`options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, fn)`（`Blizzard_ImplementationReadme.lua:139` 同款）。已加。
- **目标信息面板不显示根因**：`P.Show` 把整框 alpha 全押在 AnimationGroup 上（`SetAlpha(0) → animIn:Play()`），动画未播/被停则整框永久透明；SD popup.lua:600 是主体恒 `SetAlpha(1)`、渐显只作用于子元素。已改为：主体恒 alpha=1，Alpha 动画 `SetTarget(child)` 作用于 iconFrame/icon/title/status/source/close。另把 `PLAYER_REGEN_ENABLED` 注册从 ADDON_LOADED 链移到模块加载期（独立 combatFrame），避免链中断导致 pendingCombat 永不 flush。
- **清单行布局**：左右两行都改为紧凑垂直居中（首行 y=-8、次行 -8-TEXT_H-1），消除右侧两行间距过大。

验证：11 Lua 语法通过；桩断言 slider formatter + dropdown controlType 全通过；Popup 显示修复静态验证全通过。

## 描边/ATT 窗口/锚点面板/增长方向（2026-12-06）

- **字体描边选项**：`Data.ApplyFontOutline(fs)` 用 `GetFont()`+`SetFont(font,size,"OUTLINE")`；Popup/List 的 FontString 创建后统一应用，由 `fontOutline` 设置控制。
- **清单左侧文本位置**：首行/次行均改为 TOPLEFT 锚点、垂直紧凑（y=-8 与 -8-TEXT_H-1），与右侧对齐。
- **下拉选项文本不显示**：`CreateDropdownButton` 用 `optionData.label` 做标题、`text` 做元素文本（`Blizzard_Settings.lua:498-503`），必须同时提供（CreateTextContainerData:243 两者同值）。已给两个方向的选项都加 label。
- **Shift+左键打不开 ATT 窗口**：原因①Shift 按下时 ATT 的 SetItemRef hook 走「插入聊天链接」分支（`Commands.lua:56-60`）不开窗；②`GetLinkReference` 的 ShortCache group 缺 parent/hash 链。改为复刻 hook 内部：`SetSkipLevel(2)` → `GetCachedSearchResults(SearchForLink, cmd, nil, {IgnoreCache=true})` → `SetSkipLevel(0)` → `CreateMiniListForGroup`。
- **位置调整改锚点面板**：去掉弹窗 Alt+点击拖动；锚点改为可见面板（蓝色半透明+提示文字），默认隐藏，由设置页「调整位置」按钮 `P.ToggleAnchor()` 开关；拖动锚点调 `SaveAnchor()`+`Reflow()`。
- **目标信息增长方向**：`popupGrow`（up/down）控制 Reflow 堆叠方向；清单与弹窗共用 growValues 选项生成。

验证：11 Lua 语法通过、三语 66 键齐平、零未定义；加载桩 11 文件零错误，两 dropdown 断言、ATT 窗口打开、锚点切换全通过。

## 锚点面板报错与拖动失效（2026-12-06）

- **报错 root cause**：`EnsureAnchor()` 的 OnDragStop（:48）与右键 OnMouseDown（:52）调用 `SaveAnchor()`，但 `SaveAnchor` 用 `local function` 定义在 EnsureAnchor 之后（:62），闭包捕获的是赋值前的 nil upvalue → `attempt to call a nil value`。已加 `local SaveAnchor` 前向声明并改为 `SaveAnchor = function()` 赋值（同 Reflow 的处理）。
- **弹窗显示时锚点拖动失效**：弹窗无 SetFrameStrata，默认 MEDIUM 与锚点同级；两者都以 CENTER 锚在同位置重叠，后创建的弹窗盖住锚点，鼠标命中弹窗。已给锚点设 `TOOLTIP` strata + frameLevel 100，确保弹窗显示时锚点仍可拖动。

验证：11 Lua 语法通过；前向声明/层级/右键锁定静态验证全通过。

## 关闭按钮 tooltip 与右键忽略（2026-12-06）

- **面板 tooltip 清理**：移除已无效的 `TT_OP_DRAG`（Alt 拖动已删）与 `TT_OP_BTN_CLOSE`（已移到关闭按钮 tooltip），保留左键目标/右键关闭/Ctrl Pin/Shift ATT。
- **关闭按钮右键失效根因**：close 是 secure 按钮（`UIPanelCloseButtonNoScripts,SecureHandlerClickTemplate`），但**没有显式 `RegisterForClicks`**——默认只响应左键，右键不触发 `_onclick`（项目规则：12.x secure 按钮必须显式 RegisterForClicks）。已加 `RegisterForClicks("LeftButtonUp", "RightButtonUp")`。
- **关闭按钮 tooltip**：新增 OnEnter/OnLeave，显示「左键：关闭 · 右键：忽略此 ID」。
- **右键忽略**：用 ID（key=`npc:12345`）而非名称（名称可重复/改名失效，ID 唯一稳定，且忽略清单说明就是键名如 npc:12345）；同时 `ns.List.Remove(e)` 同步移除清单条目、`P.Clear()` 关闭所有目标面板。左键仍只关闭当前面板。

验证：11 Lua 语法通过、三语 66 键齐平；关闭按钮 clicks/tooltip/忽略逻辑静态验证全通过。

## 对齐 SD 战斗队列机制（2026-12-06）

- **用户反馈纠正**：当前并非「战斗中全部跳过」——`P.Show` 战斗中入 `pendingCombat`，脱战 `PLAYER_REGEN_ENABLED → FlushCombat` 补显（与 SD queue.lua 同构）。真正差异是 `HideWhenPossible` 战斗中 `btn:SetAlpha(0)` **瞬间抹掉已显示面板**，而 SD popup.lua:454-462 战斗中只置 `waitingToHide=true` 标记、保持显示到自然淡出（alpha 归零来自淡出动画），真正 Hide 推迟到脱战。
- **修复**：①`HideWhenPossible` 战斗中只打帧标记、不 SetAlpha；②`FlushCombat` 遍历 stack/pool 中带标记的帧统一 Hide；③补显改 LIFO（`table.remove(pendingCombat)` 尾部取，SD queue.lua:75）；④入队按 ID（key）在 pendingCombat 与 stack 去重（SD queue.lua:51-62）+ 清 `entry.unit`（SD queue.lua:66）。

验证：11 Lua 语法通过；6 项战斗机制静态验证全通过。

## 清单持久化（2026-12-06）

- **根因**：`entries` 是纯内存表，从未写入 SavedVariables，重载必然清空。
- **实现**：`SaveList()` 把每条 entry 的可序列化标量字段（link/uid/key/name/status/kind/mapID/worldX/worldY/id/searchLink/time）写入 `ns.db.list`（TOC SavedVariables `ATTNEARBYREPORTEXT_DB`）；`LoadList()` 在 `List.Init()` 中用 `Data.ParseLink(saved.link)` 重建 entry 并覆盖原 time/uid 等动态字段，再按 `listMax` 截断。Add/Remove/Clear 均调用 SaveList；Remove 同时按 key 或 uid 匹配。
- **验证**：桩模拟保存→重载（改 time）→恢复，名称/原时间/坐标/uid 全部正确还原；11 Lua 语法通过。

## 名称/进度命名歧义核查（2026-12-06）

- 核查结论：全仓 title/status/name 赋值点逐一核对，没有把名称和进度赋反。Data.lua 的 name=名称、status=进度文本正确；List/Popup 都是 title 接 name、status 接 StatusText，语义一致。
- 唯一错位：Popup 的上下位置与变量名/清单相反（原 title 名称在下、status 进度在上，源于此前的位置对调要求），与清单及 ATT 聊天输出的顺序相反，造成歧义感。已恢复为名称在上、进度在下。
- 彻底消歧：控件变量重命名 title→nameText、status→progressText（Popup/List），与数据字段 entry.name/entry.status 一一对应；win.title（窗口标题）保持不变。

验证：11 Lua 语法通过，重命名零残留。

## 忽略关闭范围、忽略清单名称、清单显示状态（2026-12-06）

- 定位：用户已手动调整好目标面板文本定位（名称下、进度上），本次未改动。
- 右键忽略关全部：DoIgnore 原调 P.Clear() 关掉所有面板，导致点一条关全部。改为 HideWhenPossible(self) 只关被点这一条；左键 RequestHide 本就只关当前，无隐患；P.Clear() 已无调用（仅保留函数定义）。
- 忽略清单显示：新增 Data.GetIgnoredName(key) 从持久化清单按 key 查 name，Settings 忽略行改为 key + 名称。
- 清单显示状态持久化：Toggle/Open/Close 写 ns.db.listVisible，List.Init 读取并在为 true 时 BuildWindow+Rebuild+Show，重载后恢复显示状态。

验证：11 Lua 语法通过；忽略名称显示、状态持久化、定位保持不变均通过。

## 忽略名称自登记与面板重排（2026-12-06）

- 忽略清单显示名称：改为忽略清单自登记——SetIgnored(key,value,name) 把名称写入 db.ignoredNames[key]，GetIgnoredName 从该表读；不再依赖持久化清单（清单清空后仍可显示名称）。DoIgnore 传 e.name。
- 逐个关闭后面板错位根因：RequestHide/DoIgnore 只 HideWhenPossible 隐藏帧，未从 stack 移除，Reflow 仍把隐藏帧算作堆叠起点，新面板锚到隐藏帧上。新增 RequestHidePanel(b)：从 stack 移除 + 淡出 + Release + Reflow，剩余面板重新以锚点为起点；P.Remove 复用之。

验证：11 Lua 语法通过，忽略自登记/关闭重排静态验证全通过。

## 清单动态高度替代最小化（2026-12-06）

- 用户指出设置项「最小化清单」不符需求（那是收起成标题栏），要的是「清单动态高度」：条目累积高度小于调整后高度时，依条目累积高度显示。
- 根因：ApplyCollapsed 在 manualSized=true（拖动过尺寸）时直接固定高度，动态高度失效。
- 修复：新增 listDynamicHeight（默认 true）替换设置页的 listCollapsed；ApplyCollapsed 动态高度始终生效——min(max(条目累积高度, 最小行高), listHeight)，调整后的高度仅作上限；清理死代码 manualSized。最小化仍由标题栏按钮控制，不再暴露到设置页。

验证：11 Lua 语法通过、三语 67 键齐平、动态高度逻辑静态验证全通过。

## 设置项三分组重排与拆分（2026-12-06）

- 按用户指定顺序重排为三组：①附近内容报告设置（小地图图标/发现生物/宝藏/已完成/未知、位置中显示地图ID、忽略清单）；②弹出提示面板（启用弹出式目标信息面板、显示时长、最大堆叠数、面板缩放、提示增长方向、文字描边、调整位置）；③最近发现清单（启用发现清单、显示最大条目数、自动打开、动态高度、清单增长方向、文字描边）。
- 文案按用户映射更新三语（72 键齐平）。
- 描边拆分：fontOutline → popupFontOutline / listFontOutline，Data.ApplyFontOutline(fs, key) 按各自设置读取；Popup/List 分别传键。
- 新增 listEnabled（启用发现清单），在 List.Add 判断；面板缩放 scale 同时作用于锚点面板（Reflow 中 EnsureAnchor():SetScale(scale)）。

验证：11 Lua 语法通过、三语 72 键齐平零未定义、设置注册桩通过。

## 预览/锚点状态机与清单尺寸（2026-12-06）

- 清单默认宽高=最小值：LIST_W/LIST_H 与 MIN_W/MIN_H 均改为 240/140。
- 设置按钮：选项标题保持「调整位置」，按钮文案改「显示锚点」；新增一行空标题 +「显示预览」按钮。
- Popup 双正交状态 previewOn/anchorOn：先点显示预览只显示 N 个预览帧；先点显示锚点只显示锚点面板；两者都开时锚点位 i=1 预览被锚点面板替换、其余预览保留（i=2..N，按 popupGrow 排布）；再次点击任意按钮只取消该按钮状态。预览帧为非 secure 静态 Frame（无点击/拖动），示例文本「名称示例」+「36/86 (41.86%)」，数量按 maxStack。
- 锚点右键隐藏时同步 anchorOn=false 并重刷；scale 通过 Settings.SetOnValueChangedCallback 即时重刷锚点/预览。

验证：11 Lua 语法通过、三语 75 键齐平；加载桩验证四步状态切换正确。

## 预览/锚点真正叠加与预览右键关闭（2026-12-06）

- 用户反馈：两者都点时未叠加——根因是 RefreshPreview 用 `not anchorOn or i ~= 1` 刻意隐藏锚点位 i=1 预览（替换语义）。
- 修复：改为真正叠加——锚点也开时 prev 起点为锚点面板 a，第 1 个预览从锚点外侧按 popupGrow 起堆，N 个预览全部显示；锚点面板同时显示。预览帧独立右键关闭（dismissed 标记，RefreshPreview 尊重），再次点「显示预览」从关→开时清空 dismissed 恢复。

验证：11 Lua 语法通过；叠加/右键关闭/恢复静态验证与加载桩通过。

## 文字描边三态（2026-12-06）

- 两个面板的文字描边从布尔开关改为三态下拉：无(none)/细描边(outline, OUTLINE)/粗描边(thick, THICKOUTLINE 原生 flag)。
- Data.ApplyFontOutline(fs,key) 按 none/outline/thick 映射 flag；默认值改为字符串 outline；Settings 用 addOutlineDropdown 生成两个 dropdown，三语新增 OUTLINE_NONE/THIN/THICK。

验证：11 Lua 语法通过、三语 78 键齐平零未定义、描边三态映射验证通过。

## 战斗中被保护函数报错（2026-12-06）

- 报错：ADDON_ACTION_BLOCKED `ATTNearbyReportExtPopup2:Show()`，调用链 UIFrameFade → UIFrameFadeOut（Popup.lua:439）→ P.Remove（:502）→ StartTimer OnUpdate（:456）。
- 根因：`UIFrameFadeOut` 的 fade manager 内部会调 `frame:Show()`（FrameUtil.lua:362），弹窗是 secure 按钮，战斗中 Show 受保护。`RequestHidePanel` 无条件调 UIFrameFadeOut（含计时器超时路径），战斗中触发保护。
- 修复：RequestHidePanel 战斗中跳过 UIFrameFadeOut/C_Timer，改走 HideWhenPossible 标记并把帧压入 combatRelease；FlushCombat 脱战后统一 Release 回池。

验证：11 Lua 语法通过；战斗分支跳过 fade 的静态验证通过。

## 战斗中被保护函数报错（List.lua targetBtn，2026-12-07）
- 报错：`ADDON_ACTION_BLOCKED ATTNearbyReportExtListTarget:SetAttribute()`，调用链 Data:Insert → Rebuild → ScrollBox InvokeInitializer → RefreshLine（List.lua:85）。
- 根因：`win.targetBtn` 是 `SecureActionButtonTemplate`，RefreshLine 每次行初始化都调 `SetAttribute("macrotext", ...)`；战斗中该操作受保护（与 Popup.lua 的 Show 报错同类）。行本身是 `InsecureActionButtonTemplate`，其 `:88-89` 的 SetAttribute 不受保护。
- 修复：战斗中把宏文本暂存 `pendingTargetMacro`，脱战（PLAYER_REGEN_ENABLED）后补设并清空。非战斗路径不变。
- 验证：11 Lua 语法通过、5 项逻辑静态验证通过。

## 战斗中 Release 延时回调受保护函数报错（v7-r002-b008，2026-12-08）

- 报错：`ADDON_ACTION_BLOCKED` `ATTNearbyReportExtPopup1:ClearAllPoints()`，调用链 `C_Timer.After(0.22, Release)`（Popup.lua:453）→ Release（:413）→ `ClearAllPoints`（:415）；locals 中 `waitingToHide=true` 印证回调在战斗中触发。
- 根因：`RequestHidePanel` 非战斗分支注册 0.22s 延时回收；淡出期间进入战斗后，回调里的 `Release` 仍对 secure 弹窗执行受保护的 `ClearAllPoints`(:415) 与 `SetAttribute`(:418)。此前三次同类修复只覆盖 fade 路径与 OnEnter 路径，遗漏了这条延时回调。
- 修复：`Release` 开头加 `InCombatLockdown()` 守卫——战斗中只标记 `waitingToHide` 并把帧压入 `combatRelease`，直接 return；脱战后由 `FlushCombat` 统一回收（此时非战斗，受保护操作合法）。与 `RequestHidePanel` 战斗分支(446-450)同款策略，且与既有 `combatRelease` 入队路径互斥，不会重复回收。
- 验证：`lupa` Lua 5.4 语法编译通过；战斗中 `Release` 守卫分支静态复核（ClearAllPoints/SetAttribute 均在守卫之后）通过。

## 战斗中 UIFrameFadeIn 报错（2026-12-07）
- 报错：`ADDON_ACTION_BLOCKED ATTNearbyReportExtPopup1:Show()`，调用链 UIFrameFade(mode=IN) → Popup.lua:383 OnEnter。
- 根因：与上一条淡出（OUT）同类——`UIFrameFadeIn` 的 fade manager 也调 `frame:Show()`，secure 弹窗战斗中受保护。之前只修了 RequestHidePanel 的 FadeOut，遗漏了 OnEnter 的 FadeIn。
- 修复：OnEnter 战斗中直接 `self:SetAlpha(1)`（alpha 不受保护），非战斗保留 0.1s 淡入动画。
- 验证：11 Lua 语法通过、3 项逻辑静态验证通过。

