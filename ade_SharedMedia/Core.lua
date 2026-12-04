--[==[==========================================================================
    ade_SharedMedia / Core.lua — ADE 共享媒体包（v7.2）

    职责：取 LibSharedMedia-3.0 实例，向 ns 暴露统一注册入口 ns.Register，
    并注册 ADE 自有字体。素材注册分散在 Font_*.lua / Media_*.lua。

    素材不在插件内，统一放游戏目录：
      Interface\CustomMaterials\ADE\
        font\                                    ADE 自有字体（21）
        _3rd-party\<来源>\font\                   第三方字体（52）
        _3rd-party\<来源>\<statusbar|border|background|sound>\  第三方媒体（597）

    LSM 由本插件 Libs 下的 LibStub / CallbackHandler / LibSharedMedia 按 TOC 顺序加载；
    库缺失时静默返回，后续来源文件检测 ns.Register 后同样跳过。
==========================================================================]==]
local ns = _G.ade_SharedMedia or {}
_G.ade_SharedMedia = ns

local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
if not LSM then return end
ns.LSM = LSM

ns.L = ns.L and ns.L or (ns.Locale and ns.Locale.Pick()) or {}

--- 统一注册入口（字体第四参为区域掩码，其它媒体不传）。
---@param mediaType string
---@param name string
---@param path string 完整 Interface\... 路径
---@param mask number?
---@return boolean?
function ns.Register(mediaType, name, path, mask)
    return LSM:Register(mediaType, name, path, mask)
end

local MediaType_FONT = LSM.MediaType.FONT
local zhALL = LSM.LOCALE_BIT_zhCN + LSM.LOCALE_BIT_zhTW + LSM.LOCALE_BIT_western
local ROOTFONT = [[Interface\CustomMaterials\ADE\font\]]
local P_ADE = "-ade- "
local L = ns.L
-- 无中文字形的字体统一用硬编码中文提示，不做多语言（媒体名的一部分，需跨客户端稳定）。
local NO_CN = " |cffFF0000NO CN|r"

local function AddFont(name, file)
    ns.Register(MediaType_FONT, P_ADE .. name, ROOTFONT .. file, zhALL)
end

-- ADE 自有字体 21 个（v6 Core.lua:222-247 原值，路径改 CustomMaterials）
AddFont("Vells Mono" .. NO_CN, "VellsMono.ttf")
AddFont("FFXLCD" .. NO_CN, "FFXLCD.ttf")
AddFont("REDCIRCL" .. NO_CN, "REDCIRCL.ttf")
AddFont("Batolah" .. NO_CN, "Batolah.ttf")
AddFont("DeadKansas" .. NO_CN, "DeadKansas.ttf")
AddFont("Fish" .. NO_CN, "Fish.ttf")
AddFont("HotelCoralEssex" .. NO_CN, "HotelCoralEssex.ttf")
AddFont("RacingNumbers" .. NO_CN, "RacingNumbers.ttf")
AddFont("Showpop" .. NO_CN, "Showpop.ttf")
AddFont(L.FONT_DIABLO .. " Light" .. NO_CN, "Diablo-Light.ttf")
AddFont(L.FONT_DIABLO .. " Medium" .. NO_CN, "Diablo-Medium.ttf")
AddFont(L.FONT_GENSHIN, "Genshin.ttf")
AddFont(L.FONT_OVERWATCH, "Overwatch.ttf")
AddFont(L.FONT_TARISLAND, "TARISLAND.ttf")
AddFont(L.FONT_FZCY_GBK, "FZCY_GBK.ttf")
AddFont(L.FONT_FZKT_GBK, "FZKT_GBK.ttf")
AddFont(L.FONT_WDYQH, "WDYQH.ttf")
AddFont(L.FONT_GENKAIMINCHO, "genkai-mincho.ttf")
AddFont(L.FONT_AAGDKBSYMB, "AaGuDianKeBenSongYouMoBan.ttf")
AddFont(L.FONT_AAFSBS, "AaFengShenBangShu.ttf")
AddFont(L.FONT_AALYLS, "AaLieYanLiShu.ttf")
