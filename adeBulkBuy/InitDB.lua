-- adeBulkBuy — 默认值唯一权威源（ADE v7.2）。
-- 存档：ADEDB_BULKBUY = { settings = { ... } }；新插件，无旧档迁移。
local A = _G.adeBulkBuy or {}
_G.adeBulkBuy = A

A.DEFAULTS = {
    settings = {
        last = {},        -- [itemID] = { n = 数量, upTo = _bool, toBuy = 数量 }
        hint = true,      -- 商人 tooltip 提示行
        upTo = false,     -- 买到此持有总数（含背包已有）
        confirm = true,   -- 大额购买二次确认（BuyEmAll 范式）
    },
}

A.L = A.Locale.Pick()
