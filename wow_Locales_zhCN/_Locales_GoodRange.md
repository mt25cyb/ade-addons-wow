# GoodRange 本地化维护

> 类型：E 类源码级改造；社区 v0.11.3 汉化重放到上游 v0.13.0。

## 版本与译文来源

- 上游基线：**v0.13.0**（`GoodRange.toc:5`，`## Interface: 120107, 120105, 16001, 20506`）。
- 社区参考：`_temp/GoodRange_zhCN/`，v0.11.3，`zhCN.lua` 共 145 条（其中 1 条 key 为多行拼接，纯 String-key 提取只拿到 144 条）。
- 主档：`GoodRange_zhCN.lua`，**173 条**，是词条唯一权威；插件内 `zhCN.lua` 由 `_tools/GoodRange_build.py` 从主档生成。
- 译文来源：社区 145 条沿用；上游 v0.12/v0.13 改写的 4 条旧串按新英文 key 重译；其余新增串与 `/grange` 调试输出自译。占位符 `%s` / `%d` / `%.2f`、颜色码 `|cffffd100..|r`、`\194\183`（`·`）转义结构全部保留。

## 机制

- 新增 `Locales.lua`（TOC 中位于 libs 之后、所有源码之前）建立 `ns.MergeLocale(t)` 与 `ns.L(key)`；`ns.L` 缺键回退 key 本身（英文原文），非 zhCN 客户端行为与原版一致。
- `zhCN.lua` 在 TOC **最后加载**，含 `GetLocale() ~= "zhCN"` 守卫；设置 `ns.IsCJK = true` 并把 `ns.Tape.FONTS` 压为游戏自带字体一项；末尾 `ns.MergeLocale(zhCN)` 合并 173 条译文。
- 加载时序纪律：所有在文件加载期求值的 `L()` 都会读到空表（回退英文）。两处特殊处理：
  1. `Options.lua` 的分享文案 `SHARE_TEXT` 取消文件顶部常量，改为 `whisperLink()` 内调用时 `L()`；
  2. `GOODRANGE_WHISPER` 弹窗 `text` 改在 `build()`（`PLAYER_LOGIN` 触发）运行时赋值。
- CJK 字体：随包字体与内置字体列表均为拉丁字形，`Style.lua` 的 `UI.Font` 与 `Tape.lua` 的 `setFont` 在 `ns.IsCJK` 时改用 `GameFontNormal:GetFont()`（懒解析，因 `Style.lua` 先于 `zhCN.lua` 加载）。
- 动态单位：`ns.UNIT`（`Compat.lua`）在中文客户端为 `yd`；三处含单位的串在源码里包住整个拼接表达式，运行时得到的主档 key 即社区版既有的 `... "yd" ...` 键。

## 修改位置（成果目录 = `wow_Locales_zhCN/GoodRange/`）

| 文件 | 改动 |
|---|---|
| `Locales.lua` | 新增：`ns.L` / `ns.MergeLocale` 注册表 |
| `zhCN.lua` | 新增：从主档生成，GetLocale 守卫 + CJK 字体 + 173 条译文 + MergeLocale |
| `GoodRange.toc` | libs 后插入 `Locales.lua`；末尾追加 `zhCN.lua`（共 2 处） |
| `GoodRange.lua` | 头部 `local L = ns.L`；29 处锚点（三条拖拽提示、`/grange stats/list` 输出、帮助串、v0.13 `/grange party` 调试输出、Profiles 提示） |
| `Options.lua` | 头部 `local L = ns.L`；84 处锚点（全部设置页/按钮/提示/弹窗 + v0.12 Profiles 页 + v0.13 Party & raid 页 + 隐藏开关 + 鼠标偏移滑条）；分享文案与密语弹窗改运行时取值 |
| `Style.lua` | 2 处锚点：`UI.Font` 的 CJK 字体替换 |
| `Tape.lua` | 头部 `local L = ns.L`；8 处锚点（徽章、`no data`、拖拽提示、焦点标签）+ CJK `setFont` |
| `Minimap.lua` | 1 处：`ns.L("Click: settings · Drag: move")` |
| `GoodVersion.lua` | 1 处：版本更新提示用 `(ns.L or 原样)` 守卫包裹 |
| `Compat.lua` / `Zones.lua` / `Items.lua` / `Estimator.lua` / `CHANGELOG.md` / `LICENSE` / `libs/` / `media/` | 未改动（原样复制） |

## 重新应用

**构建唯一权威源是纯净上游快照** `wow_Locales_zhCN/_gr_upstream_v0.13.0/`，不是游戏镜像（镜像是已本地化产物，不能作源）。快照由脚本的逆变换从成果目录生成，已验证 `python _tools/GoodRange_build.py` 连续两次产物 md5 完全一致（幂等）。

1. 上游升级时：用新版整目录覆盖 `wow_Locales_zhCN/_gr_upstream_v0.13.0/`（去掉 `Locales.lua` / `zhCN.lua`，TOC 还原为无这两行的原版）；同版重装则无需动快照。
2. 对照新版 enUS 文案更新主档 `GoodRange_zhCN.lua`（格式 `-- <插件> <版本> · zhCN 本地化（基准 enUS <版本>）` 首行 + `local zhCN = {...}` + `return zhCN`）。
3. 运行 `python _tools/GoodRange_build.py`：从快照出发逐条断言锚点命中数，生成 `wow_Locales_zhCN/GoodRange/`；上游行文变化会立即报出具体锚点，按新版调整 `GoodRange_build.py` 中的 `e.rep(...)` 规则。
4. 运行 `python _tools/GoodRange_verify.py`：校验语法、key 齐平、译文覆盖、加载序、版本头。
5. 把成果目录整体覆盖游戏插件目录（含 `z-ref_retail_Interface_AddOns/GoodRange/` 镜像）。
6. 更新 `_tools/zhcn_check_versions.py` 的版本基线（登记名 `GoodRange` → `GoodRange_zhCN.lua`）。

首次建立快照 / 快照丢失时：`python _tools/GoodRange_build.py --snapshot` 会从当前成果目录逆变换重建一份纯净上游到 `_gr_upstream_v0.13.0/`（退出前请确认快照内容与上游发布包一致）。

E 类源码改造**不走** `zhcn_sync.py`；重装后须重跑上述构建流程。

## 实机验证清单

- [ ] 中文客户端 `/reload` 无 Lua 报错；小地图图标 tooltip 显示「点击：设置 · 拖拽：移动」
- [ ] 插件设置页（`/goodrange`）：分区/小地图按钮/重置/分享/外观/图层/尺寸/时机/焦点与鼠标指向/配置文件/小队与团队 各页全中文
- [ ] 分享弹窗「将 Good Range 链接密语给：」、重置弹窗「将此角色的…恢复为默认值？」中文
- [ ] 配置文件页角色名后的「（此角色）」与状态串中文
- [ ] 小队与团队页的「重置位置」「不在小队中：…」中文
- [ ] 数字与分区徽章使用游戏自带字体、中文无方框乱码；切字体下拉显示「游戏默认」
- [ ] `/grange stats`、`/grange list`、`/grange party` 输出中文；帮助串含 `| party`
- [ ] 英文客户端抽查：全部回退英文原文（含新增页），与原版一致
- [ ] 拖动/锁定行为、隐藏开关（在射程内/外）、Party & raid 标签显示不受本地化影响
