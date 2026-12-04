# WoW API 变更总览（12.x）

> 来源：`z-ref_wow-dev-doc/wow_API_wiki.gg/_3-5_API_changes_Patch*.md`（提取自 warcraft.wiki.gg《Patch x.x/API changes》）。
> **版本表达**：本文档覆盖整个 **12.x** 大版本，文件名固定为 `api-changes-overview-12.x.md`，**新增补丁不改名、不另起新文档**。
> 基线 = **12.0.0（TOC 120000）**，按补丁号升序逐层叠加；**当前收录至 12.1.7（TOC 120107）**，后续 12.2.0 等补丁直接追加到「逐版本明细」。当前客户端目标版本为 **12.1.7**（随客户端升级同步更新本行）。
> 本文档只做「整理与导航」，**详细定义以原始文档为准**；引用 API 前必须能在原始文档或本文档中找到依据。

---

## 一、重大变更点速览（12.0 起，写代码前必读）

按影响程度排列。**加粗**条目为破坏性变更。

1. **Secret Values 机制（12.0.0 引入，12.0.5/12.1.5 持续收紧）**：受污染执行路径上对 Lua 值的操作受限（比较、格式化、拼接待机安全代码等）。详见原始文档 `Secret_Values.md`。设计插件时默认假设：战斗相关数值（目标信息、光环部分字段、竞技场对手专精、damage meter 的 `sourceGUID` 等）可能是 secret，代码须 secret-safe。
2. **「Addon apocalypse-」（12.0.0）**：限制插件基于战斗信息做复杂逻辑与决策；Blizzard 不再简单封 API，而是用 Secret Values 实现。
3. **11.x 废弃 API 的全局 shim 于 12.0.0 移除**：`GetSpellInfo`、`GetSpellCooldown`、`GetSpellTexture`、`IsUsableSpell` 等全局函数**已不存在**，必须改用 `C_Spell.*` / `C_SpellBook.*`（完整映射见本文档第三节）。
4. **`Blizzard_Deprecated*` 全部废弃插件于 12.1.5 移除**：`GetItemInfo`、`GetItemQualityColor`、`GetCoinTextureString`、`IsUsableItem` 等大量全局回退**已消失**，必须改用 `C_Item.*` / `C_CurrencyInfo.*` / `C_PvP.*` 等（见第三节）。
5. **TOC 文件首行注释 Bug（12.0.7 记录）**：TOC 文件第一行若以 `#` 注释开头，会**跳过所有指令的加载**。TOC 首行必须直接写指令（如 `## Interface`）。
6. **Unit API secret 化（12.0.5）**：`UnitName` 不再接受 secret unit tokens；`UnitIsUnit` 在涉及 `targettarget`/`focustarget` 或禁止比较的组合时返回 nil（允许清单见原始文档 12.0.5 节）；`UnitTokenFromGUID` 在身份 secret 时不再返回各类 token。
7. **光环显示体系改造（12.1.0 起）**：新增 intrinsic 框架 `AuraContainer` / `AuraButton`，配套「过滤显示」API——插件可自定义展示光环，但拿不到底层光环数据（防止战斗自动化）；12.1.5 继续扩展（Pandemic 动画、`SetCasterName`、`SetAuraGroupEnabled` 等）。
8. **`UIParentLoadAddOn` 更名 `LoadAddOnWithErrorHandling`（12.1.0）**；`CanAccessObject` 替换为 `FrameScriptObject:CanBeAccessedInContext`（12.1.0）。
9. **`getglobal` / `setglobal` 废弃（12.1.0）**：新代码一律直接用 `_G`。
10. **`AuraFilters` 移除 `IMPORTANT`（12.0.7，未文档化变更）**。
11. **原生 Lua 工具函数（12.1.5）**：`math.clamp` / `math.round` / `math.lerp` / `string.contains` / `table.contains` / `tContains` 等迁入原生并保留旧别名——新代码优先用原生版本。
12. **新增命名空间与工具（12.1.5）**：`C_Weather`、`C_Intl`（Unicode/国际化）、`CreateFrameWithOptions`、原生像素对齐（`ScriptRegion:SetRoundLayoutToNearestPixel` / `PixelUtil.SetRoundLayoutToNearestPixelRecursively`）、`UnitFrameUtil` 库（secret-safe 单位框 API）。
13. **Secure 约束加强（12.1.5）**：受保护 cooldown frame 的 `SetCooldown` / `Clear` 不可从污染代码调用；Castbar ID 改为按 unit token 唯一（**区分大小写**）。
14. **SVG 支持（12.1.0）**：新增 `VectorGraphics` 对象类型，Texture 可用 SVG。
15. **新材质文件名不再进入 ManifestInterfaceData DB（12.1.0）**：旧文件名仍可用，插件仍可使用这些材质。

---

## 二、逐版本明细

> 按补丁号升序排列。新补丁（如 12.1.7 / 12.2.0）发布并提取后，直接在本节末尾追加小节，同时更新第一节速览与第三节对照表；文件名与「12.x」表述保持不变。

### 12.0.0（TOC 120000）— Midnight 前置补丁，基线

原始文档：`_3-5_API_changes_Patch1200.md`

| 类别 | 新增 | 移除 |
|---|---|---|
| Global API | 437 | 138 |
| Widgets | 28 | 0 |
| Events | 76 | 8 |
| CVars | 137 | 153 |

- 定位：「Addon apocalypse-」，引入 **Secret Values**（详见速览第 1、2 条）。
- 官方限制变更页：wiki《Patch 12.0.0/Planned API changes》。
- 移除了 11.x 各阶段废弃 shim 的全局函数（`Deprecated_11_0_0.lua` 至 `Deprecated_11_2_5.lua` 覆盖的全部映射，见第三节表 1）。
- 新增 7 个废弃 shim 插件（Deprecated_BattleNet / ChatInfo / ChatFrame / CombatLog / SpellBook / InstanceEncounter / SpellScript），其全局回退在 12.1.5 被移除。

### 12.0.1（TOC 120001）— Midnight 正式上线补丁

原始文档：`_3-5_API_changes_Patch1201.md`

| 类别 | 新增 | 移除 |
|---|---|---|
| Global API | 80 | 18 |
| Widgets | 2 | 1 |
| Events | 12 | 1 |
| CVars | 54 | 25 |

- 定位：12.0.0 上线后滚动修正，无 narrative 重大变更叙述。
- 新增 `Deprecated_12_0_1.lua`。

### 12.0.5（TOC 120005）

原始文档：`_3-5_API_changes_Patch1205.md`

| 类别 | 新增 | 移除 |
|---|---|---|
| Global API | 78 | 19 |
| ScriptObjects | 60 | 6 |
| Widgets | 11 | 0 |
| Events | 12 | 1 |
| CVars | 10 | 19 |

关键变更（叙述章节）：

- **Lua 数字/时长格式化**：新增 `AbbreviatedNumberFormatter` / `NumericRuleFormatter` / `SecondsFormatter`（可接受 secret 数值）；`Cooldown:SetCountdownFormatter(formatter)`、`Cooldown:SetCountdownMillisecondsThreshold(seconds)`；充能类时长 API 在满充能时返回零跨度时长对象（视为已结束）；时长构造 API 新增 `ignoreGCD` 参数。
- **光环数据**：`AuraData` 的 `isHelpful` / `isHarmful` / `isRaid` / `isNameplateOnly` / `isFromPlayerOrPlayerPet` 不再是 secret；`SecureAuraHeaderTemplate` 中永久光环排在长时长光环之后；光环 instance ID 在进入遭遇战/M+/PvP 时重新随机化。
- **Unit 限制**：见速览第 6 条；nameplate 类 unit token API 不再接受 party/raid/target-of-target token。
- **Secrets**：文档新增 Predicates 表描述各 API 限制；`Ambiguate` 接受 secret；字符串格式化对 secret 字符串不应用域宽修饰符；玩家属性 API 在光环为 secret 时返回 secret；**新增 `table.freeze` / `table.isfrozen`**。
- **Widget**：`FontString:Get/SetSmoothScaling`。
- **事件执行**：`PLAYER_LOGOUT` / `ADDONS_UNLOADING` 期间不再受插件执行节流限制。
- **其他**：`GetRaidRosterInfo` 名字未缓存时返回 "Unknown"；`IsInInstance` 在 delve 修复。

### 12.0.7（TOC 120007）— Revelations 内容更新

原始文档：`_3-5_API_changes_Patch1207.md`

- Global API：35 增 / 17 删（其余分类数量见原文）。
- **TOC 首行注释 Bug**（见速览第 5 条）。
- `AuraFilters` 移除 `IMPORTANT`。
- 废弃（12.0.7 批次）：`C_ClickBindings.MakeModifiers` → `MakeModifiers`、`GetMerchantCurrencies` → `C_MerchantFrame.GetMerchantCurrencies`、`BNInviteFriend` → `C_BattleNet.InviteFriend`、`ConfirmReadyCheck` / `DoReadyCheck` / `PromoteToLeader` 等 8 个队伍全局 → `C_PartyInfo.*`。

### 12.1.0（TOC 120100）— Curse of Ula'tek 内容更新

原始文档：`_3-5_API_changes_Patch1210.md`

| 类别 | 新增 | 移除 |
|---|---|---|
| Global API | 145 | 19 |
| FrameXML | 337 | 124 |
| ScriptObjects | 8 | 0 |
| Widgets | 45 | 0 |
| Events | 43 | 2 |
| CVars | 23 | 5 |

关键变更：

- **光环体系第一步**：新增 intrinsic 框架 `AuraContainer` / `AuraButton`；官方蓝帖明确——提供「过滤显示」API 让插件自定义展示光环但不暴露底层信息，**现有显示光环的插件需要迁移**。
- **SVG**：`VectorGraphics` 对象类型。
- **`UIParentLoadAddOn` → `LoadAddOnWithErrorHandling`**；`CanAccessObject` → `FrameScriptObject:CanBeAccessedInContext`。
- **`getglobal` / `setglobal` 废弃**。
- `autoLootDefault`（自动拾取）改为账号级设置。
- 废弃（12.1.0 批次）：`getglobal` / `setglobal`；`BNSendVerifiedBattleTagInvite` → `C_BattleNet.SendVerifiedBattleNetFriendInvite`；`BNGetFriendInviteInfo` → `C_BattleNet.GetFriendInviteInfo`； housing 相关废弃见 `Deprecated_Housing.lua`。

### 12.1.5（TOC 120105）— 当前收录的最新版本

原始文档：`_3-5_API_changes_Patch1215.md`

| 类别 | 新增 | 移除 |
|---|---|---|
| Global API | 82 | 4 |
| FrameXML | 29 | 15 |
| ScriptObjects | 30 | 0 |
| Widgets | 2 | 0 |
| Events | 1 | 0 |
| CVars | 12 | 0 |

关键变更：

- **移除全部 `Blizzard_Deprecated*` 插件及其全局回退（本次对插件代码的主要破坏源）**，见第三节表 2。Global API 层面直接移除的 4 个：`C_PvP.GetRandomTrainingGroundRewards` / `HasRandomTrainingGroundWinToday` / `JoinRandomTrainingGroundBattleground`、`C_TableUtil.FindIndexedMismatch`。
- **原生 Lua 工具函数**（旧别名保留，不断裂）：`math.clamp` / `saturate` / `round` / `lerp` / `normalize` / `sign` / `remap` / `wrap` / `isfinite` / `isnan` / `isinf`；`string.contains` / `startswith` / `endswith` / `ltrim` / `rtrim`；`table.contains` / `indexof` / `isempty` / `keys` / `values` / `removevalue` / `removeunordered`；全局 `Clamp` / `CountTable` / `GetKeysArray` / `Lerp` / `Round` / `tContains` / `tDeleteItem` / `tIndexOf` / `tUnorderedRemove` 等。
- **光环容器扩展**：`SetCasterName`、Pandemic 动画触发（Enter/Active/Leave）、Forbidden Aspects `QueryAnimationProgress` / `AddAnimations`、`SetAuraGroupEnabled` / `SetAuraSlotEnabled` / `SetItemEnchantmentEnabled` / `SetEditModePreviewEnabled`、`minApplications`；光环 tooltip 可显示施法者（CVar `tooltipShowAuraCasterNames`）。
- **安全**：受保护 cooldown frame 的 `SetCooldown` / `Clear` 不可从污染代码调用；`GetArenaOpponentSpec` 返回 secret；damage meter `sourceGUID` 在身份 secret 时为 secret；新增 `UnitFrameUtil` 库（`UpdateUnitPvPIndicator`、`UpdateUnitFrameRoleIcon` 等，均接受可选 `textureMap`）。
- **新命名空间/工具**：`C_Weather`、`C_Intl`（`GetSortKey`、`FindStringMatches` / `FindBreaks` 返回 1-based 索引、接受 secret 参数）、`C_Timer.NewTimedSignalMap` / `TimerUtil.CreateTimedSignalCallbackMap`、`CreateFrameWithOptions`、`ScriptRegion:SetRoundLayoutToNearestPixel` / `PixelUtil.SetRoundLayoutToNearestPixelRecursively`。
- **签名变更（向后兼容）**：`GetPlayerInfoByGUID` 额外返回 level；`C_ClassColor.GetClassColor(color, tintColor?)`；`C_UnitAuras.AddAuraSound(soundKit, throttleSeconds?)`（上限 5 秒）。
- **行为变更**：`nameplateMotionSpeed` / `nameplateBottomInset` / `nameplateTopInset` 三个 CVar 恢复；`C_Intl.GetSortKey` 空串 + `CollationStrength.Primary` 不再返回 nil。

---

## 三、全局函数 → C_* 迁移对照速查

### 表 1：12.0.0 移除的 11.x 废弃全局（引用即报 nil 错误）

| 旧全局 | 新 API | 废弃批次 |
|---|---|---|
| `GetSpellInfo` | `C_Spell.GetSpellInfo` | 11.0.0 |
| `GetSpellCooldown` | `C_Spell.GetSpellCooldown` | 11.0.0 |
| `GetSpellTexture` | `C_Spell.GetSpellTexture` | 11.0.0 |
| `GetSpellCharges` | `C_Spell.GetSpellCharges` | 11.0.0 |
| `GetSpellDescription` | `C_Spell.GetSpellDescription` | 11.0.0 |
| `IsUsableSpell` | `C_Spell.IsSpellUsable` | 11.0.0 |
| `GetNumSpellTabs` | `C_SpellBook.GetNumSpellBookSkillLines` | 11.0.0 |
| `GetSpellTabInfo` | `C_SpellBook.GetSpellBookSkillLineInfo` | 11.0.0 |
| `GetSpellBookItemName` | `C_SpellBook.GetSpellBookItemName` | 11.0.0 |
| `GetSpellCount` | `C_Spell.GetSpellCastCount` | 11.0.0 |
| `C_TaskQuest.GetQuestsForPlayerByMapID` | `C_TaskQuest.GetQuestsOnMap` | 11.0.5 |
| `GetMerchantItemInfo` | `C_MerchantFrame.GetItemInfo` | 11.0.5 |
| `C_ChallengeMode.GetCompletionInfo` | `C_ChallengeMode.GetChallengeCompletionInfo` | 11.0.5 |
| `C_QuestLog.IsLegendaryQuest` | `C_QuestInfoSystem.GetQuestClassification` | 11.0.7 |
| `C_QuestLog.IsQuestRepeatableType` | `C_QuestLog.IsRepeatableQuest` | 11.0.7 |
| `ConsolePrint` | `C_Log.LogMessage` | 11.1.5 |
| `message` | `SetBasicMessageDialogText` | 11.1.5 |
| `IsSpellOverlayed` | `C_SpellActivationOverlay.IsSpellOverlayed` | 11.2.0 |
| `IsArtifactRelicItem` | `C_ItemSocketInfo.IsArtifactRelicItem` | 11.2.5 |

### 表 2：12.1.5 移除的 `Blizzard_Deprecated*` 全局回退（引用即报 nil 错误）

| 旧全局 | 新 API | 所在废弃模块 |
|---|---|---|
| `GetItemInfo` | `C_Item.GetItemInfo` | DeprecatedItemScript |
| `GetItemIcon` | `C_Item.GetItemIconByID` | DeprecatedItemScript |
| `GetItemQualityColor` | `C_Item.GetItemQualityColor` | DeprecatedItemScript |
| `GetItemInfoInstant` | `C_Item.GetItemInfoInstant` | DeprecatedItemScript |
| `GetItemSpell` | `C_Item.GetItemSpell` | DeprecatedItemScript |
| `GetItemCount` | `C_Item.GetItemCount` | DeprecatedItemScript |
| `GetItemCooldown` | `C_Item.GetItemCooldown` | DeprecatedItemScript |
| `IsUsableItem` | `C_Item.IsUsableItem` | DeprecatedItemScript |
| `IsEquippableItem` | `C_Item.IsEquipableItem` | DeprecatedItemScript |
| `IsEquippedItem` | `C_Item.IsEquippedItem` | DeprecatedItemScript |
| `IsEquippedItemType` | `C_Item.IsEquippedItemType` | DeprecatedItemScript |
| `GetDetailedItemLevelInfo` | `C_Item.GetDetailedItemLevelInfo` | DeprecatedItemScript |
| `GetItemClassInfo` | `C_Item.GetItemClassInfo` | DeprecatedItemScript |
| `GetItemSubClassInfo` | `C_Item.GetItemSubClassInfo` | DeprecatedItemScript |
| `EquipItemByName` | `C_Item.EquipItemByName` | DeprecatedItemScript |
| `UseItemByName` | `C_Item.UseItemByName` | DeprecatedItemScript |
| `ItemHasRange` / `IsItemInRange` | `C_Item.ItemHasRange` / `C_Item.IsItemInRange` | DeprecatedItemScript |
| `PickupItem` | `C_Item.PickupItem` | DeprecatedItemScript |
| `GetCoinIcon` / `GetCoinText` / `GetCoinTextureString` | `C_CurrencyInfo.GetCoinIcon` / `GetCoinText` / `GetCoinTextureString` | DeprecatedCurrencyScript |
| `GetZonePVPInfo` | `C_PvP.GetZonePVPInfo` | DeprecatedPvpScript |
| `TogglePVP` / `SetPVP` | `C_PvP.TogglePVP` / `C_PvP.SetPVP` | DeprecatedPvpScript |
| `IsSubZonePVPPOI` | `C_PvP.IsSubZonePVPPOI` | DeprecatedPvpScript |
| `GetAutoCompleteResults` 等 4 个 | `C_AutoComplete.*` | 12.0.5 批次 |
| `ConfirmReadyCheck` / `DoReadyCheck` / `PromoteToLeader` 等 8 个 | `C_PartyInfo.*` | 12.0.7 批次 |
| `BNInviteFriend` / `BNSendVerifiedBattleTagInvite` / `BNGetFriendInviteInfo` | `C_BattleNet.*` | 12.0.7 / 12.1.0 批次 |
| `PetAssistMode` / `GetPetTalentTree` | `C_PetInfo.PetAssistMode` / `GetPetTalentTree` | DeprecatedPetInfo |
| `PlayVocalErrorSoundID` | `C_Sound.PlayVocalErrorSound` | DeprecatedSoundScript |
| `PickupTradeMoney` | `C_TradeInfo.PickupTradeMoney` | DeprecatedTradeInfo |

> 完整清单（含 socket、LFG、glue 等）以 `_3-5_API_changes_Patch1215.md`「Deprecated API」章节为准。

---

### 12.1.7（TOC 120107）

来源：warcraft.wiki.gg《Patch 12.1.7/API changes》（用户 2026-12-03 提供网址，在线查阅；本地 `z-ref_wow-dev-doc/` 尚无对应提取文件，后续按约定补齐）。

- **TOC：`120107`**（EUI 10.0.7 的 `EllesmereUIMinimap.toc:1` 已含 `120107`）。
- **GUID 混淆化**：cast / creature / vehicle / pet / game object 的 GUID 中 server ID 与 spawn ID 段替换为混淆值；仅在当前客户端会话稳定唯一，跨客户端不可比、重启后不可持久化。GUID 字符串格式不变。（未来 build 生效）
- **TOC 指令不再展开变量**：如 `[Game]` / `[Family]` 变量所在行被整体跳过；含条件表达式的指令（如 `[AllowLoadGameType ...]`）继续正常。
- **本插件影响评估**：无 `C_*` API 移除或签名变化；`MinimapBackdrop.ExternalEventURLButton` 的「活动」按钮隐藏采用 `UnregisterAllEvents()` + `btn.UpdateTransform = function() end` + `Hide()`（掐断 `EXTERNAL_EVENT_URL_CHANGED` 与 `Minimap.OnScaleUpdated` EventRegistry 回调），属于 widget 事件处理，不受本节变更影响。

---

## 四、使用与更新约定

1. **查证顺序**：先查本文档速览/对照表 → 再查 `_1-1_Main.md`（API 系统索引）→ 再查分类文档（Widget / Events / CVars）→ 最后查具体 patch 变更文件确认版本行为。
2. **新补丁发布后**：从 warcraft.wiki.gg 提取对应《Patch x.x/API changes》页存为 `_3-5_API_changes_PatchXXXX.md`，按本文件格式在「逐版本明细」末尾追加小节、更新速览与对照表、更新顶部「当前收录至 / 客户端目标版本」行；**不改名、不新建版本专属文档**。
3. **同类情况要全量更新**：新增补丁后，除追加小节外，还需检索本文档中所有指向旧「最新版本 / 目标版本」的表述并同步更新，避免遗漏。
4. 只读目录约定：`z-ref_wow-dev-doc/` 为只读源，本文档与其余整理产物一律写入 `_docs/`。
