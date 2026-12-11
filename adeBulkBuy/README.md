# adeBulkBuy（ADE v7.2）

商人处批量购买插件：Shift+右键点击商人物品，一次购买多组。

- 版本：`v7-r002-b012`
- 客户端：12.x（TOC `120105`）
- 存档：`ADEDB_BULKBUY.settings.*`（新插件，无旧档迁移）
- 依赖：**无外部依赖**，内置 adeUtilKit 碎片
- 多语言：**3 语言**（enUS / zhCN / zhTW）

## 起源
以 TKBulkBuy 的整体外观与 12.x 合规订单算法为基础，数量输入区改用 BuyEmAll 的金边黑底 MoneyFrame 条 + 左右箭头；BuyEmAll 仅保留替代货币、Unique 限购与确认范式。规避了 BuyEmAll 在 12.1.5 的 `GetItemInfo`/`GetItemFamily`/`GetItemCount` 全局移除报错。

## 命令
`/adebulkbuy`（别名 `/abuy`）：`hint` 开关商人 tooltip 提示行；无参数打印帮助。

## 操作
Shift+右键商人物品打开购买窗；数量条左右箭头 / 键盘数字与方向键 / Stack / Max 调整数量；「买到此持有总数」复选框切换语义；Buy（大额需二次 Confirm）/ Cancel。

详见 `_docs/plans/ADEv7.2-adeBulkBuy-dev-plan.md`。
