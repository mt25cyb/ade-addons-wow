# ChoreTracker / ChoreTracker_CaptainTokka 本地化维护

> 类型：ChoreTracker 为 A 类 AceLocale；CaptainTokka 为 E 类源码改造。基准：ChoreTracker 12.1.5.2、CaptainTokka 1.0.0。

## ChoreTracker

### 机制

- A 类 AceLocale；主档 `ChoreTracker_zhCN.lua`，镜像落点 `ChoreTracker/Locales/zhCN.lua`。
- 原 zhCN 305 键、缺 57 键；本次补全 57 键，并修正约 15 处错译/未翻译（`Leveling` → 升级、`prey` 组、`grandHuntRare` → 稀有、`preserving` → 蒙蔽、`[SI]` 前缀恢复、去掉尾部空格等），消除重复键。
- diff 结果：缺失 0、多余 14（zhCN 独有旧命名键，4 个仍被源码引用故保留，其余无引用亦保守保留）。

### 术语

- Silvermoon City 银月城、Eversong Woods 永歌森林、Zul'Aman 祖阿曼、Voidstorm 虚影风暴、Harandar 哈籁恩达尔。
- `Vaults of Atal'Utek` 词典与社区资源均无权威中译，**保留英文**不臆造；Aqir 用官译「艾基尔」。

### 2026-12-10 用户指定修正（28 键）

- `Disrupt the Call` → 干扰召唤、`Twilight's Dawn` → 暮光拂晓、`[SI]` → `[海妖岛]`（3 键）、`Curse Surge` → 诅咒狂潮（3 键）。
- `Halduron in Silvermoon` → 银月城的哈杜伦、`Biergoth in Dornogal` → 多恩诺嘉尔的贝尔苟兹、`Shards of Ahune` → 埃霍恩的碎片。
- `Ancient Foe` → 远古宿敌、`Purge Vaults` → 净化地窟、`Aqir Invasion` → 亚基入侵（2 键）、`Enshrouded` → 角逐。
- `Vaults of Atal'Utek` → 阿塔乌特克地窟（自动接受正则）、`timer:beledarsShadow` → `[陨圣峪] 贝雷达尔之影`。
- `nightmare` → 梦魇、`nightmarishTask` → 梦魇般的任务、`whatHorriblePresents` → 恶心礼物、`whereAreTheChildren` → 营救儿童、5 条 autoAccept 正则。
- `remnant` → 残片、`category:midnightPrey` → 狩猎。
- 主档改后执行 `zhcn_sync.py --plugin ChoreTracker` 同步镜像；diff 缺失 0 / 多余 14（同前），check_versions MATCH。

## <a id="captaintokka"></a>ChoreTracker_CaptainTokka

- 子插件原无本地化机制，`CaptainTokka.lua` 把 3 个英文文案直接写进父插件 `Addon.L`，zhCN 无法覆盖。
- 改为自建 AceLocale：注册名 `ChoreTracker_CaptainTokka`，`Locales/enUS.lua` 默认 + `Locales/zhCN.lua`；源码 5 处硬编码改走 `L[...]`，仍注入父 L 供 ChoreTracker 显示。
- TOC 在 `CaptainTokka.lua` 前登记两个语言文件。
- 术语（用户指定 + 词典确认）：Brinedrinker Gills 饮盐者吉尔斯、Second Mate Sluggs 二副斯拉格斯、Captain Tokka 托卡船长（词典 id=2773 confirmed）。4 键齐平，值全不同。

## 工具与校验

- 三脚本登记：sync（主档 1 条 + 子插件整目录 4 条）、diff（2 条）、check_versions（2 条）。
- 镜像同步完成，两插件版本均 MATCH；ChoreTracker 镜像相关 98 个 Lua 文件语法全过。
