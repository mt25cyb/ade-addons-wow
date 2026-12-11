# Kemayo HandyNotes 系列简繁本地化

> 类型：E 类源码级改造 + 独立成果目录；基线为 11 个插件（`HandyNotes_Directions` 已退出）。
> 状态：P0–P4 已完成，P5 实机验证待执行。

## 范围

为 11 个 Kemayo HandyNotes 子插件建立统一多语言机制，产出简体中文（zhCN）与繁体中文（zhTW）语言文件。成果作为 `wow_Locales_zhCN/` 下的独立子项目维护，不直接改动 `_temp` 源快照。

2026-12-04 上游更新后，8 个插件升级并自带与本项目原方案同构的翻译机制；`HandyNotes_Directions` 按用户指令退出本项目。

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

不在范围：镜像中名称相近但属于 Xinhuan 的 `HandyNotes_*` 系列；`HandyNotes_Directions` 自本轮起退出，镜像目录与官方快照逐字节一致，未写入我方文件。

## 机制

- **NATIVE（9 个）**：BFA、Midnight 与 8 个升级插件的上游 handler 已自带 `ns.AddTranslations` / `ns.translate` / `localedump.lua`，且界面文本已包 `L["..."]`。成果只新增 `handler/locale/{zhCN,zhTW}.lua` 与插件 `locale/{zhCN,zhTW}.lua`、登记加载行，并给 `systems/formatting.lua` 补原文直查；不再注入 `locale.lua` 或重包接口文本。
- **LEGACY（2 个）**：WarWithin、WotLK 仍是旧扁平 handler，沿用此前的 `locale.lua` / `localedump.lua` / `render_string()` 注入与接口文本包裹补丁。WotLK 镜像已含此前注入版本，构建保持幂等。
- 数据文件里的 `note` / `label` 英文原文一律不改，由 `formatting.lua` 按归一化的英文键查表翻译。纯标记条目（如 `{npc:18940}`）按上游规则不翻译。

## 目录与规模

```text
Kemayo_HandyNotes/
├── _README.md                       # 指向本文件的简短入口
├── master/
│   ├── source-hashes.txt            # 源快照哈希基线
│   ├── keys/                        # enUS 键表、Zarillion 参考映射
│   ├── interface/{zhCN,zhTW}.lua    # 共享 handler 界面文本主档（98 键）
│   └── <AddonName>/{zhCN,zhTW}.lua  # 插件 note/label 主档
├── plugins/<AddonName>/             # 构建产物，可手动安装
└── _tools/
    ├── _kemayo_extract.py           # P0 键与参考映射提取
    ├── _kemayo_zhTW.py              # P3 简转繁 + 繁体参考命中
    ├── _kemayo_build.py             # P2 生成成果目录
    ├── _kemayo_verify.py            # P4 统一校验
    ├── _kemayo_locale_template.lua
    └── _kemayo_localedump_template.lua
```

主档共 **2371 条**：2081 条 note/label 键（含 BC/WotLK 各 1 条 `EXTRA_KEYS` 白名单纯标记键）+ 127 条动态拼接/函数返回片段 + 56 条 `ns.groups` 分组显示名 + 107 条 handler 界面文本。Directions 的 25 条 AceLocale 键已随支持移除。

## 翻译来源与规则

- 中文简体以英文原文为基准逐条翻译；`_temp/_Map_Addons_Zarillion/*/localization/zhCN.lua` 用于术语和整句参考，命中 227 条。
- 繁体以已校验简体主档经 OpenCC `s2twp` 转换，并优先采用 Zarillion 繁体参考命中项（64 条）；术语句另做覆盖，如 `战团→戰團`、`坐骑→坐騎`、`宠物→寵物`、`任务→任務`、`宝箱→寶箱`、`炉石→爐石`。6 条通用术语已写入 `wow_dict`（id 94236–94241）。
- `{npc/item/spell/quest/area/achievement/object/location/map:id}` 等标记保留；`{gc:red:...}` 只译第三段文字；`%s`、`%d`、`%1$s`、`%2$s` 保留。
- 不翻译生物、物品、法术、区域、成就名称。
- 2026-12-04 补译：BC/WotLK 的 `Spirit Healer` 按用户指定译为「灵魂医者」（繁体「靈魂醫者」），以 `EXTRA_KEYS` 白名单保留 `{npc:6491:Spirit Healer}` 原文键；术语入 `wow_dict` 的 `npc` 分类（id 94244）。⚠ 不可从已同步镜像重跑 `_kemayo_extract.py --extract`，否则 dynamic 键丢失；增量补键须用主档恢复键表。

首轮存疑译文（未阻断交付，建议实机复核）：

- `Use the scale to buy the mount` → `用鳞片购买坐骑`（`scale` 是否指物品「鳞片」待确认）
- `Potential hexmask or locked room` → `可能是咒术面具或上锁房间`（`hexmask` 无权威译名）
- `Rostrum of Transformation` → `变形讲坛`
- `Wind Rider Master` → `驭风者管理员`
- `Dreamer's Bounty` → `梦者赏金`

## 安装与重放

每个成果目录都是完整插件，直接复制 `plugins/<AddonName>/` 到游戏 `Interface/AddOns/` 对应目录即可。所有插件依赖核心 `HandyNotes`（上游 TOC 的 `RequiredDeps: HandyNotes`）。中文客户端自动加载 zhCN，繁体客户端自动加载 zhTW；英文客户端因语言守卫不加载这些文件，仍显示英文。

上游更新后：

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

## 校验与遗留

- 11 个插件简繁主档齐平、578 个成果文件 Lua 语法通过、连续构建哈希差异 0、源码哈希 568 条（镜像同步差异按成果一致性放行）。
- 镜像 11 个插件的 `locale/{zhCN,zhTW}.lua`、`handler/locale/{zhCN,zhTW}.lua` 与加载行逐插件复查通过；尚未做游戏内 `/reload` 验证。
- 2026-12-04 上游更新重做：8 个插件升级并原生支持翻译；删除 Directions 全部项目产物；NATIVE 9 个只注入语言文件 + 加载行 + 原文直查，LEGACY 2 个保留旧补丁；接口键全部命中既有 107 键主档，仅新增 Dragonflight 1 条、Shadowlands 替换 1 条 note 译文。
- 上游反馈（不含 Directions）：`_feedback/` 的 F1/F2/F3 三个按 handler 机制分组的 zip 已于 2026-12-01 通过 GitHub/CurseForge issue 附件发送完毕（本地 zip 已清理）；英文反馈稿与中文备忘稿保留为发送记录，不用 PR。
