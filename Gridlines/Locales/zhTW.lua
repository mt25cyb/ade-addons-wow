-- Gridlines 1.1.2 · zhTW
if GetLocale() ~= "zhTW" then return end
local ns = _G.Gridlines or {}
_G.Gridlines = ns
ns.L = {
    HELP = "Gridlines：/gline（開關）｜/gline <大小>（2-512）｜/gline help。也可用元件快速選擇 16/32/64/128。",
    SHOW = "網格已顯示（大小 %d）",
    HIDE = "網格已隱藏",
    SIZE = "網格大小已設為 %d",
    INVALID = "無效大小，請使用正整數。",
}
