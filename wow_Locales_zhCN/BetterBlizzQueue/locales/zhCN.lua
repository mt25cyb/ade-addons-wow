-- BetterBlizzQueue 1.1.5 · zhCN 本地化（基准 enUS 1.1.5）
-- 多语言改造新增语言文件；键为固定 key（13 键，见 locales/enUS.lua），客户端 zhCN 自动生效。
BBQL = BBQL or {}
local L = {}
BBQL.zhCN = L
L.CHAT_PREFIX = "|A:gmchat-icon-blizz:16:16|a |cff00c0ff队列计时器:|r "
L.QUEUE_EXPIRES_IN = "队列即将过期"
L.DUNGEON_POPPED_INSTANTLY = "地下城队列立即弹出！"
L.DUNGEON_POPPED_AFTER = "地下城队列在 %s 后弹出"
L.DUNGEON_POPPED_UNKNOWN = "地下城队列已弹出，但无法确定排队时长。"
L.POPPED_INSTANTLY = "队列立即弹出！"
L.POPPED_AFTER = "队列在 %s 后弹出"
L.SAFEQUEUE_CONFLICT = "检测到 SafeQueue 已启用，请关闭它以使用 BetterBlizzQueue。"
L.BBF_INTEGRATION = "BetterBlizzQueue 已内置于 BetterBlizzFrames。可停用本插件，直接在 BetterBlizzFrames 中使用：/bbf → 队列计时器。"
L.SETTINGS_TITLE = "|A:gmchat-icon-blizz:16:16|a Better|cff00c0ffBlizz|rQueue 设置"
L.ENABLE_SOUND_ALERT = "启用声音提醒"
L.ENABLE_WARNING_SOUND = "启用 5 秒预警音"
L.HIDE_OTHER_TIMERS = "隐藏其他计时条（如 BigWigs）"
