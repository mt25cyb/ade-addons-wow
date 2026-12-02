# Kemayo HandyNotes 简繁本地化子项目

为 `_temp/_Map_Addons_Kemayo/` 下 12 个 Kemayo HandyNotes 子插件提供简体中文（zhCN）与繁体中文（zhTW）语言文件和不改数据内容的源码级本地化机制。开发计划见 [`../_Locales_Kemayo_HandyNotes-DevPlan.md`](../_Locales_Kemayo_HandyNotes-DevPlan.md)。

本子项目不修改 `_temp` 源快照，也不写入 `z-ref_retail_Interface_AddOns` 镜像。`plugins/<AddonName>/` 是可直接复制到游戏 `Interface/AddOns/` 的成果目录。

## 源码基线

| 插件 | 版本 | 插件 | 版本 |
|---|---|---|---|
| `HandyNotes_BattleForAzerothTreasures` | v46 | `HandyNotes_MistsOfPandariaTreasures` | v53 |
| `HandyNotes_BurningCrusade` | v26 | `HandyNotes_ShadowlandsTreasures` | v101 |
| `HandyNotes_ClassicCataclysm` | v12 | `HandyNotes_TreasureHunter` | v50 |
| `HandyNotes_Directions` | v28 | `HandyNotes_WarWithin` | v112 |
| `HandyNotes_DragonflightTreasures` | v82 | `HandyNotes_WrathOfTheLichKing` | v32 |
| `HandyNotes_LegionTreasures` | v56 | `HandyNotes_MidnightTreasures` | v74 |

源快照逐文件 SHA256 基线在 `master/source-hashes.txt`，共 504 条。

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

主档共 **2391 条**：2078 条 note/label 键 + 127 条动态拼接/函数返回片段 + 54 条 `ns.groups` 分组显示名 + 107 条 handler 界面文本 + 25 条 Directions AceLocale 键（含 8 条设置界面文本）。

## 机制与改动范围

- **F1（BFA、Midnight）**：上游已有 `ns.AddTranslations` / `ns.translate` / `localedump.lua`；只新增 `handler/locale/{zhCN,zhTW}.lua` 与插件 `locale/{zhCN,zhTW}.lua`，并登记加载行。
- **F2（ClassicCataclysm、MistsOfPandariaTreasures、TreasureHunter）**：向 `handler/systems/` 注入 `locale.lua`，向 `handler/` 注入 `localedump.lua`，在 `systems/formatting.lua` 的 `render_string()` 接入 `ns.translate`，并把 handler 界面文本包成 `L["..."]`。
- **F3（6 个旧扁平 handler）**：同一批注入改为放在 `handler/` 根目录；六插件共用同一套补丁。
- **F4（Directions）**：保留 AceLocale，按 `enUS.lua` 17 键重建 `zhCN.lua` 并新增 `zhTW.lua`；`The ` 故意留空以去掉英文冠词。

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
| `HandyNotes_Directions` | 14155 | `https://github.com/kemayo/wow-handynotes-directions` |
| `HandyNotes_DragonflightTreasures` | 615651 | `https://github.com/kemayo/wow-handynotes-dragonflight` |
| `HandyNotes_LegionTreasures` | 96500 | `https://github.com/kemayo/wow-handynotes-legiontreasures` |
| `HandyNotes_MidnightTreasures` | 934070 | `https://github.com/kemayo/wow-handynotes-midnight` |
| `HandyNotes_MistsOfPandariaTreasures` | 45644 | `https://github.com/kemayo/wow-handynotes-lostandfound` |
| `HandyNotes_ShadowlandsTreasures` | 422412 | `https://github.com/kemayo/wow-handynotes-shadowlandstreasures` |
| `HandyNotes_TreasureHunter` | 86342 | `https://github.com/kemayo/wow-handynotes-treasurehunter` |
| `HandyNotes_WarWithin` | 934069 | `https://github.com/kemayo/wow-handynotes-warwithin` |
| `HandyNotes_WrathOfTheLichKing` | 678106 | `https://github.com/kemayo/wow-handynotes-wrath` |

共享 handler 仓库：`https://github.com/kemayo/wow-handynotes-handler`（其 `wiki/Translation` 即 `Kemayo_Addons_Contributing_Translations.md` 的来源）。按该文档 `93-100` 行，PR 需分流：界面文本提到 handler 仓库，点位 note/label 提到各插件仓库。`HandyNotes_Directions` 本轮未纳入已发反馈包，此处地址仅备查。

`_feedback/` 保存按 handler 机制分组的反馈材料：

- `Feedback_to_Kemayo_en.md`：对外英文反馈稿，含分族说明、全局字符串修正原因和无 PR 反馈建议。
- `反馈给Kemayo_中文.md`：中文备忘，含傻瓜式发送步骤与 CurseForge 项目 ID。
- `Kemayo_zhCN_zhTW_feedback_F1_new_handler.zip`（27 个变更文件，已发送）。
- `Kemayo_zhCN_zhTW_feedback_F2_systems_handler.zip`（56 个变更文件，已发送）。
- `Kemayo_zhCN_zhTW_feedback_F3_legacy_flat_handler.zip`（113 个变更文件，已发送）。

每个 zip 只含 `changed/<AddonName>/...` 与 `patches/<AddonName>.patch`，不发送整插件，便于作者 review 和合并。

## 上游更新后的重放流程

1. 更新 `_temp/_Map_Addons_Kemayo/` 下对应插件源码（本子项目不修改源快照）。
2. 重新生成键表与参考映射：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_extract.py --extract --reference`
3. 重新生成主档骨架：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_extract.py --skeletons`
4. 对照新增/改名键补齐 `master/` 下的 zhCN 主档；不要覆盖已有译文。
5. 重新生成繁体：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_zhTW.py`
6. 重建成果目录：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_build.py`
7. 统一校验：
   `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_verify.py`

## 校验记录

- `python wow_Locales_zhCN/Kemayo_HandyNotes/_tools/_kemayo_verify.py`：12 个插件、简繁主档齐平、成果目录完整、Lua 语法全部通过。
- 构建幂等：连续两次 `_kemayo_build.py` 后 567 个产物文件哈希差异为 0。
- 源快照哈希：504 条全部与基线一致。
- 运行报错修复（2026-11-30）：F3 旧扁平 handler 的 `handler.xml` 漏登记定义 `ns.AddTranslations` / `ns.L` 的 `locale.lua`，导致 `locale/zhCN.lua:5 attempt to call a nil value`、`conditions.lua:465 attempt to index local 'L'` 及 `Expansion`/`DayOfWeek` 连带为 nil。已在 `_kemayo_build.py` 中为 F3 在语言文件之前登记 `<Script file="locale.lua"/>`，并在 `_kemayo_verify.py` 增加 F3 加载顺序与 `local L = ns.L` 检查。
- 实机译文补全（2026-11-30）：修复包裹器漏掉含撇号与带前导空格的界面文本（`What's notable?`、`" Chest"`、`Show waypoints for items you've already found?` 等 6 键）；补入 `ns.groups` 分组显示名 54 条（`Pepe`→佩佩、`Profession Knowledge`→专业知识点、`{npc:111573:Kosumoth}`→库苏莫斯等）；裸 `GROUP` 全局文本统一改为 `L["Group"]`＝分组；`formatting.lua` 增加原文键直查以支持带标记的分组名。`interface.enUS.json` 现为 107 键。
- 实机设置项补全（2026-11-30）：Directions 的 8 条设置文本原为 `Directions.lua` 硬编码，现已包成 `L[...]`、补入 `enUS.lua` 与简繁主档（截图中的长说明、Icon Scale、Icon Alpha、Minimap 均已汉化）。Midnight/WarWithin/Dragonflight 的分组名 `GLYPHS` 暴雪全局文本原显示「雕文」，已改为 `L["Skyriding Glyphs"]`＝驭空术魔符／天空騎術雕紋（词典 id 94242）；全插件的 `BAG_FILTER_JUNK` 全局文本改为 `L["Junk"]`＝杂物／雜物，避免客户端显示「垃圾」，并加入校验器防止裸 `GLYPHS` / `BAG_FILTER_JUNK` 回归。
- 动态文本补全（2026-11-30）：函数返回与字符串拼接的 note/label 原先无法静态提取，典型如 Shadowlands 的 Dead Blanchy 多日照料长文本。已新增 `_kemayo_extract.py` 的 `dynamic` 键提取与 `_kemayo_build.py` 的片段包裹，仅包装已登记的可译字面量，保留运行时上色和拼接逻辑；共补入 127 条动态片段（Shadowlands 76、Midnight 18、Dragonflight 16、其余 17），校验器会检查每条动态键在成果目录中已成 `L[...]`。
- 未做游戏内 `/reload` 验证：镜像中未安装这些插件，需用户手动安装后按开发计划 P5 验证。
