# RecipeRecorder 简体中文改造：开发流程与修改位置

> E 类：源码级自建多语言改造。上游 `1.1.17` 全部用户文本硬编码英文、无任何本地化机制，
> 且核心说明行走 `tooltip:AddLine` 追加（D 类外挂补丁不便劫持），故走源码包裹
> `L["<英文原文>"]` + 插件私有命名空间语言表缺键回退。
> 本文是唯一改造文档：机制、范围、修改位置、重新应用方法与实机验证清单。

## 一、机制设计

- **成果目录**：`wow_Locales_zhCN/RecipeRecorder/`（改造后完整插件，可整目录覆盖游戏插件目录）。
- **词条主档**：`wow_Locales_zhCN/_Locales_RecipeRecorder_zhCN.lua`（6 条中英对照，唯一权威）。
- **插件内语言文件**：`RecipeRecorderLocale.lua`，由 `_tools/_recipe_recorder_build.py` 从主档生成。
- **加载顺序**：`RecipeRecorder.xml` 中 `RecipeRecorderLocale.lua` 位于 `modules\main.lua` 之前。
- **命名空间**：语言文件与功能文件均取 `local _, ns = ...` / `local addonName, ns = ...`，
  语言表挂在插件私有表 `ns.L`，不新增 `_G` 顶层键。XML 加载的 Lua 可取 `...` 第二返回值，
  实证：`z-ref_retail_Interface_AddOns/ArcaneWizardLibrary/locale/locale.xml:6` 加载
  `localization.zhCN.lua`，该文件 `:1` 即 `local _, LIB = ...`。
- **回退策略**：`GetLocale() == "zhCN"` 时挂中文表；其他语言挂空表，二者均用
  `__index = function(_, key) return key end` 缺键回退英文原文，非中文客户端行为与原版一致。
- **API 依据**：`GetLocale() : localeName` 见
  `z-ref_wow-dev-doc/wow_API_wiki.gg/_1-1_Main.md:5549`；该索引更新至 12.0.5
  （同文件 `:9`），`_docs/api/api-changes-overview-12.x.md` 无移除记录。

## 二、翻译范围决策

| 范围 | 决策 |
|------|------|
| `modules/main.lua:52,70,81` 三条 `print` 状态提示 | 全包全译 |
| `modules/main.lua:140` 无小号时的 ` none` | 全包全译（保留前导空格） |
| `modules/main.lua:142` `%s and %d more` | 全包全译（保留 `%s` / `%d`） |
| `modules/main.lua:145` `|cff00ccffKnown alts:|r` | 全包全译（保留颜色码） |
| `RecipeRecorder.toc` 的 `## Notes` | **不追加** `Notes-zhCN`（遵循子项目 README `:75` 口径） |
| 插件名 `RecipeRecorder`、保存变量名、事件名、`"player"`、`ITEM_SPELL_KNOWN` | 保留英文 |
| `format("%s %s", ...)`、`format("-%s|r", realm)`、`format("|c%s%s|r", ...)` | 纯结构拼接，不译 |
| `RecipeRecorder.xml`、`icon.blp`、TOC 其余字段 | 不改 |

## 三、修改位置明细（产物 = `wow_Locales_zhCN/RecipeRecorder/`）

| 文件 | 改动 |
|------|------|
| `RecipeRecorderLocale.lua` | **新增**：6 条 zhCN 表 + `GetLocale()` 分支挂 `ns.L` |
| `RecipeRecorder.xml` | 在 `modules\main.lua` 前插入 `RecipeRecorderLocale.lua` |
| `modules/main.lua` | 头部改为 `local addonName, ns = ...` 并接 `local L = ns.L`；6 处字符串包 `L["..."]` |
| `RecipeRecorder.toc` / `icon.blp` | 未改动 |

## 四、重新应用（上游更新 / 重装后）

1. 用上游新文件覆盖 `wow_Locales_zhCN/RecipeRecorder/` 中的 `RecipeRecorder.toc`、
   `RecipeRecorder.xml`、`modules/main.lua`、`icon.blp`；
2. 若上游新增/改动用户文本，先更新主档 `_Locales_RecipeRecorder_zhCN.lua`；
3. 在项目根目录运行 `python _tools/_recipe_recorder_build.py`：脚本生成语言文件并逐条断言
   6 处包裹锚点，上游行文变化会报错并指出锚点；脚本幂等，重复运行不重复插入；
4. 运行 `python _tools/_recipe_recorder_verify.py`，确认语法、词条、占位符、颜色码与英文残留；
5. 覆盖镜像目录：`python _tools/_recipe_recorder_build.py --apply-mirror`，
   或手动把 `wow_Locales_zhCN/RecipeRecorder/` 整目录复制到
   `z-ref_retail_Interface_AddOns/RecipeRecorder/`。

## 五、实机验证清单

- [ ] 中文客户端登录后聊天框出现绿色 `RecipeRecorder: 正在更新物品……` 与 `更新完成。`（或 `更新失败。`）
- [ ] 悬停已学会的配方，物品提示末尾出现 `已学会的小号：` 行，颜色仍为原来的青色
- [ ] 有多个小号学会时显示 `，另有 N 个`，数字正确
- [ ] 没有小号学会时显示 `已学会的小号： 无`
- [ ] 其他角色名与服务器后缀（如 `角色-服务器`）显示正常
- [ ] 非中文客户端全部回退英文原文，与原版行为一致
