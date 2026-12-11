# Krowi AchievementFilter（Khamul 元成就）本地化维护

> 类型：A-① AceLocale；基准版本：3.1.0。

## 机制

- 语言文件位置：`Localization/zhCN.lua`；`Localization/Files.xml` 已登记加载，无需改动。
- AceLocale 子 locale：enUS 建基准，缺 key 自动回退。

## 当前状态

- 主档：`Krowi_AchievementFilter_Khamuls_ExpMetaAchievementFilter_zhCN.lua`。
- 3.1.0 的 enUS 为 **46 键**，主档 46 键齐平，同步至镜像 `Localization/zhCN.lua`。
- 原译文为 ChatGPT 机翻，其中 15 个词条值仍为英文（坐骑收藏设置、RewardPreview 奖励预览、调试设置等分区），已补 14 条；`NPC` 官方中文即「NPC」，保留不译。

## 3.1.0 处理

- enUS 由 52 键缩为 46 键。
- 按用户裁决保留旧主档 7 条被上游改写的共有译文（如 `Khamul 的玩具收藏`、`资料片元坐骑收藏设置`、`Khamul 的坐骑收藏`），不跟随新镜像机翻。
- 补入 5 个分类键：`Coiled Nightmares`、`Abyss Anglers`、`Breaknecking Races`、`Time Rifts`、`Hearthstone`。
- `Hearthstone` 用于玩具成就分类（`DataSources/ToyAchievements/CrossExpansion.lua:126`），按术语规范译「炉石」，不采用镜像的「炉石传说」。
- 删除 11 个 3.1.0 已无 enUS 定义、源码也无 `L[...]` 调用的 RewardPreview/Debug 死键。

## 遗留

- 部分词条仍存在翻译错误，待后续单独精修，不在本轮补全范围内。
