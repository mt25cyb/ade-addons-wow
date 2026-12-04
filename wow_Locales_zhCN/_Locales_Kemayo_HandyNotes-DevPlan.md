# Kemayo HandyNotes 系列简繁本地化子项目开发计划

> 状态：P0–P4 已于 2026-11-30 实施完成；2026-12-04 按官方新版重做并完成校验，同日补入 BC/WotLK 的 `Spirit Healer` 译文；P5 实机验证待用户在游戏内重载后执行。实施产物见 `wow_Locales_zhCN/Kemayo_HandyNotes/`。

## 〇、目标与范围

为 11 个 Kemayo HandyNotes 子插件建立统一的多语言机制，并产出简体中文（zhCN）与繁体中文（zhTW）语言文件。成果作为 `wow_Locales_zhCN/` 下的独立子项目维护，不直接改动 `_temp` 源快照。

2026-12-04 变更：8 个插件收到上游更新，官方 handler 已自带本项目原设计的翻译机制；`HandyNotes_Directions` 按用户指令退出本项目。源码基线改为混合来源（`MIRROR_SOURCES` 决定取镜像还是快照）：

| 插件 | 版本 | 来源 | 插件 | 版本 | 来源 |
|---|---|---|---|---|---|
| `HandyNotes_BattleForAzerothTreasures` | `v47` | 镜像 | `HandyNotes_MistsOfPandariaTreasures` | `v54` | 镜像 |
| `HandyNotes_BurningCrusade` | `v27` | 镜像 | `HandyNotes_ShadowlandsTreasures` | `v102` | 镜像 |
| `HandyNotes_ClassicCataclysm` | `v13` | 镜像 | `HandyNotes_TreasureHunter` | `v51` | 镜像 |
| `HandyNotes_DragonflightTreasures` | `v83` | 镜像 | `HandyNotes_WarWithin` | `v112` | 快照 |
| `HandyNotes_LegionTreasures` | `v57` | 镜像 | `HandyNotes_WrathOfTheLichKing` | `v32` | 镜像（沿用已注入版本） |
| `HandyNotes_MidnightTreasures` | `v74` | 快照 | | | |

不在范围：镜像中名称相近但属于 Xinhuan 的 `HandyNotes_*` 系列（例如 `HandyNotes_BattleForAzeroth`、`HandyNotes_TheWarWithin`）。二者作者、版本号和文件结构均不同：Kemayo BfA 源码 TOC 为 `Author: Kemayo`、`X-Curse-Project-ID: 297435`，镜像 Xinhuan BfA TOC 为 `Version: 174`、无 Kemayo 作者标识。`HandyNotes_Directions` 自本轮起亦不在范围，其镜像目录与官方快照逐字节一致，未写入我方文件。

---

## 一、事实盘点

### 1.1 官方翻译手册确立的两类文本

`9:16:_temp/_Map_Addons_Kemayo/Kemayo_Addons_Contributing_Translations.md` 把文本分为：

- **Interface text**：选项名、菜单、tooltip 行，属于共享 `handler`，一份译文服务所有使用该 handler 的插件。
- **Notes and labels**：地图点的说明与标签，属于各插件自身仓库。

其他硬规则：

- 不翻译生物、物品、法术、区域、成就名；它们是 `{npc:258938}` 一类标记，由客户端替换（`16:16:...md`）。
- 语言文件格式为 `if GetLocale() ~= "xxXX" then return end` + `local _, ns = ...` + `ns.AddTranslations("xxXX", {...})`（`26:35:...md`）；左侧英文必须逐字匹配，空串忽略，英文原文变化则旧译文失配回退英文（`37:41:...md`）。
- 特殊标记必须保留：`{npc/item/spell/area/achievement:id}` 可移动不可译，`{gc:red:...}` 只翻译第二段冒号后的文本，`%s`/`%d` 保留且可用 `%1$s`/`%2$s` 调序（`43:57:...md`）。
- 界面文本键来自 handler 的 `L["..."]`，提取命令见 `60:66:...md`；注释/标签通过游戏内 `/<插件短名>keys` 导出模板后写入插件 `locale/<code>.lua`，并在 TOC 登记加载行（`70:78:...md`）。

### 1.2 12 个插件实际分成四个机制族（三套 handler + 一套 AceLocale）

| 机制族（2026-12-04 起） | 插件 | 实证 |
|---|---|---|
| **NATIVE（官方已具备翻译机制）** | BFA、Midnight、BC、ClassicCataclysm、DragonflightTreasures、LegionTreasures、MistsOfPandariaTreasures、ShadowlandsTreasures、TreasureHunter | 新版 handler 自带 `handler/systems/locale.lua`（`ns.AddTranslations` / `ns.L`）、`handler/locale/frFR.lua`、`handler/localedump.lua`；`handler.xml` 已登记 frFR 与 localedump；`render_string()` 已含 `ns.translate` 分支，界面文本已包 `L["..."]`。上游 CHANGELOG 明确写出 "Translation support for the map button menu, options, and loot tooltips"。 |
| **LEGACY（旧扁平 handler）** | WarWithin、WotLK | 仍无 `systems/` 目录、无 `locale.lua`；`handler.xml` 无语言文件登记。沿用本项目此前的 `locale.lua` / `localedump.lua` / `render_string()` 注入与接口文本包裹补丁。WotLK 镜像目录已含我方此前注入文件，构建保持幂等。 |

历史分类（2026-11-30 首轮实施时）：F1=BFA/Midnight；F2=Classic/Mists/TreasureHunter；F3=BC/DF/Legion/SL/WarWithin/WotLK；F4=Directions。2026-12-04 上游把 F1 的机制下放到原 F2/F3 的 8 个插件，F4 按用户指令退出，故收敛为 NATIVE/LEGACY 两族。手册描述的“共享 handler 一份译文服务所有插件”现已覆盖 9 个插件。

### 1.3 新 handler 的 note/label 自动翻译钩子可用

- `326:345:.../handler/systems/formatting.lua` 定义 `TOKEN` 与 `parse_string()`：把 `{npc:258938:Foo}` 归一为 `{npc:258938}`，剥离名称回退文本，`{gc:...}` 的第三段文本保留。
- `362:379:同文件` 的 `render_string()` 在 `ns.translate` 存在时按 `info.key` 查表，命中则用 `render_translated()` 把标记重新渲染；未命中走原英文。
- `412:415:同文件` 的 `ns.translation_key(s)` 供导出器取得同一个键。
- `8:47:.../handler/localedump.lua` 递归遍历 `ns.points` / `ns.groups` 的 `label` / `note`，函数型文本 `pcall` 求值；`55:74:同文件` 生成语言文件模板；`109:114:同文件` 注册 `/<短名>keys`。
- 因此只要把这套翻译钩子移植到旧 handler，并在 `formatting.lua` 的 `render_string()` 中接入 `ns.translate`，数据文件里的英文 `note`/`label` **无需逐条包 `L[...]`**，可直接由语言文件按原文键命中。

旧 handler 的最小接入点已确认：F3 的 `264:267:.../BurningCrusade/handler/formatting.lua` 只有 `render_string()` 的 token 渲染，没有翻译查询；F2 的 `275:275:.../ClassicCataclysm/handler/systems/formatting.lua` 同样是单一 `render_string()` 入口。两族都适合做“加法式”移植，不必整包替换 handler。

### 1.4 中文现状

- 首轮实施时 12 个插件中只有 Directions 自带 `zhCN.lua` 且严重残缺（4 键 vs enUS 17 键）；2026-12-04 起 Directions 已退出本项目，其 25 条键（17 基础 + 8 设置项）随主档与成果目录一并删除。
- 源码侧 11 个插件无 zhTW 文件；镜像侧经 `--sync` 后 11 个插件均已落盘 `locale/{zhCN,zhTW}.lua` 与 `handler/locale/{zhCN,zhTW}.lua`，TOC 与 `handler.xml` 加载行齐备。
- 镜像中另有 Xinhuan 系列 `HandyNotes_*`，自带 `core/localization/zhCN.lua` / `zhTW.lua`，键体系不同，不能复用。
- 本子项目不走 `zhcn_sync.py`，改用 `_kemayo_build.py --sync` 落盘镜像；实机 `/reload` 验证仍需用户在游戏内执行。哈希基线将镜像同步差异与上游变更区分：与 `plugins/` 成果逐字节一致的差异放行，其余报错。

### 1.5 待翻译规模（静态估算，非最终键数）

首轮估算基于静态脚本；2026-12-04 重做后，以提取器产出的 enUS 键表为唯一权威，最终键数如下（Directions 已移除）：

| 插件 | note/label | 动态片段 | 分组名 | 插件 | note/label | 动态片段 | 分组名 |
|---|---:|---:|---:|---|---:|---:|---:|
| BattleForAzerothTreasures | 169 | 8 | 2 | MistsOfPandariaTreasures | 58 | 0 | 1 |
| MidnightTreasures | 135 | 18 | 3 | ShadowlandsTreasures | 520 | 76 | 23 |
| BurningCrusade | 7 | 0 | 0 | TreasureHunter | 357 | 2 | 2 |
| ClassicCataclysm | 7 | 0 | 0 | WarWithin | 226 | 5 | 7 |
| DragonflightTreasures | 264 | 16 | 11 | WrathOfTheLichKing | 11 | 0 | 0 |
| LegionTreasures | 327 | 2 | 7 | | | | |

合计 **2081 条 note/label + 127 条动态片段 + 56 条分组名 + 107 条界面文本 = 2371 条主档键**。其中 BC/WotLK 各含 1 条按用户确认补入的纯标记 fallback 键 `{npc:6491:Spirit Healer}`（经 `_kemayo_extract.py` 的 `EXTRA_KEYS` 白名单纳入，不推广到数百个同类标记）。

### 1.6 现有工具链边界

- `zhcn_sync.py` / `zhcn_check_versions.py` / `zhcn_diff_keys.py` 的目标全部硬编码为 zhCN；三个脚本全文无 zhTW 处理（例如 `64:71:_tools/zhcn_check_versions.py`、`303:308:_tools/zhcn_diff_keys.py`）。
- `wow_dict` 的 `add` 命令已有 `--zh-tw` 字段（`432:432:_tools/wow_dict/db.py`、`107:107:_tools/wow_dict/main.py`），可作为繁体术语落库入口，但不能替代语言文件生成。
- 现有 README 写的登记点是“三个脚本的登记表”，实际有 6 张表：`ADDONS` / `TABLE_INJECT` / `PATCHES`（sync）、`HEADER_FILES` / `BASELINE_OVERRIDE`（check）、`ADDONS` / `SEGMENT_FILES`（diff）（`64:64:wow_Locales_zhCN/_Locales_zhCN_README.md` 与三脚本实体）。
- 项目已有“不把 zhTW 当译源”的纪律（`721:723:wow_Locales_zhCN/_Locales_zhCN_README.md`）；繁体应从英文键或已审定的简体译文转换后人工校准，不可反向污染简体。

---

## 二、技术路线

### 2.1 推荐路线：E 类源码级改造 + 独立子项目成果目录

不采用 D 类外挂补丁：note/label 由 handler 内部 `render_string()` 渲染，并非统一 `SetText`，外挂只能覆盖局部；项目已有“框架内文本覆盖不全时转 E 类”的教训（`756:756:wow_Locales_zhCN/_Locales_zhCN_README.md`）。

成果目录结构建议：

```text
wow_Locales_zhCN/Kemayo_HandyNotes/
├── _README.md                         # 子项目说明、安装/重装步骤
├── master/
│   ├── interface/zhCN.lua             # 共享 handler 界面文本（按 handler 家族分文件）
│   ├── interface/zhTW.lua
│   └── <AddonName>/zhCN.lua           # 每个插件 note/label 主档
│   └── <AddonName>/zhTW.lua
├── plugins/
│   └── <AddonName>/                   # 改造后完整插件目录，可直接手动安装
└── _tools/
    ├── _kemayo_extract.py             # 从源码静态提取键，模拟 translation_key
    ├── _kemayo_build.py               # 复制源快照 → 应用补丁 → 写入语言文件
    └── _kemayo_verify.py              # 语法/键齐平/标记/占位符/加载清单校验
```

`master/` 是唯一权威，`plugins/` 是由构建脚本生成的安装产物。源快照 `_temp/_Map_Addons_Kemayo/` 只读，不在原地修改。

### 2.2 分插件实施方案

| 族 | 插件 | 方案（2026-12-04 起） |
|---|---|---|
| NATIVE | BFA、Midnight、BC、ClassicCataclysm、DragonflightTreasures、LegionTreasures、MistsOfPandariaTreasures、ShadowlandsTreasures、TreasureHunter | 官方 handler 已自带翻译机制与接口包裹；只新增 `handler/locale/{zhCN,zhTW}.lua` 与插件 `locale/{zhCN,zhTW}.lua`，登记 `handler.xml` 与插件 TOC 加载行，给 `systems/formatting.lua` 补 `local raw = ns.translate(s)` 原文直查；不注入 `locale.lua`、不重包接口文本、不改数据文件。 |
| LEGACY | WarWithin、WotLK | 旧扁平 handler：沿用 F3 补丁，新增 `handler/locale.lua`、`handler/localedump.lua`、`handler/locale/{zhCN,zhTW}.lua`，升级 `handler/formatting.lua` 的 `render_string()`，包裹接口文本与 `GROUP`；WotLK 镜像已含此前注入版本，补丁幂等。 |
| 已移除 | Directions | 不再维护：master 主档、成果目录、enUS 键表、哈希基线、工具链登记与文档引用全部删除；镜像目录未写入我方文件。 |

### 2.3 翻译键与标记规则

1. 界面文本键：从各 handler 的 `L["..."]` 调用点提取，排除注释假键（例如 `31:31:.../handler/systems/locale.lua` 注释里的 `L["Hide %s"]`）。
2. 注释/标签键：优先用游戏内 `/<短名>keys` 导出；静态构建脚本必须复刻 `parse_string()` 的键归一化，且用 `localedump.lua` 的 `pcall` 策略处理函数型文本。
3. 标记保留：`{npc/item/spell/area/achievement:id}` 不译不可删；`{gc:<color>:<text>}` 只译第三段；`%s`/`%d` 与 `%1$s`/`%2$s` 原样保留或按语序重排。
4. 不翻译客户端已有的名称与专名（手册 `16:16:...md`）；确需译的流程名、术语走 `wow_dict`，繁体写入 `--zh-tw` 字段。
5. 简繁关系：先完成并校验简体，再生成繁体候选，最后按暴雪官方繁体术语与标记规则人工复核；不允许从镜像 Xinhuan 的繁体文件套键。

---

## 三、阶段划分

### P0 基线与提取器（不翻译）— 已完成，2026-12-04 重做

- 源码哈希基线 568 条（首轮 536 条 + 镜像同步后落入的语言文件），路径带 `mirror/` / `snapshot/` 前缀，记录 11 个插件的混合来源。
- `_kemayo_extract.py` 按 NATIVE/LEGACY 提取界面文本键、note/label 静态键、动态片段与分组名；`FAMILIES` / `MIRROR_SOURCES` 是范围与来源的唯一登记点。
- 验收：11 个插件全部产出 enUS 键表；同源词（如 DF 的 `Titan Chest`）在 `expect_keys()` 中去重；界面文本 107 键被全部插件覆盖。

### P1 简体主档 — 已完成，2026-12-04 增量更新

- 主档共 2371 条；2026-12-04 官方版重做时新增 Dragonflight 1 条 note、替换 Shadowlands 1 条 note；同日按用户要求补入 BC/WotLK 的 `{npc:6491:Spirit Healer}` → `{npc:6491:灵魂医者}`（繁体 `靈魂醫者`），其余译文保留。
- 术语入库：地图/资料片/成就相关名词走 `wow_dict`，不臆造官方译名；存疑条目留空而不是猜。
- 验收：简繁主档与提取表逐键齐平；标记与占位符校验 0 失败。

### P2 源码级机制改造 — 已完成，2026-12-04 改为 NATIVE/LEGACY 两族

- NATIVE 9 个只注入语言文件、加载行与原文直查；LEGACY 2 个保留完整注入补丁。
- 改动限定为：新增语言文件、新增/修改 `handler.xml` 与 `.toc` 加载行、`formatting.lua` 补丁；不重排数据文件、不改坐标与 ID。
- 验收：11 个成果目录 Lua 语法检查通过；TOC/handler.xml 加载顺序静态检查通过；英文客户端因 `GetLocale()` 守卫仍显示英文。

### P3 繁体主档与成果 — 已完成，2026-12-04 重生成

- 从已校验简体主档重新生成 `master/**/zhTW.lua`，沿用繁体参考命中与术语覆盖。
- 重新运行 `plugins/` 生成，使每个插件同时包含 zhCN/zhTW 语言文件。
- 验收：简繁键一一对应；繁体文件无简体残留术语；标记与占位符零破坏。

### P4 校验与交付 — 已完成，2026-12-04

- `_kemayo_verify.py` 统一执行：Lua 语法、键齐平、标记/占位符、加载清单、构建幂等；镜像同步差异按「与成果逐字节一致」放行，其余视为上游变更。
- `_kemayo_build.py --sync` 把本地化改动写入镜像中已安装的 11 个插件；Midnight 14 个、WarWithin 19 个文件实写，其余插件镜像已含一致内容。
- 更新 `_Locales_zhCN_README.md` 与本计划，记录 11 个插件版本、混合来源、工具链与镜像同步流程。
- 验收：11 个成果目录全部通过校验，578 个产物文件连续构建哈希差异 0；`_temp` 快照未改动；Directions 全部项目产物已删除。

### P5 实机验证（待用户执行）

镜像已安装 11 个插件且本地化文件已同步，请在游戏内验证：

- 中文客户端 `/reload`，逐个打开地图，检查选项/右键菜单/tooltip/notes/labels 是否显示中文。
- 英文客户端把语言文件两处代码临时改 `enUS` 预览，确认英文不受影响，发回前改回。
- 执行 `/battleforazerothtreasureskeys`、`/midnighttreasureskeys` 等导出命令，确认模板与 `master/` 键表一致。
- 验证 `{npc:...}`、`{spell:...}`、`{gc:red:...}` 在游戏内正确替换为名称/颜色，而不是显示成中文误译。
- Directions 不再验证。

---

## 四、验收标准

1. 11 个插件全部具备 zhCN 与 zhTW 语言文件，且 TOC / `handler.xml` 加载清单齐备；镜像同步后逐插件复查通过。
2. 每个插件的界面文本与 note/label 键表均有 enUS 基准，zhCN/zhTW 缺失键为 0；无刻意留空项。
3. 语言文件中所有 `{...}` 标记与 `%s`/`%d`/`%1$s`/`%2$s` 与英文键一致，0 破坏。
4. 不翻译生物、物品、法术、区域、成就名；不把标记内的 ID 当文本翻译。
5. 成果目录 Lua 语法 0 错误；构建脚本重复运行产物一致；`_temp` 快照未被改动；镜像差异只能来自 `--sync` 的本地化改动。
6. 不把 zhTW 当简体中译源，也不从 Xinhuan 镜像繁体文件套键。
7. README 与子项目说明记录版本基线、混合来源、安装/同步步骤、重装重打清单与上游更新流程；Directions 零残留。

## 五、风险与约束

1. **镜像作为源码会被同步污染**：8 个升级插件的权威源码就是镜像，`--sync` 写入后基线哈希会变化；校验器以「与 `plugins/` 成果逐字节一致」放行我方同步，其他差异仍报错。上游再次更新时需先把官方版覆盖到镜像并重跑 `--extract`。⚠ 2026-12-04 实测：在已同步镜像上直接重跑 `--extract` 会把被我方包成 `L[...]` 的 dynamic 片段漏掉（5 个插件 dynamic 归零），**不得用于增量补键**；正确做法是用未受影响的简繁主档恢复 `enUS.json` 的 `dynamic` 列表（并把误分的普通 note 移回 `notes`）。
2. **LEGACY 仅剩 2 个**：WarWithin、WotLK 保留旧注入补丁；WotLK 镜像已含此前注入版本，构建幂等即可，不需要重复打补丁。
3. **繁体质量**：继续走“简体转繁候选 + 人工术语复核”，不直接交付纯机器转换结果。
4. **函数型 note/label**：127 条动态片段已纳入键表并由构建脚本包裹；游戏内 `/keys` 导出若发现遗漏，需回到主档手工补。
5. **多客户端 TOC**：部分插件 TOC 同时包含 retail 与 classic interface 号；改造必须保留 `AllowLoadGameType` 与旧客户端 guard，不能因引入 12.x API 破坏 classic 加载。

---

## 六、已确认决策

### 2026-11-30 首轮

- **技术路线**：采用“最小翻译钩子移植 + 成果目录”。保留旧 handler 主体，只按 F2/F3 文件结构注入 `ns.translate`、`localedump.lua` 与界面文本 `L[...]`；不整包替换 handler，不做 D 类外挂补丁。
- **繁体产出**：采用“简转繁候选 + 人工术语复核”。简体主档先完成并校验，再生成繁体候选，按暴雪官方繁体术语与标记规则逐条复核；术语写入 `wow_dict` 的 `--zh-tw` 字段。
- **交付形态**：以可手动安装的 `plugins/<AddonName>/` 成果目录交付，不修改 `_temp` 源快照。

### 2026-12-04 官方更新重做（用户确认）

- **范围**：删除 `HandyNotes_Directions` 的全部汉化支持；其余 11 个插件按官方最新版重做，范围不含 Xinhuan 系列。
- **源码基线**：8 个升级插件取 `z-ref_retail_Interface_AddOns` 镜像，Midnight / WarWithin 取 `_temp` 快照，WotLK 沿用镜像中已注入我方文件的版本；不修改 `_temp`。
- **机制**：9 个插件走官方原生翻译机制，只注入语言文件与加载行；WarWithin / WotLK 保留 LEGACY 补丁。
- **镜像同步**：用户要求把本地化改动写回镜像，由 `_kemayo_build.py --sync` 完成；不走 `zhcn_sync.py`。

### 2026-12-04 Spirit Healer 补译（用户确认）

- **范围**：BC 与 WotLK 的 `{npc:6491:Spirit Healer}`（各出现于分组名与 label），同一 NPC、同一根因一并处理。
- **译文形态**：保留标记结构，只译 fallback 文本——简体 `{npc:6491:灵魂医者}`、繁体 `{npc:6491:靈魂醫者}`；客户端能查到 NPC 名时仍显示官方名，查不到时显示中文 fallback。
- **机制**：纯标记 fallback 本不进键表，按插件白名单 `EXTRA_KEYS` 把英文原文键并入 `notes`；命中依赖我方为 NATIVE/LEGACY handler 补的原文直查（`formatting.lua` 的 `local raw = ns.translate(s)`）。不推广到全仓数百个同类标记。
- **术语**：`Spirit Healer` → `灵魂医者` 已入 `wow_dict` 的 `npc` 分类（id 94244，ref-id 6491）。

以上决策已获用户确认并落地；P0–P4 产物与校验记录见 `Kemayo_HandyNotes/_README.md`。
