-- adeUtilKit / Function/ContextMenu.lua — 统一右键菜单（碎片化单拷）
-- 从 _backup/ADEv6-2026-12-01/ade_UIKit/Widget/ContextMenu.lua:19-163 迁入，
-- 改命名空间绑定 + 「关闭」文案由宿主经 ns.ContextMenuCloseLabel 提供（避免库自带 locale）。
-- 底本暴雪原生 UIDropDownMenuTemplate，行 DSL 与显示入口，不读写宿主存档。
local ns = _G.adeMacroAssistant or {}
_G.adeMacroAssistant = ns
local M = {}
ns.ContextMenu = M

local menuFrame

local function EnsureMenuFrame()
    if menuFrame then return menuFrame end
    menuFrame = CreateFrame("Frame", "AdeMacroAssistantContextMenu", UIParent, "UIDropDownMenuTemplate")
    return menuFrame
end

local function Label(text, opts)
    local s = tostring(text or "")
    if opts and opts.icon then
        s = CreateAtlasMarkup(opts.icon, 16, 16) .. " " .. s
    elseif opts and opts.texture then
        local t = opts.texture
        s = CreateTextureMarkup(t[1], 64, 64, 16, 16, t[2] or 0, t[3] or 1, t[4] or 0, t[5] or 1) .. " " .. s
    end
    if opts and opts.color then s = WrapTextInColorCode(s, opts.color) end
    return s
end

local function ApplyDisabled(info, opts)
    if not opts then return end
    local disabled = opts.disabled
    if type(disabled) == "function" then disabled = disabled() == true end
    if disabled == true then info.disabled = true end
    if opts.disabledInCombat == true and InCombatLockdown and InCombatLockdown() then
        info.disabled = true
    end
end

local Rows = {}
Rows.__index = Rows
local function NewRows(level) return setmetatable({ level = level }, Rows) end

function Rows:Title(text, opts)
    local info = UIDropDownMenu_CreateInfo()
    info.text = Label(text, opts)
    info.isTitle = true
    info.notCheckable = true
    UIDropDownMenu_AddButton(info, self.level)
end

function Rows:Divider() UIDropDownMenu_AddSeparator(self.level) end

function Rows:Action(text, fn, opts)
    local info = UIDropDownMenu_CreateInfo()
    info.text = Label(text, opts)
    info.notCheckable = true
    info.func = fn
    if opts then
        if opts.registerForRightClick == true then info.registerForRightClick = true end
        if opts.keepShown == true then info.keepShownOnClick = true end
    end
    ApplyDisabled(info, opts)
    UIDropDownMenu_AddButton(info, self.level)
end

function Rows:Checkbox(text, isChecked, onToggle, opts)
    opts = opts or {}
    local info = UIDropDownMenu_CreateInfo()
    info.text = Label(text, opts)
    info.checked = (type(isChecked) == "function") and isChecked() == true or isChecked == true
    info.isNotRadio = true
    info.keepShownOnClick = opts.keepShown ~= false
    info.func = onToggle
    ApplyDisabled(info, opts)
    UIDropDownMenu_AddButton(info, self.level)
end

function Rows:Radio(text, isSelected, onSelect, opts)
    opts = opts or {}
    local info = UIDropDownMenu_CreateInfo()
    info.text = Label(text, opts)
    info.checked = (type(isSelected) == "function") and isSelected() == true or isSelected == true
    info.keepShownOnClick = opts.keepShown == true
    info.func = onSelect
    ApplyDisabled(info, opts)
    UIDropDownMenu_AddButton(info, self.level)
end

function Rows:Submenu(text, subBuilder, opts)
    local info = UIDropDownMenu_CreateInfo()
    info.text = Label(text, opts)
    info.notCheckable = true
    info.hasArrow = true
    info.menuList = { builder = subBuilder }
    info.menuListDisplayMode = "MENU"
    ApplyDisabled(info, opts)
    UIDropDownMenu_AddButton(info, self.level)
end

function Rows:Close()
    self:Action(ns.ContextMenuCloseLabel or "Close", function() end)
end

function M.Show(owner, builder, opts)
    if type(builder) ~= "function" then return end
    opts = opts or {}
    local frame = EnsureMenuFrame()
    local function initFn(_, level, menuList)
        local fn = (type(menuList) == "table" and menuList.builder) or builder
        fn(NewRows(level))
    end
    UIDropDownMenu_Initialize(frame, initFn, "MENU")
    local anchor = opts.anchor or "cursor"
    local x, y = opts.x, opts.y
    if anchor == "cursor" then
        ToggleDropDownMenu(1, nil, frame, "cursor", x or 0, y or 0)
    else
        if type(anchor) == "string" then anchor = _G[anchor] or anchor end
        ToggleDropDownMenu(1, nil, frame, anchor, x or 8, y or 22)
    end
end

function M.IsShowing() return UIDROPDOWNMENU_OPEN_MENU ~= nil end
function M.Hide() if UIDROPDOWNMENU_OPEN_MENU then CloseDropDownMenus() end end

ns.ContextMenu = M
return M
