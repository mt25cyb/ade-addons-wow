------------------------------------------------------------
-- 右键弹出菜单（ADE v6.5 统一规范，一比一复刻 MyusKnowledgePointsTracker）
-- 底本：z-ref_retail_Interface_AddOns/MyusKnowledgePointsTracker/
--   原版插件 RightClickMenu.lua:6,12-195（UIDropDownMenuTemplate + CreateInfo +
--   AddButton/AddSeparator + Initialize(...,"MENU") + ToggleDropDownMenu(...,"cursor",0,0)）
--   原版插件 MinimapIcon.lua:12-22（小地图右键入口）、Utils.lua:10-57（16px atlas 图标 + 彩色文字）
-- 客户端源码依据：z-ref_wow-dev-git/wow-ui-source/Interface/AddOns/
--   Blizzard_SharedXML/Mainline/UIDropDownMenu.lua:77(Initialize 第三参 menuList)、
--   338(CreateInfo)、367(AddSeparator)、414(AddButton)、319-320(menuList/menuListDisplayMode)、
--   1049,1117-1161(ToggleDropDownMenu 的 cursor/frame 锚点)
-- 纪律：本模块只提供行 DSL 与显示入口，不读写宿主存档；宿主可见文案由宿主传入，
--   「关闭」按钮取库自身的 lib.L["BOF_CLOSE"]（三语已有）。
------------------------------------------------------------
local lib = ResolveATLNamespace("ADE_TrackList_UIKit")
if not lib then return end

local menuFrame

local function EnsureMenuFrame()
    if menuFrame then return menuFrame end
    menuFrame = CreateFrame("Frame", "AdeUIKitContextMenu", UIParent, "UIDropDownMenuTemplate")
    return menuFrame
end

--- 行文本：16px 图标前缀 + 8 位 hex 颜色包裹（MyusKPT Utils.lua:10-57 同款）
-- opts.icon = atlas 名；opts.texture = {file, l, r, t, b} 文件贴图带 tCoord（adeMapMark 图标库）
local function Label(text, opts)
    local s = tostring(text or "")
    if opts and opts.icon then
        s = CreateAtlasMarkup(opts.icon, 16, 16) .. " " .. s
    elseif opts and opts.texture then
        local t = opts.texture
        s = CreateTextureMarkup(t[1], 64, 64, 16, 16, t[2] or 0, t[3] or 1, t[4] or 0, t[5] or 1) .. " " .. s
    end
    if opts and opts.color then
        s = WrapTextInColorCode(s, opts.color)
    end
    return s
end

local function ApplyDisabled(info, opts)
    if not opts then return end
    local disabled = opts.disabled
    if type(disabled) == "function" then disabled = disabled() == true end
    if disabled == true then info.disabled = true end
    -- MyusKPT 原版插件 RightClickMenu.lua:175 的战斗中禁用纪律
    if opts.disabledInCombat == true and InCombatLockdown and InCombatLockdown() then
        info.disabled = true
    end
end

local Rows = {}
Rows.__index = Rows

local function NewRows(level)
    return setmetatable({ level = level }, Rows)
end

--- 标题行（不可点、无勾选）
function Rows:Title(text, opts)
    local info = UIDropDownMenu_CreateInfo()
    info.text = Label(text, opts)
    info.isTitle = true
    info.notCheckable = true
    UIDropDownMenu_AddButton(info, self.level)
end

--- 分隔线（客户端原生 AddSeparator，非旧式「空标题行」写法）
function Rows:Divider()
    UIDropDownMenu_AddSeparator(self.level)
end

--- 动作行（无勾选，点击后菜单自动关闭）
-- fn 签名 (button, arg1, arg2, checked, mouseButton)——客户端 UIDropDownMenu.lua:1034；
-- opts.registerForRightClick=true 时右键也触发（源码 :334/:453-454），可据 mouseButton 分流。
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

--- 复选框行（勾选态保持菜单打开，便于连续切换）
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

--- 单选行（默认 radio 形态；需要复选形态请用 Checkbox）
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

--- 子菜单行：menuList 按客户端契约传 TABLE（源码 :319），并沿用 "MENU" 显示模式（:320）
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

--- 收尾「关闭」行（MyusKPT 原版插件 RightClickMenu.lua:181-189）
function Rows:Close()
    self:Action(lib.L["BOF_CLOSE"], function() end)
end

--- 在光标（默认）或指定 owner 处弹出统一菜单。
-- builder(rows)：用 rows:Title/Divider/Action/Checkbox/Radio/Submenu/Close 逐行填充。
-- opts：anchor（默认 "cursor"，传 frame 则锚到该帧）、point/relativePoint、x/y。
function lib.ShowContextMenu(owner, builder, opts)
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
        -- 显式锚点：frame 对象或存在的全局帧名；传 frame 时源码 :1145 直接作 relativeTo
        if type(anchor) == "string" then anchor = _G[anchor] or anchor end
        ToggleDropDownMenu(1, nil, frame, anchor, x or 8, y or 22)
    end
end

--- 供宿主做「菜单打开时不自动隐藏」判断（MyusKPT 原版插件 RightClickMenu.lua:197-199）
function lib.IsContextMenuShowing()
    return UIDROPDOWNMENU_OPEN_MENU ~= nil
end

--- 关闭当前统一菜单
function lib.HideContextMenu()
    if UIDROPDOWNMENU_OPEN_MENU then CloseDropDownMenus() end
end
