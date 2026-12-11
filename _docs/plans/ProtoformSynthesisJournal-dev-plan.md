# ProtoformSynthesisJournal 开发计划

> 非 ADE 生态插件（基于 Gello 的 Protoform Synthesis Field Journal 1.3.11 衍生）。本文为唯一完整开发记录与 CHANGELOG；插件内 `CHANGELOG.md` / `README.md` 只保留精简内容。
>
> 当前版本 `v6-r010`（`ProtoformSynthesisJournal/ProtoformSynthesisJournal.toc:4`），客户端 `120105`（`:1`）。引用格式 `起始行:结束行:文件`。

## 〇、目标与边界

查看扎雷殁提斯原型合成的宠物/坐骑配方、材料需求与背包/银行/战团银行库存数；提供来源图钉打点、试衣间预览、可制造提醒。数据为硬编码 52 条配方 + 地图坐标，不改暴雪原生界面。

## 一、参考源与依据

| 项 | 依据 | 处理 |
|---|---|---|
| 派生来源 | `ProtoformSynthesisJournal.toc:6`（`X-Original-Author: Gello`）、README `:5` | 保留原作者署名与 WoWI/Curse/Wago ID（TOC `:7-9`） |
| 配方数据 | `Data.lua:33-88` | 宠物 28 条（`:33-62`）、坐骑 24 条（`:63-88`），共 52 |
| 坐标数据 | `Guides.lua:7-116` | `MAP_ID=1970`、`FORGE {x=68.5,y=30.1}`；52 图纸 itemID → `{text,x,y}`（`:13-68`）；材料 ID → 坐标（`:70-116`）；`Get/HasPin`（`:118-124`） |
| 库存统计 | `ProtoformSynthesisJournal.lua:163-231` | `C_Item.GetItemInfo*`（`:167-192`）；`numCraftable = min(floor(mote/moteCost), glimmer, lattice)`（`:194-197`）；`GetItemCount`（`:233-235`）用 `C_Item.GetItemCount(itemID, true, true, true, true)` 含战团银行 |
| 已收集/未知判定 | 同文件 `:237-259` | `C_PetJournal.GetNumCollectedInfo` / `C_MountJournal.GetMountInfoByID` / `GetAchievementInfo` / `C_QuestLog.IsQuestFlaggedCompleted` |
| 地图打点 | `UI.lua:176-186` | `C_Map.CanSetUserWaypointOnMap` + `C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(...))` + `C_SuperTrack.SetSuperTrackedUserWaypoint(true)` |
| 试衣间 | `UI.lua:222-234` | `DressUpBattlePet` / `DressUpMount`；战斗中提示 `ERR_AFFECTING_COMBAT` |
| 提醒 | `Alerts.lua:11-98` | `BuildToast` 可拖动提示条（8 秒隐藏 `:41`）；`Scan`/`Prime`/`Check` 只提示新增可制造项（`:44-73`）；受 `settings.showCraftableAlerts==false` 抑制（`:64`）；登录 6s 后启动（`:78-89`） |
| 滚动框 | `AutoScrollFrame.lua:12-327` + `AutoScrollFrame.xml:4,156-160` | 自写 mixin 与九宫格滚动条（非 `ScrollFrameTemplate`）；动态按钮高度、可见按钮复用、CaptureButton（`:62-146`） |
| 可选联动 | `ProtoformSynthesisJournal.lua:84-87`、`UI.lua:243-245` | LDB 启动器软探测 `LibDataBroker-1.1`；`_stash.tooltips` 材料来源提示 |
| 本地化 | `localization/{zhCN,zhTW}.lua`（各 115 行） | 英文隐式回退 `setmetatable(L,{__index=key})`（`Data.lua:3`）；按 `GetLocale()` 守卫加载（`localization.xml:2-3`） |

## 二、文件清单

```
ProtoformSynthesisJournal/
├── ProtoformSynthesisJournal.toc       ## SavedVariables: ProtoformSynthesisJournalSettings
├── ProtoformSynthesisJournal.xml       主帧 500×420 BasicFrameTemplate + 3 Tab + 滚动框
├── AutoScrollFrame.{lua,xml}           自写滚动框 mixin + 九宫格滚动条
├── Data.lua                            配方/设置项数据
├── Guides.lua                          地图坐标数据
├── ProtoformSynthesisJournal.lua       主逻辑 293 行
├── UI.lua                              界面交互 316 行
├── Alerts.lua                          可制造提醒
├── Bindings.xml                        /psj 绑定
├── localization/{zhCN,zhTW}.lua
├── assets/*.blp
├── README.md / CHANGELOG.md
```

## 三、存档结构

`settings.*` 扁平键（`SavedVariables: ProtoformSynthesisJournalSettings`，TOC `:10`）：

- `activeTab`（主逻辑 `:75-78`）
- 10 个复选框：`lockWindowPosition` / `lockWindowSize` / `showReagentTooltips` / `showMinimapButton` / `showCraftableAlerts` / `hideCollectedPets` / `hideCollectedMounts` / `hideUnknownPetSchematics` / `hideUnknownMountSchematics` / `shareWindowPosition`（键定义 `Data.lua:94-103`，写入 `UI.lua:47-56`）
- `windowXPos/windowYPos/windowWidth/windowHeight`（`UI.lua:265-268`）、`minimapPosition`（`UI.lua:314`）

## 四、事件

`BAG_UPDATE_DELAYED` 及别名 `QUEST_TURNED_IN` / `QUEST_LOG_UPDATE` / `PLAYERBANKSLOTS_CHANGED` / `PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED`（主逻辑 `:92-98`）；`MODIFIER_STATE_CHANGED` 切换检视光标（`:100-113`）；`OnShow` 注册 6 事件、`OnHide` 反注册（`:267-293`）。

## 五、验证清单（待进游戏复核）

1. 无加载错误；`/psj` 开关、`/psfj` 兼容、AddonCompartment 图标（TOC `:12`、主逻辑 `:13-15,29`）。
2. 宠物/坐骑页显示名称/图标/材料数/可制造数；未缓存物品异步刷新（主逻辑 `:226-230`）。
3. 设置页 10 个复选框逐一生效（`UI.lua:47-56`）。
4. 悬停材料行显示 tooltip + 来源说明（`UI.lua:236-249`）、图钉打点并超级追踪（`:176-186`）、Shift+点击试衣间（`:222-234`）。
5. 背包/角色银行/战团银行材料计入（主逻辑 `:233-235`）；跨角色尺寸位置共享（`:267-276`）；小地图按钮拖动存角度（`UI.lua:310-316`）。
6. 登录后 6s 就绪提醒、只提示新增项、可关闭（`Alerts.lua:57-98`）。
7. 战斗中 ESC 关闭窗口且不 taint（主逻辑 `:64-73`）；简中/繁中客户端文案一致。

## 六、变更记录（完整 CHANGELOG）

### v6-r010 - 2026-12-01

**补齐开发计划；记录 52 条配方数据、UIParent 窗口位置共享、战团银行库存统计与可制造提醒的完整实现。**

### v6-r001 ~ r009

版本沿革见插件内 `CHANGELOG.md` 摘要与 git 历史；r010 起本计划为完整记录源。

## 原 README 归档（ProtoformSynthesisJournal）

> 插件目录 README 已精简；本节保留原文完整信息。

# Protoform Synthesis Journal

原生体合成手册的 12.1.5（Midnight）适配版，显示可通过原生体合成制造的战斗宠物与坐骑，并统计角色身上的材料与材料银行中的存量。

基于 Gello 的 [Protoform Synthesis Field Journal](https://www.wowinterface.com/downloads/info26267.html) 1.3.11 派生；原作者版权与署名归 Gello 所有，适配与维护由 ADE 阿德负责。

## 代码结构

- `Data.lua`：页签样式、52 个合成物配方、设置项与空列表等纯数据，导出到 `ns.Data`。
- `ProtoformSynthesisJournal.lua`：功能逻辑（事件、筛选排序、材料统计、收集状态判定）。
- `UI.lua`：界面渲染与交互（列表/设置填充、tooltip、地图打点、窗口拖动、小地图按钮）。
- `Guides.lua`：来源说明的坐标与文本键；`Alerts.lua`：制作就绪提醒；`localization/`：三语文案。
- `AutoScrollFrame.lua` / `AutoScrollFrame.xml`：列表滚动框控件；`assets/`：全部 blp 材质统一存放。

## 安装

将 `ProtoformSynthesisJournal` 目录放入 `World of Warcraft\Interface\AddOns\`，重进游戏即可。本插件不依赖其他插件；如已安装 LibDataBroker，会自动注册一个启动器。

## 使用方法

- 命令：`/psj`（兼容旧命令 `/psfj`）；也可点击小地图按钮或插件下拉菜单图标开关窗口。
- 快捷键：在「按键绑定 → 插件」中绑定 *Toggle Protoform Synthesis Journal*。
- 窗口下方可切换「宠物 / 坐骑 / 设置」三页；默认尺寸 500×420，拖动标题栏移动，拖动右下角手柄缩放（可在设置页锁定）。
- `Shift + 鼠标拖动` 可在锁定位置后临时移动窗口。
- 按住 `DRESSUP` 修饰键（默认 `Shift`）点击宠物或坐骑可打开试衣间预览。
- 悬停条目或材料行可查看图纸/材料来源说明（简中、繁中、英文三语）；带图钉按钮的来源可用原生地图打点并自动超级追踪，无需 TomTom。
- 登录后若出现新的可制造项，会弹出可拖动的提醒（设置页可关闭）。

## 12.1.5 适配内容

- TOC 提升为 `120105`；`GetItemInfo` / `GetItemInfoInstant` / `GetItemCount` 迁移到 `C_Item.*`，`GetAddOnMetadata` / `IsAddOnLoaded` 迁移到 `C_AddOns.*`。
- 材料数量包含背包、材料袋、角色银行与战团银行：`C_Item.GetItemCount` 的 `includeAccountBank` 传 `true`，与暴雪专业界面的 `ItemUtil.GetCraftingReagentCount` 同路径。
- `GetMouseFocus()` 与 `MouseIsOver()` 已随客户端移除，改为 `GetMouseFoci()` 配合 `RegionUtil.IsAnyDescendantOfOrSame` 判断悬停目标。
- 修正 TOC 中 `AddonCompartmentFunc` 的拼写错误，存档变量随插件名改为 `ProtoformSynthesisJournalSettings`（旧插件的存档不会自动继承）。
- 本地化只保留英文（隐式回退）、简体中文与繁体中文；按项目词典统一「原生体」「构造图」等术语。
- 清理调试代码、未被调用的方法、注释掉的代码与冗余旁白。

## 语言与词典依据

- 英文：主 Lua 中 `setmetatable(L, {__index = key})` 的隐式回退，不单独提供 `enUS.lua`。
- 简体 / 繁体：`localization/zhCN.lua`、`localization/zhTW.lua`，键集合与代码中使用的文案一一对应；`Guides.lua` 的来源说明同样以 `L[...]` 键读取，不在代码内保存译文表。
- 术语依据：`_tools/wow_dict/` 词典（`The Protoform Matrix → 原生体黑客`，确认 `protoform → 原生体`）。词典仅覆盖 enUS→zhCN，繁中按对应繁体字调整。

## 进游戏验证清单

1. 插件列表无加载错误，窗口可用 `/psj` 打开及关闭。
2. 宠物 / 坐骑页正确显示名称、图标、材料数量与可制造数量。
3. 设置页各复选框生效：锁定移动、锁定缩放、材料提示、小地图按钮、可制造提醒、隐藏已收集、隐藏未解锁、跨角色窗口位置。
4. 鼠标悬停材料行显示物品提示与来源说明；点击行内/材料行图钉可在扎雷殁提斯打点并超级追踪；`Shift + 点击` 可打开宠物 / 坐骑试衣间。
5. 角色银行与战团银行中的材料数量正确计入（在银行外打开窗口也应计入）；中文客户端下界面文案与词典用语一致。
6. 战斗中窗口按 ESC 可关闭且不做 protected 操作；不出现 taint 报错。

<!-- README-ARCHIVE -->


## 完整变更记录（原 CHANGELOG 合并归档）

> 本节为插件目录原 `CHANGELOG.md` 的完整归档（ProtoformSynthesisJournal）；插件目录不再保留 CHANGELOG。

# 更新日志

## v6-r010 - 2026-11-23

**修复拆分后 UI 模块在加载期捕获旧存档表导致三页内容报错，以及主逻辑缺失小地图按钮引用。**

## v6-r009 - 2026-11-23

**滚动框代码移到根目录的 AutoScrollFrame.lua/xml，全部 blp 材质统一归入 assets/，并更新所有路径引用。**

## v6-r008 - 2026-11-23

**统一多语言调用格式：Guides 的来源说明改为字面 `L["..."]`，加载顺序调整为 Data 先于 Guides。**

## v6-r007 - 2026-11-23

**主代码拆分为数据（Data.lua）、功能逻辑（ProtoformSynthesisJournal.lua）与界面交互（UI.lua）三类，并调整加载顺序。**

## v6-r006 - 2026-11-23

**统一多语言机制：Guides 的来源说明改为通过 `L[...]` 读取，三语译文全部移入本地化文件，移除代码内自建语言表。**

## v6-r005 - 2026-11-23

**新增来源说明 tooltip（52 图纸 + 41 材料，简中/繁中/英文三语）、原生地图打点导航，以及只提示新增可制造项的就绪提醒。**

## v6-r004 - 2026-11-23

**修复 12.1.0 已移除的 `MouseIsOver` 导致的修饰键事件报错，改用 `GetMouseFoci()` + `RegionUtil.IsAnyDescendantOfOrSame`。**

## v6-r003 - 2026-11-23

**材料计数纳入战团银行库存（`C_Item.GetItemCount` 的 `includeAccountBank` 传 `true`）。**

## v6-r002 - 2026-11-23

**修复 12.1.5 已移除的 `PLAYERREAGENTBANKSLOTS_CHANGED` 事件导致的注册报错，改用银行槽位事件；默认窗口尺寸改为 500×420。**

## v6-r001 - 2026-11-23

**基于 Protoform Synthesis Field Journal 1.3.11 适配 12.1.5：重命名为 ProtoformSynthesisJournal，迁移废弃 API，精简三语本地化并清理冗余代码。**

<!-- CHANGELOG-ARCHIVE -->

## 2026-12-08 小地图图标永久隐藏修复

ProtoformSynthesisJournalSettings 原为空表，showMinimapButton 从未设默认值，UI.lua:274 的 SetShown(nil) 导致按钮永久隐藏。补初始默认值与 PLAYER_LOGIN 存量补默认。版本 v6-r011。

## 2026-12-08 v6-r012 PSJ 小地图图标显隐兜底

**用户反馈**：PSJ 小地图未显示（收纳盒中也没有），其他 ADEv7.2 插件无此问题。

**根因（对比实证）**：ADE 系列按钮由 Lua CreateFrame 创建后立即 Refresh()，`ApplyAll` 会反复显式 Show/Hide（adeUtilKit/MinimapButton.lua:12,41-47,89）；PSJ 按钮在 XML 里 hidden=true，只在 PLAYER_LOGIN 调一次 Update()，之后收纳盒等的晚 Hide 盖掉后再无刷新。

**改动（独立插件，不搬 ADE 库）**：UI.lua 给按钮加 `Refresh = Update` 别名（ADE 同款入口）；主文件 PLAYER_LOGIN 末尾加 0.5s/2s 延迟 Refresh 兜底，覆盖收纳盒的 0.1s/0.3s 延迟。存档 showMinimapButton 已为 true（用户已勾选），Refresh 会显示图标。版本 v6-r012。

**验证**：Lua 5.1 语法 57 文件通过。进游戏复验：PSJ 小地图图标显示且不被收纳盒延迟 Hide 盖掉。

## 2026-12-08 v6-r013 按 ADE 机制重写小地图图标

**用户要求**：PSJ 图标仍不显示，按 ADE 系列机制重写，但不搬 ADE 库。

**对比根因**：ADE 按钮 Lua CreateFrame 后立即 Refresh（Show/Hide+Place），收纳盒收纳后在盒内 SetAlpha(1)；PSJ XML hidden=true、只 PLAYER_LOGIN 调一次 Update、Refresh 不 SetAlpha(1)——收纳盒 Hide+SetAlpha(0) 后只 Show 仍透明，且 _addonVisible=false 让它不在盒内→两边都不显示。

**改动**：① XML 按钮去掉 hidden=true；② UI.lua 精简自写 PlaceOrbit/AngleFromCursor（照 MinimapOrbit.lua:29-56 算法，不搬库），Refresh 显式 SetAlpha(1)+SetShown+Place，Update=Refresh；③ 加载末尾立即 PlaceOrbit(225) 避免闪位；④ 保留 PLAYER_LOGIN 的 0.5s/2s 延迟 Refresh。版本 v6-r013。

**验证**：Lua 5.1 语法 8 文件通过。进游戏复验：PSJ 图标显示（小地图或收纳盒内）、拖动/点击/tooltip 正常。
