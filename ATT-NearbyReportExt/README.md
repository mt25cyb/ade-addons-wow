# ATT-NearbyReportExt

ATT 第三方子插件：以 ATT「报告附近的内容」的聊天输出为数据源，弹出 SilverDragon 式的目标信息面板与最近发现清单（不依赖 SilverDragon）。

- 版本：`v7-r002-b037`（TOC `1.5.3`）
- 依赖：`AllTheThings`（硬依赖，TOC `## Dependencies`）
- 命令：`/nre list`（清单）、`/nre clear`（清弹窗）、`/nre clearlist`（清清单）、`/nre options`（设置）
- 入口：小地图按钮（左键清单 / 右键设置 / 拖动移动）、Addon Compartment 图标
- 数据来源：挂钩 `ATTC.print` 的 `NEARBY` 输出，ATT 输出一条即弹一条、清单加一条；不改 ATT 内部状态
- 面板交互：左键 `/targetexact`、右键忽略并关闭、Ctrl Pin、Shift 聊天链接、Alt 拖动（清单条目同款）
- 忽略名单：自建存档 `db.ignored`（ATT 的忽略表无公开 API）
- 完整文档：`_docs/plans/ATT-NearbyReportExt-dev-plan.md`（数据流、API 依据、验证清单）
