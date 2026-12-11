# ParchmentReader 本地化维护

> 类型：A-① 自建 RegisterLocale 注册表 + 白名单/TOC 双改镜像；基准版本：2.7.0。

## 机制

- `Localization.lua` 定义 `ParchmentReader:RegisterLocale(locale, strings)` 与 `supportedLocales` 白名单；不在名单内回退 enUS。
- `Locales/enUS.lua` 等 6 个语言文件调用注册，使用 **key=value 同文表**（英文串即 key，406 条），L 表 metatable 缺键回退。
- TOC 有 5 个客户端版本：Vanilla / TBC / Mists / Camelot / 正式，各自维护完整加载清单。

## 当前状态

- 主档：`ParchmentReader_zhCN.lua`，`RegisterLocale("zhCN", {...})` 全译 **406 条**。
- 镜像改动：
  - `Localization.lua` 的 `supportedLocales` 加 `zhCN = true`，否则白名单会拦截并回退 enUS。
  - 5 个 TOC 均在 `Locales\ptBR.lua` 后登记 `Locales\zhCN.lua`。
- enUS 406 / zhCN 406，缺失 0、多余 0。
- 同值保留 4 条：`Esc`、`Home / End`、`Page Up / Page Down`、`Parchment Reader`。

## 维护要点

- TSV 分隔符 `|` 与颜色码 `|cFFD1AD61` 冲突：含颜色码的 9 条 key 曾被子串截断，构建脚本使用硬编码映射。
- 译文中的 `\n` 等转义序列不做二次转义，直接按 Lua 转义输出。
- [Editor] / [SavedVariables] 等调试信息约 60 条已全译，`%s` / `%d` / `%.2f%%` 原样保留。
- 工具链：diff_keys、sync、check_versions；落点 `ParchmentReader/Locales/zhCN.lua`；版本 2.7.0 MATCH。
