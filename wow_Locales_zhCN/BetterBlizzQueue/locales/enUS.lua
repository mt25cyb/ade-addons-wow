-- BetterBlizzQueue 1.1.5 · enUS（多语言改造：源码硬编码字符串抽出，原文即值）
-- 逐条赋值统一用局部变量 L（zhCN 同名），便于工具链 diff_keys 按点号口径对齐键集合。
BBQL = BBQL or {}
local L = {}
BBQL.enUS = L
L.CHAT_PREFIX = "|A:gmchat-icon-blizz:16:16|a |cff00c0ffQueueTimer:|r "
L.QUEUE_EXPIRES_IN = "Queue expires in"
L.DUNGEON_POPPED_INSTANTLY = "Dungeon queue popped instantly!"
L.DUNGEON_POPPED_AFTER = "Dungeon queue popped after %s"
L.DUNGEON_POPPED_UNKNOWN = "Dungeon queue popped, but time could not be determined."
L.POPPED_INSTANTLY = "Queue popped instantly!"
L.POPPED_AFTER = "Queue popped after %s"
L.SAFEQUEUE_CONFLICT = "SafeQueue is enabled, turn it off to use BetterBlizzQueue."
L.BBF_INTEGRATION = "BetterBlizzQueue is a part of BetterBlizzFrames. You can disable this addon and instead use it directly in BetterBlizzFrames: /bbf -> Queue Timer."
L.SETTINGS_TITLE = "|A:gmchat-icon-blizz:16:16|a Better|cff00c0ffBlizz|rQueue Settings"
L.ENABLE_SOUND_ALERT = "Enable sound alert"
L.ENABLE_WARNING_SOUND = "Enable 5 sec warning sound"
L.HIDE_OTHER_TIMERS = "Hide other timers like BigWigs"
