--[==[ ADE_TimePanel / Modules/Media.lua — 字体介质表（内置字体 + LSM 软接入）
默认字体按用户指定用 STANDARD_TEXT_FONT（实证 adeMapTab_Delve/Core/Bootstrap.lua:19、
ade_FontPack/Settings.lua:184），不打包 ttf。内置暴雪字体表路径同
adeTimerHUD/Modules/Media.lua:26-47。
LSM 为软接入：TOC 无 Dependencies、无 LibStub 硬加载；环境有 LibSharedMedia-3.0 时
合并其 font 清单、key 走 LSM:Fetch（范式实证 adeTimerHUD/Modules/Media.lua:15-17,62-67,78-80）。
LSM 每次调用即时取——加载期缓存会读到 nil（字体注册多在其它插件 INIT 期）。
]==]
local addonName = ...
local ns = _G.ADE_TimePanel or {}
_G.ADE_TimePanel = ns

local Media = {}
ns.Media = Media

local function GetLSM()
    return LibStub and LibStub("LibSharedMedia-3.0", true) or nil
end

local CJK_LOCALES = { zhCN = true, zhTW = true, koKR = true }
local fontCJK = {
    ["AR ZhongkaiGBK Medium (Combat)"] = "Fonts\\ARKai_C.TTF",
    ["AR ZhongkaiGBK Medium"] = "Fonts\\ARKai_T.TTF",
    ["Arial Narrow"] = "Fonts\\ARIALN.TTF",
    ["Friz Quadrata TT"] = "Fonts\\FRIZQT___CYR.TTF",
    ["MoK"] = "Fonts\\K_Pagetext.TTF",
    ["Morpheus"] = "Fonts\\MORPHEUS_CYR.TTF",
    ["Nimrod MT"] = "Fonts\\NIM_____.ttf",
    ["Skurri"] = "Fonts\\SKURRI_CYR.TTF",
}
local fontWest = {
    ["AR ZhongkaiGBK Medium (Combat)"] = "Fonts\\ARKai_C.TTF",
    ["AR ZhongkaiGBK Medium"] = "Fonts\\ARKai_T.TTF",
    ["Arial Narrow"] = "Fonts\\ARIALN.TTF",
    ["Friz Quadrata TT"] = "Fonts\\FRIZQT__.TTF",
    ["MoK"] = "Fonts\\K_Pagetext.TTF",
    ["Morpheus"] = "Fonts\\MORPHEUS_CYR.TTF",
    ["Nimrod MT"] = "Fonts\\NIM_____.ttf",
    ["Skurri"] = "Fonts\\SKURRI_CYR.TTF",
}
local FONT_TABLE = CJK_LOCALES[GetLocale()] and fontCJK or fontWest

Media.GAME_DEFAULT = "Game Default"

function Media.FontItems()
    local out = {
        { value = Media.GAME_DEFAULT, text = (ns.L and ns.L["FONT_GAME_DEFAULT"]) or Media.GAME_DEFAULT },
    }
    local seen = { [Media.GAME_DEFAULT] = true }
    local rest = {}
    for key in pairs(FONT_TABLE) do
        if not seen[key] then seen[key] = true; rest[#rest + 1] = { value = key, text = key } end
    end
    local LSM = GetLSM()
    if LSM then
        for _, key in ipairs(LSM:List("font")) do
            if not seen[key] then seen[key] = true; rest[#rest + 1] = { value = key, text = key } end
        end
    end
    table.sort(rest, function(a, b) return a.text < b.text end)
    for _, entry in ipairs(rest) do out[#out + 1] = entry end
    return out
end

function Media.FontPath(key)
    if key == Media.GAME_DEFAULT or key == nil then return STANDARD_TEXT_FONT end
    local path = FONT_TABLE[key]
    if not path then
        local LSM = GetLSM()
        if LSM then path = LSM:Fetch("font", key, true) end
    end
    return path or STANDARD_TEXT_FONT
end

function Media.OutlineFlags(key)
    if key == "THICKOUTLINE" then return "THICKOUTLINE" end
    if key == "NONE" then return "" end
    return "OUTLINE"
end
