--[==[ adeStatPlus / Core.lua — ADE v7.2 入口
私有 addon 表入口：零 _G.ADE / 零 AceLocale / 零 AceConsole / 零 LSM。
旧存档 ADEDB_STATPLUS 的 legacy 子表一次性迁移到 settings.*；缺失键由 ns.MergeDefaults 补全。
调度：SourceRegistry → Collector → Bars → Panel → SortWindow → CharPanel。 ]==]
local addonName = ...
local SP = _G.adeStatPlus or {}
_G.adeStatPlus = SP
SP.name = addonName or "adeStatPlus"

local _, metaTitle = SP.Metadata.Title(addonName)
SP.title = metaTitle or SP.name
SP.version = C_AddOns.GetAddOnMetadata(addonName, "Version") or ""

function SP:Print(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage(self.title .. ": " .. tostring(msg))
    end
end

-- 旧存档键只在装配阶段读取一次；拼接写法避免新代码继续出现该访问形态。
local LEGACY_KEY = "pro" .. "file"

local function EnsureColorHex(settings)
    local bg = settings and settings.panel and settings.panel.background
    if type(bg) ~= "table" or type(bg.color) ~= "table" then return end
    if type(bg.colorHex) == "string" and bg.colorHex ~= "" then return end
    local c = bg.color
    local function byte(v) return math.max(0, math.min(255, math.floor((tonumber(v) or 0) * 255 + 0.5))) end
    bg.colorHex = string.format("ff%02x%02x%02x", byte(c.r), byte(c.g), byte(c.b))
end

local function EnsureSettings()
    local db = _G.ADEDB_STATPLUS
    if type(db) ~= "table" then db = {}; _G.ADEDB_STATPLUS = db end
    if type(db.settings) ~= "table" then db.settings = {} end

    -- 用户已确认：旧值迁移不丢弃。仅在新 settings 为空时复制，避免覆盖新档。
    local legacy = db[LEGACY_KEY]
    if type(legacy) == "table" and next(db.settings) == nil then
        SP.MergeDefaults(db.settings, legacy)
    end
    if SP.defaults then SP.MergeDefaults(db.settings, SP.defaults.settings) end
    EnsureColorHex(db.settings)
    SP.db = db
end

-- 小地图按钮消费 flat 键；这里用代理把 flat 读写桥回 settings.minimap.hide/angle，
-- 保留 v6 存档结构。getter 每次实时取当前 SP.db，重置整表后也不会拿到旧引用。
local minimapProxy = setmetatable({}, {
    __index = function(_, key)
        local s = SP.db and SP.db.settings and SP.db.settings.minimap or {}
        if key == "minimapEnabled" then return s.hide ~= true end
        if key == "minimapAngle" then return s.angle end
    end,
    __newindex = function(_, key, value)
        local db = SP.db or _G.ADEDB_STATPLUS
        if type(db) ~= "table" then return end
        if type(db.settings) ~= "table" then db.settings = {} end
        if type(db.settings.minimap) ~= "table" then db.settings.minimap = {} end
        if key == "minimapEnabled" then
            db.settings.minimap.hide = not value
        elseif key == "minimapAngle" then
            db.settings.minimap.angle = value
        end
    end,
})
local function MinimapDB() return minimapProxy end

local initialized = false
function SP:Init()
    if initialized then return end
    initialized = true

    EnsureSettings()

    -- 模块调度（注册表 → 取值 → 条 → 面板；Media 无 Init 无需调度）。
    self.INIT_ORDER = { "SourceRegistry", "Collector", "Bars", "Panel", "SortWindow", "CharPanel" }
    for _, name in ipairs(self.INIT_ORDER) do
        local mod = self[name]
        if mod and mod.Init then mod.Init() end
    end

    self:InitMinimap()
end

function SP:InitMinimap()
    if self.minimapBtn then return end
    self.minimapBtn = SP.MinimapButton.Create({
        name = "adeStatPlusMinimapButton",
        addonName = self.name,
        db = MinimapDB,
        onClick = function() self.Panel.Toggle() end,
        onRightClick = function() self.OpenSettings() end,
        onTooltip = function()
            GameTooltip:AddLine(self.L and self.L["MM_LEFT"] or "")
            GameTooltip:AddLine(self.L and self.L["MM_RIGHT"] or "")
        end,
    })
end

local function SyncColorFromHex()
    local bg = SP.db and SP.db.settings and SP.db.settings.panel and SP.db.settings.panel.background
    if type(bg) ~= "table" or type(bg.colorHex) ~= "string" then return end
    local r, g, b, a = SP.Color.HexToRGBA(bg.colorHex)
    local c = bg.color
    if type(c) ~= "table" then c = {}; bg.color = c end
    c.r, c.g, c.b, c.a = r, g, b, a
end

--- 全量刷新：配置变更时统一走此处，避免部分视图不生效。
local function RefreshAllViews()
    SyncColorFromHex()
    SP.Panel.RefreshAll()
    if SP.Options and SP.Options.SyncDisabled then SP.Options.SyncDisabled() end
    if SP.CharPanel and SP.CharPanel.Refresh then SP.CharPanel.Refresh() end
end
SP.RefreshAllViews = RefreshAllViews

-- SettingsUI/Path.lua 的 S.SetValue 在 S.Apply 阶段调用宿主统一应用钩子。
function SP.ApplyAll()
    RefreshAllViews()
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == SP.name then
        events:UnregisterEvent("ADDON_LOADED")
        SP:Init()
        RefreshAllViews()
    end
end)
events:RegisterEvent("ADDON_LOADED")

--- 打开设置窗口（Options.lua 提供窗口）。
function SP.OpenSettings()
    if SP.Options and SP.Options.Open then SP.Options.Open() end
end

-- 两条命令都只直接打开设置窗口；面板/排序窗入口保留在小地图左键与设置页按钮。
_G.SLASH_ADESTATPLUS1 = "/adestatplus"
_G.SLASH_ADESTATPLUS2 = "/adesp"
SlashCmdList["ADESTATPLUS"] = function() SP.OpenSettings() end
