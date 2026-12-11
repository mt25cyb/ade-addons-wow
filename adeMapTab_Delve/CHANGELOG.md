## v7-r002-b003 - 2026-12-09

**配合主插件顺位避让修复。**

## v7-r002-b002 - 2026-12-09

**登记 Tab 参与 WorldQuestHub 避让。**

## v7-r002-b001 - 2026-12-09

**移植到 ADE v7.2：去 ade_UIKit 依赖、内置碎片、settings.* 存档、Locale.Register、v7.2 图标。**

# adeMapTab_Delve — CHANGELOG

## v6.5-r004 - 2026-11-24（修复：战斗中 SetShown 顶栏被 ADDON_ACTION_BLOCKED 拦截）

**用户 `_debug.log` 报错 `[ADDON_ACTION_BLOCKED] adeMapTab 尝试调用保护功能 Frame:SetShown()`，栈落在 `UI/WorldMapPanel.lua:496` 的 `ApplySettingsMode` → `topBar:SetShown()`（经 `Refresh` → 公共库 `MapTab.NewRefreshQueue` 的 `C_Timer.After` 回调）。根因：顶栏 `topBar` 由公共库 `MapTab.CreateTopBar` 创建、内含 `SecureActionButtonTemplate` 玩具按钮，是受保护 frame，战斗中 Show/Hide 被拦截；归责公共库 `adeMapTab`（frame 所有者）而非本插件。对齐 Portal 版 `RefreshPanel`/`SafeSetVisible` 的战斗纪律修复三处：① `Refresh` 开头加 `InCombatLockdown()` 守卫，战斗中不碰任何 frame 显隐与列表数据；② `ApplySettingsMode` 的 `topBar` 战斗中改 `SetAlpha`（非战斗恢复 `SetShown` + alpha 复位），防 ToggleSettings 等旁路；③ `WATCHED_EVENTS` 增 `PLAYER_REGEN_ENABLED`，战斗结束经 `QueueRefresh` 补刷恢复真实状态。TOC bump v6.5-r004。**


## v6.5-r003 - 2026-11-21（删统计面板、机器人按钮迁顶栏、/way 命令）

**① 删除列表上方综合统计面板（`UI/StatsPanel.lua` 整文件、toc 移除、Bootstrap 占位、`InitDB.showStats`、设置页「显示统计面板」项、事件中的 CURRENCY_DISPLAY_UPDATE/BAG_UPDATE_DELAYED/UPDATE_UI_WIDGET、Locale 四键 SETTING_SHOW_STATS(_DESC)/GILDED_CRESTS_NOTE/GILDED_BOUNTIFUL_NOTE）；`Refresh` 简化为列表固定锚 panel TOPLEFT 0,-4（公共库缺省锚法）。`Services/Stats.lua` 与 `Data/StatsData.lua` 保留——战团面板/条目徽章（CallState/成就）仍依赖。② 机器人按钮（地下堡机器人 7001 型，/use item:230850）从统计面板迁到面板顶栏最左（原战团按钮位置），外观升级为暴雪原生 `UIPanelIconDropdownButtonTemplate`（底板 + Icon parentKey + HIGHLIGHT 悬停，与战团按钮同款；模板顺序 "外观, SecureActionButtonTemplate" 照 LibActionButton-1.0:240，宏 OnClick 最后 apply 必胜，HIGHLIGHT 层照 roster 遍历 regions 换玩具图标 ADD 0.4）；战团按钮及后续控件链式右移；新增 `MapPanel.UpdateToyButton()`（SPELL_UPDATE_COOLDOWN/NEW_TOY_ADDED 事件驱动）。③ 新增 `/way` 命令：`/way #<mapID> x y <名称>`（#mapID 与名称均可选，省略 # 用当前地图；坐标 >1 按百分数折算 TomTom 口径）；行为为设置暴雪原生路点并立即追踪 + TomTom 在场时同步添加同名路点；在 PLAYER_LOGIN 注册，注册前通用检测 `/way` 占用（`FindWayOwner()` 遍历全局 `SLASH_*` 变量按命令文本匹配返回 owner key，覆盖任何路点类插件——仅查 `SlashCmdList["WAY"]` 会漏检 key 名不叫 WAY 的插件如 MapPinEnhanced），已占用即让位优先对方实现，不覆盖。**右键设路点同步重设计**（用户实测 /way 被 MPE 占用后提出）：删除「右键=暴雪原生 / Shift+右键=TomTom」的修饰键区分（`SetBlizzardWaypoint`/`SetTomTomWaypoint`/`IsTomTomLoaded`/tooltip Shift 提示行/TOMTOM_MISSING 键移除），右键统一走 `MapPanel:SetWaypointAt` → `WayRunner`（PLAYER_LOGIN 按 `/way` 占用情况确定：占用 → 动态调对方 SlashCmdList handler，等价 `/way #<mapID> x y <名称>` 支持名称；未占用 → 本地 HandleWayCommand），坐标折百分数字符串、名称去除控制符与管道符防注入；HINT_RIGHT_CLICK 文案中性化（"设置路点"）。**实测修复（用户 _debug.log 2026-11-21）**：① Core.lua 引用 `L` 报 `attempt to index global 'L' (a nil value)`——Core.lua 原本不用本地化，/way 是首个引用点；L 经 `addon.L` 导出（Locales 先于 Core 加载），补 `local L = addon.L`。② 右键路点丢名称：MPE 在 PLAYER_LOGIN **之后**才注册 `/way`，注册时一次性 `FindWayOwner()` 误判为未占用；`WayRunner` 改为**每次调用动态解析** /way 归属（右键频率低，pairs(_G) 开销可忽略），并发现占用者后调对方 handler——实测右键现走 MPE、路点带名称。名称落点（查证：C_Map 全 40 函数无名称 API、MAP_PIN_HYPERLINK 固定文案、12.x 变更无命名条目——原生 user waypoint 不支持赋名；Simple Waypoints 同款处理 z-ref_retail_Interface_AddOns/SimpleWaypoints/SimpleWaypoints.lua:88-111）：TomTom title + 聊天反馈显示名称，反馈末尾追加 `C_Map.GetUserWaypointHyperlink()` 原生 Map Pin 链接（可点击查看/分享）。双语 +2 键（WAY_USAGE/WAY_SET_CONFIRM）。**

## v6.5-r002 - 2026-11-18

**小地图图标/标题改走 UIKit `GetAddonMeta`（b024）：TOC `## IconTexture` 优先于 `## IconAtlas` 两态识别（本插件 TOC 已换 `IconAtlas: delves-bountiful`，原直读 IconTexture 恒 nil 导致小地图图标为空）。**

## v6.5-r001 - 2026-11-17

**ADE v6.5 原生重写：移除 `_G.ADE` / AceConsole / AceDB / 独立设置页（`UI/Settings.lua` 删除，设置只留世界地图 Tab 内齿轮页）；存档装配改 `ade_UIKit.DB.MergeDefaults`（存档名 `ADEDB_MAP_TAB_DELVE` 不变）；小地图图标改 UIKit 自绘按钮（零依赖，旧存档字段 `minimapPos/radius/hide` 直接沿用）；命令 `/ademaptabdelve`、`/adedelvetab`、`/adedt`、`/adeMTD`；Data/Services/UI 其余文件零改动（`LibStub("AdeMapTab-1.0")` 与新版公共库兼容）。实测修复：战团统计窗玩具按钮点击无效——12.x 的 `SecureActionButtonTemplate` 模板不再自带 `RegisterForClicks`，补显式注册 `AnyDown+AnyUp`。实测修复：小地图按钮加载报错 `attempt to call a nil value`——12.x 已移除全局 `GetAddOnMetadata`，改走 `C_AddOns.GetAddOnMetadata`。**
