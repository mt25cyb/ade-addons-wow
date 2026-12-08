# wow_Locales_zhCN — 简体中文本地化子项目

为「已内置多语言机制、但简体中文（zhCN）不完整」的魔兽世界插件制作并维护简体中文语言包。
本子项目的产出**只是语言文件本身**，不修改插件逻辑代码；契合插件既有机制即可被自动加载。

> ⚠ **特例声明（只读镜像的唯一例外）**：本工作区的 `z-ref_*` 目录一律只读，
> 但 `z-ref_retail_Interface_AddOns\`（游戏端实际加载的插件镜像）是本子项目**唯一**的写入例外——
> 语言文件按下方「同步规则」落入镜像中的目标插件目录。
> 该例外**仅适用于本子项目**，勿套用到工作区内任何其他项目 / 插件。

## 适用情况（按多语言机制分类）

不同插件存放多语言的方式不同，处理方式也因此不同。目前归纳出以下类型：

| 类型 | 多语言机制 | zhCN 缺失表现 | 处理方式 |
|------|-----------|---------------|----------|
| **A · 每语言独立文件** | 每种语言一个文件（如 `Locales/xxXX.lua`），由 `.toc` 或 `locale.xml` 显式加载 | ① 完全没有 `zhCN.lua`；② 已有 `zhCN.lua` 但部分 key 缺失 / 大量 value 仍为英文 | ① 新建并登记清单；② 对照英文基准补全并覆盖原文件 |
| **B · 单文件集中多语言** | 所有语言写在**同一个文件**里（含 AceLocale 同文件多语种分段），zhCN 往往靠回退显示英文 | zhCN 表 / zhCN 段不存在或严重残缺 | 在该文件内补全 zhCN 表 / zhCN 段，整体覆盖同步该文件 |
| **D · 外挂劫持补丁** | 插件硬编码英文、无任何多语言机制，且不愿改源文件 | 全部英文 | 做独立外挂插件运行时劫持 `SetText` 整串替换，见 [`_Locales_zhCN_External-Locale-Patch-Handbook.md`](_Locales_zhCN_External-Locale-Patch-Handbook.md)；已落地实例：`Patches/Retrace_LocalesPatch/`、`Patches/CooldownManagerProfiles_LocalesPatch/` |
| **E · 源码级自建多语言改造** | 插件硬编码英文，且外挂补丁覆盖不全（如 AceGUI 组件内文本），改走源码：硬编码包 `L["<英文原文>"]` + 全局语言表缺键回退 | 全部英文 | 按插件改造文档在**源码内**包裹文本并新建语言文件；产物含源码改动，**不适用 zhcn_sync 同步流程**，插件重装后须按文档重新应用。已落地实例：`CompassHUD`、`BattlePetBreedID`、`Kemayo_HandyNotes`（12 插件成组，文档在子项目根，成果目录同名，脚本在 `_tools`，见下文条目） |
| *（预留）C · 框架式 locale* | 使用 Ace3 / LibStub / 注册式 locale 表等 | 取决于具体框架 | 按框架约定写入对应 locale 表，必要时注册 |

> 判断属于哪类，只需看插件目录：有 `Locales/` 且里面是 `enUS.lua`/`deDE.lua`… 的多半是 A 类；
> 只有一个 `Localization.lua` 或同文件内多语种分段的，是 B 类；
> 完全没有语言文件/语言目录、文案以英文硬编码在 `SetText`/`AddLine` 调用里的，是 D 类候选
> （判定前先确认控件是标准类型、且有可识别的具名锚点或可从插件表取到的根帧引用）。

## 语言文件首行注释（插件名 + 版本号）

每个补充语言文件的**第一行**必须是一条注释，写明「插件名 + 版本号 + 基准语言版本」，便于原插件日后更新时能精准对标：

    -- ReputationGuide full-1.6.0-release · zhCN 本地化（基准 enUS full-1.6.0-release）

格式：`-- <插件名> <版本号> · zhCN 本地化（基准 enUS <版本号>）`。
特殊写法（插件 TOC 本无版本号，如 MouseoverActionSettings）：
`-- <插件名> · zhCN 本地化（基准 enUS；该插件 TOC 无版本号）`。
AceLocale 分段套件（VanasKoS）无独立首行版本头，基线版本登记在 `_tools/zhcn_check_versions.py` 的 `BASELINE_OVERRIDE`。

## 目录与命名约定

- 本目录（`wow_Locales_zhCN/`）是简体中文语言文件的**主仓库**。
- **A 类（每语言独立文件）**：根目录下一个插件一个文件，命名 `{插件文件夹名}_zhCN.lua`
  - 例：`ReputationGuide_zhCN.lua`、`MinimalArchaeology_zhCN.lua`
- **B 类（单文件集中多语言）**：建**套件子目录**镜像插件本身的目录结构，文件名与游戏端完全一致，
  同步时**整体覆盖**这些文件
  - 例：`VanasKoS/`（`VanasKoS_Locale.lua` + `modules/*_Locale.lua` 共 15 个文件）、`Altoholic/`（9 个 Altoholic + 8 个 DataStore 文件，另含 `DataStore_Talents_zhCN.lua` 暂无落点）
- `Patches/`：**D 类外挂补丁插件**的主仓库保存处，每个补丁一个整插件目录
  （`Patches/<TARGET>_LocalesPatch/`），安装 = 整目录镜像进 AddOns 根（`zhcn_sync.py` 的 `PATCHES` 登记可直接同步）；手册见
  [`_Locales_zhCN_External-Locale-Patch-Handbook.md`](_Locales_zhCN_External-Locale-Patch-Handbook.md)。
- 工具脚本在**仓库根 `_tools/`**（大项目统一工具目录），zhCN 相关脚本均以 `zhcn_` 前缀命名（见下节）。

## 工具脚本（仓库根 _tools/，zhcn_ 前缀）

| 脚本 | 用途 |
|------|------|
| `_tools/zhcn_sync.py` | 把子项目语言文件同步进镜像。默认同步所有不一致文件；`--dry-run` 只报告不写入；`--plugin <名>` 指定插件；`--list` 列出登记表。`ADDONS` 登记文件级落点（状态含 `UNINSTALLED` / `NO_LOCALE`），`PATCHES` 登记 **D 类补丁整目录**（逐文件比对后补/覆盖，重装目标插件后可一键恢复） |
| `_tools/zhcn_check_versions.py` | 语言文件首行版本头 vs 镜像 TOC `## Version:` 的基线核对；版本升高 = 插件已更新，需对照 enUS 复查。支持标准版本头与套件旧式头 `-- <名> <版本> (zhCN 汉化 / Ade)` |
| `_tools/zhcn_diff_keys.py` | enUS ↔ zhCN key 齐平比对（缺失 / 多余 / 值相同），支持方括号型、点号型（`REP_TXT.*` / `BINDING_*`）、多行长括号字符串、跨行赋值四种取词写法 + AceLocale 同文件分段（VanasKoS）；enUS 基准支持三种来源：常规赋值文件、`list`（字符串清单表，Fitter）、`scan`（enUS 无 key 表，扫源码 `L[...]` 调用点） |

仓库根 `_tools/` 同时存放 `wow_dict/`（英中词典库工具，规范与用法见
[`../_docs/Localization-Terminology-Workflow.md`](../_docs/Localization-Terminology-Workflow.md) §四）；
本子项目的脚本一律 `zhcn_` 前缀，勿混用。

新增插件时的登记点：三个脚本的登记表（`ADDONS` / `HEADER_FILES` / `SEGMENT_FILES`）+ 本 README 各插件条目。

## 同步规则（更新语言文件后执行）

游戏插件目录通过软链接映射到本项目内的 `z-ref_retail_Interface_AddOns\`（对应
`{游戏安装目录}\_retail_\Interface\AddOns\`）。同步时遵循：

1. **保存位置**：放到目标插件目录下**与其他语言文件相同的位置**
   （A 类多为 `插件目录/Locales/zhCN.lua`，以插件实际目录为准；B 类整体覆盖其多语言单文件）。
2. **注册清单**：
   - A-①（新建 zhCN）：在 `.toc` 或 `locale.xml` 的其他语言文件加载行附近追加 `zhCN.lua` 加载行。
     **不为 TOC 追加多语言元数据**（如 `## Title-zhCN` / `## Notes-zhCN`），保留插件原有的多语言支持。
   - A-②（已有 zhCN）：清单已登记，**无需改动**，直接覆盖文件。
   - B 类：zhCN 表写在文件内部，清单无需改；用项目文件**整体覆盖**游戏对应文件。
   - D 类（外挂补丁）：补丁本身是独立插件，主仓库保存于 `Patches/`，安装 = **整目录镜像**进
     `z-ref_retail_Interface_AddOns\<TARGET>_LocalesPatch\`（已由 `zhcn_sync.py` 的 `PATCHES` 实现，
     `--plugin <补丁名>` 即可；镜像重装/更新目标插件后重跑一次即恢复）。
3. **无对应插件则跳过**：若镜像中不存在该插件目录，不做任何改动（同步脚本自动报 `UNINSTALLED`；
   插件在但上游无本地化机制时报 `NO_LOCALE`）。
4. **只同步最近更新者**：每次只把本次改动过的语言文件同步到游戏目录，不批量重刷全部
   （`zhcn_sync.py --plugin <名>`）。
5. **更新 / 重装插件后必须重新同步**：游戏解压插件会用原版文件覆盖镜像，我们同步的 zhCN 会一并被抹掉
   ——重装或更新任何插件后，跑一遍 `zhcn_sync.py`（详见踩坑记录第 1 条）。

## 各插件本地化机制与处理记录

### MapPinEnhanced（A-②：Phanx 覆盖层补齐，2026-11-15）

- 机制：**Phanx 方法**——`locales/locales.lua` 建 `MapPinEnhanced.L`（metatable 回退返回 key），
  `_imports.xml` 先加载 enUS 全量默认，再按 `[TextLocale]` 加载覆盖文件；
  `locales/zhCN.lua` 上游自带（38KB，机翻底子），有 GetLocale 守卫。
- 落地：复制镜像 zhCN 为项目主档 `MapPinEnhanced_zhCN.lua`（加版本头）→ 补齐 19 条、
  删除 4 条上游改名死条目（`Navigation.Minimap/WorldMap_*` → 4.0.2 改为
  `Navigation.Lock_*` / `Navigation.RouteMaps_*`）→ **600=600，0 缺失 / 0 多余**。
- 新增专名核实：`Shadowforge City` → `暗炉城`（中文维基）、`Xibala` → `希巴拉`、
  `Zalamar` → `扎拉玛`（8.0 官方地图用字）；`The Masonary` → `石匠坊`（无官方流通译名，
  黑石铸造厂分区，社区译法）；Mole Machine 条目值 = 纯地点名（沿用既有风格）。
- 刻意保留（3 条）：`'%s - %s'`（占位格式）、`X` / `Y`（坐标轴）。
  `Location Lexicon` → `地址簿`（MPE 自有词条、非暴雪术语，用户指定译名；无需词典入库）。
- **官方术语对照修正（2026-11-15，用户确认）**：`Dungeon` → `地下城`（原「地牢」）、
  `Raid` → `团队副本`（原「突袭」）、`Vignette` → `小场景`（原「缩略图」）、
  `Whisper` → `密语`（原「低语/耳语」）、`Instance` → `副本`（原「实例」）、
  `Hearthstone` → `炉石`（原「归家石/炉石传说」——**如有特地说明才译为「炉石传说」**）；
  连带修正描述用词 3 处（`请输入城市、地下城…` 等）。六条已入 `wow_dict` term 分类。
- **第二轮术语修正（2026-11-15，用户确认）**：`Track` 系 → `追踪`（本插件无音轨语境；
  原「曲目/赛道/按订单查询/跟踪」均错，`Track by Order` 的 Order=顺序）、`Atlas` → `素材集`
  （游戏素材集合）、`Name` → `名称`；导航方式 `Item=道具 / Flight Taxi=飞行管理员 /
  Phase Change=相位传送 / Tram=矿道地铁`（连带 Tram 乘句式 4 条）。以上已追加进
  `wow_dict` 术语规范与记忆。
- **第三轮术语修正（2026-11-15，用户确认）**：Lexicon 地点搜索的 NPC 服务类型与专业词 19 条
  （Bag Vendor=背包商人、Reagent Vendor=施法材料商、Class Trainer=职业训练师、Blacksmithing=锻造、
  Enchanting=附魔、Tailoring=裁缝、Stable Master=兽栏管理员、Point of interest=兴趣点、Town=城镇、
  Inn=旅店等，全表见 `wow_dict` term 分类 id 94212-94230 与记忆术语表）——原机翻
  「包包摊主/班级培训师/迷人的/量身定制」等全部纠正。Spell/Walking/Flight 系/Portal/Walking 修正见上轮。
  ⚠ 仍存明显机翻（用户未指示、暂保留）：`Ammunition Vendor=弹药供应商`、`Food Vendor=食品摊贩`、
  `Weapon Vendor=武器商人`、`Riding=骑行`（官方技能名「骑术」）、部分条目的「引脚」（Pin 官方语境
  更常用「图钉」）。
- 尺寸档：Tiny → `特小号`（对齐既有 Small=小号 / Default=默认 / Large=大号）。
- 已完成文件：`MapPinEnhanced_zhCN.lua`（同步至镜像 `locales/zhCN.lua`）。
- **2026-12-07 重装恢复**：版本仍 4.0.2，镜像 zhCN 被上游覆盖，键集合 600=600 不变，已回同步主档。

### ParchmentReader（A-①：RegisterLocale 注册表 + 白名单/TOC 双改镜像，2026-11-23）

- 机制：**自建注册表**——`Localization.lua` 定义 `ParchmentReader:RegisterLocale(locale, strings)`
  + `supportedLocales` 白名单（不在名单回退 enUS）；`Locales/enUS.lua` 等 6 个文件调用注册，
  **key=value 同文表**（英文串即 key，406 条）；L 表 metatable 回退。TOC 有 **5 个客户端版本**
  （Vanilla/TBC/Mists/Camelot/正式），各含完整加载清单。
- 落地：主档 `ParchmentReader_zhCN.lua`（`RegisterLocale("zhCN", {...})` 全译 **406 条**）
  → 镜像 `Localization.lua` 的 `supportedLocales` 加 `zhCN = true`（否则白名单拦截回退 enUS）
  → **5 个 TOC** 均在 `Locales\ptBR.lua` 后登记 `Locales\zhCN.lua`（直接改镜像）。
- 现 **enUS 406 / zhCN 406，缺失 0 / 多余 0**。刻意保留 4 条：`Esc`/`Home / End`/
  `Page Up / Page Down`（按键名）、`Parchment Reader`（插件名）。
- 踩坑：TSV 分隔符 `|` 与颜色码 `|cFFD1AD61` 冲突——含颜色码的 9 条 key 被
  `split("|", 1)` 截断，构建脚本改硬编码映射；另注意 `\n` 等转义序列在译文中
  **不做二次转义**（直接作为 Lua 转义输出）。
- 调试信息段（[Editor]/[SavedVariables] 等约 60 条）全译，占位符 `%s`/`%d`/`%.2f%%` 原样保留。
- 工具登记：diff_keys / sync / check_versions，落点 `ParchmentReader/Locales/zhCN.lua`，
  版本 2.7.0 MATCH。

### TaxiCatalog（E 类多语言表注入：主档仅版本头 + 多语言表，2026-11-23）

- 机制：**自建 `STR = { DE, EN }` 双语表内嵌在两个功能代码文件中**（STR 只是该插件为
  多语言表起的表名，非独立语言文件）+ `GetLang()`/`EffectiveLang()` 按
  `GetLocale()`/`DB.lang` 选择。用户指定（2026-11-23）：**不做整文件管理**——
  上游更新/重装时只需更新多语言字段。
- 落地（**E 类多语言表注入模式**，zhcn_sync.py 新机制 `TABLE_INJECT`，表名经
  `head` 参数配置，机制可复用于其他「表内嵌功能代码」的插件）：
  - 主档：`TaxiCatalog/TaxiCatalog_zhCN.lua`（含 ZH 表 8 键）与
    `TaxiCatalog/TaxiCatalog_Ace3_zhCN.lua`（含 ZH 表 31 键 + EN/DE 表补 CHINESE 显示名），
    各为「版本头 + 多语言表 + `--@@` 行级补丁段」，文件名带 `_zhCN` 后缀。
  - **代码分支改动也存主档**（用户指定 2026-11-23）：GetLang/EffectiveLang/语言下拉
    values 共 4 处补丁以 `--@@ patch/old/new/end` 注释段形式附在主档尾部（不影响 Lua
    语法），sync 从主档解析（`_parse_patch_sections`）——主档是唯一权威，登记表不再
    硬编码补丁。
  - 安装 = 整块替换镜像文件中的多语言表定义（括号计数定位）+ 按 `--@@` 段重打行级补丁
    （old/new 带真实行缩进；new 子串已存在视为已打，幂等）。
  - 已模拟「上游重装」验证两次（登记表硬编码版与主档解析版各一次）：破坏镜像侧后
    sync 自动 INJECT 修复完整，复跑 EQUAL，Lua OK，版本 1.3.7 MATCH。
  - ⚠ 上游更新若改动多语言表本身（增删键）或分支代码，需人工把变化合并进主档——
    这正是「只对此字段进行更新」的工作面。
- 译名：飞行目标 / 仅可到达 / 收藏 / 最近目标 / 艾泽拉斯琉璃 等；字体描边选项保留
  Outline/ThickOutline 等引擎枚举词。

### RCT（A-①：AceLocale 新建 zhCN.lua，2026-11-21）

- 机制：标准 **AceLocale-3.0**——注册名 `RdysCrateTracker`，`Locale/enUS.lua` 为默认表
  （`NewLocale(..., "enUS", true)`），其余语言 `NewLocale` 覆盖，`Locale/locale.lua` 用
  `GetLocale(..., true)` 取表挂 `_G.RCT_LOCALE`。TOC 中 `Locale/` 段在所有主文件之前加载。
- 落地：主档 `RCT_zhCN.lua`（版本头 14.5.5）全译 **438 条**（含 3 条跨行/单引号长文本：
  `ADDON_ADVERTISEMENT`、`VERSION_UPDATE_MESSAGE`、`WAR_CRATE_GUIDELINES`），
  TOC 在 `Locale/ruRU.lua` 后、`Locale/locale.lua` 前登记 `Locale/zhCN.lua`。
- 现 **enUS 453 / zhCN 453，缺失 0 / 多余 0**。刻意保留 15 条：插件名 4
  （`ADDON_NAME/TITLE/SHORT_NAME/TRACKER_TITLE`）、按钮字面量 `X`/`Opt`、Discord URL、
  格式串 `WINDOW_LABEL`/`WINDOW_TIMER`/`%dh %dm`、字体表 5 条（字体路径+字体名）。
- 官方地名（wow_dict confirmed）：多恩岛 / 喧鸣深窟 / 陨圣峪 / 艾基-卡赫特 / 海妖岛 / 安德麦。
  `DF`/`DRGF`/`DragonFlight` 三种缩写同指**巨龙时代**，已统一；`Shard`→位面、
  `War Supply Crate`→战争补给箱、`Raid Warning`→团队警告、`War Mode`→战争模式。
- 长 HOWTO 指南共 10 章全译（起始/计时器/位面/掉落/组队/日志/争夺/节奏/停靠/区域/队长/须知），
  保留 `/rct` 命令字面量与 `%s`/`%d` 占位符。
- 工具登记：diff_keys / sync / check_versions，落点 `RCT/Locale/zhCN.lua`（sync 首次
  `SYNC->MISSING` 即创建，复跑 `EQUAL`）；版本 14.5.5 MATCH。

### EmberLedger（A-① 变体：自建框架 localeOverrides 插表，2026-11-19）

- 机制：**自建本地化框架**（非 AceLocale）——`Localization.lua` 内嵌 `local enUS = {...}`
  基线表（**英文串即 key**，141 条）→ 装入 `EL.L` → `localeOverrides` 表按
  `EL.locale` 合并（上游已有 `["ruRU"]` 社区全译）。TOC 第三位加载。
- 落地（**B 类整文件模式**，同 VanasKoS）：主档 `EmberLedger/Localization.lua` 为镜像
  完整副本 + 版本头，在 `localeOverrides` 的 ruRU 表后平级插入 `["zhCN"]` 全译 141 条；
  sync 整文件覆盖镜像。**diff_keys 不登记**（enUS/zhCN 同文件且结构与 SEGMENT 模式不同，
  齐平用一次性脚本比对 enUS 141 / zhCN 141，缺失 0）。
- 专名查证：`Concentration` → `专注`（10.2 现役官方资源名）；`Artisan Moxie`、
  `Imbued Mulch`/`Mulch` 为 12.0「至暗之夜」新系统，Wowhead CN 被地域封锁、社区无权威
  官方译名 → **保留英文**（不臆造，待用户给出口径或官方译名后更新）。
- 译法：`Conc 1/2` → `专注 1/2`、`charges` → `次数`、`Realm` → `服务器`、
  `/el` 命令字面量保留英文、`P1/P2` 保留；Welcome 长文本保留 `\n\n` 结构全译。
- 工具登记：sync / check_versions（版本头规范格式——⚠ 首行括号内不得加后缀，
  HEADER_RE 要求 `（基准 enUS <版本>）` 严格收尾）；版本基线 2.3.5 MATCH。
- **2026-11-30 镜像删除**：当时镜像已无 `EmberLedger/` 目录，`sync` / `check_versions` 报 `UNINSTALLED`；
  主档 `EmberLedger/Localization.lua` 保留备查。
- **2026-12-01 重装恢复**：镜像重新出现 `EmberLedger/`（版本 2.3.5 基线 MATCH），但 `Localization.lua`
  被上游原版覆盖，`zhCN` 块丢失；`zhcn_sync.py --dry-run` 报 `SYNC->OVERWRITE`，按 B 类整文件模式
  执行 `zhcn_sync.py --plugin EmberLedger` 恢复，复查 `zhCN` 块已回、全量 dry-run 无差异。

### Prat-3.0（A-②：PRAT_L 全局共享表补齐，2026-11-17；2026-11-30 升级 3.9.119）

- 机制：与 QuestPrism 同族但已有社区覆盖层——`locales/enUS.lua` 建 `local L = {}` 并挂
  `PRAT_L` 全局表，其余语言文件 GetLocale 守卫 + 同表覆盖，`locales/includes.xml` 分发。
  上游 zhCN.lua 60.5KB（社区汉化底子），enUS 70.9KB。
- 落地：复制镜像 zhCN 为主档 `Prat-3.0_zhCN.lua` → 补齐 **119 条**（ChatTabs 闪烁/高亮、
  CopyChat 透明度、DebugModules、Filtering AI 反垃圾、Font/Frames 透明度、Highlight 公会/自己、
  History 存储位置与回卷时长、LinkInfoIcons 链接信息、Mentions @提及、NewcomersChat 导师/新人、
  PlayerNames 战网客户端图标、Search、ServerNames、SideTabs 侧边标签整块、Timestamps 日期格式）、
  删除 1 条死条目（`AltNames/No arg string given to :addAlt()`——全源码无调用点）。
- 现 **enUS 985 / zhCN 986，缺失 0**。多余 1 条 `Substitutions/current-prompt` 为**活翻译**
  （Substitutions.lua:94 直接 `PL["current-prompt"]:format(...)`，enUS 跨行取值导致 diff 误判——
  踩坑 #2 同款情形，diff 的「多余」是预期状态）。
- **2026-11-26 升级 3.9.118**：镜像重装后补 4 条新增键（`Editbox/Font Size` /
  `Editbox/Set the edit box font size` / `PopupMessage/Match both names` /
  `PopupMessage/Match messages that contain both your first and last name.`），
  并补完 `Substitutions/current-prompt` 尾部未译的 `Click to paste into the chat.`。
- **2026-11-30 升级 3.9.119**：enUS 键集合未变（985），但镜像 zhCN 重装仅剩 864 键（丢 123 条社区补齐），
  直接把主档 986 键回同步；版本头 bump 至 3.9.119，diff_keys 仍为已知「多余 1 / 缺失 0」。
- 刻意保留（值相同 5 条）：`prat`、`AltNames/.*[Aa]lts?$`（正则模式）、
  `AltNames/.*[Tt]wink.*$`（正则模式）、`CustomFilters/<string>`、`TellTarget//tt`（命令字面量）。
- 译名惯例沿用社区版：alt=马甲、main=本尊、Scrollback=回卷、module_name 译中文
  （侧边标签/链接信息图标/提及/新人聊天/调试模块）；时间戳格式串译法沿用
  「时:分 上午(12-小时)」（格式串仅作显示标签，真实格式在代码 `DATE_FORMATS` 的 key 中，
  已核对 Timestamps.lua:42-48 确认翻译安全）。
- 新人频道官方词：Guide=导师、Newcomer=新人。
- 工具登记：diff_keys / sync / check_versions 三处，落点 `Prat-3.0/locales/zhCN.lua`，
  版本基线 3.9.119 MATCH。

### QuestPrism（A-①：全局共享表点号赋值，2026-11-15）

- 机制：**非 AceLocale**。`Locales/enUS.lua` 建 `QuestPrism_L = {}` 全局共享表并直接
  `L.KEY = "value"` 点号赋值；TOC 只登记 enUS，**无 GetLocale 分发**。
- 落地：新建 `Locales/zhCN.lua`（GetLocale 守卫 + 同表覆盖，未覆盖 key 回退英文）+
  TOC 在 enUS 之后登记一行（镜像写入例外）。enUS 之后加载是关键——若放前面会被
  enUS 全量覆盖（同一张表）。
- 特殊结构：`L.HELP_LINES = {...}`（表值）与 3 个 `BINDING_*` `_G` 全局赋值。
  BINDING 保留插件名 `QuestPrism` 英文（值相同 2 条为刻意）。
- 任务分类八类术语：战役 / 重要 / 传说 / 综合（Meta）/ 可重复 / 本地故事 / 活动（Events）/
  低级任务（Trivial）+ 世界任务；指南（guide）支持 Zygor / RestedXP / BtWQuests。
- 已完成文件：`QuestPrism_zhCN.lua`（143 键齐平 0 缺失 0 多余；源码调用点扫描 136 个
  key 全部被 enUS 定义覆盖，无遗漏）。
- 工具适配：`zhcn_diff_keys.py` 登记 `dotted: L\.\w+|BINDING_\w+`（点号型首个 BINDING
  全局混合用例）；`L.HELP_LINES` 表值被 extract 的字符串值过滤跳过，两侧一致不影响齐平。

### ReputationGuide（A-②：已有 zhCN 但缺失 / 大量未译，全局变量赋值型）

- 语言文件位置：`ReputationGuide/locales/`（小写 `locales/`；清单 `locales/locale.xml` 已含
  `<Include file="zhCN.lua"/>`，无需改动）。镜像侧 8 个 TOC 版本一致（现 `2.1.0-release`）。
- 机制：语言文件直接给全局表赋值（`REP_TXT.xxx = "..."` 与少量 `BINDING_*` 全局），
  整个文件包在 `if (GetLocale() == "zhCN") then ... end` 中；英文基准为 `enUS.lua`（含子表 `REP_TXT.Mob = {}` 等）。
- 官方 zhCN 的已修正问题：**缺失 key 4 个**（`REP_TXT.Mob.BoulderfistOgre`、`REP_TXT.Mob.MoshOgg_Spellcrafter`、
  `REP_TXT.elements.name/tip.REP_ShowDarkmoonFaireButton`），且官方 zhCN **漏建 `REP_TXT.Mob = {}` 子表声明**
  （会导致 Mob 赋值直接报错，已补）；**未翻译 value 61 处**已逐条翻译。
- 刻意保留（5 个）：`[G]`/`[M]`/`[Q]`/`[D]`/`[I]` 方括号单字母 UI 标签（`*Short` 键），非可译词汇。
- **2026-11-24 更新补齐（1.6.0 → 2.0.0-release）**：上游大版本新增 85 键，已全部自译补齐——
  详细信息框设置（`settings.showStandingBar`/`showDetailStatistics`/`expandSourcesByDefault`/
  `listFontSize`/`backgroundAlpha`/`allowDetailResize` 等约 20 条）、声望全量同步消息
  （`factionSync*` 5 条 + `showSyncMessages*`）、未知声望来源记录（`record*`/`helprecord`）、
  **手动录入表单全套**（`manual*` 约 45 条：类型/起止/ID/校验/保存提示）+ 联盟/部落描述长文。
  `manualNpcID`（NPC ID）/`manualPvp`（PvP）同文保留。现已 **330 键齐平**（值相同 2 + 刻意保留 5）。
- 结果：key 集合 enUS 245 = zhCN 245，缺失 0、多余 0、值相同 5（即上述刻意保留）。
- 已完成文件：`ReputationGuide_zhCN.lua`（覆盖同步至镜像 `locales/zhCN.lua`）。
- **2026-11-30 升级 2.0.0-release → 2.1.0-release**：以新版镜像 zhCN 为底重建主档——
  保留官方新译文，重放旧主档 51 条既有修正，补回缺失键 `REP_TXT.Mob.BoulderfistOgre` 与
  `REP_TXT.Mob = {}` 子表声明；现 **366/366，缺失 0 / 多余 0**，值相同 2 条为刻意保留。

### VanasKoS（B-多文件：每个 `*_Locale.lua` 内含全部语种段，AceLocale）

- 基线 `12.1.5.3`。语言文件共 **15 个**：根目录 `VanasKoS_Locale.lua` + `modules/` 下 14 个；
  项目子目录 `VanasKoS/` 结构与插件完全一致，同步时**整体覆盖**这 15 个文件（TOC 无需改动）。
- 机制：`LibStub("AceLocale-3.0"):NewLocale("<模块名>", "<语种>")` 按模块注册，
  同一文件里依次写 enUS / frFR / … / zhCN / zhTW 等段；enUS 段多为 `L["key"] = true`（值即 key 本身）。
- ⚠ **关键 1：少数 enUS 值不是 `true`，而是实际显示文本**，此时必须译「值」而非译 key：
  `_UNKNOWN_NAME_` / `_UNKNOWN_REALM_` → 值 `"unknown"` → 译「未知」；
  `Save data gathered in normal mode` → 值 `"Gather in Normal Mode"`；Notifier 的 5 个 key
  enUS 值含 `|cffff00ff...|r` 颜色代码，翻译时必须保留。
- ⚠ **关键 2：enUS 段不是完备基线**。AceLocale 对未注册 key 回退为 key 本身，
  故 zhCN 段里「enUS 没有」的 key 仍会被源码引用并显示中文，**绝不可当废弃 key 删除**。
  实测此类 key 共 34 个（根 13 + Importer 5 + PvPDataGatherer 15 + Synchronizer 1），均在用。
- 缺失标记写法：`--[[Translation missing --]]` 紧邻一行被注释的空译文；补齐时须**同时删掉标记行**。
- 排版约定：zhCN 段的 key 顺序与行首缩进对齐 enUS 段（enUS 首次出现顺序；zhCN 独有 key 排末尾；
  段首注释与 `if L then` / `end` 结构保留，其它语种段完全不动）。
- 上游 enUS 段自带的重复 key（后值覆盖前值、无功能影响）属上游打包问题，**不改动上游 enUS 段**。
- 校验：`zhcn_diff_keys.py --addon VanasKoS`（同文件切段比对），当前 15 个文件缺失 0。
- 已完成文件：`VanasKoS/` 下 15 个文件（已覆盖同步至镜像）。
- **2026-12-07 重装恢复**：镜像 `12.1.5.1 → 12.1.5.3`，15 个 zhCN 段全部被上游覆盖；
  `zhcn_diff_keys.py` 逐一核对 0 缺失（34 条「多余」仍为已知预期，见踩坑 #2），已整体回同步，
  `BASELINE_OVERRIDE` 同步 bump 至 12.1.5.3。

### Krowi_AchievementFilter_Khamuls_ExpMetaAchievementFilter（A-①：AceLocale，机翻精修；2026-11-30 升级 3.1.0）

- 语言文件位置：`Localization/zhCN.lua`（`Localization/Files.xml` 已登记加载，无需改动）。
- 机制：A 类 + AceLocale 子 locale（enUS 建基准，缺 key 自动回退）。
- 原译文为 chatgpt 机翻，其中 **15 个词条值仍为英文**（坐骑收藏设置、RewardPreview 奖励预览、调试设置等
  分区），已补 14 条；`NPC` 官方中文即「NPC」保留不译（该键已随 3.1.0 一并移除）。
- **2026-11-30 升级 2.3.1 → 3.1.0**：enUS 由 52 键缩为 46 键；按用户裁决保留旧主档 7 条被上游改写的共有
  译文（如 `Khamul 的玩具收藏`、`资料片元坐骑收藏设置`、`Khamul 的坐骑收藏`），不跟随新镜像机翻。
  补入 5 个分类键：`Coiled Nightmares`、`Abyss Anglers`、`Breaknecking Races`、`Time Rifts`、`Hearthstone`；
  其中 `Hearthstone` 用于玩具成就分类（`DataSources/ToyAchievements/CrossExpansion.lua:126`），按术语规范
  译 `炉石`，不采用镜像的 `炉石传说`。删除 11 个 3.1.0 已无 enUS 定义、源码也无 `L[...]` 调用的
  RewardPreview/Debug 死键。
- 遗留：部分词条**翻译有误**，待后续单独精修（见踩坑记录第 9 条）。
- 已完成文件：`Krowi_..._zhCN.lua`（46 键齐平，同步至镜像 `Localization/zhCN.lua`）。

### Kemayo HandyNotes 系列（E 类源码级改造 + 简繁成果目录，2026-12-04 重做）

- 目标：11 个 Kemayo HandyNotes 子插件（用户指令删除 `HandyNotes_Directions` 支持），按官方翻译手册区分「handler 界面文本」与「插件 note/label」两类文本。
- 机制分两族：NATIVE 9 个（BFA/Midnight + 8 个 2026-12-04 升级插件，官方 handler 已自带 `ns.AddTranslations` / `ns.translate` / `localedump.lua`）只注入语言文件、加载行与原文直查；LEGACY 2 个（WarWithin、WotLK 旧扁平 handler）沿用最小翻译钩子移植补丁。不整包替换 handler，不做 D 类外挂补丁。
- 源码基线：8 个升级插件 + WotLK 读 `z-ref_retail_Interface_AddOns` 镜像，Midnight / WarWithin 读 `_temp/_Map_Addons_Kemayo` 快照；`_temp` 保持只读。版本为 BFA v47 / BC v27 / Classic v13 / DF v83 / Legion v57 / Mists v54 / SL v102 / TH v51 / Midnight v74 / WarWithin v112 / WotLK v32。
- 成果目录：`Kemayo_HandyNotes/plugins/<AddonName>/`（11 个完整插件，可手动复制到 AddOns）；主档 `Kemayo_HandyNotes/master/` 为唯一权威。`_kemayo_build.py --sync` 会把与源码不同的本地化文件写回镜像中已安装的插件（本次实写 Midnight 14 / WarWithin 19 个文件，其余镜像已含一致内容）；不走 `zhcn_sync.py`。
- 规模：2371 条译文（2081 note/label + 127 动态拼接/函数片段 + 56 分组显示名 + 107 界面文本）。简体参考 Zarillion 命中 227 条；繁体由简体经 OpenCC `s2twp` 转换并优先采用 Zarillion 繁体参考 64 条，术语写入 `wow_dict`（id 94236–94242）。`GLYPHS` / `BAG_FILTER_JUNK` 暴雪全局文本已改为 `L["Skyriding Glyphs"]`＝驭空术魔符／天空騎術雕紋、`L["Junk"]`＝杂物／雜物；127 条动态片段在构建时按 key 包裹，运行时上色与拼接结构保留。
- 工具链：`_kemayo_extract.py` / `_kemayo_zhTW.py` / `_kemayo_build.py` / `_kemayo_verify.py` 均在 `wow_Locales_zhCN/Kemayo_HandyNotes/_tools/`；详细命令、安装步骤、存疑译文与上游更新流程见该目录 `_README.md`，开发计划见 `_Locales_Kemayo_HandyNotes-DevPlan.md`。
- 2026-12-04 补译：BC/WotLK 的 `Spirit Healer` 按用户指定译为「灵魂医者」（繁体「靈魂醫者」），以 `EXTRA_KEYS` 白名单保留 `{npc:6491:Spirit Healer}` 原文键，简繁主档与镜像已同步；术语入 `wow_dict` 的 `npc` 分类（id 94244）。⚠ 不可从已同步镜像重跑 `_kemayo_extract.py --extract`，否则 dynamic 键丢失；增量补键须用主档恢复键表。
- 校验：11 插件简繁主档齐平、578 个成果文件 Lua 语法通过、连续构建哈希差异 0、源码哈希 568 条（镜像同步差异按成果一致性放行）。镜像 11 个插件的 `locale/{zhCN,zhTW}.lua`、`handler/locale/{zhCN,zhTW}.lua` 与加载行逐插件复查通过；尚未做游戏内 `/reload` 验证。
- 上游反馈（不含 Directions）：`Kemayo_HandyNotes/_feedback/` 的 F1/F2/F3 三个按 handler 机制分组的「仅改动文件 + diff」zip 已于 2026-12-01 通过 GitHub/CurseForge issue 附件发送完毕（本地 zip 已清理）；英文反馈稿与中文备忘稿保留为发送记录，不用 PR。上游 2026-12-04 的更新已采纳同构的翻译机制。

### MinimalArchaeology（A-①：AceLocale，文件存在但译文残缺）

- 语言文件位置：`addon/locales/ZhCN.lua`（**首字母大写**，作者命名如此；`Locales.xml` 已登记，无需改动）。
- 机制：A 类 + AceLocale。另一 `addon/locales/DigSiteLocales/ZhCN.lua`（挖掘场地名）作者已提供且完整，**无需维护**。
- 原有 13 处 `--[[Translation missing --]]`（值仍英文），已全部填充（化石密文提示、边框样式/颜色/粗细/
  按钮位置/现代边框自定义等）并移除缺失标记；主文件 **322 键**与 enUS 齐平、占位符一致。
- **2026-11-24 例行更新核对**：镜像 `12.1.2 → 12.1.3`，键集合不变（322=322 缺失 0），仅版本头 bump。
- **2026-12-07 重装核对**：镜像 `12.1.3 → 12.1.5`，键集合不变（322=322 缺失 0），zhCN 被上游覆盖后已回同步，版本头 bump 至 12.1.5。
- 已完成文件：`MinimalArchaeology_zhCN.lua`（同步至镜像 `addon/locales/ZhCN.lua`）。

### MouseoverActionSettings（A-①：zhCN 是空壳，全量自译）

- 语言文件位置：`Locales/zhCN.lua`（根目录 `locales.xml` 已登记，无需改动）。
- 机制：A 类；`local addonName = ...` 取模块名。原 zhCN 为**纯空壳**（0 条译文）。
- 全量自译 **188 键**；enUS 的 `create_module_info_field` 等值用 `\124cFF..\124r`（`\124`=`|`），
  按约定已转为常规 `|cFF..|r`；`HUD` 保留不译；部分 `*_update_desc` 键 enUS 本身就是空串，照留空。
- 该插件 TOC **没有 `## Version:`**，版本头按上文特殊写法登记。
- 已完成文件：`MouseoverActionSettings_zhCN.lua`（188 键齐平，同步至镜像 `Locales/zhCN.lua`）。
- **2026-11-30 重装恢复**：镜像 zhCN 被上游重装成 5 行空壳，补译新增 4 键
  （`DamageMeter`、`weapon_drawn_update_delay_timer_name/name/desc`）后回同步主档；现 188/188 齐平。
- **2026-12-07 重装恢复**：TOC 仍无版本号，镜像 zhCN 再次被覆盖，188/188 键集合不变，已回同步主档。

### TLDRMissions（2026-11-13 卸载，2026-11-24 重装恢复维护）

- 曾维护至镜像 `12.1-002`（`Locales/zhcn.lua` 全小写落点，90 键齐平）；2026-11-13 镜像更新后
  插件被卸载（整个目录消失），主文件保留以备重装。
- **2026-11-24 重装**：版本 `12.1-003`（分客户端 TOC 有版本号，主 TOC 仍无），90=90 缺失 0
  （此版本仅微调，键集合不变），版本头已 bump 并恢复同步。
- **2026-12-07 重装**：版本 `12.1-004`，90=90 键集合仍不变，zhCN 被覆盖后已回同步，版本头 bump。

### Altoholic / DataStore 套件（已安装并同步，2026-11-13）

- 套件为 **AddonFactory:SetLocale 注册表型**（`local L = AddonFactory:SetLocale(addonName, "zhCN")`），
  每模块独立 `Locales/zhCN.lua`，由各自 `Locale.xml` 加载（均自带 zhCN 登记，清单无需改动）。
- 镜像版本：Altoholic 9 模块 `12.1.007`、DataStore 8 模块 `2026.10.14`，与语言文件版本头基线完全一致；
  已用 `zhcn_diff_keys.py` 逐模块核对（如 `Altoholic_Options` 268=268、`Altoholic_Summary` 285=285），**0 缺失 / 0 废弃**。
- 17 个模块文件已同步至镜像各模块 `Locales/zhCN.lua`；套件版本头用旧式格式
  `-- <模块名> <版本> (zhCN 汉化 / Ade)`（`zhcn_check_versions.py` 已兼容）。
- ⚠ **DataStore_Talents 不再维护落点**：新版上游移除了该模块的本地化机制（无 `Locales/` 与 `Locale.xml`），
  项目文件 `Altoholic/DataStore_Talents_zhCN.lua` 保留备查，同步脚本报 `NO_LOCALE`。
- ⚠ 其余 8 个 DataStore 模块（Achievements / Agenda / Containers / Currencies / Pets / Reputations /
  Spells / Stats）上游本就**无本地化机制**（纯数据层、无可翻译字符串），本项目不维护，属正常排除。
- ⚠ 上游打包痕迹（旧镜像实测）：`DataStore_Talents` 目录内曾混有 `DataStore_Quests.*` 副本、
  两模块 enUS/zhCN 内容完全相同；若上游日后把 Talents 的 enUS 改成真正天赋文本，译文须拆开处理。
- **2026-11-30 重装恢复**：`Altoholic_Characters` 的 zhCN 被覆盖 1 行
  （`Invalid tradeskill link` 由「无效的专业技能连结」变为「无效的技能连结」），已回同步主档；
  其余 17 个套件文件 EQUAL。

### Fitter（A-②：覆盖层补齐 + 译名修正，2026-11-13）

- 机制：`Locales/Localization.lua` 建 `ns.L`，`__index` 回退返回 key；`Locales/enUS.lua`
  是**字符串清单表**（`local strings = {...}`，权威 key 清单），各语种文件按 key 覆盖。
  TOC 已登记 `Locales\zhCN.lua`（清单无需改动）。
- **2.12.2 重构（2026-11-14）**：上游把 `Localization/` 目录改名为 `Locales/`，zhCN 落点变为
  `Locales\zhCN.lua`（sync 登记已跟着改）。对照 enUS 2.12.2 全量清单 **399 条**补齐 95 条
  （条件系统/宏/角色导出/分享/后备坐骑/区域情境联动），删除 7 条失效 key（4 条为 2.12.1
  提取器截断产生的「半截串」、3 条新版已改写），现 **399=399，0 缺失 / 0 多余 / 0 值相同**。
- **2.12.3（2026-11-14）**：上游纯 bugfix，enUS key 集合不变（399=399 复核通过），
  仅版本头 bump 与镜像同步。
- **2.13.0（2026-11-17，镜像更新后复查）**：enUS 新增 4 条「坐下（Sit）」活动词条
  （含德鲁伊坐骑宏替换长串 1 条），已补译；现 **403=403，0 缺失 / 0 多余**，
  版本头 bump 与镜像同步（重装被抹后已重跑 sync 恢复）。
- 译名修正：`座骑` → `坐骑`（官方用字）、favorite 系 → `最爱`、`Astral Recall` → `星界回溯`、
  `Nazjatar` → `纳沙塔尔`（原「纳斯雅塔尔」有误，词典 confirmed）。
- 新增专名核实：G-99 Breakneck → `G-99疾飙飞车`（游戏内官方译名）、Undermine → `安德麦`、
  Zen Flight → `禅意飞行`（Wowhead CN spell=195197）。
- 修饰键 `Alt`/`Ctrl`/`Shift` 保留英文同值（官方按键名不翻译）。
- 格式约定：**每行一个 key**（`["key"] = "value",`），不合并多条到同一行。
- enUS 基准为清单型，`zhcn_diff_keys.py` 以 `enus_mode="list"` 登记；
  版本头 `-- Fitter 2.12.2 · zhCN 本地化（基准 enUS 2.12.2）`。
- 节日名取官方日历用词：新年节 / 爱就在空中 / 贵族花园节 / 儿童周 / 仲夏火焰节 / 美酒节 /
  万圣节 / 亡者节 / 朝圣者的恩赐 / 冬幕节 / 暗月马戏团 / 魔兽世界周年庆。
- **2026-11-30 镜像删除**：当前镜像已无 `Fitter/` 目录，sync 报 `UNINSTALLED`；本次不处理，
  主档 `Fitter_zhCN.lua`（403 键）保留备查，重装后按既有流程恢复同步。

### TipTac / TipTacItemRef / TipTacOptions（新类型：语言机制注入改造，v26.11.11，2026-11-26）

- 判定：TipTac 四件套（Frozn45，**无任何本地化机制**，纯英文硬编码；`_temp/_CN` 社区汉化版
  基于旧版 **26.09.03** 且为**硬编码直接替换**——官方已更新至 26.11.11 并新增 `_Forever.toc`）。
  TipTacTalents 无任何用户可见文本（CN 版零改动），不处理。
- **改造方案（英文原文作 key）**：源码显示文本 `"English"` → `L["English"]` 引用；locale.lua
  加载器按 `GetLocale()` 选 zhCN 表、否则 enUS 表（值=原文），缺键回退 key 原文——英文用户
  零感知。三插件独立全局表 `TTL`/`TTIRL`/`TTOL`。
- **改造规模**：ttCore 26 处（21 键）、ttItemRef 68 处（42 键）、ttOptions 845 处 + ttLayouts
  53 处（719 键）；18 个 TOC 各插 `locales\{enUS,zhCN,locale}.lua` 三行（enUS/zhCN 先于
  locale.lua 加载）。
- **译文来源与裁决**：
  - CN 版 diff 自动提取映射 780 条（贪心串对齐）→ 人工审阅修正：**CN 系统性错译**
    reaction→「默认」全部改为「反应」（14+ 条）；颜色项贪心错位按 CN 原文对回（Tapped
    Color 修正为「已攻击颜色」——CN「点击颜色」错译）。
  - **26.09.03→26.11.11 新增文本自译**（CN 版没有）：if_ 区段约 60 条（任务/货币/成就/
    战斗宠物/幻化外观幻象套装/导灵器/精华/符文之力/法术书弹出/宠物动作的 ID 显示与
    品质色边框选项）、ID 行 28 条（ItemID/SpellID/QuestID 等）、低血量血条颜色 4 条、
    Tooltip Scale 等。`{caption:`/`{error:`/`{highlight:` 标记语法**保留英文只译文本**
    （CN 版 ttLayouts 曾把标记改中文——错误，不采纳）。
  - 刻意保留：`----- {highlight:...} -----` 技术分隔行（纯占位参数）、cfg 内部键、
    `MOD_NAME .. " - Xxx"` 框架注册名、Shift/Ctrl/Alt 键名、TacoTip/TipTac 产品名。
- **工具链**：sync 登记全部 28 文件（3 locales×3 + 源码 4 + TOC 15——**源码与 TOC 均为
  成果，上游更新后全量重放**）；check_versions（TipTac/locales/zhCN.lua 子路径，基准
  26.11.11）；diff_keys enus=locales/enUS.lua（key=原文的参考基准文件，生成物）。
- **校验**：782 键全齐平（缺失/多余 0）、7 文件 Lua OK、sync 幂等 EQUAL、check_versions
  全 MATCH、剩余英文枚举仅 1 条合理保留项。
- **经验教训**（提取管线三坑，后续同类改造直接复用 _tt_* 脚本）：
  1. 字面量替换必须**整串消费**（含两侧引号）——只换引号内文本会留下 `label = "L["..."]"`
     嵌套错乱；
  2. 行级白名单判定 prefix 取 `m.start(0)`（开引号之前）——取 `m.start(1)` 会含开引号导致
     闭合段模式永不匹配；
  3. 枚举「剩余英文」的排除规则（cfg[/_G[/`L[` 引用内串）必须放在 **list key 分支之前**——
     `TTOL.L["key"]` 的 `[` 会被 `\[\s*$` 误判为 list key 位置。
- **线上加载顺序报错修复（2026-11-26 当日）**：`enUS.lua:2/zhCN.lua:4 attempt to index global
  'TTL'` + `ttOptions.lua:897 attempt to index global 'TipTacLayouts'` + `/tip` 打不开。
  根因：① 语言文件在 `locale.lua` 之前加载却依赖它初始化全局表；② `TipTacOptions.toc`
  中 `ttLayouts.lua`（顶部用 `TTOL.L`）排在 locales 之前。修复：enUS/zhCN 各自幂等
  `<VAR> = <VAR> or {};` 自初始化；5 个 TipTacOptions TOC 的 locales 块前移至 ttLayouts
  之前。
- **二次修复（同日）**：仅初始化全局表不够——`TTL.enUS[...]`/`TTL.zhCN[...]` 仍需子表，
  否则 `attempt to perform indexed assignment on field 'enUS' (nil)`，语言表全空 →
  **设置界面显示英文**（L 元表缺键回退 key 原文）。六个语言文件均补
  `<VAR>.enUS/<VAR>.zhCN = <VAR>.enUS/<VAR>.zhCN or {};`。
  **经验：注入 locale 时每个使用它的文件必须幂等初始化「全局表 + 子表」全链路；TOC 中
  locale.lua 必须先于所有引用 `L` 的源码；判据不能只看 Lua 语法，须做加载序静态验证
  （_tt_verify.py 式：初始化顺序 / 选表 / TOC 顺序 / 源码首行 L 引用四联检）。
- **三次修复：内部名/标记被误译（同日）**：`StripTextures(obj=nil)` 报错——改造时白名单
  `.. $`（拼接右段）规则把 `_G[...]` 内部全局名拼接也当成显示文本，4 处 L 引用回退
  字面量：`_G[tipName.."Backdrop"]`、`_G[ownerName.."Icon"]`、
  `_G[PARENT_MOD_NAME .. "Talents"/"ItemRef"]`（zhCN 下曾变成 `背景/图标/天赋/物品信息`
  → 找不到帧/插件）。另发现 CN 版把 `{caption:` 标记改成 `{模块:` 的错误被提取管线
  吸收，zhCN 表该键已恢复原文（否则 AddMessageToChatFrame 色码解析失效）。
  **经验：`..` 拼接白名单必须排除 `_G[...]` 内部名上下文；标记语法（`{xxx:`/`|c` 色码）
  要单独校验译文不得改变标记本体。**

### AuctionMaster（A-①：语言文件缺失新建，自研 Locale 注册表，2026-11-24）

- 判定：`AuctionMaster` v11.8.4（Udorn，`X-Localizations: enUS, deDE`）有自研 locale
  机制但无 zhCN——`src/locale/Locale.lua` 注册表（`AM.Locale.Texts(code)` 填表 + enUS 为
  base 叠加覆盖 + `AM.L` 元表缺键返回 key），`Core.lua` 启动时 `Locale.Apply(GetLocale())`
  **按客户端语言自动生效**（另有 `/am locale` 开发者 override）→ 新建 `src/locale/zhCN.lua`
  + TOC 登记即生效，A-①。
- 主档：[`AuctionMaster_zhCN.lua`](AuctionMaster_zhCN.lua)（版本头 + 464 键全量自译，
  分段与键序对齐 enUS.lua）。键为**固定 key**（`SCAN_BAR`/`LEDGER_NET` 等 18 段），非英文原文。
- **TOC 登记**：镜像 `AuctionMaster.toc` 的 `src/locale/deDE.lua` 行后加 `src/locale/zhCN.lua`
  ——TOC 行是成果的一部分，**上游重装/更新后需重打**（sync 只管语言文件）。
- 术语：完整扫描/市场价/账本（Ledger）与日志（Journal）/捡漏（Bargains）/挂售/退回/押金/
  拍卖行抽成（AH cut）/分解（Disenchant）；`Warband bank`=战团银行（官译）。
- 校验：464=464 缺失 0、占位符不一致 0、值相同 4（`%d/%d`/`<=`/`AuctionMaster`/`Discord`
  合理同文）；落点 Lua OK、sync 幂等 EQUAL、check_versions MATCH。
- 工具链：sync `SYNC_FILES`、check_versions `HEADER_FILES`、diff_keys `ADDONS` 三处登记
  （routine 维护全可用）。

### BetterBlizzFrames / BetterBlizzPlates（A-②：官方收录 zhCN + 社区修正版对比裁决，2026-11-24；2026-11-30 升级 BBF v2.2.4b / BBP v2.2.6c）

- 判定：官方已自带**全量覆盖**的 zhCN（现 BBF v2.2.4b 1948 键、BBP v2.2.6c 2212 键，
  均与 enUS 键集合完全一致）；`_temp/_CN` 下有社区修正包（旧版本 v2.2.3c/v2.2.5c，
  仅改 zhCN.lua + 源码注入）。
- **对比裁决**（键级 diff：BBF 928 译值不同 = 纯标点 394 + 实质 534；BBP 519 = 47 + 472）：
  实质差异绝大多数是排版风格（CN 版半角标点紧贴 vs 官方全角规范），少数真实译法差异中
  **官方版整体占优**（术语保守、姓名板 340 处统一）。CN 版贡献的是方向提示：
  `Retail`→「正式服」（官方版错译「零售」，BBF 2 键）、`Pandemic` 应译出（官方版保留英文，
  CN 版译「恶疾」方向正确；共 21 处值内替换，2026-11-26 用户以 Forever 服技能
  spellID=427712 确认官译即「恶疾」）、`Forever`→官方译名「无限」（CN 版「无限服」方向正确，见下条更正）。
- 修正落地（主档＝官方 zhCN 全文 + 受控修正，脚本生成）：
  `BetterBlizzFrames_zhCN.lua`（零售→正式服 2 键 + 值内 Pandemic→恶疾 + Forever 16 键）、
  `BetterBlizzPlates_zhCN.lua`（值内 Pandemic→恶疾 11 键 + Forever 6 键）。
  键集合/键序/键名不动。
- **Forever 官方译名更正**（2026-11-24，用户提供启动器截图证实：暴雪官方译名为
  《魔兽世界》："无限"，"冒险永无止境"）：初版误判「无限」为 CN 版自创而保留英文 Forever，
  已纠正——值内 `Forever`/`WoW Forever`/`WoW: Forever` 统一改为「“无限”」（BBF 16 键、
  BBP 6 键，整键精确替换 + 长串局部替换）；`Retail/Forever` 并列表述统一为「正式服/“无限”」。
  **经验：客户端版本名是否为社区自创，先查官方启动器/官网译名再裁决。**
- **刻意不改**：`%1$s`/`%2$s` 位置参数（BBF `Tooltip_Icon_Tweaks_Move` 语序调换需要，
  koKR/deDE/zhTW 官方翻译同写法，客户端支持）；CN 版的源码注入（968 行中文更新公告）与
  去 Patreon 改动——超出翻译范畴，不采纳。
- 校验：现键数 1948/2212 双 0 缺失、值内 Pandemic/零售/Forever 残留均 0、双 Lua OK、
  sync EQUAL 幂等、check_versions MATCH、diff_keys untranslated 5/2 条均合理（A/B 单字母、
  Icon_Pvp、Name_Bg_SharedMedia、Snowfall_Keypress、Toggle_PvE/PvP 等技术名/缩写）。
- 工具链：sync/check_versions/diff_keys 三处登记。⚠ 此类「官方收录 zhCN + 修正」插件
  上游更新后会整体覆盖镜像 zhCN.lua——例行体检时 diff_keys 对照后**直接把修正重放**。
  版本头首行必须保持规范格式（`（基准 enUS <版本>）` 后直接闭括号），附加说明放次行，
  否则 check_versions 正则不识别。
- **2026-11-26 升级 v2.2.4**：以镜像官方 zhCN 全文为底重放修正——补齐 **27 条新增键**
  （Test Castbars / Dispel Glow / Humanoids only / Show out of combat / Hide Calendar 等，
  新增文案中的 Forever 按既有口径改「无限」），删除 **4 条上游已移除死键**
  （`Beta_Warning_Text`、`Msg_Midnight_Early_Beta`、`Tooltip_Castbar_Test`、`Tooltip_Need_Pet`），
  采纳 **7 条上游新译值**（`Icon_Tweaks`、`Move_Names`、Player/Focus/Target 三条 clickthrough
  提示、`Tooltip_Hide_Prestige_Badge_Desc`、`Tooltip_Filter_System_Messages`——后者补回新增
  警告 Atlas 图标），继续保留此前 28 条官译修正；现 **1944/1944，缺失 0 / 多余 0**，
  版本 v2.2.4 MATCH。
- **2026-11-30 升级 BBF v2.2.4b / BBP v2.2.6c**：镜像官方 zhCN 被上游覆盖掉修正词，
  重新以新版镜像 zhCN 为底重放受控修正（BBF Forever 17 键 / 零售 2 键 / Pandemic 10 键，
  BBP Forever 8 键 / Pandemic 11 键），并补齐 BBP 两条新增长文本中的「无限」；
  现 **1948/1948、2212/2212，缺失 0 / 多余 0**，值内 `Forever`/`零售`/`Pandemic` 残留 0，版本 MATCH。
- **Pandemic 官译更正**（2026-11-26，用户确认）：Forever 服技能 **spellID=427712** 官方中文为「恶疾」，
  此前按社区判断写入的「瘟疫肆虐」全部作废。BBF/BBP 共 21 处值内替换统一改为「恶疾」，
  `CooldownManagerCentered` 的 `Hide Pandemic Glow` 也由「隐藏刷新窗口发光」改为「隐藏恶疾发光」；
  已入 `wow_dict` 的 `spell` 分类（Pandemic / 恶疾 / 427712）。

### BetterBlizzQueue（新类型：语言机制注入改造，v1.1.5，2026-11-24）

- 判定：Bodify 小插件（BBF 同作者，队列弹出计时器），**无任何本地化机制**，retail 与
  classic 两套源码（主 TOC + 5 分客户端 TOC）共 13 处硬编码英文。
- **多语言改造**（用户指定仅 enUS + zhCN）：
  - 新建 `locales/locale.lua` 加载器：`BBQL` 全局注册表，`GetLocale()` 选表、缺键回退
    enUS；TOC 中语言文件先于主 lua 加载。
  - 新建 `locales/enUS.lua` / `locales/zhCN.lua`：13 键（固定 key：`QUEUE_EXPIRES_IN`/
    `DUNGEON_POPPED_*`/`POPPED_*`/`SAFEQUEUE_CONFLICT`/`BBF_INTEGRATION`/`SETTINGS_TITLE`/
    3 个复选框/`CHAT_PREFIX`）。**逐条赋值统一用局部变量 `L.xxx = "..."`**（RG 的
    `dotted` 口径同构）——初版用 `BBQL.enUS = { ... }` 表结构 diff_keys 解析到 0 键，
    表内项无点号前缀不可解析。
  - 两个源码文件各 12 处替换（`local L = BBQL.L` 注入 + 13 处字符串改 L 引用），脚本
    逐条断言恰好命中 1 次 + 硬编码残留检查；6 个 TOC 各插入 locales 三行。
- 术语：队列即将过期/队列立即弹出/地下城队列在 %s 后弹出/启用 5 秒预警音/隐藏其他计时条
  （如 BigWigs）；`CHAT_PREFIX` 的 `QueueTimer:` 译「队列计时器:」（色码保留）。
- 工具链：sync 登记全部 11 个文件（3 locales + 2 源码 + 6 TOC，**源码与 TOC 均为成果，
  上游更新后全量重放**）；check_versions（版本头在 locales/zhCN.lua，`TaxiCatalog` 式
  子路径登记）；diff_keys `dotted: r"L\.\w+"`。⚠ 首次落盘镜像需先建 `locales/` 子目录
  （sync 不自建父目录，缺目录报 `NO_LOCALE`）。
- 校验：13=13 缺失 0、5 文件 Lua OK、sync 幂等 EQUAL、check_versions MATCH。
- 经验：新语言键形态要与 diff_keys 既有口径对齐（`L["KEY"]=` 或 `X.y.z=` 逐条赋值），
  纯表构造 `{ KEY = "..." }` 无法被解析。

### CooldownManagerProfiles_LocalesPatch（D 类外挂补丁：由 _temp 旧 ADE 迁移，2026-11-24）

- 目标插件判定：`CooldownManagerProfiles` 2.3.1（AqueGen）**无任何本地化机制**——无
  AceLocale/语言目录，文案硬编码在 `UI.lua`（102KB）/`Settings.lua`/`ProfileStore.lua`/
  `Presets.lua`，控件全部为标准类型、frame 名规律清晰 → D 类外挂劫持补丁。
  **手册原型即此补丁**（`_Locales_zhCN_External-Locale-Patch-Handbook.md` §6 示例列全）。
- 来源与迁移：`_temp/_old_ADE/CooldownManagerProfiles_LocalesPatch/`（旧 ADE 项目成果，
  字典 157 键基准 2.3.0）→ 按手册 Checklist 迁入
  `Patches/CooldownManagerProfiles_LocalesPatch/`（Lang_zhCN.lua + LocalesPatch.lua + TOC）。
- 字典核对（基准 2.3.0 → 2.3.1，157 键逐条比对）：
  - **比对方法**：模拟 hook 去色逻辑——先把源码剥 `|cxxxxxxxx`/`|r` 再查 key（直接 raw
    比对会因色码大量误报失效）；反向从源码抽取 `:SetText(` 字面串查字典，剔除拼接前缀
    （尾部 `..` 续行）与 `' '`/`'v'`/`'|cFF'` 等噪音。
  - 结论：真失效仅 2 键——`Import failed.`（2.3.1 移除，导入失败改由 `%s` 动态消息承载）、
    Settings 长描述（改为动态拼接，hook 不可覆盖）；真缺失 2 键——`Delete Template`/
    `Paste from Clipboard`（2.3.1 新增按钮）。字典 155 → 157。
  - `LocalesPatch.lua` 机制锚点 2.3.1 全部有效（`CMP_` 弹窗 key 前缀、`CM Profiles\n\n`
    POPUP_PREFIX、`CooldownManagerProfilesFrame`/`Cooldown Manager Profiles` frame 名、
    Settings 分类名、LDB label `CM Profiles`），原样迁移。
- TOC 按手册模板重写：`Interface: 120001, 120005, 120007, 120100`（与目标主 TOC 一致）、
  Title「多语言支持」、`Dependencies: CooldownManagerProfiles`、Version 1.0.1。
- 工具链：sync `PATCHES` 登记，整目录落盘镜像 AddOns 根（首次 NEW x3，复跑 EQUAL x3）；
  D 类不参与 check_versions（同 Retrace 先例）。
- 已知保留英文（hook 局限，手册 §11）：仅 `AddLine` 追加行（tooltip 详情行前缀与长说明）。
- **2026-11-24 二轮补全**（版本仍 2.3.1，目标＝消灭 hook 可达范围内的残留）：
  - **弹窗前缀双形态适配**：2.3.1 弹窗 text 前缀 `CM Profiles\n\n`（2 个长提示弹窗）与
    `CM Profiles\n`（14 个输入类弹窗）并存，原加载器只剥双换行 → 单换行弹窗全部漏翻；
    `LocalesPatch.lua` 改为 `POPUP_PREFIXES` 表长前缀优先、命中后拼回原前缀。
  - **拼接常量整串作 key**：Settings 面板信息段（多行常量拼接经 `SetText` 显示）以拼接
    结果整串作 key 补译；`None` / `Select a profile on the left` 两条「色码常量+纯常量」
    形态同法补齐。核对脚本口径：`SetText(...)` 到平衡括号抽取、按 `..` 分段求值常量段。
  - **修复迁移脚本插入 bug**：上轮「2.3.1 新增」4 键被误插到文件尾 `CMPLang or {...}`
    初始化表内、随即被 `CMPLang.zhCN = L` 覆盖而从未生效；已移入 `L` 字典并恢复注册表为
    `CMPLang = CMPLang or {}`。教训：向「`local L = {...}` 表尾追加」的脚本应定位
    `local L` 表的闭合 `}`，而非 `rindex("}")`。
  - 补齐后复检：弹窗 text 缺失 0、可提取常量缺失 0（字典 160 键）。**含 `%s` 的弹窗
    消息实际可覆盖**——`dialog.text` 层整串查表（格式串作 key）命中后替换，`%s` 照常
    format；此前「保留英文」的判断过悲观，真正不可覆盖的只有 `AddLine` 与运行时变量拼接。
- 与另一开发者版本对比（`_temp/_old_ADE/CooldownManagerProfiles_zhCN/`，单文件
  字典+加载器合一、128 键，2026-11-24）：仅吸收 3 处——补 `Sync from Blizz`/
  `Load to Blizz` 2 个短形态键（2.3.1 源码中与长版 `...Blizzard` 并存）；`Create a Copy`
  采其译法「创建副本」（语境=导入冲突弹窗，原译「复制并添加」不贴切）；清理旧 ADE
  继承的 3 个重复键。其余独有键均为过时/失效形态：其弹窗 key 按「拆段」登记且
  `WARNING:` key 带色码（违反去色规范），2.3.1 弹窗整串含新增第二段
  （`Blizzard's Cooldown Manager does not support...`），整串匹配下全部失效；
  我方字典弹窗 key 为完整整串（含第二段），无此问题。

### CooldownManagerCentered（A-②：AceLocale 覆盖层，社区汉化底子 + 6.0.0 新增，2026-11-24）

- 语言文件位置：`locales/zhCN.lua`（小写 `locales/`；根目录 `local.xml` 已登记，无需改动）。
- 机制：A 类 + AceLocale（enUS `NewLocale(..., "enUS", true)` 为默认，zhCN 覆盖层缺 key 回退）。
- 译文底子：**社区爱好者汉化**（`_temp/CooldownManagerCentered_CN`，基于 5.12.1，510 条无死条目），
  按其原有风格（半角标点、`%s` 紧贴中文）沿用；未做全局标点重排。
- **5.12.1 → 5.12.2 新增 5 条**（编辑模式锚定 / 暴雪可见性设置冲突提示，`core/anchoring.lua` +
  `modules/visibility.lua`，均为 `%s` 格式串，`%s` 实参为查看器名 / 高亮的暴雪设置名 / 蓝色高亮的
  `HUD_EDIT_MODE_MENU`（官译「编辑模式」），色码结构已保留），插入位置对齐 enUS 行序。
- 刻意保留（1 条）：`Slug`（自定义字体 flag 名，各语言版本均同值）。
- **6.0.0 新增 12 条**（2026-11-24 补齐，自译）：追踪器汇总文案（`Tracked spells & items`/
  `Assigned auras: %d`/`Buff Container %d`/`%d custom` 等计数与汇总串）+ 德鲁伊形态隐藏
  （`Hide in Form`/`Hide out of Form`/`Hide in %s`——`%s` 为形态名，`druidForms.lua`）。
  `Slug` 仍保留；现已 **527 键齐平**，版本头 bump 至 6.0.0。
- 已完成文件：`CooldownManagerCentered_zhCN.lua`（同步至镜像 `locales/zhCN.lua`）。
- **2026-11-26 术语同步**：`Hide Pandemic Glow` 由「隐藏刷新窗口发光」改为「隐藏恶疾发光」——
  Pandemic 官译为「恶疾」（Forever 服技能 spellID=427712，见 BBF/BBP 条目）。
- **2026-12-07 重装核对**：镜像 `6.0.0 → 6.0.1`，zhCN 被覆盖，键集合 527=527 不变，已回同步并 bump 版本头。

### Questwise（已停止支持，2026-11-13）

- 插件不符合使用需求，决定不再提供支持。当天的 A-① 产出（`Questwise_zhCN.lua`、
  镜像 `Locales/zhCN.lua` 与 TOC 登记行）已全部移除，三脚本登记已撤销。
- 遗留经验保留在踩坑记录 #13/#14（A-① 加载清单登记、scan 型 enUS 基准），工具的
  `scan` 模式作为通用能力保留。

### Retrace（D 类：外挂汉化补丁，2026-11-13）

- 判定**适用（有限覆盖）**：无任何本地化机制、文本走标准控件 `SetText`/`AddLine`；
  有具名锚点 `RetraceReplayFrame`、`RetraceMinimapButton`，另有两个无名根帧可从插件表取引用
  （`Retrace.xpBarFrame`、`Retrace._BuildOptions()` 返回的设置面板，首次构建后有缓存）。
- 补丁：`Patches/Retrace_LocalesPatch/`（TOC + `Lang_zhCN.lua` + `LocalesPatch.lua`），
  已镜像到 `z-ref_retail_Interface_AddOns\Retrace_LocalesPatch\`；字典 **98 条**，全部经
  「Lua 反转义后与源码字面量逐字一致」校验（含前导双空格、`|cff` 色码、`\n`）。
- 覆盖：设置面板全部文案（含 BACKUP 长文本）、回放筛选/按钮/侧栏提示、日志搜索与分类
  （15 类）、地下城档案统计标签与页签提示、小地图按钮提示、经验追踪提示、3 条确认弹窗。
- 动态串走 `PrefixRules`：`Lv N`→`等级 N`、`Speed xN`→`速度 xN`、`Level N  ·  …`→`等级 N  ·  …`、
  `Restore removed entries (N)` / `Notable loot (N)`、`recording paused` 状态段、`(blue) = within the Trail window:`
- 已知局限（手册 §11 口径）：事件叙述/日期/距离统计等运行时格式化串、地图事件气泡内容、
  `Atlas.lua` 内置的经典副本与首领英文名（数据类，未译）、聊天命令输出（走 `print`）保留英文。

### BattlePetBreedID（E 类：源码级自建多语言改造，2026-11-23）

- 判定：v1.42.0 全部界面文案硬编码英文、无任何本地化机制（`X-Localizations: enUS`），
  直接走 **E 类源码改造**（第 2 例，机制沿用 CompassHUD 先例）。
- 机制：新文件 `BPBIDLocale.lua`（TOC 首位）挂 `internal.L`（zhCN 表 + 缺键回退元表，
  key=英文原文逐字对齐）；各文件头部 `local L = internal.L`。该插件全部文件经
  `local addonname, internal = ...` 共享命名空间，`internal.L` 全局可见——无踩坑 #18 的
  setfenv 环境问题。
- **53 条词条**：BreedTooltips.lua 品种 tooltip 22 处包裹（当前品种/已收集/可能品种/
  基础属性/25 级属性各行的拼接短串逐个作 key）+ OptionsPanel.lua 设置面板 36 处包裹
  （含 3 段格式说明长文与 21 个复选框）；`BattlePetBreedID.lua` 仅 Debug 串不包不译；
  **`ERR*`/`NEW`/`???` 是逻辑返回值（依赖 `"ERR"` 前缀比较）禁止翻译**。
- 产物（`wow_Locales_zhCN/BattlePetBreedID/`，可整目录覆盖游戏插件目录）：
  - [`_Locales_BattlePetBreedID_zhCN.lua`](_Locales_BattlePetBreedID_zhCN.lua)：
    中英对照词条主档（53 条，唯一权威）；
  - [`_Locales_BattlePetBreedID_zhCN_Development-Notes.md`](_Locales_BattlePetBreedID_zhCN_Development-Notes.md)：
    机制设计、范围决策、修改位置明细、重新应用方法、实机验证清单；
  - `BattlePetBreedID/`：改造后完整插件目录（BPBIDLocale.lua 新增 + 2 文件包裹 + TOC 首位）；
  - `_tools/_bpbid_build.py`（重新应用构建，逐条断言锚点命中数）+ `_bpbid_verify.py`（校验）。
- 已应用镜像（z-ref 覆盖），5 个 Lua 语法 OK、调用点残留字面串 0。

### CompassHUD（E 类：源码级自建多语言改造，2026-11-19）

- 判定：全部界面文案硬编码英文、无任何多语言机制。曾按 D 类做过外挂劫持补丁，
  **实测只命中小地图图标 tooltip**，设置界面等 AceGUI-3.0 组件内文本无法劫持——
  外挂方案整体废弃删除，改走 **E 类源码改造**（本子项目首例；见踩坑记录 #17）。
- **独立子项目（文件位于 `wow_Locales_zhCN/` 根 + 成果目录 + `_tools` 脚本）**：
  - [`_Locales_CompassHUD_zhCN_Development-Process.md`](_Locales_CompassHUD_zhCN_Development-Process.md)：
    完整开发流程（路线变更、机制设计、加载时序、开发实录、校验、快速应用、实机验证清单）；
  - [`_Locales_CompassHUD_zhCN_Modification-Locations.md`](_Locales_CompassHUD_zhCN_Modification-Locations.md)：
    修改位置明细（20 个文件逐个表格，含锚点行号与不译位置核对清单）；
  - [`_Locales_CompassHUD_zhCN.lua`](_Locales_CompassHUD_zhCN.lua)：
    中英对照词条主档（**520 条**，507 静态 + 13 条 `%s` 模板；key=英文原文逐字对齐；唯一权威）；
  - `CompassHUD/`：**项目成果 = 插件目录镜像**（20 个文件），可整目录直接覆盖游戏插件安装目录；
  - `_tools/CompassHUD_zhCN_Locations-apply.ps1`：一键应用脚本。
- 机制：全局表 `CompassHUDLocale`（`__index` 缺键回退返回 key 即英文原文，英文零维护）；
  源码硬编码全部包 `L["<英文原文>"]`；`Init.lua` 经 `Addon.env.L` 注入共享环境
  （⚠ 仅对执行了 `setfenv(1, Addon.env)` 的文件生效，`databroker.lua` 等主块文件须
  自行 `local L = CompassHUDLocale`，见踩坑 #18）；
  Profiles 页由 `Libs\AceDBOptions-3.0` **自带 zhCN 语言块**自译——第三方库保持原样不改；
  TOC 中 Locales 两文件位于 `Libs\libs.xml` 之前（全局表与回退说明同在 enUS.lua 头部，
  不再单独加载 Localization.lua）。
- 规模：Options.lua 478 + Looks.lua 70 + 其余 59 ≈ **607 处 L[ 引用**，对应主档 520 条。
- **快速应用**（插件重装同版本后一条命令）：
  `powershell -ExecutionPolicy Bypass -File _tools\CompassHUD_zhCN_Locations-apply.ps1`
  （版本基线核对 → 主档刷新成果目录 → 成果整体覆盖 → 哨兵行核验；版本不符时拒绝执行需 `-Force`）。
- **上游更新流程**：先 `git diff --no-index` 对比成果目录与新版 → 按修改位置文档逐文件
  复核 → 更新主档/成果/版本基线 → 脚本加 `-Force` 重跑。
- 改造后完整插件备份：`_temp\CompassHUD_zhCN\`（2.1.1 多语言版；Libs 与原版一致）。
- 不译清单：内部存档键、poiTypeEnum / Enum 值、纹理查找键、LSM 媒体名、方向字母、
  AddToBlizOptions 路径键（详见修改位置文档）。

### ItemEra（A-②：AceLocale 已有 zhCN 补齐 + 术语统一，3.1.0，2026-11-26）

- 机制：标准 **AceLocale-3.0**——`Locales/enUS.lua` 为默认表（`NewLocale(..., "enUS", true, true)`），
  `locales.xml:2-10` 逐语言加载，`zhCN.lua` 已在第 8 行登记；功能代码用 `GetLocale(addonName)` 取表。
- 落地：主档 `ItemEra_zhCN.lua` 基于社区译文补全 **95 键**（原 82 → 95，缺 13），版本头 3.1.0；
  术语统一为「资料片」（原「扩展」），资料片名采用项目词典官方译名；`Forever` 按既有口径统一为「无限」。
- 缺键影响：`Utils.lua:21-34` 用 12 个资料片名键生成工具提示文字；`Settings.lua:89-94` 显示单资料片
  客户端提示，均因缺键回退英文，现已补齐。
- 刻意保留：插件名 `ItemEra`、第三方名 `Baganator` / `Bagnon` / `Discord`、API 名
  `C_Item.GetItemInfo`、命令 `/reload`、颜色码与多行文本结构。
- 工具登记：sync（落点 `ItemEra/Locales/zhCN.lua`）/ check_versions / diff_keys；版本 3.1.1 MATCH；
  95/95，缺失 0 / 多余 0（2026-12-07 镜像 3.1.0 → 3.1.1 且重装被抹，键集合未变，回同步并 bump 版本头）。

### AltViewerLog / ViewerLog 两系（A 类自建注册表 + 1 个 E 类，2026-12-05）

- **规模**：18 个目录中 14 个需处理——AltViewerLog 系 6 个（核心 + Graph / GuildeLog / Inventory / Professions / Reput）、ViewerLog 系 7 个（核心 + Guild / Housing / Monnaie / Professions / Recette / Reminder），共 **516 键**；另有 ViewerLog_Reput 2 键为 E 类源码内嵌。ViewerLog_CharState / ViewerLog_Items（纯数据采集无文案）、ViewerLog_Tooltip（借核心 9 个 `TT_*`，已含在核心 89 键内）无需独立语言包。
- **机制**：两系统一为 A 类自建注册表——`ns.locales["enUS"] = { KEY = "value" }`（表构造、固定大写 key、值才是英文原文）；`frFR.lua` 定义 `L(key)` 查找函数并先加载，`enUS.lua` 后加载只填表；TOC 无条件同时加载 frFR 与 enUS，无 GetLocale 加载守卫，`GetLang()` 运行时按 `settings.lang` 或 `GetLocale()` 选表；无缺键回退元表，回退靠 `or key` / `or "[TAG:KEY]"` 标记——**GuildeLog / Professions / Reput 的 zhCN 必须全量覆盖，缺键会露出 `[GL:/PROF:/REPUT:KEY]`**。
- **落地**：每插件主档 `AltViewerLog/{插件}_zhCN.lua`（版本头 `-- <插件> 1.0.0 · zhCN 本地化（基准 enUS 1.0.0）` + `ns.locales["zhCN"] = {...}`），同步至镜像 `<插件>/locales/Locales_zhCN.lua`，**各 TOC 在 `Locales_enUS.lua` 后追加一行 `Locales_zhCN.lua`**（A-① 加载清单改动，插件重装后需重打）。
- **ViewerLog_Reput（E 类）**：`ui/BlizzReputTooltip.lua:7-10` 内嵌 `local LOCALES = { frFR=..., enUS=... }`，加 `zhCN = { BEST_CHAR = "进度最高：", CHAR = "%s（%s）" }`；主档 `AltViewerLog/ViewerLog_Reput_zhCN.lua` 存 `--@@` 补丁段供重装后手动重打（2 键，未登记 TABLE_INJECT——该机制要求整块表替换，与本例「表内加一行」不符）。
- **工具登记**：13 个 A 类插件登记进 zhcn_sync 的 `ADDONS`、zhcn_diff_keys 的 `ADDONS`（`"enus_mode": "bare"`，注意 bare 模式的 enUS 路径须带 `z-ref_retail_Interface_AddOns/` 前缀——脚本用 `TOOLS_DIR.parent / enus` 而非 `MIRROR_DIR`）、zhcn_check_versions 的 `HEADER_FILES`。
- **校验**：13 插件各 `enUS = zhCN`（160/24/20/104/22/37/89/1/33/2/10/6/8），缺失 0 / 多余 0；28 个 Lua 文件语法通过；check_versions 全 MATCH；sync dry-run 全 EQUAL。值相同项均为合理保留（Discord / Blizzard / 命令前缀 `ViewerLog-Event`/`-Mail` / 调试命令串 / `THEME_HYBRID`/`THEME_BLIZZARD` 主题名 / `GOLD_ABBR` 等）。
- **官方术语**：Warband=战团、Housing=家宅、Expansion=资料片、Profession=专业、Renown=名望、Paragon=巅峰、Reagent=施法材料、Glyph=铭文；职业名用官译（潜行者/死亡骑士/萨满祭司/恶魔猎手/唤魔师等）。家宅木材名按游戏内物品名直译（铁木/奥莱巴木/寒风/影月/幽暗/龙牙/萨拉斯木材等）。

### CraftThis（B 类：单文件 isFR/isZH 三分支，2026-12-07）

- 判定：CraftThis 0.1.4（Sbuuw）为 **B 类**——`Localization.lua` 单文件内 `if isFR then ... else ...` 两分支（`frFR` 与 `enUS` 各 81 key），zhCN 走 else 回退英文；TOC 直接加载 `Localization.lua`，无清单改动。
- 落地：主档 `CraftThis/Localization.lua`（镜像完整副本 + 版本头）在 FR 段后插入 `elseif isZH then` 分支（81 条全译），头部加 `local isZH = ... == "zhCN"`；整体覆盖同步镜像。三语各 81 key，占位符 `%d`/`%s` 与色码 `|cff00ff00` 零不一致；Lua 运行桩验证三分支各自命中（zhCN=制作队列/商人、enUS=Crafting Queue/Vendor、frFR=File d'attente/PNJ Vendeur）。
- 刻意保留：`CHOICE_2 = "Alt"`（修饰键官方按键名）、`|cff...|r` 色码结构、全部 `%d`/`%s` 占位符与 `%s` 前导空格。
- 术语：Trainer=训练师、Reagent=材料、Vendor=商人、Bank=银行、Queue=队列、Recipe=配方（wow_dict confirmed）。
- **E 类源码改造（2026-12-07 用户追加要求后完成）**：`Data.lua` 的 FR/EN 双语数据补 zhCN 字段——RankUpgrades 三分支、54 textZH + 54 shortZH + 92 zoneZH、143 recipeZH + 143 sourceZH + 143 matsZH（共 629 个 zh 字段）。`Localization.lua` 加 `CT.isZH = isZH`；`Scanner.lua` 10 处 + `UI.lua` 2 处选择点改三级（FR/zhCN/EN）。
  - **官译来源**：wago DB2 `ItemSparse`（132 条 recipeZH 按 itemID 取官译，如 2862=劣质磨刀石）、`AreaTable`（地名官译）；法文材料名经 `_zh_dict.py` 117 条人工词典转中文（与 itemID 官译交叉验证）。NPC 名（Bengus Deepforge 等）在 DB2 Creature / damijing / wowhead CN 均无 zhCN 数据（L0-L2 全失败），按「取不到就是取不到」红线**保留英文**（中文客户端 NPC 头顶显示官译，不影响识别）。
  - **校验**：629 zh 字段零法文残留、仅 2 条纯英文（NPC 名 + 已补 Theramore→塞拉摩）；zhCN 端到端取值验证正确（地点/配方/来源/材料/等级）；4 文件 Lua 语法通过；sync 4 文件幂等 EQUAL。
  - **工具登记**：sync `ADDONS` 含 4 文件（Localization/Data/Scanner/UI），check_versions 仍只核 Localization 版本头；diff_keys 不登记（三分支结构与 SEGMENT 模式不同）。
- 工具登记：sync `ADDONS`、check_versions `HEADER_FILES`；diff_keys 不登记（同文件三分支结构与 SEGMENT 的 `NewLocale` 模式不同，齐平用一次性脚本比对）；sync 幂等 EQUAL、版本 0.1.4 MATCH。

## 踩坑记录

开发过程中实际踩到的坑，按机制归类沉淀于此；新增条目须写清「现象 → 原因 → 对策」。

1. **插件更新 / 重装会抹掉镜像里的 zhCN**。游戏解压插件必然以原版文件覆盖镜像目录
   ——原项目曾实测：重解压后同步过的 zhCN 被英文空壳覆盖（部分文件甚至变 0 字节）。
   对策：**更新或重装任何插件后，必须重跑 `_tools/zhcn_sync.py`**，并用
   `zhcn_check_versions.py` 确认版本基线是否随之升高。
2. **AceLocale 的 enUS 段不是完备基线**（VanasKoS）。AceLocale 对未注册 key 回退为 key 本身，
   zhCN 段里「enUS 没有」的 key 仍会被源码引用并显示中文，绝不可当废弃 key 删除（实测 34 个均在用）。
   ⚠ 因此 `zhcn_diff_keys.py` 对 VanasKoS（SEGMENT 模式）报的 **「多余」不是死条目，是预期内的
   正常状态**（VanasKoS 13 + Importer 5 + PvPDataGatherer 15 + Synchronizer 1 = 34 条），比对时只看
   「缺失」。2026-11-14 曾误当死条目删除，后经源码调用点扫描证实 17 条有直接调用、其余为动态
   拼接 key（`L[cmd]` / `L["by " .. x]`）无法静态排除，全部恢复——删任何「多余」key 前必须先
   grep 源码调用点，SEGMENT 模式直接跳过多余项。
3. **enUS 段的值可能是实际显示文本而非占位**（VanasKoS）。此时必须译「值」而非译 key；
   值内含 `|cFF..|r` 颜色代码时翻译必须保留色码结构。
4. **缺失标记要连标记行一起删**。`--[[Translation missing --]]` + 被注释的空译文是作者的缺失标记，
   补齐后残留会误导后续维护。
5. **注册表型 locale 的 `Apply` 会先 `wipe` 再铺英文基准**（原项目 ShinyHunter 实例，机制通用）。
   凡在英文基准捕获**之后**声明的 key 不会进基准，必须由 zhCN 包自带，
   否则加载后显示原始 key 字符串而非英文回退。
6. **转义形式不同 = 字符串不同**。enUS 用数字转义 `\124c`（即 `|c`）时，zhCN 按约定写常规 `|cFF..|r`
   （本项目约定）；`\n` 与 `\\n` 经 Lua 解析后不相等（原项目 LaegersProfession 上游转义笔误导致英文客户端都查不到表）。
   校验工具必须按 Lua 转义规则解析后比对，不能比原始文本。
7. **不要从 zhTW 直转，也不要反向回填官方 zhCN**。官方 / 上游自带 zhCN 普遍不完整且有错
   （ReputationGuide 官方 zhCN 缺 4 key、漏建 `REP_TXT.Mob = {}` 子表会直接报错；TLDRMissions 繁简混合机翻）。
   一律以 enUS 为基准自译，上游自带 zhCN 只作术语参考。
8. **落点文件名以插件实际为准**。TLDRMissions 是全小写 `Locales/zhcn.lua`、MinimalArchaeology 是
   首字母大写 `addon/locales/ZhCN.lua`——不能想当然写 `zhCN.lua`；落点已逐个登记在
   `zhcn_sync.py` 的 `ADDONS`。
9. **命令词 / 宏名 / 方法名硬编码不可译**。命令处理器按字面匹配输入（如 `/qmblizz`、`help`/`reset`）、
   宏名带 `-- DO NOT TRANSLATE` 标注——译了会「显示中文却输入不生效」，一律保留英文。
10. **机翻基底必须全量复核**。Krowi 元成就子插件的原 zhCN 是机翻，除英文残留外部分译文语义有误；
    凡接手机翻底子，补齐后仍需逐条精修，不能只补缺失就当完成。
11. **比对工具必须吃下多行长括号字符串**。zhCN 文件常用 `L["KEY"] = [[多行
    译文]]` 形式（Altoholic 主插件 / Summary 实测），逐行正则会漏掉这些赋值，
    把已翻译词条误报成「缺失」。对策：`zhcn_diff_keys.py` 已在提取前把
    `[[...]]` 折叠为单行再扫描；自行写脚本时同样要预处理。
12. **跨行赋值也要吃下**。`["KEY"] =\n  "值"`（key 与值分两行）在逐行扫描里同样会漏
    （Fitter 实测漏 1 条）。对策：工具已在提取前把 `] =` 与值之间的换行并回一行；
    写语言文件时尽量 key/value 同行。
13. **A-① 必须同步登记加载清单**。给没有 zhCN 槽位的插件新建语言文件后，必须在其 `.toc`
    （或 Locale.xml）里追加加载行——文件存在但 TOC 不加载等于没做。这是本子项目唯一需要
    改动插件自身文件的情形，且**插件重装后要重新登记**（Questwise 曾实测，现已退坑）。
14. **enUS 基准不一定在 enUS 文件里**。Fitter 的 `enUS.lua` 是字符串清单表（`local strings = {...}`）；
    已退坑的 Questwise 则是 enUS 文件只有 `setmetatable` 回退、真实 key 散在源码
    `L["..."]` 调用点。照搬「读 enUS 文件的 `L[k]=v`」会得到 0 key 的假象；
    `zhcn_diff_keys.py` 支持 `enus_mode="list"` / `"scan"` 两种基准来源。
15. **D 类字典 key 必须与 `SetText` 实收串逐字一致**。Retrace 实测三类坑：
    ① 前导空格（Atlas 的 `"  Runs / time inside"`、`"  Bosses defeated / deaths"`）——
    少一个空格就永不命中；② 拼接串（`date(...)  ·  "recording paused"`、`"(blue) = within the Trail window: " .. 筛选名`）
    必须转 `PrefixRules` 而非写死整串；③ 调试用 `print` 串（`"  game list "`）不是 UI，别塞进字典。
    对策：写完字典后用「Lua 反转义 + 与源码字面量集合比对」的脚本兜底（本轮 98/98 命中）。
16. **清单表提取器不能截取表体**。`zhcn_diff_keys.py` 的 `list` 模式最初用
    `local strings = {...}(.*?)^}` 非贪婪截断——表内有行首 `}`（嵌套表/续行）时会提前结束，
    后面几十条 key 整段漏提（Fitter 2.12.1 实测：实际 ~390 条只提取到 311，且抓到的部分含
    「跨行拆开的半截串」）。对策：改为全文抓引号字面量 + 去注释行（不依赖行结构，同行多串
    天然免疫）；**不要重排镜像里的原版 enUS 来"修复"**（镜像只读）。Fitter 2.12.2 升级时由
    此补回 95 条、删 7 条半截串。
17. **D 类外挂补丁对 AceGUI/框架内文本覆盖不全时，果断升级为 E 类源码改造**（CompassHUD）。
    实测：劫持 `SetText` 只命中小地图图标 tooltip，AceConfig 设置面板（AceGUI-3.0 组件树、
    动态构建的 label/checkbox 文本）大量文本无法静态枚举劫持。凡设置界面基于 AceConfig
    / AceGUI 或类似运行时构建框架的硬编码插件，直接走源码包裹 `L["<原文>"]` +
    全局语言表缺键回退，不做外挂补丁（避免双重维护与半覆盖状态）。
18. **包裹全局语言表引用前，先确认目标文件是否进入共享环境**（CompassHUD 实机报错）。
    CompassHUD 靠各文件头部 `setfenv(1, Addon.env)` 共享顶层名，`Init.lua` 注入
    `Addon.env.L` 只对已 setfenv 的文件可见；`databroker.lua` 无 setfenv（主块跑在
    全局环境），顶层包裹 `L[...]` 直接报 `attempt to index global 'L' (a nil value)`，
    且主块中断导致后续文件引用其函数连锁报错。对策：包裹前 grep 目标文件的 setfenv
    情况；不进环境的文件先 `local L = CompassHUDLocale`（语言表本身是真全局，
    由 TOC 中更早加载的 enUS 文件建立）。

## 工作流程小结

1. 判断插件属于 A / B / D 类（看语言文件组织方式；硬编码英文 → D 类外挂补丁）。
2. 在本目录新建 / 更新对应项目文件（`{插件}_zhCN.lua`、套件子目录下的镜像文件，或 `Patches/` 下的补丁插件）。
3. 按「同步规则」用 `_tools/zhcn_sync.py` 复制到 `z-ref_retail_Interface_AddOns\` 对应插件目录
   （A-① 还需补加载清单；B 类整体覆盖单文件；D 类整目录复制补丁插件）。
4. 跑 `_tools/zhcn_diff_keys.py` 确认 key 齐平、`_tools/zhcn_check_versions.py` 确认版本基线
   （术语译法与官方译名核实走 [`../_docs/Localization-Terminology-Workflow.md`](../_docs/Localization-Terminology-Workflow.md)
   与 `_tools/wow_dict` 词典库）。
5. 进游戏重载（`/reload`）验证中文生效。

## 2026-11-17 插件更新/重装复查小结

- `zhcn_check_versions.py` 全量核对：除下述两例外全部 MATCH；
- **Fitter 2.12.3 → 2.13.0**：补 4 条新增（坐下活动），403=403，已同步；
- **MapPinEnhanced / MouseoverActionSettings / Retrace_LocalesPatch**：重装被抹，sync 恢复；
- 新登记 **CooldownManagerCentered**（见上文条目）；
- 其余（QuestPrism / ReputationGuide / Krowi 元成就 / MinimalArchaeology / TLDRMissions / VanasKoS /
  Altoholic + DataStore 17 模块）全部 EQUAL 无需动作。


## 2026-12-07 插件更新/重装复查小结

- `zhcn_check_versions.py` 发现 5 个插件版本升高：ItemEra `3.1.0 → 3.1.1`、MinimalArchaeology `12.1.3 → 12.1.5`、
  CooldownManagerCentered `6.0.0 → 6.0.1`、VanasKoS `12.1.5.1 → 12.1.5.3`、TLDRMissions `12.1-003 → 12.1-004`
  （主 TOC 仍无版本号，按分客户端 TOC 判断）。
- `zhcn_sync.py --dry-run` 发现 7 个插件的 zhCN 被上游重装覆盖：上述 5 个 + MapPinEnhanced（版本未变）
  + MouseoverActionSettings（版本未变）；VanasKoS 15 个语言文件全部被抹。
- `zhcn_diff_keys.py` 对 7 个插件逐一核对：**全部 0 缺失**。VanasKoS 的 34 条「多余」是 AceLocale 已知预期
  （见踩坑记录 #2），未删除。因此只更新版本头并回同步，不补键、不删键。
- 已逐个执行 `zhcn_sync.py --plugin <名>` 回同步；`zhcn_check_versions.py` 的基线已同步更新
  （含 VanasKoS 的 `BASELINE_OVERRIDE`）。
- Retrace 补丁目录在镜像中缺失（`PATCH->NEW`），未擅自重新落盘；若确认要恢复，
  执行 `zhcn_sync.py --plugin Retrace_LocalesPatch`。
- 未安装插件（ParchmentReader / RCT / QuestPrism / AuctionMaster / BBF / BBP / TipTac 三件套 / Fitter /
  EmberLedger）按规则跳过。
