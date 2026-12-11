local _, ns = ...

local fallback = ns.Locales.enUS
local selected = ns.Locales[GetLocale and GetLocale() or "enUS"] or fallback

for key, value in pairs(fallback) do ns.L[key] = value end
for key, value in pairs(selected) do ns.L[key] = value end
