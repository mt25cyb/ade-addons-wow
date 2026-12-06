--[==[ ADE_TrackList / Modules/Media.lua — 面板字体介质与文本样式
零外部依赖：不声明 ## Dependencies，仅在调用时软探测 LibSharedMedia-3.0。
内置字体表逐项转录自 adeStatPlus/Modules/Media.lua:78-102（东亚/西方两组路径）；
阴影写法依据 ade_FontPack/FontEngine.lua:209-214：SetFont 不使用 SHADOW flag，
阴影通过 SetShadowColor + SetShadowOffset 单独实现。
]==]
local addonName = ...
local ns = _G.ADE_TrackList or {}
_G.ADE_TrackList = ns

local Media = {}
ns.Media = Media

local function GetLSM()
    local stub = _G.LibStub
    return stub and stub("LibSharedMedia-3.0", true) or nil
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
local FONT_TABLE = CJK_LOCALES[_G.GetLocale()] and fontCJK or fontWest
local GAME_FONT = _G.GameFontNormal
local DEFAULT_FONT_PATH = GAME_FONT and GAME_FONT:GetFont() or "Fonts\\FRIZQT__.TTF"

Media.GAME_DEFAULT = "Game Default"

--- 字体下拉数据源：「游戏默认」置顶，内置字体与可选 LSM 字体去重后按名排序。
function Media.FontItems()
    local out = {
        { value = Media.GAME_DEFAULT, text = ns.L.FONT_GAME_DEFAULT,
          font = DEFAULT_FONT_PATH, fontsize = 13, fontflags = "" },
    }
    local seen = { [Media.GAME_DEFAULT] = true }
    local rest = {}
    for key, path in pairs(FONT_TABLE) do
        if not seen[key] then
            seen[key] = true
            rest[#rest + 1] = { value = key, text = key, font = path, fontsize = 13, fontflags = "" }
        end
    end
    local LSM = GetLSM()
    if LSM then
        for _, key in ipairs(LSM:List("font") or {}) do
            if not seen[key] then
                seen[key] = true
                rest[#rest + 1] = {
                    value = key, text = key,
                    font = LSM:Fetch("font", key, true) or DEFAULT_FONT_PATH,
                    fontsize = 13, fontflags = "",
                }
            end
        end
    end
    table.sort(rest, function(a, b) return a.text < b.text end)
    for _, entry in ipairs(rest) do out[#out + 1] = entry end
    return out
end

--- 字体 key → 路径：游戏默认取当前客户端 GameFontNormal；随后内置表、LSM，最后回落默认。
function Media.FontPath(key)
    if key == Media.GAME_DEFAULT then return DEFAULT_FONT_PATH end
    local path = FONT_TABLE[key]
    if path then return path end
    local LSM = GetLSM()
    if LSM then
        path = LSM:Fetch("font", key, true)
        if path then return path end
    end
    return DEFAULT_FONT_PATH
end

function Media.StyleFlags(style)
    if style == "OUTLINE" or style == "OUTLINE_SHADOW" then return "OUTLINE" end
    if style == "THICKOUTLINE" or style == "THICKOUTLINE_SHADOW" then return "THICKOUTLINE" end
    return ""
end

--- 统一写法：描边走 SetFont flags，阴影单独设置；非阴影样式清掉旧阴影。
function Media.ApplyFont(fontString, face, size, style)
    if not fontString then return end
    fontString:SetFont(Media.FontPath(face), size or 13, Media.StyleFlags(style))
    if style == "SHADOW" or style == "OUTLINE_SHADOW" or style == "THICKOUTLINE_SHADOW" then
        fontString:SetShadowColor(0, 0, 0, 1)
        fontString:SetShadowOffset(1, -1)
    else
        fontString:SetShadowColor(0, 0, 0, 0)
        fontString:SetShadowOffset(0, 0)
    end
end
