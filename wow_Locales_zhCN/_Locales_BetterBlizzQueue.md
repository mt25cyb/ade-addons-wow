# BetterBlizzQueue 本地化维护

> 类型：E 类语言机制注入；基准版本：1.1.5。

## 机制

- 上游无任何本地化机制；retail 与 classic 两套源码（主 TOC + 5 分客户端 TOC）共 13 处硬编码英文。
- 用户指定仅 enUS + zhCN。
- 新建 `locales/locale.lua` 加载器：`BBQL` 全局注册表，`GetLocale()` 选表、缺键回退 enUS；TOC 中语言文件先于主 lua 加载。
- 新建 `locales/enUS.lua` / `locales/zhCN.lua`：13 键（固定 key：`QUEUE_EXPIRES_IN` / `DUNGEON_POPPED_*` / `POPPED_*` / `SAFEQUEUE_CONFLICT` / `BBF_INTEGRATION` / `SETTINGS_TITLE` / 3 个复选框 / `CHAT_PREFIX`）。
- 逐条赋值统一用局部变量 `L.xxx = "..."`，与 diff_keys `dotted` 口径一致；纯表构造 `{ KEY = ... }` 无法解析。
- 两个源码文件各 12 处替换（`local L = BBQL.L` 注入 + 13 处字符串改 L 引用），脚本逐条断言恰好命中 1 次并检查硬编码残留；6 个 TOC 各插入 locales 三行。

## 术语

- 队列即将过期、队列立即弹出、地下城队列在 %s 后弹出、启用 5 秒预警音、隐藏其他计时条（如 BigWigs）。
- `CHAT_PREFIX` 的 `QueueTimer:` 译「队列计时器:」，色码保留。

## 工具与校验

- sync 登记全部 11 个文件（3 locales + 2 源码 + 6 TOC）；源码与 TOC 均为成果，上游更新后全量重放。
- check_versions 版本头在 `locales/zhCN.lua`，按 `TaxiCatalog` 式子路径登记；diff_keys `dotted: r"L\.\w+"`。
- 首次落盘镜像需先建 `locales/` 子目录（sync 不自建父目录，缺目录报 `NO_LOCALE`）。
- 13=13，缺失 0；5 文件 Lua OK；sync 幂等 EQUAL；check_versions MATCH。
- 经验：新语言键形态要与 diff_keys 既有口径对齐。
