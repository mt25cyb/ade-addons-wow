# EmberLedger 本地化维护

> 类型：A-① 变体 / B 类整文件；基准版本：2.3.5。

## 机制

- 自建本地化框架（非 AceLocale）：`Localization.lua` 内嵌 `local enUS = {...}` 基线表，英文串即 key，共 141 条。
- 基线表装入 `EL.L`；`localeOverrides` 按 `EL.locale` 合并，上游已有 `["ruRU"]` 社区全译。
- TOC 第三位加载 `Localization.lua`。

## 当前状态

- 主档：`EmberLedger/Localization.lua`，为镜像完整副本 + 版本头，在 `localeOverrides` 的 ruRU 表后平级插入 `["zhCN"]` 全译 141 条。
- 同步方式：整文件覆盖镜像；**不登记 diff_keys**，因为 enUS/zhCN 同文件且结构与 SEGMENT 模式不同，齐平用一次性脚本核对 enUS 141 / zhCN 141。
- 版本头必须严格为 `（基准 enUS <版本>）`，括号内不得加后缀，否则 check_versions 正则不识别。

## 术语与保留项

- `Concentration` 专注（10.2 现役官方资源名）。
- `Artisan Moxie`、`Imbued Mulch` / `Mulch` 为 12.0 新系统，Wowhead CN 地域受限且社区无权威译名，保留英文。
- `Conc 1/2` 专注 1/2、`charges` 次数、`Realm` 服务器；`/el` 命令、`P1/P2` 保留。
- Welcome 长文本保留 `\n\n` 结构全译。

## 变更记录

- 2026-11-19：完成主档与同步。
- 2026-11-30：镜像目录消失，sync / check_versions 报 `UNINSTALLED`，主档保留备查。
- 2026-12-01：镜像重新出现（2.3.5），`Localization.lua` 被上游覆盖、zhCN 块丢失；`SYNC->OVERWRITE` 后执行 `zhcn_sync.py --plugin EmberLedger` 恢复，复查 zhCN 块已回、全量 dry-run 无差异。
