# VanasKoS 本地化维护

> 类型：B 类多文件；每个 `*_Locale.lua` 内含全部语种段；基线 12.1.5.3。

## 机制

- 文件共 **15 个**：根目录 `VanasKoS_Locale.lua` + `modules/` 下 14 个。
- 每个文件用 `LibStub("AceLocale-3.0"):NewLocale("<模块名>", "<语种>")` 按模块注册，同一文件依次写 enUS / frFR / … / zhCN / zhTW 等段。
- 项目子目录 `VanasKoS/` 与插件目录结构完全一致，同步时整体覆盖 15 个文件，TOC 无需改动。

## 关键规则

1. **少数 enUS 值不是 `true`，而是实际显示文本**。此时译「值」而非译 key：
   - `_UNKNOWN_NAME_` / `_UNKNOWN_REALM_` 的值为 `"unknown"` → 未知；
   - `Save data gathered in normal mode` 的值为 `"Gather in Normal Mode"`；
   - Notifier 的 5 个 key 的 enUS 值含 `|cffff00ff...|r` 颜色码，翻译必须保留。
2. **enUS 段不是完备基线**。AceLocale 对未注册 key 回退为 key 本身，zhCN 段里「enUS 没有」的 key 仍会被源码引用并显示中文，**绝不可当废弃 key 删除**。
   - 实测 34 个：根 13 + Importer 5 + PvPDataGatherer 15 + Synchronizer 1，均在用。
3. 缺失标记写法：`--[[Translation missing --]]` 紧邻一行被注释的空译文；补齐时须**同时删掉标记行**。
4. 排版：zhCN 段 key 顺序与行首缩进对齐 enUS 首现顺序；zhCN 独有 key 排末尾；保留段首注释与 `if L then` / `end`，其他语种段完全不动。
5. 上游 enUS 段自带的重复 key（后值覆盖前值、无功能影响）属上游打包问题，**不改动上游 enUS 段**。

## 当前状态与变更

- 15 个文件缺失 0；34 条「多余」为已知预期，不能删。
- 2026-12-07：镜像从 12.1.5.1 升到 12.1.5.3，15 个 zhCN 段全部被上游覆盖；逐一核对 0 缺失后整体回同步，`BASELINE_OVERRIDE` bump 至 12.1.5.3。
- 校验：`zhcn_diff_keys.py --addon VanasKoS`（同文件切段比对）。
