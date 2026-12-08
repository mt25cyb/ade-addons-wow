-- adeBagPack / InitDB.lua — v7.2 默认存档（settings.* 分层）
-- 用户决定：对齐 v7.2 存档结构，不考虑旧档迁移（ADEDB_BACKPACK 保留但内部结构改为 settings.*）。
local ns = _G.adeBagPack or {}
_G.adeBagPack = ns
ns.L = ns.Locale.Pick()

ns.defaults = {
    settings = {
        showmessage = true,               -- 显示整理消息
        messageframe = 2,                 -- 1=聊天框 2=UIErrors
        useBlizzardSort = false,          -- 启用暴雪原生整理（右键菜单/兜底）
        overrideNativeSort = true,        -- 接管原生背包整理按钮
        nativeSortButton = true,          -- 原生背包界面外挂自建整理按钮
        desc = true,                      -- 逆序整理
        symmetricJunk = true,             -- 垃圾对称整理
        orders = { CustomOrder = {}, EquipLocOrder = {} },
        minimap = { hide = false, minimapAngle = 220 },  -- v7.2：用 minimapAngle，无 radius
        external = {
            junkSource = "builtin",       -- builtin | dejunk
            infoSource = "builtin",       -- builtin | itemera
            baganatorSort = false,
            baganatorButton = true,
            bagnonButton = true,
        },
    },
}
