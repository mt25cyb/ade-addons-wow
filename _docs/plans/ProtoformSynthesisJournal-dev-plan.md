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
