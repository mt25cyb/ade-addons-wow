-- MarketLens_Scanner 1.7.1 · zhCN 本地化（基准 enUS 1.7.1）
local _, ns = ...

local L = {
    TAB = "Scanner",
    TAB_TITLE = "MarketLens - Scanner",
    PAGE_TITLE = "Auction House data",
    PAGE_DESCRIPTION = "Update current MarketLens prices and market depth directly from the open Auction House.",
    INFO_TITLE = "Scanner",
    INFO_SUBTITLE = "Refreshes the local MarketLens price snapshot directly from the open Auction House.",
    INFO_UPDATE_LABEL = "Update",
    INFO_UPDATE_DESC = "The scan starts only when you click Update now. MarketLens reads a full current Auction House snapshot including price depth. Blizzard limits this full snapshot to once every 15 minutes per account.",

    READY_TITLE = "Ready to update",
    READY_DETAIL = "MarketLens can refresh the local price snapshot now.",
    CURRENT_TITLE = "Market data is up to date",
    CURRENT_DETAIL = "Local snapshot updated successfully.",
    WAITING_TITLE = "Auction House is busy",
    WAITING_DETAIL = "MarketLens will start automatically as soon as the current query is finished.",
    REQUESTING_TITLE = "Connecting to the Auction House...",
    REQUESTING_DETAIL = "MarketLens is starting the market query. No action is required.",
    RECEIVING_TITLE = "Loading Auction House data...",
    RECEIVING_DETAIL = "%s auctions loaded",
    RECEIVING_DETAIL_START = "Waiting for the first market data...",
    PROCESSING_TITLE = "Updating MarketLens data...",
    PROCESSING_DETAIL = "%s / %s auctions processed",
    FINALIZING_TITLE = "Preparing market snapshot...",
    FINALIZING_DETAIL = "%s markets prepared",
    ERROR_TITLE = "Update could not be completed",

    STEP_QUERY = "1  Query",
    STEP_LOAD = "2  Load data",
    STEP_SAVE = "3  Save",

    UPDATE_NOW = "Update now",
    BUTTON_COOLDOWN = "Update in %s",
    BUTTON_WAITING = "Waiting...",
    BUTTON_LOADING = "Updating...",

    LAST_UPDATE = "Last update",
    MARKET_ENTRIES = "Market entries",
    ITEMS = "Unique items",
    NEVER = "Never",
    JUST_NOW = "just now",
    LESS_THAN_MINUTE = "< 1 min ago",
    MINUTES_AGO = "%d min ago",
    HOURS_AGO = "%d h ago",


    OPEN_AH = "Open the Auction House first.",
    SCAN_TIMEOUT = "The Auction House did not finish the update in time. Try again in a moment.",
    SCAN_FAILED = "The Auction House snapshot could not be loaded. Please try again after the cooldown.",
    NO_RESULTS = "The Auction House returned no usable market data.",
    SCAN_CANCELLED = "Update cancelled.",
}

if GetLocale and GetLocale() == "zhCN" then
    L.TAB = "Scanner"
    L.TAB_TITLE = "MarketLens - Scanner"
    L.PAGE_TITLE = "拍卖行数据"
    L.PAGE_DESCRIPTION = "直接从打开的拍卖行更新当前 MarketLens 价格与市场深度。"
    L.INFO_TITLE = "Scanner"
    L.INFO_SUBTITLE = "直接从打开的拍卖行刷新本地 MarketLens 价格快照。"
    L.INFO_UPDATE_LABEL = "更新"
    L.INFO_UPDATE_DESC = "只有点击「立即更新」才会开始扫描。MarketLens 会读取完整的当前拍卖行快照（含价格深度）。暴雪限制每个账号每 15 分钟只能获取一次完整快照。"
    L.READY_TITLE = "可以更新"
    L.READY_DETAIL = "MarketLens 现在可以刷新本地价格快照。"
    L.CURRENT_TITLE = "市场数据已是最新"
    L.CURRENT_DETAIL = "本地快照更新成功。"
    L.WAITING_TITLE = "拍卖行正忙"
    L.WAITING_DETAIL = "当前查询结束后 MarketLens 会自动开始。"
    L.REQUESTING_TITLE = "正在连接拍卖行..."
    L.REQUESTING_DETAIL = "MarketLens 正在发起市场查询，无需任何操作。"
    L.RECEIVING_TITLE = "正在加载拍卖行数据..."
    L.RECEIVING_DETAIL = "已加载 %s 个拍卖"
    L.RECEIVING_DETAIL_START = "正在等待首批市场数据..."
    L.PROCESSING_TITLE = "正在更新 MarketLens 数据..."
    L.PROCESSING_DETAIL = "已处理 %s / %s 个拍卖"
    L.FINALIZING_TITLE = "正在准备市场快照..."
    L.FINALIZING_DETAIL = "已准备 %s 个市场"
    L.ERROR_TITLE = "更新未能完成"
    L.STEP_QUERY = "1  查询"
    L.STEP_LOAD = "2  加载数据"
    L.STEP_SAVE = "3  保存"
    L.UPDATE_NOW = "立即更新"
    L.BUTTON_COOLDOWN = "%s 后更新"
    L.BUTTON_WAITING = "等待中..."
    L.BUTTON_LOADING = "更新中..."
    L.LAST_UPDATE = "上次更新"
    L.MARKET_ENTRIES = "市场条目"
    L.ITEMS = "不同物品"
    L.NEVER = "从未"
    L.JUST_NOW = "刚刚"
    L.LESS_THAN_MINUTE = "< 1 分钟前"
    L.MINUTES_AGO = "%d 分钟前"
    L.HOURS_AGO = "%d 小时前"
    L.OPEN_AH = "请先打开拍卖行。"
    L.SCAN_TIMEOUT = "拍卖行未能在时限内完成更新。请稍后重试。"
    L.SCAN_FAILED = "无法加载拍卖行快照。请在冷却结束后重试。"
    L.NO_RESULTS = "拍卖行未返回可用的市场数据。"
    L.SCAN_CANCELLED = "更新已取消。"
end

if GetLocale and GetLocale() == "deDE" then
    L.PAGE_TITLE = "Auktionshausdaten"
    L.PAGE_DESCRIPTION = "Aktualisiert MarketLens-Preise und Markttiefe direkt aus dem geöffneten Auktionshaus."
    L.INFO_TITLE = "Scanner"
    L.INFO_SUBTITLE = "Aktualisiert den lokalen MarketLens-Preissnapshot direkt aus dem geöffneten Auktionshaus."
    L.INFO_UPDATE_LABEL = "Aktualisieren"
    L.INFO_UPDATE_DESC = "Der Scan startet nur, wenn du auf „Jetzt aktualisieren“ klickst. MarketLens liest einen vollständigen aktuellen Auktionshaus-Snapshot inklusive Markttiefe ein. Blizzard begrenzt diesen vollständigen Snapshot accountweit auf einmal alle 15 Minuten."

    L.READY_TITLE = "Bereit zur Aktualisierung"
    L.READY_DETAIL = "MarketLens kann den lokalen Preissnapshot jetzt aktualisieren."
    L.CURRENT_TITLE = "Marktdaten sind aktuell"
    L.CURRENT_DETAIL = "Lokaler Snapshot erfolgreich aktualisiert."
    L.WAITING_TITLE = "Auktionshaus ist beschäftigt"
    L.WAITING_DETAIL = "MarketLens startet automatisch, sobald die aktuelle Abfrage abgeschlossen ist."
    L.REQUESTING_TITLE = "Verbindung zum Auktionshaus..."
    L.REQUESTING_DETAIL = "MarketLens startet die Marktabfrage. Es ist keine Aktion erforderlich."
    L.RECEIVING_TITLE = "Auktionshausdaten werden geladen..."
    L.RECEIVING_DETAIL = "%s Auktionen geladen"
    L.RECEIVING_DETAIL_START = "Warte auf die ersten Marktdaten..."
    L.PROCESSING_TITLE = "MarketLens-Daten werden aktualisiert..."
    L.PROCESSING_DETAIL = "%s / %s Auktionen verarbeitet"
    L.FINALIZING_TITLE = "Marktsnapshot wird aufbereitet..."
    L.FINALIZING_DETAIL = "%s Märkte aufbereitet"
    L.ERROR_TITLE = "Aktualisierung konnte nicht abgeschlossen werden"

    L.STEP_QUERY = "1  Abfragen"
    L.STEP_LOAD = "2  Marktdaten laden"
    L.STEP_SAVE = "3  Speichern"

    L.UPDATE_NOW = "Jetzt aktualisieren"
    L.BUTTON_COOLDOWN = "Aktualisieren in %s"
    L.BUTTON_WAITING = "Warte..."
    L.BUTTON_LOADING = "Aktualisiere..."

    L.LAST_UPDATE = "Letztes Update"
    L.MARKET_ENTRIES = "Markteinträge"
    L.ITEMS = "Verschiedene Items"
    L.NEVER = "Noch nie"
    L.JUST_NOW = "gerade eben"
    L.LESS_THAN_MINUTE = "vor < 1 Min."
    L.MINUTES_AGO = "vor %d Min."
    L.HOURS_AGO = "vor %d Std."


    L.OPEN_AH = "Öffne zuerst das Auktionshaus."
    L.SCAN_TIMEOUT = "Das Auktionshaus konnte die Aktualisierung nicht rechtzeitig abschließen. Versuche es gleich erneut."
    L.SCAN_FAILED = "Der Auktionshaus-Snapshot konnte nicht geladen werden. Versuche es nach dem Cooldown erneut."
    L.NO_RESULTS = "Das Auktionshaus hat keine nutzbaren Marktdaten zurückgegeben."
    L.SCAN_CANCELLED = "Aktualisierung abgebrochen."
end

ns.L = L
