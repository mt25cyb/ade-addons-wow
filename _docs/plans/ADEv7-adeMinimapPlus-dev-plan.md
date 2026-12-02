# adeMinimapPlus v7 开发计划

> - v7 第一版 **（历史文档）** 本文描述基于 `!LibAdeKit` 的 v7-r001 架构，该架构已于 2026-12-03 整体备份至 `_backup/ADEv7-v1-2026-12-03/` 并删除，不再执行。
> - v7 第二版（v7-r002+）改用碎片化 `adeUtilKit`，新公约见 `_docs/ADE-v7r2-CodeStyle-Convention.md`，首个插件见 `adeTimePanel/`。


> 状态：**P0–P4 已按本计划落地（v7-r001-b001，2026-12-02 14:17）**；待进游戏逐项验证。
> 本轮只按计划实现，未打包发布；阶段表见第五节，验证清单见第七节。
> 依据：`_temp/_EUI/EllesmereUIMinimap/`、`_temp/_EQoL/EnhanceQoL/` 磁盘当前内容；ADE v7 公约见 `_docs/ADE-v7-CodeStyle-Convention.md`。
> 原则：一切结论带真实文件路径:行号；举例只是部分情况，已全量检索同类；不写入只读目录（`z-ref_*`、`wow-textures/`）。

## 〇、目标与范围（2026-12-02 按用户新指示重写）

新建独立插件 `adeMinimapPlus`（ADE v7，12.1.5 / Interface 120105）：

1. **外观只做暴雪原生**：不实现 EUI 自绘外观与 Classic WoW UI、不做 Forever 分支。所有外观都是"在暴雪原生小地图框架上做修改/调整"：直接操作原生 `Minimap` / `MinimapCluster` / `MinimapBackdrop` / `MinimapCompassTexture`，复用暴雪 atlas 与 NineSlice 模板，不自建替代地图。
2. **参考 EQoL 的小地图调整**：方形化、背景/边框、隐藏原生元素、Cluster 缩放、追踪按钮整理、图标重定位、鼠标悬停显隐。
3. **加入 EUI 的额外按钮与小地图按钮收纳**：好友在线、宝库、M+ 传送门、日历邀请脉冲等额外按钮；第三方小地图按钮扫描 + 飞出网格收纳 + Shift 拖动。
4. **加入能用于暴雪原生小地图框架的功能**：7 项信息文字与 EQoL 统计合并、滚轮缩放与记忆、中键微菜单、可见性/不透明度、FarmHud 兼容。
5. **完全脱库**：不依赖任何外部库、插件、框架；只从 LibAdeKit 取最小依赖，代码按 ADE v7 公约改造。
6. **材质最小化**：只从参考源提取必需素材；能用暴雪原生 atlas/纹理的一律不拷贝。

## 一、范围重写后的功能取舍

### 1.1 明确不做（新指示）

| 不做项 | EUI/EQoL 依据 | 理由 |
|---|---|---|
| EUI 自绘外观（square/rectangular/textured_circle 自绘、solid/textured 边框引擎、Forever 方框架） | `EllesmereUIMinimap.lua:48`；`EUI_Minimap_Apply.lua:318-388`；`EUI_Minimap_Styles.lua:553-673` | 用户明确"不需要 EUI 自绘与 Classic" |
| Classic WoW UI 贴图（vanilla 圆环/横幅/缩放按钮） | `EUI_Minimap_Styles.lua:735-824` | 同上 |
| EUI `useBlizzardStyle`/`useClassicStyle` 双开关与会话锁存 | `EllesmereUIMinimap.lua:31-38`；`EUI_Minimap_Styles.lua:264-322` | 只有一种外观，无需样式切换 |
| EUI 27 个 crop TGA / 矩形遮罩 / housing PNG | `_temp/_EUI/EllesmereUIMinimap/Media/` | 自绘裁剪专用；暴雪原生样式零引用（核对 `EUI_Minimap_Styles.lua:156,165` 仅在自绘分支） |
| EUI 框架移植（Lite.NewAddon/NewDB、NewInternals、边框引擎、主题/字体调度、Unlock Mode、可见性调度、像素对齐） | 旧版计划第四节 | 用户要求脱库；改为自写最小实现 |
| EQoL 12 个第三方库（Ace/LibStub/LSM/LDBIcon 等） | `EnhanceQoL/EnhanceQoL.toc:28-45` | 用户要求不依赖外部库 |
| Button Bin 整箱收纳 | `EnhanceQoL.lua:5838-5975` | 与飞出网格重复 |

### 1.2 保留并改造为原生框架可用

| 功能 | 来源与真实依据 | 原生框架下的落地方式 |
|---|---|---|
| 暴雪指南针 / 顶栏几何 | `EUI_Minimap_Styles.lua:437-541` | 只改 `MinimapBackdrop`/`MinimapCompassTexture` 的父级、锚点、尺寸（`215*s×226*s`），保留原生子帧与旋转逻辑；顶栏自绘帧套 `NineSliceUtil.ApplyLayoutByName(...,"UniqueCornersLayout","ui-hud-minimap-button")`，**不移动暴雪 `BorderTop`**（避免撑大 Edit Mode 布局矩形） |
| 方形化 | EQoL `EnhanceQoL.lua:4939-4972`；EUI `EUI_Minimap_Apply.lua:238-244` | `Minimap:SetMaskTexture("Interface\\BUTTONS\\WHITE8X8")` + 全局 `GetMinimapShape()="SQUARE"` + `SetArch/Quest/TaskBlobRingAlpha/Scalar(0)`；`PLAYER_ENTERING_WORLD` 后重刷。与暴雪指南针共存时隐藏指南针纹理（EQoL 同款） |
| 背景 / 边框 | EQoL `EnhanceQoL.lua:4974-5221` | 外挂 `BackdropTemplate` 帧（不自建地图），层级 `Minimap-1`，`EnableMouse(false)`；边框只做 solid 条带（`WHITE8X8`），不做 EUI textured 边框引擎 |
| Cluster 缩放 / 解除夹持 | EQoL `EnhanceQoL.lua:5223-5274` | `SetClampedToScreen` + 保持锚点缩放；`InCombatLockdown()` 且受保护时跳过 |
| 隐藏原生元素 | EQoL `EnhanceQoL.lua:5452-5532`；EUI `EUI_Minimap_Layout.lua:365-382` | 按 `hiddenMinimapElements` 收集 Tracking/GameTime/Mail/Zoom/ZoneInfo 并 `SetAlpha(0)+EnableMouse(false)`；`EventUtil.ContinueOnAddOnLoaded("Blizzard_TimeManager",...)` |
| 追踪按钮整理 | EQoL `MapNavigation.lua:3768-3877`；`Core/MinimapTrackingMouseover.lua:1-73` | 自建 holder（atlas `ui-hud-minimap-button`）+ 原生 Tracking 隐藏 + Scale 钳制 0.5–2.0 + 0.1s OnUpdate 悬停显隐 |
| 图标重定位 | EQoL `MapNavigation.lua:3879-4060` | `GameTimeFrame`/Mail/`AddonCompartmentFrame` 重锚 Minimap；等 `Blizzard_Minimap` 加载后再做 |
| 按钮扫描 / 飞出收纳 | EUI `EUI_Minimap_Buttons.lua:309-380`；`EUI_Minimap_Flyout.lua:31-32,573-603` | 扫 `Minimap:GetChildren()`，宽度门限 20、黑名单、`LibDBIcon10_` 特判；飞出网格 24px/4px/4 列 + 8 种行列模式；Shift 拖动存 `btnPositions`。不引 LDBIcon，黑名单直接照抄常量 |
| **额外按钮行（固定顺序 + 收纳按钮）** | EUI `EUI_Minimap_Layout.lua:1124-1180,1237-1300`；`EUI_Minimap_Flyout.lua:624-650`；`EUI_Minimap_Indicators.lua:126-505` | **按 EUI 同款设计：固定排列顺序的几个额外按钮 + 收纳按钮**。收纳开关 `flyoutToggle`（atlas `Map-Filter-Button`）是整行的起始锚点，先 `PlaceRowButton` 定位；随后额外按钮按 `extraBtnOrder` 依次 `PlaceRowButton`，未取消分组的第三方按钮再通过 `ungroupedButtons[name]` 排序追加在行尾。固定顺序默认 `{ "greatVault", "friendsOnline", "portals" }`（`Layout.lua:1299`，旧存档缺键时由 safety net 补齐），设置页可拖改 `extraBtnOrder`。全部用原生 atlas：`greatVault-whole-normal`、`housefinder_neighborhood-friends-icon`、M+ 传送门、日历邀请脉冲 `Interface\Calendar\EventNotificationGlow`。**不做逐按钮自由散点布局**，行位置由 `btnRowPosition`（8 种模式）+ `btnRowSpacing/Distance` 统一控制 |
| 7 项统计文本 | EQoL `MapNavigation.lua:3723,3558-3649,4281-5140`；EUI `EUI_Minimap_Info.lua:108-218` | 合并为一套：`time/fps/latency/durability/location/subzone/coordinates`；EUI 九锚点表 + EQoL 阈值配色/间隔/decimals/实例隐藏；EUI 原有的独立时钟/区域/FPS 渲染不再单独实现 |
| 副本难度 | EUI `EUI_Minimap_Apply.lua:1084-1187`；EQoL `Submodules/InstanceDifficulty.lua` | 保留 EUI 文字方案（ID→字母 + M+/Delve 层数），并把原生 `MinimapCluster.InstanceDifficulty` 重锚 Minimap 兼容 |
| 滚轮缩放 / 记忆 | EUI `EUI_Minimap_Apply.lua:177-212`；`EUI_Minimap_Buttons.lua:159-182` | 透明覆盖层 `SetPassThroughButtons("LeftButton","RightButton")`，滚轮 0–5 级，中键微菜单；`savedZoom`/`zoomResetSeconds`；关闭时把滚轮交还相机 |
| 中键微菜单 | EUI `EUI_Minimap_Lifecycle.lua:226-414` | `SecureActionButtonTemplate,SecureHandlerStateTemplate` + `/click <MicroButton>` + `RegisterStateDriver` 战斗切换；不复制 EUI 可见性调度器，简化为 `RegisterStateDriver` 直驱 |
| 可见性 / 不透明度 | EUI `EUI_Minimap_Lifecycle.lua:32-64,120-201` | 10–100 归一化；`RegisterStateDriver` + 战斗/坐骑/无目标等条件；FarmHud 时交还透明度（`:612-666`） |
| Edit Mode 兼容 | EUI `EUI_Minimap_Lifecycle.lua:66-104,106-118` | `Minimap:SetIconScale(v/100)`，hook `MinimapCluster:SetIconScale` 抢回；Edit Mode 选中框 `SetAlpha(0)`+禁鼠标；不写 Cluster 布局键 |

## 一·补、小地图按钮行设计（用户 2026-12-02 明确）

**EUI 的真实形态**（非散点自由摆放）：小地图图标 = **固定排列顺序的几个额外按钮 + 一个收纳按钮**，整行按统一规则排布。

- 收纳开关先定位：`CreateFlyoutToggle()`（`EUI_Minimap_Flyout.lua:624-650`）创建按钮，atlas `Map-Filter-Button`（按下态 `-down`），尺寸取 `interactableBtnSize`，锚 `BOTTOMRIGHT, Minimap, BOTTOMLEFT, 0, 0`。
- `PlaceRowButton(btn)`（`EUI_Minimap_Layout.lua:1124-1140`）是**唯一的行排列函数**：按 `rowMode.dirX/dirY` 决定横向或纵向推进，`adv` 按按钮宽/高 + `rowGap` 步进；8 种行列模式见 `EUI_Minimap_Flyout.lua:573-603`（`blUp/tlDown/brUp/trDown/tlRight/trLeft/blRight/brLeft`）。收纳开关先走一次 `PlaceRowButton`，成为整行起点。
- 固定额外按钮随后按 `extraBtnOrder` 依次排入（`EUI_Minimap_Layout.lua:1288-1298`）：默认顺序 `{ "greatVault", "friendsOnline", "portals" }`；旧存档缺 `extraBtnOrder` 时由 safety net `:1299` 补齐；设置页支持拖动改变顺序（`EUI_Minimap_Options.lua:812-851`）。
- 未分组的第三方按钮用 `ungroupedButtons[name]` 的数值 order 排序（`EUI_Minimap_Layout.lua:1160-1171`），追加在固定按钮之后；其余第三方按钮进飞出网格。
- `hideExtraBtns` 逐项控制显隐（greatVault/friendsOnline/portals/groupButton）；`mouseoverExtraBtns` 让整组悬停才显（`EUI_Minimap_Layout.lua:559-563`）。

**adeMinimapPlus 照此实现**：`Settings.extraBtnOrder`（默认上列三项，可拖动排序）、`Settings.hideExtraBtns`（四项开关）、`Settings.btnRowPosition`（8 模式）、`Settings.btnRowSpacing/Distance`、`Settings.interactableBtnSize`、`Settings.flyoutCols`（默认 4）。**不实现**逐按钮自由坐标摆放（EUI 的 `freeMoveBtns`/`btnPositions` 仅作为收纳按钮之外的可选增强，首期不做）；按钮行只按固定顺序 + 统一锚点排列。

## 二、功能重叠处理（更新后）

1. **坐标/时钟/FPS/区域**：统一走 EQoL 7 项统计框架，EUI 只贡献九锚点表与"时钟读暴雪 CVar、左键 ToggleTimeManager"交互。EUI 独立时钟/区域/FPS 渲染代码不移植。
2. **方形化**：只取 EQoL 方案（基于原生 `SetMaskTexture`），不做 EUI 遮罩系统。
3. **按钮整理**：飞出网格保留，Button Bin 不做；EQoL 的 holder 用于追踪按钮，EUI 黑名单用于飞出扫描，两者互补不冲突。

## 三、拟建结构（ADE v7，零外部依赖）

```
adeMinimapPlus/
├── adeMinimapPlus.toc          Interface 120105 / Author ADE 阿德 / SavedVariables ADEDB_MINIMAPPLUS
├── InitDB.lua                  ns.defaults.settings.* 单一真源
├── Locales/{enUS,zhCN,zhTW}.lua
├── Core.lua                    命名空间 + 元数据 + 存档合并 + 调度
├── Libs/embeds.xml             唯一加载入口（仅 LibAdeKit 最小集）
├── Libs/…                      Core/Namespace, Core/Config, Function/Callbacks,
│                               Widget/Kinds, Parts, KeyButton, StaticText, OptionRow,
│                               WindowFrame, WindowLayout, WindowMixin, WindowTabs,
│                               WindowPage, WindowFooter, Tooltip, OptionsStub,
│                               Function/Icon, Widget/MinimapButton
├── Modules/
│   ├── Native.lua              原生帧锚定/指南针/顶栏/Edit Mode/Cluster 缩放
│   ├── Shape.lua               方形化 + 背景/solid 边框 + 隐藏原生元素（EQoL 路线）
│   ├── Stats.lua               7 项统计统一渲染（EQoL 框架 + EUI 锚点）
│   ├── Buttons.lua             第三方扫描 + 飞出网格 + Shift 拖动 + 悬停
│   ├── Extras.lua              好友/宝库/传送门/日历邀请 + 追踪按钮 holder
│   ├── Zoom.lua                滚轮覆盖层 + 缩放记忆 + 中键微菜单
│   └── Visibility.lua          不透明度 + RegisterStateDriver + FarmHud 兼容
├── UI/Settings.lua             RegisterTab 设置窗（导航树 + 选项区，ADE v7 风格）
├── CHANGELOG.md / README.md
```

**LibAdeKit 最小依赖**（按 `!LibAdeKit/IMPORT.md:46-66` 与 b010 实际状态）：完整设置窗 17 文件 + `Function/Icon.lua` + `Widget/MinimapButton.lua`（额外按钮角度定位）+ `Function/OptionsStub.lua`（原生设置入口）+ `Function/Meta.lua`（元数据）。不引入 `ScrollTabs`/`WindowSearch`/`Search`（b006 已移出加载链）、不引入 ContextMenu/ListRow/CheckGrid/TabOrder/Cards。

## 四、材质（仅提取所需）

| 材质 | 用途 | 处理 |
|---|---|---|
| 暴雪原生 atlas：`ui-hud-minimap-button`、`UI-HUD-Minimap-Tracking-*`、`UI-HUD-Minimap-Mail-*`、`UI-HUD-Calendar-*`、`greatVault-whole-normal`、`housefinder_neighborhood-friends-icon`、`Interface\Calendar\EventNotificationGlow` | 追踪/邮件/日历/宝库/好友/邀请脉冲/飞出开关 | **不拷贝**，直接用原生 atlas（EUI `EUI_Minimap_Layout.lua:107-219`、`EUI_Minimap_Indicators.lua:30-56,126-393`） |
| `Interface\BUTTONS\WHITE8X8`、`Interface\Minimap\UI-Minimap-Background` | 方形遮罩、solid 边框、背景 | **不拷贝**，暴雪原生纹理 |
| EUI `Media/crop/*.tga`(27)、`minimap_rectangular-crop-mask.tga`、`housing-minimap.png` | 自绘裁剪/住宅覆盖 | **不拷贝**（新范围不用自绘外观；住宅覆盖在原生框架下用 `MinimapBackdrop` 自带 atlas） |
| EQoL `Icons/LatencyHome.tga`、`LatencyWorld.tga` | 延迟统计 home/world 图标 | **不拷贝**，按图标三态规范改用原生 atlas 或 `|A…|t`；若确需 FilePath，仅拷这两个 TGA 到 `assets/textures/`，不改源 |

**结论**：按新范围，参考源材质**预计零拷贝**；唯一例外是延迟图标（若原生 atlas 无合适替代）。插件图标统一用自备 `wow-textures/ade_128.tga`（只读源，拷贝到 `assets/textures/`）。

## 五、阶段划分（P0 → P4）

| 阶段 | 内容 | 验收 |
|---|---|---|
| **P0 骨架** | TOC/InitDB/Locales/Core/Libs 最小集；RegisterTab 设置窗骨架与原生入口 | 单独启用无 error；左导航切换正常；标题栏显示插件名 |
| **P1 原生框架与外观** | 原生 `Minimap` 锚定/指南针/顶栏/Edit Mode；EQoL 方形化 + 背景/solid 边框 + Cluster 缩放 + 隐藏原生元素 | 与原生小地图共存无视觉破损；指南针旋转正常；Edit Mode 无布局矩形膨胀 |
| **P2 统计合并** | 7 项统计 + 九锚点 + 阈值配色/间隔；副本难度文字 | 逐项开关/定位/配色生效；坐标实例内隐藏；不出现两套时钟 |
| **P3 按钮行与收纳** | 第三方扫描 + 飞出网格；**固定顺序额外按钮行（收纳开关为行首 + greatVault/friendsOnline/portals 依次）** + 顺序拖动 + 8 种行模式 + 悬停显隐；追踪按钮 holder | 按钮行按固定顺序排列、无散点漂移；拖动改 `extraBtnOrder` 后立即重排；飞出 8 模式可用；战斗中无 protected 错误 |
| **P4 操作/可见性** | 滚轮缩放与记忆 + 中键微菜单 + 不透明度/条件可见性 + FarmHud 兼容 | /reload 后落点/缩放保留；战斗中微菜单可用；FarmHud 时交还透明度 |

## 六、明确不做（汇总）

- 不做 EUI 自绘外观、Classic、Forever 分支与双样式切换。
- 不做 EUI 27 个 crop TGA 等自绘素材；住宅覆盖用原生 atlas。
- 不做 Button Bin、EQoL 强制方形路径（只取方形化技巧）、任何第三方库。
- 不改 `z-ref_*` 与 `wow-textures/`；不打包发布（无明确指令）。
- 不引入 Forever/多版本 TOC；v7 只支持 12.x 正式服。

## 七、验证清单

1. 加载顺序：TOC → embeds → Locales → InitDB → Core → Modules → UI；无 `tContains(nil)`、`SetText(nil)` 类错误。
2. 原生小地图：指南针/时钟/任务圆环/追踪按钮在各项开关下表现正确；关闭插件后完全恢复原生。
3. 方形化与背景/边框：开关切换后无残影；FarmHud 激活时交还控制。
4. 7 项统计逐项开关/锚点/配色/间隔；坐标实例内隐藏；延迟图标正常。
5. **按钮行**：收纳开关在行首，额外按钮按 `greatVault→friendsOnline→portals` 固定顺序排列；拖动改顺序后重排正确；8 种行模式无重叠。飞出网格 8 种模式、中键微菜单战斗中可用、滚轮缩放记忆。
6. 设置窗：三页导航、无顶部标签条/搜索栏/关闭按钮、标题栏显示插件名、原生入口可打开。
7. Lua 结构检查、TOC/embeds 引用完整、版本四件套同步。

## 八、开工前 API 核验结论（2026-12-02 已执行）

按 `wow-api-lookup` 流程查证：

1. **六个 BlobRing setter 可用**：`Minimap:SetArchBlobRingAlpha/Scalar`、`SetQuestBlobRingAlpha/Scalar`、`SetTaskBlobRingAlpha/Scalar` 均在 `z-ref_wow-dev-doc/wow_API_wiki.gg/_2-1_Widget_API.md:2024,2026,2050,2052,2066,2068` 有原文；12.x 变更总览零移除记录。方形化时按 EQoL 关三组。
2. **`GetMinimapShape` 无依据**：在 `z-ref_wow-dev-doc/` 与 `z-ref_wow-dev-git/wow-ui-source/` 全库检索零命中。**不使用**；方形化只做 `Minimap:SetMaskTexture("Interface\\BUTTONS\\WHITE8X8")` + BlobRing 归零（EQoL 的 shape 覆盖不移植）。
3. **图标缩放**：`Enum.EditModeMinimapSetting.IconScale` 在 `z-ref_wow-dev-git/wow-ui-source/Interface/AddOns/Blizzard_APIDocumentationGenerated/EditModeManagerConstantsDocumentation.lua:522,532` 有据；实际缩放走 `MinimapCluster:SetIconScale(scale)`，其内部调 `Minimap:SetIconScale`（`Blizzard_Minimap/Mainline/Minimap.lua:417-418`）。按此实现，不臆造 `Minimap:SetIconScale` 的 wiki 条目。
4. **延迟图标**：原生 atlas 足够（延迟文字内联色码 + 短标签），参考源 `LatencyHome.tga`/`LatencyWorld.tga` **不拷贝**，零材质移植。
