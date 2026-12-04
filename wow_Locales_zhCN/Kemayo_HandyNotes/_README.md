# Kemayo HandyNotes 简繁本地化子项目

为 11 个 Kemayo HandyNotes 子插件提供简体中文（zhCN）与繁体中文（zhTW）语言文件和不改数据内容的源码级本地化机制。开发计划见 [`../_Locales_Kemayo_HandyNotes-DevPlan.md`](../_Locales_Kemayo_HandyNotes-DevPlan.md)。

2026-12-04 上游更新后，8 个插件升级并自带与本项目原方案同构的翻译机制；本项目同步删除 `HandyNotes_Directions` 支持。源码基线改为混合来源：升级插件与 WotLK 读 `z-ref_retail_Interface_AddOns` 镜像，Midnight / WarWithin 读 `_temp/_Map_Addons_Kemayo` 快照；不修改 `_temp`。`plugins/<AddonName>/` 是可直接复制到游戏 `Interface/AddOns/` 的成果目录，`--sync` 会把本地化改动写回镜像中已安装的插件。

## 源码基线

| 插件 | 版本 | 来源 | 插件 | 版本 | 来源 |
|---|---|---|---|---|---|
| `HandyNotes_BattleForAzerothTreasures` | v47 | 镜像 | `HandyNotes_MistsOfPandariaTreasures` | v54 | 镜像 |
| `HandyNotes_BurningCrusade` | v27 | 镜像 | `HandyNotes_ShadowlandsTreasures` | v102 | 镜像 |
| `HandyNotes_ClassicCataclysm` | v13 | 镜像 | `HandyNotes_TreasureHunter` | v51 | 镜像 |
| `HandyNotes_DragonflightTreasures` | v83 | 镜像 | `HandyNotes_WarWithin` | v112 | 快照 |
| `HandyNotes_LegionTreasures` | v57 | 镜像 | `HandyNotes_WrathOfTheLichKing` | v32 | 镜像（已注入） |
| `HandyNotes_MidnightTreasures` | v74 | 快照 | | | |

源码逐文件 SHA256 基线在 `master/source-hashes.txt`，共 568 条（首轮 536 条 + 镜像同步落入的文件），路径带 `mirror/` 或 `snapshot/` 来源前缀。校验器对镜像来源放行与 `plugins/` 成果逐字节一致的差异（即 `--sync` 写入的本地化改动），其余差异一律视为上游变更。

## 目录结构

```text
Kemayo_HandyNotes/
├── _README.md
├── master/
│   ├── source-hashes.txt           # 源快照哈希基线
│   ├── keys/                       # enUS 键表、Zarillion 参考映射
│   ├── interface/{zhCN,zhTW}.lua   # 共享 handler 界面文本主档（98 键）
│   └── <AddonName>/{zhCN,zhTW}.lua # 插件 note/label 主档
├── plugins/<AddonName>/            # 构建产物，可手动安装
└── _tools/
    ├── _kemayo_extract.py          # P0 键与参考映射提取
    ├── _kemayo_zhTW.py             # P3 简转繁 + 繁体参考命中
    ├── _kemayo_build.py            # P2 生成成果目录
    ├── _kemayo_verify.py           # P4 统一校验
    ├── _kemayo_locale_template.lua
    └── _kemayo_localedump_template.lua
```

主档共 **2371 条**：2081 条 note/label 键（含 BC/WotLK 各 1 条 `EXTRA_KEYS` 白名单纯标记键）+ 127 条动态拼接/函数返回片段 + 56 条 `ns.groups` 分组显示名 + 107 条 handler 界面文本。Directions 的 25 条 AceLocale 键已随支持移除。

## 机制与改动范围

- **NATIVE（9 个）**：BFA、Midnight 与 8 个升级插件的上游 handler 已自带 `ns.AddTranslations` / `ns.translate` / `localedump.lua`，且界面文本已包 `L["..."]`。成果只新增 `handler/locale/{zhCN,zhTW}.lua` 与插件 `locale/{zhCN,zhTW}.lua`、登记加载行，并给 `systems/formatting.lua` 补原文直查；不再注入 `locale.lua` 或重包接口文本。
- **LEGACY（2 个）**：WarWithin、WotLK 仍是旧扁平 handler，沿用此前的 `locale.lua` / `localedump.lua` / `render_string()` 注入与接口文本包裹补丁。WotLK 镜像已含此前注入版本，构建保持幂等。
- `HandyNotes_Directions` 已完全退出本项目：无主档、无成果目录、无工具链登记；镜像中的插件目录与官方快照一致，未写入我方文件。

数据文件里的 `note`/`label` 英文原文一律不改，由 `formatting.lua` 按归一化的英文键查表翻译。纯标记条目（如 `{npc:18940}`）按上游规则不翻译。

## 翻译来源与规则

- 中文简体以英文原文为基准逐条翻译；`_temp/_Map_Addons_Zarillion/*/localization/zhCN.lua` 用于术语和整句参考，命中 227 条。
- 繁体以已校验简体主档经 OpenCC `s2twp` 转换，并优先采用 Zarillion 繁体参考命中项（64 条）；术语句另做覆盖，如 `战团→戰團`、`坐骑→坐騎`、`宠物→寵物`、`任务→任務`、`宝箱→寶箱`、`炉石→爐石`。6 条通用术语已写入 `wow_dict`（id 94236–94241）。
- `{npc/item/spell/quest/area/achievement/object/location/map:id}` 等标记保留；`{gc:red:...}` 只译第三段文字；`%s`、`%d`、`%1$s`、`%2$s` 保留。
- 不翻译生物、物品、法术、区域、成就名称。

首轮存疑译文（未阻断交付，建议实机复核）：

- `Use the scale to buy the mount` → `用鳞片购买坐骑`（`scale` 是否指物品「鳞片」待确认）
- `Potential hexmask or locked room` → `可能是咒术面具或上锁房间`（`hexmask` 无权威译名）
- `Rostrum of Transformation` → `变形讲坛`（Directions 中无其他工作区参考）
- `Wind Rider Master` → `驭风者管理员`（ Directions 中无其他工作区参考）
- `Dreamer's Bounty` → `梦者赏金`（专有宝藏名无官方简中依据）

## 安装

每个成果目录都是完整插件，直接复制 `plugins/<AddonName>/` 到游戏 `Interface/AddOns/` 对应目录即可。所有插件依赖核心 `HandyNotes`（上游 TOC 的 `RequiredDeps: HandyNotes`）。中文客户端自动加载 zhCN，繁体客户端自动加载 zhTW；英文客户端因语言守卫不加载这些文件，仍显示英文。

## 上游反馈包（不含 Directions）— 已发送

> 状态：三个 zip 已于 2026-12-01 发送完毕。本地 zip 文件已清理，以下保留发送记录（含各包的变更文件数）；两份反馈稿正文维持发送时的原文，不再改动。

### GitHub 仓库对照（2026-12-01 核对）

获取方式：CurseForge 项目页 `Details → Links → Source` 即作者填写的仓库直链。仓库名常与插件目录名不一致，按插件目录名拼 GitHub 地址会 404（例如 `HandyNotes_MidnightTreasures` 对应 `kemayo/wow-handynotes-midnight`）。

| 插件 | CurseForge Project ID | GitHub 仓库 |
|---|---:|---|
| `HandyNotes_BattleForAzerothTreasures` | 297435 | `https://github.com/kemayo/wow-handynotes-battleforazerothtreasures` |
| `HandyNotes_BurningCrusade` | 706498 | `https://github.com/kemayo/wow-handynotes-burningcrusade` |
| `HandyNotes_ClassicCataclysm` | 1482987 | `https://github.com/kemayo/wow-handynotes-classiccataclysm` |
| `HandyNotes_Directions`（已停止支持） | 14155 | `https://github.com/kemayo/wow-handynotes-directions` |
| `HandyNotes_DragonflightTreasures` | 615651 | `https://github.com/kemayo/wow-handynotes-dragonflight` |
| `HandyNotes_LegionTreasures` | 96500 | `https://github.com/kemayo/wow-handynotes-legiontreasures` |
| `HandyNotes_MidnightTreasures` | 934070 | `https://github.com/kemayo/wow-handynotes-midnight` |
| `HandyNotes_MistsOfPandariaTreasures` | 45644 | `https://github.com/kemayo/wow-handynotes-lostandfound` |
| `HandyNotes_ShadowlandsTreasures` | 422412 | `https://github.com/kemayo/wow-handynotes-shadowlandstreasures` |
| `HandyNotes_TreasureHunter` | 86342 | `https://github.com/kemayo/wow-handynotes-treasurehunter` |
| `HandyNotes_WarWithin` | 934069 | `https://github.com/kemayo/wow-handynotes-warwithin` |
| `HandyNotes_WrathOfTheLichKing` | 678106 | `https://github.com/kemayo/wow-handynotes-wrath` |

共享 handler 仓库：`https://github.com/kemayo/wow-handynotes-handler`（其 `wiki/Translation` 即 `Kemayo_Addons_Contributing_Translations.md` 的来源）。按该文档 `93-100` 行，PR 需分流：界面文本提到 handler 仓库，点位 note/label 提到各插件仓库。`HandyNotes_Directions` 既未纳入已发反馈包，也已于本轮退出本项目，地址仅作历史备查。上游 2026-12-04 的 v47/v27/v13/v83/v57/v54/v102/v51 更新已采纳同构的翻译机制。

`_feedback/` 保存按 handler 机制分组的反馈材料：

- `Feedback_to_Kemayo_en.md`：对外英文反馈稿，含分族说明、全局字符串修正原因和无 PR 反馈建议。
- `反馈给Kemayo_中文.md`：中文备忘，含傻瓜式发送步骤与 CurseForge 项目 ID。
- `Kemayo_zhCN_zhTW_feedback_F1_new_handler.zip`（27 个变更文件，已发送）。
- `Kemayo_zhCN_zhTW_feedback_F2_systems_handler.zip`（56 个变更文件，已发送）。
- `Kemayo_zhCN_zhTW_feedback_F3_legacy_flat_handler.zip`（113 个变更文件，已发送）。

每个 zip 只含 `changed/<AddonName>/...` 与 `patches/<AddonName>.patch`，不发送整插件，便于作者 review 和合并。

## 上游更新后的重放流程

1. 游戏端更新插件后，`_kemayo_extract.py` 的 `MIRROR_SOURCES` 决定哪些插件从 `z-ref_retail_Interface_AddOns` 取源码；未列入的插件仍从 `_temp/_Map_Addons_Kemayo` 取。新版上游若覆盖镜像中已同步的语言文件，需先把官方源码更新到镜像再重跑。
2. 重新生成键表与源码哈希：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_extract.py --extract`
   （参考映射 `reference.zhCN/zhTW.json` 稳定，一般无需 `--reference`；`--skeletons` 会清空已有译文，禁止在维护流程中使用。）
3. 对照新增/改名键补齐 `master/` 下的 zhCN 主档；不要覆盖已有译文。注意 `notes` 与 `groups` 可能有同名词，写主档时按 `expect_keys()` 去重后的键序输出。
4. 重新生成繁体：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_zhTW.py`
5. 重建成果目录并同步镜像：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_build.py --sync`
   （不带 `--sync` 时只写 `plugins/`；`--sync` 会把与源码不同的本地化文件写回镜像中已安装的插件。）
6. 统一校验：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_verify.py`

## 校验记录

- `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_verify.py`：11 个插件、简繁主档齐平、成果目录完整、Lua 语法全部通过。
- 构建幂等：连续两次 `_kemayo_build.py` 后 578 个产物文件哈希差异为 0。
- 源码哈希：568 条（带 `mirror/` / `snapshot/` 前缀），镜像侧与 `plugins/` 成果一致的同步差异已放行。
- 2026-12-04 Spirit Healer 补译：BC/WotLK 的 `{npc:6491:Spirit Healer}` 经 `EXTRA_KEYS` 白名单进入 enUS 键表，简繁主档写 `{npc:6491:灵魂医者}` / `{npc:6491:靈魂醫者}`，成果与镜像已同步；`_kemayo_verify.py` 通过。术语已入 `wow_dict` 的 `npc` 分类（id 94244）。⚠ 不可在已同步镜像上直接重跑 `--extract`（会漏 dynamic 键），增量补键须用主档恢复键表。
- 2026-12-04 上游更新重做（本次）：8 个插件升级（v47/v27/v13/v83/v57/v54/v102/v51）并原生支持翻译；删除 Directions 全部项目产物；NATIVE 9 个只注入语言文件 + 加载行 + 原文直查，LEGACY 2 个保留旧补丁；接口键全部命中既有 107 键主档，仅新增 Dragonflight 1 条、Shadowlands 替换 1 条 note 译文；主档总键数 2371；11 个插件的本地化文件与加载行已同步至镜像，`--sync` 实写 Midnight 14 / WarWithin 19 个文件，其余因镜像已含一致内容无差异（后续 Spirit Healer 补译另同步 BC/WotLK 语言文件）。
- 运行报错修复（2026-11-30）：F3 旧扁平 handler 的 `handler.xml` 漏登记定义 `ns.AddTranslations` / `ns.L` 的 `locale.lua`，导致 `locale/zhCN.lua:5 attempt to call a nil value`、`conditions.lua:465 attempt to index local 'L'` 及 `Expansion`/`DayOfWeek` 连带为 nil。已在 `_kemayo_build.py` 中为 F3 在语言文件之前登记 `<Script file="locale.lua"/>`，并在 `_kemayo_verify.py` 增加 F3 加载顺序与 `local L = ns.L` 检查。
- 实机译文补全（2026-11-30）：修复包裹器漏掉含撇号与带前导空格的界面文本（`What's notable?`、`" Chest"`、`Show waypoints for items you've already found?` 等 6 键）；补入 `ns.groups` 分组显示名 54 条（`Pepe`→佩佩、`Profession Knowledge`→专业知识点、`{npc:111573:Kosumoth}`→库苏莫斯等）；裸 `GROUP` 全局文本统一改为 `L["Group"]`＝分组；`formatting.lua` 增加原文键直查以支持带标记的分组名。`interface.enUS.json` 现为 107 键。
- 实机设置项补全（2026-11-30）：Directions 的 8 条设置文本原为 `Directions.lua` 硬编码，现已包成 `L[...]`、补入 `enUS.lua` 与简繁主档（截图中的长说明、Icon Scale、Icon Alpha、Minimap 均已汉化）。Midnight/WarWithin/Dragonflight 的分组名 `GLYPHS` 暴雪全局文本原显示「雕文」，已改为 `L["Skyriding Glyphs"]`＝驭空术魔符／天空騎術雕紋（词典 id 94242）；全插件的 `BAG_FILTER_JUNK` 全局文本改为 `L["Junk"]`＝杂物／雜物，避免客户端显示「垃圾」，并加入校验器防止裸 `GLYPHS` / `BAG_FILTER_JUNK` 回归。
- 动态文本补全（2026-11-30）：函数返回与字符串拼接的 note/label 原先无法静态提取，典型如 Shadowlands 的 Dead Blanchy 多日照料长文本。已新增 `_kemayo_extract.py` 的 `dynamic` 键提取与 `_kemayo_build.py` 的片段包裹，仅包装已登记的可译字面量，保留运行时上色和拼接逻辑；共补入 127 条动态片段（Shadowlands 76、Midnight 18、Dragonflight 16、其余 17），校验器会检查每条动态键在成果目录中已成 `L[...]`。
- 未做游戏内 `/reload` 验证：镜像已安装 11 个插件且本地化文件已同步，需用户在游戏内重载后按开发计划 P5 验证（Directions 不再验证）。
