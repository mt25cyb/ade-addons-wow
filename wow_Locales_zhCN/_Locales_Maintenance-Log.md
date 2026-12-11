# 本地化维护日志

> 记录日期化的插件更新/重装复查操作；长期机制与当前状态见对应插件文档。

## 2026-11-17

- `zhcn_check_versions.py` 全量核对：除下述两例外全部 MATCH。
- **Fitter 2.12.3 → 2.13.0**：补 4 条新增（坐下活动），403=403，已同步。见 [`_Locales_Fitter.md`](_Locales_Fitter.md)。
- **MapPinEnhanced / MouseoverActionSettings / Retrace_LocalesPatch**：重装被抹，sync 恢复。见 [`_Locales_MapPinEnhanced.md`](_Locales_MapPinEnhanced.md)、[`_Locales_MouseoverActionSettings.md`](_Locales_MouseoverActionSettings.md)、[`_Locales_Patches.md`](_Locales_Patches.md)。
- 新登记 **CooldownManagerCentered**。见 [`_Locales_CooldownManagerCentered.md`](_Locales_CooldownManagerCentered.md)。
- 其余（QuestPrism / ReputationGuide / Krowi 元成就 / MinimalArchaeology / TLDRMissions / VanasKoS / Altoholic + DataStore 17 模块）全部 EQUAL。

## 2026-12-07

- `zhcn_check_versions.py` 发现 5 个插件版本升高：ItemEra `3.1.0 → 3.1.1`、MinimalArchaeology `12.1.3 → 12.1.5`、CooldownManagerCentered `6.0.0 → 6.0.1`、VanasKoS `12.1.5.1 → 12.1.5.3`、TLDRMissions `12.1-003 → 12.1-004`（主 TOC 仍无版本号，按分客户端 TOC 判断）。
- `zhcn_sync.py --dry-run` 发现 7 个插件的 zhCN 被上游重装覆盖：上述 5 个 + MapPinEnhanced（版本未变）+ MouseoverActionSettings（版本未变）；VanasKoS 15 个语言文件全部被抹。
- `zhcn_diff_keys.py` 对 7 个插件逐一核对：全部 0 缺失。VanasKoS 的 34 条「多余」是 AceLocale 已知预期（见 [`_Locales_Localization-Pitfalls.md`](_Locales_Localization-Pitfalls.md)），未删除。因此只更新版本头并回同步，不补键、不删键。
- 已逐个执行 `zhcn_sync.py --plugin <名>` 回同步；`zhcn_check_versions.py` 的基线已同步更新（含 VanasKoS 的 `BASELINE_OVERRIDE`）。
- Retrace 补丁目录在镜像中缺失（`PATCH->NEW`），未擅自重新落盘；若确认要恢复，执行 `zhcn_sync.py --plugin Retrace_LocalesPatch`。
- 未安装插件（ParchmentReader / RCT / QuestPrism / AuctionMaster / BBF / BBP / TipTac 三件套 / Fitter / EmberLedger）按规则跳过。

## 2026-12-09

- `zhcn_check_versions.py` 发现 **ItemEra 3.1.1 → 3.1.2**（唯一版本升高项，其余已安装插件全 MATCH）。`zhcn_sync.py --dry-run` 报 `ItemEra [SYNC->OVERWRITE]`——镜像 `Locales/zhCN.lua` 被上游重装覆盖。
- ItemEra 3.1.2 上游 CHANGELOG 仅「weekly sync」数据更新（retail 12.1.7 / xptr 12.2.0 / forever 1.60.1，试剂数据变化），文案无新增：enUS 95 / zhCN 95、缺失 0 / 多余 0。主档版本头 bump 至 3.1.2 后回同步；check_versions MATCH、dry-run EQUAL。
- 同日再度更新 3.1.2 → 3.1.3：Baganator 下拉框锚点 bugfix，无文案变动；95 键不变，版本头 bump 并回同步。
- 同日第三次更新 3.1.3 → 3.2.1（跨 3.2.0）：这次有实际文案新增——enUS 102 / zhCN 95，缺 7 键（`SPELL_REAGENT` + 6 条 `SETTINGS_*SPELL_REAGENT*`）。读 enUS 原文、`Settings.lua:268-291` 与 `Utils.lua:441` 语境后自译补齐：tooltip 标签「法术:」、设置页「职业法术施法材料」分组与 3 个开关的名称/说明。主档 bump 至 3.2.1，回同步；diff 102/102 零缺失、check_versions MATCH、dry-run EQUAL。
- 术语补记：从 wowhead CN `spell=546` 确认「水上行走」（同页写明施法材料为鱼油）、`item=17058` 确认「鱼油」（繁体页与简体数据库交叉印证）；两条以 `source=wowhead` 入 `wow_dict`，并补 `term/Reagent → 施法材料`。三项均 `status=confirmed`。
- E 类项目单独核查（均不走 `zhcn_sync.py`）：
  - GoodRange v0.13.0：成果目录与镜像 `diff -rq` EQUAL，`GoodRange_verify.py` 六项全过。
  - CompassHUD：成果目录内全部改造文件与镜像逐字节一致，无需动作。
  - BattlePetBreedID：成果目录与镜像 `diff -rq` EQUAL，无需动作。
  - Kemayo HandyNotes：上游 v177 大规模重构并重命名，新版本改为标准 A 类且上游自带完整 zhCN；旧 E 类成果（v13–v112）不适用，本项目不覆盖上游自带 zhCN。后续若要维护 v177，应按 A 类重新登记主档与 sync 落点（待用户确认）。
- Retrace 补丁目录仍缺失（`PATCH->NEW`），但目标插件 Retrace 也已卸载，按规则不恢复落盘。
- 未安装插件（ParchmentReader / RCT / QuestPrism / AuctionMaster / BBF / BBP / TipTac 三件套 / Fitter / EmberLedger）按规则跳过。

## 2026-12-12

- `zhcn_check_versions.py` 全量核对：已安装插件中唯一版本异常是 **CooldownManagerCentered 6.0.1 → 6.1.0**；其余输出只有未安装插件跳过，无已安装插件版本不一致。
- `zhcn_sync.py --dry-run` 报 `CooldownManagerCentered [SYNC->OVERWRITE]`——镜像 `locales/zhCN.lua` 被上游重装覆盖（首行版本头丢失，`闹钟1` 等译文回到上游格式）。
- `zhcn_diff_keys.py --addon CooldownManagerCentered` 核对 enUS 527 / zhCN 527、缺失 0 / 多余 0、值相同 1；同值项为刻意保留的 `Slug`。上游 `CHANGELOG.md:3-13` 是 WilduEditModeLib v3、布局/战斗处理、颜色回调与重构兼容更新，未见新增可本地化文案，因此只 bump 版本头并回同步，不新增译条。
- 主档首行改为 6.1.0，执行 `zhcn_sync.py --plugin CooldownManagerCentered` 回同步；check_versions MATCH、插件 dry-run EQUAL、diff_keys 仍 527/527 零缺失。
- 全量 dry-run 复跑后不再有 `OVERWRITE/MISSING`；剩余 `[NO_LOCALE] Altoholic/DataStore_Talents_zhCN.lua` 按既有说明保留备查，`Retrace_LocalesPatch` 三个文件仍为 `PATCH->NEW`，但目标插件未安装，按规则不落盘。
