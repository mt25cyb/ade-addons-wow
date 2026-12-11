# TipTac / TipTacItemRef / TipTacOptions 本地化维护

> 类型：E 类语言机制注入改造；基准版本 v26.11.11。

## 判定

- TipTac 四件套（Frozn45）无任何本地化机制，纯英文硬编码。
- `_temp/_CN` 社区汉化版基于旧版 **26.09.03**，且为硬编码直接替换；官方已更新至 26.11.11 并新增 `_Forever.toc`。
- TipTacTalents 无任何用户可见文本（CN 版零改动），不处理。

## 机制

- **英文原文作 key**：源码显示文本 `"English"` → `L["English"]` 引用。
- `locale.lua` 加载器按 `GetLocale()` 选 zhCN 表、否则 enUS 表（值=原文），缺键回退 key 原文；英文用户零感知。
- 三插件独立全局表：`TTL` / `TTIRL` / `TTOL`。
- 语言文件必须幂等初始化**全局表 + 子表**：`<VAR> = <VAR> or {};` + `<VAR>.enUS/<VAR>.zhCN = ... or {};`。
- TOC 中 `locale.lua` 必须先于所有引用 `L` 的源码；TipTacOptions 的 locales 块前移到 `ttLayouts.lua` 之前。

## 改造规模

- ttCore 26 处（21 键）；ttItemRef 68 处（42 键）；ttOptions 845 处 + ttLayouts 53 处（719 键）。
- 18 个 TOC 各插 `locales\{enUS,zhCN,locale}.lua` 三行（enUS/zhCN 先于 locale.lua 加载）。
- 782 键全齐平，缺失/多余 0；7 文件 Lua OK；sync 幂等 EQUAL；check_versions 全 MATCH。

## 译文裁决

- CN 版 diff 自动提取映射 780 条（贪心串对齐），人工审阅修正：
  - CN 系统性错译 `reaction` →「默认」全部改为「反应」（14+ 条）。
  - 颜色项贪心错位按 CN 原文对回；`Tapped Color` 修正为「已攻击颜色」（CN「点击颜色」错译）。
- 26.09.03 → 26.11.11 新增文本自译（CN 版没有）：
  - `if_` 区段约 60 条（任务/货币/成就/战斗宠物/幻化外观幻象套装/导灵器/精华/符文之力/法术书弹出/宠物动作的 ID 显示与品质色边框选项）。
  - ID 行 28 条（ItemID / SpellID / QuestID 等）、低血量血条颜色 4 条、Tooltip Scale 等。
- `{caption:` / `{error:` / `{highlight:` 标记语法保留英文，只译文本；CN 版 ttLayouts 曾把标记改中文，错误，不采纳。
- 刻意保留：`----- {highlight:...} -----` 技术分隔行（纯占位参数）、cfg 内部键、`MOD_NAME .. " - Xxx"` 框架注册名、Shift/Ctrl/Alt 键名、TacoTip/TipTac 产品名。

## 提取管线三坑

1. 字面量替换必须**整串消费**（含两侧引号）；只换引号内文本会留下 `label = "L["..."]"` 嵌套错乱。
2. 行级白名单判定 prefix 取 `m.start(0)`（开引号之前）；取 `m.start(1)` 会含开引号导致闭合段模式永不匹配。
3. 枚举「剩余英文」的排除规则（`cfg[` / `_G[` / `` `L[` `` 引用内串）必须放在 **list key 分支之前**；`TTOL.L["key"]` 的 `[` 会被 `\[\s*$` 误判为 list key 位置。

## 线上问题与修复

- 加载顺序报错：语言文件在 `locale.lua` 之前加载却依赖它初始化全局表；`ttLayouts.lua` 排在 locales 之前。修复为全局表 + 子表幂等初始化，并前移 5 个 TipTacOptions 的 locales 块。
- 内部名/标记误译：`StripTextures(obj=nil)` 报错，`.. $` 白名单把 `_G[...]` 内部全局名拼接当显示文本；4 处 L 引用回退字面量（`_G[tipName.."Backdrop"]`、`_G[ownerName.."Icon"]`、`_G[PARENT_MOD_NAME .. "Talents"/"ItemRef"]`）。`{caption:` 标记也恢复原文，否则 `AddMessageToChatFrame` 色码解析失效。
- 经验：`..` 拼接白名单必须排除 `_G[...]` 内部名上下文；标记语法（`{xxx:` / `|c` 色码）译文不得改变标记本体；注入 locale 必须做「初始化顺序 / 选表 / TOC 顺序 / 源码首行 L 引用」四联检。

## 工具链

- sync 登记全部 28 文件（3 locales×3 + 源码 4 + TOC 15）；源码与 TOC 均为成果，上游更新后全量重放。
- check_versions（`TipTac/locales/zhCN.lua` 子路径，基准 26.11.11）；diff_keys `enus=locales/enUS.lua`（key=原文的参考基准文件，生成物）。
- 剩余英文枚举仅 1 条合理保留项。
