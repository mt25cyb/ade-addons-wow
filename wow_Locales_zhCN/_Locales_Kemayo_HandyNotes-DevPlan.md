# Kemayo HandyNotes 系列简繁本地化子项目开发计划

> 状态：P0–P4 已实施完成（2026-11-30），P5 实机验证待用户在游戏内安装成果目录后执行。实施产物见 `wow_Locales_zhCN/Kemayo_HandyNotes/`。

## 〇、目标与范围

为 `_temp/_Map_Addons_Kemayo/` 下 12 个 Kemayo HandyNotes 子插件建立统一的多语言机制，并产出简体中文（zhCN）与繁体中文（zhTW）语言文件。成果作为 `wow_Locales_zhCN/` 下的独立子项目维护，不直接改动 `_temp` 源快照。

范围插件（12 个，均为真实目录）：

| 插件 | 源码版本（`## Version:`） | TOC 证据 |
|---|---|---|
| `HandyNotes_BattleForAzerothTreasures` | `v46` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_BattleForAzerothTreasures/HandyNotes_BattleForAzerothTreasures.toc` |
| `HandyNotes_BurningCrusade` | `v26` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_BurningCrusade/HandyNotes_BurningCrusade.toc` |
| `HandyNotes_ClassicCataclysm` | `v12` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_ClassicCataclysm/HandyNotes_ClassicCataclysm.toc` |
| `HandyNotes_Directions` | `v28` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_Directions/HandyNotes_Directions.toc` |
| `HandyNotes_DragonflightTreasures` | `v82` | `7:7:_temp/_Map_Addons_Kemayo/HandyNotes_DragonflightTreasures/HandyNotes_DragonflightTreasures.toc` |
| `HandyNotes_LegionTreasures` | `v56` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_LegionTreasures/HandyNotes_LegionTreasures.toc` |
| `HandyNotes_MidnightTreasures` | `v74` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_MidnightTreasures/HandyNotes_MidnightTreasures.toc` |
| `HandyNotes_MistsOfPandariaTreasures` | `v53` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_MistsOfPandariaTreasures/HandyNotes_MistsOfPandariaTreasures.toc` |
| `HandyNotes_ShadowlandsTreasures` | `v101` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_ShadowlandsTreasures/HandyNotes_ShadowlandsTreasures.toc` |
| `HandyNotes_TreasureHunter` | `v50` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_TreasureHunter/HandyNotes_TreasureHunter.toc` |
| `HandyNotes_WarWithin` | `v112` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_WarWithin/HandyNotes_WarWithin.toc` |
| `HandyNotes_WrathOfTheLichKing` | `v32` | `5:5:_temp/_Map_Addons_Kemayo/HandyNotes_WrathOfTheLichKing/HandyNotes_WrathOfTheLichKing.toc` |

不在范围：镜像中名称相近但属于 Xinhuan 的 `HandyNotes_*` 系列（例如 `HandyNotes_BattleForAzeroth`、`HandyNotes_TheWarWithin`）。二者作者、版本号和文件结构均不同：Kemayo BfA 源码 TOC 为 `Author: Kemayo`、`Version: v46`、`X-Curse-Project-ID: 297435`（`4:12:.../HandyNotes_BattleForAzerothTreasures.toc`），镜像 Xinhuan BfA TOC 为 `Version: 174`、无 Kemayo 作者标识（`1:13:z-ref_retail_Interface_AddOns/HandyNotes_BattleForAzeroth/HandyNotes_BattleForAzeroth.toc`）。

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

| 机制族 | 插件 | 实证 |
|---|---|---|
| **F1 新 handler（已具备翻译机制）** | BFA、Midnight | `ns.AddTranslations` 实现在 `20:29:.../handler/systems/locale.lua`；`ns.L` 回退在 `32:32:同文件`；handler.xml 已加载 `locale\frFR.lua` 与 `localedump.lua`（`8:18:.../handler/handler.xml`）。两插件的翻译相关文件字节一致。 |
| **F2 systems 旧 handler（无 locale）** | ClassicCataclysm、MistsOfPandariaTreasures、TreasureHunter | `systems.xml` 只有 `class/formatting/conditions/...`，没有 `locale.lua`（`6:19:.../handler/systems/systems.xml`）；`handler.xml` 没有 `locale\frFR.lua` 行（`4:19:.../handler/handler.xml`）。Classic 与 TreasureHunter handler 文件树一致；Mists 有 10 个同名文件哈希不同，不能盲覆盖。 |
| **F3 旧扁平 handler（无 locale）** | BurningCrusade、DragonflightTreasures、LegionTreasures、ShadowlandsTreasures、WarWithin、WrathOfTheLichKing | 六个 handler 目录逐文件哈希一致；`handler.xml` 无 systems/locale/localedump（`4:28:.../handler/handler.xml`）。界面文案硬编码，例如 `304:319:.../handler/handler.lua` 的 `CreateButton("Create waypoint", ...)` / `CreateButton("Hide this point", ...)`，`465:465:.../handler/conditions.lua` 的 `return "Outdoors"`。 |
| **F4 独立 AceLocale** | Directions | 无 handler；`14:14:.../Directions.lua` 用 `LibStub("AceLocale-3.0"):GetLocale("HandyNotes_Directions", true)`；`15:17:.../HandyNotes_Directions.toc` 直接加载 `enUS.lua`/`koKR.lua`/`zhCN.lua`。 |

结论：手册描述的“共享 handler 一份译文服务所有插件”在当前 12 个源码副本中**只覆盖 2 个**（BFA、Midnight）；其余 10 个要么 handler 版本旧，要么完全是另一套 AceLocale。

### 1.3 新 handler 的 note/label 自动翻译钩子可用

- `326:345:.../handler/systems/formatting.lua` 定义 `TOKEN` 与 `parse_string()`：把 `{npc:258938:Foo}` 归一为 `{npc:258938}`，剥离名称回退文本，`{gc:...}` 的第三段文本保留。
- `362:379:同文件` 的 `render_string()` 在 `ns.translate` 存在时按 `info.key` 查表，命中则用 `render_translated()` 把标记重新渲染；未命中走原英文。
- `412:415:同文件` 的 `ns.translation_key(s)` 供导出器取得同一个键。
- `8:47:.../handler/localedump.lua` 递归遍历 `ns.points` / `ns.groups` 的 `label` / `note`，函数型文本 `pcall` 求值；`55:74:同文件` 生成语言文件模板；`109:114:同文件` 注册 `/<短名>keys`。
- 因此只要把这套翻译钩子移植到旧 handler，并在 `formatting.lua` 的 `render_string()` 中接入 `ns.translate`，数据文件里的英文 `note`/`label` **无需逐条包 `L[...]`**，可直接由语言文件按原文键命中。

旧 handler 的最小接入点已确认：F3 的 `264:267:.../BurningCrusade/handler/formatting.lua` 只有 `render_string()` 的 token 渲染，没有翻译查询；F2 的 `275:275:.../ClassicCataclysm/handler/systems/formatting.lua` 同样是单一 `render_string()` 入口。两族都适合做“加法式”移植，不必整包替换 handler。

### 1.4 中文现状

- 12 个插件中只有 Directions 有 `zhCN.lua`，且严重残缺：`1:7:.../HandyNotes_Directions/zhCN.lua` 只有 4 个键，其中 `Class` 在 `enUS.lua` 与源码中均无对应引用；对照 `1:22:.../enUS.lua` 的 17 个键，缺 14 个。`koKR.lua` 也有缺键与注释键。
- 源码侧全部 12 个插件**无 zhTW 文件**（全目录检索零命中）。
- 游戏镜像 `z-ref_retail_Interface_AddOns` 中**未安装这 12 个 Kemayo 插件**；Glob `HandyNotes_*Treasures` 零命中。镜像中现有的 `HandyNotes_*` 是 Xinhuan 系列，自带 `core/localization/zhCN.lua` / `zhTW.lua`，键体系不同，不能复用。
- 因未安装，本子项目暂时无法通过 `zhcn_sync.py` 落盘镜像，也不能做实机 `/reload` 验证；交付形态应为可手动安装的完整成果目录。

### 1.5 待翻译规模（静态估算，非最终键数）

用一次性静态脚本扫描每个插件数据文件中的 `note = "..."` / `label = "..."` 字面量并去重（排除 `handler/`、`locale/`），得到：

| 插件 | 静态字符串数 | 函数型文本 | 插件 | 静态字符串数 | 函数型文本 |
|---|---:|---:|---|---:|---:|
| BattleForAzerothTreasures | 171 | 0 | MistsOfPandariaTreasures | 63 | 0 |
| BurningCrusade | 45 | 0 | ShadowlandsTreasures | 629 | 8 |
| ClassicCataclysm | 207 | 0 | TreasureHunter | 371 | 0 |
| DragonflightTreasures | 332 | 3 | WarWithin | 286 | 2 |
| LegionTreasures | 332 | 0 | WrathOfTheLichKing | 64 | 0 |
| MidnightTreasures | 185 | 2 | Directions | 17（AceLocale 键） | — |

合计约 **2685 条静态字符串 + Directions 17 键**。函数型文本需在构建时用与 `localedump.lua` 一致的 `pcall` 策略求值，或在游戏内导出补齐；该数字不能当作最终键表。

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

| 族 | 插件 | 方案 |
|---|---|---|
| F1 | BFA、Midnight | 复用现成机制：新增 `handler/locale/zhCN.lua`、`handler/locale/zhTW.lua` 与插件 `locale/zhCN.lua`、`locale/zhTW.lua`；在 `handler.xml` 与插件 TOC 登记加载行；不需要改数据文件。 |
| F2 | ClassicCataclysm、MistsOfPandariaTreasures、TreasureHunter | 向各自 `handler/systems/` 加入 `locale.lua`、`localedump.lua`；在 `systems.xml` 登记 `locale.lua`，在 `handler.xml` 登记语言文件与 `localedump.lua`；向 `systems/formatting.lua` 的 `render_string()` 注入 `ns.translate` 查询；handler 界面文本包 `L[...]`。Mists 需单独核对与 Classic 的 10 处 handler 差异，禁止直接套用同一补丁。 |
| F3 | BurningCrusade、DragonflightTreasures、LegionTreasures、ShadowlandsTreasures、WarWithin、WrathOfTheLichKing | 六个 handler 文件树一致，可共用一套补丁：新增 `handler/locale.lua`、`handler/localedump.lua`、`handler/locale/{zhCN,zhTW}.lua`；在 `handler.xml` 按新机制顺序登记；把旧 `formatting.lua:264-267` 的 `render_string()` 升级为带 `ns.translate` 的版本；把界面文本硬编码包 `L[...]`。 |
| F4 | Directions | 保留 AceLocale：按 `enUS.lua` 17 键重建 `zhCN.lua`，新建 `zhTW.lua`，TOC 已有加载行无需改；`Class` 孤儿键先用源码扫描确认无引用后移除。 |

### 2.3 翻译键与标记规则

1. 界面文本键：从各 handler 的 `L["..."]` 调用点提取，排除注释假键（例如 `31:31:.../handler/systems/locale.lua` 注释里的 `L["Hide %s"]`）。
2. 注释/标签键：优先用游戏内 `/<短名>keys` 导出；静态构建脚本必须复刻 `parse_string()` 的键归一化，且用 `localedump.lua` 的 `pcall` 策略处理函数型文本。
3. 标记保留：`{npc/item/spell/area/achievement:id}` 不译不可删；`{gc:<color>:<text>}` 只译第三段；`%s`/`%d` 与 `%1$s`/`%2$s` 原样保留或按语序重排。
4. 不翻译客户端已有的名称与专名（手册 `16:16:...md`）；确需译的流程名、术语走 `wow_dict`，繁体写入 `--zh-tw` 字段。
5. 简繁关系：先完成并校验简体，再生成繁体候选，最后按暴雪官方繁体术语与标记规则人工复核；不允许从镜像 Xinhuan 的繁体文件套键。

---

## 三、阶段划分

### P0 基线与提取器（不翻译）

- 冻结 12 个源码目录的逐文件哈希清单，写入子项目 `_README.md`，作为“上游是否变化”的基线。
- 实现 `_kemayo_extract.py`：按族提取界面文本键、note/label 静态键、函数型文本候选、标记/占位符清单。
- 输出每个插件的 `keys.enUS.txt`，人工抽检 BFA/Midnight 是否与游戏内导出模板一致。
- 验收：12 个插件全部产出键表；BFA/Midnight 静态提取结果与现有 `locale/frFR.lua` 键无冲突；提取器对 `handler/systems/locale.lua` 注释假键零误报。

### P1 简体主档

- 按插件建立 `master/<AddonName>/zhCN.lua`，按 handler 家族建立 `master/interface/zhCN.lua`。
- 逐条翻译约 2685 条静态字符串 + Directions 17 键；函数型文本单独复核。
- 术语入库：地图/资料片/成就相关名词走 `wow_dict`，不臆造官方译名；存疑条目留空而不是猜。
- 验收：每个主档键数与提取表一致，空串仅在“明确留待确认”清单中；标记与占位符校验 0 失败。

### P2 源码级机制改造

- 按 F1/F2/F3/F4 四族实施 2.2 的方案；每次只改一个族，生成对应 `plugins/<AddonName>/` 成果目录。
- 改动限定为：新增语言文件、新增/修改 `handler.xml` 与 `.toc` 加载行、向 `formatting.lua` 注入翻译查询、界面文本包 `L[...]`；不重排数据文件、不改坐标与 ID。
- 验收：每个成果目录 Lua 语法检查通过；TOC/handler.xml 加载顺序静态检查通过；英文客户端加载时因 `GetLocale()` 守卫不生效、显示原英文。

### P3 繁体主档与成果

- 从已校验简体主档生成 `master/**/zhTW.lua` 候选，按官方繁体术语、技能/地图/成就名、标记规则逐条复核。
- 重新运行 `plugins/` 生成，使每个插件同时包含 zhCN/zhTW 语言文件。
- 验收：简繁键一一对应；繁体文件无简体残留术语；标记与占位符零破坏。

### P4 校验与交付

- `_kemayo_verify.py` 统一执行：Lua 语法、键齐平、标记/占位符、加载清单、成果目录与 `master/` 一致性、构建幂等性。
- 更新 `_Locales_zhCN_README.md`：新增“Kemayo HandyNotes 子项目”条目，记录 12 个插件版本、文件落点、工具链和安装/重装步骤。
- 验收：12 个成果目录全部通过校验；`git diff --check` 通过；不修改 `_temp` 源快照；不写入 `z-ref_*`。

### P5 实机验证（需先安装插件）

当前镜像未安装这些插件，本阶段只能在用户把成果目录手动安装进 AddOns 后执行：

- 中文客户端 `/reload`，逐个打开地图，检查选项/右键菜单/tooltip/notes/labels 是否显示中文。
- 英文客户端把语言文件两处代码临时改 `enUS` 预览，确认英文不受影响，发回前改回。
- 对 BFA/Midnight 执行 `/battleforazerothtreasureskeys`、`/midnighttreasureskeys`，确认导出模板与 `master/` 键表一致；F2/F3 改造后同样验证新增命令。
- 验证 `{npc:...}`、`{spell:...}`、`{gc:red:...}` 在游戏内正确替换为名称/颜色，而不是显示成中文误译。

---

## 四、验收标准

1. 12 个插件全部具备 zhCN 与 zhTW 语言文件，且 TOC / `handler.xml` 加载清单齐备。
2. 每个插件的界面文本与 note/label 键表均有 enUS 基准，zhCN/zhTW 缺失键为 0；刻意留空项必须列入清单。
3. 语言文件中所有 `{...}` 标记与 `%s`/`%d`/`%1$s`/`%2$s` 与英文键一致，0 破坏。
4. 不翻译生物、物品、法术、区域、成就名；不把标记内的 ID 当文本翻译。
5. 成果目录 Lua 语法 0 错误；构建脚本重复运行产物一致；源快照 `_temp/_Map_Addons_Kemayo/` 未被改动。
6. 不把 zhTW 当简体中译源，也不从 Xinhuan 镜像繁体文件套键。
7. README 与子项目说明记录版本基线、安装步骤、重装重打清单与上游更新流程。

## 五、风险与约束

1. **镜像未安装**：无法登记 `zhcn_sync.py`，也无法做实机验证；交付物是可手动安装的成果目录。若用户希望纳入现有 `zhcn_*` 三脚本同步，需要先安装这些插件到镜像。
2. **旧 handler 差异大**：F3 六插件一致、F2 中 Mists 与 Classic 有 10 处文件差异；已决定走“最小翻译钩子移植”，不整包替换 handler，实施时仍须逐族核对差异。
3. **繁体质量**：`wow_dict` 有繁体字段但现有工具链无 zhTW 语言文件流程；已决定走“简体转繁候选 + 人工术语复核”，不直接交付纯机器转换结果。
4. **函数型 note/label**：静态提取无法覆盖全部运行时文本；P0/P1 需以游戏内导出或 `pcall` 求值补漏，未导出前键数只能视为估算。
5. **多客户端 TOC**：部分插件 TOC 同时包含 retail 与 classic interface 号；改造必须保留 `AllowLoadGameType` 与旧客户端 guard，不能因引入 12.x API 破坏 classic 加载。

---

## 六、已确认决策（2026-11-30）

- **技术路线**：采用“最小翻译钩子移植 + 成果目录”。保留旧 handler 主体，只按 F2/F3 文件结构注入 `ns.translate`、`localedump.lua` 与界面文本 `L[...]`；不整包替换 handler，不做 D 类外挂补丁。
- **繁体产出**：采用“简转繁候选 + 人工术语复核”。简体主档先完成并校验，再生成繁体候选，按暴雪官方繁体术语与标记规则逐条复核；术语写入 `wow_dict` 的 `--zh-tw` 字段。
- **交付形态**：先以可手动安装的 `plugins/<AddonName>/` 成果目录交付，不修改 `_temp` 源快照与 `z-ref_retail_Interface_AddOns` 镜像；待插件实际安装进镜像后，再评估是否纳入 `zhcn_*` 同步流程。

以上三项已获用户确认并落地；P0–P4 产物与校验记录见 `Kemayo_HandyNotes/_README.md`。
