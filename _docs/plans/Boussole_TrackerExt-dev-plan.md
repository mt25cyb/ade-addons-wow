# Boussole_TrackerExt 开发计划

状态：P0–P4 代码已全部落地（2026-11-15），全增强层游戏内验证通过，**1.2.0 正式发布**
日期：2026-11-15
目标客户端：12.1.5（TOC `## Interface: 120105`）
宿主插件：Compass / Boussole（`_temp/Boussole`，TOC 版本 1.0.0，Interface 120007）
参考插件：CompassHUD（`_temp/CompassHUD`）

---

## 〇、结论先行

1. **Boussole 支持子插件挂载，但能力分两层**：
   - **官方 API 层（`_G.BoussoleAPI` v1，文档完整）**：支持外部图钉发布（`RegisterProvider`/`AddPin`/`UpdatePin`/`SetPinVisible`）、程序化选中（`Compass:SelectPin(itemKey)`）、全局事件监听（`PIN_ADDED` 等）。**「地图/ObjectTracker 点击目标上罗盘」「用户 Pin 追踪」可以纯官方 API 实现**。
   - **内部层（`Compass._internal`，非文档接口）**：贴边箭头、追踪目标放大、高亮颜色均需在罗盘帧上叠绘自有层，必须引用 `I.frame`、`I.pinFrames`、`I.CONFIG`、`I.getHeadingDegrees`/`I.getDisplayValues`。策略：启动时探测 `_internal` 与关键字段存在性，缺失时优雅降级（仅保留官方 API 能力），不崩不半渲染。
2. **功能缺口确认（真实代码证据）**：Boussole 全库**零引用** `C_SuperTrack`/`GetUserWaypoint`（检索仅命中图标表里的 SuperTracked 名字贴图），即原生罗盘完全不感知超级追踪与用户航点。缺口全部成立。

---

## 一、子插件挂载能力分析（证据）

### 1.1 官方 API 已覆盖的能力

| 能力 | 证据 |
| --- | --- |
| 外部图钉进入罗盘渲染 | `API/ExternalPins.lua:218-252` `I:GetCompassItems(targetMapID)` 产出罗盘条目；`Compass/Data.lua:121-124` `I.collectMapItems` 末尾注入外部条目 |
| 图钉 key 规则 | `API/README.md:54`：`external:<Provider>:<PinID>`；该 key 即罗盘 `ItemKey` |
| 程序化选中（=罗盘追踪态） | `API/Compass.lua:158-167` `Compass:SelectPin(itemKey)`；选中态在 `Compass/Render.lua:90-101`：视野外也显示并 clamp 到边缘（`Render.lua:92-97`，边距 `I.CONFIG.selection.margeBord=18`）、`Compass/Pins.lua:377-395` `I.updatePinEmphasis` 放大 ×1.16 + 显示 `OBJFX_Glow` 光晕 |
| 跨图投影 | `API/ExternalPins.lua:223-225` 目标不在当前地图时 `Boussole.NativeMapPins:GetPositionOnMap(...)` 投影 |
| 图钉 icon 三态 + 组合图标 + compassScale | `API/README.md:189-231`（atlas/fileID/path/descriptor、`iconLayers`、`compassScale` 0.2..4）、`Compass/Pins.lua:384-389` 组合图标渲染 |
| 生命周期 | `API/README.md:274-297`：`ClearPins`/`Unregister`/`Batch`/`onExpire`；重载后需重新注册（Boussole 不持久化外部图钉） |

### 1.2 官方 API 未覆盖、必须走内部层的能力

| 需求 | 缺口证据 | 所需内部字段 |
| --- | --- | --- |
| 贴边侧箭头（超出视野半角变横向箭头钉在边缘） | `Compass/Render.lua:90-105`：非选中图钉超出 `displayField` 直接 `Hide`；选中图钉仅 clamp、无侧箭头 | `I.frame`（挂载叠层父帧）、`I.getHeadingDegrees`、`I.getDisplayValues`（`Render.lua:9-11` 同源角度→像素数学）、`I.CONFIG.suivi/selection` |
| 追踪目标放大比例可配 | `Compass/Core.lua:112` `multiplicateurIcone = 1.16` 写死；`Compass/Pins.lua:385` 应用 | 需每帧在 `updateVisuals` 之后对 tracked pin 叠加重设尺寸（不 hook 内部函数，走自有叠层） |
| 高亮颜色可配 | `Compass/Core.lua:113-116` 光晕 `OBJFX_Glow`/36px/0.62 固定 | 自绘 halo 纹理（`SetVertexColor`）叠在 tracked pin 上，不碰 `pin.Glow` |
| 访问入口 | `Compass/Pins.lua`、`Render.lua` 顶部 `local I = Compass._internal` | `Boussole.modules.Compass._internal` |

### 1.3 挂载结论

- **P1（目标源 + 发布 + 选中）纯官方 API，零内部依赖**。
- **P2（边缘指示层）/ P3（追踪强调层）依赖 `_internal`**，兼容策略见 §四 P0。

---

## 二、功能差距逐项分析（CompassHUD → Boussole）

> CompassHUD 侧证据见其主文件 `CompassHUD.lua`（下称 CHL）；行号来自本仓调研记录。

| # | 功能 | CompassHUD 实现 | Boussole 现状 | TrackerExt 方案 |
| --- | --- | --- | --- | --- |
| 1 | 地图/ObjectTracker 点击目标上罗盘 | 事件 `SUPER_TRACKING_CHANGED`（CHL:5852）+ `GetHighestPrioritySuperTrackingType()` 分流 Quest/UserWaypoint/MapPin/Vignette（CHL:4854-4964） | 无（罗盘只能点击罗盘自身图钉选中；`I.selectedPinKey` 仅由 `Compass:SelectPin`/路线/罗盘点击写入） | P1：监听同类事件，解析当前超追踪目标 → 发布 provider pin → `Compass:SelectPin(external key)` |
| 2 | 用户 Pin（地图手放标记） | `USER_WAYPOINT_UPDATED` + `C_Map.GetUserWaypoint`（CHL:4877-4895） | 无 | P1：同上，作为 `SuperTrackingType.UserWaypoint` 分支；需核验 `C_Map.CanSetUserWaypointOnMap` 决定显示条件 |
| 3 | 指针保持在 HUD 上（PointerStay） | `Options.PointerStay`（CHL:1738），视野外 clamp：`x = texturePosition()*side*visible`（CHL:3785-3807） | 仅「选中/路线图钉」clamp（Render.lua:92-97），且无开关、无侧箭头语义 | P2：自绘边缘指示层，复用 Boussole 的角度数学（`displayField`/`pixelsPerDegree`），超界 clamp + 侧箭头 |
| 4 | 超出 HUD 指示器（侧箭头） | 独立 `arrowTexture`（atlas `NPE_ArrowUp`，scale 0.75，`SetRotation(±PI/2)`，CHL:3737-3740、3796-3804）；可旋转箭头纹理则直接转 90° | 无 | P2：同上，箭头 atlas 可配 |
| 5 | 隐藏指向其他大陆的指针（HideFar） | HBD world instance 比较（CHL:3781、4695-4699）；`Options.HideFar` 默认 false | Boussole 把跨图目标投影到当前地图显示（`GetPositionOnMap`），无大陆过滤 | P2：玩家 mapID 与目标 mapID 各自上溯 `C_Map.GetMapInfo().parentMapID` 至大陆级比较（实现时核验 NativeMapPins 是否已封装 instance 信息，避免重复造轮子） |
| 6 | 对指针使用地图转换（UseCurrentMap） | `C_SuperTrack.GetNextWaypointForMap(playerMapID)` 用传送点/入口坐标替换目标坐标 + 名称后缀（CHL:4681-4693） | 无（仅几何投影） | P2：可选实现；注意与「跨图投影」的叠加语义（转换点优先于投影点） |
| 7 | 追踪目标放大 + 可配比例 | 指针 `scaleMultiplier`（任务 1.5）/`textureScale` 体系（CHL:3619、5292-5331） | 固定 ×1.16 | P3：叠层放大，比例可配 |
| 8 | 高亮颜色可配 | 文本色金色固定，指针本体不着色（CHL:5320-5330） | `OBJFX_Glow` 白色 halo 固定 | P3：自绘 halo，颜色可配 |

**用户补充发现对应的根因**：
- 「必须在罗盘上点击才能追踪」：Boussole 的追踪态就是 `I.selectedPinKey`，只由罗盘点击/路线写入（`API/Compass.lua:158`、`Compass/Core.lua` 路线模块）——缺超级追踪输入源（表 #1/#2）。
- 「地图点击后罗盘图标更新成带 pin 小标记但被缩小」：超追踪 POI 的组合图标经世界地图图钉捕获进入罗盘（`Compass/WorldMap.lua:505-530` `I.captureWorldMapPins` 缓存条目），尺寸走捕获值/分类 `compassScale`，且不带选中态——P3 强调层直接对症；P1 的 SelectPin 补上追踪态。

---

## 三、子插件设计

### 3.1 基本信息

- 目录：`Boussole_TrackerExt/`（独立 AddOn 目录，非 Libs 内置）。
- TOC：`## Interface: 120105`；`## Dependencies: Boussole`（硬依赖，无 Boussole 不加载）；`## SavedVariables: BoussoleTrackerExtDB`；`## IconTexture` 按 ADE 约定自备素材。
- 命名空间：`local Addon = LibStub and LibStub:GetAddon("Boussole_TrackerExt")`（自管 `Addon` 表即可，不引 Ace3）。
- 设置页：**挂载进 Compass 原生设置树**（2026-11-15 确认）：自建 canvas panel 后 `Settings.RegisterCanvasLayoutSubcategory(Boussole.modules.Options._internal.panels.root.category, panel, "TrackerExt")`，作为 Compass 设置下的子分类（对齐 Boussole 自身子页结构 `Options/Core.lua:12-18`）；注册包 pcall，失败或用户选择独立条目时回退 `Settings.RegisterCanvasLayoutCategory` + `RegisterAddOnCategory` 同级独立面板。控件绘制仍按工作区基线（`## OptionalDeps: ade_AddonFramework` 软依赖 + `GetFramework()` 软探测，缺失时以 Slash 提示不可配置）。存储统一 `settings.*`。
- 本地化：enUS/zhCN/zhTW 走 Locales 目录。

### 3.2 模块结构

```
Boussole_TrackerExt/
├── Boussole_TrackerExt.toc
├── Locales/（Init + enUS/zhCN/zhTW + Load）
├── InitDB.lua        —— 设置默认值（ADE 系列样式：DEFAULTS.settings，行尾注释对应 Locales 选项名）
├── Core.lua          —— API 探测（BoussoleAPI:IsCompatible(1) + _internal 能力探测）、SV 初始化、模块装配
├── Sources.lua       —— 超追踪目标源：事件监听 + 四类分流，产出统一目标描述
├── Pins.lua          —— 固定产出 {mode="below"}（仅刻度下方追踪层）
├── Overlay.lua       —— 边缘指示层（P2）：贴边箭头帧 + 每帧角度驱动
├── Emphasis.lua      —— 追踪强调层（P3）：刻度下方「图标 + 名称 + 距离」块 + 颜色 halo + 每帧平滑重定位
├── Scale.lua         —— 罗盘刻度数字（仿 CompassHUD，30° 间隔，每帧复用宿主刻度投影）
├── Options.lua       —— 设置页（挂进 Compass 原生设置树，暴雪 12.x 原生控件）
└── assets/textures/  —— 图标素材
```

### 3.3 关键设计决策

1. **Pins 发布策略**：provider ID = `Boussole_TrackerExt`；同一时刻最多发布 1 个「当前超追踪目标」pin（id 固定 `supertracked`），用 `SetPin` upsert + `UpdatePin` 事件驱动更新。`showOnCompass=true`，`showOnMap=false`（不污染地图，地图已有原生显示）。
2. **SelectPin 管理**（`SelectPin` 是 toggle 语义，重复调用会取消选中）：
   - 维护 `lastSelectedKey`，仅当目标 key 变化时调用一次；
   - 新增选项「罗盘手动选中优先」（默认开）：用户在罗盘上手动点选其他图钉（可通过罗盘点击/`I.selectedPinKey` 变化感知，实现时核验事件或轮询）后，暂停自动重选，直到超追踪目标再次变化。
3. **重复图钉处理（2026-11-15 定稿：双模式呈现）**：超追踪 POI 的捕获图钉**永不隐藏**（Boussole 原生位置不变）。呈现模式做成下拉：
   - **模式 A「下方追踪层（额外添加）」默认**：TrackerExt 发布的追踪 pin 放在**刻度条下方**（`I.CONFIG.barre.positionY=4`、bar 高 10，pin 中心 y≈-8），与捕获图钉上下分离、同角度时天然对齐成「上下双标」。实现注记：
     - viewport 有 `SetClipsChildren(true)`（`Compass/Frame.lua:22`），下方 pin 必须父级挂 `I.frame`（不可挂 ScaleViewport，否则越出框底被裁剪）；
     - **名称/距离标签跟随 pin**：自建 FontString 锚在 pin 帧下方、随角度平移，替代居中文本（原生 `TrackedName`/`TrackedDistance` 固定居中挂在框底 `Frame.lua:32-50`，与中心位 pin 碰撞）；
     - **信息接管**：TrackerExt pin 处于罗盘选中态期间（`I.selectedPinKey == external key`）每帧 `SetShown(false)` 隐藏原生 `TrackedName`/`TrackedDistance`，取消选中/清除目标立即恢复——不 hook 内部函数，只 SetShown，可逆。
   - **模式 B「接管对应图钉」**：匹配超追踪目标对应的**单个**捕获图钉并选中它，不再添加下方 pin。匹配机制（证据 `Compass/WorldMap.lua:436-448`）：
     - 捕获缓存条目自带 `key="worldmap:<template>:<mapID>:<x10000>:<y10000>"` + `name/mapID/mapX/mapY/icon`，key 即罗盘图钉 `ItemKey`；
     - 超追踪目标坐标（任务 POI/地图 Pin/用户航点同源）经 `Boussole.NativeMapPins:GetPositionOnMap` 投影到玩家地图，与缓存条目做坐标距离匹配（阈值容差 + 名称/图标辅助消歧，多候选取最近）；
     - 匹配成功 → `Compass:SelectPin(captured key)` → Boussole 原生选中态全部落在该图钉上（halo/放大/视野外 clamp/名称距离文本），零渲染侵入；P3 叠层对这一个 pin 提供可配放大与颜色；
     - **回落**：匹配不到（用户 Pin、无 POI 标记的任务、Vignette、跨图目标、缓存缺失）→ 回落模式 A 下方层；
     - 匹配节流：目标变化或地图扫描（`I.lastWorldMapPinScan`）后才重算，不逐帧匹配。
4. **Overlay 数学**：与罗盘同源——`heading = I.getHeadingDegrees()`、`displayWidth, _, _, displayField = I.getDisplayValues()`、`pixelsPerDegree = displayWidth / (displayField*2)`（对齐 `Compass/Render.lua:9-11`）；目标角度 `relative = normalizeAngle(bearing - heading)`；超界时 `x = ±(displayWidth/2 - marge)` + 侧箭头 `SetRotation(PI/2 * side * -1)`（对齐 CompassHUD CHL:3785-3807）。
5. **Emphasis 实现**：不 hook `I.updatePinEmphasis`/`I.updateVisuals`（避免函数指针覆盖被 Boussole 更新破坏）；每帧（OnUpdate，节流对齐罗盘刷新）遍历 `I.pinFrames` 找 `ItemKey == trackedKey`，在其上叠自有放大 icon 层 + halo（父帧设为 pin 帧，`frameLevel` 高于原 Icon）。原 Icon 尺寸不动（Boussole 每帧会重设，改了也会被覆盖——这也决定了「放大」必须走叠层而非 `SetSize`）。
6. **跨大陆判断**：P2 实现时先核验 `Boussole.NativeMapPins` 是否已暴露 world instance/大陆信息；若无则自写「mapID 上溯 parentMapID 至 continent」工具，并与 CompassHUD 的行为语义对齐（HideFar 默认关）。
7. **Secret/安全**：位置坐标、SuperTrack 类型均非 secret 数值路径；罗盘帧非 secure frame，OnUpdate 改 alpha/位置/尺寸安全；战斗中无 secure 交互创建。
8. **降级矩阵**：`_internal` 探测失败时——P1 照常（纯官方 API），P2/P3 静默禁用并向设置页显示「Boussole 内部结构不兼容」状态提示。

### 3.4 设置项清单（初稿）

| 项 | 类型 | 默认 |
| --- | --- | --- |
| 启用目标源（地图/ObjectTracker → 罗盘） | 复选框 | 开 |
| 用户 Pin 追踪 | 复选框 | 开 |
| 罗盘手动选中优先 | 复选框 | 开 |
| 下方追踪层：标签跟随 pin | 复选框 | 开（关 = 恢复原生居中文本显示，下方 pin 仅图标） |
| 追踪呈现模式 | 下拉 | 下方追踪层（额外添加，默认）/ 接管对应图钉（无匹配回落下方层） |
| 指针保持在 HUD 上 | 复选框 | 开 |
| 贴边箭头样式（atlas 选择） | 下拉 | `NPE_ArrowUp` |
| 隐藏其他大陆指针 | 复选框 | 关（对齐 CompassHUD HideFar 默认） |
| 使用地图转换（传送点/入口） | 复选框 | 开（对齐 CompassHUD UseCurrentMap 默认） |
| 追踪目标放大比例 | 滑动条 | 1.4（0.8~2.5，step 0.05） |
| 高亮颜色 | 颜色编辑框 | Boussole 金 `{1, 0.85, 0.35}`（现场对齐罗盘标题金） |
| 光晕透明度 | 滑动条 | 0.6 |

---

## 四、阶段划分

| 阶段 | 内容 | 依赖 |
| --- | --- | --- |
| P0 骨架与探测 | TOC/Locales/Core 骨架；BoussoleAPI 兼容探测 + `_internal` 字段能力清单探测（frame/pinFrames/CONFIG/getHeadingDegrees/getDisplayValues），探测结果打点输出；SV 结构 | 无 |
| P1 目标源与发布 | Sources.lua（事件 + 四类分流）；Pins.lua（provider + SetPin/UpdatePin + SelectPin 管理）；进游戏验证：地图点击任务/Pin/用户航点 → 罗盘出现且呈选中态 | P0 |
| P2 边缘指示层 | Overlay.lua：PointerStay clamp + 侧箭头；HideFar；UseCurrentMap；选项接线 | P1 |
| P3 追踪强调与呈现模式 | Emphasis.lua：放大叠层 + 颜色 halo；呈现模式 B（捕获图钉坐标匹配 → `SelectPin(captured key)` 单个接管，无匹配回落模式 A）；模式 A 下方刻度追踪层（pin 挂 `I.frame` + 标签跟随 + 原生 `TrackedName`/`TrackedDistance` 接管隐藏）；选项接线 | P1 |
| P4 设置页与打磨 | 设置面板挂载进 Compass 设置树（子分类，回退同级独立）；Locales 补全；CHANGELOG/README/版本四件套 | P2、P3 |

每阶段交付前：lint 通过 + 进游戏验证清单（§五）。

---

## 五、验证清单（按阶段累积）

- P1：① 地图点击任务 POI → 罗盘出现目标且选中（halo+放大+视野外 clamp）；② 小地图/任务追踪窗点击同效（`SUPER_TRACKING_CHANGED`）；③ 地图手放用户 Pin → 罗盘出现；④ 取消追踪（`C_SuperTrack.ClearAllSuperTracked` / 再次点击）→ pin 移除且选中态还原；⑤ 重载后 provider 重注册正常；⑥ Boussole 未装/版本不兼容时不报错。
- P2：① 目标转到身后 → 贴边侧箭头出现且随转向移动；② 跨大陆目标在 HideFar 开启时消失；③ UseCurrentMap 开启时指向传送点且名称带后缀；④ 关闭 PointerStay → 视野外隐藏（恢复 Boussole 原生行为）。
- P3：① 放大比例滑条即时生效；② 高亮颜色即时生效且不覆盖 Boussole 原生 halo 语义（手动选中其他图钉时原生 halo 正常）；③ 下方追踪 pin 不被 viewport 裁剪、标签跟随且不再与居中文本重叠（追踪期间原生 `TrackedName` 隐藏、取消追踪立即恢复）；④ 模式 B：超追踪地图 POI → 对应的那个捕获图钉被选中并强调、其他捕获图钉不受影响；用户 Pin/无 POI 任务正确回落下方层；⑤ 呈现模式两档切换即时生效；⑥ compact 模式下尺寸正常（compact 原生本就隐藏 TrackedName）。
- 通用：战斗中进出无 taint 报错；Boussole 罗盘「编辑模式/隐藏/紧凑模式」切换后叠层不残留。

---

## 六、风险与开放项

1. **`_internal` 非公开**：Boussole 更新可能改名内部字段。缓解：P0 探测清单 + 降级矩阵；跟随宿主版本同步维护。
2. **`SelectPin` toggle 语义与用户手选冲突**：设计决策 #2 的「手动选中优先」可选项覆盖；若罗盘侧无法可靠感知用户手动点选，则降级为「自动重选始终开启」。
3. **重复图钉观感**：已定稿双模式（设计决策 #3）；捕获图钉永不隐藏，模式 B 靠坐标匹配单个接管。风险点：坐标重叠的多 POI 匹配歧义（取最近 + 名称/atlas 辅助）；捕获缓存节流期间（地图关闭后刷新间隔）匹配可能短暂落空，此时回落下方层，缓存更新后重新接管。
4. **模式 B 的 SelectPin 语义**：接管选中捕获图钉与用户手动点选是同一机制——用户在追踪期间手动点选了其他图钉，「手动选中优先」选项同样适用（暂停自动重选）。
5. **跨大陆判断 API**：`parentMapID` 上溯方案需在 12.1.5 实测（海洋/地下层地图的 parent 链不总是直连大陆）。
6. **本计划不覆盖** CompassHUD 的距离/ETA 文本、按指针类型的多指针系统、TomTom 桥——均超出本次目标，不做。

---

## 七、完整变更记录（按版本，2026-11-15）

> 本节为各版本完整记录（现象 / 根因 / 修法 / 验证细节）；`CHANGELOG.md` 仅保留版本头 + 一行粗体摘要，深度记录以本节为准。

| 版本 | 对应轮次 | 主题 |
| --- | --- | --- |
| 1.0.0 | 首版 + 第一轮 | 子插件落地、P0–P4 代码、与计划偏差 |
| 1.0.1 | 第三轮 | 暴雪原生设置控件、标识保比例、任务追踪同源航点、贴边指针钉环高度 |
| 1.0.2 | 第四轮 | 颜色/滑条修复、版式贴刻线 + 让位、图标三分支、解析复刻、跨图三级、`/bte debug` |
| 1.0.3 | 第五轮 | 贴边箭头左右修正、裁切取消、材质为主体、奖励图标、「罗盘信息位置」选项 |
| 1.0.4 | 第六轮 | `bag-arrow` 基准角、文本同心、罗盘信息上移贴刻度带、图标对齐主插件 |
| 1.0.5 | 第七轮 | 转向卡顿修复、原生信息条件性上移让位（取消恒在上方）、刻度数字、`InitDB` 独立 |
| 1.0.6 | 第八轮 | 代码精简与一致性修正（移除死代码 `nativeBottom`/`ON_OFF`、修正紧凑字段、去重箭头定位、复用版式、下拉材质图标） |
| 1.1.0 | 发布 | 正式发布（stable）：整合 1.0.6 精简与下拉真实材质图标，全增强层游戏内验证通过 |
| 1.1.1 | 补丁(无效) | 尝试修复「可接任务」失效，但回退守卫误用 IsSuperTrackingAnything（可接任务时返回 false，回退仍触发），且未堵住 wx,wy 航点顶替，故无效 |
| 1.1.2 | 补丁(半修复) | 回退守卫改用 GetHighestPrioritySuperTrackingType 判定候选；QuestOffer 无坐标不显示、不再用系统航点顶替；buildGeneric 仅兜底未列出类型。仅修好「Offer 本身不显示旧图钉」，但「点其它目标也失效」仍在（游戏把 Offer 顶在超追踪位、切不掉） |
| 1.1.3 | 补丁(方向偏差) | 据诊断在解析层加 `resolveTrackedQuest()` 兜底（保留为无害兜底）；但真正回归在渲染层（§7.14），被 1.1.4 取代；`/bte debug` 首行加本地化名+版本号已并入 |
| 1.1.4 | 补丁 | 真正修复渲染层回归：`Emphasis.positionBelow` 误用 `belowFrame:IsShown()` 作前置条件，hideBelow 后 res 重新有效也无法 Show，块不再重现；改判 frame 是否存在 + `active` 标志约束 PositionTick |
| 1.1.5 | 补丁(无效) | 改用 `C_QuestLine.GetQuestLineInfo` 单源取坐标，但对 pinID=94790 仍取不到、扩展信息依旧不显示（task 源 offer / 跨地图），被 1.1.6 取代（§7.16） |
| 1.1.6 | 补丁(无效) | 改从世界地图 `QuestOfferPinTemplate` pin 自身读坐标 + 缓存 + 事件捕获，但对 94790 仍取不到；根因是 QuestOffer 分支从未调用含 task API 的 `questPosition()`，被 1.1.7 取代（§7.17） |
| 1.1.7 | 补丁 | 真正修复「点击可接任务扩展信息不显示」：QuestOffer 分支加 `C_TaskQuest.GetQuestZoneID`+`GetQuestLocation` 为首选坐标源（用户实测 94790 有效，暴雪 WorldQuestDataProvider 同款），与 CompassHUD 的 OnEvent questID 分支同源（§7.17） |
| 1.1.8 | 精简 | 1.1.7 验证通过后回查 1.1.x：删除 1.1.6 遗留的死代码（世界地图 offer pin 读取+坐标缓存+事件捕获，约 60 行，其覆盖已被 1.1.7 task API + questline 源兜底完全包含）；勘正过时注释、`ResolveCurrent` 恒真条件简化（§7.18） |
| 1.2.0 | 发布 | 正式发布（stable）：1.1.1–1.1.8 全部修复与精简整合，QuestOffer 扩展信息显示问题（解析层 + 渲染层双重回归）彻底解决并经游戏内验证通过，按正式版进位版本号、打包入 `_release_package` |

### 7.1 与计划的偏差（均已在代码中按新方案执行）

1. **不注册外部图钉 provider**：核实发现官方 API 图钉固定渲染在刻度上方（`epingles.positionY`，随 Boussole 池化渲染），无法放到刻度下方，且会与捕获的世界地图图钉重复。因此：
   - 模式 A「下方追踪层」= 纯自绘层（`Emphasis.lua`，图标 + halo + 跟随标签，父级挂 `I.frame`）；
   - 模式 B「接管对应图钉」= 坐标匹配捕获缓存（`worldmap:...` key）→ `Compass:SelectPin(capturedKey)` 选中原生图钉 + `SetScale` 放大叠层 + 自绘彩色 halo；
   - §3.3 决策 #1 的 provider 发布方案作废，P1 验证清单 ①⑤ 相应按新方案验证。
2. **原生居中文本避让**：改用 `SetAlpha(0)` 而非移位/隐藏——`updateVisuals` 每帧只写 `TrackedName/TrackedDistance` 的 `SetShown/SetText`（`Render.lua:156-167`），从不写 alpha，`SetAlpha` 无竞态；移位方案会被文本重新布局/可见性问题破坏。
3. **`C_SuperTrack.GetNextWaypointForMap` 在 12.1.0 已废弃**（`Deprecated_12_1_0.lua` 明确改道）→ 使用 `C_Navigation.GetNextWaypointForMap(uiMapID) → x, y, waypointDescription`。
4. **CompassHUD 移植修正**：其 `GetQuestPOIInfo` 内引用未定义全局 `GetQuestUiMapID`（运行时恒 nil 的潜在缺陷），移植时剔除，任务位置解析链为 `C_QuestLog.GetNextWaypoint → GetQuestAdditionalHighlights 首值 → GetNextWaypointForMap → C_TaskQuest.GetQuestsOnMap 扫描`。
5. **模式 B 匹配缓存**：以「目标签名（kind:id:mapID:x:y）+ `lastWorldMapPinScan`」双键缓存，目标或地图扫描变化前不重算。
6. **设置项精简**：删除「重合显示模式（连接线/仅上方/无处理）」三档（实现中发现上下双标天然可读，连接线价值有限），保留「呈现模式」两档；新增 `/bte` 命令输出能力探测状态。

### 7.2 文件清单（`Boussole_TrackerExt/`）

| 文件 | 职责 |
| --- | --- |
| `Boussole_TrackerExt.toc` | 120105，硬依赖 Boussole，软依赖 ade_AddonFramework，SV `BoussoleTrackerExtDB` |
| `Locales/*` | Init/enUS/zhCN/zhTW/Load（宿主风格：按客户端 locale 合并） |
| `InitDB.lua` | 设置默认值（ADE 系列样式：`DEFAULTS.settings`，行尾注释对应 Locales 的 `SETTINGS_*` 选项名） |
| `Core.lua` | 探测（API 层 + `_internal` 逐字段）、SV 初始化、事件注册、每帧 `PositionTick`（平滑重定位）+ 0.12s 节流 `Update`（解析/内容重建）、`ComputeBearing`（跨图：`C_Navigation` 转换点优先 → `NativeMapPins:GetPositionOnMap` 投影 → 不可达返回 nil）、`GetContinentMapID` 上溯、`/bte` |
| `Sources.lua` | 四类超追踪分流（Quest/UserWaypoint/MapPin/Vignette），全部 C_* 调用 pcall 防御，全部 12.x 文档/源码核验 |
| `Pins.lua` | 固定产出 `{mode="below"}`（仅刻度下方追踪层） |
| `Emphasis.lua` | 刻度下方「图标 + 名称 + 距离」块：内容构建 + 每帧 `positionBelow` 平滑重定位；与原生「罗盘信息」水平重叠时整体下移让位；`fonduBordDegres` 边缘淡出 |
| `Overlay.lua` | 贴边箭头（PointerStay，独立计算相对角、跨图无朝向时默认指向正后方，clamp `displayWidth/2 - margeBord`，旋转 ±90° + `bag-arrow` 基准角 -90°） |
| `Scale.lua` | 罗盘刻度数字（仿 CompassHUD，30° 间隔，每帧复用宿主刻度投影，受 `ScaleViewport` 裁剪） |
| `Options.lua` | 复用暴雪 12.x 原生设置控件（`Settings.RegisterVerticalLayoutSubcategory` + `RegisterAddOnSetting`/`CreateCheckbox`/`CreateSlider`/`CreateDropdown`/`CreateColorSwatch`），挂 Compass 设置树 |
| `README.md` / `CHANGELOG.md` | 插件自述与变更记录 |

### 7.3 验证状态

- 静态：MCP lint 全部文件 0 ERROR（WARNING 均为 IDE 缺 WoW 环境注解的误报 + 两处已修复的真实问题：Overlay 多返回值 nil 守卫、Sources 类型窄化）。
- API 依据：18 个 C_* 函数 + 事件名 + `Enum.SuperTrackingType` + `C_Navigation` 签名全部经 `z-ref_wow-dev-git\wow-ui-source` 文档/源码核验。
- **游戏内验证未执行**：需按 §五 清单逐项人工验证后，本计划状态才可改为「完成」。

### 7.4 第二轮修订（2026-11-15，用户反馈 + 需求调整）

**改动**：

1. **修复默认下「指针保持在罗盘上」不生效**：`Overlay.lua` 改为独立计算相对角（不再依赖 `Emphasis` 是否写入 `trackedInfo.relative`），且跨图无法换算朝向时默认指向正后方（`relative = 180`），确保贴边箭头在目标转到身后时始终出现。顺带修掉一处真实 bug：`Overlay.lua` 引用了未定义的全局 `Emphasis`（应为 `Addon.Emphasis`）。
2. **文案**：设置树标题 `Compass 超追踪扩展` → `罗盘追踪扩展`（zhCN/enUS/zhTW）；`SETTINGS_POINTER_STAY` 文案 `指针保存在 HUD 上` → `指针保持在罗盘上`（含提示语 HUD→罗盘、保存→保持）。
3. **删除「呈现模式」选项与接管（模式 B）代码**：API 图钉固定渲染在刻度上方、手动选中/路线态交互无收益，重构为「仅刻度下方追踪层」。删除 `Pins.lua` 的匹配/选中逻辑、`Emphasis.lua` 的接管叠层、`Core.lua` 的 `presentationMode` 默认项、`Options.lua` 的呈现模式下拉。
4. **删除「名称/距离跟随追踪指示」（labelFollowsPin）**：不再压制原生居中文本（`SetAlpha(0)` 逻辑移除）。当原生文本与追踪文本共存时，把整个下方追踪层下移，置于原生「名称/距离」文本块之下（`Emphasis.GetBelowGeometry` 非紧凑模式按 `CONFIG.suivi.positionNomY/tailleNom/espaceDistanceY/tailleDistance` 计算文本块底边，加上偏移），避免重叠。紧凑模式原生文本隐藏，指标回到刻度条下沿。
5. **设置控件改用暴雪原生模板**：放弃 ADE `AF.Template.Form`，复用 Boussole `Options._internal.createPanel` + `createCheckbox`/`createEditorialSection`（即 `InterfaceOptionsCheckButtonTemplate`、`GameFontNormalLarge` 金标题），下拉用 `WowStyle1DropdownTemplate`，滑块用 `OptionsSliderTemplate`（`Text/Low/High`），颜色用原生 `ColorPickerFrame:SetupColorPickerAndShow`。`ScrollBoxLinearView` 自动测量内容高度（与 Boussole 自身选项一致）。注册仍走 `Settings.RegisterCanvasLayoutSubcategory(_internal.panels.root.category)`。
6. **追踪标识用对应暴雪原生 atlas**：quest/userWaypoint 沿用 `SuperTrackedFrame.lua:218-219` 的 `Navigation-Tracked-Icon` / `Waypoint-MapPin-Tracked`；areaPOI/taxi/vignette 用各自数据返回的 `atlasName`；回退 atlas 由 `Waypoint-MapPin-Minimap-Untracked` 改为原生 `Navigation-Tracked-Icon`。

**验证状态**：静态（LuaLS）0 ERROR，仅 WoW 环境注解类 WARNING。游戏内验证（贴边箭头/原生文本错位/设置面板原生控件/颜色选择器）仍待人工执行。

### 7.5 第三轮修订（2026-11-15，用户实测反馈 5 项）

**改动**：

1. **设置页改用暴雪 12.x 官方原生控件**：放弃自绘 canvas + 模板拼装，改为 `Settings.RegisterVerticalLayoutSubcategory(_internal.panels.root.category, L.ADDON_NAME)` 创建**竖向设置子分类**（官方明确 canvas 父分类下可挂 vertical 子分类，见 `Blizzard_ImplementationReadme.lua`），控件全部用官方 API：`Settings.RegisterAddOnSetting` / `RegisterProxySetting` + `Settings.CreateCheckbox` / `CreateSlider`（`Settings.CreateSliderOptions` + `MinimalSliderWithSteppersMixin.Label.Right`）/ `CreateDropdown`（`Settings.CreateControlTextContainer`）/ `CreateColorSwatch`（颜色以 hex 字符串经 proxy 读写 `{red,green,blue}`）；分节用 `layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(...))`。效果即截图的「金勾选框 / 原生下拉 / 菱形滑块 / 颜色取样」。
2. **修复追踪标识（棱形）变形**：`Emphasis.lua`/`Overlay.lua` 新增 `applyAtlasPreserveAspect`，用 `C_Texture.GetAtlasInfo(atlas).width/height` 按原始宽高比缩放到目标尺寸，避免非正方形 atlas 被强制正方形拉伸。
3. **修复任务追踪不体现**：根因是任务位置解析链不可靠、且 `MapPin` 类型用错误的数字枚举比较（`stType==0/2`）。改为**统一用与游戏绘制超级追踪航点 pin 同源的 `C_Navigation.GetNextWaypointForMap(playerMapID)`** 取目标位置（`Blizzard_SharedMapDataProviders/SuperTrackWaypointDataProvider.lua`），并重写 `Sources.ResolveCurrent` 按 `Enum.SuperTrackingType` 分发（Quest/UserWaypoint/MapPin/Vignette，其余类型用统一航点兜底）；`MapPin` 改用 `Enum.SuperTrackingMapPinType.AreaPOI/TaxiNode`。
4. **「指针保持在罗盘上」参考主插件选中钉实现**：原生选中/路线图钉是「出视野仍 clamp 到 `±(displayWidth/2 - margeBord)` 且 alpha=1 常显」（`Compass/Render.lua:90-101,143-150`），锚在 `ScaleViewport` 的钉环高度（`epingles.positionY` / `modeReduit.positionEpingleY`）。`Overlay.lua` 贴边指针改为：父级挂 `CI.frame.ScaleViewport`、锚在钉环高度（`positionY + tailleCadre/2`）、X clamp 到同一边缘、`frameLevel+40`；不再挂在原生文本块下方。跨图无朝向时仍默认正后方。
5. **其他**：toc `Title-zhCN` 由 `Compass 超追踪扩展` 改为 `罗盘追踪扩展`（遵循宿主显示名用 Compass/罗盘 的约定）。

**文件**：`Options.lua`（重写）、`Sources.lua`（重写）、`Overlay.lua`（重写）、`Emphasis.lua`（保比例 + 复用 Overlay 移除后无冗余）、`Boussole_TrackerExt.toc`（1.0.1 + 标题）、`README.md`、`CHANGELOG.md`。

**验证状态**：静态 LuaLS 0 ERROR（仅 WoW 环境注解类 WARNING）。游戏内验证（原生设置控件外观/交互、任务与航点显示、出视野贴边指针位置与朝向、标识比例）仍待人工执行。

### 7.6 第四轮修订（2026-11-15，用户实测反馈 3 项 + 2 条建议）

**术语约定（用户定义，后续文档统一使用）**：

| 名词 | 含义 |
| --- | --- |
| 罗盘信息 | 主插件三角下方显示的文本（原生 `I.frame.TrackedName` / `TrackedDistance` / `RouteProgress`） |
| 罗盘图标 | 主插件刻线上方的图标（原生 `I.pinFrames`，`epingles.positionY=13`） |
| 追踪扩展信息 | 本插件自绘的「图标 + 名称 + 距离」块（`Emphasis.lua` 的 `belowFrame`） |

**问题与修复**：

1. **点击颜色取样报错**（`ColorUtil.lua:16 CreateColorFromHexString: input must be hexadecimal digits in this format: AARRGGBB`，`hexColor="ffd959"` → `ColorSwatch:SetColor` 索引 nil）。根因：`Options.colorToHex` 输出 6 位 `RRGGBB`，而 `CreateColorFromHexString` 断言 `#hex == 8`（`Blizzard_SharedXML/ColorUtil.lua`，`Blizzard_SharedXMLBase/ColorSwatch.lua:4`）。改为输出 8 位 `AARRGGBB`（`"ff"..RRGGBB`）。
2. **滑条步长参数用错**：`Settings.CreateSliderOptions(minValue, maxValue, rate)` 第三参是**步长**，内部 `options.steps = (max-min)/rate`；上一版把「步数」当 rate 传入，导致 `steps` 变成小数、滑条几乎不可调。改为直接传 `step`（`Blizzard_Settings_Shared/Blizzard_SettingControls.lua`）。
3. **贴边箭头位置错位**：上一版箭头挂在钉环高度（罗盘图标那一行）。改为**贴在追踪扩展信息块的左右侧**（同 `iconCenterY`，X 由 `blockX ± (blockHalf + gap + arrowSize/2)` 得出），父级由 `ScaleViewport` 改挂 `I.frame`——`ScaleViewport` 有 `SetClipsChildren(true)`（`Compass/Frame.lua:22`），框底以下的箭头会被裁掉。
4. **追踪扩展信息版式重做**（`Emphasis:GetLayout`）：
   - 默认**贴近罗盘刻线**（与三角同层）：`nearCenterY = barre.positionY - iconSize/2 - 1`；
   - 与**罗盘信息**水平重叠时整体下移让位：`nativeBottom = suivi.positionNomY - tailleNom + espaceDistanceY - tailleDistance`（有路线进度条时再减 `espaceSousDistance - hauteur`），重叠判据 = `TrackedName:IsShown()` 且 `|blockX| < nativeNameWidth/2 + blockHalf`；
   - 超出可视范围时**保持显示**（`pointerStay`），横向贴边 `±(displayWidth/2 - margeBord)` 并内缩出箭头位；关闭该选项则隐藏。
5. **图标等比缩放回归修复**：上一版 `applyAtlasPreserveAspect` 在 `GetAtlasInfo` 取不到信息时退化成 `SetTexture(atlas 名)`（空白），且长条形 atlas 等比缩放后会缩成一条，表现为「目标消失」。改为 `applyIcon` 三分支：非 atlas 值 → `SetTexture`（与 `Boussole/Compass/Core.lua:320` 宿主判据一致）；近似正方形（长短边比 ≥0.75）→ `SetAtlas` + 等比缩放；长条形 → 用 atlas 四边 texcoord 居中裁正方形后铺满（同宿主 `applyTickAtlas` 手法）。

**追踪目标解析复刻 CompassHUD**（`Sources.lua` 重写，证据：`z-ref_retail_Interface_AddOns/CompassHUD/CompassHUD.lua`）：

| 类型 | CompassHUD 取数 | 本插件实现 |
| --- | --- | --- |
| Quest（普通） | `C_QuestLog.GetNextWaypoint` → `GetQuestAdditionalHighlights` → `GetNextWaypointForMap(questID,mapID)` → `GetQuestsOnMap` | `questOwnPosition` 同序 |
| Quest（世界任务/奖励目标） | `C_QuestInfoSystem.GetQuestClassification` 判 task → `C_TaskQuest.GetQuestZoneID` + `GetQuestLocation`，兜底 `GetMapForQuestPOIs` / 扫图 | `questPosition` + `Addon:FindQuestMapID`（限当前大陆 Zone 子图，30s 缓存） |
| UserWaypoint | `C_Map.GetUserWaypoint()` | 同名 API |
| MapPin / AreaPOI | `C_AreaPoiInfo.GetAreaPOIInfo(uiMapID, id)`，失败再从 POI 缓存反查地图 | 先用玩家地图查（坐标可信），再用 `GetAreaPOIInfo(nil, id)` 补名称/atlas（此时坐标改用系统航点） |
| MapPin / QuestOffer | `C_QuestLog.GetTitleForQuestID` + 任务航点 | 同 |
| MapPin / TaxiNode | `C_TaxiMap.GetTaxiNodesForMap` 逐图匹配 `nodeID` | 玩家地图逐级向上 4 层匹配 |
| Vignette | `C_VignetteInfo.GetVignettePosition` + `GetVignetteInfo` | 同 |
| 其他/新增类型 | 不处理 | 任务 → MapPin → Vignette → 系统航点（`C_Navigation.GetNextWaypointForMap`）逐级兜底 |

**跨图定位**（`Core:ComputeBearing`）改为三级：① `useCurrentMap` 时用系统转换点（与 CompassHUD `Options.UseCurrentMap` 同策略）；② 宿主 `_internal.getCrossMapBearingAndDistance`（世界坐标，同一 UiMap 实例内可算真实方向，CompassHUD 走 HBD 世界坐标同源）；③ `NativeMapPins:GetPositionOnMap` 投影。上一版只有 ①③，缺 ②，是「同大陆但不同子图的目标不显示」的原因之一。

**支持主插件选定目标**：`Addon:ResolveSelectedPin()` 从 `CI.selectedPinKey` + `CI.pinFrames[i].ItemKey` 取 `Name` / `TargetBearing` / `TargetDistance` / `Icon.BoussoleAtlasName`（复合图标取 `IconLayerTextures[i].BoussoleLayerData.atlas`），直接沿用宿主算好的 bearing/distance。优先级：**超追踪目标 > 主插件选定图钉**（冲突时以超追踪为准，即 CompassHUD 显示的目标优先）。

**新增 `/bte debug`（`/bte 调试`）**：打印能力探测、`Enum.SuperTrackingType`、quest/pin/vignette 取值、玩家地图与航点、`ResolveCurrent` 结果与 bearing/distance、主插件选定图钉，用于定位「某些追踪不显示」的具体环节。

**文件**：`Core.lua`、`Sources.lua`（重写）、`Emphasis.lua`（重写）、`Overlay.lua`（重写）、`Options.lua`、`Locales/zhCN|zhTW|enUS.lua`、`Boussole_TrackerExt.toc`（1.0.2）、`README.md`、`CHANGELOG.md`。

**验证状态**：静态 LuaLS 0 ERROR（WARNING 全为缺 WoW 注解的误报）。游戏内验证待人工执行：颜色取样器能否打开并生效、滑条步进、任务/POI/飞行点/事件目标是否都能显示、贴近刻线的版式与罗盘信息让位、出视野后信息保持 + 左右箭头位置、棱形标识比例。

### 7.7 第五轮修订（2026-11-15，实测截图反馈 5 项）

**1. 贴边箭头指向相反（已修正符号）**

上一版 `Overlay` 用 `side > 0 → +PI/2`，实测「目标在右、箭头朝左」。第二轮 `Emphasis` 的注释为此曾误引 `Compass/Frame.lua:94`（`marqueCentrale` 用 `bag-arrow` 需要 -90°，那是为了让「朝下的箭头」朝上，与 up 箭头无关）。

证据链：① 实测 `+PI/2` 让 `NPE_ArrowUp` 朝左 → WoW `Texture:SetRotation` 正值是逆时针；② CompassHUD 同一 atlas 用 `PI/2 * side * -1`（`CompassHUD.lua:3803` stayArrow 分支、`:3795` 指针按 `flipped` 取 ±）。改为 `-side * PI/2`，与 CompassHUD 同式。

**2. 材质裁切异常（取消 texcoord 裁切）**

上一版对「长短边比 < 0.75」的 atlas 用 `GetAtlasInfo` 四边 texcoord 反推居中裁正方形。问题：`leftTexCoord/rightTexCoord/topTexCoord/bottomTexCoord` 是**整张贴图内的子区域**（Atlas 可能被拼进图集，还有 `tilesV/tilesH` 分块），按 `w/h` 反推裁切窗口会取到相邻 atlas 的图素，表现为「半个图标 + 一条杂边」。

真实实现对照：原生 `SuperTrackedFrame.lua:237` 直接用 `SetAtlas(atlas, true)`（atlas 自身尺寸）；CompassHUD 只有 `pointer.crop`（默认 0）这一种「四边等量内缩」（`CompassHUD.lua:3656` `SetTexCoord(crop, 1-crop, crop, 1-crop)`），没有任何按宽高比反推的裁切。因此改为三分支、**完全不裁切**：奖励贴图 → `SetTexture` + 铺满正方形；近似正方形 atlas（长短边比 ≥0.75）→ `SetAtlas(atlas,false)` + 等比缩放；明显长条 → `SetAtlas(atlas,false)` + 铺满正方形（同原生拉伸口径，绝不缩成细条而「消失」）。

**3. 贴边改为「材质为主体」**

上一版钳的是整块（图标 + 文本宽度），箭头在整块外侧，观感是「文本贴边」。改为与 CompassHUD 一致（`CompassHUD.lua:3806`）：**材质**钳到 `±(displayWidth/2 - margeBord)`，文本锚在材质下方、超出时用 `labelShift` 内缩回罗盘宽度内（比 CompassHUD 更保守，避免长名称一半在屏幕外）。

另外按 CompassHUD 的两分支处理方向：`icon.rotate = true`（`MiniMap-QuestArrow` / `Rotating-MinimapGuideArrow` / `MiniMap-VignetteArrow` 这些本身就是方向箭头）→ **旋转材质本体**、不再画额外箭头；`icon.rotate = false`（奖励贴图、POI/Taxi/Vignette atlas、用户航点）→ 在材质外侧补 `stayAtlas`（默认 `NPE_ArrowUp`）小箭头（`CompassHUD.lua:3796-3804` StayArrow 分支）。

**4. 世界任务奖励图标（复刻 CompassHUD 图标获取）**

CompassHUD 的图标优先级（`CompassHUD.lua:4711-4738`）：

1. `category == Enum.QuestClassification.WorldQuest` → `getWQicon(questID)`（`CompassHUD.lua:3534`）：`C_TaskQuest.RequestPreloadRewardData` → `GetQuestLogRewardMoney > 0` 用 `Interface\Icons\INV_Misc_Coin_02` → 否则 `GetQuestLogRewardInfo(1, questID)` 的物品贴图 → 再退 `C_QuestLog.GetQuestRewardCurrencyInfo(questID, 1, false).texture`；
2. POI `atlasName`（`Options.Pointers[t].worldmapTexture` 开启时）；
3. 分类纹理预设 `Options.Pointers[t].atlasID / atlasAltID`。

`worldmapTexture` 在预设默认里 **WorldQuest = true**（`CompassHUD.lua:551-556` 的 defaultTexturePreset 默认表），所以世界任务默认就是奖励图标。

本轮落地：新增 `Sources.worldQuestRewardTexture`（与 `getWQicon` 同序同参）+ `Sources.modernPointers`（复刻 `[defaultTexturePreset.."/Modern"]` 全表，`CompassHUD.lua:484-570`，含 `Questline→Normal`、`BonusObjective/Threat→WorldQuest`、`QuestFrequency.Daily/Weekly/ResetByScheduler + 100`）+ `Sources.questIconSpec`（返回 `{texture|atlas, rotate, circle}`）。

- **圆形遮罩 + 头像边框**：奖励图标走 `circle = true`，`CreateMaskTexture` + `Interface/Masks/CircleMaskScalable` + `ui-frame-genericplayerchoice-portrait-border`（`CompassHUD.lua:3575-3587`），这就是截图里 CompassHUD 那个「圆形奖励图标」的成因；上一版我们用 `Navigation-Tracked-Icon`（棱形），所以观感完全不同。
- **与 CompassHUD 的差异（有意）**：CompassHUD 只在 `category == WorldQuest` 用奖励图标，`BonusObjective` 不走；但它在预设里把 `BonusObjective` 写成 `reference = Enum.QuestClassification.WorldQuest`，说明意图是「同类」。本插件用 `isTaskQuest`（`BonusObjective` 或 `WorldQuest`）作为门槛，取不到奖励图标时自动回落到分类指针，不会出现空图标。
- 新设置项 **使用世界任务奖励图标**（`useRewardIcon`，默认开）可切回分类指针。

**5. 新增「罗盘信息位置」选项（`infoPosition`）**

原生「罗盘信息」由宿主创建并锚定：`Compass/Frame.lua:33` 名称 `TOP→frame BOTTOM, positionNomY`、`:50` 距离 `TOP→名称 BOTTOM, espaceDistanceY`、`:67` 进度条 `TOP→距离 BOTTOM, espaceSousDistance`；`Compass/Render.lua:232-243` 的 `applyDisplayMode` 会重设距离锚点（紧凑模式锚 `frame BOTTOM, positionDistanceReduiteY`）。

新增 `NativeInfo.lua`：`above` 时把名称改成 `BOTTOM→frame TOP, +4`（多行名称向远离罗盘方向生长），距离/进度条依次 `BOTTOM→上一个 TOP` 向上叠；`below` 时还原宿主锚点。因为宿主会改锚点，采用**锚点漂移检测**（`GetPoint(1)` 与期望值逐项比对）而不是一次性写入，既能在 `applyDisplayMode` 之后自动压回，也不会每帧无谓 `ClearAllPoints`。该模式同时让 `Emphasis` 的「与罗盘信息重叠则下移让位」逻辑自动失效（`layout.infoAbove`）。

**文件**：`Sources.lua`、`Emphasis.lua`、`Overlay.lua`、`NativeInfo.lua`（新增）、`Core.lua`、`Options.lua`、`Locales/zhCN|zhTW|enUS.lua`、`Boussole_TrackerExt.toc`（1.0.3，新增 `NativeInfo.lua`）、`README.md`、`CHANGELOG.md`。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待验证：贴边箭头左右朝向、世界任务/特别任务是否显示奖励图标且圆形遮罩正常、长条 atlas 不再出现杂边、贴边时材质在边缘而文本内缩、罗盘信息切到上方后不压刻度带且与 `applyDisplayMode`（紧凑模式切换）不打架。

### 7.8 第六轮修订（2026-11-15，实测截图反馈 4 项）

**1. `bag-arrow` 作为贴边箭头时方向要额外校正**

上一版统一用「atlas 0 度朝上」的公式 `-side * PI/2`，只对 `NPE_ArrowUp` / `Navigation-Tracked-Arrow` 成立。`bag-arrow` 原生**朝左**。

证据链：宿主中心标 `marqueCentrale = { atlas = "bag-arrow", rotation = -90 }`（`Compass/Core.lua:42-48`）渲染出来是**朝上的三角**（本轮截图 y≈228 处的中心标）；`Texture:SetRotation` 正值逆时针（第四轮由「`+PI/2` 让 up 箭头朝左」实测确认），所以 `-90°` 把「左」转成「上」→ `bag-arrow` 0 度朝左。反推：指向右需 180°、指向左需 0°，即在「朝上」公式上叠加 `-PI/2`。

落地：`Overlay.STAY_ATLAS_BASE_ROTATION = { ["bag-arrow"] = -PI/2 }`，`SetRotation(base - side * PI/2)`。未列入表的 atlas 视为 0 度朝上。

**2. 追踪扩展信息的文本与材质水平居中对齐**

第五轮为避免贴边时文本溢出，给 `belowLabel` 加了 `labelShift`（按 `±(displayWidth/2 - 6 - labelWidth/2)` 内缩）。副作用是贴边时文本与材质**明显不同心**（截图里图标在右边缘、文本被拉到中间偏左）。按要求改为**始终同心**：`belowLabel:SetPoint("TOP", belowFrame, "BOTTOM", 0, -2)`，不再横向偏移（长名称宁可略微出界）。

**3. 「罗盘信息显示在罗盘上方」时定位过高**

第五轮把名称锚成 `BOTTOM→frame TOP, +4`。但 `I.frame` 高 92（`Compass/Core.lua:12`），而可见刻度内容的上沿只到 **≈49**：刻度 holder 高 `ticks.hauteurSupport = 44`、锚在 `ticks.positionY = 5`（`Frame.lua:96-104` 建、`Render.lua:13-28` 定位），卡位标签 `positionLettreY = 13`，最长刻度 `grandHauteur = 15`。所以 `frame TOP` 比可见内容高约 43，文本整体飘在空区里。

落地：新增 `NativeInfo.tapeTopY(CI) = (紧凑? modeReduit.ticksPositionY : ticks.positionY) + ticks.hauteurSupport`，`above` 改为 `BOTTOM→frame BOTTOM, tapeTopY + 4`（贴住刻度内容顶边，且刚好在罗盘图钉带 13..49 之上）。

**4. 插件图标对齐主插件**

`.toc` 的 `## IconTexture` 原本指向 ADE 系列素材 `assets/textures/ade_128`，改为与宿主完全相同的 `interface/icons/spell_azerite_essence09`（`Boussole/Boussole.toc:24`），保持同一插件家族观感。`assets/textures/ade_128.tga` 已无引用，保留不删。

**文件**：`Overlay.lua`、`Emphasis.lua`、`NativeInfo.lua`、`Boussole_TrackerExt.toc`（1.0.4）、`README.md`、`CHANGELOG.md`。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待验证：`bag-arrow` 贴边箭头左右是否已正确、贴边时名称/距离是否与材质同心、罗盘信息上移后是否贴近刻度带而非飘空、插件管理器/插件抽屉里图标是否与 Compass 一致。

### 7.9 第七轮修订（2026-11-15，转向卡顿 + 罗盘信息固定上移 + 刻度）

**1. 转向卡顿**

现象：转向时追踪扩展信息块（图标 + 文本）移动呈阶梯式卡顿，而宿主图钉与 HUD 平滑。

根因：上一版 `Emphasis.updateBelow` 在 `Addon:Update`（`tickFrame` 0.12s 节流）里**整体**执行，包含位置计算；位置只在每 0.12s 刷新一次，于是随朝向变化呈步进。而宿主图钉在 `I.frame:OnUpdate` 的 `updateVisuals` 里**每帧**用 `relative = normalizeAngle(pin.Bearing - getHeadingDegrees())` 重算 `desiredX = -relative * pixelsPerDegree`（`Compass/Render.lua:9-21`、`Frame.lua:202-209`），故平滑。

落地：把「解析/内容重建」与「位置」拆开。
- `Core.tickFrame` 的 `OnUpdate` 每帧先调 `Addon:PositionTick()`（仅重定位），每 0.12s 再调 `Addon:Update()`（解析 + 内容重建）。
- `Emphasis.updateBelow` 只负责内容（图标/文本/光晕），末尾调 `positionBelow`；新增 `Emphasis:PositionTick` 每帧用已存的 `trackedInfo.bearing` + 当前 `getHeadingDegrees()` 重算 `relative → rawX → blockX`（`positionBelow` 复用，零额外数学）。
- 边缘箭头 `Overlay:Position` 同样每帧重定位。
- 解析节流保留（目标/坐标解析昂贵，不能每帧跑），但位置已脱离节流 → 平滑。

**2. 原生「罗盘信息」条件性上移让位（非恒在上方）**

上一版（1.0.4/1.0.5）把原生信息**强制恒在上方**。用户澄清正确需求：**原生信息默认留在宿主默认位置（三角下方）；只有「本块会与原生信息水平重叠时」，原生信息才上移到罗盘图标上方给本块让位**；不重叠时原生信息仍在三角下方。

落地：
- 重建 `NativeInfo.lua`，`above` 改为**条件性**：`above = trackedInfo.nativeOverlap`（由 Emphasis 每帧算出的重叠标志驱动），不做成选项。
- `Emphasis.positionBelow` 计算 `trackedInfo.nativeOverlap`：`TrackedName:IsShown()` 且 `|blockX| < 原生名宽/2 + 本块半宽` 时为 true（侧向目标 / 出视野贴边 / 紧凑模式均不触发）；本块自身**不再下移**，位置恒为 `nearCenterY`（贴近刻线）。
- `NativeInfo:Apply`：重叠时把名称 `BOTTOM→frame BOTTOM, tapeTopY+4`（贴住刻度带顶、刚好在图钉带 13..49 之上），距离/进度条依次 `BOTTOM→上一个 TOP` 向上叠；不重叠时按首次上移前捕获的宿主锚点还原（三角下方）。
- 漂移检测：`anchorAbove` 用 `GetPoint(1)` 与期望值逐项比对，只在宿主 `applyDisplayMode` 重设锚点后才重新 `ClearAllPoints`，不每帧无谓改写。
- `infoPosition` 选项此前已移除，不回退（不做成选项）。

**3. 罗盘刻度数字（仿 CompassHUD）**

宿主罗盘只画刻度线 + 中文方位字（`Compass/Frame.lua:96-174`、`Core.lua:79-92`），没有 CompassHUD 那种**度数读数**（195/210/240…）。用户希望补上。

落地：新增 `Scale.lua`，每帧用与宿主刻度**完全相同**的投影公式（`Compass/Render.lua:13-21`）把 0..359 每隔 30° 的数字放在 `ScaleViewport` 内：`x = -normalizeAngle(deg - heading) * pixelsPerDegree`，`BOTTOM→ScaleViewport BOTTOM, +hauteurSupport+2`（紧贴刻度线上方、原生信息下方）。0/90/180/270 跳过（宿主已显示中文方位字，避免重复）。`showScale` 开关（默认开），紧凑模式与关闭时隐藏。数字受 `ScaleViewport` 的 `SetClipsChildren` 裁剪，只在罗盘宽度内可见，与宿主刻度一致。

**文件**：`Emphasis.lua`、`Overlay.lua`、`Core.lua`、`NativeInfo.lua`（重建：条件性上移）、`Scale.lua`、`InitDB.lua`（新增）、`Options.lua`、`Locales/zhCN|zhTW|enUS.lua`、`Boussole_TrackerExt.toc`（1.0.5）、`README.md`、`CHANGELOG.md`。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待验证：转向时本块与宿主图钉是否同样平滑无阶梯；本块与原生信息水平重叠时原生信息是否上移到图标上方、不重叠时是否回到三角下方（本块始终贴近刻线不动）；刻度数字是否在罗盘可视宽度内出现且不压方位字、不与原生信息重叠。

### 7.10 第八轮修订（2026-11-15，代码精简与一致性修正）

本轮无功能新增，仅对全量代码做审查后的精简与修正（游戏内已稳定运行）。

**现象 / 根因**
- `Emphasis:GetLayout` 仍计算并返回 `nativeBottom`（原生信息文本块底边），但该字段是自 1.0.4/1.0.5「让位下移」方案移除后遗留的死代码，全程无任何读取点。
- `NativeInfo.tapeTopY` 用 `CI.compact` 判断是否紧凑模式，而 `Emphasis` / `Scale` 用的是 `CI.compactMode`；宿主实际字段为 `compactMode`，故 `CI.compact` 恒为 nil，紧凑分支形同虚设（虽因紧凑模式原生信息隐藏、不影响让位判定，但属字段名错误）。
- `Locales` 三语均定义了 `ON_OFF` 表，但全代码无任何引用（调试命令用的是内联 `开/关` 文案）。
- `Overlay` 在 `Update` 与 `Position` 两处重复书写同一段箭头 `SetPoint` 定位代码（约 9 行）。
- `Emphasis.positionBelow` 每次被 `updateBelow` 与每帧 `PositionTick` 调用时都重新 `GetLayout()`，而 `updateBelow` 已先算过一次，存在冗余。

**修法**
- 删除 `Emphasis:GetLayout` 的 `nativeBottom` 计算与返回字段，紧凑分支合并为统一的 `positionY` 取法（`compact` 取 `modeReduit.barrePositionY`，否则取 `barre.positionY`），函数由 ~28 行压到 ~12 行。
- `NativeInfo.tapeTopY` 的 `CI.compact` → `CI.compactMode`。
- 删除三语 `ON_OFF` 文案。
- `Overlay:Update` 末尾不再重复 `SetPoint`，改为 `arrowFrame:Show()` 后交给 `Position`（每帧定位的唯一入口）；`Position` 保持为单一放置逻辑。
- `Emphasis.positionBelow` 增加可选 `cachedLayout` 参数，`updateBelow` 传入已算版式，避免每 0.12s 重复一次 `GetLayout()`（`PositionTick` 每帧仍自行计算，因无缓存来源）。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待回归：紧凑模式（若触发）下原生信息上移位置是否正确、贴边箭头定位是否与 1.0.5 一致、刻度数字与各层显示无变化。

### 7.11 正式发布（2026-11-15，1.1.0 stable）

全部增强层经游戏内验证，无报错、运行完美，结案发布。

**发布范围（自 1.0.5 以来的累计变更）**
- 原生信息条件性上移让位（仅重叠时移到罗盘图标上方，否则留在三角下方；块隐藏/无目标自动复位）。
- 罗盘刻度数字（仿 CompassHUD，30° 间隔）；默认值抽离到独立 `InitDB.lua`。
- 「贴边箭头样式」下拉项嵌入真实材质图标（`|A`/`|T` 纹理转义，与 `Emphasis.ApplyIcon` 同解析）。
- 代码精简：移除死代码 `nativeBottom`/`ON_OFF`、修正 `NativeInfo` 紧凑字段、去重 `Overlay` 箭头定位、`Emphasis` 复用已算版式。

**发布动作（四件套同步）**
- `Boussole_TrackerExt.toc` `## Version: 1.0.6` → `1.1.0`（dev 迭代 1.0.x 收口为首个稳定版）。
- `CHANGELOG.md`：新增 1.1.0 正式发布条目；1.0.6 摘要补入「下拉材质图标」。
- `README.md`：标题下新增「当前版本：1.1.0（正式发布）」徽标。
- 本节：版本索引补 1.1.0 行 + 本 §7.11 发布记录。

**验证状态**：静态 LuaLS 0 ERROR；游戏内全功能验证通过。

### 7.12 「可接任务」追踪导致扩展信息失效（2026-11-15，1.1.1→1.1.2 真正修复）

**现象**：在地图上点击追踪「可接任务（未接受状态）」后，追踪扩展信息块消失或显示错误目标；此后点击追踪其它目标也始终不显示。1.1.1 的修复无效，1.1.2 重新定位根因并真正修复。

**根因（对比 CompassHUD 源码 `z-ref_retail_Interface_AddOns/CompassHUD/CompassHUD.lua` 实测）**
- 可接任务（QuestOffer）被超追踪时，游戏 `C_SuperTrack.GetHighestPrioritySuperTrackingType()` 返回 `MapPin`（非 nil）：CompassHUD 在 `OnEvent:4877` 据此进入 MapPin 分支，对 `STtype==1` 的 Offer **只取名字、不取坐标、不调用 `updateQuest`**——即「有超追踪候选但无坐标」。
- **1.1.1 误用 `IsSuperTrackingAnything()` 作回退守卫**：该接口在可接任务（QuestOffer）被超追踪时返回 **false**（它不是真正「活跃的箭头超追踪」），于是 `not superActive` 为真 → 回退 `ResolveSelectedPin()` 触发 → 把宿主旧选定图钉（或 bogus 目标）顶替显示 → 持续失效。CompassHUD 用 `GetHighestPrioritySuperTrackingType() ~= nil` 判定候选，故无此问题。
- **第二处隐患**：`Sources:buildMapPin` 的 `QuestOffer` 分支在「无自身坐标」时回退到 `makeMapPin(uiMapID, wx, wy, ...)`（系统航点坐标），且 `ResolveCurrent` 末尾 `buildGeneric` 兜底也会在解析失败时返回「系统航点」——把「可接任务名」画到「航点位置」上，表现为错误目标（玩家有航点时尤其明显）。

**修法（1.1.2）**
- `Core:Update` 回退守卫改为 `GetHighestPrioritySuperTrackingType() ~= nil` 判定「是否有超追踪候选」（与 CompassHUD 同款信号）。有候选（即便不可定位，如 QuestOffer）则**不回退**旧图钉，与 CompassHUD 一致不显示；仅「彻底无候选」时才回退到主插件选定图钉（保留手动选中功能）。
- `Sources:buildMapPin` 的 `QuestOffer` 分支：无自身坐标时**直接返回 nil**（不拿系统航点坐标顶替）。
- `Sources:ResolveCurrent`：已知类型（Quest / UserWaypoint / MapPin / Vignette）解析失败时**不再**走 `buildGeneric` 航点兜底；仅「未列出的新类型」（Content / Corpse / PartyMember 等）才兜底系统航点。
- 刷新事件（`QUEST_ACCEPTED` / `WAYPOINT_UPDATE` / `PLAYER_ENTERING_WORLD` 等）已于 1.1.1 补齐，保留。

**同类隐患排查（已确认非问题）**
- 其它未覆盖的 `SuperTrackingType`（Content / Corpse / PartyMember）：属「未列出类型」，仍走 `buildGeneric` 系统航点兜底（与游戏超追踪航点一致），不回退旧图钉，无 persistent 失效。
- `ResolveSelectedPin` 回退的「彻底无超追踪候选」场景保留，手动选中图钉功能不受影响。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待验证：追踪可接任务时扩展块应消失（不显示旧目标、不显示航点顶替的错误目标）；接受该任务或切到普通任务/航点后扩展块应立即恢复；`/bte debug` 应能看到 type=MapPin、QuestOffer 解析为 nil 的日志。

### 7.13 1.1.2 仍未修好：「点其它目标也失效」的根因（2026-11-15，1.1.3 真正修复）

**诊断实证（用户 `/bte debug`，1.1.2 下）**
```
BTE type=MapPin quest=nil pinType=QuestOffer pinID=94790 vignette=nil
BTE playerMap=2405 waypointOnMap=(nil, nil)
BTE 解析结果: nil（无可显示目标）
BTE 主插件选定图钉: 无
```
- 1.1.2 已让「可接任务本身」正确返回 nil、不回退旧图钉（§7.12 修好的一半）。
- **但 `type=MapPin / pinType=QuestOffer` 始终存在**：游戏把未接受任务顶在超追踪位，用户点其它目标也切不掉它 → `ResolveCurrent` 持续返回 nil → 持久失效。这正是 CompassHUD 用 `supertrackPOITrack` 主动设超追踪规避的场景。
- `主插件选定图钉: 无`：`CI.selectedPinKey` 为 nil。结合宿主 `Compass/Pins.lua:78-84`——**选定图钉只在罗盘点击时更新，地图点击追踪不更新它**。所以「回退到选定图钉」对【地图点击】完全无效；用户的「其他目标」是地图点击，自然不显示。

**根因结论**
- 被动读取超追踪的本插件，在「游戏把不可解析候选（Offer）顶在超追踪位、且切不掉」时，没有任何可显示目标 → 持久 nil。
- 1.1.2 的 `hasTrackingCandidate` 守卫只解决了「Offer 不显示旧图钉」，但挡住了其它路径，而地图点击又不更新选定图钉，于是「点其它目标也失效」。

**修法（1.1.3）**
- `Sources.lua`：新增 `resolveTrackedQuest()`，当 `ResolveCurrent` 存在「不可解析的超追踪候选」（`trackingType ~= nil` 且最终 `res` 为 nil）时，兜底返回用户**真正在追踪（tracked）的任务**（`C_QuestLog.GetTrackedQuests` 取首个可解析任务，`buildQuest(..., overrideQuestID)` 复用任务构建逻辑）。**只读取、不修改游戏状态、不臆造 API**：`GetTrackedQuests` 不存在或格式不符时静默返回 nil（不影响其它路径）。
- 行为矩阵：① 有可解析超追踪 → 显示它（不变）；② 不可解析候选（Offer）→ 显示用户 tracked 任务（或没有则什么都不显示，不再显示航点/旧图钉顶替）；③ 彻底无超追踪 → 保留 §7.12 的选定图钉回退与「什么都不显示」。
- `Core.lua`：`/bte debug` 首行改为输出插件本地化名 + 版本号（`C_AddOns.GetAddOnMetadata(Addon.name, "Title"/"Version")` 动态获取），其后仍输出 caps 等状态。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待验证：① 追踪可接任务时扩展块显示「用户正在追踪的某个任务」或什么都不显示（不再显示旧图钉/航点顶替）；② 点其它目标（地图点击追踪）后，扩展块应立即显示该 tracked 任务或超追踪目标；③ `/bte debug` 首行出现 `Boussole_TrackerExt v1.1.3` 字样。

### 7.14 1.1.3 仍未修好：真正根因是「渲染层」回归，不是解析层（2026-11-15，1.1.4 真正修复）

**二次诊断实证（`_temp/_dev_diagnostic_info.log`，1.1.3 下）**
用户标注与 `ResolveCurrent` 结果**矛盾**，暴露真正问题在渲染层而非解析层：
- A-2 / B-4 用户标注「扩展信息**未显示**」，但 debug 显示 `ResolveCurrent` 都返回**有效目标**（`kind=mapPin name=特别任务：精准切除`、`bearing≈92.7 distance≈1584`）。说明解析正确，块没画出来。
- B-1 / B-2 有效目标且用户标注「显示」。
- 唯一区别：B-4 在 B-3（可接任务→`res=nil`）**之后**。

**真正根因（`Emphasis.lua`）**
- `positionBelow`（原 L181）：`if not belowFrame or not belowFrame:IsShown() then return end` —— 一旦 `hideBelow()` 把 `belowFrame` 隐藏过（点可接任务 `res=nil` 触发），下次 `res` 重新有效时，`belowFrame` 仍是隐藏态 → 该前置条件命中 → **提前 return，永远走不到 L253 的 `belowFrame:Show()`**，块无法重现。
- 首次有效目标能显示，是因为 `CreateFrame` 默认 `IsShown()==true`，hide 还没发生过；一旦经历一次 nil/隐藏，便永久卡死。
- 这精确解释了 B-3→B-4：B-3 点可接任务 `res=nil`→`Emphasis:Update(nil)`→`hideBelow()` 隐藏块；B-4 再点其它目标 `res` 有效→`updateBelow`→`positionBelow` 因 `belowFrame` 已隐藏而 return，块不重现。

**修法（1.1.4）**
- `Emphasis.lua` `positionBelow`：前置条件改为 `if not belowFrame then return end`（只判 frame 是否存在，不再判 `IsShown()`）。frame 由 `positionBelow` 末尾的 `belowFrame:Show()` 负责显隐，不再被自身前置条件锁死。
- 新增 `Emphasis.active` 标志：`updateBelow` 在调用 `positionBelow` 前置 `true`；`hideBelow` 置 `false`。`Emphasis:PositionTick` 增加 `not Emphasis.active` 约束——避免 `res=nil` 帧里 `PositionTick` 仍调用 `positionBelow` 把已隐藏的块重新顶出（每帧重定位路径）。`Core:Update` 隐藏罗盘帧时的 `HideAllLayers`→`hideBelow` 同样会把 `active` 置 false，罗盘重现后由 `updateBelow` 重新点亮。
- 不改动 `Emphasis:Update` 对 `self.trackedInfo` 的赋值（保持对 `Overlay` 的既有契约）。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待验证：① 重载后点目标 → 块显示；② 点可接任务 → 块消失；③ 再点其它目标 → 块**立即重新显示**（核心回归点）；④ 罗盘被遮挡/重载后重现 → 块正常恢复。

### 7.15 1.1.4 后仍剩「点击可接任务扩展信息不显示」（2026-11-15，1.1.5 修复）

**三次诊断实证（`_temp/_dev_diagnostic_info.log`，1.1.4 下，两场景）**
- 场景 A-2 / A-4：点击追踪目标（AreaPOI pinID=8421）→ `ResolveCurrent` 返回有效 mapPin、扩展信息显示；渲染层回归已由 1.1.4 修好。
- 场景 A-3（待修）：点击可接任务 → `type=MapPin quest=nil pinType=QuestOffer pinID=94790`，`解析结果: nil（无可显示目标）`。
- 用户结论：CompassHUD 中无此问题。

**根因：可接任务有真实坐标，但取错了 API**
- `Sources.buildMapPin` 的 QuestOffer 分支此前用 `questOwnPosition(typeID)`（走 `C_QuestLog.GetNextWaypoint`/`GetQuestsOnMap`）——这些只对**已接受**任务有坐标；未接受的可接任务取不到 → 返回 nil。代码注释误判为「未接受就没坐标」。
- **实证可接任务有坐标**：12.x 世界地图 `Blizzard_SharedMapDataProviders/QuestOfferDataProvider.lua` 的 `CreateQuestOfferFromQuestLineInfo(mapID, C_QuestLine.GetQuestLineInfo(...))` → `QuestOfferPinMixin:OnAcquired` → `SetPosition(self.x, self.y)`，说明 `C_QuestLine.GetQuestLineInfo` 返回的 `QuestLineInfo` 含 `x/y`（wiki 结构字段亦证实），正是世界地图 offer 图标定位源。
- CompassHUD 为何无此问题：其 `OnEvent`（L4922-4946）对 `STtype==1`（Offer）取标题，无 `poiInfo` 时用 `WorldMapFrame:GetNormalizedCursorPosition()`（鼠标位置）补位 → 有显示。本插件走 OnUpdate 循环、鼠标移开后光标坐标失效，不适合照搬鼠标坐标，改用稳定的 QuestLineInfo 真实坐标。

**修法（1.1.5）**
- `Sources.buildMapPin` 的 QuestOffer 分支改为三级取坐标：① `C_QuestLine.GetQuestLineInfo(typeID, uiMapID)` 取 x/y（mapID 与坐标严格绑定）；② 不指定地图再查一次，用返回的 `startMapID`（>0）或 uiMapID 作 mapID；③ 兜底 `questOwnPosition`。命中即用 `makeMapPin(..., "questOffer", typeID)` 显示。
- 全部走 `call()`（pcall）包裹，`C_QuestLine` 缺失或异常输入静默返回 nil，不影响其它超追踪类型。
- 保留 §7.13 的 `resolveTrackedQuest()` 作为其它不可解析候选的无害兜底。

**关于 `_debug.log` 的 taint 报错（与本插件无关）**
- 报错 `attempt to compare local 'frameWidth' (a secret number value, while execution tainted by 'Boussole')` 栈全在暴雪代码：`GameTooltip_InsertFrame`←`GameTooltip_AddQuest`←`TaskPOI_OnEnter`（世界地图任务 POI 悬停）。taint 标记为宿主 **Boussole（宿主文件夹名）**，非本插件 `Boussole_TrackerExt`。本插件全局无 `hooksecurefunc`/`HookScript`/`GameTooltip`/`WorldMapFrame` 挂接（仅操作自身 frame），故不修改宿主；若需处理应在 Compass/Boussole 宿主侧排查 tooltip 对 secret number 的比较。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待验证：点击可接任务 → `解析结果` 应变为 `kind=mapPin subKind=questOffer name=任务名 pos=(真实坐标)`，扩展信息显示；鼠标移开/转向后坐标稳定不跳动。

### 7.16 1.1.5 仍未修好：改用世界地图 offer pin 自身坐标（2026-11-15，1.1.6 修复）

**三次诊断实证（`_temp/_dev_diagnostic_info.log`，1.1.5 下）**
- 场景 A-2 / A-4：点 AreaPOI pinID=8432 → `解析结果: kind=mapPin name=影卫营 mapID=2405 pos=(0.3720, 0.4900)`，扩展信息显示（渲染层回归已由 1.1.4 修好）。
- 场景 A-3（仍待修）：点可接任务 → `type=MapPin pinType=QuestOffer pinID=94790`，`解析结果: nil（无可显示目标）`。

**根因：1.1.5 的 `C_QuestLine.GetQuestLineInfo` 单源取不到该 offer 的坐标**
- `GetQuestLineInfo(94790, 2405)`（含不指定地图的二次查询）返回无有效 x/y → 三级兜底全落空 → 返回 nil。
- 12.x 世界地图 offer 有**两个数据源**（`QuestOfferDataProvider.lua:AddAllQuestOffersForMap`）：① `C_QuestLine.GetAvailableQuestLines/GetQuestLineInfo`（questline 源）；② `GetTasksOnMapCached(mapID)` → `C_TaskQuest.GetQuestsOnMap`（task 源，如世界任务/可接的任务起点）。94790 属后者或跨地图，`GetQuestLineInfo` 单源取不到。
- **权威源是世界地图 offer pin 自身**：`QuestOfferPinMixin:OnAcquired`（L409-421）`self.mapID = GetMap():GetMapID()`、`Mixin(self, questOffer)`（写入 questID/x/y）、`SetPosition(self.x,self.y)` → `GetPosition()` 返回归一化坐标。用户点击该 offer 时，世界地图必打开、pin 必存在。
- CompassHUD 为何无此问题：其 `OnEvent`（L4922-4946）对 STtype==1（Offer）取标题后，`poiInfo` 为空，走 `elseif WorldMapFrame:IsVisible()` → `GetNormalizedCursorPosition()`（鼠标位置）补位并显示。它在 `SUPER_TRACKING_CHANGED` 事件瞬间（L5852）固化坐标。本插件用 pin 自身坐标（比鼠标位置更稳定）+ 缓存，与之同源。

**修法（1.1.6）**
- `Sources.lua` 新增 `questOfferPinPosition(questID)`：遍历 `WorldMapFrame:GetMap():EnumeratePinsByTemplate("QuestOfferPinTemplate")`，按 `pin.questID == questID` 匹配，取 `pin:GetPosition()`（归一化 x/y）+ `pin.mapID`（回退当前地图 mapID），逐 pin `pcall` 防单个 mixin 异常中断。
- 按 questID 缓存坐标 `questOfferCoordCache`：地图关闭/pin 消失后仍返回最近一次坐标，避免「1s 定时重算取不到 → 又变 nil」的持久化问题（同类于 §7.14）。
- `Sources:CaptureQuestOffer()`：`SUPER_TRACKING_CHANGED` 事件瞬间主动抓一次坐标写缓存——用户点击时地图必开、pin 必在，规避「点击后立刻关地图 → 0.12s 后重算 pin 已不在」的竞态。`Core.lua` 事件处理中调用。
- `buildMapPin` 的 QuestOffer 分支取坐标顺序改为：① 世界地图 pin（含缓存）→ ② `C_QuestLine.GetQuestLineInfo`（questline 源兜底）→ ③ `questOwnPosition`。全部 pcall 包裹，纯读取不改游戏状态。
- 保留 §7.13 `resolveTrackedQuest()` 与 §7.14 渲染层修复不动。

**验证状态**：静态 LuaLS 0 ERROR。游戏内待验证：① 点可接任务 → `解析结果` 应变为 `kind=mapPin subKind=questOffer name=任务名 pos=(真实坐标)`，扩展信息显示；② 点击后关闭世界地图，扩展信息应保持（缓存生效）；③ 鼠标移开/转向后坐标稳定；④ 再点其它目标仍能正常切换显示。

### 7.17 1.1.6 仍未修好：真正根因是 task API 从未被调用（2026-11-15，1.1.7 修复）

**用户在诊断日志补充的游戏端实测（`_temp/_dev_diagnostic_info.log` 末尾）——决定性证据**
- `C_SuperTrack.GetSuperTrackedMapPin()` → `[1]=1, [2]=94790`（pinType=QuestOffer, questID=94790）
- `C_QuestLog.GetTitleForQuestID(94790)` → `"研究控制台：探索虚空"`
- `C_TaskQuest.GetQuestZoneID(94790)` → `2405` ✓
- `C_TaskQuest.GetQuestLocation(94790, 2405)` → `0.5259, 0.7290` ✓（有效坐标！）

**勘正 §7.15/§7.16 两处错误认知**
1. §7.15 称"未接受可接任务没有坐标，CompassHUD 靠鼠标位置 GetNormalizedCursorPosition 补位"——**错误**。
2. §7.16 称"权威源是世界地图 offer pin 自身、与 CompassHUD 同源"——**错误**。

**CompassHUD 为何无此问题（真实机制，逐行实证）**
- `OnEvent`（L4854-4858）第一步 `local questID = GetSuperTrackedQuestID()`：**即使超追踪类型是 MapPin/QuestOffer，此 API 仍返回关联的 questID**（94790）。
- questID 分支（L4860-4875）：`if isTask(questID)`（L3527，判 `BonusObjective`/`WorldQuest`）→ `uiMapID = GetQuestZoneID(questID)` → `x,y = GetQuestLocation(questID, uiMapID)` → `updateQuest(...)` 显示。
- L4922-4946 的 MapPin/Offer 分支（取标题 + `GetNormalizedCursorPosition` 鼠标补位）只是**另一条次要路径**，对 94790 真正起作用的是上面的 questID 分支 + task API。
- 暴雪自身 `WorldQuestDataProvider.lua:505` 同样用 `C_TaskQuest.GetQuestLocation(questID, mapID)` 定位世界任务 pin——权威 API 无疑。

**本插件真正根因**
- `trackingType == MapPin` → 走 `buildMapPin` → QuestOffer 分支。其取坐标三级兜底为 `questOfferPinPosition`（读世界地图 pin，1.1.6 失败）/`C_QuestLine.GetQuestLineInfo`（1.1.5 失败）/`questOwnPosition`（走 GetNextWaypoint，未接受任务取不到）。
- 而文件里**唯一包含 `GetQuestZoneID`+`GetQuestLocation` 的 `questPosition()`（L203）从未被 QuestOffer 分支调用**——这才是 1.1.5/1.1.6 连败的根因，与 pin/鼠标/缓存都无关。

**修法（1.1.7）**
- `buildMapPin` 的 QuestOffer 分支取坐标顺序改为：① **首选 `C_TaskQuest.GetQuestZoneID(typeID)` → `GetQuestLocation(typeID, taskMapID)`**（与 CompassHUD OnEvent questID 分支同源，用户实测有效）；② 世界地图 offer pin（含缓存）；③ `C_QuestLine.GetQuestLineInfo`；④ `questPosition(typeID)`（含 task 分支与 questOwnPosition）。
- `typeID` 即 questID；未接受任务的 `classification` 未必可靠，故**不套 `isTaskQuest()` 门控**，直接试 task API（成功即用），保持对 questline 源 offer 的兼容兜底。
- 全部走 `call()`（pcall）包裹，纯读取不改游戏状态。§7.16 的 `questOfferPinPosition`/缓存/`CaptureQuestOffer` 当时保留为②③级兜底，后于 1.1.8 精简删除（见 §7.18）；§7.13/§7.14 不动。

**验证状态**：静态 LuaLS 0 ERROR。**游戏内已验证通过（用户确认「完美解决」）**：点可接任务 94790 扩展信息正常显示，鼠标移开/转向后坐标稳定，再点其它目标能正常切换。

### 7.18 1.1.7 后的代码精简（2026-11-15，1.1.8）

用户在 1.1.7 验证通过后要求回查 1.1.0 之后的修改、精简冗余。逐轮对照 §7.12–§7.17 与当前源码，结论如下。

**删除：1.1.6 整轮遗留的死代码（约 60 行）**
- 1.1.7 已在 QuestOffer 分支首选 `C_TaskQuest.GetQuestZoneID`+`GetQuestLocation`（task 源权威坐标），并保留 `C_QuestLine.GetQuestLineInfo`（questline 源）、`questPosition`（含 task + questOwnPosition）作兜底。
- 1.1.6 为「读世界地图 offer pin」引入的三种机制至此完全冗余：
  - `Sources.lua` 的 `questOfferCoordCache`（坐标缓存表）、`questOfferPinPosition()`（遍历 `QuestOfferPinTemplate` pin 取 `GetPosition()`）、`Sources:CaptureQuestOffer()`（事件瞬间抓 pin 坐标）；
  - `Core.lua` 的 `eventFrame` 中 `SUPER_TRACKING_CHANGED` 时调用 `CaptureQuestOffer()` 的钩子。
- 依据：世界地图 offer pin 的数据源就是 `AddAllQuestOffersForMap` 的 questline 源 + task 源（`QuestOfferDataProvider.lua`），两者已被 1.1.7 的 ① `task API` + ② `GetQuestLineInfo` + ③ `questPosition` 直接覆盖；pin 读取不会多覆盖任何场景，反而依赖「地图打开 + 模板名 + pin 字段」更脆弱。删除不改变任何可解析场景。
- 保留 ③ `questPosition(typeID)`：其 task 分支带 `GetMapForQuestPOIs`/`FindQuestMapID` 额外地图兜底且套 `isTaskQuest` 门控，与 ① 的无门控直试形成互补，属良性兜底。

**简化/勘正**
- `Sources:ResolveCurrent`：`if not res and trackingType ~= nil then` → `if not res then`——`trackingType` 在函数开头 `if trackingType == nil then return nil end` 后必非 nil，原条件是恒真冗余。
- `Sources.lua`、`Core.lua` 中数处注释仍复述 §7.15/§7.16 已被证伪的「CompassHUD 靠鼠标位置补位 / Offer 无坐标」理论，改为简洁的当前事实表述（代码行为不变）。
- `Core.lua` `QUEST_ACCEPTED` 事件注释、「回退守卫」长注释同步精简。

**未改动**
- §7.13 `resolveTrackedQuest()`（其它不可解析候选的兜底）、§7.14 `Emphasis` 渲染层修复（active 标志 + positionBelow）——均为独立的必要逻辑，不属冗余。
- §7.12 的 `hasTrackingCandidate` 守卫（避免 QuestOffer 时回退旧图钉）——保留。
- CHANGELOG 中 1.1.5/1.1.6 的历史失败记录——作为历史保留不动。

**验证状态**：静态 LuaLS 0 ERROR（仅预存 WoW 全局变量告警，非本次引入）。删除后 `/bte debug` 行为应与 1.1.7 一致，点可接任务仍正常显示。

### 7.19 正式发布 1.2.0（2026-11-15）

- 用户确认 1.1.7/1.1.8 游戏内验证通过（「完美解决」），决定将当前版本进位为正式版 **1.2.0**（minor 进位，从 1.1.x 补丁系列毕业）。
- 四件套同步：`.toc` `## Version: 1.2.0`、`README.md` 当前版本、`CHANGELOG.md` 新增 1.2.0 正式发布条目（整合 1.1.1–1.1.8 摘要）、本索引表新增发布行。
- 发布包：`_release_package/Boussole_TrackerExt_1.2.0.zip`（下划线命名，沿用 1.1.0/1.1.1 既有约定；顶层为 `Boussole_TrackerExt/`）。开发计划文档不入包。

## 原 README 归档（Boussole_TrackerExt）

> 插件目录 README 已精简；本节保留原文完整信息。

# 罗盘追踪扩展 (Boussole TrackerExt)

**当前版本：1.2.0（2026-11-15）**

**Compass（宿主文件夹名为 Boussole）的扩展子插件**，为其罗盘补齐 **CompassHUD** 式的超追踪能力。

Compass 本体只负责用三角指向超级追踪目标，缺少目标身份（图标 / 名称 / 距离）与超出视野时的边缘指示。本插件参考经典的 CompassHUD 思路，把「超追踪目标上罗盘」所需的一整套信息层搬进 Compass 的罗盘：追踪层图标（世界任务 / 奖励目标 / 任务 / POI / 飞行点 / Vignette / 用户航点）、刻度下方名称与距离块、超出视野的贴边指针、罗盘刻度数字，以及对追踪目标的放大与高亮强调。增强层完全依附于 Compass、不改动其本体；Boussole 内部层不可用时仅降级运行。

## 功能

- **目标源**：与 CompassHUD 显示的目标范围一致——普通任务、世界任务/奖励目标、任务奖励标记、区域 POI、飞行点、Vignette（事件）、用户航点，以及未列出的新类型（内容追踪等）经系统航点兜底；无超级追踪时显示主插件选定图钉，两者冲突以超级追踪为准。
- **追踪扩展信息**：在刻线附近额外绘制「图标 + 名称 + 距离」块，默认贴近刻线；**位置每帧随朝向平滑重算**（不再 0.12s 一步跳），转向时无卡顿。仅当本块会与原生「罗盘信息」水平重叠时，原生信息条件性上移到罗盘图标上方给本块让位，不重叠时原生信息仍在三角下方、本块不动。
- **贴边指针（PointerStay）**：目标超出罗盘可视半角时，**材质**钳在罗盘左右边缘常显，文本与材质同心锚在其下方；材质本身是方向箭头时原地旋转，否则在外侧补方向箭头（`bag-arrow` 等原生朝向不是「朝上」的 atlas 会自动叠加基准角）。
- **图标来源**：复刻 CompassHUD「Modern」纹理预设——世界任务 / 奖励目标用奖励物品或货币图标（圆形遮罩 + 头像边框），其余按任务分类取 `MiniMap-QuestArrow` / `Rotating-MinimapGuideArrow` / `MiniMap-VignetteArrow` 等，POI / 飞行点 / 事件用其自身 atlas。
- **图标处理**：奖励贴图走 `SetTexture` 铺满；atlas 不裁切（只按原始宽高比等比缩放，长条 atlas 铺满正方形），避免 texcoord 反推裁切取到相邻图素。
- **罗盘刻度数字**：仿 CompassHUD，在罗盘上叠加 30° 间隔的方位读数（复用主插件刻度投影，受罗盘宽度裁剪），宿主本身只显示刻度线；紧凑模式与关闭开关时隐藏。
- **跨图处理**：三级换算——系统转换点（可关）→ 宿主世界坐标换算 → 地图坐标投影；覆盖同大陆不同子图与跨大陆（可隐藏）。
- **追踪强调**：放大比例（0.8–2.5）、高亮颜色、光晕透明度可配。

## 设置

- 游戏内 `系统 → 设置 → 插件 → Compass → 罗盘追踪扩展`（挂进 Compass 设置树；采用暴雪 12.x 原生设置控件：`Settings.RegisterVerticalLayoutSubcategory` + `Settings.CreateCheckbox/Slider/Dropdown/ColorSwatch`，即金勾选框、原生下拉、带菱形滑块与颜色取样）。
- 命令：`/bte` 查看能力探测状态，`/bte options` 打开设置，`/bte debug`（`/bte 调试`）打印当前追踪目标的类型与解析结果。

## 依赖

- **硬依赖**：Boussole（内部层探测失败时仅保留降级能力并以聊天框提示）。
- 设置页挂在 Boussole 根设置分类下（`Options._internal.panels.root.category`），使用暴雪官方 AddOn 设置 API 创建原生控件。

## 兼容性

- 客户端：12.1.5（TOC 120105）
- Boussole 内部层（`Compass._internal`）为非文档接口，启动时逐字段探测；结构变更时增强层自动禁用，不影响 Boussole 本体。

## 开发

规划与实施记录见 [_docs/plans/Boussole_TrackerExt-dev-plan.md](../_docs/plans/Boussole_TrackerExt-dev-plan.md)。

<!-- README-ARCHIVE -->


## 完整变更记录（原 CHANGELOG 合并归档）

> 本节为插件目录原 `CHANGELOG.md` 的完整归档（Boussole_TrackerExt）；插件目录不再保留 CHANGELOG。

# Changelog

> 深度记录（现象 / 根因 / 修法 / 验证）见 `_docs/plans/Boussole_TrackerExt-dev-plan.md` §七。

## 1.2.0 - 2026-11-15

**正式发布（stable）：整合 1.1.1–1.1.8 全部修复与精简——彻底修复「点击可接任务（QuestOffer）扩展信息不显示 / 点其它目标也失效」的解析层 + 渲染层双重回归（task API 取真实坐标 + `positionBelow` 渲染回归修复），并完成死代码精简；全功能游戏内验证通过，静态 LuaLS 0 ERROR。**

## 1.1.8 - 2026-11-15

**1.1.7 验证通过后的代码精简：删除 1.1.6 遗留的死代码（世界地图 offer pin 读取 + 坐标缓存 + `SUPER_TRACKING_CHANGED` 事件捕获，约 60 行，其覆盖已被 1.1.7 task API + questline 兜底完全包含）；勘正过时注释、`ResolveCurrent` 恒真条件简化。行为与 1.1.7 一致（§7.18）。**

## 1.1.7 - 2026-11-15

**真正修复「点击可接任务扩展信息不显示」：1.1.5/1.1.6 连败的真根因是 QuestOffer 分支从未调用含 task API 的 `questPosition()`，且误判 CompassHUD 靠鼠标位置——实为它用 `GetSuperTrackedQuestID()`+`C_TaskQuest.GetQuestZoneID/GetQuestLocation`（用户实测 94790：zoneID=2405、loc=(0.5259,0.7290) 有效；暴雪 WorldQuestDataProvider 同款）。QuestOffer 分支改加 task API 为首选坐标源，与 CompassHUD OnEvent 同源（§7.17）。**

## 1.1.6 - 2026-11-15

**（无效，被 1.1.7 取代）曾改为读世界地图 `QuestOfferPinTemplate` pin 自身坐标 + 缓存 + 事件捕获，但对 94790 仍取不到。**

## 1.1.5 - 2026-11-15

**（无效，被 1.1.6 取代）曾改用 `C_QuestLine.GetQuestLineInfo` 单源取坐标，但对 pinID=94790 仍取不到、扩展信息依旧不显示（task 源 offer / 跨地图）。`_debug.log` 的 taint 报错属宿主 Boussole，与本插件无关（§7.15）。**

## 1.1.4 - 2026-11-15

**真正修复「点可接任务后再点其它目标扩展块不再显示」的渲染层回归：`Emphasis.positionBelow` 误以 `belowFrame:IsShown()` 作为前置条件——`hideBelow()` 隐藏过一次后，`res` 重新有效也永远走不到 `Show()`，块无法重现（§7.14）。改为只判 frame 是否存在 + 新增 `active` 标志约束 `PositionTick`，避免 nil 帧把块重新顶出。**

## 1.1.3 - 2026-11-15

**（方向偏差，被 1.1.4 取代）曾据诊断在解析层加 `resolveTrackedQuest()` 兜底（Offer 顶在超追踪位时退显 tracked 任务），但真正回归在渲染层（§7.14），该改动对「地图点击追踪的 POI」场景无效，保留为无害兜底。`/bte debug` 首行加插件本地化名 + 版本号已并入。**

## 1.1.2 - 2026-11-15

**（半修复）「可接任务」本身不再显示旧图钉/航点顶替（回退守卫改用 `GetHighestPrioritySuperTrackingType()` 判定候选；`QuestOffer` 无坐标不显示；`buildGeneric` 仅兜底未列出类型），但「点其它目标也失效」仍在——根因是渲染层回归而非解析层（§7.14）。**

## 1.1.1 - 2026-11-15

**（无效）尝试修复「可接任务」失效，但回退守卫误用 `IsSuperTrackingAnything()`（可接任务被超追踪时返回 false，回退仍触发旧图钉），且未堵住系统航点坐标顶替，故无效；刷新事件（`QUEST_ACCEPTED`/`WAYPOINT_UPDATE`/`PLAYER_ENTERING_WORLD`）已补齐并保留。**

## 1.1.0 - 2026-11-15

**正式发布（stable）：整合 1.0.6 代码精简与「贴边箭头样式」下拉真实材质图标（`|A`/`|T` 纹理转义）显示；所有增强层（追踪图标、名称/距离块、贴边指针、刻度数字、强调、跨图）经游戏内验证无报错，静态 LuaLS 0 ERROR。**

## 1.0.6 - 2026-11-15

**代码精简与一致性修正：「贴边箭头样式」下拉项嵌入真实材质图标（`CreateAtlasMarkup`/`CreateSimpleTextureMarkup`，与 `Emphasis.ApplyIcon` 同解析）；移除未使用的 `nativeBottom` 版式字段与 `ON_OFF` 文案；修正 `NativeInfo` 紧凑模式字段（`CI.compact`→`CI.compactMode`）；去除 `Overlay` 箭头定位重复代码；`Emphasis` 复用已算版式。**

## 1.0.5 - 2026-11-15

**转向卡顿修复（位置每帧随朝向重算）；原生信息条件性上移让位（仅重叠时移到图标上方，否则留在三角下方）；新增罗盘刻度数字（仿 CompassHUD，30° 间隔）；默认值抽离到独立 InitDB.lua。**

## 1.0.4 - 2026-11-15

**贴边箭头 `bag-arrow` 补 -90° 基准角；追踪扩展信息文本与材质同心；罗盘信息上移改为贴住刻度内容顶边；插件图标对齐主插件。**

## 1.0.3 - 2026-11-15

**修正贴边箭头左右指向；取消按宽高比反推的 texcoord 裁切；贴边改以材质为主体；复刻 CompassHUD 奖励图标（圆形遮罩 + 头像边框）；新增「罗盘信息位置」选项。**

## 1.0.2 - 2026-11-15

**修复颜色取样（8 位 AARRGGBB）与滑条步长；版式贴近刻线 + 与原生信息重叠下移让位；图标三分支等比处理；目标解析复刻 CompassHUD 全类型 + 跨图三级换算；支持主插件选定图钉；新增 `/bte debug`。**

## 1.0.1 - 2026-11-15

**设置改用暴雪 12.x 原生控件；修复追踪标识变形（保宽高比）；任务追踪改用 C_Navigation 同源航点；贴边指针参考主插件选中钉实现（钉环高度 + 边缘 clamp）。**

## 1.0.0 - 2026-11-15

**首版：地图 / 任务追踪超追踪目标上罗盘、用户航点追踪、刻度下方追踪层、贴边指针（PointerStay）、跨大陆隐藏 / 地图转换、放大比例与高亮颜色可配；设置页挂载 Compass 设置树并复用原生控件。**

<!-- CHANGELOG-ARCHIVE -->
