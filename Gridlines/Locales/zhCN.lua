-- Gridlines 1.1.2 · zhCN
if GetLocale() ~= "zhCN" then return end
local ns = _G.Gridlines or {}
_G.Gridlines = ns
ns.L = {
    HELP = "Gridlines：/gline（开关）｜/gline <大小>（2-512）｜/gline help。也可用组件快速选择 16/32/64/128。",
    SHOW = "网格已显示（大小 %d）",
    HIDE = "网格已隐藏",
    SIZE = "网格大小已设为 %d",
    INVALID = "无效大小，请使用正整数。",
}
