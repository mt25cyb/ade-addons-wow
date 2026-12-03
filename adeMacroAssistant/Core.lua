--[==[ adeMacroAssistant / Core.lua — ADE v7r2 零依赖入口
私有 addon 表入口：零外部库、零 _G.ADE。
存档 ADEDB_MACROASSISTANT.settings.*（旧 ADEMA_DB.profile 不迁移），
缺失键由内置碎片 adeUtilKit/MergeDefaults 补全；模块调度顺序同 v6。]==]
local addonName = ...
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
ns.name = addonName

local L = ns.L or {}
ns.L = L

local MergeDefaults = ns.MergeDefaults
local metaTitle = C_AddOns.GetAddOnMetadata(addonName, "Title")
local metaVersion = C_AddOns.GetAddOnMetadata(addonName, "Version")
ns.title = metaTitle or "adeMacroAssistant"
ns.version = metaVersion or ""
ns.ContextMenuCloseLabel = L.BTN_CLOSE

function ns:Print(msg)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage(self.title .. ": " .. tostring(msg))
    end
end

local function EnsureSettings()
    local db = _G.ADEDB_MACROASSISTANT
    if type(db) ~= "table" then db = {}; _G.ADEDB_MACROASSISTANT = db end
    if type(db.settings) ~= "table" then db.settings = {} end
    if ns.defaults then MergeDefaults(db.settings, ns.defaults.settings) end
    ns.db = db
end

local initialized = false
function ns:Init()
    if initialized then return end
    initialized = true
    EnsureSettings()

    -- 模块调度顺序同 v6：MacroSearch 须在 MacroUIResize 之后（依赖其提升的 IsMacroToolkitOverrideActive）
    self.MODULE_KEYS = { "AutoMacro", "MacroUIResize", "MacroSearch", "Settings" }
    for _, key in ipairs(self.MODULE_KEYS) do
        local m = self[key]
        if m and m.Init then m.Init() end
    end
    if self.UI_MinimapIcon then self.UI_MinimapIcon.Build() end
end

function ns:ApplyAll()
    -- 模块函数均以点号定义（function module.X()），此处必须点调用。
    if self.AutoMacro and self.AutoMacro.Refresh then self.AutoMacro.Refresh() end
    if self.MacroUIResize and self.MacroUIResize.ApplySettings then self.MacroUIResize.ApplySettings() end
    if self.MacroSearch and self.MacroSearch.ApplySettings then self.MacroSearch.ApplySettings() end
    if self.UI_MinimapIcon and self.UI_MinimapIcon.Apply then self.UI_MinimapIcon.Apply() end
    if self.RefreshOptions then self:RefreshOptions() end
end

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(self, event, arg1)
    if event == "PLAYER_LOGIN" then
        ns:Init()
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)
events:RegisterEvent("PLAYER_LOGIN")

local function ToggleSettings()
    if not ns.db then ns:Init() end
    if ns.Settings then ns.Settings.Toggle() end
end

_G.SLASH_ADEMACROASSISTANT1 = "/adeMacroAssistant"
_G.SLASH_ADEMACROASSISTANT2 = "/ama"
SlashCmdList["ADEMACROASSISTANT"] = ToggleSettings
