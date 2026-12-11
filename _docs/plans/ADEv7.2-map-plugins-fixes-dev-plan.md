# ADEv7.2 地图插件组修复计划（2026-12-09）

## 一、adeMapExt（4 项）
1. **非中文文案**：zhCN/zhTW 行 86-96 共 11 键仍是英文（MSG_RESET/MM_LEFT/MM_RIGHT/CTX_CLOSE/GROUP_*/HEADING_*/LABEL_MINIMAP）；另新增 `BTN_DEFAULTS` 三语缺失（Options.lua:100,106 回退英文）。全部补齐。
2. **取消显示面板不即时关闭**：Options 传 `panel.showPanel` 等新路径名，Panel.OnPanelSettingChanged（857-884）只判 gw* 旧键 → 不命中。在 Core 暴露 `PATH_TO_GW`（由 DB_MAP 反转），Panel 入口归一化；AddResetRow 补调 OnPanelSettingChanged。
3. **文案**：`PANEL_WorldMapPanel` enUS "Show on World Map"→"Show Map Info Panel"、zhCN→"显示地图信息面板"、zhTW→"顯示地圖資訊面板"（三语 :34 行）。
4. **地图信息面板层级跟随世界地图**：createMapInfoPanel（739-746）固定 FULLSCREEN_DIALOG/100 改动态——在 updateMapInfoPanel 里读 WorldMapFrame 与 BorderFrame 的 GetFrameStrata() 取较高者、level 取较大+100（依据 Blizzard_WorldMap.lua:376-379 GameRule 动态 strata）。

## 二、adeMapTab（1 项）
**WorldQuestHub Tab 避让**：WQH 的 Tab（WorldQuestHubQuestLogTab）无 displayMode，LibWorldMapTabs.PlaceTabs 看不见它；WQH 自身按最低官方 Tab 下方 -3 定位并抬 level+220，盖住 adeMapTab Tab。检测：C_AddOns.IsAddOnLoaded("WorldQuestHub") + `_G.WorldQuestHubDB.list.enabled == true`（WQH Core/Database.lua:54, UI/Config.lua:232, QuestTab.lua:737）。修复：MapTab 新增 `IsWorldQuestHubTabEnabled()` + `AvoidWorldQuestHubTab(tab)`，hooksecurefunc(lib.internal,"PlaceTabs") 后重锚到 WQH Tab 下方一格（TOPLEFT/BOTTOMLEFT,0,-3），子插件 EnsureTab 登记 Tab 引用，延迟 0.05s 排到 WQH AnchorButton 之后。

## 三、adeMapTab_Portal（2 项）
1. **灰色但可勾选**：真实键 `portalButtonSquare`（非 zoneButtonsSquare）。SettingsPanel.lua:240 OnClick 只挡 defaultTab，没挡 parent 禁用 → 加 `RowIsDisabled(key)`（照 Delve SettingsPanel.lua:200-202），RefreshState（261-263）同源。影响 portalDisableMasque + portalTooltipDestination + 5 个 announce*。
2. **方形/圆形切换全黑**：Masque 入组后切圆形未退组（ButtonSkin.lua:128 直接 return），Masque mask/texCoord 覆盖导致图标全黑露出 EdgeShadow；Masque Group.lua:88 同组 AddButton 空操作导致切不回。修复：ApplyGroup（123-144）先 RemoveButton 旧组再按条件入组；CreateStyledButton 保存 iconTexCoord，AddButton 后恢复。参照 adeMinimapPlus/Modules/Collector/Masque.lua:46-78。

## 四、验证
- 三语键齐平；Lua 5.1 语法；进游戏：面板即时隐藏、地图信息面板层级、Tab 避让、按钮形态切换、禁用态点击。

## 实施记录（v7-r002-b002，2026-12-09）
- adeMapExt：三语 93 键齐平（补 11 英文键 + BTN_DEFAULTS）；PANEL_WorldMapPanel 三语改「显示地图信息面板」；Core.PATH_TO_GW 反向映射 + Panel 入口归一化修复面板即时关闭；Options 重置补调；地图信息面板层级在 updateMapInfoPanel 动态跟随 WorldMapFrame/BorderFrame。
- adeMapTab：MapTab.IsWorldQuestHubTabEnabled + AvoidWorldQuestHubTab + RegisterAvoidTab（多 Tab 集合），hooksecurefunc(lib.internal,"PlaceTabs") 后重锚 + 0.05s 回放；Delve/Portal EnsureTab 登记。
- adeMapTab_Portal：SettingsPanel 抽 RowIsDisabled 供 OnClick/RefreshState 同源；ButtonSkin.ApplyGroup 先 RemoveButton 旧组再入组并恢复 iconTexCoord；ZoneTeleportButtons 保存 iconTexCoord。
- 验证：99 个 Lua 文件语法通过；adeMapExt 三语齐平；四插件 TOC/CHANGELOG/README 同步 v7-r002-b002。

## b003 顺位避让修复（2026-12-09）
**用户反馈**：多子插件会建多个 Tab，WQH 启用时只避让第一个且与被避让 Tab 重叠。
**根因**：replayAvoid 用 pairs 遍历 Tab 集合，每个都 `SetPoint("TOPLEFT", wqh, "BOTTOMLEFT", 0, -3)` → 全锚到 WQH 同一格。
**修复**：avoidTabs 改有序数组（RegisterAvoidTab 去重顺序登记）；replayAvoid 改为顺位锚点链 WQH→Tab1→Tab2→...（每个锚到前一个 BOTTOMLEFT,-3），每 8 个按 LibWorldMapTabs 同款换行（TOPRIGHT）；IsShown 过滤隐藏 Tab。63 Lua 语法通过。三插件版本 b003。

## b004 完整复刻 v6 按钮皮肤实现（2026-12-09）
**调研纠正**：用户给出的 ade_UIKit 备份是设置窗库，无按钮皮肤实现；真正参考源是 `_temp/_old_ADE_2/ade_BaseFramework/widget/StyledButton.lua:27-98`（Portal 旧版逐字照抄来源）。当前 v7 的 ButtonSkin.lua/ZoneTeleportButtons.lua 与 v6 备份除命名空间与 b003 补丁外逐字相同——问题不在「少了 UIKit」，而在 Masque 生命周期不完整。
**根因（实证）**：Masque `Core.Skin_Icon`（Core/Regions/Icon.lua:154-171）入组时改写 Icon 的 texCoord/drawLayer/size/锚点并追加 mask；退组 `Core.SkinButton(...,false)`（Core/Button.lua:241）**不恢复**这些。b003 的退组后只恢复 texCoord，残留的 Masque mask + 皮肤尺寸与我们的圆形遮罩叠加 → 图标全黑露出 EdgeShadow；且同组 AddButton 空操作（Group.lua:88）导致切不回。
**修复（完整复刻）**：`ButtonSkin:ResetIconGeometry()` 按参考源 CreateStyledButton:70-87 语义复位 Icon——ClearAllPoints + 按 edgeShadow 内缩/全幅、SetDrawLayer(ARTWORK)、恢复 0.08~0.92 texCoord、倒序移除所有非本插件 mask（GetNumMaskTextures/GetMaskTexture/RemoveMaskTexture 三 API 实证 LibCustomGlow-1.0.lua:83-85）、高亮同形状复位；ApplyGroup 退组后无条件调用。表单按钮无 EdgeShadow 也复位。64 Lua 语法通过。Portal 版本 b004。
