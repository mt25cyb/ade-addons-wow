# Lueur-Retail 重新开发定制计划

> 状态：**仅规划，待用户确认后编码**。本文所有结论来自工作区真实源码与文档，路径为工作区相对路径，位置格式为「起始行:结束行:文件路径」。
>
> 基线一：`_temp/Lueur/`（Lueur 2.2.1，面向 Forever / 无限服 1.60.1，源码注释见 `85:85:_temp/Lueur/Core.lua`、`21:22:_temp/Lueur/Classify.lua`）。
> 基线二：`_temp/Lueur-Retail_old/`（Lueur-Retail 1.4.0-retail.4，面向正式服 12.1.5，见 `10:10:_temp/Lueur-Retail_old/Lueur-Retail.toc`、`3:3:_temp/Lueur-Retail_old/README.md`）。
> 参考源保持只读，不做回改。

---

## 〇、结论摘要

1. **不应在旧正式服分支上继续累加功能**。旧分支把全部逻辑压在 `Lueur.lua`（2447 行），文件头已声明顶层局部变量达到 Lua 上限 200 个（`8:12:_temp/Lueur-Retail_old/Lueur.lua`）；上游 2.2.1 已拆成 Core / CVars / Classify / Glow / Settings / Commands / Tracking 等模块，功能与可维护性都远超旧分支。
2. **正确做法是以上游 2.2.1 的模块化源码为新分支骨架**，把旧分支的正式服实证补丁逐个移植进去，而不是反过来把上游私服逻辑硬塞进旧单文件。
3. **上游不可直接照搬**：CVar 取值、采集法术与技能线 ID、模型 fileID、SoundKit ID、GUID 解析、第三方插件内部字段、小地图遗留逻辑，全部带有无限服 / 经典客户端印记，需在正式服逐项重验或裁剪。
4. **旧分支不可整体丢弃**：它已有正式服实测结论（扫描 API 失效、木料类别、`C_TradeSkillUI` 替代、页签图标修复、简中命令词），这些是重新适配的权威依据。
5. **存在一个已确认的硬性缺陷**：旧分支 `Nodes.lua` 仍调用 12.1.5 已移除的 `GetItemInfo` / `GetItemInfoInstant`，新分支必须改用 `C_Item.*`。

---

## 一、事实基线

### 1.1 文件与功能对照

| 能力 | 上游 Lueur 2.2.1 | 旧 Lueur-Retail 1.4.0-retail.4 | 新分支处理 |
|---|---|---|---|
| 入口 / 元数据 | `Lueur.toc`（43 行，`Interface: 11509, 16001`，版本 2.2.1） | `Lueur-Retail.toc`（29 行，`Interface: 120105`，版本 1.4.0-retail.4） | 以上游 TOC 为模板，改接口号、标题、图标路径、版本 |
| 默认与工具 | `Core.lua`（306 行，含配置档元数据、secret 守卫、性能计量） | 并入 `Lueur.lua` `26:75` | 采用上游独立文件 |
| CVar 托管 | `CVars.lua`（429 行，含写入溯源与防漂移状态机） | 并入 `Lueur.lua` `151:164`、`284:407` | 采用上游文件，按正式服重写目标值集合 |
| 目标分类 | `Classify.lua`（482 行） | 并入 `Lueur.lua` `413:804` | 采用上游文件，改专业判定与 ID |
| 发光与动画 | `Glow.lua`（681 行，含剪影、波动画、第三方互操作） | 并入 `Lueur.lua` `836:1357` | 采用上游文件，第三方钩子改为可选守卫 |
| 主循环 / 事件 | `Lueur.lua`（453 行） | `Lueur.lua` `1404:1745` | 采用上游文件 |
| 设置与存档 | `Settings.lua`（714 行，`SCHEMA=12`，配置档系统） | 并入 `Lueur.lua`，`SCHEMA=8`（`23:23`） | 采用上游文件，增加 8→12 迁移兼容 |
| 命令 | `Commands.lua`（503 行） | `Lueur.lua` `2081:2447` | 采用上游文件，补中文别名与木料命令 |
| 追踪切换 | `Tracking.lua`（218 行，私服法术 ID） | 无独立文件 | 采用上游文件，替换法术 ID 表 |
| 皮肤 | `Skin.lua`（186 行） | `Skin.lua`（193 行，含正式服页签图标修复 `107:115`） | 以上游为底，移植页签修复 |
| 设置窗口 | `Menu.lua`（1436 行，两页） | `Menu.lua`（1079 行，三页 + 小地图页置灰 `818:822`） | 以上游两页为底，移植置灰机制与木料行高度 |
| 预览 | `Preview.lua`（302 行，6 个 model fileID） | `Preview.lua`（325 行，含木料模型 `34:43`） | 合并模型表，ID 实机核对 |
| 采集点知识库 | 无（迁移残留键见 `248:269:_temp/Lueur/Settings.lua`） | `Nodes.lua`（371 行）+ `NodeScan.lua`（2070 行） | 低优先级可选诊断模块，见阶段 P4 |
| 本地化 | 10 语言（含 itIT / koKR / ptBR / zhTW） | 6 语言（含中文命令词 `22:36:_temp/Lueur-Retail_old/Locales/zhCN.lua`） | 以上游 10 语言为底，逐键合并旧简中内容 |
| 绑定 | `Bindings.xml`（3 个动作） | 无 | 采用上游文件 |

### 1.2 上游必须处理的私服印记

| 项目 | 真实位置 | 问题 |
|---|---|---|
| 接口号 | `1:1:_temp/Lueur/Lueur.toc` | `16001` 为 1.60.1 客户端，不是正式服 |
| 距离上限 | `85:85:_temp/Lueur/Core.lua` | 注释明确「Forever 1.60.1 实测 15 米」，正式服需重测 |
| CVar 目标值 | `213:227:_temp/Lueur/CVars.lua` | 含正式服不存在的 `SoftTargetInteractOnlyInRange`；`nameplateGameObjectMaxDistance` 也无本地 wiki 条目 |
| 采集法术 / 技能线 | `19:19:_temp/Lueur/Classify.lua`、`25:25:_temp/Lueur/Tracking.lua`、`394:421:_temp/Lueur/Classify.lua` | 浮标 35591、2383/8387/2580/8388、技能线 182/186 均为旧客户端数据 |
| 声音 / 模型 ID | `100:108:_temp/Lueur/Core.lua`、`49:56:_temp/Lueur/Preview.lua` | 按 1.60.1 客户端清单取得，正式服需实机核对 |
| 第三方钩子 | `314:316:_temp/Lueur/Glow.lua`、`319:363:_temp/Lueur/Glow.lua`、`393:410:_temp/Lueur/Glow.lua` | EllesmereUI / Platynator / Plumber / CompactUnitFrame 内部字段，正式服未必存在 |
| 遗留归还 | `325:351:_temp/Lueur/Lueur.lua` | waypoint / supertrack / `Minimap:SetIconScale` 的历史遗留恢复 |
| 类别集合 | `114:114:_temp/Lueur/Core.lua`、`62:62:_temp/Lueur/Core.lua` | 无正式服特有的「木料」类别 |
| 存档结构 | `23:23:_temp/Lueur/Settings.lua` | `SCHEMA=12`，旧正式服存档为 `SCHEMA=8` |

### 1.3 旧分支已验证的正式服事实

| 事实 | 依据 | 处理方式 |
|---|---|---|
| 小地图虚拟鼠标扫描不可用：`Minimap:SetUsingSoftCursor` / `UpdateMouseoverAtPoint` 在 12.1.5 build 70575 实测为 `nil` | `40:42:_temp/Lueur-Retail_old/README.md`、`127:134:_temp/Lueur-Retail_old/NodeScan.lua` | 不实现扫描；若保留诊断模块，继续置灰并说明原因 |
| `SoftTargetInteractOnlyInRange` 在正式服 CVar 表不存在 | `23:24:_temp/Lueur-Retail_old/README.md`、`153:159:_temp/Lueur-Retail_old/Lueur.lua` | 从托管 CVar 中移除 |
| `C_SkillInfo` 在正式服为空命名空间，专业读数改走 `C_TradeSkillUI.GetProfessionInfoBySkillLineID` | `24:24:_temp/Lueur-Retail_old/README.md`、`289:327:_temp/Lueur-Retail_old/Nodes.lua` | 新分支 `Trained()` 同样改走 `C_TradeSkillUI` |
| 正式服有「木料」采集类别，追踪法术 1256697 有效 | `26:26:_temp/Lueur-Retail_old/README.md`、`43:46:_temp/Lueur-Retail_old/README.md` | 作为正式服专属类别移植 |
| 页签图标在 Retail 被 `SidePanelTabButtonMixin:SetChecked` 清空 | `107:115:_temp/Lueur-Retail_old/Skin.lua` | 原样移植修复 |
| 钓鱼浮标物体号 35591 在正式服仍有效，但需 secret 守卫 | `25:25:_temp/Lueur-Retail_old/README.md`、`119:124:_temp/Lueur-Retail_old/Lueur.lua` | 保留 ID，沿用守卫 |

---

## 二、API 与版本依据

按 `wow-api-lookup` 流程查证。下表只列决定方案去留的接口；完整调用点以各源码文件为准。

| 接口 / 行为 | 查证结论 | 来源 |
|---|---|---|
| `GetItemInfo`、`GetItemInfoInstant` 全局回退 | 12.1.5 起移除，引用即报 nil；必须改 `C_Item.GetItemInfo` / `C_Item.GetItemInfoInstant` | `17:17:_docs/api/api-changes-overview-12.x.md`、`174:177:_docs/api/api-changes-overview-12.x.md` |
| `C_Item.GetItemInfo`、`C_Item.GetItemInfoInstant` | 存在，签名分别为 `(itemInfo) : ...` 与 `(itemInfo) : itemID, itemType, ...` | `4989:4991:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md` |
| `C_TradeSkillUI.GetProfessionInfoBySkillLineID` | 存在，`(skillLineID) : info`；`C_SkillInfo` 在 wiki 全库无条目 | `9137:9137:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md` |
| `SoftTargetInteract`、`SoftTargetInteractArc`、`SoftTargetInteractRange`、`SoftTargetInteractRangeIsHard`、`SoftTargetIconGameObject`、`SoftTargetIconInteract`、`SoftTargetNameplateInteract` | CVar 表中有条目；`SoftTargetInteractOnlyInRange`、`nameplateGameObjectMaxDistance` 无条目 | `1394:1405:z-ref_wow-dev-doc/wow_API_wiki.gg/_2-5_CVars.md` |
| `UnitIsGameObject`、`SetUnitCursorTexture`、`GetFileIDFromPath` | 均存在，签名分别为 `([unit]) : result`、`(textureObject, unit [, style [, includeLowPriority]]) : hasCursor`、`(filePath) : fileID` | `10147:10147:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md`、`9985:9985`、`1519:1519` |
| `C_TooltipInfo.GetWorldCursor` / `GetUnit` / `GetMinimapMouseover` | 均存在；其中 `GetMinimapMouseover` 存在不代表小地图虚拟鼠标可用，旧分支实测依赖的 `Minimap` 两个方法为 nil | `8975:8975`、`8957:8957`、`8889:8889:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md` |
| `Minimap:SetUsingSoftCursor` / `UpdateMouseoverAtPoint` | wiki 全库无条目；旧分支正式服实测为 nil，按不可用处理 | `40:42:_temp/Lueur-Retail_old/README.md`、`127:134:_temp/Lueur-Retail_old/NodeScan.lua` |
| `C_Minimap.GetNumTrackingTypes` / `GetTrackingInfo` / `SetTracking` / `GetViewRadius` / `IsRotateMinimapIgnored` | 均存在；追踪切换的 API 层可用，法术 ID 需另验 | `5785:5817:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md` |
| `C_SpellBook.IsSpellKnown` | 存在，`(spellID [, spellBank]) : isKnown`；可用于追踪法术判定 | `8509:8509:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md` |
| `C_Secrets.ShouldUnitIdentityBeSecret`、`issecretvalue` | 均存在；后者用于判定 secret，`UnitName` 在战斗中查询非玩家单位可能返回 secret | `7979:7979:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md`、`17:17:z-ref_wow-dev-doc/wow_API_wiki.gg/Secret_Values.md`、`58:58:z-ref_wow-dev-doc/wow_API_wiki.gg/Secret_Values.md` |
| `PLAYER_SOFT_INTERACT_CHANGED`、`WORLD_CURSOR_TOOLTIP_UPDATE` | 事件存在，分别带 `oldTarget, newTarget` 与 `anchorType` 参数，主循环可沿用 | `3499:3499`、`1123:1123:z-ref_wow-dev-doc/wow_API_wiki.gg/_2-4_Events.md` |
| `GetBindingKey`、`SetBinding`、`C_KeyBindings.GetBindingContextForAction` | 均存在；`SetBinding` 标注 `#nocombat` | `12675:12675`、`12695:12695`、`5237:5237:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md` |
| `ModelScene:SetCameraFieldOfView`、`MuteSoundFile` | 均存在，预览与切换静音可沿用 | `1353:1353:z-ref_wow-dev-doc/wow_API_wiki.gg/_2-1_Widget_API.md`、`13781:13781:z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md` |
| `Minimap:SetIconScale` | 12.1.0 变更表提及；上游已有存在性守卫 `331:331:_temp/Lueur/Lueur.lua`，但遗留归还逻辑仍建议默认关闭 | `974:974:z-ref_wow-dev-doc/wow_API_wiki.gg/_3-5_API_changes_Patch1210.md` |
| GUID 混淆化 | 12.1.7 文档记载「game object GUID 的 server ID 与 spawn ID 段替换为混淆值」，标注「未来 build 生效」；影响按 GUID 数字段取物体 ID 的逻辑，须实机确认 | `212:212:_docs/api/api-changes-overview-12.x.md`、`290:296:_temp/Lueur/Classify.lua` |

**secret-safe 策略**：沿用上游 `Core.lua` 的 `IsSecret` + `SafeCall`（`149:158:_temp/Lueur/Core.lua`）。战斗中 `UnitName` / `UnitGUID` 可能返回 secret，凡涉及比较、拼接、作为表键、格式化的分支必须先过 `IsSecret` 守卫；只允许把 secret 原样传给接受 secret 的原生接口。此项在 P3 阶段实测。

---

## 三、定制策略

### 3.1 基线选择

- **骨架**：`_temp/Lueur/` v2.2.1 全部模块化文件 + `Bindings.xml` + 10 语言本地化 + `Media/`（含上游新增的 `wisp/flame/swirl/bolt` 贴图）。
- **补丁来源**：`_temp/Lueur-Retail_old/` 的正式服实证改动，逐项移植，不整体覆盖。
- **目录建议**：项目根新建 `Lueur-Retail/`，与现有插件目录同级；`_temp/Lueur*` 继续作为只读参考。TOC 文件名与目录名一致（项目规则 §2.5）。
- **版本建议**：TOC `## Version: 2.2.1-retail.1`（对齐上游大版本 + 分支序号），不套用 ADE v6 的 `v6-rXXX` 规范（本项目不是 ADE 插件）。以上两项待用户确认。

### 3.2 移植清单（旧分支 → 新分支）

| 编号 | 移植内容 | 旧分支依据 | 落点 |
|---|---|---|---|
| M1 | 接口号改正式服；标题改 `Lueur-Retail`；图标路径改 `Interface\AddOns\Lueur-Retail\Media\icon.tga` | `1:14:_temp/Lueur-Retail_old/Lueur-Retail.toc` | `Lueur-Retail.toc` |
| M2 | 页签图标尺寸与自实现 `SetChecked` 修复 | `107:115:_temp/Lueur-Retail_old/Skin.lua` | `Skin.lua` `SideTab` |
| M3 | 专业判定改走 `C_TradeSkillUI.GetProfessionInfoBySkillLineID` | `289:327:_temp/Lueur-Retail_old/Nodes.lua` | `Classify.lua` 的 `Trained()` |
| M4 | 移除 `SoftTargetInteractOnlyInRange`；CVar 目标值按正式服 CVar 表重建 | `153:159:_temp/Lueur-Retail_old/Lueur.lua` | `CVars.lua` 的 `Wanted()` / `CVarsLookApplied()` |
| M5 | 木料类别：开关、默认色 `#19FF19`、光标 `crosshair_axe_64`、追踪法术 1256697、命令、设置行、预览模型 | `26:28:_temp/Lueur-Retail_old/README.md` | `Core.lua`、`Classify.lua`、`Tracking.lua`、`Commands.lua`、`Menu.lua`、`Preview.lua`、全部 Locales |
| M6 | 简中语言文件按 key 合并 + 中文命令词 + `COMMON_WORDS` / `CHEST_WORDS` 中文条目 | `22:36:_temp/Lueur-Retail_old/Locales/zhCN.lua`、`49:72:_temp/Lueur-Retail_old/Locales/Locales.lua` | `Locales/zhCN.lua`、`Locales/Locales.lua` |
| M7 | 钓鱼浮标 secret 守卫 + 物体号 35591 | `119:124:_temp/Lueur-Retail_old/Lueur.lua` | `Classify.lua` |
| M8 | 小地图页不可用时的置灰与原因文本 | `818:822:_temp/Lueur-Retail_old/Menu.lua` | `Menu.lua` |
| M9 | 采集点知识库与 `/lueur scan` 诊断入口（可选，见 P4） | `1:13:_temp/Lueur-Retail_old/Nodes.lua`、`2007:2070:_temp/Lueur-Retail_old/NodeScan.lua` | 独立 `Nodes.lua` / `NodeScan.lua` |
| M10 | `GetItemInfo` / `GetItemInfoInstant` → `C_Item.*` | `161:162`、`278:280:_temp/Lueur-Retail_old/Nodes.lua` | 同 M9；来自 12.1.5 变更表 |
| M11 | 设置窗口高度按新增类别调整 | `27:27:_temp/Lueur-Retail_old/README.md` | `Menu.lua` 布局常量 |

### 3.3 裁剪 / 降级清单

| 编号 | 内容 | 理由 | 处理 |
|---|---|---|---|
| D1 | `SoftTargetInteractOnlyInRange` | 正式服无此 CVar | 从 `MANAGED_CVARS`、`WATCHED_CVARS`、`Wanted()`、状态判定、命令 `status` 输出及注释（`32:33:_temp/Lueur/CVars.lua`）中全部移除；全仓 grep 零命中 |
| D2 | `nameplateGameObjectMaxDistance` 强制抬到 60 | wiki 无条目，且上游逻辑依赖玩家原值归还 | 改为「存在则写、不存在则跳过」，不强制 |
| D3 | 小地图虚拟鼠标节点扫描 | 正式服 API 缺失 | 默认不启用；M8 置灰；保留诊断入口与否由用户定 |
| D4 | `Trained()` 中 `C_SkillInfo` 技能线 maxRank 判定 | 正式服为空命名空间 | 木料走追踪法术 1256697；矿草技能线需实机找正式服对应数据后再定 |
| D5 | waypoint / supertrack / `Minimap:SetIconScale` 遗留归还 | 私服遗留，且 `SetIconScale` 在 12.1.0 变更表出现 | 默认关闭，代码保留存在性守卫 |
| D6 | 上游第三方插件内部字段钩子 | 正式服未必安装同名插件且字段可能变 | 全部改为「插件已加载 + 字段存在 + pcall」三重守卫，缺省不启用 |
| D7 | 硬编码私服 SoundKit / 预览模型 fileID | 客户端版本不同 | 不删除，先在正式服逐个实机核对，无效项回退到默认贴图 / 无声 |
| D8 | 旧分支独有 `reticle` 特效 | 上游 15 特效已覆盖同类视觉，README 未说明为正式服必需 | 默认不移植；如需保留由用户指定 |

---

## 四、文件级改动清单

目标目录为 `Lueur-Retail/`，下表按目标文件名列出动作。

| 目标文件 | 来源 | 改动点 |
|---|---|---|
| `Lueur-Retail.toc` | 上游 TOC | 接口号（120105 或 120107，待定）、标题、Notes 中补木料、图标路径、版本；加载清单沿用上游 23 项顺序 |
| `Bindings.xml` | 原样拷贝 | 无改动 |
| `Core.lua` | 上游 | `colors` / `CHAR_DEFAULTS.categories` / `CATEGORY_ORDER` 加 `wood`（`30:37`、`62:62`、`114:114`）；`LIMITS.range` 按正式服实测重定（`85:85`）；`SOUNDS` 逐项核对（`100:108`） |
| `Effects.lua` | 上游 | 原样保留 15 特效；同步 `Media/` 四张新贴图；不引入 `reticle` |
| `CVars.lua` | 上游 | `MANAGED_CVARS` / `WATCHED_CVARS` / `GAMEPAD_HELD` / `Wanted()` / `CVarsLookApplied()` 全部按 §3.3 D1、D2 重写；保留写入溯源与防漂移状态机（`114:176`、`258:355`） |
| `Classify.lua` | 上游 | `Trained()` 按 M3 / D4 重写；浮标判定按 M7 加 secret 守卫；`ObjectID()` 按 12.1.7 GUID 风险加开关；`CURSOR_CATEGORY` 加木料光标 `crosshair_axe_64`（`27:39`） |
| `Glow.lua` | 上游 | 动画 / 剪影 / 波效果保留；`Detached`、`VeilRegions`、`CompactUnitFrame` 钩子、`Plumber` 读表按 D6 加守卫 |
| `Lueur.lua` | 上游 | `Decide()` 加入 wood 类别；遗留 waypoint / supertrack 归还按 D5 关闭；`/lueur status` 输出按正式服 CVar 与专业数据调整 |
| `Settings.lua` | 上游 | `SCHEMA=12` 迁移入口增加从正式服 `SCHEMA=8` 存档读取的路径；`KEPT_ON_RESET` 保持；加 wood 相关键；不重置旧存档 |
| `Commands.lua` | 上游 | 合并旧分支中文命令别名；加 `/lueur wood`；`status` 中的 CVar / 专业 / 追踪报告改为正式服口径 |
| `Tracking.lua` | 上游 | `FINDERS` 改为正式服追踪法术表（`25:25`），木料 1256697 已验证；`C_Minimap.*` 保留 API 层；`GCD_SPELL` / `SWITCH_SOUND` 实机核对 |
| `Skin.lua` | 上游 | 移植 M2 页签图标修复 |
| `Menu.lua` | 上游 | 移植 M8 置灰与原因文本；布局高度按 M11 调整；wood 颜色 / 开关 / 预览入口加入 look 页 |
| `Preview.lua` | 上游 | `MODELS` 合并旧分支木料模型（`34:43:_temp/Lueur-Retail_old/Preview.lua`），全部 fileID 实机核对 |
| `Locales/Locales.lua` | 上游 | 合并 `COMMON_WORDS.zhCN`、`CHEST_WORDS.zhCN/zhTW` |
| `Locales/*.lua` | 上游 10 语言 | 以旧简中为底逐键合并，不整文件覆盖；所有语言补 wood 相关键（缺失时回退 enUS） |
| `Media/*` | 上游 | 保留上游 19 个贴图；不引入旧 `node.tga`（扫描默认不启用） |
| `Nodes.lua` / `NodeScan.lua` | 旧分支 | P4 可选；如引入，先执行 M10 的 `C_Item.*` 迁移，并保留 `Failure()` 守卫 |

---

## 五、阶段划分

| 阶段 | 目标 | 完成标准 |
|---|---|---|
| P0 骨架可加载 | 目录、TOC、本地化、Effects、Skin、Menu、Preview 落地；无 Lua 语法错误；`/lueur` 能开窗 | 进入游戏无报错，设置页两页正常，页签图标可见，中文正常 |
| P1 探测正式服化 | CVars / Classify / Tracking 按 §3.2、§3.3 改造；木料类别打通 | 靠近矿 / 草 / 木料 / 箱子 / 浮标能分类并出光；`/lueur status` 显示正式服 CVar 实际值 |
| P2 设置与存档 | Settings / Commands 改造；旧 `SCHEMA=8` 存档继承；配置档、绑定、声音可用 | 旧分支设置不被重置；改设置即时生效；`UPDATE_BINDINGS` 后键位文本更新 |
| P3 稳定性与 secret | 第三方插件守卫、战斗中 secret 场景、CVar 防漂移、追踪交替 | 战斗 / 副本 / 钓鱼 / 切换追踪均无 Lua 错误；登出归还 CVar |
| P4 可选诊断 | 按用户决定引入或丢弃 `Nodes.lua` / `NodeScan.lua`；若引入执行 M9 + M10 | `/lueur scan` 有诊断输出；扫描页置灰文案正确 |
| P5 交付收尾 | README、CHANGELOG、版本四件套口径统一（按本项目实际约定） | 文档与代码版本一致；全仓检索无旧接口 / 旧 CVar 遗留 |

> P4 与 P5 的取舍需在编码前确认；阶段表只列本期计划内的项，预告不等于可执行项。

---

## 六、进游戏验证清单

1. **加载顺序**：TOC 23 项顺序加载；`ADDON_LOADED` → `PLAYER_LOGIN` → `VARIABLES_LOADED` → `PLAYER_ENTERING_WORLD` 各阶段无报错。
2. **入口**：`/lueur`、插件仓按钮、小地图按钮三处都能开窗；设置页两页切换；页签图标不空白。
3. **分类与光效**：靠近矿石、草药、木料、任务物体、宝箱、钓鱼浮标，确认三态（`far` / `ready` / `locked`）发光、颜色、名称与图标；15 种特效至少抽验 3 种。
4. **正式服 CVar**：`/lueur status` 对照 `SoftTargetInteract` 等实际值；登出后确认玩家原值归还；别的插件回写时防漂移状态机生效。
5. **专业门槛**：未学专业时不发光；木料用追踪法术 1256697 判定；矿草的正式服技能线数据另行确认。
6. **追踪交替**：开启 `nodeSwitch`，步行切换草药 / 矿脉 / 木料追踪；在战斗、施法、休息区不误切。
7. **secret 场景**：战斗中悬停 / 靠近对象，进入副本、评级 PvP 场景，确认 `IsSecret` / `SafeCall` 守卫无报错。
8. **存档继承**：用旧分支 `LueurDB` / `LueurCharDB` 启动新分支，确认设置保留、schema 迁移无丢失。
9. **12.1.7 风险**：若目标为 `120107`，实机确认 GUID 混淆化后浮标 35591 与 `ObjectID()` 是否仍有效。
10. **本地化**：简中命令词（如 `/lueur 开`、`/lueur 木料`）可用；切换语言后 UI 即时刷新。

---

## 七、待用户确认的决策

| 编号 | 决策点 | 建议 |
|---|---|---|
| Q1 | 目标接口号：`120105`（与旧分支一致）还是 `120107`（项目已记录 12.1.7 变更） | 默认 `120105`；若需覆盖 12.1.7 的 GUID 混淆化风险则选 `120107` |
| Q2 | 新分支目录与版本名 | 项目根 `Lueur-Retail/`；`2.2.1-retail.1` |
| Q3 | `Nodes.lua` / `NodeScan.lua` 去留 | 建议保留为可选诊断模块但放入 P4，默认不启用扫描 |
| Q4 | 旧分支独有 `reticle` 特效是否保留 | 建议不保留，采用上游 15 特效全集 |
| Q5 | 中文命令词与木料类别是否继续作为正式服专属特性 | 建议保留，两者都已有正式服实证 |
| Q6 | 是否沿用旧存档名 `LueurDB` / `LueurCharDB` | 建议沿用，并在 `Settings.lua` 做 8→12 迁移；若担心与旧分支互相污染则需另定命名 |

---

## 附录：本次分析覆盖的真实文件

- 上游：`_temp/Lueur/Lueur.toc`、`Bindings.xml`、`Core.lua`、`CVars.lua`、`Classify.lua`、`Glow.lua`、`Lueur.lua`、`Settings.lua`、`Commands.lua`、`Tracking.lua`、`Skin.lua`、`Menu.lua`、`Preview.lua`、`Effects.lua`、`Locales/Locales.lua`、`Locales/zhCN.lua`。
- 旧分支：`_temp/Lueur-Retail_old/Lueur-Retail.toc`、`README.md`、`Lueur.lua`、`Nodes.lua`、`NodeScan.lua`、`Skin.lua`、`Menu.lua`、`Preview.lua`、`Effects.lua`、`Locales/Locales.lua`、`Locales/zhCN.lua`。
- 文档：`_docs/api/api-changes-overview-12.x.md`、`z-ref_wow-dev-doc/wow_API_wiki.gg/` 下 `_1-1_Main.md`、`_2-1_Widget_API.md`、`_2-4_Events.md`、`_2-5_CVars.md`、`_3-5_API_changes_Patch1210.md`、`Secret_Values.md`。

---

## 八、落地状态（2026-12-07）

- 目标目录：`Lueur-Retail/`；TOC `## Interface: 120105`、`## Version: 2.2.1-retail.1`、`## Author: ADE 阿德`。
- 已落地：P0 骨架（复制上游 23 个 Lua、TOC 改造、简中按 key 合并、页签图标修复）；P1 探测正式服化（CVar 清单裁剪、专业判定改走 `GetProfessions` / `C_TradeSkillUI`、木料类别打通）；P2 设置与命令（类别条与命令随 `CATEGORY_ORDER` 自动扩展、预览木料模型）；P3 稳定性（Platynator 区域遮蔽加加载守卫、私服遗留归还由 `RESTORE_LEGACY=false` 默认关闭）；P4 诊断模块（`Nodes.lua` / `NodeScan.lua` 可选加载、`GetItemInfo` 族迁至 `C_Item.*`、`/lueur scan` 入口）。
- 决策采用值：Q1=`120105`；Q2=项目根 `Lueur-Retail/` + `2.2.1-retail.1`；Q3=保留诊断模块但默认不启用扫描；Q4=不移植 `reticle`；Q5=保留木料与中文命令词；Q6=沿用 `LueurDB` / `LueurCharDB`。
- 验证：25 个 Lua 文件全部通过 `luaparser` 语法检查，零错误；废弃 API 与旧 CVar 全仓复核后，代码中零命中（仅注释说明）。第六章的进游戏验证清单尚未执行。
- 未完全落地：上游 `Menu.lua` 为两页结构，未移植旧分支独立的小地图设置页与置灰文案，诊断入口改为 `/lueur scan`；硬编码 ID（追踪法术 2383/8387/2580/8388、模型 fileID、SoundKit）与 12.1.7 GUID 混淆化影响仍需实机确认。
