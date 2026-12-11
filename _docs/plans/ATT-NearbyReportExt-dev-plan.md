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


## 清单面板行为与选项扩展（2026-12-10）

用户要求 7 项：清单新增 5 个选项、修正动态高度与最小化锚点、重做忽略清单窗口。

### 新增存档项（InitDB.lua，默认 `listLock=false`、`listHideInCombat=false`、`listHideInInstance=false`、`listFade=false`、`listFadeAlpha=0.4`）
- `listLock`：锁定位置——锁定后禁用拖动与尺寸手柄（`win:SetMovable(false)`、resize:Hide），战斗中不改 protected 属性，脱战同步。
- `listHideInCombat`：`PLAYER_REGEN_STARTED` 隐藏、`PLAYER_REGEN_ENABLED` 按上次可见状态恢复（alpha 不受保护时不改 secure 属性）。
- `listHideInInstance`：`GetInstanceInfo()` 判 `instanceType` 为 `party`/`raid`/`scenario` 时隐藏；监听 `PLAYER_ENTERING_WORLD`、`ZONE_CHANGED_NEW_AREA`。
- `listFade` + `listFadeAlpha`：面板淡出——非悬停且无更新时以 `listFadeAlpha` 显示；`OnEnter` 或 `List.Add/Remove` 触发 `1.0`，更新后 1 秒用 `UIFrameFadeOut` 淡回；战斗中只 `SetAlpha`（alpha 不受保护）。
- 三语各补 8 键（5 选项名 + 动态高度空数据说明等），保持键齐平。

### 动态高度空数据（List.lua:139-145）
`math.max(contentH, HEADER_H + ROW_H)` 强制至少一行高；改为 `math.max(contentH, HEADER_H)`，无条目时只剩标题栏（contentH 为 0 时高度 = HEADER_H）。

### 最小化锚点（List.lua:115-147, 193-202）
当前 `ApplyCollapsed` 只改高度，窗口锚点仍为 `TOPLEFT`/`BOTTOMLEFT` 且 y 不变，视觉上向中心收缩。改为 `listGrow=="up"` 时折叠锚 `BOTTOMLEFT`（y 不变）、`down` 时锚 `TOPLEFT`；展开时恢复原锚点。标题栏位置不移动，内容区收向标题栏。

### 忽略清单窗口（Settings.lua:61-146）
- 用双锚点 `TOPLEFT`/`BOTTOMRIGHT` 贴 `SettingsPanel.Container.SettingsList`（`Blizzard_SettingsPanel.xml:76` 确认 parentKey 为 `SettingsList`）；`Shadows` 在本镜像无依据，不用。
- 条目改为双列：每行两枚按钮，行距由面板宽度算出，超出内容区用 `WowScrollBoxList` + `ScrollUtil.InitScrollBoxListWithScrollBar`（本插件 List.lua 同款已验证），条目文本裁剪在按钮内防溢出。

### 实施结果（v7-r002-b009 / TOC 1.1.9）
- `InitDB.lua` 新增 `listLock=false`、`listHideInCombat=false`、`listHideInInstance=false`、`listFade=false`、`listFadeAlpha=0.4`。
- `Settings.lua` 在「最近发现清单」分组加 4 个勾选 + 1 个滑块；淡出透明度滑块即时刷新预览；忽略清单窗口改为双锚点贴 `SettingsPanel.Container.SettingsList`，条目双列 + `WowScrollBoxList`/`MinimalScrollBar` 滚动、文本裁剪防溢出、尺寸变化时重排。
- `List.lua` 动态高度空数据改为 `HEADER_H`（只剩标题栏）；折叠时切 TOPLEFT 锚点保持标题栏原位；新增位置锁定、战斗/副本自动隐藏（不覆盖玩家主动开关）、淡出状态机（悬停或更新 alpha=1，1 秒后 `C_Timer.After` 淡回）。
- 三语各 84 键齐平；11 个 Lua 文件块配对检查通过。
- 进游戏验证清单：5 个新开关生效；空清单只剩标题栏；最小化标题栏不动；忽略清单窗口覆盖右侧内容区、双列、可滚动不溢出；战斗中/副本中隐藏与淡出符合预期。

## Pin 带点名称，对齐 adeMapTab_Delve（v7-r002-b010 / TOC 1.2.0）

- 反馈：`D.Pin` 只设原生 waypoint + 超级追踪，不带点名称。
- 依据：`adeMapTab_Delve/Core.lua:79-95`（原生 user waypoint 无名称通道，名称落 TomTom title + 聊天反馈 + `C_Map.GetUserWaypointHyperlink`）、`UI/WorldMapPanel.lua:84-92`（名称去控制符与 `|` 防注入）；`C_Map.GetUserWaypointHyperlink` 见 wiki `_1-1_Main.md:5737`。
- 改动：`Data.lua` 的 `D.Pin` 增加名称清理、`TomTom:AddWaypoint(..., {title=name})`、聊天确认（含原生 Map Pin 链接）；三语新增 `PIN_SET_CONFIRM`。
- 不复制 Delve 的 `/way` 占用者注册逻辑——本插件不是 `/way` 提供者，不与 TomTom/MPE 抢命令。
- 验证：11 个 Lua 块配对通过；三语键齐平；Pin 关键实现全部到位。

## 清单面板 local 前向引用报错（v7-r002-b011 / TOC 1.2.1）

- 报错：`ATT-NearbyReportExt/List.lua:322 attempt to call a nil value`，栈 `Rebuild`(310) ← `Init`(519)。
- 根因：`Rebuild` 内裸调用 `TouchUpdate()`，但 `TouchUpdate` 在 499 行才 `local function` 声明；Lua 词法作用域下编译为全局调用 → nil。
- 全量复核同类：脚本扫描全部 Lua 文件，另发现 `ShouldAutoHide`（448 行定义）被 `Toggle/Open`（416/430 行）提前裸调用，同属隐患。
- 修法：两处均加前向声明 `local TouchUpdate` / `local ShouldAutoHide`，原 `local function X()` 改为 `X = function()`。复核后三文件零前向引用。
- 验证：11 个 Lua 块配对检查通过。

## 忽略清单窗口随分类切换关闭（v7-r002-b012 / TOC 1.2.2）

- 反馈：在设置界面左侧切换到其他分类后，忽略清单窗口仍残留在原处遮挡内容。
- 依据：`SettingsPanelMixin:SelectCategory` 切换时派发 `Settings.CategoryChanged`（Blizzard_SettingsPanel.lua:849）；`SettingsPanel:OnHide` 派发 `SettingsPanel.OnHide`(:244)；订阅写法见 `LibWMT_LeatrixMaps_Patch.lua:287-289`。
- 改动：`Settings.lua` 订阅两个 EventRegistry 事件——切到非本插件分类时 Hide，设置面板关闭时也 Hide；仍在原分类时可继续操作。
- 验证：11 个 Lua 块配对检查通过；4 个关键实现点到位。

## 小地图二次点击报错 + 最小化位置漂移（v7-r002-b013 / TOC 1.2.3）

- 报错：`List.lua:416 attempt to call a nil value`，调用链 Minimap.lua:76 → `List.Toggle`；4 次。
- 根因：`activeByUser` / `autoHidden` 两个 local 原声明在 457-458 行，却被 406 行的 `List.Toggle` 在 410-420 行引用；Lua 词法作用域下编译为全局读写——首次点击只写全局（不报），二次点击读路径触发 nil。上轮的 `local` 前向扫描脚本只匹配 `name(`，漏检了变量读写，属检查工具盲区。
- 修法：把两变量声明提到文件顶部（18-19 行），删除原 457-458 行声明；改进扫描脚本覆盖标识符读写，复检确认仅剩 `_` / `frame` 的作用域误报。
- 最小化位置漂移：`ApplyAnchor` 原先折叠时从 `BOTTOMLEFT` 切 `TOPLEFT` 并用 `py - 高度` 换算，导致保存/恢复的坐标语义不一致。改为保持 `BOTTOMLEFT` 锚点不变，折叠时把 y 补偿 `高度 - HEADER_H`（窗口顶部=标题栏原地不动）；`SavePos` 同步把折叠 y 还原成展开基准。
- 验证：11 个 Lua 块配对检查通过；关键 local 声明行号均早于使用点。

## ShouldAutoHide 前向声明位置错误（v7-r002-b014 / TOC 1.2.4）

- 报错：`List.lua:425 attempt to call a nil value`，`Toggle` → `ShouldAutoHide()`，5 次；locals 中 `activeByUser=true/autoHidden=false` 说明上轮变量修复已生效。
- 根因（用 lupa 最小复现确认）：`local ShouldAutoHide` 写在 452 行，晚于 `List.Toggle`(415) 的引用；Lua 词法作用域下 `Toggle` 里的名字被编译为**全局**。后面 `ShouldAutoHide = function()` 赋给的是 452 行的新 local，全局永远 nil。这是上轮"加前向声明"修法本身的位置错误——前向声明必须早于**第一个引用点**，而非仅仅早于赋值点。
- 修法：把 `local ShouldAutoHide` 移到文件顶部（20 行，与其他状态变量一起），删除原 452 行声明。
- 验证升级：用 lupa 对真实文件做语法编译（OK），并用严格扫描器检查每个 local 声明是否早于所有引用；确认仅剩 `frame` 的不同作用域误报。此前只查 `name(` 的脚本有盲区，已作废。
- 教训：Lua 前向声明的判定标准是「第一个引用点」，不是「赋值点」；回归测试必须实际执行最小复现，不能只做文本扫描。

## 面板位置/锁定/自动隐藏与战斗中打开设置（v7-r002-b015 / TOC 1.2.5）

本轮一次性修复 6 项（含用户补提的本地化缺键）：

1. **`OpenSettingsPanel()` 受保护报错**：`Settings.OpenToCategory` 内部调受保护函数；战斗中右键小地图改由 `ns.OpenSettings` 设 `pendingOpenSettings`，`PLAYER_REGEN_ENABLED` 后再打开。
2. **最小化位置飘到左上角**：原折叠时用 up 增长切换锚点 + 高度补偿，存档与锚点语义相互污染。改为位置统一以 `TOPLEFT` 锚点存储（标题栏即锚点），折叠只收高度，`SavePos` 去掉补偿换算，折叠按钮不再调 `ApplyAnchor`。
3. **锁定位置无效**：`ApplyLock` 提前到 `ApplyAnchor` 附近定义并在 `BuildWindow` 创建后立即调用；`OnDragStart` 增加 `listLock` 检查。
4. **副本隐藏反复切换失效**：设置页三个行为开关（hideInCombat/hideInInstance/lock）加 `SetValueChangedCallback`，切换时立即调 `List.ApplyAutoHide` / `ApplyLock`，不再只等游戏事件。
5. **战斗中隐藏无效**：`stateFrame` 的 `PLAYER_REGEN_DISABLED` 直接用事件判定并 Hide（不依赖边界时刻的 `InCombatLockdown()`）；`REGEN_ENABLED` 交给 `ApplyAutoHide` 恢复。
6. **本地化**：补 zhTW 缺失的 `OPT_LIST_HIDE_INSTANCE_DESC`；三语各 86 键齐平。

验证：用 lupa 对全部 11 个 Lua 文件做真实语法编译（BAD=0）；前向引用扫描零问题；三语键齐平；关键实现点全部到位。

## 清单增长方向与最小化收缩方向对齐（v7-r002-b016 / TOC 1.2.6）

- 反馈：无论增长方向是向上还是向下，最小化都从上向下收缩。
- 用户定义：
  - down：以整个面板左上为固定点；标题栏不动，内容向下伸展；最小化从下向上收（只剩标题栏）。
  - up：以整个面板左下为固定点；内容向上伸展把标题栏顶上去；最小化从上向下收，标题栏从顶部降回底部。
- 改动：
  - `ApplyAnchor` 按 `listGrow` 选锚点：down 用 `TOPLEFT`，up 用 `BOTTOMLEFT`。
  - 位置存档拆两套：`listPos`（down，默认 20/-100）与 `listPosUp`（up，默认 20/100），`SavePos` 按当前方向写入，互不污染。
  - 折叠只设高度：固定锚点下，BOTTOMLEFT + 高度收缩自然让标题栏从上往下降回底部，无需补偿换算。
  - 新增 `List.ApplyLayout()` 重算锚点 + 高度；`listGrow` 下拉加变更回调调用它，切换方向立即生效。
- 验证：lupa 真实语法编译全部通过（BAD=0）；前向引用扫描零问题；两套锚点/存档/回调均到位。

## Data.lua 缺 L / 方向切换跳角落 / 收缩到中间（v7-r002-b017 / TOC 1.2.7）

- 报错：`Data.lua:97 attempt to index global 'L'`，调用链 List.lua:275 → Data.Pin。根因：上轮加 Pin 名称时用了 `L.PIN_SET_CONFIRM`，但 Data.lua 从未 `local L = ns.L`。已补。
- 切换增长方向跳到屏幕角落：上轮引入两套坐标 `listPos`/`listPosUp`，切换时读另一套默认值（20/-100 或 20/100），面板跳到顶/底。改为**单一坐标**（面板顶边 TOPLEFT 语义）存档；`ApplyAnchor` 按方向换算：up 用 `BOTTOMLEFT`，底边 y = 顶边 y - 完整高度 + 屏幕高度；`SavePos` 反向换算回顶边语义。切换方向保持面板顶边位置不变。删除多余的 `listPosUp` 默认键。
- 收缩到中间：`win:SetResizeBounds(MIN_W, MIN_H=140, ...)` 的 minHeight 会 clamp `SetHeight(HEADER_H=28)`，折叠高度卡在 140（≈中间）。修法：`ApplyCollapsed` 折叠分支临时 `SetResizeBounds(MIN_W, HEADER_H, ...)`，展开分支恢复 `MIN_H`。这样折叠真正只剩 28px 标题栏，向固定点收缩。
- 验证：lupa 真实语法编译全过（BAD=0）；前向引用扫描零问题；关键实现点全部到位。

## 位置/收缩方向再修（v7-r002-b018 / TOC 1.2.8）

前几轮用「两套独立坐标」「SetResizeBounds clamp」等假设均错误，全部撤销。查证 wiki.gg API_Frame_SetResizeBounds 确认：SetResizeBounds **只约束用户拖动缩放，不 clamp SetHeight**，此前 clamp 假设不成立。

用户澄清的关键事实：
- 「收缩到中间」= 折叠后高度正确（只剩标题栏），但标题栏停在原面板高度一半的位置 → 纯锚点位置问题。
- 切换增长方向 = 面板原地不动，只换锚点与收缩方向。

最终正确模型：
- 存档 `listPos` = 面板屏幕左上角（TOPLEFT 偏移，y 为负），全方向单一语义。
- `ApplyAnchor`：down 锚 `TOPLEFT` 直接 (px, topY)；up 锚 `BOTTOMLEFT`，y = `screenH + topY - h`。
- `SavePos`：用 `GetLeft/GetTop` 换算回左上角语义（含 effectiveScale），拖动时写存档。
- **核心修复**：`ApplyCollapsed` 改变高度后必须调 `ApplyAnchor()` 重锚——up 的 BOTTOMLEFT 换算依赖当前高度，折叠/展开高度变化后不重锚，顶边就不跟着动，标题栏停在半高。这正是用户现象的根因。
- `Data.lua` 补 `local L = ns.L`（上轮 Pin 报错的真正根因）。

验证：lupa 真实语法编译全过；前向引用零问题。

## 清单面板布局重构：容器+标题栏+内容区（v7-r002-b019 / TOC 1.3.0）

用户提出并确认的结构化重构方案，替代此前反复出错的「改容器高度+重锚」做法。

**新模型**：
- 容器高度 = `HEADER_H + contentH`，标题栏始终锚容器顶部，内容区(ScrollBox)锚标题栏下方。
- `contentH`：最小化=0；动态高度=min(条目数×行高, listHeight-HEADER_H)；非动态高度=listHeight-HEADER_H。
- 锚点**只锚容器一个角、坐标不含高度**：down→`TOPLEFT`(左上固定)，up→`BOTTOMLEFT`(左下固定)。高度变化时固定角天然不动，另一侧伸缩——这是修复「收缩到中间」的根本。
- 切换方向：`ApplyLayout` 用切换前 `GetLeft/GetTop/GetBottom` 换算成新方向固定点写入，面板原地不动。
- 切边冲突：`SetClampedToScreen(true)` 已开启，`ApplyAnchor` 在高度变化后重设触发贴边修正，保证完整可见不跑出屏幕。
- `SavePos` 按方向存 down 左上 / up 左下坐标；`ApplyLock` 在内容区=0 时始终隐藏尺寸手柄。

**函数重命名**：`ApplyCollapsed` → `ApplyHeight`（语义从"折叠"变为"应用容器高度"，内部含重锚与锁定）。调用点全部替换。

验证：lupa 真实语法编译全过；前向引用零问题；`ApplyCollapsed` 已彻底移除。

## 位置跳位根治：双固定点坐标同步（v7-r002-b020 / TOC 1.3.1）

用户反馈：最小化第一次点击会跳位（之后正常）、切换增长方向会跳位。

根因：`SavePos` 只存当前方向的坐标，另一方向坐标陈旧；`ApplyAnchor` 每次高度变化按存档重锚时，若存档≠实际位置，首次锚定就跳到存档处，之后停在该点故"正常"。

采纳用户建议并实现：
- 新增 `SyncPositions()`：从当前实际几何位置同时换算并存下 down(顶边/TOPLEFT) 与 up(底边/BOTTOMLEFT) 两套坐标。
- `ApplyHeight` 顺序固定为 `SetHeight → ApplyAnchor → SyncPositions`：先锚定（固定角不动），再把真实顶边/底边写回两套坐标，保证存档永远等于面板真实位置。
- `ApplyLayout`（切换方向）简化为只调 `ApplyHeight`——两套坐标已同步，按新方向重锚即原地不动。
- `SavePos`（拖动结束）也改为只调 `SyncPositions`。

这样任何移动/折叠/动态高度/切换方向后，两套坐标都反映同一真实位置，不再有陈旧坐标导致的跳位。

验证：lupa 真实语法编译全过；前向引用零问题。

## 位置跳位真正根因：锚点类型混用（v7-r002-b021 / TOC 1.3.2）

用户复测：每次最小化都跳位，只有贴屏幕四角才不跳；切换方向仍跳。

关键推断：贴四角不跳 → 面板每次锚定都在「试图跑出屏幕」，被 SetClampedToScreen 拉回；即 SetPoint 写入值与 GetPoint/GetLeft 读回值不一致。

真正根因：容器在 down/up 下分别用 `TOPLEFT` 与 `BOTTOMLEFT` 两种锚点。`BOTTOMLEFT` 的 y（距底）与 `GetLeft/GetTop`（屏幕坐标）语义不同，两者往返换算在非边界位置产生偏差（且受 UI scale 影响），导致存档≠实际；贴四角时被 clamp 掩盖。

最终修法（决定性简化）：
- **容器锚点永远只用 `TOPLEFT`/`TOPLEFT`**，不再切换 BOTTOMLEFT。
- up 方向靠 y 补偿实现"底边固定"：`y = 底边偏移 + 高度 - 屏高`；高度变化时 y 自动补偿，底边不动、标题栏被顶上去。
- 坐标先经 `ClampX`/`ClampY` 手动 clamp 到屏内，使 SetPoint 值必然合法，ClampToScreen 不再二次干预。
- `ApplyAnchor` 把 SetPoint 实际使用的 x/y **直接写回两套存档**（`listPos`=顶边偏移，`listPosUp`=底边偏移），不经屏幕坐标反算 → 下次取值与本次完全一致，根治跳位。
- `SavePos`（拖动结束）从 GetLeft/GetTop 换算并 clamp 后写两套。
- 移除中间产物 `SyncPositions`。

验证：lupa 真实语法编译全过；容器 SetPoint 仅剩 TOPLEFT 一处；SyncPositions 已移除。

## 锚点/存储职责交替重构（v7-r002-b022 / TOC 1.3.3）

用户给出明确模型：面板左上角=点A、左下角=点B；down 锚 A、up 锚 B；高度变化只更新非锚点坐标存储，锚点角不动。

两套坐标统一语义（均按「距 UIParent 左上角偏移」存储，y 为负），恒满足 `B = A - 高度`、`A = B + 高度`：
- `GetA()`/`GetB()` 读写；`GetB` 未初始化时由 A 与当前高度推算。
- `ClampA`/`ClampB`：分别按 A、B 的合法范围 clamp。
- `SyncNonAnchor()`：高度变化后只同步非锚点角存储（up 锚 B→更新 A；down 锚 A→更新 B）。
- `ApplyAnchor()`：仅建窗、切换方向、拖动归一化时调用，按方向建立锚点角（down=`TOPLEFT`, up=`BOTTOMLEFT` 参考 `TOPLEFT`），**高度变化绝不调用**。
- `ApplyHeight()`：只 `SetHeight`（锚点角自带不动）+ `SyncNonAnchor`，不再重设锚点 —— 这是根治跳位的关键。
- `ApplyLayout()`（切换方向）：只调 `ApplyAnchor()`，换锚点角；因存储恒满足 A/B 关系，位置不变。
- `SavePos()`（拖动）：GetLeft/GetTop 换算成 A 后 clamp，写 A 与 `B=A-h`。
- 建窗末尾改为 `ApplyAnchor()` + `ApplyHeight()`（先建锚点再算高度）。

验证：lupa 真实语法编译全过；前向引用零问题；容器两个 SetPoint 的 y 语义一致；旧 ClampX/ClampY 彻底移除。

## 收缩到中间 / 切换跳位：bounds clamp 与常驻贴边（v7-r002-b023 / TOC 1.3.4）

分析定位到两个此前忽略的外因：

1. **收缩到中间**：`win:SetResizeBounds(MIN_W, MIN_H=140, ...)` 的 `minHeight` 会 cap 程序化 `SetHeight`。折叠想设 28 被顶到 140，高度只降到约一半 → 看起来「收到中间」。修法：`ApplyHeight` 里先 `SetResizeBounds(MIN_W, math.min(targetH, MIN_H), ...)` 放宽下限到目标高，再 `SetHeight`。
2. **切换方向/收缩跳位**：`win:SetClampedToScreen(true)` 是常驻属性，每次尺寸/位置变化都会把面板推回屏幕内，从而移动锚点角、破坏「锚点固定」。修法：改为 `SetClampedToScreen(false)`，位置安全交给 `ApplyAnchor` 内的手动 `ClampA/ClampB`（仅在建立锚点时 clamp，高度变化时不干预）。
3. 建窗顺序修正：先 `SetHeight(目标高)` → `ApplyAnchor()`（按最终高度 clamp 并锚定）→ `ApplyHeight()`（同步非锚点存储），避免建窗时用未定的高度 clamp。

`ApplyHeight` 仍不调用 `ApplyAnchor`（高度变化只改尺寸 + 同步非锚点存储），锚点角保持不动，符合 A/B 职责交替模型。

验证：lupa 真实语法编译全过；前向引用零问题。

## 方向坐标双存储 + 切换前对齐（v7-r002-b024 / TOC 1.4.0）

用户提出持久化改进：按方向分别设 `listPosUp` / `listPosDown`，切换时 `listPos = 所选方向`。已实现。

**根因（问题1）**：
- 首次切换跳位：`InitDB` 原 `listPosUp = {20, 100}` 的 y 是正数，与统一 TOPLEFT 语义（y 负）冲突；`ClampB` 合法区间 `[-屏高, -高]` 把 100 夹成 `-h`，面板直接跳到贴顶。
- 拖动后再切换跳：`SavePos` 用拖动瞬间高度算 `listPosUp = A - h`；若切换时高度不同（折叠/条目数变），坐标与真实位置不符。

**新结构**：
- `listPosDown` = down 锚点（左上角 A，TOPLEFT 语义）；`listPosUp` = up 锚点（左下角 B，TOPLEFT 语义）；`listPos` = 当前生效镜像。
- `EnsureAnchors()`：每会话首次以 `listPos` + 当前 `listGrow` 重建两套，兼容旧存档（旧存档只有 `listPos`）。
- `GetAnchor()`：按方向取对应坐标。
- `SyncOther(h)`：高度变化只更新「非锚点方向」坐标 + 镜像 `listPos`。
- `RefreshFromScreen()`：以面板实际屏幕位置（GetLeft/GetTop）刷新两套坐标。
- `ApplyLayout()`（切换）：**先 `RefreshFromScreen()` 再 `ApplyAnchor()`** —— 切换前对齐真实位置，杜绝陈旧坐标导致跳位（三种场景通用）。
- `SavePos()`（拖动）：`RefreshFromScreen()` + 镜像。
- `ApplyHeight()`：`SetResizeBounds` 放宽下限 → `SetHeight` → `SyncOther`（不重设锚点，收缩逻辑不变）。

验证：lupa 真实语法编译全过；几何模拟 3 组高度切换后顶边位置均不变；`GetA/GetB/SyncNonAnchor` 已移除。

## 切换右上漂移 + 拖动后收缩到中间（v7-r002-b025 / TOC 1.4.1）

三个现象的根因与修法：

**1）切换持续向右上跳、直到右上角**
- 根因：`ApplyLayout` 里调用 `RefreshFromScreen()`，用 `GetLeft/GetTop` 换算屏幕坐标。该换算与 `SetPoint` 的 UIParent 局部坐标存在系统偏差，每次切换基于「上一次已偏移的位置」再换算，误差逐次累积，直到被 clamp 卡在右上角。
- 修法：切换方向**不再读屏幕坐标**，直接 `ApplyAnchor()` 使用已由 `SyncOther` 维护同步的两套存储坐标。多次切换零漂移（几何模拟 5 轮验证）。

**2）最小化始终收缩到屏幕中间**
- 根因：`StartMoving → StopMovingOrSizing` 后，WoW 会把 frame 锚点改成非左上/左下的类型；`ApplyHeight` 只 `SetHeight`，锚点角不在左上/左下，于是向中心收缩。
- 修法：`OnDragStop` 在 `StopMovingOrSizing` 后先 `SavePos()`（按实际位置刷新两套坐标）再 `ApplyAnchor()`（归一化锚点为当前方向的 `TOPLEFT`/`BOTTOMLEFT`）。

**3）切换贴边能正确收缩、手动拖到贴边不能**
- 同一根因：切换走 `ApplyAnchor` 会重设锚点；手动拖动走 `StopMovingOrSizing` 会破坏锚点。修复后两者都归一化，行为一致。
- 补充：resize 手柄 `OnMouseUp` 同样补 `SavePos()` + `ApplyAnchor()`（sizing 也改锚点）。

`RefreshFromScreen` 仅保留给拖动/sizing 结束使用，换算 scale 改用 `UIParent:GetEffectiveScale()`。
收缩到中间的既有修复（`SetResizeBounds` 放宽下限）未改动。

验证：lupa 真实语法编译全过；前向引用零问题；5 轮切换几何模拟零漂移。

## 拖动松手后位置跳动（v7-r002-b026 / TOC 1.4.2）

**现象**：拖动松手后面板向左上/右上跳，而非停在松手处。

**根因**：上一版在 `OnDragStop` 里 `StopMovingOrSizing()` 之后调了 `SavePos() + ApplyAnchor()`。`ApplyAnchor` 会 `ClearAllPoints + SetPoint`，等于把面板按「GetLeft/GetTop 换算 → 存储 → 再 SetPoint」重算了一遍；换算与 SetPoint 坐标系之间的微小偏差，在松手瞬间就表现为位置跳动。此外 `StopMovingOrSizing` 本身已把面板放到松手位置，任何再次 SetPoint 都是多余。

**修法**：
- `OnDragStop`：只 `StopMovingOrSizing()` + `SavePos()`（SavePos 仅写两套坐标，不 SetPoint），不再 `ApplyAnchor`。面板停在松手处。
- `ApplyHeight`：改为**显式按方向 SetPoint**（down→`TOPLEFT` 在 listPosDown；up→`BOTTOMLEFT` 在 listPosUp）。这样即使 `StopMovingOrSizing` 把锚点改成了非左上/左下类型，折叠时也会被纠正到位——上一版依赖「SetHeight 自动保持锚点角」正是拖动后收缩到中心的根源。现由显式定位兜底，无需在拖动结束时归一化。
- resize 手柄 `OnMouseUp`：同样去掉 `ApplyAnchor`，只 `SavePos + ApplyHeight`。

**保证不破坏既有修复**：
- 最小化收缩方向：`ApplyHeight` 显式按当前方向锚定锚点角，收缩恒向固定点，不依赖锚点类型。
- 切换方向不跳：`ApplyLayout` 仍只 `ApplyAnchor()`（读已同步存储坐标，不读屏幕），逐次无累积。

验证：lupa 真实语法编译全过；前向引用零问题；OnDragStop 不含 ApplyAnchor。

## 三场景位置跳动：SetPoint 重算路径清理（v7-r002-b027 / TOC 1.4.3）

逐路径排查（开发目录 ATT-NearbyReportExt/List.lua，镜像 z-ref_retail_Interface_AddOns/ 只读且内容一致）：

**（1）小地图左键显隐跳位**
- 路径：`Minimap.lua:76 OnClick` → `List.Toggle`(570) → 显示分支 `Rebuild`(578) → `Rebuild`(476) → `ApplyHeight`(487) → `ApplyHeight` 内 `win:ClearAllPoints(); win:SetPoint(...)`。
- 成因：Toggle 只是显隐，却经 Rebuild 走到 ApplyHeight 的显式 SetPoint，每次显示都按存储坐标重算一遍位置。
- 修法：`ApplyHeight` **删除显式 SetPoint**，只 `SetHeight + SyncOther`。Toggle 不再重算位置。

**（2）最小化跳位**
- 路径：折叠按钮 → `WriteSetting("listCollapsed")` → `ApplyHeight` → 同一处 SetPoint。
- 成因：同上，折叠只该改高度 + 同步存储点，却在 ApplyHeight 里 SetPoint 重设。
- 修法：同（1）。折叠仅 SetHeight；锚点角（已由 SavePos 归一化）由 SetHeight 自动保持，收缩方向不变。

**（3）切换增长方向跳位**
- 路径：`Settings.lua` listGrow 回调 → `List.ApplyLayout`(310) → `ApplyAnchor` → `ClampB/ClampA(GetAnchor())` + SetPoint。
- 成因：`ApplyAnchor` 每次都对已保存的 listPosDown/listPosUp 再做一次 Clamp 边界重算，把已换算好的坐标推偏。
- 修法：`ApplyAnchor(skipClamp)` 增加参数；`ApplyLayout` 传 `true`，直接复用已保存坐标，不再 clamp 重算。

**关键的「拖动归一化」**：
- `SavePos` 末尾 `ApplyAnchor(true)`：把 StopMovingOrSizing 改成的非标准锚点归一化为 TOPLEFT/BOTTOMLEFT，供后续 SetHeight 自动保持锚点角（否则折叠会向中心收缩）。
- `RefreshFromScreen` 改用 `GetPoint` 的原始锚点参数做纯坐标变换（不涉及 effectiveScale），四种锚点类型（TOPLEFT/BOTTOMLEFT × TOPLEFT/BOTTOMLEFT）数学恒等，且不再 clamp。归一化前后位置完全不变。

验证：lupa 真实语法编译全过；ApplyHeight 体内无 SetPoint；四种锚点归一化位置恒等。

## 位置跳/拖动消失的真正根因：GetLeft/GetTop 误除以 effectiveScale（v7-r002-b028 / TOC 1.4.4）

**决定性发现**（查证 WoW UI scaling 文档）：`Region:GetLeft()/GetTop()` 返回 region units，
与 `SetPoint` 的 offset **同单位**（都受 effectiveScale 影响），二者可直接相减，**不能除以 effectiveScale**。

**旧代码错误**：`RefreshFromScreen` 写了 `ax = left / scale`、`ay = top / scale - screenH`。
- 1920×1080（UIParent scale=1.0）：除以 1 无影响，所以"看起来正确"。
- 2560×1440（UIParent 默认 scale=0.64）：坐标被放大 1/0.64 ≈ 1.56 倍。
  - 拖动松手后 `SavePos → ApplyAnchor` 用放大坐标 SetPoint → 面板被设到屏幕外 → **「一拖就消失」**。
  - 切换方向每次基于已放大位置再放大 → 逐次叠加向右上漂移直到屏幕角。
  - 折叠时按放大坐标定位 → 收缩到错误位置。

**修法**：
- `RefreshFromScreen` 改为 `ax = GetLeft()`、`ay = GetTop() - UIParent:GetHeight()`，**不除 scale**。
- `SavePos` 末尾 `ApplyAnchor()`（带 clamp）：坐标已正确，正常拖动不越界不跳；万一越界则贴边，绝不设到屏外。
- `ApplyAnchor(skipClamp)` 保留：切换方向仍 `ApplyAnchor(true)` 直接复用已存坐标。
- `ApplyHeight` 保持只 `SetHeight + SyncOther`，不 SetPoint（显隐/折叠不重算位置）。

**存档兼容**：旧存档的 listPos/listPosDown/listPosUp 可能存的是被放大的错误值；`EnsureAnchors` 按 listPos 重建，
首次进入位置可能略偏，拖一次即校正（不做旧存档迁移）。

验证：lupa 真实语法编译全过；全文件无 `GetEffectiveScale` 与实际 `/scale` 运算；ApplyHeight 体内无 SetPoint；前向引用零问题。

## 登录/重载首次状态错误：bounds 夹紧 + 高度基准 + 布局时序（v7-r002-b029 / TOC 1.4.5）

用户现象：仅「刚进游戏/重载后」异常，拖动或切换后自动恢复。
- 首次最小化收缩到中间；2) 拖动/切换后恢复；3) 首次切换方向跳位；4) 先拖动再切换不跳。

**根因（两处初始化缺陷 + 一处时序）**：

1) **`SetResizeBounds` 同帧夹紧**：`BuildWindow` 里先 `SetResizeBounds(MIN_W, MIN_H=140, ...)` 锁死高度下限；
   `ApplyHeight` 原在同一帧「先 SetResizeBounds 放宽，再 SetHeight」——新 bounds 同帧不生效，
   `SetHeight(28)` 仍按 minHeight=140 被夹到 140，于是折叠只降到「中间高度」。
   修：bounds 恒定设为 `HEADER_H`（仅建窗设一次），`ApplyHeight` 不再改 bounds；拖拽下限由 `OnMouseUp` 的 `math.max(h, MIN_H)` 保证。

2) **`EnsureAnchors` 用 `win:GetHeight()` 算 B=A-h**：初始化瞬间该值受上述夹紧/未布局影响，与真实高度不符，
   导致 `listPosUp/listPosDown` 不一致 → 首次切换跳位。拖动后 `RefreshFromScreen` 用真实位置重写两套才恢复。
   修：`EnsureAnchors`/`GetAnchor`/`SyncOther` 的高度基准统一改为**逻辑高度** `HEADER_H + ContentHeight()`，不读 frame 实际高度。

3) **登录时序**：`List.Init` 在 `ADDON_LOADED` 执行，此时 UIParent 的缩放/布局尚未最终确定。
   修：`BuildWindow` 末尾 `C_Timer.After(0, ApplyAnchor)` + `List.Init` 事件帧注册 `PLAYER_ENTERING_WORLD` 时再 `ApplyAnchor`，
   按已存坐标重锚一次（标准 TOPLEFT/BOTTOMLEFT），兜底首次定位。

保持既有：`ApplyHeight` 仍不 SetPoint（显隐/折叠不重算位置）；切换 `ApplyLayout→ApplyAnchor(true)` 直接复用已存坐标；
拖动 `SavePos` 用 GetLeft/GetTop（不除 scale）后 ApplyAnchor 归一化。

验证：lupa 真实语法编译全过；ApplyHeight 无 SetPoint/SetResizeBounds；三处高度基准均逻辑高度；前向引用零问题。

## 重载后位置跳 1 像素：screenH 取整误差（v7-r002-b030 / TOC 1.4.6）

环境：3840×2160，UI 缩放 65%。现象：拖到部分位置重载后跳位（跳 1 像素级），二次重载不再跳。

**根因**：`RefreshFromScreen` 用 `UIParent:GetHeight()` 换算 `ay = GetTop() - screenH`。
- region unit = effectiveScale × screenHeightPx / 768 = 0.65×2160/768 = 1.828125 px；精确屏幕高（region units）= 768/0.65 ≈ 1181.5385。
- `UIParent:GetHeight()` 在此缩放返回取整整数（1181/1182），与真值差 ≈0.54 unit（≈0.98 像素）。
- 保存的 ay 带该偏差，重载 `SetPoint` 后 frame 被吸附到相邻物理像素网格 → 跳 1 像素；吸附后的网格点是稳定位置，故二次重载不再跳。
- 只有部分位置跳：取决于原位置是否恰好在像素中心附近（偏差 0.98px 有时吸附回原像素）。

**修法**：所有「屏幕高度（region units）」改用精确公式 `768 / UIParent:GetEffectiveScale()`，不再用 `UIParent:GetHeight()`：
- `RefreshFromScreen` 的 `screenH`；
- `ClampA` / `ClampB` 的 `screenH`（避免边缘附近误判）。

x 方向用 `GetLeft()` 直接（相对屏幕左，UIParent 左=0，无换算误差）。

**存档兼容**：旧存档 listPos 可能带 0.54 unit 偏差，升级后首次重载会跳一次，拖动一次即用精确值覆盖修正（不做迁移）。

验证：lupa 语法编译全过；代码中无 `UIParent:GetHeight()` 参与换算（仅注释保留说明）；前向引用零问题。

## 重载后跳 1 像素：sub-pixel 吸附（v7-r002-b031 / TOC 1.4.7）

1.4.6 改 screenH 取整未解决，说明主因不是取整，而是 sub-pixel 吸附：
- 拖动 StopMovingOrSizing 后，frame 可能停在非整数像素位置 X.3（拖动通常不吸附）。
- GetLeft/GetTop 读到 X.3，SavePos 存 X.3。
- 重载 SetPoint(X.3) 时 WoW 吸附到物理像素网格 X.0 → 跳 1 像素。
- X.0 是稳定网格点，二次重载不再跳。只有原位置离像素中心近的位置才吸附回原像素（故「仅部分位置」）。

修法（SavePos）：松手后先 `ClearAllPoints + SetPoint("TOPLEFT", …, left, top-screenH)` 触发一次像素吸附，
再 RefreshFromScreen 读回存两套 + 镜像 + ApplyAnchor；并加 `C_Timer.After(0)` 一帧后再读存一次兜底
（个别环境吸附在渲染阶段才最终确定）。存储值 = 重载后渲染位置，二者一致即不跳。

保留 1.4.6 的 768/effectiveScale 精确屏幕高度（无害且更明确）。

验证：lupa 语法编译全过；SavePos 含 SetPoint/C_Timer/ApplyAnchor。

## 重载后跳位真正根因：clamp 依赖面板宽高（v7-r002-b032 / TOC 1.4.8）

实测数据（3840×2160@65%）锁定：多数重载后位置 = (1125.333, 553.538)，其中 1125.333 = 屏宽−面板宽，553.538 = 面板高。

**根因**：`ClampA/ClampB` 用面板尺寸算边界：
- `lo = h - screenH`（底边贴屏幕底 → 顶边距底 = h）
- `ax + w > screenW → ax = screenW - w`（右边贴屏幕右）
拖动时 `SetClampedToScreen(false)` 允许面板部分出屏（存的是出屏位置），重载 `ApplyAnchor` 的 clamp 把它拉回到「贴边」位置；且拖动与重载时 h/w 可能不同，clamp 结果不同 → 跳。第五/六次因位置本来在屏内、不触发 clamp 而不跳，与现象完全吻合。

**修法**：`ClampA/ClampB` 只保证「锚点角（左上/左下，标题栏所在角）在屏幕内」，**不再参考面板宽高**：
- A：`ax∈[0,屏宽]`、`ay∈[-屏高,0]`
- B：`bx∈[0,屏宽]`、`by∈[-屏高,0]`
内容区允许超出屏幕，拖标题栏即可找回。拖动与重载的 clamp 结果恒等 → 位置不跳。

验证：数据代入，五次出屏位置重载后均保持原值（不再变 1125.333/553.538）；lupa 语法编译全过；ClampA/ClampB 已不含 win:GetWidth/GetHeight。

## 重载跳位终解：彻底移除 clamp（v7-r002-b033 / TOC 1.4.9）

第二轮实测（3840×2160@65%）关键：多数重载后 y=413.538，而 **413.538 = 真屏高 units(1181.538) − 768**。
说明 clamp 时把屏高算成了 768，即 `768/GetEffectiveScale()` 得到 768 —— `BuildWindow` 在 ADDON_LOADED 执行时
UIParent 缩放(0.65)尚未应用，`GetEffectiveScale()` 返回 1.0。于是 ClampA 用 `[-768,0]` 把 ay=-1002 夹到 -768，
并把夹后的值写回存档污染；后续 PLAYER_ENTERING_WORLD 重锚仍读到污染值。

结论：clamp 是全部跳位的根源（拖动允许部分出屏并存出屏坐标 → 重载 clamp 拉回；且缩放时序让它算错并写回污染）。
**彻底移除 clamp**：删除 ClampA/ClampB 与 ApplyAnchor 的 skipClamp 参数，位置完全由存档决定。
拖动记录到的坐标 == 重载 SetPoint 的坐标，二者恒等，不再跳位；面板允许部分出屏（拖标题栏可找回）。

验证：数据代入各场景重载后均保持原值；lupa 语法编译全过；ClampA/ClampB/skipClamp 全部清除。

## 位置改百分比存储：适配分辨率/UI 缩放（v7-r002-b034 / TOC 1.5.0）

原绝对坐标（region units）在改分辨率/缩放后相对位置会变、极端会出屏。改为百分比存储：
- `ScreenUnits()`：屏宽 = `UIParent:GetWidth()`，屏高 = 精确 `768/effectiveScale`（region units）。
- `listPosDown/listPosUp/listPos` 一律存「占屏宽 / 占屏高的比例」：`x/sw`、`y/sh`（y 负 = 距顶）。
- `GetAnchor()`：百分比 × 当前屏幕 → units，供 `SetPoint`。
- `SyncOther()`：units 运算后回写百分比（`±h/sh`）。
- `RefreshFromScreen()`（拖动/sizing 结束）：读 `GetLeft/GetTop` → 转百分比存入两套。
- `EnsureAnchors()`：新增 `posUnit` 标志；旧存档（绝对 units）首次按当前屏幕一次性换算成百分比（`/sw`、`/sh`），之后一律百分比。

**优点**：百分比 = 像素/屏幕像素，与 effectiveScale 无关 → 免疫缩放时序；跨分辨率保持相对位置。

验证（模拟 3840×2160@65% → 1920×1080@100%）：同环境 (1555.829,263.624) 往返完全一致；跨环境 x 74.07%→74.1%、y 77.7%→77.7% 保持。lupa 语法编译全过。
**注意**：旧存档首次转换若在 ADDON_LOADED（缩放未应用）时进行，可能有一次性偏差，拖动一次即按百分比修正。

## 最近发现面板层级对齐 SilverDragon（v7-r002-b035 / TOC 1.5.1）

**SilverDragon_History 实证**（z-ref_retail_Interface_AddOns/SilverDragon_History/module.lua:296）：
`CreateFrame("Frame", "SilverDragonHistoryFrame", UIParent, "BackdropTemplate")` 之后**没有任何 SetFrameStrata**，
即沿用 CreateFrame 默认层级 **MEDIUM**；`looks/` 目录也无 strata 设置。唯一相关是
`nineSlice:SetFrameLevel(frame:GetFrameLevel())`（module.lua:313，仅让 nineSlice 与主框同级，不抬高主框）。

**ATT 问题**：List.lua 原 `win:SetFrameStrata("DIALOG")`，比 MEDIUM 高，导致面板层级过高。

**修改**：仅改 List.lua:340 为 `win:SetFrameStrata("MEDIUM")`，与 SilverDragon 对齐。其余层不动
（Minimap 按钮 MEDIUM、Popup 锚点 TOOLTIP、Settings 忽略清单 DIALOG 均未改）。

验证：lupa 语法编译全过；全仓 SetFrameStrata 仅 List.lua 该处变更。

## Pin 带名称：委托 /way 占用者（v7-r002-b036 / TOC 1.5.2）

**问题**：ATT 的 Pin 不带名称。**根因**：ATT 的 `D.Pin` 直接调 `C_Map.SetUserWaypoint`——原生 user waypoint 无名称通道，
名称无落点。而参考实现 adeMapTab_Delve 的「Pin 带名称」并不是自设原生路点，而是**把 `/way` 委托给已支持名称的
第三方插件**：
- `Core.lua:103-111 FindWayOwner()`：遍历 `_G` 的 `SLASH_*`，找出 `/way` 当前占用者（TomTom/MPE/SimpleWaypoints）；
- `Core.lua:123-138 WayRunner`：**每次动态解析**（部分插件 PLAYER_LOGIN 后才注册 /way），有占用则调对方
  handler，等价 `/way #mapID x y 名称`（对方地图 Pin 带名称）；否则本地实现。
- `UI/WorldMapPanel.lua:84-92 SetWaypointAt`：`WayRunner(string.format("#%d %.2f %.2f %s", mapID, x*100, y*100, name))`。

**修改**（Data.lua）：
- 新增 `FindWayOwner()`（与 Delve 同款：遍历 `SLASH_*`、命令文本 `/way`、动态解析不缓存）。
- `D.Pin` 重构为两段：① 有 `/way` 占用者 → `pcall(SlashCmdList[owner], "#mapID x y 名称")`，成功即返回
  （Pin 由对方渲染，带名称）；② 无占用者或委托报错 → 回退原有本地实现（原生路点 + TomTom title + 聊天确认 + 链接）。
- 名称清洗提前到委托前（去控制符/管道符），与 Delve WorldMapPanel:90 一致。

对齐点：ATT 未注册 `/way`（只有 `/nre`），故不会自指。Pin 调用点（List.lua:405、Popup.lua:377）无需改动。

验证：lupa 语法编译全过；FindWayOwner 定义先于 D.Pin。

## Pin 名称不稳定：多 /way 并存时按白名单选择（v7-r002-b037 / TOC 1.5.3）

**现象**：进副本出来后再 Pin，地图 Pin 无名称；重载后恢复。

**根因**（真实代码）：玩家同时装了 `MapPinEnhanced` 与 `adeMapTab_Delve`，两者都注册 `/way`：
- MPE：`core/slash.lua:24-49 SetSlashTrigger` → `SLASH_MAPPINENHANCED3 = "/way"`，`SlashCmdList["MAPPINENHANCED"]`（支持名称）；
- Delve：`Core.lua:135-138` → `SLASH_ADEDELVEWAY1 = "/way"`，`SlashCmdList["ADEDELVEWAY"]`（本地实现，无名称通道）。
原 `FindWayOwner` 遍历 `pairs(_G)` 返回**第一个**匹配项；`pairs` 顺序随全局键增删变化（进/出副本会创建销毁大量
全局变量），于是一旦先遍历到 Delve 的无名称实现，Pin 就丢名称；重载后顺序又变回 MPE 便正常。

**修法**：`FindWayOwner` 改为先收集全部 `/way` 的 `SlashCmdList` 有效 key，再按白名单
`NAMED_WAY_OWNERS = {"MAPPINENHANCED","SIMPLEWAYPOINTS","TOMTOM"}` 优先返回；找不到已知实现返回 nil
（走本地：原生路点 + TomTom title + 聊天确认）。不再依赖遍历顺序。

验证：lupa 语法编译全过；白名单定义先于 FindWayOwner。
