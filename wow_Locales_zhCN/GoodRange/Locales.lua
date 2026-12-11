-- Localization plumbing for Good Range.
-- ns.L(key) looks the key up in the merged locale table; missing keys fall back to the key
-- itself (the English source text). Locale files call ns.MergeLocale(table) to add their
-- translations; zhCN.lua is loaded last (see GoodRange.toc).
local _, ns = ...

local strings = {}

function ns.MergeLocale(t)
	for k, v in pairs(t) do strings[k] = v end
end

function ns.L(key)
	return strings[key] or key
end
