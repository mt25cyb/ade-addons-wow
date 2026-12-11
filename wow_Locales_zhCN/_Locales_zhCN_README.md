# wow_Locales_zhCN — 简体中文本地化子项目

为「已内置多语言机制、但简体中文（zhCN）不完整」的魔兽世界插件制作并维护简体中文语言包。本子项目的产出**只是语言文件或必要的语言机制补丁**，不修改插件业务逻辑；契合插件既有机制即可被自动加载。

> ⚠ **只读镜像的唯一例外**：本工作区的 `z-ref_*` 目录一律只读，但 `z-ref_retail_Interface_AddOns\`（游戏端实际加载的插件镜像）是本子项目**唯一**的写入例外——语言文件按「同步规则」落入镜像中的目标插件目录。该例外**仅适用于本子项目**，勿套用到工作区内任何其他项目。

## 1. 适用类型

| 类型 | 多语言机制 | zhCN 缺失表现 | 处理方式 |
|---|---|---|---|
| **A · 每语言独立文件** | 每种语言一个文件（如 `Locales/xxXX.lua`），由 `.toc` 或 `locale.xml` 显式加载 | ① 完全没有 `zhCN.lua`；② 已有但部分 key 缺失 / 大量 value 仍为英文 | ① 新建并登记清单；② 对照英文基准补全并覆盖原文件 |
| **B · 单文件集中多语言** | 所有语言写在同一个文件里（含 AceLocale 同文件多语种分段），zhCN 往往靠回退显示英文 | zhCN 表 / 段不存在或严重残缺 | 在该文件内补全 zhCN 表 / 段，整体覆盖同步该文件 |
| **D · 外挂劫持补丁** | 插件硬编码英文、无任何多语言机制，且不便修改源文件 | 全部英文 | 做独立外挂插件运行时劫持 `SetText` 整串替换；方法见 [`_Locales_External-Locale-Patch-Handbook.md`](_Locales_External-Locale-Patch-Handbook.md) |
| **E · 源码级自建多语言改造** | 插件硬编码英文，且外挂补丁覆盖不全（如 AceGUI 组件内文本） | 全部英文 | 源码内包 `L["<英文原文>"]` + 全局语言表缺键回退；产物含源码改动，**不适用 zhcn_sync 同步流程** |
| *（预留）C · 框架式 locale* | 使用 Ace3 / LibStub / 注册式 locale 表等 | 取决于具体框架 | 按框架约定写入对应 locale 表，必要时注册 |

判断方法：有 `Locales/` 且内含 `enUS.lua` / `deDE.lua` 的多为 A 类；只有一个 `Localization.lua` 或同文件内多语种分段的为 B 类；完全没有语言文件/目录、文案硬编码在 `SetText` / `AddLine` 调用里的为 D 类候选（判定前先确认控件是标准类型、且有可识别锚点或可从插件表取到根帧引用）。AceConfig/AceGUI 运行时构建的界面，优先按 E 类源码改造处理。

## 2. 语言文件规范

每个补充语言文件的**第一行**必须写明「插件名 + 版本号 + 基准语言版本」：

```
-- ReputationGuide full-1.6.0-release · zhCN 本地化（基准 enUS full-1.6.0-release）
```

格式：`-- <插件名> <版本号> · zhCN 本地化（基准 enUS <版本号>）`。

- 插件 TOC 本无版本号时：`-- <插件名> · zhCN 本地化（基准 enUS；该插件 TOC 无版本号）`。
- AceLocale 分段套件无独立首行版本头时，基线版本登记在 `_tools/zhcn_check_versions.py` 的 `BASELINE_OVERRIDE`。
- 版本头括号内不得附加说明；附加信息放次行，否则 `zhcn_check_versions.py` 正则不识别。
- 语言文件每行一个 key，key/value 尽量同行；多行长文本用 `[[...]]`，跨行赋值需能被工具折叠。
- 用户可见文本走语言表；命令字面量、宏名、API 名、内部存档键、枚举值、字体路径不翻译。

## 3. 目录与命名

- 本目录（`wow_Locales_zhCN/`）是简体中文语言文件的**主仓库**。
- **A 类**：根目录下一个插件一个文件，命名 `{插件文件夹名}_zhCN.lua`。
- **B 类**：建套件子目录镜像插件本身结构，文件名与游戏端一致，同步时整体覆盖。
- **D 类**：主仓库保存于 `Patches/<TARGET>_LocalesPatch/`，每个补丁一个整插件目录；安装 = 整目录镜像进 AddOns 根。
- **E 类**：成果目录为可覆盖的完整插件目录，词条主档与构建/校验脚本同目录维护。
- 工具脚本在仓库根 `_tools/`；zhCN 相关脚本统一 `zhcn_` 前缀。
- 插件维护文档、通用指南、日期化复查记录与停更归档均直接放在本目录根下；文档名见插件索引与维护资料。

## 4. 工具脚本

| 脚本 | 用途 |
|---|---|
| `_tools/zhcn_sync.py` | 把子项目语言文件同步进镜像。默认同步所有不一致文件；`--dry-run` 只报告；`--plugin <名>` 指定插件；`--list` 列出登记表。`ADDONS` 登记文件级落点（`UNINSTALLED` / `NO_LOCALE`），`PATCHES` 登记 D 类补丁整目录。 |
| `_tools/zhcn_check_versions.py` | 语言文件首行版本头 vs 镜像 TOC `## Version:` 的基线核对；版本升高 = 插件已更新，需对照 enUS 复查。支持标准版本头与套件旧式头 `-- <名> <版本> (zhCN 汉化 / Ade)`。 |
| `_tools/zhcn_diff_keys.py` | enUS ↔ zhCN key 齐平比对（缺失 / 多余 / 值相同）。支持方括号型、点号型、多行长括号字符串、跨行赋值、AceLocale 同文件分段；enUS 基准支持常规文件、`list`（字符串清单表）、`scan`（扫源码 `L[...]` 调用点）。 |
| `_tools/GoodRange_build.py` / `_tools/GoodRange_verify.py` | E 类 GoodRange 专用：从上游源码 + 主档重建完整改造插件，并校验语法、key 齐平、译文覆盖、加载序、版本头。 |
| `_tools/BattlePetBreedID_build.py` / `_tools/BattlePetBreedID_verify.py` | E 类 BattlePetBreedID 专用：从主档生成 `BPBIDLocale.lua`，逐条断言锚点命中数并做残留校验。 |
| `_tools/_kemayo_*.py` | Kemayo HandyNotes 系列专用：提取、简转繁、构建、校验。 |
| `_tools/CompassHUD_zhCN_Locations-apply.ps1` | CompassHUD 一键应用：核对版本 → 主档刷新成果目录 → 整体覆盖 → 哨兵行核验。 |

词典库工具在 `_tools/wow_dict/`；术语规范与用法见 [`../_docs/Localization-Terminology-Workflow.md`](../_docs/Localization-Terminology-Workflow.md) §四。本子项目脚本一律 `zhcn_` 前缀，勿混用。

新增插件时的登记点：三个通用脚本的登记表（sync `ADDONS` / `PATCHES` / `TABLE_INJECT`、check_versions `HEADER_FILES` / `BASELINE_OVERRIDE`、diff_keys `ADDONS` / `SEGMENT_FILES`）+ 本 README 插件索引 + 对应插件文档。

## 5. 同步规则

游戏插件目录通过软链接映射到本项目内的 `z-ref_retail_Interface_AddOns\`（对应 `{游戏安装目录}\_retail_\Interface\AddOns\`）。同步规则：

1. **保存位置**：放到目标插件目录下与其他语言文件相同的位置。A 类多为 `插件目录/Locales/zhCN.lua`，以插件实际目录为准；B 类整体覆盖其多语言单文件。
2. **注册清单**：
   - A-①（新建 zhCN）：在 `.toc` 或 `locale.xml` 的其他语言文件加载行附近追加 `zhCN.lua` 加载行；不为 TOC 追加多语言元数据（如 `## Title-zhCN` / `## Notes-zhCN`）。
   - A-②（已有 zhCN）：清单已登记，无需改动，直接覆盖文件。
   - B 类：zhCN 表写在文件内部，清单无需改；用项目文件整体覆盖游戏对应文件。
   - D 类：补丁本身是独立插件，主仓库保存于 `Patches/`；安装 = 整目录镜像进 `z-ref_retail_Interface_AddOns\<TARGET>_LocalesPatch\`。
   - E 类：按各插件文档的构建/应用流程落盘，不走通用 sync。
3. **无对应插件则跳过**：镜像中不存在该插件目录时不做任何改动（报 `UNINSTALLED`）；插件在但上游无本地化机制时报 `NO_LOCALE`。
4. **只同步最近更新者**：每次只把本次改动过的语言文件同步到游戏目录，不批量重刷全部（`zhcn_sync.py --plugin <名>`）。
5. **更新 / 重装插件后必须重新同步**：游戏解压插件会用原版文件覆盖镜像，我们同步的 zhCN 会一并被抹掉；重装或更新任何插件后，跑一遍 `zhcn_sync.py`。

## 6. 工作流程

1. 判断插件属于 A / B / D / E 类（看语言文件组织方式；硬编码英文 → D 类外挂补丁或 E 类源码改造）。
2. 在本目录新建 / 更新对应项目文件（`{插件}_zhCN.lua`、套件子目录镜像文件，或 `Patches/` 下的补丁插件）。
3. 按「同步规则」用 `_tools/zhcn_sync.py` 复制到镜像对应插件目录；A-① 补加载清单；B 类整体覆盖单文件；D 类整目录复制补丁插件。
4. 跑 `_tools/zhcn_diff_keys.py` 确认 key 齐平、`_tools/zhcn_check_versions.py` 确认版本基线；术语核实走 [`../_docs/Localization-Terminology-Workflow.md`](../_docs/Localization-Terminology-Workflow.md) 与 `_tools/wow_dict`。
5. 进游戏重载（`/reload`）验证中文生效；重装/更新后重新检查覆盖并回同步。

## 7. 插件索引

> 机制一句话；版本、键数、术语、历史、校验命令全部在对应文档中。共享机制的套件按插件逐行列，链接到同一文档的对应锚点。

### A 类

| 插件 | 机制 | 文档 |
|---|---|---|
| `MapPinEnhanced` | A-② Phanx 覆盖层；`locales/zhCN.lua`；metatable 回退 key | [维护文档](_Locales_MapPinEnhanced.md) |
| `ParchmentReader` | A-① 自建 RegisterLocale + `supportedLocales` 白名单；5 个 TOC 登记 | [维护文档](_Locales_ParchmentReader.md) |
| `RCT` | A-① AceLocale-3.0；`Locale/zhCN.lua`；TOC 已登记 | [维护文档](_Locales_RCT.md) |
| `Prat-3.0` | A-② `PRAT_L` 全局共享表；`locales/zhCN.lua` | [维护文档](_Locales_Prat-3.0.md) |
| `QuestPrism` | A-① 全局共享表点号赋值；`Locales/zhCN.lua`；须在 enUS 后加载 | [维护文档](_Locales_QuestPrism.md) |
| `ReputationGuide` | A-② `REP_TXT` 全局赋值；`locales/zhCN.lua`；8 个 TOC | [维护文档](_Locales_ReputationGuide.md) |
| `Krowi_AchievementFilter_Khamuls_ExpMetaAchievementFilter` | A-① AceLocale；`Localization/zhCN.lua` | [维护文档](_Locales_Krowi-AchievementFilter.md) |
| `MinimalArchaeology` | A-① AceLocale；`addon/locales/ZhCN.lua`（首字母大写） | [维护文档](_Locales_MinimalArchaeology.md) |
| `MouseoverActionSettings` | A-①；`Locales/zhCN.lua`；TOC 无版本号 | [维护文档](_Locales_MouseoverActionSettings.md) |
| `TLDRMissions` | A 类已有 zhCN；`Locales/zhcn.lua`（全小写） | [维护文档](_Locales_TLDRMissions.md) |
| `Fitter` | A-② 覆盖层；`Locales/zhCN.lua`；enUS 为 list | [维护文档](_Locales_Fitter.md) |
| `AuctionMaster` | A-① 自研 Locale 注册表；`src/locale/zhCN.lua` + TOC 行 | [维护文档](_Locales_AuctionMaster.md) |
| `CooldownManagerCentered` | A-② AceLocale 覆盖层；`locales/zhCN.lua` | [维护文档](_Locales_CooldownManagerCentered.md) |
| `ItemEra` | A-② AceLocale；`Locales/zhCN.lua` | [维护文档](_Locales_ItemEra.md) |
| `WorldQuestHub` | A-① AceLocale；`Locales/zhCN.lua` + TOC 行 | [维护文档](_Locales_WorldQuestHub.md) |
| `ForeverPetsRetail` | A-② 自建 RegisterLocale；`Locale_zhCN.lua` | [维护文档](_Locales_ForeverPetsRetail.md) |

### B 类

| 插件 | 机制 | 文档 |
|---|---|---|
| `VanasKoS` | B 类多文件；15 个 `*_Locale.lua` 内嵌 zhCN 段 | [维护文档](_Locales_VanasKoS.md) |
| `EmberLedger` | B 类整文件；`Localization.lua` 的 `localeOverrides.zhCN` | [维护文档](_Locales_EmberLedger.md) |
| `CraftThis` | B 类三分支 + E 类数据字段；`Localization.lua` + `Data.lua` | [维护文档](_Locales_CraftThis.md) |

### 套件 / 组合

| 插件 | 机制 | 文档 |
|---|---|---|
| `Altoholic` | AddonFactory `SetLocale`；9 模块独立 `Locales/zhCN.lua` | [套件文档](_Locales_Altoholic-DataStore.md#altoholic) |
| `DataStore` | AddonFactory `SetLocale`；8 模块；`DataStore_Talents` 无落点 | [套件文档](_Locales_Altoholic-DataStore.md#datastore) |
| `BetterBlizzFrames` | A-② 官方 zhCN + 受控修正；整文件覆盖 | [套件文档](_Locales_BetterBlizzFrames-Plates.md#betterblizzframes) |
| `BetterBlizzPlates` | A-② 官方 zhCN + 受控修正；整文件覆盖 | [套件文档](_Locales_BetterBlizzFrames-Plates.md#betterblizzplates) |
| `TipTac` | E 类语言机制注入；`TTL` / `TTIRL` / `TTOL` | [套件文档](_Locales_TipTac.md) |
| `TipTacItemRef` | E 类语言机制注入；与 TipTac 共用机制 | [套件文档](_Locales_TipTac.md) |
| `TipTacOptions` | E 类语言机制注入；与 TipTac 共用机制 | [套件文档](_Locales_TipTac.md) |
| `AltViewerLog` | A 类自建注册表 13 个 + ViewerLog_Reput E 类；`ns.locales.zhCN` | [套件文档](_Locales_AltViewerLog-ViewerLog.md) |
| `ViewerLog` | A 类自建注册表 + 1 个 E 类；`ns.locales.zhCN` | [套件文档](_Locales_AltViewerLog-ViewerLog.md) |
| `ChoreTracker` | A 类 AceLocale；主档 + 镜像 `Locales/zhCN.lua` | [套件文档](_Locales_ChoreTracker.md) |
| `ChoreTracker_CaptainTokka` | E 类自建 AceLocale；子插件语言文件 | [套件文档](_Locales_ChoreTracker.md#captaintokka) |

### D 类

| 插件 | 机制 | 文档 |
|---|---|---|
| `Retrace_LocalesPatch` | D 类外挂；`Patches/Retrace_LocalesPatch/` | [补丁文档](_Locales_Patches.md#retrace) |
| `CooldownManagerProfiles_LocalesPatch` | D 类外挂；`Patches/CooldownManagerProfiles_LocalesPatch/` | [补丁文档](_Locales_Patches.md#cooldownmanagerprofiles) |

### E 类

| 插件 | 机制 | 文档 |
|---|---|---|
| `TaxiCatalog` | E 类 `TABLE_INJECT`；`STR/ZH` 表 + `--@@` 行级补丁 | [维护文档](_Locales_TaxiCatalog.md) |
| `Kemayo HandyNotes 系列` | E 类源码级改造；NATIVE 9 + LEGACY 2；语言文件/加载行注入 | [套件文档](_Locales_Kemayo-HandyNotes.md) |
| `BetterBlizzQueue` | E 类语言机制注入；`BBQL`；源码 + TOC 均为成果 | [维护文档](_Locales_BetterBlizzQueue.md) |
| `BattlePetBreedID` | E 类 `internal.L`；`BPBIDLocale.lua` + 主档构建 | [维护文档](_Locales_BattlePetBreedID.md) |
| `CompassHUD` | E 类 `CompassHUDLocale`；源码包裹 + 一键应用脚本 | [维护文档](_Locales_CompassHUD.md) |
| `GoodRange` | E 类 `ns.L` + `zhCN.lua`；构建脚本 | [维护文档](_Locales_GoodRange.md) |

### 已停更

| 插件 | 机制 | 文档 |
|---|---|---|
| `Questwise` | 已停止支持；主档、镜像文件与 TOC 登记均已移除 | [归档说明](_Locales_Questwise.md) |

## 8. 维护资料

- 通用踩坑：[`_Locales_Localization-Pitfalls.md`](_Locales_Localization-Pitfalls.md)
- D 类外挂补丁手册：[`_Locales_External-Locale-Patch-Handbook.md`](_Locales_External-Locale-Patch-Handbook.md)
- 日期化维护日志：[`_Locales_Maintenance-Log.md`](_Locales_Maintenance-Log.md)
- 术语与词典库规范：[`../_docs/Localization-Terminology-Workflow.md`](../_docs/Localization-Terminology-Workflow.md)
