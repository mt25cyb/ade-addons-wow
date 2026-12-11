# AuctionMaster 本地化维护

> 类型：A-① 自研 Locale 注册表；基准版本：11.8.4。

## 机制

- 插件有自研 locale 机制但无 zhCN：`src/locale/Locale.lua` 提供注册表，`AM.Locale.Texts(code)` 填表，enUS 为 base 叠加覆盖，`AM.L` 元表缺键返回 key。
- `Core.lua` 启动时 `Locale.Apply(GetLocale())` 按客户端语言自动生效；另有 `/am locale` 开发者 override。
- 新建 `src/locale/zhCN.lua` 并在 TOC 登记即可生效。

## 主档与落点

- 主档：`AuctionMaster_zhCN.lua`，版本头 + **464 键**全量自译，分段与键序对齐 `enUS.lua`。
- 键为固定 key（`SCAN_BAR` / `LEDGER_NET` 等 18 段），不是英文原文。
- **TOC 登记**：镜像 `AuctionMaster.toc` 的 `src/locale/deDE.lua` 行后加 `src/locale/zhCN.lua`；该 TOC 行是成果的一部分，上游重装/更新后需重打（sync 只管语言文件）。

## 术语与校验

- 完整扫描、市场价、账本（Ledger）与日志（Journal）、捡漏（Bargains）、挂售、退回、押金、拍卖行抽成（AH cut）、分解（Disenchant）；`Warband bank` 战团银行（官译）。
- 464=464，缺失 0、占位符不一致 0、值相同 4（`%d/%d`、`<=`、`AuctionMaster`、`Discord` 合理同文）。
- 工具链：sync `SYNC_FILES`、check_versions `HEADER_FILES`、diff_keys `ADDONS`。
- 当前镜像未安装，主档保留备查；重装后需重新同步并重打 TOC 行。
