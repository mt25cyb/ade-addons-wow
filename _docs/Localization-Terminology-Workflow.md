# 本地化术语与词典更新流程（数据源分层 + 标准工序 + 词典库操作规范）

> **归属**：本工作区（`ade-addons-wow`）的**大项目级规范流程**，所有涉及本地化的工作
> （含子项目 `wow_Locales_zhCN`、各 ade 插件的三语本地化）一律遵守。
> 本文 §四 起为**词典库 `wow_dict` 的标准手段与操作规范**（由原 `_wow_dict_GUIDE.md` 梳理并入，
> 该目录已撤销；词典库现由「外部权威数据库 + 仓库 `_tools/wow_dict/` 工具」组成）。
> 事实依据：2026-09-10 对 `wago.tools` DB2 CSV 端点的**实测**（见附录 A），以及既有实践
> （damijing / wowhead 中文站抓取、语言文件同构校对）。

---

## 一、结论摘要：数据源可行性矩阵

| 数据 | wago.tools DB2（官方客户端数据） | 第三方库（damijing / wowhead cn） | 说明 |
|---|---|---|---|
| **NPC 名称（Creature）** | ✅ **全量一次下载**（`Creature/csv?locale=zhCN`，约 1.5 MB） | ✅ 逐条 HTTP | **DB2 最优**：一次请求替代上万次抓取，且是客户端权威译名 |
| **任务标题（Quest）** | ❌ **不可用**（`Quest` 表 404；`QuestV2` 无本地化列，仅 ID/位标志） | ✅ 逐条 HTTP | 标题不在客户端 DB2 → 只能靠第三方库或运行时 API（缓存过的有限） |
| **任务类型/排序** | ✅ `QuestInfo`（组队/团队/地下城/传说/英雄/场景战役…）、`QuestSort` | 部分 | 术语基线首选 DB2 |
| **地区 / 地图 / 阵营 / 种族 / 职业** | ✅ `AreaTable`、`Map`、`Faction`、`ChrRaces`、`ChrClasses` | 部分 | 同上 |
| **物品 / 法术名** | ✅ `ItemSparse`(Display_lang)、`SpellName` | ✅ | DB2 更适合批量术语 |
| **NPC 台词 / 剧情文本** | ✅ `BroadcastText`（**体积巨大**，需按需流式） | 部分 | 仅在确实需要时拉取 |
| **难度 / 生物类型** | ✅ `Difficulty`、`CreatureType` | — | — |

**要点**：DB2 是**术语与实体名的权威层**；任务标题是已知缺口，必须保留第三方库路径。

---

## 二、数据源分层（优先取高等级，逐级降级）

- **L0 官方客户端数据**：`https://wago.tools/db2/<Table>/csv?locale=zhCN`
  权威、批量、一次到位。**能整表拉的绝不逐条抓。**
- **L1 权威中文数据库**：`https://db.damijing.com/{npc,quest}/{id}`（`<h1>` 首行）
- **L2 社区数据库**：`https://www.wowhead.com/cn/{npc,quest}={id}`（**必须带完整浏览器头**，否则 403）
- **L3 人工翻译**：L0–L2 均无（如插件自造 UI 文案、伪 ID、垃圾数据）时人工处理

降级原则：**取不到就是取不到，禁止用默认值/英文原文"静默兜底"**（项目红线）；
缺失项应显式标记状态（`nodata` / `fail` / `manual`）并进入待办清单。

---

## 三、标准流程（7 步）

### 0. 术语基线（Glossary）先行 —— 最关键
翻译任何文件**之前**先建立/刷新术语表，避免"同一术语多种译法"。
本项目的术语基线落地为 `wow_dict` 词典库（§四，SQLite），不再用散落 CSV：

- 实体/专有名词一律以 **L0 官方译名为准**，不自创；查证走 `python _tools/wow_dict/main.py resolve --en "X" [--fetch]`。
- 品牌名（Zygor、RestedXP、BtWQuests 等）与命令（`/xxx`）**保留原文**。
- 官方用词**不确定**的条目必须**标注待验证**（`status=unconfirmed`），不得"填个看起来对的"。
- DB2 批量导入：`python _tools/wow_dict/main.py import-db2 <zone|item|spell|faction|achievement> --import-db`。

### 1. 差异盘点（按"表/命名空间"维度，而非文件级并集）
- 语言表有**多个独立命名空间**；NPC 与 Quest 的**数字 ID 会跨表重叠**，必须**按表**比对。
- 输出四类清单：`missing`（无 key） / `samecopy`（值照抄英文） / `nocjk`（值无中文） / `partial`（中文里夹英文长句）。
  - 注意：`samecopy` 里大量是**格式串**（`%s`、`(%d/%d)`、颜色码、`[X]` 单字母标签、空串）→ **不是未翻译，不要改**。
- 语言文件级盘点：`python _tools/zhcn_diff_keys.py`（缺失/多余/值相同三类，支持四种取词写法）。

### 2. 批量获取（能整表不逐条）
1. 先查 L0：整表 CSV 一次下载 → 按 ID 建索引（**推荐路径**，CSV 缓存于 `_tools/wow_dict/temp/_db2_csv/`）。
2. L0 无覆盖（如任务标题）→ L1 逐条，带**缓存 + 断点续跑 + 限速**。
3. 双源对照抽样（如 15–30 条）确认一致性后，再只保留单一主源，省一半请求。

### 3. 校验（自动门禁，全部必须通过）
- **格式符一致**：`%s` / `%d` / `%1$s`、颜色码 `|cffXXXXXX`…`|r`、`\n` 的数量与顺序必须与原文一致。
- **占位符与引号**：`\"` 与中文引号“”；不可破坏转义。
- **中文排版**：中英混排空格（英文串前后空格在中文语境应去掉）、全角标点统一。
- **术语一致**：与词典库比对，术语译法必须命中基线或被明示豁免（品牌名 / 命令保留原文）。
- **12.x secret 安全**：来自 API 的运行期值不得参与比较/算术/作表键/裸拼接；仅可直接交给 `SetText`/`SetValue` 渲染。
- **语法校验**：写回前 luaparser 通过。

### 4. 写回（dry-run → apply）
- 默认 dry-run 打印将要新增/更新的条目与样例，确认后再 `--apply`。
- 保持**插入位置有序**，保持原文件缩进与行风格。
- 已有条目：原值为英文（未译）→ 更新；已为中文 → 跳过。幂等可重跑。

### 5. 回归与快照
- 写回后重跑：语法校验 → 差异盘点（应清零/收敛）→ 字典/清单重建。
- 对数据源做**版本快照**：记录 `build`、抓取日期、条目数（DB2 CSV 文件名自带 build 号），便于版本升级后 diff。

### 6. 待办闭环
`nodata` / `fail` / `manual` 三类进入待办：区分「真缺数据」（如插件伪 ID、源站垃圾数据）与「可换源补抓」，前者人工判断，后者换 L1/L2 重试。

---

## 四、词典库 wow_dict · 操作规范（标准手段）

### 4.1 组成与数据位置

```
D:\Dev-Workspace\_wow_dict\            ← 外部数据目录（不在版本库内，与 z-ref_* 实体同级布局）
  _wow_dict.db                         ← 权威数据库（SQLite，唯一数据源，23MB；环境变量 WOW_DICT_DB 可覆盖路径）

_tools/wow_dict/                       ← 仓库内工具 + 种子数据（版本管理）
  main.py                              ← 统一入口（facade）：外部只调它，不要直接 import 各小脚本
  db.py                                ← 核心库：建表 / 读写 / 导出（DB_PATH 指向上面的外部权威库）
  resolve.py                           ← 解析专名（先查词典，缺失按分类走 DB2/Wowhead 兜底）
  add_terms.py                         ← 已核实通用术语种子写入（幂等、非破坏性）
  dedupe.py                            ← 按 (category, en, zh) 清理重复行
  import_md.py                         ← 从种子 MD 导入
  db2_common.py                        ← DB2 CSV → DB2 通用导入框架（所有分类共用）
  db2_zone.py / db2_faction.py / db2_achievement.py / db2_item.py / db2_spell.py
  wowhead.py                           ← Wowhead / Google 兜底检索
  query.py                             ← 一次性英文片段模糊查询兜底
  _wow_dict_enUS_to_zhCN.md            ← 种子数据快照（可读备份，不再手动维护）
  temp/                                ← 运行时临时文件 / 缓存（不纳入版本管理）
    _db2_csv/                          ← wago.tools DB2 CSV 缓存（UiMap / Faction / Achievement / ItemSearchName / SpellName × enUS/zhCN）
```

> **约定**：所有缓存与生成产物（DB2 CSV、各脚本 `--csv` 导出等）一律落在 `temp/` 子目录下。
> 依赖关系：所有小脚本 `import db as dict_db`；DB2 导入器 `import db2_common`；`resolve.py` 另 `import wowhead`。
> 全部纯标准库（sqlite3 / urllib 等），**零 pip 依赖**；路径均由 `__file__` 推导，任意 cwd 可运行。

### 4.2 统一入口 `main.py`（外部只调它）

设计原则：**不同项目需要用到词典时，不应各自去消费词典库里不同的小脚本**；而是通过 `main.py`
这一个统一接口完成最终目的。`main.py` 内部按子命令委托调用对应的小脚本（小脚本仍保留独立运行能力，供调试）。

```bash
cd _tools/wow_dict
python main.py resolve --en "Thrall" [--category npc] [--fetch]   # 解析专名（先查词典，缺失兜底）
python main.py add --category npc --en "X" --zh "Y" [--ref-id 1] \
  [--detail zone=多恩岛] [--status confirmed] [--notes "..."] [--source wowhead]
python main.py add-terms                                        # 写入已核实通用术语种子
python main.py dedupe --dry | --apply [--category zone,npc]     # 清理重复行（先 dry 复核）
python main.py import-md [path.md]                              # 从 MD 导入
python main.py import-db2 zone --import-db                      # DB2 CSV 导入某分类（见 §4.5）
python main.py import-db2 item --check
python main.py query --category faction [--detail expansion=地心之战] [--status unconfirmed]
python main.py lookup --en "Thrall" [--partial]                 # 英 → 中（大小写不敏感）
python main.py stats                                           # 各分类词条数 / 未确认数
python main.py init | rebuild                                  # 建表 / 清空重建并从 MD 全量导入
python main.py export --format lua|csv [--category x] [--output file]
python main.py wowhead --keyword "X" [--type npc] [--fetch]    # Wowhead/Google 检索入口
```

- `import-db2` 的 `table ∈ {zone, item, spell, faction, achievement}`；其后参数原样转发给对应 `db2_<table>.py`。
- 编程式：`import main` → `main.resolve_name(en, category)` / `main.add_term(...)` / `main.query(...)` / `main.lookup(...)`。

### 4.3 数据模型

**「英文 → 中文」匹配是根本目的**：`entries.en` 列 `COLLATE NOCASE` 且建有索引。

#### 实体标识原则（底层逻辑）

1. **同名同译 = 同一词条**：`(category, en, zh)` 三者相同即视为同一条目，**应合并**；
   合并时把各行的 `ref_id` **全部纳入该词条**（逗号分隔、多 ID 共存、去重）。
   同一词条可对应多个游戏内 ID（如 `Bilgewater Cartel` 同时是 `1133` 与 `2673`）。
2. **同英文不同中文 = 不同实体**：同一 `en` 若出现多个不同 `zh`，说明是不同实体
   （国服/台服异译、两件同名物品），**不合并**，各自保留 `ref_id`；
   `D.<cat>_by_id`（ID → 译名）靠 `ref_id` 精准定位到唯一条目。
3. **`ref_id` 是可多值的属性**（逗号分隔），不是合并判据、也不是唯一标识；
   可为空（手填术语、暂无官方 ID）——同名同译合并时空 ID 行并入带 ID 行。

> ⚠ 旧口径「对外查重用 `(category, en)`」是**错误**的：会忽略 `zh`，把「同英文不同译名」的两实体
> 误判为待合并冲突（如 `Steamwheedle Cartel` → 热砂财阀 `2677` 与 热砂港 `169` 并存）。
> **必须 `(category, en, zh)` 三者全同才合并**；同 `ref_id` 但英文名不同（异名同实体）不合并，仅列出供人工判定。

#### 表结构

| 表 | 说明 |
| --- | --- |
| `categories` | 分类注册表：`key` / `name_zh` / `name_en` / `id_column`（如 `npcID`）/ `wowhead_type`（拼 URL 用）/ `description` / `ord` |
| `entries` | 核心词条：`en`(NOCASE) / `zh`(未确认留空) / `zh_tw` / `ref_id` / `status`(`confirmed`/`unconfirmed`) / `notes` / `source` / `attrs`(JSON 长尾兜底) / `updated`；唯一键 `UNIQUE(category, ref_id, en)` |
| `detail_*` | 分类明细表（各分类独有字段为真列，`entry_id` 与 `entries.id` 1:1 外键级联）：`detail_expansion` / `detail_race` / `detail_faction` / `detail_npc`（npc 与 creature 共用）；**有实证来源才建表，不建空表**；明细行仅在有值时写入 |
| `v_<category>` | 核心 + 明细联合视图，查询体验等同独立分类表 |

`source` 取值规范（**记「数据是谁提供的」，不记「从哪个文件读进来的」**）：

| 值 | 含义 |
| --- | --- |
| `初始数据` | 从种子 MD 迁入的历史数据（MD 内来源多样且未逐条记录，故不细分） |
| `wowhead` | wowhead CN 抓取 |
| `wago.tools:UiMap` / `:Faction` / `:Achievement` | wago.tools DB2 表（官方客户端数据） |
| `国服官方` | 国服官方译名 |
| `游戏内` | 游戏内实测 / `/dump` |
| `用户确认` | 用户人工确认 |
| `cli` | 命令行手工录入 |

> 批量写库务必指定真实来源（`upsert(..., source='wowhead')` 或 CLI `--source wowhead`），
> 不要落到 `初始数据` —— 否则后期无法判断译名可信度。

#### 分类体系（13 类，注册于 `db.py CATEGORY_REGISTRY`）

| key | 中/英文名 | ID 列 | wowhead 类型 | 明细表 |
| --- | --- | --- | --- | --- |
| `expansion` | 资料片/版本 | `Value` | — | `detail_expansion` |
| `race` | 种族 | `raceID` | — | `detail_race` |
| `zone` | 地理/区域 | `UiMapID` | `zone` | — |
| `npc` | NPC/角色 | `npcID` | `npc` | `detail_npc` |
| `creature` | 怪物/生物 | `npcID` | `npc` | `detail_npc`（共用） |
| `object` | 物件/可交互物 | `objectID` | `object` | — |
| `item` | 物品 | `itemID` | `item` | — |
| `quest` | 任务 | `questID` | `quest` | — |
| `achievement` | 成就 | `achievementID` | `achievement` | — |
| `faction` | 势力/声望 | `factionID` | `faction` | `detail_faction` |
| `gameplay` | 游戏内容/玩法 | — | — | — |
| `term` | 游戏机制术语 | — | — | — |
| `spell` | 技能/法术 | `spellID` | `spell` | — |

扩展：新分类在 `CATEGORY_REGISTRY` 新增；有独有字段再在 `DETAIL_TABLES` / `CATEGORY_DETAIL` 登记（视图自动生成）；冷门一次性字段直接写 `attrs`，不必改表。

### 4.4 查询与导出

```bash
python main.py stats                                   # 各分类词条数/未确认数
python main.py query --category faction                # 查某分类
python main.py query --category faction --detail expansion=地心之战  # 按明细真列过滤
python main.py lookup --en "Thrall"                    # 英 → 中（大小写不敏感）
python main.py lookup --en "Bronze" --partial          # 模糊匹配
python main.py export --format lua --category faction --output faction.lua
python main.py export --format csv                     # 全量 CSV
```

- Lua 导出结构（供插件消费）：`D.<cat>`（`en -> zh`）与 `D.<cat>_by_id`（`ref_id -> zh`，自动拆分多 ID）；
  无 `ref_id` 的分类只产出 `D.<cat>`。

### 4.5 数据导入

#### DB2 CSV 导入通用规则（**适用于所有分类**，`db2_common.py`）

| 情形 | 处理 | 理由 |
| --- | --- | --- |
| 同英文名 **同译名** | 合并为一条，`ref_id` 取最小 ID | 译名一致，合并无信息损失 |
| 同英文名 **不同译名** | **保留为独立条目**，各自带自己的 ID | 是**不同实体**共用英文名，**ID 正是用来消歧的** |
| 英文名仅大小写不同 | 视为同一条目 | `en` 列 `COLLATE NOCASE` |
| 译名仅全半角标点不同 | 视为同一译名 | 官方存在「邪气鞍座（11)」/「邪气鞍座（11）」 |

> ⚠ **曾经的错误做法**：把同名不同译的条目「合并成一个」或「跳过不导入」——
> 合并丢译名，跳过丢条目，**二者都丢信息**。正确做法是**靠 ID 区分，全部保留**。

各分类要点（均先 `import-db2 <table>` 体检 → `--check` 比对 → `--import-db` 写入）：

- **zone**（来源 `UiMap`，`source=wago.tools:UiMap`）：按英文名去重（大小写不敏感，官方有 `Halls of Valor`/`Halls Of Valor` 拼写不一致）；副本每层是独立 UiMap 记录且同名（Torghast 109 层），`ref_id` 只取**最小 UiMapID**。
- **faction**（`Faction`）：排除 `ReputationIndex < 0` 的内部占位（种族/怪物分组）与 zhCN 仍为英文的未本地化行（以 CJK 判定）。
- **achievement**（`Achievement`）：⚠ 成就名在 `Title_lang` 列，不是 `Name_lang`；排除未本地化行；比较译名前做全半角标点归一化。
- **item / spell**（`ItemSearchName` / `SpellName`）：过滤占位/废弃（`[PH]`/`[DNT]`/`DEPRECATED`/以 `_#` 开头）与 zhCN 无中文者；CSV 下载走代理（历史用 127.0.0.1:7890）。
- DB2 CSV 缓存于 `temp/_db2_csv/`，文件名自带 build 号（快照策略见 §六）。

- **从 MD 导入**（种子迁移，可重复运行）：`python main.py import-md [path.md]`；⚠ 按 `category+ref_id+en` upsert 会导致同名后补 ID 的词条重复，导入后跑 `python main.py dedupe --dry`。结构变更后推荐 `rebuild`（删库重建并只从 MD 全量导入——注意会清掉 DB2 导入的数万条数据，**勿在未导出备份时使用**）。
- **从 wowhead 抓取**：`main.resolve_name(..., fetch=True)` 或 `main.py wowhead` → 抓到后 `main.py add ... --source wowhead` 写库。

### 4.6 增改条目

```bash
python main.py add --category npc --en "Xal'atath" --zh "萨拉塔斯" \
  --ref-id 2345 --detail zone=多恩岛 --notes "..." --source wowhead
```

- 或直接 SQL（唯一约束 `category+ref_id+en`，重复自动 upsert）。
- **未确认译名**：`zh` 留空、`status=unconfirmed`，**禁止臆造**。

### 4.7 维护约定与去重

- 收录范围：仅收与常规翻译不同的专有名词，不臆造（标准同 `_tools/wow_dict/_wow_dict_enUS_to_zhCN.md` 顶部说明）。
- ID 来源优先级：游戏内 `/dump` > wowhead URL > 中文数据库；**禁止凭印象填 ID**。
- 易错提醒：务必核对日常义与游戏义是否相反（如 `prey` 日常"猎物"→游戏"狩猎"、`instance`→"副本"）。
- **去重工具 `dedupe.py`**（合并规则保守，同名同译合并 + ref_id 纳入）：

```bash
python main.py dedupe --dry                    # 先复核
python main.py dedupe --apply                  # 再改库
python main.py dedupe --apply --category zone,npc,creature,faction
```

1. **`(category, en, zh)` 完全相同 → 合并**：保留「有 `notes` > `updated` 新 > `id` 大」的一行；各行 `ref_id` 全部纳入（逗号分隔、去重），被合并行的 `id` 与 pooled `ref_id` 记入 `notes`（`merged_ids:` / `merged_ref_ids:`），**不静默丢信息**；明细表孤儿行一并清理。
2. **`zh` 不一致（同英文不同译名）→ 一律不动**（不同实体）。
3. **同 `ref_id` 但英文名不同**（异名同实体）→ **不合并**，仅列出供人工判定。
4. 历史实测：2026-09-14 按此口径合并 20 组 / 删 20 行；208 组同名异译正确保留；`PRAGMA integrity_check` = ok。

> 词典库**数据**的更新补充记录在各自条目的 `source`/`notes`；**工具自身**（结构/接口/脚本）的变更
> 在此追加（新在上）：
> - **2026-11-13 并入工作区流程文档**：`_wow_dict/` 目录撤销——权威 db 定格于外部数据目录
>   `D:\Dev-Workspace\_wow_dict\_wow_dict.db`（`db.py DB_PATH` 常量 + `WOW_DICT_DB` 环境变量），
>   工具与种子 MD 迁入仓库 `_tools/wow_dict/`；本 GUIDE 梳理并入
>   `_docs/Localization-Terminology-Workflow.md` §四。验证：`main.py stats` / `lookup` 连外部库正常（93,787 条）。
> - **2026-11-13 迁入 ade-addons-wow 工作区**：整目录从旧项目位置迁入（原为符号链接）；GUIDE 路径与旧项目引用适配；新增 DBX MCP 维护通道。
> - **2026-09-14 去重合并规则细化**：合并判据定为 `(category, en, zh)`，`ref_id` 全纳入保留行（取代中间口径「实体键 `(category, ref_id)`」与更早的错误口径 `(category, en)`）；`dedupe.py` 同步重写。

---

## 五、SQLite 词典库的维护（DBX MCP）

`_wow_dict.db` 是 SQLite 单文件库。除命令行（`python _tools/wow_dict/main.py …`）外，
可接 **DBX 专属 MCP Server** 在对话中直接查询 / 维护：

- 文档：<https://dbxio.com/cn/docs/mcp>
- 用途：词条查询（`entries` / `v_<分类>` 视图）、批量增改（upsert 口径见 §4.3）、
  完整性检查（`PRAGMA integrity_check`）、结构演进（`detail_*` 加列）等。
- ⚠ 任何结构变更仍须同步更新本文 §四（其为本词典库的权威描述）。

---

## 六、缓存与快照策略

```
_tools/wow_dict/temp/                 ← 运行时临时文件 / 缓存（不纳入版本管理）
  _db2_csv/creature.<build>.<date>.csv    # L0 整表快照（大文件，按 build 存一份）
  _db2_csv/…                              # 其余表同规则
```

- 整表快照**按 build 维度**，避免每次全量重下。
- 逐条缓存原子写盘（每 50 条），中断可续跑。
- 限速：并发 ≤4、每线程间隔 ≥0.5s（实测 2% 失败率即接近源站容忍上限，勿再提速）。

---

## 七、风险与边界

1. **wago.tools 是数据挖掘站，非官方 API**：路径/参数未公开文档（由实测得到），无 SLA，可能变更或限流 → 必须缓存快照 + 失败可降级到 L1/L2。
2. **版本对齐**：CSV 对应站点当前 build，需与 TOC `## Interface` 对齐；跨版本术语可能变化（快照要带 build）。
3. **体积**：`BroadcastText` 等表极大，必须按需拉取/流式解析，禁止整表入仓。
4. **任务标题缺口**：客户端 DB2 无此数据（`Quest` 404 / `QuestV2` 无文本列）→ 第三方库或运行时 API 是唯一路径，且运行时 API 只能覆盖客户端已缓存的任务。
5. **反臆造**：任何"看起来对"的官方用词若未实测确认，一律标注**待验证**并给出核实路径，禁止静默填入。
6. **合规与礼貌**：批量请求需限速；仅用于个人/社区本地化用途，遵守站点条款。

---

## 附录 A：实测记录（2026-09-10）

请求需带 UA（可用普通 UA，无 Cloudflare 拦截；wowhead 则需完整浏览器头）。

| URL | 结果 |
|---|---|
| `https://wago.tools/db2/Creature/csv?locale=zhCN` | 200，`text/csv`，约 1.5 MB；表头含 `ID,Name_lang,NameAlt_lang,Title_lang,TitleAlt_lang…`；样例 `3,食腐者,…` |
| `https://wago.tools/db2/QuestInfo/csv?locale=zhCN` | 200；`ID,InfoName_lang,…`；样例 `1,组队` `62,团队` `81,地下城` `83,传说` `98,场景战役` |
| `https://wago.tools/db2/QuestV2/csv?locale=zhCN` | 200 但**无本地化列**（`ID,UniqueBitFlag,UiQuestDetailsThemeID`） |
| `https://wago.tools/db2/Quest/csv` | **404** |
| `https://wago.tools/db2/QuestType/csv?locale=zhCN` | 404 |
| `https://wago.tools/api/db2/Quest` | 404（**无 `/api` REST 端点**，是 `/db2/<表>/csv？locale=`） |
| `https://wago.tools/db2/AreaTable/csv?locale=zhCN` | 200，`AreaName_lang`（丹莫罗） |
| `https://wago.tools/db2/Map/csv?locale=zhCN` | 200，`MapName_lang`（东部王国） |
| `https://wago.tools/db2/{Faction,CreatureType,Difficulty,ChrClasses,ChrRaces,SpellName,ItemSparse,QuestLine,QuestSort,BroadcastText}/csv?locale=zhCN` | 均 200 且含 `_lang` 列 |
| `https://wago.tools/apis` | 页面为 SPA（需 JS），无法直读文档；以上端点为实测所得 |

CSV 解析注意：字段含逗号/引号（如 `"Word of Recall (OLD)"`），须用标准 CSV 解析器，勿按逗号裸切分。

## 附录 B：与本项目可复用资产的映射

| 流程环节 | 本项目资产 | 状态 |
|---|---|---|
| 术语基线（第 0 步） | `wow_dict` 词典库（§四，`_tools/wow_dict/main.py` 统一入口 + 外部权威 db） | ✅ 已适配 |
| 词典批量导入（DB2 CSV） | `_tools/wow_dict/main.py import-db2 …`（db2_zone/faction/achievement/item/spell） | ✅ |
| 专名解析兜底（词典→DB2→Wowhead） | `_tools/wow_dict/main.py resolve …`（resolve.py 三段式） | ✅ |
| 语言文件级差异盘点（missing/samecopy…） | `_tools/zhcn_diff_keys.py`（语言文件 key 齐平，四种取词写法） | ✅ 本项目自有 |
| 语言文件同步 | `_tools/zhcn_sync.py` / `_tools/zhcn_check_versions.py` | ✅ 本项目自有 |
| 语言文件同构校对（语法 + key + 格式符） | 语法门见 `wow_Locales_zhCN/_Locales_zhCN_External-Locale-Patch-Handbook.md` §10（luaparser）；格式符校验暂并入 `zhcn_diff_keys.py` | ⚠ 部分覆盖，独立校对脚本未建 |
| 按命名空间逐条抓取（缓存 + 限速 + 断点续跑） | 原项目 `zgv_fetch_names.py` / `zgv_apply_names.py` / `zgv_core_untranslated.py` / `zgv_build_dicts.py` / `check_locale_pairs.py` / `check_lua_syntax.py` | ❌ 未随迁，需要时回原项目取 |

> 本流程为通用规范：接入新插件时按「0 术语基线 → 1 差异盘点 → 2 批量获取 → 3 校验 → 4 写回 → 5 回归 → 6 待办」执行即可。
